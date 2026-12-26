Le dossier **Developer Kit** du bureau regroupe les outils de développement qui tournent dans OS2-Zero : environnements Pascal, Web, SQL, BASIC, C#, JavaScript (Zero Node.js) Perl (Perl Developer) et PHP (PHP Developer), débogueur, compilateurs et outils. Le compilateur du système lui-même, OS2PC, est décrit dans [Construction](Construction).

**Sur cette page :**

- [Test de charge (APPS/PMETER.PAS)](#test-de-charge-appspmeterpas)
- [Pascal Developer (PASDEV.PAS) et dossier Developer Kit](#pascal-developer-pasdevpas-et-dossier-developer-kit)
- [Pascal Developer : choix de la cible (nouveau, demande 243)](#pascal-developer--choix-de-la-cible-nouveau-demande-243)
- [Pascal Developer : 55 exemples (IMAGE/PASCAL, C:\PASCAL)](#pascal-developer--55-exemples-imagepascal-cpascal)
- [Pascal Developer : Aide → Index, référence du langage (IMAGE/VIEW/PASCAL.IPF)](#pascal-developer--aide--index-référence-du-langage-imageviewpascalipf)
- [Référence des API d'OS2-Zero (IMAGE/VIEW/APIREF.IPF)](#référence-des-api-dos2-zero-imageviewapirefipf)
- [Télécharger le code source d'OS2-Zero (GETSRC.PAS)](#télécharger-le-code-source-dos2-zero-getsrcpas)
- [OS2-Zero Debugger (APPS/OS2DBG.PAS)](#os2-zero-debugger-appsos2dbgpas)
- [Zero CodeView (CV.PAS)](#zero-codeview-cvpas)
  - [Corrigé (demande 148) : les limites de Zero CodeView](#corrigé-demande-148--les-limites-de-zero-codeview)
- [Web Developer (APPS/WEBDEV.PAS)](#web-developer-appswebdevpas)
- [SQL Developer (APPS/SQLDEV.PAS)](#sql-developer-appssqldevpas)
- [PascalFlow (PF.PAS)](#pascalflow-pfpas)
- [Visual Pascal (VP.PAS)](#visual-pascal-vppas)
- [Zero GW-BASIC (APPS/GWBASIC.PAS)](#zero-gw-basic-appsgwbasicpas)
- [Macro Assembler (MASM.PAS)](#macro-assembler-masmpas)
- [Compilateur Pascal/4 (PASCAL4.PAS)](#compilateur-pascal4-pascal4pas)
- [Pascal/4 Developer (APPS/P4DEV.PAS)](#pascal4-developer-appsp4devpas)
- [SolderRun-BPM (APPS/SOLDERUN.PAS)](#solderrun-bpm-appssolderunpas)
- [SolderRun-BPM : boîte de fichiers, licence MIT](#solderrun-bpm--boîte-de-fichiers-licence-mit)
- [Zero C# (CSC.PAS) et Zero C# Developer (APPS/CSDEV.PAS)](#zero-c-cscpas-et-zero-c-developer-appscsdevpas)
- [Éditeur de liens LINK (LINK.PAS)](#éditeur-de-liens-link-linkpas)
- [Python 3 dans le Developer Kit (nouveau)](#python-3-dans-le-developer-kit-nouveau)
- [Zero Node.js : NPM, NPX et Zero Node.js Developer (nouveau)](#zero-nodejs--npm-npx-et-zero-nodejs-developer-nouveau)
- [ADAC, compilateur Ada (ADAC.PAS)](#adac-compilateur-ada-adacpas)
- [Ada Developer (APPS/ADADEV.PAS)](#ada-developer-appsadadevpas)
- [MODULA2C, compilateur Modula-2 (MODULA2C.PAS)](#modula2c-compilateur-modula-2-modula2cpas)
- [Modula-2 Developer (APPS/M2DEV.PAS)](#modula-2-developer-appsm2devpas)
- [Assembleurs de DEV-COOLS (11 processeurs)](#assembleurs-de-dev-cools-11-processeurs)
- [Assembler Developer (APPS/ASMDEV.PAS)](#assembler-developer-appsasmdevpas)
- [Désassembleurs de DEV-COOLS (14 commandes)](#désassembleurs-de-dev-cools-14-commandes)
- [OBERONC, compilateur Oberon (OBERONC.PAS)](#oberonc-compilateur-oberon-oberoncpas)
- [Oberon Developer (APPS/OBERDEV.PAS)](#oberon-developer-appsoberdevpas)
- [F77C, compilateur Fortran 77 (F77C.PAS)](#f77c-compilateur-fortran-77-f77cpas)
- [Fortran 77 Developer (APPS/F77DEV.PAS)](#fortran-77-developer-appsf77devpas)
- [COBOLC, compilateur COBOL (COBOLC.PAS)](#cobolc-compilateur-cobol-cobolcpas)
- [Cobol Developer (APPS/COBOLDEV.PAS)](#cobol-developer-appscoboldevpas)
- [CPPC, compilateur C++ (CPPC.PAS)](#cppc-compilateur-c-cppcpas)
- [C++ Developer (APPS/CPPDEV.PAS)](#c-developer-appscppdevpas)
- [RUSTC, compilateur Rust (RUSTC.PAS)](#rustc-compilateur-rust-rustcpas)
- [Rust Developer (APPS/RUSTDEV.PAS)](#rust-developer-appsrustdevpas)
- [Vitrine Studio (APPS/DEVENV.PAS)](#vitrine-studio-appsdevenvpas)
- [Vitrine Studio Code (APPS/CODE.PAS)](#vitrine-studio-code-appscodepas)
- [Vitrine Studio Code : menu Chat et clavardage avec ZeroCode (nouveau)](#vitrine-studio-code--menu-chat-et-clavardage-avec-zerocode-nouveau)
- [Logo (APPS/LOGO.PAS)](#logo-appslogopas)
- [ZeroCode (APPS/ZEROCODE.PAS)](#zerocode-appszerocodepas)
- [Zero Turbo Pascal (TURBO)](#zero-turbo-pascal-turbo)
- [Zero Turbo C++ (TC.PAS)](#zero-turbo-c-tcpas)
- [Boréal Pascal (BP.PAS)](#boréal-pascal-bppas)
  - [Télécharger des projets (nouveau, demande 239)](#télécharger-des-projets-nouveau-demande-239)
  - [Ctrl+F9 sous VirtualBox (demande 246)](#ctrlf9-sous-virtualbox-demande-246)
- [Zero QuickPascal (QP.PAS)](#zero-quickpascal-qppas)
- [Zero Turbo Debugger (TD.PAS)](#zero-turbo-debugger-tdpas)
- [ZeroConda (APPS/ZCONDA.PAS)](#zeroconda-appszcondapas)
- [Atelier de ressources (APPS/WORKSHOP.PAS)](#atelier-de-ressources-appsworkshoppas)
- [Perl Developer (APPS/PERLDEV.PAS) (nouveau, demande 220)](#perl-developer-appsperldevpas-nouveau-demande-220)
- [Python Developer (APPS/PYDEV.PAS) (nouveau, demande 226)](#python-developer-appspydevpas-nouveau-demande-226)
- [Zero Perl (PERL.PAS) et Zero CPAN (CPAN.PAS) (nouveau, demande 219)](#zero-perl-perlpas-et-zero-cpan-cpanpas-nouveau-demande-219)
  - [Débogueur (nouveau, demande 227)](#débogueur-nouveau-demande-227)
- [PHP Developer (APPS/PHPDEV.PAS) (nouveau, demande 251)](#php-developer-appsphpdevpas-nouveau-demande-251)

## Test de charge (APPS/PMETER.PAS)


Le dossier <b>Developer Kit</b> contient l'objet <b>Test de charge</b> (PMETER.EXE) : le portage sur Presentation Manager de <b>PMETER</b> (version 2.00) du dépôt <b>DEV-COOLS</b>, un outil de tests de charge et de mesure des performances dans l'esprit d'Apache JMeter. Le moteur est repris tel quel ; Winsock, WinInet, la libc, OpenSSL et l'unité Graph de l'original sont remplacés par les services d'OS2-Zero (TCPIP32.DLL, TLS32.DLL, DOSCALLS, PMWIN et PMGPI).

<ul>
	<li><b>Plan de test</b> (fichier .PMT en texte, ou .JMX d'Apache JMeter) : groupes d'unités (utilisateurs virtuels) ; échantillonneurs HTTP et HTTPS, TCP, DNS, fichier, programme, pause ; contrôleurs (transaction, boucle, Si, Tant que, une seule fois, simple) ; en-têtes, témoins, valeurs HTTP par défaut, variables, source CSV ; minuteries, assertions et extracteurs ; variables et fonctions écrites <code>${...}</code>.</li>
	<li><b>Résultats</b> : rapport de synthèse, rapport agrégé (médiane, centiles 90, 95 et 99), arbre de résultats (onglets Résultat, Requête et Réponse), six graphiques, fichier JTL (CSV de JMeter), rapport CSV, tableau de bord HTML avec APDEX.</li>
	<li><b>Fenêtre</b> (640 × 480, 16 couleurs) : l'arbre du plan à gauche, les propriétés de l'élément choisi à droite (champs, cases à cocher, listes de PM), la vue du récepteur en bas du panneau ; menus Fichier, Édition, Exécuter, Options et Aide ; menu contextuel de l'arbre.</li>
	<li><b>Le bureau reste libre</b> : le test tourne dans un fil créé par <code>DosCreateThread</code> ; le moteur (boucle d'événements sur le <code>select</code> de TCPIP32) cède le processeur au moins toutes les 20 ms, et la fenêtre relit son état toutes les 250 ms. Échap arrête le test.</li>
	<li><b>Limites d'OS2-Zero</b> : 48 unités au plus (TCPIP32 a 96 sockets pour tout le système) ; TLS32 ne gère qu'une connexion à la fois, de façon bloquante : les requêtes HTTPS passent l'une après l'autre, sans connexion persistante.</li>
	<li><code>PMETER /TEST plan.pmt</code> exécute un plan sans fenêtre et recopie le journal et le résumé sur COM1.</li>
</ul>

Essai dans QEMU : un plan de 8 unités virtuelles (transaction de trois pages, une page absente pour vérifier les assertions) contre un serveur HTTP de l'hôte.

<img width="640" height="480" alt="OS2-Zero : Test de charge, plan de test en arbre et propriétés" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PMETER.png" />
<img width="640" height="480" alt="OS2-Zero : Test de charge en cours, rapport agrégé" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PMETER_ESSAI.png" />
<img width="640" height="480" alt="OS2-Zero : Test de charge, rapport de synthèse" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PMETER_SYNTHESE.png" />
<img width="640" height="480" alt="OS2-Zero : Test de charge, graphique des temps de réponse" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PMETER_GRAPHIQUE.png" />

## Pascal Developer (PASDEV.PAS) et dossier Developer Kit


Le bureau a maintenant un dossier <b>Developer Kit</b> qui contient <b>Pascal Developer</b> (PASDEV.EXE), un environnement de développement intégré Pascal dans l'esprit de Borland Pascal, mais avec l'apparence d'OS/2 :

<img width="800" height="600" alt="OS/2-0 : le dossier Developer Kit du bureau et l'objet Pascal Developer" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DEVKIT.png" />

<img width="800" height="600" alt="OS/2-0 : Pascal Developer, source coloré et fenêtre Messages après la compilation" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PASDEV.png" />

<table>
	<tr><th>Fonction</th><th>Description</th></tr>
	<tr><td>Fenêtres MDI</td><td>Les sources s'ouvrent dans des fenêtres d'édition dessinées dans la zone de travail : barre de titre aux couleurs du système (glisser pour déplacer, double clic ou case de droite pour agrandir, case de gauche pour fermer), barres de défilement, coin de redimensionnement ; menu Fenêtre : Mosaïque, Cascade, Suivante (F6), Messages, Liste (Alt+0), Fermer tout.</td></tr>
	<tr><td>Coloration syntaxique</td><td>Mots réservés, directives <code>{$...}</code>, commentaires <code>{ }</code>, <code>(* *)</code> et <code>//</code> (même sur plusieurs lignes), chaînes et caractères <code>#nn</code>, nombres décimaux et hexadécimaux.</td></tr>
	<tr><td>Fichier, Édition, Recherche</td><td>Nouveau (Ctrl+N), Ouvrir (F3 : liste des répertoires et des sources), Enregistrer (F2), Enregistrer sous, Enregistrer tout, Fermer (Alt+F3), Quitter (Alt+X) ; Couper, Copier, Coller (presse-papiers de PM, touches CUA et Borland), Effacer, Tout sélectionner ; Rechercher (Ctrl+F), Occurrence suivante (Ctrl+L), Aller à la ligne (Ctrl+G), Ouvrir le fichier au curseur (Ctrl+Entrée, pour un <code>Uses</code> ou un <code>{$I}</code>).</td></tr>
	<tr><td>Compiler (Alt+F9), Make (F9)</td><td>Le source est enregistré puis compilé par <b>OS2PC.EXE</b>, le compilateur OS2PC compilé par lui-même pour OS/2-0 ; sa sortie standard est redirigée vers un fichier et ses messages (erreurs, avertissements avec leur numéro de ligne) vont dans la fenêtre <b>Messages</b> : un double clic va à la ligne en cause. Le compilateur tourne en arrière-plan (DosExecPgm asynchrone, fin attendue par un minuteur et DosWaitChild) : l'EDI et le bureau restent utilisables pendant la compilation. Une boîte <b>Compilation</b>, comme celle de Borland Pascal, montre le fichier principal, la destination, l'étape (lecture du source, déclarations, procédures et instructions, génération du code, écriture du .EXE), la ligne en cours sur le nombre de lignes, les erreurs, les avertissements, la durée et une barre de progression ; elle se ferme à la fin. Son bouton <b>Annuler</b> (ou Échap) arrête le compilateur (DosKillProcess) : la sortie déjà produite reste dans la fenêtre Messages et l'EDI est aussitôt prêt pour une nouvelle compilation. OS2PC publie sa progression avec l'option <code>-PRG</code> dans la mémoire partagée <code>\SHAREMEM\OS2PC.PRG</code> créée par Pascal Developer (aucune écriture sur disque).</td></tr>
	<tr><td>Destination</td><td>Menu Compiler : <b>OS/2 Presentation Manager</b> (par défaut, symbole <code>OS2PM</code>) ou <b>OS/2 Console</b> (symbole <code>OS2CONSOLE</code>).</td></tr>
	<tr><td>Cible (nouveau, demande 243)</td><td>Menu Compiler → <b>Cible...</b> : programme produit par OS2PC (OS/2 PE, OS/2 LX, Windows 32 bits, MS-DOS 16 bits, Linux ARM, Linux 32 et 64 bits, macOS 64 bits) ; la destination ne concerne que la cible OS/2 PE. Voir <a href="#pascal-developer--choix-de-la-cible-nouveau-demande-243">plus bas</a>.</td></tr>
	<tr><td>Exécuter (Ctrl+F9)</td><td>Compile si le source a changé, puis lance le programme : directement pour PM, dans une fenêtre OS/2 (pause à la fin) pour une console ; un programme compilé pour PM qui n'ouvre aucune fenêtre (ni WinInitialize ni WinCreateStdWindow : un simple WriteLn) est lui aussi lancé dans une fenêtre OS/2, sinon sa sortie ne serait visible nulle part ; Paramètres : arguments du programme.</td></tr>
	<tr><td>Information</td><td>Taille du code, des données, de la pile et du fichier .EXE, importations, lignes compilées, durée, avertissements et erreurs de la dernière compilation.</td></tr>
	<tr><td>Barre d'état et menu contextuel</td><td>Ligne et colonne du curseur, Insertion ou Refrappe (touche Ins), fichier modifié, destination ; bouton 2 de la souris (ou Maj+F10) : Couper, Copier, Coller, Effacer, Tout sélectionner, Ouvrir le fichier au curseur, Aller à la ligne, Compiler, Exécuter, Information.</td></tr>
</table>

F10 (menu) est une touche du système d'OS/2. Alt+F9 et Alt+F4, accélérateurs du système (réduire, fermer), sont pris par Pascal Developer pour Compiler et Jusqu'au retour, comme dans l'EDI de Free Pascal (voir plus bas) ; F9 est le Make. Deux exemples sont copiés sur le CD-ROM : <b>BONJOUR.PAS</b> (fenêtre de PM) et <b>HELLO.PAS</b> (console).

<b>Corrigé</b> : un programme console lancé par <b>Exécuter</b> (Ctrl+F9) disparaissait si vite qu'on croyait qu'il n'avait jamais été lancé. Pascal Developer demandait <code>CMD /C HELLO.EXE /C PAUSE</code>, mais <code>/C</code> prend tout le reste de la ligne comme une seule commande : « /C PAUSE » devenait un paramètre du programme et la fenêtre se fermait dès la fin du programme. Pascal Developer enchaîne maintenant les commandes avec <code>&amp;</code>, que CMD.EXE comprend (voir <a href="Commandes#commandes-enchaînées-de-cmdexe----et--nouveau">Commandes enchaînées de CMD.EXE</a>) : à la fin du programme, la fenêtre affiche « *** HELLO.EXE : programme terminé (code de retour 0) *** » avec le vrai code de retour (<code>Halt(n)</code> donne n), puis « Appuyez sur une touche pour fermer cette fenêtre... ». Une touche ferme la fenêtre et rend la main à Pascal Developer. Les paramètres d'exécution (menu Exécuter → Paramètres...) sont toujours passés au programme.

<img width="640" height="480" alt="OS2-Zero : Pascal Developer, HELLO.EXE exécuté en console ; la fenêtre affiche la fin du programme et son code de retour, puis attend une touche" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PASDEV_FIN.png" />


<b>Corrigé</b> : la compilation d'un source qui inclut un fichier absent (<code>{$I GEMCONST.PAS}</code>) ne finissait jamais (des milliers d'avertissements). Elle s'arrête maintenant sur une erreur « fichier include introuvable », à la ligne du <code>$I</code> (voir [OS2PC : fichier d'inclusion introuvable](Construction#os2pc--fichier-dinclusion-introuvable-compilation-sans-fin-corrigé)).

<img width="640" height="480" alt="Pascal Developer : fichier include introuvable, une seule erreur" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PASDEV_INCLUDE.png" />

<b>Corrigé</b> (accents des menus et des messages) : le menu s'appelait « Fenètre » parce que la fonction <code>Acc</code> de PASDEV.PAS traduisait <code>^e</code> en é, alors que l'accent circonflexe ê s'écrit <code>^x</code> (et è <code>^g</code>). Toutes les chaînes affichées ont été relues : « Fenêtre », « fenêtre(s) », « arrêter », « arrêté », « flèches », « Paramètres », « être » sont maintenant justes, et « Mosaïque » prend le ï (#139) au lieu d'un î.

<img width="640" height="480" alt="Pascal Developer : le menu Fenêtre, Mosaïque, Cascade, Suivante, Messages, Liste, Fermer tout" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PASDEV_MENU_FENETRE.png" />

<b>Nouveau</b> (menu Exécuter, comme l'EDI de Free Pascal) : Exécuter (Ctrl+F9), <b>Pas à pas</b> (F8), <b>Tracer</b> (F7), <b>Aller au curseur</b> (F4), <b>Jusqu'au retour</b> (Alt+F4), <b>Répertoire d'exécution...</b>, Paramètres... et <b>Réinitialiser le programme</b> (Ctrl+F2).

<img width="640" height="480" alt="Pascal Developer : le menu Exécuter, Exécuter, Pas à pas, Tracer, Aller au curseur, Jusqu'au retour, Répertoire d'exécution, Paramètres, Réinitialiser le programme" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PASDEV_MENU_EXECUTER.png" />

<ul>
<li><b>Répertoire d'exécution</b> : le répertoire de départ du programme lancé par Exécuter ou par le débogueur (vide : le répertoire courant de Pascal Developer). Le noyau copie le répertoire courant du parent à la création du processus : Pascal Developer s'y place le temps de lancer le programme, puis revient au sien. Ci-dessous, T1.EXE lancé avec le répertoire D:\ affiche « Répertoire courant : D:\ ».</li>
<li><b>Réinitialiser le programme</b> (Ctrl+F2) arrête le dernier programme lancé par Pascal Developer : programme de PM (sa fenêtre disparaît), programme en console (la session et sa fenêtre OS/2 se ferment) ou séance de débogage (le débogueur et le programme débogué). Les descendants du processus sont arrêtés aussi : <code>KrnTaskCtl 11</code> donne le parent d'un processus.</li>
<li><b>Pas à pas, Tracer, Aller au curseur, Jusqu'au retour</b> : OS2PC n'écrit pas d'informations de ligne dans les programmes ; un pas à pas ligne par ligne du source n'est donc pas possible, et Pascal Developer ne fait pas semblant. Ces commandes compilent le programme avec sa carte des procédures (<code>OS2PC -GD</code>, fichier .MAP) et l'ouvrent dans le vrai débogueur d'OS2-Zero, <a href="#os2-zero-debugger-appsos2dbgpas">OS2-Zero Debugger</a> (DosExecPgm EXEC_TRACE, KrnTaskCtl 60 à 70), où le pas à pas se fait <b>par instruction</b> (F7, F8, F4, Alt+F8 dans sa fenêtre, procédures nommées par la carte) :
<ul>
<li>Tracer (F7) et Pas à pas (F8) : le programme s'arrête au début de son corps (<code>Main</code>). Si une séance de débogage est déjà ouverte, la barre d'état renvoie à la fenêtre du débogueur.</li>
<li>Aller au curseur (F4) : le programme s'exécute jusqu'à l'<b>entrée de la procédure ou de la fonction</b> qui contient le curseur (pas jusqu'à la ligne) ; Pascal Developer trouve son nom en lisant le source (en-têtes Procedure/Function, sauf Forward et External, blocs Begin/Case/Record/Asm... End ; une procédure imbriquée s'appelle EXTERNE_INTERNE, comme dans la carte d'OS2PC). Curseur dans le corps du programme : arrêt au début de Main.</li>
<li>Jusqu'au retour (Alt+F4) : jusqu'à l'entrée de la procédure du curseur, puis jusqu'à son retour dans l'appelant.</li>
</ul>
Le débogueur reçoit les nouvelles options <code>/ARRET:NOM</code> et <code>/RETOUR</code> (voir OS2-Zero Debugger). Un programme en console débogué ainsi n'a pas de fenêtre de console : ses WriteLn ne s'affichent pas.</li>
</ul>

<img width="640" height="480" alt="Pascal Developer : T1.EXE lancé par Ctrl+F9 avec le répertoire d'exécution D:\ affiche Répertoire courant : D:\" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PASDEV_REPERTOIRE_EXEC.png" />

<img width="640" height="480" alt="Pascal Developer : F4 avec le curseur dans la fonction Carre ; OS2-Zero Debugger arrêté à l'entrée de CARRE, appelée par AFFICHE" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PASDEV_ALLER_CURSEUR.png" />

<img width="640" height="480" alt="Pascal Developer : Alt+F4 avec le curseur dans Affiche ; OS2-Zero Debugger arrêté dans Main juste après le call AFFICHE" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PASDEV_JUSQU_RETOUR.png" />

<b>Nouveau</b> (menu Compiler, comme l'EDI de Free Pascal) : <b>Compiler</b> (Alt+F9 : le source actif), <b>Make</b> (F9), <b>Construire</b>, <b>Fichier principal...</b>, <b>Effacer le fichier principal</b>, Information..., <b>Messages du compilateur</b> (F12 : la fenêtre Messages) et la destination (OS/2 Presentation Manager ou OS/2 Console).

<img width="640" height="480" alt="Pascal Developer : le menu Compiler, Compiler, Make, Construire, Fichier principal, Effacer le fichier principal, Information, Messages du compilateur, destination" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PASDEV_MENU_COMPILER.png" />

<ul>
<li><b>Fichier principal</b> : le programme que compilent Make et Construire et que lancent Exécuter et le débogueur, quel que soit le source actif (comme le « Primary file » de Free Pascal) ; son nom s'affiche dans la barre d'état devant la destination. <b>Effacer le fichier principal</b> revient au source actif.</li>
<li><b>Make</b> (F9) ne compile que si le programme n'est pas à jour : pas encore compilé, source modifié dans l'éditeur ou plus récent que le .EXE, autre destination. Sinon la fenêtre Messages dit « Make : C:\T1.EXE est à jour ». <b>Construire</b> compile toujours. Les programmes d'OS2PC tiennent dans un seul source (sans unités) : Make et Construire ne diffèrent que par ce test.</li>
<li>Exécuter (Ctrl+F9) utilise le même test : il ne recompile que si besoin.</li>
</ul>

<img width="640" height="480" alt="Pascal Developer : la boîte Fichier principal" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PASDEV_FICHIER_PRINCIPAL.png" />

<img width="640" height="480" alt="Pascal Developer : F9 (Make) sur un programme à jour ; la fenêtre Messages (F12) dit que T1.EXE est à jour" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PASDEV_MAKE.png" />

Un message trop long pour la barre d'état (écran de 640 points) recouvre maintenant les champs de la position jusqu'à la touche suivante.


<b>Corrigé (Ctrl+F9 qui ne faisait que compiler).</b> Exécuter (Ctrl+F9) compile d'abord le programme s'il a changé, puis le lance à la fin de la compilation. Une deuxième demande arrivée <i>pendant</i> la compilation annulait cette exécution, sans aucun message : un autre Exécuter (Ctrl+F9 répété, menu Exécuter → Exécuter), un Make (F9), un Compiler (Alt+F9) ou une commande du débogueur (F7, F8, F4). La compilation se terminait alors sur « Compilation réussie : NOM.EXE (... octets) », sans lancer le programme. Pendant une compilation, Exécuter garde maintenant l'exécution demandée (« Compilation en cours : le programme sera exécuté ensuite »). Make, Compiler et le débogueur ne l'annulent plus ; ils rappellent seulement que la compilation est en cours. Après un Compiler ou un Make, la fenêtre Messages (F12) le dit : « Le programme n'est pas exécuté (Compiler, Alt+F9, ou Make, F9) : Ctrl+F9 compile et exécute ».

<b>Dans VirtualBox</b>, le <b>Ctrl droit</b> est d'habitude la touche hôte de VirtualBox (« Right Ctrl » dans la barre d'état de la fenêtre de la machine) : VirtualBox le garde pour lui, et OS2-Zero ne reçoit que F9. F9 seul est <b>Make</b>, qui compile sans exécuter. Pour Exécuter, utiliser le <b>Ctrl gauche</b> + F9, ou le menu Exécuter → Exécuter.

<b>Corrigé (demande 155 : Ctrl+F9 tenu un peu longtemps).</b> Même avec le Ctrl gauche, Ctrl+F9 semblait encore ne faire que compiler dans VirtualBox, alors que le menu Exécuter → Exécuter fonctionnait. La barre d'état disait pourtant « Exécution de NOM.EXE (OS/2 Console) » : le programme était bien lancé, mais sa fenêtre se refermait aussitôt. Une touche tenue un peu longtemps se répète (sous VirtualBox, c'est l'hôte qui répète la touche). La répétition de F9 arrivait dans la fenêtre de la console à peine ouverte ; l'interpréteur de commandes la prenait pour la touche attendue par « Appuyez sur une touche pour fermer cette fenêtre... », et la fenêtre disparaissait avant qu'on la voie. Pascal Developer attend maintenant que F9 (et Entrée, pour le menu) soient relâchées, au plus 3 secondes, avant d'ouvrir la console. Les répétitions restent dans l'EDI, qui les ignore pendant cette attente.

Essayé dans OS2-Zero (QEMU) :
<ul>
<li>la deuxième frappe de Ctrl+F9 arrivée dans la console refermait bien la fenêtre (défaut reproduit) ;</li>
<li>avec la correction, Ctrl+F9 tenu 2,5 s : l'EDI attend, puis la console s'ouvre au relâchement et reste ouverte ;</li>
<li>Ctrl+F9 court, après une compilation : le programme est exécuté ;</li>
<li>le menu Exécuter → Exécuter fonctionne comme avant.</li>
</ul>

Essai dans QEMU : Ctrl+F9 sur <code>C:\PASCAL\02VARIAB.PAS</code> (console) et sur <code>C:\PASCAL\47PMDESS.PAS</code> (Presentation Manager) compile puis lance le programme ; un deuxième Ctrl+F9 sur un programme à jour le relance sans compiler. Dans QEMU, la compilation de ces exemples dure à peine une seconde, et l'Exécuter du menu est arrivé chaque fois après sa fin : la demande reçue pendant une compilation n'a pas pu être essayée.

<img width="640" height="480" alt="Pascal Developer : Ctrl+F9 compile puis lance l'exemple 47 (Dessin GPI)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PASDEV_CTRLF9.png" />

## Pascal Developer : choix de la cible (nouveau, demande 243)

<b>Nouveau (demande 243).</b> Le menu <b>Compiler</b> a une commande <b>Cible...</b> (au-dessus des deux destinations) qui ouvre une boîte grise à l'OS/2 : un groupe <b>Programme produit</b> de huit boutons radio, <b>OK</b>, <b>Annuler</b> et <b>Aide</b>. Sous le groupe, deux lignes disent comment Ctrl+F9 exécutera le programme de la cible choisie et quelle extension il aura ; le bouton Aide décrit chaque cible.

<table>
	<tr><th>Cible</th><th>Option d'OS2PC</th><th>Exécutable</th><th>Exécuter (Ctrl+F9)</th></tr>
	<tr><td>OS/2 PE 32 bits (défaut)</td><td><code>-COS2</code> (avec <code>-DOS2PM</code> ou <code>-DOS2CONSOLE</code> selon la destination)</td><td>.EXE</td><td>comme avant : sur le bureau (Presentation Manager) ou dans une fenêtre de console ; seule cible que suit le débogueur</td></tr>
	<tr><td>OS/2 LX</td><td><code>-COS2LX -DOS2CONSOLE</code></td><td>.EXE</td><td>fenêtre de console OS/2 ; tourne aussi sur un OS/2 d'origine (n'importe que DOSCALLS)</td></tr>
	<tr><td>Windows 32 bits</td><td><code>-CW32</code></td><td>.EXE</td><td>fenêtre de console OS/2 (le chargeur PE d'OS2-Zero lance le programme Windows)</td></tr>
	<tr><td>MS-DOS 16 bits</td><td><code>-CD</code></td><td>.EXE</td><td>proposée, mais refusée avec un message, comme dans <a href="#boréal-pascal-bppas">Boréal Pascal</a> : OS2PC.EXE d'OS2-Zero n'a pas le moteur DOS 16 bits de l'OS2PC hôte (il s'arrête sur « SYSTEM (unite integree) Erreur: UNIT attendu ») ; un programme produit par l'OS2PC hôte s'exécute, lui, dans la machine virtuelle DOS du noyau</td></tr>
	<tr><td>Linux ARM</td><td><code>-CARM</code></td><td>sans extension</td><td>pas d'exécution dans OS2-Zero : un message dit que le programme (ELF32 ARM) tourne sous Linux sur ARM (Raspberry Pi, <code>qemu-arm</code>)</td></tr>
	<tr><td>Linux 32 bits</td><td><code>-CLINUX32</code></td><td>sans extension</td><td>fenêtre de console OS/2 ; le noyau fait exécuter l'ELF par <a href="Compatibilité-et-virtualisation#programmes-linux-elf--couche-elfrun-nouveau">ELFRUN</a></td></tr>
	<tr><td>Linux 64 bits</td><td><code>-CLINUX64</code></td><td>sans extension</td><td>idem (ELF x86-64)</td></tr>
	<tr><td>macOS 64 bits</td><td><code>-CMACOS64</code> (demande 242)</td><td>sans extension</td><td>fenêtre de console OS/2 : <code>MACHORUN.EXE programme paramètres</code> (couche macOS, cherchée à côté de PASDEV.EXE puis dans C:\) ; si elle manque, un message le dit</td></tr>
</table>

La cible choisie est montrée à droite de la <b>barre d'état</b> (« OS/2 PM » ou « OS/2 Console » pour OS/2 PE, comme avant, sinon le nom de la cible), dans la boîte de compilation, la fenêtre Messages (« Compilation de ... -> C:\PASCAL\56LINUX (Linux 64 bits) ») et la boîte Information (taille du code et des données de l'ELF ou du Mach-O). Elle est gardée avec la destination dans <b>PASDEV.INI</b> (<code>Cible=</code>, <code>Destination=</code>), à côté de PASDEV.EXE, ou dans <code>D:\PASDEV.INI</code> quand ce répertoire est en lecture seule : Pascal Developer la retrouve au lancement suivant. Changer de cible fait recompiler le programme au Ctrl+F9 suivant. Pour une autre cible qu'OS/2 PE, les commandes du débogueur (Pas à pas, Tracer, Aller au curseur, Jusqu'au retour) et les deux destinations sont <b>grisées</b>, et F7, F8, F4 ou Alt+F4 expliquent pourquoi. Comme dans les Options de <a href="#c-developer-appscppdevpas">C++ Developer</a> (demande 237), la boîte coche elle-même un seul bouton à chaque clic : le groupe automatique de PMWIN ne décochait pas toujours le premier.

<table>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PASDEV_MENU_CIBLE.png" width="400" alt="Pascal Developer : menu Compiler avec Cible..."><br><i>Menu Compiler : Cible... au-dessus des destinations</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PASDEV_CIBLE.png" width="400" alt="Pascal Developer : boîte Cible, Linux 64 bits choisi"><br><i>Boîte Cible : huit boutons radio, un seul coché</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PASDEV_CIBLE_W32.png" width="400" alt="Ctrl+F9 : 01BONJOU compilé pour Windows 32 bits, exécuté dans une console"><br><i>Windows 32 bits : 01BONJOU.EXE exécuté par Ctrl+F9</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PASDEV_CIBLE_LINUX.png" width="400" alt="Ctrl+F9 : 56LINUX compilé pour Linux 64 bits, exécuté par ELFRUN"><br><i>Linux 64 bits : 56LINUX exécuté par ELFRUN</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PASDEV_CIBLE_MACOS.png" width="400" alt="Boîte Cible : macOS 64 bits choisi"><br><i>macOS 64 bits : exécuté par MACHORUN, sans extension</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PASDEV_MACOS_MACHORUN.png" width="400" alt="Programme macOS compilé ; MACHORUN.EXE absent du CD de cette version"><br><i>Mach-O compilé ; MACHORUN.EXE absent : message</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PASDEV_CIBLE_ARM.png" width="400" alt="Linux ARM : compilé, pas exécuté dans OS2-Zero"><br><i>Linux ARM : compilé (ELF32 ARM), pas exécuté ici</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PASDEV_CIBLE_DOS.png" width="400" alt="MS-DOS 16 bits : refusé avec un message, l'OS2PC hôte est nécessaire"><br><i>MS-DOS 16 bits : expliqué, sans lancer OS2PC</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PASDEV_DEBOGUEUR_GRISE.png" width="400" alt="Menu Exécuter : commandes du débogueur grisées pour la cible Linux 64 bits"><br><i>Cible Linux : commandes du débogueur grisées</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PASDEV_CIBLE_AIDE.png" width="400" alt="Bouton Aide de la boîte Cible"><br><i>Bouton Aide : chaque cible décrite</i></td>
	</tr>
</table>

Essais dans OS2-Zero (QEMU, CD de démonstration) : <code>C:\PASCAL\01BONJOU.PAS</code> compilé et exécuté par Ctrl+F9 pour OS/2 PE (console) et Windows 32 bits ; <code>C:\PASCAL\56LINUX.PAS</code> pour Linux 64 bits et Linux 32 bits (ELFRUN, branches <code>{$IFDEF LINUX64}</code> et <code>{$IFDEF LINUX32}</code>), OS/2 LX (branche <code>{$ELSE}</code>), Linux ARM (233 416 octets, la taille que donne l'OS2PC hôte ; message au lieu de l'exécution) et macOS 64 bits (319 584 octets ; MACHORUN.EXE n'étant pas encore sur le CD de cette version, le message qui le dit ; depuis la demande 240, MACHORUN.EXE est livré et exécute le programme) ; MS-DOS 16 bits refusé avec l'explication ; <code>46PMFENE.PAS</code> (OS/2 PE, Presentation Manager) ouvre toujours sa fenêtre. F7 avec la cible Linux 64 bits : message du débogueur. PASDEV quitté puis relancé : la cible OS/2 LX est relue de <code>C:\PASDEV.INI</code> (barre d'état « OS/2 LX »). Corrigé pendant l'essai : la boîte Cible passait derrière la fenêtre principale à la fermeture du message d'Aide (le message a maintenant la boîte Cible pour propriétaire).

## Pascal Developer : 55 exemples (IMAGE/PASCAL, C:\PASCAL)

<b>Nouveau.</b> Pascal Developer, l'EDI d'OS2PC, est livré avec <b>55 programmes d'exemple</b> pour apprendre le Pascal d'OS2-Zero : du premier <code>WriteLn</code> aux programmes Presentation Manager, en passant par les algorithmes classiques, les fichiers et les unités Dos, Crt, Strings, Graph et SANE. Ils sont dans <code>IMAGE/PASCAL</code> du dépôt, sur le CD dans <b>C:\PASCAL</b> (sur le disque dur après l'installation, comme les autres répertoires d'exemples). Chaque fichier (noms 8.3, numérotés dans l'ordre où les lire) commence par un commentaire dont la première ligne dit ce qu'il montre, suivie d'une explication ; le source lui-même est commenté.

<ul>
	<li><b>Fichier → Exemples...</b> (et <b>Aide → Exemples de programmes...</b>) ouvre la boîte « Exemples de Pascal Developer » : la liste des fichiers de C:\PASCAL avec leur description (la première ligne du commentaire), et la description complète de l'exemple choisi sous la liste. Entrée, double clic ou <b>Ouvrir</b> ouvre l'exemple dans l'éditeur ; il ne reste qu'à faire Alt+F9 (compiler) ou Ctrl+F9 (compiler et exécuter).</li>
	<li>Au démarrage sans fichier, Pascal Developer se place dans C:\PASCAL et la barre d'état le rappelle (« Exemples à essayer : menu Fichier, Exemples ») ; la boîte <b>Ouvrir</b> (F3) s'ouvre alors dans C:\PASCAL, et sa liste propose toujours une ligne <code>&lt;Exemples : C:\PASCAL\&gt;</code> pour y revenir. Ouvrir un exemple remplace la fenêtre NONAME1.PAS vide du démarrage, comme dans Borland Pascal.</li>
	<li>Les programmes en mode texte (console, Crt) s'exécutent dans la fenêtre de console de Pascal Developer, les programmes Graph dans leur fenêtre « NOM.EXE - Graph » de 640 × 480, les programmes PM dans leur propre fenêtre. Le répertoire C:\PASCAL est cherché, dans l'ordre, dans C:\, D:\, puis à côté de PASDEV.EXE.</li>
</ul>

<table>
	<thead>
		<tr><th>Fichier</th><th>Ce qu'il montre</th><th>Genre</th></tr>
	</thead>
	<tbody>
		<tr><td><b>01BONJOU.PAS</b></td><td>Bonjour le monde : le premier programme Pascal (WriteLn)</td><td>console</td></tr>
		<tr><td><b>02VARIAB.PAS</b></td><td>Variables et types simples (Integer, LongInt, Int64, Real, Char, Boolean, String) et SizeOf</td><td>console</td></tr>
		<tr><td><b>03CONST.PAS</b></td><td>Constantes, constantes typées et tableaux constants</td><td>console</td></tr>
		<tr><td><b>04ENTREE.PAS</b></td><td>Entrées et sorties : ReadLn, Write et formats d'affichage (:largeur:décimales)</td><td>console, saisie</td></tr>
		<tr><td><b>05OPERAT.PAS</b></td><td>Opérateurs : arithmétique, Div et Mod, logique, bits (And, Or, Xor, Shl, Shr, Not) et comparaisons</td><td>console</td></tr>
		<tr><td><b>06SICASE.PAS</b></td><td>Décisions : If ... Then ... Else et Case ... Of</td><td>console</td></tr>
		<tr><td><b>07BOUCLE.PAS</b></td><td>Boucles : For, While, Repeat, Break et Continue</td><td>console</td></tr>
		<tr><td><b>08PROCED.PAS</b></td><td>Procédures et fonctions : découper un programme en sous-programmes</td><td>console</td></tr>
		<tr><td><b>09PARVAR.PAS</b></td><td>Paramètres par valeur, par adresse (Var) et constants (Const)</td><td>console</td></tr>
		<tr><td><b>10RECURS.PAS</b></td><td>Récursivité : factorielle (Int64), puissance, chiffres et palindromes</td><td>console</td></tr>
		<tr><td><b>11HANOI.PAS</b></td><td>Tours de Hanoï : un problème résolu par la récursivité</td><td>console</td></tr>
		<tr><td><b>12TABLEA.PAS</b></td><td>Tableaux à une dimension (statistiques) et à deux (matrice)</td><td>console</td></tr>
		<tr><td><b>13CHAINE.PAS</b></td><td>Chaînes : Length, Copy, Pos, Insert, Delete, UpCase, Str et Val</td><td>console</td></tr>
		<tr><td><b>14ENREG.PAS</b></td><td>Enregistrements (Record) : champs, With, tableau de fiches</td><td>console</td></tr>
		<tr><td><b>15ENSEMB.PAS</b></td><td>Ensembles (Set Of) : appartenance, union, intersection, différence</td><td>console</td></tr>
		<tr><td><b>16ENUMER.PAS</b></td><td>Types énumérés et intervalles : Ord, Succ, Pred, Low, High</td><td>console</td></tr>
		<tr><td><b>17CARACT.PAS</b></td><td>Caractères : Ord, Chr, UpCase, table des codes (page 850) et chiffre de César</td><td>console</td></tr>
		<tr><td><b>18POINTE.PAS</b></td><td>Pointeurs : New, Dispose, ^, @, Nil, GetMem et FreeMem</td><td>console</td></tr>
		<tr><td><b>19LISTE.PAS</b></td><td>Listes chaînées : insérer, parcourir, chercher, inverser, libérer</td><td>console</td></tr>
		<tr><td><b>20PILE.PAS</b></td><td>Pile et file : parenthèses équilibrées et notation polonaise inverse</td><td>console</td></tr>
		<tr><td><b>21ARBRE.PAS</b></td><td>Arbre binaire de recherche : insérer, parcourir dans l'ordre, chercher</td><td>console</td></tr>
		<tr><td><b>22FTEXTE.PAS</b></td><td>Fichiers texte : Assign, Rewrite, Append, Reset, ReadLn, Eof et IOResult</td><td>console, fichiers</td></tr>
		<tr><td><b>23FTYPE.PAS</b></td><td>Fichiers typés (File Of) : accès direct avec Seek et FileSize</td><td>console, fichiers</td></tr>
		<tr><td><b>24BULLE.PAS</b></td><td>Tri à bulles et tri par insertion, avec le nombre de comparaisons</td><td>console</td></tr>
		<tr><td><b>25RAPIDE.PAS</b></td><td>Tri rapide (Quicksort) de 10 000 nombres et vérification</td><td>console</td></tr>
		<tr><td><b>26DICHOT.PAS</b></td><td>Recherche dichotomique (binaire) dans un tableau trié</td><td>console</td></tr>
		<tr><td><b>27CRIBLE.PAS</b></td><td>Nombres premiers : crible d'Ératosthène et décomposition en facteurs</td><td>console</td></tr>
		<tr><td><b>28PGCD.PAS</b></td><td>PGCD et PPCM par l'algorithme d'Euclide ; fractions simplifiées</td><td>console</td></tr>
		<tr><td><b>29FIBO.PAS</b></td><td>Suite de Fibonacci : itérative, récursive, mémorisée, et nombre d'or</td><td>console</td></tr>
		<tr><td><b>30BASES.PAS</b></td><td>Conversion de bases : binaire, octal, hexadécimal et base quelconque</td><td>console</td></tr>
		<tr><td><b>31REELS.PAS</b></td><td>Calcul en nombres réels : Sqrt, Sin, Cos, ArcTan, Ln, Exp, Round, Trunc, Frac</td><td>console</td></tr>
		<tr><td><b>32EQUAT.PAS</b></td><td>Équation du second degré et méthode de Newton</td><td>console</td></tr>
		<tr><td><b>33DATES.PAS</b></td><td>Date et heure avec l'unité Dos : GetDate, GetTime, jour de la semaine</td><td>console, Dos</td></tr>
		<tr><td><b>34REPERT.PAS</b></td><td>Lister un répertoire avec l'unité Dos : FindFirst, FindNext, DiskFree</td><td>console, Dos</td></tr>
		<tr><td><b>35COULEU.PAS</b></td><td>Unité Crt : couleurs du texte et du fond (TextColor, TextBackground, HighVideo)</td><td>Crt</td></tr>
		<tr><td><b>36FENETR.PAS</b></td><td>Unité Crt : GotoXY, WhereX, cadres, zones de couleur et barre de progression (Delay)</td><td>Crt</td></tr>
		<tr><td><b>37TOUCHE.PAS</b></td><td>Unité Crt : lire le clavier touche par touche (ReadKey, KeyPressed, flèches)</td><td>Crt, clavier</td></tr>
		<tr><td><b>38DEVINE.PAS</b></td><td>Jeu de devinettes : trouver un nombre secret (Random, ReadLn, couleurs)</td><td>Crt, saisie</td></tr>
		<tr><td><b>39VARIAN.PAS</b></td><td>Enregistrements à variantes : un Record dont les champs changent (Case dans un Record)</td><td>console</td></tr>
		<tr><td><b>40TRIFUS.PAS</b></td><td>Tri fusion : diviser pour régner, et comparaison des temps de tri (GetTime)</td><td>console</td></tr>
		<tr><td><b>41PCHAR.PAS</b></td><td>Unité Strings : chaînes terminées par un zéro (PChar, StrPCopy, StrCopy, StrEnd, StrComp...)</td><td>console</td></tr>
		<tr><td><b>42EXITVA.PAS</b></td><td>Exit(Valeur) : sortir d'une fonction en donnant son résultat</td><td>console</td></tr>
		<tr><td><b>43PROCVA.PAS</b></td><td>Types procédure : passer une fonction en paramètre (intégration de Simpson)</td><td>console</td></tr>
		<tr><td><b>44GRAPH.PAS</b></td><td>Unité Graph : lignes, cercles, ellipses, secteurs, remplissages, couleurs et texte</td><td>Graph</td></tr>
		<tr><td><b>45COURBE.PAS</b></td><td>Unité Graph : tracer des courbes y = f(x) avec axes et graduations</td><td>Graph</td></tr>
		<tr><td><b>46PMFENE.PAS</b></td><td>Presentation Manager : une fenêtre OS/2 native (WinCreateStdWindow, WM_PAINT, clics)</td><td>PM</td></tr>
		<tr><td><b>47PMDESS.PAS</b></td><td>Presentation Manager : dessiner avec GPI (lignes, boîtes, cercles, texte), clic pour ajouter</td><td>PM</td></tr>
		<tr><td><b>48DOSCAL.PAS</b></td><td>Appeler l'API d'OS/2 : DosBeep, DosGetDateTime, DosQuerySysInfo, DosSleep</td><td>console, API</td></tr>
		<tr><td><b>49SANE.PAS</b></td><td>Unité SANE : fonctions numériques d'Apple (Log2, XpwrY, Compound, Annuity...)</td><td>console</td></tr>
		<tr><td><b>50ANSIST.PAS</b></td><td>Chaînes longues : la directive {$H+} et le type AnsiString</td><td>console</td></tr>
		<tr><td><b>51MSGBOX.PAS</b></td><td>Presentation Manager : boîtes de message (WinMessageBox) ; le programme devine votre nombre</td><td>PM</td></tr>
		<tr><td><b>52MATRIC.PAS</b></td><td>Matrices : addition, produit, transposée, déterminant et système linéaire (Gauss)</td><td>console</td></tr>
		<tr><td><b>53VIE.PAS</b></td><td>Le jeu de la vie de Conway, animé dans la console avec l'unité Crt</td><td>Crt</td></tr>
		<tr><td><b>54PARAMS.PAS</b></td><td>Paramètres de la ligne de commande : ParamCount, ParamStr, Halt (Exécuter → Paramètres)</td><td>console</td></tr>
		<tr><td><b>55CALCUL.PAS</b></td><td>Calculatrice : analyser et évaluer une expression (descente récursive)</td><td>console, saisie</td></tr>
		<tr><td><b>56LINUX.PAS</b></td><td>Nouveau (demande 238) : programme pour Linux, cibles <code>-CLINUX32</code> et <code>-CLINUX64</code> d'OS2PC (symboles LINUX, LINUX64, unité Dos, code de sortie)</td><td>console, Linux</td></tr>
		<tr><td><b>57LNXCRT.PAS</b></td><td>Nouveau (demande 238) : unité Crt dans un programme pour Linux (séquences ANSI, ReadKey et touches spéciales)</td><td>Crt, Linux</td></tr>
		<tr><td><b>58MACOS.PAS</b></td><td>Nouveau (demande 242) : programme pour macOS, cible <code>-CMACOS64</code> d'OS2PC (symboles DARWIN, MACOS, MACOS64, fichier écrit, relu et effacé, FindFirst, code de sortie)</td><td>console, macOS</td></tr>
	</tbody>
</table>

<b>Nouveau (demande 238).</b> Deux exemples de plus, soit <b>57 programmes</b> : <code>56LINUX.PAS</code> et <code>57LNXCRT.PAS</code> montrent les nouvelles cibles Linux d'OS2PC (<code>OS2PC -CLINUX64 C:\PASCAL\56LINUX.PAS D:\L56</code>, puis <code>D:\L56 un deux</code> ; ou Compiler → Cible → Linux dans Boréal Pascal et Zero Turbo Pascal). Ils se compilent aussi pour OS/2 (branche <code>{$ELSE}</code>). Voir <a href="Construction#os2pc--cibles-linux-32-et-64-bits-nouveau-demande-238">OS2PC : cibles Linux 32 et 64 bits</a>.

<b>Nouveau (demande 242).</b> Un exemple de plus, soit <b>58 programmes</b> : <code>58MACOS.PAS</code> montre la cible macOS d'OS2PC (<code>OS2PC -CMACOS64 C:\PASCAL\58MACOS.PAS D:\M58</code>, puis <code>MACHORUN D:\M58 un deux</code> ; ou Compiler → Cible → macOS 64 bits dans Boréal Pascal, Zero Turbo Pascal et Pascal Developer). Il se compile aussi pour Linux et pour OS/2 (branches <code>{$ELSE}</code>). Voir <a href="Construction#os2pc--cible-macos-64-bits-nouveau-demande-242">OS2PC : cible macOS 64 bits</a>.

<b>Essais</b> : les 55 exemples se compilent par OS2PC sans erreur. Dans OS2-Zero (QEMU, CD de démonstration), 43 programmes console ont été exécutés depuis l'invite de commande (console série) avec la sortie attendue, ainsi que 44GRAPH et 45COURBE ; depuis Pascal Developer (Fichier → Exemples, puis Ctrl+F9) : 07BOUCLE, 04ENTREE (saisie), 55CALCUL (saisie), 54PARAMS (Exécuter → Paramètres <code>12 7 + 3.5 x</code>), les programmes Crt 35COULEU, 36FENETR, 37TOUCHE, 38DEVINE et 53VIE, les programmes Graph 44GRAPH et 45COURBE, et les programmes PM 46PMFENE, 47PMDESS et 51MSGBOX. Le .EXE s'écrit à côté du source (lors des essais : C:\PASCAL\07BOUCLE.EXE...) ; si le répertoire du source n'accepte pas l'écriture, Pascal Developer compile dans son répertoire de travail (D:\, le disque virtuel du CD de démonstration).

<b>Limites d'OS2PC</b> rencontrées en écrivant les exemples (les exemples les évitent) : <code>Not</code> appliqué à une constante entière (<code>Not 0</code>) donne un booléen au lieu de -1 (sur une variable, le résultat est juste) ; un tableau indicé par des caractères (<code>Array['A'..'C']</code>) avec un caractère littéral en indice (<code>H['B']</code>) provoque l'erreur 201 (avec une variable Char, il fonctionne) ; <code>WriteLn(A = B)</code> sur deux chaînes n'écrit rien (passer par une variable Boolean) ; <code>StrCat</code>, <code>StrPos</code> et <code>StrScan</code> de l'unité Strings reçoivent leurs deux paramètres inversés (<code>StrCopy(StrEnd(A), B)</code> remplace StrCat) ; les objets (<code>Object</code>) et les classes à méthodes déclarées hors du type sont refusés (« identificateur déjà déclaré ») ; <code>Window</code> de l'unité Crt ne limite que GotoXY, WhereX et WhereY (ClrScr et WriteLn gardent tout l'écran) ; pas de SysUtils (IntToStr...) ni de StringOfChar ; <code>Random(N)</code> est limité à 32 767.

<img width="640" height="480" alt="OS2-Zero : Pascal Developer, le menu Fichier avec Exemples..." src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PASDEV_MENU_FICHIER.png" />
<img width="640" height="480" alt="OS2-Zero : Pascal Developer, la boîte Exemples de C:\PASCAL avec la description de 07BOUCLE.PAS" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PASDEV_EXEMPLES.png" />
<img width="640" height="480" alt="OS2-Zero : Pascal Developer, 07BOUCLE.PAS compilé et exécuté par Ctrl+F9 dans la console" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PASDEV_EXEMPLE_EXEC.png" />
<img width="640" height="480" alt="OS2-Zero : Pascal Developer, l'exemple Crt 35COULEU (les 16 couleurs du texte et du fond)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PASDEV_EXEMPLE_CRT.png" />
<img width="640" height="480" alt="OS2-Zero : Pascal Developer, l'exemple Graph 44GRAPH dans sa fenêtre de 640 x 480" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PASDEV_EXEMPLE_GRAPH.png" />
<img width="640" height="480" alt="OS2-Zero : Pascal Developer, l'exemple Presentation Manager 47PMDESS (dessin GPI, cercles ajoutés par des clics)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PASDEV_EXEMPLE_PM.png" />

## Pascal Developer : Aide → Index, référence du langage (IMAGE/VIEW/PASCAL.IPF)

<b>Nouveau.</b> Le menu <b>Aide</b> de Pascal Developer ouvre maintenant un livre complet, <b>Référence du langage Pascal d'OS2-Zero</b> (PASCAL.INF), dans le visualiseur VIEW. C'est la documentation du langage compris par OS2PC, le compilateur avec lequel tout OS2-Zero est construit : de quoi écrire un programme pour OS2-Zero sans autre document.

<ul>
	<li><b>Menu Aide</b> : <b>Index</b> (le livre s'ouvre avec l'index alphabétique dans le volet de gauche : <code>VIEW PASCAL /INDEX</code>), <b>Sommaire</b> (table des matières), <b>Aide sur le mot</b> (Ctrl+F1 : la page du mot sous le curseur, par exemple WriteLn, Crt, Begin ou le R de <code>{$R-}</code> ; un mot inconnu affiche l'index avec un message), <b>Mots réservés</b>, puis Touches (F1) et À propos. Le menu contextuel de l'éditeur propose aussi « Aide sur &lt;mot&gt; ». PASCAL.INF et VIEW.EXE sont cherchés à côté de PASDEV.EXE, puis dans C:\ ; un message clair s'affiche si l'un manque.</li>
	<li><b>Le livre</b> (606 sujets, 925 entrées d'index) : introduction et premiers pas (structure d'un programme, compilation, Pascal Developer, particularités d'OS2PC), éléments du langage, <b>mots réservés</b> (une page-liste qui donne le rôle de chacun, puis une page par mot : rôle, syntaxe, remarques, exemple ; les 51 mots de Turbo Pascal plus Try, Except, Finally, Raise et Class), directives de déclaration (Absolute, External, Forward, Assembler...), <b>unités</b> et une page pour chacune de leurs <b>procédures et fonctions</b> (414 pages : System, Crt, Dos, Strings, Printer, Overlay, Objects, Graph, Graph3, MSGraph, SANE, Transcend ; WinDos et Turbo3 ont leur page d'unité), <b>types de données</b> (35, avec leur taille mesurée sous OS2-Zero), <b>constantes et variables</b> prédéfinies, directives de compilation, codes d'erreur, et <b>Appeler l'API d'OS/2</b> (External, paramètres 32 bits, DOSCALLS, un programme Presentation Manager minimal).</li>
	<li><b>Exemples vérifiés</b> : 62 des 63 exemples complets du livre se compilent par OS2PC (le 63e est un fragment voulu) et 44 ont été exécutés dans OS2-Zero avec la sortie annoncée.</li>
	<li><b>Limites d'OS2PC</b> trouvées en écrivant le livre et décrites à la page « Particularités d'OS2PC » : pas de méthodes d'objets, d'Overload ni d'unités écrites par l'utilisateur. Les autres limites relevées alors (<code>Exit(Valeur)</code>, routine passée en paramètre, <code>{$H+}</code>, NewStr, SANE, Graph, Graph3 et MSGraph) sont corrigées : voir le paragraphe « Corrigé » ci-dessous.</li>
	<li><b>VIEW</b> reçoit l'option <code>/INDEX</code> (voir [Commandes](Commandes)) ; la construction compile IMAGE/VIEW/PASCAL.IPF en PASCAL.INF par TOOLS/IPFC.PAS (BUILD.sh et BUILD.BAT), et l'installation le copie avec les autres .INF.</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : Pascal Developer, menu Aide (Index, Sommaire, Aide sur le mot Ctrl+F1, Mots réservés, Exemples de programmes)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PASDEV_MENU_AIDE.png" />
<img width="640" height="480" alt="OS2-Zero : Pascal Developer, Aide → Index : l'index alphabétique de la référence du langage" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PASDEV_INDEX.png" />
<img width="640" height="480" alt="OS2-Zero : Pascal Developer, Ctrl+F1 sur WriteLn : la page de la procédure" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PASDEV_AIDE_WRITELN.png" />

<b>Corrigé.</b> Les limites d'OS2PC que le livre décrivait sont corrigées dans le compilateur (détails : [Construction](Construction#os2pc--sane-exitvaleur-routines-en-paramètre-h-newstr-et-unités-graphiques-corrigé)) : <code>Exit(Valeur)</code> rend la valeur, une routine se passe en paramètre d'un type procédural, <code>{$H+}</code> fait de <code>String</code> une AnsiString, NewStr fonctionne, SANE rend des résultats justes (calculés au x87), et les unités <b>Graph</b>, <b>Graph3</b> et <b>MSGraph</b> ouvrent une fenêtre graphique de 640 × 480 en 16 couleurs (nouvelle bibliothèque W32GUI.DLL). Un programme graphique lancé par Pascal Developer (Exécuter) s'ouvre donc dans sa fenêtre « NOM.EXE - Graph ». Les pages correspondantes de PASCAL.INF (Particularités d'OS2PC, unités Graph, Graph3, MSGraph et SANE, Exit, types procéduraux, {$H}, NewStr) décrivent maintenant ce comportement.

<img width="640" height="480" alt="OS2-Zero : programme Uses Graph compilé par OS2PC, dans sa fenêtre W32GUI.DLL" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/OS2PC_GRAPH.png" />
<img width="640" height="480" alt="OS2-Zero : Pascal Developer, Aide → Mots réservés : la liste des mots et leur rôle" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PASDEV_MOTS_RESERVES.png" />
<img width="640" height="480" alt="OS2-Zero : référence du langage, page du mot réservé For" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PASDEV_AIDE_MOTRESERVE.png" />
<img width="640" height="480" alt="OS2-Zero : référence du langage, page de l'unité Crt" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PASDEV_AIDE_UNITE.png" />
<img width="640" height="480" alt="OS2-Zero : référence du langage, Sommaire" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PASDEV_AIDE_SOMMAIRE.png" />
<img width="640" height="480" alt="OS2-Zero : le programme Presentation Manager minimal du livre, compilé et exécuté" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/EXEMPLE_PM_MINIMAL.png" />

<b>Essais dans QEMU</b> : Aide → Index puis une entrée (LongInt, Append) ; Ctrl+F1 sur WriteLn, Crt, Begin, <code>$R</code> et sur un mot inconnu (l'index s'affiche avec le message) ; Mots réservés puis le lien For ; Sommaire ; recherche Ctrl+S « DosError » ; le programme PM minimal du livre s'ouvre et se ferme par Alt+F4. Non essayé : le message « PASCAL.INF introuvable » (le CD d'essai est en lecture seule).

## Référence des API d'OS2-Zero (IMAGE/VIEW/APIREF.IPF)

<img width="640" height="480" alt="Référence des API d'OS2-Zero ouverte dans VIEW : page d'introduction et table des matières des DLL" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/APIREF.png" />

**Nouveau** : le dossier Developer Kit contient l'objet **Référence des API**, un livre en ligne (**APIREF.INF**, ouvert par VIEW) qui décrit chacune des bibliothèques (DLL), des familles de pilotes et des systèmes de fichiers d'OS2-Zero, et **chacune des fonctions qu'ils exportent** : 59 pages de bibliothèques et 3 007 pages de fonctions (3 162 sujets, 3 782 entrées d'index, environ 1,9 Mo). Les pages ont été écrites d'après le code source de chaque DLL (`DLL/*.PAS`) et du noyau (`KERNEL/OS2KRNL.PAS`) : elles documentent ce que fait vraiment OS2-Zero, et une fonction qui n'est qu'un bouchon (qui rend 0 ou une erreur sans rien faire) le dit.

Pour chaque fonction, la page donne :

<ul>
<li>la <b>déclaration Pascal</b> telle qu'un programme d'OS2-Zero l'écrit pour OS2PC (<code>Function DosOpen(...) : LongInt; External 'DOSCALLS';</code>, paramètres de 32 bits, importation par nom) ;</li>
<li>les <b>paramètres</b> et la <b>valeur rendue</b> ;</li>
<li>la <b>description</b>, puis <b>Dans OS2-Zero</b> : ce que fait l'implantation, ses limites, les codes d'erreur ;</li>
<li>pour les fonctions d'usage courant, un ou deux <b>exemples</b> ;</li>
<li>des liens <b>Voir aussi</b> vers les fonctions voisines.</li>
</ul>

La page de chaque DLL présente son rôle, la façon de l'importer, ses limites, et la liste de toutes ses fonctions par thème. Le livre couvre : DOSCALLS.DLL et le noyau (exports Win32, <code>Krn*</code> et <code>FSH_*</code> sous le nom DOSCALLS.DLL), API16, SESMGR, OS2SM, QUECALLS, NAMPIPES, MSG, NLS, MONCALLS, RMINFO, FKA, PMWIN, PMGPI, PMMERGE, PMSHAPI, PMDRAG, PMWP, PMCTLS, PMPIC, HELPMGR, PMSPL, SPOOLCP, VIOCALLS, KBDCALLS, MOUCALLS, PMVIOP, LIBUNI, W32GUI, les polices à double octet (DBCSCHS, DBCSJPN, DBCSKOR), ISCII, OPENGL, TCPIP32, TLS32, les pilotes réseau (interface <code>NETREQUEST</code> : E1000, ENA, PCNET, XENNET), les systèmes de fichiers installables (interface FSD : HPFS.IFS, FAT32.IFS, NTFS.IFS, SMB.IFS, VBOXSF.IFS), GAMEPAD, GAMERS, GAMENET, CAMERA, MDM et les pilotes de cartes son (SBAUDIO, ESAUDIO, ICHAUDIO), VBOXGST et VMWTOOLS.

Pages générales en tête du livre : **Appeler une API** (directive <code>External</code>, convention d'appel, importation par nom, chargement des DLL, <code>DosLoadModule</code>), **Types et handles** (HWND, HPS, PSZ, POINTL, RECTL, QMSG... tous de 32 bits), **Codes d'erreur** (tableau des codes rendus par le noyau et DOSCALLS), **Programme PM minimal** (un programme Presentation Manager complet, qui se compile tel quel avec OS2PC) et **Liste des DLL**.

<img width="640" height="480" alt="Objet Référence des API dans le dossier Developer Kit" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/APIREF_DEVKIT.png" />

Utilisation : double clic sur l'objet du Developer Kit (ou `VIEW APIREF`) ; `VIEW APIREF DosOpen` ouvre directement la page d'une fonction ; l'onglet Index (ou `VIEW APIREF /INDEX`) liste toutes les fonctions par ordre alphabétique, et Services → Rechercher trouve un mot dans tout le livre.

<img width="640" height="480" alt="VIEW APIREF DosOpen : page de la fonction DosOpen (syntaxe, paramètres)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/APIREF_DOSOPEN.png" />
<img width="640" height="480" alt="Page Programme PM minimal : programme Presentation Manager complet" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/APIREF_PM.png" />

Le livre est compilé à la construction par IPFC (`IMAGE/VIEW/APIREF.IPF` → `APIREF.INF`, une ligne dans `KERNEL/BUILD.sh` et `KERNEL/BUILD.BAT`) ; la taille maximale d'une source d'IPFC passe de 4 à 8 millions d'octets pour lui. VIEW n'affiche pas plus de 250 liens par page : la liste des fonctions de PMGPI.DLL est donc coupée en deux pages. Essayé dans OS2-Zero (QEMU) : l'objet du Developer Kit ouvre le livre, `VIEW APIREF DosOpen` ouvre la page de DosOpen, et le programme de la page Programme PM minimal, compilé par OS2PC, ouvre bien sa fenêtre « Bonjour, OS2-Zero ! ».

## Télécharger le code source d'OS2-Zero (GETSRC.PAS)


Le dossier <b>Developer Kit</b> contient aussi <b>Télécharger le code source d'OS2-Zero</b> (GETSRC.EXE) : une boîte de dialogue qui copie le code source actuel d'OS/2-0 depuis GitHub (dépôt <code>gladir/OS2-0</code>, branche par défaut) dans le dossier <b>C:\SOURCE\OS2-0\</b>. Seuls les fichiers du projet sont copiés : ni l'historique ni les données de Git (pas de dossier <code>.git</code>). À la fin, l'<b>Explorateur OS2-Zero</b> s'ouvre sur le dossier.

<img width="640" height="480" alt="OS/2-0 : Télécharger le code source d'OS2-Zero, téléchargement en cours (fichier, pourcentage, vitesse, temps restant)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/GETSRC.png" />
<img width="640" height="480" alt="OS/2-0 : le code source copié, ouvert dans l'Explorateur OS2-Zero" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/GETSRC_FIN.png" />

<table>
	<tr><th>Fonction</th><th>Description</th></tr>
	<tr><td>Télécharger</td><td>La liste des fichiers vient de l'API de GitHub (arbre complet de la branche, <code>api.github.com</code>) ; chaque fichier est ensuite téléchargé de <code>raw.githubusercontent.com</code> en <b>https://</b> par TLS32.DLL, sur une seule connexion gardée ouverte d'un fichier à l'autre (HTTP/1.1), et les dossiers sont créés au besoin. Les noms et chemins sont ceux du dépôt.</td></tr>
	<tr><td>Mettre à jour</td><td>La liste <code>C:\SOURCE\OS2-0.LST</code> garde l'empreinte SHA-1 de Git et la taille de chaque fichier copié : seuls les fichiers nouveaux ou modifiés sont téléchargés, ceux qui ont été retirés du dépôt sont effacés. La liste est enregistrée en cours de route : après une coupure, Mettre à jour reprend où le téléchargement s'est arrêté.</td></tr>
	<tr><td>Annuler</td><td>Interrompt le téléchargement (le fichier en cours est effacé) ; une fois terminé, le bouton devient Fermer.</td></tr>
	<tr><td>Progression</td><td>Barre de progression avec pourcentage, nom du fichier en cours, nombre de fichiers et d'octets copiés, vitesse et temps restant ; le travail se fait dans un fil d'exécution à part, la fenêtre reste active.</td></tr>
	<tr><td>Images du CD-ROM</td><td>Les fichiers <code>IMAGE\*.ISO</code> (une soixantaine de Mo) ne sont copiés que si la case est cochée.</td></tr>
	<tr><td>Contrôles</td><td>Espace libre vérifié avant de commencer ; erreurs expliquées (réseau, disque, message de GitHub). L'API de GitHub permet 60 demandes par heure et par adresse sans jeton (deux par téléchargement) ; <code>SET GITHUB_TOKEN=...</code> permet d'en faire davantage. Proxy : <code>SET HTTP_PROXY=hôte:port</code>.</td></tr>
</table>

Essayé sous QEMU avec le vrai dépôt : 343 fichiers (25 Mo) copiés de raw.githubusercontent.com, puis Mettre à jour (aucun fichier à copier). La régression utilise un faux GitHub local en https:// (liste, fichiers, puis un fichier modifié, un ajouté et un retiré). Paramètres d'essai : <code>/DEST:dossier</code>, <code>/API:</code> et <code>/RAW:</code> (serveurs), <code>/AUTO</code>, <code>/UPDATE</code>, <code>/ISO</code>, <code>/NOEXPLORER</code>.

<img width="800" height="600" alt="OS/2-0 : Pascal Developer, boîte Information (taille du code et des données du programme compilé)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PASDEV_INFO.png" />

La boîte <b>À propos</b> montre Blaise Pascal écrivant OS/2 à la plume (image de 144 x 176 pels en 16 couleurs, tramée, rangée par rangée dans le source) :

<img width="800" height="600" alt="OS/2-0 : Pascal Developer, boîte À propos (Blaise Pascal écrivant OS/2)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PASDEV_APROPOS.png" />

<b>Constantes chaîne jointes</b> : <code>Const C = 'abc' + 'def';</code> ne gardait que le premier morceau (<code>'abc'</code>) ; le reste de l'expression était sauté jusqu'au point-virgule. OS2PC joint maintenant, comme Turbo Pascal, les littéraux, les caractères (<code>#13#10</code>, <code>^M</code>) et les constantes chaîne ou caractère déjà déclarées (<code>B = A + '-' + #13#10;</code>, <code>'P' + 'Q'</code>) ; un nom de constante chaîne seul (<code>B = A;</code>) garde sa valeur chaîne (il valait 0). Compilés avec l'ancien et le nouveau compilateur, 209 des 211 programmes du dépôt donnent des fichiers identiques octet pour octet ; les deux autres avaient ce défaut : la coloration de Pascal Developer ne voyait pas la seconde moitié des mots-clés (<code>FOR</code>, <code>FUNCTION</code>, <code>IF</code>, <code>THEN</code>, <code>WHILE</code>…) et Acrodoc ne reconnaissait pas la seconde ligne des opérateurs PostScript (<code>and</code>, <code>eq</code>, <code>dup</code>, <code>exch</code>…).

Pour que OS2PC se compile lui-même et produise un OS2PC.EXE qui fonctionne sous OS/2-0, le compilateur a été corrigé : grandes tables allouées au démarrage (DosAllocMem), variables globales d'un type alias de <code>String</code>, <code>Pos</code> sur des chaînes Pascal (<code>Pos(#0, S)</code>), procédures imbriquées appelées par une procédure sœur (lien statique), variables portant le nom d'une fonction prédéfinie (<code>Mem</code>), <code>Move</code> avec recouvrement, procédure du programme prioritaire sur une prédéfinie du même nom (<code>InsLine</code> de Crt), caractère <code>#0</code> conservé par le lexeur. OS2PC.EXE produit les mêmes fichiers, octet pour octet, que le compilateur construit par Free Pascal (HELLO, TREE, KLONDIKE, BONJOUR, et PASDEV lui-même). OS2PC écrit le fichier .EXE par un tampon de 64 Ko : il l'écrivait octet par octet, et sous OS/2-0 chaque écriture devenait un DosWrite puis une écriture de secteur du disque (HPFS.IFS) ; compiler BONJOUR.PAS sur le disque dur faisait plus de 60 millions d'accès au contrôleur IDE et 817 000 lectures de l'horloge (sous VirtualBox au-dessus de Hyper-V, autant de sorties de la machine virtuelle : la compilation semblait figée), contre 2,2 millions (surtout le chargement d'OS2PC.EXE) et 45 maintenant ; les fichiers produits sont identiques octet pour octet. Ses tables n'ont <b>aucune taille maximale</b> : elles commencent petites et grandissent à la demande, tant qu'il reste de la mémoire (jetons, symboles, types, champs de record, procédures, données, constantes typées, commutateurs <code>{$I}</code> et <code>{$R}</code>, code machine, étiquettes, adresses à corriger, importations, exportations, relocalisations). Les tables d'enregistrements sont des tableaux de pointeurs vers des fiches allouées par blocs et jamais déplacées : seul le tableau des pointeurs grandit, si bien qu'une affectation comme <code>TypeTab^[T]^.Base := ParseType(...)</code> reste juste même si la fonction appelée ajoute des types (le code produit par OS2PC calcule l'adresse de gauche avant l'appel), et qu'aucun grand bloc contigu n'est nécessaire. Avant, OS2PC.EXE réservait environ 40 Mo au départ et avait des limites fixes (4 096 symboles, 384 types, 64 champs par record, 512 Ko de code, 8 192 étiquettes, 16 384 adresses à corriger…), au-delà desquelles certaines entrées étaient ignorées sans erreur. Maintenant, 64 Mo suffisent pour compiler PASDEV.PAS (4 000 lignes) dans OS/2-0, et un programme d'essai de 15 700 lignes (337 000 jetons, 6 600 symboles, plus de 700 types, un record de 100 champs, 1,6 Mo de code) se compile avec 256 Mo ; le compilateur construit par Free Pascal produit, pour tous les programmes du système, les mêmes fichiers octet pour octet qu'avant. Deux défauts faisaient échouer la compilation, dans OS/2-0, de programmes ordinaires (dès que la table des procédures dépassait 64 entrées, ou dès la 17e fonction externe), par exemple 421.PAS téléchargé par « Télécharger le code source d'OS2-Zero » : la compilation semblait ne jamais finir, ou finissait sur une fausse erreur « identificateur déjà déclaré ». D'abord, les petits blocs de <code>GetMem</code> et <code>New</code> de tous les programmes venaient du tas du noyau (quelques Mo partagés par tout le système), qu'OS2PC.EXE épuisait : <code>GetMem</code> rendait alors <code>Nil</code> sans erreur. Chaque processus prend maintenant au plus 256 Ko du tas du noyau ; ses autres petits blocs viennent de ses propres arènes, de la mémoire physique au-delà de 16 Mo (comme les grands blocs), découpées comme le tas du noyau et rendues à la fin du processus. Ensuite, OS2PC agrandissait ses tables de chaînes (<code>String[63]</code>, 64 octets avec Free Pascal) avec une taille d'élément écrite en dur (64), alors que le code produit par OS2PC donne 256 octets à toute chaîne courte : OS2PC.EXE écrivait au-delà de ces tables à partir de la 17e fonction externe. Les tailles s'écrivent maintenant <code>SizeOf(TProcStr)</code>, et OS2PC.EXE compile 421.PAS et FREECELL.PAS en des fichiers identiques, octet pour octet, à ceux du compilateur construit par Free Pascal.

## OS2-Zero Debugger (APPS/OS2DBG.PAS)


Le dossier <b>Developer Kit</b> contient <b>OS2-Zero Debugger</b> (OS2DBG.EXE), un débogueur des programmes d'OS/2-0 dans l'esprit de la fenêtre CPU de Turbo Debugger, mais avec l'interface graphique d'OS/2 : fenêtre de Presentation Manager à bordure de taille, barre de menus (Fichier, Exécution, Points d'arrêt, Données, Aide), barre d'outils de boutons de PM, barre d'état, boîtes Ouvrir et Aller à l'adresse de PM, et quatre volets à barre de défilement de PM dont l'en-tête actif prend la couleur d'une barre de titre.

<img width="640" height="480" alt="OS/2-0 : le dossier Developer Kit et l'objet OS2-Zero Debugger" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DEVKIT_DEBUGGER.png" />

<img width="640" height="480" alt="OS2-Zero Debugger : point d'arrêt sur CLIENTPROC du Bloc-notes (désassemblage coloré, registres, mémoire, pile)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/OS2DBG.png" />

<table>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/OS2DBG_RETOUR.png" width="400" alt="OS2-Zero Debugger : jusqu'au retour dans PMWIN"><br><i>Alt+F8 : retour de CLIENTPROC dans PMWIN.DLL (point d'arrêt matériel)</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/OS2DBG_EXCEPTION.png" width="400" alt="OS2-Zero Debugger : exception"><br><i>Exception (division par zéro) vue avant la fin du programme</i></td>
	</tr>
</table>

<table>
	<tr><th>Volet</th><th>Contenu</th></tr>
	<tr><td>Code</td><td>Désassemblage x86 32 bits en syntaxe Intel (instructions générales, système et du coprocesseur), colonnes adresse, octets et instruction ; <b>coloration syntaxique</b> : instructions en bleu, sauts, appels et retours en rouge foncé, registres en magenta, nombres en vert, symboles en brun, mots clés (<code>dword ptr</code>, <code>rep</code>, <code>offset</code>) en gris ; étiquettes des procédures ; ligne d'EIP surlignée en jaune avec une flèche ; points d'arrêt en rouge avec une pastille ; à la ligne d'EIP, un saut conditionnel indique « saut effectué ↑/↓ » ou « pas de saut » d'après EFLAGS ; destination d'un saut ou d'un appel nommée en commentaire.</td></tr>
	<tr><td>Registres</td><td>EAX à EIP, EFLAGS, CS, DS, ES, FS (et CR2 après un défaut de page), drapeaux c z s o p a i d t ; une valeur changée par le dernier pas ou la dernière exécution est en rouge. Entrée ou double clic : modifier le registre (boîte de saisie de PM) ; Espace ou double clic sur un drapeau : l'inverser.</td></tr>
	<tr><td>Mémoire</td><td>16 octets par ligne (8 dans une fenêtre étroite) en hexadécimal et en ASCII, à partir de la section de données du programme ; les octets changés depuis la dernière reprise sont en rouge.</td></tr>
	<tr><td>Pile</td><td>Doubles mots à partir d'ESP (ligne jaune), ESP et EBP marqués ; une adresse de retour est nommée (<code>CLIENTPROC+1Ah</code>, ou le nom d'une fonction exportée d'une DLL). Entrée ou double clic : montrer la valeur dans le volet Code ou Mémoire.</td></tr>
</table>

<table>
	<tr><th>Commande</th><th>Touche</th><th>Effet</th></tr>
	<tr><td>Ouvrir un programme</td><td>Ctrl+O</td><td>Lance le programme sous le débogueur (DosExecPgm, EXEC_TRACE) ; il s'arrête à son point d'entrée. <code>OS2DBG programme [arguments]</code> le fait au démarrage ; Fichier → Arguments change les arguments.</td></tr>
	<tr><td>Exécuter</td><td>F9</td><td>Jusqu'au prochain point d'arrêt, à une exception ou à la fin du programme</td></tr>
	<tr><td>Pas à pas (entrer)</td><td>F7</td><td>Une instruction (drapeau TF), en entrant dans les appels, y compris dans les DLL</td></tr>
	<tr><td>Pas (sauter les appels)</td><td>F8</td><td>Saute <code>call</code>, <code>int</code>, <code>loop</code> et les instructions <code>rep</code></td></tr>
	<tr><td>Jusqu'au curseur</td><td>F4</td><td>Jusqu'à la ligne choisie</td></tr>
	<tr><td>Jusqu'au retour</td><td>Alt+F8</td><td>Jusqu'à l'adresse de retour de la procédure (cadre EBP)</td></tr>
	<tr><td>Pause</td><td>F12</td><td>Arrête le programme qui s'exécute</td></tr>
	<tr><td>Point d'arrêt</td><td>F2, clic dans la marge, double clic</td><td>Pose ou retire un point d'arrêt (INT 3) ; liste et suppression de tous par le menu Points d'arrêt</td></tr>
	<tr><td>Redémarrer, Terminer</td><td>Ctrl+F2, Alt+F2</td><td>Relance le programme (les points d'arrêt sont gardés) ou le termine</td></tr>
	<tr><td>Aller à l'adresse</td><td>Ctrl+G</td><td>Dans le volet actif : adresse hexadécimale, registre, symbole (<code>CLIENTPROC</code>, <code>WinGetMsg</code>), avec + et -</td></tr>
	<tr><td>Origine</td><td>Ctrl+E</td><td>Revient à EIP</td></tr>
	<tr><td>Volet suivant</td><td>Tab, Maj+Tab</td><td>Code, Registres, Mémoire, Pile</td></tr>
</table>

Les <b>symboles</b> viennent de la table des importations du programme (les appels <code>call dword ptr [PMWIN.WinGetMsg]</code> et les fonctions des DLL où l'on entre en pas à pas), de la table des exportations de chaque DLL utilisée (lue en mémoire) et de la carte <code>.MAP</code> du programme, si elle est à côté de lui : <code>OS2PC -GD PROG.PAS</code> la produit (procédures et fonctions). Une exception du programme (division par zéro, protection générale, défaut de page…) est montrée avant la fin du programme, avec son nom et l'instruction fautive ; reprendre l'exécution le termine.

Le <b>noyau</b> donne au débogueur ce qu'il faut (<code>KrnTaskCtl</code> 60 à 70, que DOSCALLS appelle pour <code>DosExecPgm</code> avec <code>EXEC_TRACE</code> ou <code>EXEC_ASYNCRESULTDB</code>) : le programme lancé est suivi en pas à pas (drapeau TF) jusqu'à son point d'entrée, où sa tâche est mise à l'arrêt (nouvel état de tâche que l'ordonnanceur saute) ; INT 1 et INT 3 d'un programme débogué arrêtent sa tâche au lieu de le terminer, et une exception le garde arrêté jusqu'à ce que le débogueur le laisse finir. Le débogueur lit l'état, les registres du cadre d'interruption (avec ou sans code d'erreur), lit et écrit la mémoire du programme (sa fenêtre de 4 Mo est projetée le temps de la copie), le modifie, le reprend en pas à pas ou non, l'arrête (TF posé dans les drapeaux sauvés de ses tâches) et le termine ; le programme débogué meurt avec son débogueur. Les DLL étant partagées par tous les processus, un arrêt temporaire dans une DLL (F4, F8 ou Alt+F8 vers PMWIN) n'écrit pas INT 3 dans leur code, ce qui tuerait les autres programmes : c'est un <b>point d'arrêt matériel</b> (DR0, DR7) que le noyau charge seulement quand il passe au programme débogué, et qu'il retire quand il est atteint (DR6).

<b>Nouveau</b> : <code>KrnTaskCtl</code> 71 et 72 lisent et écrivent l'état du coprocesseur x87 (zone <code>FNSAVE</code> de 108 octets) du fil arrêté ; ils servent la fenêtre Coprocesseur de <a href="#zero-turbo-debugger-tdpas">Zero Turbo Debugger</a> (voir [Amorce et noyau](Amorce-et-noyau#débogage--état-du-coprocesseur-dun-programme-arrêté-nouveau)).

Écrire le débogueur a montré qu'un nom de variable identique à une constante prédéfinie d'OS2PC (<code>MONO</code> de l'unité Graph) est pris pour la constante : la variable s'appelle autrement.

<b>Nouveau</b> (options pour Pascal Developer) : <code>OS2DBG /ARRET:NOM programme [arguments]</code> exécute le programme depuis son point d'entrée jusqu'à l'entrée du symbole NOM (une procédure de la carte .MAP d'OS2PC, ou <code>Main</code> : le début du corps du programme Pascal), avec un point d'arrêt temporaire comme F4 ; <code>/RETOUR</code> continue ensuite jusqu'au retour de cette procédure dans l'appelant (comme Alt+F8). Un symbole introuvable (programme compilé sans <code>-GD</code>) laisse le programme arrêté à son point d'entrée, avec un message dans la barre d'état. Ce sont les commandes Tracer, Pas à pas, Aller au curseur et Jusqu'au retour du menu Exécuter de <a href="#pascal-developer-pasdevpas-et-dossier-developer-kit">Pascal Developer</a>.

<b>Corrigé</b> (<code>/ARRET:Main</code> échouait toujours) : le corps d'un programme d'OS2PC commence à son point d'entrée, si bien que le symbole <code>Main</code> de la carte .MAP (<code>_TPF_Main</code>) a la même adresse que le symbole <code>MODULE.Entry</code> ajouté par le débogueur. Le tri des symboles ne garde qu'un nom par adresse et écartait parfois <code>Main</code> : <code>/ARRET:Main</code> (le menu Exécuter de Pascal Developer au début du programme) s'arrêtait alors avec « symbole introuvable : Main ». Les noms écartés sont maintenant gardés comme alias que la recherche par nom (<code>/ARRET:</code>, Ctrl+G) consulte aussi, et le nom de la carte est préféré à <code>MODULE.Entry</code> dans l'affichage (étiquette <code>Main:</code> dans le code, <code>Main+41h</code> dans la pile).

Essai dans QEMU avec un petit programme compilé par <code>OS2PC -GD</code> (procédure <code>Carre</code> appelée par le programme) : <code>OS2DBG /ARRET:Main T.EXE</code> s'arrête à 00401033 (Main), « Arrêté : Point d'entrée du programme à 00401033 (Main) », sans message d'erreur ; <code>OS2DBG /ARRET:Carre T.EXE</code> s'arrête toujours à l'entrée de CARRE, avec <code>Main+41h</code> comme adresse de retour dans la pile.

<img width="640" height="480" alt="OS2-Zero Debugger : /ARRET:Main arrêté au début du programme (Main)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/OS2DBG_MAIN.png" />

<b>Nouveau</b> (noyau) : <code>KrnTaskCtl</code> 71 lit l'état du coprocesseur (108 octets de FNSAVE) du fil arrêté ; il sert à la fenêtre 8087 de <a href="#zero-codeview-cvpas">Zero CodeView</a>, qui reprend le mécanisme de débogage d'OS2-Zero Debugger dans une interface en mode texte (voir <a href="Amorce-et-noyau#débogage-des-programmes--krntaskctl-60-à-72-nouveau">Amorce et noyau</a>).

## Zero CodeView (CV.PAS)


<b>Nouveau.</b> Le dossier <b>Developer Kit</b> contient <b>Zero CodeView</b> (CV.EXE, commande <code>CV</code>), le débogueur en mode texte d'OS2-Zero, dans l'esprit de CodeView 3.x/4.x : mêmes menus (en français, avec les mêmes lettres et raccourcis), mêmes fenêtres, mêmes touches et mêmes commandes. C'est le prototype <code>CV.PAS</code> du dépôt <a href="https://github.com/gladir/DEV-COOLS">DEV-COOLS</a>, à moitié fini, repris et complété en un seul fichier Pascal (<a href="https://github.com/gladir/OS2-0/blob/main/CV.PAS">CV.PAS</a>, compilé par OS2PC) ; ce n'est pas le CodeView original. Il ne travaille qu'en écran de texte (VIOCALLS, KBDCALLS, MOUCALLS) : il tourne aussi bien dans une <b>session plein écran</b> que dans une <b>fenêtre OS/2</b>, avec la souris dans les deux cas. L'objet du bureau le lance dans une fenêtre OS/2 ; <code>CV programme</code> à l'invite de commandes le lance dans la session de l'invite.

<img width="720" height="400" alt="Zero CodeView en plein écran : source de CVDEMO.PAS, ligne d'EIP en surbrillance, registres, fenêtre Commande" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CV_PLEINECRAN.png" />

<table>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CV_MIXTE.png" width="400" alt="Zero CodeView : mode mixte, point d'arrêt sur CARRE, fenêtre Locale"><br><i>Mode mixte (F3) : point d'arrêt sur CARRE (rouge), EIP (cyan), fenêtre Locale</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CV_8087.png" width="400" alt="Zero CodeView : fenêtres Mémoire et 8087 sur FSQRT"><br><i>Fenêtres Mémoire et 8087 après l'instruction FSQRT de Sqrt</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CV_MENU.png" width="400" alt="Zero CodeView : menu Vue"><br><i>Menu Vue (fenêtres ouvertes cochées)</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CV_POINTARRET.png" width="400" alt="Zero CodeView : Edite les points d'arrêt"><br><i>Surveille → Edite les points d'arrêt (point d'arrêt conditionnel)</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CV_FENETRE.png" width="400" alt="Zero CodeView dans une fenêtre OS/2"><br><i>Dans une fenêtre OS/2 (lancé du dossier Developer Kit)</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CV_ECRAN.png" width="400" alt="Zero CodeView : écran du programme (F4)"><br><i>F4 : écran du programme débogué (échange d'écran)</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CV_AIDE.png" width="400" alt="Zero CodeView : aide en ligne"><br><i>Aide en ligne (F1, menu Aide) : 24 rubriques reliées</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CV_DEVKIT.png" width="400" alt="Zero CodeView dans le dossier Developer Kit"><br><i>L'objet Zero CodeView du dossier Developer Kit</i></td>
	</tr>
</table>

<b>Fenêtres</b> (menu Vue ; F6 passe à la suivante, un clic l'active, Ctrl+F10 l'agrandit, Ctrl+F8 change sa hauteur, Ctrl+F4 ou le bouton [■] de sa ligne de titre la ferme) :

<ul>
	<li><b>source1</b> : le code en mode <b>Source</b> (le fichier .PAS), <b>Mixte</b> (chaque procédure précédée de sa ligne de source) ou <b>Assembleur</b> (F3) ; ligne d'EIP en surbrillance, points d'arrêt en rouge, double clic ou F9 pour poser ou retirer un point d'arrêt, défilement horizontal (Options).</li>
	<li><b>mémoire1</b> : octets et ASCII, ASCII seul, mots, doubles mots, réels courts, longs et étendus (Maj+F3 ou Options → Fenêtre de mémoire) ; taper des chiffres hexadécimaux change la mémoire du programme.</li>
	<li><b>reg</b> (F2) : registres 32 bits, ceux qui ont changé en blanc ; les drapeaux à la manière de CodeView (NV/OV, UP/DN, EI/DI, PL/NG, NZ/ZR, NA/AC, PO/PE, NC/CY) ; Entrée ou un chiffre modifie, Espace inverse un drapeau.</li>
	<li><b>8087</b> : mots de commande, d'état et des étiquettes, pointeurs d'instruction et d'opérande, les huit registres ST(0) à ST(7) (exposant, mantisse, valeur) du coprocesseur <b>du programme débogué</b>.</li>
	<li><b>locale</b> : cadre de la procédure courante : adresse de retour, paramètres <code>[EBP+8]</code>..., variables locales <code>[EBP-4]</code>... (au prologue, le cadre est déduit d'ESP).</li>
	<li><b>surveille</b> : expressions surveillées (Ctrl+W, Ctrl+U, Maj+F9 surveillance rapide).</li>
	<li><b>commande</b> : les commandes et les messages ; historique des commandes (flèches).</li>
	<li><b>aide</b> : l'aide en ligne dans une fenêtre de l'écran.</li>
</ul>

<b>Menus</b> : <b>Fichier</b> (Ouvrir la source, Ouvrir le module, Imprime dans CV.LST, Session OS/2 : CMD.EXE puis retour par EXIT, Sortir), <b>Edition</b> (Rétablir la dernière modification de la mémoire ou d'un registre, Copier et Coller par le presse-papiers du système), <b>Vue</b> (les fenêtres, Sortie F4, Maximise, Taille, Fermer), <b>Recherche</b> (texte du source, texte sélectionné, recherche suivante, Étiquette/Fonction), <b>Exécute</b> (Redémarre, Anime, Fixe les paramètres d'exécution, Active l'historique, Rétablir, Rejouer), <b>Surveille</b> (Ajoute et Efface à surveiller, Fixe le point d'arrêt : à l'adresse, à l'adresse si l'expression est vraie, quand l'expression est vraie, au n-ième passage..., Edite les points d'arrêt, Surveille rapidement), <b>Options</b> (Fenêtre source, Fenêtre de mémoire, Vitesse de traçage, Langage : notation des nombres, Barres de défilement horizontales, Sensible aux casses, Instructions 386, Échange d'écran, Natif), <b>Appels</b> (la pile des appels : un article ouvre le code de l'appelant) et <b>Aide</b> (Index, Sommaire, Rubrique, Aide sur l'aide, A propos).

<b>Touches</b> : F1 aide, F2 registres, F3 mode du source, Maj+F3 format de la mémoire, F4 écran du programme, F5 exécuter, F6 fenêtre suivante, F7 exécuter jusqu'au curseur, F8 trace (entre dans les appels ; une ligne en mode Source), F9 point d'arrêt, F10 pas (les appels, INT, LOOP et REP sont exécutés d'un coup ; une ligne en mode Source), Ctrl+Alt (Échap dans une fenêtre OS/2) arrête le programme qui s'exécute. La ligne d'état montre des boutons (&lt;F8=Trace&gt; &lt;F10=Pas&gt; &lt;F5=Exécute&gt;...) qu'un clic de souris déclenche.

<b>Commandes</b> de la fenêtre Commande (plusieurs par ligne, séparées par <code>;</code>) : <code>G [=adr] [arrêt]</code>, <code>T [n]</code>, <code>P [n]</code>, <code>PR</code> (retour de la procédure), <code>L [programme [arguments]]</code>, <code>BP adr [n] [?expr]</code>, <code>BC</code>/<code>BD</code>/<code>BE n|*</code>, <code>BL</code>, <code>D[B|W|D|A|S|L] [adr [L n]]</code>, <code>E[B|W|D|A] adr liste</code>, <code>F</code>, <code>M</code>, <code>C</code>, <code>S</code> (remplir, copier, comparer, rechercher), <code>R [reg [[=]val]]</code>, <code>U [adr]</code>, <code>K</code> (pile des appels), <code>7</code> (coprocesseur), <code>? expr</code>, <code>W? expr</code>, <code>Y n|*</code>, <code>X [motif]</code> (symboles), <code>XO fichier.MAP</code>, <code>N [8|10|16]</code>, <code>V [proc]</code>, <code>A [adr [instr]]</code> (assembleur), <code>RM</code>, <code>DI</code>, <code>DM</code>, <code>Z</code>, <code>I port</code> et <code>O port val</code>, <code>.</code>, <code>@</code>, <code>\</code>, <code>H [cmd]</code>, <code>Q</code>. Les <b>expressions</b> acceptent les nombres (base de N, suffixes <code>h</code>, <code>$</code>, <code>0x</code>), les registres, les symboles de la carte, <code>BY</code>, <code>WO</code>, <code>DW</code> (octet, mot, double mot à une adresse), les quatre opérations, les opérateurs logiques et les comparaisons (<code>== != &lt; &gt; &lt;= &gt;=</code>), par exemple <code>BP CARRE ?DW(ESP+4)==7</code>.

<b>Le vrai débogage.</b> Zero CodeView reprend le mécanisme d'<a href="#os2-zero-debugger-appsos2dbgpas">OS2-Zero Debugger</a> (code recopié dans CV.PAS, sans unité partagée) : le programme (PE ou LX) est lancé par <code>DosExecPgm</code> avec <code>EXEC_TRACE</code>, le noyau l'arrête à son point d'entrée, et <code>KrnTaskCtl</code> 60 à 70 donnent l'état, les registres, la lecture et l'écriture de sa mémoire, la reprise en pas à pas ou non, l'arrêt et la fin. Les points d'arrêt sont des INT 3 écrits dans le code du programme ; dans une DLL partagée (F7 ou <code>G adresse</code> vers PMWIN, par exemple), c'est le point d'arrêt matériel du noyau (DR0, DR7) ; un point d'arrêt sur une expression seule fait avancer le programme pas à pas jusqu'à ce qu'elle soit vraie. Les symboles viennent de la carte <code>.MAP</code> qu'écrit <code>OS2PC -GD</code> (noms des procédures, <code>Main</code> pour le corps du programme, importations et exportations) ; plusieurs symboles d'une même adresse sont tous gardés, le nom de l'utilisateur d'abord, pour que <code>BP Main</code> et <code>G Main</code> fonctionnent. La fenêtre 8087 lit le coprocesseur du programme arrêté grâce à une nouvelle opération du noyau, <b><code>KrnTaskCtl</code> 71</b> (voir <a href="Amorce-et-noyau">Amorce et noyau</a>) : elle copie les 108 octets de l'état FNSAVE que le noyau a sauvés en arrêtant la tâche. Une exception du programme est montrée (CV1020, adresse et code) ; depuis la demande 148, le programme reste arrêté et l'instruction peut être reprise après une correction (voir plus bas) ; sans correction, le système le termine (SYS3175), comme sur OS/2.

<b>Échange d'écran</b> (Options, option <code>/S</code>, <code>/F</code> pour l'enlever) : pendant que le programme s'exécute, son écran est rendu ; le débogueur le garde de côté et le remontre par F4 (ou <code>\</code>).

<b>Exemple</b> : <code>C:\CV\CVDEMO.EXE</code> (source <a href="https://github.com/gladir/OS2-0/blob/main/IMAGE/CV/CVDEMO.PAS">IMAGE/CV/CVDEMO.PAS</a>, compilé par BUILD avec <code>-GD</code>, carte CVDEMO.MAP à côté) : procédures CARRE, REMPLIR et SOMME, racine carrée par le 8087. Lancé du bureau sans programme, Zero CodeView se place dans C:\CV : <code>L CVDEMO</code> le charge. Essai typique : <code>BP CARRE</code>, F5 (le paramètre est dans la fenêtre Locale), F3 (mode mixte), F8, <code>K</code>, puis <code>BC *</code> et F5 : le programme écrit « Somme des carres de 0 a 9 = 285 » et « Racine = 16.8819 », visibles par F4.

<pre>
CV [options] [programme [arguments]]
  /43, /50     nombre de lignes demandé (si la session le permet, sinon CV0105)
  /B           noir et blanc
  /M           sans souris
  /S, /F       avec (défaut) ou sans échange d'écran
  /C"cmds"     commandes exécutées au démarrage (séparées par ;)
  /ASCII128    cadres dessinés avec - | + (sans caractères semi-graphiques)
  /TEST        essais automatiques sur CVDEMO, résultats sur COM1
  /?           syntaxe
</pre>

La variable <code>LANGUAGE=EN</code> met les menus et les messages en anglais.

<b>Ce qui n'est pas fait, et pourquoi</b> (Zero CodeView le dit par un message au lieu de faire semblant ; les limites levées par la demande 148 sont décrites plus bas, dans « Corrigé (demande 148) ») :

<ul>
	<li><b>Pas à pas par ligne du source</b> : <i>levé</i> — OS2PC <code>-GD</code> écrit maintenant les lignes du source dans la carte ; T, P, F8 et F10 avancent d'une ligne en mode Source. Sans ces lignes (ancienne carte), le mode Source situe chaque procédure sur son en-tête et le pas se fait par instruction.</li>
	<li><b>Assembleur intégré</b> (commande <code>A</code> de CodeView) : <i>levé</i> — mini-assembleur 386 (CV1015 signale maintenant une erreur d'assemblage).</li>
	<li><b>DI, DM, Z et RM</b> : <i>levé</i> — DI montre la table IDT (vecteurs du noyau), DM les blocs de mémoire du programme, Z met un double mot à zéro, RM les registres MMX. <b>DX</b> (mémoire étendue EMS/XMS) reste sans objet : un programme d'OS2-Zero est en 32 bits à plat, toute sa mémoire se lit par <code>D adresse</code> (CV0104 l'explique).</li>
	<li><b>Point d'arrêt INT 3 dans une DLL</b> : <i>levé</i> — un point d'arrêt dans une DLL partagée passe par les registres DR0 à DR3 du processeur (quatre au plus ; CV1016 au cinquième).</li>
	<li><b>43 ou 50 lignes</b> : l'écran texte d'OS2-Zero est en 80 × 25 partout (consoles du noyau, VIOCALLS.DLL, fenêtres de PMVIOP.DLL) : <code>/43</code> et <code>/50</code> donnent le message CV0105 et l'écran reste en 25 lignes, en plein écran comme dans une fenêtre (essayé dans QEMU). Dans une fenêtre OS/2, F10 va maintenant au programme (<i>levé</i>, voir plus bas).</li>
	<li>Exception d'un programme : <i>levé</i> — le programme reste arrêté sur l'instruction fautive ; après une correction, G, T ou P la reprennent ; sans correction, le système le termine (SYS3175) comme avant.</li>
</ul>

<b>Essais</b> (QEMU) : <code>CV /TEST</code> lance CVDEMO et vérifie 44 points (arrêt au point d'entrée, carte de 902 symboles, <code>Main</code> = EIP, source, désassemblage, BP et G, T, P par-dessus un CALL, fenêtre Locale, pile des appels, point d'arrêt conditionnel et au n-ième passage, ST(0) = 285 puis 16.8819 sur FSQRT, ED/DD et Rétablir, R, U, D, mémoire, surveillance, fin du programme et code de sortie, L, historique, point d'arrêt sur expression, Anime, X, H, A) : 44 réussis, 0 échec. L'interface a été essayée en session plein écran (invite de commandes) et dans une fenêtre OS/2 (objet du dossier Developer Kit) : menus au clavier et à la souris, boîtes de dialogue, fenêtres, clic sur les boutons de la ligne d'état et sur [■], aide, échange d'écran et sortie par Q ou Fichier → Sortir.

### Corrigé (demande 148) : les limites de Zero CodeView

<b>Pas à pas par ligne du source.</b> <code>OS2PC -GD</code> ajoute à la carte <code>.MAP</code> une ligne <code>LINES fichier.PAS</code> puis une ligne <code>LINE numéro adresse</code> par début de ligne du source (adresses croissantes ; une ligne coupée par le code d'une boucle a plusieurs adresses). Le code produit ne change pas : un programme compilé avec et sans <code>-GD</code> donne le même EXE (vérifié sur PMSHELL, CMD, PASDEV, CV, TD, QP, TURBO, et OS2PC se compile lui-même). Zero CodeView lit ces lignes : en mode Source, la ligne d'EIP est surlignée dans le vrai source, <b>T et F8</b> avancent d'une ligne en entrant dans les procédures du programme (les appels du runtime et des DLL sont exécutés d'un coup), <b>P et F10</b> avancent d'une ligne en exécutant les appels d'un coup, une boucle s'arrête à chaque tour sur sa ligne ; <b>F7</b> (aller au curseur) vise la ligne du curseur, et l'expression <code>.43</code> est le début de la ligne 43 : <code>BP .43</code>, <code>G .43</code>. Les modes Mixte et Assembleur gardent le pas par instruction.

<img width="640" height="480" alt="Zero CodeView dans une fenêtre OS/2 : pas à pas par ligne, ligne 49 de CVDEMO.PAS surlignée après deux F10" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CV_LIGNES.png" />

<b>Assembleur intégré.</b> <code>A adresse instruction</code> assemble une instruction ; <code>A [adresse]</code> seul passe la fenêtre Commande en mode assemblage (l'invite montre l'adresse, une instruction par ligne, une ligne vide termine), comme dans CodeView. Le mini-assembleur 386 connaît MOV, ADD, OR, ADC, SBB, AND, SUB, XOR, CMP, TEST, INC, DEC, NOT, NEG, MUL, IMUL (une, deux ou trois opérandes), DIV, IDIV, les décalages et rotations, PUSH, POP, LEA, XCHG, MOVZX, MOVSX, JMP, Jcc, CALL, RET, LOOP, JECXZ, SETcc, INT, INT 3, NOP et les instructions sans opérande (CLC, CLD, PUSHAD, CDQ, LEAVE, MOVSB...), les préfixes REP et LOCK, les registres de 8, 16 et 32 bits et la mémoire <code>[base+index*n+déplacement]</code> avec <code>BYTE</code>, <code>WORD</code> ou <code>DWORD PTR</code>. Les octets sont écrits dans le code du programme débogué par l'écriture mémoire du noyau (<code>KrnTaskCtl</code> 65 ; Édition → Rétablir l'annule) et le désassemblage les montre aussitôt.

<table>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CV_ASSEMBLEUR.png" width="400" alt="Zero CodeView : commande A, trois instructions assemblées sur Main et leur désassemblage"><br><i>Commande A : trois instructions assemblées sur Main, aussitôt désassemblées</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CV_IDT.png" width="400" alt="Zero CodeView : commande DI, vecteurs 00h à 0Dh de la table IDT"><br><i>DI 0 E : vecteurs d'exception de la table IDT du noyau</i></td>
	</tr>
</table>

<b>RM, DI, DM, Z, DX.</b> <code>RM</code> montre MM0 à MM7 : chaque registre MMX est la mantisse (64 bits bas) d'un registre physique du coprocesseur, lue dans l'état FNSAVE du programme arrêté (<code>KrnTaskCtl</code> 71) en tenant compte du sommet de pile TOP. <code>DI [vecteur [nombre]]</code> montre, à la place de la table des interruptions du DOS, la table <b>IDT</b> du processeur (SIDT : les programmes tournent en anneau 0) : sélecteur, adresse du gestionnaire du noyau, type de porte, nom de l'exception (00h à 13h) ou de l'IRQ (20h à 2Fh). <code>DM</code> montre, à la place de la chaîne des MCB, les blocs de mémoire du programme : son image et ses sections (lues dans l'en-tête PE en mémoire), les modules (DLL) chargés et la pile. <code>Z adresse [valeur]</code> met un double mot à zéro (ou à la valeur). <code>DX</code> (mémoire EMS/XMS) n'a pas d'équivalent : le message CV0104 rappelle que toute la mémoire du programme se lit par <code>D adresse</code>.

<img width="720" height="400" alt="Zero CodeView : commandes RM (MM0 à MM7) et DM (image, sections, DOSCALLS, pile)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CV_MMX.png" />

<b>Points d'arrêt dans une DLL partagée.</b> Écrire un INT 3 dans le code d'une DLL toucherait tous les processus : Zero CodeView pose ces points d'arrêt (<code>BP DOSCALLS.WriteFile</code>, <code>BP 0x001DC03E</code>...) dans les registres de débogage du processeur, par une nouvelle opération du noyau, <code>KrnTaskCtl</code> 73 : jusqu'à quatre adresses, chargées dans DR0 à DR3 (après le point d'arrêt temporaire de F7 et F10) seulement pendant que le programme débogué s'exécute. Atteints, ils arrêtent le programme comme un INT 3 et restent en place ; le drapeau RF de EFLAGS laisse repartir de l'instruction. Au cinquième, CV1016.

<b>Exception du programme débogué.</b> Le noyau ne termine plus un programme tracé sur une exception : Zero CodeView s'arrête sur l'instruction fautive (CV1020 : nom de l'exception, adresse, CR2 pour une faute de page). On corrige la cause — un registre (<code>R EBX 4</code>), EIP, la mémoire (<code>E</code>, <code>Z</code>, <code>A</code>) — et G, T ou P <b>reprennent l'instruction</b> (Zero CodeView le demande au noyau par <code>KrnTaskCtl</code> 74 dès la première correction). Sans correction, G passe l'exception au programme : son gestionnaire (le runtime d'OS2PC écrit « Runtime error 200 ») ou le système le termine (SYS3175), comme avant. Le second exemple <code>C:\CV\CVEXC.EXE</code> (<a href="https://github.com/gladir/OS2-0/blob/main/IMAGE/CV/CVEXC.PAS">IMAGE/CV/CVEXC.PAS</a>) divise par zéro : <code>G</code>, puis <code>R EBX 4</code> et <code>G</code> : « 100 div 0 -> 25 », code de sortie 0.

<img width="720" height="400" alt="Zero CodeView : CVEXC arrêté sur IDIV EBX (division par zéro), R EBX 4 : exception corrigée" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CV_EXCEPTION.png" />

<b>F10 et Alt seul dans une fenêtre OS/2.</b> Comme dans une vraie fenêtre OS/2, F10 et Alt seul vont maintenant au programme en mode texte (PMVIOP.DLL, voir <a href="Presentation-Manager">Presentation Manager</a>) : F10 fait le pas de Zero CodeView, Alt seul active sa barre de menus ; le menu système de la fenêtre reste à la souris et à <b>Alt+Espace</b>.

<table>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CV_ALTSEUL.png" width="400" alt="Zero CodeView dans une fenêtre OS/2 : Alt seul active la barre de menus (Fichier en surbrillance)"><br><i>Alt seul dans la fenêtre : barre de menus de Zero CodeView</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CV_MENUSYS.png" width="400" alt="Menu système de la fenêtre OS/2 ouvert par Alt+Espace"><br><i>Alt+Espace : menu système de la fenêtre</i></td>
	</tr>
</table>

<b>Essais de la demande 148</b> (QEMU, vrais essais) : <code>CV /TEST</code> vérifie maintenant <b>79 points</b> (79 réussis, 0 échec) : les 44 d'avant, plus les lignes de la carte, T en mode Source (une ligne : début de la ligne 30), <code>BP .43</code> et G, P (ligne suivante), F7 vers la ligne 44, onze encodages de l'assembleur et un refus (taille inconnue), <code>A . MOV EAX,12345678</code> écrit puis exécuté par T, RM, DI 0 et DI E, DM, Z, un point d'arrêt sur <code>DOSCALLS.WriteFile</code> atteint deux fois puis la fin normale, l'exception de CVEXC corrigée (<code>R EBX 4</code>, T : EAX = 25, fin avec le code 0) puis non corrigée (fin du programme, code 200). Zero Turbo Debugger (<code>TD /TEST</code> : 35 réussis, 0 échec) passe toujours avec ce noyau. À la main : F10 (deux pas par ligne) et Alt seul dans une fenêtre OS/2, Alt+Espace, l'assembleur, DI, RM, DM et l'exception de CVEXC en plein écran ; <code>/50</code> en plein écran et en fenêtre (CV0105).

<b>Corrigé (demande 249) : Zero CodeView (CV) dans une session SSH.</b> Lancé d'une session SSH (serveur SSH d'OS2-Zero, client MobaXterm, PuTTY ou OpenSSH), Zero CodeView (CV) n'affichait rien : son écran passe par VIOCALLS, que le terminal ne voyait pas. VIOCALLS signale maintenant chaque zone écrite au noyau (<code>KrnSesCtl</code> 31), qui la recopie sur le terminal en séquences ANSI et UTF-8, dans l'écran secondaire du terminal tant que le programme tourne ; à la sortie, l'écran d'avant revient. Les touches de fonction, et la commande <code>q</code> (quitter) passent (le noyau traduit <code>ESC</code> + lettre en Alt+lettre et les modificateurs xterm <code>ESC[1;3S</code>... en codes du BIOS). Essayé dans QEMU avec le client OpenSSH. Détails : [Serveur SSH](Serveurs#outils-réseau--serveur-ssh-appssshsrvpas) (à l'origine, écran de 80 × 25 et pas de souris ; voir le paragraphe suivant).

<b>Corrigé (demande 258) : Zero CodeView (CV) occupe toute la fenêtre du client SSH, et la souris passe.</b> L'écran de la session a maintenant la taille du terminal du client (de 80 × 25 à 160 × 64, <code>VioGetMode</code>) ; le programme lit ses colonnes et ses lignes au démarrage au lieu de supposer 80 colonnes. La souris du client (suivi xterm, séquences SGR) arrive par MOUCALLS : clics dans les menus, les fenêtres et les ascenseurs. Le « ≡ » du menu système (BP, TC) est envoyé comme U+2261 et l'invite revient à la bonne ligne à la sortie. CV lisait déjà la taille de l'écran : il profite de la taille du client sans changement. Détails : [Serveur SSH](Serveurs#outils-réseau--serveur-ssh-appssshsrvpas).

## Web Developer (APPS/WEBDEV.PAS)


Le dossier <b>Developer Kit</b> contient aussi <b>Web Developer</b> (WEBDEV.EXE, icône d'une page de code et d'un globe), l'éditeur des pages Web d'OS/2-0, dans le genre de HomeSite mais avec l'apparence d'OS/2 : fenêtre de Presentation Manager à bordure de taille, menus déroulants d'OS/2 (<b>Fichier</b>, <b>Edition</b>, <b>Recherche</b>, <b>Affichage</b>, <b>Balises</b>, <b>Outils</b>, <b>?</b>), menus contextuels du bouton 2, boîtes de dialogue faites de contrôles de PM, reliefs gris et blanc de Warp. Un seul fichier source compilé par OS2PC, sans dépendance externe.

<img width="1024" height="768" alt="OS/2-0 : Web Developer, page PSP du site Web par défaut (arbre des dossiers, liste des fichiers, coloration syntaxique)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WEB_DEVELOPER.png" />

<ul>
	<li><b>Panneau des ressources</b> (à gauche, F9 pour le cacher) : en haut l'<b>arbre des dossiers</b> (les lecteurs, puis les sous-dossiers lus à la demande par DosFindFirst, signe + ou double clic pour déplier, flèches et Entrée au clavier), en dessous la <b>liste des fichiers</b> du dossier choisi (icône selon le type, taille ; double clic ou Entrée : ouvrir ; option <i>Fichiers Web seulement</i>). Au départ, Web Developer s'ouvre sur la racine du Site Web par défaut du Serveur Web (C:\WWW\ROOT, ou D:\WWW\ROOT). Les deux bords se déplacent à la souris.</li>
	<li><b>Éditeur</b> (à droite) : numéros de ligne, lignes de longueur quelconque, tabulations tous les 4 caractères, barres de défilement, molette, <b>onglets des documents</b> en bas (comme HomeSite, Ctrl+Tab pour passer au suivant), barre d'état (ligne et colonne, INS ou RFP, langage, encodage, fins de ligne, Modifié).</li>
	<li><b>Coloration syntaxique selon l'extension</b>, ligne par ligne avec l'état de la fin de la ligne précédente (un commentaire, une chaîne ou un bloc qui continue) :
	<ul>
		<li><b>.htm, .html</b> (et .xml, .svg) : balises en bleu marine, balises des tableaux en sarcelle, liens en vert foncé, images en rose foncé, formulaires en brun, <code>&lt;script&gt;</code> et <code>&lt;style&gt;</code> en marron, valeurs des attributs en bleu, entités (<code>&amp;amp;</code>) en rouge, commentaires en gris ; le contenu de <code>&lt;script&gt;</code> est coloré en JavaScript, celui de <code>&lt;style&gt;</code> en CSS ;</li>
		<li><b>.asp</b> : le HTML et le VBScript entre <code>&lt;% %&gt;</code> ; <b>.psp</b> : le HTML et le Pascal des Pascal Server Pages ; <b>.php</b> : le HTML et le PHP entre <code>&lt;?php ?&gt;</code> (variables <code>$nom</code> en rose foncé). Le code serveur a un fond gris pâle (option <i>Fond des blocs serveur</i>), ses délimiteurs sont en rouge, ses mots-clés en bleu marine, ses chaînes en marron, ses commentaires en vert foncé et ses nombres en sarcelle ;</li>
		<li><b>.css</b> (sélecteurs, propriétés, valeurs, <code>.classe</code> et <code>#id</code>) et <b>.js</b> ; menu Affichage → Coloration pour choisir un autre langage.</li>
	</ul></li>
	<li><b>Barre de balises</b> (onglets <i>Commun</i>, <i>Polices</i>, <i>Tableaux</i>, <i>Formulaires</i>, <i>Listes</i>, <i>Script</i>) : un bouton entoure la sélection de la balise choisie (B, I, P, H1, Lien, Image, Div...), insère une page complète, un tableau, un formulaire et ses champs, une liste, ou un bloc <code>&lt;% %&gt;</code>, <code>&lt;?php ?&gt;</code>, <code>&lt;script&gt;</code>, <code>&lt;style&gt;</code>, et les squelettes d'accès aux bases de données PSP (<code>DatabaseConnection</code>, <code>RecordSet</code>) et ASP (<code>ADODB.Connection</code>) ; le curseur se place là où il faut écrire.</li>
	<li><b>Édition</b> : annuler et rétablir sur plusieurs niveaux (la frappe d'une même ligne est regroupée), couper, copier, coller par le presse-papiers de PM (une copie interne garde les textes de plus de 16 Ko), sélection à la souris (marge : lignes entières, double clic : un mot) et au clavier (Maj + flèches, Ctrl + flèches), retrait automatique, Tab et Maj+Tab sur les lignes choisies, majuscules et minuscules, commentaire selon le langage à l'endroit du curseur (Ctrl+Maj+C : <code>&lt;!-- --&gt;</code>, <code>/* */</code>, <code>{ }</code> ou <code>'</code>), Rechercher (F3 : suivant), Remplacer tout, Aller à la ligne, balise ou parenthèse associée (Ctrl+M).</li>
	<li><b>Fichiers</b> : Nouveau (page HTML, ASP, PSP, PHP, feuille CSS ou script JavaScript, à partir d'un gabarit), Ouvrir, Recharger, Enregistrer, Enregistrer sous, Enregistrer tout, Fermer ; <code>WEBDEV fichier...</code> ouvre des fichiers. Un fichier <b>UTF-8</b> est affiché en CP850 et réenregistré en UTF-8 ; s'il contient des caractères absents de CP850, ses octets sont gardés tels quels ; les fins de ligne CR LF ou LF sont conservées (menu Affichage → Encodage pour les changer).</li>
	<li><b>Parcourir</b> (F12) : enregistre la page et l'ouvre dans le <b>Navigateur Web</b> d'OS/2-0. Si elle est dans un site du <b>Serveur Web</b> en marche (racines et liaisons lues dans WEBSRV.CFG), l'adresse est <code>http://localhost/...</code> : les pages PSP, ASP et PHP sont alors exécutées par le serveur ; sinon c'est <code>file:///...</code>.</li>
	<li><b>Exécuter la page</b> (Ctrl+F9, pages PSP, ASP et PHP) : demande une requête (<code>nom=valeur&amp;...</code>), lance <code>WEBSRV /PSPOUT</code> et montre le HTML produit (ou l'erreur de compilation ou d'exécution, avec son numéro de ligne) dans un nouvel onglet, coloré.</li>
</ul>

<img width="1024" height="768" alt="OS/2-0 : Web Developer, Parcourir (F12) ouvre http://localhost/DEMO.PSP dans le Navigateur Web" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WEB_DEVELOPER_PARCOURIR.png" />

API d'OS/2 utilisées : WinCreateStdWindow, gabarits de menus (WinCreateMenu, WinPopupMenu, MM_SETITEMATTR pour les coches), WinCreateWindow (champs de saisie, boutons et cases des boîtes de dialogue), WinBeginPaint (zone à repeindre), WinFillRect, WinDrawText, WinSetCapture, WinStartTimer (curseur clignotant), WinOpenClipbrd, WinSetClipbrdData, WinQueryClipbrdData, WinSetPointer, WinMessageBox ; DosFindFirst, DosFindNext, DosQueryCurrentDisk, DosOpen, DosRead, DosWrite, DosCreateDir, DosExecPgm (Navigateur Web, Serveur Web), DosGetNamedSharedMem (état du Serveur Web), DosScanEnv.

Écrire Web Developer a rappelé que OS2PC ne distingue pas les majuscules des minuscules entre une constante et une procédure : les constantes des opérations d'annulation s'appellent <code>opSet</code>, <code>opIns</code> et <code>opDel</code>, et non <code>uSet</code> comme la procédure <code>USet</code>. PMWIN dessine le texte avec la palette de 16 couleurs (une valeur RVB passée à WinDrawText ou WinFillRect est ignorée) : le fond des blocs serveur est le gris pâle d'OS/2.

## SQL Developer (APPS/SQLDEV.PAS)


Le dossier <b>Developer Kit</b> contient aussi <b>SQL Developer</b> (SQLDEV.EXE, icône d'une base de données et d'une grille), l'outil des bases de données d'OS/2-0, dans l'esprit de SQL Server Management Studio (SSMS) mais avec l'apparence d'OS/2 : fenêtre de Presentation Manager à bordure de taille, menus déroulants d'OS/2 (<b>Fichier</b>, <b>Edition</b>, <b>Affichage</b>, <b>Requête</b>, <b>Outils</b>, <b>Fenêtre</b>, <b>?</b>), menus contextuels du bouton 2, boîtes de dialogue faites de contrôles de PM, barre d'outils et barre d'état. Il reprend l'idée du prototype de DEVENV (l'Explorateur SQL Server de DEVENV.PAS du dépôt DEV-COOLS) : l'explorateur en arbre à gauche, l'éditeur SQL coloré en haut à droite, les données en grille en dessous. Un seul fichier source compilé par OS2PC, sans dépendance externe ; tout ce qu'il faut est dans OS2-0.

<img width="1024" height="768" alt="OS/2-0 : SQL Developer, Explorateur d'objets d'une base PostgreSQL (schéma public, table clientsdemo, colonnes) et ses 1000 premières lignes" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SQL_DEVELOPER.png" />

<ul>
	<li><b>Explorateur d'objets</b> (à gauche, F8 pour le cacher, bord déplaçable) : les connexions, dépliées à la demande comme dans SSMS : serveur, <i>Bases de données</i>, schémas, <i>Tables</i>, <i>Vues</i>, <i>Colonnes</i> (avec leur type), <i>Index</i>, <i>Déclencheurs</i>, procédures, fonctions, séquences, <i>Sécurité</i> (rôles et utilisateurs). Le catalogue est lu par des requêtes envoyées au serveur (information_schema, pg_catalog, SHOW, sys.* de SQLCMD) pendant que l'interface reste vivante. Double clic sur une table ou une vue : <i>Sélectionner les 1000 premières lignes</i> (SELECT TOP 1000 ou LIMIT 1000) dans une nouvelle requête ; bouton 2 : Nouvelle requête, Générer le script de la table (CREATE TABLE, SELECT, INSERT, UPDATE, DELETE), Actualiser, Copier le nom, Déconnecter, Propriétés de la connexion, Supprimer la connexion.</li>
	<li><b>Éditeur SQL</b> (en haut à droite) : une requête par onglet (en haut, comme SSMS), coloration syntaxique (mots-clés, types, fonctions, chaînes, nombres, commentaires -- et /* */, identificateurs [..], `..` et "..", variables @x), numéros de ligne, annuler et rétablir, rechercher et remplacer, aller à la ligne, mise en commentaire (Ctrl+Maj+C), majuscules et minuscules, indentation. La liste <b>Base :</b> de la barre d'outils choisit la base de la requête.</li>
	<li><b>Exécuter</b> (F5, ou la sélection seule) : chaque instruction (séparées par ; ou GO) donne un onglet <b>Résultats</b> : une grille avec les numéros de ligne, les colonnes redimensionnables à la souris, NULL en gris, défilement ; l'onglet <b>Messages</b> donne les lignes touchées, les erreurs du serveur (avec leur ligne) et l'heure d'achèvement. Échap arrête une requête. Copier une cellule ou tout le résultat (avec ou sans les en-têtes), enregistrer les résultats en CSV.</li>
	<li><b>PostgreSQL</b> et <b>MariaDB/MySQL</b> : <i>Outils → Se connecter</i> (ou le bouton de la prise) : hôte, port, utilisateur, mot de passe, base ; protocole v3 de PostgreSQL (SCRAM-SHA-256, md5) et protocole 4.1 de MySQL (mysql_native_password, caching_sha2_password), les mêmes clients que le Serveur Web, non bloquants (la minuterie de la fenêtre fait avancer les échanges). Les textes UTF-8 sont affichés en CP850.</li>
	<li><b>SQL Server</b> : une base <b>.MDF</b> est ouverte par <b>SQLCMD.EXE</b> (SQLCMD.PAS, le clone de SQL Server en ligne de commande, copié de DEV-COOLS), qui reste un <b>programme séparé</b> : SQL Developer le lance pour chaque instruction (<code>SQLCMD -S base.mdf -s 0x1F -W -i requête -o résultat</code>) et lit ses résultats.</li>
	<li><b>Tables en fichiers</b> : un <i>dossier de tables</i> montre ses fichiers dBASE III (.DBF avec les mémos .DBT), CSV, Clarion et Btrieve (.DAT) et MyISAM de MySQL (.MYD, lecture seule). Le moteur SQL local de SQL Developer y exécute SELECT (DISTINCT, TOP, WHERE, GROUP BY, HAVING, ORDER BY, LIMIT et OFFSET, COUNT, SUM, AVG, MIN, MAX, CASE, LIKE, IN, BETWEEN, fonctions de chaînes), UPDATE, INSERT et DELETE ; une table lue par SELECT * se <b>modifie dans la grille</b> (F2 ou double clic, Entrée enregistre dans le fichier, Échap annule), comme dans DEVENV.</li>
	<li><b>Connexions</b> mémorisées dans SQLDEV.INI (le mot de passe seulement si la case est cochée). Paramètres : fichiers .SQL, une table (.DBF, .CSV, .DAT, .MYD) ou une base .MDF ; <code>/DIR dossier</code>, <code>/PG</code> et <code>/MY hôte:port:utilisateur:mot de passe:base</code> ; <code>/RUN</code> exécute la requête ouverte et <code>/OUT fichier</code> y écrit les résultats et les messages puis ferme le programme (essais automatiques).</li>
</ul>

<img width="1024" height="768" alt="OS/2-0 : SQL Developer, table Clients d'une base SQL Server TEST.MDF (par SQLCMD.EXE) et menu Outils, Se connecter" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SQL_DEVELOPER_MDF.png" />

<img width="1024" height="768" alt="OS/2-0 : SQL Developer, table dBASE CLIENTS.DBF modifiée dans la grille puis relue" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SQL_DEVELOPER_DBF.png" />

Écrire SQL Developer a montré trois pièges d'OS2PC : chaque <code>String</code> occupe 256 octets, même déclarée <code>String[20]</code> (les noms des colonnes, des nœuds de l'arbre et des jetons sont donc rangés dans des tampons, sinon l'image dépasse les 4 Mo que le chargeur accepte) ; une constante chaîne de plus de 255 caractères est acceptée sans erreur mais corrompt les données qui la suivent (les listes de mots-clés de la coloration sont coupées en morceaux) ; et le nom d'une fonction lu dans son propre corps (<code>If NodeDb = ''</code>) est un appel récursif, même sans ses paramètres, ce qui vide la pile.

<b>Nouveau : tunnel SSH vers MariaDB, MySQL et PostgreSQL.</b> Une base installée sur un serveur Linux n'est souvent joignable que de ce serveur : le pare-feu ne laisse passer que SSH, ou la base n'écoute que sur 127.0.0.1. Il fallait alors ouvrir une session SSH à la main puis taper <code>mysql</code> en ligne de commande. La boîte <b>Se connecter à MariaDB ou MySQL</b> (et celle de PostgreSQL) a maintenant une case <b>Passer par un tunnel SSH</b>, suivie des champs <b>Serveur SSH</b>, <b>Port SSH</b> (22), <b>Utilisateur SSH</b> et <b>Mot de passe SSH</b>. SQL Developer ouvre lui-même la session SSH-2 et un canal <code>direct-tcpip</code> vers l'hôte et le port de la base <i>vus du serveur SSH</i> (le plus souvent 127.0.0.1 et 3306) : c'est l'équivalent de <code>ssh -L</code>, sans console. Le protocole de MariaDB ou de PostgreSQL passe ensuite dans le canal chiffré ; l'Explorateur d'objets, les requêtes (F5) et la grille fonctionnent comme pour une connexion directe.

<ul>
	<li><b>Chiffrement</b> : échange de clés curve25519-sha256 (avec kex-strict), aes128-ctr, hmac-sha2-256 ; clé d'hôte ssh-ed25519 ou rsa-sha2-256/512, vérifiée. Le code est celui du Client SSH et FTP (SSHCLI), recopié dans SQLDEV.PAS.</li>
	<li><b>Clé d'hôte</b> : la première fois, SQL Developer montre le type et l'empreinte SHA256 de la clé du serveur. <b>Oui</b> la mémorise dans <code>C:\RESEAU\knownhosts.txt</code> (ou <code>D:\RESEAU\</code> quand C: est le CD), <b>Non</b> l'accepte pour cette fois, <b>Annuler</b> ne se connecte pas. Une clé changée est signalée.</li>
	<li><b>Authentification par mot de passe</b> (ou clavier interactif). Un mot de passe SSH non mémorisé est demandé à la connexion.</li>
	<li><b>Authentification par clé privée</b> : case <b>Utiliser une clé privée (OpenSSH ou .pem : Ed25519, RSA)</b> et champ <b>Fichier de la clé</b>, avec un bouton <b>...</b> qui ouvre une boîte de choix de fichier. Formats lus : OpenSSH (<code>BEGIN OPENSSH PRIVATE KEY</code>, ceux de <code>ssh-keygen</code> : id_ed25519, id_rsa), PEM PKCS #1 (<code>BEGIN RSA PRIVATE KEY</code>, <code>ssh-keygen -m PEM</code>) et PEM PKCS #8 (<code>BEGIN PRIVATE KEY</code>, <code>openssl genpkey</code>), en Ed25519 ou en RSA de 1024 à 8192 bits. La clé publique doit figurer dans <code>~/.ssh/authorized_keys</code> de l'utilisateur SSH sur le serveur. Si le serveur demande la clé <i>et</i> le mot de passe, le champ Mot de passe SSH sert aussi.</li>
	<li><b>Signature</b> : Ed25519 selon la RFC 8032 ; RSA en rsa-sha2-256 (PKCS #1 v1.5) par les restes chinois, quatre fois plus rapide que le calcul direct (une clé de 2048 bits signe en 3 à 4 s dans QEMU sans accélération, une de 4096 bits en 28 s ; beaucoup moins sur une vraie machine). La signature est vérifiée avant l'envoi.</li>
	<li><b>Phrase secrète</b> : une clé protégée par une phrase secrète n'est pas encore prise en charge. SQL Developer le dit clairement et indique la commande qui retire la phrase d'une copie de la clé (<code>ssh-keygen -p -N "" -f fichier</code>, ou <code>openssl pkey -in cle.pem -out cle2.pem</code>).</li>
	<li><b>Boîte de choix du fichier</b> : WinFileDlg de PMCTLS n'est pas utilisable dans OS2-Zero, la boîte est donc faite de contrôles de PM, comme celle du Client SSH : nom du fichier, dossier courant, liste des dossiers (<code>[..]</code>), des fichiers et des lecteurs (<code>[-C-]</code>). La case <b>Seulement les clés (*.pem, *.key, id_*)</b> est cochée au départ (les <code>.pub</code> sont écartés). Un masque tapé dans le champ (<code>*.*</code>) change le filtre ; un double clic entre dans un dossier ou choisit le fichier.</li>
	<li><b>SQLDEV.INI</b> retient le tunnel (<code>TunnelSSH=oui</code>, <code>SSHHote</code>, <code>SSHPort</code>, <code>SSHUtilisateur</code>, <code>SSHCle=oui</code>, <code>SSHFichierCle</code>), ainsi que le mot de passe SSH si la case <b>Mémoriser les mots de passe</b> est cochée. Dans l'Explorateur, le serveur s'affiche « hôte:port par SSH serveur ».</li>
	<li><b>Ligne de commande</b> : <code>/SSH hôte:port:utilisateur:mot de passe</code> ajoute un tunnel au <code>/MY</code> ou <code>/PG</code> qui précède, et <code>/SSHCLE fichier</code> lui donne une clé privée (ex. <code>SQLDEV /MY 127.0.0.1:3306:os2:secret:boutique /SSH serveur:22:moi: /SSHCLE C:\CLES\id_ed25519 REQ.SQL /RUN /OUT D:\R.TXT</code>).</li>
	<li><b>Messages d'erreur</b> précis : serveur SSH injoignable ou arrêté, mot de passe SSH incorrect, clé refusée (absente de authorized_keys), fichier de clé introuvable ou illisible, base injoignable depuis le serveur SSH (« le serveur SSH ne peut joindre 127.0.0.1:3399 (Connection refused) »). Si la question sur la clé d'hôte reste ouverte plus de deux minutes, le message rappelle qu'OpenSSH abandonne une connexion non authentifiée après ce délai.</li>
</ul>

Essais faits dans QEMU contre un serveur OpenSSH et MariaDB 10.11 sous Linux, MariaDB n'écoutant que sur une adresse locale du serveur (injoignable directement) : requêtes et arbre des objets par mot de passe ; clés Ed25519 (OpenSSH et PKCS #8), RSA 2048 bits (OpenSSH, PEM PKCS #1, PKCS #8) et RSA 4096 bits ; un résultat de 4000 lignes (2,4 Mo, plus que la fenêtre de 2 Mo du canal) ; clé chiffrée, clé non autorisée, fichier .pub, mauvais mot de passe, mauvais port SSH et mauvais port de la base, chacun avec son message.

<img width="640" height="480" alt="OS2-Zero : SQL Developer, boîte Se connecter à MariaDB ou MySQL avec le tunnel SSH et une clé privée" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SQLDEV_SSHDLG.png" />

<img width="640" height="480" alt="OS2-Zero : SQL Developer, boîte Choisir la clé privée SSH (dossier C:\CLES, seulement les clés)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SQLDEV_SSHFIC.png" />

<img width="640" height="480" alt="OS2-Zero : SQL Developer, première connexion : empreinte de la clé d'hôte du serveur SSH" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SQLDEV_SSHKEY.png" />

<img width="640" height="480" alt="OS2-Zero : SQL Developer, requête sur la table produits d'une base MariaDB jointe par le tunnel SSH (clé Ed25519)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SQLDEV_SSHCLE.png" />

<img width="640" height="480" alt="OS2-Zero : SQL Developer, deux jeux de résultats d'une base MariaDB d'un serveur Linux par le tunnel SSH (mot de passe)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SQLDEV_SSH.png" />

<b>Corrigé</b> : les champs de mot de passe des boîtes de connexion montraient le mot de passe en clair (le style ES_UNREADABLE valait 40h au lieu de 80h dans SQLDEV.PAS) ; ils montrent maintenant des astérisques. L'étiquette « Nom affiché (facultatif) », coupée dans la boîte, devient « Nom (facultatif) ».

<b>Nouveau : 127.0.0.1 inscrit d'office avec le tunnel SSH.</b> Derrière un tunnel, la base est presque toujours sur le serveur SSH lui-même : cocher <b>Passer par un tunnel SSH</b> met maintenant <b>127.0.0.1</b> dans <b>Serveur (hôte)</b> (l'ancienne valeur, par exemple 10.0.2.2, revient si on décoche la case sans avoir touché au champ ; un autre hôte vu du serveur SSH reste possible en le retapant). Avant, l'hôte proposé restait celui d'une connexion directe et la connexion échouait tant qu'on ne le corrigeait pas.

<img width="640" height="480" alt="OS2-Zero : SQL Developer, case Passer par un tunnel SSH cochée : Serveur (hôte) devient 127.0.0.1" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SQLDEV_SSH127.png" />

<b>Nouveau : barre de défilement de l'Explorateur d'objets.</b> L'arbre a une barre de défilement verticale à l'OS/2 sur son bord droit : les flèches font défiler d'une ligne, un clic dans la piste d'une page, et le curseur se glisse à la souris (la molette fait aussi défiler l'arbre). Une base de plusieurs centaines de tables se parcourt ainsi sans le clavier.

<img width="640" height="480" alt="OS2-Zero : SQL Developer, Explorateur d'objets avec sa barre de défilement (45 tables d'une base MariaDB jointe par tunnel SSH)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SQLDEV_ARBRE.png" />

<b>Nouveau : Exporter et Importer les connexions.</b> Le menu <b>Outils</b> et le menu contextuel de l'<b>Explorateur d'objets</b> (bouton 2 sur un serveur, ou dans l'espace vide de l'arbre) ont deux nouvelles commandes :

<ul>
	<li><b>Exporter les connexions...</b> : toutes les connexions de l'Explorateur sont écrites dans un fichier <code>.INI</code> au format de <code>SQLDEV.INI</code> (sections <code>[Connexion]</code> : type, hôte, port, utilisateur, base, chemin, tunnel SSH et fichier de clé), choisi dans une boîte d'enregistrement (C:\CONNEXIO.INI par défaut, case « Seulement les fichiers de connexions (*.ini) ») ; si des mots de passe sont mémorisés, SQL Developer demande s'il faut les inclure (ils ne sont qu'encodés en base64, pas chiffrés : par défaut, mieux vaut répondre Non pour un fichier qui sera transmis) ;</li>
	<li><b>Importer les connexions...</b> : les connexions d'un tel fichier (ou du <code>SQLDEV.INI</code> d'une autre machine) sont ajoutées à l'Explorateur et à <code>SQLDEV.INI</code> ; celles qui y sont déjà (même type, hôte, port, utilisateur, base et tunnel) sont sautées, et une boîte dit combien ont été importées.</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : SQL Developer, menu contextuel d'un serveur avec Exporter les connexions et Importer les connexions" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SQLDEV_CTXEXP.png" />
<img width="640" height="480" alt="OS2-Zero : SQL Developer, boîte Importer les connexions (fichier C:\CONNEXIO.INI)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SQLDEV_IMPORT.png" />

<b>Nouveau : mots de passe non mémorisés demandés à la connexion.</b> Une connexion importée sans ses mots de passe, ou relue de <code>SQLDEV.INI</code> au démarrage sans la case « Mémoriser les mots de passe », ouvre à la première requête une boîte <b>Mots de passe de la connexion</b> : mot de passe de la base (demandé une fois par session ; il peut être vide) et, avec un tunnel sans clé privée, celui du serveur SSH. Avant, seul celui du serveur SSH était demandé et la base refusait la connexion.

<img width="640" height="480" alt="OS2-Zero : SQL Developer, boîte Mots de passe de la connexion (base et serveur SSH)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SQLDEV_MDP.png" />

<b>Corrigé</b> : un texte UTF-8 avec une apostrophe ou des guillemets typographiques (’ “ ”), un tiret long (–, —), des points de suspension (…) ou le signe € s'affichait avec des « ? » dans la grille : ces signes, absents de la page de code 850, sont maintenant remplacés par leur équivalent simple (' " - ... EUR). Les lettres accentuées (é, è, ê, à, ç...) étaient et restent affichées telles quelles ; si une base montre encore des « ? » à leur place, c'est que le texte a été enregistré ainsi dans la base (par exemple par une importation dans une colonne latin1).

Essayé dans QEMU contre MariaDB d'un serveur Linux (base de 45 tables, n'écoutant que sur 127.0.0.1) par le tunnel SSH : case du tunnel (127.0.0.1, puis retour de 10.0.2.2 en décochant), défilement par les flèches, la piste et le curseur, exportation sans les mots de passe, suppression de la connexion, importation (1 importée), seconde importation (0 importée, 1 déjà présente), boîte des deux mots de passe puis requête affichant « Création » et « d’être préparée ».

<b>Nouveau : Supprimer l'enregistrement.</b> Le menu contextuel de la grille des résultats (bouton 2 sur une ligne) a une nouvelle option <b>Supprimer l'enregistrement</b> (touche <b>Suppr</b> dans la grille), qui supprime la ligne choisie de sa table, après une confirmation qui montre la table et les premières valeurs de la ligne (« La suppression est définitive »). La ligne quitte la grille, le compteur de lignes de la barre d'état diminue et l'onglet <b>Messages</b> note « (1 ligne(s) supprimée(s)) ».
<ul>
	<li><b>MariaDB et MySQL</b> : SQL Developer envoie <code>DELETE FROM `base`.`table` WHERE CAST(`col` AS CHAR) = BINARY 'valeur' AND ... LIMIT 1</code> ; chaque colonne est comparée au texte exact que le serveur a envoyé (octet par octet, ce qui marche aussi pour les nombres à virgule flottante), une valeur NULL devient <code>IS NULL</code>, les apostrophes et barres obliques inverses sont doublées, et <code>LIMIT 1</code> ne retire qu'une ligne même si la table en contient deux identiques.</li>
	<li><b>PostgreSQL</b> : <code>DELETE FROM "table" WHERE ctid = (SELECT ctid FROM "table" WHERE "col" = E'valeur' ... LIMIT 1) AND ...</code> (une seule ligne, même parmi des doublons).</li>
	<li><b>Base .MDF</b> (SQLCMD) : <code>DELETE TOP (1) FROM [table] WHERE [col] = 'valeur' ...</code>.</li>
	<li><b>Tables en fichiers</b> : un enregistrement dBASE (.DBF) d'un résultat modifiable est marqué supprimé, comme par DELETE (les autres formats, CSV, Clarion, Btrieve, ne se suppriment pas ligne à ligne).</li>
	<li>Les valeurs repartent telles qu'elles ont été reçues (UTF-8), sans passer par la page de code 850 : les lettres accentuées et les signes absents de la page 850 sont donc comparés exactement.</li>
	<li>La ligne ne quitte la grille que si le serveur confirme la suppression. Si aucune ligne n'a été supprimée (l'enregistrement a été modifié ou supprimé par ailleurs depuis la requête), ou si le serveur refuse (droits, clé étrangère...), une boîte le dit et la grille ne change pas.</li>
	<li>L'option ne s'applique qu'au résultat d'un SELECT d'<b>une seule table</b> : <code>SELECT * FROM table</code> ou <code>SELECT col1, col2 FROM table</code>, avec WHERE, ORDER BY, LIMIT ou TOP au besoin, comme la requête « 1000 premières lignes » de l'Explorateur d'objets. Pour une jointure, un GROUP BY, une colonne calculée ou un alias de colonne (AS), une boîte explique qu'il faut passer par une instruction DELETE.</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : SQL Developer, menu contextuel de la grille avec Supprimer l'enregistrement (table clients d'une base MariaDB)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SQLDEV_SUPPR_MENU.png" />

<img width="640" height="480" alt="OS2-Zero : SQL Developer, confirmation Supprimer cet enregistrement de la table essai.clients" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SQLDEV_SUPPR_CONF.png" />

<img width="640" height="480" alt="OS2-Zero : SQL Developer, ligne supprimée d'une table PostgreSQL : la grille passe à 2 lignes" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SQLDEV_SUPPR_PG.png" />

<img width="640" height="480" alt="OS2-Zero : SQL Developer, enregistrement 2 de CLIENTS.DBF supprimé (dBASE)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SQLDEV_SUPPR_DBF.png" />

Essayé dans QEMU contre MariaDB 10.11 et PostgreSQL 16 (tables d'essai) et une table dBASE sur D: : par le menu contextuel et par la touche Suppr, lignes avec lettres accentuées, apostrophe, barre oblique inverse, nombre à virgule flottante, NULL, booléen et date ; une seule ligne retirée parmi deux identiques (MariaDB et PostgreSQL) ; refus expliqué pour un résultat avec GROUP BY ; ligne déjà supprimée par ailleurs (« Aucune ligne n'a été supprimée », la grille ne change pas) ; dBASE : enregistrements 2 puis 3 marqués supprimés, absents après une nouvelle exécution. Le cas .MDF n'a pas été essayé <i>(essayé depuis, avec le SQLCMD de la demande 171 : voir le paragraphe suivant)</i>.

<b>Corrigé (demande 171) : « Supprimer l'enregistrement » sur une base .MDF.</b> Pour une base SQL Server (.MDF), SQL Developer écrit dans <code>SQLDEVQ.SQL</code> un <code>DELETE TOP (1) FROM [table] WHERE [col1] = 'valeur' AND [col2] = ...</code> qui reprend toutes les colonnes de la ligne, sur une seule ligne, et le fait exécuter par [SQLCMD.EXE](Commandes#commande-sqlcmd--clone-de-sql-server-pour-les-fichiers-mdf-sqlcmdpas). L'ancien SQLCMD analysait ce DELETE sans l'exécuter et ne répondait rien : d'après le code de SQL Developer, la ligne disparaissait alors de la grille (« Commande(s) réussie(s) ») alors que le fichier .MDF ne changeait pas. SQLCMD exécute maintenant DELETE, UPDATE et CREATE INDEX, compare une chaîne à un nombre comme SQL Server (<code>[Id] = '3'</code>, <code>[Solde] = '-45.25'</code> pour un DECIMAL) et lit une ligne de script de plus de 255 caractères en entier (elle était coupée à 254 caractères : un premier essai, avec le DELETE de 258 caractères ci-dessous, donnait « Aucune ligne n'a été supprimée »). SQL Developer n'a pas changé.

<img width="640" height="480" alt="OS2-Zero : SQL Developer, confirmation de la suppression de l'enregistrement Id = 3 de la table Clients d'une base .MDF" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SQLDEV_SUPPR_MDF_CONF.png" />

<img width="640" height="480" alt="OS2-Zero : SQL Developer, enregistrement supprimé de la base CLIENTS.MDF : la grille passe à 4 lignes" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SQLDEV_SUPPR_MDF.png" />

Essayé dans QEMU : base <code>D:\CLIENTS.MDF</code> (table Clients de 7 colonnes : INT, VARCHAR jusqu'à 80 caractères, une adresse électronique NULL, DECIMAL(9,2) négatif), ouverte par <code>SQLDEV D:\CLIENTS.MDF D:\Q.SQL /RUN</code> (<code>SELECT * FROM Clients</code>) ; clic sur la ligne 3, touche Suppr, confirmation (Oui) : « Enregistrement supprimé. », la grille passe à 4 lignes ; F5 relit la table : 4 lignes ; <code>SQLCMD -S D:\CLIENTS.MDF -q "SELECT Id, Nom, Solde FROM Clients"</code> donne bien les lignes 1, 2, 4 et 5. Le DELETE envoyé faisait 258 caractères.

## PascalFlow (PF.PAS)


Le dossier <b>Developer Kit</b> contient aussi <b>PascalFlow</b> (PF.EXE, icône de cartes reliées et d'un crochet vert), un outil de flux d'automatisation dans l'esprit de Power Automate, avec l'apparence d'OS/2 : fenêtre de Presentation Manager à bordure de taille, menus déroulants d'OS/2 (<b>Fichier</b>, <b>Edition</b>, <b>Affichage</b>, <b>Flux</b>, <b>Exécuter</b>, <b>?</b>), menus contextuels du bouton 2, barre d'outils et barre d'état. Un seul fichier source, PF.PAS, compilé par OS2PC, sans dépendance externe.

<img width="1024" height="768" alt="OS/2-0 : PascalFlow, le flux Compter exécuté (Faire jusqu'à, variables) : un crochet vert sur chaque action" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PASCALFLOW.png" />

<ul>
	<li><b>Le flux</b> (au centre) : un déclencheur (<i>Déclencher manuellement un flux</i>, avec jusqu'à trois entrées demandées au lancement) puis des actions, des cartes reliées par des flèches. Une <b>Condition</b> se partage en deux branches, <b>Vrai</b> et <b>Faux</b>, qui se rejoignent ensuite ; <b>Appliquer à chacun</b> (une liste séparée par ;) et <b>Faire jusqu'à</b> (une condition et un nombre maximal de tours) contiennent les actions répétées. Un bouton <b>+</b> sur chaque flèche insère une action à cet endroit (ou colle le presse-papiers).</li>
	<li><b>À gauche</b>, la barre verticale des actions qu'on greffe au flux : Variables (Initialiser, Définir, Incrémenter, Décrémenter, Ajouter à une variable, Composer), Contrôle (Condition, Appliquer à chacun, Faire jusqu'à, Attendre, Terminer), Fichiers (Lire, Écrire, Copier, Supprimer, Créer un dossier, Lister les fichiers), Interaction (Afficher un message, Demander une valeur, Écrire dans le journal), Système (Lancer un programme, Date et heure). Un clic ajoute l'action après celle qui est choisie ; on peut aussi la glisser sur un +.</li>
	<li><b>À droite</b>, les propriétés de l'action courante : le titre de sa carte, ses paramètres (champs de saisie, ou liste de choix pour l'opérateur, le type ou le statut) et le résultat de sa dernière exécution ; sans action choisie, le nom du flux.</li>
	<li><b>Menus contextuels</b> (bouton 2, ou le bouton … de la carte) : Copier, Couper, Coller après, Dupliquer, Supprimer, Monter, Descendre, Désactiver (l'action est alors ignorée), Renommer, Ajouter une action après. Une carte se déplace aussi en la glissant sur un +. Annuler et Rétablir (Ctrl+Z, Ctrl+Y) gardent quarante états.</li>
	<li><b>Valeurs</b> : <code>@{Compteur}</code> est remplacé par la valeur d'une variable, <code>@{Total + Compteur}</code>, <code>@{Compteur mod 2}</code> ou <code>@{toUpper(Nom) &amp; '!'}</code> par celle d'une expression (opérateurs + - * / mod &amp; = &lt;&gt; &lt; &gt; and or not ; fonctions concat, length, toUpper, toLower, trim, substring, replace, indexOf, contains, startsWith, endsWith, add, sub, mul, div, min, max, int, if, equals, empty, utcNow, count, item, first, last, rand, variables).</li>
	<li><b>Tester</b> (F5) exécute le flux pas à pas, en suivant l'action en cours ; <b>Exécuter manuellement</b> (Ctrl+F5) d'un trait. Un <b>crochet vert</b> marque chaque action par laquelle le flux est passé ; un <b>X rouge</b> marque l'action qui a échoué (fichier introuvable, variable inconnue, expression fausse...) ou qui a arrêté le flux en faute (Terminer avec Échec ou Annulé, Arrêter), ainsi que les conditions et boucles qui la contiennent. La barre d'état donne le résultat et la durée ; le journal de l'exécution et les variables se consultent par le menu.</li>
	<li><b>PascalFlow n'est pas un service</b> : un flux ne s'exécute qu'à la main, et tout s'arrête quand on ferme le programme.</li>
</ul>

<img width="1024" height="768" alt="OS/2-0 : PascalFlow, un flux en échec : X rouge sur la condition qui contient l'action fautive" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PASCALFLOW_ECHEC.png" />

Le fichier d'un flux (<b>.pf</b>) est un <b>programme Pascal</b> : chaque action est une instruction (<code>InitialiserVariable('Compteur', 'Entier', '0');</code>), une Condition est un <code>If Condition(...) Then ... Else ...</code>, Appliquer à chacun un <code>For Element In Liste(...) Do</code>, Faire jusqu'à un <code>Repeat ... Until Condition(...) Or Limite(...)</code> ; le titre de chaque carte est dans le commentaire <code>{ @ ... }</code> qui la précède (<code>{ @- ... }</code> : action désactivée). <b>Affichage → Code Pascal</b> (F12) montre ce texte, coloré, tel qu'il sera enregistré. Le presse-papiers échange aussi les actions sous forme de Pascal. <b>Fichier → Exemples</b> charge trois flux (Bonjour, Compter jusqu'à 10, Inventaire d'un dossier) ; <code>PF fichier.pf /RUN /OUT journal</code> exécute un flux sans intervention et écrit son journal (essais automatiques).

<img width="1024" height="768" alt="OS/2-0 : PascalFlow, menu contextuel d'une action" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PASCALFLOW_MENU.png" />

<img width="1024" height="768" alt="OS/2-0 : PascalFlow, le flux en Pascal (Affichage, Code Pascal)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PASCALFLOW_CODE.png" />

Écrire PascalFlow a rappelé que, dans un commentaire entre accolades, une accolade fermante (par exemple celle de <code>@{...}</code>) termine le commentaire : la documentation du source est donc entre <code>(*</code> et <code>*)</code>.

## Visual Pascal (VP.PAS)


Le dossier <b>Developer Kit</b> contient aussi <b>Visual Pascal</b> (VP.EXE, icône d'une feuille en conception à côté d'une boîte à outils), un environnement de développement visuel dans l'esprit de Visual Basic 6, où le langage est le <b>Pascal</b> et le compilateur est <b>OS2PC.EXE</b>, celui d'OS/2-0. L'apparence est celle d'OS/2 : fenêtre de Presentation Manager à bordure de taille, menus déroulants d'OS/2 (<b>Fichier</b>, <b>Edition</b>, <b>Affichage</b>, <b>Projet</b>, <b>Format</b>, <b>Exécution</b>, <b>?</b>), menus contextuels du bouton 2 et barre d'état. Un seul fichier source, VP.PAS, compilé par OS2PC, sans dépendance externe.

<img width="1024" height="768" alt="OS/2-0 : Visual Pascal, la feuille de l'exemple Calculatrice en conception, le bouton = choisi et ses propriétés" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/VISUALPASCAL.png" />

<ul>
	<li><b>En haut</b>, la barre d'icônes horizontale : nouveau projet, ajouter une feuille, ouvrir, enregistrer, couper, copier, coller, annuler, rétablir, exécuter (F5), arrêter, afficher le code (F7), afficher l'objet (Maj+F7), créer l'EXE, aide.</li>
	<li><b>À gauche</b>, la boîte à outils verticale des contrôles : pointeur, <b>Label</b>, <b>TextBox</b>, <b>CommandButton</b>, <b>Frame</b>, <b>CheckBox</b>, <b>OptionButton</b>, <b>ListBox</b>, <b>ComboBox</b> et <b>Timer</b>. On choisit un outil et on trace le contrôle sur la feuille (ou on double-clique l'outil).</li>
	<li><b>Au centre</b>, la feuille en conception, dessinée comme une fenêtre d'OS/2 sur une grille de points de 8 pixels : poignées pour déplacer et redimensionner (souris, ou flèches et Maj+flèches), Suppr, couper, copier et coller des contrôles, premier et arrière-plan, alignement sur la grille et centrage (menu Format), annulation des modifications.</li>
	<li><b>À droite</b>, l'explorateur de projet (le projet et ses feuilles) et la fenêtre des <b>Propriétés</b> du contrôle choisi, en ordre alphabétique avec (Name) en tête : Name, Caption, Text, Left, Top, Width, Height, Enabled, Visible, Alignment, Locked, Value, List, Interval ; un clic sur la valeur l'édite (Entrée valide), les valeurs à choix (True/False, alignement) s'ouvrent en liste ou changent au double clic ; la description de la propriété s'affiche dessous.</li>
	<li><b>Le code</b> : un double clic sur un contrôle crée et ouvre la procédure de son événement (Command1_Click, Text1_Change, Form1_Load, Timer1_Timer, List1_DblClick...). Les listes <b>Objet</b> et <b>Procédure</b> en haut de la fenêtre de code mènent aux événements de chaque contrôle ; l'éditeur colore le Pascal (mots réservés, chaînes, commentaires, propriétés et méthodes des contrôles), garde l'annulation, cherche (Ctrl+F, F3) et renomme les procédures d'événements quand on renomme un contrôle.</li>
</ul>

<img width="1024" height="768" alt="OS/2-0 : Visual Pascal, la fenêtre de code de la feuille (procédure CmdEgal_Click, listes Objet et Procédure)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/VISUALPASCAL_CODE.png" />

Comme en Visual Basic, le code accède aux contrôles par leurs propriétés et méthodes : <code>Text1.Text := Text1.Text + '7';</code>, <code>List1.AddItem('Ligne');</code>, <code>If Check1.Value = 1 Then ...</code>, <code>Me.Caption := 'Titre';</code>, <code>Form2.Show;</code>. Visual Pascal réécrit ces accès en appels de sa bibliothèque d'exécution (<code>VPSetText(Text1, VPText(Text1) + '7');</code>), ajoute cette bibliothèque (création des fenêtres et des contrôles de PM, aiguillage des événements) et le code des feuilles dans un programme Pascal complet (<b>Affichage → Programme généré</b> le montre), puis <b>Exécution → Exécuter</b> (F5) le compile avec OS2PC.EXE en arrière-plan et lance le programme ; <b>Arrêter</b> le termine. Les erreurs d'OS2PC s'affichent dans la fenêtre <b>Messages</b>, ramenées à la feuille et à la ligne du code de l'utilisateur ; un clic y conduit. Un identificateur non déclaré, qu'OS2PC accepte comme variable implicite, est traité comme une erreur. <b>Fichier → Créer l'EXE</b> produit un exécutable autonome.

<img width="1024" height="768" alt="OS/2-0 : Visual Pascal, la Calculatrice compilée par OS2PC et exécutée (7 + 8 = 15, puis 1 - 4 = -3, ruban)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/VISUALPASCAL_EXEC.png" />

<b>Fichier → Exemples</b> charge la <b>Calculatrice</b> (pavé numérique, quatre opérations, changement de signe, racine carrée, ruban des calculs dans une ListBox qu'une CheckBox active) et la <b>Démonstration</b> des contrôles (TextBox dont l'événement Change modifie le titre de la feuille, boutons d'option groupés par un Frame, ComboBox, ListBox, Timer qui affiche l'heure, MsgBox et MsgBoxOuiNon). Les fonctions IntToStr, StrToInt, StrToFloat, FloatToStr, Heure, DateDuJour, MsgBox, MsgBoxOuiNon et Quitter sont fournies. Le projet s'enregistre dans un fichier texte <b>.VPP</b> (les feuilles, leurs contrôles et leurs propriétés, puis le code de chaque feuille). <code>VP /EXEMPLE CALCULATRICE /MAKE D:\CALC.EXE /LOG D:\VP.LOG</code> génère et compile un projet sans intervention (essais automatiques) ; <code>/RUN</code> le compile et l'exécute.

<img width="1024" height="768" alt="OS/2-0 : Visual Pascal, l'exemple Démonstration exécuté (boutons d'option dans un cadre, heure par un Timer, MsgBox)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/VISUALPASCAL_DEMO.png" />

Écrire Visual Pascal a montré un autre piège d'OS2PC : le résultat d'une fonction de type <code>String</code> affecté en tête de la fonction (<code>LoadFromBuf := '';</code>) est écrasé par les appels de fonctions de chaînes qui suivent ; le résultat est donc gardé dans une variable locale et affecté à la fin. Et <code>SetStdHandle</code>, qui redirige la sortie d'OS2PC vers un fichier, n'accepte que les descripteurs ouverts par l'unité d'exécution Pascal (<code>Rewrite</code>), pas ceux de <code>DosOpen</code>.

## Zero GW-BASIC (APPS/GWBASIC.PAS)


Le dossier <b>Developer Kit</b> contient <b>Zero GW-BASIC</b> (GWBASIC.EXE, icône d'un moniteur d'ordinateur personnel avec l'invite Ok), l'interpréteur GW-BASIC du dépôt <b>GWBASIC-0</b> (GWBASIC.PAS, version 0.83) porté sur Presentation Manager. Le programme d'origine, écrit pour Turbo Pascal et Free Pascal, s'appuyait sur les unités Crt, Graph et Printer ; dans OS2-Zero, une couche placée dans le même fichier les remplace :

<ul>
	<li><b>Écran</b> : une image en mémoire de 640 × 400 points en 16 couleurs (palette EGA modifiable par PALETTE et COLOR), recopiée dans la fenêtre par GpiDrawBits ; le mode texte de 80 ou 40 colonnes sur 25 lignes avec la police de la carte VGA (VioGetFont), la ligne des touches de fonction en bas et le curseur clignotant ; les graphiques SCREEN 1 et 7 (320 × 200), 2 et 8 (640 × 200) et 9 (640 × 350) avec PSET, LINE, CIRCLE, PAINT, DRAW, GET, PUT, VIEW et WINDOW.</li>
	<li><b>Menus d'OS/2</b> : <b>Fichier</b> (Nouveau, Ouvrir..., Enregistrer, Enregistrer sous..., Quitter), <b>Édition</b> (Copier l'écran dans le presse-papiers, Coller le texte tapé à l'invite), <b>Programme</b> (Lister, Exécuter, Continuer, Interrompre, Trace, Effacer l'écran), <b>Options</b> (Touches de fonction, 80 ou 40 colonnes, Mode texte) et <b>Aide</b> (Utilisation, Mots réservés, À propos). Les commandes des menus sont tapées à l'invite Ok, comme si l'utilisateur les avait écrites (LOAD, SAVE, LIST, RUN, CONT, TRON...).</li>
	<li><b>Fichiers</b> : la boîte Ouvrir ou Enregistrer d'OS2-Zero choisit le programme .BAS ; fermer la fenêtre (ou SYSTEM) propose d'enregistrer un programme modifié. Lancé sans programme, GW-BASIC se place dans <b>C:\GWBASIC</b>, où sont rangés les exemples : TABLE.BAS (tables de multiplication, PRINT USING), DEVINE.BAS (devinez le nombre, INPUT et RND), FONCTION.BAS (DEF FN, GOSUB, DATA, chaînes), DEMOEGA.BAS (SCREEN 9 en 16 couleurs), SPIRALE.BAS (SCREEN 2) et MUSIQUE.BAS (PLAY et SOUND). Avec un nom de fichier, <code>GWBASIC TABLE.BAS</code> exécute le programme.</li>
	<li><b>Son</b> : BEEP, SOUND et PLAY passent par la carte son (MdmPlay de MDM.DLL, onde carrée) ou, à défaut, par le haut-parleur (DosBeep). <b>SHELL</b> ouvre une session OS/2 (CMD.EXE) dans une fenêtre. LPRINT et LLIST écrivent dans GWBASIC.PRN.</li>
	<li><b>Clavier</b> : Ctrl+C, Ctrl+Pause et le menu Programme → Interrompre arrêtent le programme (« Interrompu à la ligne n ») ; ON KEY, ON TIMER et INKEY$ restent possibles : un programme en marche laisse PM traiter ses messages à intervalles réguliers, sans fil séparé, et ne bloque donc pas le bureau.</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : GW-BASIC, programme FONCTION.BAS listé puis exécuté" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/GWBASIC.png" />

<img width="640" height="480" alt="OS2-Zero : GW-BASIC, graphiques EGA de DEMOEGA.BAS (SCREEN 9, LINE, CIRCLE, PSET)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/GWBASIC_EGA.png" />

<img width="640" height="480" alt="OS2-Zero : dossier Developer Kit avec l'icône de GW-BASIC" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/GWBASIC_DEVKIT.png" />

Porter GW-BASIC a montré un défaut d'OS2PC : dans un <code>With</code>, un champ portant le nom d'une fonction prédéfinie (<code>Pos</code>, <code>Pred</code>, <code>Sin</code>...) était lu comme la fonction et non comme le champ (<code>With ForStk[I] Do CurrPos := Pos</code> donnait l'adresse de la routine POS, si bien que NEXT finissait en « Erreur de syntaxe »). Le champ masque maintenant la fonction, comme en Pascal. La même correction répare deux programmes déjà livrés : la fiche d'un employé de Sample Accounting (le champ SIN, numéro d'assurance sociale) et l'écriture des images compressées par Acrodoc (le champ Pred, prédicteur PNG d'un flux FlateDecode).

<b>Corrigé</b> : <code>SHELL "commande"</code> ouvre une fenêtre OS/2 qui attend maintenant une touche à la fin (<code>CMD /C commande &amp; PAUSE</code>) ; avant, « /C PAUSE » était passé à la commande comme paramètre et la fenêtre se fermait aussitôt. Même correction dans Zero QBasic. Voir <a href="Commandes#commandes-enchaînées-de-cmdexe----et--nouveau">Commandes enchaînées de CMD.EXE</a>.

<b>Nouveau (plein écran).</b> Tapé à l'invite d'une session OS/2 <b>plein écran</b> (<code>gwbasic</code> ou <code>gwbasic PROG.BAS</code>), GW-BASIC reste maintenant dans cette session, comme le GW-BASIC du DOS : pas de fenêtre de Presentation Manager ni de menus OS/2. Avant, il ouvrait sa fenêtre sur le bureau, qui passait au premier plan. Lancé depuis le dossier Developer Kit, ou depuis une fenêtre OS/2 du bureau, il garde sa fenêtre et ses menus ; <code>gwbasic /PM</code> force la fenêtre. Au démarrage, GW-BASIC regarde si la session qui le lance est au premier plan et n'est pas celle de Presentation Manager (<code>KrnSesCtl</code> 1, 9 et 10). Dans ce cas, il n'appelle pas <code>WinInitialize</code>, qui l'aurait fait passer dans la session de PM. En plein écran :
<ul>
	<li><b>Texte</b> : le vrai mode texte de 80 × 25 de la session (<code>VioWrtCellStr</code>, seules les lignes changées sont réécrites), avec les 16 couleurs, le clignotement de <code>COLOR</code> et le curseur matériel : souligné quand GW-BASIC attend une touche, caché quand un programme s'exécute.</li>
	<li><b>Graphiques</b> : <code>SCREEN 1, 2, 7, 8, 9</code> et <code>WIDTH 40</code> passent en VGA 640 × 480 en 16 couleurs (<code>VioSetMode</code>). L'image de 640 × 400 est centrée et écrite par plans de 32 bits ; seuls les mots qui ont changé sont envoyés. <code>PALETTE</code> va au DAC. <code>SCREEN 0</code> revient au mode texte. Après Alt+Échap ou Ctrl+Échap, le mode est remis et l'écran redessiné au retour dans la session.</li>
	<li><b>Clavier</b> : <code>KbdCharIn</code>, qui gère les touches de fonction, les flèches, Alt + lettre et la disposition du clavier. <b>Ctrl+Break</b> (Ctrl+Pause) et Ctrl+C interrompent un programme (« Interrompu à la ligne n »). KBDCALLS ne rend pas Ctrl+Break : GW-BASIC lit l'indicateur que le noyau tient pour la session (<code>KrnKbdCtl 11</code>, voir <a href="Commandes#cmdexe-en-plein-écran--défilement-scintillement-et-ctrlc-corrigé">CMD.EXE</a>).</li>
	<li><b>SHELL</b> : la commande (<code>SHELL "DIR"</code>) ou CMD.EXE (<code>SHELL</code> seul, retour par EXIT) s'exécute dans la même session, et GW-BASIC attend qu'elle se termine, comme sous le DOS. Ce que la commande a écrit reste à l'écran (relu par <code>VioReadCellStr</code>), et l'invite Ok suit dessous.</li>
	<li><b>SYSTEM</b> rend la main à CMD.EXE dans la même session : l'écran reste tel quel, sauf la ligne des touches de fonction, qui est effacée, et l'invite <code>[C:\]</code> revient sous la dernière ligne. <code>gwbasic /?</code> affiche l'aide sur la console.</li>
</ul>

Essais dans QEMU, depuis une session plein écran :
<ul>
	<li>Un programme <code>FOR</code> / <code>COLOR</code> / <code>PRINT</code> affiche ses lignes en couleurs et défile en mode texte.</li>
	<li>Une boucle sans fin (<code>10 PRINT "BOUCLE";: GOTO 10</code>) s'arrête par Ctrl+Pause.</li>
	<li><code>SCREEN 9</code> avec <code>CIRCLE</code> et <code>LINE ... BF</code> s'affiche en VGA, puis <code>SCREEN 0</code> revient au texte.</li>
	<li><code>SHELL "VER"</code> laisse sa sortie à l'écran, puis <code>SYSTEM</code> rend la main à CMD.EXE, où <code>VER</code> répond normalement.</li>
	<li><code>gwbasic /PM</code>, tapé dans la même session, ouvre toujours la fenêtre de PM avec ses menus. Le lancement depuis l'icône du dossier Developer Kit suit ce même chemin : le programme y est déjà dans la session de PM. Il n'a pas été refait dans cet essai.</li>
</ul>

<img width="640" height="480" alt="GW-BASIC en plein écran : programme en couleurs dans le mode texte de la session" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/GWBASIC_PLEIN.png" />
<img width="640" height="480" alt="GW-BASIC en plein écran : SCREEN 9 en VGA 640 x 480" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/GWBASIC_PLEIN9.png" />
<img width="640" height="480" alt="GW-BASIC en plein écran : SCREEN 0, SHELL &quot;VER&quot; dans la même session" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/GWBASIC_SHELL.png" />

<b>Nouveau nom : Zero GW-BASIC.</b> Comme Zero QBasic, l'interpréteur s'appelle maintenant <b>Zero GW-BASIC</b> partout où son nom est visible : objet du dossier Developer Kit (et ses traductions dans les langues du bureau), titre de la fenêtre, bannière de l'écran (« Zero GW-BASIC 0.83 »), menu Aide (Utilisation de Zero GW-BASIC, À propos de Zero GW-BASIC) et boîtes de message. La commande reste <code>GWBASIC</code> (GWBASIC.EXE) et le langage reste compatible GW-BASIC.

<b>Corrigé</b> : le texte de la boîte À propos dépassait 255 caractères et était coupé (« … sur Pres ») ; il est raccourci et s'affiche en entier.

<img width="640" height="480" alt="OS2-Zero : dossier Developer Kit avec l'objet Zero GW-BASIC" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/GWBASIC_ZERO_DEVKIT.png" />

<img width="640" height="480" alt="OS2-Zero : la boîte À propos de Zero GW-BASIC" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/GWBASIC_ZERO_APROPOS.png" />

## Macro Assembler (MASM.PAS)


<b>MASM.EXE</b> est le macro assembleur 8086 du dépôt <b>DEV-COOLS</b> (MASM.PAS), un clone de Microsoft Macro Assembler 5.x, porté sur OS2-Zero. C'est une commande en mode texte (fenêtre OS/2 ou plein écran) : un exécutable 32 bits produit par OS2PC qui assemble du code 8086 (16 bits). Elle n'a pas d'icône sur le bureau : on la tape à l'invite de CMD.EXE.
<ul>
	<li><b>Syntaxe</b> : <code>MASM [options] source[.ASM] [obj[.OBJ] [lst[.LST] [crf]]]</code> ; <code>MASM /?</code> affiche toutes les options (listage, références croisées, majuscules et minuscules, symboles /Dnom=valeur, niveau d'avertissement /W0 à /W2, mode silencieux /T...).</li>
	<li><b>Langage</b> : deux passes (références avant), segments et groupes, ASSUME, PROC et ENDP, EQU, = et TEXTEQU, macros avec paramètres et étiquettes LOCAL, REPT, IRP et IRPC, STRUC, blocs IF/IFDEF/IFB imbriqués, INCLUDE, PUBLIC et EXTRN ; le .OBJ est au format OMF d'Intel (LINK, TLINK, WLINK).</li>
	<li><b>/EXE</b> : en plus du .OBJ, MASM écrit un exécutable MS-DOS (MZ) d'un seul module, sans passer par l'éditeur de liens (LINK.EXE, plus bas, lie les .OBJ de plusieurs modules). <code>MASM /EXE FIBO</code> puis <code>FIBO</code> : le programme s'exécute dans la machine virtuelle DOS d'OS2-Zero, dans la même fenêtre.</li>
	<li><b>Exemples</b> dans <b>C:\MASM</b> : HELLO.ASM (INT 21h, fonction 09h), ARITH.ASM (addition, soustraction, multiplication et division, affichage décimal), FIBO.ASM (les 20 premiers nombres de Fibonacci), MACRO.ASM (macros AFFICHE, ABS_AX avec LOCAL et CHIFFRE) et CALLSUB.ASM (sous-programme et paramètres passés par la pile). Tous terminent par INT 21h fonction 4Ch, qui convient à un .EXE.</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : MASM /EXE ARITH puis ARITH dans une fenêtre OS/2" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/MASM.png" />

<b>Nouveau (Assembler Developer).</b> MASM se pilote aussi depuis Presentation Manager : <a href="#assembler-developer-appsasmdevpas">Assembler Developer</a> (dossier Developer Kit) édite les sources 8086 en couleurs, les assemble par F9 (<code>MASM /EXE</code>, ou MASM puis <code>LINK /TINY</code> pour un .COM) et les exécute par Ctrl+F9 dans une fenêtre OS/2.

Le port a demandé quelques corrections :
<ul>
	<li><b>OS2PC</b> : <code>Assign</code>, <code>Reset</code>, <code>Eof</code> et <code>ReadLn</code> sur un fichier qui est un champ d'un <code>With</code> (<code>With IncStack[Top] Do Reset(F)</code>), ainsi que <code>Read</code> et <code>Write</code> sur un fichier désigné par un élément de tableau ou un champ (<code>WriteLn(St[2].F, ...)</code>), visaient une mauvaise adresse (MASM finissait en « Runtime error 103 » dès la première passe). La même correction répare les fichiers de <b>GW-BASIC</b> : PRINT#, WRITE#, INPUT# et LINE INPUT# (<code>Write(FT[N], ...)</code> dans GWBASIC.PAS) écrivent et relisent maintenant leurs données.</li>
	<li><b>MASM.PAS</b> : les étiquettes LOCAL d'une macro écrites en minuscules n'étaient pas remplacées, et leur compteur n'était pas remis à zéro entre les deux passes (« Erreur de phase ») ; une variable désignée sans <code>PTR</code> prenait toujours la taille d'un octet (<code>MUL val_b</code>, avec <code>val_b DW 56</code>, multipliait par l'octet bas : F6 au lieu de F7), elle prend maintenant la taille de sa déclaration (DB, DW, DD).</li>
	<li><b>Noyau</b> : les millisecondes de GetLocalTime n'étaient pas alignées sur la seconde de l'horloge CMOS (MASM affichait parfois une durée de 86399,9 s) ; un programme DOS lancé à l'invite d'une fenêtre OS/2 commence maintenant à la ligne du curseur de CMD.EXE au lieu d'écrire sur les premières lignes, et l'invite revient sous ce qu'il a affiché.</li>
</ul>

<b>Corrigé (objets OMF conformes, MASM.PAS 1.1).</b> Les fichiers .OBJ de MASM suivent maintenant la norme OMF d'Intel et se lisent comme ceux de TASM, de NASM (<code>-f obj</code>) ou de Turbo Pascal. MASM.PAS 1.0 écrivait des enregistrements FIXUPP que <a href="#désassembleurs-de-dev-cools-14-commandes">DISOBJ</a> et tout éditeur de liens conforme lisaient de travers (ARITH, FIBO et MACRO.OBJ donnaient le code 2 dans DISOBJ, HELLO.OBJ était décodé faux) ; seul LINK s'en sortait, grâce à une lecture spéciale des objets « Assembled by MASM.PAS 1.0 ». Ce qui a changé :
<ul>
	<li><b>Mot LOCAT</b> d'une correction : il était écrit octet de poids faible d'abord (<code>ObjPutWord</code>) ; l'OMF veut d'abord l'octet fort (bit 7 = 1, bit M, type d'emplacement, deux bits hauts de l'offset), puis l'octet bas de l'offset. Les corrections de segment (base) ont maintenant M = 1.</li>
	<li><b>FIXDAT</b> : la méthode de cadre F0 (segment) était annoncée sans l'indice du segment du cadre ; MASM écrit maintenant F5 (cadre donné par la cible), qui n'a pas de donnée de cadre. Le déplacement de la cible n'est plus répété dans le FIXUPP : il est dans les octets du LEDATA, auxquels l'éditeur de liens ajoute la valeur calculée (comme le MASM de Microsoft).</li>
	<li><b>DGROUP</b> : son nom était vide dans LNAMES (un <code>With grp_table[..] Do name := name</code> copiait le champ sur lui-même) ; <code>MOV AX,@DATA</code> corrige maintenant le groupe DGROUP (cible GRPDEF) ; MASM 1.0 visait un segment (SEGDEF) qui portait par hasard le numéro voulu, _DATA, parce que le groupe sans nom était recréé à chaque passe.</li>
	<li><b>MODEND</b> n'a plus d'octet 00h de trop ; les corrections notées pendant la passe 1 (à l'offset 0) ne sortent plus en tête du premier FIXUPP ; un emplacement corrigé n'est jamais à cheval sur deux LEDATA, et un FIXUPP trop long est coupé en plusieurs enregistrements (un programme de 400 références à des variables, BIGFIX, était refusé par MASM 1.0 : « Record OMF trop grand »).</li>
</ul>
Le commentaire de l'objet dit « Assembled by MASM.PAS 1.1 » : LINK lit ces objets par son chemin ordinaire et reconnaît encore les anciens objets 1.0. Le code et les données (LEDATA) des exemples sont les mêmes qu'avant, et <code>MASM /EXE</code> donne les mêmes exécutables.

Essais (sous Linux avec Free Pascal, puis dans OS2-Zero sous QEMU) : les six exemples de <code>C:\MASM</code> s'assemblent et DISOBJ les lit tous sans erreur (code 0, il en donnait 2 pour ARITH, FIBO et MACRO), avec les bonnes cibles (<code>BASE GRP(DGROUP)</code>, <code>OFFSET SEG(_DATA)</code>) ; liés par LINK (MS-DOS, <code>/TINY</code> pour COMHELLO, NE), ils donnent des programmes identiques octet pour octet à ceux tirés des objets 1.0 (vérifié par <code>cmp</code> sous Linux et par COMP dans OS2-Zero), et HELLO, ARITH, CALLSUB, FIBO, MACRO, COMHELLO s'exécutent dans une fenêtre OS/2. Un objet produit par NASM 2.16 (<code>nasm -f obj</code> : cadre F1 DGROUP, appel proche d'un externe relatif à l'emplacement, pointeur 16:16) lié avec un module de MASM (procédure PUBLIC) et un objet aux corrections par THREAD donnent aussi des programmes qui fonctionnent.

<img width="640" height="480" alt="OS2-Zero : DISOBJ HELLO.OBJ, objet de MASM 1.1 aux FIXUPP conformes à l'OMF" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/MASM_DISOBJ.png" />

<img width="640" height="480" alt="OS2-Zero : programmes liés par LINK à partir d'objets de MASM 1.1 et de NASM, exécutés dans une fenêtre OS/2" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/MASM_LINK_OMF.png" />

Limites qui restaient en version 1.1 (corrigées en version 1.2, paragraphe suivant) : MASM n'écrivait pas de correction pour une donnée relogeable (<code>DW etiquette</code>, <code>DD etiquette</code>, <code>DW SEG x</code>) ni pour une référence à un symbole EXTRN (pas de cible EXTDEF : un programme de plusieurs modules appelait les procédures PUBLIC de MASM depuis un autre module, pas l'inverse) ; les offsets d'une référence à une variable étaient relatifs à son segment (cadre F5), pas au groupe DGROUP, comme avec <code>MASM /EXE</code> : c'était juste pour les variables de _DATA, premier segment de DGROUP.

<b>Corrigé (demande 168) : EXTRN et données relogeables, MASM.PAS 1.2.</b> MASM 1.1 n'écrivait de correction (FIXUPP) que pour <code>MOV AX,@DATA</code> et pour un opérande mémoire direct (<code>LEA DX,msg</code>). Une donnée qui contient une adresse et toute référence à un symbole <code>EXTRN</code> restaient sans correction : <code>CALL ECRIRE</code> vers un EXTRN était assemblé <code>E8 F5 FF</code> (un saut au début de son propre segment), <code>DW msg</code> gardait l'offset du seul module, et LINK écrivait un programme qui bouclait sans rien afficher ; <code>CALL DWORD PTR p</code> était refusé (« Label indefini dans saut : DWORD ») et <code>MOV AX,SEG x</code> d'un EXTRN donnait l'erreur L2033 de LINK. MASM 1.2 écrit maintenant une correction pour toute valeur relogeable :

<ul>
	<li><b>Données</b> : <code>DW etiquette</code>, <code>DW OFFSET x</code> (OFFSET), <code>DW SEG x</code> et <code>DW DGROUP</code> (BASE, segment relogé), <code>DD etiquette</code> (POINTER, pointeur lointain seg:off), <code>DB OFFSET x</code> (LOBYTE), <code>DW etiquette</code> répété par <code>DUP</code>, et les mêmes pour une variable ou une procédure d'un autre module.</li>
	<li><b>EXTRN</b> <code>nom:NEAR</code>, <code>FAR</code>, <code>BYTE</code>, <code>WORD</code>, <code>DWORD</code>, <code>ABS</code> : MASM écrit l'EXTDEF et chaque référence vise cet EXTDEF (méthode T2/T6 de l'OMF) : <code>CALL</code> et <code>JMP</code> proches (déplacement relatif à l'emplacement, bit M = 0), <code>CALL</code> et <code>JMP</code> lointains (<code>9A</code>/<code>EA</code> et un pointeur 16:16), <code>MOV AX,var_ext</code>, <code>MOV AX,OFFSET ext</code>, <code>MOV AX,SEG ext</code>, <code>CMP WORD PTR ES:var_ext,3</code> ; une constante <code>EXTRN nom:ABS</code> est un immédiat. Un CALL ou un JMP proche vers un autre segment du même module est aussi corrigé.</li>
	<li><b>Immédiats</b> : <code>OFFSET x</code> dans <code>MOV</code>, <code>PUSH</code>, <code>ADD</code>, <code>SUB</code>, <code>CMP</code>, <code>TEST</code> garde sa correction (forme 16 bits de l'instruction).</li>
	<li><b>Cadre</b> : comme le MASM de Microsoft, une référence à une variable d'un segment de DGROUP est relative au groupe (cadre F1 DGROUP) quand un ASSUME désigne ce groupe (c'est le cas après <code>.MODEL</code>) ; sinon le cadre est celui de la cible (F5). <code>DGROUP:x</code> ou <code>SEGMENT:x</code> impose le cadre. Les offsets des variables de <code>_BSS</code>, <code>CONST</code> ou de la pile sont donc justes même quand <code>_DATA</code> n'est pas le premier segment du groupe.</li>
	<li><b>Instructions</b> : <code>CALL</code>/<code>JMP</code> indirects (<code>CALL DWORD PTR p</code>, <code>CALL tproc[BX]</code>, <code>JMP WORD PTR CS:[BX]</code>), <code>SHORT</code>, <code>NEAR PTR</code>, <code>FAR PTR</code> ; <code>RET</code> dans une <code>PROC FAR</code> donne <code>RETF</code> ; <code>RETF</code> et <code>RETN</code> sont justes (RETF donnait un RET proche) ; le préfixe de segment (<code>ES:</code>, <code>CS:</code>) est écrit avant l'opcode (il l'était après, ou perdu pour <code>ES:[BX]</code>) ; <code>etiquette[BX]</code>.</li>
	<li><b>Au passage</b> : <code>DW ?</code> et <code>DUP (?)</code> étaient refusés (« Symbole indefini : ? ») ; la taille d'un <code>DUP</code> n'était comptée qu'une fois pendant la passe 1 (SEGDEF trop court, « Erreur de phase » pour les étiquettes suivantes) ; un segment cité par <code>GROUP</code> avant sa directive <code>SEGMENT</code> perdait sa classe et sa combinaison (une pile <code>STACK</code> devenait <code>PUBLIC</code>).</li>
	<li><b>MASM /EXE</b> applique les mêmes corrections dans l'exécutable d'un seul module : segments rangés code, autres segments, DGROUP ; table de relogement MZ pour <code>SEG</code>, <code>DW DGROUP</code> et les pointeurs lointains. Un EXTRN y est refusé avec un message clair : assembler sans /EXE et lier avec LINK.</li>
</ul>

Deux nouveaux exemples dans <code>C:\MASM</code> : <b>EXTMAIN.ASM</b> et <b>EXTLIB.ASM</b>, un programme de deux modules (<code>MASM EXTMAIN</code>, <code>MASM EXTLIB</code>, <code>LINK EXTMAIN+EXTLIB;</code>, <code>EXTMAIN</code>) qui vérifie dix cas et finit par « Fin : tout est juste. » : table <code>DW</code> de pointeurs, <code>DD</code> lu par <code>LDS</code>, <code>DW SEG</code>, table de procédures (<code>CALL tproc[BX]</code>), <code>DW</code> d'une variable externe, variable externe et <code>OFFSET</code> d'une variable externe, <code>SEG</code> d'un EXTRN avec <code>ES:</code>, procédure <code>FAR</code> d'un autre module appelée directement puis par un pointeur <code>DD</code>, appel croisé (EXTLIB rappelle une procédure PUBLIC d'EXTMAIN).

Essais (sous Linux avec Free Pascal, puis dans OS2-Zero sous QEMU, MASM.EXE et DISOBJ.EXE compilés par OS2PC) :

<ul>
	<li>EXTMAIN + EXTLIB : les dix cas justes. Module de MASM et module de <b>NASM</b> 2.16 (<code>nasm -f obj</code>) qui s'appellent l'un l'autre : MMAIN (MASM) appelle <code>NECRIRE</code> et la procédure FAR <code>NLOIN</code> de NMOD (NASM), lit ses variables <code>nval</code> et <code>DW nmsg</code>, et NMOD rappelle <code>MRAPPEL</code> de MMAIN ; NHELLO (NASM) + ECRIRE (MASM) comme avant. Programme .COM de deux modules (<code>LINK /TINY TMAIN+TLIB;</code> : <code>DW</code> d'une étiquette locale et d'une variable externe). MISC + MISCB : onze cas (<code>DB OFFSET</code>, <code>DW OFFSET</code>, <code>DW DGROUP</code>, EXTRN <code>ABS</code> en donnée et en immédiat, <code>PUSH OFFSET</code>, <code>ADD</code>/<code>SUB</code> d'un OFFSET, <code>SEG</code> d'un EXTRN, <code>JMP WORD PTR CS:[BX]</code>, <code>JMP FAR PTR</code> et <code>CALL FAR PTR</code> entre deux segments de code). XEXE (un seul module, <code>DW</code>, <code>DD</code>, <code>DW SEG</code>, <code>DUP</code> d'adresses, procédure FAR d'un second segment de code) et CLASSIC (segments explicites, <code>DGROUP GROUP</code>, <code>ASSUME DS:DGROUP</code>, <code>OFFSET DGROUP:x</code>) et NSEG (<code>CALL</code> proche vers une procédure d'un autre segment de code du même groupe) donnent le même affichage avec <code>MASM /EXE</code> et avec LINK. Tous ces programmes s'exécutent dans une fenêtre OS/2 d'OS2-Zero avec l'affichage attendu.</li>
	<li>Dans OS2-Zero, les 17 objets écrits par MASM.EXE, les 14 programmes liés par LINK et les 8 exécutables de <code>MASM /EXE</code> sont identiques octet pour octet (COMP) à ceux de la version Linux.</li>
	<li>Non-régression : les six exemples de <code>C:\MASM</code> donnent des programmes identiques octet pour octet à ceux de MASM 1.1, liés par LINK (MS-DOS et <code>/TINY</code>) comme écrits par <code>MASM /EXE</code>. Leurs objets ne diffèrent que par le cadre des références aux variables (F1 DGROUP au lieu de F5, même résultat puisque _DATA est le premier segment de DGROUP) et par le commentaire « Assembled by MASM.PAS 1.2 ». DISOBJ lit tous les objets des essais avec le code 0.</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : EXTMAIN (deux modules de MASM, EXTRN, DW et DD relogeables) et MMAIN (MASM et NASM qui s'appellent) exécutés dans une fenêtre OS/2" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/MASM_EXTRN.png" />

Limites qui restent : un <code>CALL</code> vers une procédure <code>FAR</code> du même module définie plus bas doit s'écrire <code>CALL FAR PTR nom</code> (MASM le signale : « Procedure FAR citee avant sa definition ») ; un saut conditionnel (<code>JE</code>...) ou <code>SHORT</code> vers un EXTRN ou un autre segment est refusé (le 8086 n'a que des sauts conditionnels courts) ; <code>DQ</code> et <code>DT</code> d'une adresse ne sont pas corrigés (erreur) ; <code>MASM /EXE</code> ne lie pas d'EXTRN (lier avec LINK) ; dans un programme <code>.COM</code> (<code>/TINY</code>) les données doivent être dans le segment de code, comme avec le MASM de Microsoft.

## Compilateur Pascal/4 (PASCAL4.PAS)


<b>PASCAL4.EXE</b> est le compilateur de <b>Pascal/4</b> : Pascal/4 est au Pascal ce qu'ABAP/4 est au langage de quatrième génération de SAP. C'est le Pascal d'OS2PC (Turbo Pascal 7 avec Try/Except) auquel s'ajoutent les instructions d'un langage de gestion d'entreprise. PASCAL4 traduit un programme Pascal/4 (.P4) en un programme Pascal complet qui contient son environnement d'exécution, puis appelle <b>OS2PC.EXE</b> pour produire l'exécutable OS/2. Tout le compilateur et tout l'environnement d'exécution sont dans le seul fichier PASCAL4.PAS. C'est une commande de CMD.EXE (fenêtre OS/2 ou plein écran), dans le dossier Developer Kit pour l'installation.

<ul>
	<li><b>Syntaxe</b> : <code>PASCAL4 [options] source[.P4] [sortie.EXE]</code> ; <code>PASCAL4 /?</code> affiche les options : /P traduire seulement, /K garder le .PAS traduit, /S vérifier la syntaxe seulement, /C:chemin d'OS2PC, /LX exécutable LX (pour un OS/2 d'origine, SQLite seulement), /D:symbole, /RT:fichier et /RTOUT:fichier (environnement d'exécution externe), /U identificateurs inconnus en avertissement, /Q silencieux, /V détails. Les erreurs ont la forme <code>SOURCE.P4(ligne) Erreur : texte</code> ; code de sortie 0, 1 (erreurs du programme) ou 2 (fichier ou option).</li>
	<li><b>Types de gestion</b> : DECIMAL[p, s] et NUMERIC (nombres exacts arrondis à chaque affectation), CURRENCY[p, s, 'CAD'], QUANTITY[p, s, 'KG'], DATE, TIME, DATETIME, TIMESTAMP.</li>
	<li><b>Dictionnaire de données</b> : DOMAIN (type, DESCRIPTION, valeurs permises), TABLE persistante (KEY, NAME, REFERENCES) dont le programme lancé avec /DDL écrit les CREATE TABLE, et les clauses de validation REQUIRED, RANGE, MINIMUM, MAXIMUM, PATTERN, VALUES, DEFAULT, UNIQUE, READONLY, LABEL ; VALIDATE x et les blocs VALIDATE Type.Champ.</li>
	<li><b>Tables internes</b> : STANDARD, SORTED et HASHED TABLE OF avec leur clé ; APPEND, INSERT, COLLECT, SORT, READ TABLE (BINARY SEARCH), LOOP AT ... ENDLOOP avec AT FIRST, AT LAST, AT NEW, AT END OF, MODIFY, DELETE (ADJACENT DUPLICATES), FILTER, DESCRIBE TABLE, CLEAR, FREE, MOVE-CORRESPONDING et FIELD-SYMBOLS.</li>
	<li><b>SQL intégré</b> : SELECT (INTO, INTO TABLE, SELECT SINGLE, boucle SELECT ... ENDSELECT), INSERT, UPDATE, DELETE, MODIFY, curseurs (OPEN CURSOR, FETCH, CLOSE CURSOR), EXEC SQL ... ENDEXEC, COMMIT WORK et ROLLBACK WORK, CONNECT TO et DISCONNECT ; Sys.SubRC et Sys.DBCount comme SY-SUBRC et SY-DBCNT.</li>
	<li><b>Pilotes de bases de données</b> : <b>SQLite</b> (moteur intégré qui lit et écrit lui-même le format de fichier SQLite 3), <b>PostgreSQL</b> (protocole v3, SCRAM-SHA-256), <b>MariaDB</b>/MySQL, <b>SQL Server</b> (TDS 7.4), <b>Oracle</b> (par ORDS, le service REST d'Oracle) et <b>ODBC</b> (DSN du fichier ODBC.INI, qui désigne un des pilotes précédents). Les pilotes réseau passent par TCPIP32.DLL, sans TLS.</li>
	<li><b>Écran de sélection, formulaires, rapports</b> : PARAMETERS et SELECTOPTIONS donnent un écran de sélection généré (F8 exécute, F1 aide ; NOM=valeur et /BATCH sur la ligne de commande) ; SCREEN (écran en mode texte à la Dynpro) et FORM (disposition automatique, règles vérifiées à la saisie), CALL SCREEN ; REPORT avec TITLE, HEADER, DETAIL, SUBTOTAL BY, FOOTER, PAGEFOOTER, Sum, Count, Avg, NEWPAGE, puis PRINT : la liste s'affiche dans une liste interactive (ON LINESELECT).</li>
	<li><b>Événements et entreprise</b> : ON INITIALIZATION, ON VALIDATE, ON START, ON FINISH, ON PAGEHEADER, ON COMMAND... ; TRANSACTION ... EXCEPT ... END (annulation automatique), AUTHORITY CHECK, ENQUEUE et DEQUEUE, MESSAGE de type I, S, W ou E ; FUNCTION MODULE et CALL FUNCTION, appels distants (RFC : le programme lancé avec /RFC:port sert ses modules REMOTE, CALL FUNCTION ... DESTINATION 'hôte:port'), SUBMIT ... IN BACKGROUND (travaux d'arrière-plan) ; champs système Sys.Date, Sys.Time, Sys.UserName, Sys.TabIndex, Sys.PageNumber...</li>
	<li><b>Exemples</b> dans <b>C:\PASCAL4</b> : BONJOUR.P4 (tables internes et DECIMAL), VENTES.P4 (domaines, table persistante SQLite, écran de sélection, transaction, COLLECT, module fonction et rapport à sous-totaux), ARTICLES.P4 (validation, FORM et SCREEN, curseur, droits et verrous), BDRESEAU.P4 (le même programme sur chaque pilote : SQLite par défaut, ou PDrv=PostgreSQL PInfo='...'), TAXESRV.P4 et TAXECLI.P4 (RFC sur le port 3300), et ODBC.INI.</li>
</ul>

Compilation de BONJOUR.P4 puis exécution dans une fenêtre OS/2 :

<img width="640" height="480" alt="OS2-Zero : PASCAL4 /V BONJOUR.P4 puis BONJOUR dans une fenêtre OS/2" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PASCAL4.png" />

L'écran de sélection généré pour les PARAMETERS et SELECTOPTIONS de VENTES.P4 :

<img width="640" height="480" alt="OS2-Zero : écran de sélection de VENTES.P4 (F8 = Exécuter)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PASCAL4_SEL.png" />

VENTES.P4 compilé dans OS2-Zero, après F8 : la fin de la liste et le rapport à sous-totaux (REPORT, SUBTOTAL BY Region, FOOTER) :

<img width="640" height="480" alt="OS2-Zero : rapport des ventes de VENTES.P4 avec sous-totaux par région" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PASCAL4_RAP.png" />

Essais : les exemples ont été compilés par PASCAL4 et OS2PC dans OS2-Zero sous QEMU, et exécutés (SQLite) ; le compilateur et les exemples ont aussi été essayés sous Linux (Free Pascal), le pilote PostgreSQL contre PostgreSQL 16 et le pilote MariaDB contre MariaDB, la RFC entre deux programmes et ODBC par un DSN. Le pilote Oracle (ORDS) n'a été essayé que contre une simulation du service REST, et le pilote SQL Server (TDS) n'a pas encore été essayé contre un vrai serveur.

Le travail sur Pascal/4 a fait trouver une erreur d'<b>OS2PC</b> : compilé par lui-même (OS2PC.EXE dans OS2-Zero), il traduisait le caractère <code>#0</code> par une chaîne vide, car la concaténation <code>S + Chr(0)</code> de son runtime passe par une chaîne ASCIIZ et perdait le NUL. Les programmes compilés dans OS2-Zero ne reconnaissaient donc pas les touches de fonction (<code>If C = #0</code>) : F8 dans l'écran de sélection écrivait « B ». Le lexique d'OS2PC ajoute maintenant les caractères par AddCh ; un programme compilé dans OS2-Zero est identique, octet pour octet, à celui que produit OS2PC sous Linux.

## Pascal/4 Developer (APPS/P4DEV.PAS)


Le dossier <b>Developer Kit</b> contient <b>Pascal/4 Developer</b> (P4DEV.EXE, icône d'une fenêtre de programme marquée d'un 4 jaune), l'environnement de développement intégré du langage <b>Pascal/4</b>. Toute l'application est dans le seul fichier <b>APPS/P4DEV.PAS</b> ; le compilateur reste un programme à part, <b>PASCAL4.EXE</b> (PASCAL4.PAS), que l'environnement lance pour chaque compilation. L'éditeur reprend celui de Pascal Developer (fenêtres multiples dans la zone de travail, barres de titre, défilement, redimensionnement), avec les menus et l'apparence d'OS/2 Warp.

<img width="640" height="480" alt="OS2-Zero : le dossier Developer Kit avec l'icône de Pascal/4 Developer" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/P4DEV_DEVKIT.png" />

<ul>
	<li><b>Menus</b> : Fichier (Nouveau, Nouveau à partir d'un modèle, Ouvrir, Importer ABAP/4, Enregistrer, Enregistrer sous, Enregistrer tout, Fermer, Quitter), Édition, Recherche (Rechercher, Occurrence suivante, Aller à la ligne, Ouvrir le fichier au curseur), Exécuter (Exécuter, Paramètres), Compiler (Compiler, Vérifier la syntaxe, Traduire en Pascal, Ouvrir le Pascal traduit, Information, exécutable PE pour OS2-Zero ou LX pour un OS/2 d'origine, Options du compilateur), Outils (Concepteur d'écrans et de formulaires, Importer ABAP/4), Fenêtre (Mosaïque, Cascade, Suivante, Messages, Fermer tout), Aide (Touches, Langage Pascal/4, À propos). Le bouton 2 de la souris ouvre un menu contextuel dans l'éditeur.</li>
	<li><b>Coloration</b> : les mots réservés du Pascal en bleu foncé et ceux de Pascal/4 (DECIMAL, TABLE, SELECT, REPORT, SCREEN, FORM, TRANSACTION...) en brun ; commentaires, chaînes et nombres comme dans Pascal Developer.</li>
	<li><b>Compiler</b> (F9) : l'environnement enregistre le source et lance PASCAL4.EXE en asynchrone, sa sortie redirigée vers un fichier ; la boîte <b>Compilation</b> suit la traduction puis les étapes d'OS2PC (option /PRG de PASCAL4, qui transmet la progression d'OS2PC) et peut l'annuler. Les messages des deux étapes vont dans la fenêtre <b>Messages</b> : un double clic ou Entrée sur une erreur ouvre la ligne du source .P4, ou celle du Pascal traduit pour une erreur d'OS2PC. <b>Vérifier la syntaxe</b> (Maj+F9) appelle PASCAL4 /S ; <b>Traduire en Pascal</b> garde le .PAS traduit et l'ouvre.</li>
	<li><b>Exécuter</b> (Ctrl+F9) : compile au besoin, puis lance le programme dans une nouvelle session, dans une fenêtre OS/2, par un petit fichier de commandes P4RUN.CMD écrit à côté de l'exécutable (le programme, puis PAUSE) ; quand la session se termine, Pascal/4 Developer reprend le clavier et affiche « Programme terminé. ». Si le répertoire du source est en lecture seule (CD-ROM), le source est enregistré et compilé dans le répertoire de travail.</li>
	<li><b>Importer ABAP/4</b> : un convertisseur intégré transforme un programme ABAP/4 (.ABAP, .ABP, .TXT) en Pascal/4 : DATA, TYPES, CONSTANTS, PARAMETERS, SELECT-OPTIONS, TABLES, tables internes (APPEND, READ TABLE, LOOP AT, SORT, COLLECT, DELETE...), Open SQL, WRITE et listes, FORM et PERFORM, FUNCTION et CALL FUNCTION, événements (INITIALIZATION, START-OF-SELECTION, TOP-OF-PAGE...), chaînes (CONCATENATE, SPLIT, REPLACE...) et structures de contrôle. Ce qui n'a pas d'équivalent (ABAP Objets, Dynpro, macros) devient un commentaire et un avertissement dans la fenêtre Messages (double clic : la ligne du source ABAP). Le résultat s'ouvre dans une nouvelle fenêtre (NOM.P4). Exemple : <b>C:\PASCAL4\ZVENTES.ABP</b>.</li>
	<li><b>Concepteur d'écrans et de formulaires</b> : une fenêtre avec ses propres menus (Écran, Élément, Type) où l'on place des textes, des champs de saisie, des boutons et des cadres sur une grille de 72 colonnes et 20 lignes ; on glisse un élément pour le déplacer, un double clic ouvre ses propriétés (libellé, variable, type Pascal/4, position, largeur, lecture seule). Deux genres : SCREEN (disposition libre : TEXT, FIELD AT, BUTTON AT, BOX) et FORM (disposition automatique, champs typés avec leurs règles REQUIRED, READONLY, RANGE, PATTERN...). Le concepteur lit l'écran ou le formulaire sous le curseur du source, puis l'y remplace (Appliquer), l'insère au curseur, crée un nouveau programme qui l'affiche (CALL SCREEN) ou montre son code Pascal/4.</li>
	<li><b>Modèles</b> (Fichier, Nouveau à partir d'un modèle) : programme simple, rapport à sous-totaux, table persistante et SQL, domaines et règles de validation, écran de sélection et événements, transaction, module fonction, écran et formulaire de saisie. <b>Aide, Langage Pascal/4</b> ouvre la référence du langage dans une fenêtre de l'éditeur.</li>
	<li><b>Touches</b> : F2 enregistrer, F3 ouvrir, Alt+F3 fermer, F6 fenêtre suivante, F9 compiler, Maj+F9 vérifier la syntaxe, Ctrl+F9 exécuter, Alt+X quitter, plus celles de l'éditeur de Pascal Developer. Alt+F9 n'est pas utilisé : dans OS/2, c'est le raccourci « Réduire » de la fenêtre.</li>
</ul>

ZVENTES.ABP importé : 75 instructions converties, aucun avertissement ; la fenêtre du Pascal/4 produit, marquée modifiée :

<img width="640" height="480" alt="OS2-Zero : Pascal/4 Developer, programme ABAP/4 ZVENTES importé et converti en Pascal/4" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/P4DEV.png" />

Compilation (Ctrl+F9) : la boîte Compilation suit la génération du code par OS2PC :

<img width="640" height="480" alt="OS2-Zero : Pascal/4 Developer, boîte Compilation pendant la génération du code" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/P4DEV_COMP.png" />

Le programme converti s'exécute dans une fenêtre OS/2 ; après F8 dans son écran de sélection, le rapport reste affiché jusqu'à une touche (PAUSE) :

<img width="640" height="480" alt="OS2-Zero : rapport de ZVENTES exécuté depuis Pascal/4 Developer dans une fenêtre OS/2" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/P4DEV_RUN.png" />

Le concepteur d'écrans : un texte, un champ glissé à la ligne 5 et un bouton, puis Nouveau prog. ; le programme produit (CLIENT.P4) compilé et exécuté :

<img width="640" height="480" alt="OS2-Zero : concepteur d'écrans et de formulaires de Pascal/4 Developer" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/P4DEV_FORM.png" />

<img width="640" height="480" alt="OS2-Zero : l'écran dessiné dans le concepteur, exécuté dans une fenêtre OS/2" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/P4DEV_ECRAN.png" />

Corrections faites pour Pascal/4 Developer :
<ul>
	<li><b>PASCAL4.PAS</b> : option <b>/PRG</b> (progression d'OS2PC pour l'environnement) ; instruction <b>NEWLINE</b> (termine la ligne commencée, comme NEW-LINE d'ABAP) ; <code>VALIDATE Type.Champ;</code> n'est plus pris pour la clause VALIDATE d'une déclaration ; la longueur d'un <code>String[n]</code> était lue après le « ] » et valait toujours 255 : un champ d'écran String[20] s'affichait sur 50 colonnes, et la taille transmise à l'environnement d'exécution était fausse.</li>
	<li>Le convertisseur ABAP/4 a été essayé sous Linux (Free Pascal) sur 28 programmes ABAP/4 d'essai ; l'importation, la compilation, l'exécution et le concepteur ont été essayés dans OS2-Zero sous QEMU.</li>
	<li><b>Gel du système pendant une compilation (corrigé)</b> : pendant la compilation d'un programme Pascal/4 depuis le disque dur, la souris ne bougeait plus et même le Gestionnaire des tâches ne répondait plus, pendant 20 à 40 secondes. PASCAL4 écrit le Pascal traduit ligne par ligne, et le runtime d'OS2PC envoie chaque morceau au système sans tampon : plus de 20 000 petites écritures pour ARTICLES.P4. Pour chacune, HPFS.IFS relisait le secteur de fin du fichier, le réécrivait, puis le pilote de disque du noyau envoyait la commande <b>CACHE FLUSH</b> (E7h en IDE, EAh en SATA) et attendait la fin du vidage. Mesuré dans QEMU pour une traduction : 22 682 écritures, 20 834 vidages et 20 718 lectures, environ 18 s passées dans le noyau, qui n'est pas préempté. Corrections :
	<ul>
		<li><b>OS2KRNL</b> : le vidage du cache des disques ATA et AHCI est <b>différé</b>. Les disques écrits sont notés, puis vidés quand le système attend (2 s après la dernière écriture), par KrnDiskCtl (vidage des tampons) et avant le redémarrage ou l'arrêt (<code>FlushAllVolumes</code>).</li>
		<li><b>HPFS.IFS</b> : le dernier secteur incomplet d'un fichier en cours d'écriture reste en mémoire (<code>TailBuf</code>) et n'est écrit qu'au changement de secteur, à la lecture de ce secteur, au changement de taille et à la fermeture ou au vidage du fichier (<code>ObjSync</code>).</li>
		<li><b>FAT32.IFS</b> : même comportement, sans changer sa logique : ses petites écritures (moins de 8 Ko) et ses secteurs partiels passent déjà par son antémémoire à écriture différée (256 secteurs), un secteur au-delà de la fin du fichier n'est pas relu (<code>SecNew</code>), et les secteurs modifiés sont écrits par groupes consécutifs à la fermeture, à FS_COMMIT ou à FS_FLUSHBUF ; il profite du vidage différé du noyau comme HPFS.IFS. Les commentaires de <code>DLL/FAT32.PAS</code> qui parlaient d'un vidage après chaque écriture ont été corrigés.</li>
		<li>Résultat pour la même traduction : 3 694 écritures, 1 vidage et 1 731 lectures (2 s au lieu de 20 à 40 s) ; compilation complète d'ARTICLES.P4 : 4 721 écritures et 1 vidage. Le pointeur bouge et la boîte de progression avance pendant toute la compilation. Le fichier traduit est identique (COPY puis COMP), et il est toujours là après le redémarrage de la machine virtuelle.</li>
		<li><b>Démarrage depuis un disque SATA (corrigé)</b> : pendant ces essais, un disque installé sur un contrôleur SATA (AHCI) s'arrêtait sur « la partition d'amorçage (secteur 8192) ne peut pas être montée en C: ». Le noyau cherche aussi les disques que seul le BIOS connaît (clé USB). Le pilote AHCI du noyau avait déjà déplacé la liste de commandes du port, et la lecture du secteur 0 par le BIOS rendait des zéros. Le disque du BIOS 80h paraissait donc différent du disque SATA, devenait le disque d'amorçage, et la partition SATA était montée en D:. Un disque du BIOS dont le secteur 0 n'a pas la signature 55AAh est maintenant ignoré. Essai : démarrage, traduction et compilation d'ARTICLES.P4 sur le même disque en SATA (QEMU, <code>-device ahci</code>) puis en IDE.</li>
		<li><b>Gel de 10 secondes puis SYS3175 à chaque compilation (corrigé)</b> : sur une machine VirtualBox de 256 Mo, chaque compilation figeait encore la souris et le clavier une dizaine de secondes, puis s'arrêtait sur « SYS3175 : OS2PC.EXE a provoqué une exception... TRAP 0010 » et, dans la fenêtre Messages, « Erreur interne du compilateur : Runtime error 207 ». Deux causes :
		<ul>
			<li><b>Le gel</b> : PASCAL4 écrivait le Pascal traduit en milliers de petites écritures. La minuterie ne préempte une tâche que si elle l'interrompt dans le code de son programme ; un programme qui attend presque tout le temps le disque dans le noyau (<code>AhciCmd</code>, <code>HdWait</code>) n'était donc jamais préempté, et le bureau attendait la fin de la traduction. <b>OS2KRNL</b> : au retour de <code>ReadFile</code> et <code>WriteFile</code> appelés par le code d'un programme (pas d'une DLL ni du noyau), la tâche cède le processeur si sa tranche de temps est finie (<code>IoPreempt</code> ; pas pour les programmes PM, qui ne sont jamais préemptés). <b>PASCAL4</b> : le programme traduit est écrit par blocs de 32 Ko (<code>GenFlush</code>, <code>GenLn</code>) au lieu d'une écriture par morceau de ligne.</li>
			<li><b>Le TRAP 0010</b> (erreur de virgule flottante, runtime error 207) : OS2PC, compilé par lui-même, convertissait les nombres réels par <code>Trunc</code>, qui rend un entier 32 bits ; un littéral réel plus grand que 2<sup>31</sup> dans le compilateur ou dans le programme compilé faisait déborder l'instruction <code>FISTP</code>, et l'exception, non masquée, arrêtait le compilateur. Sous QEMU le processeur émulé ne la signale qu'à l'instruction <code>FWAIT</code> suivante, d'où une erreur vue dans VirtualBox et pas dans les essais. <b>OS2PC</b> : la mantisse est reconstruite à partir de ses deux moitiés 32 bits (<code>LexScanNumber</code>) et les constantes réelles typées passent par <code>RealToComp</code>, qui découpe la valeur en morceaux de 32 et 16 bits.</li>
			<li>Essais dans QEMU (256 Mo) avec un disque limité à 200 opérations par seconde pour imiter un disque lent : avant, gel de 8 s pendant la traduction ; après, le pointeur bouge et la boîte de progression avance pendant toute la compilation, « Compilation réussie ». Avec un OS2PC qui vérifie la virgule flottante après chaque conversion (comme un vrai processeur), l'ancien compilateur reproduit le SYS3175 ; le nouveau compile BDRESEAU, ARTICLES, BONJOUR, TAXECLI, TAXESRV, VENTES et ZVENTES sans erreur. Les exécutables produits par le nouvel OS2PC pour PMSHELL, ARCHITEC, PASCAL4, SPACE, OS2PC, WEBSRV, EXCELSIO et MATH sont identiques aux précédents. Le schéma 4 de l'application Architecture montre ce nouveau point de préemption.</li>
		</ul></li>
	</ul></li>
</ul>


## SolderRun-BPM (APPS/SOLDERUN.PAS)


Le dossier <b>Developer Kit</b> contient <b>SolderRun-BPM</b> (SOLDERUN.EXE, icône d'une entité externe reliée par des flèches à un processus et à un magasin de données), un éditeur de <b>diagrammes de flux de données</b> (DFD) hiérarchiques pour l'analyse des systèmes et des processus d'affaires. C'est le portage sur Presentation Manager de <b>SR.PAS</b> du dépôt <b>CloneDRAW</b>, dans un seul fichier, <b>APPS/SOLDERUN.PAS</b>. Le moteur d'origine est conservé : le modèle, les dictionnaires, les rapports, la vérification, les formats de fichiers et les cinq langues (variable <code>LANGUAGE</code> de CONFIG.SYS : français par défaut, EN, GR, SP, IT). L'interface dessinée par la version DOS est remplacée par celle d'OS/2 Warp.

<img width="640" height="480" alt="OS2-Zero : le dossier Developer Kit avec l'icône de SolderRun-BPM" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SOLDERUN_DEVKIT.png" />

<ul>
	<li><b>Modèle</b> : processus (numérotés 1, 2... puis 1.1, 1.2... dans leur décomposition), magasins de données (S-1, S-2...), entités externes, flux nommés (droits ou pliés), textes et cartouche du modèle (nom, créateur, version, dates). Un processus se <b>décompose</b> en un diagramme enfant, ouvert dans sa propre fenêtre ; <b>Diagramme parent</b> remonte d'un niveau.</li>
	<li><b>Menus de PM</b> : la barre de menus (Fichier, Édition, Affichage, Modèle, Projet, Outils, Fenêtre, Aide) est construite à partir des tables de menus de la version d'origine, avec les mnémoniques, les raccourcis (Ctrl+N, Ctrl+O, Ctrl+S, Ctrl+P...), les coches et les choix grisés quand ils ne s'appliquent pas. Elle est refaite quand la liste des fenêtres ou des fichiers récents change (menu Fenêtre : Cascade, Mosaïque horizontale et verticale, Fermer tout, Réorganiser les icônes, puis la liste des fenêtres, la fenêtre active cochée).</li>
	<li><b>Menu contextuel</b> (bouton 2 de la souris) : un menu surgissant de PM (Propriétés, Décomposer, Diagramme parent, Couper, Copier, Dupliquer, Effacer, Cadrer, Cacher, Mettre en évidence, Premier plan, Arrière-plan...).</li>
	<li><b>Fenêtres de diagramme</b> dans le style d'OS/2 : cadre gris en relief, barre de titre bleu marine (grise pour une fenêtre inactive) au titre centré, menu système à gauche (Restaurer, Réduire, Agrandir, Fermer Ctrl+F4 ; Agrandir est grisé quand la fenêtre l'est déjà), boutons Réduire et Agrandir/Restaurer à droite ; double clic sur la barre de titre : agrandir ou restaurer.</li>
	<li><b>Palette d'outils</b> flottante (barre de titre bleu marine, bouton de masquage) et barre d'outils en relief d'OS/2 ; barre d'état (message, zoom, nombre d'objets sélectionnés).</li>
	<li><b>Boîtes de dialogue de PM</b> : messages et questions (WinMessageBox), saisies, formulaires (Propriétés : étiquettes, champs de saisie, cases à cocher, boutons de choix) et listes (Ouvrir : liste de PM avec sa barre de défilement).</li>
	<li><b>Fichiers</b> : format natif .SRD, lecture des .DFD de SolderRun 3.1 et 2.2.4, export SVG et CSV, rapports. <code>SOLDERUN fichier.SRD</code> ouvre un modèle ; <code>SOLDERUN /EXEMPLE</code> construit un modèle d'exemple (traitement des commandes : un client, un fournisseur, un processus et sa décomposition en trois processus et deux magasins).</li>
	<li>Le diagramme est dessiné par le moteur de la version DOS dans une image en mémoire de 640 × 480, montrée dans la zone client par GpiDrawBits ; les glisser (déplacer, redimensionner, plier un flux, défiler) gardent leur boucle d'origine, alimentée par la file de messages de PM. Maj + clic étend la sélection.</li>
</ul>

Le modèle d'exemple (<code>SOLDERUN /EXEMPLE</code>) : le diagramme de contexte :

<img width="640" height="480" alt="OS2-Zero : SolderRun-BPM, diagramme de contexte du modèle d'exemple" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SOLDERUN.png" />

Le menu Fichier, un menu de PM construit à partir des tables de la version d'origine :

<img width="640" height="480" alt="OS2-Zero : SolderRun-BPM, menu Fichier" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SOLDERUN_MENU.png" />

Le menu contextuel d'un processus (bouton 2) et la boîte Propriétés :

<img width="640" height="480" alt="OS2-Zero : SolderRun-BPM, menu contextuel d'un processus" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SOLDERUN_CONTEXTE.png" />

<img width="640" height="480" alt="OS2-Zero : SolderRun-BPM, boîte Propriétés d'un processus" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SOLDERUN_PROPS.png" />

Le menu système d'une fenêtre de diagramme (Agrandir grisé : la fenêtre est déjà agrandie) :

<img width="640" height="480" alt="OS2-Zero : SolderRun-BPM, menu système d'une fenêtre de diagramme" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SOLDERUN_SYSMENU.png" />

La décomposition du processus « Traiter les commandes » (1.1, 1.2, 1.3, magasins S-1 et S-2), puis les deux fenêtres en mosaïque verticale (fenêtre active en bleu marine, l'autre en gris) :

<img width="640" height="480" alt="OS2-Zero : SolderRun-BPM, décomposition du processus Traiter les commandes" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SOLDERUN_DECOMP.png" />

<img width="640" height="480" alt="OS2-Zero : SolderRun-BPM, deux fenêtres de diagramme en mosaïque verticale" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SOLDERUN_MOSAIQUE.png" />

Essais dans OS2-Zero sous QEMU : lancement depuis le dossier Developer Kit, modèle d'exemple, menus de la barre (Fichier, Fenêtre, Aide), menu contextuel, boîtes Propriétés et Ouvrir, menu système (Restaurer), décomposition, Fenêtre -> Mosaïque verticale, Nouveau (Ctrl+N), Fichier -> Quitter.

## SolderRun-BPM : boîte de fichiers, licence MIT


<b>Fichier -> Ouvrir...</b> (Ctrl+O) ouvre une vraie boîte de fichiers de Presentation Manager, sur le modèle de celle d'OS/2 Warp (procédure <code>FileDlg</code> de APPS/SOLDERUN.PAS) :

<ul>
	<li><b>Nom du fichier</b> : un nom, un chemin complet, une unité (<code>D:</code>), un répertoire (on y entre) ou un masque comme <code>*.SRD</code> (la liste est filtrée) ;</li>
	<li><b>Type de fichier</b> : liste déroulante des types (Modèles SolderRun *.SRD;*.DFD, SolderRun *.SRD, Diagrammes DFD *.DFD, Tous les fichiers *.*) ; en enregistrement, le nom reçoit l'extension du type choisi ;</li>
	<li><b>Unité</b> : liste déroulante des unités du système (DosQueryCurrentDisk) ;</li>
	<li><b>Répertoire</b> : les sous-répertoires du répertoire courant, triés ; « .. » remonte ; double clic ou Entrée pour y entrer ;</li>
	<li><b>Fichier</b> : les fichiers du type choisi, triés ; un clic copie le nom dans le champ, un double clic ouvre le fichier ;</li>
	<li>le <b>répertoire courant</b> est affiché en entier ; les boutons <b>Ouvrir</b> (ou <b>Enregistrer</b>), <b>Annuler</b> et <b>Aide</b> ; Tab et Maj+Tab passent d'un contrôle à l'autre, Échap annule ; un fichier absent est refusé à l'ouverture ; le dernier répertoire visité est gardé.</li>
</ul>

La même boîte sert à Enregistrer sous, Fusionner, Scinder, Importer-Exporter (SVG, CSV, texte), Fichiers HTML, Imprimer (dans un fichier) et à l'enregistrement des rapports.

<img width="640" height="480" alt="OS2-Zero : SolderRun-BPM, boîte Ouvrir, liste déroulante Type de fichier" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SOLDERUN_TYPES.png" />

<img width="640" height="480" alt="OS2-Zero : SolderRun-BPM, boîte Ouvrir, tous les fichiers du répertoire C:\" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SOLDERUN_OUVRIR.png" />

<img width="640" height="480" alt="OS2-Zero : SolderRun-BPM, boîte Enregistrer sous" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SOLDERUN_ENREG.png" />

<b>Aide -> Licences</b> : SolderRun-BPM est un logiciel libre sous <b>licence MIT</b> (Copyright (c) 2026 Sylvain Maltais) ; l'aide donne le texte officiel de la licence, l'origine (SR.PAS du dépôt CloneDRAW), le courriel et le site Web ; la boîte <b>À propos</b> les rappelle.

<img width="640" height="480" alt="OS2-Zero : SolderRun-BPM, Aide -> Licences (licence MIT)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SOLDERUN_LICENCES.png" />

Essais dans OS2-Zero sous QEMU : Ouvrir (navigation dans les répertoires, liste déroulante des types, Tous les fichiers, choix d'un fichier dans la liste, Échap), Enregistrer sous, Aide -> Licences (début et fin du texte), À propos.

## Zero C# (CSC.PAS) et Zero C# Developer (APPS/CSDEV.PAS)


<b>Zero C#</b> est un compilateur <b>compatible C#</b> pour OS2-Zero. Tout le compilateur et toutes les bibliothèques qu'il connaît sont dans le seul fichier <code>CSC.PAS</code> (environ 22 000 lignes), compilé par OS2PC (et aussi par Free Pascal pour des essais sous Linux). Il s'appuie sur des parties de CSCW32.PAS et de CSC86.PAS du dépôt DEV-COOLS. La commande est <b>CSC</b> ; elle s'emploie dans une fenêtre OS/2 ou en plein écran, et l'environnement <b>Zero C# Developer</b> du dossier Developer Kit l'appelle pour chaque compilation.

Zero C# produit <b>lui-même</b> l'exécutable final, sans assembleur ni éditeur de liens, et n'appelle aucun autre programme :
<ul>
	<li><code>/platform:os2</code> (par défaut) : exécutable <b>LX</b> 32 bits qui n'importe que DOSCALLS.DLL (par ordinal) : il tourne sur OS2-Zero et il est fait pour un OS/2 d'origine (Warp) ;</li>
	<li><code>/platform:win32</code> : exécutable <b>PE</b> 32 bits pour Windows (KERNEL32), qui tourne aussi sur OS2-Zero ;</li>
	<li><code>/platform:dos</code> : exécutable <b>MZ</b> en code <b>8086</b> (le 386 n'est pas nécessaire) prévu pour MS-DOS 3.0 ou mieux, et qui tourne dans la machine virtuelle DOS d'OS2-Zero. Chaque fonction a son segment de code, les références sont des pointeurs longs, la pile fait au plus 64 Ko et le tas va jusqu'à la fin des 640 Ko ; un objet fait au plus 64 Ko. Les <code>double</code> demandent un coprocesseur 8087 (ou mieux), vérifié au démarrage seulement si le programme en utilise. <code>CSC /help:dos</code> donne le détail.</li>
</ul>

Le compilateur passe par les étapes habituelles : préprocesseur et analyseur lexical, arbre syntaxique, analyse sémantique, représentation intermédiaire, puis un générateur de code 386 (OS/2 et Windows) ou 8086 (DOS) et l'écriture du fichier LX, PE ou MZ. La <b>bibliothèque intégrée</b> est écrite en C# dans CSC.PAS et compilée avec le programme ; seules les méthodes utilisées produisent du code. Elle comprend System (Console, Math, Random, String, StringBuilder, Char, Convert, BitConverter, Array, Environment, DateTime, TimeSpan, exceptions), System.Collections.Generic (List, Dictionary, HashSet, Queue, Stack), System.Linq (Where, Select, OrderBy, First, Sum, Average, Distinct, Take, Skip...), System.IO (File, Directory, Path, StreamReader, StreamWriter), Stopwatch et Thread.Sleep ; <code>CSC /listlib</code> en donne la liste complète (1 768 membres). Chaque cible n'a que quelques primitives propres : appels de DOSCALLS pour OS/2, de KERNEL32 pour Windows, int 21h et le BIOS pour DOS.

<b>Compatible C#, mais pas C# à la lettre.</b> Un programme C# ordinaire (classes, structures, énumérations, interfaces, héritage, propriétés, indexeurs, génériques, délégués, lambdas et fermetures, événements, itérateurs <code>yield</code>, LINQ, exceptions avec filtres <code>when</code>, chaînes interpolées, expressions <code>switch</code>, tuples, records...) se compile tel quel avec Zero C#, mais le contraire n'est pas forcément vrai : Zero C# ne respecte pas toutes les règles de C# et ajoute ses propres extensions. La principale est qu'on peut écrire des <b>fonctions et des variables hors des classes</b>, au niveau du fichier ou d'un espace de noms : elles sont globales et un <code>void Main()</code> global sert de point d'entrée. L'option <code>/strict</code> refuse ces extensions. Les symboles <code>ZEROCS</code> et <code>ZCS_OS2</code>, <code>ZCS_WIN32</code> ou <code>ZCS_DOS</code> sont définis selon la cible. Ne sont pas pris en charge : async/await, les fils, dynamic, les pointeurs, les types anonymes et la réflexion (sauf GetType, typeof, Name) ; <code>decimal</code> est calculé en double (avertissement CS9002) et la mémoire est rendue à la fin du programme (pas de ramasse-miettes).

La ligne de commande est complète : <code>CSC [options] fichier.cs ...</code>, jokers (<code>*.cs</code>) et fichiers de réponses (<code>@fichier.rsp</code>), options avec <code>/</code> ou <code>-</code> et leurs formes courtes : <code>/out:</code>, <code>/platform:</code>, <code>/main:</code>, <code>/stack:</code>, <code>/heap:</code>, <code>/define:</code>, <code>/optimize±</code>, <code>/debug±</code>, <code>/checked±</code>, <code>/strict</code>, <code>/warn:0..4</code>, <code>/nowarn:</code>, <code>/warnaserror±</code>, <code>/errorlimit:</code>, <code>/fullpaths</code>, <code>/nologo</code>, <code>/quiet</code>, <code>/verbose</code>, <code>/time</code>, <code>/listing</code> (source, représentation intermédiaire et code machine), <code>/asm</code>, <code>/map</code>, <code>/syntaxonly</code>, <code>/listlib</code>, <code>/version</code>, <code>/test</code>, et une aide par sujets (<code>/help:options</code>, <code>langage</code>, <code>extensions</code>, <code>bibliotheques</code>, <code>dos</code>). Les messages suivent la forme de csc : <code>FICHIER.CS(3,14): erreur CS1002: ; attendu</code>, puis un bilan ; le code de sortie vaut 0 (réussite), 1 (erreurs de compilation, l'ancien exécutable est alors supprimé), 2 (ligne de commande) ou 3 (erreur interne ou d'entrée-sortie). Le source est lu d'un bloc et l'exécutable écrit d'un bloc.

<img width="640" height="480" alt="OS2-Zero : aide de Zero C# (CSC /?) dans une fenêtre OS/2" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CSC_AIDE.png" />

<img width="640" height="480" alt="OS2-Zero : MANDEL.CS compilé par Zero C# pour OS/2 (LX), Windows (PE) et DOS (MZ)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CSC_3CIBLES.png" />

<img width="640" height="480" alt="OS2-Zero : BONJOUR.CS compilé pour OS/2 et exécuté dans une fenêtre OS/2 (ligne en couleur)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CSC_BONJOUR_OS2.png" />

<img width="640" height="480" alt="OS2-Zero : BONJOUR.CS compilé pour DOS (8086) et exécuté dans la machine virtuelle DOS" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CSC_BONJOUR_DOS.png" />

<img width="640" height="480" alt="OS2-Zero : l'ensemble de Mandelbrot de MANDEL.CS, programme MZ 8086" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CSC_MANDEL_DOS.png" />

<img width="640" height="480" alt="OS2-Zero : le jeu de devinette DEVINE.CS compilé pour DOS" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CSC_DEVINE_DOS.png" />

Exemples installés dans <b>C:\CSHARP</b> (tous compilables pour les trois cibles) :
<table>
	<tr><td><b>BONJOUR.CS</b></td><td>premier programme : arguments, date et heure, système, couleur</td></tr>
	<tr><td><b>GLOBAL.CS</b></td><td>fonctions et variables hors des classes (extension de Zero C#)</td></tr>
	<tr><td><b>FORMES.CS</b></td><td>classes, héritage, classes abstraites, interfaces, opérateurs</td></tr>
	<tr><td><b>COLLECT.CS</b></td><td>génériques, List, Dictionary, Queue, Stack, HashSet</td></tr>
	<tr><td><b>REQUETES.CS</b></td><td>LINQ (méthodes et syntaxe de requête)</td></tr>
	<tr><td><b>ITERAT.CS</b></td><td>itérateurs <code>yield</code>, dont un parcours d'arbre récursif</td></tr>
	<tr><td><b>ERREURS.CS</b></td><td>exceptions : try/catch/finally, filtres when, exception propre, throw</td></tr>
	<tr><td><b>FICHIERS.CS</b></td><td>fichiers texte : StreamWriter, StreamReader, ReadAllLines</td></tr>
	<tr><td><b>CHAINES.CS</b></td><td>chaînes, formats, StringBuilder</td></tr>
	<tr><td><b>DEVINE.CS</b></td><td>jeu de devinette en mode console (Random, ReadLine, couleurs)</td></tr>
	<tr><td><b>PREMIERS.CS</b></td><td>crible d'Ératosthène et facteurs premiers</td></tr>
	<tr><td><b>MANDEL.CS</b></td><td>ensemble de Mandelbrot en caractères (structure Complexe, opérateurs)</td></tr>
</table>

Le dossier <b>Developer Kit</b> contient <b>Zero C# Developer</b> (CSDEV.EXE, icône d'une fenêtre d'éditeur marquée d'un dièse violet), l'environnement de développement de Zero C#, dans le seul fichier <code>APPS/CSDEV.PAS</code>. Il a les menus et l'apparence d'OS/2 Warp : Fichier, Édition, Affichage, Projet, Compiler, Fenêtre et Aide, barre d'outils, barre d'état. L'éditeur a plusieurs fenêtres dans la zone de travail (cascade, mosaïque), la <b>coloration syntaxique de C#</b> (mots-clés, types, chaînes, chaînes interpolées et verbatim, caractères, nombres, commentaires, directives #if), l'annulation, la recherche et le remplacement, l'indentation automatique, le commentaire des lignes et des modèles de programmes. Un <b>projet</b> (.ZCP) regroupe plusieurs sources ; la cible (OS/2, Windows ou DOS) se choisit dans le menu Projet ou dans les options du compilateur.

Pour compiler, l'environnement ne lance <b>que CSC.EXE</b>, en arrière-plan (DosExecPgm asynchrone) : il suit la compilation par sa minuterie, sans boucle d'attente, et lit la progression que CSC écrit dans une mémoire partagée (<code>\SHAREMEM\ZCSC.PRG</code>, option <code>/prg</code>). La boîte de progression montre le fichier, l'étape, la ligne, les erreurs et la durée ; elle n'est pas modale : la souris et le bureau restent disponibles pendant la compilation, et le bouton Annuler (ou Échap) arrête CSC. Les messages vont dans la fenêtre Messages : un double-clic sur une erreur (ou F8, erreur suivante) amène le curseur à sa ligne et à sa colonne. <b>Exécuter</b> (Ctrl+F9) compile si besoin puis lance le programme dans une nouvelle fenêtre OS/2, avec une pause à la fin ; un programme DOS y tourne dans la machine virtuelle DOS. Le menu Aide montre l'aide du compilateur (<code>CSC /help</code>), la liste des bibliothèques intégrées (<code>CSC /listlib</code>) et les extensions du langage.

<img width="640" height="480" alt="OS2-Zero : Zero C# Developer dans le dossier Developer Kit" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CSDEV_DEVKIT.png" />

<img width="640" height="480" alt="OS2-Zero : Zero C# Developer, MANDEL.CS avec la coloration syntaxique" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CSDEV_PRINCIPAL.png" />

<img width="640" height="480" alt="OS2-Zero : Zero C# Developer, compilation pour DOS suivie dans la boîte de progression" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CSDEV_COMPILE.png" />

<img width="640" height="480" alt="OS2-Zero : Zero C# Developer, erreur CS1002 dans la fenêtre Messages et ligne marquée" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CSDEV_ERREURS.png" />

<img width="640" height="480" alt="OS2-Zero : Zero C# Developer, choix de la cible OS/2, Windows ou DOS" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CSDEV_CIBLE.png" />

<img width="640" height="480" alt="OS2-Zero : Zero C# Developer, exécution de ERREURS.EXE (OS/2) dans une fenêtre" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CSDEV_EXEC_OS2.png" />

<img width="640" height="480" alt="OS2-Zero : Zero C# Developer, exécution de MANDEL.EXE (DOS, 8086) dans une fenêtre" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CSDEV_EXEC_DOS.png" />

<img width="640" height="480" alt="OS2-Zero : Zero C# Developer, options du compilateur" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CSDEV_OPTIONS.png" />

<img width="640" height="480" alt="OS2-Zero : Zero C# Developer, nouveau programme d'après un modèle" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CSDEV_MODELE.png" />

<img width="640" height="480" alt="OS2-Zero : Zero C# Developer, aide du compilateur (CSC /help)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CSDEV_AIDE_CSC.png" />

<img width="640" height="480" alt="OS2-Zero : Zero C# Developer, bibliothèques intégrées (CSC /listlib)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CSDEV_BIBLIOTHEQUES.png" />

<img width="640" height="480" alt="OS2-Zero : Zero C# Developer, langage et extensions de Zero C#" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CSDEV_LANGAGE.png" />

<img width="640" height="480" alt="OS2-Zero : à propos de Zero C# Developer" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CSDEV_APROPOS.png" />

Changements dans le système pour Zero C# :
<ul>
	<li><b>Noyau</b> : la sortie d'un programme sur la console (DosWrite, WriteConsole) interprète maintenant les séquences <b>ANSI</b>, comme ANSI ON d'OS/2 : couleurs (<code>ESC[...m</code>), effacement de l'écran et de la ligne (<code>J</code>, <code>K</code>), position et déplacements du curseur (<code>H</code>, <code>f</code>, <code>A</code> à <code>D</code>, <code>s</code>, <code>u</code>). Un programme OS/2 qui change de couleur affichait auparavant la séquence elle-même dans une fenêtre OS/2. Les octets de la séquence vont toujours tels quels à la console série et aux pseudo-terminaux.</li>
	<li><b>Construction</b> : CSC.EXE (1,4 Mo) dépasse 755 000 octets et il est compressé par MKZEXE (312 Ko) ; il est le 21<sup>e</sup> programme compressé (48 766 937 → 11 894 622 octets en tout) et Zero C# Developer le lance par DosExecPgm comme les autres outils du Developer Kit. Les images ISO font maintenant 62,5 Mo (62 545 920 octets).</li>
</ul>

Essais :
<ul>
	<li>Sous Linux : <code>CSC /TEST</code> (27 essais internes, 0 échec) ; 15 programmes d'essai compilés pour les trois cibles et exécutés dans un émulateur (le code DOS est vérifié instruction par instruction : seulement du 8086 et du 8087) ; le CSC.EXE compilé par OS2PC et celui de Free Pascal produisent des fichiers identiques octet pour octet.</li>
	<li>Dans OS2-Zero (QEMU), compilation faite par CSC.EXE lui-même : les 15 programmes d'essai en cible OS/2, Windows et DOS donnent la sortie attendue (codes de sortie compris) ; les 12 exemples donnent la même sortie sur les trois cibles ; <code>CSC /TEST</code> : 27 réussis. Durées dans QEMU : 1,0 s pour BONJOUR, 1,45 s pour un source de 541 lignes, dont une demi-seconde pour la bibliothèque intégrée (6 839 lignes de C#).</li>
	<li>Zero C# Developer : <code>CSDEV /TEST</code> (40 essais : coloration, lecture des messages, ligne de commande de CSC, annulation, indentation, recherche) ; compilation avec la souris qui bouge et Annuler ; erreur au double-clic ; exécution d'un programme OS/2 et d'un programme DOS (une fois corrigé : quand Ctrl+F9 devait d'abord compiler, la fenêtre du programme passait derrière l'environnement).</li>
	<li>Non essayé : un exécutable MZ sous un vrai MS-DOS, et un exécutable LX sous un vrai OS/2 Warp. La fin de l'entrée au clavier (Ctrl+Z) ne peut pas encore être donnée à un programme dans OS2-Zero : la console du noyau retire ce caractère et CMD.EXE n'a pas de redirection <code>&lt;</code>.</li>
</ul>

## Éditeur de liens LINK (LINK.PAS)


<b>LINK</b> (commande de CMD.EXE, <code>LINK.EXE</code>) est l'éditeur de liens de <a href="https://github.com/gladir/DEV-COOLS">DEV-COOLS</a> porté pour OS2-Zero : la version d'origine ne produisait que des programmes MS-DOS ; celle-ci lie aussi des programmes <b>OS/2</b> et <b>Windows</b>. Il lit les objets OMF (16 et 32 bits : THEADR, COMENT, EXTDEF, PUBDEF, LNAMES, SEGDEF, GRPDEF, FIXUPP, LEDATA, LIDATA, COMDEF, BAKPAT, ALIAS, LINNUM) et les bibliothèques .LIB, comme les .OBJ de MASM. Messages en français, avec les codes L de LINK de Microsoft.
<ul>
	<li><b>Syntaxe</b> de LINK de Microsoft et de LINK386 d'OS/2 : <code>LINK objet[+objet...] [,exe [,map [,bibliothèques [,def]]]] [;]</code>, questions pour les champs manquants, fichiers de réponse <code>@fichier.LNK</code>, variable LIB ; <code>LINK /?</code> donne toutes les options (/MAP, /STACK, /HEAP, /DOSSEG, /NOD, /NOI, /TRACE, /DEF, /API, /ENTRY, /BASE, /PMTYPE, /SUBSYSTEM...).</li>
	<li><b>Formats</b> : <b>MS-DOS</b> MZ (.EXE) et .COM (<code>/TINY</code>), <b>OS/2 1.x</b> NE 16 bits, <b>OS/2 2.x/Warp</b> LX 32 bits, <b>Windows</b> PE 32 bits (console ou fenêtre, table d'importation). Le format se choisit par <code>/FORMAT:DOS|COM|NE|LX|PE</code> (ou /DOS, /TINY, /NE, /LX, /PE), par <code>/SUBSYSTEM:CONSOLE|WINDOWS</code>, par le fichier .DEF (<code>EXETYPE DOS|OS2|WINDOWS|NT</code>, <code>NAME</code>), sinon d'après les objets (segments USE32 : LX, ou PE avec des noms Win32 décorés ; sinon MS-DOS).</li>
	<li><b>Importations</b> : <code>IMPORTS</code> du .DEF (<code>MODULE.nom</code> ou <code>MODULE.ordinal</code>), enregistrements IMPDEF des objets et des .LIB, et <code>/API</code> qui importe les fonctions connues (DOSCALLS, VIOCALLS, KBDCALLS par ordinal pour NE et LX ; KERNEL32 par nom pour PE, comme le demande le chargeur d'OS2-Zero).</li>
	<li><b>Carte</b> (/MAP) : segments, groupes, symboles publics par nom et par valeur, numéros de ligne, importations, point d'entrée.</li>
	<li>Compatible avec les .OBJ de MASM.PAS 1.0 (reconnus par leur commentaire), dont il contourne quelques écarts au format OMF. Nouvel exemple <code>C:\MASM\COMHELLO.ASM</code> : <code>MASM COMHELLO</code>, <code>LINK /TINY COMHELLO;</code>, <code>COMHELLO</code>.</li>
	<li>Limites : pas de DLL (LIBRARY refusé), ni d'overlays, d'EXEPACK ou de COMDAT ; pas de segments 16 bits dans un LX ou un PE ; un NE Windows (EXETYPE WINDOWS) est produit mais ne s'exécute pas sous OS2-Zero.</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : MASM puis LINK, programme MS-DOS d'un et de deux modules" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/LINK_DOS.png" />

<img width="640" height="480" alt="OS2-Zero : LINK produit des programmes OS/2 1.x (NE), OS/2 2.x (LX) et Windows (PE) qui s'exécutent" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/LINK_OS2.png" />

<img width="640" height="480" alt="OS2-Zero : LINK /?" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/LINK_AIDE.png" />

Essais faits dans OS2-Zero (QEMU) : <code>MASM HELLO</code> puis <code>LINK HELLO;</code> (98 octets, le programme s'exécute dans la machine virtuelle DOS) ; programme MS-DOS de deux modules ; .COM (<code>LINK /TINY</code>) ; programme OS/2 1.x NE (364 octets), OS/2 2.x LX de deux objets (641 octets) et tiré d'une .LIB avec /TRACE, Windows PE (2 048 octets) : chacun affiche son message ; ARITH, CALLSUB, FIBO et MACRO liés par LINK donnent la même sortie qu'avec <code>MASM /EXE</code>. Les objets 32 bits et NE des essais ont été faits par un petit générateur OMF hors du dépôt (MASM.PAS assemble du 8086).

<b>Nouveau (objets OMF conformes de MASM 1.1).</b> MASM écrit maintenant des objets conformes à la norme OMF (voir le paragraphe « Corrigé » de <a href="#macro-assembler-masmpas">Macro Assembler</a>) : LINK les lit par son chemin ordinaire, celui des objets de TASM, de NASM ou de Turbo Pascal (mot LOCAT octet fort d'abord, THREAD, FIXDAT, données de cadre et de cible, corrections additives). Son code n'a pas eu à changer : les programmes tirés des objets de MASM 1.1 sont identiques octet pour octet à ceux tirés des objets 1.0 (HELLO, ARITH, CALLSUB, FIBO, MACRO en MS-DOS et en NE, COMHELLO en .COM). La lecture spéciale des objets 1.0, reconnus par leur commentaire « Assembled by MASM.PAS 1.0 », est gardée pour les anciens objets. Essais dans OS2-Zero (QEMU) : objet de NASM 2.16 (<code>nasm -f obj</code>) lié à un module de MASM (<code>LINK NHELLO+ECRIRE;</code> : cadre DGROUP, appel d'un externe, pointeur 16:16 relogé) et objet dont les corrections passent par des THREAD : les programmes s'exécutent.

<b>Nouveau (EXTRN de MASM 1.2, demande 168).</b> Les objets de MASM 1.2 contiennent maintenant des EXTDEF et des corrections qui les visent (appels proches relatifs, pointeurs lointains, <code>SEG</code> d'un externe), des données relogeables (<code>DW etiquette</code>, <code>DD etiquette</code>) et des corrections relatives au groupe DGROUP (cadre F1) : LINK les lie sans changement de son code, en MS-DOS (MZ, avec la table de relogement pour les segments) comme en <code>/TINY</code>. Essais dans OS2-Zero : <code>LINK EXTMAIN+EXTLIB;</code> (exemples de <code>C:\MASM</code>), <code>LINK MMAIN+NMOD;</code> (MASM et NASM qui s'appellent l'un l'autre), <code>LINK /TINY TMAIN+TLIB;</code> : les programmes s'exécutent dans une fenêtre OS/2 (voir <a href="#macro-assembler-masmpas">Macro Assembler</a>). Avant, un objet de MASM qui citait un EXTRN donnait un programme qui bouclait, ou l'erreur L2033 (« cible de correction invalide »).

## Python 3 dans le Developer Kit (nouveau)

Le dossier Developer Kit a maintenant aussi un objet **Python 3** (icône bleue et jaune, à la fin du dossier). C'est un second lien vers le même programme `C:\PYTHON3.EXE` que l'objet Python 3 du dossier [Outils IA](Programmes-Outils-IA) : un double clic ouvre l'invite interactive de Python dans une fenêtre OS/2. Il n'apparaît que si PYTHON3.EXE est présent (`PMSHELL.PAS`, dossier `VK_DEVKIT`).

<img width="640" height="480" alt="OS2-Zero : dossier Developer Kit agrandi, avec l'objet Python 3 à la fin" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DEVKIT_PYTHON3.png" />

<b>Corrigé (demande 172).</b> Le Python 3 ouvert par cet objet joint et remplace les grands textes en temps linéaire (<code>' '.join</code> de 20 000 mots : 14,9 s → 10 ms dans QEMU), ses horloges (<code>time.time()</code>, <code>perf_counter()</code>, <code>monotonic()</code>) ne sautent plus d'une seconde, <code>(-2**63) * -1</code> donne le grand entier juste, <code>float('inf')</code> et <code>math.isinf</code> sont corrects, et les paquets à sous-modules installés par CONDA (packaging, toml, pyparsing...) s'importent ; <code>PYTHONPATH</code> accepte <code>;</code> et les lettres d'unité. Détails, causes et mesures : <a href="Programmes-Outils-IA#outils-ia--python-3-résumé-automatique-sumy-et-agent-conversationnel">Python 3</a>.

## Zero Node.js : NPM, NPX et Zero Node.js Developer (nouveau)

**Zero Node.js** est la plate-forme JavaScript d'OS2-Zero, **compatible avec Node.js 22 et npm 10**. Elle compte trois commandes, chacune écrite dans un seul fichier Pascal compilé par OS2PC : **NODE** (`NODE.PAS`, le moteur JavaScript et l'environnement de Node), **NPM** (`NPM.PAS`, le gestionnaire de paquets) et **NPX** (`NPX.PAS`, l'exécuteur de paquets). L'environnement **Zero Node.js Developer** (`APPS/NODEDEV.PAS`) du dossier Developer Kit est leur EDI. Le but est qu'un développeur Node.js tape sous OS2-Zero les commandes qu'il connaît (`npm init`, `npm install`, `npm run`, `npx ...`), avec les mêmes options, dans une fenêtre OS/2, l'invite de commandes, Bash ou l'EDI, et obtienne les mêmes fichiers et les mêmes sorties. Zero Node.js est compatible Node.js, mais peut comporter quelques ajouts ou différences par rapport à l'original : l'aide (`npm help`, `npm --help`) et `--zero-version` le disent en français, et les ajouts y sont marqués « (Zero Node.js) ».

### NODE : le moteur Zero Node.js (NODE.PAS) (nouveau)

`NODE.EXE` (`NODE.PAS`, environ 40 600 lignes en un seul fichier, sans dépendance) est la commande **node** d'OS2-Zero : un moteur JavaScript (ECMAScript 2023) et l'environnement de **Node.js v22.12.0**. On l'appelle comme le vrai node : `node fichier.js`, `node -e "..."`, `node -p "..."`, `node` seul pour le REPL, `node --check`, `node --test`. Les messages d'erreur, le format de `console.log` (util.inspect, avec ses couleurs) et les piles d'appels sont ceux de Node. `node --zero-version` dit en français que Zero Node.js est compatible Node.js et peut avoir quelques ajouts ; les ajouts sont marqués « (Zero Node.js) » dans `node --help`.

**Comment il marche.** Le source UTF-8 passe en UTF-16, puis dans un lexeur (insertion automatique des points-virgules exacte, expressions régulières littérales) et un analyseur à descente récursive qui construit un arbre. Viennent ensuite la résolution des portées (zone morte temporelle, fermetures), un générateur de bytecode et une machine virtuelle à pile, avec un ramasse-miettes par marquage et balayage. Le lexeur et l'analyseur reprennent les conventions de JSCW32.PAS du dépôt DEV-COOLS ; la chaîne compilateur → bytecode → machine virtuelle suit `APPS/PYTHON3.PAS`.

<ul>
	<li><b>Langage, en Pascal</b> : ES2023 complet, dont les classes et membres <code>#privés</code>, les générateurs, <code>async</code>/<code>await</code>, les itérateurs, <code>Proxy</code>/<code>Reflect</code>, BigInt, RegExp, Date avec fuseaux, tableaux typés et <code>Intl</code> (7 langues). La boucle d'événements a les phases de Node : minuteries, <code>setImmediate</code>, <code>process.nextTick</code>, microtâches, <code>beforeExit</code>.</li>
	<li><b>Modules de Node, en JavaScript embarqué dans le source</b> (84 modules) : CommonJS (<code>require</code>, .js et .json) ; modules ES (.mjs, <code>import</code>, <code>await</code> au sommet, <code>import()</code>) ; <code>fs</code>, <code>path</code>, <code>os</code>, <code>events</code>, <code>util</code>, <code>buffer</code>, <code>assert</code>, <code>stream</code>, <code>readline</code>, <code>child_process</code>, <code>crypto</code> (hachages), <code>node:test</code>, REPL...</li>
	<li><b>Paquets externes</b> : <code>require</code> et <code>import</code> cherchent dans <code>node_modules</code> comme Node (package.json, <code>main</code>, <code>exports</code>). Les paquets s'installent donc avec <a href="#npm--gestionnaire-de-paquets-compatible-npm-10">NPM</a>, et les scripts <code>npm run</code> et les exécutables de <code>node_modules\.bin</code> lancent ce NODE.EXE.</li>
	<li><b>Identité</b> : <code>process.platform</code> vaut <code>'win32'</code>, comme Node sous Windows, pour que les chemins <code>C:\...</code> se traitent comme les paquets l'attendent. La sortie vers la console est en CR LF (une fenêtre OS/2 ne revient pas en début de ligne sur un LF seul).</li>
	<li><b>Pas encore</b> : le réseau (<code>http</code>, <code>https</code>, <code>net</code>, <code>dgram</code> lèvent <code>ERR_ZERO_UNSUPPORTED</code> ; <code>fetch</code> ne lit que les URL <code>data:</code>), zlib sans compression, <code>worker_threads</code>, WebAssembly, <code>crypto.subtle</code>. Les caractères absents de la page 850 (emoji, €) s'affichent <code>?</code> dans une fenêtre OS/2. Le moteur est interprété : environ 80 fois plus lent que V8 sous QEMU.</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : node -v, node --zero-version, node -e et l'ordre de la boucle d'événements dans une fenêtre OS/2" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/NODE_VERSION.png" />

<img width="640" height="480" alt="OS2-Zero : REPL de Zero Node.js (await, _, require)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/NODE_REPL.png" />

<img width="640" height="480" alt="OS2-Zero : module ES avec await au sommet, accents, Intl et util.inspect" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/NODE_ESM.png" />

<img width="640" height="480" alt="OS2-Zero : erreur non interceptée de Zero Node.js, avec la pile au format de V8" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/NODE_ERREUR.png" />

Dans <b>Zero Node.js Developer</b>, F5 lance maintenant ce vrai node : la sortie, l'erreur et sa pile d'appels arrivent dans la fenêtre Sortie, les positions <code>C:\NODEJS\ERREUR.JS:6:22</code> sont des liens vers le source, et la ligne fautive est marquée en rouge dans l'éditeur.

<img width="640" height="480" alt="OS2-Zero : Zero Node.js Developer, ERREUR.JS exécuté par F5, pile d'appels avec liens vers le source" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/NODEDEV_ERREUR.png" />

Essais :
<ul>
	<li><b>Sous Linux</b>, NODE.PAS compilé par Free Pascal contre le vrai Node 22 : 317 scripts d'essai sur 317 donnent la même sortie ; 5 autres ont été écartés parce qu'ils affichent des détails internes de Node ou sa version exacte.</li>
	<li><b>Dans OS2-Zero sous QEMU</b>, 271 de ces scripts lancés un par un :
		<ul>
			<li>245 donnent la même sortie ;</li>
			<li>12 la même une fois ramenés à la page 850 ;</li>
			<li>9 la même au mélange près de la sortie standard et de la sortie d'erreur ;</li>
			<li>5 diffèrent pour des raisons connues : <code>fileURLToPath</code> se comporte comme Node sous Windows, <code>isTTY</code> vaut vrai sur la console, et deux écarts viennent du banc d'essai.</li>
		</ul>
	</li>
	<li><b>Avec NPM, NPX et l'EDI</b> : <code>npm init -y</code>, <code>npm pkg set scripts.start="node index.js"</code>, <code>npm start -- a b</code>, <code>npx -c "node -v"</code> ; dans l'EDI, F5 sur ERREUR.JS.</li>
</ul>

### NPM : gestionnaire de paquets compatible npm 10

`NPM.EXE` est un programme natif (il ne lance NODE.EXE que pour les scripts du package.json et les exécutables des paquets). Il lit le registre **registry.npmjs.org** en HTTPS (TCPIP32.DLL et TLS32.DLL, mandataire HTTP accepté) et écrit les mêmes fichiers que npm 10 : `package.json`, `package-lock.json` (version 3), `node_modules` et `node_modules/.package-lock.json`. Les sorties lisibles par une machine (`--json`, `--parseable`, le verrou, les messages `npm error ...`) restent en anglais et identiques à celles de npm.
<ul>
	<li><b>Commandes</b> : install (i, add), ci, uninstall, update, prune, dedupe, ls, outdated, explain, fund, audit, run, exec, init, view, pack, publish, config, get, set, prefix, root, bin, cache, version, pkg, search, query, dist-tag, owner, access, token, docs, sbom, rebuild, doctor, diff, completion, help... avec leurs options, alias et abréviations.</li>
	<li><b>Moteur</b> : semver et spécifications de paquets comme node-semver et npm-package-arg ; arbre réel, virtuel et idéal comme @npmcli/arborist (placement, déduplication, dépendances dev, optional et peer, plates-formes os/cpu) ; archives .tgz (inflate, deflate, tar) ; intégrité SHA-1, SHA-256 et SHA-512 ; configuration .npmrc (projet, utilisateur, global), variables <code>npm_config_*</code>.</li>
	<li><b>Scripts</b> : <code>npm run</code> et les scripts du cycle de vie passent par CMD.EXE, ou par BASH.EXE quand ils ont une syntaxe de sh évidente (<code>&amp;&amp;</code>, <code>$VAR</code>, <code>rm</code>, <code>cp</code>...) ; les variables <code>npm_package_*</code>, <code>npm_lifecycle_event</code> et le PATH avec <code>node_modules\.bin</code> sont donnés au script.</li>
	<li><b>Particularités d'OS2-Zero</b> : il n'y a pas de liens symboliques, <code>node_modules\.bin</code> contient donc des lanceurs <code>NOM.cmd</code> (CMD.EXE) et <code>NOM</code> (sh pour Bash), et <code>npm link</code> copie le paquet ; une ligne de commande et une variable tiennent en 255 caractères (le PATH des scripts est raccourci) ; les modules natifs (node-gyp) ne se construisent pas (avertissement, l'installation continue) ; l'arbre de <code>npm ls</code> est en ASCII (<code>unicode=true</code> donne les traits de la page 850).</li>
	<li><b>Emplacements</b> : cache <code>C:\NPM\CACHE</code>, configuration <code>C:\NPM\.npmrc</code> (ou <code>%HOME%</code>), préfixe global <code>C:\NPM</code> (<code>npm install -g</code>), qui est dans le PATH. Le projet lui-même (node_modules, package-lock.json) demande une unité à noms longs : disque HPFS, FAT32 avec noms longs ou disque virtuel D:. Sur le CD en direct, le disque virtuel D: fait 4 Mo : assez pour de petits paquets ; pour un projet plus gros, utiliser un disque dur installé.</li>
	<li><b>Derrière un mandataire</b> : <code>npm config set https-proxy http://hote:port</code>.</li>
	<li><b>Ajouts (Zero Node.js)</b> : <code>--zero-version</code> (version de Zero Node.js et message de compatibilité), <code>--zero-utf8</code>, <code>script-shell=bash|cmd</code>, variable <code>ZERO_NPM_HTTPDBG</code> (fichier de diagnostic des requêtes HTTP).</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : npm -v, npx -v et npm --zero-version dans une fenêtre OS/2" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/NPM_VERSION.png" />

<img width="640" height="480" alt="OS2-Zero : npm i lodash, npm ls et npm run hello dans une fenêtre OS/2" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/NPM_INSTALL.png" />

<img width="640" height="480" alt="OS2-Zero : npm view, npm outdated, npx -c et npm audit" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/NPM_VIEW.png" />

<img width="640" height="480" alt="OS2-Zero : npm help, avec le message de compatibilité de Zero Node.js" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/NPM_AIDE.png" />

**Nouveau : `npm /?`.** Comme les commandes d'OS/2 et de DOS, `npm /?` affiche l'aide générale de npm (la même que `npm -h`, `npm -?` ou `npm --help`), et `npm <commande> /?` l'aide de cette commande (`npm install /?` donne l'usage, les options et les alias de `npm install`). C'est un ajout de Zero Node.js, cité dans l'aide (« npm /? ... (Zero Node.js) » et la ligne « Zero Node.js additions »). Essai (QEMU, invite de commandes par COM1) : `npm /?` et `npm install /?` affichent bien ces aides.

### NPX : exécuteur de paquets compatible npx

Comme le vrai `npx` depuis npm 7, `NPX.EXE` traduit ses arguments vers <code>npm exec</code> : il insère <code>exec</code> et <code>--</code> avant le premier argument, réécrit <code>-p</code> en <code>--package</code>, <code>--shell</code> en <code>--script-shell</code> et <code>--no-install</code> en <code>--yes=false</code>, développe les abréviations de npm et affiche les messages de npx pour les options retirées (<code>npx: the --npm argument has been removed.</code>). Il lance ensuite NPM.EXE (variable <code>ZERO_NPM</code>, sinon le dossier de NPX.EXE, sinon le PATH) et rend son code de sortie : cache, <code>node_modules\.bin</code> et question « Ok to proceed? » sont ceux de <code>npm exec</code>. Exemples : <code>npx cowsay hi</code>, <code>npx -y -p is-number -c "echo ok"</code>, <code>npx -p typescript tsc --version</code>.

### Zero Node.js Developer (APPS/NODEDEV.PAS)

L'objet **Zero Node.js Developer** du dossier Developer Kit (icône : hexagone vert portant « JS ») ouvre l'EDI de Zero Node.js. Il reprend la charpente de Zero C# Developer : fenêtres multiples dans la fenêtre principale, menus d'OS/2 (Fichier, Édition, Rechercher, Affichage, Projet, Exécuter, npm, Outils, Fenêtre, Aide), barre d'outils, ligne d'état, boîtes de dialogue grises et carnet à reliure.
<ul>
	<li><b>Éditeur</b> : coloration de JavaScript (.js, .mjs, .cjs, .jsx : mots-clefs, globales de Node, chaînes, gabarits <code>`...${expr}...`</code> sur plusieurs lignes, expressions régulières, nombres, commentaires et JSDoc), de TypeScript, de JSON et de Markdown ; annuler et rétablir sur plusieurs niveaux, Rechercher/Remplacer, Aller à la ligne, commenter, indenter, retrait automatique, appariement des accolades, numéros de ligne ; fichiers en UTF-8 (avec ou sans BOM) affichés en page 850, fin de ligne LF ou CRLF gardée ; trois thèmes.</li>
	<li><b>Exécution sans geler le bureau</b> : NODE, NPM et NPX sont lancés dans un pseudo-terminal du noyau (comme le serveur SSH) et lus par un fil séparé ; la fenêtre <b>Sortie</b> montre leur texte au fil de l'eau avec les couleurs ANSI, et la ligne <b>Entrée</b> envoie une ligne à l'entrée standard du programme (readline, REPL) ou lance une commande (<code>node</code>, <code>npm</code>, <code>npx</code>, <code>dir</code>...). Les positions des piles d'erreur (<code>C:\X\APP.JS:12:5</code>) sont soulignées : un clic ouvre le fichier à la ligne ; <code>node --check</code> marque la ligne fautive. Maj+F5 arrête le programme.</li>
	<li><b>Projet</b> = un dossier avec un package.json : Nouveau projet (Application console, Serveur HTTP, Serveur Express, Bibliothèque en module ES, Tests node:test), explorateur de projet, fenêtre des <b>Scripts npm</b> (double clic : <code>npm run</code>), fenêtre des <b>Dépendances</b> (Ajouter, Retirer, Mettre à jour, Vérifier), package.json modifié dans un carnet de paramètres d'OS/2 ou en texte.</li>
	<li><b>Exécuter</b> : le fichier (F5, <code>node fichier.js</code>), le projet (Ctrl+F5, <code>npm start</code>), avec des arguments, les tests (Ctrl+T), vérifier la syntaxe (F9, <code>node --check</code>), mode surveillance (<code>node --watch</code>) ; menu <b>npm</b> : install, ci, update, outdated, audit, run, init, version, pack, commande libre ; Outils : npx, versions, Options (chemins de node, npm et npx, tabulations, thème, options de node, rangés dans OS2.INI).</li>
	<li>Lancé sans fichier, l'EDI se place dans <b>C:\NODEJS</b>, où sont installés dix exemples : BONJOUR, ASYNC, CLASSES, ERREUR, EVENEMNT, LIREFICH, MATH, QUESTION, SERVEUR et TESTS (.JS). <code>NODEDEV /TEST</code> fait ses essais internes sans fenêtre (résultats sur COM1).</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : dossier Developer Kit avec l'objet Zero Node.js Developer" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DEVKIT_NODEDEV.png" />

<img width="640" height="480" alt="OS2-Zero : Zero Node.js Developer, éditeur JavaScript coloré et npm -v dans la fenêtre Sortie" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/NODEDEV_NPM.png" />

<b>Corrigé (OS2PC, Delete sur une AnsiString).</b> En essayant NPM, on a trouvé un défaut du runtime d'OS2PC : <code>Delete</code> sur une AnsiString recopiait la fin de la chaîne octet par octet <i>jusqu'au premier #0</i> et laissait les anciens octets derrière. Une AnsiString qui contient des données binaires (une réponse gzip, une archive .tgz) était donc corrompue par <code>Delete(S, 1, K)</code>. La fin de la chaîne est maintenant déplacée selon sa longueur (<code>REP MOVSB</code>, avec le #0 final).

Essais faits dans OS2-Zero (QEMU, réseau e1000 par un mandataire de l'hôte) : <code>npm -v</code>, <code>npm init -y</code>, <code>npm i is-number</code>, <code>npm i lodash</code>, <code>npm i express@4</code> (68 paquets), <code>npm ci</code>, <code>npm ls</code>, <code>npm outdated</code>, <code>npm audit</code>, <code>npm view</code>, <code>npm pkg set</code> puis <code>npm run</code>, <code>npm cache verify</code>, <code>npx -y -p is-number -c "echo npx ok"</code> ; dans l'EDI, ouvert depuis le dossier Developer Kit : <code>npm -v</code> par la ligne Entrée. Sous Linux, NPM.PAS compilé par Free Pascal donne les mêmes sorties, octet par octet, que le vrai npm 10.9 pour la plupart des commandes (sauf le numéro de version, les horodatages et les UUID).

## ADAC, compilateur Ada (ADAC.PAS)

ADAC est un compilateur Ada complet écrit en un seul fichier Pascal, compilé par OS2PC. Il reprend les compilateurs Ada du dépôt DEV-COOLS (ADA86, ADACW32 et les traducteurs ADA2*) et leur dialecte, avec la sémantique complète d'Ada : résolution des surcharges, génériques, types étiquetés. Comme Zero C#, il écrit lui-même l'exécutable :
<ul>
<li><code>/T:OS2</code> (par défaut) : LX 32 bits qui n'importe que DOSCALLS.DLL, pour OS/2 Warp et OS2-Zero ;</li>
<li><code>/T:WIN</code> : PE 32 bits console pour Windows ;</li>
<li><code>/T:DOS</code> : MZ 8086 pour MS-DOS.</li>
</ul>
Ligne de commande : <code>ADAC [options] fichier.adb [autres.adb/.ads ...]</code>. Options :
<ul>
<li><code>/O:</code> nom de l'exécutable ;</li>
<li><code>/I:</code> répertoires des unités (répétable, ou <code>/I:A;B</code>) ;</li>
<li><code>/SYNTAX</code> analyse seulement ;</li>
<li><code>/ERRLIMIT:n</code>, <code>/FULLPATHS</code>, <code>/NOLOGO</code>, <code>/NOWARN</code> ;</li>
<li><code>/NOCHECKS</code> sans contrôles à l'exécution ;</li>
<li><code>/STACK:octets</code> taille de la pile ;</li>
<li><code>/PRG</code> progression dans <code>\SHAREMEM\ZADAC.PRG</code>, pour Ada Developer ;</li>
<li><code>/V</code>, <code>/TIME</code> détails et durées des étapes ;</li>
<li><code>/?</code> aide.</li>
</ul>
Les messages ont la forme <code>fichier.adb(ligne,colonne): erreur: message</code>. Le code de sortie vaut 0 (réussite), 1 (erreurs) ou 2 (ligne de commande).

Une unité citée par <code>with</code> est cherchée dans le répertoire du source, puis dans les répertoires <code>/I:</code>, selon la convention de GNAT (Geom.Polys → GEOM-POLYS.ADS / .ADB) avec les variantes 8.3 (GEOM-POL.ADS) ; une sous-unité <code>separate</code> suit la même règle.

Toute la bibliothèque de base est intégrée, écrite en Ada dans le programme ; seules les unités citées sont compilées :
<ul>
<li>Ada.Text_IO avec fichiers, Integer_IO, Modular_IO, Float_IO, Fixed_IO, Decimal_IO, Enumeration_IO ; Ada.Text_IO.Unbounded_IO ; Ada.Integer_Text_IO et Ada.Float_Text_IO ;</li>
<li>Ada.Strings (Maps, Fixed, Unbounded) ; Ada.Characters (Latin_1, Handling) ;</li>
<li>Ada.Numerics (Elementary_Functions, Float_Random, Discrete_Random) ;</li>
<li>Ada.Command_Line, Ada.Environment_Variables, Ada.Calendar, Ada.Real_Time, Ada.Exceptions ;</li>
<li>Ada.Unchecked_Conversion, Ada.Unchecked_Deallocation, Ada.Containers.Vectors ;</li>
<li>Interfaces, Interfaces.C, System.</li>
</ul>

Les tâches et les objets protégés forment un sous-ensemble séquentiel. Un objet protégé devient un paquetage. Une tâche sans entrée s'exécute à son activation. Les entrées de tâche, <code>accept</code> et <code>select</code> sont refusés. Les autres limites sont :
<ul>
<li>pas de contrôle de discriminant sur les composants de variante ;</li>
<li>pas de finalisation automatique ;</li>
<li>pas de System.Machine_Code, de flux, de Sequential_IO / Direct_IO, ni de Wide_*.</li>
</ul>

Les extensions de DEV-COOLS (<code>Put (Integer)</code>, <code>Length</code>, <code>Index</code>, <code>Count</code>, <code>Trim (S, n)</code>, <code>Is_In (C, chaîne)</code>...) sont acceptées ; elles cèdent toujours devant les sous-programmes standard. Plus de 40 exemples se trouvent dans C:\ADA : BONJOUR, PILETEST (avec le paquetage PILES), GEOMTEST (unité fille et separate), FORMES, GENERIQ, EXCEPT, TEXTIO, CHAINES, VECTEURS, TACHES, ERREURS, et les essais T01 à T35 de DEV-COOLS. ADAC.EXE dépasse 755 000 octets : il est livré compressé (OS2Z).

<img width="640" height="480" alt="ADAC : BONJOUR compilé pour OS/2, Windows et DOS" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ADAC.png" />
<img width="640" height="480" alt="ADAC /?" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ADACAIDE.png" />
<img width="720" height="400" alt="ADAC : erreurs et unité trouvée seule" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ADACERR.png" />
<img width="720" height="400" alt="Exécutables DOS produits par ADAC" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ADACDOS1.png" />
<img width="720" height="400" alt="Exécutables DOS produits par ADAC (suite)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ADACDOS2.png" />

Essai de contrôle (QEMU, par COM1) : BONJOUR (cible OS/2) affiche « Bonjour, OS2-Zero ! » et « Total : 6 » ; PILETEST compilé en <code>/T:WIN</code> s'exécute dans OS2-Zero (pile, exception Pile_Vide attrapée) ; GEOMTEST trouve seul l'unité fille et la sous-unité <code>separate</code> ; ERREURS.ADB donne ses trois erreurs avec ligne et colonne ; <code>/T:DOS</code> écrit un MZ de 121 428 octets. L'agent qui l'a écrit a comparé 49 programmes à GNAT (<code>gnatmake -gnat2012</code>) : 45 donnent la même sortie, les 4 autres touchent les limites ci-dessus.

## Ada Developer (APPS/ADADEV.PAS)

Le dossier <b>Developer Kit</b> contient <b>Ada Developer</b> (ADADEV.EXE, icône d'une fenêtre d'éditeur marquée d'un A jaune sur une pastille bleue), l'environnement de développement du langage Ada, dans le seul fichier <code>APPS/ADADEV.PAS</code>. Le compilateur n'y est pas : l'EDI appelle <code>ADAC.EXE</code> (ADAC.PAS), sans jamais bloquer le bureau. Il a les menus et l'apparence d'OS/2 Warp : Fichier, Édition, Recherche, Projet, Compiler, Exécuter, Outils, Fenêtre et Aide, barre d'outils et barre d'état. L'éditeur a plusieurs fenêtres dans la zone de travail (cascade, mosaïque) et la <b>coloration syntaxique d'Ada 2012</b> : mots réservés, types et paquetages prédéfinis, commentaires <code>--</code>, chaînes, caractères, attributs (<code>Integer'Image</code>), nombres en base (<code>16#FF#</code>), pragmas. S'y ajoutent l'indentation automatique propre à Ada (<code>is</code>, <code>begin</code>, <code>loop</code>, <code>end</code>...), le commentaire des lignes, la recherche et le remplacement, l'annulation, et sept modèles (procédure principale, spécification et corps de paquetage, programme interactif, types et exceptions, générique, tâches).
<ul>
<li><b>F12</b> passe de la spécification (.ADS) au corps (.ADB) et inversement ; si le corps n'existe pas, Ada Developer le crée à partir de la spécification, avec un corps vide pour chaque sous-programme.</li>
<li><b>F9</b> compile pour la cible choisie (OS/2 LX, Windows PE ou DOS MZ). Une boîte non modale suit la progression d'ADAC et permet de l'arrêter. Les erreurs vont dans la fenêtre <b>Messages</b> ; un double clic ou F8 va à la ligne fautive.</li>
<li><b>Ctrl+F9</b> compile si besoin, puis exécute le programme dans une fenêtre, avec une pause à la fin.</li>
<li>Un projet (.ADP) regroupe plusieurs unités ; la boîte <b>Options</b> règle la cible, les répertoires (/I:), l'exécutable produit et le chemin d'ADAC.</li>
<li>Le menu Aide résume le langage, les paquetages standard, les attributs et les pragmas, et les options d'ADAC.</li>
<li>Lancé sans fichier, Ada Developer se place dans <code>C:\ADA</code>, où se trouvent les exemples.</li>
<li>Si ADAC.EXE manque, la fenêtre Messages l'explique.</li>
</ul>



<img width="640" height="480" alt="L'objet Ada Developer dans le dossier Developer Kit" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ADADEV_DOSSIER.png" />
<img width="640" height="480" alt="Ada Developer : trois sources Ada en mosaïque" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ADADEV_MOSAIQUE.png" />
<img width="640" height="480" alt="Ada Developer : menu Fenêtre" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ADADEV_MENU_FENETRE.png" />
<img width="640" height="480" alt="Ada Developer : BONJOUR.ADB compilé par ADAC" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ADADEV_BONJOUR.png" />
<img width="640" height="480" alt="Ada Developer : BONJOUR.EXE exécuté par Ctrl+F9" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ADADEV_EXECUTER.png" />
<img width="640" height="480" alt="Ada Developer : erreurs de ERREURS.ADB dans la fenêtre Messages" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ADADEVC.png" />
<img width="640" height="480" alt="Ada Developer : PILETEST exécuté" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ADADEVX.png" />
<img width="640" height="480" alt="Ada Developer : corps PILES.ADB créé à partir de la spécification (F12)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ADADEV_CORPS.png" />
<img width="640" height="480" alt="Ada Developer : modèles de nouveau fichier" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ADADEV_MODELES.png" />
<img width="640" height="480" alt="Ada Developer : Options" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ADADEV_OPTIONS.png" />
<img width="640" height="480" alt="Ada Developer : aide sur les paquetages standard" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ADADEV_AIDE.png" />
<img width="640" height="480" alt="Ada Developer : À propos" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ADADEV_APROPOS.png" />
<img width="640" height="480" alt="Ada Developer : ADAC.EXE introuvable" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ADADEV_SANSADAC.png" />

La fenêtre Messages montre le bilan d'ADAC puis celui de l'EDI (lignes, avertissements, durée, taille de l'exécutable). Limites : le corps créé par F12 ne traite que les sous-programmes du premier niveau du paquetage (pas les tâches ni les objets protégés) ; le retrait automatique est heuristique (une ligne à la fois).

## MODULA2C, compilateur Modula-2 (MODULA2C.PAS)

<b>MODULA2C</b> (MODULA2C.EXE, source [MODULA2C.PAS](https://github.com/gladir/OS2-0/blob/main/MODULA2C.PAS), un seul fichier compilé par OS2PC, sans <code>{$I}</code>) est un compilateur Modula-2 complet (PIM3/PIM4, avec des apports d'ISO), porté des compilateurs Modula-2 du dépôt DEV-COOLS (MOD2CW32, MODII86, GENIM2, RELMOD). Il écrit lui-même l'exécutable, sans assembleur ni éditeur de liens, pour trois cibles :

<ul>
<li><code>/T:OS2</code> (par défaut) : exécutable <b>LX</b> 32 bits qui n'importe que DOSCALLS.DLL ;</li>
<li><code>/T:WIN</code> : exécutable <b>PE</b> console Win32 (KERNEL32) ;</li>
<li><code>/T:DOS</code> : exécutable <b>MZ</b> 8086 pour MS-DOS (session DOS d'OS2-Zero).</li>
</ul>

<code>MODULA2C [options] fichier.mod [autres.def/.mod]</code>. Les modules importés sont cherchés (Nom.DEF puis Nom.MOD, aussi en 8.3) dans le répertoire du source, puis dans les répertoires <code>/I:</code> (répétable, ou <code>A;B</code>), et compilés automatiquement ; un module de définition ou d'implémentation donné seul est vérifié. Options : <code>/O:</code> exécutable produit, <code>/SYNTAX</code>, <code>/ERRLIMIT:n</code>, <code>/FULLPATHS</code>, <code>/NOLOGO</code>, <code>/NOWARN</code>, <code>/NOCHECKS</code>, <code>/STACK:</code>, <code>/V</code>, <code>/TIME</code>, <code>/PRG</code> (progression dans <code>\SHAREMEM\ZM2C.PRG</code>, pour Modula-2 Developer), <code>/?</code> ou <code>/H</code>. Messages <code>fichier.mod(ligne,colonne): erreur: ...</code> (ou <code>avertissement</code>), puis le bilan « Compilation réussie / échouée » ; codes de sortie 0, 1 et 2.

<ul>
<li><b>Langage</b> : modules programme, de définition et d'implémentation, modules locaux (EXPORT [QUALIFIED]), types opaques ; tous les types de base (SHORT/LONG compris), énumérations, intervalles, ensembles jusqu'à 256 éléments, BITSET ; tableaux à plusieurs dimensions, tableaux ouverts, articles à variantes, pointeurs, types procédure ; procédures emboîtées, WITH, CASE, FOR ... BY, LOOP/EXIT ; procédures standard et SYSTEM (ADR, CAST, TSIZE, SHIFT/ROTATE, NEWPROCESS/TRANSFER) ; fonctions qui rendent un article ou un tableau (ISO) ; <code>EXTERNAL [STDCALL|CDECL] 'DLL.Fonction'</code>.</li>
<li><b>Bibliothèques intégrées</b> (pour les trois cibles) : SYSTEM, Storage, InOut, RealInOut, Terminal, Strings, MathLib0, MathLib, NumberIO, Conversions, FileSystem, Args, SysClock, et les modules ISO STextIO, SWholeIO, SRealIO, SLongIO, SIOResult, IOConsts, ConvTypes, WholeStr, RealStr, LongStr, RealMath, LongMath.</li>
<li><b>Contrôles à l'exécution</b> : indices, intervalles, NIL, CASE sans branche, débordements, division par zéro, fonction sans RETURN, pile ; le message donne le fichier et la ligne (<code>/NOCHECKS</code> les retire).</li>
<li><b>Pas encore fournis</b> : IOTRANSFER et LISTEN, tableaux ouverts à plusieurs dimensions, constructeurs de tableaux et d'articles, exceptions et FINALLY d'ISO, COMPLEX, modules TextIO, StdChans et LongIO.</li>
<li><b>Exemples</b> dans <code>C:\MODULA2</code> : BONJOUR, PILES (.DEF et .MOD, type opaque), NPI (calculatrice qui importe Piles), TRI, ENSEMBLE, REINES, HANOI, REELS, FICHIER, COROUT, ISOIO, FIGURES, ERREURS (erreurs de compilation voulues), EXECERR (erreur d'exécution voulue).</li>
</ul>

Essais dans QEMU : les 12 exemples exécutables se compilent et donnent les sorties attendues (REINES : 92 solutions ; COROUT : somme des carrés 385 ; NPI : « 3 4 + 5 * -> 35 »...), ainsi que des programmes /T:WIN et /T:DOS.

<img width="640" height="480" alt="MODULA2C : aide" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/MODULA2C_AIDE.png" />
<img width="640" height="480" alt="MODULA2C : compilation et exécution de BONJOUR" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/MODULA2C_BONJOUR.png" />
<img width="640" height="480" alt="MODULA2C : erreurs de compilation" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/MODULA2C_ERREURS.png" />
<img width="640" height="480" alt="MODULA2C : erreur d'exécution avec le fichier et la ligne" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/MODULA2C_EXECERR.png" />
<img width="640" height="480" alt="MODULA2C : nombres réels" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/MODULA2C_REELS.png" />
<img width="640" height="480" alt="MODULA2C : programme Windows (/T:WIN)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/MODULA2C_WIN.png" />
<img width="640" height="480" alt="MODULA2C : programme MS-DOS (/T:DOS)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/MODULA2C_DOS.png" />

<b>Corrigé (coroutines en cible DOS).</b> Un programme MS-DOS qui crée une coroutine (<code>NEWPROCESS</code>, par exemple COROUT.MOD) s'arrêtait au premier <code>TRANSFER</code> sur « code d'opération invalide ». Le support d'exécution (M2RTS) place le cadre de départ de la coroutine (32 octets) en haut de son espace de travail. En 16 bits, il normalise l'adresse pour que ce cadre ne franchisse pas la fin d'un segment, mais il ne le faisait qu'au-delà de FFF0h : quand le haut de l'espace tombait entre FFE0h et FFEFh, la fin du cadre (adresse de la procédure, à +28) passait au-delà de FFFFh et l'adresse lue était fausse. Le seuil est maintenant FFE0h, comme dans OBERONC : COROUT.EXE pour DOS donne la même sortie qu'en OS/2 (somme des carrés 385). La même correction est faite dans les copies de ce support d'exécution que contiennent COBOLC et F77C (ces deux langages ne créent pas de coroutines).

<img width="640" height="480" alt="MODULA2C : COROUT.MOD compilé pour DOS (/T:DOS) et exécuté" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/MODULA2C_COROUT_DOS.png" />

## Modula-2 Developer (APPS/M2DEV.PAS)

Le dossier <b>Developer Kit</b> contient <b>Modula-2 Developer</b> (M2DEV.EXE, source [APPS/M2DEV.PAS](https://github.com/gladir/OS2-0/blob/main/APPS/M2DEV.PAS), icône d'une fenêtre d'éditeur et d'une plaque vert foncé marquée « M2 »), l'environnement de développement du langage Modula-2 d'OS2-Zero, aux menus d'OS/2 (Fichier, Édition, Recherche, Projet, Compiler, Exécuter, Outils, Fenêtre, Aide). Tout l'EDI est dans ce fichier ; pour compiler, il n'appelle que <b>MODULA2C.EXE</b> (cherché dans les Options, à côté de M2DEV.EXE, dans <code>C:\</code> puis dans le PATH), lancé en arrière-plan : le bureau reste disponible, une boîte non modale montre l'étape, la ligne, les erreurs et les avertissements.

<ul>
<li><b>Fenêtres multiples (MDI)</b> à la façon d'OS/2 : Cascade, Mosaïque, Suivante (F6), Liste (Alt+0), fenêtre Messages.</li>
<li><b>Coloration du Modula-2</b>, sensible à la casse comme le langage : mots réservés (en MAJUSCULES seulement), identificateurs standard et modules de la bibliothèque, chaînes, nombres (0FFH, 17B, 41C, réels), commentaires <code>(* ... *)</code> imbriqués et sur plusieurs lignes, pragmas <code>&lt;* ... *&gt;</code>.</li>
<li><b>Retrait automatique</b> : un niveau de plus après THEN, DO, OF, BEGIN, LOOP, REPEAT, RECORD, VAR..., recul immédiat de END, ELSE, ELSIF, UNTIL ; tabulation de 2 espaces ; Commenter / Décommenter (Ctrl+K, Ctrl+U).</li>
<li><b>Définition et implémentation</b> : F12 passe de X.DEF à X.MOD et inversement ; si X.MOD n'existe pas, l'EDI crée l'IMPLEMENTATION MODULE à partir du DEFINITION MODULE (importations, types opaques réalisés par un pointeur, une procédure vide par en-tête).</li>
<li><b>Compiler</b> (F9) compile le module principal pour la cible choisie (Projet → Cible : OS/2 LX, Windows PE ou DOS MZ) ; Maj+F9 vérifie la syntaxe ; <b>Compiler tout</b> vérifie les modules de définition et d'implémentation ouverts puis compile les programmes, avec un bilan. Les erreurs vont dans la fenêtre <b>Messages</b> et les lignes fautives sont marquées en rouge ; double-clic ou Entrée sur un message : le fichier s'ouvre à la ligne et à la colonne ; F8 / Maj+F8 : erreur suivante / précédente.</li>
<li><b>Exécuter</b> (Ctrl+F9) lance le programme produit dans une fenêtre, avec une pause à la fin.</li>
<li>Projets <code>.M2P</code>, 8 modèles, aide du langage, de la bibliothèque (celle que fournit réellement MODULA2C), des procédures standard et des options de MODULA2C ; réglages dans <code>M2DEV.INI</code> ; <code>M2DEV /TEST</code> fait 57 essais (sortie sur COM1). Lancé sans fichier, Modula-2 Developer se place dans <code>C:\MODULA2</code>, où sont les exemples. Si MODULA2C.EXE manque, la fenêtre Messages dit où il a été cherché.</li>
</ul>

Essais dans QEMU avec le vrai MODULA2C : BONJOUR.MOD compilé (F9) puis exécuté (Ctrl+F9) ; ERREURS.MOD donne ses 5 erreurs, marquées dans l'éditeur ; Compiler tout sur PILES.DEF, BONJOUR.MOD, ERREURS.MOD et NPI.MOD (qui importe Piles) : 4 fichiers, 5 erreurs, 2,9 s.

<img width="640" height="480" alt="L'objet Modula-2 Developer dans le dossier Developer Kit" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/M2DEV_DOSSIER.png" />
<img width="640" height="480" alt="Modula-2 Developer : BONJOUR.MOD compilé par MODULA2C" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/M2DEV_COMPILATION.png" />
<img width="640" height="480" alt="Modula-2 Developer : BONJOUR.EXE exécuté par Ctrl+F9" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/M2DEV_EXECUTER.png" />
<img width="640" height="480" alt="Modula-2 Developer : erreurs de ERREURS.MOD dans la fenêtre Messages" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/M2DEV_ERREURS.png" />
<img width="640" height="480" alt="Modula-2 Developer : Compiler tout" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/M2DEV_COMPILER_TOUT.png" />
<img width="640" height="480" alt="Modula-2 Developer : implémentation PILES.MOD créée à partir de la définition (F12)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/M2DEV_IMPLEMENTATION.png" />
<img width="640" height="480" alt="Modula-2 Developer : retrait automatique" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/M2DEV_RETRAIT.png" />
<img width="640" height="480" alt="Modula-2 Developer : menu Fenêtre" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/M2DEV_MENU_FENETRE.png" />
<img width="640" height="480" alt="Modula-2 Developer : boîte Ouvrir dans C:\MODULA2" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/M2DEV_OUVRIR.png" />
<img width="640" height="480" alt="Modula-2 Developer : modèles de nouveau fichier" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/M2DEV_MODELES.png" />
<img width="640" height="480" alt="Modula-2 Developer : Options du compilateur" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/M2DEV_OPTIONS.png" />
<img width="640" height="480" alt="Modula-2 Developer : aide sur le langage" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/M2DEV_AIDE.png" />
<img width="640" height="480" alt="Modula-2 Developer : À propos" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/M2DEV_APROPOS.png" />
<img width="640" height="480" alt="Modula-2 Developer : MODULA2C.EXE introuvable" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/M2DEV_SANSM2C.png" />

## Assembleurs de DEV-COOLS (11 processeurs)


Onze assembleurs en ligne de commande s'ajoutent au Developer Kit. Dix sont portés du dépôt <a href="https://github.com/gladir/DEV-COOLS">DEV-COOLS</a> ; le onzième, <b>ASMARM</b>, est un assembleur ARM écrit pour OS2-Zero, car DEV-COOLS n'en avait pas (il n'y a qu'un émulateur ARM64 dans DEVENV.PAS et un désassembleur dans OBJDUMP.PAS). Chacun est un seul fichier Pascal à la racine du dépôt, compilé par OS2PC (et aussi par Free Pascal, pour les essais sous Linux). Ce sont des commandes de CMD.EXE (fenêtre OS/2 ou plein écran), décrites dans la <a href="Commandes">Référence des commandes</a> (<code>VIEW CMDREF</code>) et dans <code>HELP</code> ; <b>Assembler Developer</b> (plus bas) les pilote depuis Presentation Manager.

<table>
	<tr><th>Commande</th><th>Source</th><th>Processeur</th><th>Ce qu'elle produit</th><th>Exemples (C:\ASMDEV)</th></tr>
	<tr><td><b>ML</b></td><td><code>ML.PAS</code></td><td>80386 (Win32), compatible MASM 6</td><td>.386, .MODEL FLAT, PROC USES, LOCAL, INVOKE ; exécutable <b>PE32</b> console (qui s'exécute dans OS2-Zero), objet COFF (/c), listing (/Fl)</td><td>386HELLO, 386FIBO, 386FACT (.ASM)</td></tr>
	<tr><td><b>ASM68</b></td><td><code>ASM68.PAS</code></td><td>Motorola 68000</td><td>macros, étiquettes locales ; S-Record (.S68) et listing paginé</td><td>68KHELLO, 68KFIBO, 68KFACT (.X68)</td></tr>
	<tr><td><b>ASM8080</b></td><td><code>ASM8080.PAS</code></td><td>Intel 8080</td><td>binaire .BIN, listing .LIS, objet texte .DAT ; exemples CP/M (.COM en 0100h, BDOS)</td><td>85HELLO, 85FIBO, 85MAJ (.A80)</td></tr>
	<tr><td><b>ASMZ80</b></td><td><code>ASMZ80.PAS</code></td><td>Zilog Z80</td><td>comme ASM8080, jeu complet du Z80 (IX, IY, DJNZ...)</td><td>Z80HELLO, Z80FIBO (.Z80)</td></tr>
	<tr><td><b>ASM6502</b></td><td><code>ASM6502.PAS</code></td><td>MOS 6502</td><td>macros, page zéro ; binaire avec -B, listing</td><td>65HELLO, 65FIBO, 65MAJ (.A65)</td></tr>
	<tr><td><b>ASMZ8000</b></td><td><code>ASMZ8000.PAS</code></td><td>Zilog Z8000 (Z8002)</td><td>binaire et listing ; IN/OUT ajoutés</td><td>Z8KHELLO, Z8KFIBO (.Z8K)</td></tr>
	<tr><td><b>OS9ASM</b></td><td><code>OS9ASM.PAS (ASM.PAS de DEV-COOLS)</code></td><td>Motorola 6809, OS-9 de Microware</td><td>module OS-9 (.obj), listing sur la sortie standard ; appels F$Exit et I$WritLn</td><td>69HELLO, 69FIBO (.A69)</td></tr>
	<tr><td><b>ASM430</b></td><td><code>ASM430.PAS</code></td><td>TI MSP430</td><td>image de 2 Ko (F800h à FFFFh, vecteur de reset) et listing</td><td>430HELLO, 430FIBO, 430FACT (.S43)</td></tr>
	<tr><td><b>ASM89</b></td><td><code>ASM89.PAS</code></td><td>Intel 8089 (processeur d'entrées-sorties)</td><td>binaire et listing</td><td>89HELLO, 89COMPT, 89COPIE (.A89)</td></tr>
	<tr><td><b>ASMPCODE</b></td><td><code>ASMPCODE.PAS</code></td><td>p-code UCSD Pascal</td><td>p-code brut (.COD)</td><td>PCHELLO, PCFIBO, PCFACT (.PCA)</td></tr>
	<tr><td><b>ASMARM</b></td><td><code>ASMARM.PAS (nouveau)</code></td><td>ARM 32 bits (ARMv4T, ARMv5TE) et Thumb</td><td>syntaxe GNU as et armasm, LDR Rx,=valeur, ADR, étiquettes locales 1b/1f, .include ; binaire (8000h), exécutable <b>ELF32</b>, listing ; <code>/TEST</code> : 102 encodages vérifiés</td><td>ARMHELLO, ARMFIBO, ARMTHUMB (.ARM)</td></tr>
</table>

<ul>
	<li><b>Messages et codes de retour communs</b> : les erreurs ont la forme <code>FICHIER(ligne) : erreur : texte</code> (<code>error A2nnn:</code> pour ML, forme d'origine <code>CHEMIN(ligne): texte</code> pour OS9ASM) ; le code de retour est 0 (succès), 1 (erreurs d'assemblage) ou 2 (ligne de commande fausse, source absent, sortie impossible) ; <code>/?</code> affiche l'aide.</li>
	<li><b>CD-ROM</b> : si le fichier de sortie ne peut pas être créé (répertoire en lecture seule), il est écrit dans le répertoire courant, puis dans <code>D:\</code>, puis dans <code>C:\</code>, avec une note qui donne le nom retenu.</li>
	<li><b>Exemples</b> : 30 programmes (Bonjour, Fibonacci, factorielles, majuscules) dans <code>C:\ASMDEV</code>, préfixés par le processeur (<code>386</code>, <code>68K</code>, <code>85</code>, <code>Z80</code>, <code>65</code>, <code>Z8K</code>, <code>69</code>, <code>430</code>, <code>89</code>, <code>PC</code>, <code>ARM</code>). Chacun suit la convention d'entrées-sorties de son processeur (BDOS de CP/M pour le 8080 et le Z80, TRAP #15 à la façon d'Easy68K pour le 68000, semihosting pour l'ARM, appels d'OS-9 pour le 6809, ports de sortie pour le 6502, le MSP430, le Z8000 et le 8089), celle que suit le simulateur d'Assembler Developer.</li>
	<li><b>Défauts de l'original corrigés</b> au passage : ML (<code>$</code> seul, ordre <code>SUB ESP</code> / <code>PUSH</code> de PROC USES LOCAL, qui écrasait un registre sauvé) ; ASM68 (étiquettes locales assemblées fausses sans erreur, erreurs affichées deux fois, symbole indéfini accepté) ; ASM8080 et ASMZ80 (boucle sans fin après END) ; ASMZ8000 (immédiats octet, chaînes) ; ASM430 et ASM89 (mnémonique inconnu en retrait, symboles définis deux fois) ; ASMPCODE (<code>DB</code> ignoré).</li>
	<li><b>Vérifié</b> : dans OS2-Zero (QEMU), les exemples s'assemblent sans erreur et les fichiers produits (BIN, LIS, S68, COD, ELF, exe, obj...) sont identiques octet pour octet à ceux des mêmes sources compilées par Free Pascal sous Linux ; les programmes PE32 de ML s'exécutent (<code>386FACT</code> rend le code 12). Sous Linux, les binaires des exemples ont été exécutés dans des simulateurs (CP/M 8080 et Z80, 6502, 6809/OS-9, ARM, MSP430, p-code, 68000) ; les encodages d'ASMARM ont été comparés à ceux de llvm-mc (416 instructions ARM et 81 Thumb identiques). Le 8089 n'a pas de simulateur : ses encodages ont été relus à la main.</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : ASMARM assemble ARMTHUMB.ARM (BIN, ELF, LST), ASMARM /TEST, erreurs, OS9ASM" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ASMARM.png" />

<img width="640" height="480" alt="OS2-Zero : ASMZ80 et ASM6502 assemblent leurs exemples, puis ASMZ80 signale deux erreurs" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ASMZ80.png" />

<b>Corrigé (OS9ASM sur C:).</b> Compilé par l'ancien OS2PC, OS9ASM écrivait un module vide, ou « WRITE ERROR », sur <code>C:</code> : sa constante <code>ImageSize</code> portait le nom d'une fonction de Graph et était ignorée, si bien que son tampon de code ne faisait qu'un octet. OS2PC est corrigé (voir [Construction](Construction#os2pc--constante-qui-porte-le-nom-dune-routine-prédéfinie-imagesize-corrigé)) ; <code>OS9ASM C:\ASMDEV\69HELLO.A69</code> écrit maintenant <code>69HELLO.OBJ</code> (73 octets) dans <code>C:\ASMDEV</code>.

## Assembler Developer (APPS/ASMDEV.PAS)


**Assembler Developer** (ASMDEV.EXE, dossier Developer Kit) est l'environnement de développement des onze assembleurs de DEV-COOLS (section précédente) : Z80, 8080, 6502, 68000, ARM, MSP430, 6809/OS-9, Z8000, p-code UCSD, 8089 et 80386 (ML), auxquels s'ajoute le 8086 de MS-DOS (<a href="#macro-assembler-masmpas">MASM</a>, voir « Nouveau (MASM, Intel 8086) » plus bas). C'est une application Presentation Manager aux menus d'OS/2 (Fichier, Edition, Recherche, Assembleur, Exécuter, Outils, Fenêtre, Aide), à fenêtres multiples (MDI), avec barre d'outils et barre d'état. Le source est un seul fichier Pascal (environ 16 800 lignes) qui part de la charpente de Modula-2 Developer.

<ul>
	<li><b>Menu Assembleur</b> : les douze processeurs, celui de la fenêtre active coché. L'extension ne suffit pas toujours (un <code>.ASM</code> ou un <code>.S</code> peut être écrit pour n'importe quel processeur) : le choix se fait d'abord par une ligne <code>; ASMDEV: Z80</code> dans le source (« Écrire la ligne ASMDEV: » l'ajoute), puis par le choix gardé dans <code>ASMDEV.INI</code>, puis par le contenu (« Détecter le processeur » : directives et mnémoniques caractéristiques, <code>LD A,(HL)</code>, <code>MOVE.L</code>, <code>LDA #$</code>, <code>.386</code>, <code>MOV.W</code>...), enfin par l'extension. Le processeur s'affiche dans le titre (<code>[Z80]</code>), la barre d'outils et la barre d'état.</li>
	<li><b>Coloration syntaxique propre à chaque processeur</b> : mnémoniques, registres, directives, nombres (<code>$FF</code>, <code>0FFh</code>, <code>0xFF</code>, <code>%1010</code>), chaînes, étiquettes et commentaires (<code>;</code>, <code>*</code> en colonne 1 pour le 68000 et le 6809, <code>@</code> et <code>//</code> pour l'ARM).</li>
	<li><b>F9 Assembler</b> : l'assembleur choisi tourne sans bloquer le bureau ; sa sortie va dans la fenêtre <b>Messages</b>, dont les lignes d'erreur (toutes les formes des douze assembleurs) mènent à la ligne fautive, marquée en rouge ; Alt+F8 / Alt+F7 : erreur suivante / précédente. Les commandes se règlent dans Outils → Options.</li>
	<li><b>Ctrl+F9 Exécuter</b> : un <b>simulateur intégré</b> exécute le programme dans une fenêtre MDI « Exécution » : console, registres, drapeaux, octets du PC, mémoire ; F7 pas à pas, F8 pas principal, F4 jusqu'au curseur, F5 point d'arrêt (clic dans la gouttière), Échap pour interrompre, limite d'instructions (1 000 000). Il charge les S-records, Intel HEX, objets DEV-COOLS, ELF32, modules OS-9 et <code>.COD</code>, et suit la convention d'entrées-sorties de chaque exemple : BDOS de CP/M (Z80, 8080), sorties en <code>$F001</code> (6502), <code>TRAP #15</code> à la façon d'Easy68K et <code>TRAP #1</code> du GEMDOS (68000), semihosting (ARM, A32 et Thumb), appels d'OS-9 (6809), ports de sortie (MSP430, Z8000, 8089), interprète du p-code. Pour le 80386, l'exécutable PE32 produit par ML se lance dans une fenêtre OS/2, avec une pause à la fin ; un programme 68000 peut aussi être lancé dans l'émulateur Atari ST (un <code>.PRG</code> est fabriqué à partir des S-records).</li>
	<li><b>Fichier → Exemples</b> : les 31 exemples de <code>C:\ASMDEV</code> et les 6 de <code>C:\MASM</code> (8086), avec le processeur et la description de chacun ; lancé sans fichier, Assembler Developer se place dans ce répertoire. « Nouveau à partir d'un modèle » donne un squelette par processeur.</li>
	<li>Ligne de commande : <code>ASMDEV [fichiers] [/CPU:Z80] [/TEST]</code> ; <code>/TEST</code> : 66 essais sur COM1 (les onze simulateurs, les chargeurs, la détection du processeur, l'analyse des messages, la coloration).</li>
	<li>Le Gestionnaire de fichiers (Explorateur) et North Commander ouvrent les sources <code>.Z80 .A80 .A65 .X68 .ARM .S43 .A69 .Z8K .A89 .PCA</code> dans Assembler Developer.</li>
</ul>

Essais dans OS2-Zero (QEMU) : <code>ASMDEV /TEST</code> réussit ses 59 essais ; les exemples de chaque processeur s'assemblent avec l'assembleur du dépôt puis s'exécutent dans le simulateur (« Bonjour depuis le Z80 ! », Fibonacci du Z8000 jusqu'à 28657, 69HELLO depuis <code>C:\ASMDEV</code>...) ; 386HELLO s'exécute dans une fenêtre OS/2. Non vérifié : le programme 68000 lancé dans l'émulateur Atari ST (le bureau GEM s'ouvre, mais l'exécution du <code>.PRG</code> n'a pas été vue).

<img width="640" height="480" alt="Assembler Developer dans le dossier Developer Kit" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ASMDEV_DEVKIT.png" />
<img width="640" height="480" alt="Assembler Developer : quatre sources (Z80, 6502, 68000, ARM) en mosaïque, colorés" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ASMDEV.png" />
<img width="640" height="480" alt="Assembler Developer : menu Assembleur, Zilog Z80 coché" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ASMDEV_MENU.png" />
<img width="640" height="480" alt="Assembler Developer : erreur d'assemblage dans la fenêtre Messages, ligne marquée en rouge" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ASMDEV_ERREUR.png" />
<img width="640" height="480" alt="Assembler Developer : Z80HELLO exécuté dans le simulateur (registres, mémoire, console)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ASMDEV_EXEC.png" />
<img width="640" height="480" alt="Assembler Developer : pas à pas" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ASMDEV_PAS.png" />
<img width="640" height="480" alt="Assembler Developer : 69HELLO assemblé par OS9ASM dans C:\ASMDEV et exécuté (6809, OS-9)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ASMDEV_6809.png" />
<img width="640" height="480" alt="Assembler Developer : boîte Exemples" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ASMDEV_EXEMPLES.png" />
<img width="640" height="480" alt="Assembler Developer : À propos" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ASMDEV_APROPOS.png" />

<b>Nouveau (MASM, Intel 8086).</b> Assembler Developer pilote aussi <a href="#macro-assembler-masmpas">MASM.EXE</a>, le macro assembleur 8086 compatible MASM 5.x déjà présent dans le Developer Kit : douzième entrée du menu Assembleur, « Intel 8086 / MS-DOS (MASM) », affichée <code>[8086]</code> dans le titre et la barre d'état.
<ul>
	<li><b>Choix du processeur</b> : un <code>.ASM</code> peut être du 80386 (ML) ou du 8086 (MASM) ; le contenu les départage : <code>.MODEL SMALL</code> (TINY, COMPACT, MEDIUM, LARGE, HUGE), <code>.8086</code>, <code>.286</code>, <code>DOSSEG</code>, <code>@DATA</code>, <code>INT 21h</code>, <code>SEGMENT</code>/<code>ASSUME</code>/<code>ENDS</code>, <code>MOV AH,</code> désignent le 8086 ; <code>.386</code>, <code>.MODEL FLAT</code>, <code>INVOKE</code>, <code>INCLUDELIB</code>, les registres de 32 bits désignent le 80386. Les extensions <code>.A86</code> et <code>.86</code> donnent le 8086 ; la ligne <code>; ASMDEV: 8086</code> (ou <code>MASM</code>) et <code>/CPU:8086</code> le forcent.</li>
	<li><b>Coloration</b> : directives de MASM 5 (<code>.MODEL</code>, <code>.STACK</code>, <code>.DATA</code>, <code>.CODE</code>, <code>DOSSEG</code>, <code>GROUP</code>, <code>STRUC</code>, <code>IRPC</code>, <code>@DATA</code>...), mnémoniques et registres du 8086.</li>
	<li><b>F9</b> lance <code>MASM /EXE source</code> : un .EXE MS-DOS (MZ) d'un seul module, à côté du source. Un source au modèle TINY (<code>.MODEL TINY</code> ou <code>ORG 100h</code>) est un programme .COM : Assembler Developer lance alors <code>MASM source</code> puis, s'il a réussi, <code>LINK /TINY nom;</code> (gabarit <code>MASM %S &amp; LINK /TINY %N;</code> : « &amp; » enchaîne deux programmes ; la sortie des deux va dans la fenêtre Messages). Les erreurs de MASM (<code>HELLO.ASM(12) : error A2  1: ...</code>) mènent à la ligne fautive comme les autres.</li>
	<li><b>Ctrl+F9</b> exécute le .EXE (ou le .COM) dans une fenêtre OS/2, dans la machine virtuelle DOS du noyau, avec la pause de fin si elle est demandée (Outils → Options).</li>
	<li><b>Fichier → Exemples</b> ajoute les exemples de <code>C:\MASM</code> (HELLO, ARITH, FIBO, MACRO, CALLSUB, COMHELLO), montrés <code>MASM\NOM.ASM</code> ; « Nouveau à partir d'un modèle » a un modèle « 8086 : programme MS-DOS (MASM) » ; l'aide (Processeurs, Entrées-sorties) décrit le 8086. Outils → Options a une douzième ligne de commande (<code>MASM /EXE %S</code>).</li>
	<li><code>ASMDEV /TEST</code> : 66 essais (détection du 8086 par <code>.MODEL SMALL</code>, par <code>ORG 100h</code>, par <code>SEGMENT</code>/<code>ASSUME</code> ; découpage du gabarit « A &amp; B » ; un modèle par processeur ; message d'erreur de MASM).</li>
</ul>

<b>Corrigé (Nouveau à partir d'un modèle).</b> Le sous-menu comptait comme des modèles les lignes de commentaire du modèle ARM (qui commencent par <code>@</code>, le commentaire de l'assembleur ARM) : les entrées 6809 à 80386 ouvraient le mauvais squelette. Un modèle commence maintenant par <code>@</code> suivi de son nom ; les douze entrées ouvrent chacune le leur.

Essais dans OS2-Zero (QEMU) : <code>ASMDEV /TEST</code> réussit ses 66 essais ; <code>C:\MASM\HELLO.ASM</code> est reconnu comme du 8086, F9 l'assemble (« Assemblage réussi »), Ctrl+F9 affiche « Bonjour, MASM pour OS2-Zero ! » dans une fenêtre OS/2 ; <code>COMHELLO.ASM</code> (modèle TINY) passe par MASM puis LINK /TINY et <code>COMHELLO.COM</code> s'exécute ; les exemples 80386 de <code>C:\ASMDEV</code> restent reconnus comme du 80386.

<img width="640" height="480" alt="Assembler Developer : HELLO.ASM de C:\MASM, reconnu comme du 8086 et assemblé par MASM" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ASMDEV_MASM.png" />
<img width="640" height="480" alt="Assembler Developer : HELLO.EXE (MASM) exécuté dans une fenêtre OS/2" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ASMDEV_8086.png" />
<img width="640" height="480" alt="Assembler Developer : COMHELLO.COM, assemblé par MASM puis lié par LINK /TINY, exécuté" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ASMDEV_COM.png" />
<img width="640" height="480" alt="Assembler Developer : menu Assembleur, douze processeurs, Intel 8086 / MS-DOS (MASM) coché" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ASMDEV_MENU86.png" />
<img width="640" height="480" alt="Assembler Developer : Nouveau à partir d'un modèle, les douze modèles" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ASMDEV_MODELES.png" />

## Désassembleurs de DEV-COOLS (14 commandes)

Quatorze désassembleurs en ligne de commande, portés du dépôt <a href="https://github.com/gladir/DEV-COOLS">DEV-COOLS</a> (demande 164), complètent les <a href="#assembleurs-de-dev-cools-11-processeurs">assembleurs</a>. Chacun est un seul fichier Pascal à la racine du dépôt, compilé par OS2PC (et aussi par Free Pascal pour des essais sous Linux) ; ce sont des commandes de CMD.EXE, listées par HELP et décrites dans la Référence des commandes (<code>VIEW CMDREF DISEXE</code>). <code>/?</code> donne l'aide de chacun (messages en français). Le fichier d'entrée est ouvert en lecture seule ; si le fichier de sortie ne peut pas être créé (CD-ROM), il est écrit dans le répertoire courant, puis <code>D:\</code>, puis <code>C:\</code>.

<table>
	<tr><th>Commande</th><th>Syntaxe</th><th>Ce qu'elle fait</th></tr>
	<tr><td><b>DIS6502</b></td><td><code>DIS6502 [-A=adr] [-D=adr,nb] [-S] [-O=nom] fichier</code></td><td>Désassembleur MOS 6502 : listing, ou source réassemblable par ASM6502 avec -S (ORG, étiquettes Lxxxx, DB). -A origine, -D zone de données, -O fichier de sortie ; nombres 512, $0200, 0x0200 ou 0200H. Les opcodes non documentés sont écrits en DB en mode -S.</td></tr>
	<tr><td><b>DIS6809</b></td><td><code>DIS6809 [-A=adr] [-D=adr,nb] [-S] [-O=nom] fichier</code></td><td>Désassembleur Motorola 6809 : reconnaît les modules OS-9 (en-tête, nom, point d'entrée, CRC) ; source réassemblable par OS9ASM avec -S (OPT M, ORG, PCR, FCB pour les encodages que l'assembleur ne reproduit pas).</td></tr>
	<tr><td><b>DIS8080</b></td><td><code>DIS8080 [-A=adr] [-D=adr,nb] [-S] [-O=nom] fichier</code></td><td>Désassembleur Intel 8080/8085 (RIM, SIM) : listing ou source réassemblable par ASM8080 (-S) ; un .COM prend l'origine 0100H ; -d ADDR COUNT est aussi admis.</td></tr>
	<tr><td><b>DISCRAY1</b></td><td><code>DISCRAY1 fichier [-O=listing] [-A=adresse] [-LE] [-NC]</code></td><td>Désassembleur du supercalculateur Cray-1 (parcelles de 16 bits, adresses en octal) : -LE parcelles petit-boutistes, -NC sans les parcelles en octal ; codes vectoriels 160 à 177 décodés ; code de retour 4 si des instructions sont tronquées.</td></tr>
	<tr><td><b>DISDCU</b></td><td><code>DISDCU fichier.dcu [fichier.pas]</code></td><td>Décompile une unité Delphi compilée (.DCU Win32, Delphi 2 à 11 environ) en source .PAS : uses, types simples, variables, constantes, classes et procédures, avec le code 80386 désassemblé dans un bloc asm et les appels nommés par les correctifs. Code de retour 0 (complet), 1 (erreur) ou 2 (partiel).</td></tr>
	<tr><td><b>DISEXE</b></td><td><code>DISEXE [-16|-32] [-o fichier] [-map fichier] [-v] [-hex] fichier.exe</code></td><td>Désassembleur de programmes .EXE MZ (DOS 16 bits) et PE 32 bits : source .ASM (syntaxe MASM) avec étiquettes sub_/loc_, importations, données et chaînes, puis un rapport. Nouveau décodeur x86 (8086 à P6, x87, préfixes, ModR/M, SIB), vérifié contre objdump.</td></tr>
	<tr><td><b>DISNT</b></td><td><code>DISNT [options] fichier</code></td><td>Analyseur et désassembleur d'images PE/COFF de Windows NT (programmes, DLL, pilotes .SYS ; les EXE et DLL d'OS2-Zero sont aussi des PE32) : en-têtes, sections, importations (DLL!fonction), exportations, relogements, chaînes, et code 32 bits avec appels nommés par l'IAT. /O: /IMPORTS /EXPORTS /RELOC /STRINGS /ENTRY /XREF /DEMANGLE /SYSCALL /ASM:NASM... (DISNT /?).</td></tr>
	<tr><td><b>DISOBJ</b></td><td><code>DISOBJ [fichier-obj] [sortie] [/LANGUAGE:TEXT|TURBOPASCAL]</code></td><td>Analyse et désassemble un fichier objet .OBJ, OMF (MASM, TASM, Turbo Pascal, NASM, 16 et 32 bits) ou COFF i386 : chaque enregistrement (LNAMES, SEGDEF, PUBDEF, EXTDEF, LEDATA, FIXUPP...) ou les sections et symboles COFF, et le code annoté par les corrections. Sans fichier, il le demande ; sans sortie, le résultat va à l'écran.</td></tr>
	<tr><td><b>DISOVL</b></td><td><code>DISOVL [-o fichier] [-loadseg:XXXX] [-reloc:XXXX] [-entry:XXXX] [-map fichier] [-v] [-hex] fichier.ovl</code></td><td>Désassemble un overlay DOS (.OVL, en-tête MZ) en .ASM 8086/80286/80386 : suit le flux d'exécution, nomme les sous-programmes et les étiquettes, applique les relogements MZ, annote les interruptions DOS et les ports, signale les instructions du mode protégé et finit par un rapport.</td></tr>
	<tr><td><b>DISPAK</b></td><td><code>DISPAK [options] fichier.pak [fichier.asm]</code></td><td>Désassemble une cartouche .PAK du TRS-80 Color Computer 3 (6809E ou HD6309 avec -cpu 6309 ; en-tête PAK reconnu, ou ROM brute) en .ASM, liste .LST ou texte : étiquettes, octets, cycles, registres GIME/SAM/PIA, EQU, références croisées, chaînes, symboles (-symbols). DISPAK -h pour toutes les options.</td></tr>
	<tr><td><b>DISPCODE</b></td><td><code>DISPCODE fichier [/S=début] [/N=nb] [/NOOPCODE]</code></td><td>Désassembleur de p-code UCSD p-System II ; la sortie est relue telle quelle par ASMPCODE.</td></tr>
	<tr><td><b>DISPRG</b></td><td><code>DISPRG fichier.prg [-o sortie.s] [-v] [-hex] [-sym] [-reloc] [-data]</code></td><td>Désassembleur des programmes Atari ST (.PRG, .TOS, .TTP, .APP, .GTP, .ACC, 68000) en source .S : sections TEXT, DATA et BSS, table des symboles, relogements ; les modes d'adressage interdits sur le 68000 deviennent des DC.W.</td></tr>
	<tr><td><b>DISSYS</b></td><td><code>DISSYS fichier [/O:fichier] [/FMT:SYS|COM|EXE|RAW|AUTO] [/SEG:xxxx] [options]</code></td><td>Désassembleur récursif de noyaux et pilotes DOS 16 bits (MSDOS.SYS, IO.SYS, pilotes DEVICE=, .COM, .EXE MZ, image brute comme OS2LDR) : suit les CALL et JMP, annote l'en-tête de pilote (Strategy, Interrupt), les appels INT 21h/2Fh/13h/10h et les structures DOS (DPB, SFT, MCB, InDOS). Exemple : DISSYS C:\OS2LDR /FMT:RAW /SEG:2000 /O:D:\LDR.ASM.</td></tr>
	<tr><td><b>DISZ80</b></td><td><code>DISZ80 [-A=adr] [-D=adr,nb] [-S] [-O=nom] fichier</code></td><td>Désassembleur Zilog Z80 complet (CB, ED, DD/FD, DDCB, IXH/IXL, SLL) : listing ou source réassemblable par ASMZ80 (-S).</td></tr>
</table>

<ul>
	<li><b>Allers-retours vérifiés</b> : désassembler avec <code>-S</code> puis réassembler redonne le fichier d'origine, octet pour octet, pour DIS6502 (ASM6502), DIS6809 (OS9ASM), DIS8080 (ASM8080), DISZ80 (ASMZ80) et DISPCODE (ASMPCODE), sur les exemples de <code>C:\ASMDEV</code> et sur des binaires aléatoires, dans OS2-Zero (QEMU) comme sous Linux.</li>
	<li><b>Sorties identiques</b> dans OS2-Zero et sous Linux (Free Pascal), comparées par COMP et par CRC32, pour les 14 commandes ; DISEXE, DISNT et DISOBJ ont aussi été comparés à <code>objdump</code> (SORT.EXE, MOUCALLS.DLL, OS2KRNL, objets OMF et COFF).</li>
	<li><b>Défauts de l'original corrigés</b> au passage : décodeur x86 de DISEXE et DISNT refait (opérandes de LEA inversés, immédiats mal lus, x87 absent...), DISOBJ réécrit (il plantait ou bouclait), DIS6502 (octets perdus, cible des branchements, opcode 97h), DISCRAY1 (SHL/SHR, DSHL), DISPRG (EXT.L lu comme MOVEM, suffixe de taille doublé), DISPAK (déplacement PCR).</li>
	<li><b>Défauts trouvés dans les assembleurs, corrigés</b> : ASMZ80 refusait <code>BIT</code>, <code>RES</code> et <code>SET n,r</code> (« Trop d'opérandes ») et ASM8080 codait RIM et SIM 30H et 38H au lieu de 20H et 30H ; DISZ80 et DIS8080 les écrivent maintenant en clair.</li>
	<li><b>Limites</b> : DISNT ne désassemble pas le code x64 ni ARM (il en lit les en-têtes) ; MMX et SSE sortent en DB ; le .ASM de DISEXE n'est pas garanti réassemblable ; DISSYS ne traite que le code 16 bits ; DISDCU s'arrête proprement sur un type qu'il ne connaît pas (code de retour 2, note dans le .PAS) ; DISPRG montre les destinations en adresses ; les objets produits par MASM.EXE 1.0 avaient des FIXUPP hors norme OMF (octet fort du mot LOCAT écrit en second), que DISOBJ lisait de travers : corrigé dans MASM 1.1 (voir <a href="#macro-assembler-masmpas">Macro Assembler</a>), DISOBJ lit maintenant tous les objets de MASM, et aussi les anciens objets 1.0 (paragraphe « Corrigé (demande 168) » ci-dessous).</li>
</ul>

<b>Corrigé (demande 168) : DISOBJ lit les anciens objets de MASM 1.0.</b> Un .OBJ écrit par MASM.PAS 1.0 (avant la demande 169) s'affichait de travers dans DISOBJ, ou était refusé (code 2 pour ARITH, FIBO et MACRO) : il fallait le réassembler. DISOBJ reconnaît maintenant un tel objet à son commentaire « Assembled by MASM.PAS 1.0 », comme LINK, ajoute la mention <b>« objet MASM 1.0 (ancien format) »</b> et lit ses enregistrements à l'ancienne : mot LOCAT octet faible d'abord, cadre F0 annoncé sans donnée lu comme le cadre de la cible, déplacement écrit après la cible (signalé « déplacement aussi dans les données »), bit M à 0 des corrections BASE signalé, corrections parasites de la passe 1 en tête du premier FIXUPP marquées « parasite de la passe 1 de MASM 1.0 (ignorée par LINK) », nom vide du groupe affiché DGROUP, octet de trop du MODEND sauté. Essais : les six exemples de <code>C:\MASM</code> assemblés par MASM 1.0 se lisent avec le code 0, et leur désassemblage donne les mêmes instructions, aux mêmes adresses, que celui des objets de MASM 1.2 ; seule la note d'une correction diffère (<code>BASE SEG(_DATA)</code> au lieu de <code>BASE GRP(DGROUP)</code> : MASM 1.0 visait le segment). Dans OS2-Zero (QEMU), DISOBJ.EXE compilé par OS2PC écrit pour ces six objets un texte identique (COMP) à celui de la version Linux, et lit avec le code 0 les 19 objets des essais de MASM 1.2 et de NASM.

<img width="640" height="480" alt="DIS6502 désassemble 65HELLO.BIN dans une fenêtre OS/2" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DIS6502_FENETRE.png" />

<img width="640" height="480" alt="DISEXE : rapport final du désassemblage de SORT.EXE" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DISEXE_FENETRE.png" />

<img width="640" height="480" alt="DISOBJ : objet OMF 16 bits désassemblé, avec les corrections" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DISOBJ_FENETRE.png" />

<img width="640" height="480" alt="DISDCU : unité Delphi décompilée en .PAS, blocs asm" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DISDCU_FENETRE.png" />

<img width="640" height="480" alt="DISOVL : rapport final du désassemblage d'un overlay DOS" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DISOVL_FENETRE.png" />

<img width="640" height="480" alt="DISPAK : cartouche CoCo 3 désassemblée (étiquettes, octets)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DISPAK_FENETRE.png" />

<img width="640" height="480" alt="DISPRG : rapport du désassemblage d'un programme Atari ST" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DISPRG_FENETRE.png" />

## OBERONC, compilateur Oberon (OBERONC.PAS)

<b>OBERONC</b> (OBERONC.EXE, source [OBERONC.PAS](https://github.com/gladir/OS2-0/blob/main/OBERONC.PAS), un seul fichier compilé par OS2PC, sans <code>{$I}</code>) est un compilateur Oberon (Oberon de 1990, avec les apports d'Oberon-2 et d'Oberon-07), d'après les compilateurs Oberon du dépôt DEV-COOLS (OBERCW32, OBERON86, OBERON2C). Il reprend l'infrastructure de MODULA2C (représentation intermédiaire, écriture des exécutables, bibliothèque écrite dans le langage source) avec un avant entièrement nouveau. Il écrit lui-même l'exécutable, sans assembleur ni éditeur de liens, pour trois cibles :

<ul>
<li><code>/T:OS2</code> (par défaut) : exécutable <b>LX</b> 32 bits qui n'importe que DOSCALLS.DLL ;</li>
<li><code>/T:WIN</code> : exécutable <b>PE</b> console Win32 (KERNEL32) ;</li>
<li><code>/T:DOS</code> : exécutable <b>MZ</b> 8086 pour MS-DOS (session DOS d'OS2-Zero).</li>
</ul>

<code>OBERONC [options] fichier.obn [autres modules .obn]</code>. Les modules importés (<code>IMPORT F := Formes</code>) sont cherchés dans le répertoire du source puis dans les répertoires <code>/I:</code>, et compilés dans le même exécutable. Options : <code>/O:</code> exécutable produit, <code>/SYNTAX</code>, <code>/ERRLIMIT:n</code>, <code>/FULLPATHS</code>, <code>/NOLOGO</code>, <code>/NOWARN</code>, <code>/NOCHECKS</code>, <code>/STACK:</code>, <code>/V</code>, <code>/TIME</code>, <code>/PRG</code> (progression dans <code>\SHAREMEM\ZOBC.PRG</code>, pour Oberon Developer), <code>/?</code> ou <code>/H</code>. Messages <code>fichier.obn(ligne,colonne): erreur: ...</code> (ou <code>avertissement</code>, <code>OBLIB(l,c)</code> pour la bibliothèque intégrée), puis le bilan « Compilation réussie / échouée » ; codes de sortie 0, 1 et 2.

<ul>
<li><b>Langage</b> : BOOLEAN, CHAR, SHORTINT, INTEGER, LONGINT, BYTE, REAL, LONGREAL, SET ; tableaux (aussi ouverts et à plusieurs dimensions, <code>LEN(a, n)</code>), articles avec extension de type, pointeurs, types procédure ; exportation <code>*</code> et <code>-</code> (lecture seule) ; procédures emboîtées, déclarations anticipées ; procédures liées à un type d'Oberon-2 (redéfinition, appel du parent <code>p.M^</code>), <code>IS</code>, gardes de type, WITH à plusieurs branches ; WHILE ... ELSIF et CASE sur le type d'Oberon-07 ; toutes les procédures standard (ABS, ASH, ENTIER, FLOOR, NEW, COPY, INC, INCL, ASSERT, PACK/UNPK...) et SYSTEM (ADR, VAL, GET, PUT, MOVE, BIT, LSH, ROT...).</li>
<li><b>Bibliothèque intégrée</b> (pour les trois cibles ; seuls les modules importés sont compilés) : les modules Oakwood Out, In, Files (API par numéro et API Oakwood File/Rider), Math, MathL, Strings, Input, et les modules de DEV-COOLS Err, Args, Bit, Timer, Random, Conv, Heap, DynLink, Coroutines.</li>
<li><b>Contrôles à l'exécution</b> : indices, NIL, gardes de type, WITH et CASE sans branche, ASSERT, division par zéro, pile ; le message donne le fichier et la ligne (<code>/NOCHECKS</code> les retire).</li>
<li><b>Pas pris en charge</b> : HUGEINT (64 bits), ramasse-miettes (DISPOSE met le pointeur à NIL), SYSTEM.GETREG/PUTREG, constructeurs d'articles. En <code>/T:DOS</code>, un objet ne peut dépasser 64 Ko.</li>
<li><b>Exemples</b> dans <code>C:\OBERON</code> (50 fichiers) : les 37 exemples de DEV-COOLS (HELLO, ARITH, CALENDAR, COLLATZ, MODFILES, MODCORO, MODIN...) et 13 nouveaux : FORMES (module de formes, méthodes), DESSIN (qui l'importe : liaison dynamique, IS, WITH), PILE et CALCPOL (calculatrice polonaise inverse), LISTES, ENSEMBLE, FICHIERS (Files Oakwood), MATHS, REELS, BIBDYN (DynLink), COROUT, ERREURS (erreurs de compilation voulues) et EXECERR (erreur d'exécution voulue).</li>
</ul>

Essais dans QEMU : les 50 exemples se compilent et s'exécutent en cible OS/2 (MODIN aussi avec <code>&lt; IN.TXT</code>) ; 14 programmes en cible Windows et 29 en cible DOS donnent les mêmes sorties ; ERREURS donne ses 5 erreurs (code de sortie 1) et EXECERR « indice hors des bornes du tableau (execerr.obn, ligne 20) ».

<b>Corrigé (cible Windows).</b> Toute compilation <code>/T:WIN</code> s'arrêtait sur deux erreurs de la bibliothèque intégrée (<code>OBLIB(264,27): erreur: valeur -2147483648 hors de l'intervalle de CARD32</code>) : un littéral hexadécimal de 80000000H à 0FFFFFFFFH est lu comme un motif de 32 bits (entier négatif), et l'affecter à une variable CARD32 était refusé. Le contrôle accepte maintenant ce motif pour CARD32 ; les 49 exemples exécutables se compilent de nouveau dans les quatre cibles, et COROUT, FICHIERS et DESSIN en <code>/T:WIN</code> s'exécutent dans QEMU. L'exemple FICHIERS affiche aussi le contenu du fichier relu ligne par ligne (il n'était pas aligné dans une Fenêtre OS/2).

<img width="640" height="480" alt="OBERONC : compilation de DESSIN.OBN, qui importe FORMES.OBN, et exécution" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/OBERONC_DESSIN.png" />
<img width="640" height="480" alt="OBERONC : calculatrice polonaise inverse CALCPOL (module PILE)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/OBERONC_CALCPOL.png" />
<img width="640" height="480" alt="OBERONC : erreurs de compilation, puis erreur d'exécution avec le fichier et la ligne" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/OBERONC_ERREURS.png" />
<img width="640" height="480" alt="OBERONC : programmes Windows (/T:WIN) FICHIERS et COROUT" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/OBERONC_WIN.png" />
<img width="640" height="480" alt="OBERONC : programme MS-DOS (/T:DOS) CALCPOL" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/OBERONC_DOS.png" />

## Oberon Developer (APPS/OBERDEV.PAS)

Le dossier <b>Developer Kit</b> contient <b>Oberon Developer</b> (OBERDEV.EXE, source [APPS/OBERDEV.PAS](https://github.com/gladir/OS2-0/blob/main/APPS/OBERDEV.PAS), icône d'une fenêtre d'éditeur et d'une plaque bleu nuit portant un croissant de lune et deux étoiles), l'environnement de développement du langage Oberon d'OS2-Zero, aux menus d'OS/2 (Fichier, Édition, Recherche, Projet, Compiler, Exécuter, Outils, Fenêtre, Aide). Tout l'EDI est dans ce fichier ; pour compiler, il n'appelle que <b>OBERONC.EXE</b> (cherché dans les Options, à côté d'OBERDEV.EXE, dans <code>C:\</code> puis dans le PATH), lancé en arrière-plan : le bureau reste disponible, une boîte non modale montre le fichier, la cible, l'étape, la ligne, les erreurs et les avertissements.

<ul>
<li><b>Fenêtres multiples (MDI)</b> à la façon d'OS/2 : Cascade, Mosaïque, Suivante (F6), Liste (Alt+0), Fermer tout, fenêtre Messages.</li>
<li><b>Coloration de l'Oberon</b>, sensible à la casse : mots réservés d'Oberon, d'Oberon-2 et d'Oberon-07, identificateurs prédéfinis et modules intégrés (aussi dans un nom qualifié comme <code>Out.String</code>), chaînes, nombres (0FFH, 41X, 1.5D3), commentaires <code>(* ... *)</code> imbriqués et sur plusieurs lignes, marques d'exportation <code>*</code> et <code>-</code> en rouge.</li>
<li><b>Retrait automatique</b> après BEGIN, THEN, DO, OF, ELSE, LOOP, REPEAT, RECORD, VAR/CONST/TYPE ; recul immédiat de END, ELSE, ELSIF, UNTIL ; Commenter / Décommenter (Ctrl+K, Ctrl+U).</li>
<li><b>Navigation</b> : F12 sur un module importé (alias <code>F := Formes</code> compris) ouvre son source et va à la déclaration ; sur un module intégré, F12 ouvre l'aide à sa ligne ; Ctrl+L donne la liste des procédures, y compris celles liées à un type ; Rechercher, Remplacer, Aller à la ligne, parenthèse correspondante (Ctrl+B).</li>
<li><b>Compiler</b> (F9) pour la cible choisie (Projet → Cible : OS/2 LX, Windows PE ou DOS MZ, cochée et rappelée dans la barre d'outils) ; Maj+F9 vérifie la syntaxe ; Compiler tout ; Échap arrête la compilation. Sur un module de bibliothèque, F9 compile le programme ouvert qui l'importe. Les erreurs vont dans la fenêtre <b>Messages</b> et les lignes fautives sont marquées en rouge ; F8 / Maj+F8 : erreur suivante / précédente.</li>
<li><b>Exécuter</b> (Ctrl+F9) compile si nécessaire puis lance le programme dans une fenêtre (machine virtuelle DOS en fenêtre pour la cible DOS), avec une pause à la fin ; paramètres d'exécution.</li>
<li><b>Fichier → Exemples...</b> : liste des exemples de <code>C:\OBERON</code> avec la description de chacun (son premier commentaire) ; 8 modèles (programme, module de bibliothèque, extension de type, programme interactif, fichiers, mathématiques, liste chaînée, nombres premiers) ; projets <code>.OBP</code> ; aide du langage, des modules intégrés, des identificateurs prédéfinis et des options d'OBERONC ; réglages dans <code>OBERDEV.INI</code> ; <code>OBERDEV /TEST</code> fait 63 essais (sortie sur COM1). Lancé sans fichier, Oberon Developer se place dans <code>C:\OBERON</code>. Si OBERONC.EXE manque, la fenêtre Messages le dit.</li>
</ul>

Essais dans QEMU avec le vrai OBERONC : ERREURS.OBN donne ses 5 erreurs, lignes 21 à 25 marquées ; DESSIN.OBN s'exécute en cible OS/2 et en cible DOS ; F12 sur l'alias ouvre FORMES.OBN ; COLLATZ.OBN compilé et exécuté en cible Windows (après la correction d'OBERONC ci-dessus) ; Explorateur et North Commander ouvrent les fichiers <code>.OBN</code>, <code>.OB</code>, <code>.OBR</code> et <code>.OBP</code> dans Oberon Developer.

<img width="640" height="480" alt="L'objet Oberon Developer dans le dossier Developer Kit" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/OBERDEV_DOSSIER.png" />
<img width="640" height="480" alt="Oberon Developer : DESSIN.OBN et FORMES.OBN en mosaïque, coloration" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/OBERDEV.png" />
<img width="640" height="480" alt="Oberon Developer : menu Projet, Cible" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/OBERDEV_CIBLE.png" />
<img width="640" height="480" alt="Oberon Developer : boîte Exemples de C:\OBERON" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/OBERDEV_EXEMPLES.png" />
<img width="640" height="480" alt="Oberon Developer : liste des procédures de FORMES.OBN" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/OBERDEV_PROCEDURES.png" />
<img width="640" height="480" alt="Oberon Developer : 5 erreurs dans la fenêtre Messages, lignes marquées" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/OBERDEV_ERREURS.png" />
<img width="640" height="480" alt="Oberon Developer : exécution de DESSIN.EXE" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/OBERDEV_EXECUTION.png" />
<img width="640" height="480" alt="Oberon Developer : boîte de progression, cible DOS" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/OBERDEV_PROGRESSION.png" />
<img width="640" height="480" alt="Oberon Developer : COLLATZ.EXE compilé en cible Windows et exécuté" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/OBERDEV_WIN.png" />
<img width="640" height="480" alt="Oberon Developer : À propos" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/OBERDEV_APROPOS.png" />

## F77C, compilateur Fortran 77 (F77C.PAS)

<b>F77C</b> (F77C.EXE, source [F77C.PAS](https://github.com/gladir/OS2-0/blob/main/F77C.PAS), un seul fichier compilé par OS2PC, sans <code>{$I}</code>) est un compilateur <b>Fortran 77</b> d'après les compilateurs F77C86 et F77CW32 du dépôt DEV-COOLS. Il reprend l'arrière de MODULA2C (code intermédiaire, générateurs 80386 et 8086, écriture des exécutables) avec un avant Fortran entièrement nouveau ; sa bibliothèque d'exécution (F77RT) est écrite en Modula-2 dans le source et compilée avec chaque programme. Il écrit lui-même l'exécutable, sans assembleur ni éditeur de liens :

<ul>
<li><code>/T:OS2</code> (par défaut) : exécutable <b>LX</b> 32 bits qui n'importe que DOSCALLS.DLL ;</li>
<li><code>/T:WIN</code> : exécutable <b>PE</b> console Win32 (KERNEL32) ;</li>
<li><code>/T:DOS</code> : exécutable <b>MZ</b> 8086 pour MS-DOS.</li>
</ul>

<code>F77C [options] programme.f [autres sources]</code>. Plusieurs sources donnés sont liés ensemble ; un sous-programme ou une fonction appelé mais absent est cherché tout seul dans <code>NOM.F</code> (puis <code>.FOR</code>, <code>.F77</code>) du répertoire du source puis des répertoires <code>/I:</code> ; <code>INCLUDE</code> aussi. Options : <code>/O:</code> exécutable produit, <code>/I:</code>, <code>/FIXED</code> (forme fixe, par défaut) ou <code>/FREE</code> (forme libre, <code>!</code> et <code>&amp;</code>), <code>/SYNTAX</code>, <code>/ERRLIMIT:n</code>, <code>/FULLPATHS</code>, <code>/NOLOGO</code>, <code>/NOWARN</code>, <code>/NOCHECKS</code>, <code>/STACK:</code>, <code>/V</code>, <code>/TIME</code>, <code>/PRG</code> (progression dans <code>\SHAREMEM\ZF77C.PRG</code>, pour Fortran 77 Developer), <code>/?</code> ou <code>/H</code>. Messages <code>fichier.f(ligne,colonne): erreur: ...</code> (ou <code>avertissement</code>, <code>F77C: erreur:</code>, <code>F77LIB(l,c)</code>), puis le bilan « Compilation réussie / échouée » ; codes de sortie 0, 1 et 2 ; <code>STOP n</code> et <code>CALL EXIT(n)</code> donnent le code de sortie du programme.

<ul>
<li><b>Langage</b> : forme fixe (commentaires C, c, *, étiquettes en colonnes 1-5, suite en colonne 6, texte en 7-72, blancs non significatifs, tabulations, minuscules) ; PROGRAM, SUBROUTINE, FUNCTION, BLOCK DATA, ENTRY, fonctions d'instruction, retours secondaires, procédures en argument (EXTERNAL, INTRINSIC) ; INTEGER, REAL, DOUBLE PRECISION, COMPLEX, DOUBLE COMPLEX, LOGICAL, CHARACTER*n (sous-chaînes, <code>//</code>, <code>*(*)</code>), IMPLICIT et IMPLICIT NONE ; PARAMETER, DIMENSION (7 dimensions, tableaux ajustables et de taille supposée), COMMON, EQUIVALENCE, DATA (DO implicites), SAVE ; GOTO calculé et assigné, IF arithmétique, logique et bloc, DO à étiquette, DO ... END DO, DO WHILE, STOP, PAUSE.</li>
<li><b>Entrées-sorties</b> : READ, WRITE, PRINT dirigés par liste ou par FORMAT (I, F, E, D, G, A, L, O, Z, X, T, TL, TR, /, :, kP, S, SP, SS, BN, BZ, H, groupes et reprise) ; OPEN, CLOSE, INQUIRE, REWIND, BACKSPACE, ENDFILE ; fichiers séquentiels et à accès direct, formatés ou non ; fichiers internes ; IOSTAT=, ERR=, END=.</li>
<li><b>Bibliothèque intégrée</b> : les 112 fonctions intrinsèques du Fortran 77 (formes génériques et spécifiques, complexes, LGE/LGT/LLE/LLT) et des extensions : opérations sur les bits (IAND, IOR, ISHFT, BTEST...), constantes B, O, Z et <code>'1A'X</code>, GETARG, IARGC, DATE, TIME, SECNDS, CPU_TIME, RAND, IRAND, SRAND, EXIT, GETENV, FLUSH, SLEEP.</li>
<li><b>Contrôles à l'exécution</b> (retirés par <code>/NOCHECKS</code>) : indices de tableaux, sous-chaînes, division entière par zéro, arguments de SQRT, LOG, ASIN, EXP..., conversions trop grandes ; le message donne le fichier et la ligne.</li>
<li><b>Pas pris en charge</b> : Fortran 90 et suivants, NAMELIST, POINTER, ENCODE/DECODE ; INTEGER*8 devient INTEGER*4 et REAL*16 devient DOUBLE PRECISION (avec un avertissement) ; l'appel récursif direct est refusé.</li>
<li><b>Exemples</b> dans <code>C:\F77</code> (16 fichiers) : les 5 exemples de DEV-COOLS (HELLO, ARITH, DO_TEST, FIBO, SUB_TEST) et BONJOUR (saisie), TABLES (FORMAT), MATRICES (COMMON, tableaux ajustables), COMPLEXE, CHAINES, FICHSEQ (fichier séquentiel), DIRECT (accès direct), TRIGO, SIMPSON (Simpson et Newton en DOUBLE PRECISION), MULTI et MOYENNE (programme en deux fichiers).</li>
</ul>

Essais dans QEMU : les exemples donnent la même sortie en cible OS/2, Windows et DOS (la cible DOS s'exécute dans la machine virtuelle DOS) ; erreurs d'exécution et codes de sortie (<code>STOP 7</code> donne 7) ; recherche de MOYENNE.F, INCLUDE, <code>/FREE</code>, <code>/SYNTAX</code>, <code>/PRG</code>.

<img width="640" height="480" alt="F77C : compilation et exécution de CHAINES.F (cible OS/2)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/F77C_CHAINES.png" />
<img width="640" height="480" alt="F77C : MATRICES.F compilé en cible Windows (/T:WIN) et exécuté" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/F77C_WIN.png" />

## Fortran 77 Developer (APPS/F77DEV.PAS)

Le dossier <b>Developer Kit</b> contient <b>Fortran 77 Developer</b> (F77DEV.EXE, source [APPS/F77DEV.PAS](https://github.com/gladir/OS2-0/blob/main/APPS/F77DEV.PAS), icône d'une fenêtre d'éditeur et d'une carte perforée jaune), l'environnement de développement du Fortran 77 d'OS2-Zero, aux menus d'OS/2 (Fichier, Édition, Recherche, Projet, Compiler, Exécuter, Outils, Fenêtre, Aide). Tout l'EDI est dans ce fichier ; pour compiler, il n'appelle que <b>F77C.EXE</b> (cherché dans les Options, à côté de F77DEV.EXE, dans <code>C:\</code> puis dans le PATH), lancé en arrière-plan : le bureau reste disponible pendant la compilation, une boîte non modale en montre la progression (Échap arrête F77C).

<ul>
<li><b>Fenêtres multiples (MDI)</b> à la façon d'OS/2 : Cascade, Mosaïque, Suivante (F6), Liste (Alt+0), Fermer tout, fenêtre Messages.</li>
<li><b>Éditeur du format fixe</b> : commentaires (C, c, * en colonne 1) en vert, étiquettes (colonnes 1-5) en rouge, colonne 6 de suite mise en évidence, zone 73-80 sur fond gris, repères des colonnes 6, 7 et 72 ; la barre d'état donne la zone de la colonne (Étiq., Suite, Instr., Ignoré, Comm.). Tab va à la colonne 7 puis de 3 en 3 ; une étiquette tapée dans la zone de l'instruction est rangée en colonnes 1-5 à l'Entrée. Format libre (<code>/FREE</code>) au choix.</li>
<li><b>Coloration du Fortran 77</b> : instructions et spécificateurs (UNIT=, FMT=, IOSTAT=...), fonctions intrinsèques, opérateurs <code>.EQ.</code>, <code>.AND.</code>, chaînes, nombres (1.5E3, 1.0D0), descripteurs de FORMAT. Retrait automatique (IF ... THEN, DO, DO WHILE, ELSE, END IF, « 10 CONTINUE » qui ferme un DO 10) ; majuscules automatiques ; Outils → Code en MAJUSCULES ; Outils → Renuméroter les étiquettes (10, 20, 30... avec mise à jour des GO TO, DO, FMT=, ERR=, END=...).</li>
<li><b>Navigation</b> : Unités de programme (Ctrl+L) ; F12 sur un CALL ou un appel de fonction ouvre sa définition (fichiers ouverts, puis <code>NOM.F</code> du répertoire) ; F12 sur une étiquette ou un INCLUDE ; Aller à l'étiquette (Ctrl+E) ; Rechercher, Remplacer, Aller à la ligne, parenthèse correspondante.</li>
<li><b>Compiler</b> (F9) pour la cible choisie (Compiler → Cible : OS/2 (LX), Windows (PE) ou DOS (MZ), cochée et rappelée dans la barre d'outils) : le programme principal est lié aux fichiers de sous-programmes ouverts ; Maj+F9 vérifie la syntaxe ; Compiler tout. Les erreurs vont dans la fenêtre <b>Messages</b> (Entrée ou double-clic : aller à la ligne et à la colonne) et la ligne fautive est marquée en rouge ; F8 / Maj+F8 : erreur suivante / précédente.</li>
<li><b>Exécuter</b> (Ctrl+F9) compile si un fichier ou la cible a changé, puis lance le programme dans une fenêtre (machine virtuelle DOS en fenêtre pour la cible DOS), avec une pause à la fin ; paramètres d'exécution.</li>
<li><b>Fichier → Exemples...</b> : liste des exemples de <code>C:\F77</code> avec leur description ; 7 modèles (programme principal, sous-programme, fonction, fichiers, calcul numérique, tableaux et tri, COMMON et BLOCK DATA) ; projets <code>.F7P</code> ; aide des instructions, du FORMAT, des fonctions intrinsèques et des options de F77C ; réglages dans <code>F77DEV.INI</code> ; <code>F77DEV /TEST</code> fait 83 essais (sortie sur COM1). Lancé sans fichier, Fortran 77 Developer se place dans <code>C:\F77</code>. Si F77C.EXE manque, la fenêtre Messages le dit.</li>
</ul>

Essais dans QEMU avec F77C : SIMPSON.F compilé (F9) et exécuté (Ctrl+F9) en cible OS/2 puis en cible DOS, avec la même sortie ; BONJOUR.F avec saisie ; erreur volontaire marquée à sa ligne et à sa colonne ; MULTI.F lié à MOYENNE.F ; Compiler tout ; Explorateur et North Commander ouvrent les fichiers <code>.F</code>, <code>.FOR</code>, <code>.F77</code> et <code>.F7P</code> dans Fortran 77 Developer.

<img width="640" height="480" alt="L'objet Fortran 77 Developer dans le dossier Developer Kit" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/F77DEV_DOSSIER.png" />
<img width="640" height="480" alt="Fortran 77 Developer : MATRICES.F et SIMPSON.F en mosaïque, coloration et colonnes" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/F77DEV.png" />
<img width="640" height="480" alt="Fortran 77 Developer : menu Compiler, Cible" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/F77DEV_CIBLE.png" />
<img width="640" height="480" alt="Fortran 77 Developer : erreur marquée et fenêtre Messages" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/F77DEV_ERREURS.png" />
<img width="640" height="480" alt="Fortran 77 Developer : unités de programme de SIMPSON.F" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/F77DEV_UNITES.png" />
<img width="640" height="480" alt="Fortran 77 Developer : boîte Exemples de C:\F77" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/F77DEV_EXEMPLES.png" />
<img width="640" height="480" alt="Fortran 77 Developer : exécution de TRIGO.EXE" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/F77DEV_EXECUTION.png" />
<img width="640" height="480" alt="Fortran 77 Developer : SIMPSON.EXE compilé et exécuté (cible OS/2)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/F77DEV_SIMPSON.png" />
<img width="640" height="480" alt="Fortran 77 Developer : SIMPSON.EXE en cible DOS, dans la machine virtuelle DOS" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/F77DEV_DOS.png" />
<img width="640" height="480" alt="Fortran 77 Developer : À propos" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/F77DEV_APROPOS.png" />

## COBOLC, compilateur COBOL (COBOLC.PAS)

<b>COBOLC</b> (COBOLC.EXE, source [COBOLC.PAS](https://github.com/gladir/OS2-0/blob/main/COBOLC.PAS), un seul fichier compilé par OS2PC, sans <code>{$I}</code>) est un compilateur <b>COBOL</b> (COBOL-85 et une bonne partie de COBOL 2002), d'après les compilateurs COBOL du dépôt DEV-COOLS. Son avant traduit le COBOL en un module intermédiaire en mémoire (avec des marques qui ramènent chaque erreur, de compilation ou d'exécution, à la ligne du source COBOL), compilé par l'arrière de MODULA2C avec la bibliothèque d'exécution <b>COBLIB</b> intégrée. Il écrit lui-même l'exécutable, sans assembleur ni éditeur de liens :

<ul>
<li><code>/T:OS2</code> (par défaut) : exécutable <b>LX</b> 32 bits qui n'importe que DOSCALLS.DLL ;</li>
<li><code>/T:WIN</code> : exécutable <b>PE</b> console Win32 (KERNEL32) ;</li>
<li><code>/T:DOS</code> : exécutable <b>MZ</b> 8086 pour MS-DOS.</li>
</ul>

<code>COBOLC [options] programme.cbl [sous-programmes]</code>. Les sources après le premier sont des sous-programmes ; un <code>CALL "NOM"</code> dont le programme manque fait chercher <code>NOM.CBL</code> puis <code>NOM.COB</code> dans le répertoire du programme et dans les répertoires <code>/I:</code> (aussi pour les livres de copie). Options : <code>/O:</code> exécutable produit, <code>/I:</code>, <code>/FIXED</code> ou <code>/FREE</code> (sinon le format est deviné ; <code>&gt;&gt;SOURCE FORMAT</code> est compris), <code>/SYNTAX</code>, <code>/ERRLIMIT:n</code>, <code>/FULLPATHS</code>, <code>/NOLOGO</code>, <code>/NOWARN</code>, <code>/NOCHECKS</code>, <code>/STACK:</code>, <code>/M2</code> (garde le texte intermédiaire), <code>/V</code>, <code>/TIME</code>, <code>/PRG</code> (progression dans <code>\SHAREMEM\ZCOBC.PRG</code>, pour Cobol Developer), <code>/?</code> ou <code>/H</code>. Messages <code>fichier.cbl(ligne,colonne): erreur: ...</code> (ou <code>avertissement</code>, <code>COBOLC: erreur:</code>, <code>COBLIB(l,c)</code>), puis le bilan « Compilation réussie / échouée » ; codes de sortie 0, 1 et 2. Une erreur d'exécution donne « Erreur d'exécution : message (fichier.cbl, ligne n) ».

<ul>
<li><b>Langage</b> : format fixe (colonnes 7-72, indicateurs <code>*</code>, <code>/</code>, <code>-</code>, <code>D</code>) et libre (<code>*&gt;</code>) ; COPY ... REPLACING et REPLACE ; les quatre divisions, SPECIAL-NAMES (DECIMAL-POINT IS COMMA, CURRENCY SIGN) ; FILE-CONTROL complet (LINE SEQUENTIAL, SEQUENTIAL, RELATIVE, INDEXED avec clés secondaires, FILE STATUS) ; WORKING-STORAGE, LOCAL-STORAGE, LINKAGE ; niveaux 01-49, 66, 77, 78, 88 ; PICTURE complète (insertion flottante, CR, DB, <code>*</code>) ; USAGE DISPLAY, COMP, COMP-3, COMP-5, COMP-1, COMP-2, INDEX, POINTER ; OCCURS DEPENDING ON, INDEXED BY, REDEFINES ; DECLARATIVES.</li>
<li><b>Instructions</b> : ACCEPT, ADD, CALL (BY REFERENCE, CONTENT, VALUE, ON EXCEPTION, programmes imbriqués), CANCEL, COMPUTE, DISPLAY, DIVIDE, EVALUATE (ALSO, ANY, THRU), EXIT, GO TO, GOBACK, IF, INITIALIZE, INSPECT, MERGE, MOVE CORRESPONDING, MULTIPLY, OPEN, CLOSE, READ, WRITE, REWRITE, DELETE, START, PERFORM (THRU, TIMES, UNTIL, VARYING ... AFTER, en ligne), SEARCH et SEARCH ALL, SET, SORT (USING/GIVING, INPUT/OUTPUT PROCEDURE), STRING, UNSTRING, SUBTRACT, STOP RUN ; ROUNDED, ON SIZE ERROR, END-xxx.</li>
<li><b>Bibliothèque intégrée</b> (COBLIB) : arithmétique décimale exacte (64 chiffres dont 32 décimales ; 40 et 24 sous MS-DOS), édition numérique, 92 fonctions intrinsèques (dates, finances, statistiques, chaînes, trigonométrie), fichiers séquentiels, relatifs et indexés (même format sur les trois cibles), SORT et MERGE en mémoire.</li>
<li><b>Pas pris en charge</b> : SCREEN SECTION, REPORT WRITER, COMMUNICATION, COBOL objet, ALTER, EXEC SQL/CICS, verrouillage des fichiers.</li>
<li><b>Exemples</b> dans <code>C:\COBOL</code> (17 fichiers) : les 4 exemples de DEV-COOLS (HELLO, DATATEST, ENVTEST, IDENTTST) et BONJOUR, FACTURE (images d'édition, taxes), TABLE (OCCURS, SEARCH ALL), FICHTEXT (LINE SEQUENTIAL), INDEXE (fichier indexé), TRI (SORT), CHAINES (STRING, UNSTRING, INSPECT), EVALUER, APPEL et CALCUL (sous-programme trouvé seul), COPIE et CLIENT.CPY (COPY REPLACING), FONCTION (fonctions intrinsèques).</li>
</ul>

Essais dans QEMU : les 15 programmes d'exemple se compilent et s'exécutent avec les mêmes sorties en cible OS/2 et Windows, et en cible DOS dans la machine virtuelle DOS ; erreurs de compilation et d'exécution avec le fichier et la ligne, ERRORLEVEL 1.

<img width="640" height="480" alt="COBOLC : FACTURE.CBL compilé et exécuté" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/COBOLC_FACTURE.png" />
<img width="640" height="480" alt="COBOLC : APPEL.CBL (avec CALCUL.CBL trouvé seul) en cible Windows" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/COBOLC_WIN.png" />

## Cobol Developer (APPS/COBOLDEV.PAS)

Le dossier <b>Developer Kit</b> contient <b>Cobol Developer</b> (COBOLDEV.EXE, source [APPS/COBOLDEV.PAS](https://github.com/gladir/OS2-0/blob/main/APPS/COBOLDEV.PAS), icône d'une fenêtre d'éditeur et d'un listing à bandes vertes), l'environnement de développement du COBOL d'OS2-Zero, aux menus d'OS/2 (Fichier, Édition, Recherche, Projet, Compiler, Exécuter, Outils, Fenêtre, Aide). Tout l'EDI est dans ce fichier ; pour compiler, il n'appelle que <b>COBOLC.EXE</b> (cherché dans les Options, dans <code>C:\</code>, à côté de COBOLDEV.EXE puis dans le PATH), lancé en arrière-plan : le bureau reste disponible pendant la compilation, une boîte non modale en montre la progression (Échap arrête COBOLC).

<ul>
<li><b>Fenêtres multiples (MDI)</b> à la façon d'OS/2 : Cascade, Mosaïque, Suivante (F6), Liste (Alt+0), Fermer tout, fenêtre Messages.</li>
<li><b>Format fixe</b> : règle des colonnes (repères avant les colonnes 7, 8, 12 et après 72), zone de numérotation et colonnes au-delà de 72 en gris, indicateur D et <code>-</code> en rouge ; la barre d'état donne la zone (Num, Ind, A, B, Id) ; Tab va à la colonne 8, puis 12, puis de 4 en 4 ; numéroter les lignes (000010, 000020...) ou effacer la numérotation. <b>Format libre</b> détecté (<code>&gt;&gt;SOURCE FORMAT FREE</code>, <code>$SET</code>) ou choisi (Outils → Format libre) : COBOLC reçoit alors <code>/FREE</code>.</li>
<li><b>Coloration du COBOL</b> : mots réservés de COBOL-85 et de COBOL 2002, en-têtes de divisions, sections et paragraphes en gras, fonctions intrinsèques et registres spéciaux, littéraux (aussi <code>X"..."</code>), nombres et constantes figuratives, chaînes PICTURE, commentaires, directives. Retrait automatique (zone A, zone B, IF/ELSE/END-IF, EVALUATE/WHEN, PERFORM en ligne, niveaux de données) ; majuscules automatiques ; Mots en MAJUSCULES ; commenter / décommenter.</li>
<li><b>Navigation</b> : Plan du programme (F11 : divisions, sections, paragraphes, FD/SD, niveaux 01/77, COPY) ; Aller à un paragraphe (Ctrl+P) ; F12 sur un paragraphe, une donnée (aussi définie dans un livre de copie), un COPY ou un <code>CALL "X"</code> ; Livre de copie (Maj+F12) ; Rechercher, Remplacer, Aller à la ligne.</li>
<li><b>Compiler</b> (F9) pour la cible choisie (Compiler → Cible : OS/2 (LX), Windows (PE) ou DOS (MZ), cochée et rappelée dans la barre d'outils) : le programme principal est compilé avec les sous-programmes ouverts ; un sous-programme seul est vérifié ; Maj+F9 vérifie la syntaxe ; Compiler tout. Les erreurs vont dans la fenêtre <b>Messages</b> (Entrée ou double-clic : aller à la ligne et à la colonne) et la ligne fautive est marquée en rouge ; F8 / Maj+F8 : erreur suivante / précédente.</li>
<li><b>Exécuter</b> (Ctrl+F9) compile si nécessaire puis lance le programme dans une fenêtre (machine virtuelle DOS en fenêtre pour la cible DOS), avec une pause à la fin ; paramètres d'exécution.</li>
<li><b>Fichier → Exemples...</b> : liste triée des exemples de <code>C:\COBOL</code> avec leur description ; 6 modèles (programme principal, sous-programme, programme à fichiers, rapport, livre de copie, programme en format libre) ; projets <code>.CBP</code> ; aide du langage, des clauses et de PICTURE, des verbes, des fonctions intrinsèques et des options de COBOLC ; réglages dans <code>COBOLDEV.INI</code> ; <code>COBOLDEV /TEST</code> fait 97 essais (sortie sur COM1). Lancé sans fichier, Cobol Developer se place dans <code>C:\COBOL</code>. Si COBOLC.EXE manque, la fenêtre Messages le dit.</li>
</ul>

Essais dans QEMU avec COBOLC : BONJOUR.CBL compilé et exécuté en cible OS/2, puis en cible DOS (machine virtuelle DOS) ; erreur volontaire marquée à sa ligne et à sa colonne ; APPEL.CBL et CALCUL.CBL en cibles OS/2 et Windows ; FACTURE.CBL ; COPIE.CBL (COPY REPLACING) ; Compiler tout ; Explorateur et North Commander ouvrent les fichiers <code>.CBL</code>, <code>.COB</code>, <code>.CPY</code> et <code>.CBP</code> dans Cobol Developer.

<img width="640" height="480" alt="L'objet Cobol Developer dans le dossier Developer Kit" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/COBOLDEV_DOSSIER.png" />
<img width="640" height="480" alt="Cobol Developer : TABLE.CBL et FACTURE.CBL, coloration et règle des colonnes" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/COBOLDEV.png" />
<img width="640" height="480" alt="Cobol Developer : menu Compiler, Cible" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/COBOLDEV_CIBLE.png" />
<img width="640" height="480" alt="Cobol Developer : erreur marquée et fenêtre Messages" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/COBOLDEV_ERREUR.png" />
<img width="640" height="480" alt="Cobol Developer : exécution de FACTURE.EXE" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/COBOLDEV_EXECUTION.png" />
<img width="640" height="480" alt="Cobol Developer : EVALUER.CBL compilé (F9) et exécuté (Ctrl+F9) avec le compilateur COBOLC" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/COBOLDEV_EVALUER.png" />
<img width="640" height="480" alt="Cobol Developer : plan de FACTURE.CBL" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/COBOLDEV_PLAN.png" />
<img width="640" height="480" alt="Cobol Developer : aller à un paragraphe de TRI.CBL" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/COBOLDEV_PARAGRAPHES.png" />
<img width="640" height="480" alt="Cobol Developer : boîte Exemples de C:\COBOL" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/COBOLDEV_EXEMPLES.png" />
<img width="640" height="480" alt="Cobol Developer : À propos" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/COBOLDEV_APROPOS.png" />

## CPPC, compilateur C++ (CPPC.PAS)

<b>CPPC</b> (CPPC.EXE, source [CPPC.PAS](https://github.com/gladir/OS2-0/blob/main/CPPC.PAS), un seul fichier d'environ 26 000 lignes compilé par OS2PC, sans <code>{$I}</code>) est un compilateur <b>C++</b> d'après les compilateurs C et C++ du dépôt DEV-COOLS (CPP86, CCW32, CC8086). Il compile aussi le C. Les bibliothèques de base du C et du C++ sont intégrées (écrites en C++ dans CPPC.PAS et compilées seulement si le programme s'en sert). Il écrit lui-même l'exécutable, sans assembleur ni éditeur de liens :

<ul>
<li><code>/T:OS2</code> (par défaut) : exécutable <b>LX</b> 32 bits qui n'importe que DOSCALLS.DLL ;</li>
<li><code>/T:WIN</code> : exécutable <b>PE</b> console Win32 (KERNEL32) ;</li>
<li><code>/T:DOS</code> : exécutable <b>MZ</b> 8086 pour MS-DOS ;</li>
<li><code>/T:WINDLL</code> (ou <code>/DLL</code>) : <b>DLL PE</b> 32 bits pour Windows et OS2-Zero (demande 229, voir plus bas).</li>
</ul>

<code>CPPC [options] source.cpp [autres sources]</code> : plusieurs unités de compilation sont compilées et liées ensemble (<code>CPPC PRINCIP.CPP GEOM.CPP</code>). Options : <code>/O:</code> exécutable produit, <code>/I:</code> répertoires des en-têtes, <code>/D:NOM[=valeur]</code>, <code>/E</code> (sortie du préprocesseur), <code>/SYNTAX</code>, <code>/ERRLIMIT:n</code>, <code>/FULLPATHS</code>, <code>/NOLOGO</code>, <code>/NOWARN</code>, <code>/NOCHECKS</code>, <code>/STACK:</code>, <code>/PRG</code> (progression dans <code>\SHAREMEM\ZCPPC.PRG</code>, pour C++ Developer), <code>/V</code>, <code>/TIME</code>, <code>/?</code> ou <code>/H</code>. Messages <code>fichier.cpp(ligne,colonne): erreur: ...</code> (ou <code>avertissement</code>, <code>CPPC: erreur:</code>, <code>CPPLIB(l,c)</code> pour la bibliothèque), puis le bilan « Compilation réussie / échouée » ; codes de sortie 0, 1 et 2. Un exécutable laissé par une compilation précédente est effacé quand la compilation échoue.

<ul>
<li><b>Langage</b> : C++98/03 complet (classes, héritage multiple, fonctions virtuelles, RTTI et <code>dynamic_cast</code>, surcharge de tous les opérateurs, templates avec spécialisation partielle et paramètres template template, SFINAE sur la signature, recherche dépendante des arguments, espaces de noms, exceptions avec remontée et destruction des objets, préprocesseur complet) et les apports de C++11 : <code>auto</code>, <code>decltype</code>, type de retour en suffixe, <code>for</code> sur un intervalle, lambdas, <code>initializer_list</code>, références rvalue, <code>std::move</code> et <code>std::forward</code>, <code>constexpr</code>, <code>enum class</code>, <code>static_assert</code>, <code>override</code> et <code>final</code>, <code>= default</code> et <code>= delete</code>, constructeurs délégués, initialiseurs de membres, chaînes brutes.</li>
<li><b>Bibliothèque intégrée</b> : la bibliothèque C (stdio, stdlib, string, math, ctype, time, setjmp...) et les en-têtes C++ iostream, iomanip, sstream, fstream, string, vector, list, forward_list, deque, stack, queue, map, set, unordered_map et unordered_set, array, algorithm, numeric, functional, memory, limits, type_traits, iterator, stdexcept, typeinfo. Les programmes sans <code>#include</code> (style des exemples de DEV-COOLS) se compilent aussi.</li>
<li><b>Pas pris en charge</b> : templates variadiques (la bibliothèque offre des surcharges de 0 à 4 arguments), lambdas génériques, templates de variables, pointeurs de membres, C++14 et C++17 ; le contrôle d'accès (<code>private</code>) n'est pas vérifié ; l'héritage virtuel est traité comme l'héritage ordinaire ; <code>long double</code> vaut <code>double</code> ; pas de <code>wstring</code> ni de <code>wcout</code> ; les conteneurs <code>unordered_*</code> sont des arbres (parcours dans l'ordre des clés).</li>
<li><b>Exemples</b> dans <code>C:\CPP</code> (35 fichiers) : les 24 exemples de DEV-COOLS (ARRAYS, CLASSES, CONTROL, EXCEPT, HELLO, MATH, STRUCTS, TEMPLATS, et les essais T*.CPP) et BONJOUR, CHAINES (<code>string</code>, <code>stringstream</code>), EXCEPTIO, FICHIERS (<code>fstream</code>), FORMES (héritage et fonctions virtuelles), PILE (template de classe), STL (conteneurs et algorithmes), VECTEUR (surcharge d'opérateurs), PRINCIP avec GEOM.CPP et GEOM.H (deux unités).</li>
</ul>

Essais : les 35 programmes (33 exemples livrés et deux essais) donnent dans OS2-Zero la même sortie qu'avec g++ sous Linux, pour les trois cibles. Dans QEMU : STL.CPP en cible OS/2, PRINCIP.CPP + GEOM.CPP en cible Windows, FORMES.CPP et VECTEUR.CPP en cible DOS (machine virtuelle DOS).

<img width="640" height="480" alt="CPPC : VECTEUR.CPP compilé pour DOS et exécuté dans une Fenêtre OS/2" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CPPC_DOS.png" />

<b>Nouveau (demande 228) : mode Turbo C++ (<code>--turbocpp</code>).</b> Option utilisée par l'EDI <a href="#zero-turbo-c-tcpas">Zero Turbo C++</a> (TC.EXE) : CPPC accepte alors les extensions de Turbo C++ 3.0 ; sans elle, rien ne change dans le code produit (essai : les 96 compilations des exemples de <code>C:\CPP</code> pour les trois cibles donnent des exécutables identiques, octet pour octet, à ceux d'avant la demande). Mots réservés <code>near far huge cdecl pascal _cs _ds _es _ss _seg _export _loadds _saveregs _fastcall</code> (acceptés et ignorés, aussi en <code>_x</code> et <code>__x</code> ; <code>/ANSIKW</code> ne garde que ces formes) et <code>interrupt</code> ; macros <code>__TURBOC__</code> et <code>__TCPLUSPLUS__</code> (0x0300), <code>__TINY__</code> à <code>__HUGE__</code> (<code>/MODEL:T|S|M|C|L|H</code>, <code>__SMALL__</code> par défaut), <code>__CDECL__</code> ou <code>__PASCAL__</code> (<code>/PASCAL</code>), <code>__OVERLAY__</code> (<code>/OVERLAY</code>), <code>__CPPC_CPU__</code> (<code>/CPU:</code>) ; nombres <code>0FFh</code> et <code>0101b</code> ; <code>/NESTED</code> : commentaires imbriqués. En-têtes de Turbo C++ : <code>conio.h</code> (BIOS INT 10h et 16h pour DOS, séquences ANSI pour OS/2 et Windows), <code>dos.h</code> (REGS, SREGS, <code>int86</code>, <code>int86x</code>, <code>intdos</code>, <code>intr</code>, <code>segread</code>, <code>getvect</code>, <code>setvect</code>, <code>MK_FP</code>, <code>FP_SEG</code>, <code>FP_OFF</code>, <code>peek</code>, <code>poke</code>, <code>inportb</code>, <code>outportb</code>, <code>sound</code>, <code>delay</code>, <code>getdate</code>, <code>gettime</code>...), <code>bios.h</code>, <code>mem.h</code>, <code>alloc.h</code>, <code>process.h</code>. <b>Cible DOS seulement</b> : pseudo-registres <code>_AX _BX _CX _DX _SI _DI _DS _ES _FLAGS</code> et <code>_AL</code> à <code>_DH</code> (image des registres en mémoire), <code>_CS _SS _SP _BP</code> (vrais registres) ; <code>geninterrupt(n)</code> et <code>__int__(n)</code> ; assembleur en ligne <code>asm</code>, <code>_asm</code>, <code>__asm</code> (une instruction ou un bloc entre accolades ; 8086, 80186, 80286 sans le mode protégé, préfixes, <code>db/dw/dd</code>, <code>byte/word/dword ptr</code>, <code>seg:</code>, <code>offset</code>, variables du C, appel d'une fonction ; sauts vers des étiquettes du C, pas d'étiquette dans l'asm, comme Turbo C++ ; pas d'instructions du coprocesseur ni 32 bits) ; fonctions <code>interrupt</code> (registres de Turbo C++ en paramètres, IRET). Pour les cibles OS/2 et Windows ces quatre extensions donnent une erreur claire (« réservé à la cible DOS »). Les modèles de mémoire ne changent que les macros : le code DOS de CPPC a toujours des pointeurs longs. <code>/DLL</code> était refusée ; depuis la demande 229 elle produit une DLL Windows (ci-dessous). Essais : les extensions compilées pour DOS et exécutées sous DOSBox et dans la machine virtuelle DOS d'OS2-Zero (exemples de <code>C:\TCPP</code>).

<b>Nouveau (demande 229) : DLL Windows (<code>/T:WINDLL</code>).</b> CPPC produit de vraies <b>DLL PE 32 bits</b> que chargent Windows et OS2-Zero : <code>CPPC /T:WINDLL madll.cpp</code> (ou <code>/DLL</code>, avec ou sans <code>--turbocpp</code>) écrit <code>MADLL.DLL</code> (caractéristique <code>IMAGE_FILE_DLL</code>, base 10000000h par défaut, <code>/BASE:adresse</code> pour une autre, multiple de 64 Ko). La DLL contient :

<ul>
<li>une <b>table d'exportation</b> (<code>.edata</code>) triée par nom, avec des ordinaux à partir de 1 (ceux du fichier .DEF d'abord, puis l'ordre des noms) ; une fonction ou une <b>variable globale</b> s'exporte par <code>__declspec(dllexport)</code>, <code>_export</code> / <code>__export</code>, ou par la section <code>EXPORTS</code> d'un fichier <b>.DEF</b> (<code>/DEF:fichier</code>, ou <code>NOM.DEF</code> sur la ligne de commande ; lignes <code>nom</code>, <code>externe=interne</code>, <code>@n</code> ; <code>LIBRARY NOM</code>). Le nom exporté est celui du source, sans décoration, que la fonction soit <code>extern "C"</code> ou non (deux surcharges ne peuvent donc pas être exportées sous le même nom : CPPC le dit) ;</li>
<li>des <b>relocalisations de base</b> (<code>.reloc</code>, HIGHLOW) pour chaque adresse absolue du code et des données : la DLL est relogée si sa base est prise. Les exécutables <code>/T:WIN</code> en reçoivent aussi (leur code, leurs données et leurs importations sont identiques à ceux d'avant) ;</li>
<li>un <b>point d'entrée</b> <code>DllEntryPoint(instance, raison, réservé)</code> (stdcall) : à <code>DLL_PROCESS_ATTACH</code>, il initialise la bibliothèque C et les variables globales (constructeurs) de toutes les unités, puis appelle <code>DllMain</code> s'il existe (sinon il rend 1) ; à <code>DLL_PROCESS_DETACH</code>, <code>DllMain</code> puis les destructeurs et <code>atexit</code> ; jamais <code>ExitProcess</code>.</li>
</ul>

Convention : celle du C (cdecl, l'appelant dépile) par défaut ; <code>__stdcall</code>, <code>WINAPI</code>, <code>pascal</code> et <code>_pascal</code> donnent stdcall. Chaque fonction exportée reçoit un point d'entrée qui recopie les arguments dans la convention interne de CPPC, garde EBX, ESI, EDI et le mot de contrôle du x87, rend <code>float</code>/<code>double</code> dans ST0 et vide les tampons de stdio au retour. Types admis : entiers, pointeurs, références, <code>float</code>, <code>double</code>, <code>long long</code>.

<b>Client</b> : un programme <code>/T:WIN</code> déclare les fonctions (avec ou sans <code>__declspec(dllimport)</code>) et nomme la DLL : <code>NOM.DLL</code> (ou <code>NOM.LIB</code>) sur la ligne de commande (CPPC lit sa table d'exportation : chaque fonction déclarée sans corps qui y figure est importée), <code>#pragma comment(lib, "NOM")</code>, ou <code>__import("NOM", 1)</code>. L'IAT des DLL autres que KERNEL32 se remplit comme celle de KERNEL32. Nouvel en-tête <code>&lt;windows.h&gt;</code> (aussi <code>windef.h</code>, <code>winbase.h</code>) : <code>BOOL BYTE WORD DWORD UINT LONG HANDLE HINSTANCE HMODULE LPSTR LPCSTR FARPROC</code>, <code>WINAPI CALLBACK APIENTRY</code>, <code>TRUE FALSE</code>, <code>DLL_PROCESS_ATTACH</code>..., <code>LoadLibrary</code>, <code>GetProcAddress</code>, <code>FreeLibrary</code>, <code>GetModuleHandle</code>, <code>GetLastError</code>. Macros <code>__DLL__</code> et <code>_WINDLL</code> pour une DLL. Une DLL prend son tas dans le tas partagé d'OS2-Zero (gardé à la fin du programme qui l'a chargée).

<b>Corrigé au passage</b> : une fonction qui rend un <code>float</code> rendait une valeur fausse (seule la moitié du <code>double</code> transmis à l'appelant était écrite), pour toutes les cibles.

<b>Limites</b> : seules les fonctions de portée globale s'exportent (pas les membres de classe ni les espaces de noms), pas de classe passée ou rendue par valeur, pas d'arguments variables ; une variable exportée se lit par <code>GetProcAddress</code>, pas par <code>__declspec(dllimport)</code> ; un pointeur rendu par <code>GetProcAddress</code> n'est pas appelable directement (convention interne de CPPC) ; sous OS2-Zero une DLL n'est chargée qu'une fois et ses variables globales sont communes à tous les programmes qui l'utilisent (voir <a href="Amorce-et-noyau#dll-pe--point-dentrée-appelé-comme-sous-windows-dll-du-répertoire-du-programme-nouveau-demande-229">le chargeur</a>) ; un nom exporté identique à une fonction de la couche Win32 du noyau (<code>Sleep</code>, <code>Beep</code>...) est résolu vers le noyau.

Essais : les 296 compilations des exemples de <code>C:\CPP</code> et <code>C:\TCPP</code> (OS/2, DOS, Linux, et Windows section par section) donnent le même code qu'avant ; un script hôte lit les PE produits (en-têtes, exportations, ordinaux, relocalisations : chaque relocalisation désigne une adresse de l'image, et deux DLL compilées à deux bases ne diffèrent qu'aux adresses relogées) ; <code>objdump -p</code> et DISNT lisent les tables. Huit exemples de <code>C:\CPP</code> (STL, TEMPLATS, EXCEPTIO, TIOSTRM, CLASSES, FORMES, CHAINES, TINHERIT) compilés en DLL (<code>main</code> exporté par un .DEF) et appelés par un client donnent la même sortie que le programme seul. Dans QEMU (fenêtre OS/2) : <code>CPPC --turbocpp /T:WINDLL MADLL.CPP MADLL.DEF</code>, <code>CPPC --turbocpp /T:WIN UTILDLL.CPP</code>, <code>UTILDLL</code> ; une DLL d'essai avec entiers, <code>__stdcall</code>, <code>double</code>, <code>float</code>, <code>long long</code>, <code>char</code>, exceptions, <code>std::string</code>, <code>printf</code> et <code>DllMain</code> ; une DLL qui garde un <code>std::map</code> et un <code>std::vector</code> entre deux lancements de son client (<code>LoadLibrary</code>, <code>GetProcAddress</code> d'une variable exportée).

<img width="640" height="480" alt="CPPC : MADLL.DLL compilée (/T:WINDLL) puis appelée par UTILDLL.EXE dans une Fenêtre OS/2" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CPPC_DLL.png" />

<b>Nouveau (demande 237) : programmes Linux (<code>/T:LINUX32</code> et <code>/T:LINUX64</code>).</b> CPPC écrit des exécutables <b>ELF</b> pour Linux, que la couche <a href="Compatibilité-et-virtualisation#programmes-linux-elf--couche-elfrun-nouveau">ELFRUN</a> exécute sous OS2-Zero et qui tournent tels quels sur un vrai Linux :

<ul>
	<li><code>CPPC /T:LINUX32 prog.cpp</code> (aussi <code>/T:LINUX</code>, <code>/T:ELF32</code>) : ELF 32 bits pour i386 (ET_EXEC, un segment PT_LOAD à 08048000h), même code 80386 que les autres cibles, ABI i386 (<code>int</code>, <code>long</code> et pointeurs de 32 bits) ;</li>
	<li><code>CPPC /T:LINUX64 prog.cpp</code> (aussi <code>/T:ELF64</code>) : ELF 64 bits pour x86-64 (PT_LOAD à 00400000h). Le code 80386 de chaque fonction est <b>traduit instruction par instruction en code x86-64</b> (partie 10 ter bis du source : PUSH, POP, CALL et RET imités sur des mots de 4 octets, adressage par R11, INT 80h → SYSCALL avec les numéros de x86-64) ; une amorce de 174 octets en code 64 bits place la pile sous 2 Go et y recopie argc, argv et l'environnement ;</li>
	<li>liés statiquement, <b>sans interprète</b> (pas de PT_INTERP) ni bibliothèque partagée : la bibliothèque C et C++ intégrée appelle directement Linux (read, write, open, close, lseek, unlink, rename, access, brk pour <code>malloc</code> et <code>new</code>, ioctl TCGETS pour <code>isatty</code>, gettimeofday, nanosleep, exit) ;</li>
	<li>le nom par défaut n'a <b>pas d'extension</b> (<code>LINUX.CPP</code> → <code>LINUX</code>) ; sous Linux (Free Pascal hôte), CPPC donne au fichier le droit d'exécution ; sous OS2-Zero, le noyau confie tout fichier ELF à ELFRUN, et CMD.EXE le lance sous son nom ;</li>
	<li>macros : <code>__linux__</code>, <code>__linux</code>, <code>__unix__</code>, <code>__unix</code>, <code>__ELF__</code>, <code>__gnu_linux__</code>, et <code>__i386__</code> (32 bits) ou <code>__x86_64__</code>, <code>__amd64__</code>, <code>__CPPC_LINUX64__</code>, <code>__SIZEOF_LONG__</code> = 8 (64 bits).</li>
</ul>

<b>Modèle de données de <code>/T:LINUX64</code></b> : <code>long</code> et <code>unsigned long</code> ont 64 bits comme sous Linux (LP64 : <code>printf("%ld")</code>, <code>strtol</code>, <code>LONG_MAX</code>, <code>numeric_limits&lt;long&gt;</code>), et <code>long</code>, <code>long long</code> et <code>double</code> sont alignés sur 8 octets dans les structures (même disposition que g++) ; mais les <b>pointeurs, <code>size_t</code>, <code>ptrdiff_t</code> et <code>intptr_t</code> restent de 32 bits</b> (comme l'ABI x32 de Linux) : <code>sizeof(void *)</code> vaut 4 et toute la mémoire du programme (code, données, pile, tas) est sous 2 Go. Un programme qui range un pointeur dans un <code>long</code> fonctionne ; un programme qui suppose <code>sizeof(void *) == 8</code> ne convient pas. Le code 64 bits est environ <b>deux fois plus gros</b> que le code 32 bits (exemple : 55 879 contre 112 107 octets) et, sous ELFRUN qui interprète le x86-64, environ 1,5 fois plus lent.

<b>Limites</b> (32 et 64 bits) : pas de <code>fork</code>, de fils d'exécution, de signaux, de sockets ni de <code>mmap</code> dans la bibliothèque ; <code>system()</code> rend -1 ; pas de bibliothèque partagée (le programme n'appelle que la bibliothèque de CPPC) ; <code>--turbocpp</code> reste possible, mais <code>asm</code>, pseudo-registres et <code>geninterrupt</code> sont réservés à la cible DOS ; <code>__syscall(n, a, b, c)</code> passe trois arguments au plus.

<b>Essais</b> : sous Linux, les programmes d'essai (iostream, STL, exceptions, fonctions virtuelles, lambdas, fichiers, arguments, <code>setjmp</code>, <code>qsort</code>, <code>math</code>, <code>sprintf</code>/<code>sscanf</code>, <code>long long</code>, 4 Mo de <code>malloc</code>) et les 35 exemples de C:\CPP, compilés pour les deux cibles, donnent la même sortie en natif, sous qemu-i386/qemu-x86_64 et sous ELFRUN (compilé par Free Pascal) ; en 64 bits, la sortie d'un essai sur la sémantique de <code>long</code> est identique à celle du même source compilé par g++. Les cibles OS/2, Windows, DOS et DLL ne changent pas : exécutables identiques octet pour octet à ceux de la version précédente (sauf la date de l'en-tête LX). Dans OS2-Zero (QEMU) : <code>CPPC /T:LINUX32</code> et <code>/T:LINUX64</code> depuis CMD.EXE, puis exécution par ELFRUN (arguments, fichier écrit et relu, code de sortie lu par <code>%ERRORLEVEL%</code>).

<img width="640" height="480" alt="CPPC : LINUX.CPP compilé pour Linux 64 bits (/T:LINUX64) puis exécuté par ELFRUN dans une Fenêtre OS/2" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CPPC_LINUX.png" />

<b>Nouveau (demande 241) : programmes macOS (<code>/T:MACOS64</code>).</b> CPPC écrit aussi un exécutable <b>Mach-O 64 bits</b> pour macOS x86-64 en mode console (<code>CPPC /T:MACOS64 prog.cpp</code>, aussi <code>/T:MACHO64</code> et <code>/T:MACOS</code>), que la couche macOS <b>MACHORUN</b> exécute sous OS2-Zero :

<ul>
	<li>le code est celui de <code>/T:LINUX64</code> : même traduction du code 80386 en x86-64, même modèle de données (<code>long</code> de 64 bits, pointeurs, <code>size_t</code> et <code>ptrdiff_t</code> de 32 bits, toute la mémoire du programme sous 2 Go) ; seuls changent l'enveloppe du fichier, les numéros d'appels système et l'amorce ;</li>
	<li>fichier <b>MH_EXECUTE</b>, <code>CPU_TYPE_X86_64</code>, drapeaux MH_NOUNDEFS, MH_DYLDLINK et MH_TWOLEVEL, <b>sans MH_PIE</b> (chargé à son adresse, rien à reloger, ce qui garde le programme sous 2 Go ; le noyau x86-64 de macOS charge encore les programmes sans PIE, que <code>ld</code> ne produit plus par défaut, mais cela n'a pas pu être vérifié sur un vrai Mac) ; douze commandes de chargement : <code>__PAGEZERO</code> <b>réduit à 4 Ko</b> (0 à 1000h : la page zéro minimale qu'exige le noyau x86-64 de macOS, comme le préchargeur de Wine ; les 4 Go habituels de <code>ld</code> mettraient le programme hors de portée de ses pointeurs de 32 bits ; conséquence : un pointeur nul déréférencé fait toujours une faute, mais un pointeur tronqué à 32 bits ne serait pas attrapé comme avec 4 Go), <code>__TEXT</code> à 400000h (lecture, exécution : en-tête, commandes, amorce et code), <code>__DATA</code> (<code>__data</code>, <code>__bss</code> en S_ZEROFILL, puis la pile de 8 Mo au moins et le tas dans la même zone à zéro), <code>__LINKEDIT</code> (table des symboles : <code>__mh_execute_header</code>), <code>LC_DYLD_INFO_ONLY</code> vide, <code>LC_SYMTAB</code>, <code>LC_DYSYMTAB</code>, <code>LC_LOAD_DYLINKER</code> <code>/usr/lib/dyld</code>, <code>LC_UUID</code>, <code>LC_BUILD_VERSION</code> (macOS 11.0), <code>LC_MAIN</code>, <code>LC_LOAD_DYLIB</code> <code>/usr/lib/libSystem.B.dylib</code> (exigé par dyld ; aucune de ses fonctions n'est appelée) ;</li>
	<li>la bibliothèque intégrée fait <b>elle-même ses appels système</b> : SYSCALL avec RAX = 2000000h + numéro BSD de macOS (exit 1, read 3, write 4, open 5, close 6, unlink 10, access 33, ioctl 54 TIOCGETA pour <code>isatty</code>, gettimeofday 116, rename 128, lseek 199) ; une erreur (CF à 1, <code>errno</code> positif dans RAX) est rendue négative par le code traduit (JNC, NEG RAX), comme sous Linux, si bien que la bibliothèque ne change pas ;</li>
	<li>le point d'entrée (<code>LC_MAIN</code>) est une <b>amorce de 250 octets</b> que dyld appelle comme <code>main(argc, argv, envp, apple)</code> avec des pointeurs de 64 bits : elle note les bornes du tas, recopie les chaînes des arguments et de l'environnement sous le haut de la pile du programme et y construit <code>argc</code>, <code>argv[]</code> et <code>envp[]</code> en mots de 32 bits ; le programme se termine par l'appel exit, sans revenir à dyld ;</li>
	<li>macOS n'a pas de <code>brk</code> : le tas de <code>malloc</code> et <code>new</code> est une zone fixe de la section à zéro, <b>64 Mo par défaut</b>, changée par la nouvelle option <code>/HEAP:octets</code> (1 Go au plus) ; au-delà, <code>malloc</code> rend NULL et <code>new</code> lève <code>std::bad_alloc</code> ;</li>
	<li>macros : <code>__APPLE__</code>, <code>__MACH__</code>, <code>__x86_64__</code>, <code>__amd64__</code>, <code>__CPPC_MACOS64__</code>, <code>__SIZEOF_LONG__</code> = 8 ; ni <code>__linux__</code> ni <code>__unix__</code> ; <b>pas de <code>__LP64__</code></b>, car les pointeurs ont 32 bits (un en-tête qui en déduirait <code>sizeof(void *) == 8</code> se tromperait) ;</li>
	<li>nom par défaut sans extension (<code>MACOS.CPP</code> → <code>MACOS</code>) ; exemple <code>C:\TCPP\MACOS.CPP</code> (taille de <code>long</code>, STL, arguments écrits dans un fichier puis relus, code de sortie = nombre de lignes) ; <code>CIBLE.CPP</code> reconnaît macOS.</li>
</ul>

<b>Limites</b> : celles de <code>/T:LINUX64</code> (pas de <code>fork</code>, de fils, de signaux, de sockets) ; <code>sleep()</code> attend en lisant l'heure (pas de <code>nanosleep</code> sous macOS) ; tas de taille fixe ; pas de signature de code (un Mac à processeur Apple exige une signature pour le code natif arm64, pas pour un programme x86-64 lancé par Rosetta 2, mais cela n'a pas été essayé).

<b>Essais</b> : <b>aucun Mac n'était disponible</b> ; le programme n'a donc <b>pas</b> été essayé sur un vrai macOS ni sous Rosetta 2. Vérifié : la structure du fichier par <code>llvm-otool -l</code>, <code>llvm-objdump --macho --private-headers</code> et <code>-d</code>, <code>llvm-nm</code>, et les bibliothèques LIEF et macholib (aucune erreur) ; l'exécution par un banc d'essai sous Linux qui charge les segments comme le noyau de macOS (protections du fichier) et traduit les appels système de macOS (convention CF et errno positif, RDX écrasé comme sous XNU) : le programme d'essai de <code>/T:LINUX64</code> (iostream, STL, exceptions, fonctions virtuelles, lambdas, fichiers, arguments, <code>setjmp</code>, <code>qsort</code>, <code>math</code>, 4 Mo de <code>malloc</code>, <code>getenv</code>) et les 32 exemples de C:\CPP qui tournent sous Linux donnent la même sortie et le même code de sortie qu'en <code>/T:LINUX64</code> natif. Les autres cibles (OS/2, Windows, DOS, DLL, Linux 32 et 64 bits) sont identiques octet pour octet à celles de la version précédente sur tous les exemples de C:\CPP et C:\TCPP (440 compilations comparées, avec et sans <code>--turbocpp</code> ; seule la date de l'en-tête LX diffère). Dans OS2-Zero (QEMU) : <code>CPPC /T:MACOS64 MACOS.CPP</code> écrit <code>MACOS</code> (114 728 octets, contre 107 651 en <code>/T:LINUX64</code>), même empreinte MD5 que le fichier écrit par CPPC sous Linux, et les cibles OS/2, Windows, DOS et Linux 64 bits compilent et s'exécutent toujours. L'exécution sous OS2-Zero attend la couche MACHORUN (le noyau de cette version refuse le fichier : erreur 11).

<b>Nouveau (demande 240) : exécution dans OS2-Zero.</b> La couche macOS <a href="Compatibilité-et-virtualisation#programmes-macos-mach-o-64-bits-x86-64-et-arm64--couche-machorun-nouveau">MACHORUN</a> exécute maintenant ces programmes dans OS2-Zero : dans QEMU, <code>CPPC /T:MACOS64 MACOS.CPP</code> (le CPPC.EXE du CD), puis <code>MACOS ESSAI.TXT un</code> : sortie juste (iostream, map, fichier écrit et relu), code de sortie 2. Toujours pas d'essai sur un vrai Mac.

<img width="640" height="480" alt="CPPC : MACOS.CPP compilé pour macOS 64 bits (/T:MACOS64) et pour Linux 64 bits dans une Fenêtre OS/2, DIR montre les deux fichiers" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CPPC_MACOS.png" />

## C++ Developer (APPS/CPPDEV.PAS)

Le dossier <b>Developer Kit</b> contient <b>C++ Developer</b> (CPPDEV.EXE, source [APPS/CPPDEV.PAS](https://github.com/gladir/OS2-0/blob/main/APPS/CPPDEV.PAS), icône d'une fenêtre d'éditeur et d'une plaque bleue « C++ »), l'environnement de développement du C++ d'OS2-Zero, aux menus d'OS/2 (Fichier, Édition, Recherche, Projet, Compiler, Exécuter, Outils, Fenêtre, Aide). Tout l'EDI est dans ce fichier ; pour compiler, il n'appelle que <b>CPPC.EXE</b> (cherché dans les Options, à côté de CPPDEV.EXE, dans <code>C:\</code> puis dans le PATH), lancé en arrière-plan : le bureau reste disponible pendant la compilation, une boîte non modale en montre la progression (Échap arrête CPPC).

<ul>
<li><b>Fenêtres multiples (MDI)</b> à la façon d'OS/2 : Cascade, Mosaïque, Suivante (F6), Liste (Alt+0), Fermer tout, fenêtre Messages, fenêtres de lecture (aide, sortie du préprocesseur).</li>
<li><b>Coloration du C++</b> : mots réservés, types de base, noms de la bibliothèque (<code>std</code>, <code>cout</code>, <code>vector</code>...), chaînes et caractères avec leurs séquences d'échappement, chaînes brutes <code>R"(...)"</code>, nombres (hexadécimal, binaire, séparateurs, suffixes), commentaires <code>//</code> et <code>/* */</code> sur plusieurs lignes, directives du préprocesseur. Accolade, parenthèse ou crochet correspondant surligné ; retrait automatique (<code>{</code> <code>}</code>, <code>public:</code>, <code>case</code>) ; commenter / décommenter (Ctrl+K / Ctrl+U).</li>
<li><b>Navigation</b> : Classes et fonctions (Ctrl+L : <code>#define</code>, espaces de noms, classes, méthodes, prototypes, membres) ; Aller à la déclaration (Ctrl+D, dans tous les fichiers ouverts) ; Ouvrir l'en-tête du <code>#include</code> (Ctrl+E ; un en-tête intégré ouvre l'aide de la bibliothèque) ; F12 passe du <code>.CPP</code> au <code>.H</code> et inversement ; <b>Créer le .CPP depuis l'en-tête</b> écrit une définition vide (avec un <code>return</code> adapté) pour chaque méthode déclarée.</li>
<li><b>Compiler</b> (F9) pour la cible choisie (Projet → Cible : OS/2 (LX), Windows (PE) ou DOS (MZ), cochée et rappelée dans la barre d'outils) ; Maj+F9 vérifie la syntaxe ; Compiler tout ; Sortie du préprocesseur (<code>/E</code>) dans une fenêtre colorée ; Options du compilateur (répertoires <code>/I:</code>, symboles <code>/D:</code>, pile, limite d'erreurs...). Les erreurs vont dans la fenêtre <b>Messages</b> (Entrée ou double-clic : aller à la ligne et à la colonne) et la ligne fautive est marquée en rouge ; F8 / Maj+F8 : erreur suivante / précédente.</li>
<li><b>Exécuter</b> (Ctrl+F9) recompile si un source, la cible ou les options ont changé, puis lance le programme dans une fenêtre (machine virtuelle DOS pour la cible DOS), avec une pause à la fin ; paramètres d'exécution.</li>
<li><b>Projets</b> <code>.CPJ</code> (texte : <code>Cible=</code>, <code>Sortie=</code>, <code>Inclure=</code>, <code>Definir=</code>, <code>Fichier=</code>) : les sources du projet sont compilés et liés en un seul appel de CPPC. <b>8 modèles</b> : programme console, classe (COMPTE.H + COMPTE.CPP), template, programme avec la STL, projet à plusieurs fichiers, héritage et fonctions virtuelles, exceptions, programme C.</li>
<li><b>Fichier → Exemples...</b> ouvre les exemples de <code>C:\CPP</code> ; aide du langage C++, de la bibliothèque intégrée, de la STL, du préprocesseur et des options de CPPC ; réglages dans <code>CPPDEV.INI</code> ; <code>CPPDEV /TEST</code> fait 76 essais (sortie sur COM1). Lancé sans fichier, C++ Developer se place dans <code>C:\CPP</code>. Si CPPC.EXE manque, la fenêtre Messages le dit.</li>
</ul>

Essais dans QEMU avec CPPC : FORMES.CPP compilé (F9) et exécuté (Ctrl+F9) en cible OS/2 ; erreur volontaire marquée à sa ligne et à sa colonne ; Explorateur et North Commander ouvrent les fichiers <code>.CPP</code>, <code>.CXX</code>, <code>.CC</code>, <code>.C</code>, <code>.HPP</code>, <code>.HXX</code>, <code>.HH</code>, <code>.H</code> et <code>.CPJ</code> dans C++ Developer.

<img width="640" height="480" alt="L'objet C++ Developer dans le dossier Developer Kit" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CPPDEV_DOSSIER.png" />
<img width="640" height="480" alt="C++ Developer : programme avec la STL, coloration" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CPPDEV.png" />
<img width="640" height="480" alt="C++ Developer : FORMES.CPP compilé par CPPC et exécuté (Ctrl+F9)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CPPDEV_EXECUTION.png" />
<img width="640" height="480" alt="C++ Developer : erreur marquée et fenêtre Messages" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CPPDEV_ERREUR.png" />
<img width="640" height="480" alt="C++ Developer : Classes et fonctions de FIGURE.H (projet FORMES.CPJ)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CPPDEV_CLASSES.png" />
<img width="640" height="480" alt="C++ Developer : Aller à la déclaration de Aire" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CPPDEV_DECLARATION.png" />
<img width="640" height="480" alt="C++ Developer : COMPTE.CPP créé depuis l'en-tête COMPTE.H" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CPPDEV_ENTETE.png" />
<img width="640" height="480" alt="C++ Developer : Options du compilateur C++ (CPPC)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CPPDEV_OPTIONS.png" />
<img width="640" height="480" alt="C++ Developer : aide de la bibliothèque intégrée" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CPPDEV_AIDE.png" />

<b>Nouveau (demande 229) : cible DLL Windows.</b> Projet → Cible propose <b>DLL Windows (PE)</b> (aussi dans les Options du compilateur ; <code>Cible=WINDLL</code> dans un projet <code>.CPJ</code>) : F9 compile <code>NOM.DLL</code> par <code>CPPC /T:WINDLL</code> ; Exécuter (Ctrl+F9) compile la DLL et rappelle qu'elle se lance par le programme qui l'appelle. Voir <a href="#cppc-compilateur-c-cppcpas">CPPC</a> pour les exportations et le client. <code>CPPDEV /TEST</code> : 76 essais réussis sur 76 dans QEMU.

<img width="640" height="480" alt="C++ Developer : Projet, Cible, DLL Windows (PE)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CPPDEV_DLL.png" />

<b>Nouveau (demande 237) : cibles Linux.</b> Projet → Cible propose <b>Linux 32 bits (ELF i386)</b> et <b>Linux 64 bits (ELF x86-64)</b> (aussi dans les Options du compilateur, sur une seconde rangée ; <code>Cible=LINUX32</code> ou <code>Cible=LINUX64</code> dans un projet <code>.CPJ</code>) : F9 compile par <code>CPPC /T:LINUX32</code> ou <code>/T:LINUX64</code> un programme <b>sans extension</b> ; Exécuter (Ctrl+F9) le lance dans une fenêtre, avec les paramètres d'exécution et la pause de fin, par la couche Linux ELFRUN. La ligne d'état montre la cible (champ élargi pour « Linux 64 bits »). <b>Corrigé au passage</b> : dans les Options du compilateur, cocher une cible décoche maintenant toutes les autres (OS/2 (LX) restait coché, car le groupe de boutons de PMWIN suit l'ordre des fenêtres sœurs). Essai dans QEMU : LINUXARG.CPP (cible Linux 64 bits, paramètres <code>NOTES.TXT un "deux mots" trois</code>) et LINUX.CPP (cible Linux 32 bits) compilés et exécutés par Ctrl+F9.

<img width="640" height="480" alt="C++ Developer : Projet, Cible, Linux 64 bits (ELF x86-64)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CPPDEV_LINUX.png" />
<img width="640" height="480" alt="C++ Developer : Options du compilateur, cible Linux 32 bits" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CPPDEV_OPTIONS_LINUX.png" />
<img width="640" height="480" alt="C++ Developer : LINUXARG exécuté par Ctrl+F9 (Linux 64 bits, ELFRUN)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CPPDEV_LINUX_EXEC.png" />

<b>Nouveau (demande 241) : cible macOS 64 bits.</b> Projet → Cible propose <b>macOS 64 bits (Mach-O x86-64)</b> (aussi dans les Options du compilateur, où la seconde rangée devient « Linux 32 bits », « Linux 64 bits », « macOS 64 bits » ; <code>Cible=MACOS64</code> dans un projet <code>.CPJ</code>, aussi <code>MACHO64</code> ou <code>MACOS</code>) : F9 compile par <code>CPPC /T:MACOS64</code> un programme <b>sans extension</b> ; Exécuter (Ctrl+F9) le lance dans une fenêtre par <code>MACHORUN programme paramètres</code> (MACHORUN.EXE à côté de CPPDEV.EXE ou dans C:\) ; sans MACHORUN, le programme est confié au noyau, qui le refuse dans cette version (erreur 11). <code>CPPDEV /TEST</code> vérifie aussi un projet macOS : 77 essais réussis dans QEMU. Essai dans QEMU : MACOS.CPP, cible macOS 64 bits, compilé par F9 (« Compilation réussie »).

<img width="640" height="480" alt="C++ Developer : Projet, Cible, macOS 64 bits (Mach-O x86-64)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CPPDEV_MACOS.png" />

<img width="640" height="480" alt="C++ Developer : MACOS.CPP compilé pour macOS 64 bits" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CPPDEV_MACOS_COMPIL.png" />

<img width="640" height="480" alt="C++ Developer : Options du compilateur, cible macOS 64 bits" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CPPDEV_OPTIONS_MACOS.png" />

## RUSTC, compilateur Rust (RUSTC.PAS)

<b>RUSTC</b> (RUSTC.EXE, source [RUSTC.PAS](https://github.com/gladir/OS2-0/blob/main/RUSTC.PAS), un seul fichier d'environ 56 000 lignes compilé par OS2PC, sans <code>{$I}</code>) est un compilateur <b>Rust</b> (édition 2021, aussi 2015 et 2018) d'après les essais Rust du dépôt DEV-COOLS. Il suit les étapes de rustc : analyse lexicale et syntaxique, macros <code>macro_rules!</code>, <code>#[derive]</code> et <code>#[cfg]</code>, résolution des noms, inférence des types et des traits, HIR, MIR par monomorphisation avec le <b>vérificateur d'emprunts</b>, une représentation intermédiaire de type LLVM, puis un générateur de code propre. La bibliothèque standard de base (core et std : <code>Option</code>, <code>Result</code>, <code>Box</code>, <code>Rc</code>, <code>RefCell</code>, <code>String</code>, <code>Vec</code>, <code>VecDeque</code>, <code>HashMap</code>, <code>HashSet</code>, <code>BTreeMap</code>, <code>BinaryHeap</code>, itérateurs et adaptateurs, <code>fmt</code> complet, <code>io</code>, <code>fs</code>, <code>env</code>, <code>process</code>, <code>time</code>, <code>Mutex</code>, <code>Arc</code>...) est écrite en Rust dans une constante du source. Trois cibles :

<ul>
<li><code>/T:OS2</code> (par défaut) : exécutable <b>LX</b> 32 bits qui n'importe que DOSCALLS.DLL ;</li>
<li><code>/T:WIN</code> : exécutable <b>PE</b> console Win32 (KERNEL32) ;</li>
<li><code>/T:DOS</code> : exécutable <b>MZ</b> 8086 pour MS-DOS (appels lointains, un segment par fonction, DGROUP de 64 Ko).</li>
</ul>

<code>RUSTC [options] fichier.rs</code> : <code>mod nom;</code> lit <code>nom.rs</code>, <code>nom\mod.rs</code> ou le chemin de <code>#[path]</code>. Options : <code>/O:</code> exécutable produit, <code>/I:</code> répertoires des modules, <code>/D:NOM</code> (condition <code>cfg</code>), <code>/SYNTAX</code> (vérification sans exécutable), <code>/ERRLIMIT:n</code>, <code>/FULLPATHS</code>, <code>/NOLOGO</code>, <code>/NOWARN</code>, <code>/NOCHECKS</code> (sans contrôle des débordements ni des indices), <code>/STACK:n</code>, <code>/PRG</code> (progression dans <code>\SHAREMEM\ZRUSTC.PRG</code>, pour Rust Developer), <code>/V</code>, <code>/TIME</code>, <code>/?</code> ; et les options de rustc : <code>-o</code>, <code>--out-dir</code>, <code>--edition</code>, <code>--crate-name</code>, <code>-O</code>, <code>-C opt-level=N</code>, <code>-C overflow-checks=on|off</code>, <code>--cfg</code>, <code>--target</code>, <code>-A warnings</code>, <code>-V</code> / <code>--version</code>, <code>--print cfg</code>. Messages <code>fichier.rs(ligne,colonne): erreur: texte [E0382]</code> (ou <code>avertissement</code>, suivis de <code>= aide:</code> et <code>= note:</code> comme chez rustc), puis le bilan « Compilation réussie / échouée » ; codes de sortie 0 (réussite), 1 (erreurs, l'ancien exécutable est effacé) et 2 (ligne de commande, fichier introuvable). Un programme qui panique écrit <code>thread 'main' panicked at fichier.rs:l:c:</code> et son message, et se termine avec le code 101.

<ul>
<li><b>Exemples</b> dans <code>C:\RUST</code> (36 fichiers) : les 24 exemples de DEV-COOLS (ABSCLAMP, BITOPS, COLLATZ, FACTOR, FIBONAC, PRIMES, UNSAFEPT...) et BONJOUR, TRAITS, ENUMS (<code>enum</code>, <code>match</code>), ITERAT (itérateurs et fermetures), COLLECT (collections), ERREURS (<code>Result</code> et <code>?</code>), PROPRIO (propriété et emprunts), FICHIERS, MODULES (avec GEOM.RS), FORMAT ; <b>ERREMP.RS</b> ne compile pas exprès : il montre les erreurs d'emprunt E0382, E0502 et E0384.</li>
<li><b>Pas pris en charge</b> : crates externes et Cargo (Rust Developer lit les Cargo.toml), macros procédurales, <code>async</code>, SIMD, <code>asm!</code> ; pas de déroulement de la pile à la panique ; <code>thread::spawn</code> n'est pas concurrent ; <code>usize</code> et les pointeurs font 64 bits sur les trois cibles (comme rustc en x86_64) ; le vérificateur d'emprunts suit la portée et la dernière utilisation dans une fonction, et peut différer de rustc dans les cas limites. Sous MS-DOS, un programme fait au plus environ 576 Ko.</li>
<li><b>Mémoire</b> : RUSTC a son propre gestionnaire de blocs (classes de taille) ; COLLECT.RS se compile avec environ 55 Mo, ce qui tient dans une machine de 128 Mo.</li>
</ul>

Essais : les 34 exemples compilables donnent dans OS2-Zero la même sortie qu'avec le vrai rustc sous Linux, en cible OS/2 et Windows, et avec RUSTC.EXE compressé par MKZEXE comme sur le CD ; un programme DOS (HashMap, tri, flottants, <code>u64</code>, <code>i128</code>, <code>fs::write</code>) écrit le même fichier dans la machine virtuelle DOS. Dans QEMU, à l'invite : <code>RUSTC BONJOUR.RS</code> puis <code>BONJOUR</code>, <code>RUSTC /T:WIN TRAITS.RS</code> puis <code>TRAITS</code>, et <code>RUSTC ERREMP.RS</code> (3 erreurs, 1 avertissement, <code>IF ERRORLEVEL 1</code> vrai). <code>HELP</code> liste RUSTC et la Référence des commandes a sa page.

<b>Corrigé (chemins des messages)</b> : avec <code>/FULLPATHS</code> et un nom de fichier relatif (comme le passe Rust Developer), les messages donnaient <code>C:\RUST\C:\RUST\(12,20)</code> au lieu de <code>C:\RUST\ERREMP.RS(12,20)</code> : la copie du nom, passée en paramètre, partageait le temporaire d'AnsiString d'OS2PC avec le résultat de la fonction. Le nom passe maintenant par une variable.

## Rust Developer (APPS/RUSTDEV.PAS)

Le dossier <b>Developer Kit</b> contient <b>Rust Developer</b> (RUSTDEV.EXE, source [APPS/RUSTDEV.PAS](https://github.com/gladir/OS2-0/blob/main/APPS/RUSTDEV.PAS), icône d'une fenêtre d'éditeur et d'une plaque brune à roue dentée), l'environnement de développement du Rust d'OS2-Zero, aux menus d'OS/2 (Fichier, Édition, Recherche, Projet, Compiler, Exécuter, Outils, Fenêtre, Aide). Tout l'EDI est dans ce fichier ; pour compiler, il n'appelle que <b>RUSTC.EXE</b> (cherché dans les Options, à côté de RUSTDEV.EXE, dans <code>C:\</code> puis dans le PATH), lancé en arrière-plan : le bureau reste disponible pendant la compilation, une boîte non modale en montre la progression (Échap arrête RUSTC).

<ul>
<li><b>Éditeur multifenêtre</b> (Cascade, Mosaïque, F6, Alt+0) avec la coloration du Rust : mots-clefs, types primitifs, noms de std, macros <code>nom!</code>, attributs <code>#[...]</code>, durées de vie <code>'a</code>, chaînes brutes <code>r#"..."#</code> sur plusieurs lignes, commentaires imbriqués ; accolade correspondante, retrait automatique (<code>{</code>, <code>=&gt;</code>), commenter / décommenter, Rechercher / Remplacer. Cargo.toml a sa coloration TOML.</li>
<li><b>Navigation</b> : Structure du fichier (Ctrl+L : <code>use</code>, <code>mod</code>, <code>struct</code>, <code>enum</code>, <code>trait</code>, <code>impl</code>, méthodes, <code>fn</code>...) ; Aller à la définition (F12) dans les fichiers ouverts et les modules du projet ; F12 sur <code>mod nom;</code> ouvre <code>nom.rs</code> ; F1 sur un nom de std ou une macro ouvre l'aide à sa ligne.</li>
<li><b>Projets</b> : un vrai <b>Cargo.toml</b> (<code>[package]</code>, <code>[[bin]]</code>, <code>src/main.rs</code>, <code>src/bin/*.rs</code> ; les <code>[dependencies]</code> sont signalées non prises en charge) est lu sans jamais être réécrit ; Nouveau projet Cargo écrit des fichiers lisibles par le vrai cargo ; format propre <code>.RSP</code>. Sortie dans <code>TARGET\DEBUG</code> (ou <code>RELEASE</code> avec <code>-O</code>).</li>
<li><b>Compilation</b> : F9, Maj+F9 (syntaxe seulement), Compiler tout ; Cible OS/2, Windows (PE) ou DOS (MZ) dans Projet → Cible, affichée dans la barre d'outils ; Options du compilateur (édition 2015/2018/2021, débordements vérifiés, <code>-O</code>, sans avertissements, pile, modules, <code>cfg</code>, limite d'erreurs). La fenêtre <b>Messages</b> rattache les <code>= aide:</code> à leur erreur ; Entrée ou double clic va à la ligne et à la colonne, la ligne est marquée en rouge (erreur) ou en brun (avertissement) ; F8 / Maj+F8.</li>
<li><b>Exécution</b> (Ctrl+F9) : recompile au besoin, lance le programme dans une Fenêtre OS/2 avec pause à la fin ; une panique (<code>thread 'main' panicked at f.rs:l:c:</code>) est reprise dans Messages avec sa ligne, ainsi que le code de sortie.</li>
<li><b>Fichier → Exemples...</b> ouvre les exemples de <code>C:\RUST</code> avec la description tirée de leur premier commentaire ; 8 modèles (dont un projet Cargo à trois modules) ; aide de l'EDI, du langage, de std, des macros, de Cargo et des options de RUSTC ; réglages dans <code>RUSTDEV.INI</code> ; <code>RUSTDEV /TEST</code> fait 109 essais (sortie sur COM1). Lancé sans fichier, Rust Developer se place dans <code>C:\RUST</code> ; <code>RUSTDEV .</code> dans un dossier Cargo charge le projet. Si RUSTC.EXE manque, la fenêtre Messages le dit.</li>
</ul>

Essais dans QEMU avec RUSTC : ERREMP.RS compilé (F9) : les trois erreurs d'emprunt sont listées et le curseur va à la ligne 12, colonne 20 ; COMPARE.RS compilé et exécuté (Ctrl+F9) en cible OS/2 ; <code>RUSTDEV /TEST</code> : 109 essais sur 109. L'Explorateur et North Commander ouvrent les fichiers <code>.RS</code> et <code>.RSP</code> dans Rust Developer.

<img width="640" height="480" alt="L'objet Rust Developer dans le dossier Developer Kit" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DEVKIT_RUSTDEV.png" />
<img width="640" height="480" alt="Rust Developer : COMPARE.RS compilé, avertissements dans la fenêtre Messages" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/RUSTDEV.png" />
<img width="640" height="480" alt="Rust Developer : erreurs d'emprunt de ERREMP.RS marquées dans le source" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/RUSTDEV_ERREUR.png" />
<img width="640" height="480" alt="Rust Developer : COMPARE.RS exécuté (Ctrl+F9)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/RUSTDEV_EXECUTION.png" />
<img width="640" height="480" alt="Rust Developer : menu Projet, Cible" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/RUSTDEV_CIBLE.png" />
<img width="640" height="480" alt="Rust Developer : Options du compilateur Rust" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/RUSTDEV_OPTIONS.png" />
<img width="640" height="480" alt="Rust Developer : Structure du fichier GEOM.RS" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/RUSTDEV_STRUCTURE.png" />
<img width="640" height="480" alt="Rust Developer : projet Cargo à plusieurs modules" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/RUSTDEV_CARGO.png" />
<img width="640" height="480" alt="Rust Developer : boîte À propos" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/RUSTDEV_APROPOS.png" />
<img width="640" height="480" alt="Rust Developer : aide des macros" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/RUSTDEV_AIDE.png" />

## Vitrine Studio (APPS/DEVENV.PAS)

Le dossier <b>Developer Kit</b> contient <b>Vitrine Studio</b> (DEVENV.EXE, source [APPS/DEVENV.PAS](https://github.com/gladir/OS2-0/blob/main/APPS/DEVENV.PAS), un seul fichier ; icône d'une fenêtre à deux volets et d'une plaque violette marquée « &lt; &gt; »), un environnement de développement intégré dans l'esprit de Visual Studio 2022, écrit pour OS2-Zero avec les menus et l'apparence d'OS/2 Warp. Il lit les vraies solutions et les vrais projets de Visual Studio, et génère avec les compilateurs d'OS2-Zero : [Zero C#](#zero-c-cscpas-et-zero-c-developer-appscsdevpas) (CSC.EXE) pour le C# et [CPPC](#cppc-compilateur-c-cppcpas) pour le C++.

<ul>
<li><b>Fenêtre principale</b> : barre de menus OS/2 (Fichier, Édition, Affichage, Git, Projet, Générer, Déboguer, Outils, Fenêtre, Aide, avec mnémoniques ; les choix sont grisés selon l'état), barre d'outils (listes Configuration et Plateforme, bouton « Démarrer », Générer, Arrêter, Rechercher, Git) avec bulles d'aide, documents à onglets, panneau de droite (Explorateur de solutions, Modifications Git, Propriétés), panneau du bas (Liste d'erreurs avec filtres, Sortie), séparateurs déplaçables, barre d'état (Ln/Col, INS/RFP, branche Git) et fenêtre de démarrage (éléments récents, Cloner un dépôt, Ouvrir un projet ou une solution, Ouvrir un dossier local, Créer un projet).</li>
<li><b>Solutions et projets</b> : lecture des <code>.sln</code> (dossiers de solution, configurations, dépendances), <code>.slnx</code>, <code>.csproj</code> de style SDK ou ancien (éléments par défaut, <code>Compile Include/Remove</code> avec jokers, ProjectReference, PackageReference, AssemblyName, OutputType, DefineConstants) et <code>.vcxproj</code> (ClCompile, ClInclude, filtres) ; un projet seul ou un dossier s'ouvre aussi. L'enregistrement ne réécrit que les lignes modifiées. Modèles : Application console et Bibliothèque de classes (Zero C#), Application console C++ (CPPC), Solution vide ; Ajouter un nouvel élément (classe, interface, C++, en-tête, texte, XML, JSON, Markdown).</li>
<li><b>Éditeur</b> : numéros de ligne, coloration C#, C++, XML et Markdown, retrait automatique, annuler / rétablir, commenter / décommenter, accolade correspondante, Atteindre la ligne, Atteindre la définition (F12), Liste des membres (Ctrl+J), Rechercher / Remplacer, Rechercher dans les fichiers, soulignement rouge des erreurs.</li>
<li><b>Générer</b> (Ctrl+Maj+B, Ctrl+B, Régénérer, Nettoyer) : projets dans l'ordre des dépendances, compilateur lancé en asynchrone (le bureau ne gèle pas, Échap annule), projet à jour non recompilé, messages de CSC et CPPC dans la Liste d'erreurs (double clic : fichier, ligne et colonne ; F8 / Maj+F8). <b>Démarrer</b> (F5 ou Ctrl+F5, sans débogueur) exécute le programme dans une session OS/2 en fenêtre.</li>
<li><b>Git</b> (par <code>C:\GIT.EXE</code>) : créer un dépôt, cloner, état, indexer, valider, récupérer, tirer, envoyer, synchroniser, branches (créer, basculer, fusionner, supprimer), historique et comparaison colorée avec la version non modifiée.</li>
</ul>

Ligne de commande : <code>DEVENV [fichier.sln | .slnx | .csproj | .vcxproj | fichier | dossier]</code>, <code>DEVENV /?</code> (aide), <code>DEVENV /TEST</code> (174 essais internes, sortie sur COM1). Réglages dans <code>DEVENV.INI</code>. La solution d'exemple <code>C:\VITRINE\DEMO.SLN</code> contient trois projets : Bonjour (console C#), Outils (bibliothèque de classes C#) et CppDemo (console C++), et un dossier de solution Documentation. Une solution ou un projet (<code>.SLN</code>, <code>.CSPROJ</code>, <code>.VCXPROJ</code>) s'ouvre aussi par un double clic dans un dossier du bureau, dans l'Explorateur OS2-Zero ou dans North Commander.

Essais dans QEMU : <code>DEVENV /TEST</code> réussit ses 174 essais ; DEMO.SLN ouverte (arbre complet), générée (« Génération : 3 a réussi, 0 a échoué ») et exécutée (Bonjour, puis CppDemo comme projet de démarrage) ; erreurs volontaires dans Program.cs (CS0103) et Main.cpp, double clic jusqu'à la ligne ; dépôt Git créé sur <code>C:\VITRINE</code>, validations, comparaison, historique, nouvelle branche ; nouveaux projets C++ et C# sur D:, rechargés. Limites : pas de débogueur (F5 = Ctrl+F5) ; Zero C# ne produit pas de DLL : une bibliothèque de classes est compilée avec chaque programme qui la référence ; les packages NuGet ne sont pas résolus ; le noyau coupe la ligne de commande d'un programme enfant à 255 caractères : Vitrine Studio écrit des chemins relatifs et passe un fichier de réponse à CSC, mais un projet C++ dont la ligne de CPPC dépasse 240 caractères s'arrête sur « Ligne de commande de CPPC trop longue ».

<img width="640" height="480" alt="Vitrine Studio et Vitrine Studio Code dans le dossier Developer Kit" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DEVKIT_VITRINE.png" />
<img width="640" height="480" alt="Vitrine Studio : solution DEMO ouverte, sortie de la génération" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DEVENV.png" />
<img width="640" height="480" alt="Vitrine Studio : fenêtre de démarrage" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DEVENV_DEMARRAGE.png" />

<table>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DEVENV_EXPLORATEUR.png" width="400" alt="Explorateur de solutions : Dépendances, Projets"><br><i>Explorateur de solutions : Dépendances, Projets</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DEVENV_GENERER.png" width="400" alt="Sortie de Ctrl+Maj+B : 3 projets générés"><br><i>Sortie de Ctrl+Maj+B : 3 projets générés</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DEVENV_ERREURS.png" width="400" alt="Liste d'erreurs : CS0103, double clic jusqu'à la ligne 26"><br><i>Liste d'erreurs : CS0103, double clic jusqu'à la ligne 26</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DEVENV_EXECUTION.png" width="400" alt="Bonjour.exe exécuté dans une session OS/2"><br><i>Bonjour.exe exécuté dans une session OS/2</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DEVENV_GIT.png" width="400" alt="Modifications Git : PROGRAM.CS modifié"><br><i>Modifications Git : PROGRAM.CS modifié</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DEVENV_DIFF.png" width="400" alt="Comparaison avec la version non modifiée"><br><i>Comparaison avec la version non modifiée</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DEVENV_HISTORIQUE.png" width="400" alt="Historique Git de la solution"><br><i>Historique Git de la solution</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DEVENV_NOUVEAU.png" width="400" alt="Créer un projet"><br><i>Créer un projet</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DEVENV_APROPOS.png" width="400" alt="À propos de Vitrine Studio"><br><i>À propos de Vitrine Studio</i></td>
	</tr>
</table>

## Vitrine Studio Code (APPS/CODE.PAS)

Le dossier <b>Developer Kit</b> contient aussi <b>Vitrine Studio Code</b> (CODE.EXE, source [APPS/CODE.PAS](https://github.com/gladir/OS2-0/blob/main/APPS/CODE.PAS), un seul fichier ; icône d'une feuille de code et d'une plaque bleue portant des accolades), un éditeur de code dans l'esprit de Visual Studio Code, avec les menus et l'apparence d'OS/2 Warp, et la même ligne de commande que <code>code</code> : <code>CODE .</code> ouvre le dossier courant.

<ul>
<li><b>Barre d'activité</b> et barre latérale : <b>Explorateur</b> (éditeurs ouverts, arbre du dossier ou de l'espace de travail à plusieurs racines, lettres et couleurs Git, <code>files.exclude</code>, menu contextuel, structure du fichier), <b>Rechercher</b> (casse, mot entier, expression régulière, fichiers à inclure ou exclure, Remplacer tout), <b>Contrôle de code source</b> (message et Ctrl+Entrée, indexer, retirer, abandonner, pull, push, fetch, sync, branches, stash, log ; Initialiser le dépôt, Cloner un dépôt), <b>Exécuter et déboguer</b> (launch.json, tasks.json) et <b>Extensions</b> (14 extensions intégrées).</li>
<li><b>Éditeur</b> : onglets, deux groupes côte à côte, onglet d'aperçu, fil d'Ariane, pliage, guides de retrait, accolades assorties, zoom, retour à la ligne (Alt+Z), Rechercher / Remplacer ; coloration de plus de vingt langages (Pascal, C, C++, C#, JavaScript, Python, JSON, Markdown, HTML, CSS, Ada, Modula-2, Oberon, Fortran, COBOL, BASIC, REXX, CMD...) ; Ctrl+D, Ctrl+/, Alt+Haut/Bas, Ctrl+Maj+K ; fichiers UTF-8 ou page 850, CRLF ou LF ; enregistrement automatique.</li>
<li><b>Palette des commandes</b> (Ctrl+Maj+P ou F1, 156 commandes, recherche floue) et ouverture rapide (Ctrl+P : fichiers, <code>:</code> ligne, <code>@</code> symboles, <code>&gt;</code> commandes).</li>
<li><b>Panneau</b> : PROBLÈMES (clic jusqu'à la ligne, F8), SORTIE et <b>TERMINAL</b> (vrai CMD.EXE, couleurs ANSI, plusieurs terminaux).</li>
<li><b>Exécuter</b> (Ctrl+F5, F5) avec les outils d'OS2-Zero selon l'extension : OS2PC (.PAS), CSC (.CS), CPPC (.C, .CPP), MODULA2C, ADAC, OBERONC, F77C, COBOLC, PYTHON3 (.PY), NODE (.JS), QBASIC ou GWBASIC (.BAS), PMREXX (.REX), CMD (.CMD, .BAT) ; les messages du compilateur vont dans PROBLÈMES, puis le programme s'exécute dans une session OS/2 en fenêtre. Tâches de <code>tasks.json</code> (Ctrl+Maj+B) et configurations de <code>launch.json</code> (avec preLaunchTask).</li>
<li><b>Paramètres</b> utilisateur et de l'espace de travail (JSON avec commentaires), boîte Paramètres en six catégories ; espaces de travail <code>.code-workspace</code> ; comparaison (<code>code -d</code>) et fusion à trois voies (<code>code -m</code>).</li>
</ul>

Ligne de commande (comme <code>code</code>) : <code>CODE .</code>, <code>CODE dossier</code>, <code>CODE fichier</code>, <code>-g fichier:ligne:col</code>, <code>-d a b</code>, <code>-m a b base résultat</code>, <code>-a</code>, <code>-n</code>, <code>-r</code>, <code>-w</code>, <code>--locale fr|en</code>, <code>-h</code>, <code>-v</code>, <code>-s</code>, <code>--list-extensions</code>, <code>-</code> (lit l'entrée standard : <code>DIR | CODE -</code>), et les options OS/2 <code>/? /H /V /W /N /R /D /M /G /A /S</code> ; <code>CODE /TEST</code> fait 222 essais internes (sortie sur COM1). Lancé depuis une fenêtre de commandes, CODE se détache et rend l'invite tout de suite (sauf <code>-w</code>) ; une fenêtre déjà ouverte reçoit les fichiers donnés avec <code>-r</code> ou <code>-a</code>. Le projet d'exemple <code>C:\VSCODE</code> contient BONJOUR en Pascal, C#, C++, JavaScript et Python, LISEZMOI.MD et les fichiers TASKS.JSN, LAUNCH.JSN et SETTINGS.JSN (noms 8.3 sur le CD).

Essais dans QEMU : <code>CODE /TEST</code> réussit ses 199 essais ; <code>cd \VSCODE</code> puis <code>code .</code> ; Ctrl+F5 sur BONJOUR.PAS, .CS et .CPP (compilés et exécutés), .PY et .JS (dans le terminal) ; tâche de compilation et F5 avec preLaunchTask ; erreur volontaire dans PROBLÈMES ; dépôt Git initialisé, validé, comparé et branché depuis la vue Contrôle de code source ; recherche dans les fichiers, palette, Paramètres. Limites : pas de débogueur (F5 compile et lance) ; les extensions sont une liste fixe ; le terminal intégré émule 80 colonnes ; les messages d'erreur de Git (stderr) ne sont pas captés ; Ctrl+`, Ctrl+, et Ctrl+/ n'arrivent pas jusqu'au programme (on passe par le menu Terminal, par Fichier → Préférences → Paramètres, et Ctrl+K Ctrl+C commente).

<img width="640" height="480" alt="Vitrine Studio Code : C:\VSCODE ouvert, terminal et Git" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CODE.png" />
<img width="640" height="480" alt="Vitrine Studio Code : page de bienvenue" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CODE_BIENVENUE.png" />

<table>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CODE_PALETTE.png" width="400" alt="Palette des commandes (Ctrl+Maj+P)"><br><i>Palette des commandes (Ctrl+Maj+P)</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CODE_RAPIDE.png" width="400" alt="Ouverture rapide (Ctrl+P)"><br><i>Ouverture rapide (Ctrl+P)</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CODE_RECHERCHE.png" width="400" alt="Rechercher dans les fichiers"><br><i>Rechercher dans les fichiers</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CODE_GIT.png" width="400" alt="Contrôle de code source"><br><i>Contrôle de code source</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CODE_DIFF.png" width="400" alt="Comparaison côte à côte"><br><i>Comparaison côte à côte</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CODE_TERMINAL.png" width="400" alt="Terminal intégré (CMD.EXE)"><br><i>Terminal intégré (CMD.EXE)</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CODE_PROBLEMES.png" width="400" alt="PROBLÈMES : erreurs de compilation"><br><i>PROBLÈMES : erreurs de compilation</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CODE_PARAMETRES.png" width="400" alt="Paramètres"><br><i>Paramètres</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CODE_AIDE.png" width="400" alt="Aide"><br><i>Aide</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CODE_APROPOS.png" width="400" alt="À propos de Vitrine Studio Code"><br><i>À propos de Vitrine Studio Code</i></td>
	</tr>
</table>

<b>Corrigé (listes de la barre latérale au clavier).</b> Dans la vue <b>Extensions</b>, les flèches Haut et Bas ne déplaçaient pas la sélection : la vue n'avait aucune touche à elle (seule Échap rendait la main à l'éditeur), et la liste ne défilait pas, si bien que les dernières des 14 extensions (Git, Thème OS/2 Warp...) restaient hors de la fenêtre en 640 × 480. Quand la liste a le focus (vue ouverte par la barre d'activité, ou clic dans la liste), <b>Haut</b> et <b>Bas</b> déplacent maintenant la sélection, <b>Page préc.</b> et <b>Page suiv.</b> avancent d'une page, <b>Début</b> et <b>Fin</b> vont à la première et à la dernière extension, et <b>Entrée</b> (ou Espace) affiche le détail dans la barre d'état, comme le clic. La liste défile pour garder la ligne choisie visible ; une petite flèche à droite signale les extensions cachées au-dessus ou au-dessous. Les autres listes ont été vérifiées : l'<b>Explorateur</b> savait déjà tout cela ; les résultats de <b>Rechercher</b> et la liste du <b>Contrôle de code source</b> reçoivent en plus Page préc., Page suiv., Début et Fin ; la vue <b>Exécuter et déboguer</b>, qui n'avait pas de sélection, en a une : les configurations de launch.json puis les tâches de tasks.json se parcourent avec les mêmes touches et Entrée lance la ligne choisie, comme le clic. Quand l'éditeur a le focus, les flèches déplacent toujours le curseur.

Essais dans QEMU : vue Extensions, Bas jusqu'à « BASIC / Rexx / CMD » (la liste défile), Entrée, Fin (« Thème OS/2 Warp »), Page préc., Début, Page suiv. ; clic sur « JavaScript / TypeScript » puis deux fois Bas (« Markdown ») ; vue Exécuter et déboguer, Bas, Fin, Haut, Entrée sur « Compiler BONJOUR.PAS » (la tâche s'exécute dans le TERMINAL) ; résultats de Rechercher avec Bas, Fin, Page préc., Début ; dans l'éditeur de BONJOUR.JS, les flèches déplacent le curseur (Ln 4, Col 14 → Ln 8, Col 3). <code>CODE /TEST</code> réussit toujours ses 199 essais.

<img width="640" height="480" alt="Vitrine Studio Code : liste des extensions parcourue au clavier" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CODE_EXTENSIONS_FLECHES.png" />

## Vitrine Studio Code : menu Chat et clavardage avec ZeroCode (nouveau)

<b>Nouveau.</b> Vitrine Studio Code a un menu <b>~Chat</b> (entre Terminal et Aide) qui ouvre, à droite des éditeurs, un <b>panneau de clavardage</b> à la manière du panneau de conversation de Visual Studio Code. Le panneau a trois onglets : <b>ZeroCode</b> (le fournisseur et le modèle réglés dans ZeroCode : serveur compatible OpenAI, modèle local, Anthropic...) puis deux <b>services externes</b>, <b>OpenAI</b> et <b>Anthropic</b> par défaut, que ZeroCode appelle directement (<code>/FOURNISSEUR:openai</code>, <code>/FOURNISSEUR:anthropic</code>) avec la clé d'API enregistrée dans ZeroCode ou celle d'une variable d'environnement (<code>OPENAI_API_KEY</code>, <code>ANTHROPIC_API_KEY</code>, <code>GEMINI_API_KEY</code>). Chaque onglet a sa propre conversation, sa zone de saisie, son modèle et son bouton Envoyer ; le nom, le fournisseur, le modèle et l'adresse de chaque onglet se changent dans Chat → Paramètres du clavardage.

<ul>
<li><b>Menu Chat</b> : Ouvrir le panneau de clavardage (bascule, <b>Ctrl+Alt+I</b>, ou clic sur le champ <code>ZeroCode</code> de la barre d'état), Nouvelle conversation (<b>Ctrl+L</b>), Historique des conversations..., Onglet 1, 2 et 3, Joindre le fichier courant (coché), Choisir le service et le modèle..., Choisir le mode..., Arrêter la réponse (Échap), Paramètres du clavardage..., Clés d'API (ZeroCode)... (ouvre ZeroCode), Agrandir le panneau, Fermer le panneau. Les mêmes commandes sont dans la palette (« Chat : ... »).</li>
<li><b>Panneau</b> : onglets à la manière des carnets d'OS/2, ligne de titre (titre de la conversation, boutons <b>+</b> nouvelle conversation, horloge pour l'historique, agrandir, fermer), messages qui défilent (clic dans la barre de défilement, Haut/Bas, Page préc./suiv., Ctrl+Début/Fin), zone de saisie de trois lignes où le texte se replie (Entrée envoie, Ctrl+V colle le presse-papiers), puce du fichier joint (cliquer sur × pour ne pas le joindre), liste du mode (Demander, Agent, Clavardage), liste du modèle et bouton <b>Envoyer</b> (qui devient <b>Arrêter</b> pendant la réponse). Le séparateur entre les éditeurs et le panneau se déplace à la souris ; la largeur, l'onglet et la dernière conversation de chaque onglet sont gardés dans CODE.INI.</li>
<li><b>Réponses</b> : la demande de l'utilisateur dans une bulle grise, la réponse en Markdown simple (titres, listes à puces et numérotées, <code>code</code> en ligne en rouge foncé) ; les <b>blocs de code</b> sont dans un cadre à fond distinct, en police fixe, colorés comme dans l'éditeur, avec un bouton <b>Copier</b> qui les met dans le presse-papiers. Les appels d'outils de l'agent (lire, chercher, compiler...) et leur résultat s'affichent sur une ligne grise, les erreurs en rouge.</li>
<li><b>Arrière-plan</b> : chaque demande lance <code>ZEROCODE.EXE</code> en ligne de commande, en asynchrone (<code>DosExecPgm</code>, sortie redirigée dans un fichier lu à la minuterie toutes les 150 ms), sans fenêtre : l'éditeur reste entièrement utilisable pendant la réponse, même avec un modèle local très lent. Un indicateur « ZeroCode réfléchit... » puis « ZeroCode écrit... » avec le temps écoulé, l'onglet marqué d'un astérisque et le champ <code>ZeroCode *</code> de la barre d'état montrent qu'une réponse est en cours ; <b>Arrêter</b> (ou Échap dans le panneau) tue le processus et affiche « Réponse interrompue. ». Les trois onglets peuvent travailler en même temps ; en quittant, les processus encore en cours sont arrêtés.</li>
<li><b>Fichier joint</b> : quand Joindre le fichier courant est coché, le fichier de l'éditeur actif (400 lignes ou 24 000 octets au plus) est ajouté à la demande dans un bloc de code ; la demande est écrite en UTF-8 dans un fichier temporaire (<code>VSCZC1.TXT</code>...) passé par <code>/FICHIER:</code>. Le dossier ouvert est passé par <code>/DIR:</code> : l'agent y lit et y cherche les fichiers.</li>
<li><b>Modes</b> : <b>Demander</b> (<code>/LECTURE</code> : l'agent lit et cherche, mais ne modifie rien et ne lance rien), <b>Agent</b> (<code>/OUI</code> : modifications et commandes permises) et <b>Clavardage</b> (<code>/LECTURE /OUTILS:NON</code> : simple conversation). Comme ZeroCode tourne sans fenêtre, il ne demande jamais d'autorisation.</li>
<li><b>Suite et historique</b> : la conversation continue par <code>/SESSION:id</code> (les sessions sont celles de ZeroCode, dans <code>C:\ZEROCODE\SESSIONS</code>) ; l'horloge ou Chat → Historique liste les conversations (<code>ZEROCODE /LISTE /JSON</code>), avec une recherche, et en rouvre une (<code>/SESSION:id /REJOUER /JSON</code>). La liste du modèle interroge le service (<code>ZEROCODE /MODELES /JSON</code>) et propose « (par défaut) » et « Autre modèle... ».</li>
<li><b>Sans clé ou sans réseau</b> : un onglet dont le service n'a pas de clé l'annonce en rouge avant tout envoi (« Aucune clé d'API pour OpenAI : réglez-la dans ZeroCode... ou dans la variable OPENAI_API_KEY ») ; si ZeroCode échoue (clé refusée, serveur injoignable, délai dépassé), son message d'erreur s'affiche dans la conversation avec le rappel de l'endroit où régler la clé ; si ZEROCODE.EXE manque, le panneau le dit. Aucune clé n'est lue ni affichée par Vitrine Studio Code : il regarde seulement si <code>ZEROCODE.INI</code> en contient une.</li>
</ul>

Les réglages se trouvent aussi dans les paramètres utilisateur (CODEUSER.JSN) : <code>zerocode.chat1.name</code> à <code>zerocode.chat3.name</code>, <code>.provider</code>, <code>.model</code>, <code>.url</code>, <code>zerocode.mode</code> (<code>ask</code>, <code>agent</code> ou <code>chat</code>) et <code>zerocode.attachActiveFile</code>. ZeroCode reste facultatif : sans ZEROCODE.EXE, Vitrine Studio Code fonctionne comme avant.

Essais dans QEMU (CD en direct, ZeroCode réglé sur un <b>serveur d'essai compatible OpenAI</b> sur la machine hôte, qui répond en flux) : <code>CODE /TEST</code> réussit ses <b>222</b> essais (dont de nouveaux pour le clavardage : événements JSON, UTF-8, échappements, appels d'outils, listes de sessions et de modèles, mise en page des messages et des blocs de code) et <code>ZEROCODE /TEST</code> ses 21 essais ; la barre de menus tient en 640 × 480 avec Chat ; Ctrl+Alt+I ouvre le panneau ; demande avec BONJOUR.PAS joint, réponse affichée au fil de l'eau pendant que l'éditeur reste utilisable, titres, listes, code Pascal coloré, Copier puis Ctrl+V dans l'éditeur ; suite de la conversation (le serveur reçoit les messages précédents) ; défilement ; une réponse lente arrêtée par Échap (« Réponse interrompue. ») ; onglets OpenAI et Anthropic sans clé (message en rouge, puis l'erreur de ZeroCode après l'envoi) ; onglet OpenAI dirigé vers le serveur d'essai par son adresse (Paramètres du clavardage) ; historique et réouverture d'une conversation ; choix du service et du modèle (liste rendue par le serveur) ; agrandir, fermer et rouvrir le panneau ; séparateur déplacé à la souris. Pas essayé : les vrais services OpenAI et Anthropic (aucune clé dans la machine d'essai) et le mode Agent avec des modifications de fichiers.

<img width="640" height="480" alt="Vitrine Studio Code : panneau de clavardage, onglet ZeroCode" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CODE_CHAT.png" />
<img width="640" height="480" alt="Vitrine Studio Code : réponse en cours, Arrêter" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CODE_CHAT2.png" />

<table>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CODE_CHAT3.png" width="400" alt="Onglet OpenAI : bloc de code Pascal avec Copier"><br><i>Onglet OpenAI : bloc de code avec Copier</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CODE_CHAT4.png" width="400" alt="Onglet Anthropic sans clé d'API"><br><i>Onglet Anthropic sans clé d'API</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CODE_CHAT6.png" width="400" alt="Le menu Chat"><br><i>Le menu Chat</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CODE_CHAT5.png" width="400" alt="Paramètres du clavardage"><br><i>Paramètres du clavardage</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CODE_CHAT7.png" width="400" alt="Historique des conversations"><br><i>Historique des conversations</i></td>
		<td></td>
	</tr>
</table>

## Logo (APPS/LOGO.PAS)

Le dossier <b>Developer Kit</b> contient aussi <b>Logo</b> (LOGO.EXE, source [APPS/LOGO.PAS](https://github.com/gladir/OS2-0/blob/main/APPS/LOGO.PAS), un seul fichier ; icône d'une feuille blanche avec un carré rouge et une tortue verte) : le langage Logo et sa tortue graphique, porté pour le Presentation Manager à partir de LOGO.PAS du dépôt DEV-COOLS, avec les menus et l'apparence d'OS/2 Warp 3.

<ul>
<li><b>Fenêtre</b> : en haut à gauche l'éditeur du programme (coloration : primitives en bleu, POUR/FIN et procédures en rouge foncé, <code>:variables</code> en cyan, nombres en rose, commentaires en vert ; ligne en erreur sur fond jaune) ; en haut à droite la zone de dessin de la tortue (origine au centre, 16 couleurs du VGA, grille facultative, coordonnées sous la souris) ; dessous la sortie (ECRIS, erreurs en rouge avec la ligne : double clic pour y aller), la ligne de commande <code>?</code> (Entrée exécute, flèches : historique) et les boutons Exécuter, Arrêter, Effacer ; enfin la barre d'état (position, cap, crayon, ligne et colonne).</li>
<li><b>Menus</b> : Fichier (Nouveau, Ouvrir, Enregistrer, Enregistrer sous, Charger un dessin, Enregistrer le dessin en BMP, Quitter), Édition (Annuler, Couper, Copier, Coller, Effacer, Tout sélectionner), Exécuter (programme F5, ligne F8, Arrêter Échap, Effacer le dessin ou la sortie, Liste des procédures, Réinitialiser), Tortue (vitesse, montrer la tortue, grille, origine, couleurs du crayon et du fond, disposition), Exemples, Aide (Primitives F1, Utilisation, À propos).</li>
<li><b>Langage</b> : Logo classique en français et en anglais (AVANCE/AV/FD, RECULE, DROITE/TD, GAUCHE/TG, ORIGINE, FIXEXY, FIXECAP, LC/BC, GOMME, VE, CERCLE, ARC, REMPLIS, ETIQUETTE...) ; procédures <code>POUR nom :a ... FIN</code> (TO ... END) avec récursivité, LOCALE, RETOURNE et STOP ; REPETE (et COMPTEUR), TOUJOURS, SI / SISINON, TANTQUE, EXECUTE ; DONNE, CHOSE ; calcul (SOMME, RACINE, SIN, COS, HASARD...) ; mots et listes (PREMIER, SAUFPREMIER, PHRASE, MOT...) ; fichiers (CHARGE, SAUVE, BSAVE/BLOAD en BMP) ; ECRIS, LIS. Tous les mots de LOGO.PAS d'origine sont gardés, avec le même sens (<code>FOR I = 1 TO 10 DO ... OD</code>, <code>X = valeur</code>, PRINT, SETPOS...) et ses défauts sont corrigés (RECULE dessinait en noir, TOURNE-GAUCHE tournait à droite, FOR ignorait la valeur de départ, priorités des opérateurs).</li>
<li><b>Exécution sans gel du bureau</b> : le programme Logo tourne dans un fil séparé qui cède le processeur régulièrement ; le bouton Arrêter (ou Échap) interrompt une boucle infinie ; une récursivité trop profonde ou une division par zéro donnent un message d'erreur, pas un plantage.</li>
<li><b>Exemples</b> (menu Exemples, fichiers <code>C:\LOGO\*.LGO</code>) : Carré, Polygones, Étoiles, Spirale, Fleur, Maison, Flocon de von Koch, Arbre récursif, Cercles et couleurs, Triangle de Sierpinski, Fonctions et listes, Commandes de LOGO.PAS (original). Lancé sans fichier, Logo se place dans <code>C:\LOGO</code>.</li>
<li><b>Fichiers .LGO</b> : un double clic (ou Entrée) sur un <code>.LGO</code> dans un dossier de lecteur du bureau, dans l'Explorateur OS2-Zero (type « Programme Logo ») ou dans North Commander ouvre Logo et exécute le programme.</li>
</ul>

Ligne de commande : <code>LOGO [fichier.LGO]</code> (ouvre et exécute), <code>LOGO /E fichier.LGO</code> (ouvre sans exécuter), <code>LOGO /TEST fichier.LGO</code> (exécute sans fenêtre ; sortie, erreurs et résumé du dessin sur COM1), <code>LOGO /?</code>.

Essayé dans OS2-Zero (QEMU) : l'objet Logo du Developer Kit ; l'instruction <code>FCC 4 REPETE 36 [REPETE 4 [AV 80 TD 90] TD 10]</code> tapée dans la ligne de commande ; le menu Exemples (Flocon de von Koch, Fleur) exécuté par F5 ; Aide → Primitives ; une faute de frappe signalée avec sa ligne ; ARBRE.LGO ouvert par Entrée dans le dossier <code>C:\LOGO</code> du lecteur C.

<img width="640" height="480" alt="Logo : FLEUR.LGO exécuté" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/LOGO.png" />
<img width="640" height="480" alt="Logo : flocon de von Koch" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/LOGO_KOCH.png" />

<table>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DEVKIT_LOGO.png" width="400" alt="L'objet Logo dans le dossier Developer Kit"><br><i>L'objet Logo dans le dossier Developer Kit</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/LOGO_DOSSIER.png" width="400" alt="Les exemples .LGO dans C:\LOGO"><br><i>Les exemples .LGO dans C:\LOGO</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/LOGO_PRIMITIVES.png" width="400" alt="Aide : primitives"><br><i>Aide → Primitives</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/LOGO_ERREUR.png" width="400" alt="Erreur signalée avec sa ligne"><br><i>Erreur signalée avec sa ligne</i></td>
	</tr>
</table>

<b>Corrigé (nom de l'objet).</b> Le nom de l'objet Logo du Developer Kit reste « Logo » dans toutes les langues du bureau : la traduction du mot « Logo » de l'onglet du bureau (Logotyp, Логотип...) ne lui est plus appliquée. La table des textes traduits du bureau (TOOLS/MKSHELTX.PY), qui n'avait pas été régénérée en entier à cause de ce mot en double, l'est de nouveau.

## ZeroCode (APPS/ZEROCODE.PAS)

Le dossier <b>Developer Kit</b> contient aussi <b>ZeroCode</b> (ZEROCODE.EXE, source [APPS/ZEROCODE.PAS](https://github.com/gladir/OS2-0/blob/main/APPS/ZEROCODE.PAS), un seul fichier compilé par OS2PC ; icône d'un terminal noir à l'invite verte <code>&gt;_</code> avec une bulle de dialogue) : un <b>agent de programmation</b> dans l'esprit d'OpenCode. On lui écrit une demande (« Compile CALCUL.PAS et corrige les erreurs. ») ; le modèle de langage choisi répond en lisant les fichiers sources, en lançant des commandes et le compilateur, en modifiant les fichiers, jusqu'à ce que le travail soit fait. La fenêtre a les menus et l'apparence d'OS/2 Warp 3 et tient dans 640 × 480 en 16 couleurs.

<ul>
<li><b>Fenêtre</b> : en haut, le fournisseur et le modèle, et le dossier de travail ; à gauche, le panneau des sessions (Ctrl+B) ; au centre, la conversation (demandes, réponses du modèle avec les titres, le gras, le code et les listes du Markdown, appels d'outils en cyan avec leur résultat sous un filet, erreurs en rouge) ; en bas, la zone de saisie (Entrée envoie, Maj+Entrée va à la ligne) et les boutons Envoyer et Arrêter ; barre d'état (étape en cours, jetons lus et écrits).</li>
<li><b>Menus</b> : <b>Fichier</b> (Dossier de travail, Insérer un chemin de fichier, Quitter), <b>Edition</b> (Copier la dernière réponse, Copier toute la conversation, Coller dans le message, Effacer le message), <b>Session</b> (Nouvelle session Ctrl+N, Sessions Ctrl+K, Renommer, Supprimer, Exporter la conversation, Panneau des sessions Ctrl+B), <b>Modèle</b> (Fournisseur et modèle Ctrl+L, Télécharger un modèle local, Ouvrir un modèle GGUF, Décharger le modèle local, Informations sur le modèle), <b>Outils</b> (Demander avant d'agir, Lecture seule, Tout autoriser, Initialiser ZEROCODE.MD, Options, Journal), <b>Aide</b> (Utilisation F1, Ligne de commande, Protocole d'intégration, À propos).</li>
<li><b>Commandes de la zone de saisie</b>, comme dans OpenCode : <code>/nouveau</code>, <code>/sessions</code>, <code>/modele</code>, <code>/init</code> (le modèle écrit <code>ZEROCODE.MD</code>, les consignes du projet, relues au début de chaque session), <code>/dossier [chemin]</code>, <code>/aide</code>, <code>/quitter</code>.</li>
<li><b>Gestion des conversations</b> : chaque session est un fichier <code>C:\ZEROCODE\SESSIONS\Snnnnnnn.JSL</code> (une ligne JSON par message, appels d'outils compris), rouverte telle quelle ; titre tiré de la première demande, renommage, suppression, export en texte ; la session reprend là où elle s'était arrêtée, avec le même fournisseur ou un autre.</li>
<li><b>Outils du modèle</b> : <code>read</code> (lire un fichier, lignes numérotées, morceau par morceau), <code>list</code> (contenu d'un dossier), <code>glob</code> (fichiers selon un motif, <code>**</code> compris), <code>grep</code> (chercher un texte dans les fichiers), <code>edit</code> (remplacer un passage exact), <code>write</code> (écrire un fichier), <code>cmd</code> (une commande de CMD.EXE, sortie captée, code de retour, délai) et <code>compile</code> (OS2PC, ou le compilateur d'OS2-Zero qui va avec l'extension : CSC, CPPC, ADAC, MODULA2C, OBERONC, F77C, COBOLC, RUSTC ; les messages d'erreur reviennent au modèle). Un chemin relatif part du dossier de travail ; les sorties trop longues sont coupées avant d'être rendues au modèle.</li>
<li><b>Autorisations</b> : en mode « Demander avant d'agir » (par défaut), <code>edit</code>, <code>write</code>, <code>cmd</code> et <code>compile</code> ouvrent la boîte <b>Autorisation demandée</b>, qui montre la commande ou les lignes retirées (<code>-</code>) et ajoutées (<code>+</code>) : <b>Autoriser</b>, <b>Toujours</b> (pour cet outil, jusqu'à la fin de la session) ou <b>Refuser</b> (le modèle en est informé). « Lecture seule » ne permet que <code>read</code>, <code>list</code>, <code>glob</code>, <code>grep</code> ; « Tout autoriser » ne demande rien.</li>
<li><b>Sans ralentir le bureau</b> : tout le travail (réseau, attente de la réponse, outils, modèle local) se fait dans un fil séparé ; la fenêtre reste utilisable et le bouton Arrêter (ou Échap) interrompt la demande. Les commandes et le compilateur tournent dans une session plein écran cachée, pour que le bureau ne bascule pas en mode texte. Le modèle local tourne en classe de priorité « inactive » et rend la main toutes les 20 ms.</li>
</ul>

### Fournisseurs et modèles

La boîte <b>Modèle → Fournisseur et modèle</b> (Ctrl+L) choisit le fournisseur, le modèle (bouton <b>Lister</b> : les modèles que propose le service ; vide : le premier de cette liste), l'adresse et la clé d'API.

<table>
	<tr><th>Fournisseur</th><th>Interface</th><th>Clé</th></tr>
	<tr><td>Anthropic</td><td>API Messages (<code>/v1/messages</code>, en-têtes <code>x-api-key</code> et <code>anthropic-version</code>), réponse en flux SSE, outils natifs</td><td><code>ANTHROPIC_API_KEY</code> ou la boîte</td></tr>
	<tr><td>OpenAI</td><td>Chat Completions (<code>/v1/chat/completions</code>), flux SSE, <code>tools</code> / <code>tool_calls</code></td><td><code>OPENAI_API_KEY</code></td></tr>
	<tr><td>Google Gemini</td><td><code>streamGenerateContent?alt=sse</code>, <code>functionDeclarations</code> / <code>functionCall</code></td><td><code>GEMINI_API_KEY</code> ou <code>GOOGLE_API_KEY</code></td></tr>
	<tr><td>Compatible OpenAI</td><td>même format qu'OpenAI, à l'adresse choisie : Ollama, llama.cpp server, LM Studio, vLLM... sur une autre machine (par défaut <code>http://10.0.2.2:11434/v1</code>, l'hôte vu de QEMU) ; DeepSeek, Qwen, Llama, Mistral... servis de cette façon</td><td>facultative (<code>ZEROCODE_COMPAT_KEY</code>)</td></tr>
	<tr><td>Local (GGUF)</td><td>le moteur de l'<a href="Programmes-Outils-IA">Agent conversationnel</a> (LLAMA-CLI.PAS du dépôt VIE) dans ZEROCODE.EXE : Qwen2.5, Qwen2.5 Coder, DeepSeek, Llama 3.2, SmolLM2... ; les outils sont décrits au modèle au format Hermes (<code>&lt;tool_call&gt;</code>)</td><td>aucune</td></tr>
</table>

<b>Modèle → Télécharger un modèle local</b> propose des modèles GGUF de Hugging Face (SmolLM2, Qwen2.5 et Qwen2.5 Coder, Llama 3.2, DeepSeek Coder, DeepSeek R1 Distill), indique ceux qui sont trop gros pour la mémoire de la machine, liste les fichiers GGUF d'un dépôt (Q4_K_M conseillé) et les enregistre dans <code>C:\MODELES</code> (proxy HTTP et reprise comme l'Agent conversationnel). Les variables <code>HTTPS_PROXY</code>, <code>HTTP_PROXY</code> et <code>NO_PROXY</code> sont suivies (jamais pour une adresse locale ou privée).

<b>Clés d'API</b> : chacun saisit les siennes ; aucune clé n'est livrée. Une clé tapée dans la boîte est gardée sur ce poste dans <code>C:\ZEROCODE\ZEROCODE.INI</code>, masquée (ROT47 : ce n'est pas un chiffrement) ; elle n'est jamais écrite dans le journal, dans une session ni sur la sortie (la configuration renvoyée par le protocole dit seulement si une clé existe). Une clé donnée par <code>/CLE:</code> ou par le protocole ne sert que pour cette exécution et n'est pas enregistrée.

### Ligne de commande

<code>ZEROCODE</code> sans option ouvre la fenêtre ; lancé depuis une fenêtre de commandes, il se détache et rend l'invite. Le premier mot qui n'est pas une option est le dossier de travail. Les options s'écrivent <code>/NOM:valeur</code> ou <code>-NOM:valeur</code> ; <code>ZEROCODE /?</code> les rappelle.

<table>
	<tr><th>Option</th><th>Effet</th></tr>
	<tr><td><code>/P:"demande"</code></td><td>une demande sans fenêtre ; la réponse va sur la sortie standard (les mots qui suivent s'ajoutent à la demande)</td></tr>
	<tr><td><code>/FICHIER:f</code></td><td>demande lue dans un fichier (UTF-8 ou CP850)</td></tr>
	<tr><td><code>/FOURNISSEUR:nom</code></td><td><code>anthropic</code>, <code>openai</code>, <code>google</code>, <code>compat</code> ou <code>local</code></td></tr>
	<tr><td><code>/MODELE:nom</code></td><td>modèle, ou <code>fournisseur/modèle</code> comme dans OpenCode</td></tr>
	<tr><td><code>/CLE:clé</code>, <code>/URL:adresse</code></td><td>clé et adresse pour cette exécution (dans n'importe quel ordre avec <code>/FOURNISSEUR</code>)</td></tr>
	<tr><td><code>/GGUF:fichier</code>, <code>/CONTEXTE:n</code>, <code>/OUTILS:NON</code></td><td>modèle local, taille du contexte ; sans outils (invite courte, pour les très petits modèles)</td></tr>
	<tr><td><code>/MAXTOK:n</code>, <code>/TEMP:x</code>, <code>/ETAPES:n</code>, <code>/DELAI:s</code></td><td>jetons par réponse, température, nombre d'étapes (appels d'outils) par demande, délai d'une commande</td></tr>
	<tr><td><code>/DIR:dossier</code></td><td>dossier de travail</td></tr>
	<tr><td><code>/SESSION:id</code>, <code>/CONTINUER</code>, <code>/NOUVELLE</code></td><td>continuer une session (<code>DERNIERE</code> : la plus récente) ou en commencer une</td></tr>
	<tr><td><code>/OUI</code>, <code>/LECTURE</code>, <code>/DEMANDER</code></td><td>autorisations : tout, lecture seule, demander (sur la console : O, N ou T pour Toujours)</td></tr>
	<tr><td><code>/SORTIE:f</code>, <code>/UTF8</code>, <code>/JSON</code>, <code>/SILENCE</code></td><td>réponse dans un fichier, texte en UTF-8, événements en lignes JSON, texte de la réponse seulement</td></tr>
	<tr><td><code>/STDIO</code></td><td>protocole JSON sur l'entrée et la sortie standard</td></tr>
	<tr><td><code>/SERVEUR[:nom]</code></td><td>protocole JSON sur le tube nommé <code>\PIPE\ZEROCODE</code> (ou <code>\PIPE\nom</code>)</td></tr>
	<tr><td><code>/LISTE</code>, <code>/MODELES</code></td><td>sessions enregistrées ; modèles du fournisseur (avec <code>/JSON</code> : un événement <code>sessions</code> ou <code>models</code>)</td></tr>
	<tr><td><code>/SESSION:id /REJOUER</code></td><td>relit une session en événements JSON (historique du clavardage de Vitrine Studio Code)</td></tr>
	<tr><td><code>/TEST</code></td><td>21 essais internes sans réseau (JSON, UTF-8, les huit outils, compilation par OS2PC, flux et demandes des trois API)</td></tr>
	<tr><td><code>/TRACE</code>, <code>/VERSION</code>, <code>/?</code></td><td>déroulement (connexion, étapes) ; version ; aide</td></tr>
</table>

Exemple : <code>ZEROCODE C:\ZEROCODE /FOURNISSEUR:compat /URL:http://10.0.2.2:11434/v1 /MODELE:qwen2.5-coder /OUI /P:Compile BONJOUR.PAS puis lance-le.</code> Le code de retour vaut 0 si la demande a abouti, 1 en cas d'erreur.

### Intégration (Vitrine Studio Code et autres programmes)

ZeroCode n'est un prérequis pour aucun autre programme : un programme qui veut un agent dans son propre panneau de conversation lance <code>ZEROCODE /STDIO</code> (entrée et sortie redirigées) ou <code>DETACH ZEROCODE /SERVEUR</code> puis ouvre <code>\PIPE\ZEROCODE</code> avec <code>DosOpen</code>, et, s'il ne trouve pas ZEROCODE.EXE, s'en passe. Le dialogue se fait en lignes JSON (UTF-8, une par message) :

<ul>
<li><b>Demandes</b> : <code>{"type":"prompt","text":"...","session":"S0000001"}</code> ; <code>new</code> ; <code>sessions</code> ; <code>open</code> (<code>id</code>) ; <code>models</code> ; <code>config</code> (<code>provider</code>, <code>model</code>, <code>url</code>, <code>key</code>, <code>dir</code>, <code>permissions</code> <code>ask|read|all</code>, <code>max_tokens</code>) ; <code>permission</code> (<code>allow</code> : <code>true</code>, <code>false</code> ou <code>"always"</code>) ; <code>stop</code> ; <code>quit</code>.</li>
<li><b>Événements</b> : <code>ready</code> (version du protocole, fournisseur, modèle, dossier) ; <code>user</code> ; <code>text</code> (<code>delta</code> : le texte arrive au fil de l'eau) ; <code>tool_call</code> (<code>id</code>, <code>name</code>, <code>input</code>) ; <code>permission</code> (le programme hôte répond par une demande <code>permission</code>) ; <code>tool_result</code> (<code>output</code>, <code>error</code> : <code>true</code> ou <code>false</code>) ; <code>info</code> ; <code>error</code> ; <code>usage</code> (jetons) ; <code>done</code> (<code>session</code>, <code>title</code>, <code>stopped</code>, <code>ok</code>) ; <code>sessions</code>, <code>models</code>, <code>config</code>, <code>session</code> en réponse aux demandes du même nom.</li>
</ul>

Le menu Aide → Protocole d'intégration et le fichier <code>C:\ZEROCODE\REQUETE.JSL</code> (exemple : <code>ZEROCODE C:\ZEROCODE /STDIO &lt; C:\ZEROCODE\REQUETE.JSL</code>) le décrivent aussi. Vitrine Studio Code n'est pas modifié par ce changement : il pourra s'en servir de cette façon.

<b>Nouveau (menu Chat de Vitrine Studio Code).</b> Vitrine Studio Code se sert maintenant de ZeroCode pour son panneau de clavardage, en ligne de commande et en arrière-plan (voir [Vitrine Studio Code : menu Chat](#vitrine-studio-code--menu-chat-et-clavardage-avec-zerocode-nouveau)). Pour cela, ZeroCode reçoit de nouveaux paramètres :

<table>
	<tr><th>Option</th><th>Effet</th></tr>
	<tr><td><code>/LISTE /JSON</code></td><td>les sessions en un seul événement <code>{"type":"sessions","items":[{"id","title","updated"}...]}</code> (la plus récente d'abord)</td></tr>
	<tr><td><code>/MODELES /JSON</code></td><td>les modèles du fournisseur en un événement <code>{"type":"models","provider":...,"items":[...]}</code>, ou un événement <code>error</code> (code de retour 1)</td></tr>
	<tr><td><code>/SESSION:id /REJOUER</code></td><td>relit une session enregistrée : avec <code>/JSON</code>, <code>ready</code> puis les messages en événements <code>user</code>, <code>text</code>, <code>tool_call</code>, <code>tool_result</code>, puis <code>session</code> (alias <code>/REPLAY</code>)</td></tr>
</table>

Chaque demande du panneau est lancée ainsi : <code>ZEROCODE /FICHIER:demande /JSON [/FOURNISSEUR:f] [/MODELE:m] [/URL:u] /LECTURE|/OUI|/LECTURE /OUTILS:NON [/SESSION:id] /DIR:dossier</code>, sortie standard redirigée dans un fichier que Vitrine Studio Code lit au fur et à mesure. <code>ZEROCODE /?</code> rappelle les nouvelles options ; <code>ZEROCODE /TEST</code> réussit toujours ses 21 essais.

<b>Corrigé (téléchargement d'un modèle local).</b> Trois défauts empêchaient de télécharger un petit modèle (Modèle → Télécharger un modèle local, par exemple SmolLM2 135M Instruct, 100 Mo) puis de s'en servir :

<ul>
<li><b>SYS3175 TRAP 0010</b> (erreur de virgule flottante) sur un vrai processeur ou sous VirtualBox, au premier accès au réseau : l'initialisation du pilote réseau, chargé par le fil de travail de ZeroCode, faisait faute à cause des indicateurs x87 laissés en attente par ce fil. La correction est dans le noyau (voir [Initialisation des DLL et virgule flottante](Amorce-et-noyau#initialisation-des-dll-et-virgule-flottante-corrigé)).</li>
<li><b>Fenêtre figée pendant le téléchargement</b> : les fils d'un programme PM ne sont pas préemptés. Quand les données arrivaient sans arrêt, le fil du téléchargement ne rendait jamais la main ; la ligne d'état restait sur « Connexion à us.aws.cdn.hf.co... » pendant que le fichier se téléchargeait, et le bouton Arrêter restait sans effet. Le téléchargement rend maintenant la main toutes les 20 ms : la ligne d'état montre « Téléchargement : 9,4 Mo sur 100,5 Mo » et la barre de progression avance.</li>
<li><b>Premier message refusé</b> (« la conversation est trop longue pour le contexte du modèle (1638 jetons sur 2048) ») : quand la mémoire est comptée, le contexte d'un petit modèle est ramené à 2048 jetons, et les consignes et la description des outils en prennent déjà environ 1600. La place gardée pour la réponse (le tiers du contexte) ne tenait plus. Quand il n'y a plus d'anciens messages à omettre, la réponse est maintenant limitée à la place qui reste (256 jetons au moins) au lieu de refuser la demande.</li>
</ul>

Essai réel dans QEMU (512 Mo, carte e1000, réseau par un mandataire HTTPS) : liste des 23 fichiers GGUF de <code>bartowski/SmolLM2-135M-Instruct-GGUF</code>, téléchargement complet de <code>SmolLM2-135M-Instruct-Q4_K_M.gguf</code> (100,5 Mo, environ 6 minutes) avec la progression, enregistrement en <code>C:\MODELES\SMOLQ4KM.GGU</code> et passage au fournisseur Local (GGUF), puis chargement du modèle et lecture d'un premier message sans erreur. Sans KVM, QEMU calcule trop lentement pour attendre la réponse complète ; la faute TRAP 0010 elle-même ne se reproduit pas sous QEMU (voir la page du noyau).

<img width="640" height="480" alt="ZeroCode : téléchargement d'un modèle local, progression dans la ligne d'état" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ZEROCODE_TELECHARGE.png" />

<img width="640" height="480" alt="ZeroCode : modèle enregistré, le fournisseur devient Local (GGUF)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ZEROCODE_MODELE_OK.png" />

<img width="640" height="480" alt="ZeroCode : premier message au modèle local accepté (lecture de la conversation)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ZEROCODE_LOCAL.png" />

### Fichiers

<code>C:\ZEROCODE</code> (dossier de travail par défaut, copié par le CD et l'installation) contient les exemples <code>BONJOUR.PAS</code>, <code>CALCUL.PAS</code> (avec une erreur volontaire : <code>Carree(12)</code> au lieu de <code>Carre(12)</code>), <code>ZEROCODE.MD</code> (consignes d'exemple), <code>REQUETE.JSL</code> et <code>LISEZMOI.TXT</code> ; ZeroCode y crée <code>ZEROCODE.INI</code> (réglages), <code>SESSIONS\</code> (le journal de Outils → Journal reste en mémoire). Les modèles téléchargés vont dans <code>C:\MODELES</code>.

### Essais et limites

Ce qui a été essayé dans OS2-Zero (QEMU), et contre quoi :

<ul>
<li><code>ZEROCODE /TEST</code> : 21 essais sur 21 réussis (les outils sur de vrais fichiers, la compilation de BONJOUR.PAS par OS2PC puis son exécution, l'erreur de CALCUL.PAS signalée, l'analyse des flux SSE et la construction des demandes des trois API, l'appel d'outil gardé d'un tour à l'autre).</li>
<li>Les conversations complètes (fenêtre, ligne de commande <code>/P</code>, <code>/JSON</code>, <code>/STDIO</code> et tube nommé <code>/SERVEUR</code> avec un petit client) ont été faites contre un <b>faux serveur d'essai</b> tournant sur la machine hôte (10.0.2.2) qui imite les formats d'Anthropic, d'OpenAI et de Gemini et joue un scénario fixe : compiler CALCUL.PAS, lire l'erreur, lire le fichier, le corriger (boîte d'autorisation), recompiler, lancer le programme. Les captures ci-dessous en viennent. <b>Les services réels d'Anthropic, d'OpenAI et de Google n'ont pas été essayés</b> (pas d'accès depuis l'environnement d'essai) : les formats suivent leur documentation, mais un écart reste possible.</li>
<li>La liste des fichiers GGUF d'un dépôt a été lue sur le vrai site de Hugging Face (capture ci-dessous) ; le téléchargement complet d'un modèle de 100 Mo a été fait ensuite, avec la correction de la ligne d'état (voir « Corrigé (téléchargement d'un modèle local) » plus haut).</li>
<li>Modèle local : SmolLM2 135M, dans QEMU sans accélération, a lu la demande et répondu (<code>/OUTILS:NON /MAXTOK:6</code>) à <b>21 secondes par jeton</b>, soit 12 minutes pour une demande de 37 jetons et 6 jetons de réponse. Avec les outils (une invite système de plusieurs centaines de jetons) et un modèle capable de s'en servir (Qwen2.5 Coder 0.5B ou plus), il faut compter des heures dans QEMU : le mode local est honnête mais n'est utilisable que sur une machine réelle rapide ; pour travailler, il vaut mieux un serveur compatible OpenAI (Ollama, llama.cpp) sur une autre machine.</li>
</ul>

Autres limites : le TLS ne vérifie pas les certificats (comme l'Agent conversationnel) ; une clé enregistrée est seulement masquée ; CMD.EXE ne rend pas le code de retour d'une commande, ZeroCode le lit par <code>IF ERRORLEVEL 1</code> (il distingue 0 de « 1 ou plus ») ; un seul client à la fois sur le tube nommé ; les images et les pièces jointes ne sont pas envoyées au modèle.

<b>Défaut d'OS2PC contourné.</b> En <code>{$MODE OBJFPC}</code>, prendre l'adresse d'un caractère (<code>@S[i]</code>) d'un paramètre <code>Const</code> de type AnsiString rend la chaîne unique et décompte une référence de trop à la chaîne de l'appelant, qui peut alors être libérée trop tôt (noms d'outils abîmés, blocages). ZeroCode n'utilise jamais cette forme (fonction <code>SA</code> qui calcule l'adresse). De même, une expression faite seulement de constantes est réduite à une ShortString de 255 caractères au plus : les longues descriptions JSON passent par des variables.

<img width="640" height="480" alt="ZeroCode : CALCUL.PAS compilé, corrigé et lancé" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ZEROCODE.png" />
<img width="640" height="480" alt="ZeroCode : erreur de compilation rendue au modèle" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ZEROCODE_COMPIL.png" />

<table>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ZEROCODE_AUTORISATION.png" width="400" alt="Autorisation demandée avant de modifier un fichier"><br><i>Autorisation demandée avant de modifier un fichier</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ZEROCODE_LECTURE.png" width="400" alt="Outil read : le fichier lu par le modèle"><br><i>Outil read : le fichier lu par le modèle</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ZEROCODE_MODELE.png" width="400" alt="Fournisseur et modèle, bouton Lister"><br><i>Fournisseur et modèle (Lister)</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ZEROCODE_TELECHARGER.png" width="400" alt="Télécharger un modèle local (Hugging Face)"><br><i>Télécharger un modèle local (Hugging Face)</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ZEROCODE_ACCUEIL.png" width="400" alt="Accueil de ZeroCode"><br><i>Accueil</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ZEROCODE_AIDE.png" width="400" alt="Menu Aide"><br><i>Menu Aide</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DEVKIT_ZEROCODE.png" width="400" alt="L'objet ZeroCode dans le dossier Developer Kit"><br><i>L'objet ZeroCode dans le dossier Developer Kit</i></td>
		<td></td>
	</tr>
</table>

## Zero Turbo Pascal (TURBO)

Le dossier <b>Developer Kit</b> contient l'objet <b>Zero Turbo Pascal</b> (TURBO.EXE, source [TURBO.PAS](https://github.com/gladir/OS2-0/blob/main/TURBO.PAS), un seul fichier d'environ 13 000 lignes compilé par OS2PC ; icône d'un écran bleu avec sa barre de menus grise, son cadre double et une boîte au bouton vert) : un <b>environnement de développement intégré en mode texte</b> (80 × 25) qui reprend l'organisation, les menus, les boîtes de dialogue et les touches de l'EDI de Turbo Pascal 7, traduits en français, mais qui compile avec <b>OS2PC</b> au lieu du compilateur intégré de l'EDI d'origine. Il tourne dans une session OS/2 plein écran (<code>TURBO</code> depuis l'invite de commandes) ou dans une fenêtre OS/2 du bureau (l'objet du Developer Kit, ou <code>TURBO</code> dans une Fenêtre OS/2). C'est un programme OS/2 PE 32 bits : les lignes des fichiers sont dans le tas, sans la limite de 64 Ko ni le manque de mémoire de l'EDI d'origine sous DOS.

<code>TURBO [fichier...] [/TEST]</code> : chaque fichier s'ouvre dans sa fenêtre d'édition ; <code>/TEST</code> lance les essais automatiques (voir plus bas).

<ul>
<li><b>Écran</b> : barre de menus en haut, bureau, fenêtres numérotées (cadre double pour la fenêtre active, case de fermeture, case de zoom, numéro, ascenseurs, position ligne:colonne et étoile de modification), ligne d'état en bas (rappel des touches, cliquable à la souris ; aide de l'élément de menu choisi ; message d'erreur du compilateur en rouge). Écran et clavier par VIOCALLS et KBDCALLS (seules les cellules changées sont écrites) ; souris par MOUCALLS en plein écran, par la console de PMVIOP dans une fenêtre OS/2.</li>
<li><b>Menus</b> (mêmes éléments que l'EDI de Turbo Pascal 7) :
<ul>
<li><b>Fichier</b> : Nouveau, Ouvrir (F3), Enregistrer (F2), Enregistrer sous, Tout enregistrer, Changer de répertoire, Imprimer, Configuration de l'imprimante, Session OS/2 (CMD.EXE, <code>EXIT</code> pour revenir), Quitter (Alt+X), et les 5 derniers fichiers fermés ;</li>
<li><b>Édition</b> : Annuler (Alt+Retour arrière), Refaire, Couper (Maj+Suppr), Copier (Ctrl+Inser), Coller (Maj+Inser), Effacer (Ctrl+Suppr), Afficher le presse-papiers ;</li>
<li><b>Chercher</b> : Chercher, Remplacer, Chercher encore (Ctrl+L), Aller à la ligne, Dernière erreur du compilateur, Chercher l'erreur (adresse d'une erreur d'exécution → procédure, par la carte .MAP d'OS2PC), Chercher la procédure ;</li>
<li><b>Exécuter</b> : Exécuter (Ctrl+F9), Pas à pas (F8), Tracer (F7), Aller au curseur (F4), Réinitialiser le programme (Ctrl+F2), Paramètres ;</li>
<li><b>Compiler</b> : Compiler (Alt+F9), Make (F9), Build, Destination (Disque / Mémoire), Cible (OS/2 PE, OS/2 LX, MS-DOS 16 bits, Linux 32 bits, Linux 64 bits), Fichier principal, Effacer le fichier principal, Informations ;</li>
<li><b>Déboguer</b> : Points d'arrêt, Pile des appels (Ctrl+F3), Registres, Espions, Sortie, Écran utilisateur (Alt+F5), Évaluer/modifier (Ctrl+F4), Ajouter un espion (Ctrl+F7), Ajouter un point d'arrêt ;</li>
<li><b>Outils</b> : Messages, Aller au suivant (Alt+F8), Aller au précédent (Alt+F7), Grep (Maj+F2), puis les outils configurés (Maj+F3 à Maj+F10) ;</li>
<li><b>Options</b> : Compilateur, Mémoire, Éditeur de liens, Débogueur, Répertoires, Outils, Environnement (Préférences, Éditeur, Souris, Démarrage, Couleurs), Ouvrir, Enregistrer (TURBO.TP), Enregistrer sous ;</li>
<li><b>Fenêtre</b> : Mosaïque, Cascade, Tout fermer, Rafraîchir l'affichage, Taille/Déplacer (Ctrl+F5), Zoom (F5), Suivante (F6), Précédente (Maj+F6), Fermer (Alt+F3), Liste (Alt+0) ;</li>
<li><b>Aide</b> : Sommaire, Index (Maj+F1), Rubrique (Ctrl+F1), Aide précédente (Alt+F1), Utiliser l'aide, Fichiers d'aide, Directives de compilation, Mots réservés, Unités standard, Langage Pascal, Messages d'erreur, À propos (« Zero Turbo Pascal », EDI texte d'OS2-Zero, compilateur OS2PC).</li>
</ul></li>
<li><b>Éditeur</b> : touches de l'EDI de Turbo Pascal 7 (WordStar et CUA) : Ctrl+S/D/E/X, Ctrl+A/F et Ctrl+flèches (mot), Ctrl+R/C, Ctrl+W/Z, Ctrl+Pg.préc/Pg.suiv, Ctrl+T, Ctrl+Y, Ctrl+N, Ctrl+P, Ctrl+Q (S, D, E, X, R, C, B, K, P, Y, F, A, [, ], 0 à 9), blocs Ctrl+K (B, K, T, L, C, V, Y, H, R, W, I, U, P, 0 à 9), Maj+flèches, Ctrl+O I (retrait automatique), Ctrl+O T (tabulations). Coloration syntaxique Pascal (mots réservés, commentaires, chaînes, nombres, directives, assembleur), insertion ou refrappe, retrait automatique, blocs persistants ou non, annulation et rétablissement multiples, copie .BAK.</li>
<li><b>Recherche et remplacement</b> : casse, mot entier, expression régulière (<code>^ $ . * + ? [ ] [^ ] \</code>), sens, portée (tout ou bloc), origine (curseur ou toute la portée), demande avant chaque remplacement ou tout remplacer (<code>&amp;</code> = le texte trouvé).</li>
<li><b>Compilation par OS2PC</b> : comme l'EDI d'origine compile le texte de l'éditeur, le texte de la fenêtre est écrit dans un source temporaire (<code>TURBO$$$.PAS</code>) dont la première ligne reçoit les directives des boîtes Options → Compilateur et Mémoire ; OS2PC.EXE (à côté de TURBO.EXE, sinon <code>C:\OS2PC.EXE</code>) est lancé en arrière-plan avec <code>-PRG -v -w</code>, la cible, les symboles, la carte et les répertoires. La boîte <b>Compilation</b> montre le fichier principal, la ligne en cours (mémoire partagée <code>\SHAREMEM\OS2PC.PRG</code>, comme Pascal Developer), la mémoire libre et le résultat. Une erreur place le curseur sur sa ligne et sur l'identificateur en cause, la ligne en rouge, le message en rouge dans la ligne d'état ; tous les messages vont dans la fenêtre Messages. Make (F9) ne recompile que si le source a changé ; Build compile toujours ; les fichiers modifiés sont enregistrés avant (Options → Environnement → Préférences).</li>
<li><b>Exécuter</b> (Ctrl+F9) : compile si besoin, puis lance le programme dans la même session ; l'écran de l'EDI fait place à l'écran utilisateur, que l'on revoit par Alt+F5 ou dans la fenêtre Sortie. Un programme de Presentation Manager s'ouvre sur le bureau.</li>
<li><b>Déboguer</b> : OS2PC n'écrit pas d'informations de ligne ; Tracer (F7) et Pas à pas (F8) compilent avec la carte .MAP (<code>-GD</code>) et ouvrent le programme dans <a href="#os2-zero-debugger-appsos2dbgpas">OS2-Zero Debugger</a>, arrêté au début du programme ; Aller au curseur (F4) l'arrête à l'entrée de la procédure ou de la fonction du curseur (<code>/ARRET:NOM</code>). Évaluer/modifier et les Espions calculent les expressions constantes (entiers, réels, chaînes, <code>Ord</code>, <code>Chr</code>, <code>Sqrt</code>, <code>SizeOf</code>, <code>High</code>, constantes du source, format <code>,H</code>...) ; les points d'arrêt sont gardés et montrés en rouge (Ctrl+F8).</li>
<li><b>Outils → Grep</b> (Maj+F2) : la commande GREP (<code>-n -H -i $WORD *.PAS</code> par défaut, <code>$WORD</code> = mot sous le curseur) ; ses lignes vont dans la fenêtre Messages, Entrée ouvre le fichier à la ligne. Sans GREP.EXE, <a href="Programmes-Système#grep-pour-os2zero-appszgreppas">Grep pour OS2Zero</a> s'ouvre sur le bureau.</li>
<li><b>Aide intégrée</b>, navigable par liens comme celle de l'EDI d'origine : 111 rubriques (menus, touches de l'éditeur, compilation, débogage, options, mots réservés, directives, types, procédures et fonctions des unités System, Dos, Crt et Strings, messages d'erreur d'OS2PC et erreurs d'exécution) ; Tab et Maj+Tab choisissent un lien, Entrée le suit, Alt+F1 revient, Maj+F1 ouvre l'index (recherche par les premières lettres), Ctrl+F1 l'aide du mot sous le curseur, F1 l'aide de l'élément de menu ou de la boîte. Aide → Fichiers d'aide ouvre aussi PASCAL.INF dans VIEW.</li>
<li><b>Configuration</b> : <code>TURBO.TP</code> (texte <code>CLE=VALEUR</code> : options du compilateur, répertoires, outils, préférences, couleurs, fichiers récents) ; bureau <code>TURBO.DSK</code> (fenêtres ouvertes) si les préférences le demandent.</li>
</ul>

<b>Dans une fenêtre OS/2</b>, Presentation Manager garde ses touches du système (F10 n'en est plus : depuis la demande 148, il va à l'EDI, voir « Corrigé » ci-dessous ; Ctrl+F10, que rappelle la ligne d'état, ouvre aussi la barre de menus) : Alt+F9 (réduire ; Compiler par le menu ou par un clic sur la ligne d'état), Alt+F10 (agrandir), Alt+F5 (restaurer), Alt+F4 (fermer après confirmation, sans enregistrer : quitter plutôt par Alt+X), Maj+Inser et Ctrl+Inser (presse-papiers de PM). Les autres touches (Ctrl+F9, Ctrl+Pg.suiv, Maj+F1, Ctrl+flèches...) sont lues dans la file de touches de la console de PMVIOP (<code>WinConsoleReadKeyEvent</code>), qui garde l'état de Ctrl, Maj et Alt.

<b>Corrigé (demande 148) : F10 dans une fenêtre OS/2.</b> PMVIOP.DLL passe maintenant F10 (et Alt seul) au programme en mode texte de la fenêtre, comme dans une vraie fenêtre OS/2 ; le menu système de la fenêtre reste à la souris et à Alt+Espace (voir <a href="Presentation-Manager">Presentation Manager</a>). Dans Zero Turbo Pascal, F10 active donc la barre de menus de l'EDI aussi dans une fenêtre OS/2 (essayé dans QEMU : F10 dans une Fenêtre OS/2, la barre passe en mode menu, « Fichier » en surbrillance ; Échap puis Alt+X : retour à l'invite). La ligne d'état et l'aide de l'EDI parlent encore de Ctrl+F10, qui garde le même effet.

<img width="640" height="480" alt="Zero Turbo Pascal dans une fenêtre OS/2 : F10 active la barre de menus de l'EDI" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TURBO_F10.png" />

<b>Essais</b> : <code>TURBO /TEST</code> fait 61 essais sans fenêtre et écrit le résultat sur COM1 : éditeur (frappe, annulation, blocs, mots, lignes), recherche et expressions régulières, coloration, enregistrement, évaluateur, aide (111 rubriques, 280 liens valides), compilation par OS2PC d'un programme modifié dans l'éditeur et de sa sortie (<code>Somme=110</code>), Make, Grep, et position d'une erreur volontaire (ligne 4, colonne 8). Dans QEMU : <code>=== TURBO TEST : 61 reussi(s), 0 echec(s) ===</code>.

<b>Défaut relevé dans OS2-Zero Debugger</b> : <code>OS2DBG /ARRET:Main</code> échoue (« symbole introuvable : Main ») parce que le symbole <code>_TPF_Main</code> de la carte a la même adresse que le point d'entrée et que le tri des symboles écarte les adresses en double ; Zero Turbo Pascal lance donc OS2DBG sans <code>/ARRET</code> pour s'arrêter au début du programme (le point d'entrée). <code>/ARRET:</code> sur une procédure fonctionne.

<b>Corrigé</b> (demande 141) : ce défaut est corrigé dans OS2-Zero Debugger (voir sa section) : <code>OS2DBG /ARRET:Main</code> s'arrête maintenant au début du corps du programme. Zero Turbo Pascal continue de lancer OS2DBG sans <code>/ARRET</code> pour Main, ce qui revient au même puisque Main est le point d'entrée.

<img width="720" height="400" alt="Zero Turbo Pascal : deux fenêtres d'édition en mosaïque, coloration syntaxique" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TURBO.png" />

<table>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TURBO_MENU.png" width="400" alt="Le menu Compiler"><br><i>Le menu Compiler</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TURBO_COMPILE.png" width="400" alt="La boîte Compilation : compilation réussie par OS2PC"><br><i>La boîte Compilation : compilation réussie par OS2PC</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TURBO_ERREUR.png" width="400" alt="Une erreur de compilation : la ligne en rouge, le curseur sur l'identificateur, le message dans la ligne d'état"><br><i>Erreur de compilation : ligne en rouge, curseur sur l'identificateur, message dans la ligne d'état</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TURBO_MESSAGES.png" width="400" alt="La fenêtre Messages avec les messages d'OS2PC"><br><i>La fenêtre Messages avec les messages d'OS2PC</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TURBO_AIDE.png" width="400" alt="Aide sur WriteLn (Ctrl+F1) avec ses liens"><br><i>Aide sur WriteLn (Ctrl+F1) avec ses liens</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TURBO_GREP.png" width="400" alt="Outils, Grep : les lignes trouvées dans la fenêtre Messages"><br><i>Outils → Grep : les lignes trouvées dans la fenêtre Messages</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TURBO_FENETRE.png" width="400" alt="Zero Turbo Pascal dans une fenêtre OS/2, menu Exécuter"><br><i>Dans une fenêtre OS/2 : le menu Exécuter</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TURBO_DEBOGUER.png" width="400" alt="Aller au curseur (F4) : OS2-Zero Debugger arrêté à l'entrée de la fonction CARRE"><br><i>Aller au curseur (F4) : OS2-Zero Debugger arrêté à l'entrée de CARRE</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TURBO_DOSSIER.png" width="400" alt="L'objet Zero Turbo Pascal dans le dossier Developer Kit"><br><i>L'objet Zero Turbo Pascal dans le dossier Developer Kit</i></td>
		<td></td>

<b>Corrigé (demande 211).</b> <code>TURBO /?</code> (ou <code>-?</code>, <code>/H</code>, <code>/AIDE</code>, <code>/HELP</code>) tapé à l'invite de commandes affiche maintenant l'aide de la ligne de commande en texte et rend l'invite, sans ouvrir l'EDI : syntaxe <code>TURBO [fichier...] [/TEST] [/?]</code>, rôle de chaque option, bureau rouvert sans fichier (case Bureau de Options, Environnement, Préférences), configuration TURBO.TP, emplacement d'OS2PC.EXE, touches principales et exemples. Une option inconnue est refusée (<code>TURBO : option inconnue : /x (TURBO /? pour l'aide).</code>, code de retour 1) au lieu d'être ignorée. <code>HELP TURBO</code> donne la même aide. Essai (QEMU, invite de commandes plein écran) : <code>turbo /?</code> et <code>turbo /x</code>.

<img width="720" height="400" alt="TURBO /? dans une session OS/2 plein écran" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TURBO_LIGNECMD.png" />

<b>Nouveau (demande 238).</b> Compiler → Cible propose aussi <b>Linux 32 bits (-CLINUX32, ELF i386)</b> et <b>Linux 64 bits (-CLINUX64, ELF x86-64)</b>, comme <a href="#boréal-pascal-bppas">Boréal Pascal</a> : l'exécutable de Linux est écrit sans extension et Ctrl+F9 le fait exécuter par ELFRUN (essayé dans QEMU : <code>56LINUX.PAS</code> en Linux 32 bits, sortie dans l'écran utilisateur).

<img width="720" height="400" alt="Zero Turbo Pascal : Compiler, Cible, Linux 32 bits" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TURBO_CIBLE_LINUX.png" />

<b>Nouveau (demande 242).</b> Compiler → Cible propose aussi <b>macOS 64 bits (-CMACOS64, Mach-O)</b>, comme <a href="#boréal-pascal-bppas">Boréal Pascal</a> : l'exécutable Mach-O x86-64 est écrit sans extension et Ctrl+F9 le fait exécuter par <code>MACHORUN.EXE nom paramètres</code> (la couche macOS d'OS2-Zero, cherchée à côté de TURBO.EXE puis dans C:\ ; un message le dit si elle manque). La cible est gardée dans <code>TURBO.TP</code>, l'aide (rubrique Cible) la décrit, la boîte Information montre la taille du code et des données du Mach-O. <code>TURBO /TEST</code> compile un programme pour cette cible et vérifie l'en-tête Mach-O (<code>FEEDFACFh</code>, <code>CPU_TYPE_X86_64</code>, <code>MH_EXECUTE</code>) : 63 essais réussis, 0 échec dans QEMU.

<img width="640" height="480" alt="Zero Turbo Pascal : Compiler, Cible, macOS 64 bits" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TURBO_CIBLE_MACOS.png" />

<b>Corrigé (demande 249) : Zero Turbo Pascal (TURBO) dans une session SSH.</b> Lancé d'une session SSH (serveur SSH d'OS2-Zero, client MobaXterm, PuTTY ou OpenSSH), Zero Turbo Pascal (TURBO) n'affichait rien : son écran passe par VIOCALLS, que le terminal ne voyait pas. VIOCALLS signale maintenant chaque zone écrite au noyau (<code>KrnSesCtl</code> 31), qui la recopie sur le terminal en séquences ANSI et UTF-8, dans l'écran secondaire du terminal tant que le programme tourne ; à la sortie, l'écran d'avant revient. Les touches de fonction, F10 et Alt+X (quitter) passent (le noyau traduit <code>ESC</code> + lettre en Alt+lettre et les modificateurs xterm <code>ESC[1;3S</code>... en codes du BIOS). Essayé dans QEMU avec le client OpenSSH. Détails : [Serveur SSH](Serveurs#outils-réseau--serveur-ssh-appssshsrvpas) (à l'origine, écran de 80 × 25 et pas de souris ; voir le paragraphe suivant).

<b>Corrigé (demande 258) : Zero Turbo Pascal (TURBO) occupe toute la fenêtre du client SSH, et la souris passe.</b> L'écran de la session a maintenant la taille du terminal du client (de 80 × 25 à 160 × 64, <code>VioGetMode</code>) ; le programme lit ses colonnes et ses lignes au démarrage au lieu de supposer 80 colonnes. La souris du client (suivi xterm, séquences SGR) arrive par MOUCALLS : clics dans les menus, les fenêtres et les ascenseurs. Le « ≡ » du menu système (BP, TC) est envoyé comme U+2261 et l'invite revient à la bonne ligne à la sortie. Essayé dans QEMU à 132 × 50 (après agrandissement de la fenêtre du client) : TURBO occupe tout l'écran, un clic ouvre le menu Chercher. Détails : [Serveur SSH](Serveurs#outils-réseau--serveur-ssh-appssshsrvpas).

## Zero Turbo C++ (TC.PAS)

<b>Nouveau (demande 228).</b> Le dossier <b>Developer Kit</b> contient l'objet <b>Zero Turbo C++</b> (TC.EXE, source [TC.PAS](https://github.com/gladir/OS2-0/blob/main/TC.PAS), un seul fichier d'environ 14 700 lignes compilé par OS2PC, sans <code>{$I}</code> ; icône d'un écran bleu à cadre double avec deux croix jaunes « ++ » et la bande cyan de la fenêtre Messages) : un <b>environnement de développement intégré C/C++ en mode texte</b> (80 × 25) dans l'esprit de l'EDI de Turbo C++ 3.0, en français, qui compile avec <a href="#cppc-compilateur-c-cppcpas">CPPC</a> lancé avec l'option <code>--turbocpp</code>. Il tourne en session OS/2 plein écran (commande <code>TC</code>) ou dans une fenêtre OS/2 du bureau (objet du dossier Developer Kit). La charpente (éditeur, fenêtres, boîtes, souris, aide à liens) vient de <a href="#zero-turbo-pascal-turbo">Zero Turbo Pascal</a> ; menus, compilation, projets, options, évaluateur et aide sont ceux du C/C++. Tous les textes (menus, boîtes, aide, boîte À propos) sont propres à OS2-Zero : rien n'est repris du logiciel d'origine.

<code>TC [fichier...|projet.PRJ] [/TEST] [/?]</code> : chaque fichier s'ouvre dans sa fenêtre d'édition (<code>.CPP</code> est ajouté à un nom sans extension qui n'existe pas) ; un fichier <code>.PRJ</code> ouvre le projet ; <code>/?</code> (ou <code>/H</code>, <code>/AIDE</code>) affiche l'aide de la ligne de commande en texte sans ouvrir l'EDI ; <code>/TEST</code> lance les essais automatiques (résultats sur COM1). <code>HELP TC</code> (CMD.EXE) donne la même aide.

<ul>
<li><b>Menus</b> (barre « ≡ Fichier Éditer Chercher Exécuter Compiler Déboguer Projet Options Fenêtre Aide », celle de Turbo C++ 3.0) :
<ul>
<li><b>≡</b> : À propos, Effacer le bureau, Rafraîchir l'affichage, Grep (Maj+F2) et les programmes de transfert ;</li>
<li><b>Fichier</b> : Ouvrir (F3), Nouveau, Enregistrer (F2), Enregistrer sous, Tout enregistrer, Changer de répertoire, Imprimer, Invite de commandes OS/2, Quitter (Alt+X), derniers fichiers fermés ;</li>
<li><b>Éditer</b> : Annuler (Alt+Retour arrière), Refaire, Couper, Copier, Coller, Effacer, Copier l'exemple (de l'aide), Afficher le presse-papiers ;</li>
<li><b>Chercher</b> : Chercher, Remplacer, Chercher encore (Ctrl+L), Aller à la ligne, Erreur précédente (Alt+F7) et suivante (Alt+F8), Chercher la fonction ;</li>
<li><b>Exécuter</b> : Exécuter (Ctrl+F9), Réinitialiser le programme (Ctrl+F2), Aller au curseur (F4), Tracer (F7), Pas à pas (F8), Arguments ;</li>
<li><b>Compiler</b> : Compiler (Alt+F9), Make (F9), Lier, Build all, Informations, Retirer les messages ;</li>
<li><b>Déboguer</b> : Inspecter (Alt+F4), Évaluer/modifier (Ctrl+F4), Pile des appels (Ctrl+F3), Espions (ajouter Ctrl+F7, supprimer, modifier, tout retirer), Basculer le point d'arrêt (Ctrl+F8), Points d'arrêt ;</li>
<li><b>Projet</b> : Ouvrir un projet, Fermer le projet, Ajouter un élément (Inser), Supprimer l'élément (Suppr), Options locales, Fichiers inclus ;</li>
<li><b>Options</b> : Application (DOS standard, DOS avec recouvrements, Windows, DLL Windows, OS/2), Compilateur (Génération du code : modèle Tiny à Huge, contrôles, carte .MAP, macros ; Génération avancée : 8086 à 80386, convention C ou Pascal ; Code d'entrée/sortie ; Options C++ ; Optimisations ; Source : mots clés Borland C++, ANSI, UNIX V, Kernighan et Ritchie, commentaires imbriqués ; Messages ; Noms), Transfert, Make, Éditeur de liens (Paramètres, Bibliothèques), Bibliothécaire, Débogueur, Répertoires, Environnement (Préférences, Éditeur, Souris, Démarrage, Couleurs), Enregistrer, Ouvrir (<code>TCCONFIG.TC</code>, <code>*.TC</code>) ;</li>
<li><b>Fenêtre</b> : Taille/Déplacer (Ctrl+F5), Zoom (F5), Mosaïque, Cascade, Suivante (F6), Fermer (Alt+F3), Tout fermer, Messages, Sortie, Espions, Écran utilisateur (Alt+F5), Registres, Projet, Liste (Alt+0) ;</li>
<li><b>Aide</b> : Sommaire, Index (Maj+F1), Rubrique (Ctrl+F1), Aide précédente (Alt+F1), Utiliser l'aide, Mots réservés, Bibliothèque, Fichiers d'en-tête, Préprocesseur, Langage C++, Extensions Turbo C++, Messages d'erreur, À propos.</li>
</ul></li>
<li><b>Éditeur</b> : celui de Zero Turbo Pascal (touches WordStar et CUA, blocs Ctrl+K, marques, annulation multiple, recherche et remplacement avec expressions régulières, copie .BAK), avec la <b>coloration du C/C++</b> : mots réservés du C++ et de Turbo C++ (<code>near far huge cdecl pascal interrupt _cs</code>...), commentaires <code>/* */</code> sur plusieurs lignes et <code>//</code>, chaînes et caractères avec <code>\</code>, nombres (<code>0x</code>, octal, suffixes, <code>0FFh</code>), lignes du préprocesseur, pseudo-registres <code>_AX</code>...<code>_FLAGS</code> et blocs <code>asm</code>.</li>
<li><b>Compilation par CPPC</b> : CPPC.EXE (à côté de TC.EXE, sinon <code>C:\CPPC.EXE</code>, ou le chemin d'Options → Répertoires) est lancé en arrière-plan avec <code>--turbocpp /NOLOGO /PRG /T:DOS|WIN|OS2</code> et les options des boîtes (<code>/MODEL:</code>, <code>/CPU:</code>, <code>/OVERLAY</code>, <code>/PASCAL</code>, <code>/ANSIKW</code>, <code>/NESTED</code>, <code>/NOCHECKS</code>, <code>/NOWARN</code>, <code>/ERRLIMIT:</code>, <code>/STACK:</code>, <code>/MAP</code>, <code>/I:</code>, <code>/D:</code>). Le texte des fenêtres modifiées est écrit dans des copies temporaires <code>TC$$nn</code> du répertoire du source (les <code>#include "..."</code> relatifs restent valables), les messages sont ramenés aux vrais noms. La boîte <b>Compilation</b> suit CPPC par la mémoire partagée <code>\SHAREMEM\ZCPPC.PRG</code> (cible, étape, lignes, avertissements, erreurs, barre de progression ; Échap l'arrête). La première erreur place le curseur sur la ligne et s'affiche en rouge sur la ligne d'état ; toutes vont dans la fenêtre <b>Messages</b> (Entrée : aller à la ligne, F6 : fenêtre suivante). <b>Make</b> ne recompile que si un source (texte de l'éditeur ou date du fichier) ou les options ont changé ; <b>Build all</b> compile toujours ; <b>Lier</b> fait un Make (CPPC compile et lie en une passe). <b>Informations</b> : source, exécutable, cible, lignes, taille, modèle, durée, mémoire libre.</li>
<li><b>Cibles</b> (Options → Application) : <b>DOS</b> (exécutable MZ 8086, exécuté par la machine virtuelle DOS du noyau), <b>DOS avec recouvrements</b> (même code, macro <code>__OVERLAY__</code>), <b>Windows</b> (PE 32 bits console), <b>OS/2</b> (LX 32 bits). <b>DLL Windows</b> : NOM.DLL, PE 32 bits (depuis la demande 229, voir plus bas). Le même source se compile pour les trois cibles ; les macros de CPPC (<code>__MSDOS__</code>, <code>_Windows</code>, <code>__OS2__</code>, <code>__SMALL__</code>...) permettent de les distinguer (exemple <code>CIBLE.CPP</code>).</li>
<li><b>Extensions de Turbo C++ conservées</b> (option <code>--turbocpp</code> de CPPC) : mots réservés <code>near far huge cdecl pascal interrupt _cs _ds _es _ss _seg _export _loadds _saveregs _fastcall</code>, macros <code>__TURBOC__</code> et <code>__TCPLUSPLUS__</code> (0x0300), modèles de mémoire, commentaires imbriqués, nombres <code>0FFh</code> et <code>0101b</code>, en-têtes <code>conio.h dos.h bios.h mem.h alloc.h process.h</code> ; et, pour la <b>cible DOS</b>, l'accès direct aux registres du microprocesseur : <b>pseudo-registres</b> <code>_AX _BX _CX _DX _SI _DI _DS _ES _FLAGS _AL</code>...<code>_DH _CS _SS _SP _BP</code>, <code>geninterrupt(n)</code>, <b>assembleur en ligne</b> 8086 (<code>asm instruction</code> ou <code>asm { ... }</code>, sauts vers des étiquettes C comme dans Turbo C++), fonctions <code>interrupt</code> avec <code>getvect</code>/<code>setvect</code>, <code>MK_FP</code>, <code>peek</code>, <code>poke</code>, <code>inportb</code>, <code>outportb</code>, <code>int86</code>, <code>intdos</code>. Pour les cibles OS/2 et Windows (code 32 bits), pseudo-registres, <code>geninterrupt</code>, <code>asm</code> et <code>interrupt</code> donnent une erreur claire.</li>
<li><b>Exécuter</b> (Ctrl+F9) : compile si besoin, puis lance le programme dans la même session ; l'écran de l'EDI fait place à l'écran utilisateur, que l'on revoit par Alt+F5 ou dans la fenêtre Sortie ; la ligne d'état donne le code de retour.</li>
<li><b>Projets</b> (<code>.PRJ</code>, texte : une ligne <code>FICHIER|options</code> par source) : Make, Build all, Exécuter et le débogage compilent tous les sources du projet en un exécutable nommé comme le projet ; options locales ajoutées à la ligne de CPPC (<code>/X</code> : élément exclu) ; Fichiers inclus liste les <code>#include</code> d'un élément. Fenêtre <b>Projet</b> (nom, lignes, options locales ; Inser, Suppr, Entrée, double clic).</li>
<li><b>Débogage</b> : CPPC n'écrit pas de numéros de ligne ; Tracer (F7), Pas à pas (F8) et Aller au curseur (F4) compilent avec <code>/MAP</code> et ouvrent <a href="#zero-turbo-debugger-tdpas">Zero Turbo Debugger</a> (TD.EXE) dans la session, pour les cibles OS/2 et Windows. Pour la cible DOS il n'y a pas de débogueur, et l'EDI le dit. Points d'arrêt (repères gardés dans TC.DSK), espions, Inspecter et Évaluer calculent les expressions constantes du C (opérateurs et priorités du C, <code>0x</code>, octal, caractères, chaînes, conversions, <code>sizeof</code>, <code>#define</code>, <code>const</code> et <code>enum</code> du source, constantes des en-têtes, formats <code>,x ,c ,d</code>) ; une variable demande le débogueur.</li>
<li><b>Aide intégrée</b>, navigable par liens : 123 rubriques (menus, commandes, options, touches de l'éditeur, mots réservés, types, opérateurs, instructions, classes, extensions de Turbo C++, préprocesseur et macros prédéfinies, en-têtes et index des fonctions de la bibliothèque, messages de CPPC) ; Tab et Maj+Tab choisissent un lien, Entrée le suit, Alt+F1 revient, Maj+F1 ouvre l'index, Ctrl+F1 cherche le mot du curseur (<code>printf</code>, <code>while</code>, <code>_AX</code>, <code>geninterrupt</code>...).</li>
<li><b>Configuration</b> : <code>TCCONFIG.TC</code> (texte <code>CLE=VALEUR</code> : cible, options du compilateur, répertoires, transfert, préférences, éditeur, souris, couleurs, fichiers récents, projet), lu dans le répertoire courant puis dans celui de TC.EXE ; bureau <code>TC.DSK</code>. En quittant : configuration, bureau et projet enregistrés selon les préférences, copies temporaires effacées, souris libérée, écran d'origine rendu.</li>
<li><b>Ce qui est « sans effet »</b> : les réglages de Turbo C++ que CPPC ne peut pas suivre (optimisations, virgule flottante 8087/émulation, alignement, noms des segments, bibliothécaire, fichiers .LIB et .OBJ, tables virtuelles externes...) restent dans les boîtes, grisés, avec la mention « sans effet ». Les modèles de mémoire ne changent que les macros (le code DOS de CPPC a toujours des pointeurs longs) ; <code>int</code> fait 32 bits pour toutes les cibles, y compris DOS.</li>
<li><b>Exemples</b> dans <code>C:\TCPP</code> : BONJOUR.CPP (<code>iostream.h</code>), CIBLE.CPP (même source pour DOS, Windows et OS/2), REGISTRE.CPP (pseudo-registres, INT 21h et INT 10h, <code>asm</code>, <code>peek</code>), HORLOGE.CPP (fonction <code>interrupt</code> sur l'INT 1Ch, <code>getvect</code>/<code>setvect</code>), COULEURS.CPP (<code>conio.h</code>), et le projet DEMO.PRJ (FORMES.CPP, AIRES.CPP, AIRES.H).</li>
</ul>

Essais (QEMU) : <code>TC /TEST</code> donne 70 essais réussis sur 70 (73 sur 73 depuis la demande 229, avec la DLL Windows) (éditeur, recherche, coloration du C, évaluateur, liens de l'aide, compilations par CPPC pour OS/2, Windows et DOS, exécution et sortie comparée, Make à jour puis après modification, Grep, erreur volontaire placée à la bonne ligne et colonne dans Messages, pseudo-registres et <code>asm</code> acceptés pour DOS et refusés pour OS/2). À la main, dans une fenêtre OS/2 lancée du dossier Developer Kit : BONJOUR.CPP compilé et exécuté pour OS/2 puis pour Windows, une erreur volontaire (ligne d'état rouge et fenêtre Messages), REGISTRE.CPP refusé pour Windows, projet DEMO.PRJ (Make puis exécution), boîtes d'options, À propos, aide, Alt+X avec la question d'enregistrement. En plein écran : REGISTRE.CPP compilé pour DOS et exécuté (INT 21h, version de DOS, mode vidéo, boucle <code>asm</code>, <code>_AX</code> après <code>asm</code>, mémoire du BIOS), CIBLE.CPP pour DOS, OS/2 et Windows, <code>TC /?</code> et <code>HELP TC</code>.

<table>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TC_DOSSIER.png" width="400" alt="Zero Turbo C++ dans le dossier Developer Kit"><br><i>L'objet Zero Turbo C++ du dossier Developer Kit</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TC_FENETRE.png" width="400" alt="Zero Turbo C++ dans une fenêtre OS/2 avec BONJOUR.CPP"><br><i>Dans une fenêtre OS/2 : BONJOUR.CPP</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TC_ECRAN.png" width="400" alt="Zero Turbo C++ en plein écran avec REGISTRE.CPP"><br><i>Plein écran : REGISTRE.CPP (pseudo-registres et asm)</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TC_DOS.png" width="400" alt="Écran utilisateur : REGISTRE.CPP exécuté pour DOS"><br><i>REGISTRE.CPP compilé pour DOS et exécuté (Alt+F5)</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TC_MENU.png" width="400" alt="Menu Compiler"><br><i>Menu Compiler</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TC_CIBLES.png" width="400" alt="CIBLE.CPP exécuté pour DOS, OS/2 et Windows"><br><i>Le même CIBLE.CPP pour DOS, OS/2 et Windows</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TC_APPLICATION.png" width="400" alt="Options, Application : choix de la cible"><br><i>Options → Application : la cible</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TC_OPTIONS.png" width="400" alt="Options, Compilateur, Génération du code"><br><i>Options → Compilateur → Génération du code</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TC_COMPILATION.png" width="400" alt="Boîte Compilation pour la cible Windows"><br><i>Boîte Compilation (cible Windows)</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TC_SORTIE.png" width="400" alt="Écran utilisateur après Ctrl+F9"><br><i>Écran utilisateur après Ctrl+F9</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TC_ERREUR.png" width="400" alt="Erreur de compilation sur la ligne d'état"><br><i>Erreur : curseur sur la ligne, message en rouge</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TC_MESSAGES.png" width="400" alt="Fenêtre Messages"><br><i>Fenêtre Messages</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TC_REFUS.png" width="400" alt="asm refusé pour la cible Windows"><br><i>asm refusé pour la cible Windows</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TC_INFO.png" width="400" alt="Compiler, Informations"><br><i>Compiler → Informations</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TC_PROJET.png" width="400" alt="Fenêtre Projet de DEMO.PRJ"><br><i>Projet DEMO.PRJ</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TC_AIDE.png" width="400" alt="Aide : extensions de Turbo C++"><br><i>Aide : extensions de Turbo C++</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TC_APROPOS.png" width="400" alt="Boîte À propos de Zero Turbo C++"><br><i>À propos</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TC_LIGNECMD.png" width="400" alt="TC /? dans une session OS/2 plein écran"><br><i>TC /? (aide de la ligne de commande)</i></td>
	</tr>
</table>

<b>Nouveau (demande 229) : la cible DLL Windows fonctionne.</b> Options → Application → <b>DLL Windows (PE Win32, /DLL)</b> compile <code>NOM.DLL</code> par <code>CPPC --turbocpp /T:WIN /DLL</code> (même quand la sortie est « en mémoire » : la DLL va à côté du source, où le programme qui l'appelle la trouve) : fonctions exportées par <code>_export</code> (<code>int far pascal _export Carre(int x)</code>) ou <code>__declspec(dllexport)</code>, ou par un fichier <code>.DEF</code> du projet ; <code>DllMain</code> est facultatif (<code>&lt;windows.h&gt;</code>). Exécuter (Ctrl+F9) compile la DLL si besoin puis explique qu'elle ne s'exécute pas seule. Le programme client (cible Windows) nomme la DLL par <code>#pragma comment(lib, "NOM")</code> ou par <code>NOM.DLL</code> dans son projet ; au chargement, le noyau cherche la DLL dans le répertoire du programme, puis dans <code>LIBPATH</code>, et recharge une DLL recompilée depuis. Exemples dans <code>C:\TCPP</code> : <code>MADLL.CPP</code> (la DLL : <code>_export</code>, <code>pascal</code>, <code>double</code>, chaîne modifiée, <code>DllMain</code>), <code>MADLL.DEF</code> et le projet <code>MADLL.PRJ</code>, <code>UTILDLL.CPP</code> (le programme qui l'appelle). Nouvelle rubrique d'aide « DLL Windows » ; la boîte Options → Application, l'aide de la cible et l'en-tête de TC.PAS ne disent plus « refusée ». <code>TC /TEST</code> compile aussi une DLL et un client qui l'appelle : 73 essais réussis sur 73 dans QEMU.

<table>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TC_DLL_APP.png" width="400" alt="Options, Application : DLL Windows"><br><i>Options → Application : DLL Windows</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TC_DLL.png" width="400" alt="Make (F9) de MADLL.CPP, cible DLL Windows"><br><i>Make (F9) : MADLL.DLL</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TC_DLL_INFO.png" width="400" alt="Ctrl+F9 sur une DLL : message"><br><i>Ctrl+F9 sur une DLL</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TC_DLL_SORTIE.png" width="400" alt="UTILDLL.EXE appelle MADLL.DLL (écran utilisateur)"><br><i>UTILDLL.CPP (cible Windows) appelle MADLL.DLL, recompilée</i></td>
	</tr>
</table>

<b>Nouveau (demande 237) : cibles Linux 32 bits et Linux 64 bits.</b> Options → Application propose <b>Linux 32 bits (ELF i386, /T:LINUX32)</b> et <b>Linux 64 bits (ELF x86-64, /T:LINUX64)</b> : TC compile par <code>CPPC --turbocpp /T:LINUX32</code> ou <code>/T:LINUX64</code> un programme <b>sans extension</b> (<code>LINUX.CPP</code> → <code>LINUX</code>), lié statiquement, qui tourne aussi sur un vrai Linux. Exécuter (Ctrl+F9) le lance sous OS2-Zero par la couche Linux ELFRUN ; sa sortie est sur l'écran utilisateur (Fenêtre → Écran utilisateur ; dans une Fenêtre OS/2, Alt+F5 est pris par PM). Pas de débogueur pour ces cibles (comme pour DOS). L'aide a une rubrique <b>Programmes Linux</b> (modèle de données, macros <code>__linux__</code>, <code>__i386__</code>, <code>__x86_64__</code>, limites : voir <a href="#cppc-compilateur-c-cppcpas">CPPC</a>). Exemples : <code>C:\TCPP\LINUX.CPP</code> (taille de <code>long</code>, STL, <code>getenv</code>) et <code>C:\TCPP\LINUXARG.CPP</code> (arguments et fichiers, code de sortie = nombre de lignes) ; <code>CIBLE.CPP</code> reconnaît aussi les deux cibles. <code>TC /TEST</code> compile et exécute le programme d'essai pour chacune des deux cibles Linux : 77 essais réussis dans QEMU.

<table>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TC_LINUX_APP.png" width="400" alt="Options, Application : Linux 64 bits"><br><i>Options → Application : Linux 64 bits</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TC_LINUX_ECRAN.png" width="400" alt="Écran utilisateur : LINUX.CPP exécuté par Ctrl+F9 en 64 puis en 32 bits"><br><i>Ctrl+F9 de LINUX.CPP : Linux 64 bits, puis Linux 32 bits</i></td>
	</tr>
</table>

<b>Nouveau (demande 241) : cible macOS 64 bits.</b> Options → Application propose <b>macOS 64 bits (Mach-O x86-64, /T:MACOS64)</b> : TC compile par <code>CPPC --turbocpp /T:MACOS64</code> un programme <b>sans extension</b>, en mode console (format et limites : voir <a href="#cppc-compilateur-c-cppcpas">CPPC</a>). Exécuter (Ctrl+F9) le lance par <code>MACHORUN programme paramètres</code> (MACHORUN.EXE cherché à côté de TC.EXE, puis dans C:\), ce qui marche que le noyau connaisse ou non le format Mach-O ; sans MACHORUN, TC le dit dans la boîte d'erreur. Pas de débogueur pour cette cible (comme pour Linux et DOS). L'aide a une rubrique <b>Programmes macOS</b>. Exemple <code>C:\TCPP\MACOS.CPP</code> ; <code>CIBLE.CPP</code> reconnaît aussi macOS (<code>__APPLE__</code>). <code>TC /TEST</code> compile le programme d'essai pour macOS et vérifie la signature Mach-O 64 bits (FEEDFACFh) du fichier ; il l'exécute par MACHORUN.EXE quand il est présent : 79 essais réussis dans QEMU (MACHORUN absent de cette version ; avec un faux MACHORUN, l'essai montre qu'il est appelé avec le nom du programme).

<table>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TC_MACOS_APP.png" width="400" alt="Options, Application : macOS 64 bits"><br><i>Options → Application : macOS 64 bits</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TC_MACOS_COMPIL.png" width="400" alt="Compilation de MACOS.CPP pour macOS 64 bits"><br><i>Alt+F9 : MACOS.CPP compilé pour macOS 64 bits</i></td>
	</tr>
</table>

<b>Nouveau (demande 240) : MACHORUN sur le CD.</b> Avec la couche macOS <a href="Compatibilité-et-virtualisation#programmes-macos-mach-o-64-bits-x86-64-et-arm64--couche-machorun-nouveau">MACHORUN.EXE</a> livrée, <code>TC /TEST</code> exécute vraiment le programme compilé pour macOS : <b>80 essais réussis, 0 échec</b> dans QEMU (« Executer le programme macOS (MACHORUN) »).

<b>Corrigé (demande 249) : Zero Turbo C++ (TC) dans une session SSH.</b> Lancé d'une session SSH (serveur SSH d'OS2-Zero, client MobaXterm, PuTTY ou OpenSSH), Zero Turbo C++ (TC) n'affichait rien : son écran passe par VIOCALLS, que le terminal ne voyait pas. VIOCALLS signale maintenant chaque zone écrite au noyau (<code>KrnSesCtl</code> 31), qui la recopie sur le terminal en séquences ANSI et UTF-8, dans l'écran secondaire du terminal tant que le programme tourne ; à la sortie, l'écran d'avant revient. Les touches de fonction, F10 et Alt+X (quitter) passent (le noyau traduit <code>ESC</code> + lettre en Alt+lettre et les modificateurs xterm <code>ESC[1;3S</code>... en codes du BIOS). Essayé dans QEMU avec le client OpenSSH. Détails : [Serveur SSH](Serveurs#outils-réseau--serveur-ssh-appssshsrvpas) (à l'origine, écran de 80 × 25 et pas de souris ; voir le paragraphe suivant).

<b>Corrigé (demande 258) : Zero Turbo C++ (TC) occupe toute la fenêtre du client SSH, et la souris passe.</b> L'écran de la session a maintenant la taille du terminal du client (de 80 × 25 à 160 × 64, <code>VioGetMode</code>) ; le programme lit ses colonnes et ses lignes au démarrage au lieu de supposer 80 colonnes. La souris du client (suivi xterm, séquences SGR) arrive par MOUCALLS : clics dans les menus, les fenêtres et les ascenseurs. Le « ≡ » du menu système (BP, TC) est envoyé comme U+2261 et l'invite revient à la bonne ligne à la sortie. Essayé dans QEMU à 100 × 30 : TC occupe tout l'écran, un clic sur « ≡ » ouvre le menu système. Détails : [Serveur SSH](Serveurs#outils-réseau--serveur-ssh-appssshsrvpas).

## Boréal Pascal (BP.PAS)

Le dossier <b>Developer Kit</b> contient l'objet <b>Boréal Pascal</b> (BP.EXE, source [BP.PAS](https://github.com/gladir/OS2-0/blob/main/BP.PAS), un seul fichier d'environ 19 000 lignes compilé par OS2PC ; icône d'un écran bleu à la barre de menus grise, avec la fenêtre cyan du navigateur et son arbre d'héritage) : un <b>environnement de développement intégré en mode texte</b> (80 × 25) à la façon de BP.EXE, l'EDI de Borland Pascal 7, traduit en français, qui compile avec <b>OS2PC</b>. Il reprend tout ce que fait <a href="#zero-turbo-pascal-turbo">Zero Turbo Pascal</a> (d'où il est dérivé) et y ajoute ce que BP.EXE avait de plus que l'EDI de Turbo Pascal 7 : surtout le <b>navigateur d'objets</b> (ObjectBrowser), avec la référence croisée complète de chaque identificateur, mais aussi le menu système, les cibles mode réel / mode protégé / Windows, la compilation des programmes à unités, l'ouverture du fichier sous le curseur et les navigateurs gardés dans le bureau. Il tourne dans une session OS/2 plein écran (<code>BP</code> depuis l'invite de commandes) ou dans une fenêtre OS/2 du bureau (l'objet du Developer Kit). Version 7.0 ; la boîte À propos est verte, comme celle de l'EDI d'origine, avec son propre texte.

<code>BP [fichier...] [/TEST] [/NAVTEST:fichier [/TRACE[:NOM]]]</code> : chaque fichier s'ouvre dans sa fenêtre d'édition ; <code>/TEST</code> lance les essais automatiques ; <code>/NAVTEST:fichier</code> analyse un projet comme le navigateur et écrit le nombre de fichiers, de lignes, de symboles et de références sur COM1 (<code>/TRACE</code> y ajoute les modules et les inclusions lus, <code>/TRACE:NOM</code> chaque ligne des fichiers dont le nom commence par NOM).

<ul>
<li><b>Barre de menus</b> (onze titres en 80 colonnes) : <b>≡</b> (menu système, Alt+Espace en plein écran : À propos, Rafraîchir l'affichage, Effacer le bureau, Grep et les outils), <b>Fichier</b>, <b>Éditer</b>, <b>Chercher</b>, <b>Exécuter</b>, <b>Compiler</b>, <b>Déboguer</b>, <b>Outils</b>, <b>Options</b>, <b>Fenêtre</b>, <b>Aide</b> ; Alt+lettre ouvre chaque menu (Alt+S et Alt+W aussi, comme à l'origine).</li>
<li><b>Fenêtres numérotées</b> : zoom (F5), mosaïque, cascade, taille et déplacement au clavier (Ctrl+F5) et à la souris, suivante (F6), liste (Alt+0) ; 64 fenêtres et 64 fichiers ouverts au plus (32 dans Zero Turbo Pascal).</li>
<li><b>Éditeur</b> de Zero Turbo Pascal (coloration syntaxique, blocs, marques, chercher et remplacer avec expressions régulières, annulation multiple, presse-papiers) ; <b>Ctrl+Entrée</b> ouvre le fichier sous le curseur : un nom de fichier, l'inclusion <code>{$I ...}</code> de la ligne, ou le source d'une unité nommée dans un Uses. Le menu local (Alt+F10, bouton droit) ajoute Parcourir le symbole, Déclaration dans ce fichier et Ouvrir le fichier au curseur.</li>
<li><b>Compiler → Cible</b> : OS/2 PE 32 bits (<code>-COS2</code>, défaut), OS/2 LX (<code>-COS2LX</code>), MS-DOS mode réel (<code>-CD</code>, voir ci-dessous), MS-DOS mode protégé (<code>-CP</code>, avec le symbole DPMI comme dans l'EDI d'origine), Windows 3.0 (<code>-CW</code>), Win32 (<code>-CW32</code>), Linux 32 bits (<code>-CLINUX32</code>), Linux 64 bits (<code>-CLINUX64</code>, demande 238, voir plus bas) et macOS 64 bits (<code>-CMACOS64</code>, demande 242, voir plus bas). Fichier principal, Destination, Make (F9), Build, Informations (avec la taille de l'analyse du navigateur). <b>Cible MS-DOS mode réel</b> : le moteur DOS 16 bits d'OS2PC (programmes de Borland Pascal 7 à unités, objets OMF par <code>{$L}</code>, Overlay, Interrupt, BASM, option <code>--dosroot=</code> ; voir [Construction](Construction)) n'existe que dans l'OS2PC hôte, construit par Free Pascal ; OS2PC.EXE d'OS2-Zero ne le contient pas. Boréal Pascal ne fait donc pas semblant : la boîte Cible indique « OS2PC hôte », la choisir l'explique, et Compiler, Make ou Build sur cette cible mettent l'explication dans la fenêtre Messages et une boîte d'erreur, sans lancer OS2PC. Le navigateur, lui, suit les symboles de cette cible (<code>MSDOS</code>, sans <code>WIN32</code>). Les cibles réelles dans OS2-Zero sont OS/2 PE et OS/2 LX.</li>
<li><b>Programmes à unités</b> : OS2PC ne compile pas les unités d'un projet à partir de leur source (seulement ses unités standard System, Crt, Dos, Strings...). Boréal Pascal les réunit donc dans le source temporaire <code>BP$$$.PAS</code>, comme un Make de l'EDI d'origine compilait chaque unité : il trouve chaque unité du projet (NOM.PAS dans le répertoire du programme ou de l'unité qui l'utilise, dans les répertoires des unités et des inclusions, ou <code>Uses NOM In 'chemin'</code> ; le texte de l'éditeur si le fichier est ouvert), les place après celles qu'elles utilisent (toutes les interfaces, puis toutes les implémentations), efface les en-têtes <code>Unit</code>, <code>Interface</code>, <code>Implementation</code> et les <code>Uses</code> (par des espaces, les colonnes ne bougent pas), ajoute <code>Forward</code> aux routines de l'interface, fait de chaque partie d'initialisation une procédure appelée au début du programme (et de <code>Finalization</code> une procédure appelée à la fin), enlève le préfixe d'un nom qualifié par une unité (<code>Formes.NbFormes</code>), suit la compilation conditionnelle (y compris les <code>{$DEFINE}</code> des fichiers inclus) et donne leur chemin complet aux inclusions. Une table relie chaque ligne du source réuni à son fichier : une erreur dans une unité s'affiche sur la bonne ligne de l'unité, dans sa fenêtre. Make recompile aussi quand une unité a changé. Limite : deux unités qui déclarent chacune un identificateur privé de même nom donnent une erreur de déclaration double.</li>
<li><b>Outils</b> (menu Outils et menu ≡) : Grep (Maj+F2), Assembleur MASM (<code>MASM.EXE $EDNAME $CAP</code>, Maj+F3), Zero Turbo Debugger (<code>TD.EXE $EXENAME</code>, Maj+F4), et ceux d'Options → Outils. Il n'y a pas de profileur dans OS2-Zero : l'outil de profilage de Borland Pascal n'a pas d'équivalent.</li>
<li><b>Déboguer</b>, <b>Exécuter</b>, <b>Messages</b> cliquables, Espions, Évaluer/modifier, Pile des appels, Registres, Points d'arrêt, écran utilisateur (Alt+F5) : comme dans Zero Turbo Pascal.</li>
<li><b>Configuration</b> <code>BP.TP</code> (avec les options du navigateur) et bureau <code>BP.DSK</code> (fenêtres d'édition, points d'arrêt, espions et <b>navigateurs ouverts</b>, rouverts après une nouvelle analyse) ; aide intégrée (F1, Ctrl+F1, Maj+F1, rubriques du navigateur et du menu système).</li>
</ul>

<b>Corrigé (demande 249) : Boréal Pascal (BP) dans une session SSH.</b> Lancé d'une session SSH (serveur SSH d'OS2-Zero, client MobaXterm, PuTTY ou OpenSSH), Boréal Pascal (BP) n'affichait rien : son écran passe par VIOCALLS, que le terminal ne voyait pas. VIOCALLS signale maintenant chaque zone écrite au noyau (<code>KrnSesCtl</code> 31), qui la recopie sur le terminal en séquences ANSI et UTF-8, dans l'écran secondaire du terminal tant que le programme tourne ; à la sortie, l'écran d'avant revient. Les touches de fonction, F10 (menus), Échap et Alt+X (quitter) passent (le noyau traduit <code>ESC</code> + lettre en Alt+lettre et les modificateurs xterm <code>ESC[1;3S</code>... en codes du BIOS). Essayé dans QEMU avec le client OpenSSH. Détails : [Serveur SSH](Serveurs#outils-réseau--serveur-ssh-appssshsrvpas) (à l'origine, écran de 80 × 25 et pas de souris ; voir le paragraphe suivant).

<b>Corrigé (demande 258) : Boréal Pascal (BP) occupe toute la fenêtre du client SSH, et la souris passe.</b> L'écran de la session a maintenant la taille du terminal du client (de 80 × 25 à 160 × 64, <code>VioGetMode</code>) ; le programme lit ses colonnes et ses lignes au démarrage au lieu de supposer 80 colonnes. La souris du client (suivi xterm, séquences SGR) arrive par MOUCALLS : clics dans les menus, les fenêtres et les ascenseurs. Le « ≡ » du menu système (BP, TC) est envoyé comme U+2261 et l'invite revient à la bonne ligne à la sortie. Essayé dans QEMU à 120 × 40 : BP occupe tout l'écran, « ≡ » paraît, un clic sur « Fichier » ouvre le menu. Détails : [Serveur SSH](Serveurs#outils-réseau--serveur-ssh-appssshsrvpas).

### Le navigateur d'objets

Comme l'ObjectBrowser de Borland Pascal, le navigateur parcourt les unités, les objets et les symboles du projet pendant que l'on modifie son source, avec la <b>référence croisée complète</b> de chaque identificateur. Les informations ne viennent pas d'un compilateur : un <b>analyseur Pascal écrit dans BP.PAS</b> (parties 18 et 19 du source) lit le fichier principal (Compiler → Fichier principal, sinon le fichier de la fenêtre active ; un fichier déjà analysé, unité ou inclusion, garde le programme comme fichier principal), suit ses Uses, ses inclusions <code>$I</code> et sa compilation conditionnelle avec les symboles de la cible (les mêmes qu'OS2PC : <code>OS2PC</code>, <code>WIN32</code>, <code>MSDOS</code>, <code>VER70</code>, <code>DPMI</code> en mode protégé...), et note chaque déclaration (constantes, types, enregistrements, objets et classes avec leur ancêtre, variables, champs, paramètres, procédures, fonctions, méthodes, étiquettes, propriétés) et chaque occurrence de chaque identificateur, résolue par la portée (routine, méthode et champs de son objet, <code>With</code>, unité, unités utilisées, System). Le texte de l'éditeur est pris quand le fichier est ouvert ; l'analyse est refaite dès qu'un fichier a changé.

<ul>
<li><b>Chercher → Objets</b> : l'arbre de l'héritage de tous les objets et classes (chaque descendant sous son ancêtre).</li>
<li><b>Chercher → Unités</b> : le programme et toutes ses unités (standard, ou source introuvable).</li>
<li><b>Chercher → Globaux</b> : tous les symboles globaux, triés (programme, interfaces des unités, symboles des unités standard que le projet utilise).</li>
<li><b>Chercher → Symbole...</b> : un nom (<code>Compteur</code>), qualifié par son unité (<code>Formes.NbFormes</code>) ou par son objet (<code>TCercle.Aire</code>) ; une liste départage les homonymes. Dans l'éditeur : menu local → Parcourir le symbole, ou Ctrl+bouton droit (Options → Environnement → Souris → Parcourir le symbole).</li>
<li><b>Fenêtre d'un symbole</b> : sa déclaration (genre, nom qualifié, type ou en-tête, fichier et ligne) et trois volets : <b>Portée</b> (membres d'un objet ou d'un enregistrement, avec les membres hérités si l'option le demande ; interface puis implémentation d'une unité ; paramètres et variables locales d'une routine), <b>Héritage</b> (ancêtres et descendants) ou <b>Dépendances</b> (« Utilise » et « Utilisé par » d'une unité), <b>Références</b> (chaque occurrence, triée par fichier et ligne, avec le texte de la ligne ; <code>décl</code> = déclaration, <code>impl</code> = corps d'une routine).</li>
<li><b>Touches</b> : Entrée parcourt la ligne (sur une référence : va au source), Ctrl+Entrée va au source, Espace suit le source (le navigateur reste devant), Tab et Maj+Tab changent de volet, Retour arrière revient au navigateur précédent (Chercher → Navigateur précédent), la frappe d'un nom va au premier qui commence ainsi, Alt+F10 ou le bouton droit ouvre le menu local, Échap ferme ; double clic : parcourir, clic sur un onglet : ce volet.</li>
<li><b>Options → Navigateur</b> : symboles montrés (étiquettes, constantes, types, variables, procédures et fonctions, membres hérités), sous-navigation (nouveau navigateur ou remplacer le navigateur), volet préféré (portée ou références), noms qualifiés, tri, suivre le source dans les références, fermer le navigateur en allant au source. Gardées dans BP.TP.</li>
<li><b>Gros projets</b> : les tables sont faites de blocs de 8192 éléments dans le tas, les noms sont mis en commun, les lignes des références sont relues à la demande (petit cache) ; une boîte montre la progression. Le projet MonsterBook de l'auteur (MB.PAS et ses unités, en Borland Pascal 7) : 262 fichiers, 212 983 lignes, 38 140 symboles, 294 281 références, 160 modules dans la fenêtre Unités et 8 156 symboles globaux, analysés en 21 secondes dans QEMU (mesure de <code>BP /NAVTEST:C:\MB\MB.PAS</code>).</li>
</ul>

<b>Essais</b> : <code>BP /TEST</code> fait 88 essais sans fenêtre et écrit le résultat sur COM1 (dans QEMU : 88 réussis, 0 échec) : ceux de Zero Turbo Pascal (éditeur, recherche, évaluateur, aide, compilation et exécution par OS2PC, Grep, position d'une erreur), puis un programme à unité écrit par l'essai (unité <code>BptForm</code> : objets <code>TForme</code>, <code>TCercle</code>, <code>TCarre</code>, une constante privée, une partie d'initialisation ; programme <code>BptDess</code>) : compilation par la réunion des unités, exécution (sortie attendue), erreur placée dans l'unité sur la bonne ligne ; le navigateur : analyse, arbre des objets, unités, portée interface et implémentation de l'unité, dépendances, globaux, portée et héritage de <code>TCercle</code>, références de <code>Compteur</code> dans les deux fichiers et saut au source, symbole sous le curseur ; l'enregistrement et la relecture des navigateurs dans le bureau ; et le refus expliqué de la cible <code>-CD</code>. <code>BP /NAVTEST:C:\MB\MB.PAS</code> mesure l'analyse de MonsterBook (chiffres ci-dessus).

<b>Corrigé pendant la mise au point</b> : l'analyse de MonsterBook arrêtait BP.EXE (SYS3175, TRAP 0006) : la pile de 256 Ko donnée par le noyau ne suffisait pas aux appels récursifs de l'analyseur et débordait sur les variables globales. BP.PAS demande maintenant 4 Mo (<code>{$M 4194304}</code>). La directive n'agissait pas au début, car OS2PC lit une directive même dans un commentaire : deux commentaires de TURBO.PAS repris dans BP.PAS contenaient <code>{$M pile,tasmin,tasmax}</code> (qui remettait la pile à 1 Mo, donc 256 Ko dans le noyau) et <code>{$R+,I-,...}</code> ; ils sont réécrits sans accolades.

<b>Limites</b> : le navigateur ne lit pas les unités compilées (.TPU) : une unité sans source est montrée « source introuvable », ses symboles restent non résolus ; les symboles des unités standard d'OS2PC sont déclarés par une liste dans BP.PAS (sans leur en-tête complet). La réunion des unités ne sait pas renommer deux identificateurs privés de même nom dans deux unités. MonsterBook lui-même est un programme MS-DOS 16 bits (assembleur, Overlay, interruptions) : on l'analyse et on le parcourt, mais il ne se compile pas dans OS2-Zero (cible <code>-CD</code>, OS2PC hôte seulement).

<img width="720" height="400" alt="Boréal Pascal : le programme DESSIN.PAS dans l'éditeur, barre de menus avec le menu système" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BP_ECRAN.png" />

<table>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BP_DOSSIER.png" width="400" alt="L'objet Boréal Pascal dans le dossier Developer Kit"><br><i>L'objet Boréal Pascal du dossier Developer Kit</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BP_APROPOS.png" width="400" alt="La boîte À propos, verte"><br><i>La boîte À propos (menu ≡)</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BP_SYSTEME.png" width="400" alt="Le menu système"><br><i>Le menu système (Alt+Espace)</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BP_CHERCHER.png" width="400" alt="Le menu Chercher et les commandes du navigateur"><br><i>Chercher : Objets, Unités, Globaux, Symbole...</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BP_OBJETS.png" width="400" alt="Arbre de l'héritage des objets"><br><i>Chercher, Objets : l'arbre de l'héritage</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BP_SYMBOLE.png" width="400" alt="Portée de TCercle avec les membres hérités"><br><i>TCercle : volet Portée (membres hérités compris)</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BP_HERITAGE.png" width="400" alt="Volet Héritage de TCercle"><br><i>TCercle : volet Héritage</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BP_REFERENCES.png" width="400" alt="Références de Formes.NbFormes dans deux fichiers"><br><i>Formes.NbFormes : références dans les deux fichiers</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BP_UNITES.png" width="400" alt="Le programme et ses unités"><br><i>Chercher, Unités</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BP_OPTNAV.png" width="400" alt="Options du navigateur"><br><i>Options, Navigateur</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BP_COMPILATION.png" width="400" alt="Make d'un programme à deux unités par OS2PC"><br><i>Make (F9) d'un programme à deux unités</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BP_MESSAGES.png" width="400" alt="Fenêtre Messages : unités réunies pour OS2PC"><br><i>Messages : les unités réunies pour OS2PC</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BP_CIBLE.png" width="400" alt="Compiler, Cible"><br><i>Compiler, Cible</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BP_OUTILS.png" width="400" alt="Menu Outils : Grep, MASM, Zero Turbo Debugger"><br><i>Outils : Messages, Grep, MASM, Zero Turbo Debugger</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BP_MB_UNITES.png" width="400" alt="MonsterBook : 160 modules"><br><i>MonsterBook : 212 983 lignes, 38 140 symboles, 294 281 références</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BP_MB_GLOBAUX.png" width="400" alt="MonsterBook : 8156 symboles globaux"><br><i>MonsterBook : Chercher, Globaux</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BP_MB_REFERENCES.png" width="400" alt="MonsterBook : références de la procédure About"><br><i>MonsterBook : références de About</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BP_CIBLE_CD.png" width="400" alt="Cible MS-DOS mode réel : explication dans la fenêtre Messages"><br><i>Cible -CD : OS2PC hôte seulement, expliqué dans Messages</i></td>
	</tr>
</table>

<b>Corrigé (demande 211).</b> <code>BP /?</code> (ou <code>-?</code>, <code>/H</code>, <code>/AIDE</code>, <code>/HELP</code>) affiche maintenant l'aide de la ligne de commande en texte, sans ouvrir l'EDI : syntaxe <code>BP [fichier...] [/TEST] [/NAVTEST:fichier [/TRACE[:NOM]]] [/?]</code>, rôle de chaque option, bureau rouvert avec ses navigateurs, configuration BP.TP, emplacement d'OS2PC.EXE, menus du navigateur d'objets et exemples ; l'aide tient dans un écran de 25 lignes. Une option inconnue est refusée (<code>BP : option inconnue : /zz (BP /? pour l'aide).</code>, code de retour 1) ; <code>/TEST</code>, <code>/NAVTEST:</code> et <code>/TRACE[:NOM]</code> sont acceptées comme avant. BP entre aussi dans la liste des commandes externes de <code>HELP</code> (CMD.EXE) et <code>HELP BP</code> donne la même aide. Essai (QEMU, invite de commandes plein écran) : <code>bp /?</code>, <code>bp /zz</code>, <code>bp /navtest:nul /trace:XX /qq</code> (seul <code>/qq</code> est refusé) et <code>help bp</code>.

<img width="720" height="400" alt="BP /? dans une session OS/2 plein écran" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BP_LIGNECMD.png" />

<b>Nouveau (demande 238) : cibles Linux 32 et 64 bits.</b> Compiler → Cible propose deux genres de programmes de plus : <b>Linux 32 bits (-CLINUX32, ELF i386)</b> et <b>Linux 64 bits (-CLINUX64, ELF x86-64)</b>. OS2PC produit alors un exécutable de Linux lié statiquement (voir <a href="Construction#os2pc--cibles-linux-32-et-64-bits-nouveau-demande-238">OS2PC : cibles Linux 32 et 64 bits</a>), écrit <b>sans extension</b> à côté du source (<code>C:\PASCAL\56LINUX</code>), comme sous Linux. <b>Ctrl+F9</b> le lance comme les autres programmes : le noyau reconnaît l'en-tête ELF et le fait exécuter par <a href="Compatibilité-et-virtualisation#programmes-linux-elf--couche-elfrun-nouveau">ELFRUN</a> dans la session de Boréal Pascal ; l'écran utilisateur (Alt+F5) garde sa sortie et la ligne d'état son code de retour. Un programme Crt (<code>57LNXCRT.PAS</code>) se pilote au clavier : ELFRUN lit chaque touche en mode caractère et rend les touches spéciales en séquences d'échappement, que l'unité Crt du programme retraduit en codes du PC. Le navigateur d'objets suit les symboles de ces cibles (<code>LINUX</code>, <code>UNIX</code>, <code>LINUX32</code> ou <code>LINUX64</code>, pas <code>MSDOS</code>). La boîte Informations montre la taille du code et des données de l'ELF ; la cible est gardée dans <code>BP.TP</code>. Le même choix est dans <a href="#zero-turbo-pascal-turbo">Zero Turbo Pascal</a>. <code>BP /TEST</code> ajoute six essais (compilation, en-tête ELF de classe 1 ou 2 et exécution par ELFRUN, pour chaque cible) : 94 essais réussis, 0 échec dans QEMU.

<table>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BP_CIBLE_LINUX.png" width="400" alt="Compiler, Cible : Linux 64 bits choisi"><br><i>Compiler, Cible : Linux 64 bits</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BP_LINUX_ECRAN.png" width="400" alt="Écran utilisateur : 56LINUX exécuté par Ctrl+F9"><br><i>Ctrl+F9 : 56LINUX (ELF x86-64) exécuté par ELFRUN</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BP_LINUX_CRT.png" width="400" alt="57LNXCRT : unité Crt d'un programme Linux, étoile déplacée aux flèches"><br><i>57LNXCRT : Crt (séquences ANSI) et touches spéciales</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BP_LINUX_FIN.png" width="400" alt="Retour dans Boréal Pascal : programme terminé, code de retour 0"><br><i>Retour à l'EDI : « 57LNXCRT terminé (code de retour 0) »</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BP_LINUX_INFO.png" width="400" alt="Compiler, Informations : cible Linux 64 bits, taille du code et des données"><br><i>Compiler, Informations : cible Linux 64 bits</i></td>
		<td></td>
	</tr>
</table>

<b>Nouveau (demande 242) : cible macOS 64 bits.</b> Compiler → Cible propose un neuvième genre de programme : <b>macOS 64 bits (-CMACOS64, Mach-O x86-64)</b>. OS2PC produit alors un exécutable Mach-O 64 bits de macOS en mode console (voir <a href="Construction#os2pc--cible-macos-64-bits-nouveau-demande-242">OS2PC : cible macOS 64 bits</a>), écrit <b>sans extension</b> à côté du source (<code>C:\PASCAL\58MACOS</code>), comme sous macOS. Le noyau de la version de la demande 242 ne reconnaissait pas le format Mach-O (il le reconnaît depuis la demande 240) : <b>Ctrl+F9</b> lance donc explicitement <code>MACHORUN.EXE nom paramètres</code> (la couche macOS d'OS2-Zero, cherchée à côté de BP.EXE puis dans C:\), ce qui marchera aussi quand le noyau saura la lancer seul ; l'écran utilisateur (Alt+F5) garde la sortie. Si MACHORUN.EXE manque, une boîte d'erreur le dit au lieu d'essayer de lancer le fichier. Le navigateur d'objets suit les symboles de cette cible (<code>DARWIN</code>, <code>MACOS</code>, <code>MACOS64</code>, <code>UNIX</code>, <code>CPUX86_64</code>, sans <code>LINUX</code> ni <code>MSDOS</code>). La boîte Informations montre la taille du code et des données du Mach-O ; la cible est gardée dans <code>BP.TP</code> (<code>Target=8</code>) ; l'aide (rubrique Cible) la décrit. <code>BP /TEST</code> ajoute trois essais (compilation sans extension, argument <code>-CMACOS64</code>, en-tête Mach-O <code>FEEDFACFh</code>/<code>CPU_TYPE_X86_64</code>/<code>MH_EXECUTE</code>) et un quatrième, l'exécution par MACHORUN avec la sortie attendue, quand MACHORUN.EXE est présent : <b>97 essais réussis, 0 échec</b> dans QEMU, <b>109</b> avec les essais de Télécharger des projets (demande 239) une fois les deux fusionnés (MACHORUN.EXE n'étant pas sur le CD de cette version, l'exécution a été notée « non essayée »). Le même choix est dans <a href="#zero-turbo-pascal-turbo">Zero Turbo Pascal</a> et dans <a href="#pascal-developer--choix-de-la-cible-nouveau-demande-243">Pascal Developer</a>.

<table>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BP_CIBLE_MACOS.png" width="400" alt="Compiler, Cible : macOS 64 bits choisi"><br><i>Compiler, Cible : macOS 64 bits</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BP_MACOS_INFO.png" width="400" alt="Compiler, Informations : cible macOS 64 bits, taille du code et des données"><br><i>Compiler, Informations : 58MACOS compilé pour macOS</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BP_MACOS_MACHORUN.png" width="400" alt="Ctrl+F9 : MACHORUN.EXE introuvable sur ce CD"><br><i>Ctrl+F9 sans MACHORUN.EXE : message clair</i></td>
		<td></td>
	</tr>
</table>

<b>Nouveau (demande 240) : MACHORUN sur le CD.</b> La couche macOS <a href="Compatibilité-et-virtualisation#programmes-macos-mach-o-64-bits-x86-64-et-arm64--couche-machorun-nouveau">MACHORUN.EXE</a> est maintenant livrée et le noyau lance tout seul un fichier Mach-O. Essai dans QEMU : <code>BP D:\58MACOS.PAS</code>, Compiler → Cible → macOS 64 bits, <b>Ctrl+F9</b> : « 58MACOS terminé (code de retour 0) », et l'écran utilisateur (Déboguer → Écran utilisateur) montre la sortie du programme Mach-O exécuté par MACHORUN. <code>BP /TEST</code> fait maintenant aussi l'essai d'exécution par MACHORUN : <b>111 essais réussis, 0 échec</b> (dont « Cible macOS 64 bits : exécution (MACHORUN) »).

<img width="640" height="480" alt="Boréal Pascal : 58MACOS compilé pour macOS et exécuté par MACHORUN (écran utilisateur)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/MACHO_BP.png" />

### Télécharger des projets (nouveau, demande 239)

<b>Nouveau (demande 239).</b> Le menu <b>Fichier</b> a une commande de plus, <b>Télécharger des projets...</b> (mnémonique L), entre <b>Tout enregistrer</b> et <b>Changer de répertoire...</b>, séparée des deux par une barre horizontale. Elle copie sur le disque des <b>projets externes</b> (dépôts de sources) pour les ouvrir et les compiler dans Boréal Pascal.

<ul>
<li><b>La boîte</b> montre la liste des projets (nom, répertoire de destination, état : <i>Téléchargé</i>, <i>Incomplet</i>, <i>Présent</i> pour un répertoire déjà rempli, <i>Non téléchargé</i>) et, sous la liste, l'adresse du dépôt, la destination et l'état détaillé (date, nombre de fichiers, début de l'empreinte du commit). Boutons <b>Télécharger</b> (aussi Entrée ou double clic sur la liste), <b>Ajouter...</b>, <b>Modifier...</b>, <b>Supprimer</b>, <b>Fermer</b> et <b>Aide</b> (rubrique « Télécharger des projets »).</li>
<li><b>MonsterBook</b> est prédéfini : dépôt <code>https://github.com/gladir/MonsterBook</code>, copié dans <b><code>C:\SOURCE\CHANTAL\</code></b> (le lecteur du système). Il est toujours en tête de la liste ; on ne peut ni le modifier ni le supprimer.</li>
<li><b>Corail</b> est aussi prédéfini (demande 239B) : dépôt <code>https://github.com/gladir/corail</code>, copié dans <b><code>C:\SOURCE\CORAIL\</code></b>. Il vient juste après le MonsterBook ; on ne peut ni le modifier ni le supprimer non plus.</li>
<li><b>Ajouter...</b> demande le nom du projet, l'adresse du dépôt (<code>https://github.com/propriétaire/dépôt</code>, ou une adresse <code>.zip</code>, ou un autre dépôt Git) et une branche (vide : la branche par défaut). Un projet ajouté va dans <b><code>C:\SOURCE\&lt;nom du projet&gt;\</code></b>. Le nom devient un nom de répertoire valable : lettres, chiffres, <code>-</code>, <code>_</code> et <code>.</code> sont gardés, les accents retirés, les espaces et les autres caractères remplacés par un seul <code>_</code> (« Mon projet: v2* » → <code>Mon_projet_v2</code>), 32 caractères au plus ; un nom de périphérique (<code>CON</code>, <code>PRN</code>, <code>AUX</code>, <code>NUL</code>, <code>COM1</code>, <code>LPT1</code>...) reçoit un <code>_</code> de plus, un nom vide devient <code>PROJET</code>, et <code>CHANTAL</code> reste réservé au MonsterBook. Si le système de fichiers refuse le nom long (FAT sans noms longs), le projet va dans un nom court de 8 lettres (<code>PROJETLO</code>), et la boîte le dit. Deux projets ne peuvent pas avoir le même nom ni le même répertoire.</li>
<li><b>Le téléchargement</b> d'un dépôt GitHub (ou d'une adresse <code>.zip</code>) se fait dans Boréal Pascal même : il demande l'archive <code>…/archive/HEAD.zip</code> (ou <code>refs/heads/branche.zip</code>) en HTTPS par TCPIP32.DLL et TLS32.DLL (chargées seulement à ce moment-là : sans le composant Réseau, un message le dit), suit les redirections vers <code>codeload.github.com</code>, et <b>décompresse l'archive au fil de la réception</b> (méthodes stockée et Deflate, contrôle CRC-32 de chaque fichier), sans la garder sur le disque. Le répertoire de tête de l'archive est retiré, les noms UTF-8 accentués passent en page de code 850, un chemin absolu ou avec <code>..</code> est refusé. Une fenêtre montre la progression : projet, serveur, destination, barre (un bloc qui avance, GitHub ne donnant pas la taille ; pourcentage estimé d'après le téléchargement précédent), octets reçus et débit, nombre de fichiers écrits et fichier en cours. <b>Échap</b> (ou Ctrl+C) propose d'interrompre ; les fichiers déjà écrits restent et le projet est marqué <i>Incomplet</i>. L'empreinte du commit (commentaire de l'archive GitHub) est gardée. Un autre dépôt (adresse <code>git://</code>, <code>file:</code> ou dépôt Git qui n'est pas sur GitHub) est copié par <code>GIT.EXE clone</code> (ou <code>pull</code> si le répertoire est déjà un dépôt), sur l'écran utilisateur.</li>
<li><b>Répertoire déjà rempli</b> : Boréal Pascal propose de le <b>mettre à jour</b> ; les fichiers du dépôt remplacent ceux du répertoire, les autres sont gardés. <b>Erreurs</b> : réseau absent (carte, DHCP), dépôt ou branche introuvable (404), tunnel refusé par le mandataire, disque plein, fichier non écrit (50 échecs de suite arrêtent le téléchargement) : chacune a son message, et un répertoire créé pour un téléchargement qui n'a écrit aucun fichier est retiré.</li>
<li><b>Mandataire</b> : la variable <code>HTTPS_PROXY</code> (ou <code>HTTP_PROXY</code>), sous la forme <code>hôte:port</code>, fait passer la connexion par un tunnel <code>CONNECT</code>.</li>
<li>Les projets ajoutés et l'état de chaque projet sont gardés d'une session à l'autre dans <b><code>BPPROJET.LST</code></b>, à côté de <code>BP.EXE</code> (format INI : une section par projet, clefs <code>Adresse</code>, <code>Branche</code>, <code>Repertoire</code>, <code>Etat</code>, <code>Empreinte</code>, <code>Date</code>, <code>Taille</code>, <code>Fichiers</code>). Supprimer un projet le retire de la liste sans effacer ses fichiers.</li>
</ul>

<b>Limites.</b> Le certificat du serveur n'est pas vérifié (TLS32.DLL ne le fait pas, comme pour les autres programmes réseau d'OS2-Zero). Les archives ZIP64 et les fichiers chiffrés sont refusés. Sur le CD en direct, <code>C:</code> est un disque virtuel de 128 fichiers : le MonsterBook (2 184 fichiers, 62,6 Mo) demande OS2-Zero installé sur le disque dur.

<b>Essais dans QEMU</b> (OS2-Zero installé sur un disque HPFS de 600 Mo, carte E1000, accès à Internet par le mandataire <code>HTTPS_PROXY</code>) : le MonsterBook est téléchargé en entier dans <code>C:\SOURCE\CHANTAL\</code> — <b>2 184 fichiers, 62,6 Mo, commit <code>e7e409c7e06f</code></b>, en un peu moins de 4 minutes à environ 280 Ko/s ; <code>DIR C:\SOURCE\CHANTAL</code> montre les 548 fichiers et 11 répertoires de la racine du projet (12 585 049 octets, comme dans l'archive), avec les noms longs (<code>SamplesGenesisWindows.pas</code>) et les sous-répertoires (<code>TOOLS\GRIFORM\GRIFORM\650MB\DISK1\_SETUP.1</code>, 3 408 959 octets). Un projet ajouté (« Projet VIE », <code>https://github.com/gladir/VIE</code>) va dans <code>C:\SOURCE\Projet_VIE\</code> (56 fichiers, 10,8 Mo) ; un second téléchargement propose la mise à jour ; Échap interrompt le MonsterBook (état <i>Incomplet</i>, 27 fichiers) ; un dépôt inexistant donne « Dépôt ou branche introuvable (github.com : 404) » ; la liste est retrouvée après avoir quitté et relancé Boréal Pascal. <code>BP /TEST</code> ajoute douze essais (noms de répertoire, noms réservés, nom court, MonsterBook prédéfini, adresses d'archive, décompression d'une archive d'essai par morceaux de 7 octets avec méthodes stockée, Deflate fixe et dynamique, empreinte, chemin <code>..</code> refusé) : <b>106 essais réussis, 0 échec</b>.

<table>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BP_PROJETS_MENU.png" width="400" alt="Menu Fichier : Télécharger des projets, entre Tout enregistrer et Changer de répertoire"><br><i>Fichier → Télécharger des projets...</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BP_PROJETS_AJOUT.png" width="400" alt="Ajouter un projet : nom, adresse du dépôt, branche"><br><i>Ajouter un projet (destination C:\SOURCE\&lt;nom&gt;\)</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BP_PROJETS_PROGRES.png" width="400" alt="Téléchargement du MonsterBook : octets reçus, débit, fichiers écrits, fichier en cours"><br><i>Téléchargement du MonsterBook en cours</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BP_PROJETS_FIN.png" width="400" alt="MonsterBook : 2 184 fichiers (62,6 Mo) dans C:\SOURCE\CHANTAL, commit e7e409c7e06f"><br><i>Fin : 2 184 fichiers (62,6 Mo) dans C:\SOURCE\CHANTAL\</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BP_PROJETS.png" width="400" alt="La boîte Télécharger des projets : MonsterBook téléchargé"><br><i>La liste des projets : MonsterBook téléchargé</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BP_PROJETS_DIR.png" width="400" alt="DIR de fichiers du MonsterBook dans C:\SOURCE\CHANTAL"><br><i>Vérification par DIR dans C:\SOURCE\CHANTAL\</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BP_PROJETS_ESC.png" width="400" alt="Échap : interrompre le téléchargement ?"><br><i>Échap : interrompre le téléchargement</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BP_PROJETS_AIDE.png" width="400" alt="Aide : rubrique Télécharger des projets"><br><i>Rubrique d'aide « Télécharger des projets »</i></td>
	</tr>
</table>

<b>Nouveau (demande 239B) : Corail, second projet prédéfini.</b> La liste contient maintenant deux projets prédéfinis : le <b>MonsterBook</b> (<code>C:\SOURCE\CHANTAL\</code>) puis <b>Corail</b>, le dépôt <a href="https://github.com/gladir/corail">gladir/corail</a> de l'auteur (commandes et prototypes d'applications en Pascal, d'où viennent notamment Zero 1-2-3 et Zero dBASE), copié dans <b><code>C:\SOURCE\CORAIL\</code></b>. Comme le MonsterBook, son adresse et son répertoire sont fixés dans le programme : les boutons Modifier et Supprimer sont grisés quand il est choisi, le répertoire <code>CORAIL</code> est réservé (un projet ajouté ne peut pas le prendre) et son état (date, nombre de fichiers, empreinte) est gardé dans <code>BPPROJET.LST</code>. Un <code>BPPROJET.LST</code> écrit avant ce changement est relu sans perte : les projets ajoutés passent simplement après Corail. <code>BP /TEST</code> vérifie aussi Corail (nom, répertoire, archive <code>…/corail/archive/HEAD.zip</code>, répertoire réservé). Corail compte environ 1 500 fichiers (59 Mo) : comme le MonsterBook, il demande OS2-Zero installé sur le disque dur.

<b>Essai dans QEMU</b> (disque HPFS de 400 Mo fait par MIGTOOLS, carte E1000, <code>SET HTTPS_PROXY=...</code>) : Fichier → Télécharger des projets montre MonsterBook et Corail, Modifier et Supprimer grisés ; Télécharger sur Corail reçoit l'archive par <code>codeload.github.com</code> (environ 190 Ko/s) et écrit <b>1 506 fichiers (56,0 Mo), commit <code>d72e7499c4a3</code></b>, exactement le contenu de l'archive de GitHub ; l'état devient « Téléchargé » ; <code>DIR C:\SOURCE\CORAIL</code> donne les 6 309 446 octets des fichiers de la racine du dépôt.

<table>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BP_PROJETS_CORAIL_PROGRES.png" width="400" alt="Téléchargement de Corail"><br><i>Téléchargement de Corail en cours</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BP_PROJETS_CORAIL.png" width="400" alt="Corail téléchargé"><br><i>Corail téléchargé dans C:\SOURCE\CORAIL\</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BP_PROJETS_CORAIL_DIR.png" width="400" alt="DIR C:\SOURCE\CORAIL"><br><i>DIR C:\SOURCE\CORAIL</i></td>
		<td></td>
	</tr>
</table>

### Ctrl+F9 sous VirtualBox (demande 246)

<b>Ctrl+F9 compile mais n'exécute pas ?</b> Sous <b>VirtualBox</b>, le <b>Ctrl droit</b> est d'habitude la touche hôte (« Right Ctrl » dans la barre d'état de la fenêtre de la machine) : VirtualBox la garde pour lui et Boréal Pascal ne reçoit que F9, qui est <b>Make</b> (compiler sans exécuter). Utiliser le <b>Ctrl gauche</b> + F9, ou le menu Exécuter → Exécuter, ou choisir une autre touche hôte dans VirtualBox (Fichier → Paramètres → Entrée → Machine virtuelle → Combinaison de touches hôte). Sous QEMU, Ctrl+F9 compile et exécute le programme ; comme Borland Pascal 7, Boréal Pascal revient aussitôt à l'éditeur (ligne d'état « ... terminé (code de retour 0) ») et Alt+F5 montre l'écran du programme. L'essai des touches de Configuration du système → Clavier (touches reçues en vert) permet de voir si Ctrl et F9 arrivent bien à OS2-Zero.

## Zero QuickPascal (QP.PAS)

Le dossier <b>Developer Kit</b> contient <b>Zero QuickPascal</b> (QP.EXE, commande <code>QP</code>, source [QP.PAS](https://github.com/gladir/OS2-0/blob/main/QP.PAS), un seul fichier compilé par OS2PC ; icône d'un écran d'EDI : barre de menus grise, volet d'aide noir à flèches vertes, éditeur bleu) : un environnement de développement en <b>mode texte</b> à la façon de QuickPascal, avec ses menus et ses fenêtres, traduits en français. Ce n'est pas le QuickPascal d'origine : le compilateur est <b>OS2PC</b>, appelé avec le paramètre <code>--quickpascal</code> (unité MSGraph, type CSTRING) à la place de QPC. Zero QuickPascal est un programme OS/2 32 bits (PE) : il n'a pas la limite de mémoire de l'EDI d'origine pour DOS (fichiers de taille quelconque, 16 fenêtres d'édition).

<ul>
<li><b>Plein écran ou fenêtre</b> : lancé depuis une <i>Invite de commandes OS/2</i> (plein écran), une <i>Fenêtre OS/2</i> ou l'objet du dossier Developer Kit (fenêtre « Zero QuickPascal »), il s'affiche en 80 × 25 par VIOCALLS. Souris dans les deux cas : en plein écran par MOUCALLS (flèche dessinée par l'EDI), dans une fenêtre OS/2 par la console de PMVIOP.DLL.</li>
<li><b>Menus</b> : <b>Fichier</b> (Nouveau, Ouvrir, Fusionner, Enregistrer, Enregistrer sous, Tout enregistrer, Imprimer, Invite de commandes, Quitter), <b>Edition</b> (Annuler, Couper, Copier, Coller, Effacer, Tout sélectionner, Lecture seule), <b>Vue</b> (Source, Écran de sortie F4, Instruction suivante, Fenêtre des espions, Fenêtre d'aide, Fenêtre suivante F6, Agrandir Ctrl+F10, Fermer la fenêtre, Options), <b>Recherche</b> (Rechercher, Texte sélectionné, Répéter la dernière F3, Modifier, Fonction/procédure, Erreur suivante / précédente Maj+F3 / Maj+F4), <b>Compiler</b> (Compiler le fichier, Construire et Reconstruire le fichier principal, Définir / Effacer le fichier principal), <b>Exécuter</b> (Redémarrer Maj+F5, Exécuter F5, Continuer jusqu'au curseur F7, Tracer F8, Pas à pas F10, Animer), <b>Débogage</b> (Appels, Point d'arrêt F9, Modifier les points d'arrêt, Espionner une valeur, Modifier une valeur), <b>Options</b> (Affichage, Environnement, Compilateur, Répertoires, Arguments du programme) et <b>Aide</b> (Index, Sommaire, Rubrique F1, Aide sur l'aide Maj+F1, A propos). Alt seul active la barre (plein écran) ; Alt+lettre ouvre un menu (les lettres d'origine F E V S M R D O H sont aussi acceptées).</li>
<li><b>Éditeur</b> : fenêtres numérotées ([1], [2]...), coloration du Pascal (mots réservés, chaînes, nombres, commentaires, directives), insertion / refrappe (Inser), retrait automatique, blocs (Maj+flèches, souris, Ctrl+K B et Ctrl+K H), signets (Ctrl+K 0 à 3, Ctrl+Q 0 à 3), Tab et Maj+Tab sur un bloc, annulation de 4000 opérations, recherche et remplacement (respect de la casse, mot entier, expressions régulières simples), touches de WordStar (Ctrl+Y, Ctrl+T, Ctrl+Q F/A...). Le presse-papiers est <b>celui d'OS2-Zero</b> (KrnTaskCtl 140 à 142, 32 Ko ; un texte plus long reste aussi dans l'EDI) : un texte copié dans Zero QuickPascal se colle ailleurs, et inversement.</li>
<li><b>Compiler</b> : le texte de l'éditeur (même non enregistré) est compilé par <code>OS2PC --quickpascal</code> (cible PE <code>-COS2</code> ou LX <code>-COS2LX</code>, avertissements, symboles et directives de la boîte Options → Compilateur) ; une boîte suit l'avancement (phases et lignes lues, par la mémoire partagée <code>\SHAREMEM\OS2PC.PRG</code>) et Échap l'arrête. En cas d'erreur, le curseur va à la <b>ligne et à la colonne</b> fautives (pour un identificateur inconnu, sur l'identificateur) et la barre d'état donne le message ; Maj+F3 / Maj+F4 passent d'une erreur à l'autre.</li>
<li><b>Exécuter</b> (F5) compile si le source a changé, puis lance le programme dans la même session : son écran est l'<b>écran de sortie</b> (F4 le remontre). Un programme qui utilise <b>MSGraph</b> dessine dans une fenêtre du bureau.</li>
<li><b>Débogueur</b> : Point d'arrêt (F9, ligne en rouge), Tracer (F8, entre dans les procédures), Pas à pas (F10), Continuer jusqu'au curseur (F7), Animer, Redémarrer ; la prochaine instruction est surlignée. Pour cela, Zero QuickPascal compile une <b>copie instrumentée</b> du programme : un appel devant la première instruction de chaque ligne, qui parle à l'EDI par la mémoire partagée <code>\SHAREMEM\QPDEBUG.MEM</code>. <b>Espionner une valeur</b> ouvre la fenêtre des espions (variables globales simples : entiers, réels, caractères, booléens, chaînes, énumérations, éléments de tableaux à une dimension) ; <b>Modifier une valeur</b> change une variable pendant l'arrêt ; <b>Appels</b> montre la pile des procédures. Ctrl+Maj interrompt un programme lancé par le débogueur (arrêt à la ligne suivante ; un programme qui attend le clavier est arrêté après 3 secondes).</li>
<li><b>Aide en ligne</b> (300 rubriques, dans le programme) : Sommaire, Index alphabétique (A à Z), liens entre flèches vertes (Tab, Entrée, clic), Retour (Alt+F1), <b>Notes</b> de l'utilisateur (QPNOTES.TXT), F1 sur un mot de l'éditeur (mot réservé, routine, type), F1 dans un menu ou une boîte, Maj+F1 aide sur l'aide ; le langage (structure, instructions, types, opérateurs, directives), les routines des unités System, Crt, Dos, MSGraph et Printer avec leur syntaxe et un exemple, les touches de l'EDI, les exemples.</li>
<li><b>Exemples</b> dans <code>C:\QP</code> : BONJOUR, DEVINE, TABLES, FICHIER, COULEURS (Crt), TRI (pour le débogueur), DESSIN (MSGraph) et RECURS. Lancé sans fichier, Zero QuickPascal se place dans <code>C:\QP</code> (s'il est en lecture seule, sur le CD, l'EDI travaille dans un répertoire où il peut écrire).</li>
<li><b>Options</b> dans <code>QP.INI</code> (couleurs de l'éditeur, tabulations, barres de défilement, sauvegarde automatique, options du compilateur, répertoires des sources et des exécutables, chemin d'OS2PC, arguments du programme, fenêtre d'édition agrandie ou non : <code>Agrandie=</code>).</li>
</ul>

Ligne de commande : <code>QP [fichier.PAS ...]</code>, <code>QP /TEST</code> (essai automatique, résultats sur COM1 : compilation de C:\QP\BONJOUR.PAS, position d'une erreur volontaire, arrêt du débogueur à un point d'arrêt, lecture et modification d'une variable, écran de sortie, aide), <code>QP /?</code>.

<b>Différences avec QuickPascal</b> (dites aussi dans l'aide, rubrique « Différences avec QuickPascal ») : l'écran reste en 80 × 25 (VIOCALLS n'a pas les modes 43 et 50 lignes) ; dans une fenêtre OS/2, Alt seul et F10 arrivent maintenant à Zero QuickPascal (demande 148, voir ci-dessous) et la souris ne signale que les clics ; Maj+Inser et Ctrl+Inser du plein écran sont des touches du système (collage et marquage) : les commandes du menu Edition font le même travail ; OS2PC ne connaît pas les unités de l'utilisateur ni les objets de QuickPascal au-delà de ce qu'il compile ; le débogueur avance par <b>ligne</b> (pas dans une ligne qui contient plusieurs instructions), n'espionne que les variables globales simples, et ne s'arrête pas dans un CASE, un bloc ASM ou une partie EXCEPT.

<b>Corrigé (demande 148) : Alt seul et F10 dans une fenêtre OS/2.</b> PMVIOP.DLL passe maintenant Alt seul et F10 au programme en mode texte de la fenêtre, comme dans une vraie fenêtre OS/2 ; le menu système de la fenêtre reste à la souris et à Alt+Espace (voir <a href="Presentation-Manager">Presentation Manager</a>). Essayé dans QEMU : dans une Fenêtre OS/2, Alt seul active la barre de menus de Zero QuickPascal (« Fichier » en surbrillance) et F10 lance le Pas à pas du débogueur, comme en plein écran. L'aide de Zero QuickPascal (« Différences avec QuickPascal ») dit encore que ces touches appartiennent au bureau.

<img width="640" height="480" alt="Zero QuickPascal dans une fenêtre OS/2 : Alt seul active la barre de menus" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/QP_ALTSEUL.png" />

<b>Corrigé (demande 247) : la fenêtre d'édition ne s'ouvre plus agrandie.</b> Comme dans QuickPascal, la fenêtre d'édition s'ouvre maintenant à sa <b>taille de départ</b> : le bureau (trame grise) se voit autour d'elle, une ligne sous la barre de menus, une colonne à gauche, trois colonnes à droite et deux lignes au-dessus de la ligne d'état ; l'ombre de la fenêtre est dessinée à droite et en bas, et la case d'agrandissement du cadre montre la flèche <b>[↑]</b>. Pour lui donner tout l'espace entre la barre de menus et la ligne d'état, il faut le demander :
<ul>
<li><b>Vue → Agrandir</b> (nouvel article, <b>Ctrl+F10</b>) : la commande est cochée quand la fenêtre est agrandie et la rend à sa taille de départ si on la choisit à nouveau ;</li>
<li>un clic sur la flèche <b>[↑]</b> du cadre, qui devient <b>[↕]</b> une fois la fenêtre agrandie (un clic sur [↕] la restaure) ;</li>
<li>un <b>double-clic sur la barre de titre</b> (agrandir ou restaurer).</li>
</ul>
Le choix est gardé dans <code>QP.INI</code> (<code>Agrandie=1</code> ou <code>0</code>) : Zero QuickPascal se rouvre comme on l'a laissé. Le texte, le curseur, le défilement horizontal (74 colonnes visibles au lieu de 78), les ascenseurs du cadre, la souris (clic, sélection, glisser, ascenseurs, case de fermeture), la recherche, les points d'arrêt et la ligne du débogueur suivent la taille de la fenêtre ; un clic sur le bureau autour de la fenêtre ne fait rien. La fenêtre d'aide et la fenêtre des espions gardent toute la largeur de l'écran : sous l'aide, la fenêtre d'édition non agrandie garde ses marges à gauche, à droite et en bas. Quand l'aide est active, Ctrl+F10 (ou Vue → Agrandir) lui donne tout l'écran ou la remet au-dessus de l'éditeur, comme avant ; quand l'éditeur est actif, Ctrl+F10 agrandit ou restaure la fenêtre d'édition (il cachait l'aide). L'aide de Zero QuickPascal (rubriques « Vue → Agrandir », « Menu Vue », « Fenêtres et souris ») le décrit.

<b>Corrigé aussi : les cases à cocher de QP.INI.</b> Les lignes <code>Coloration=</code>, <code>Barres=</code>, <code>Retrait=</code>, <code>Bip=</code>, <code>Enregistrer=</code>, <code>Insertion=</code> et celles des indicateurs du compilateur (R, S, I, V, B, X, Débogage, Avertissements, LX) n'étaient pas écrites dans <code>QP.INI</code> (elles passaient par une procédure locale de <code>SaveIni</code> qui écrivait dans le fichier de la procédure englobante, et rien n'arrivait dans le fichier) : ces choix étaient perdus en quittant. Elles sont maintenant écrites par une fonction sans accès aux variables locales ; essayé dans QEMU, <code>TYPE C:\QP.INI</code> montre toutes les lignes, dont <code>Agrandie=</code>.

Essayé dans OS2-Zero (QEMU), en plein écran (Invite de commandes OS/2) et dans une Fenêtre OS/2 : TRI.PAS et HELLO.PAS s'ouvrent dans la fenêtre non agrandie (bureau, ombre, [↑]) ; Vue → Agrandir, Ctrl+F10, un clic sur [↑] puis sur [↕] et un double-clic sur la barre de titre agrandissent et restaurent la fenêtre ; frappe au-delà de la 74<sup>e</sup> colonne (défilement horizontal), clic dans le texte, clics sur la flèche basse de l'ascenseur, double-clic sur un mot (sélection), fenêtre d'aide au-dessus de la fenêtre non agrandie, Ctrl+F10 dans l'aide, Tracer (F8 : ligne du débogueur dans la fenêtre non agrandie) ; QP quitté agrandi se rouvre agrandi ; <code>QP /TEST</code> : 0 échec.

<table>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/QP_FENETRE_DEPART.png" width="400" alt="Au démarrage : la fenêtre d'édition non agrandie, le bureau autour"><br><i>Au démarrage : la fenêtre d'édition non agrandie, le bureau autour</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/QP_FENETRE_MENU.png" width="400" alt="Vue → Agrandir (Ctrl+F10)"><br><i>Vue → Agrandir (Ctrl+F10)</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/QP_FENETRE_AGRANDIE.png" width="400" alt="Fenêtre agrandie : la flèche [↕] du cadre la restaure"><br><i>Fenêtre agrandie : la flèche [↕] du cadre la restaure</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/QP_FENETRE_OS2.png" width="400" alt="Dans une Fenêtre OS/2 : la fenêtre d'édition à sa taille de départ"><br><i>Dans une Fenêtre OS/2 : la fenêtre d'édition à sa taille de départ</i></td>
	</tr>
</table>

Essayé dans OS2-Zero (QEMU), en plein écran et dans une fenêtre OS/2 : menus au clavier et à la souris, boîte Ouvrir sur <code>C:\QP</code>, compilation et exécution de TRI.PAS (écran de sortie), point d'arrêt et espions (Echanges, Nombre[2]) avec Continuer et Pas à pas, erreur de compilation (curseur en ligne 39 colonne 11), aide (Sommaire, Unité Crt, GotoXY, F1 sur Inc), DESSIN.PAS (MSGraph) dans une fenêtre, objet du dossier Developer Kit ; <code>QP /TEST</code> : 15 essais réussis, 0 échec.

<img width="720" height="400" alt="Zero QuickPascal en plein écran : menu Fichier" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/QP_MENU.png" />
<img width="640" height="480" alt="Zero QuickPascal dans une fenêtre OS/2" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/QP_FENETRE.png" />

<table>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/QP_DEBOGAGE.png" width="400" alt="Point d'arrêt et fenêtre des espions"><br><i>Point d'arrêt et fenêtre des espions</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/QP_AIDE.png" width="400" alt="F1 sur Inc : l'aide au-dessus de l'éditeur"><br><i>F1 sur Inc : l'aide au-dessus de l'éditeur</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/QP_ERREUR.png" width="400" alt="Erreur de compilation : curseur sur l'identificateur"><br><i>Erreur de compilation : curseur sur l'identificateur</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/QP_SORTIE.png" width="400" alt="Écran de sortie de TRI.PAS"><br><i>Écran de sortie de TRI.PAS</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/QP_MSGRAPH.png" width="400" alt="DESSIN.PAS : MSGraph dans une fenêtre"><br><i>DESSIN.PAS : MSGraph dans une fenêtre</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/QP_DEVKIT.png" width="400" alt="L'objet Zero QuickPascal dans le dossier Developer Kit"><br><i>L'objet Zero QuickPascal dans le dossier Developer Kit</i></td>
	</tr>
</table>

<b>Corrigé (demande 249) : Zero QuickPascal (QP) dans une session SSH.</b> Lancé d'une session SSH (serveur SSH d'OS2-Zero, client MobaXterm, PuTTY ou OpenSSH), Zero QuickPascal (QP) n'affichait rien : son écran passe par VIOCALLS, que le terminal ne voyait pas. VIOCALLS signale maintenant chaque zone écrite au noyau (<code>KrnSesCtl</code> 31), qui la recopie sur le terminal en séquences ANSI et UTF-8, dans l'écran secondaire du terminal tant que le programme tourne ; à la sortie, l'écran d'avant revient. Les touches de fonction, Alt+F (menu Fichier) et Alt+F4 (quitter) passent (le noyau traduit <code>ESC</code> + lettre en Alt+lettre et les modificateurs xterm <code>ESC[1;3S</code>... en codes du BIOS). Essayé dans QEMU avec le client OpenSSH. Détails : [Serveur SSH](Serveurs#outils-réseau--serveur-ssh-appssshsrvpas) (à l'origine, écran de 80 × 25 et pas de souris ; voir le paragraphe suivant).

<b>Corrigé (demande 258) : Zero QuickPascal (QP) occupe toute la fenêtre du client SSH, et la souris passe.</b> L'écran de la session a maintenant la taille du terminal du client (de 80 × 25 à 160 × 64, <code>VioGetMode</code>) ; le programme lit ses colonnes et ses lignes au démarrage au lieu de supposer 80 colonnes. La souris du client (suivi xterm, séquences SGR) arrive par MOUCALLS : clics dans les menus, les fenêtres et les ascenseurs. Le « ≡ » du menu système (BP, TC) est envoyé comme U+2261 et l'invite revient à la bonne ligne à la sortie. QP ne force plus le mode 80 × 25 : il garde le mode texte de la session (<code>VioSetMode</code> seulement après un programme qui est passé en graphique). Essayé dans QEMU à 120 × 40 : un clic sur « Fichier » ouvre le menu, Alt+F4 quitte et l'invite revient à la bonne ligne. Détails : [Serveur SSH](Serveurs#outils-réseau--serveur-ssh-appssshsrvpas).

## Zero Turbo Debugger (TD.PAS)

Le dossier <b>Developer Kit</b> contient l'objet <b>Zero Turbo Debugger</b> (TD.EXE, source [TD.PAS](https://github.com/gladir/OS2-0/blob/main/TD.PAS), un seul fichier d'environ 11 500 lignes compilé par OS2PC ; icône d'un écran bleu avec sa barre de menus grise, une fenêtre CPU cyan à double cadre — ligne rouge du point d'arrêt, ligne bleue de l'instruction choisie, volet des registres — et une coccinelle rouge) : un <b>débogueur en mode texte</b> (80 × 25) dans l'esprit de Turbo Debugger 3.x de Borland, avec ses fenêtres, ses menus (traduits en français, avec les mêmes touches), ses menus locaux et ses boîtes de dialogue. Il tourne dans une session OS/2 plein écran (<code>TD</code> depuis l'invite de commandes) ou dans une fenêtre OS/2 du bureau (l'objet du Developer Kit, ou <code>TD</code> dans une Fenêtre OS/2), avec la souris dans les deux cas.

<code>TD [options] [programme [arguments]]</code> : <code>-sd&lt;rép&gt;</code> répertoires des sources (séparés par <code>;</code>), <code>-c&lt;fichier&gt;</code> fichier de configuration (<code>TD.CFG</code> par défaut, cherché dans le répertoire courant puis dans celui de TD.EXE), <code>-p</code> sans souris, <code>-ds</code> / <code>-dn</code> / <code>-dp</code> échange d'écran toujours, jamais ou intelligent (défaut), <code>-h</code>, <code>-?</code> ou <code>/?</code> la syntaxe, <code>/TEST</code> les essais automatiques (voir plus bas). Les options s'écrivent avec <code>-</code> ou <code>/</code>.

<b>Débogage réel</b> : comme <a href="#os2-zero-debugger-appsos2dbgpas">OS2-Zero Debugger</a>, dont il reprend le mécanisme (le code est recopié dans TD.PAS, sans unité partagée), le programme est lancé par <code>DosExecPgm</code> en mode traçage (<code>EXEC_TRACE</code>) : le noyau l'arrête à son point d'entrée, puis donne par <code>KrnTaskCtl</code> 61 à 72 son état, ses registres, sa mémoire (lecture et écriture), la reprise normale ou en pas à pas (drapeau TF), l'arrêt (Ctrl+Break), la fin, les informations de son image et le point d'arrêt matériel DR0. Les points d'arrêt sont de vrais <code>INT 3</code> posés à la reprise et retirés à l'arrêt. Le débogueur et le programme partagent la session : l'écran du programme (écran utilisateur, Alt+F5) est sauvé et rendu à chaque exécution.

<ul>
<li><b>Écran</b> : barre de menus en haut avec l'indicateur d'état à droite (PRÊT, MENU, INVITE, EXÉC, MACRO, ATTENTE), bureau, fenêtres numérotées (cadre double pour la fenêtre active, case de fermeture, case de zoom, numéro), ligne d'état en bas (touches F1 à F10 ; Alt et Ctrl tenus montrent leurs propres touches ; message du dernier arrêt).</li>
<li><b>Menus</b> :
<ul>
<li><b>≡</b> (Système, « = » à l'écran : Alt+Espace) : À propos, Repeindre le bureau, Restaurer la disposition ;</li>
<li><b>Fichier</b> : Ouvrir (programme et arguments), Changer de répertoire, Informations (programme, état, image, symboles, mémoire), Session OS/2 (<code>EXIT</code> pour revenir), Charger des symboles (une autre carte .MAP d'OS2PC), Reloger la table, Quitter (Alt+X) ;</li>
<li><b>Édition</b> : Copier (Maj+F3), Coller (Maj+F4, dans une zone de saisie), Copier dans le journal, Volet dans le journal ;</li>
<li><b>Vue</b> : Points d'arrêt, Pile, Journal, Espions, Variables, Module (F3), Fichier, CPU, Mémoire, Registres, Coprocesseur, Historique, Hiérarchie et Messages de PM (grisés, voir les limites), Presse-papiers, Autre (une deuxième fenêtre Module, Mémoire ou Fichier) ;</li>
<li><b>Exécuter</b> : Exécuter (F9), Aller au curseur (F4), Tracer (F7), Pas à pas (F8, saute les appels, <code>REP</code> et <code>LOOP</code>), Exécuter jusqu'à (Alt+F9), Jusqu'au retour (Alt+F8), Animer (trace en continu), Retour arrière (Alt+F4), Trace d'instruction (Alt+F7), Arguments, Réinitialiser le programme (Ctrl+F2) ;</li>
<li><b>Arrêts</b> : Basculer (F2), À l'adresse (Alt+F2), Mémoire changée, Expression vraie, Point d'arrêt matériel (DR0 : aussi dans le code partagé d'une DLL), Tout supprimer ;</li>
<li><b>Données</b> : Inspecter, Évaluer/modifier (Ctrl+F4), Ajouter un espion (Ctrl+F7), Valeur de retour (EAX et ST(0)) ;</li>
<li><b>Options</b> : Langage (syntaxe des nombres : source, Pascal <code>$</code>, assembleur <code>h</code>), Macros (créer Alt+=, arrêter Alt+-, supprimer), Affichage (échange d'écran, format des entiers, tabulations, délai d'Animer, historique complet), Chemin des sources, Enregistrer et Restaurer les options (<code>TD.CFG</code>) ;</li>
<li><b>Fenêtre</b> : Zoom (F5), Suivante (F6), Volet suivant (Tab), Taille/position (Ctrl+F5), Icône/restaurer, Fermer (Alt+F3), Annuler la fermeture (Alt+F6), Écran utilisateur (Alt+F5), Liste des fenêtres (Alt+0) ;</li>
<li><b>Aide</b> : Sommaire, Index (Maj+F1), Rubrique précédente (Alt+F1), Utiliser l'aide.</li>
</ul></li>
<li><b>Menus locaux</b> (Alt+F10 ou bouton droit ; Ctrl+lettre pour un élément) dans chaque fenêtre et chaque volet : code (Aller à, Origine, Suivre, Appelant, Précédent, Chercher, Voir le source, Nouvel EIP, Assembler), registres (Incrémenter, Décrémenter, Zéro, Changer, 32 bits), drapeaux, mémoire (Aller à, Chercher, Modifier, Suivre, Afficher comme octets, mots, doubles mots, Comp, Single, Real, Double, Extended, Bloc : effacer, déplacer, remplir, lire et écrire un fichier), pile, espions, points d'arrêt (Options : condition, nombre de passages, action arrêter / écrire une expression dans le journal / exécuter une affectation), journal (fichier, commentaire), variables, module, fichier, historique, coprocesseur, pile des appels, presse-papiers, inspecteur.</li>
<li><b>Fenêtre CPU</b> : cinq volets (Tab) comme celle de Turbo Debugger : code désassemblé (étiquettes <code>#MODULE#nom:</code>, appels et sauts nommés par les symboles, ligne rouge des points d'arrêt, triangle sur EIP), registres et drapeaux (ce qui a changé au dernier pas en jaune, modifiables), mémoire, pile (triangle sur ESP). Un <b>assembleur</b> intégré (Ctrl+A ou taper dans le volet code) écrit les instructions dans le programme.</li>
<li><b>Fenêtres</b> : Module (le source du programme, trouvé à côté de l'EXE ou par le chemin des sources, au niveau des procédures, voir les limites), Espions, Points d'arrêt, Pile (chaîne des EBP, avec les procédures appelantes), Journal (arrêts, points d'arrêt qui écrivent, commentaires ; fichier journal), Variables (symboles du programme ; paramètres <code>[ebp+8]</code>... et locales du cadre choisi), Mémoire, Registres, Coprocesseur (pile x87 ST(0) à ST(7), mots de contrôle et d'état, adresses de l'instruction et de la donnée), Historique (instructions exécutées en pas à pas, avec Retour arrière), Fichier (texte ou hexadécimal), Presse-papiers, Inspecteurs.</li>
<li><b>Expressions</b> (Évaluer, Espions, Inspecter, conditions) : nombres décimaux, <code>$</code> ou <code>h</code> hexadécimaux, caractères <code>'A'</code>, registres 32, 16 et 8 bits, segments, drapeaux, symboles (<code>CARRE</code>, <code>MODULE.nom</code>), mémoire <code>[esp+4]</code>, <code>byte ptr [..]</code>, pointeur suivi <code>p^</code>, <code>+ - * / div mod shl shr and or xor not</code>, comparaisons, <code>ST(i)</code> ; affectation <code>eax := 0</code>.</li>
<li><b>Symboles</b> : exportations des DLL chargées, importations du programme (adresses de l'IAT et fonctions appelées), carte <code>.MAP</code> d'OS2PC (option <code>-GD</code> : procédures et fonctions, <code>Main</code>) et point d'entrée (<code>MODULE.Entry</code>). Deux noms à la même adresse sont gardés comme <b>alias</b> : <code>Main</code>, qui a l'adresse du point d'entrée, se trouve (c'est la correction du défaut de <code>OS2DBG /ARRET:Main</code>, faite ici dans TD.PAS ; OS2DBG.PAS n'est pas changé).</li>
<li><b>Points d'arrêt globaux</b> (Mémoire changée, Expression vraie) : le programme s'exécute alors instruction par instruction (les appels de DLL et du noyau en une fois, jusqu'à leur retour), ce qui est lent comme dans le débogueur d'origine ; la ligne d'état compte les instructions.</li>
<li><b>Ctrl+Break</b> (ou Ctrl+C ; dans une fenêtre OS/2, <b>Ctrl+C</b> : Ctrl+Break n'y parvient pas au débogueur) arrête le programme qui s'exécute. Si le noyau l'arrête dans son propre code (l'interruption de l'horloge), TD lit sur la pile l'adresse où le programme reprendra et s'arrête là, dans le code du programme.</li>
<li><b>Aide intégrée</b>, navigable par liens (Tab, Entrée, Alt+F1) : 31 rubriques (menus, fenêtres, expressions, assembleur, touches, souris, session, noyau, limites) ; F1 donne l'aide de la fenêtre, du menu ou de la boîte de dialogue en cours.</li>
<li><b>Configuration</b> : <code>TD.CFG</code> (texte <code>NOM=VALEUR</code> : langage, échange d'écran, entiers, tabulations, sources, délai d'Animer, historique complet, espions, macros et disposition des fenêtres).</li>
</ul>

<b>Dans une fenêtre OS/2</b>, Presentation Manager garde ses touches du système (F10 n'en est plus : depuis la demande 148, il va à TD ; Ctrl+F10 ouvre aussi sa barre de menus) : Alt+F10 (agrandir : Maj+F10 ouvre le menu local), Alt+F4, Alt+F5 et Alt+F9 ; Ctrl+Break n'arrive pas au débogueur (Ctrl+C le remplace) ; les clics de la souris passent par la console de PMVIOP.

<b>Corrigé (demande 148) : F10 dans une fenêtre OS/2.</b> PMVIOP.DLL passe maintenant F10 et Alt seul au programme en mode texte de la fenêtre (le menu système reste à la souris et à Alt+Espace) : dans une Fenêtre OS/2, F10 ouvre la barre de menus de Zero Turbo Debugger (indicateur MENU), essayé dans QEMU avec <code>TD C:\CV\CVDEMO.EXE</code>. <code>TD /TEST</code> donne toujours 35 réussis, 0 échec avec le noyau de la demande 148 (points d'arrêt matériels et exceptions : <code>KrnTaskCtl</code> 73 et 74, l'op 70 de TD est inchangée).

<img width="640" height="480" alt="Zero Turbo Debugger dans une fenêtre OS/2 : F10 ouvre sa barre de menus" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TD_F10.png" />

<b>Limites</b> (dites aussi dans l'aide, rubrique Limites) : OS2PC n'écrit ni numéros de ligne ni informations de type ; la fenêtre Module travaille donc au niveau des procédures (F2 et F4 sur une ligne visent le début de sa procédure ; F4 sur une ligne de la procédure en cours le dit au lieu de partir) et Variables ne montre que les symboles, les paramètres et les locales lus sur la pile ; Hiérarchie (types d'objets) et Messages de PM (le noyau ne trace pas les messages) sont grisés et expliqués ; Retour arrière rend les registres de l'historique, pas la mémoire ; un seul point d'arrêt matériel (DR0) ; un LX (OS/2 d'origine) se charge et s'exécute, mais sans les symboles de ses importations (seul <code>MODULE.Entry</code>) ; l'écran texte d'OS2-Zero a 25 lignes (TD suivrait une session de 43 ou 50 lignes, mais <code>MODE CO80,50</code> les refuse).

<b>Noyau</b> : deux opérations ont été ajoutées au débogage du noyau pour la fenêtre Coprocesseur : <code>KrnTaskCtl 71</code> lit et <code>72</code> écrit l'état x87 (zone FNSAVE de 108 octets) que <code>CtxSwitch</code> a sauvé sur la pile du fil arrêté (voir [Amorce et noyau](Amorce-et-noyau)). TD refuse d'écrire dans les 4 Ko sous ESP du fil arrêté, où le noyau garde ce contexte.

<b>Essais</b> : <code>TD /TEST</code> fait 35 essais sans écran et écrit le résultat sur COM1 : expressions et assembleur, puis un vrai programme (TDTEST.PAS, écrit dans le répertoire temporaire) compilé par OS2PC avec sa carte .MAP, chargé et arrêté au point d'entrée, symboles <code>CARRE</code>, <code>Main</code> (alias du point d'entrée) et <code>TDTEST.Entry</code>, désassemblage, état du coprocesseur (KrnTaskCtl 71 : mot de contrôle 1332h du programme), point d'arrêt sur <code>CARRE</code> et Exécuter (paramètre <code>[esp+4]</code> = 7), Tracer, Jusqu'au retour (EAX = 49), écriture et lecture de la mémoire, Évaluer/modifier un registre, condition d'un point d'arrêt (<code>[esp+4]=3</code>), point d'arrêt global (<code>eax=9</code>), Pas à pas, exécution jusqu'à la fin (code de sortie 58), Réinitialiser. Dans QEMU : 35 essais réussis, 0 échec. Essayés aussi à la main, en plein écran et dans une fenêtre OS/2 : menus, souris, points d'arrêt, espions, Module, Ctrl+Break (Ctrl+C dans la fenêtre) sur une boucle sans fin, chargement d'un LX.

<img width="720" height="400" alt="Zero Turbo Debugger en plein écran : la fenêtre CPU arrêtée au point d'entrée (Main) et la fenêtre Espions" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TD_PLEINECRAN.png" />

<table>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TD_ARRET.png" width="400" alt="Arrêt sur le point d'arrêt de CARRE, puis Tracer : espions [ebp+8] et [ebp+8]*[ebp+8]"><br><i>Point d'arrêt sur CARRE (ligne rouge), Tracer, espions</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TD_MENUS.png" width="400" alt="Le menu Exécuter"><br><i>Le menu Exécuter</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TD_FENETRE.png" width="400" alt="Zero Turbo Debugger dans une fenêtre OS/2 : fenêtre CPU arrêtée dans AJOUTE"><br><i>Dans une fenêtre OS/2 : arrêt dans AJOUTE</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TD_MODULE.png" width="400" alt="La fenêtre Module : le source TDDEMO.PAS, triangle sur la procédure en cours"><br><i>La fenêtre Module (niveau des procédures)</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TD_POINTS.png" width="400" alt="La fenêtre Points d'arrêt et son menu local"><br><i>Points d'arrêt et leur menu local (Maj+F10 dans une fenêtre)</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TD_CTRLBREAK.png" width="400" alt="Ctrl+Break sur une boucle sans fin : arrêt dans Main"><br><i>Ctrl+Break sur une boucle sans fin : arrêt dans le code du programme</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TD_FPU.png" width="400" alt="La fenêtre Coprocesseur : pile x87, mot de contrôle 1332h"><br><i>La fenêtre Coprocesseur (KrnTaskCtl 71)</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TD_AIDE.png" width="400" alt="L'aide de la fenêtre CPU avec ses liens"><br><i>L'aide (F1) de la fenêtre CPU</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TD_BUREAU.png" width="400" alt="L'objet Zero Turbo Debugger dans le dossier Developer Kit"><br><i>L'objet Zero Turbo Debugger dans le dossier Developer Kit</i></td>
		<td></td>
	</tr>
</table>

<b>Corrigé (demande 249) : Zero Turbo Debugger (TD) dans une session SSH.</b> Lancé d'une session SSH (serveur SSH d'OS2-Zero, client MobaXterm, PuTTY ou OpenSSH), Zero Turbo Debugger (TD) n'affichait rien : son écran passe par VIOCALLS, que le terminal ne voyait pas. VIOCALLS signale maintenant chaque zone écrite au noyau (<code>KrnSesCtl</code> 31), qui la recopie sur le terminal en séquences ANSI et UTF-8, dans l'écran secondaire du terminal tant que le programme tourne ; à la sortie, l'écran d'avant revient. Les touches de fonction, Alt+X (quitter) passent (le noyau traduit <code>ESC</code> + lettre en Alt+lettre et les modificateurs xterm <code>ESC[1;3S</code>... en codes du BIOS). Essayé dans QEMU avec le client OpenSSH. Détails : [Serveur SSH](Serveurs#outils-réseau--serveur-ssh-appssshsrvpas) (à l'origine, écran de 80 × 25 et pas de souris ; voir le paragraphe suivant).

<b>Corrigé (demande 258) : Zero Turbo Debugger (TD) occupe toute la fenêtre du client SSH, et la souris passe.</b> L'écran de la session a maintenant la taille du terminal du client (de 80 × 25 à 160 × 64, <code>VioGetMode</code>) ; le programme lit ses colonnes et ses lignes au démarrage au lieu de supposer 80 colonnes. La souris du client (suivi xterm, séquences SGR) arrive par MOUCALLS : clics dans les menus, les fenêtres et les ascenseurs. Le « ≡ » du menu système (BP, TC) est envoyé comme U+2261 et l'invite revient à la bonne ligne à la sortie. Détails : [Serveur SSH](Serveurs#outils-réseau--serveur-ssh-appssshsrvpas).

## ZeroConda (APPS/ZCONDA.PAS)

<b>Nouveau (demande 170).</b> Le dossier Developer Kit contient l'objet <b>ZeroConda</b> (ZCONDA.EXE, icône : anneau vert enroulé devant trois paquets empilés) : une interface de gestion des environnements et des paquets Python dans l'esprit d'<b>Anaconda Navigator</b>, avec les menus et l'apparence d'OS/2 (Fichier, Affichage, Environnements, Paquets, Aide). Comme Navigator, ZeroConda ne gère rien lui-même : chaque action lance la commande <a href="Commandes#commande-conda--clone-de-conda-condapas">CONDA</a> (<code>C:\CONDA.EXE ... --json -y</code>), sa sortie redirigée dans un fichier de travail, puis lit la réponse JSON. Ce que montre ZeroConda est donc exactement ce que donne CONDA à l'invite (même racine, mêmes environnements, même <code>.condarc</code>).

<ul>
	<li><b>Accueil</b> : l'environnement choisi (clic : liste des environnements) et les tuiles des applications présentes sur le disque, chacune avec son bouton <b>Lancer</b> : <b>Invite CMD.EXE</b> et <b>Python 3</b> s'ouvrent dans une fenêtre OS/2 où l'environnement est activé (<code>CMD /K CONDA activate NOM</code>, puis <code>python</code> ; sans le paquet python dans l'environnement, le Python 3 du système <code>C:\PYTHON3.EXE</code> : voir la demande 208 plus bas), dans le dossier de l'environnement ; Vitrine Studio Code, Vitrine Studio, ZeroCode et le Bloc-notes se lancent comme depuis le bureau (depuis la demande 209 : avant, une session plein écran s'intercalait).</li>
	<li><b>Environnements</b> : la liste des environnements (base et <code>envs\*</code>) et les boutons <b>Créer</b> (nom, case Python 3.8), <b>Cloner</b>, <b>Importer</b> (fichier <code>.yml</code> de <code>conda env export</code>) et <b>Supprimer</b> ; le menu Environnements ajoute <b>Exporter</b> et l'ouverture d'une invite ou de Python. A droite, les paquets de l'environnement : filtre <b>Installés</b>, <b>Non installés</b>, <b>Mises à jour</b> (version plus récente dans les canaux) ou <b>Tous</b>, zone de recherche, nom, version et description (le <code>summary</code> du canal). Un clic sur la case d'un paquet le marque : installation (flèche verte vers le bas), mise à jour (flèche bleue vers le haut) ou suppression (croix rouge) ; le bouton droit ouvre le menu du paquet : <b>Propriétés...</b> (demande 212, plus bas) et les marques. <b>Appliquer</b> demande confirmation puis lance <code>conda install</code>, <code>conda update</code> et <code>conda remove</code> (CONDA résout les dépendances : packaging entraîne pyparsing) ; <b>Effacer</b> retire les marques.</li>
	<li><b>Canaux</b> : les canaux du fichier <code>.condarc</code> (<b>Ajouter...</b>, <b>Retirer</b>), les adresses réellement consultées (<code>conda info</code>) et <b>Recharger l'index</b> (<code>conda search * --json</code>).</li>
	<li><b>Le bureau reste libre</b> : CONDA.EXE est lancé sans attente (DosExecPgm, sorties héritées du fichier de travail), une minuterie demande <code>DosWaitChild</code> toutes les 200 ms ; les commandes attendent dans une file et passent une à une ; la barre d'état montre la commande en cours et une barre de progression. Fichier de travail : <code>%TEMP%\ZCONDA.OUT</code>, sinon <code>D:\ZCONDA.OUT</code> sur le CD en direct et <code>C:\ZCONDA.OUT</code> sur un système installé.</li>
	<li><b>Clavier</b> : Tab passe de la liste des environnements à celle des paquets, flèches et Page préc./suiv. déplacent, Espace marque le paquet, F5 actualise, F1 l'aide.</li>
</ul>

Essais dans QEMU (CD en direct, 640 × 480) : ZeroConda ouvert depuis le dossier Developer Kit ; création de l'environnement <code>demo</code> avec Python 3.8 ; marques posées à la souris et au clavier (appdirs, packaging, toml) puis Appliquer : les quatre paquets sont installés (pyparsing en dépendance), ce que confirme <code>conda list</code> dans l'invite ouverte par la tuile Invite CMD.EXE (invite <code>(demo) [D:\CONDA\envs\demo]</code>) ; toml ramené à 0.10.1 à l'invite puis montré par le filtre Mises à jour et mis à jour par ZeroConda ; suppression d'un paquet (filtre Installés et recherche « to ») ; Cloner, Exporter (<code>D:\DEMO-COP.YML</code>), Supprimer, Importer sous un autre nom ; ajout et retrait du canal conda-forge ; Recharger l'index ; tuile Python 3 (<code>import appdirs</code> depuis le <code>site-packages</code> de l'environnement) ; tuile Bloc-notes.

<b>Limites</b> : l'activation de CONDA vaut pour tout le système (l'environnement des processus d'OS2-Zero est commun) ; les applications de PM (Vitrine Studio Code...) sont lancées sans activer l'environnement ; avant la demande 172, un paquet à sous-modules s'installait mais ne s'importait pas (défaut de PYTHON3, dû à un défaut d'OS2PC sur les constructeurs de tableaux dynamiques, corrigés : voir <a href="Commandes#commande-conda--clone-de-conda-condapas">CONDA</a>).

<b>Corrigé (demande 177) : With et champ Mark.</b> ZeroConda écrit <code>Pkgs^[K].Mark</code> sans <code>With</code> parce que, dans <code>With Pkgs^[K] Do</code>, le champ <code>Mark</code> (la marque d'un paquet : installer, retirer, mettre à jour) portait le nom de la procédure prédéfinie <code>Mark</code> et n'était pas lu par OS2PC (dans une copie de <code>CycleMark</code> écrite avec <code>With</code>, la marque restait à 0 ; écrite sans <code>With</code>, elle était juste). Le défaut est corrigé (voir [Construction](Construction#os2pc--quatre-défauts-corrigés-variables-initialisées-constructeur-de-tableau-dynamique-fonction-char-with)) ; ZCONDA.PAS ne change pas.

<img width="640" height="480" alt="OS2-Zero : ZeroConda, page Accueil (applications de l'environnement demo)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ZCONDA.png" />
<img width="640" height="480" alt="OS2-Zero : ZeroConda, page Environnements, trois paquets marqués pour l'installation" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ZCONDA_ENV.png" />
<img width="640" height="480" alt="OS2-Zero : ZeroConda, page Canaux" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ZCONDA_CANAUX.png" />
<img width="640" height="480" alt="OS2-Zero : Python 3 ouvert par ZeroConda dans l'environnement demo" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ZCONDA_PYTHON.png" />
<img width="640" height="480" alt="OS2-Zero : l'objet ZeroConda dans le dossier Developer Kit" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ZCONDA_DEVKIT.png" />

<b>Corrigé (demande 208) : « Python n'est pas installé » alors que Python 3 se lance.</b> La tuile <b>Python 3</b> de l'Accueil est affichée dès que <code>C:\PYTHON3.EXE</code> existe, mais <b>Lancer</b> vérifiait que le <i>paquet conda</i> <code>python</code> était installé dans l'environnement choisi et répondait sinon « Python n'est pas installé dans l'environnement base... ». Sur un système neuf, <code>base</code> n'a pas ce paquet (sur le CD en direct, sa racine <code>D:\CONDA</code> est vide au démarrage) : le message contredisait la tuile et le bureau, d'où Python 3 se lance. Or le paquet python d'OS2-Zero n'est qu'un lanceur (<code>&lt;env&gt;\python.exe</code>, une copie de CONDA.EXE qui exécute <code>C:\PYTHON3.EXE</code>), et <code>conda activate</code> met déjà les paquets de l'environnement (<code>Lib\site-packages</code>) dans <code>PYTHONPATH</code>. ZeroConda fait donc comme Anaconda Navigator, dont l'environnement <code>base</code> a toujours un Python : sans le paquet, <b>Lancer</b> ouvre la fenêtre OS/2 où l'environnement est activé et y lance le <b>Python 3 du système</b> (<code>CMD /K CONDA activate base &amp; C:\PYTHON3.EXE</code>). Tout le dit, de façon cohérente : la tuile (« Python 3 du système / sans paquet python » au lieu de « Interpréteur Python / de l'environnement »), le titre de la fenêtre (« Python 3 du système (base) ») et la barre d'état (« Lancé : Python 3 du système (pas de paquet python dans base) »). Les paquets installés dans l'environnement s'importent de la même façon (<code>sys.path</code> commence par <code>\CONDA\Lib\site-packages</code>). Le message ne reste que si <code>C:\PYTHON3.EXE</code> manque aussi. Le menu Environnements → Ouvrir Python suit la même règle.

<img width="640" height="480" alt="OS2-Zero : ZeroConda, tuile Python 3 du système (environnement base sans paquet python)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ZCONDA_PYSYS.png" />
<img width="640" height="480" alt="OS2-Zero : Python 3 du système ouvert par ZeroConda dans l'environnement base activé (sys.path)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ZCONDA_PYSYS_FEN.png" />

<b>Corrigé (demande 209) : l'écran change et revient aussitôt quand on clique sur Lancer.</b> Les tuiles des programmes de Presentation Manager (Vitrine Studio Code, Vitrine Studio, ZeroCode, Bloc-notes) passaient par la même procédure que les fenêtres OS/2 : une nouvelle session (<code>KrnSesCtl 4</code>), le programme lancé dans cette session, puis <code>KrnSesCtl 3</code> pour basculer sur elle. Cette session est une session texte vide : le noyau mettait l'écran en mode texte, jusqu'à ce que le programme crée sa file de messages et rejoigne Presentation Manager (<code>KrnSesCtl 5</code> de <code>WinCreateMsgQueue</code>), qui reprenait l'écran graphique et redessinait tout. Sous VirtualBox, ce double changement de mode se voit nettement. Ces programmes sont maintenant lancés comme le bureau le fait (<code>DosExecPgm</code> en arrière-plan, dans la session de PM), sans session ni bascule. Les tuiles Invite CMD.EXE et Python 3 gardent leur fenêtre OS/2 (<code>WinCreateConsole</code> de PMVIOP), qui reste ouverte. Essai : avec une copie de ZeroConda qui affiche le compteur des bascules de session du noyau (<code>KrnSesCtl 2</code>), un Lancer du Bloc-notes faisait passer le compteur de 1 à 3 avec l'ancien ZCONDA.EXE ; avec le nouveau, il reste à 1 pour les quatre programmes de PM, qui s'ouvrent et restent ouverts, comme l'invite et Python 3 dans leur fenêtre OS/2.

<b>Corrigé (demande 210) : système gelé pendant l'installation d'un paquet.</b> Page Environnements, appdirs coché, Appliquer : la barre d'état montrait <code>conda install -n base appdirs -y --json</code>, puis le pointeur disparaissait, l'écran se figeait et Ctrl+Alt+Suppr ne donnait rien. L'installation elle-même est locale : l'index vient du canal <code>zero</code> (<code>C:\CONDAPKG</code>, <code>REPODATA.JSN</code> et les archives <code>.TB2</code> du CD), sans accès au réseau, et CONDA.EXE fait le travail en une à trois secondes dans QEMU. La cause était dans ZeroConda : pendant une commande, sa minuterie (200 ms) faisait redessiner <b>toute</b> la fenêtre à chaque tic, champs et barre de défilement compris, pour faire avancer la barre de progression. Mesuré dans QEMU, ce dessin prend 120 à 230 ms, autant que la période de la minuterie. Un programme de PM n'est pas préempté, et PMWIN ne cédait le processeur qu'à une file de messages vide : quand le dessin durait plus que 200 ms (machine plus lente, ou dessin plus coûteux comme en 16 couleurs sous VirtualBox), le <code>WM_TIMER</code> suivant était déjà échu à la fin du <code>WM_PAINT</code>, la file ne se vidait plus jamais, et CONDA.EXE, qui attendait le processeur, ne finissait jamais. Le fil de PM tournait sans fin dans PMGPI : l'écran fantôme n'était plus recopié au VGA (écran figé), le pointeur, dessiné par PMWIN quand le programme lit ses messages, restait effacé, et le bureau (PMSHELL), qui ouvre la boîte Sécurité d'OS/2 au premier Ctrl+Alt+Suppr, ne tournait plus. Reproduit dans QEMU avec une copie de l'ancien ZCONDA.EXE dont la minuterie passe à 50 ms : au bout d'une minute, <code>info registers</code> montre le processeur toujours dans PMGPI.DLL, le pointeur est effacé, la fenêtre à moitié dessinée, Ctrl+Alt+Suppr sans effet. Corrections :

<ul>
	<li><b>ZeroConda</b> : à chaque tic, seule la <b>barre d'état</b> est invalidée (<code>WinInvalidateRect</code> d'un rectangle de 22 pels de haut) ; le dessin regarde la zone à refaire (<code>WinBeginPaint</code>) et ne redessine que la barre d'état quand c'est tout ce qui a changé. Elle montre la commande, le <b>temps écoulé</b>, un bouton <b>Annuler</b> et la barre de progression qui va et vient.</li>
	<li><b>Annuler</b> (bouton de la barre d'état, <b>Échap</b>, ou Paquets → <b>Annuler la commande en cours</b>) demande confirmation (<b>Non</b> par défaut), arrête CONDA.EXE (<code>DosKillProcess</code>), abandonne les commandes qui attendaient dans la file, puis relit les environnements et les paquets ; la barre d'état dit « Annulé : conda ... ». Comme un Ctrl+C dans conda, une installation arrêtée en cours de route peut laisser l'environnement incomplet : la boîte le dit.</li>
	<li><b>PMWIN.DLL</b> (voir <a href="Presentation-Manager#bibliothèque-pmwindll">Presentation Manager</a>) : entre deux messages, après 100 ms sans pause, l'écran fantôme est recopié au VGA et les autres tâches prêtes passent une fois (<code>DosSleep(0)</code>), comme à une file vide. Un programme de PM qui ne vide jamais sa file ne peut plus geler le système.</li>
</ul>

Essais dans QEMU (CD en direct ; l'ancien ZCONDA.EXE a aussi été essayé sur un disque dur installé par MIGTOOLS, branché sur un contrôleur AHCI comme sous VirtualBox : l'installation y prenait deux secondes, le gel n'apparaît que quand le dessin dépasse la période de la minuterie) : installation d'appdirs puis des neuf paquets du canal dans <code>base</code>, terminée en une à trois secondes avec le pointeur visible ; la copie à minuterie de 50 ms de l'ancien ZCONDA.EXE, qui gelait le système, termine aussi en deux secondes avec le nouveau PMWIN.DLL seul ; le nouveau ZCONDA.EXE avec une minuterie de 50 ms termine en une seconde avec l'ancien PMWIN.DLL ; Annuler essayé sur une commande longue (copie d'essai qui lance une commande de 60 s : « Annulé », puis relecture de <code>base</code>) et sur une vraie installation (Échap : la boîte s'ouvre sur Non, l'installation continue ; Oui : arrêt et relecture) ; Ctrl+Alt+Suppr ouvre la boîte Sécurité d'OS/2 avec ZeroConda ouvert. Pendant un gel de l'ancien système, un premier Ctrl+Alt+Suppr ne pouvait rien montrer (le bureau ne tournait plus) ; le noyau redémarre l'ordinateur à un appui qui suit de plus de 5 s un appui resté sans réponse, ce qui, dans QEMU, n'a marché qu'en tenant les trois touches une seconde.

<img width="640" height="480" alt="OS2-Zero : ZeroConda pendant conda install : commande, temps écoulé, bouton Annuler et barre de progression" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ZCONDA_INSTALLE.png" />
<img width="640" height="480" alt="OS2-Zero : ZeroConda, Annuler : confirmation avant d'arrêter conda install" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ZCONDA_ANNULER.png" />

<b>Nouveau (demande 212) : Propriétés d'un paquet.</b> Page Environnements, le menu du bouton droit d'un paquet commence maintenant par <b>Propriétés...</b> (au-dessus des marques), aussi accessible par un <b>double clic</b> sur le nom, par <b>Entrée</b> dans la liste et par le menu <b>Paquets → Propriétés du paquet...</b>, pour un paquet installé ou non, quel que soit le filtre (Installés, Non installés, Mises à jour, Tous). Il ouvre la boîte grise <b>« Propriétés de NOM »</b> (600 × 430 pels, elle tient dans un écran de 640 × 480 en 16 couleurs) :
<ul>
	<li><b>Nom</b> (en gras), <b>Version</b>, <b>Build</b>, <b>Canal</b> (<code>zero</code> pour le canal du CD) ;</li>
	<li><b>État</b> dans l'environnement choisi : « Installé dans l'environnement base », « Non installé... », avec « (mise à jour disponible : x.y) » et la marque éventuelle (« marqué pour l'installation »...) ;</li>
	<li><b>Auteur</b> et son courriel (« Trent Mick &lt;trentm@gmail.com&gt; » ; tiré de <code>Author-email</code> quand <code>Author</code> manque, comme pour pyparsing et idna ; « (non fourni) » sinon) ;</li>
	<li><b>Licence</b>, <b>Taille</b> (« 12,5 Ko »), <b>Date</b> du paquet (le <code>timestamp</code> du repodata, en <code>AAAA-MM-JJ HH:MM UTC</code>), <b>Sous-répertoire</b> (<code>noarch</code>, <code>os2-32</code>), <b>Site</b>, <b>Fichier</b> (nom de l'archive), <b>Dépendances</b>, <b>Résumé</b> (sur deux lignes) ;</li>
	<li>la <b>description complète</b> dans une zone de texte blanche en lecture seule, coupée aux blancs à la largeur de la zone (69 colonnes ; les retraits des exemples sont gardés), avec sa barre de défilement et les touches flèches, Page préc./suiv., Espace, Début et Fin ; à la fin, les adresses des sources et de la documentation et le responsable quand le paquet les donne ; sous la zone, la position (« Lignes 1-9 sur 265 ») et d'où vient la fiche (archive du paquet ou cache <code>pkgs</code>) ;</li>
	<li>le bouton <b>OK</b> (Entrée ou Échap).</li>
</ul>
Les données viennent, comme le reste de ZeroConda, de la commande <a href="Commandes#commande-conda--clone-de-conda-condapas">CONDA</a> : <code>conda search NOM==VERSION[=BUILD] --info --json</code> (la version et le build installés pour un paquet installé, la version la plus récente des canaux sinon), lancée en arrière-plan comme les autres commandes (seule la barre d'état bouge pendant la lecture, voir la demande 210) ; la boîte s'ouvre quand la réponse est lue. Avec <code>--info</code>, CONDA ajoute à chaque paquet le nom de son canal et un objet <code>about</code> qu'il lit <b>dans le paquet lui-même</b> : <code>info/about.json</code> (home, dev_url, doc_url, licence, résumé, description) et, pour un paquet Python, le fichier <code>METADATA</code> du <code>.dist-info</code> (Author, Author-email, Maintainer, Home-page, Summary et la description longue qui suit l'en-tête). Il le lit dans le cache (<code>pkgs\nom-version-build</code>, déjà extrait par une installation), sinon dans l'archive <code>.tar.bz2</code> du canal, décompressée en mémoire par son décodeur bzip2 et tar (rien n'est écrit) ; une archive distante qui n'est pas dans le cache n'est pas téléchargée pour cela. Le paquet <b>python</b> d'OS2-Zero, qui n'est qu'un lanceur, n'a pas de <code>METADATA</code> : la boîte montre ce que donnent le repodata et <code>about.json</code> (licence PSF-2.0, site), « (non fourni) » pour l'auteur et « (description non fournie par le paquet) ». Les textes des paquets sont en UTF-8 : CONDA les convertit en page de code 850 (lettres accentuées latines ; « ? » pour les autres écritures, les guillemets typographiques deviennent <code>"</code>). Un paquet absent des canaux donne la boîte avec le message de conda dans la zone de texte.

<b>Corrigé en passant (CONDA) :</b> dans la sortie <code>--json</code> de <code>conda search</code> (et de <code>conda env list</code> et <code>conda config --show</code>), un guillemet typographique (U+201C, U+201D) converti en <code>"</code> pour la page 850 fermait la chaîne JSON : la description d'idna s'arrêtait à sa dixième ligne (« referred to as “IDNA 2008” »). Ce caractère est maintenant protégé (<code>\"</code>).

Mode <code>/TEST</code> : <code>ZCONDA /TEST</code> (sans fenêtre, résultats sur COM1) lance CONDA.EXE comme l'interface et vérifie 34 points : fiche d'appdirs 1.4.4 (auteur Trent Mick et son courriel, licence MIT, site, canal zero, date 2020-10-19 11:54 UTC, dépendance python, description de 7 807 octets en 265 lignes, aucune ligne plus large que la zone, responsable à la fin), de python 3.8.20 (auteur « (non fourni) », licence PSF-2.0), de pyparsing (auteur tiré de <code>Author-email</code>, sources), d'idna (description entière malgré ses guillemets typographiques) et d'un paquet absent (message d'erreur sans plantage), plus la conversion des dates et des tailles.

Essais dans QEMU (CD en direct, 640 × 480) : <code>ZCONDA /TEST</code> : 34 essais, 0 échec ; dans ZeroConda, filtre Non installés : Propriétés d'appdirs par le menu du bouton droit (lu dans l'archive du paquet), défilement au clavier (Page suiv., Fin) et à la barre de défilement, Échap ; python par Entrée ; idna par un double clic sur le nom ; puis appdirs marqué et installé par Appliquer, filtre Installés : le menu du bouton droit (comme sur la capture de la demande) avec Propriétés..., la fiche d'appdirs installé (« Installé dans l'environnement base », lue dans le cache <code>pkgs</code>), celle de python par le menu Paquets → Propriétés du paquet. Sous Linux, la version Free Pascal de CONDA donne la même fiche (<code>conda search appdirs==1.4.4 --info</code> et <code>--json</code>).

<img width="640" height="480" alt="OS2-Zero : ZeroConda, menu du bouton droit d'un paquet installé avec Propriétés..." src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ZCONDA_PROPMENU.png" />
<img width="640" height="480" alt="OS2-Zero : ZeroConda, Propriétés d'appdirs : auteur, version, date, licence et description complète" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ZCONDA_PROPRIETES.png" />
<img width="640" height="480" alt="OS2-Zero : ZeroConda, Propriétés de python (paquet sans METADATA : auteur non fourni)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ZCONDA_PROP_PYTHON.png" />

## Atelier de ressources (APPS/WORKSHOP.PAS)


Le dossier <b>Developer Kit</b> contient l'objet <b>Atelier de ressources</b> (WORKSHOP.EXE) : le portage sur Presentation Manager de <b>WORKSHOP.PAS</b> du dépôt <b>DEV-COOLS</b>, un éditeur de ressources Windows dans l'esprit de Resource Workshop. L'original était une charpente en mode graphique VGA (fenêtres, menus et souris dessinés à la main, lecture partielle des .RC et des .RES 32 bits, 25 points marqués TODO) ; le portage remplace l'interface par celle d'OS/2 Warp 3 (barre de menus d'OS/2 avec mnémoniques et raccourcis, boîtes de dialogue grises, menus contextuels au bouton 2) et termine les 25 points. La fenêtre tient dans 640 × 480 en 16 couleurs ; tout est dessiné dans une image en mémoire recopiée par <code>GpiDrawBits</code>.

<img width="640" height="480" alt="L'Atelier de ressources : l'arbre du projet CARNET.RC et l'éditeur de dialogues (IDD_OPTIONS), un bouton radio choisi" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WORKSHOP_DIALOGUE.png" />

<ul>
	<li><b>Fenêtre</b> : à gauche l'arbre du projet (Dialogues, Menus, Tables de chaînes, Accélérateurs, Version, Bitmaps, Icônes, Curseurs, Curseurs animés, Données et types définis par l'utilisateur, avec leur nombre), branches ouvertes par [+]/[-], Entrée ou les flèches, ressource déplacée à la souris ou par Ctrl+Haut / Ctrl+Bas, menu contextuel ; à droite l'éditeur de la ressource choisie, avec sa barre de titre (type, nom, langue) ; en bas la ligne d'état. Le menu <b>Fenêtre</b> garde les huit dernières ressources ouvertes (Ctrl+F6 : suivante).</li>
	<li><b>Dialogues</b> : éditeur visuel (une unité de dialogue = 2 points ; un dialogue trop grand pour l'éditeur est montré à l'échelle 1, texte en 4 × 8 points), boîte à outils de 13 boutons (choix, bouton, bouton par défaut, case à cocher, bouton radio, groupe, texte, zone de saisie, liste, liste déroulante, barre de défilement, icône, contrôle personnalisé), déplacement et poignées (aussi pour le dialogue lui-même), sélection multiple (Maj+clic, rectangle élastique), flèches du clavier, grille avec magnétisme, alignements, même largeur ou hauteur, ordre de tabulation, propriétés du contrôle (double-clic) et du dialogue. <b>Contrôle → Essayer</b> (Ctrl+T) construit le dialogue avec de vrais contrôles de PM.</li>
	<li><b>Menus</b> : liste des articles avec leur niveau, aperçu de la barre et du menu déroulant, propriétés (texte, raccourci après <code>\t</code>, identificateur, GRAYED, INACTIVE, CHECKED, MENUBREAK, MENUBARBREAK, HELP), insertion d'un article, d'un sous-menu ou d'un séparateur, déplacement, niveau (Ctrl+Gauche / Ctrl+Droite), tri ; <b>Essayer</b> ouvre une fenêtre de PM avec le vrai menu et dit quelle commande a été choisie.</li>
	<li><b>Tables de chaînes</b>, <b>accélérateurs</b> (VIRTKEY ou ASCII, ALT, CONTROL, SHIFT, NOINVERT), <b>VERSIONINFO</b> (champs fixes, blocs StringFileInfo, Translation) et <b>données</b> (RCDATA, types personnalisés, HTML, manifeste... en hexadécimal, ligne de 16 octets modifiée, insérée ou supprimée).</li>
	<li><b>Bitmaps, icônes et curseurs</b> : dix outils (crayon, ligne, rectangle, rectangle plein, ellipse, ellipse pleine, remplissage, pipette, gomme, point chaud), loupe automatique ou par + et -, palette de l'image (double-clic : changer une couleur), couleur des deux boutons de la souris, couleurs transparente (T) et inverse (I) des icônes, 1 à 32 bits par point, plusieurs images par icône ou curseur (onglets), curseurs animés .ANI avec aperçu animé ; Image → Taille, Nombre de couleurs, Retourner, Rotation, Inverser, Effacer.</li>
	<li><b>Identificateurs</b> (Ctrl+I) : les <code>#define</code> du script et du .H, ajout, modification, suppression, références ; un nom nouveau tapé dans une boîte de propriétés devient un identificateur. <b>Rechercher</b> (Ctrl+F) dans tout le projet ; <b>Vérifier le projet</b> (Ctrl+E) : identificateurs, commandes, touches et chaînes en double, contrôles hors du dialogue, icônes ou menus absents...</li>
	<li><b>Fichiers</b> : scripts .RC (préprocesseur <code>#include</code>, <code>#define</code>, <code>#if</code>..., <code>#pragma code_page</code> 1252 ou 850, DIALOG/DIALOGEX, MENU/MENUEX et tous les types), écrits avec leur .H et les images à côté (ou en hexadécimal dans le script) ; binaires .RES 16 bits (Windows 3.x) et 32 bits (Win32), lus et écrits (<b>Fichier → Compiler en .RES</b>, F9) ; .ICO, .CUR, .ANI, .BMP ouverts comme projet d'une ressource ; <b>importation</b> des ressources Macintosh (fourche brute, AppleDouble, MacBinary : ICON, ICN#, icl4/8, ics, CURS, PICT, MENU, DLOG/DITL, STR, STR#, vers) et des fichiers GEM .RSC (arbres de dialogue, barre de menus, icônes, images, chaînes libres) ; <b>Fichier → Exporter un script OS/2</b> écrit un .RC pour le compilateur de ressources d'OS/2 (DLGTEMPLATE, MENU, STRINGTABLE, ACCELTABLE, POINTER, ICON, BITMAP, coordonnées retournées).</li>
	<li><b>Édition</b> : Annuler et Rétablir sur 32 niveaux (une copie de la ressource par modification), Couper, Copier, Coller de ressources entières, de contrôles, d'articles de menu, de chaînes, d'accélérateurs et d'images ; le script .RC d'une ressource copiée va aussi dans le presse-papiers de PM. Quatre fichiers récents et les options (grille, magnétisme, .RES 32 bits, page de codes, images dans le script) sont gardés dans WORKSHOP.INI.</li>
</ul>

Lancé sans fichier, le programme se place dans <b>C:\WORKSHOP</b>, où se trouvent les exemples (<code>IMAGE/WORKSHOP</code> du dépôt) : le projet <b>CARNET.RC</b> (avec CARNET.H, ATELIER.ICO, CRAYON.CUR, ATTENTE.ANI et MAISON.BMP : deux dialogues, un menu, des accélérateurs, une table de chaînes, VERSIONINFO, RCDATA et une ressource personnalisée), le même projet compilé en CARNET.RES (32 bits) et CARNET16.RES (16 bits) et exporté pour OS/2 en CARNETO2.RC, un fichier GEM (GEMDEMO.RSC) et des ressources Macintosh (MACDEMO.RSR).

<b>Essais</b> : <code>WORKSHOP /TEST</code> fait 100 essais du moteur sans fenêtre et écrit le résultat sur COM1 : lecture et réécriture identique des .RC et des .RES 16 et 32 bits pour chaque type, préprocesseur, pages de codes, icônes, curseurs, .ANI et bitmaps, importation Macintosh et GEM (puis RC → RES identique), export OS/2, vérification, éditions simulées (contrôle ajouté, annulation, menu, chaînes, remplissage d'une icône), WORKSHOP.INI. Dans QEMU : <b>100 réussis, 0 échec</b>. Le même moteur se compile aussi avec Free Pascal (<code>fpc -Mtp</code>) pour un essai sous Linux, et <code>WORKSHOP /EXEMPLES dossier</code> (version Free Pascal) écrit les exemples.

<b>Limites</b> : 400 ressources, 120 contrôles par dialogue, 250 articles par menu, 1000 chaînes par table (une table par langue), 16 images par icône, images jusqu'à 256 × 256 (une image PNG d'icône est gardée telle quelle mais ne se modifie pas). L'essai d'un dialogue montre des contrôles de PM, qui ressemblent aux contrôles de Windows sans en avoir tous les styles. Le collage d'une image ne vient que du presse-papiers de l'atelier (pas de bitmap de PM).

<table>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WORKSHOP_ESSAI.png" width="400" alt="Contrôle → Essayer : le dialogue Préférences construit avec de vrais contrôles de PM"><br><i>Essayer un dialogue (Ctrl+T) : de vrais contrôles de PM</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WORKSHOP_PROPRIETES.png" width="400" alt="Propriétés d'un bouton radio : texte, identificateur, classe, position, styles"><br><i>Propriétés d'un contrôle (double-clic)</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WORKSHOP_MENU.png" width="400" alt="L'éditeur de menus : aperçu de la barre et du menu Fichier, liste des articles"><br><i>L'éditeur de menus et son aperçu</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WORKSHOP_ESSAIMENU.png" width="400" alt="Essai du menu IDM_PRINCIPAL : le menu Edition ouvert dans une fenêtre de PM"><br><i>Essayer le menu (Ctrl+T)</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WORKSHOP_ICONE.png" width="400" alt="L'éditeur d'icônes : IDI_ATELIER à la loupe, palette, couleurs transparente et inverse, aperçu"><br><i>L'éditeur d'icônes (deux images : 32 × 32 et 16 × 16)</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WORKSHOP_VERSION.png" width="400" alt="La ressource VERSIONINFO : champs fixes et bloc 0C0C04E4"><br><i>VERSIONINFO</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WORKSHOP_CHAINES.png" width="400" alt="La table de chaînes en français (Canada)"><br><i>Une table de chaînes</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WORKSHOP_IDENT.png" width="400" alt="Ressource → Identificateurs : les 34 #define du projet et leurs références"><br><i>Les identificateurs du projet (Ctrl+I)</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WORKSHOP_FICHIER.png" width="400" alt="Le menu Fichier : compiler en .RES, exporter un script OS/2, importer, fichiers récents"><br><i>Le menu Fichier</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WORKSHOP_GEM.png" width="400" alt="GEMDEMO.RSC ouvert : le formulaire GEM devenu dialogue"><br><i>Un fichier GEM (.RSC) ouvert</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WORKSHOP_BUREAU.png" width="400" alt="L'objet Atelier de ressources dans le dossier Developer Kit"><br><i>L'objet Atelier de ressources dans le dossier Developer Kit</i></td>
		<td></td>
	</tr>
</table>

## Perl Developer (APPS/PERLDEV.PAS) (nouveau, demande 220)

**Perl Developer** (`PERLDEV.EXE`, [APPS/PERLDEV.PAS](https://github.com/gladir/OS2-0/blob/main/APPS/PERLDEV.PAS)) est l'environnement de développement Perl du dossier **Developer Kit**. Il a les menus, les boîtes de dialogue grises et l'apparence d'OS/2 Warp, et plusieurs fenêtres d'édition dans sa fenêtre principale (MDI : Fenêtre → Cascade, Mosaïque, Suivante, Liste, et la liste des fenêtres au bas du menu). Il reprend la charpente de [Zero Node.js Developer](#zero-nodejs--npm-npx-et-zero-nodejs-developer-nouveau).

L'EDI ne contient pas d'interprète Perl. Il lance **PERL.EXE** (la commande `perl` d'OS2-Zero, `PERL.PAS`) comme on le fait à l'invite de commandes, et lit ce qu'il écrit. Il lance aussi **CPAN.EXE** (`CPAN.PAS`) pour les modules. Les deux programmes sont cherchés dans les Options, puis dans le `PATH`, puis à côté de l'EDI, puis dans `C:\`. CPAN.EXE est facultatif : sans lui, les commandes CPAN sont grisées dans le menu et dans la barre d'outils.

<img width="640" height="480" alt="OS2-Zero : Perl Developer, coloration d'un script Perl (variables, chaînes, expression régulière, here-doc, POD)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PERLDEV.png" />

<ul>
	<li><b>Fichiers</b> : Fichier → Nouveau, six modèles (script .pl, module .pm, tests Test::More .t, script CGI .cgi, lecture de l'entrée standard, documentation POD), Ouvrir, <b>Exemples</b> (la boîte Ouvrir dans <code>C:\PERL</code>), Ouvrir un dossier (arbre de l'explorateur), Enregistrer, Enregistrer sous (<code>.pl .pm .t .cgi</code> ; sans extension, <code>.pl</code> est ajouté), Tout enregistrer, fichiers et dossiers récents. Les fichiers sont lus et écrits en UTF-8 (avec ou sans BOM) ou en page 850 ; la fin de ligne LF ou CR LF est gardée.</li>
	<li><b>Coloration du Perl</b> : mots réservés (<code>my</code>, <code>sub</code>, <code>foreach</code>, <code>use</code>, <code>package</code>...), fonctions courantes (<code>print</code>, <code>split</code>, <code>push</code>, <code>open</code>...), variables <code>$x</code>, <code>@t</code>, <code>%h</code>, <code>&amp;f</code> (aussi <code>$#t</code> et <code>$_[0]</code>), chaînes simples et doubles (les variables et les séquences <code>\n</code> des chaînes doubles sont colorées), <code>q() qq() qw() qx()</code>, here-docs <code>&lt;&lt;"FIN"</code>, <code>&lt;&lt;'FIN'</code>, <code>&lt;&lt;FIN</code> et <code>&lt;&lt;~FIN</code>, commentaires <code>#</code>, POD de <code>=pod</code> (ou <code>=head1</code>...) à <code>=cut</code>, expressions régulières <code>m//</code>, <code>s///</code>, <code>qr//</code>, <code>tr///</code>, <code>y///</code> et <code>/.../</code> après <code>=~</code>, <code>split</code> ou une parenthèse, nombres (<code>0x1F</code>, <code>1_000</code>, <code>1.5e3</code>), <code>__END__</code>. Trois thèmes : Standard, Papier, Sans coloration.</li>
	<li><b>Édition</b> : Couper, Copier, Coller par le presse-papiers de PM, Annuler et Rétablir sur plusieurs niveaux, Rechercher, Remplacer, Aller à la ligne, Commenter (<code>#</code>, Ctrl+K) et Décommenter (Ctrl+U), décalage de bloc (Tab, Maj+Tab), retrait automatique après une accolade, accolade correspondante (Ctrl+B), numéros de ligne.</li>
	<li><b>Exécuter</b> : Vérifier la syntaxe (<code>perl -c</code>, F9), Exécuter (<code>perl fichier.pl arguments</code>, F5), Exécuter avec <code>-w</code> (Ctrl+F5), Arguments... (Ctrl+R, <code>@ARGV</code>), Entrée standard... (un fichier lu par <code>STDIN</code>, passé par <code>&lt; fichier</code>), Exécuter dans une fenêtre OS/2 (<code>CMD /K perl ...</code> : pour un script qui dessine l'écran ou attend des touches ; l'invite reste ouverte à la fin), Évaluer une ligne (<code>perl -e</code>, Ctrl+E), Envoyer la fin de fichier, Arrêter (Maj+F5). Le script est enregistré avant d'être lancé (option).</li>
	<li><b>Fenêtre Sortie</b> : <code>STDOUT</code> et <code>STDERR</code> du script arrivent en direct, sans geler le bureau : le script tourne dans un pseudo-terminal du noyau, lu par un fil séparé. Les messages <code>... at fichier.pl line N.</code> de <code>die</code>, <code>warn</code> et des erreurs de syntaxe sont soulignés : un double-clic place le curseur sur la ligne N du source (F8 / Maj+F8 : message suivant ou précédent). La ligne de l'erreur est marquée en rouge dans l'éditeur : après <code>perl -c</code>, la première erreur ; après une exécution, la dernière (le <code>die</code> qui a arrêté le script, après les <code>warn</code>). La zone <b>Entrée</b> au bas de la Sortie envoie une ligne à <code>STDIN</code> (<code>&lt;STDIN&gt;</code>), et le bouton <b>Fin (^Z)</b> (ou Ctrl+Z / Ctrl+D dans la Sortie) la fin de fichier. Sans script en cours, la zone lance une commande (<code>perl -v</code>, <code>dir</code>, <code>cls</code>...).</li>
	<li><b>Code de sortie</b> : le pseudo-terminal ne le rend pas ; le script est donc lancé par <code>CMD.EXE /C "PERL.EXE ... &amp; ECHO [[PERLDEV-EXIT %ERRORLEVEL%]]"</code>. La ligne de cette marque est retirée de la Sortie et le code est affiché à la fin : <code>[Terminé en 0,2 s, code de sortie 255 : erreur]</code>.</li>
	<li><b>Outils</b> : <b>CPAN</b> ouvre le shell de CPAN.EXE dans une fenêtre OS/2 (<code>cpan&gt;</code>) ; <b>Installer un module CPAN...</b> lance <code>cpan install Module</code> dans la Sortie ; Fenêtre de commandes (CMD.EXE dans le répertoire du script) ; <code>perl -v</code> ; <code>perl -V</code> ; Options.</li>
	<li><b>Options</b> (gardées dans OS2.INI, application PERLDEV) : chemins de PERL.EXE et CPAN.EXE, dossiers <code>-I</code> (séparés par <code>;</code>), options de perl, répertoire de travail, arguments, police (système 8 × 16, normale ou grasse), tabulations, thème, enregistrer avant F5, effacer la Sortie, numéros de ligne.</li>
	<li><b>Aide</b> : F1 sur un mot du source ouvre l'aide des <b>fonctions Perl courantes</b> à sa rubrique (environ 90 fonctions : <code>print</code>, <code>split</code>, <code>sprintf</code>, <code>open</code>, <code>push</code>, <code>sort</code>, <code>map</code>, <code>grep</code>...) ; sans rubrique, l'aide de l'EDI. Aussi : Aide de l'EDI (Ctrl+F1), Rappel du langage Perl (Maj+F1, un script commenté et coloré), Raccourcis clavier, <code>perl -h</code>, À propos.</li>
</ul>

<table>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PERLDEV_FENETRES.png" width="400" alt="Perl Developer : plusieurs sources en cascade"><br><i>Plusieurs sources (Fenêtre → Cascade) et la Sortie</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PERLDEV_ERREUR.png" width="400" alt="Perl Developer : warn et die, liens at DIE.PL line N"><br><i>F5 : <code>warn</code> et <code>die</code> ; double-clic sur « line 7 » : la ligne 7 du source</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PERLDEV_ENTREE.png" width="400" alt="Perl Developer : script qui lit STDIN, zone Entrée"><br><i>Script qui lit <code>&lt;STDIN&gt;</code> : la zone Entrée lui envoie une ligne</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PERLDEV_AIDE.png" width="400" alt="Perl Developer : F1 sur print"><br><i>F1 sur <code>print</code> : aide des fonctions Perl courantes</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PERLDEV_CPAN.png" width="400" alt="Perl Developer : shell de CPAN dans une fenêtre OS/2"><br><i>Outils → CPAN : shell de CPAN.EXE dans une fenêtre OS/2</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PERLDEV_OPTIONS.png" width="400" alt="Perl Developer : Outils, Options"><br><i>Outils → Options (tient dans 640 × 480)</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PERLDEV_DOSSIER.png" width="400" alt="L'objet Perl Developer dans le dossier Developer Kit"><br><i>L'objet Perl Developer dans le dossier Developer Kit</i></td>
		<td></td>
	</tr>
</table>

**Essais.** `PERLDEV /TEST` (essais internes, résultats sur COM1 : coloration, UTF-8, positions « at X line N », marque du code de sortie, édition, arguments) : 38 essais réussis dans QEMU. Les captures ont été faites dans QEMU **avec un faux PERL.EXE et un faux CPAN.EXE de banc d'essai** (écrits pour respecter le contrat de PERL.EXE : `perl -c` qui répond « syntax OK » ou « syntax error at X line N », messages « at X line N. », lecture de STDIN, code de sortie) et des scripts d'essai rangés dans `C:\PERL`, parce que PERL.PAS et CPAN.PAS étaient écrits en même temps (demande 219). Ce qui a été vérifié dans QEMU : F9, F5 avec arguments et lecture de STDIN par la zone Entrée, fin de fichier (^Z), redirection de STDIN depuis un fichier, code de sortie lu par la marque de CMD.EXE (3 et 255), double-clic sur « line N », `perl -e` (une ligne avec des guillemets passe par un fichier `PERLDEVE.PL`, CMD.EXE ne transmettant pas `\"`), Exécuter dans une fenêtre OS/2, CPAN dans une fenêtre OS/2, Installer un module, F1 sur un mot, Mosaïque et Cascade, Options (police grasse).

<b>Nouveau (demande 219).</b> PERL.EXE et CPAN.EXE existent maintenant : Perl Developer lance le vrai <a href="#zero-perl-perlpas-et-zero-cpan-cpanpas-nouveau-demande-219">Zero Perl</a>. Essai dans QEMU avec C:\PERL\ENTREE.PL : F9 répond « Syntaxe correcte. » (<code>PERL -c</code>), F5 lance le programme dans la fenêtre Sortie, deux lignes tapées dans la zone Entrée arrivent sur STDIN, une ligne vide termine et le code de sortie 0 est lu.

<img width="640" height="480" alt="OS2-Zero : Perl Developer exécute ENTREE.PL avec PERL.EXE, lignes lues sur STDIN par la zone Entrée" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PERL_PERLDEV.png" />

## Python Developer (APPS/PYDEV.PAS) (nouveau, demande 226)

**Python Developer** (`PYDEV.EXE`, [APPS/PYDEV.PAS](https://github.com/gladir/OS2-0/blob/main/APPS/PYDEV.PAS)) est l'environnement de développement Python du dossier **Developer Kit**. Il a les menus (Fichier, Édition, Rechercher, Affichage, Exécuter, Déboguer, Outils, Fenêtre, Aide, avec mnémoniques), les boîtes de dialogue grises et l'apparence d'OS/2 Warp, et plusieurs fenêtres dans sa fenêtre principale (MDI : sources, Sortie, Console Python, Explorateur ; Fenêtre → Cascade, Mosaïque, Suivante, Liste, et la liste des fenêtres au bas du menu). Il reprend la charpente de [Zero Node.js Developer](#zero-nodejs--npm-npx-et-zero-nodejs-developer-nouveau).

L'EDI ne contient pas d'interprète : il lance **PYTHON3.EXE** (le [Python 3](Programmes-Outils-IA) d'OS2-Zero, `APPS/PYTHON3.PAS`, compatible CPython 3.8) comme on le fait à l'invite de commandes (`python3 fichier.py`, `python3 -m module`, `python3 -i`), et lit ce qu'il écrit. PYTHON3.EXE est cherché dans les Options, puis dans le `PATH`, à côté de l'EDI et dans `C:\`.

<img width="640" height="480" alt="OS2-Zero : Python Developer, explorateur, sources en cascade, Sortie et Console Python" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PYDEV.png" />

<ul>
	<li><b>Fichiers</b> : Fichier → Nouveau (Ctrl+N), six modèles (programme avec <code>main</code>, module de fonctions documentées, classe, programme interactif avec <code>input()</code>, tests <code>unittest</code>, texte), Ouvrir (Ctrl+O), <b>Ouvrir un dossier</b> (fenêtre Explorateur : arbre des sources, sans <code>__pycache__</code> ni <code>.git</code> ; double-clic ou Entrée : ouvrir, bouton Exécuter : lancer le .py choisi), <b>Exemples</b> (la boîte Ouvrir dans <code>C:\PYTHON</code>), Enregistrer, Enregistrer sous (sans extension : <code>.py</code>), Enregistrer tout, fichiers et dossiers récents. Lancé sans fichier, l'EDI se place dans <code>C:\PYTHON</code>. Les sources sont lus et écrits en UTF-8 (avec ou sans BOM) ou en page 850 ; la fin de ligne LF ou CR LF est gardée.</li>
	<li><b>Coloration de Python</b> : mots réservés, fonctions et types intégrés (<code>print</code>, <code>len</code>, <code>range</code>, <code>self</code>...), exceptions intégrées (<code>ValueError</code>...), nom défini après <code>def</code> et <code>class</code>, décorateurs (<code>@property</code>), chaînes simples et triples sur plusieurs lignes, préfixes <code>r b u f</code> (séquences <code>\n</code> colorées, sauf dans une chaîne brute), <b>f-strings</b> (les champs entre accolades sont colorés comme du code, la spécification de format comme une chaîne), nombres (<code>0x1F</code>, <code>1_000</code>, <code>1.5e3j</code>), commentaires <code>#</code>. Trois thèmes : Standard, Papier, Sans coloration.</li>
	<li><b>Édition</b> : Couper, Copier, Coller par le presse-papiers de PM, Annuler et Rétablir sur plusieurs niveaux, Rechercher, Remplacer, Aller à la ligne, <b>retrait automatique de Python</b> (un niveau de plus après une ligne qui finit par <code>:</code> ou par une parenthèse ouvrante, hors commentaire ; un niveau de moins après <code>return</code>, <code>pass</code>, <code>break</code>, <code>continue</code>, <code>raise</code> ; <code>else:</code>, <code>elif ...:</code>, <code>except:</code>, <code>finally:</code> se réalignent sur leur <code>if</code> ou leur <code>try</code> à la frappe du <code>:</code>), tabulations de 4 espaces (option), Commenter (<code>#</code>, Ctrl+K ou Ctrl+/) et Décommenter (Ctrl+U), décalage de bloc (Tab, Maj+Tab), parenthèse correspondante (Ctrl+B), numéros de ligne.</li>
	<li><b>Exécuter</b> : Exécuter (<code>python fichier.py</code>, F5), Exécuter avec des arguments (Ctrl+F5 ou Ctrl+R, <code>sys.argv</code>), Exécuter un module (<code>python -m</code>, ex. <code>unittest</code>), Commande python... (une ligne d'options libre), <b>Vérifier la syntaxe</b> (<code>python -m py_compile</code>, Ctrl+F9 : la première erreur est atteinte dans le source), Arrêter (Maj+F5). Les sources modifiés sont enregistrés avant (option) ; un source sans nom demande d'abord le sien.</li>
	<li><b>Fenêtre Sortie</b> : la sortie du programme arrive en direct sans geler le bureau (PYTHON3.EXE tourne dans un pseudo-terminal du noyau, lu par un fil séparé), avec les couleurs ANSI. Au lancement par F5, la Sortie devient active : sa zone <b>Entrée</b> envoie les lignes tapées au programme (<code>input()</code>), Ctrl+D la fin de fichier, Ctrl+C l'arrête ; si rien n'a été tapé, la main revient au source à la fin. Les lignes <code>File "...", line N</code> des tracebacks sont soulignées : un clic place le curseur sur la ligne N du fichier (Ctrl+F8 / Ctrl+F7 : position suivante ou précédente). La ligne du cadre le plus intérieur d'un fichier du programme est marquée en rouge dans l'éditeur, et la barre d'état montre l'exception (« ZeroDivisionError: division by zero ») ; pour une SyntaxError, la colonne vient du chapeau <code>^</code>. Sans programme en cours, la zone lance une commande : <code>python ...</code>, <code>conda ...</code>, <code>cls</code>, un programme du système ou une commande de CMD.EXE.</li>
	<li><b>Console Python</b> (F11) : l'invite interactive <code>python -i</code> dans sa propre fenêtre, à côté de la Sortie (les deux se partagent le bas de la fenêtre principale) ; historique (flèches), boutons Redémarrer, Arrêter, Effacer, Copier. Exécuter dans la console (<code>python -i fichier.py</code> : les variables du programme restent consultables) et Envoyer la sélection à la console (Ctrl+Entrée, ou la ligne du curseur). Si la console est arrêtée (<code>exit()</code>), Entrée la relance.</li>
	<li><b>Accents</b> : le pseudo-terminal du noyau traduit l'écran de la session (page 850) en UTF-8, et PYTHON3 écrit déjà de l'UTF-8 ; l'EDI reconnaît ce double encodage et affiche « plaît », « Répertoire »... correctement, tout en gardant telle quelle la sortie d'un programme en page 850 (DIR). À l'inverse, une ligne accentuée tapée dans la zone Entrée est envoyée à PYTHON3 en UTF-8.</li>
	<li><b>Outils</b> : <b>ZeroConda</b> (le gestionnaire de paquets Python du Developer Kit), Commande conda..., Fenêtre de commandes (CMD.EXE dans le dossier du fichier), Version de Python (<code>python -V</code>, puis <code>sys.version</code> et <code>sys.path</code>), Options.</li>
	<li><b>Options</b> (gardées dans OS2.INI, application PYDEV) : chemin de PYTHON3.EXE, options de python (ex. <code>-u -X dev</code>), arguments et répertoire de F5, tabulations (taille, tabulations dans le fichier), thème, enregistrer avant F5, effacer la Sortie, numéros de ligne ; aussi la barre d'outils, la barre d'état, les fichiers et dossiers récents.</li>
	<li><b>Aide</b> : <b>F1 sur un mot</b> du source donne sa signature et son rôle (environ 80 fonctions intégrées, mots réservés et modules courants : <code>print</code>, <code>range</code>, <code>sum</code>, <code>open</code>, <code>enumerate</code>, <code>math</code>, <code>os</code>...) ; sans rubrique, l'aide de l'EDI. Aussi : Aide de l'EDI, Rappel du langage Python (Maj+F1, un programme commenté et coloré), Fonctions intégrées et modules, Raccourcis clavier, <code>python --help</code>, À propos.</li>
</ul>

<table>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PYDEV_ERREUR.png" width="400" alt="Python Developer : traceback de ERREUR.PY, clic sur line 11"><br><i>F5 sur ERREUR.PY : traceback souligné, clic sur « line 11 » : la ligne 11 du source</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PYDEV_ENTREE.png" width="400" alt="Python Developer : QUESTION.PY lit input() par la zone Entrée"><br><i>QUESTION.PY : <code>input()</code> lit la zone Entrée de la Sortie (accents justes)</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PYDEV_CONSOLE.png" width="400" alt="Python Developer : console Python agrandie"><br><i>Console Python (F11), agrandie : <code>def</code> sur plusieurs lignes, compréhension de liste</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PYDEV_AIDE.png" width="400" alt="Python Developer : F1 sur sum"><br><i>F1 sur <code>sum</code> : signature et rôle</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PYDEV_EXPLORATEUR.png" width="400" alt="Python Developer : explorateur du dossier C:\PYTHON"><br><i>Fichier → Ouvrir un dossier : l'explorateur de <code>C:\PYTHON</code></i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PYDEV_APROPOS.png" width="400" alt="Python Developer : boîte À propos"><br><i>Aide → À propos (les deux serpents dessinés en GPI)</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PYDEV_DOSSIER.png" width="400" alt="L'objet Python Developer dans le dossier Developer Kit"><br><i>L'objet Python Developer dans le dossier Developer Kit</i></td>
		<td></td>
	</tr>
</table>

**Exemples** (`IMAGE/PYTHON`, copiés dans `C:\PYTHON`) : BONJOUR (arguments, `sys.version`), FIBO (récursion, `lru_cache`, générateurs), CLASSES (héritage, propriétés, `__lt__`), ERREUR (traceback sur trois appels), QUESTION (`input()`, jeu du nombre secret), FICHIERS (écrire, relire, `os.listdir`), MOTS (dictionnaires, ensembles, compréhensions), PREMIERS (crible d'Ératosthène, `time`), TRI (trois tris comparés à `sorted`), TESTS (`unittest`), PAS (programme à suivre pas à pas). Tous ont été exécutés avec PYTHON3 (version Linux de `APPS/PYTHON3.PAS`) et donnent la sortie attendue.

**Essais.** `PYDEV /TEST` (essais internes, résultats sur COM1 : coloration, UTF-8 simple et double, positions des tracebacks, lignes d'exception, séquences ANSI, deux canaux Sortie et Console, retrait automatique, commentaires, aide d'un mot) : 41 essais réussis dans QEMU. Vérifié dans QEMU avec le vrai PYTHON3.EXE : F5 sur ERREUR.PY (traceback, ligne marquée, clic sur une ligne File), QUESTION.PY avec la zone Entrée, console Python (F11), fichier sans nom enregistré puis exécuté, Ouvrir un dossier et double-clic dans l'explorateur, F1 sur un mot, Outils → Options et Version de Python, À propos, l'objet du dossier Developer Kit.

### Débogueur (nouveau, demande 227)

Le menu **Déboguer** (entre Exécuter et Outils) et cinq boutons de la barre d'outils suivent un programme Python ligne par ligne. L'EDI lance <code>PYTHON3 -X pydevdbg=PREFIXE fichier.py</code> (voir le crochet du débogueur dans [Python 3](Programmes-Outils-IA)) : le programme tourne dans la fenêtre Sortie comme avec F5 (sa sortie et <code>input()</code> par la zone Entrée marchent pendant le débogage), et les deux programmes s'échangent de petits fichiers texte (<code>PYDEVDBG.CMD</code> / <code>.OUT</code>, dans le dossier de PYDEV.EXE ou à défaut <code>C:\</code>) lus à la minuterie : le bureau ne gèle pas pendant que le programme est arrêté.

<img width="640" height="480" alt="OS2-Zero : Python Developer arrêté sur un point d'arrêt conditionnel, variables, pile d'appels, espions et liste des points d'arrêt" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PYDEV_DEBUG.png" />

<ul>
	<li><b>Commandes</b> : Démarrer le débogage (Maj+F7 : jusqu'au premier point d'arrêt), Continuer (F5), Pas à pas détaillé (F7 : entre dans les fonctions), Pas à pas principal (F8 : passe par-dessus les appels), Sortir de la fonction (Maj+F8 : s'arrête sur la ligne de l'appel, dans l'appelant), Exécuter jusqu'au curseur (F4), Arrêter (Maj+F5). F7 et F8 démarrent aussi le programme, arrêté sur sa première ligne (F4 : arrêté sur la ligne du curseur) ; F5 le lance sous le débogueur dès qu'un fichier a un point d'arrêt. Les commandes inutiles dans l'état présent sont grisées dans le menu et hachurées dans la barre d'outils.</li>
	<li><b>Points d'arrêt</b> : F9, ou un clic dans la marge (à gauche des numéros de ligne), pose ou enlève un point d'arrêt sur la ligne : un disque rouge dans la marge. <b>Point d'arrêt conditionnel</b> (Maj+F9) : une expression Python (ex. <code>x &gt;= 3</code>) ; le programme ne s'arrête que si elle est vraie (ou si son évaluation échoue : la barre d'état dit alors « erreur dans la condition ») ; le disque porte une barre blanche. Ils suivent l'édition (une ligne insérée ou supprimée au-dessus les déplace), le changement de nom par Enregistrer sous, et peuvent être changés pendant que le programme tourne. Enlever tous les points d'arrêt demande confirmation.</li>
	<li><b>Ligne courante</b> : surlignée en jaune, avec une flèche jaune dans la marge ; le source est ouvert au besoin.</li>
	<li><b>Variables</b> : variables locales du cadre choisi, puis globales du module (sans les modules, fonctions, classes ni noms en <code>__</code>), avec leur type et leur valeur (abrégée au-delà de 150 caractères). Une liste, un tuple, un dictionnaire, un ensemble ou un objet se <b>développe</b> (« + », Entrée, flèche droite, ou le bouton Développer ; jusqu'à 64 éléments) ; Tout réduire. L'état développé est gardé d'un arrêt à l'autre.</li>
	<li><b>Pile d'appels</b> : un cadre par ligne (fonction, fichier, ligne), le plus récent en haut ; un double-clic (ou Entrée) sur un cadre montre ses variables et sa ligne, la ligne jaune restant celle de l'arrêt.</li>
	<li><b>Espions</b> : des expressions Python évaluées à chaque arrêt dans le cadre choisi (Ctrl+W, ou Ajouter : propose le mot du curseur, la sélection ou la variable choisie dans la fenêtre Variables) ; une erreur s'affiche comme <code>&lt;NameError: ...&gt;</code>. Un espion peut appeler une fonction du programme (ex. <code>carre(x + 1)</code>) sans provoquer d'arrêt. Modifier (Entrée), Enlever (Suppr), Tout effacer.</li>
	<li><b>Liste des points d'arrêt</b> (Déboguer → Liste des points d'arrêt) : fichier, ligne et condition ; Aller à (Entrée), Condition..., Enlever (Suppr), Tout enlever.</li>
	<li><b>Disposition</b> : Variables, Pile d'appels et Espions forment une colonne à droite de la fenêtre principale (Variables a la double part) ; la liste des points d'arrêt se range dans le bas, à côté de la Sortie et de la Console ; les sources se partagent le reste. Chaque fenêtre se ferme, se déplace ou s'agrandit comme les autres fenêtres MDI, et se rouvre par le menu Déboguer. Menus contextuels (bouton droit) dans chaque fenêtre, et dans l'éditeur : Point d'arrêt, Exécuter jusqu'ici, Ajouter un espion.</li>
</ul>

<table>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PYDEV_DEBUG_MENU.png" width="400" alt="Python Developer : menu Déboguer"><br><i>Le menu Déboguer, le programme arrêté sur un point d'arrêt (Démarrer grisé)</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PYDEV_DEBUG_PILE.png" width="400" alt="Python Developer : cadre &lt;module&gt; choisi dans la pile d'appels"><br><i>Maj+F8 : retour dans l'appelant (ligne 14) ; double-clic sur <code>&lt;module&gt;</code> : ses variables</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PYDEV_DEBUG_ENTREE.png" width="400" alt="Python Developer : input() pendant le débogage"><br><i>QUESTION.PY sous le débogueur : <code>input()</code> lit la zone Entrée, puis arrêt à la ligne suivante (<code>nom = 'Zoe'</code>)</i></td>
		<td></td>
	</tr>
</table>

**Essais (demande 227).** `PYDEV /TEST` : 53 essais réussis dans QEMU (les 41 précédents, plus 12 pour le débogueur : points d'arrêt posés puis déplacés par une ligne insérée et une ligne supprimée, lecture d'un état de PYTHON3 — pile, variables, éléments d'un dictionnaire, accents UTF-8, espion —, rangées de la fenêtre Variables développées et réduites, chemin d'un fichier de la pile). Vérifié dans QEMU avec le vrai PYTHON3.EXE, sur PAS.PY et QUESTION.PY : point d'arrêt par un clic dans la marge et par F9, F5, F7, F8, Maj+F8 (arrêt dans l'appelant), F4, Maj+F5 pendant un arrêt, point d'arrêt conditionnel (<code>x &gt;= 3</code> : arrêt à x = 3 ; une condition en erreur arrête le programme), espions (dont un appel de fonction et une NameError), développement d'un dictionnaire, double-clic dans la pile d'appels, liste des points d'arrêt, Enlever tous les points d'arrêt, menus contextuels, <code>input()</code> pendant le débogage, états du menu Déboguer. Le protocole de PYTHON3 a aussi été vérifié sous Linux (version Free Pascal) : la suite des arrêts du pas à pas détaillé sur PAS.PY est celle de CPython 3.8.

## Zero Perl (PERL.PAS) et Zero CPAN (CPAN.PAS) (nouveau, demande 219)

**Zero Perl** (`PERL.EXE`, [PERL.PAS](https://github.com/gladir/OS2-0/blob/main/PERL.PAS)) est un interpréteur **Perl 5** écrit en Pascal, en un seul fichier (environ 25 000 lignes), et **Zero CPAN** (`CPAN.EXE`, [CPAN.PAS](https://github.com/gladir/OS2-0/blob/main/CPAN.PAS)) est le clone de la commande **cpan** qui installe les modules du CPAN pour lui. Ce sont des commandes en mode texte (fenêtre OS/2, plein écran ou console série) ; l'environnement graphique est [Perl Developer](#perl-developer-appsperldevpas-nouveau-demande-220). Les deux se compilent par OS2PC avec les autres commandes de la racine, et aussi avec Free Pascal pour des essais sous Linux, où leurs sorties se comparent à celles du vrai perl.

<img width="640" height="480" alt="OS2-Zero : PERL -v et PERL C:\PERL\BONJOUR.PL dans une fenêtre OS/2" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PERL_VERSION.png" />

`PERL -v` garde la première ligne de perl (« This is perl 5, version 38, subversion 2... »), que des scripts et des outils lisent pour connaître la version, mais le reste du texte est propre à Zero Perl : le langage vient de Larry Wall, et Zero Perl est une réalisation en Pascal qui ne contient aucun code source de Perl. Il ne reprend donc pas le paragraphe de licence de perl (Artistic License ou GPL), qui ne s'applique pas à lui.

### Zero Perl : la commande PERL

On l'appelle comme perl : `PERL fichier.pl arguments`, `PERL -e "code"`, `PERL` seul (programme lu sur l'entrée standard). Options : `-e` et `-E` (plusieurs à la suite), `-n`, `-p`, `-l[oct]`, `-a`, `-F/motif/`, `-i[.ext]`, `-c`, `-w`, `-W`, `-X`, `-I rép`, `-M module`, `-m module`, `-x[rép]`, `-s`, `-0[oct]`, `-S`, `-v`, `-V`, `-V:nom`, `-h` (`-C`, `-T` et `-t` sont acceptés ; `-d` est refusé : pas de débogueur). Une erreur s'écrit comme avec perl, « message at fichier line N. », et rend un code de sortie non nul (255 pour `die`) ; `PERL -c` répond « fichier syntax OK ».

<ul>
<li><b>Langage</b> : scalaires (entiers 64 bits, flottants, chaînes), tableaux, hachages, tranches, références et structures imbriquées, références de code et fermetures, <code>my</code>, <code>our</code>, <code>local</code>, <code>state</code>, contexte scalaire et liste, <code>wantarray</code>, prototypes et signatures, paquetages, <code>bless</code>, héritage (<code>@ISA</code>, <code>parent</code>, <code>base</code>), <code>can</code>, <code>isa</code>, <code>AUTOLOAD</code>, <code>DESTROY</code>, <code>overload</code>, <code>eval</code> bloc et chaîne, <code>die</code> avec objet, <code>__WARN__</code> et <code>__DIE__</code>, <code>sprintf</code>, <code>pack</code>/<code>unpack</code>, <code>sort</code>, <code>map</code>, <code>grep</code>, here-docs, <code>q qq qw qr m s tr y</code> et l'interpolation.</li>
<li><b>Expressions régulières</b> : moteur à retour arrière écrit pour Zero Perl : classes, quantificateurs gourmands, paresseux et possessifs, groupes nommés, références arrière, lookahead et lookbehind, <code>\G</code>, modificateurs <code>imsxgcoe</code> et <code>r</code>, <code>@-</code>, <code>@+</code>, <code>%+</code>, <code>pos</code>.</li>
<li><b>Fichiers et système</b> : <code>open</code> (2 et 3 arguments, en mémoire, tubes), <code>print</code>/<code>printf</code>/<code>say</code> vers un descripteur, <code>&lt;FH&gt;</code>, <code>$/</code>, <code>eof</code>, <code>seek</code>, <code>stat</code> et les tests <code>-e -f -d -s</code>..., <code>opendir</code>, <code>glob</code>, <code>unlink</code>, <code>rename</code>, <code>mkdir</code>, <code>%ENV</code>, <code>system</code>, <code>exec</code>, <code>qx</code>, <code>exit</code>.</li>
<li><b>Modules intégrés</b> (dans PERL.EXE) : strict, warnings, utf8, feature, vars, constant, parent, base, lib, overload, Exporter, Carp, Data::Dumper, List::Util, Scalar::Util, POSIX, Cwd, File::Basename, File::Spec, File::Path, File::Copy, File::Find, File::Temp, Getopt::Long, Getopt::Std, Time::Local, Time::HiRes, Text::Wrap, Text::ParseWords, Term::ANSIColor, Test::More, Test::Simple, Digest::MD5, MIME::Base64, JSON::PP, Storable, IO::File, IO::Handle, IPC::Open2, IPC::Open3, English, FindBin, Config, ExtUtils::MakeMaker, blib... Les autres modules se cherchent dans <code>@INC</code> : <code>C:\PERL\SITE\LIB</code> (modules installés par CPAN), <code>C:\PERL\LIB</code>, <code>-I</code>, <code>PERL5LIB</code>.</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : PERL -ne, PERL -le et l'exemple OBJETS.PL" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PERL_EXEMPLES.png" />

**Exemples.** `IMAGE/PERL/*.PL` est copié dans `C:\PERL` (fonction `Exemples PERL` de `KERNEL/BUILD.sh`, et `KERNEL/BUILD.BAT`) ; c'est le dossier qu'ouvre Fichier → Exemples de Perl Developer : BONJOUR (version, arguments), ENTREE (lit STDIN), REGEX, HACHAGES, OBJETS (classes et héritage), FICHIERS, TRI, JSON (JSON::PP), CPANDEMO (utilise un module installé par CPAN, s'il est là) et ERREUR (`eval`, `warn`, `die`, code de sortie 255).

**Pas pris en charge** : <code>format</code>/<code>write</code>, <code>tie</code>, <code>given</code>/<code>when</code>, <code>fork</code>, <code>alarm</code> et les signaux autres que <code>__WARN__</code>/<code>__DIE__</code>, les sockets, <code>#line</code>, <code>%^H</code>, <code>*glob{THING}</code>, l'entrée standard d'un fils lancé par <code>IPC::Open3</code> (ignorée), <code>\"</code> à l'intérieur de <code>@{[ ]}</code> dans une chaîne, les modules XS (code C). Sous OS2-Zero, un processus ne peut pas savoir où sa sortie standard est redirigée : après un <code>qx</code> ou un <code>system</code> dont la sortie est redirigée, PERL.EXE retrouve la redirection donnée par un parent Zero Perl ou Zero CPAN (variable <code>ZPERL_STDOUT</code>), mais une redirection faite par CMD.EXE (<code>PERL x.pl &gt; f</code>) revient à la console après le premier <code>qx</code>.

### Zero CPAN : la commande CPAN

`CPAN Module...` (ou `CPAN install Module...`) télécharge, prépare, teste et installe des modules ; `CPAN` seul ou `CPAN -s` ouvre le shell `cpan>`. Toutes les options de cpan(1) sont reconnues :

<table>
<tr><th>Option</th><th>Effet</th></tr>
<tr><td><code>-a</code></td><td>autobundle : <code>Bundle::Snapshot_AAAA_MM_JJ_NN</code> des modules installés</td></tr>
<tr><td><code>-A</code>, <code>-D</code>, <code>-L</code></td><td>mainteneur d'un module, détails (distribution, versions installée et du CPAN, auteur), modules d'un auteur</td></tr>
<tr><td><code>-c</code>, <code>-C</code></td><td>nettoie la construction ; affiche le fichier Changes</td></tr>
<tr><td><code>-f</code>, <code>-F</code>, <code>-T</code>, <code>-n</code></td><td>force, sans verrou, sans tests, essai à blanc</td></tr>
<tr><td><code>-g</code>, <code>-G</code></td><td>télécharge (et déballe) la distribution dans le répertoire courant</td></tr>
<tr><td><code>-i</code>, <code>-t</code>, <code>-m</code></td><td>installe, teste, prépare (make)</td></tr>
<tr><td><code>-I</code>, <code>-j fichier</code>, <code>-J</code></td><td>local::lib, autre MyConfig.pm, affiche la configuration</td></tr>
<tr><td><code>-l</code>, <code>-O</code>, <code>-r</code>, <code>-u</code></td><td>modules installés, modules périmés, à réinstaller, mise à jour de tous</td></tr>
<tr><td><code>-M miroir,...</code>, <code>-p</code>, <code>-P</code></td><td>miroirs pour cette commande (<code>http:</code>, <code>https:</code>, <code>file:</code>, <code>zero:</code>), ping des miroirs, meilleur miroir</td></tr>
<tr><td><code>-v</code>, <code>-V</code>, <code>-h</code>, <code>-w</code></td><td>version, version et configuration, aide, avertissements</td></tr>
<tr><td><code>-x</code>, <code>-X</code></td><td>noms approchants d'un module mal orthographié, liste des paquetages de l'index</td></tr>
</table>

**Fonctionnement.** L'index `modules/02packages.details.txt.gz` du miroir (`urllist`, `https://www.cpan.org/` par défaut) est lu en continu, décompressé par un inflate écrit en Pascal sans garder sa forme décompressée (30 Mo) ; les distributions `.tar.gz` sont décompressées et déballées par CPAN.EXE lui-même. Les dépendances viennent de META.json, META.yml ou Makefile.PL, lus sans les exécuter (il n'y a ni make ni compilateur C) : la construction copie `lib/` dans `blib/lib`, les tests `t/*.t` sont lancés par `PERL.EXE -Iblib\lib` et résumés à la manière de Test::Harness (« All tests successful », « Result: PASS ») ; l'installation copie les modules dans `C:\PERL\SITE\LIB`, écrit le `.packlist` et `perllocal.pod`. Une distribution qui contient du code C (fichier `.xs` ou `.c`) est refusée avec un message clair. HTTP et HTTPS passent par TCPIP32.DLL et TLS32.DLL (mandataire : `http_proxy` ou `HTTPS_PROXY`). La configuration est `C:\PERL\CPAN\CPAN\MyConfig.pm` (`o conf ... commit`).

**Dépôt intégré (zero:).** Si le miroir ne répond pas, CPAN.EXE le dit et utilise son dépôt intégré : six petites distributions écrites pour OS2-Zero, rangées dans le programme (Zero::Hello, Zero::Text, Zero::Table qui dépend de Zero::Text, Zero::Roman, Zero::Ini, et Zero::FastSum, en XS, pour montrer le refus). `CPAN -M zero: Module` l'utilise directement.

**CD en direct.** C: est alors le disque virtuel du noyau (128 fichiers au plus) : CPAN.EXE met ses sources et ses constructions sur le RAMDISK `D:\CPAN`, efface les répertoires de construction après l'installation et garde l'index en mémoire s'il n'y a pas la place de l'écrire. Sur un système installé, tout reste dans `C:\PERL\CPAN`.

<img width="640" height="480" alt="OS2-Zero : CPAN -M zero: Zero::Roman, téléchargement, tests et installation" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CPAN_INSTALL.png" />

<img width="640" height="480" alt="OS2-Zero : refus d'une distribution XS et CPAN -D" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CPAN_XS.png" />

<img width="640" height="480" alt="OS2-Zero : shell cpan> de Zero CPAN (m, i, o conf)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CPAN_SHELL.png" />

**Essais (QEMU).** Dans une fenêtre OS/2 et sur la console série : `CPAN -M zero: Zero::Table` installe Zero::Text puis Zero::Table (tests PASS) et `PERL -MZero::Table -e ...` dessine le tableau ; `CPAN -M zero: Zero::FastSum` est refusé (XS) ; `CPAN -v`, `-h`, `-l`, `-J`, `-D`, `-x` et le shell (`m`, `a`, `i`, `o conf`, `r`, `h`, `q`). Le réseau de QEMU n'a pas pu servir de vrai miroir pendant les essais (la poignée de main TLS de www.cpan.org à travers le mandataire de la machine d'essai demandait un autre groupe que X25519, que TLS32.DLL ne propose pas ; CPAN.EXE est alors passé au dépôt intégré, comme prévu). Les essais « réseau » ont donc été faits avec un **miroir local** : un serveur HTTP de la machine hôte (10.0.2.2) qui servait de vrais fichiers du CPAN (02packages.details.txt.gz complet, 2,6 Mo, 01mailrc.txt.gz et les archives des distributions). Avec ce miroir : `CPAN -M http://10.0.2.2:8219/ Text::Table` installe Text::Aligner puis Text::Table (513 et 175 tests, tous réussis), Text::CSV_XS est refusé (XS), JSON::PP est « up to date » (intégré), `-D Text::Trim` donne la distribution et l'auteur ; la lecture de l'index (téléchargement et parcours) prend environ 13 s dans QEMU. Les 17 programmes d'essai de Zero Perl donnent dans QEMU la même sortie que perl sous Linux (le 9<sup>e</sup>, qui écrit dans <code>/tmp</code>, est propre à Linux).

<img width="640" height="480" alt="OS2-Zero : installation de Text::Table depuis un miroir local du CPAN, 175 tests réussis" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CPAN_TEXTTABLE.png" />

## PHP Developer (APPS/PHPDEV.PAS) (nouveau, demande 251)

**PHP Developer** (`PHPDEV.EXE`, [APPS/PHPDEV.PAS](https://github.com/gladir/OS2-0/blob/main/APPS/PHPDEV.PAS)) est l'environnement de développement PHP du dossier **Developer Kit**. Il a les menus d'OS/2 avec mnémoniques (Fichier, Édition, Rechercher, Affichage, Exécuter, Outils, Fenêtre, Aide), les boîtes de dialogue grises et l'apparence d'OS/2 Warp, et plusieurs fenêtres dans sa fenêtre principale (MDI : sources, Sortie, Explorateur du dossier ; Fenêtre → Cascade, Mosaïque, Suivante, Liste, et la liste des fenêtres au bas du menu). Il reprend la charpente de [Perl Developer](#perl-developer-appsperldevpas-nouveau-demande-220).

L'EDI ne contient pas d'interprète : il se sert du **PHP du Serveur Web** d'OS2-Zero ([WEBSRV.EXE](Serveurs), le lexique et les fonctions de PHPCW32, environ 280 fonctions). Le mode ligne de commande du serveur exécute une page sans le réseau et sans démarrer le serveur : `WEBSRV /PSP fichier.php [requête]` écrit sur la sortie standard ce que la page produit, la requête (`nom=valeur&...`) remplissant `$_GET` et `$_REQUEST`. WEBSRV.EXE est cherché dans les Options, puis dans le `PATH`, à côté de l'EDI et dans `C:\`.

<img width="640" height="480" alt="OS2-Zero : PHP Developer, PAGE.PHP (HTML et PHP colorés) et le résultat HTML produit par le PHP du Serveur Web" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PHPDEV.png" />

<ul>
	<li><b>Fichiers</b> : Fichier → Nouveau (Ctrl+N), sept modèles (script PHP, page PHP et HTML, formulaire <code>$_GET</code>, bibliothèque de fonctions, gabarit Smarty .tpl, gabarit Twig .twig, page HTML), Ouvrir (Ctrl+O : <code>.php .phtml .inc .tpl .twig .html .css .js .txt</code>...), <b>Exemples</b> (la boîte Ouvrir dans <code>C:\PHP</code>), Ouvrir un dossier (arbre de l'explorateur), Enregistrer, Enregistrer sous (sans extension : celle du modèle, <code>.php</code> par défaut), Enregistrer tout, fichiers et dossiers récents. Lancé sans fichier, l'EDI se place dans <code>C:\PHP</code>. Les fichiers sont lus et écrits en UTF-8 (avec ou sans BOM) ou en page 850 ; la fin de ligne LF ou CR LF est gardée.</li>
	<li><b>Coloration, selon l'extension</b> : <b>PHP</b> (<code>.php</code>, <code>.phtml</code>, <code>.inc</code>) : le HTML autour du PHP, puis entre <code>&lt;?php</code> (ou <code>&lt;?=</code>) et <code>?&gt;</code> les mots réservés, les fonctions que connaît le PHP du Serveur Web (une fonction qu'il ne connaît pas reste en noir), les constantes (<code>PHP_EOL</code>, <code>true</code>, <code>null</code>...), les variables <code>$x</code>, les chaînes (variables, <code>{$a['k']}</code> et séquences <code>\n</code> colorées dans les chaînes entre guillemets), heredoc <code>&lt;&lt;&lt;FIN</code> et nowdoc <code>&lt;&lt;&lt;'FIN'</code>, commentaires <code>//</code>, <code>#</code> et <code>/* */</code> sur plusieurs lignes, nombres ; <b>HTML</b> : balises, attributs, valeurs, entités <code>&amp;amp;</code>, commentaires <code>&lt;!-- --&gt;</code>, JavaScript de <code>&lt;script&gt;</code> et CSS de <code>&lt;style&gt;</code> (le PHP y est aussi reconnu, même dans une valeur d'attribut : <code>href="&lt;?= $u ?&gt;"</code>) ; <b>Smarty</b> (<code>.tpl</code>) : <code>{$var}</code>, <code>{$a.b|upper}</code>, balises <code>{if}</code>, <code>{foreach}</code>, <code>{/foreach}</code>, <code>{include file="..."}</code>, attributs <code>nom=</code>, modificateurs, commentaires <code>{* *}</code> sur plusieurs lignes, <code>{literal}</code> ; une accolade suivie d'un espace reste du texte (JavaScript, CSS) ; <b>Twig</b> (<code>.twig</code>, et <code>.twi</code>, sa forme 8.3 sur le CD-ROM) : <code>{{ expression }}</code>, <code>{% instruction %}</code> (mots réservés et tests : <code>for</code>, <code>in</code>, <code>is not empty</code>...), filtres <code>|e</code>, <code>|date(...)</code>, commentaires <code>{# #}</code>. Trois thèmes : Standard, Papier, Sans coloration.</li>
	<li><b>Édition</b> : Couper, Copier, Coller par le presse-papiers de PM, Annuler et Rétablir sur plusieurs niveaux, Rechercher, Remplacer, Aller à la ligne (Ctrl+G), <b>Commenter</b> (Ctrl+K) et Décommenter (Ctrl+U) selon l'endroit : <code>//</code> dans le code PHP, <code>&lt;!-- --&gt;</code> dans le HTML, <code>{* *}</code> en Smarty, <code>{# #}</code> en Twig ; décalage de bloc (Tab, Maj+Tab), retrait automatique après une accolade, accolade correspondante (Ctrl+B), numéros de ligne.</li>
	<li><b>Exécuter</b> : Exécuter (F5 ou Ctrl+F9 : <code>WEBSRV /PSP fichier.php</code>, la sortie dans la fenêtre Sortie), <b>Résultat HTML dans une fenêtre</b> (Ctrl+F5 : <code>WEBSRV /PSPOUT</code>, la page produite s'ouvre dans une nouvelle fenêtre « Résultat - NOM », colorée comme du HTML et enregistrable), <b>Requête ($_GET)</b> (Ctrl+R : <code>a=6&amp;b=7</code>, gardée pour les exécutions suivantes ; l'élément du menu est coché tant qu'il y en a une), Exécuter dans une fenêtre OS/2 (<code>CMD /K websrv /PSP ...</code> : l'invite reste ouverte), <b>Évaluer une ligne de PHP</b> (Ctrl+E : la ligne est écrite après <code>&lt;?php</code> dans <code>PHPDEVE.PHP</code> et exécutée), Arrêter (Maj+F5). Les sources modifiés sont enregistrés avant (option) ; un source sans nom demande d'abord le sien. Le Serveur Web choisit le PHP par l'extension <code>.php</code> : un autre fichier n'est pas exécuté. Les gabarits Smarty et Twig sont colorés et édités, mais <b>pas exécutés</b> (le Serveur Web n'a pas de moteur de gabarits) : Exécuter le dit dans la Sortie.</li>
	<li><b>Fenêtre Sortie</b> : ce que la page écrit arrive en direct sans geler le bureau (WEBSRV tourne dans un pseudo-terminal du noyau, lu par un fil séparé). Les messages d'erreur du PHP du Serveur Web, <code>*** compilation : message (ligne N)</code> et <code>*** erreur ligne N : message</code>, ainsi que les messages à la façon de PHP (<code>... in FICHIER on line N</code>), sont soulignés : un double-clic place le curseur sur la ligne N du script (F8 / Maj+F8 : message suivant ou précédent), et la ligne fautive est marquée en rouge dans l'éditeur. Le code de sortie est lu par la marque <code>[[PHPDEV-EXIT %ERRORLEVEL%]]</code> qu'écrit <code>CMD.EXE /C</code> après WEBSRV ; une ligne qui contient des guillemets (une requête avec <code>&amp;</code>, un chemin avec des espaces) lance WEBSRV directement, sans code de sortie, parce que <code>CMD /C</code> perd les guillemets. Sans script en cours, la zone <b>Entrée</b> lance une commande (<code>dir</code>, <code>websrv /status</code>, <code>cls</code>...).</li>
	<li><b>Outils</b> : État du Serveur Web (<code>WEBSRV /STATUS</code>), Console du Serveur Web (la console d'administration de WEBSRV, lancée à côté), Analyse de la sécurité (<code>WEBSRV /AUDIT</code>), Fenêtre de commandes (CMD.EXE dans le dossier du script), Version du PHP (<code>phpversion()</code>, <code>php_sapi_name()</code>, <code>PHP_OS</code>), Options.</li>
	<li><b>Options</b> (gardées dans OS2.INI, application PHPDEV) : chemin de WEBSRV.EXE, répertoire de travail, requête, tabulations, police (système 8 × 16, normale ou grasse), thème, enregistrer avant F5, effacer la Sortie, numéros de ligne.</li>
	<li><b>Aide</b> : F1 sur un mot du source ouvre l'aide des <b>fonctions du PHP du Serveur Web</b> à sa rubrique (sans rubrique, l'aide de l'EDI) ; aussi Aide de l'EDI (Ctrl+F1), Rappel du langage PHP (Maj+F1, un script commenté et coloré), Fonctions du PHP du Serveur Web (avec la liste complète de celles qu'il connaît), Rappel de Smarty et de Twig, Raccourcis clavier, À propos (disque bleu et balise <code>&lt;?</code> dessinés).</li>
</ul>

<table>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PHPDEV_SORTIE.png" width="400" alt="PHP Developer : sortie de BONJOUR.PHP"><br><i>F5 sur BONJOUR.PHP : la sortie du PHP du Serveur Web, code de sortie 0</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PHPDEV_ERREUR.png" width="400" alt="PHP Developer : erreur de compilation de ERREUR.PHP, ligne 10 marquée"><br><i>F5 sur ERREUR.PHP : « (ligne 10) » souligné, ligne 10 marquée, code de sortie 1</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PHPDEV_GABARITS.png" width="400" alt="PHP Developer : gabarits Smarty et Twig en mosaïque"><br><i>ARTICLES.TPL (Smarty) et ARTICLES.TWI (Twig) en mosaïque ; F5 sur un gabarit</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PHPDEV_REQUETE.png" width="400" alt="PHP Developer : FORMUL.PHP exécuté avec la requête a=6&amp;b=7"><br><i>Requête (Ctrl+R) <code>a=6&amp;b=7</code> : FORMUL.PHP calcule 6 × 7</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PHPDEV_MENU.png" width="400" alt="PHP Developer : menu Exécuter"><br><i>Le menu Exécuter</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PHPDEV_APROPOS.png" width="400" alt="PHP Developer : boîte À propos"><br><i>Aide → À propos</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PHPDEV_DOSSIER.png" width="400" alt="L'objet PHP Developer dans le dossier Developer Kit"><br><i>L'objet PHP Developer dans le dossier Developer Kit (ovale bleu « php »)</i></td>
		<td></td>
	</tr>
</table>

**Exemples** (`IMAGE/PHP`, copiés dans `C:\PHP`) : BONJOUR (requête, `phpversion`, tableaux, `printf`), PAGE (page HTML avec <code>&lt;?= ?&gt;</code> et la syntaxe alternative `foreach: ... endforeach;`, à voir par Ctrl+F5), FORMUL (formulaire et `$_GET`, requête `a=6&b=7`), TABLEAUX (`arsort`, `array_sum`, `implode`, `explode`, `in_array`), CHAINES (interpolation, heredoc, nowdoc, `str_pad`, `sprintf`), FONCTION (fonctions typées, valeurs par défaut, récursivité, `const`), ERREUR (une fonction inconnue : erreur de compilation à la ligne 10), ARTICLES.TPL (Smarty) et ARTICLES.TWI (Twig). Les scripts ont été exécutés par `WEBSRV /PSP` (version Linux de `APPS/WEBSRV.PAS`) et dans QEMU, et donnent la sortie attendue.

**Limites.** Le PHP est celui du Serveur Web : pas de classes définies par la page, ni de fonctions anonymes, ni de `preg_*` (voir [Serveurs](Serveurs)). Smarty et Twig ne sont que colorés et édités. Les modèles et les exemples n'utilisent que ce que le Serveur Web exécute.

**Essais.** `PHPDEV /TEST` (essais internes, résultats sur COM1 : coloration du PHP, du HTML, de Smarty et de Twig, y compris les commentaires, chaînes et balises sur plusieurs lignes, heredoc et nowdoc, PHP dans <code>&lt;script&gt;</code> et dans une page .html ; UTF-8 ; positions des messages d'erreur ; marque du code de sortie ; édition, commentaires HTML et Smarty ; guillemets d'une requête ; langage selon l'extension) : 65 essais réussis dans QEMU. Vérifié dans QEMU avec le vrai WEBSRV.EXE : l'objet du dossier Developer Kit, F5 sur BONJOUR.PHP, F5 sur ERREUR.PHP (ligne marquée, code de sortie 1), Ctrl+F5 sur PAGE.PHP (fenêtre Résultat), Requête `a=6&b=7` sur FORMUL.PHP, Exécuter dans une fenêtre OS/2, Évaluer une ligne (Ctrl+E), Version du PHP, État et Console du Serveur Web, F5 sur un gabarit, Mosaïque et Cascade, Fermer les sources, Options, Rappel de Smarty et de Twig, À propos.
