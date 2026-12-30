L'interpréteur de commandes d'OS2-Zero est **CMD.EXE** (`CMD.PAS`). Il s'ouvre dans une session plein écran, dans une fenêtre OS/2 du bureau ou sur la console série (COM1). Il a ses commandes internes (`ALIAS`, `CD`, `CLS`, `COPY`, `DATE`, `DEL`, `DIR`, `ECHO`, `EXIT`, `HELP`, `HISTORY`, `MD`, `PATH`, `PAUSE`, `RD`, `REN`, `SET`, `SETLOCAL`, `TIME`, `TYPE`, `UNALIAS`, `VER`, `VOL`...), les fichiers de commandes (`.CMD`, avec `CALL`, `FOR`, `GOTO`, `IF`), les **tubes** (`A | B | C`) et les **redirections** (`>`, `>>`, `<`, et pour la sortie d'erreur `2>`, `2>>`, `2>&1`). **Bash** (`BASH.EXE`) offre en plus un interpréteur à la Unix. Chaque commande externe est un programme `.EXE` écrit dans un seul fichier Pascal ; la plupart affichent leur aide avec `/?`.

## Liste des commandes

<table>
	<tr><th>Commande</th><th>Rôle</th></tr>
	<tr><td><b>123</b></td><td>Zero 1-2-3 (objet du dossier Productivité) : tableur en mode texte à la manière de Lotus 1-2-3 version 2 pour MS-DOS, d'après le prototype 123.PAS du dépôt Corail ; plein écran (souris) ou fenêtre OS/2 ; menu par la barre oblique <code>/</code> (Feuille, Champ, Recopie, Déplace, Transfert, Impression, Graphe, Outils, Système, Quitte), formules et fonctions @, mode POINT, noms, macros, graphiques en mode texte, aide F1 ; lit et écrit les .WK1, .WKS, .WK3 et .WK4 (formules comprises), .CSV ; <code>123 [fichier.WK1]</code>, <code>/TEST</code>, <code>/DUMP</code>, <code>/CONV</code>, <code>/EXEMPLES</code> ; voir <a href="Programmes-Productivité#zero-1-2-3-123pas--tableur-en-mode-texte-façon-lotus-1-2-3">Zero 1-2-3</a>.</td></tr>
	<tr><td><b>ACALC</b></td><td>Cette commande (portée du dépôt corail, demande 365) calcule une expression arithmétique avec des nombres entiers <b>ou réels</b> : <code>ACALC [/T:D|B|O|X|A] expression</code> (fonctions SQRT, SIN, LN, POW, ROUND..., résultat en décimal, binaire, octal ou hexadécimal, une expression par ligne sans paramètre). Voir <a href="#commande-acalc--calculatrice-arithmétique-demande-365">Commande ACALC</a>.</td></tr>
	<tr><td><b>ADAC</b></td><td>Compilateur Ada (commande ADAC, dossier Developer Kit) écrit en un seul fichier Pascal (ADAC.PAS, compilé par OS2PC) ; il produit lui-même, sans assembleur ni éditeur de liens, des exécutables LX 32 bits pour OS/2 (cible par défaut, <code>/T:OS2</code>), PE 32 bits pour Windows (<code>/T:WIN</code>) et MZ 8086 pour MS-DOS (<code>/T:DOS</code>) ; Ada 83/95 presque complets et une bonne part d'Ada 2005/2012 (paquetages, unités filles, separate, génériques, types étiquetés, exceptions, expressions if/case/quantifiées) ; bibliothèque intégrée (Ada.Text_IO et ses paquetages d'E/S, Ada.Strings.*, Ada.Characters.*, Ada.Numerics.*, Ada.Command_Line, Ada.Calendar, Ada.Containers.Vectors, Interfaces, System...) ; unités cherchées dans le répertoire du source et dans <code>/I:</code> (A.B → A-B.ADS / A-B.ADB, aussi en 8.3) ; ligne de commande complète (<code>ADAC /?</code>) ; exemples dans C:\ADA.</td></tr>
	<tr><td><b>APPEND</b></td><td>Cette commande permet d'ouvrir des fichiers quelconque se trouvant dans les répertoires spécifiés comme s'il s'agissait du répertoire courant.</td></tr>
	<tr><td><b>ARC</b></td><td>Cette commande (portée du dépôt corail, demande 377) crée, lit, teste et extrait les archives .ARC de SEA (ARC 5.x, PKPAK) : <code>ARC a|m|u|f|d|x|e|p|l|v|t|c[b][s][w][n][q][g&lt;mot&gt;] archive[.ARC] [fichiers] [/M:2|3|8|9]</code> (lit les méthodes 1 à 9, écrit les méthodes 2, 3, 8 et 9 en gardant la plus courte, comme ARC). Voir <a href="#commande-arc--archives-arc-de-sea-demande-377">Commande ARC</a>.</td></tr>
	<tr><td><b>ARJ</b></td><td>Cette commande (portée du dépôt corail) crée et lit des archives ARJ : <code>ARJ a|e|x|l|v|t|d|f|u|m [-switches] archive.arj [fichiers]</code> (ajout compressé par les méthodes 1 à 4, ou stocké quand le fichier ne se compresse pas, extraction avec ou sans les chemins, liste, test des CRC-32, suppression, mise à jour).</td></tr>
	<tr><td><b>ASM430</b></td><td>Assembleur TI MSP430, porté de ASM430.PAS du dépôt DEV-COOLS (commande de CMD.EXE) : image de 2 Ko (F800h à FFFFh, vecteur de reset) et listing ; erreurs <code>FICHIER(ligne) : erreur : texte</code>, code de retour 0, 1 ou 2 ; exemples dans <code>C:\ASMDEV</code>. Voir <a href="Programmes-Developer-Kit#assembleurs-de-dev-cools-11-processeurs">Assembleurs de DEV-COOLS</a>.</td></tr>
	<tr><td><b>ASM6502</b></td><td>Assembleur MOS 6502, porté de ASM6502.PAS du dépôt DEV-COOLS (commande de CMD.EXE) : macros, page zéro ; binaire avec -B, listing ; erreurs <code>FICHIER(ligne) : erreur : texte</code>, code de retour 0, 1 ou 2 ; exemples dans <code>C:\ASMDEV</code>. Voir <a href="Programmes-Developer-Kit#assembleurs-de-dev-cools-11-processeurs">Assembleurs de DEV-COOLS</a>.</td></tr>
	<tr><td><b>ASM68</b></td><td>Assembleur Motorola 68000, porté de ASM68.PAS du dépôt DEV-COOLS (commande de CMD.EXE) : macros, étiquettes locales ; S-Record (.S68) et listing paginé ; erreurs <code>FICHIER(ligne) : erreur : texte</code>, code de retour 0, 1 ou 2 ; exemples dans <code>C:\ASMDEV</code>. Voir <a href="Programmes-Developer-Kit#assembleurs-de-dev-cools-11-processeurs">Assembleurs de DEV-COOLS</a>.</td></tr>
	<tr><td><b>ASM8080</b></td><td>Assembleur Intel 8080, porté de ASM8080.PAS du dépôt DEV-COOLS (commande de CMD.EXE) : binaire .BIN, listing .LIS, objet texte .DAT ; exemples CP/M (.COM en 0100h, BDOS) ; erreurs <code>FICHIER(ligne) : erreur : texte</code>, code de retour 0, 1 ou 2 ; exemples dans <code>C:\ASMDEV</code>. Voir <a href="Programmes-Developer-Kit#assembleurs-de-dev-cools-11-processeurs">Assembleurs de DEV-COOLS</a>. <b>Corrigé (demande 164)</b> : RIM et SIM du 8085 sont codés 20H et 30H (ils l'étaient 30H et 38H).</td></tr>
	<tr><td><b>ASM89</b></td><td>Assembleur Intel 8089 (processeur d'entrées-sorties), porté de ASM89.PAS du dépôt DEV-COOLS (commande de CMD.EXE) : binaire et listing ; erreurs <code>FICHIER(ligne) : erreur : texte</code>, code de retour 0, 1 ou 2 ; exemples dans <code>C:\ASMDEV</code>. Voir <a href="Programmes-Developer-Kit#assembleurs-de-dev-cools-11-processeurs">Assembleurs de DEV-COOLS</a>.</td></tr>
	<tr><td><b>ASMARM</b></td><td>Assembleur ARM 32 bits (ARMv4T, ARMv5TE) et Thumb, nouveau (commande de CMD.EXE) : syntaxe GNU as et armasm, LDR Rx,=valeur, ADR, étiquettes locales 1b/1f, .include ; binaire (8000h), exécutable <b>ELF32</b>, listing ; <code>/TEST</code> : 102 encodages vérifiés ; erreurs <code>FICHIER(ligne) : erreur : texte</code>, code de retour 0, 1 ou 2 ; exemples dans <code>C:\ASMDEV</code>. Voir <a href="Programmes-Developer-Kit#assembleurs-de-dev-cools-11-processeurs">Assembleurs de DEV-COOLS</a>.</td></tr>
	<tr><td><b>ASMPCODE</b></td><td>Assembleur p-code UCSD Pascal, porté de ASMPCODE.PAS du dépôt DEV-COOLS (commande de CMD.EXE) : p-code brut (.COD) ; erreurs <code>FICHIER(ligne) : erreur : texte</code>, code de retour 0, 1 ou 2 ; exemples dans <code>C:\ASMDEV</code>. Voir <a href="Programmes-Developer-Kit#assembleurs-de-dev-cools-11-processeurs">Assembleurs de DEV-COOLS</a>.</td></tr>
	<tr><td><b>ASMZ80</b></td><td>Assembleur Zilog Z80, porté de ASMZ80.PAS du dépôt DEV-COOLS (commande de CMD.EXE) : comme ASM8080, jeu complet du Z80 (IX, IY, DJNZ...) ; erreurs <code>FICHIER(ligne) : erreur : texte</code>, code de retour 0, 1 ou 2 ; exemples dans <code>C:\ASMDEV</code>. Voir <a href="Programmes-Developer-Kit#assembleurs-de-dev-cools-11-processeurs">Assembleurs de DEV-COOLS</a>. <b>Corrigé (demande 164)</b> : <code>BIT</code>, <code>RES</code> et <code>SET n,r</code> (et <code>n,(HL)</code>, <code>n,(IX+d)</code>) répondaient toujours « Trop d'opérandes » : la virgule après le numéro du bit n'était pas lue.</td></tr>
	<tr><td><b>ASMZ8000</b></td><td>Assembleur Zilog Z8000 (Z8002), porté de ASMZ8000.PAS du dépôt DEV-COOLS (commande de CMD.EXE) : binaire et listing ; IN/OUT ajoutés ; erreurs <code>FICHIER(ligne) : erreur : texte</code>, code de retour 0, 1 ou 2 ; exemples dans <code>C:\ASMDEV</code>. Voir <a href="Programmes-Developer-Kit#assembleurs-de-dev-cools-11-processeurs">Assembleurs de DEV-COOLS</a>.</td></tr>
	<tr><td><b>ASSIGN</b></td><td>Cette commande permet de créer un disque virtuel à partir d'un autre disque.</td></tr>
	<tr><td><b>ATTRIB</b></td><td>Cette commande permet de demander ou de changer les attributs d'un fichier.</td></tr>
	<tr><td><b>BACKUP</b></td><td>Cette commande permet de sauvegarder des fichiers sur disquettes (A:, plusieurs disquettes au besoin, un fichier trop gros est coupé) ou dans le répertoire \BACKUP d'une unité de disque dur, au format BACKUP.nnn / CONTROL.nnn de DOS 3.3 et d'OS/2 (/S, /M, /A, /D:, /T:, /F:, /L).</td></tr>
	<tr><td><b>BASH</b></td><td>Interpréteur de commandes <code>bash</code> d'Unix pour OS2-Zero (compatible avec bash 5.2) : portage de <code>/bin/sh</code> de Linux-0 (<code>KERNEL32/USR/SH.PAS</code>, mode bash) ; variables, tableaux, <code>$(( ))</code>, <code>$( )</code>, fonctions, <code>[[ ]]</code>, tubes, redirections, <code>&lt;( )</code>, éditeur de ligne avec historique et complétion ; 172 commandes de Linux intégrées (portées de LINUX-0). Objets « Bash plein écran » et « Bash en fenêtre » du dossier Système OS2-Zero.</td></tr>
	<tr><td><b>BEEP</b></td><td>Commande interne de CMD.EXE, comme celle de 4DOS (demande 296) : <code>BEEP [fréquence durée ...]</code> joue sur le haut-parleur du PC des paires fréquence (Hz) / durée (en 1/18 s) ; sans paramètre, le bip habituel. Voir <a href="#commandes-de-4dos--describe-color-beep-ctty-nouveau-demandes-294-à-297">Commandes de 4DOS</a>.</td></tr>
	<tr><td><b>BP</b></td><td>Boréal Pascal : environnement de développement intégré en mode texte dans l'esprit de BP.EXE de Borland Pascal 7, avec le navigateur d'objets (références croisées de chaque identificateur), qui compile avec OS2PC : <code>BP [fichier...] [/TEST] [/NAVTEST:fichier [/TRACE[:NOM]]] [/?]</code> (<code>BP /?</code> : aide en texte, nouveau, demande 211) (plein écran ou fenêtre OS/2) ; voir <a href="Programmes-Developer-Kit#boréal-pascal-bppas">Boréal Pascal</a>.</td></tr>
	<tr><td><b>CACHE</b></td><td>Cette commande permet de régler l'antémémoire du système de fichiers HPFS : écriture différée (<code>/LAZY:ON|OFF</code>), âge maximal des tampons (<code>/MAXAGE:</code>), délais d'inactivité du disque et des tampons (<code>/DISKIDLE:</code>, <code>/BUFFERIDLE:</code>, 500 ms par défaut) ; sans paramètre, elle affiche les réglages et les statistiques (lectures trouvées, secteurs à écrire, démon d'écriture).</td></tr>
	<tr><td><b>CALAGRIC</b></td><td>Cette commande permet d'afficher un calendrier agricole (application <b>Calendrier agricole</b> du dossier Technologie, CALAGRIC.EXE, portée du dépôt AlimBase) : <code>CALAGRIC legume [jour] [mois] [annee]</code> écrit la fiche de la culture (semis, germination, maturité, hauteur, espacements, profondeur, sol, ensoleillement) puis le calendrier de chaque mois, du semis à la maturité, avec les marques Semer, Germin. et Maturité ; le jour, le mois et l'année absents sont ceux d'aujourd'hui, le nom se compare sans majuscules ni accents et son début suffit. <code>CALAGRIC /LISTE</code> donne le tableau des 20 cultures, <code>CALAGRIC /PM [legume ...]</code> et <code>CALAGRIC</code> sans paramètre ouvrent la fenêtre, <code>CALAGRIC /?</code> l'aide. Voir <a href="Programmes-Technologie#calendrier-agricole-calagricpas-nouveau-demande-337">Calendrier agricole</a>.</td></tr>
	<tr><td><b>CAPTEURS</b></td><td>Températures du processeur et de la carte mère, tensions et ventilateurs (application <b>Température et voltage</b> du dossier Configuration du système, CAPTEURS.EXE). Tapée dans une invite plein écran ou une Fenêtre OS/2, elle écrit le rapport sur la console et rend l'invite : <code>CAPTEURS [/F] [/BOUCLE | /W] [/DEMO] [/PM] [/MSR] [/TEST [/CON]]</code> (<b>/F</b> degrés Fahrenheit, <b>/BOUCLE</b> rafraîchit toutes les secondes jusqu'à une touche, <b>/DEMO</b> valeurs simulées, <b>/PM</b> ouvre la fenêtre, <b>/MSR</b> lit les MSR thermiques même dans une machine virtuelle, <b>/TEST</b> rapport sur COM1). Voir <a href="Programmes-Système#température-et-voltage-appscapteurspas-nouveau">Température et voltage</a>.</td></tr>
	<tr><td><b>CHKDSK</b></td><td>Cette commande permet de vérifier le disque : analyse des unités FAT12, FAT16, FAT32, HPFS et NTFS (moteur de ScanDisk de Pasdows 95) et correction des erreurs par le pilote du volume avec /F.</td></tr>
	<tr><td><b>CMD</b></td><td>Cette commande permet de lancer l'interpréteur de commande OS/2. Il s'agit d'un équivalent du CMD de OS/2. Nouveau : <code>CMD /K commande</code> exécute la commande puis garde l'invite ouverte ; voir <a href="#cmd-k--la-commande-puis-linvite-nouveau">CMD /K</a>. Nouveau : <b>Tab</b> complète les noms de fichiers et de répertoires ; voir <a href="#complétion-des-noms-par-tab-dans-cmdexe-nouveau">Complétion par Tab</a>. Nouveau (demande 236) : alias de touches (<code>ALIAS @F5=...</code>), <code>DIR /B</code>, <code>/S</code> et <code>/L</code> corrigés ou ajoutés, CMD.EXE deux fois plus rapide dans les fichiers de commandes ; voir <a href="#dir-w-b-s-l-alias-de-touches-et-vitesse-de-cmdexe-demande-236">demande 236</a>.</td></tr>
	<tr><td><b>COBOLC</b></td><td>Compilateur COBOL (commande COBOLC, dossier Developer Kit) écrit en un seul fichier Pascal (COBOLC.PAS, compilé par OS2PC), d'après les compilateurs COBOL du dépôt DEV-COOLS : COBOL-85 et une bonne partie de COBOL 2002, format fixe ou libre, fichiers séquentiels, relatifs et indexés, SORT, arithmétique décimale exacte, 92 fonctions intrinsèques ; il produit lui-même des exécutables LX pour OS/2 (<code>/T:OS2</code>, par défaut), PE pour Windows (<code>/T:WIN</code>) et MZ pour MS-DOS (<code>/T:DOS</code>) ; exemples dans <code>C:\COBOL</code>. Voir <a href="Programmes-Developer-Kit#cobolc-compilateur-cobol-cobolcpas">COBOLC</a>.</td></tr>
	<tr><td><b>COLOR</b></td><td>Commande interne de CMD.EXE, comme celle de 4DOS (demande 295) : <code>COLOR [[BRIght] [BLInk] texte ON fond] [BORder cadre]</code> (et <code>COLOR 1F</code>, style de Windows) change la couleur du texte et du fond de la session. Voir <a href="#commandes-de-4dos--describe-color-beep-ctty-nouveau-demandes-294-à-297">Commandes de 4DOS</a>.</td></tr>
	<tr><td><b>COMMAND</b></td><td>Logiciel clone d'un <i>COMMAND.COM</i> du système d'exploitation <a href="https://www.gladir.com/OS/DOS/intro.htm"><i>DOS</i></a>.</td></tr>
	<tr><td><b>COMP</b></td><td>Cette commande permet de comparer deux fichiers. Cette commande est un equivalent du <a href="https://www.gladir.com/OS/PCDOS/intro.htm">PC-DOS</a> ou <a href="https://www.gladir.com/OS/MSDOS/intro.htm">MS-DOS</a>.</td></tr>
	<tr><td><b>CONDA</b></td><td>Clone de la commande <b>conda</b> 24 (gestionnaire d'environnements et de paquets Python), écrit en un seul fichier Pascal (CONDA.PAS, compilé par OS2PC) : <code>create</code>, <code>install</code>, <code>remove</code>, <code>update</code>, <code>list</code>, <code>search</code>, <code>activate</code>/<code>deactivate</code>, <code>env list|export|create|remove</code>, <code>run</code>, <code>info</code>, <code>config</code>, <code>clean</code>, <code>-y</code>, <code>--json</code> ; paquets <code>.tar.bz2</code> et <code>repodata.json</code>, résolution des dépendances, canal local C:\CONDAPKG. Voir <a href="#commande-conda--clone-de-conda-condapas">CONDA</a> et <a href="Programmes-Developer-Kit#zeroconda-appszcondapas">ZeroConda</a>.</td></tr>
	<tr><td><b>CPAN</b></td><td>Zero CPAN (demande 219), clone de la commande <b>cpan</b> de Perl (App::Cpan 1.678 et shell de CPAN.pm 2.36), écrit en un seul fichier Pascal (CPAN.PAS) : <code>cpan Module</code>, <code>cpan install Module</code>, toutes les options de cpan (<code>-a -A -c -C -D -f -F -g -G -h -i -I -j -J -l -L -m -M -n -O -p -P -r -s -t -T -u -v -V -w -x -X</code>) et le shell <code>cpan&gt;</code> ; index 02packages en HTTPS (TLS32.DLL), archives .tar.gz décompressées en Pascal, tests <code>t/*.t</code> lancés par PERL.EXE, installation dans <code>C:\PERL\SITE\LIB</code>, refus des modules XS, dépôt intégré <code>zero:</code> hors ligne. Voir <a href="Programmes-Developer-Kit#zero-perl-perlpas-et-zero-cpan-cpanpas-nouveau-demande-219">Zero CPAN</a>.</td></tr>
	<tr><td><b>CPPC</b></td><td>Compilateur C++ (commande CPPC, dossier Developer Kit) écrit en un seul fichier Pascal (CPPC.PAS, compilé par OS2PC), d'après les compilateurs C et C++ du dépôt DEV-COOLS : C++98/03 et une bonne partie de C++11, compile aussi le C, bibliothèques C et C++ intégrées (iostream, string, STL...) ; il produit lui-même des exécutables LX pour OS/2 (<code>/T:OS2</code>, par défaut), PE pour Windows (<code>/T:WIN</code>) et MZ pour MS-DOS (<code>/T:DOS</code>) ; exemples dans <code>C:\CPP</code>. Voir <a href="Programmes-Developer-Kit#cppc-compilateur-c-cppcpas">CPPC</a>. <b>Nouveau (demande 228)</b> : <code>--turbocpp</code> active les extensions de Turbo C++ 3.0 (mots réservés <code>near far huge cdecl pascal interrupt</code>..., <code>__TURBOC__</code>, en-têtes <code>conio.h dos.h bios.h</code>... ; pour la cible DOS : pseudo-registres <code>_AX</code>..., <code>geninterrupt</code>, assembleur en ligne 8086, fonctions <code>interrupt</code>), avec <code>/MODEL:T|S|M|C|L|H</code>, <code>/CPU:</code>, <code>/PASCAL</code>, <code>/OVERLAY</code>, <code>/ANSIKW</code>, <code>/NESTED</code> ; c'est l'option qu'utilise <a href="Programmes-Developer-Kit#zero-turbo-c-tcpas">Zero Turbo C++</a> (TC). <b>Nouveau (demande 229)</b> : <code>/T:WINDLL</code> (ou <code>/DLL</code>) produit une DLL Windows (exportations par <code>__declspec(dllexport)</code>, <code>_export</code> ou un fichier .DEF, <code>/DEF:</code>, <code>/BASE:</code>, relocalisations, DllMain) ; un programme <code>/T:WIN</code> l'appelle (<code>NOM.DLL</code> sur la ligne de commande, <code>#pragma comment(lib, "NOM")</code>) ; voir <a href="Programmes-Developer-Kit#cppc-compilateur-c-cppcpas">CPPC</a>.</td></tr>
	<tr><td><b>CREATEDD</b></td><td>Cette commande permet de préparer une disquette de vidage (<code>CREATEDD A:</code>) : étiquette DUMP DISK 1 et fichier DUMPDATA.001 qui occupe tout l'espace libre en amas consécutifs, avec un en-tête signé 'OS2ZDUMP'.</td></tr>
	<tr><td><b>CSC</b></td><td>Zero C# (commande CSC, dossier Developer Kit) : compilateur compatible C# écrit en un seul fichier Pascal, compilé par OS2PC ; il produit lui-même, sans outil externe, des exécutables LX 32 bits pour OS/2 (cible par défaut, OS/2 Warp et OS2-Zero), PE 32 bits pour Windows et MZ 8086 pour MS-DOS ; bibliothèque intégrée (Console, Math, String, StringBuilder, List, Dictionary, LINQ, fichiers, DateTime...) ; fonctions et variables hors des classes (extension de Zero C#) ; ligne de commande complète (<code>CSC /?</code>) ; exemples dans C:\CSHARP.</td></tr>
	<tr><td><b>CSCRIPT</b></td><td>Hôte de script VBScript en mode console (compatible Windows Script Host 5.812), porté de DEV-COOLS : <code>CSCRIPT [options] script.vbs [arguments]</code> ; exemples dans <code>C:\CSCRIPT</code>. Voir <a href="#commande-cscript--hôte-de-script-vbscript-cscriptpas">CSCRIPT</a>.</td></tr>
	<tr><td><b>CTTY</b></td><td>Commande interne de CMD.EXE (demande 297) : <code>CTTY COM1</code> (ou AUX) fait de la console série COM1 celle de l'interpréteur, <code>CTTY CON</code> la rend. Voir <a href="#commandes-de-4dos--describe-color-beep-ctty-nouveau-demandes-294-à-297">Commandes de 4DOS</a>.</td></tr>
	<tr><td><b>CURL</b></td><td>Cette commande transfère une URL (<b>http://</b> et <b>https://</b>), comme la commande curl de Windows 10 : -o, -O, -I, -i, -X, -d, -H, -A, -L, -s, -v, -f, -x (proxy, ou <code>SET HTTPS_PROXY</code>/<code>HTTP_PROXY</code>). Elle est portée de Pasdows 95 : WININET y est remplacé par TCPIP32.DLL et TLS32.DLL (HTTP/1.1, corps « chunked », tunnel CONNECT).</td></tr>
	<tr><td><b>CV</b></td><td>Zero CodeView (dossier Developer Kit) : débogueur en mode texte dans l'esprit de CodeView, en session plein écran ou dans une fenêtre OS/2 : menus Fichier, Edition, Vue, Recherche, Exécute, Surveille, Options, Appels, Aide, fenêtres Source (source, mixte, assembleur), Mémoire, Registres, 8087, Locale, Surveille et Commande, touches F2 à F10, commandes G, T, P, BP, BC, BL, D, E, R, U, K, L, ?, W?, Q... ; vrai débogage du programme (PE ou LX) par le noyau ; <code>CV [/43] [/50] [/B] [/M] [/S] [/F] [/C"cmds"] [/ASCII128] [/TEST] [programme [arguments]]</code> ; exemple C:\CV\CVDEMO.EXE ; depuis la demande 148 : pas à pas par ligne du source (carte <code>-GD</code>), assembleur intégré <code>A</code>, RM, DI, DM, Z, points d'arrêt dans les DLL, reprise après une exception (exemple C:\CV\CVEXC.EXE). Voir <a href="Programmes-Developer-Kit#zero-codeview-cvpas">Zero CodeView</a>.</td></tr>
	<tr><td><b>CVS</b></td><td>Zero CVS (nouveau, demande 301) : la commande <code>cvs</code>, clone de CVS 1.12 (init, import, checkout, update, commit, add, remove, status, log, diff, annotate, tag, rtag, export, history, login/logout en <b>pserver</b>) ; dépôt de fichiers RCS <code>,v</code> lu et écrit par le cvs d'origine ; aide en français ; voir <a href="#commande-cvs--zero-cvs-cvspas-nouveau-demande-301">Commande CVS</a>.</td></tr>
	<tr><td><b>DBASE</b></td><td>Zero dBASE (objet du dossier Productivité) : gestionnaire de bases de données en mode texte à la manière de dBASE III Plus, d'après le prototype DBASE.PAS du dépôt Corail ; plein écran (souris) ou fenêtre OS/2 ; Assistant (Ajustement, Créer, Mise à jour, Position, Demande, Organise, Modifie, Outils) avec la ligne d'action, point d'invite et langage de commandes de dBASE III Plus (USE, APPEND, BROWSE, INDEX, SEEK, LIST, REPORT FORM, programmes .PRG...) ; fichiers .DBF, .DBT, .NDX, .FRM, .LBL, .MEM ; <code>DBASE [programme | base.DBF]</code>, <code>/INVITE</code>, <code>/FR</code>, <code>/EN</code>, <code>/TEST</code>, <code>/EXEMPLES</code> ; voir <a href="Programmes-Productivité#zero-dbase-dbasepas--bases-de-données-en-mode-texte-façon-dbase-iii-plus">Zero dBASE</a>.</td></tr>
	<tr><td><b>DEBUG</b></td><td>Cette commande permet de deboguer un programme.</td></tr>
	<tr><td><b>DESCRIBE</b></td><td>Commande interne de CMD.EXE, comme celle de 4DOS (demande 294) : <code>DESCRIBE fichier ["description"] ...</code> crée, modifie ou supprime la description d'un fichier, gardée dans le fichier caché DESCRIPT.ION et affichée par DIR. Voir <a href="#commandes-de-4dos--describe-color-beep-ctty-nouveau-demandes-294-à-297">Commandes de 4DOS</a>.</td></tr>
	<tr><td><b>DIRS</b></td><td>Commande interne de CMD.EXE, comme celle de 4DOS (demande 310) : <code>DIRS</code> affiche la pile des répertoires de PUSHD, le prochain répertoire de POPD en premier. Voir <a href="#commandes-de-4dos--history-edit-reboot-pushd-popd-free-nouveau-demandes-307-à-311">Commandes de 4DOS (307 à 311)</a>.</td></tr>
	<tr><td><b>DIS6502</b></td><td>Désassembleur MOS 6502 : listing, ou source réassemblable par ASM6502 avec -S (ORG, étiquettes Lxxxx, DB). -A origine, -D zone de données, -O fichier de sortie ; nombres 512, $0200, 0x0200 ou 0200H. Les opcodes non documentés sont écrits en DB en mode -S. Syntaxe : <code>DIS6502 [-A=adr] [-D=adr,nb] [-S] [-O=nom] fichier</code>. Porté de DIS6502.PAS du dépôt DEV-COOLS (commande de CMD.EXE, demande 164) ; voir <a href="Programmes-Developer-Kit#désassembleurs-de-dev-cools-14-commandes">Désassembleurs de DEV-COOLS</a>.</td></tr>
	<tr><td><b>DIS6809</b></td><td>Désassembleur Motorola 6809 : reconnaît les modules OS-9 (en-tête, nom, point d'entrée, CRC) ; source réassemblable par OS9ASM avec -S (OPT M, ORG, PCR, FCB pour les encodages que l'assembleur ne reproduit pas). Syntaxe : <code>DIS6809 [-A=adr] [-D=adr,nb] [-S] [-O=nom] fichier</code>. Porté de DIS6809.PAS du dépôt DEV-COOLS (commande de CMD.EXE, demande 164) ; voir <a href="Programmes-Developer-Kit#désassembleurs-de-dev-cools-14-commandes">Désassembleurs de DEV-COOLS</a>.</td></tr>
	<tr><td><b>DIS8080</b></td><td>Désassembleur Intel 8080/8085 (RIM, SIM) : listing ou source réassemblable par ASM8080 (-S) ; un .COM prend l'origine 0100H ; -d ADDR COUNT est aussi admis. Syntaxe : <code>DIS8080 [-A=adr] [-D=adr,nb] [-S] [-O=nom] fichier</code>. Porté de DIS8080.PAS du dépôt DEV-COOLS (commande de CMD.EXE, demande 164) ; voir <a href="Programmes-Developer-Kit#désassembleurs-de-dev-cools-14-commandes">Désassembleurs de DEV-COOLS</a>.</td></tr>
	<tr><td><b>DISCRAY1</b></td><td>Désassembleur du supercalculateur Cray-1 (parcelles de 16 bits, adresses en octal) : -LE parcelles petit-boutistes, -NC sans les parcelles en octal ; codes vectoriels 160 à 177 décodés ; code de retour 4 si des instructions sont tronquées. Syntaxe : <code>DISCRAY1 fichier [-O=listing] [-A=adresse] [-LE] [-NC]</code>. Porté de DISCRAY1.PAS du dépôt DEV-COOLS (commande de CMD.EXE, demande 164) ; voir <a href="Programmes-Developer-Kit#désassembleurs-de-dev-cools-14-commandes">Désassembleurs de DEV-COOLS</a>.</td></tr>
	<tr><td><b>DISDCU</b></td><td>Décompile une unité Delphi compilée (.DCU Win32, Delphi 2 à 11 environ) en source .PAS : uses, types simples, variables, constantes, classes et procédures, avec le code 80386 désassemblé dans un bloc asm et les appels nommés par les correctifs. Code de retour 0 (complet), 1 (erreur) ou 2 (partiel). Syntaxe : <code>DISDCU fichier.dcu [fichier.pas]</code>. Porté de DISDCU.PAS du dépôt DEV-COOLS (commande de CMD.EXE, demande 164) ; voir <a href="Programmes-Developer-Kit#désassembleurs-de-dev-cools-14-commandes">Désassembleurs de DEV-COOLS</a>.</td></tr>
	<tr><td><b>DISEXE</b></td><td>Désassembleur de programmes .EXE MZ (DOS 16 bits) et PE 32 bits : source .ASM (syntaxe MASM) avec étiquettes sub_/loc_, importations, données et chaînes, puis un rapport. Nouveau décodeur x86 (8086 à P6, x87, préfixes, ModR/M, SIB), vérifié contre objdump. Syntaxe : <code>DISEXE [-16|-32] [-o fichier] [-map fichier] [-v] [-hex] fichier.exe</code>. Porté de DISEXE.PAS du dépôt DEV-COOLS (commande de CMD.EXE, demande 164) ; voir <a href="Programmes-Developer-Kit#désassembleurs-de-dev-cools-14-commandes">Désassembleurs de DEV-COOLS</a>.</td></tr>
	<tr><td><b>DISKCOMP</b></td><td>Cette commande permet de comparer des disquettes ou des images.</td></tr>
	<tr><td><b>DISKCOPY</b></td><td>Cette commande permet de copier des disquettes ou des images.</td></tr>
	<tr><td><b>DISKPC</b></td><td>Cette commande (portée du dépôt corail) copie des fichiers dans une image de disquette ou de disque FAT12/FAT16 (fichier .IMG brut, format lu dans le secteur d'amorce) : <code>DISKPC image.img fichier1 [fichier2 ...] [/SYS:fichier]</code>.</td></tr>
	<tr><td><b>DISNT</b></td><td>Analyseur et désassembleur d'images PE/COFF de Windows NT (programmes, DLL, pilotes .SYS ; les EXE et DLL d'OS2-Zero sont aussi des PE32) : en-têtes, sections, importations (DLL!fonction), exportations, relogements, chaînes, et code 32 bits avec appels nommés par l'IAT. /O: /IMPORTS /EXPORTS /RELOC /STRINGS /ENTRY /XREF /DEMANGLE /SYSCALL /ASM:NASM... (DISNT /?). Syntaxe : <code>DISNT [options] fichier</code>. Porté de DISNT.PAS du dépôt DEV-COOLS (commande de CMD.EXE, demande 164) ; voir <a href="Programmes-Developer-Kit#désassembleurs-de-dev-cools-14-commandes">Désassembleurs de DEV-COOLS</a>.</td></tr>
	<tr><td><b>DISOBJ</b></td><td>Analyse et désassemble un fichier objet .OBJ, OMF (MASM, TASM, Turbo Pascal, NASM, 16 et 32 bits) ou COFF i386 : chaque enregistrement (LNAMES, SEGDEF, PUBDEF, EXTDEF, LEDATA, FIXUPP...) ou les sections et symboles COFF, et le code annoté par les corrections. Sans fichier, il le demande ; sans sortie, le résultat va à l'écran. Syntaxe : <code>DISOBJ [fichier-obj] [sortie] [/LANGUAGE:TEXT|TURBOPASCAL]</code>. Porté de DISOBJ.PAS du dépôt DEV-COOLS (commande de CMD.EXE, demande 164) ; voir <a href="Programmes-Developer-Kit#désassembleurs-de-dev-cools-14-commandes">Désassembleurs de DEV-COOLS</a>. Corrigé (demande 168) : lit aussi les anciens objets de MASM 1.0 (mention « objet MASM 1.0 (ancien format) »).</td></tr>
	<tr><td><b>DISOVL</b></td><td>Désassemble un overlay DOS (.OVL, en-tête MZ) en .ASM 8086/80286/80386 : suit le flux d'exécution, nomme les sous-programmes et les étiquettes, applique les relogements MZ, annote les interruptions DOS et les ports, signale les instructions du mode protégé et finit par un rapport. Syntaxe : <code>DISOVL [-o fichier] [-loadseg:XXXX] [-reloc:XXXX] [-entry:XXXX] [-map fichier] [-v] [-hex] fichier.ovl</code>. Porté de DISOVL.PAS du dépôt DEV-COOLS (commande de CMD.EXE, demande 164) ; voir <a href="Programmes-Developer-Kit#désassembleurs-de-dev-cools-14-commandes">Désassembleurs de DEV-COOLS</a>.</td></tr>
	<tr><td><b>DISPAK</b></td><td>Désassemble une cartouche .PAK du TRS-80 Color Computer 3 (6809E ou HD6309 avec -cpu 6309 ; en-tête PAK reconnu, ou ROM brute) en .ASM, liste .LST ou texte : étiquettes, octets, cycles, registres GIME/SAM/PIA, EQU, références croisées, chaînes, symboles (-symbols). DISPAK -h pour toutes les options. Syntaxe : <code>DISPAK [options] fichier.pak [fichier.asm]</code>. Porté de DISPAK.PAS du dépôt DEV-COOLS (commande de CMD.EXE, demande 164) ; voir <a href="Programmes-Developer-Kit#désassembleurs-de-dev-cools-14-commandes">Désassembleurs de DEV-COOLS</a>.</td></tr>
	<tr><td><b>DISPCODE</b></td><td>Désassembleur de p-code UCSD p-System II ; la sortie est relue telle quelle par ASMPCODE. Syntaxe : <code>DISPCODE fichier [/S=début] [/N=nb] [/NOOPCODE]</code>. Porté de DISPCODE.PAS du dépôt DEV-COOLS (commande de CMD.EXE, demande 164) ; voir <a href="Programmes-Developer-Kit#désassembleurs-de-dev-cools-14-commandes">Désassembleurs de DEV-COOLS</a>.</td></tr>
	<tr><td><b>DISPRG</b></td><td>Désassembleur des programmes Atari ST (.PRG, .TOS, .TTP, .APP, .GTP, .ACC, 68000) en source .S : sections TEXT, DATA et BSS, table des symboles, relogements ; les modes d'adressage interdits sur le 68000 deviennent des DC.W. Syntaxe : <code>DISPRG fichier.prg [-o sortie.s] [-v] [-hex] [-sym] [-reloc] [-data]</code>. Porté de DISPRG.PAS du dépôt DEV-COOLS (commande de CMD.EXE, demande 164) ; voir <a href="Programmes-Developer-Kit#désassembleurs-de-dev-cools-14-commandes">Désassembleurs de DEV-COOLS</a>.</td></tr>
	<tr><td><b>DISSYS</b></td><td>Désassembleur récursif de noyaux et pilotes DOS 16 bits (MSDOS.SYS, IO.SYS, pilotes DEVICE=, .COM, .EXE MZ, image brute comme OS2LDR) : suit les CALL et JMP, annote l'en-tête de pilote (Strategy, Interrupt), les appels INT 21h/2Fh/13h/10h et les structures DOS (DPB, SFT, MCB, InDOS). Exemple : DISSYS C:\OS2LDR /FMT:RAW /SEG:2000 /O:D:\LDR.ASM. Syntaxe : <code>DISSYS fichier [/O:fichier] [/FMT:SYS|COM|EXE|RAW|AUTO] [/SEG:xxxx] [options]</code>. Porté de DISSYS.PAS du dépôt DEV-COOLS (commande de CMD.EXE, demande 164) ; voir <a href="Programmes-Developer-Kit#désassembleurs-de-dev-cools-14-commandes">Désassembleurs de DEV-COOLS</a>.</td></tr>
	<tr><td><b>DISZ80</b></td><td>Désassembleur Zilog Z80 complet (CB, ED, DD/FD, DDCB, IXH/IXL, SLL) : listing ou source réassemblable par ASMZ80 (-S). Syntaxe : <code>DISZ80 [-A=adr] [-D=adr,nb] [-S] [-O=nom] fichier</code>. Porté de DISZ80.PAS du dépôt DEV-COOLS (commande de CMD.EXE, demande 164) ; voir <a href="Programmes-Developer-Kit#désassembleurs-de-dev-cools-14-commandes">Désassembleurs de DEV-COOLS</a>.</td></tr>
	<tr><td><b>DOSKEY</b></td><td>Cette commande permet de charger le programme DOSKEY.</td></tr>
	<tr><td><b>EDIT</b></td><td>Éditeur de texte plein écran en mode texte, portage d'EDIT.PAS du dépôt Pasdows95 (clone de l'éditeur de MS-DOS) : menus Fichier, Edition, Recherche, Vue, Options et Aide, sélection, presse-papiers du système, recherche et remplacement, fenêtre fragmentée, barres de défilement ; en session plein écran ou dans une fenêtre OS/2, avec la souris dans les deux cas (demande 207) ; sélection en bloc par Alt+Maj+flèches (demande 280), menus en cascade à la souris (demande 290), outils du menu Edition du Bloc-notes et Annuler (demande 291), <code>HISTORY | EDIT</code> (demande 293) et <code>HISTORY EDIT</code> de CMD.EXE (demande 307) ; <code>EDIT [/ASCII128] [fichier]</code>, <code>commande | EDIT</code>, <code>EDIT /?</code>, <code>EDIT /TEST</code>, <code>EDIT /BENCH</code>. Voir <a href="#commande-edit--éditeur-de-texte-plein-écran-editpas">Commande EDIT</a>.</td></tr>
	<tr><td><b>EDLIN</b></td><td>Cette commande permet de lancer l'éditeur en ligne de commande.</td></tr>
	<tr><td><b>ELFRUN</b></td><td>Couche Linux (nouveau, demande 230) : exécute un programme Linux lié statiquement (ELF x86-64 ou i386). Il n'est pas nécessaire de la taper : le chargeur du noyau la lance pour tout fichier ELF, il suffit de taper le nom du programme (<code>ASM68 TEST.ASM</code>). <code>ELFRUN /INFO programme</code>, <code>ELFRUN /TRACE programme</code>, <code>ELFRUN /TEST</code>. Voir <a href="#programmes-linux-elf-dans-cmdexe-et-bash-nouveau-demande-230">Programmes Linux (ELF) dans CMD.EXE et Bash</a>.</td></tr>
	<tr><td><b>EXE2BIN</b></td><td>Cette commande permet de convertir un fichier EXE en binaire (COM).</td></tr>
	<tr><td><b>F77C</b></td><td>Compilateur Fortran 77 (commande F77C, dossier Developer Kit) écrit en un seul fichier Pascal (F77C.PAS, compilé par OS2PC), d'après F77C86 et F77CW32 du dépôt DEV-COOLS : forme fixe ou libre (<code>/FREE</code>), E/S formatées, fichiers séquentiels et à accès direct, 112 fonctions intrinsèques ; il produit lui-même des exécutables LX pour OS/2 (<code>/T:OS2</code>, par défaut), PE pour Windows (<code>/T:WIN</code>) et MZ pour MS-DOS (<code>/T:DOS</code>) ; exemples dans <code>C:\F77</code>. Voir <a href="Programmes-Developer-Kit#f77c-compilateur-fortran-77-f77cpas">F77C</a>.</td></tr>
	<tr><td><b>FDISK</b></td><td>Cette commande permet de gérer les partitions d'un disque dur ou d'un fichier image de disque (créer, supprimer, activer, afficher, effacer la table), en menu interactif ou en ligne de commande (<code>list</code>, <code>create</code>, <code>delete</code>, <code>activate</code>, <code>init</code>, <code>image</code>, <code>/DISK:n</code>). Importée de MSDOS-0, elle passe par le noyau (<code>KrnDiskCtl</code>) au lieu de l'INT 13h du BIOS.</td></tr>
	<tr><td><b>FIND</b></td><td>Cette commande permet de rechercher une chaine de caractères dans des fichiers. Cette commande est un équivalent du DOS.</td></tr>
	<tr><td><b>FORMAT</b></td><td>Cette commande permet de formater une disquette, une partition de disque dur ou de clé USB, le disque virtuel ou un fichier image de disquette, en FAT12, FAT16, FAT32, HPFS ou NTFS (/FS:, /V:, /Q, /F:, /Y).</td></tr>
	<tr><td><b>FREE</b></td><td>Commande interne de CMD.EXE, comme celle de 4DOS (demande 311) : <code>FREE [unité: ...]</code> affiche le nom du volume, l'espace disque total, utilisé et libre en octets (séparateurs de milliers) ; sans paramètre, l'unité courante. Voir <a href="#commandes-de-4dos--history-edit-reboot-pushd-popd-free-nouveau-demandes-307-à-311">Commandes de 4DOS (307 à 311)</a>.</td></tr>
	<tr><td><b>FSACCESS</b></td><td>Cette commande permet de choisir les unités d'OS/2 que voient les sessions DOS : <code>FSACCESS [!] E:</code> (cacher ou montrer une lettre), <code>FSACCESS [!] D-G</code> (une plage), <code>FSACCESS E = C:</code> ou <code>FSACCESS F = C:\JEUX</code> (une lettre DOS associée à une unité d'OS/2 ou à un répertoire : des unités virtuelles faites de répertoires). Table du noyau (KrnTaskCtl 96/97), aussi commande interne de COMMAND.COM.</td></tr>
	<tr><td><b>GIT</b></td><td>Zero Git (nouveau) : la commande <code>git</code> de gestion de versions, compatible avec git 2.47 (mêmes commandes, options principales, sorties et format de dépôt <code>.git</code>) ; aide en français ; voir <a href="#commande-git--zero-git-gitpas">Commande GIT</a>.</td></tr>
	<tr><td><b>GRAFTABL</b></td><td>Cette commande permet d'effectuer le chargement en mémoire conventionnelle d'une table de police de caractères pour les modes graphiques.</td></tr>
	<tr><td><b>GREP</b></td><td>Cette commande cherche des motifs (expressions régulières de base ou étendues, chaînes fixes) dans des fichiers ou dans l'entrée standard, comme <code>grep</code> d'Unix : portage de la commande GREP de Linux-0 (<code>-i -v -w -x -n -c -l -L -o -r -E -F -e -f -A -B -C -m</code>, <code>--include</code>, <code>--exclude</code>, et <code>/I /V /N /C</code>) ; jokers développés par GREP lui-même, à droite d'un tube (<code>DIR | GREP -i "\.exe$"</code>) ou après <code>&lt;</code>.</td></tr>
	<tr><td><b>HC</b></td><td>Compilateur d'aide WinHelp 3.x et, depuis la demande 277, WinHelp 4 de Windows 95 (<code>/W4</code>) (clone du Microsoft Help Compiler), porté de HC.PAS du dépôt DEV-COOLS (nouveau, demande 272) : projet <code>.HPJ</code> + sources <code>.RTF</code> → fichier <code>.HLP</code> (|SYSTEM, |TOPIC compressé, |CONTEXT, |CTXOMAP, |TTLBTREE, et l'index des mots-clés |KWBTREE, |KWDATA, |KWMAP depuis la demande 277) ; <code>HC /DUMP fichier.HLP</code> vérifie un fichier d'aide ; exemples dans <code>C:\HC</code> ; voir <a href="Commandes#commandes-hc-et-rc--aide-winhelp-et-ressources-dos2-et-de-windows-hcpas-et-rcpas">HC et RC</a>.</td></tr>
	<tr><td><b>HG</b></td><td>Zero Hg (nouveau, demande 301) : la commande <code>hg</code>, clone de Mercurial (init, clone, add, status, commit, log -G, diff, update, merge, branch, tag, heads, summary, pull, push, serve) ; dépôt <code>.hg</code> de Mercurial (revlog, dirstate), mêmes identifiants de changesets ; clone et pull aussi par http:// ; aide en français ; voir <a href="#commande-hg--zero-hg-clone-de-mercurial-hgpas-nouveau-demande-301">Commande HG</a>.</td></tr>
	<tr><td><b>HOST</b></td><td>Adresse IP d'un nom (DNS, TCPIP32.DLL).</td></tr>
	<tr><td><b>HTOP</b></td><td>Visualiseur interactif des processus, à la manière de <code>htop</code> (demande 273) : jauges du processeur, de la mémoire et de l'échange, tâches, charge moyenne, durée de marche, liste triable des processus (PID, utilisateur, priorité, mémoire, processeur, temps), arbre, recherche, filtre, signal (arrêt), priorité ; en plein écran, dans une fenêtre OS/2 et dans un terminal SSH. Voir <a href="#commande-htop--processus-en-direct-façon-htop-htoppas-nouveau-demande-273">Commande HTOP</a>.</td></tr>
	<tr><td><b>IFCONFIG</b></td><td>État et configuration de l'interface réseau lan0 (TCPIP32.DLL).</td></tr>
	<tr><td><b>IPCONFIG</b></td><td>Cette commande affiche la configuration IP de l'ordinateur, comme IPCONFIG de Windows : adresse, masque et passerelle de lan0 ; <code>/ALL</code> ajoute le nom de l'hôte, la carte, l'adresse physique, le DHCP (serveur, bail) et le DNS ; <code>/RENEW</code> refait la demande DHCP. Elle est portée de Pasdows 95 : IPHLPAPI y est remplacé par TCPIP32.DLL (TCPIPINFO). <code>/RENEW</code> affiche chaque étape du DHCP pendant la demande (TCPIPDHCPLOG) et un diagnostic en cas d'échec.</td></tr>
	<tr><td><b>JOIN</b></td><td>Cette commande permet de créer une unité de disque virtuelle dont la racine est un répertoire (<code>JOIN X: C:\JEUX</code>) et de la retirer (<code>JOIN X: /D</code>) ; sans paramètre, elle affiche les unités virtuelles. Le noyau traduit les chemins (KrnTaskCtl 94/95) pour tous les programmes OS/2 et les sessions DOS.</td></tr>
	<tr><td><b>JOVIALC</b></td><td>Compilateur Jovial 73 (commande JOVIALC, demande 386) écrit en un seul fichier Pascal (JOVIALC.PAS, compilé par OS2PC), d'après JOVIAL86 et JOVCW32 du dépôt DEV-COOLS : ITEM, TABLE, TYPE, STATUS, PROC, CASE, FOR, GOTO, COMPOOL, OUTPUT et INPUT, dialecte MODULE de DEV-COOLS ; il produit lui-même des exécutables LX pour OS/2 (<code>/T:OS2</code>, par défaut), PE pour Windows (<code>/T:WIN</code>) et MZ pour MS-DOS (<code>/T:DOS</code>) ; exemples dans <code>C:\JOVIAL</code>. Voir <a href="Programmes-Developer-Kit#jovialc--compilateur-jovial-73-demande-386">JOVIALC</a>.</td></tr>
	<tr><td><b>KEYB</b></td><td>Cette commande permet de choisir la disposition du clavier : <code>KEYB xx[,yyy[,fichier]] [/E] [/ID:nnn]</code>, 23 pays (BE BR CF CZ DK FR GR HU IT LA NL NO PL PO SF SG SL SP SU SV UK US YU), pages de codes 437, 850, 852, 860, 863 et 865 ; plans normal, Maj et Alt Gr, touches mortes. Les dispositions sont écrites dans KEYB.PAS par <b>TOOLS/MKKEYB.PY</b> ; le noyau les applique (KrnKbdCtl 6) aux programmes en mode texte, aux sessions DOS et à Presentation Manager. Nouveau : l'objet Clavier du bureau choisit aussi la disposition et la garde dans CONFIG.SYS (<code>DEVINFO=KBD</code>, relue au démarrage), voir <a href="Workplace-Shell#nouveau--objet-clavier-disposition-et-minutage">Objet Clavier</a>.</td></tr>
	<tr><td><b>KEYS</b></td><td>Cette commande permet de rappeler les commandes déjà tapées : <code>KEYS ON</code> (flèches haut et bas), <code>KEYS OFF</code>, <code>KEYS LIST</code> (les commandes gardées) ; sans paramètre, l'état actuel. L'historique est celui de l'éditeur de ligne du noyau (KrnTaskCtl 98/99).</td></tr>
	<tr><td><b>LABEL</b></td><td>Cette commande permet d'afficher, de créer, de changer ou de supprimer le nom d'un volume (<code>LABEL [lecteur:][nom]</code>), comme LABEL d'OS/2 : numéro de série et nom par DosQueryFSInfo, nouveau nom par DosSetFSInfo (niveau 2) sur le système de fichiers de l'unité (HPFS, FAT32, NTFS...).</td></tr>
	<tr><td><b>LAZYGIT</b></td><td>Zero Lazygit (nouveau, demande 274) : interface texte de git en panneaux, dans l'esprit de lazygit (statut, fichiers, branches, commits, remise, différences en couleurs, journal des commandes) ; plein écran, fenêtre OS/2 et <b>session SSH</b> ; voir <a href="Programmes-Developer-Kit#zero-lazygit-lazygitpas-nouveau-demande-274">Zero Lazygit</a>.</td></tr>
	<tr><td><b>LHICE</b></td><td>Cette commande (portée du dépôt corail) crée et lit des archives LHarc/ICE (.ICE, méthodes -lh0- et -lh1-) : <code>LHICE a|u|m|f|d|e|x|p|l|v|t [/switches] archive[.ICE] [fichiers]</code>.</td></tr>
	<tr><td><b>LINK</b></td><td>Éditeur de liens OMF, porté de LINK.PAS du dépôt DEV-COOLS (commande de CMD.EXE) : lie les .OBJ de MASM et les bibliothèques .LIB en programme <b>MS-DOS</b> (MZ ou .COM avec /TINY), <b>OS/2 1.x</b> (NE 16 bits), <b>OS/2 2.x/Warp</b> (LX 32 bits) ou <b>Windows</b> (PE 32 bits, console ou fenêtre) ; syntaxe de LINK de Microsoft et de LINK386 (<code>LINK objs,exe,map,libs,def;</code>), fichier .DEF (NAME, EXETYPE, IMPORTS, STACKSIZE...), /FORMAT, /MAP, /API, fichiers de réponse.</td></tr>
	<tr><td><b>MACHORUN</b></td><td>Couche macOS (nouveau, demande 240) : exécute un programme macOS en mode console (Mach-O 64 bits x86-64 ou arm64, ou fichier universel). Il n'est pas nécessaire de la taper : le chargeur du noyau la lance pour tout fichier Mach-O, il suffit de taper le nom du programme. <code>MACHORUN /INFO programme</code>, <code>MACHORUN /TRACE programme</code>, <code>MACHORUN /TEST</code>, <code>MACHORUN /ARCH:ARM64 programme</code> (tranche arm64 d'un fichier universel). Voir <a href="#programmes-macos-mach-o-dans-cmdexe-et-bash-nouveau-demande-240">Programmes macOS (Mach-O) dans CMD.EXE et Bash</a>. Nouveau (demande 262) : <code>MACHORUN programme</code> exécute aussi un programme ELF 64 bits aarch64 statique de Linux ou d'Android (par exemple écrit par <code>CPPC /T:ANDROID64</code>) ; voir <a href="Compatibilité-et-virtualisation#programmes-macos-mach-o-64-bits-x86-64-et-arm64--couche-machorun-nouveau">Programmes macOS (Mach-O)</a>.</td></tr>
	<tr><td><b>MAKEINI</b></td><td>Cette commande permet de recréer les fichiers d'initialisation du système (OS2.INI et OS2SYS.INI) avec les valeurs par défaut : <code>MAKEINI fichier.INI fichier.RC</code> (INI.RC pour OS2.INI, INISYS.RC pour OS2SYS.INI) ou <code>MAKEINI utilisateur.INI système.INI</code> (les deux) ; le fichier endommagé est renommé en .BAK, les clés d'un fichier sain sont gardées ou remplacées selon le .RC (REPLACEMODE, KEEPDATA).</td></tr>
	<tr><td><b>MASM</b></td><td>Macro assembleur 8086 compatible MASM 5.x, porté de MASM.PAS du dépôt DEV-COOLS (commande de CMD.EXE) : assemblage en deux passes, fichiers .OBJ (OMF) et .LST, macros, STRUC, blocs IF ; l'option /EXE écrit un exécutable MS-DOS que la machine virtuelle DOS lance directement ; exemples dans C:\MASM. Corrigé (version 1.1) : les .OBJ suivent la norme OMF (mot LOCAT des FIXUPP octet fort d'abord, cadre F5, groupe DGROUP nommé, MODEND normal) et se lisent par DISOBJ et LINK comme ceux de TASM ou de NASM ; voir <a href="Programmes-Developer-Kit#macro-assembler-masmpas">Macro Assembler</a>. Corrigé (version 1.2, demande 168) : corrections pour les données relogeables (<code>DW etiquette</code>, <code>DD etiquette</code>, <code>DW SEG x</code>) et pour les références aux symboles <code>EXTRN</code> (EXTDEF) : un programme de plusieurs modules se lie par LINK dans les deux sens (exemples EXTMAIN.ASM et EXTLIB.ASM).</td></tr>
	<tr><td><b>MEM</b></td><td>Cette commande permet d'afficher les informations sur la mémoire, comme MEM d'OS/2 : résumé (mémoire physique, zone des processus, tas du noyau, images des DLL), <code>/CLASSIFY</code> (programmes et DLL), <code>/DEBUG</code> (chaque bloc de mémoire physique et son propriétaire), <code>/FREE</code> (zones libres), <code>/MODULE nom</code>, <code>/PAGE</code> (pause à chaque écran) ; valeurs de MEMMAN= et MAXWAIT= de CONFIG.SYS ; blocs (MCB) d'une session DOS ouverte. Aussi commande interne de COMMAND.COM.</td></tr>
	<tr><td><b>ML</b></td><td>Assembleur 80386 (Win32), compatible MASM 6, porté de ML.PAS du dépôt DEV-COOLS (commande de CMD.EXE) : .386, .MODEL FLAT, PROC USES, LOCAL, INVOKE ; exécutable <b>PE32</b> console (qui s'exécute dans OS2-Zero), objet COFF (/c), listing (/Fl) ; erreurs <code>FICHIER(ligne) : erreur : texte</code>, code de retour 0, 1 ou 2 ; exemples dans <code>C:\ASMDEV</code>. Optimisé pour OS2PC (demande 373) : environ cinq fois plus rapide, mêmes fichiers produits. Voir <a href="Programmes-Developer-Kit#assembleurs-de-dev-cools-11-processeurs">Assembleurs de DEV-COOLS</a>.</td></tr>
	<tr><td><b>MODE</b></td><td>Cette commande permet d'effectuer la gestion des paramètres d'un périphérique, comme MODE d'OS/2 : état de tous les périphériques (<code>/STATUS</code>), ports série (<code>MODE COM2 9600,E,7,2</code> ou <code>BAUD= PARITY= DATA= STOP= RETRY=</code>, programmation de l'UART), imprimantes (<code>MODE LPT1 132,8,P</code>, <code>COLS= LINES= RETRY=</code>, redirection <code>MODE LPT1=COM2</code>), clavier (<code>MODE CON RATE= DELAY=</code>), écran (<code>MODE CO80</code>, <code>MODE CON COLS= LINES=</code>) et pages de codes (<code>CODEPAGE PREPARE / SELECT / REFRESH / STATUS</code>).</td></tr>
	<tr><td><b>MODULA2C</b></td><td>Compilateur Modula-2 (commande MODULA2C, dossier Developer Kit) écrit en un seul fichier Pascal (MODULA2C.PAS, compilé par OS2PC), d'après les compilateurs Modula-2 du dépôt DEV-COOLS ; il produit lui-même, sans assembleur ni éditeur de liens, des exécutables LX 32 bits pour OS/2 (cible par défaut, <code>/T:OS2</code>), PE 32 bits pour Windows (<code>/T:WIN</code>) et MZ 8086 pour MS-DOS (<code>/T:DOS</code>) ; Modula-2 de PIM3/PIM4 avec des apports d'ISO (modules de définition et d'implémentation, modules locaux, types opaques, coroutines, EXTERNAL vers une DLL) ; bibliothèques PIM et ISO intégrées ; modules cherchés dans le répertoire du source et dans <code>/I:</code> ; options <code>/O:</code>, <code>/SYNTAX</code>, <code>/NOCHECKS</code>, <code>/PRG</code>... (<code>MODULA2C /?</code>) ; exemples dans C:\MODULA2 ; voir <a href="Programmes-Developer-Kit#modula2c-compilateur-modula-2-modula2cpas">Developer Kit</a>.</td></tr>
	<tr><td><b>MORE</b></td><td>Cette commande permet de recevoir l'entrée puis l'affichage sur un périphérique un écran à la fois.</td></tr>
	<tr><td><b>MOVE</b></td><td>Déplacer des fichiers.</td></tr>
	<tr><td><b>NC</b></td><td>North Commander (dossier Système OS2-Zero), gestionnaire de fichiers à deux panneaux. Nouveau (demande 156) : tapé dans une session OS/2 <b>plein écran</b>, dans un terminal <b>SSH</b> ou sur la console série, il s'ouvre en <b>mode texte</b> (panneaux, menus F9, F1 à F10, visualiseur, éditeur, copie, NC.EXT, Ctrl+O) ; du bureau ou d'une fenêtre OS/2, c'est la fenêtre du Presentation Manager, comme avant. <code>NC [/TEXT | /GUI | /GRAPHICS] [répertoire_gauche] [répertoire_droit]</code>, <code>NC /?</code>. Voir <a href="Programmes-Système#north-commander--mode-texte-plein-écran-ssh-nouveau-demande-156">North Commander : mode texte</a>.</td></tr>
	<tr><td><b>NET</b></td><td>Lecteurs réseau (NET USE, SMB.IFS).</td></tr>
	<tr><td><b>NODE</b></td><td>Zero Node.js, la commande node d'OS2-Zero : moteur JavaScript ES2023 et environnement de Node.js v22 (<code>node fichier.js</code>, <code>-e</code>, <code>-p</code>, REPL, <code>--check</code>, <code>--test</code>, <code>require</code> et modules ES, <code>fs</code>, <code>path</code>, <code>events</code>, <code>child_process</code>...) ; voir <a href="Programmes-Developer-Kit#node--le-moteur-zero-nodejs-nodepas-nouveau">NODE</a>.</td></tr>
	<tr><td><b>NPM</b></td><td>Gestionnaire de paquets de Zero Node.js, compatible avec npm 10 (dossier Developer Kit) : <code>npm init</code>, <code>install</code>, <code>ci</code>, <code>run</code>, <code>ls</code>, <code>view</code>, <code>outdated</code>, <code>audit</code>, <code>exec</code>, <code>publish</code>... avec les options de npm ; paquets du registre registry.npmjs.org en HTTPS ; voir <a href="Programmes-Developer-Kit#zero-nodejs--npm-npx-et-zero-nodejs-developer-nouveau">Zero Node.js</a>. <b>Nouveau (demande 366)</b> : <code>npm /BENCH[:dossier]</code>, banc d'essai sans réseau (temps et empreintes : SHA-512, SHA-1, SHA-256, gzip, gunzip, JSON, semver, puis <code>npm pack</code>, <code>install</code>, <code>ls</code>, <code>ci</code> ; console et COM1) et <code>npm /BENCH[:dossier] commande...</code>, chronomètre d'une commande ; NPM est compilé avec les registres d'OS2PC : banc 41,3 → 13,7 s dans QEMU, <code>npm ci</code> d'un projet express (71 paquets) 12,6 → 8,5 s, mêmes empreintes.</td></tr>
	<tr><td><b>NPX</b></td><td>Exécuteur de paquets de Zero Node.js, compatible avec npx (<code>npx cowsay hi</code>, <code>npx -p paquet commande</code>, <code>npx -c "commande"</code>) : il passe par <code>npm exec</code>, comme le vrai npx.</td></tr>
	<tr><td><b>OBERONC</b></td><td>Compilateur Oberon (commande OBERONC, dossier Developer Kit) écrit en un seul fichier Pascal (OBERONC.PAS, compilé par OS2PC), d'après les compilateurs Oberon du dépôt DEV-COOLS : Oberon, Oberon-2 et Oberon-07 ; il produit lui-même des exécutables LX pour OS/2 (<code>/T:OS2</code>, par défaut), PE pour Windows (<code>/T:WIN</code>) et MZ pour MS-DOS (<code>/T:DOS</code>), avec les modules Oakwood (Out, In, Files, Math, Strings...) intégrés ; exemples dans <code>C:\OBERON</code>. Voir <a href="Programmes-Developer-Kit#oberonc-compilateur-oberon-oberoncpas">OBERONC</a>.</td></tr>
	<tr><td><b>OS9ASM</b></td><td>Assembleur Motorola 6809, OS-9 de Microware, porté de ASM.PAS du dépôt DEV-COOLS (commande de CMD.EXE) : module OS-9 (.obj), listing sur la sortie standard ; appels F$Exit et I$WritLn ; erreurs <code>FICHIER(ligne) : erreur : texte</code>, code de retour 0, 1 ou 2 ; exemples dans <code>C:\ASMDEV</code>. Voir <a href="Programmes-Developer-Kit#assembleurs-de-dev-cools-11-processeurs">Assembleurs de DEV-COOLS</a>.</td></tr>
	<tr><td><b>PASCAL4</b></td><td>Pascal/4 : compilateur d'un Pascal étendu aux instructions de gestion d'ABAP/4 (tables internes, SQL intégré pour SQLite, PostgreSQL, MariaDB, Oracle, SQL Server et ODBC, domaines, tables persistantes, types DECIMAL/DATE/QUANTITY, écrans de sélection, formulaires, rapports, événements, transactions, droits, verrous, modules fonction, RFC, travaux d'arrière-plan) ; traduit le .P4 en Pascal et appelle OS2PC.EXE ; exemples dans C:\PASCAL4. <code>PASCAL4 /BENCH</code> (demande 363) est le banc d'essai du traducteur (temps et empreintes sur la console et COM1), <code>/BENCHC</code> y ajoute la compilation par OS2PC ; voir <a href="Programmes-Developer-Kit#compilateur-pascal4-pascal4pas">Compilateur Pascal/4</a>.</td></tr>
	<tr><td><b>PATCH</b></td><td>Cette commande permet d'appliquer des correctifs (octets) à un fichier : <code>PATCH fichier</code> (mode interactif : position, 16 octets affichés, nouvelles valeurs, confirmation avant l'écriture) ou <code>PATCH fichier.PAT /A</code> (fichier de correctifs à lignes FILE, VER, CHA : toutes les vérifications avant le premier changement ; code de sortie 2 si une vérification échoue).</td></tr>
	<tr><td><b>PERL</b></td><td>Zero Perl (demande 219), interpréteur Perl 5 (comportement de perl 5.38) écrit en un seul fichier Pascal (PERL.PAS) : <code>perl fichier.pl</code>, <code>-e</code>, <code>-E</code>, <code>-n</code>, <code>-p</code>, <code>-l</code>, <code>-a</code>, <code>-F</code>, <code>-i</code>, <code>-c</code>, <code>-w</code>, <code>-I</code>, <code>-M</code>, <code>-x</code>, <code>-s</code>, <code>-0</code>, <code>-v</code>, <code>-V</code> ; expressions régulières, références, objets, modules en Perl pur (une soixantaine intégrés, les autres dans <code>C:\PERL\LIB</code> et <code>C:\PERL\SITE\LIB</code>) ; erreurs « ... at fichier line N. » et code de sortie ; exemples dans <code>C:\PERL</code>. Voir <a href="Programmes-Developer-Kit#zero-perl-perlpas-et-zero-cpan-cpanpas-nouveau-demande-219">Zero Perl</a>.</td></tr>
	<tr><td><b>PING</b></td><td>Écho ICMP vers un hôte (TCPIP32.DLL).</td></tr>
	<tr><td><b>PIP</b></td><td>Clone de la commande <b>pip</b> 24.3.1 de Python (demande 317), écrit en un seul fichier Pascal (PIP.PAS, compilé par OS2PC) : <code>install</code>, <code>uninstall</code>, <code>list</code>, <code>freeze</code>, <code>show</code>, <code>check</code>, <code>download</code>, <code>wheel</code>, <code>search</code>, <code>index</code>, <code>cache</code>, <code>config</code>, <code>hash</code>, <code>inspect</code>, <code>debug</code> ; wheels en Python pur depuis PyPI (HTTPS) ou l'index local C:\PIPPKG, dans le <code>site-packages</code> de PYTHON3.EXE ; <code>python3 -m pip</code> le lance aussi. Voir <a href="#commande-pip--clone-de-pip-pippas">PIP</a>.</td></tr>
	<tr><td><b>PL1C</b></td><td>Compilateur PL/I (PL/1) (commande PL1C, dossier Developer Kit ; demande 270) écrit en un seul fichier Pascal (PL1C.PAS, compilé par OS2PC) d'après les compilateurs PL/I du dépôt DEV-COOLS : DECLARE (FIXED BINARY et DECIMAL, FLOAT, CHARACTER VARYING, BIT, PICTURE, POINTER), tableaux et structures, PUT et GET LIST, EDIT et DATA, fichiers STREAM et RECORD, ON-units, BASED, %INCLUDE ; il produit lui-même des exécutables LX pour OS/2 (<code>/T:OS2</code>, par défaut), PE pour Windows (<code>/T:WIN</code>) et MZ pour MS-DOS (<code>/T:DOS</code>) ; plusieurs sources sont liés (le premier contient la procédure <code>OPTIONS(MAIN)</code>) ; exemples dans <code>C:\PL1</code>. Voir <a href="Programmes-Developer-Kit#pl1c-compilateur-pli-pl1cpas">PL1C</a>.</td></tr>
	<tr><td><b>PMSHELL</b></td><td>Bureau de Presentation Manager (Workplace Shell), lancé au démarrage par <code>PROTSHELL=</code> ; <code>PMSHELL /?</code> affiche son aide en texte sans ouvrir le bureau (nouveau, demande 211). Voir <a href="Workplace-Shell#pmshell---aide-en-texte-corrigé-demande-211">Workplace Shell</a>.</td></tr>
	<tr><td><b>POPD</b></td><td>Commande interne de CMD.EXE, comme celle de 4DOS (demande 310) : <code>POPD [*]</code> revient à l'unité et au répertoire sauvegardés par PUSHD ; <code>POPD *</code> vide la pile. Voir <a href="#commandes-de-4dos--history-edit-reboot-pushd-popd-free-nouveau-demandes-307-à-311">Commandes de 4DOS (307 à 311)</a>.</td></tr>
	<tr><td><b>POWER</b></td><td>Gestion de l'alimentation, portée de POWER.PAS de MSDOS-0 avec les mêmes paramètres (nouveau, demande 223) : <code>POWER</code> affiche l'état (réglage, économie d'énergie active ou non, temps de repos du processeur, extinction de l'écran, APM, ACPI), <code>POWER ADV:MAX|MIN|REG|STD</code> change le réglage gardé par le noyau, <code>POWER ADV:OFF</code> éteint l'ordinateur. Voir <a href="#commande-power--gestion-de-lalimentation-powerpas">Commande POWER</a>.</td></tr>
	<tr><td><b>PSCRIPT</b></td><td>Interpréteur de PascalScript en mode console, porté de DEV-COOLS : <code>PSCRIPT script.psc [arguments]</code> ; exemples dans <code>C:\PSCRIPT</code>. Voir <a href="#commande-pscript--interpréteur-pascalscript-pscriptpas">PSCRIPT</a>.</td></tr>
	<tr><td><b>PUSHD</b></td><td>Commande interne de CMD.EXE, comme celle de 4DOS (demande 309) : <code>PUSHD [chemin]</code> empile l'unité et le répertoire courants et, avec un chemin, change d'unité et de répertoire. Voir <a href="#commandes-de-4dos--history-edit-reboot-pushd-popd-free-nouveau-demandes-307-à-311">Commandes de 4DOS (307 à 311)</a>.</td></tr>
	<tr><td><b>RAR</b></td><td>Clone de la commande RAR 6.02 (nouveau, demande 389) : <code>RAR &lt;commande&gt; [-options] archive [@listes] [fichiers] [chemin\]</code> ; crée, met à jour, liste, teste et extrait les archives RAR 5.0 (lisibles par RAR, UnRAR et 7-Zip), décompresse celles du vrai RAR et lit les fichiers stockés des archives RAR 4.x. Voir <a href="#commande-rar--clone-de-rar-602-pour-les-archives-rar-50-rarpas-nouveau-demande-389">RAR</a>.</td></tr>
	<tr><td><b>RC</b></td><td>Compilateur de ressources d'OS/2 <b>et</b> de Windows, porté de RC.PAS du dépôt DEV-COOLS (nouveau, demande 272) : <code>.RC</code> → <code>.RES</code> d'OS/2 (Presentation Manager : ICON, POINTER, BITMAP, FONT, MENU/SUBMENU, DLGTEMPLATE et tous les contrôles de PM, STRINGTABLE, MESSAGETABLE, ACCELTABLE, RCDATA, HELPTABLE...) ou de Windows 16/32 bits ; cible par <code>/OS2</code>, <code>/WIN</code> ou détectée d'après le script ; <code>RC fichier.RC programme.EXE</code> lie les ressources au programme (PE, ou LX depuis la demande 276) ; ASSOCTABLE, macros <code>#define</code> à paramètres, conversion des BMP et polices .FNT de Windows au format d'OS/2 (demande 276) ; <code>RC /DUMP</code> ; exemples dans <code>C:\RC</code> ; voir <a href="Commandes#commandes-hc-et-rc--aide-winhelp-et-ressources-dos2-et-de-windows-hcpas-et-rcpas">HC et RC</a>.</td></tr>
	<tr><td><b>REBOOT</b></td><td>Commande interne de CMD.EXE, comme celle de 4DOS (demande 308) : <code>REBOOT [/C] [/V] [/M] [/S]</code> redémarre l'ordinateur à chaud (ou à froid avec <code>/C</code>), toujours après une confirmation O/N, les fichiers et les tampons des disques écrits avant. Voir <a href="#commandes-de-4dos--history-edit-reboot-pushd-popd-free-nouveau-demandes-307-à-311">Commandes de 4DOS (307 à 311)</a>.</td></tr>
	<tr><td><b>REPLACE</b></td><td>Cette commande permet de remplacer un fichier. Cette commande est un équivalent du DOS.</td></tr>
	<tr><td><b>RESTORE</b></td><td>Cette commande permet de restaurer les fichiers sauvegardés par BACKUP, à leur chemin d'origine, depuis des disquettes (demandées une par une, parties recollées) ou une unité de disque dur (/S, /P, /M, /N, /B:, /A:, /E:, /L:).</td></tr>
	<tr><td><b>RUSTC</b></td><td>Compilateur Rust (commande RUSTC, dossier Developer Kit) écrit en un seul fichier Pascal (RUSTC.PAS, compilé par OS2PC) : édition 2021, propriété et emprunts vérifiés (erreurs E0382, E0502, E0384...), traits, génériques, <code>enum</code> et <code>match</code>, itérateurs, modules, bibliothèque std de base intégrée ; il produit lui-même des exécutables LX pour OS/2 (<code>/T:OS2</code>, par défaut), PE pour Windows (<code>/T:WIN</code>) et MZ pour MS-DOS (<code>/T:DOS</code>) ; exemples dans <code>C:\RUST</code>. Voir <a href="Programmes-Developer-Kit#rustc-compilateur-rust-rustcpas">RUSTC</a>.</td></tr>
	<tr><td><b>RUBYC</b></td><td>Compilateur Ruby (commande RUBYC, dossier Developer Kit, demandes 266 et 266B) écrit en un seul fichier Pascal (RUBYC.PAS, compilé par OS2PC) : classes, modules et mixins, blocs, <code>proc</code> et <code>lambda</code>, exceptions, entiers illimités, String, Array, Hash, Range, Regexp, Struct, Set, File, <code>require_relative</code> ; il produit lui-même du code natif : exécutables LX pour OS/2 (<code>/T:OS2</code>, par défaut), PE pour Windows (<code>/T:WIN</code>) et MZ pour MS-DOS (<code>/T:DOS</code>) ; exemples dans <code>C:\RUBY</code>. Voir <a href="Programmes-Developer-Kit#rubyc-compilateur-ruby-rubycpas-nouveau-demandes-266-et-266b">RUBYC</a>.</td></tr>
	<tr><td><b>SASS</b></td><td>Compilateur de feuilles de style SCSS vers CSS (nouveau, demande 272), porté de SASS.PAS du dépôt DEV-COOLS : <code>SASS [options] entree.scss [sortie.css | -]</code> ; variables, imbrication et <code>&amp;</code>, <code>@mixin</code>/<code>@include</code>/<code>@content</code>, <code>@function</code>, <code>@extend</code> et substituts <code>%</code>, <code>@if</code>, <code>@for</code>, <code>@each</code>, <code>@while</code>, <code>@import</code>, fonctions de couleur ; <code>/C</code> CSS compact ; exemples dans <code>C:\SASS</code>. Voir <a href="#commande-sass--compilateur-scss-vers-css-sasspas">SASS</a>.</td></tr>
	<tr><td><b>SETVER</b></td><td>Cette commande permet de gérer la table des versions de DOS (C:\SETVER.DAT) : <code>SETVER [lecteur:chemin]</code> liste la table, <code>SETVER fichier n.nn</code> ajoute une entrée, <code>SETVER fichier /DELETE [/QUIET]</code> l'enlève ; le noyau relit la table et la session DOS rend cette version (INT 21h fonction 30h) au programme nommé.</td></tr>
	<tr><td><b>SHARE</b></td><td>Cette commande permet d'activer le contrôle du partage des fichiers dans le noyau : <code>SHARE [/F:espace] [/L:verrous]</code> (modes de partage d'OS/2 pour tous les systèmes de fichiers, espace des noms et nombre de verrous limités) ; sans paramètre, elle affiche l'état et les fichiers ouverts.</td></tr>
	<tr><td><b>SHUTDOWN</b></td><td>Fermer l'ordinateur depuis la ligne de commande (nouveau, demande 222) : sans paramètre, demande « Voulez-vous fermer l'ordinateur (O/N) ? » ; <code>/S</code> arrêt, <code>/R</code> redémarrage, <code>/L</code> fermeture de la session, <code>/T:n</code> délai avec compte à rebours, <code>/A</code> annulation, <code>/W</code> écriture des fichiers seulement, <code>/F</code>, <code>/Y</code>, <code>/C "texte"</code>. Voir <a href="#commande-shutdown--fermer-lordinateur-shutdownpas">Commande SHUTDOWN</a>.</td></tr>
	<tr><td><b>SORT</b></td><td>Cette commande permet de trier une fichier texte ASCII et de retourner le résultat. Cette commande est un équivalent de la commande du DOS.</td></tr>
	<tr><td><b>SOUND</b></td><td>Objet Son du dossier Configuration du système (nouveau, demande 174) ; en ligne de commande (nouveau, demande 189) : règle le volume général, la balance, le son coupé, le volume de chaque source, l'égaliseur (préamplification, dix bandes, préréglages) et les sons du système sans ouvrir de fenêtre, puis affiche l'état ; <code>SOUND /?</code> donne l'aide. Voir <a href="#commande-sound--régler-le-son-et-légaliseur-soundpas">Commande SOUND</a>.</td></tr>
	<tr><td><b>SQLCMD</b></td><td>SQLCMD : clone de SQL Server en ligne de commande (copie de SQLCMD.PAS de DEV-COOLS) qui lit et écrit directement les fichiers .MDF ; programme séparé, lancé par SQL Developer pour les bases .MDF.</td></tr>
	<tr><td><b>ST</b></td><td>Zero Scream Tracker (nouveau) : lecteur et éditeur de modules de musique .STM et .MOD en mode texte, à la façon de Scream Tracker 2.2 (plein écran ou fenêtre OS/2, son par MDM.DLL) : <code>ST [fichier]</code>, <code>ST /PLAY fichier</code>, <code>ST /WAV fichier sortie.WAV</code>, <code>ST /TEST</code> ; voir <a href="Programmes-Multimédia#zero-scream-tracker-stpas">Zero Scream Tracker</a>.</td></tr>
	<tr><td><b>SUBST</b></td><td>Cette commande permet d'associer une lettre d'unité à un répertoire : <code>SUBST X: C:\CHEMIN</code>, <code>SUBST X: /D</code> pour l'enlever, <code>SUBST</code> seul pour la liste (même table du noyau que JOIN), d'après SUBST.PAS de MSDOS-0.</td></tr>
	<tr><td><b>SVN</b></td><td>Client Subversion (nouveau) : clone de la commande <code>svn</code> de Subversion 1.14 (checkout, update, commit, status, diff, log, blame, merge, propriétés...) en svn:// et http:// ; messages en français ; voir <a href="#commande-svn--client-subversion-svnpas">Commande SVN</a>.</td></tr>
	<tr><td><b>SYS</b></td><td>Transférer les fichiers système sur un disque ou une image de disque, et en vérifier l'état.</td></tr>
	<tr><td><b>TC</b></td><td>Zero Turbo C++ (nouveau, demande 228) : environnement de développement intégré C/C++ en mode texte dans l'esprit de l'EDI de Turbo C++ 3.0, qui compile avec <code>CPPC --turbocpp</code> pour les cibles DOS, Windows et OS/2 (pseudo-registres et assembleur en ligne pour DOS) : <code>TC [fichier...|projet.PRJ] [/TEST] [/?]</code> (plein écran ou fenêtre OS/2 ; <code>TC /?</code> et <code>HELP TC</code> : aide en texte ; exemples dans <code>C:\TCPP</code>) ; voir <a href="Programmes-Developer-Kit#zero-turbo-c-tcpas">Zero Turbo C++</a>. <b>Nouveau (demande 229)</b> : cible DLL Windows (NOM.DLL), exemples MADLL.CPP et UTILDLL.CPP.</td></tr>
	<tr><td><b>TD</b></td><td>Zero Turbo Debugger : débogueur en mode texte des programmes 32 bits d'OS2-Zero, dans l'esprit de Turbo Debugger (fenêtre CPU, Module, Espions, points d'arrêt, pas à pas, Ctrl+Break) : <code>TD [options] [programme [arguments]]</code>, <code>TD /TEST</code> (plein écran ou fenêtre OS/2) ; voir <a href="Programmes-Developer-Kit#zero-turbo-debugger-tdpas">Zero Turbo Debugger</a>.</td></tr>
	<tr><td><b>TM</b></td><td>Zero TeleMate (nouveau, demande 214) : communication par modem et par Telnet en mode texte, dans l'esprit de TeleMate 4.21 (répertoire de numérotation, terminal ANSI, VT102, VT52, AVATAR, ZMODEM, YMODEM, XMODEM, Kermit, scripts .SCR) ; plein écran ou fenêtre OS/2 : <code>TM [/T] [/O] [/N] [/D] [/F] [/=NOM] [/COMn] [/LOG] [/ASCII128] [/E] [script]</code>, <code>TM /?</code>, <code>TM /TEST</code> ; COM2 par défaut (COM1 est la console du noyau). La fenêtre de commandes (Alt+R) exécute DIR et les commandes de CMD.EXE pendant un transfert. Voir <a href="Programmes-Outils-réseau#outils-réseau--zero-telemate-tmpas-nouveau">Zero TeleMate</a>.</td></tr>
	<tr><td><b>TPC</b></td><td>Alias prédéfini de CMD.EXE (demande 387) : <code>TPC fichier.PAS</code> exécute <code>OS2PC -tp7 -CD fichier.PAS</code>, comme le compilateur Turbo Pascal 7 en ligne de commande (programme MS-DOS) ; <code>TPC /?</code> ou <code>HELP TPC</code> : aide courte. Voir <a href="#nouveau-demande-387--alias-tpc">alias TPC</a>.</td></tr>
	<tr><td><b>TREE</b></td><td>Cette commande permet d'afficher un arbre de répertoire.</td></tr>
	<tr><td><b>TSC</b></td><td>Compilateur TypeScript « Zero TypeScript » (commande TSC, dossier Developer Kit), écrit en un seul fichier Pascal (TSC.PAS, compilé par OS2PC) et compatible avec la commande <code>tsc</code> 5.9 : <code>tsc programme.ts</code>, <code>--target ES2020</code>, <code>--outDir dist</code>, <code>--noEmit</code>, <code>--noCheck</code>, <code>--watch</code>, <code>--init</code>, <code>--declaration</code>, <code>--sourceMap</code>, <code>--version</code>, <code>-p</code>, <code>tsconfig.json</code> ; messages <code>fichier.ts(ligne,col): error TS2322: ...</code>, codes de sortie 0, 1 et 2. Il produit le JavaScript et, avec <code>--platform os2|win|dos</code> (ou <code>/T:OS2</code>, <code>/T:WIN</code>, <code>/T:DOS</code>), un exécutable natif LX, PE ou MZ ; exemples dans <code>C:\TS</code>. Voir <a href="Programmes-Developer-Kit#tsc-compilateur-typescript-tscpas">TSC</a>. <b>Nouveau (demande 359)</b> : <code>TSC /BENCH[:dossier]</code>, banc d'essai (temps et empreintes des fichiers produits pour les exemples de <code>C:\TS</code> : JavaScript, <code>.d.ts</code>, cartes, messages, exécutables LX, PE et MZ ; console et COM1) ; TSC est compilé avec les registres d'OS2PC : banc 16,2 → 9,3 s dans QEMU, fichiers produits identiques octet pour octet.</td></tr>
	<tr><td><b>TURBO</b></td><td>Zero Turbo Pascal : environnement de développement intégré en mode texte, dans l'esprit de l'EDI de Turbo Pascal 7, qui compile avec OS2PC : <code>TURBO [fichier...] [/TEST] [/?]</code> (<code>TURBO /?</code> : aide en texte, nouveau, demande 211) (plein écran ou fenêtre OS/2) ; voir <a href="Programmes-Developer-Kit#zero-turbo-pascal-turbo">Zero Turbo Pascal</a>.</td></tr>
	<tr><td><b>UNDELETE</b></td><td>Cette commande permet de récupérer les fichiers effacés gardés dans le répertoire de DELDIR (<code>SET DELDIR=C:\DELETE,512;</code>) : <code>UNDELETE [[unité:]chemin]nomfich [/L] [/S] [/A] [/F]</code> (/L liste, /S sous-répertoires, /A sans question, /F efface définitivement).</td></tr>
	<tr><td><b>UNDISKPC</b></td><td>Cette commande (portée du dépôt corail) extrait tous les fichiers et les répertoires d'une image de disquette ou de disque FAT12/FAT16 : <code>UNDISKPC image.img [destination] [/V]</code> (/V affiche chaque fichier).</td></tr>
	<tr><td><b>UNPACK</b></td><td>Cette commande permet d'extraire les fichiers d'une archive PAK d'OS2-Zero (comme UNIPASCL.PAK) : <code>UNPACK [unité:[chemin]]nomfich [unité:[chemin]] [/V] [/F] [/N:nomfich]</code> ou <code>UNPACK nomfich /SHOW</code> pour lister le contenu. Nouveau : lit aussi les archives compressées de <code>MKPAK /Z</code> (CARTOGRA.PAK).</td></tr>
	<tr><td><b>UNZIP</b></td><td>Cette commande (portée du dépôt corail) liste, teste et extrait les archives ZIP : <code>UNZIP [-l|-v|-t] [-d rép] [-o|-n] [-j] [-x motif] [-P mot] archive.ZIP</code> (<code>UNZIP -?</code> : toutes les options) ; méthodes store, shrink, reduce, implode, deflate, Deflate64, DCL Implode, BZIP2, LZMA, IBM TERSE et Zstandard, chiffrement ZipCrypto.</td></tr>
	<tr><td><b>UPTIME</b></td><td>Cette commande (demande 388) affiche le temps écoulé depuis le dernier démarrage du système, comme <code>uptime</code> d'Unix : <code>UPTIME [-p|--pretty] [-s|--since] [-h|--help] [-V|--version]</code> (aussi <code>/?</code>). Voir <a href="#commande-uptime--temps-écoulé-depuis-le-démarrage-demande-388">Commande UPTIME</a>.</td></tr>
	<tr><td><b>VMDISK</b></td><td>Cette commande permet de copier une disquette dans un fichier image brut : <code>VMDISK A: C:\VMB\DOS.IMG</code> ou <code>VMDISK A: C: \VMB DOS.IMG</code> (360 Ko à 2,88 Mo, format reconnu tout seul).</td></tr>
	<tr><td><b>WC</b></td><td>Cette commande (portée du dépôt corail) compte les lignes, les mots et les octets de fichiers, comme <code>wc</code> d'Unix : <code>WC [-l] [-w] [-c] [-m] [-L] [fichiers...]</code> (jokers, total pour plusieurs fichiers, entrée standard sans fichier).</td></tr>
	<tr><td><b>WGET</b></td><td>Télécharger une page ou un fichier par HTTP ou HTTPS (TCPIP32.DLL, TLS32.DLL).</td></tr>
	<tr><td><b>XCOPY</b></td><td>Cette commande permet d'effectuer la copie étendue avec sous-répertoire de fichier(s) vers un nouvel emplacement.</td></tr>
	<tr><td><b>XDFCOPY</b></td><td>Cette commande permet de copier une disquette par un fichier image : <code>XDFCOPY A: fichier</code> (disquette vers image), <code>XDFCOPY fichier A:</code> (image vers disquette, vérifiée piste par piste) ou <code>XDFCOPY A: fichier A:</code> (les deux : copie de disquette par une image). Les disquettes XDF de 1,86 Mo d'IBM ne sont pas lisibles (secteurs de 512 octets seulement).</td></tr>
	<tr><td><b>ZPSHELL</b></td><td>Zero PowerSheller : interpréteur de commandes à objets (langage et applets de PowerShell) : tubes d'objets, 136 applets, Invoke-WebRequest et Invoke-RestMethod, aide en français. Objets « Zero PowerSheller plein écran » et « Zero PowerSheller en fenêtre » du dossier Système OS2-Zero. Voir <a href="Programmes-Système#zero-powersheller-zpshellpas">Zero PowerSheller</a>.</td></tr>
</table>

<b>Corrigé (XCOPY, demande 275).</b> XCOPY affichait « Erreur de copie du fichier. » à la fin même quand tous les fichiers étaient copiés : la fonction qui parcourt les fichiers ne rendait jamais « réussi » (son résultat restait indéfini). Elle rend maintenant « réussi » sauf si une copie échoue, et les autres fichiers sont quand même copiés. La création et l'écriture de chaque fichier de destination sont vérifiées (« Impossible de créer le fichier ... », « Erreur d'écriture dans ... »). XCOPY affiche à la fin le nombre de fichiers copiés (« 12 fichier(s) copié(s) ») et rend le code de sortie 1 en cas d'erreur, utile avec <code>&amp;&amp;</code>, <code>||</code> et <code>%ERRORLEVEL%</code>. Essayé dans QEMU : <code>xcopy c:\ruby\*.rb c:\xt</code> copie les 12 exemples sans message d'erreur (code 0) ; une destination impossible (<code>z:\nulle\part</code>) affiche l'erreur et rend le code 1.

**Sur cette page :**

- [Commande CHKDSK : vérification et correction des disques (CHKDSK.PAS)](#commande-chkdsk--vérification-et-correction-des-disques-chkdskpas)
- [Commande FORMAT : disques durs, clés USB et disque virtuel (FORMAT.PAS)](#commande-format--disques-durs-clés-usb-et-disque-virtuel-formatpas)
- [Commande FDISK : partitions des disques durs (FDISK.PAS)](#commande-fdisk--partitions-des-disques-durs-fdiskpas)
- [Commandes d'OS/2 : APPEND, CACHE, CALL, CODEPAGE, DETACH, DPATH, DUMPPROCESS, ENDLOCAL, EXIT_VDM, EXTPROC](#commandes-dos2--append-cache-call-codepage-detach-dpath-dumpprocess-endlocal-exit_vdm-extproc)
- [Commandes BACKUP, RESTORE et CREATEDD](#commandes-backup-restore-et-createdd)
- [Commandes FOR, GOTO, IF, LIBPATH, LOADHIGH, KEYS, LABEL, JOIN, FSACCESS et KEYB](#commandes-for-goto-if-libpath-loadhigh-keys-label-join-fsaccess-et-keyb)
- [Commandes MAKEINI, MAXWAIT, MEM, MEMMAN, MODE, PATCH, PICVIEW et PMREXX](#commandes-makeini-maxwait-mem-memman-mode-patch-picview-et-pmrexx)
- [Commandes PROMPT, QBASIC, SETVER, SHARE, SUBST, THREADS, TIMESLICE, TRACE, TRACEBUF, TRACEFMT, TRAPDUMP, UNDELETE, UNPACK, VIEW, VMDISK et XDFCOPY](#commandes-prompt-qbasic-setver-share-subst-threads-timeslice-trace-tracebuf-tracefmt-trapdump-undelete-unpack-view-vmdisk-et-xdfcopy)
- [Commandes du dépôt corail : ARJ, LHICE, UNZIP, DISKPC, UNDISKPC et WC](#commandes-du-dépôt-corail--arj-lhice-unzip-diskpc-undiskpc-et-wc)
- [Commande ACALC : calculatrice arithmétique (demande 365)](#commande-acalc--calculatrice-arithmétique-demande-365)
- [Commande ARC : archives .ARC de SEA (demande 377)](#commande-arc--archives-arc-de-sea-demande-377)
- [Commande UPTIME : temps écoulé depuis le démarrage (demande 388)](#commande-uptime--temps-écoulé-depuis-le-démarrage-demande-388)
- [Commande RAR : clone de RAR 6.02 pour les archives RAR 5.0 (RAR.PAS, nouveau, demande 389)](#commande-rar--clone-de-rar-602-pour-les-archives-rar-50-rarpas-nouveau-demande-389)
- [Tubes de CMD.EXE (A | B | C)](#tubes-de-cmdexe-a--b--c)
- [Redirection d'entrée de CMD.EXE (&lt; fichier)](#redirection-dentrée-de-cmdexe--fichier)
- [Bash (BASH.PAS)](#bash-bashpas)
- [Commande GIT : Zero Git (GIT.PAS)](#commande-git--zero-git-gitpas)
  - [Nouveau (demande 274) : option --stderr-to-stdout](#nouveau-demande-274--option---stderr-to-stdout)
  - [Corrigé (demande 375) : github.com sans mandataire et accents en page 850](#corrigé-demande-375--githubcom-sans-mandataire-et-accents-en-page-850)
- [Commande LAZYGIT : Zero Lazygit (LAZYGIT.PAS)](#commande-lazygit--zero-lazygit-lazygitpas)
- [Commande SVN : client Subversion (SVN.PAS)](#commande-svn--client-subversion-svnpas)
- [Commande CVS : Zero CVS (CVS.PAS, nouveau, demande 301)](#commande-cvs--zero-cvs-cvspas-nouveau-demande-301)
- [Commande HG : Zero Hg, clone de Mercurial (HG.PAS, nouveau, demande 301)](#commande-hg--zero-hg-clone-de-mercurial-hgpas-nouveau-demande-301)
- [Commande GREP (GREP.PAS)](#commande-grep-greppas)
- [Corrections : fenêtres OS/2, clavier, SORT, FIND et OS2PC](#corrections--fenêtres-os2-clavier-sort-find-et-os2pc)
- [Commande HELP de CMD.EXE : toutes les commandes](#commande-help-de-cmdexe--toutes-les-commandes)
- [%VARIABLE% à l'invite de CMD.EXE et avec CMD /C (nouveau)](#variable-à-linvite-de-cmdexe-et-avec-cmd-c-nouveau)
- [CMD.EXE en plein écran : défilement, scintillement et Ctrl+C (corrigé)](#cmdexe-en-plein-écran--défilement-scintillement-et-ctrlc-corrigé)
- [CMD /K : la commande, puis l'invite (nouveau)](#cmd-k--la-commande-puis-linvite-nouveau)
- [Commandes enchaînées de CMD.EXE : &, && et || (nouveau)](#commandes-enchaînées-de-cmdexe----et--nouveau)
- [Masques sans extension : DIR A*. et DIR *. (corrigé)](#masques-sans-extension--dir-a-et-dir--corrigé)
- [Complétion des noms par Tab dans CMD.EXE (nouveau)](#complétion-des-noms-par-tab-dans-cmdexe-nouveau)
- [Commandes ALIAS, UNALIAS et HISTORY de CMD.EXE (nouveau, demandes 233 et 234)](#commandes-alias-unalias-et-history-de-cmdexe-nouveau-demandes-233-et-234)
  - [Nouveau (demande 387) : alias TPC](#nouveau-demande-387--alias-tpc)
- [DIR /W, /B, /S, /L, alias de touches et vitesse de CMD.EXE (demande 236)](#dir-w-b-s-l-alias-de-touches-et-vitesse-de-cmdexe-demande-236)
- [Commande EDIT : éditeur de texte plein écran (EDIT.PAS)](#commande-edit--éditeur-de-texte-plein-écran-editpas)
  - [Nouveau (demande 280) : sélection en bloc (Alt+Maj+flèches)](#nouveau-demande-280--sélection-en-bloc-altmajflèches)
  - [Nouveau (demande 290) : menus à la souris, sous-menus en cascade](#nouveau-demande-290--menus-à-la-souris-sous-menus-en-cascade)
  - [Nouveau (demande 291) : le menu Edition du Bloc-notes](#nouveau-demande-291--le-menu-edition-du-bloc-notes)
  - [Nouveau (demande 292) : optimisations d'OS2PC et mode /BENCH](#nouveau-demande-292--optimisations-dos2pc-et-mode-bench)
  - [Nouveau (demande 293) : HISTORY | EDIT, l'entrée standard dans l'éditeur](#nouveau-demande-293--history--edit-lentrée-standard-dans-léditeur)
  - [Corrigé (demande 305) : plantage SYS3175 avec LnNew/LnDispose (défaut d'OS2PC)](#corrigé-demande-305--plantage-sys3175-avec-lnnewlndispose-défaut-dos2pc)
- [Commande SQLCMD : clone de SQL Server pour les fichiers .MDF (SQLCMD.PAS)](#commande-sqlcmd--clone-de-sql-server-pour-les-fichiers-mdf-sqlcmdpas)
- [Commande SOUND : régler le son et l'égaliseur (SOUND.PAS)](#commande-sound--régler-le-son-et-légaliseur-soundpas)
- [Programmes Linux (ELF) dans CMD.EXE et Bash (nouveau, demande 230)](#programmes-linux-elf-dans-cmdexe-et-bash-nouveau-demande-230)
- [Programmes macOS (Mach-O) dans CMD.EXE et Bash (nouveau, demande 240)](#programmes-macos-mach-o-dans-cmdexe-et-bash-nouveau-demande-240)
- [Commandes HC et RC : aide WinHelp et ressources d'OS/2 et de Windows (HC.PAS et RC.PAS)](#commandes-hc-et-rc--aide-winhelp-et-ressources-dos2-et-de-windows-hcpas-et-rcpas)
  - [RC : ASSOCTABLE, macros, BITMAP et FONT de Windows, liaison LX (nouveau, demande 276)](#rc--assoctable-macros-bitmap-et-font-de-windows-liaison-lx-nouveau-demande-276)
- [Commande SASS : compilateur SCSS vers CSS (SASS.PAS)](#commande-sass--compilateur-scss-vers-css-sasspas)
- [Commande HTOP : processus en direct, façon htop (HTOP.PAS, nouveau, demande 273)](#commande-htop--processus-en-direct-façon-htop-htoppas-nouveau-demande-273)
- [Commandes de 4DOS : DESCRIBE, COLOR, BEEP, CTTY (nouveau, demandes 294 à 297)](#commandes-de-4dos--describe-color-beep-ctty-nouveau-demandes-294-à-297)
- [Sortie d'erreur de CMD.EXE : 2>, 2>> et 2>&1 (nouveau, demande 302)](#sortie-derreur-de-cmdexe--2-2-et-21-nouveau-demande-302)
  - [DESCRIBE : description des fichiers (demande 294)](#describe--description-des-fichiers-demande-294)
  - [COLOR : couleurs du texte et du fond (demande 295)](#color--couleurs-du-texte-et-du-fond-demande-295)
  - [BEEP : son du haut-parleur (demande 296)](#beep--son-du-haut-parleur-demande-296)
  - [CTTY : console de l'interpréteur sur COM1 (demande 297)](#ctty--console-de-linterpréteur-sur-com1-demande-297)
- [Commandes de 4DOS : HISTORY EDIT, REBOOT, PUSHD, POPD, FREE (nouveau, demandes 307 à 311)](#commandes-de-4dos--history-edit-reboot-pushd-popd-free-nouveau-demandes-307-à-311)
  - [HISTORY EDIT : l'historique dans l'éditeur (demande 307)](#history-edit--lhistorique-dans-léditeur-demande-307)
  - [REBOOT : redémarrer l'ordinateur (demande 308)](#reboot--redémarrer-lordinateur-demande-308)
  - [PUSHD, POPD et DIRS : pile des répertoires (demandes 309 et 310)](#pushd-popd-et-dirs--pile-des-répertoires-demandes-309-et-310)
  - [FREE : espace des disques (demande 311)](#free--espace-des-disques-demande-311)

## Commande CHKDSK : vérification et correction des disques (CHKDSK.PAS)


<b>CHKDSK</b> vérifie vraiment le système de fichiers d'une unité et, avec <b>/F</b>, corrige les erreurs. Syntaxe : <code>CHKDSK [unité:] [/F] [/V] [/?]</code> (<b>/V</b> : détail de la vérification, répertoires parcourus et remarques). Le moteur de vérification est celui de <b>ScanDisk</b> de <a href="https://github.com/gladir/pasdows95">Pasdows 95</a> (<code>DOS/SCANDISK.PAS</code>, vérification 32 bits de FAT12, FAT16, FAT32, HPFS et NTFS) et la présentation du rapport reprend celle de <code>DOS/CHKDSK.PAS</code> du même projet ; les deux sont réunis dans le seul fichier CHKDSK.PAS.
<ul>
	<li><b>Lecture</b> : l'unité doit être montée par un pilote de systèmes de fichiers (HPFS.IFS, NTFS.IFS, FAT32.IFS ; le disque virtuel compris). Les tampons des pilotes sont d'abord écrits, puis CHKDSK lit les secteurs du volume tels quels, sans rien écrire, par trois nouvelles opérations du noyau : <code>KrnDiskCtl</code> <b>17</b> (description de l'unité : périphérique, premier secteur, taille, nom du pilote), <b>18</b> (lecture de secteurs relatifs au volume) et <b>19</b> (appel du <code>FS_FSCTL</code> du pilote).</li>
	<li><b>Cinq phases</b> selon le système de fichiers : FAT (secteur d'amorce, copies de la FAT, arborescence et chaînes de clusters, clusters croisés, chaînes perdues), HPFS (superbloc et bloc de réserve, bitmaps, arbre des dnodes et fnodes, bande des répertoires, espace libre), NTFS (secteur d'amorce, MFT et ses correctifs, index des répertoires, bitmap de la MFT, <code>$Bitmap</code>). La progression s'affiche sur une ligne par phase.</li>
	<li><b>Rapport</b> à la façon de CHKDSK : type du système de fichiers, nom et numéro de série du volume, liste des erreurs, Ko d'espace total, dans les répertoires, dans les fichiers, réservés au système, dans des secteurs défectueux et disponibles, taille et nombre des unités d'allocation. Un volume qui n'a pas été fermé proprement est signalé (<code>DosFSCtl</code> 8002h).</li>
	<li><b>Sans /F</b>, rien n'est écrit : « Des erreurs ont été trouvées ; le paramètre F n'est pas spécifié. Les corrections ne seront pas écrites sur le disque. » <b>Avec /F</b>, la correction est faite par le pilote du volume lui-même, le seul qui puisse écrire un volume en service sans contredire ses tampons : <code>DosFSCtl</code> 8001h avec l'option « corriger » (DOSCALLS la transmet maintenant au pilote de l'unité) ; HPFS.IFS remet les bitmaps d'accord avec l'arborescence, FAT32.IFS libère les chaînes perdues et coupe les chaînes invalides, NTFS.IFS corrige les bitmaps. CHKDSK affiche le nombre d'erreurs corrigées et d'unités libérées, puis refait toute la vérification.</li>
	<li>Pour une unité qu'aucun pilote local ne porte (CD-ROM, disquette A:, dossier partagé), CHKDSK dit qu'il ne peut pas en lire les secteurs et donne l'espace total et libre ; une unité réseau est refusée. Codes de sortie : 0 aucune erreur, 1 erreurs (sans /F), 2 erreurs restantes après /F, 3 vérification impossible. Messages en français, ou en anglais avec <code>SET LANGUAGE=EN</code>.</li>
	<li><b>Essais</b> (QEMU, disque HPFS de 64 Mo construit par MIGTOOLS, disques FAT32 et NTFS formatés sous Linux) : volumes sains sans fausse erreur (HPFS, FAT32, NTFS écrit par NTFS.IFS, disque virtuel) ; HPFS abîmé à la main (fnode de la racine marqué libre, quatre secteurs libres marqués occupés) : deux erreurs trouvées, corrigées par <code>CHKDSK D: /F</code>, bitmaps vérifiés ensuite depuis Linux ; FAT32 avec une chaîne perdue de trois clusters : trouvée, libérée par /F, puis <code>fsck.fat</code> de Linux ne trouve plus rien.</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : CHKDSK D: trouve deux erreurs dans les bitmaps d'un volume HPFS, dans une fenêtre OS/2" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CHKDSK.png" />
<img width="640" height="480" alt="OS2-Zero : CHKDSK D: /F fait corriger les erreurs par HPFS.IFS puis vérifie de nouveau le disque" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CHKDSK_F.png" />

## Commande FORMAT : disques durs, clés USB et disque virtuel (FORMAT.PAS)


La commande <b>FORMAT</b> ne savait formater qu'une disquette, par l'INT 13h du BIOS (version Turbo Pascal de 2022, qui ne fonctionnait plus sous OS2-Zero). Elle passe maintenant par le noyau et formate aussi les partitions des disques durs (IDE, SATA) et des clés USB vues par le BIOS, le disque virtuel et les fichiers images de disquette. Syntaxe :

<pre>
FORMAT unité: [/FS:système] [/V:nom] [/Q] [/F:taille] [/Y]
FORMAT fichier [/F:taille] [/V:nom]
FORMAT A: [360|720|1200|1440|2880] [NV]      (ancienne syntaxe)
</pre>

<ul>
	<li><b>/FS:</b> HPFS, NTFS, FAT32, FAT16, FAT12 ou FAT (FAT12, FAT16 ou FAT32 selon la taille, comme FAT32.IFS) ; par défaut, celui de l'unité (toujours FAT12 sur une disquette). <b>/V:</b> nom de volume, <b>/Q</b> formatage rapide (seules les structures du système de fichiers sont écrites), <b>/F:</b> format de la disquette en Ko, <b>/Y</b> sans confirmation, <b>NV</b> sans lecture de contrôle des pistes.</li>
	<li><b>Disquette</b> : accès direct au contrôleur 765 par la nouvelle opération <code>KrnDiskCtl</code> <b>20</b> du noyau (type du lecteur d'après le CMOS, formatage de chaque piste par la commande 4Dh, lecture de contrôle, écriture et lecture d'une piste au plus par appel), puis secteur d'amorce, deux FAT et répertoire racine.</li>
	<li><b>Partition</b> : les tampons des pilotes sont écrits et l'unité est démontée (<code>KrnDiskCtl</code> 8 et 6) ; sans /Q, tout le volume est mis à zéro puis relu (secteurs illisibles comptés) ; les structures sont écrites par le code de formatage des pilotes d'OS2-Zero (<code>FormatVol</code> de DLL/FAT32.PAS, DLL/HPFS.PAS et DLL/NTFS.PAS, repris dans le programme) ; le type de la partition est mis à jour dans le MBR (07h HPFS et NTFS, 0Ch FAT32, 06h/04h FAT16, 01h FAT12) ; l'unité est remontée sur la même lettre (nouvelle opération <code>KrnDiskCtl</code> <b>21</b>). L'unité du système (C: après un démarrage du disque dur) et le CD-ROM sont refusés.</li>
	<li><b>Disque virtuel</b> : formaté en mémoire par son pilote (nouvelle opération <code>KrnDiskCtl</code> <b>22</b>, formatage d'une unité montée).</li>
	<li>Les écritures se font par blocs de 64 secteurs au plus et le programme cède le processeur toutes les 20 ms environ : le formatage d'un pilote fait d'un seul appel au noyau figeait la souris et le bureau jusqu'à la fin ; ici, le bureau reste utilisable. Progression en pour cent ; codes de sortie 0 (terminé), 1 (erreur), 2 (format refusé), 3 (unité introuvable ou interdite), 4 (abandon).</li>
</ul>

## Commande FDISK : partitions des disques durs (FDISK.PAS)


La commande <b>FDISK</b> est importée du dépôt <b>MSDOS-0</b> (FDISK.PAS, Turbo Pascal et Free Pascal) : même menu en mode texte (« Options de FDISK » : création, activation, suppression, affichage des partitions, choix du disque, création d'un fichier image) et mêmes commandes non interactives. Syntaxe :

<pre>
FDISK [/DISK:n] [fichier] [list | create [taille] [type] | delete n | activate n | init]
FDISK image fichier Mo
</pre>

<ul>
	<li><b>Accès au disque</b> : sous MS-DOS, FDISK lisait et écrivait le disque par l'INT 13h du BIOS (fonctions 02h, 03h et 08h, adressage CHS limité à 1024 cylindres). Sous OS2-Zero, il passe par <code>KrnDiskCtl</code> du noyau : 0 (nombre de disques : IDE, SATA/AHCI, disques du BIOS), 1 (taille et modèle), 2 et 3 (lecture et écriture en LBA, sans limite de cylindres), 4 (lettre d'une partition), 6, 7 et 8 (démonter, monter, vider les tampons). La taille du disque est celle lue par le noyau (IDENTIFY) et non plus une estimation sur 1024 cylindres ; les champs CHS de la table sont calculés avec 255 têtes et 63 secteurs par piste.</li>
	<li><b>Sécurité</b> : avant d'écrire la table, une partition montée dont l'entrée change (début, taille ou type) est vidée puis démontée ; la partition du système (unité C:) ne peut ni être supprimée ni changer. Après l'écriture, une partition reconnue par un pilote IFS (HPFS, FAT32, NTFS) reçoit une lettre ; une partition nouvelle se prépare avec FORMAT ou l'application Formatage. La liste des partitions montre la lettre que le noyau a donnée à chaque partition.</li>
	<li><b>/DISK:n</b> (nouveau) choisit le disque dur (1 = premier disque) ; les fichiers images RAW, VHD (fixe ou dynamique) et VMDK de MSDOS-0 sont toujours acceptés.</li>
	<li><b>Essais</b> (QEMU, disque vierge de 120 Mo en second disque) : création d'une partition HPFS de 50 Mo et d'une FAT32 avec le reste, activation, affichage, suppression ; refus de supprimer la partition du système ; image de 20 Mo créée sur C:, partitionnée et activée. Le MBR écrit a été relu sous Linux (type 07h actif, LBA 63, 102 400 secteurs, signature 55AAh).</li>
</ul>

<img width="720" height="400" alt="OS2-Zero : menu Options de FDISK sur le disque dur 2" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/FDISK.png" />
<img width="720" height="400" alt="OS2-Zero : FDISK affiche la partition HPFS active du disque 2" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/FDISK_LISTE.png" />

## Commandes d'OS/2 : APPEND, CACHE, CALL, CODEPAGE, DETACH, DPATH, DUMPPROCESS, ENDLOCAL, EXIT_VDM, EXTPROC


Ces commandes d'OS/2 Warp sont maintenant dans OS2-Zero, inspirées de MSDOS-0 et adaptées au noyau d'OS2-Zero. Les commandes internes sont dans CMD.EXE (et, pour EXIT_VDM, dans l'interpréteur des sessions DOS du noyau) ; APPEND et CACHE sont des programmes.

<table>
	<tr><th>Commande</th><th>Type</th><th>Ce qu'elle fait dans OS2-Zero</th></tr>
	<tr><td><b>APPEND</b></td><td>externe</td><td><code>APPEND [[lecteur:]chemin[;...]] [/X[:ON|:OFF]] [/PATH:ON|/PATH:OFF] [/E]</code> ; <code>APPEND ;</code> vide la liste. La liste est gardée par le noyau pour toutes les sessions DOS (<code>KrnTaskCtl</code> 90 et 91) ; l'INT 21h des sessions DOS l'utilise pour ouvrir un fichier (3Dh) et, avec /X, pour exécuter (4Bh) et chercher (4Eh). /E garde aussi la liste dans la variable APPEND. La commande existe aussi dans l'interpréteur des sessions DOS.</td></tr>
	<tr><td><b>CACHE</b></td><td>externe</td><td><code>CACHE [/LAZY:ON|OFF] [/MAXAGE:ms] [/DISKIDLE:ms] [/BUFFERIDLE:ms]</code> : règle l'antémémoire de HPFS.IFS par <code>DosFSCtl</code>. Avec l'écriture différée, les secteurs écrits restent dans l'antémémoire ; un démon (CACHE lancé en processus détaché) les écrit quand ils atteignent MAXAGE, quand le disque est inactif depuis DISKIDLE ou quand le tampon est inactif depuis BUFFERIDLE (500 ms par défaut). <code>CACHE /LAZY:OFF</code> écrit tout de suite les tampons en attente.</td></tr>
	<tr><td><b>CALL</b></td><td>interne</td><td>Appelle un fichier de commandes (.CMD ou .BAT) depuis un autre et revient au suivant ; %0 à %9, %* (tous les paramètres), SHIFT et les variables %NOM% sont remplacés. Sans CALL, le second fichier remplace le premier, comme sous OS/2.</td></tr>
	<tr><td><b>CODEPAGE</b></td><td>interne</td><td><code>CODEPAGE [=] xxx[,yyy]</code> fixe ou affiche les pages de codes préparées (437, 850, 852, 860, 861, 862, 863, 864, 865, 936, 942, 944, 948), comme <code>CODEPAGE=</code> de CONFIG.SYS, que le noyau lit maintenant ; <b>CHCP</b> passe de l'une à l'autre (<code>DosSetProcessCp</code>) et refuse une page non préparée (SYS1023).</td></tr>
	<tr><td><b>DETACH</b></td><td>interne</td><td>Lance un programme détaché (<code>DosExecPgm</code>, en arrière-plan, sans fenêtre) et affiche son identificateur de processus ; l'invite revient tout de suite.</td></tr>
	<tr><td><b>DPATH</b></td><td>interne</td><td>Fixe ou affiche le chemin de recherche des fichiers de données des programmes OS/2 (variable DPATH) ; <code>DPATH ;</code> l'efface.</td></tr>
	<tr><td><b>DUMPPROCESS</b></td><td>interne</td><td><code>DUMPPROCESS [=] unité</code> (ou <code>OFF</code>), aussi en ligne <code>DUMPPROCESS=</code> de CONFIG.SYS : un programme arrêté par une exception (SYS3175) est décrit dans <code>unité:\PDUMP.nnn</code> (registres, code, pile, modules).</td></tr>
	<tr><td><b>SETLOCAL / ENDLOCAL</b></td><td>interne</td><td>SETLOCAL garde l'environnement et le répertoire courant ; ENDLOCAL les rétablit (variables changées, variables créées retirées, répertoire). À la fin d'un fichier de commandes, les SETLOCAL encore ouverts sont fermés.</td></tr>
	<tr><td><b>EXIT_VDM</b></td><td>interne (session DOS)</td><td>Ferme toute la session DOS, même depuis un COMMAND.COM imbriqué, alors qu'EXIT ne quitte que l'interpréteur courant. L'interpréteur interne des sessions DOS accepte maintenant <code>COMMAND</code> pour ouvrir un niveau de plus.</td></tr>
	<tr><td><b>EXTPROC</b></td><td>première ligne d'un fichier de commandes</td><td><code>EXTPROC programme [paramètres]</code> : CMD.EXE passe le fichier de commandes à un autre interpréteur (le nom du fichier et ses paramètres suivent ceux d'EXTPROC).</td></tr>
</table>

Deux corrections ont accompagné ces commandes : le runtime d'OS2PC (<code>EnvStr</code>) renvoyait un pointeur dans le bloc d'environnement, et SET montait des restes de la chaîne précédente ; il copie maintenant l'entrée dans un tampon terminé par un zéro. SET n'affiche plus la première variable deux fois.

Essais dans QEMU (démarrage du disque dur, console série COM1). SETLOCAL et ENDLOCAL dans un fichier de commandes, puis APPEND avec un programme MS-DOS 16 bits (APPT.EXE, compilé par <code>OS2PC -CD</code>, ouvre le fichier nommé et en écrit le contenu dans C:\APPT.OUT) :

<pre>
[C:\]SET ZZ=bonjour
[C:\]L
dans L : ZZ=change NOUV=1
apres : ZZ=bonjour NOUV=

[C:\]APPEND C:\DATA /X:ON /E
[C:\]APPEND
APPEND=C:\DATA
  /X:ON  /PATH:ON
[C:\]APPT X.TXT
Lancement de C:\APPT.EXE (session DOS 2)
DOS : C:\APPT.EXE termine (code 0)
[C:\]TYPE C:\APPT.OUT
APPT : X.TXT -> contenu du fichier X

[C:\]APPEND ;
[C:\]APPT X.TXT
[C:\]TYPE C:\APPT.OUT
APPT : X.TXT introuvable
</pre>

CACHE avec l'écriture différée, deux écritures dans un fichier, puis l'arrêt de l'écriture différée et CHKDSK (aucune erreur) :

<pre>
[C:\]CACHE /LAZY:ON /MAXAGE:3000 /BUFFERIDLE:800
Démon d'écriture différée lancé (processus 15).
...
[C:\]ECHO ligne 1> C:\T1.TXT
[C:\]ECHO ligne 2>> C:\T1.TXT
[C:\]CACHE
Antémémoire HPFS (unité C:)
  Ecriture différée (LAZY)    : ACTIVE
  Age maximal (MAXAGE)        : 3000 ms
  Disque inactif (DISKIDLE)   : 1000 ms
  Tampon inactif (BUFFERIDLE) : 800 ms
  Taille de l'antémémoire    : 64 secteurs (32 Ko)
  Lectures trouvées          : 2506 sur 2557 (98 %)
  Secteurs à écrire          : 0
  Ecritures différées         : 10
  Démon d'écriture           : processus 15
[C:\]CACHE /LAZY:OFF
[C:\]CHKDSK C:
...
CHKDSK n'a trouvé aucune erreur sur le disque.
</pre>

Dans une session DOS, deux COMMAND imbriqués, EXIT revient au niveau 2, puis EXIT_VDM ferme toute la session (« C:\COMMAND.COM termine (code 0) », « fin de la machine virtuelle » dans le journal du noyau) :

<img width="720" height="400" alt="OS2-Zero : session DOS avec COMMAND imbriqués avant EXIT_VDM" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/EXITVDM.png" />

## Commandes BACKUP, RESTORE et CREATEDD


Les commandes <b>BACKUP</b> et <b>RESTORE</b> sauvegardent et restaurent des fichiers au format de DOS 3.3 et d'OS/2 : chaque disquette (ou le répertoire <code>\BACKUP</code> d'une unité de disque dur) reçoit <b>BACKUP.nnn</b>, le contenu des fichiers mis bout à bout, et <b>CONTROL.nnn</b>, leur description. Le format est décrit octet par octet dans l'en-tête de BACKUP.PAS : en-tête de 139 octets, bloc de 70 octets par répertoire, entrée de 34 octets par fichier.

<pre>
BACKUP [[unité:]chemin]nomfic [unitécible:] [/S] [/M] [/A] [/D:jj-mm-aa] [/T:hh:mm:ss] [/F:taille] [/L[:nomfich]]
RESTORE unitésource: [unitécible:][chemin]nomfic [/S] [/P] [/M] [/N] [/B:jj-mm-aa] [/A:jj-mm-aa] [/E:hh:mm:ss] [/L:hh:mm:ss]
CREATEDD A:
</pre>

<ul>
	<li><b>Disquettes</b> : BACKUP écrit lui-même le FAT12 de la disquette A: en secteurs bruts (<code>KrnDiskCtl</code> 20). Il formate une disquette vierge (ou toujours avec <code>/F:360|720|1200|1440|2880</code>), écrit l'étiquette « BACKUP  nnn », coupe un fichier trop gros pour la place qui reste et demande la disquette suivante. <code>/A</code> ajoute à la dernière disquette d'un jeu.</li>
	<li><b>Disque dur</b> : les fichiers vont dans <code>X:\BACKUP\</code> ; la place nécessaire est vérifiée avant d'effacer une ancienne sauvegarde (SYS0112 sinon).</li>
	<li><b>Sélection</b> : <code>/S</code> sous-répertoires, <code>/M</code> fichiers modifiés (bit archive, effacé ensuite), <code>/D:</code> et <code>/T:</code> date et heure ; <code>/L</code> tient un journal (numéro de disquette et chemin de chaque fichier). Les noms longs de HPFS, qui n'existent pas dans le format, sont signalés et ignorés.</li>
	<li><b>RESTORE</b> remet les fichiers à leur chemin d'origine sur l'unité cible, avec leur date, leur heure et leurs attributs ; il demande les disquettes dans l'ordre et refuse la mauvaise ; <code>/P</code> demande avant de remplacer un fichier en lecture seule ou plus récent, <code>/M</code> et <code>/N</code> ne remettent que les fichiers modifiés ou effacés, ou absents. L'option /F de RESTORE d'OS/2 n'est pas gérée (SYS0087).</li>
	<li><b>CREATEDD</b> prépare une disquette de vidage : étiquette « DUMP DISK 1 » et fichier <b>DUMPDATA.001</b> qui occupe tout l'espace libre en amas consécutifs, avec un en-tête signé 'OS2ZDUMP' (date, premier secteur, nombre de secteurs, géométrie, somme de contrôle). Le noyau n'écrit pas encore de vidage sur cette disquette : il lui faudrait un déclencheur (TRAP ou Ctrl+Alt+Verr Num deux fois) et un pilote de disquette sans interruptions ; c'est décrit dans l'en-tête de CREATEDD.PAS. Le vidage d'un processus arrêté par une exception se fait en attendant par DUMPPROCESS (fichier PDUMP.nnn).</li>
	<li>Le lecteur B: n'est pas géré (le noyau n'a qu'un lecteur de disquettes).</li>
</ul>

Essais dans QEMU (console COM1, disquettes changées par le moniteur) : sauvegarde de six fichiers (dont un de 2,8 Mo et un de 300 Ko) sur trois disquettes de 1,44 Mo, relues sous Linux (<code>fsck.fat</code> sans erreur ; les fichiers recollés depuis CONTROL et BACKUP sont identiques aux originaux), puis restauration sur une autre unité, comparée par COMP. Sauvegarde sur le disque virtuel E:, RESTORE /N, /P et /M, /A sur disquette, /F:720, disquette protégée en écriture (SYS0019), CREATEDD sur disquette vierge et formatée.

<pre>
[C:\]BACKUP C:\BKT\*.* A: /S /L
...
*** Sauvegarde sur la disquette n° 3 ***
\BKT\SUB\MID.DAT
\BKT\SUB\DEEP\DEEP.TXT
6 fichier(s) sauvegardé(s) sur 3 disquette(s).
Journal : C:\BACKUP.LOG
[C:\]DIR A:
BACKUP.003            261302 2026-12-07 20:34
CONTROL.003              347 2026-12-07 20:34
[C:\]TYPE C:\BACKUP.LOG
07-12-2026  20:34:24
001  \BKT\LETTRE.TXT
001  \BKT\RO.TXT
001  \BKT\VIDE.TXT
001  \BKT\SUB\BIG.BIN
002  \BKT\SUB\MID.DAT
003  \BKT\SUB\DEEP\DEEP.TXT

[C:\]RESTORE A: E:\BKT\*.* /S
...
*** Disquette n° 3 ***
\BKT\SUB\DEEP\DEEP.TXT
6 fichier(s) restauré(s).
[C:\]DIR E:\BKT\SUB
BIG.BIN              2864640 2026-12-07 20:22
DEEP         &lt;DIR&gt;           2026-12-07 20:35
MID.DAT               300001 2026-12-07 20:22
</pre>

## Commandes FOR, GOTO, IF, LIBPATH, LOADHIGH, KEYS, LABEL, JOIN, FSACCESS et KEYB


Ce lot complète les commandes d'OS/2 (d'après MSDOS-0 pour la syntaxe et les messages) :

<pre>
FOR %%variable IN (groupe) DO commande [param]       (dans un fichier .CMD)
FOR %variable IN (groupe) DO commande [param]        (à l'invite)
GOTO étiquette
IF [NOT] ERRORLEVEL nombre commande
IF [NOT] chaîne1==chaîne2 commande
IF [NOT] EXIST fichier commande
LIBPATH = unité:chemin;...
LOADHIGH [/L:région1[,taillemin1][;région2...] [/S]] [lecteur:][chemin]fichier [paramètres]
KEYS [ON | OFF | LIST]
LABEL [lecteur:][nom]
JOIN unitéACréer: unité:\répertoire  |  JOIN unité: /D
FSACCESS [!] lettreDOS  |  FSACCESS [!] lettreDOS - lettreDOS  |  FSACCESS lettreDOS = unitéOS2[:\répertoire]
KEYB [xx[,[yyy][,[lecteur:][chemin]fichier]]] [/E] [/ID:nnn]
</pre>

<ul>
	<li><b>FOR, GOTO, IF</b> (commandes internes de CMD.EXE) : le groupe de FOR accepte les jokers (<code>*.SYS</code> donne les fichiers trouvés) ; GOTO relit le fichier de commandes depuis le début et cherche <code>:étiquette</code> (8 caractères significatifs, SYS1739 si elle manque) ; IF ERRORLEVEL compare le code de retour du dernier programme (<code>DosExitCode</code>, 1 pour une commande inconnue).</li>
	<li><b>LIBPATH</b> (interne) : sans paramètre, affiche le chemin des DLL ; <code>LIBPATH = ...</code> le change dans le noyau (KrnTaskCtl 92/93), qui s'en sert pour charger les DLL. <b>LOADHIGH</b> (ou <b>LH</b>, interne de CMD.EXE et de COMMAND.COM) lance le programme ; /L et /S sont acceptés et ignorés, il n'y a pas de mémoire supérieure à gérer.</li>
	<li><b>KEYS</b> : l'éditeur de ligne du noyau garde les 64 dernières commandes (16 avant la demande 234 ; la commande interne HISTORY les affiche, voir <a href="#commandes-alias-unalias-et-history-de-cmdexe-nouveau-demandes-233-et-234">ALIAS, UNALIAS et HISTORY</a>) (une ligne tapée deux fois de suite n'est gardée qu'une fois) ; <code>KEYS OFF</code> vide l'historique, <b>F3</b> redonne toujours la dernière ligne.</li>
	<li><b>LABEL</b> était un portage pour Windows (SetVolumeLabelA) : il est refait pour OS/2 avec DosQueryFSInfo et DosSetFSInfo (niveau 2), que DOSCALLS passe à FS_FSINFO du système de fichiers. <code>LABEL</code> seul affiche le nom et le numéro de série puis demande le nouveau nom ; Entrée sans nom propose de supprimer le nom actuel (O/N). VOL et DIR de CMD.EXE lisent maintenant le nom par DosQueryFSInfo (le nom d'un volume HPFS n'était pas trouvé).</li>
	<li><b>JOIN</b> : la lettre créée n'est pas une unité réelle ; chaque chemin complet est traduit par le noyau avant d'aller au système de fichiers (<code>X:\PACMAN</code> → <code>C:\JEUX\PACMAN</code>), mais le répertoire courant, l'invite et GetFullPathName gardent la lettre <code>X:</code>. L'unité compte dans les unités logiques et dure jusqu'au redémarrage.</li>
	<li><b>FSACCESS</b> : sous OS/2, il se tape dans une session DOS démarrée d'une image de disquette ; dans OS2-Zero, les sessions DOS sont servies par le DOS du noyau et la table vaut pour toutes. Une lettre cachée donne « Lecteur non valide » ; une lettre associée à un répertoire crée une unité virtuelle de la session (<code>FSACCESS F = C:\JEUX</code>).</li>
	<li><b>KEYB</b> : les 23 dispositions (rangée des chiffres, trois rangées de lettres, touche \ et touche 56h des claviers à 102 touches, en plans normal, Maj et Alt Gr) sont gardées en Unicode et converties dans la page de codes choisie ; les touches mortes (^ ` ~ ´ ¨ ¸ ˇ ˘ ˛ ˙ ˝ ˚) se combinent avec la lettre suivante (101 combinaisons). Le fichier KEYBOARD.SYS donné doit exister mais n'est pas lu : les tables sont dans KEYB.EXE. <code>KEYB US</code> rétablit le clavier américain du noyau, <code>KEYB</code> seul affiche la disposition, la page de codes et l'identificateur. KBDCALLS.DLL (donc Presentation Manager) prend le caractère traduit par le noyau quand une disposition est chargée.</li>
</ul>

Essais dans QEMU (console COM1 puis clavier par le moniteur) :

<pre>
[C:\]E X
Element A
Element B
CONFIG existe
RIEN absent
param X
SYS1739: Le système ne trouve pas l'étiquette indiquée - NULLE.
[C:\]FOR %F IN (C:\*.SYS) DO ECHO trouve %F
trouve C:\CONFIG.SYS
[C:\]LIBPATH = C:\;C:\OS2\DLL
[C:\]LIBPATH
LIBPATH=C:\;C:\OS2\DLL
[C:\]KEYS LIST
 12  E
 13  E X
 ...
[C:\]LABEL C: OS2ZERO
[C:\]VOL C:
Le volume de l'unite C est OS2ZERO
[C:\]JOIN X: C:\JEUX
L'unité X: est le répertoire C:\JEUX.
[C:\]X:
[X:\]DIR
...
TEST.TXT                   9 2026-12-07 21:32
[X:\]C:
[C:\]JOIN Y: C:\RIEN
SYS0003: Le répertoire C:\RIEN est introuvable.
[C:\]KEYB FR
Clavier FR, page de codes 850, identificateur 189.
[C:\]KEYB FR /ID:999
SYS1800: L'identificateur de clavier 999 n'est pas valide pour FR (189,120).
</pre>

Session DOS après <code>JOIN X: C:\JEUX</code>, <code>FSACCESS ! D</code>, <code>FSACCESS F = C:\JEUX</code> et <code>KEYB FR</code> : la ligne <code>echo</code> est tapée au clavier AZERTY (Alt Gr+à et Alt Gr+", accent circonflexe mort puis e, é, è, à) :

<img width="720" height="400" alt="OS2-Zero : session DOS avec FSACCESS, JOIN et le clavier FR" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/KEYBDOS.png" />

Le même clavier FR dans le Bloc-notes (Presentation Manager) :

<img width="640" height="480" alt="OS2-Zero : Bloc-notes avec le clavier FR (KEYB FR)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/KEYBPM.png" />

## Commandes MAKEINI, MAXWAIT, MEM, MEMMAN, MODE, PATCH, PICVIEW et PMREXX


Ce lot ajoute les commandes d'OS/2 suivantes (d'après MSDOS-0 pour MEM et MODE, d'après REXX.PAS du dépôt DEV-COOLS pour PMREXX) :

<pre>
MAKEINI fichier.INI fichier.RC  |  MAKEINI utilisateur.INI système.INI
MAXWAIT = x                                        (CONFIG.SYS, 1 à 255 secondes)
MEM [/CLASSIFY | /DEBUG | /FREE | /MODULE programme] [/PAGE]
MEMMAN = [SWAP | NOSWAP] [, MOVE | NOMOVE] [, COMMIT] [, PROTECT]   (CONFIG.SYS)
MODE [périphérique] [/STATUS]
MODE périphérique CODEPAGE PREPARE=((cp,cp) [unité:][chemin]fichier.DCP)
MODE périphérique CODEPAGE SELECT=cp  |  CODEPAGE REFRESH  |  CODEPAGE /STATUS
MODE COMm[:] b[,p[,d[,s[,r]]]]  |  MODE COMm BAUD=b PARITY=p DATA=d STOP=s RETRY=r
MODE CON RATE=r DELAY=d  |  MODE CON COLS=c LINES=n
MODE LPTn[:] c[,l[,r]]  |  MODE LPTn COLS=c LINES=l RETRY=r  |  MODE LPTn[:]=COMm[:]
MODE adaptateur[,décalage[,T]]  |  MODE [adaptateur][,n]
PATCH [unité:][chemin]nomfich.suf [/A]
PICVIEW fichier [/P] [/S]
PMREXX fichier arguments
</pre>

<ul>
	<li><b>MAXWAIT</b> (CONFIG.SYS) : une tâche prête qui n'a pas eu le processeur depuis MAXWAIT secondes (3 par défaut) passe devant les autres au tour suivant de l'ordonnanceur ; MEM affiche la valeur et le nombre de tâches relancées depuis le démarrage. Une valeur hors de 1 à 255 donne SYS1721 et garde la valeur par défaut.</li>
	<li><b>MEMMAN</b> (CONFIG.SYS) : la valeur est lue, vérifiée (SYS1721 si un mot est inconnu) et affichée par MEM, mais OS2-Zero n'a pas de fichier d'échange : toute la mémoire est physique, SWAP et MOVE ne changent pas la pagination.</li>
	<li><b>MEM</b> lit les tables du noyau (KrnTaskCtl 34, 35 et 100 à 104) : résumé de la mémoire physique, programmes avec leurs fils (<code>/C</code>), chaque bloc de la zone des processus avec son genre (programme, DosAllocMem, pile de fil, DLL, machine DOS) et son propriétaire (<code>/D</code>), zones libres (<code>/F</code>), un module (<code>/M</code>), pause à chaque écran (<code>/P</code>). Quand une session DOS est ouverte, ses blocs de mémoire (MCB) sont ajoutés. COMMAND.COM a la même commande en interne.</li>
	<li><b>MODE</b> : les ports série sont reprogrammés (diviseur, bits de données, parité, bits d'arrêt de l'UART) ; <code>RETRY</code> choisit ce que fait l'écriture quand le port est occupé (B, E, P, R, N). Une imprimante peut être redirigée vers un port série (<code>MODE LPT1=COM2</code>) : tout ce qui part vers LPT1 sort alors sur COM2 ; <code>MODE LPT1</code> annule la redirection. Les colonnes et les lignes par pouce d'une imprimante envoient les codes ESC/P correspondants. <code>MODE CON RATE= DELAY=</code> programme la cadence du clavier (commande F3h du contrôleur). Les pages de codes préparées (au plus deux, parmi 437, 850, 852, 860, 863, 865) sont celles qu'une session DOS peut choisir par INT 21h fonction 66h.</li>
	<li><b>MAKEINI</b> lit un fichier .RC (STRINGTABLE, REPLACEMODE et KEEPDATA, chaînes avec \n, \t et \xHH) et écrit un fichier INI au format binaire d'OS/2 ; un fichier existant est fusionné, un fichier endommagé est renommé en .BAK. INI.RC (valeurs du bureau) et INISYS.RC (spouleur) sont à la racine du CD. Il faut redémarrer pour que PMMERGE relise OS2.INI ou OS2SYS.INI.</li>
	<li><b>PATCH</b> : en mode interactif, il demande la position, montre les 16 octets en hexadécimal et en caractères, puis les nouvelles valeurs (<code>.</code> garde l'octet) ; rien n'est écrit avant la confirmation. Avec <code>/A</code>, toutes les vérifications <code>VER</code> d'un fichier passent avant le premier <code>CHA</code>.</li>
	<li><b>PICVIEW</b> (Visionneuse d'images, dossier Productivité) affiche les métafichiers .MET, les fichiers .PIF (convertis par PMPIC.DLL) et les travaux d'impression .SPL du spouleur, ajustés à la fenêtre ; <code>/P</code> imprime sans ouvrir de fenêtre, <code>/S</code> ne relit pas la position gardée dans OS2.INI.</li>
	<li><b>PMREXX</b> (dossier Developer Kit) exécute une procédure REXX (.CMD) dans un fil séparé : la sortie s'ajoute dans la fenêtre, les lignes demandées par PULL se tapent dans la zone Entrée, le menu Options met le programme en pause, l'arrête (SIGNAL ON HALT) ou le relance ; une commande pour CMD.EXE s'ouvre dans une fenêtre OS/2.</li>
</ul>

Essais par la console série (COM1), sur un disque dont CONFIG.SYS contient <code>MAXWAIT=2</code>, <code>MEMMAN=NOSWAP,MOVE,PROTECT</code> et une ligne fautive <code>MEMMAN=FOO</code> (refusée) :

<pre>
[C:\]MEM
Mémoire physique totale ...............    130 944 Ko
  noyau, DLL du système, VGA (0-16 Mo)      16 384 Ko
  zone des processus ..................    110 464 Ko
    utilisée (  17 blocs) .............      2 648 Ko
    libre ..............................    107 816 Ko
Tas du noyau ...........................      1 552 Ko
  utilisé ..............................        426 Ko
  dont processus .......................         42 Ko
Images des DLL ( 14) ...................      6 156 Ko

Processus : 4   Fils : 5   Handles : 9
MEMMAN = NOSWAP,MOVE,PROTECT
         (pas de fichier d'échange : toute la mémoire est physique)
MAXWAIT = 2 s  (0 tâche(s) relancée(s) depuis le démarrage)

[C:\]MEM /C
Programme        PID  Fils   Mémoire (octets)  Image (octets)
---------------  ----  ----  -----------------  --------------
PMSHELL.EXE         2     1          1 153 296         593 920
LAUNCHPD.EXE        3     1            454 864         184 320
CMD.EXE             4     1            544 768         282 624
MEM.EXE             5     1            405 504         143 360
Total : 2 558 432 octets pour 4 programme(s)

DLL              Base       Taille (octets)  Chemin
---------------  ---------  ---------------  ----------------------
HPFS.IFS         00E00000h          462 848  C:\HPFS.IFS
DOSCALLS.DLL     00C00000h          450 560  C:\DOSCALLS.DLL
PMWIN.DLL        00800000h        1 486 848  C:\PMWIN.DLL
...
[C:\]MODE COM2 9600,E,7,2
État de COM2 : (port 2F8h)
  BAUD = 9600   PARITY = E   DATA = 7   STOP = 2   RETRY = N
[C:\]MODE COM2 BAUD=2400 PARITY=O DATA=7 STOP=1 RETRY=B
État de COM2 : (port 2F8h)
  BAUD = 2400   PARITY = O   DATA = 7   STOP = 1   RETRY = B
[C:\]MODE LPT1=COM2
LPT1: redirigé vers COM2:
[C:\]MODE LPT2=COM3
MODE : Le port COM3 n'existe pas.
[C:\]COPY C:\PTEST.BIN LPT1                (le texte sort sur COM2)
1 fichier copie
[C:\]MODE CON CP PREP=((437,865))
Pages de codes préparées pour CON : 437, 865
[C:\]MODE CON CP SEL=865
Page de codes active pour CON : 865
[C:\]MODE CON CP SEL=850
MODE : La page de codes 850 n'est pas préparée (MODE CON CODEPAGE PREPARE=...) : pages préparées 437, 865.
[C:\]MODE CON RATE=20 DELAY=2
Clavier : RATE = 20   DELAY = 2 (500 ms)
[C:\]MAKEINI C:\ESSAI.INI C:\INI.RC
C:\ESSAI.INI créé d'après C:\INI.RC : 20 clé(s) ajoutée(s), 0 remplacée(s), 0 gardée(s).
[C:\]MAKEINI C:\ESSAI.INI C:\INISYS.RC
C:\ESSAI.INI : 20 clé(s) conservée(s).
C:\ESSAI.INI mis à jour d'après C:\INISYS.RC : 7 clé(s) ajoutée(s), 0 remplacée(s), 0 gardée(s).
[C:\]MAKEINI C:\MAUVAIS.INI C:\INI.RC
C:\MAUVAIS.INI est endommagé : renommé en C:\MAUVAIS.BAK.
C:\MAUVAIS.INI créé d'après C:\INI.RC : 20 clé(s) ajoutée(s), 0 remplacée(s), 0 gardée(s).
[C:\]MAKEINI C:\U.INI C:\S.INI
C:\U.INI créé d'après INI.RC : 20 clé(s) ajoutée(s), 0 remplacée(s), 0 gardée(s).
C:\S.INI créé d'après INISYS.RC : 7 clé(s) ajoutée(s), 0 remplacée(s), 0 gardée(s).
[C:\]PATCH C:\PTEST.PAT /A                 (FILE, VER 0 41 42 43, CHA 0 58 59 5A, CHA 1A 2D)
Correction de C:\PTEST.BIN...
C:\PTEST.BIN : 3 octet(s) vérifié(s), 4 octet(s) changé(s).
[C:\]TYPE C:\PTEST.BIN
XYZDEFGHIJKLMNOPQRSTUVWXYZ-12345
[C:\]PATCH C:\PTEST.PAT /A
Correction de C:\PTEST.BIN...
PATCH : C:\PTEST.BIN : la vérification a échoué à la position 00000000h (58 au lieu de 41).
        Le fichier n'est pas modifié (autre version, ou correctif déjà appliqué).
[C:\]IF ERRORLEVEL 2 ECHO NIVEAU 2
NIVEAU 2
</pre>

MEM, commande interne de COMMAND.COM, dans une session DOS :

<img width="720" height="400" alt="OS2-Zero : MEM /C dans une session DOS" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/MEMDOS.png" />

La Visionneuse d'images (PICVIEW) avec l'exemple MAISON.PIF, et l'objet du dossier Productivité :

<img width="640" height="480" alt="OS2-Zero : PICVIEW, Visionneuse d'images" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PICVIEW1.png" />

<img width="640" height="480" alt="OS2-Zero : dossier Productivité avec la Visionneuse d'images" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PICVIEW2.png" />

<code>PICVIEW C:\PICVIEW\GRAPHE.PIF /P</code> imprime sans ouvrir de fenêtre : 38 883 octets d'ESC/P en mode graphique sont sortis sur le port parallèle (relevé dans un fichier par QEMU, image décodée conforme au graphique).

PMREXX avec l'exemple CALCUL.CMD (procédures récursives, puis PULL : <code>12 * 4</code>, <code>100 / 8</code> et <code>FIN</code> tapés dans la zone Entrée), et l'objet du dossier Developer Kit :

<img width="640" height="480" alt="OS2-Zero : PMREXX exécutant CALCUL.CMD" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PMREXX1.png" />

<img width="640" height="480" alt="OS2-Zero : dossier Developer Kit avec PMREXX" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PMREXX2.png" />

<b>Corrigé</b> : la commande <code>ADDRESS CMD</code> de PMREXX (une commande lancée dans une fenêtre OS/2) faisait <code>CMD /C commande /C PAUSE</code> ; CMD.EXE prenait « /C PAUSE » comme paramètre de la commande et la fenêtre se fermait aussitôt. PMREXX lance maintenant <code>CMD /C commande &amp; PAUSE</code> (voir <a href="#commandes-enchaînées-de-cmdexe----et--nouveau">Commandes enchaînées de CMD.EXE</a>).

## Commandes PROMPT, QBASIC, SETVER, SHARE, SUBST, THREADS, TIMESLICE, TRACE, TRACEBUF, TRACEFMT, TRAPDUMP, UNDELETE, UNPACK, VIEW, VMDISK et XDFCOPY


Ce lot ajoute les commandes d'OS/2 suivantes (SUBST, SETVER, SHARE et UNDELETE d'après MSDOS-0) :

<pre>
PROMPT [texte]                       ($$ $B $D $E $G $H $L $N $P $Q $T $V $_)
QBASIC [/B] [/EDITOR] [/G] [/H] [/MBF] [/NOHI] [/PM] [[/RUN][unité:][chemin]fichier]
SETVER [unité:chemin]  |  SETVER [unité:chemin] fichier n.nn  |  SETVER fichier /DELETE [/QUIET]
SHARE [/F:espace] [/L:verrous]
SUBST [unité1: [unité2:]chemin]  |  SUBST unité1: /D
THREADS=x                                          (CONFIG.SYS, 128 au plus)
TIMESLICE=x[,y]                                    (CONFIG.SYS, x ≥ 32, y ≤ 65536)
TRACE OFF | ON [codes] [/P:pid] [/S] [/R] [/C]     (commande, et TRACE=ON dans CONFIG.SYS)
TRACEBUF=x                                         (CONFIG.SYS, en tranches de 4 Ko)
TRACEFMT [/F:fichier]
TRAPDUMP=[ON[,X:] | OFF | R0[,X:] | HF,X: | EF,X: | LS,X:]   (CONFIG.SYS)
UNDELETE [[unité:]chemin]nomfich [/L] [/S] [/A] [/F]
UNPACK [unité:[chemin]]nomfich [unité:[chemin]] [/V] [/F] [/N:nomfich]  |  UNPACK nomfich /SHOW
VIEW /sujet  |  VIEW [unité:chemin]nomfich [sujet]  |  VIEW nomfich [sujet] /INDEX
VMDISK unité_source [unité_cible][chemin]nomfich  |  VMDISK unité_source unité_cible chemin nomfich
XDFCOPY unité_source fichier_image unité_cible     (ou les deux premiers, ou les deux derniers)
</pre>

<ul>
	<li><b>PROMPT</b> est une commande interne de CMD.EXE : elle change la variable PROMPT ; tous les codes $ d'OS/2 sont reconnus, et <code>PROMPT</code> seul revient à l'invite <code>[$P]</code>.</li>
	<li><b>SHARE</b> active dans le noyau un second contrôle du partage, commun à tous les systèmes de fichiers et aux sessions DOS : modes de partage d'OS/2 (refus : erreur 32), espace des noms des fichiers ouverts (<code>/F</code>) et nombre de régions verrouillées (<code>/L</code>). Les verrous de plages (DosSetFileLocks, erreur 33) marchent toujours ; HPFS.IFS applique déjà lui-même les modes de partage, comme le vrai OS/2.</li>
	<li><b>SUBST</b> range ses unités dans la même table du noyau que JOIN : tout chemin complet est traduit avant d'aller au système de fichiers, pour les programmes OS/2 comme pour les sessions DOS.</li>
	<li><b>QBASIC</b> (objet <b>Zero QBasic</b> du dossier Developer Kit) ouvre Zero QBasic, un environnement compatible avec QBasic écrit pour OS2-Zero (ce n'est pas le QBasic original de Microsoft) : un éditeur plein écran (lignes sans numéros, étiquettes, F1 aide sur le mot, F2 liste des SUB, F5 exécuter, F8 pas à pas, F9 point d'arrêt) et l'interpréteur de GW-BASIC enrichi des structures de QBasic (SUB, FUNCTION, SELECT CASE, DO/LOOP, IF ... ELSEIF ... END IF, TYPE, CONST, DIM ... AS, REDIM, SCREEN 12 et 13). <code>/RUN fichier</code> exécute le programme puis revient à l'éditeur ; <code>/EDITOR</code> ne garde que l'éditeur (sans les menus Exécution et Débogage) ; <code>/B</code> passe en noir et blanc ; <code>/H</code> montre 50 lignes ; <code>/MBF</code> fait lire et écrire les nombres au format binaire de Microsoft par MKS$, MKD$, CVS et CVD ; <code>/NOHI</code> se limite à 8 couleurs ; <code>/G</code> est accepté sans effet. Exemples dans C:\QBASIC (RECURS, NOMBRES, GRAPHE, MUSIQUE, DEVINE). QBASIC.EXE se sert de MDM.DLL (SOUND et PLAY), comme GW-BASIC.</li>
	<li><b>SETVER</b> écrit C:\SETVER.DAT et le noyau relit la table : un programme nommé reçoit cette version de DOS (INT 21h fonction 30h) dans une session DOS.</li>
	<li><b>THREADS</b> et <b>TIMESLICE</b> sont lus au démarrage et affichés par MEM. Le noyau a au plus 128 tâches : <code>THREADS=256</code> est ramené à 128. <code>TIMESLICE=32,64</code> donne des tranches de 32 à 64 ms (30 ms sans la ligne).</li>
	<li><b>TRACE</b> (commande interne de CMD.EXE et ligne de CONFIG.SYS), <b>TRACEBUF</b> et <b>TRACEFMT</b> : le noyau garde ses événements dans un tampon circulaire de TRACEBUF × 4 Ko (64 octets par événement). Les codes sont 1 PROC (début et fin des programmes), 2 THREAD, 3 MODULE (DLL chargées et libérées), 4 FILE (ouvertures, DELDIR, partage refusé, verrous), 5 SESSION, 6 EXCEPT (trappes), 7 VDM, 8 MEM et 9 LOG. <code>TRACE ON codes</code> ajoute des codes, <code>TRACE OFF codes</code> en retire ; <code>/P</code> ne garde qu'un processus, <code>/S</code> suspend, <code>/R</code> reprend, <code>/C</code> vide le tampon. TRACEFMT (dossier Système OS2-Zero) les montre du plus récent au plus ancien.</li>
	<li><b>TRAPDUMP</b> : à une trappe, le noyau écrit X:\TRAPDUMP.nnn (registres, pile, liste des processus, THREADS et TIMESLICE, derniers événements du traçage) ; <code>LS,X:</code> ajoute ses alertes à X:\TRAPLOG.TXT.</li>
	<li><b>UNDELETE</b> : avec <code>SET DELDIR=C:\DELETE,512;</code> dans CONFIG.SYS, DEL et DosDelete déplacent le fichier dans C:\DELETE (liste DELDIR.LST, les plus anciens purgés au-delà de 512 Ko) ; UNDELETE les liste (<code>/L</code>, <code>/S</code>), les remet en place (<code>/A</code> sans question) ou les efface pour de bon (<code>/F</code>, DosForceDelete).</li>
	<li><b>UNPACK</b> extrait les archives PAK d'OS2-Zero (celles de MKPAK, comme UNIPASCL.PAK) ; <code>/F</code> est accepté sans effet, et les archives PACK des disquettes d'IBM ne sont pas lues. Le format PACK d'IBM est décrit dans <a href="https://www.os2.kr/komh/os2books/os2tk45/toolsref/345_L3_RunningPACKWithIndiv.html">Running PACK with Individual Files</a> et <a href="https://discmaster.textfiles.com/view/21568/36-Tips.zip/os2unpac.txt">os2unpac.txt</a>. <b>Nouveau</b> : UNPACK lit aussi les archives <b>compressées</b> de <code>MKPAK /Z</code> (version 2, entrées <code>'Z'</code> : flux zlib), comme <b>CARTOGRA.PAK</b> du CD-ROM d'installation (cartes de Cartographium) : chaque fichier est décompressé en mémoire par un <i>inflate</i> écrit dans UNPACK.PAS (le même algorithme que le noyau) et sa somme Adler-32 est vérifiée avant l'écriture ; <code>/SHOW</code> donne aussi la taille compressée, <code>/V</code> compare le fichier écrit au contenu décompressé. Essai dans QEMU : <code>UNPACK D:\CARTOGRA.PAK C:\TESTPAK /V</code> extrait les 255 fichiers (10 886 511 octets).</li>
	<li><b>VIEW</b> (Référence des commandes, dossier Système OS2-Zero) lit les documents en ligne .INF et les aides .HLP de l'IPF : table des matières, index, recherche, liens, historique. L'outil de construction TOOLS/IPFC.PAS compile IMAGE/VIEW/CMDREF.IPF (toutes les commandes d'OS2-Zero) en CMDREF.INF. <code>VIEW CMDREF DIR</code> ouvre la page de DIR ; <code>VIEW /sujet</code> cherche dans les livres de SET BOOKSHELF.</li>
	<li><b>Nouveau (images dans les documents)</b> : IPFC et VIEW comprennent la balise <code>:artwork name='image.bmp' [align=left|center|right].</code> d'IBM. IPFC lit l'image BMP (de Windows ou d'OS/2, 1, 4 ou 8 bits par point, non compressée ; une image utilisée plusieurs fois n'est rangée qu'une fois) et la range dans la zone des images du .INF, au format des documents d'IBM (en-tête de bitmap d'OS/2, palette, points en blocs ; dans le texte, la séquence <code>FF 07 0E</code> drapeaux adresse) ; VIEW réserve la hauteur de l'image dans le sujet, la place à gauche, au centre ou à droite, la réduit si elle est plus large que le volet et la dessine par GpiDrawBits (une image compressée en LZW par l'IPFC d'IBM est remplacée par un cadre gris). Le premier livre illustré est l'<a href="Workplace-Shell#nouveau--aide-du-bureau-livre-illustré">Aide du bureau</a> (BUREAU.INF, 15 captures). Les listes numérotées ont maintenant une espace après le numéro.</li>
	<li><b>Nouveau (VIEW /INDEX)</b> : <code>VIEW nomfich /INDEX</code> ouvre le volet de gauche sur l'index au lieu de la table des matières (comme Options → Index, Ctrl+I) ; le sujet demandé, ou le premier, s'affiche à droite, et un sujet introuvable laisse l'index affiché avec un message. Pascal Developer s'en sert pour Aide → Index (<code>VIEW PASCAL /INDEX</code>) : PASCAL.INF, la référence du langage Pascal d'OS2-Zero, voir [Pascal Developer](Programmes-Developer-Kit#pascal-developer--aide--index-référence-du-langage-imageviewpascalipf).</li>
	<li><b>VMDISK</b> et <b>XDFCOPY</b> lisent et écrivent la disquette par l'accès direct au lecteur (KrnDiskCtl 20) : le système de fichiers FAT de A: reste en lecture seule. Le pilote ne connaît que les secteurs de 512 octets : une vraie disquette XDF (1,86 Mo) est refusée.</li>
</ul>

Essais par la console série (COM1), sur un disque dont CONFIG.SYS contient <code>THREADS=256</code>, <code>TIMESLICE=32,64</code>, <code>TRACEBUF=8</code>, <code>TRACE=ON</code>, <code>TRAPDUMP=ON</code> et <code>SET DELDIR=C:\DELETE,512;</code>, avec une disquette de 1,44 Mo dans A: :

<pre>
[C:\]xdfcopy a: c:\vmb\x.img a:
Insérer la disquette SOURCE dans A:.
Appuyer sur Entrée pour continuer...
Disquette de 1440 Ko.
1474560 octets écrits dans C:\VMB\X.IMG.
Image de 1440 Ko.
Insérer la disquette CIBLE dans A: ; son contenu sera remplacé.
Appuyer sur Entrée pour continuer...
Copie terminée : 1440 Ko écrits et vérifiés sur A:.
[C:\]type a:\lisez.txt
Fichier sur la disquette d'essai
[C:\]prompt [$d $t] $n:$_$p$g
[08-12-2026 00:57:10,00] C:
C:\>cd \vmb
[08-12-2026 00:57:13,00] C:
C:\vmb>prompt
[C:\vmb]cd \
[C:\]subst w: c:\vmb
[C:\]subst
W: => C:\VMB
[C:\]dir w:\
Le volume de l'unite W est OS2-0
.            &lt;DIR&gt;           2026-12-08  0:53
..           &lt;DIR&gt;           2026-12-08  0:51
X.IMG                1474560 2026-12-08  0:53
 Les 3 fichier(s) utilisent 1474560 octet(s)
 240704000 octet(s) de libre
[C:\]subst w: /d
[C:\]setver jeu.exe 5.00
La table des versions a été mise à jour.
Le changement vaut pour les programmes DOS lancés dorénavant.
[C:\]setver monprog.exe 3.30
...
[C:\]setver
JEU.EXE       5.00
MONPROG.EXE   3.30
[C:\]setver jeu.exe /delete /quiet
[C:\]share /f:4096 /l:40
SHARE actif : /F:4096 /L:40
SHARE est installé.
SHARE est actif : /F:4096 /L:40
  Fichiers ouverts : 0 (0 octets sur 4096)
  Régions verrouillées : 0 sur 40
[C:\]echo bonjour > c:\essai.txt
[C:\]del c:\essai.txt
1 fichier de supprime
[C:\]undelete c:\*.* /l
Répertoire DELDIR : C:\DELETE (512 Ko au plus)
Fichiers : C:\*.*
  2026-12-08 00:57          9  C:\ESSAI.TXT
1 fichier(s) récupérable(s).
[C:\]undelete c:\essai.txt /a
Répertoire DELDIR : C:\DELETE (512 Ko au plus)
Fichiers : C:\ESSAI.TXT
  C:\ESSAI.TXT récupéré.
1 fichier(s) récupéré(s).
[C:\]type c:\essai.txt
bonjour
[C:\]unpack c:\unipascl.pak c:\up /n:*.css /v
Extraction de C:\UNIPASCL.PAK vers C:\UP\
  C:\UP\WEB\SHARED\STYLE.CSS
1 fichier(s) extrait(s), 4908 octets.
[C:\]trace
TRACE : actif
  Processus : tous
  Codes     : PROC THREAD MODULE FILE SESSION EXCEPT VDM MEM LOG 10-255
  Tampon    : 32 Ko (512 événements), 119 gardés, 119 en tout
[C:\]tracefmt /f:c:\trace.txt
122 événement(s) écrit(s) dans c:\trace.txt.
[C:\]type c:\trace.txt
TRACEFMT - OS2-Zero
Traçage actif - 122 événement(s) sur 512 (total 122), TRACEBUF=8
Codes : PROC,THREAD,MODULE,FILE,SESSION,EXCEPT,VDM,MEM,LOG
   Temps   N°   PID TID Type    Mi Texte
  341,61   122   4   1 PROC     1 debut TRACEFMT.EXE (PID 18)
  341,61   121   4   1 THREAD   1 fil 1 de TRACEFMT.EXE
  341,56   120   4   1 FILE     1 C:\TRACEFMT.EXE
  329,75   119  17   1 PROC     2 fin UNPACK.EXE code 0
  329,70   118  17   1 FILE     1 C:\UP\WEB\SHARED\STYLE.CSS
  ...
  317,74    99   4   1 FILE     2 DELDIR C:\ESSAI.TXT
  ...
  308,74    90  13   1 LOG      1 SHARE actif : /F:4096 /L:40
  ...
</pre>

Dans les essais précédents du même lot : deux ouvertures en lecture/écriture exclusives du même fichier donnent l'erreur 32 (avec SHARE actif, le traçage note « partage refusé »), une lecture dans une région verrouillée par un autre handle donne l'erreur 33 puis réussit après le déverrouillage ; un programme qui divise par zéro, avec <code>TRAPDUMP=ON</code>, laisse C:\TRAPDUMP.001 ; <code>UNPACK C:\UNIPASCL.PAK /SHOW</code> liste toute l'archive ; <code>VMDISK A: C: \VMB DOS.IMG</code> écrit une image de 1 474 560 octets.

Le Tampon de traçage (TRACEFMT) en fenêtre de Presentation Manager, après les essais ci-dessus :

<img width="640" height="480" alt="OS2-Zero : Zero QBasic (QBASIC), l'éditeur avec NOMBRES.BAS" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/QBASIC1.png" />

<img width="640" height="480" alt="OS2-Zero : Zero QBasic, QBASIC /RUN NOMBRES.BAS, sortie du programme" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/QBASIC2.png" />

Le nom visible de l'environnement est <b>Zero QBasic</b> (objet du dossier Developer Kit, titre de la fenêtre, menu Aide → À propos de Zero QBasic, boîte <code>QBASIC /?</code>), pour qu'on ne le confonde pas avec le QBasic original de Microsoft ; la commande reste <code>QBASIC</code> et le programme <code>QBASIC.EXE</code>. La boîte À propos le dit en toutes lettres.

<img width="640" height="480" alt="OS2-Zero : le dossier Developer Kit avec l'objet Zero QBasic" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/QBASIC_DEVKIT.png" />

<img width="640" height="480" alt="OS2-Zero : la boîte À propos de Zero QBasic" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/QBASIC_APROPOS.png" />

<b>Coloration syntaxique</b> : c'est une amélioration de Zero QBasic par rapport au QBasic d'origine, dont l'éditeur est d'une seule couleur. Sur le fond bleu, les mots-clefs sont en blanc brillant, les chaînes en jaune, les nombres (décimaux, exposants, <code>&amp;H</code> et <code>&amp;O</code>, suffixes <code>% &amp; ! #</code>) en magenta, les commentaires (<code>'</code> et <code>REM</code>) en vert, les numéros de ligne et les étiquettes (<code>Debut:</code>) en cyan, les valeurs d'une ligne <code>DATA</code> comme des chaînes, et le reste (variables, opérateurs) en gris. Une ligne de QBasic ne continue jamais sur la suivante, si bien que chaque ligne se colore seule, à chaque affichage. La sélection, un point d'arrêt (rouge) et la prochaine instruction gardent leur couleur unie. L'option est cochée au départ dans le menu <b>Options → Coloration syntaxique</b> ; en noir et blanc (<code>/B</code>), l'éditeur reste d'une seule couleur.

<img width="640" height="480" alt="OS2-Zero : Zero QBasic, coloration syntaxique de GRAPHE.BAS et menu Options" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/QBASIC_COULEURS.png" />

<b>Nouveau (plein écran).</b> Tapé à l'invite d'une session OS/2 <b>plein écran</b> (<code>qbasic</code>, <code>qbasic PROG.BAS</code> ou <code>qbasic /run PROG.BAS</code>), Zero QBasic reste maintenant dans cette session, en mode texte, comme le QBasic du DOS : la barre de menus, l'éditeur bleu, la fenêtre Immédiate et la ligne d'état sont écrits dans le vrai écran texte de 80 × 25. Avant, il ouvrait sa fenêtre sur le bureau. Lancé depuis le dossier Developer Kit, ou depuis une fenêtre OS/2 du bureau, il garde sa fenêtre de Presentation Manager ; <code>qbasic /PM</code> force la fenêtre. Au démarrage, Zero QBasic regarde, comme <a href="Programmes-Developer-Kit#zero-gw-basic-appsgwbasicpas">Zero GW-BASIC</a>, si la session qui le lance est au premier plan et n'est pas celle de PM (<code>KrnSesCtl</code> 1, 9 et 10) ; dans ce cas il n'appelle pas <code>WinInitialize</code>. En plein écran :

<ul>
	<li><b>Écran</b> : <code>VioWrtCellStr</code> n'écrit que les lignes changées de l'EDI ; le curseur est le curseur matériel (souligné en insertion, demi-bloc en refrappe). L'EDI garde 25 lignes (l'option /H ne s'applique qu'à la fenêtre).</li>
	<li><b>Menus</b> : Alt seul ou F10 active la barre de menus, Alt + lettre ouvre le menu (Alt+F Fichier, Alt+E Édition...), comme dans le QBasic du DOS. Une touche frappée pendant qu'Alt est enfoncée n'active pas la barre au relâchement. La souris (MOUCALLS, pointeur dessiné par <code>MouDrawPtr</code>) ouvre un menu d'un clic sur son titre.</li>
	<li><b>Clavier</b> : <code>KbdCharIn</code> ; Maj + flèches sélectionne, Ctrl+Inser, Maj+Inser et Maj+Suppr copient, collent et coupent ; <b>Ctrl+Pause</b> arrête le programme (indicateur du noyau lu par <code>KrnKbdCtl 11</code>).</li>
	<li><b>Exécution</b> : l'écran du programme est l'écran texte de la session ; F4 le remontre. <b>SCREEN 12</b> passe la session en VGA 640 × 480 en 16 couleurs, <b>SCREEN 13</b> en 320 × 200 en 256 couleurs (le texte écrit avec la police de 8 × 16 reste lisible : des deux lignes de l'image, la plus foncée n'efface pas l'autre) ; la palette (<code>PALETTE</code>) est envoyée au DAC. Le retour à l'EDI remet le mode texte.</li>
	<li><b>SHELL</b> : la commande ou CMD.EXE (<code>SHELL</code> seul, retour par EXIT) s'exécute dans la même session, et Zero QBasic attend qu'elle se termine.</li>
	<li><b>Quitter</b> (Fichier → Quitter) : l'écran est effacé et CMD.EXE reprend son invite dans la même session.</li>
</ul>

Essais dans QEMU, depuis une session plein écran : menus par Alt, Alt+F, Alt+E et F10 ; saisie d'un programme puis Maj+F5 (PRINT, FOR, INPUT, « Appuyez sur une touche pour continuer ») ; <code>qbasic /run graphe</code> (C:\QBASIC\GRAPHE.BAS : SCREEN 12 puis SCREEN 13) ; <code>SHELL "dir /w c:\qbasic"</code> ; une boucle sans fin arrêtée par Ctrl+Pause ; clic de souris sur Édition ; F4 ; Fichier → Quitter jusqu'à l'invite [C:\]. Lancé depuis le dossier Developer Kit, Zero QBasic s'ouvre toujours dans sa fenêtre de PM.

<img width="640" height="480" alt="Zero QBasic en plein écran : NOMBRES.BAS et le menu Exécution, en mode texte" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/QBASIC_PLEIN.png" />

<img width="640" height="480" alt="Zero QBasic en plein écran : sortie de NOMBRES.BAS dans l'écran texte de la session" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/QBASIC_PLEIN_EXEC.png" />

<img width="640" height="480" alt="Zero QBasic en plein écran : GRAPHE.BAS en SCREEN 13 (320 x 200, 256 couleurs)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/QBASIC_PLEIN_SCR13.png" />

<img width="640" height="480" alt="OS2-Zero : TRACEFMT, Tampon de traçage" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TRACEFMT.png" />

VIEW avec la Référence des commandes (CMDREF.INF) :

<img width="640" height="480" alt="OS2-Zero : VIEW, Référence des commandes" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/VIEW1.png" />

<img width="640" height="480" alt="OS2-Zero : VIEW, recherche dans la Référence des commandes" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/VIEW2.png" />

<b>Nouveau.</b> L'objet « Référence des commandes » du dossier Système OS2-Zero ouvre maintenant directement le livre <code>C:\CMDREF.INF</code> (Référence des commandes OS2-Zero) ; auparavant, VIEW était lancé sans argument et n'affichait que sa syntaxe dans la boîte « Visualisateur d'aide ». <code>VIEW</code> tapé seul à l'invite garde ce comportement. Essai (QEMU) : un clic sur l'objet, puis Entrée, ouvre la table des matières et la page d'accueil du livre.

<img width="640" height="480" alt="OS2-Zero : l'objet Référence des commandes ouvre directement CMDREF.INF" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/VIEW_CMDREF_DOSSIER.png" />

<b>Nouveau.</b> La partie « Commandes externes » de la Référence des commandes décrit maintenant toutes les commandes en mode texte livrées avec OS2-Zero : la commande <b>SYS</b> manquait dans la table des matières alors que <code>SYS /?</code> donnait bien son aide à l'invite. Sa page reprend le texte de <code>SYS /?</code> : syntaxe, unités source et destination, <code>/IMG:fichier</code> (image brute .IMG ou VHD fixe), <code>/FORMAT:FAT12|FAT16</code>, <code>/DOS:famille</code> et les fichiers transférés pour chaque famille (MS-DOS, PC-DOS, DR-DOS, FreeDOS, RxDOS, Win95, PTS-DOS, OS/2, WinNT), <code>/NOBOOT</code>, <code>/ACTIVE[:N]</code> et <code>/INFO</code>. Quarante et une autres commandes externes qui manquaient ont aussi leur page (description, syntaxe, options principales tirées de leur aide, exemple et renvoi à <code>commande /?</code>) : ADAC, ARJ, ASSIGN, BASH, CMD, COMMAND, CSC, CURL, DEBUG, DISKCOMP, DISKPC, DOSKEY, EDLIN, EXE2BIN, GIT, GRAFTABL, GREP, HOST, IFCONFIG, IPCONFIG, LHICE, LINK, MASM, MODULA2C, MOVE, NET, NODE, NPM, NPX, OS2PC, PASCAL4, PING, PYTHON3, REPLACE, SQLCMD, SVN, UNDISKPC, UNZIP, WC, WGET et ZPSHELL. Les pages de GIT et de SVN indiquent que <code>GIT /?</code> et <code>SVN /?</code> donnent la même aide que <code>git help</code> et <code>svn help</code>. Le livre compte maintenant 134 sujets (196 entrées d'index) ; la table des matières reste en ordre alphabétique et <code>VIEW CMDREF SYS</code> ouvre directement la page de SYS. Essai (QEMU) : dossier Système OS2-Zero → Référence des commandes, « Commandes externes » développé, SYS choisi dans la table des matières.

<img width="640" height="480" alt="OS2-Zero : la page de la commande SYS dans la Référence des commandes" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/VIEW_CMDREF_SYS.png" />

<b>Nouveau.</b> La Référence des commandes a trois nouvelles parties de premier niveau, avec une page par commande (syntaxe, paramètres et options reconnus, description, exemples, « Voir aussi ») ; les listes ont été relevées dans le code source des interpréteurs :
<ul>
	<li><b>Commandes de Bash</b> (<code>BASH.PAS</code>) : une page d'introduction (lancement, ordre de recherche des commandes, éditeur de ligne, chemins), les <b>60 commandes internes</b> (<code>:</code>, <code>.</code>, <code>[</code>, <code>alias</code>... <code>wait</code>, celles de bash seul comme <code>declare</code>, <code>mapfile</code>, <code>printf</code>, <code>shopt</code>, <code>pushd</code>, <code>help</code>) et les <b>172 commandes Linux intégrées</b>, rangées en neuf lots (Texte ; Encodage, sommes et comparaison ; Fichiers et système ; Compression et calcul ; Recherche et éditeurs ; Famille troff ; Développement ; Langages et images ; Comptes, réseau, données et presse-papiers). Les syntaxes et les options des commandes Linux viennent de leur <code>--help</code>, capturé dans OS2-Zero.</li>
	<li><b>Commandes de Zero PowerSheller</b> (<code>ZPSHELL.PAS</code>) : introduction (lancement, lecture des syntaxes), paramètres communs, table des <b>107 alias</b> et les <b>136 applets</b> en sept groupes (Sortie et mise en forme ; Tube d'objets ; Scripts, variables, alias et aide ; Emplacements, fichiers et contenu ; Conversion de données ; Processus et système ; Réseau et Web). La syntaxe de chaque applet est celle que donne <code>Get-Help</code> ; les paramètres acceptés mais sans effet et les applets non prises en charge (Out-Printer, Set-Date, ConvertTo-Xml, Get-EventLog, Restart-Computer, Stop-Computer, Start-Transcript, Stop-Transcript) sont signalés.</li>
	<li><b>Commandes d'OS-9</b> (<code>APPS/OS9.PAS</code>) : introduction (options de OS9, lignes de commandes avec <code>; &amp; ! &lt; &gt; &gt;&gt; #</code>, édition de la ligne) et 51 commandes : commandes du shell (<code>chd</code>, <code>chx</code>, <code>ex</code>, <code>kill</code>, <code>setpr</code>, <code>w</code>, <code>p</code>, <code>t</code>, <code>x</code>, <code>*</code>), utilitaires (<code>attr</code> à <code>unlink</code>), commandes propres à OS2-Zero (<code>mount</code>, <code>help</code>, <code>cls</code>, <code>bye</code>), OS-9 Level II (<code>gshell</code>, <code>control</code>) et programmes d'exemple pour le 6809 (<code>bonjour</code>, <code>compte</code>, <code>table</code>, <code>heure</code>, <code>devine</code>, <code>majus</code>, <code>lanceur</code>).</li>
</ul>

Le livre compte maintenant 598 sujets et 772 entrées d'index. La page d'accueil et les pages BASH, ZPSHELL et OS9ASM des commandes externes renvoient aux nouvelles parties. <code>VIEW CMDREF mapfile</code> (ou <code>tail</code>, <code>Get-ChildItem</code>...) ouvre directement la page d'une commande ; quand le nom est aussi celui d'une commande de CMD.EXE (<code>VIEW CMDREF DIR</code>), c'est la page de CMD.EXE qui s'ouvre. Essai (QEMU) : dossier Système OS2-Zero → Référence des commandes ; les trois parties développées dans la table des matières, plusieurs pages de chaque partie ouvertes, liens « Voir aussi » suivis (Tab puis Entrée), recherche (Ctrl+S) de <code>Where-Object</code> et de <code>Get-Content</code>, et <code>VIEW CMDREF mapfile</code> tapé dans une fenêtre OS/2.

<img width="640" height="480" alt="OS2-Zero : Référence des commandes, partie Commandes de Bash, page de sed" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CMDREF_BASH.png" />

<img width="640" height="480" alt="OS2-Zero : Référence des commandes, partie Commandes de Zero PowerSheller, page de Sort-Object" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CMDREF_ZPSHELL.png" />

<img width="640" height="480" alt="OS2-Zero : Référence des commandes, partie Commandes d'OS-9, page de ident" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CMDREF_OS9.png" />

<img width="640" height="480" alt="OS2-Zero : Référence des commandes, recherche de Get-Content" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CMDREF_RECHERCHE.png" />

<b>Corrigé (Zero QBasic, aide).</b> La table de l'aide des instructions et des fonctions avait 98 fiches pour 96 déclarées : les deux dernières, <b>VAL</b> et <b>WHILE</b>, manquaient (F1 sur ces mots ne donnait rien). La taille déclarée est corrigée (voir [Construction](Construction#os2pc--tableau-constant-de-la-mauvaise-taille-refusé-corrigé)).

## Commandes du dépôt corail : ARJ, LHICE, UNZIP, DISKPC, UNDISKPC et WC


Six commandes du dépôt <a href="https://www.gladir.com/corail">corail</a> de l'auteur sont portées pour OS2-Zero. Chacune reste un seul fichier Pascal à la racine du dépôt (compilé automatiquement par OS2PC, comme les autres commandes de CMD.EXE) ; le programme d'installation les copie avec le système de base.
<ul>
	<li><b>ARJ</b> : archives ARJ ; <code>ARJ a</code> ajoute (méthodes 1 à 4 ; un fichier qui ne se compresse pas est stocké tel quel, comme le fait ARJ), <code>l</code> et <code>v</code> listent, <code>t</code> vérifie les CRC-32, <code>e</code> et <code>x</code> extraient (sans ou avec les chemins, date et heure d'origine remises), <code>d</code>, <code>f</code>, <code>u</code> et <code>m</code> suppriment, rafraîchissent, mettent à jour et déplacent.</li>
	<li><b>LHICE</b> : archives LHarc/ICE (.ICE, méthodes -lh0- et -lh1-) : <code>a</code>, <code>u</code>, <code>m</code>, <code>f</code>, <code>d</code>, <code>e</code>/<code>x</code>, <code>p</code> (vers la sortie standard), <code>l</code>, <code>v</code> et <code>t</code>.</li>
	<li><b>UNZIP</b> : liste (<code>-l</code>, <code>-v</code>), test (<code>-t</code>) et extraction des archives ZIP (<code>-d</code> répertoire de destination, sous-répertoires créés) ; méthodes store, shrink, reduce, implode, deflate, Deflate64, DCL Implode, BZIP2, LZMA, IBM TERSE et Zstandard ; chiffrement ZipCrypto (<code>-P</code>).</li>
	<li><b>DISKPC</b> copie des fichiers dans une image de disquette ou de disque FAT12/FAT16 (fichier .IMG brut ; le format est lu dans le secteur d'amorce : 360 Ko, 1,44 Mo...) ; <b>UNDISKPC</b> en extrait tous les fichiers et les répertoires (<code>/V</code> les affiche).</li>
	<li><b>WC</b> compte les lignes, les mots et les octets, comme <code>wc</code> d'Unix : <code>-l</code>, <code>-w</code>, <code>-c</code>, <code>-m</code> (caractères), <code>-L</code> (ligne la plus longue), jokers avec le chemin, ligne <code>total</code> pour plusieurs fichiers. Le WC de corail a été récrit : celui d'origine n'ouvrait que le nom trouvé dans le répertoire courant et comptait mal les octets.</li>
</ul>

Corrections faites en portant (les entiers de 16 bits de Turbo Pascal) : dans UNZIP, un bloc deflate stocké de plus de 32 767 octets (données incompressibles) et un bloc BZIP2 de plus de 65 535 octets étaient mal lus (« Flux compressé trop court », « Index BZIP2 invalide ») ; la création d'un répertoire de destination qui existe déjà (ou de <code>C:</code>) affichait une erreur ; ARJ s'arrêtait sur l'erreur 201 sous OS2PC (contrôle des intervalles, maintenant désactivé comme dans les autres commandes) et affichait dans la colonne « Compressé » la taille avec l'en-tête ; WC comptait 0 octet dans un fichier de plus de 32 Ko. Les messages de LHICE sont en français.

<img width="640" height="480" alt="OS2-Zero : ARJ dans une fenêtre OS/2 (ajout, liste, test)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CORAIL_ARJ.png" />

<img width="640" height="480" alt="OS2-Zero : LHICE dans une fenêtre OS/2 (ajout, liste détaillée, test)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CORAIL_LHICE.png" />

<img width="640" height="480" alt="OS2-Zero : UNZIP dans une fenêtre OS/2 (BZIP2, LZMA, extraction avec sous-répertoire)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CORAIL_UNZIP.png" />

<img width="640" height="480" alt="OS2-Zero : DISKPC et UNDISKPC dans une fenêtre OS/2 (image de disquette de 360 Ko)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CORAIL_DISQUETTE.png" />

<img width="640" height="480" alt="OS2-Zero : WC dans une fenêtre OS/2" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CORAIL_WC.png" />

Essais faits dans OS2-Zero (QEMU) :
<ul>
	<li>UNZIP : <code>-t</code> sur des archives faites par Python (store, deflate, BZIP2, LZMA ; fichiers de 41 octets à 200 000 octets, texte et données aléatoires, sous-répertoires) ; extraction avec <code>-d</code>, fichiers comparés par COMP aux originaux.</li>
	<li>ARJ et LHICE : archive de quatre fichiers (31 835, 200 000 aléatoires, 150 000 et 41 octets) créée, listée, testée puis extraite dans un autre répertoire ; fichiers comparés par COMP.</li>
	<li>DISKPC puis UNDISKPC sur une image FAT12 de 360 Ko ; UNDISKPC sur une image de 1,44 Mo faite sous Linux ; fichiers comparés par COMP.</li>
	<li>WC : mêmes nombres que <code>wc</code> de Linux pour les lignes, les octets et la ligne la plus longue des fichiers texte.</li>
	<li>Tube : <code>DIR | WC -l</code> et <code>TYPE fichier | WC</code> comptent la sortie de la commande de gauche (voir « Tubes de CMD.EXE » plus bas ; au début, le tube ne servait qu'à MORE).</li>
</ul>

<b>Optimisé (demande 345) : registres d'OS2PC.</b> La directive <code>{$OPTIMIZATION REGVAR,PEEPHOLE}</code> d'OS2PC (voir [Construction](Construction#os2pc--optimiseur-optimization-regvar-et-directive-register-nouveau)) vaut pour tout <code>ARJ.PAS</code>, entourée de <code>{$IFDEF OS2PC}</code> (Turbo Pascal et Free Pascal ne la voient pas) : dans 20 routines qui ont une boucle, les variables 32 bits les plus employées restent dans ESI, EDI et EBX. 16 petites routines appelées sans arrêt sont déclarées <code>Register</code> (paramètres dans EAX, EDX et ECX ; toutes vérifiées dans le listage <code>-asm</code> : entrée <code>NOM_R</code>) : CRC (<code>D_UpdateCRC</code>, <code>D_CRCBuf</code>), lecture des bits (<code>D_FillBuf</code>, <code>D_GetBits</code>), écriture des bits (<code>E_PutBits</code>, <code>E_PutByte</code>, <code>E_EmitLen3</code>), hachage (<code>E_Hash3</code>, <code>E_HashInsert</code>, <code>E_HashRebuild</code>), jetons (<code>E_AddLiteral</code>, <code>E_AddMatch</code>, <code>E4_EmitLenCode</code>, <code>E4_EmitPtrCode</code>) et tas (<code>E_HLess</code>, <code>E_HeapPush</code>). Améliorations d'algorithme, sans rien changer aux archives : <code>E_PutBits</code> pose les bits par paquets au lieu d'un à la fois ; <code>E_FindMatch</code> compare d'abord l'octet qui ferait battre la meilleure longueur déjà trouvée (un candidat qui ne peut pas la battre est sauté) ; <code>E_BuildHuffman</code> prend les deux plus petits nœuds dans un tas ordonné par poids puis par numéro (les mêmes paires que l'ancienne recherche linéaire, vérifié sur tous les cas) ; après chaque décalage de la fenêtre, <code>E_HashRebuild</code> refait les listes de hachage en une seule boucle (avant : un appel par position, ce qui dominait le profil de la compression) ; le CRC d'un tampon est calculé en une boucle (<code>D_CRCBuf</code>) et les décompresseurs gardent CRC, table et dictionnaire dans des variables locales. Banc (QEMU <code>-icount shift=1</code>, temps de l'invité ; six fichiers de 0 à 208 054 octets : texte, image BMP, son WAV, programme EXE) : ajout par les méthodes 1 à 4 (trois fois) 6,80 / 5,07 / 4,49 / 3,81 s → 2,40 / 2,09 / 1,95 / 1,91 s (−50 à −65 %), méthode 0 0,32 → 0,22 s ; test des archives (cinq fois) 1,08 → 0,57 s ; extraction (trois fois) 0,68 → 0,37 s ; banc complet 28,1 → 12,8 s (−55 %, dont 28,1 → 20,0 s pour la seule directive). Les archives des méthodes 0 à 4, l'archive après <code>ARJ d</code> et les sorties de <code>l</code>, <code>v</code>, <code>t</code> et <code>x</code> sont identiques octet pour octet avant et après (MD5) ; les fichiers extraits ont le MD5 des originaux. Même vérification sous Linux avec Free Pascal sur 94 fichiers (8,1 Mo : aléatoires, zéros, motifs répétés, textes). ARJ.EXE passe de 81 920 à 73 216 octets (−11 %). ARJ n'emploie pas de types gérés (ni AnsiString ni tableau dynamique). Aucun défaut d'OS2PC rencontré ; défaut d'ARJ relevé et laissé tel quel (le résultat ne devait pas changer) : un patron qui contient un chemin ne prend aucun fichier, car le patron est comparé avec son chemin au nom seul du fichier : dans OS2-Zero, <code>ARJ a D:\Q.ARJ C:\BANCARJ\PETIT.TXT</code> répond « 0 fichier(s) ajouté(s) », avec l'ancien comme avec le nouvel ARJ.EXE (pour archiver, se placer dans le répertoire des fichiers).

## Commande ACALC : calculatrice arithmétique (demande 365)

<b>Nouveau (demande 365).</b> <b>ACALC</b>, la calculatrice arithmétique en ligne de commande du dépôt <a href="https://www.gladir.com/corail">corail</a> de l'auteur, est portée pour OS2-Zero (<a href="https://github.com/gladir/OS2-0/blob/main/ACALC.PAS">ACALC.PAS</a>, à la racine, compilé automatiquement par OS2PC comme les autres commandes). La version de corail ne calculait qu'avec des entiers à l'affichage ; le portage calcule et affiche les <b>nombres réels</b> : décimales, exposant, fonctions mathématiques, et même la partie fractionnaire dans les autres bases.

<pre>
ACALC [/T:format] expression
ACALC [/T:format]                 (une expression par ligne)
</pre>

<ul>
	<li><b>Nombres</b> : <code>12</code>, <code>3.75</code>, <code>.5</code>, <code>1.5E-3</code>, <code>2e10</code> ; préfixes <code>0x1F</code>, <code>0b1011</code>, <code>0o17</code> ; suffixes à la façon de l'assembleur <code>0FFH</code>, <code>1011B</code>, <code>17O</code> (ou <code>17Q</code>).</li>
	<li><b>Opérateurs</b>, du moins prioritaire au plus prioritaire (les priorités de corail) : <code>+</code> <code>-</code> ; <code>*</code> <code>/</code> (division réelle) <code>%</code> (reste réel : <code>7.5%2</code> donne 1.5) ; <code>&amp;</code> (ET), <code>:</code> (OU), <code>^</code> (OU exclusif) sur la partie entière ; les accolades ouvrante et fermante (décalages à gauche et à droite) ; le signe <code>-</code> ; <code>**</code> (puissance, associative à droite : <code>2**3**2</code> = 512, <code>-2**2</code> = -4) ; les parenthèses.</li>
	<li><b>Constantes</b> : <code>PI</code>, <code>E</code>, <code>ANS</code> (dernier résultat du mode ligne par ligne).</li>
	<li><b>Fonctions</b> (arguments séparés par <code>;</code> ou <code>,</code>, angles en radians) : ABS, SQRT, SQR, SIN, COS, TAN, ASIN, ACOS, ATAN, ATAN2(y;x), SINH, COSH, TANH, EXP, LN, LOG (base 10, ou <code>LOG(x;base)</code>), LOG2, LOGN(base;x), POW(x;y), ROOT(n;x), INT, TRUNC, FRAC, ROUND(x[;décimales]), CEIL, FLOOR, SIGN, MIN, MAX, SUM, AVG (autant d'arguments qu'on veut), DEG, RAD, FACT, MOD, HYPOT.</li>
	<li><b>Format du résultat</b> : <code>/T:D</code> (défaut) décimal, jusqu'à 15 chiffres significatifs (notation scientifique au-delà de 1E15 ou sous 1E-6 : <code>1E+20</code>) ; <code>/T:B</code>, <code>/T:O</code>, <code>/T:X</code> binaire, octal, hexadécimal, partie fractionnaire comprise (<code>ACALC /T:X 255.75</code> donne <code>FF.CH</code>, <code>ACALC /T:B 0.5</code> donne <code>0.1B</code>) ; <code>/T:A</code> les quatre (D, B, O, H). <code>/TX</code> et <code>/T X</code> sont acceptés.</li>
	<li><b>Sans expression</b>, ACALC lit une expression par ligne (invite <code>ACALC&gt;</code>) jusqu'à une ligne vide, <code>QUIT</code>, <code>EXIT</code> ou la fin de l'entrée : <code>ACALC &lt; CALCULS.TXT</code> calcule un fichier entier.</li>
	<li><b>Erreurs</b> (code de sortie 1) : expression invalide, division par zéro, fonction inconnue, parenthèses non équilibrées, argument hors du domaine (<code>SQRT(-1)</code>, <code>LN(0)</code>...), dépassement de capacité (<code>1E300*1E300</code>), mauvais nombre d'arguments. Le runtime d'OS2PC démasque les exceptions de virgule flottante du x87 : ACALC vérifie chaque calcul avant de le faire, il n'y a donc jamais d'erreur d'exécution.</li>
</ul>

Le signe <code>&amp;</code> sépare les commandes dans CMD.EXE : une expression qui le contient s'écrit entre guillemets (<code>ACALC "12&amp;10"</code>). Les paramètres sont mis bout à bout : <code>ACALC 2 + 3 * 4</code> donne 14.

Changements par rapport à la version de corail : nombres réels en entrée et en sortie (celle-ci affichait <code>Value:0:0</code>) ; les préfixes b, o et x qu'elle cherchait ne pouvaient jamais être lus (le premier caractère d'un nombre est un chiffre), d'où <code>0x</code>, <code>0b</code>, <code>0o</code> et les suffixes ; <code>/T:B</code>, <code>/T:O</code> et <code>/T:X</code> affichaient le nombre décimal suivi de la lettre, ils convertissent maintenant ; les fonctions acceptent une expression comme argument, MIN et MAX plusieurs arguments ; les opérateurs binaires et <code>%</code> sont traités aussi entre parenthèses et en fin d'expression ; signe moins, puissance, mode ligne par ligne. La commande est dans la liste de <code>HELP</code>, dans la Référence des commandes (<code>VIEW CMDREF ACALC</code>, dossier Système OS2-Zero) et dans le composant de base de l'installation.

Essai (QEMU, console COM1 et Fenêtre OS/2) : une trentaine d'expressions, toutes justes (<code>1/3</code>, <code>2**0.5</code>, <code>sin(pi/6)</code> = 0.5, <code>0x1F+0b101+0o17</code> = 51, <code>0.1+0.2</code> = 0.3, <code>ROOT(3;-27)</code> = -3, <code>FACT(20)</code>...), les erreurs, les quatre formats, <code>ACALC &lt; C:\CALC.TXT</code> avec <code>ANS</code>, <code>ACALC /?</code>, <code>HELP | FIND "ALC"</code> et <code>VIEW CMDREF ACALC</code>.

<table>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ACALC.png" width="400" alt="OS2-Zero : la commande ACALC dans une Fenêtre OS/2 (réels, fonctions, hexadécimal, binaire, erreur)" /></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CMDREF_ACALC.png" width="400" alt="OS2-Zero : la page ACALC de la Référence des commandes" /></td>
	</tr>
</table>

## Commande ARC : archives .ARC de SEA (demande 377)

<b>Nouveau (demande 377).</b> <b>ARC</b>, le clone de la commande ARC de SEA (System Enhancement Associates) du dépôt <a href="https://www.gladir.com/corail">corail</a> de l'auteur, est porté pour OS2-Zero (<a href="https://github.com/gladir/OS2-0/blob/main/ARC.PAS">ARC.PAS</a>, à la racine, compilé automatiquement par OS2PC comme les autres commandes de CMD.EXE ; le source se compile toujours avec Free Pascal <code>-Mtp</code> pour les essais sous Linux). Le format .ARC est celui des BBS des années 1980 (ARC 5.x, PKPAK/PKARC, ARC 5.21 d'Unix).

<pre>
ARC {amufdxeplvtc}[bswnoq][g&lt;mot de passe&gt;] archive[.ARC] [fichiers...] [/M:n]
</pre>

<ul>
	<li><b>Commandes</b> : <code>a</code> ajoute (jokers <code>*</code> et <code>?</code>, <code>*.*</code> sans nom ; un fichier déjà présent est remplacé), <code>m</code> ajoute puis supprime les fichiers sources, <code>u</code> met à jour (fichiers absents ou plus récents), <code>f</code> rafraîchit (seulement ceux qui sont déjà dans l'archive), <code>d</code> supprime, <code>x</code> et <code>e</code> extraient (date et heure d'origine remises), <code>p</code> copie vers la sortie standard, <code>l</code> et <code>v</code> listent (v : méthode, taux, taille dans l'archive, date, heure et CRC, au format d'ARC), <code>t</code> teste (CRC-16 et taille), <code>c</code> recompresse les entrées choisies (anciennes méthodes converties).</li>
	<li><b>Options</b> : <code>b</code> garde une copie .BAK, <code>s</code> stocke sans compresser, <code>w</code> et <code>n</code> taisent avertissements et notes, <code>q</code> prend Squashed (méthode 9) au lieu de Crunched, <code>g</code>mot chiffre ou déchiffre (OU exclusif d'ARC, le mot de passe passe en majuscules comme dans ARC), <code>/M:2</code>, <code>/M:3</code>, <code>/M:8</code> ou <code>/M:9</code> imposent la méthode.</li>
	<li><b>Méthodes lues</b> : 1 et 2 (stocké), 3 (Packed : RLE avec DLE = 90h), 4 (Squeezed : RLE puis Huffman), 5, 6 et 7 (ancien Crunched : LZW 12 bits statique avec la table par hachage d'ARC ; 6 et 7 avec RLE, 7 avec l'autre fonction de hachage), 8 (Crunched : RLE puis LZW de 9 à 12 bits) et 9 (Squashed : LZW de 9 à 13 bits sans RLE).</li>
	<li><b>Méthodes écrites</b> : 2, 3, 8 et 9 ; pour chaque fichier ARC garde la plus courte de Crunched (ou Squashed), Packed et stocké, comme ARC de SEA. Le LZW suit les règles d'ARC 5.21 (CLEAR adaptatif : taux de compression vérifié tous les 2 048 octets, 10 000 pour Squashed) : les archives ont les mêmes tailles et les mêmes suites de codes que celles d'ARC 5.21.</li>
	<li><b>Messages</b> en français (page de code 850), en anglais avec <code>LANGUAGE=EN</code> (liste alors au format exact d'ARC : « Name Length Stowage SF Size now Date Time CRC », heure « 2:21p »). Code de sortie 1 en cas d'erreur (archive introuvable, CRC faux, nom qui ne correspond à rien, commande inconnue).</li>
</ul>

Corrections faites en portant, par rapport au clone de corail : la méthode 8 commence maintenant par l'octet du nombre de bits (12), comme les archives de SEA (sans lui, ni ARC ni nomarch ne relisaient les archives du clone) ; le code CLEAR (256) des méthodes 8 et 9 saute le reste du groupe de huit codes, comme compress ; les méthodes 5, 6 et 7 sont lues avec la table par hachage d'ARC (le clone les lisait comme un LZW ordinaire) ; Packed est choisie quand elle est la plus courte (le clone ne l'écrivait jamais) ; jokers pour les fichiers à ajouter, liste au format d'ARC. La commande est dans la liste de <code>HELP</code>, dans la Référence des commandes (<code>VIEW CMDREF ARC</code>, dossier Système OS2-Zero) et dans le composant de base de l'installation, avec ARJ et LHICE.

Compatibilité vérifiée sous Linux avec ARC 5.21q et nomarch, dans les deux sens : 111 cas identiques sur 119 (méthodes 2, 3, 8 et 9 du portage lues par ARC et nomarch ; archives d'ARC 5.21, y compris Squeezed, lues par le portage) ; les 8 autres sont des archives chiffrées, qu'ARC 5.21q ne relit pas lui-même (il redémarre la clef au dernier tampon d'un gros fichier) ; les octets chiffrés d'un petit fichier sont les mêmes que ceux d'ARC. Archives des méthodes 1, 5, 6 et 7 lues par ARC 5.21 et par le portage (nomarch ne connaît pas la méthode 7).

Essai (QEMU, console COM1 et Fenêtre OS/2) : création par les méthodes 2, 3, 8, 9 et au choix d'ARC de GROS.TXT, MIXTE.BIN et TEXTE.TXT (700 000 octets), extraction, test, lecture des archives de référence d'ARC 5.21 (méthodes 8, 9, Squeezed) et des méthodes 1, 5, 6 et 7 : 51 fichiers extraits, tous identiques aux originaux (MD5) ; <code>a</code> avec jokers, <code>u</code>, <code>f</code>, <code>d</code>, <code>cb /M:3</code> puis <code>c</code>, <code>p</code>, <code>m</code>, <code>t</code>, <code>x</code>, mot de passe (sans lui, le test signale les erreurs de CRC), erreurs (code 1), <code>LANGUAGE=EN</code>, <code>HELP</code>, <code>HELP ARC</code> et <code>VIEW CMDREF ARC</code>.

<b>Optimisé (demande 377) : registres d'OS2PC.</b> La directive <code>{$OPTIMIZATION REGVAR,PEEPHOLE}</code> d'OS2PC (voir [Construction](Construction#os2pc--optimiseur-optimization-regvar-et-directive-register-nouveau)) vaut pour tout <code>ARC.PAS</code>, entourée de <code>{$IFDEF OS2PC}</code> (Turbo Pascal et Free Pascal ne la voient pas). 11 petites routines appelées pour chaque octet ou chaque code sont déclarées <code>Register</code> (paramètres dans EAX, EDX et ECX ; toutes vérifiées dans le listage <code>-asm</code> : entrée <code>NOM_R</code>) : CRC (<code>UpdCRC</code>, <code>CrcBlock</code>), sortie (<code>OutPutByte</code>, <code>RLEPutByte</code>, <code>LZW_Out</code>, <code>LZW_EmitStack</code>), écriture de l'archive (<code>WrByte</code>, <code>WrData</code>, <code>WrBlock</code>) et LZW (<code>LZWE_OutBits</code>, <code>LZWE_Miss</code>). Changements de code, sans rien changer aux archives : tampons de 32 Ko au lieu de 4 Ko ; CRC-16 calculé par bloc (sur le tampon lu à la compression, sur le tampon de sortie à l'extraction) ; RLE de la compression par morceaux dans un tampon (<code>NcrBlock</code>, comme <code>ncr_buf</code> d'ARC) et RLE de l'extraction en une boucle (<code>RleBlock</code>) ; LZW de la compression en une boucle par bloc (<code>LzweBlock</code>, chaîne courante et place dans la table en registres, hachage de compress <code>(octet Shl 5) Xor préfixe</code> au lieu d'une division : la place d'une chaîne dans la table ne change pas les codes écrits) ; lecture des codes LZW et sortie des chaînes sans appel par octet ; stocké et recopie des entrées (<code>d</code>, <code>u</code>, <code>c</code>) par blocs. Banc (QEMU <code>-icount shift=1</code>, temps de l'invité, chaque opération trois fois sur les 700 000 octets ci-dessus) :

<table>
	<tr><th>Opération (trois fois)</th><th>Avant</th><th>Directive seule</th><th>Après</th></tr>
	<tr><td>Ajout méthode 2 (stocké)</td><td>0,92 s</td><td>0,70 s</td><td>0,25 s (−73 %)</td></tr>
	<tr><td>Ajout méthode 3 (Packed)</td><td>1,29 s</td><td>1,13 s</td><td>0,48 s (−63 %)</td></tr>
	<tr><td>Ajout méthode 8 (Crunched)</td><td>2,16 s</td><td>1,59 s</td><td>1,01 s (−53 %)</td></tr>
	<tr><td>Ajout méthode 9 (Squashed)</td><td>4,30 s</td><td>2,53 s</td><td>1,23 s (−71 %)</td></tr>
	<tr><td>Ajout au choix d'ARC</td><td>2,13 s</td><td>1,55 s</td><td>1,04 s (−51 %)</td></tr>
	<tr><td>Extraction méthodes 2 / 3 / 8 / 9</td><td>0,86 / 0,97 / 1,37 / 1,22 s</td><td>0,71 / 0,75 / 0,97 / 0,88 s</td><td>0,18 / 0,31 / 0,84 / 0,65 s (−79 / −68 / −39 / −47 %)</td></tr>
	<tr><td>Test méthodes 2 / 3 / 8 / 9</td><td>0,84 / 0,94 / 1,33 / 1,18 s</td><td>0,68 / 0,71 / 0,94 / 0,85 s</td><td>0,16 / 0,30 / 0,82 / 0,64 s (−81 / −68 / −38 / −46 %)</td></tr>
	<tr><td>Extraction des archives de référence (ARC 5.21, méthodes 1, 5, 6, 7, Squeezed)</td><td>3,93 s</td><td>2,82 s</td><td>2,34 s (−40 %)</td></tr>
	<tr><td><b>Banc complet</b></td><td><b>26,15 s</b></td><td><b>18,73 s (−28 %)</b></td><td><b>11,91 s (−54 %)</b></td></tr>
</table>

Les archives des méthodes 2, 3, 8, 9 et au choix d'ARC et les 51 fichiers extraits ont le même MD5 avant et après (et que les originaux) ; d'une exécution à l'autre, les temps varient de 1 à 3 % (12 % pour le tout premier ajout après le démarrage). Même vérification sous Linux avec Free Pascal : 10 archives (sans et avec mot de passe, toutes les méthodes, 17 fichiers et 2,4 Mo : textes, aléatoires, suites, DLE, programmes EXE) identiques octet pour octet, 196 fichiers extraits identiques, sorties de <code>p</code>, <code>v</code> et <code>t</code> identiques, archives après <code>d</code> et <code>c</code> identiques ; l'essai de compatibilité avec ARC 5.21q et nomarch donne le même résultat qu'avant. ARC.EXE passe de 78 336 à 74 752 octets (−5 % ; 72 192 octets avec la directive seule). ARC n'emploie pas de types gérés (ni AnsiString ni tableau dynamique). Aucun défaut d'OS2PC rencontré.

<img width="640" height="480" alt="OS2-Zero : ARC dans une Fenêtre OS/2 (ajout, liste détaillée, test)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ARC_COMMANDE.png" />

<img width="640" height="480" alt="OS2-Zero : la page ARC de la Référence des commandes" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CMDREF_ARC.png" />

Limites : Squeezed (méthode 4) se lit mais ne s'écrit pas (ARC 5.21 l'écrit quand elle est la plus courte ; le portage prend alors Packed ou Crunched) ; la commande <code>r</code> (exécuter) n'existe pas ; l'extraction remplace toujours un fichier existant (<code>o</code> est accepté) ; les octets de remplissage après un CLEAR diffèrent de ceux d'ARC 5.21, qui y laisse des octets de son tampon (sans effet sur la lecture) ; ARC 5.21 lui-même échoue sur une entrée vide de méthode 5.

## Commande UPTIME : temps écoulé depuis le démarrage (demande 388)

<b>Nouveau (demande 388).</b> <b>UPTIME</b> (<a href="https://github.com/gladir/OS2-0/blob/main/UPTIME.PAS">UPTIME.PAS</a>, à la racine, compilé automatiquement par OS2PC, cible <code>-COS2</code>) est un clone de la commande <code>uptime</code> d'Unix et de Linux : elle dit depuis combien de temps le système tourne. Sans option, elle écrit une ligne à la façon de GNU uptime (procps), en gardant la forme anglaise que des scripts lisent ; l'aide et les messages sont en français.

<pre>
UPTIME [-p | --pretty] [-s | --since] [-h | --help] [-V | --version]

 14:32:05 up 2 days,  3:17,  1 user        (sans option)
up 2 days, 3 hours, 17 minutes             (-p)
2026-12-28 11:15:02                         (-s)
</pre>

<ul>
	<li><b>Sans option</b> : l'heure, le temps écoulé (<code>up 17 min</code> sous une heure, <code>up  3:17</code> sous un jour, <code>up 2 days,  3:17</code> ensuite, <code>1 day</code> au singulier) et le nombre d'utilisateurs.</li>
	<li><code>-p</code>, <code>--pretty</code> : le temps en clair, en années (365 jours), semaines, jours, heures et minutes (<code>up 0 minutes</code> juste après le démarrage).</li>
	<li><code>-s</code>, <code>--since</code> : la date et l'heure du démarrage, <code>aaaa-mm-jj hh:mm:ss</code>.</li>
	<li><code>-h</code>, <code>--help</code>, <code>/?</code> : l'aide ; <code>-V</code>, <code>--version</code> : la version. Les options s'écrivent aussi à la façon d'OS/2 (<code>/P</code>, <code>/S</code>, <code>/V</code>, <code>/H</code>). Une option inconnue ou un paramètre en trop : message et code de sortie 1, comme GNU uptime.</li>
</ul>

D'où viennent les valeurs (rien n'est inventé) :
<ul>
	<li><b>L'heure</b> : <code>DosGetDateTime</code>, l'horloge du système (celle de TIME et DATE).</li>
	<li><b>Le temps écoulé</b> : le compteur <code>Ticks</code> du noyau, augmenté à chaque interruption de la minuterie (PIT à 100 Hz) depuis le démarrage du noyau et lu par <code>KrnTaskCtl 34</code> (premier mot du bloc d'état du système, celui du Gestionnaire des tâches et de HTOP). Il est lu comme un nombre de 32 bits sans signe : il ne reboucle qu'après 2<sup>32</sup> centièmes de seconde, environ <b>497 jours</b>, alors que le compteur en millisecondes (<code>GetTickCount</code>, <code>QSV_MS_COUNT</code>) reboucle après 49,7 jours. Les quelques secondes passées dans le BIOS, l'amorce et le chargeur, avant que le noyau ne programme la minuterie, ne sont pas comptées.</li>
	<li><b>La date du démarrage</b> (<code>-s</code>) : l'heure courante moins le temps écoulé, au centième de seconde, avec les jours du calendrier grégorien ; l'horloge du système ne donnant que des secondes entières, l'heure affichée peut varier d'une seconde d'un appel à l'autre.</li>
	<li><b>Les utilisateurs</b> : OS2-Zero n'a pas d'ouverture de session ; UPTIME compte l'utilisateur de la console (toujours là) plus une connexion par session SSH ouverte (sessions du noyau dont le titre commence par « SSH », celles que crée le Serveur SSH, lues par <code>KrnSesCtl 7</code>, comme les utilisateurs de HTOP).</li>
	<li><b>Pas de charge moyenne</b> : le « load average » (1, 5 et 15 minutes) n'est pas affiché, car le noyau ne le calcule pas (il compte seulement les tics d'inactivité et du noyau) et une commande qui ne vit qu'un instant ne peut pas le mesurer ; plutôt que des nombres inventés, la ligne s'arrête après les utilisateurs. HTOP mesure une charge pendant qu'il tourne.</li>
</ul>

UPTIME fait partie du système de base (INSTALL), <code>HELP</code> de CMD.EXE la liste avec les commandes externes, <code>HELP UPTIME</code> donne son aide, et la Référence des commandes a sa page (<code>VIEW CMDREF UPTIME</code>). Dans Bash, <code>uptime</code> (en minuscules) lance la même commande par le <code>PATH</code> : Bash n'a pas de primitive uptime parmi ses commandes Linux intégrées, il n'y a donc pas de double.

Essai (QEMU, CD d'essai) : quelques minutes après le démarrage, dans une Fenêtre OS/2, <code>TIME</code> et <code>UPTIME</code> donnent la même heure, <code>UPTIME -p</code> donne <code>up 7 minutes</code>, et <code>UPTIME -s</code> donne l'heure où QEMU a été lancé (à une seconde près), la même d'un appel à l'autre ; sur la console série, <code>UPTIME /?</code>, <code>UPTIME -V</code>, <code>UPTIME -x</code> (message, <code>ERRORLEVEL</code> 1) et <code>BASH -c "uptime -p; uptime"</code>. Les formats des longues durées (heures, jours, retour à zéro du compteur après 497 jours) ont été vérifiés hors d'OS2-Zero, avec des valeurs de compteur simulées.

<img width="640" height="480" alt="OS2-Zero : TIME, UPTIME, UPTIME -p, UPTIME -s et UPTIME -V dans une Fenêtre OS/2" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/UPTIME.png" />

<img width="640" height="480" alt="OS2-Zero : la page UPTIME de la Référence des commandes" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CMDREF_UPTIME.png" />

## Commande RAR : clone de RAR 6.02 pour les archives RAR 5.0 (RAR.PAS, nouveau, demande 389)


<b>Nouveau (demande 389).</b> <b>RAR</b> est un clone de la commande RAR 6.02 en mode console, écrit en un seul fichier Pascal à la racine du dépôt (<a href="https://github.com/gladir/OS2-0/blob/main/RAR.PAS">RAR.PAS</a>, compilé automatiquement par OS2PC ; il se compile aussi avec Free Pascal, <code>fpc -Mtp</code>, pour les essais sous Linux). Il a été écrit d'après le manuel de RAR 6.02 et la note technique publique du format RAR 5.0 de RARLAB, sans reprendre de code d'unRAR : le compresseur et le décompresseur sont des réalisations propres. Les archives qu'il écrit se lisent avec RAR, UnRAR et 7-Zip ; il décompresse les archives RAR 5.0 faites par le vrai RAR.

<pre>
RAR &lt;commande&gt; [-&lt;options&gt;] &lt;archive&gt; [&lt;@listes...&gt;] [&lt;fichiers...&gt;] [&lt;chemin_extraction\&gt;]
</pre>

<code>RAR</code> seul ou <code>RAR -?</code> affiche l'aide, présentée comme celle de RAR (les commandes puis les options, une ligne chacune, en français). Le dernier nom terminé par <code>\</code> est le répertoire d'extraction ; <code>@liste</code> lit les noms dans un fichier (une ligne par nom, <code>//</code> commence un commentaire) ; <code>--</code> termine les options. Les options par défaut se lisent dans la variable d'environnement <code>RAR</code> et dans <code>RAR.INI</code> placé à côté de RAR.EXE (<code>switches=</code> et <code>switches_&lt;commande&gt;=</code>) ; <code>-cfg-</code> les ignore. Les codes de sortie sont ceux de RAR (0 réussite, 1 avertissement, 2 erreur fatale, 3 CRC, 4 archive verrouillée, 5 écriture, 6 ouverture, 7 option, 8 mémoire, 9 création, 10 aucun fichier, 11 mot de passe, 12 lecture, 255 arrêt).

Commandes :
<ul>
	<li><code>a</code> ajoute (crée l'archive au besoin), <code>u</code> met à jour (fichiers nouveaux et plus récents), <code>f</code> rafraîchit les fichiers déjà archivés, <code>m</code> et <code>mf</code> déplacent dans l'archive (les sources sont supprimées après l'écriture).</li>
	<li><code>x</code> extrait avec les chemins, <code>e</code> sans les chemins, <code>t</code> teste (CRC32 ou BLAKE2sp), <code>p</code> envoie un fichier sur la sortie standard, <code>i=texte</code> cherche un texte dans les fichiers (<code>ic=</code> casse exacte, <code>ih=</code> octets en hexadécimal).</li>
	<li><code>l</code>, <code>v</code> listent (<code>lt</code>, <code>vt</code>, <code>lta</code> : détails techniques : type, tailles, heure, attributs, CRC32 ou BLAKE2, système hôte, version et méthode de compression, dictionnaire, chiffrement ; <code>lb</code>, <code>vb</code> : noms seuls). Les jokers sont admis dans le nom de l'archive pour la lecture.</li>
	<li><code>d</code> supprime, <code>rn</code> renomme (paires ancien nouveau, jokers <code>*</code>, un répertoire renommé emporte son contenu), <code>c</code> ajoute le commentaire de l'archive (<code>-z</code>fichier ou clavier), <code>cw</code> l'écrit dans un fichier ou à l'écran, <code>k</code> verrouille, <code>ch</code> change les paramètres (<code>-cl</code>, <code>-cu</code>, <code>-z</code>), <code>s</code> rend l'archive auto-extractible (.EXE), <code>s-</code> retire le module, <code>r</code> reconstruit une archive endommagée à partir des en-têtes valides (<code>rebuilt.nom</code>).</li>
</ul>

Options reconnues : <code>-?</code>, <code>--</code>, <code>-@</code>, <code>-ac</code>, <code>-ad[1,2]</code>, <code>-ag[format]</code>, <code>-ai</code>, <code>-ao</code>, <code>-ap</code>, <code>-as</code>, <code>-c-</code>, <code>-cfg-</code>, <code>-cl</code>, <code>-cu</code>, <code>-df</code>, <code>-dh</code>, <code>-ds</code>, <code>-dw</code>, <code>-e[+]attr</code>, <code>-ed</code>, <code>-ep</code>, <code>-ep1</code> à <code>-ep4</code>, <code>-f</code>, <code>-hp</code>, <code>-ht[b|c]</code>, <code>-id[c,d,n,p,q]</code>, <code>-ierr</code>, <code>-ilog</code>, <code>-inul</code>, <code>-iver</code>, <code>-k</code>, <code>-kb</code>, <code>-log</code>, <code>-m0</code> à <code>-m5</code>, <code>-ma4</code>/<code>-ma5</code>, <code>-mc-</code> (sans filtre), <code>-md</code>, <code>-ms</code>, <code>-n</code>, <code>-n@</code>, <code>-o+</code>, <code>-o-</code>, <code>-op</code>, <code>-or</code>, <code>-p</code>, <code>-p-</code>, <code>-r</code>, <code>-r-</code>, <code>-r0</code>, <code>-s</code>, <code>-s&lt;N&gt;</code>, <code>-se</code>, <code>-s-</code>, <code>-sfx</code>, <code>-si</code>, <code>-sl</code>, <code>-sm</code>, <code>-t</code>, <code>-ta</code>, <code>-tb</code>, <code>-tn</code>, <code>-to</code>, <code>-tk</code>, <code>-tl</code>, <code>-u</code>, <code>-w</code>, <code>-x</code>, <code>-x@</code>, <code>-y</code>, <code>-z</code>. La question « fichier existant » répond <b>[O]ui, [N]on, [T]ous, [J]amais, [R]enommer, [Q]uitter</b>.

Le format :
<ul>
	<li><b>Écriture RAR 5.0</b> : signature, en-tête principal (solide, verrouillée), en-têtes de fichier (heure Unix, attributs, CRC32), service CMT pour le commentaire, fin d'archive. <b>Compression</b> <code>-m1</code> à <code>-m5</code> : LZ77 à chaînes de hachage plus ou moins longues selon le niveau, évaluation paresseuse à partir de <code>-m3</code>, quatre distances précédentes, codage de Huffman canonique par blocs (tables de 306, 64, 16 et 44 codes, elles-mêmes codées par une table de 20 symboles). Dictionnaire de 128 Ko à <b>4 Mo</b> (<code>-md</code>, ajusté à la taille des fichiers) ; un fichier qui ne se compresse pas est stocké. Les programmes (.EXE, .DLL, .SYS, .COM...) passent par le <b>filtre E8E9</b> du format (adresses des CALL/JMP x86). <code>-m0</code> stocke.</li>
	<li><b>Archives solides</b> (<code>-s</code>, <code>-s&lt;N&gt;</code> groupes de N fichiers, <code>-se</code> par extension) : un seul dictionnaire pour le groupe, fichiers triés par extension, fichiers stockés (<code>-ms</code>) et répertoires en fin de groupe comme le fait RAR. Supprimer ou remplacer un fichier d'un groupe solide recompresse les fichiers qui le suivent.</li>
	<li><b>Chiffrement</b> : AES-256 (CBC) avec clé tirée du mot de passe par PBKDF2-HMAC-SHA256 (32 768 tours, sel aléatoire), contrôle du mot de passe ; <code>-p</code> chiffre les données, <code>-hp</code> aussi les en-têtes (la liste demande alors le mot de passe). <code>-htb</code> remplace le CRC32 par l'empreinte BLAKE2sp.</li>
	<li><b>Lecture RAR 5.0</b> : tout le décompresseur, y compris les tables reprises d'un bloc à l'autre, les archives solides, les filtres DELTA, E8, E8E9 et ARM et le grand dictionnaire de RAR 7 (fenêtre de 64 Mo au plus) ; heures FILETIME ou Unix, attributs Windows ou Unix, liens reconnus (non recréés à l'extraction).</li>
	<li><b>RAR 4.x</b> : liste, test et extraction des fichiers stockés (<code>-m0</code>) ; <code>-ma4</code> écrit une archive RAR 4.x stockée. Les fichiers compressés au format RAR 2.9/4.x ne sont pas décompressés (« Méthode de compression RAR 2.9 non prise en charge »), et les noms Unicode d'une archive RAR 4.x sont lus dans leur forme OEM.</li>
	<li><b>Auto-extractible</b> (<code>s</code>, <code>-sfx</code>) : le module est <code>DEFAULT.SFX</code> à côté de RAR.EXE ou, à défaut, une copie de RAR.EXE ; lancé sous un autre nom que RAR.EXE, le programme extrait l'archive qu'il porte dans le répertoire courant. RAR et UnRAR lisent l'archive dans le .EXE (7-Zip voit d'abord le programme PE compressé d'OS2-Zero).</li>
	<li><b>Non pris en charge</b> (message clair, code 7 ou 1, jamais de fausse réussite) : enregistrement de réparation Reed-Solomon (<code>rr</code>, <code>-rr</code>), volumes de reconstruction (<code>rv</code>, <code>rc</code>), volumes (<code>-v</code> ; un fichier réparti sur plusieurs volumes est signalé), chiffrement des archives RAR 4.x, <code>-oi</code>.</li>
</ul>

Sous OS2PC, <code>FindFirst</code> ne garde qu'une recherche à la fois : le parcours des sous-répertoires (<code>-r</code>) lit chaque répertoire en entier avant d'y descendre. Les chaînes affichées sont en page de code 850 ; les noms sont enregistrés en UTF-8 avec <code>/</code>, comme le fait RAR.

<img width="640" height="480" alt="OS2-Zero : RAR -? | MORE dans une fenêtre OS/2, première page de l'aide (commandes)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/RAR_AIDE.png" />

<img width="640" height="480" alt="OS2-Zero : troisième page de l'aide de RAR (options -ep à -o)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/RAR_OPTIONS.png" />

<img width="640" height="480" alt="OS2-Zero : RAR a -s -m5 -hpsecret crée une archive solide aux en-têtes chiffrés sur D:" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/RAR_AJOUT.png" />

<img width="640" height="480" alt="OS2-Zero : RAR v -psecret liste l'archive solide chiffrée (tailles, taux, CRC32)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/RAR_LISTE.png" />

<img width="640" height="480" alt="OS2-Zero : RAR t -psecret teste une archive chiffrée faite par le vrai RAR sous Linux" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/RAR_TEST.png" />

<img width="640" height="480" alt="OS2-Zero : RAR x extrait l'archive chiffrée dans D:\SORTIE, puis DIR" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/RAR_EXTRAIRE.png" />

Essais faits :
<ul>
	<li><b>Sous Linux</b> (Free Pascal, avec RAR 7.00, UnRAR 7.0.7 et 7-Zip 23.01) : archives écrites par RAR.PAS en <code>-m0</code> à <code>-m5</code>, <code>-s</code>, <code>-p</code>, <code>-hp</code>, <code>-htb</code>, avec commentaire, <code>-ma4</code>, puis après <code>d</code>, <code>rn</code>, <code>u</code>, <code>c</code>, <code>k</code> et suppression dans un groupe solide : <code>7z t</code> « Everything is Ok » et <code>unrar t</code> « All OK » pour chacune ; un mauvais mot de passe est refusé par UnRAR. Archives du vrai RAR (<code>-m1</code> à <code>-m5</code>, <code>-s</code>, <code>-p</code>, <code>-hp</code>, <code>-htb</code>, <code>-md32m</code>, <code>-md64m</code> solide, <code>-md256m</code>, fichier WAV et BMP (filtre DELTA), programme (filtre E8E9)) : <code>RAR t</code> « Tout est correct » et <code>RAR x</code> donne des fichiers identiques (<code>diff -r</code>) sur 24 Mo de données. Archives d'essai publiques de libarchive : RAR 5 stockée et solide, RAR 4 stockée (avec sous-bloc, auto-extractible) lues ; les fichiers RAR 4 compressés et multivolumes sont signalés. Code de sortie 11 sur un mauvais mot de passe, 3 sur des données endommagées, 6 sur une archive absente, 4 sur une archive verrouillée ; 300 archives abîmées au hasard testées sans plantage ni boucle.</li>
	<li><b>Dans OS2-Zero</b> (QEMU, console série et fenêtre OS/2) : <code>l</code>, <code>v</code>, <code>t</code> et <code>x</code> sur des archives du vrai RAR (normale, solide, <code>-p</code>, <code>-hp</code>), sur une archive RAR 4 et sur une archive faite par RAR.PAS sous Linux ; <code>a</code> (<code>-m0</code>, <code>-m1</code>, <code>-m5</code>, <code>-s</code>, <code>-hp</code>, <code>-htb</code>, <code>-ma4</code>, <code>-p</code>, <code>-r</code> sur tout le CD), <code>e</code>, <code>p</code>, <code>i=</code>, <code>d</code>, <code>rn</code>, <code>c</code>, <code>cw</code>, <code>k</code> (puis <code>u</code> refusé, code 4), <code>-o-</code>, <code>-x</code>, <code>s</code> puis lancement du .EXE auto-extractible ; fichiers extraits comparés par COMP aux originaux. Sept archives écrites dans OS2-Zero, ramenées sous Linux, passent <code>7z t</code> et <code>unrar t</code> ; l'auto-extractible passe <code>unrar t</code>. <code>HELP</code> de CMD.EXE montre RAR.</li>
	<li><b>Taux</b> : sur 281 Ko d'essai (texte, binaire aléatoire, programme), 107 089 octets contre 91 850 pour RAR 7.00 <code>-m3</code> ; sur 24 Mo (programmes et 400 textes), 4 969 037 octets contre 4 690 382 (<code>-m3 -md4m</code>), et en solide 3 330 035 contre 2 948 604.</li>
</ul>

<b>Référence des commandes.</b> La page « RAR » est ajoutée aux commandes externes de <code>VIEW CMDREF</code> ; <code>HELP</code> de CMD.EXE liste RAR (« Créer, lire et extraire des archives RAR (format RAR 5.0) »).

## Tubes de CMD.EXE (A | B | C)


Le tube <code>|</code> de CMD.EXE envoie la sortie d'une commande à <b>n'importe quel programme</b>, plus seulement à MORE : <code>DIR | SORT</code>, <code>TYPE LISEZMOI.TXT | FIND "OS/2"</code>, <code>DIR *.PAS | WC -l</code>, et les chaînes de plusieurs commandes (<code>DIR | SORT | FIND "EXE" | WC</code>).
<ul>
	<li><b>CMD.EXE</b> : la sortie de la commande de gauche va dans un fichier temporaire (<code>COMMAND.TMP</code>, puis <code>COMMAND2.TMP</code> pour la commande suivante d'une chaîne ; dans le dossier de <code>TEMP</code> ou <code>TMP</code> s'ils sont définis, sinon à la racine de C:) ; la commande de droite reçoit ce fichier comme <b>entrée standard</b>, puis il est effacé. Les commandes internes, les programmes, les fichiers de commandes (<code>TYPE T.TXT | LOT.CMD</code>) et les redirections (<code>TYPE T.TXT | SORT &gt; TRIE.TXT</code>) se combinent ; MORE reste une commande interne qui affiche le fichier page par page.</li>
	<li><b>Noyau</b> : <code>SetStdHandle(-10, fichier)</code> redirige l'entrée standard d'un processus, et les processus qu'il lance en héritent (comme la sortie par <code>SetStdHandle(-11)</code>). <code>ReadFile</code> sur l'entrée standard lit alors ce fichier <b>ligne par ligne</b>, comme le clavier : une lecture rend au plus une ligne, saut de ligne compris, et 0 octet à la fin. DosRead (handle 0), le runtime d'OS2PC et les programmes LX passent par là. <code>SetFilePointer</code> et <code>GetFileSize</code> sur l'entrée standard s'appliquent au fichier redirigé.</li>
	<li><b>OS2PC</b> : <code>Eof(Input)</code> (et <code>Eof</code> sans paramètre) n'attend plus une lecture vide : quand l'entrée standard est un fichier, il compare la position à la taille. <code>While Not Eof do ReadLn(S)</code> ne lit donc pas de ligne vide de trop (SORT, FIND).</li>
	<li><b>Clavier</b> : sans tube, SORT, FIND ou WC lisent le clavier ; <b>Ctrl+Z</b> puis Entrée en début de ligne termine la saisie (0 octet lu, fin de fichier), comme sous OS/2.</li>
	<li>WC lit l'entrée standard par DosRead (blocs) et compte exactement les octets du tube ; une ligne vide tapée à l'invite ne fait plus rien (elle affichait « Programme introuvable »).</li>
	<li><b>SORT</b> trie aussi l'entrée standard avec ses options : <code>DIR | SORT /R</code> (ordre inverse), <code>DIR *.EXE | SORT /+40</code> (à partir de la colonne 40) ; avant, une option seule lui faisait attendre un nom de fichier et il n'écrivait rien.</li>
	<li><b>Tas du noyau</b> : <code>HeapAlloc</code> (GetMem des programmes) réserve un octet de plus. Une chaîne d'OS2PC finit par un NUL après ses caractères, et l'idiome <code>GetMem(P, Length(S) + 1); P^ := S</code> de Turbo Pascal (SORT, FIND...) écrivait un octet au-delà du bloc ; quand la longueur plus un tombait sur un multiple de 16, ce NUL écrasait l'en-tête du bloc suivant et le reste du tas était perdu : <code>DIR *.EXE | SORT | WC -l</code> donnait 0, l'unité C: se retrouvait pleine et les programmes suivants ne se chargeaient plus (erreur 8). Essayé dans QEMU : <code>DIR *.EXE | SORT | WC -l</code> = 272, <code>DIR *.EXE | SORT | FIND "HORLOGE"</code>, <code>TYPE CONFIG.SYS | SORT /R | FIND "SET"</code>, <code>SORT CONFIG.SYS &gt; B.TXT</code> (602 octets), l'espace libre de C: reste le même.</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : tubes de CMD.EXE dans une fenêtre OS/2 (TYPE | SORT, TYPE | SORT | FIND, DIR | WC, DIR | SORT | FIND | WC)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CMD_TUBES.png" />

Essais faits dans OS2-Zero (QEMU, console série et fenêtre OS/2) : <code>TYPE T3.TXT | SORT</code> (4 lignes triées, sans ligne vide), <code>TYPE T3.TXT | FIND "an"</code>, <code>TYPE T3.TXT | SORT | FIND "e"</code>, <code>TYPE T3.TXT | WC</code> (4 lignes, 4 mots, 32 octets, comme le fichier), <code>DIR | SORT | FIND "TXT" | WC -l</code>, <code>TYPE T3.TXT | SORT | MORE</code>, <code>TYPE T3.TXT | SORT &gt; S.TXT</code>, tube dans un fichier de commandes et vers un fichier de commandes ; aucun <code>COMMAND*.TMP</code> ne reste ; SORT au clavier terminé par Ctrl+Z.

## Redirection d'entrée de CMD.EXE (&lt; fichier)


CMD.EXE accepte la <b>redirection d'entrée</b> <code>&lt;</code> : la commande lit son entrée standard dans un fichier au lieu du clavier, comme sous OS/2.
<ul>
	<li><code>SORT &lt; A.TXT</code>, <code>FIND "mot" &lt; A.TXT</code>, <code>WC -l &lt; A.TXT</code>, <code>MORE &lt; A.TXT</code> (MORE interne, page par page), et aussi sans espace (<code>SORT&lt;A.TXT</code>).</li>
	<li>Avec <code>&gt;</code> et <code>&gt;&gt;</code>, dans un ordre ou dans l'autre : <code>SORT &lt; A.TXT &gt; B.TXT</code>, <code>SORT /R &gt; B.TXT &lt; A.TXT</code>.</li>
	<li>Avec un tube : <code>SORT &lt; A.TXT | FIND "o"</code> ; dans <code>A | B &lt; F</code>, le fichier <code>F</code> remplace le tube pour B, comme sous OS/2.</li>
	<li>Le fichier de l'utilisateur n'est jamais effacé (seuls les fichiers temporaires des tubes le sont). S'il n'existe pas, CMD affiche « Fichier introuvable » et ne lance pas la commande. <code>&lt; NUL</code> donne une entrée vide, <code>&lt; CON</code> le clavier ; un nom qui contient des espaces s'écrit entre guillemets. Un <code>&lt;</code> entre guillemets (<code>FIND "a&lt;b"</code>) n'est pas une redirection.</li>
	<li>Même mécanisme que les tubes : CMD ouvre le fichier et le donne comme entrée standard (<code>SetStdHandle(-10)</code> du noyau), dont héritent les programmes lancés, qui le lisent ligne par ligne.</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : redirection d'entrée de CMD.EXE dans une fenêtre OS/2 (SORT &lt; F.TXT, SORT /R &lt; F.TXT &gt; G.TXT, FIND &lt;, WC -l &lt;, SORT &lt; F.TXT | FIND, fichier introuvable)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CMD_ENTREE.png" />

Essais faits dans OS2-Zero (QEMU, console série et fenêtre OS/2) : <code>SORT &lt; F.TXT</code>, <code>SORT&lt;F.TXT</code>, <code>SORT &lt; F.TXT &gt; G.TXT</code>, <code>SORT /R &gt; H.TXT &lt; F.TXT</code>, <code>FIND "de terre" &lt; F.TXT</code>, <code>WC -l &lt; F.TXT</code> (3), <code>SORT &lt; F.TXT | FIND "o"</code>, <code>TYPE H.TXT | SORT &lt; F.TXT</code>, <code>SORT &lt; ABSENT.TXT</code> (Fichier introuvable), <code>SORT &lt; NUL</code>, <code>MORE &lt; F.TXT</code>, <code>FIND "a&lt;b" &lt; X.TXT</code> et <code>FIND " &lt; " &lt; X.TXT | WC -l</code> (le <code>&lt;</code> entre guillemets est cherché), <code>ECHO a&lt;b&gt;&gt; F.TXT</code> (« Fichier introuvable : b » à l'écran, F.TXT inchangé) ; F.TXT reste intact et aucun <code>COMMAND*.TMP</code> ne reste ; les tubes donnent toujours les mêmes résultats (<code>DIR *.EXE | SORT | WC -l</code> = 272).

## Bash (BASH.PAS)


<b>Bash</b> (<code>BASH.EXE</code>) est l'interpréteur de commandes <code>bash</code> d'Unix pour OS2-Zero (compatible avec bash 5.2 : <code>BASH_VERSION</code>, syntaxe, commandes internes). C'est le portage de <code>/bin/sh</code> du dépôt <b>LINUX-0</b> (<code>KERNEL32/USR/SH.PAS</code>, en mode bash), qui remplaçait lui-même le petit <code>BASH.PAS</code> de Linux-0 ; les appels système de Linux-0 (<code>fork</code>, <code>pipe</code>, <code>dup2</code>, <code>execve</code>, <code>waitpid</code>) sont remplacés par une couche sur le noyau d'OS2-Zero (<code>CreateProcessA</code>, <code>SetStdHandle</code>, <code>WaitForSingleObject</code>, <code>GetExitCodeProcess</code>, fichiers temporaires). Un seul fichier source, compilé par OS2PC.
<ul>
	<li><b>Bureau</b> : deux objets à la fin du dossier <b>Système OS2-Zero</b>, affichés si <code>C:\BASH.EXE</code> existe : <b>Bash plein écran</b> (session plein écran nommée « Bash ») et <b>Bash en fenêtre</b> (fenêtre de Presentation Manager « Bash »). On le lance aussi depuis CMD.EXE : <code>BASH</code>, <code>BASH -c "commande"</code>, <code>BASH script.sh arguments</code>, <code>BASH --login</code>, <code>BASH --version</code>, <code>BASH /?</code> ; <code>exit</code> quitte et rend le code de sortie à CMD.EXE (<code>ERRORLEVEL</code>).</li>
	<li><b>Langage</b> : variables, paramètres <code>$1 $# $@ $? $! $$</code>, tableaux indexés et associatifs (<code>declare -A</code>), <code>declare -n</code>, développements <code>${v:-x} ${v#p} ${v//a/b} ${v^^} ${#v} ${v:1:3}</code>, accolades <code>{1..5}</code>, <code>$(( ))</code> et <code>(( ))</code>, <code>$( )</code> et <code>` `</code>, fonctions avec <code>local</code>, <code>if</code>, <code>while</code>, <code>until</code>, <code>for</code>, <code>for (( ; ; ))</code>, <code>case</code> (avec <code>;&amp;</code> et <code>;;&amp;</code>), <code>select</code>, <code>[[ ]]</code> avec <code>=~</code> et <code>BASH_REMATCH</code>, <code>test</code>, jokers, alias, <code>set -e -u -x</code>, <code>trap ... EXIT</code>, <code>PIPESTATUS</code>, et 60 commandes internes (<code>echo printf read mapfile declare export getopts pushd popd type command history jobs wait kill help</code>...).</li>
	<li><b>Tubes et redirections</b> : <code>|</code>, <code>&lt; &gt; &gt;&gt; 2&gt; 2&gt;&amp;1 &amp;&gt;</code>, <code>exec 3&gt;&amp;1</code>, documents <code>&lt;&lt;FIN</code> et <code>&lt;&lt;&lt; "texte"</code>, substitutions <code>&lt;( )</code> et <code>&gt;( )</code>, sous-interpréteurs <code>( )</code> qui n'ont pas d'effet sur l'interpréteur (variables, répertoire, <code>exit</code>). <code>/dev/null</code> est <code>NUL</code>. Un programme seul suivi de <code>&amp;</code> est lancé sans attendre (<code>jobs</code>, <code>wait</code>, <code>$!</code>).</li>
	<li><b>Programmes d'OS2-Zero</b> : cherchés dans le répertoire courant puis dans <code>PATH</code> (séparé par <code>;</code>), avec les extensions <code>.EXE .COM .CMD .BAT .SH</code> ; <code>DIR</code>, <code>COPY</code>, <code>DEL</code>, <code>MD</code>... et les fichiers <code>.CMD</code> passent par CMD.EXE (<code>COMSPEC</code>) ; un script <code>.SH</code>, sans extension ou commençant par <code>#!/bin/sh</code> ou <code>#!/bin/bash</code> est lu par BASH lui-même. Chemins avec <code>/</code> ou <code>\</code>, <code>cd D:/</code>, lignes CR LF (le CR est retiré à la lecture, ajouté à l'écriture).</li>
	<li><b>Éditeur de ligne</b> (plein écran, fenêtre et console COM1) : invite <code>[bash C:\]$ </code> (<code>PS1</code> avec <code>\w \u \h \t \d</code>...), flèches, Origine, Fin, Suppr, Ctrl+A, Ctrl+E, Ctrl+K, Ctrl+U, Ctrl+W, Ctrl+L, Échap (efface la ligne), Ctrl+flèches (mot par mot), Haut et Bas (historique, gardé dans <code>HOME\BASHHIST.TXT</code>), Tab (complète les noms de fichiers et de commandes ; deux fois : la liste), Ctrl+C (abandonne la ligne), Ctrl+D (quitte sur une ligne vide). Une longue ligne passe à la ligne suivante de l'écran et se corrige sur plusieurs lignes.</li>
	<li><b>Démarrage</b> : <code>C:\PROFILE.SH</code> puis <code>HOME\PROFILE.SH</code> (avec <code>--login</code>), puis <code>HOME\BASHRC.SH</code> et <code>$ENV</code> (interpréteur interactif) ; <code>HOME</code> vaut <code>C:\</code> par défaut ; <code>BASH_VERSION</code> = 5.2.0(1)-release, <code>OSTYPE</code> = os2, <code>SHLVL</code>. Messages en français (et dans les langues de <code>LANGUAGE</code>).</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : les objets Bash plein écran et Bash en fenêtre du dossier Système OS2-Zero" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BASH_DOSSIER.png" />

<img width="720" height="400" alt="OS2-Zero : Bash plein écran (tableau trié par un tube, fonction, $(( )), [[ =~ ]], tableau associatif, complétion par Tab, historique)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BASH_PLEINECRAN.png" />

<img width="640" height="480" alt="OS2-Zero : Bash en fenêtre (tube vers une boucle while read, fonction, case, printf, [[ -f ]])" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BASH_FENETRE.png" />

Limites : OS2-Zero n'a ni <code>fork</code> ni signaux ; les commandes d'un tube s'exécutent l'une après l'autre (la sortie de chacune passe par un fichier temporaire), un sous-interpréteur est une copie de l'état de BASH, restaurée ensuite ; <code>&amp;</code> ne met en arrière-plan qu'un programme seul (une commande interne, une fonction, un tube ou une liste s'exécutent au premier plan) ; Ctrl+C n'interrompt pas un programme lancé ; la ligne de commande d'un programme fait au plus 255 caractères ; la sortie d'erreur d'un programme d'OS2-Zero ne se redirige pas dans Bash (le noyau le permet depuis la demande 302, <code>SetStdHandle(-12)</code>, mais Bash ne s'en sert pas encore ; CMD.EXE le fait : <code>2&gt;</code>, <code>2&gt;&amp;1</code>) ; l'environnement d'OS2-Zero est commun à tout le système et ses noms sont en majuscules : <code>export</code> y écrit la variable et BASH remet en sortant l'environnement qu'il a trouvé ; <code>set -e</code> n'arrête pas l'interpréteur interactif (comme dans Linux-0). Les outils d'Unix (<code>cat</code>, <code>ls</code>, <code>head</code>, <code>tr</code>, <code>diff</code>, <code>env</code>, <code>sleep</code>...) sont maintenant des commandes internes de Bash (voir [Commandes Linux intégrées à Bash](#commandes-linux-intégrées-à-bash-portées-de-linux-0)) ; les programmes d'OS/2 du même nom se lancent en majuscules (<code>SORT</code>, <code>DIR</code>, <code>FIND</code>, <code>GREP</code>...). Dans une fenêtre, les 80 colonnes sont visibles (cellules de 7 points sur un écran de 640 points, voir plus bas).

Essais faits dans OS2-Zero (QEMU, console série COM1, plein écran et fenêtre) : les tests de Linux-0 (<code>KERNEL32/TESTS/U/bash</code>) <code>b01_arith</code> et <code>b02_arrays</code> donnent exactement le résultat attendu ; <code>b03_expand</code>, <code>b04_cond</code>, <code>b05_control</code> et <code>b06_misc</code> aussi, sauf les lignes qui demandent <code>cat</code>, <code>head</code>, <code>tr</code>, <code>diff</code>, <code>env</code>, <code>sleep</code>, <code>/etc/passwd</code>, <code>/tmp</code> ou <code>~root</code>, absents d'OS2-Zero au moment de ces essais (ils sont maintenant intégrés à Bash, voir plus bas). Un script propre à OS2-Zero : <code>sort &lt; F2.TXT</code>, <code>sort &lt; F2.TXT | find "e" | wc -l</code>, <code>n=$(wc -l &lt; F1.TXT)</code>, <code>while read -r a b ... done &lt; F1.TXT</code>, un tube vers une fonction, <code>( x=2; cd C:/ )</code> sans effet sur l'interpréteur, <code>$(exit 7)</code>, <code>( exit 3 )</code>, <code>exit</code> dans une fonction d'un sous-interpréteur, <code>&lt;&lt;FIN</code>, <code>&lt;&lt;&lt;</code>, <code>&lt;(sort F2.TXT)</code>, <code>&gt;(fonction)</code>, <code>2&gt;/dev/null</code>, <code>command -v sort</code> (<code>C:\SORT.EXE</code>), <code>PIPESTATUS</code> (<code>1 0 1</code>), <code>mkdir</code> et <code>rmdir</code> par CMD.EXE, <code>D:/*.TXT</code>, <code>[[ -f ... &amp;&amp; -d C:/ ]]</code>, <code>dir &gt; LISTE.TXT</code>, <code>del</code> ; un fichier <code>.CMD</code> avec paramètre ; <code>./S.SH a b</code> et <code>bash S.SH x</code> (code de sortie 9) ; <code>sort G.TXT &gt; H.TXT &amp;</code> puis <code>jobs</code> et <code>wait $!</code> ; <code>bash -c "..."</code> (<code>SHLVL</code> 2, code de sortie 6) ; <code>export</code> vu par un BASH fils et retiré de l'environnement après <code>exit</code> ; <code>read -p</code> et <code>sort</code> au clavier (Ctrl+Z puis Entrée) ; <code>exit 4</code>. Au clavier, en plein écran et en fenêtre : correction d'une ligne (flèches, Origine, Fin, Suppr, Ctrl+A/E/K/U/W/L, Échap), longue ligne de deux lignes rappelée par l'historique puis corrigée au début, Haut et Bas, Tab (un candidat, puis la liste de <code>BAS</code> : <code>BASEBALL.EXE BASH.EXE</code>), <code>exit</code> qui ferme la session ou la fenêtre et rend la main au bureau ; ensuite « Fenêtre OS/2 » s'ouvre toujours. Ctrl+flèches fonctionne en fenêtre et en plein écran (voir plus bas : <code>ReadKey</code> rend les codes du BIOS).

<b>Nouveau (presse-papiers).</b> Commandes internes <code>xclip</code> (<code>commande | xclip</code>, <code>xclip fichier</code>, <code>xclip -o</code>) et <code>xsel</code> (<code>-i</code>, <code>-o</code>, <code>-c</code>) : elles copient vers le presse-papiers du système et en collent, c'est-à-dire celui de Presentation Manager et de l'hôte VirtualBox (les LF deviennent CR LF à la copie, et l'inverse au collage). Dans Bash plein écran, Maj+Inser colle et Ctrl+Inser marque un rectangle de l'écran ; dans Bash en fenêtre, Maj+Inser et Ctrl+Inser passent par la fenêtre. Voir [Presse-papiers du système](Compatibilité-et-virtualisation#presse-papiers-du-système--plein-écran-fenêtre-os2-bash-bloc-notes).

<b>Nouveau (Référence des commandes).</b> La partie « Commandes de Bash » de la Référence des commandes (<code>VIEW CMDREF</code>) décrit, une page par commande, les 60 commandes internes et les 172 commandes Linux intégrées ; voir la section <a href="#commandes-prompt-qbasic-setver-share-subst-threads-timeslice-trace-tracebuf-tracefmt-trapdump-undelete-unpack-view-vmdisk-et-xdfcopy">VIEW</a> plus haut.

<b>Corrigé.</b> <code>umask -S</code> inversait les droits r et x : <code>umask 012; umask -S</code> donnait <code>g=wx</code> au lieu de <code>g=rw</code> (le bit 4 de chaque chiffre octal est r, le bit 1 est x). Le titre de la liste des commandes Linux dans <code>help</code> affichait « r¶le » au lieu de « rôle ». Essai (QEMU, console COM1) : <code>umask 012</code> → <code>u=rwx,g=rw,o=rx</code>, <code>umask 022</code> → <code>u=rwx,g=rx,o=rx</code>, <code>umask 0777</code> → <code>u=,g=,o=</code> ; <code>help</code> montre « help nom : rôle ». Bash compte <b>172</b> commandes Linux (<code>eqn</code> et <code>geqn</code> ont chacune leur entrée), et non 171 comme l'écrivaient les pages.

<b>Nouveau (programmes Linux, demande 230).</b> Bash exécute les programmes Linux liés statiquement (fichiers ELF, sans extension) : <code>./ASM68 TEST.ASM</code>, ou <code>ASM68 TEST.ASM</code> s'il est dans le <code>PATH</code> ; voir <a href="#programmes-linux-elf-dans-cmdexe-et-bash-nouveau-demande-230">Programmes Linux (ELF) dans CMD.EXE et Bash</a>.

<b>Nouveau (programmes macOS, demande 240).</b> Bash exécute aussi les programmes macOS (Mach-O 64 bits x86-64 ou arm64, fichiers universels) : il les reconnaît à leur signature (<code>CFh FAh EDh FEh</code>, <code>CAh FEh BAh BEh</code>) et découpe leurs arguments comme ceux d'un programme Linux ; voir <a href="#programmes-macos-mach-o-dans-cmdexe-et-bash-nouveau-demande-240">Programmes macOS (Mach-O) dans CMD.EXE et Bash</a>.

<b>Corrigé (demande 252) : <code>cat</code> écrit les octets tels quels.</b> Toute la sortie de Bash change une fin de ligne LF en CR LF, pour l'écran d'OS/2. <code>cat</code> faisait de même dans un fichier ou un tube : <code>cat unix.txt &gt; copie.txt</code> donnait un fichier plus gros que l'original, et un comptage d'octets (<code>cat f | wc -c</code>) était faux. Quand sa sortie n'est pas la console (redirection ou tube), <code>cat</code> écrit maintenant exactement les octets lus, comme sous Linux ; avec une option (<code>-n</code>, <code>-E</code>...), les lignes finissent par LF. À l'écran rien ne change. Essayé dans OS2-Zero (QEMU, console série) : un fichier de 14 octets à fins de ligne LF, copié par <code>cat lf.txt &gt; d:/c1.txt</code>, fait toujours 14 octets (<code>wc -c</code>) ; <code>cat -n lf.txt | od -c</code> montre des <code>\n</code> seuls.

<b>Corrigé (demande 307) : nano et les éditeurs ne redessinent plus tout l'écran.</b> À chaque touche, même un simple déplacement du curseur, nano, pico, emacs et vi redessinaient les 25 lignes de l'écran (<code>DrawEditor</code> et <code>ViDraw</code> : pour chaque ligne <code>GotoXY</code>, <code>ClrEol</code>, puis le texte) : environ 2 100 octets et au moins trois appels à la console par ligne, à chaque touche, et un écran qui clignote. Les quatre éditeurs dessinent maintenant dans un <b>écran fantôme</b> (module <code>Ec*</code> de BASH.PAS : <code>EcGoto</code>, <code>EcW</code>, <code>EcClrEol</code>, <code>EcColor</code>... remplacent <code>GotoXY</code>, <code>Write</code>, <code>ClrEol</code>, <code>TextColor</code>...). Le dessin complet d'une touche ne fait que mettre à jour deux tableaux de 80 × 25 cellules (caractère et couleur) ; avant de lire la touche suivante, <code>EcFlush</code> compare l'écran voulu à l'écran affiché et n'envoie que les cellules qui ont changé, une écriture par groupe de même couleur (une fin de ligne d'espaces passe par <code>FillConsoleOutputCharacter</code>, que le noyau traduit en <code>ESC[K</code> sur un terminal). Résultat : un déplacement du curseur ne fait que placer le curseur (et récrire la barre d'état si elle change), une frappe ne récrit que la fin de la ligne touchée, un défilement d'une page récrit les lignes, sans effacer l'écran d'abord. L'écran n'est effacé qu'à l'ouverture, à la sortie, après l'aide et les questions, et avec <b>Ctrl+L</b> (nouveau dans les quatre éditeurs : redessine tout). L'écran obtenu est le même qu'avant, au point près : captures de l'ancien et du nouveau nano, vi et emacs comparées pixel par pixel dans QEMU, en plein écran (720 × 400) et dans Bash en fenêtre (640 × 480) ; seul le curseur clignotant diffère. Sur la console série (et donc dans un terminal SSH, qui passe par le même chemin du noyau), la sortie, rejouée dans un émulateur de terminal VT100, donne exactement le texte du fichier ; l'ancienne laissait des restes de lignes plus longues (« brunnnnnnnn ») après certains défilements.

<b>Nouveau (demande 307) : touches lues dans l'entrée standard.</b> Quand l'entrée standard est redirigée, les éditeurs y lisent leurs touches (un octet par touche, <code>#0</code> suivi du code pour les touches étendues), puis reviennent au clavier à la fin du fichier : <code>nano fichier &lt; touches</code> rejoue une session d'édition (c'est ainsi qu'ont été faites les mesures ci-dessous). Nouvelle variable <code>EPOCHREALTIME</code> (bash 5) : secondes depuis 1970 avec six décimales (précision du noyau : 10 ms).

<b>Corrigé (demande 307) : <code>[</code> lisait le répertoire courant, <code>$((0x1F))</code>.</b> Le mot <code>[</code> de <code>[ $i -lt 10 ]</code> était pris pour un motif de fichiers (<code>[...]</code>) : chaque test lisait tout le répertoire courant (13 ms par tour de boucle sur le CD). Un <code>[</code> n'est maintenant un joker que si un <code>]</code> le ferme dans le même mot, comme dans bash. Dans <code>$(( ))</code>, les chiffres hexadécimaux en majuscules (<code>0x1F</code>, <code>0XFF</code>) et ceux des bases 11 à 36 (<code>16#Ab</code>, <code>36#Zz</code>) donnaient « erreur de syntaxe » ; ils valent maintenant 31, 255, 171 et 1295 (en base 37 à 64, les majuscules restent distinctes des minuscules : <code>64#Zz</code> = 3939).

<b>Optimisé (demande 307) : registres d'OS2PC.</b> BASH.PAS est compilé avec <code>{$OPTIMIZATION REGVAR,PEEPHOLE}</code> (voir <a href="Construction#os2pc--optimiseur-optimization-regvar-et-directive-register-nouveau">Construction</a>) : 127 routines gardent leurs variables de boucle dans ESI, EDI et EBX (écran fantôme, <code>FdWrite</code>, analyse des commandes, expressions régulières, compression...), et <code>PeekB</code>, <code>PokeB</code>, <code>PeekL</code>, <code>PokeL</code>, <code>MoveMem</code>, <code>EcSetAttr</code> et <code>EcGoReal</code> reçoivent leurs paramètres dans les registres (<code>Register</code>). BASH.EXE passe de 3 232 768 à 2 838 528 octets (−12 %). Un relevé de l'adresse d'exécution (moniteur de QEMU) a montré où passait le temps de l'interpréteur ; quatre défauts de rapidité y ont été corrigés, à résultat identique :
<ul>
	<li><code>FindVar</code> comparait le nom à chaque variable de la table : une antémémoire (empreinte du nom → indice, vérifiée à chaque emploi) trouve la variable du premier coup ;</li>
	<li>un sous-interpréteur (<code>$( )</code>, <code>( )</code>, tube) copiait toute la table des variables jusqu'à la plus haute place jamais occupée (328 octets par place, même les places libérées par un grand tableau effacé), et les tables entières des fonctions et des alias (17 Ko) : seules les variables, fonctions et alias utilisés sont maintenant gardés ;</li>
	<li><code>read</code>, <code>while read</code> et toutes les commandes qui lisent par lignes (grep, sort, sed, awk, wc -l, head, cut, l'ouverture d'un fichier dans un éditeur...) faisaient un appel <code>ReadFile</code> au noyau par octet : dans un fichier ordinaire, la ligne est lue par blocs de 512 octets et la position du fichier est ramenée juste après la fin de la ligne (<code>{ read a; cat; } &lt; f</code> continue au bon endroit) ; console et tubes restent lus octet par octet ;</li>
	<li><code>ArrClear</code> (appelé à chaque commande pour <code>PIPESTATUS</code>) formait une chaîne temporaire pour chaque variable de la table.</li>
</ul>

Mesures (QEMU <code>-icount shift=1</code>, temps de l'invité déterministe, console série COM1 ; fichier de 3 000 lignes, 198 003 octets ; durée de l'éditeur, ouverture et sortie comprises, et octets envoyés au terminal) :
<table>
	<tr><th>Essai (100 touches)</th><th>Avant</th><th>Après</th></tr>
	<tr><td>nano : ouvrir et quitter</td><td>0,74 s</td><td>0,07 s</td></tr>
	<tr><td>nano : 100 déplacements du curseur</td><td>1,12 s, 211 966 octets</td><td>0,10 s, 2 118 octets</td></tr>
	<tr><td>nano : 100 caractères tapés</td><td>1,05 s, 208 869 octets</td><td>0,16 s, 29 410 octets</td></tr>
	<tr><td>nano : 50 pages (Page suiv.)</td><td>0,93 s, 107 413 octets</td><td>0,18 s, 74 699 octets</td></tr>
	<tr><td>pico : déplacements / frappes / pages</td><td>1,04 / 1,04 / 0,89 s</td><td>0,10 / 0,15 / 0,17 s</td></tr>
	<tr><td>emacs : déplacements / frappes / pages</td><td>1,08 / 1,05 / 0,90 s</td><td>0,11 / 0,15 / 0,17 s</td></tr>
	<tr><td>vi : déplacements / frappes / pages</td><td>0,99 / 1,02 / 0,96 s</td><td>0,12 / 0,14 / 0,22 s</td></tr>
</table>

Dans Bash en fenêtre et en plein écran (temps réel, même session, ancien BASH.EXE lancé par <code>BASHA.EXE -c</code>), 100 déplacements dans nano passent d'environ 0,9 s à 0,06 s et 100 frappes d'environ 1 s à 0,15 à 0,18 s ; plein écran : nano 370 / 960 / 1 020 / 700 ms → 50 / 60 / 180 / 290 ms (ouvrir-quitter / déplacements / frappes / pages), vi 380 / 860 / 920 / 650 → 60 / 70 / 170 / 320 ms.

<img width="640" height="480" alt="OS2-Zero : Bash en fenêtre, mesures des quatre éditeurs avant et après la demande 307 (ms pour 100 touches)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BASH_EDITEURS307.png" />

<img width="640" height="480" alt="OS2-Zero : nano dans Bash en fenêtre après 30 déplacements et une frappe : même écran qu'avant, sans effacement" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BASH_NANO307.png" />

Scripts (même banc, dix essais) :
<table>
	<tr><th>Essai</th><th>Avant</th><th>Après, sans REGVAR</th><th>Après</th></tr>
	<tr><td>while avec <code>[ ]</code>, 2 000 tours</td><td>26,31 s</td><td>0,48 s</td><td>0,44 s</td></tr>
	<tr><td>for arithmétique, 10 000 tours</td><td>1,41 s</td><td>0,86 s</td><td>0,74 s</td></tr>
	<tr><td>chaînes (<code>${v//a/b}</code>, <code>${v^^}</code>, <code>${v:1:3}</code>)</td><td>1,35 s</td><td>0,87 s</td><td>0,78 s</td></tr>
	<tr><td>tableau de 1 000 éléments</td><td>2,22 s</td><td>1,11 s</td><td>1,04 s</td></tr>
	<tr><td>300 appels de fonction dans <code>$( )</code></td><td>2,15 s</td><td>1,03 s</td><td>1,01 s</td></tr>
	<tr><td>grep, wc, sort sur 3 000 lignes</td><td>1,90 s</td><td>0,56 s</td><td>0,51 s</td></tr>
	<tr><td>sed, awk, tr, uniq</td><td>2,75 s</td><td>0,89 s</td><td>0,74 s</td></tr>
	<tr><td>jokers et case</td><td>0,57 s</td><td>0,43 s</td><td>0,41 s</td></tr>
	<tr><td>echo vers un fichier</td><td>0,94 s</td><td>0,79 s</td><td>0,73 s</td></tr>
	<tr><td>while read sur 3 000 lignes</td><td>2,01 s</td><td>1,20 s</td><td>1,15 s</td></tr>
	<tr><td><b>Total</b></td><td><b>41,61 s</b></td><td><b>8,22 s</b></td><td><b>7,55 s</b></td></tr>
</table>

La directive seule (colonnes 3 et 4) apporte −8 % sur les scripts et −10 à −25 % sur les éditeurs ; le reste vient des corrections ci-dessus. Les sorties sont identiques avant et après (deux scripts d'essai : lecture par lignes, jokers, tableaux, <code>local</code>, <code>PIPESTATUS</code>, sous-interpréteurs, alias), sauf les lignes <code>$((0x1F))</code>, qui affichent maintenant leur valeur. Limites : les routines les plus appelées de l'interpréteur (<code>FindVar</code>, <code>ArrClear</code>, <code>SysReadLine</code>) ne reçoivent pas de registre, car leurs comparaisons et copies de chaînes occupent déjà ESI et EDI ; <code>Register</code> n'a pas d'effet sur une routine qui reçoit une <code>Const</code> chaîne (OS2PC le refuse en silence pour les agrégats, voir Construction). Non vérifié : un vrai client SSH (la sortie vers SSH passe par le même code du noyau que la console série, vérifiée).

## Commandes Linux intégrées à Bash (portées de LINUX-0)

<b>Nouveau.</b> Bash contient maintenant <b>172 commandes de Linux</b>, portées des programmes du dépôt <b>LINUX-0</b> de l'auteur (un fichier <code>NOM.PAS</code> par commande) et incluses <b>dans le même fichier source</b> <code>BASH.PAS</code> : ce sont des commandes internes, cherchées après les fonctions et les commandes internes de bash et avant les programmes de <code>PATH</code>. Raison : plusieurs commandes de Linux ont le nom d'une commande d'OS/2 qui n'a pas le même sens (<code>format</code>, <code>sort</code>, <code>more</code>, <code>date</code>, <code>tree</code>, <code>free</code>, <code>which</code>...) ; dans Bash, le nom écrit exactement en minuscules est la commande de Linux, et le même nom écrit autrement (<code>FORMAT</code>, <code>SORT</code>, <code>FORMAT.COM</code>, <code>C:\SORT.EXE</code>) lance le programme d'OS/2.
<ul>
	<li><code>help</code> liste les commandes internes, <code>help nom</code> en donne la description ; la plupart des commandes ont aussi leur aide en français (<code>nom --help</code>).</li>
	<li><code>enable -n nom</code> retire une commande intégrée (le programme de <code>PATH</code> est alors lancé), <code>enable nom</code> la remet, <code>enable -a</code> les liste ; <code>type nom</code> dit si le nom est une primitive ou un programme.</li>
	<li>Elles lisent et écrivent les descripteurs du bash : tubes (<code>ls -l | sort -k5 -n | head -3</code>), redirections (<code>&lt;</code>, <code>&gt;</code>, <code>&gt;&gt;</code>, <code>2&gt;</code>), <code>$( )</code> ; le code de sortie va dans <code>$?</code> ; Ctrl+C interrompt une commande longue (<code>yes</code>, <code>tail -f</code>, <code>sleep</code>...).</li>
	<li>Le texte écrit passe en fins de ligne CR LF (celles d'OS/2) ; les données binaires (<code>base64 -d</code>, <code>gzip</code>, <code>zcat</code>, <code>dd</code>, convertisseurs d'images...) sont écrites telles quelles.</li>
	<li><code>python</code> lance le vrai Python 3 (<code>PYTHON3.EXE</code>, Developer Kit) quand il est installé, et sinon le petit interpréteur de LINUX-0 (<code>python --mini</code> force ce dernier).</li>
</ul>

<img width="720" height="400" alt="Commandes Linux de Bash : sort, cut, uniq, cal, uname, bc, md5sum, ls -l, type" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BASH_LINUX.png" />

<i>Bash en plein écran dans OS2-Zero : un tube <code>sort | cut | uniq -c | sort -rn</code>, <code>cal 12 2026</code>, <code>uname</code>, <code>bc</code>, <code>md5sum</code>, <code>ls -l</code> ; <code>type ls</code> montre une primitive du shell, <code>type SORT</code> le programme d'OS/2.</i>

<img width="720" height="400" alt="L'éditeur vi intégré à Bash" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BASH_VI.png" />

<img width="720" height="400" alt="L'éditeur nano intégré à Bash" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BASH_NANO.png" />

<i>Les éditeurs plein écran <code>vi</code> et <code>nano</code>, eux aussi intégrés à Bash.</i>

<table>
	<tr><th>Commande</th><th>Rôle</th></tr>
	<tr><td colspan="2"><b>Cadre</b></td></tr>
	<tr><td><b>basename</b></td><td>Nom du fichier sans le répertoire et, si on le donne, sans le suffixe : <code>basename chemin [suffixe]</code>.</td></tr>
	<tr><td><b>yes</b></td><td>Répète une ligne (ses arguments, <code>y</code> par défaut) jusqu'à Ctrl+C ; vers un fichier ou un tube, il s'arrête après 10 000 lignes (les étages d'un tube s'exécutent l'un après l'autre).</td></tr>
	<tr><td><b>xclip</b></td><td>Presse-papiers du système : <code>commande | xclip</code> ou <code>xclip fichier</code> copient, <code>xclip -o</code> colle (voir plus haut).</td></tr>
	<tr><td><b>xsel</b></td><td>Presse-papiers du système : <code>-i</code> copier, <code>-o</code> coller, <code>-c</code> vider.</td></tr>
	<tr><td colspan="2"><b>Texte</b></td></tr>
	<tr><td><b>cat</b></td><td>Affiche et concatène des fichiers (<code>cat [options] [fichier...]</code>, <code>-</code> ou rien : entrée standard ; jokers <code>*</code> et <code>?</code> acceptés). Sans option, copie brute (lignes de toute longueur, fichiers binaires). Options : <code>-n</code>, <code>-b</code> (numéros de ligne), <code>-s</code> (lignes blanches répétées), <code>-E</code> (<code>$</code> en fin de ligne), <code>-T</code> (<code>^I</code>), <code>-v</code>, <code>-A</code>, <code>-e</code>, <code>-t</code>, et les ajouts de LINUX-0 <code>--hex</code>, <code>--html</code>, <code>--c</code>, <code>--pascal</code>, <code>--upper</code>, <code>--lower</code>, <code>--trim</code>, <code>--uniq</code>.</td></tr>
	<tr><td><b>head</b></td><td>Affiche le début d'un ou de plusieurs fichiers (10 lignes par défaut) : <code>-n N</code>, <code>-N</code>, <code>--lines=N</code>, <code>-c N</code> / <code>--bytes=N</code> (octets), <code>-q</code>, <code>-v</code> ; en-tête <code>==&gt; nom &lt;==</code> quand il y a plusieurs fichiers ; entrée standard sans fichier.</td></tr>
	<tr><td><b>tail</b></td><td>Affiche la fin d'un fichier ou de l'entrée standard (10 lignes par défaut) : <code>-n N</code>, <code>-N</code>, <code>-c N</code>, <code>--lines=</code>, <code>--bytes=</code>, <code>+N</code> (à partir de la ligne ou de l'octet N), <code>-q</code>, <code>-v</code>, <code>-f</code> (surveille la fin du fichier jusqu'à Ctrl+C).</td></tr>
	<tr><td><b>tac</b></td><td>Affiche les lignes d'un ou de plusieurs fichiers (ou de l'entrée standard) de la dernière à la première ; <code>-b</code> / <code>--before</code> place le séparateur avant la ligne.</td></tr>
	<tr><td><b>rev</b></td><td>Inverse les caractères de chaque ligne d'un fichier ou de l'entrée standard (<code>rev [fichier]</code>) ; les lignes peuvent être de toute longueur, les fins de ligne CR LF sont gardées.</td></tr>
	<tr><td><b>nl</b></td><td>Numérote les lignes : <code>-v N</code> (premier numéro), <code>-i N</code> (pas), <code>-w N</code> (largeur), <code>-n ln|rn|rz</code> (format), <code>-s SEP</code> (séparateur), <code>-b a|t|n</code> (toutes les lignes, les lignes non vides, aucune ; <code>a</code> par défaut comme dans LINUX-0).</td></tr>
	<tr><td><b>cut</b></td><td>Extrait des parties de chaque ligne : <code>-b LISTE</code> (octets), <code>-c LISTE</code> (caractères), <code>-f LISTE</code> (champs) avec <code>-d CAR</code> (tabulation par défaut) et <code>-s</code> ; une liste s'écrit <code>N</code>, <code>N-M</code>, <code>N-</code>, <code>-M</code> séparés par des virgules ; plusieurs fichiers ou entrée standard.</td></tr>
	<tr><td><b>paste</b></td><td>Fusionne les lignes de plusieurs fichiers côte à côte (séparées par une tabulation) ; <code>-s</code> met les lignes de chaque fichier sur une seule ligne ; <code>-d LISTE</code> / <code>--delimiters=</code> (séparateurs utilisés à tour de rôle, <code>\t</code>, <code>\n</code>, <code>\\</code>, <code>\0</code>) ; <code>-</code> : entrée standard.</td></tr>
	<tr><td><b>join</b></td><td>Joint les lignes de deux fichiers triés qui ont la même clé : <code>-1 N</code>, <code>-2 N</code>, <code>-j N</code> (champ de jointure), <code>-t CAR</code>, <code>-i</code> (casse ignorée), <code>-a 1|2</code> (lignes sans correspondance en plus), <code>-v 1|2</code> (seulement celles-là), <code>-e CHAINE</code>, <code>-o 0,1.2,2.3...</code> ; avertit si un fichier n'est pas trié.</td></tr>
	<tr><td><b>comm</b></td><td>Compare deux fichiers triés : colonne 1 les lignes seulement dans le premier, colonne 2 seulement dans le second, colonne 3 les lignes communes (colonnes séparées par des tabulations) ; <code>-1</code>, <code>-2</code>, <code>-3</code> (et <code>-12</code>...) cachent des colonnes ; <code>-</code> : entrée standard.</td></tr>
	<tr><td><b>uniq</b></td><td>Enlève les lignes répétées consécutives : <code>-c</code> (nombre de répétitions), <code>-d</code> (lignes répétées seulement), <code>-u</code> (lignes uniques seulement), <code>-i</code> (casse ignorée) ; <code>uniq [entrée [sortie]]</code>.</td></tr>
	<tr><td><b>sort</b></td><td>Trie les lignes de un ou plusieurs fichiers ou de l'entrée standard : <code>-r</code> (ordre inverse), <code>-n</code> (numérique), <code>-f</code> (casse ignorée), <code>-u</code> (une fois les lignes égales), <code>-t CAR</code> et <code>-k N[,M]</code> (clé sur des champs), <code>-o sortie</code> (le fichier de sortie peut être l'entrée). <code>SORT</code> en majuscules lance toujours SORT.EXE d'OS/2.</td></tr>
	<tr><td><b>tr</b></td><td>Remplace, comprime ou supprime des caractères de l'entrée standard : <code>tr SET1 SET2</code>, <code>-d</code> (supprimer), <code>-s</code> (comprimer les répétitions), <code>-c</code> (complément de SET1), <code>-t</code> (tronquer SET1) ; ensembles : intervalles <code>a-z</code>, <code>\n \t \\ \NNN</code>, <code>[:alnum:]</code>, <code>[:alpha:]</code>, <code>[:digit:]</code>, <code>[:lower:]</code>, <code>[:upper:]</code>, <code>[:space:]</code>, <code>[:punct:]</code>... et <code>c*</code> (répétition).</td></tr>
	<tr><td><b>expand</b></td><td>Remplace les tabulations par des espaces jusqu'au prochain arrêt de tabulation : <code>-t N</code> / <code>--tabs=N</code> (8 par défaut), <code>-i</code> / <code>--initial</code> (seulement en début de ligne), <code>--firstonly</code>, <code>--eol</code> (enlève les blancs de fin de ligne).</td></tr>
	<tr><td><b>unexpand</b></td><td>Remplace par des tabulations les suites d'espaces qui mènent à un arrêt de tabulation : <code>unexpand [source [destination]]</code>, <code>-t N</code> / <code>--tabs=N</code>, <code>--first-only</code> (seulement en début de ligne), <code>-a</code> (partout, par défaut comme dans LINUX-0).</td></tr>
	<tr><td><b>fold</b></td><td>Coupe les lignes plus longues que la largeur : <code>-w N</code> / <code>--width=N</code> / <code>-N</code> (80 par défaut), <code>-b</code> (compte les octets), <code>-s</code> (coupe après le dernier blanc).</td></tr>
	<tr><td><b>fmt</b></td><td>Reformate les paragraphes (séparés par une ligne vide) sur une largeur donnée : <code>-w N</code> / <code>--width=N</code> / <code>-N</code> (75 par défaut, 250 au plus) ; garde le retrait de la première ligne ; <code>-u</code> accepté (un seul espace entre les mots).</td></tr>
	<tr><td><b>column</b></td><td>Affiche un fichier CSV (ou l'entrée standard) en colonnes alignées ; les guillemets des champs sont enlevés et <code>.CSV</code> est ajouté à un nom sans extension ; <code>-s CARS</code> (séparateurs, virgule par défaut), <code>-t</code> sans <code>-s</code> : champs séparés par des blancs (comme <code>column -t</code> de Linux).</td></tr>
	<tr><td><b>seq</b></td><td>Affiche une suite d'entiers : <code>seq DERNIER</code>, <code>seq PREMIER DERNIER</code>, <code>seq PREMIER PAS DERNIER</code> (pas négatif permis) ; <code>-w</code> (même largeur, zéros en tête), <code>-s SEP</code>, <code>-f FORMAT</code> (<code>%d</code>, <code>%5d</code>, <code>%05d</code>, <code>%c</code>) ; Ctrl+C l'arrête.</td></tr>
	<tr><td><b>factor</b></td><td>Décompose en facteurs premiers les entiers donnés (0 à 2147483647), ou ceux lus sur l'entrée standard : <code>factor 360</code> → <code>360: 2 2 2 3 3 5</code>.</td></tr>
	<tr><td><b>expr</b></td><td>Évalue une expression dont chaque élément est un argument : <code>| &amp; = != &lt; &lt;= &gt; &gt;= + - * / %</code> et parenthèses, plus <code>length CHAINE</code>, <code>substr CHAINE POS LONG</code>, <code>index CHAINE CARS</code> ; code de retour 0 (résultat non nul), 1 (nul ou vide), 2 (erreur). Protéger <code>*</code>, <code>(</code>, <code>)</code>, <code>&lt;</code>, <code>&gt;</code> par des guillemets.</td></tr>
	<tr><td><b>tee</b></td><td>Copie l'entrée standard vers la sortie standard et vers un ou plusieurs fichiers (<code>-a</code> : ajout à la fin).</td></tr>
	<tr><td><b>wc</b></td><td>Compte les lignes, les mots et les octets (les trois sans option) d'un ou de plusieurs fichiers (jokers acceptés, ligne <code>total</code>) ou de l'entrée standard : <code>-l</code>, <code>-w</code>, <code>-c</code>, <code>-m</code> / <code>-C</code> (caractères), <code>-L</code> (plus longue ligne). <code>WC</code> en majuscules lance WC.EXE d'OS/2.</td></tr>
	<tr><td><b>pr</b></td><td>Met en pages un ou plusieurs fichiers pour l'impression (pages de 66 lignes avec en-tête date, nom et numéro de page) : <code>-l N</code>, <code>-h TITRE</code>, <code>-t</code> (sans en-tête), <code>-n</code> (numéros de ligne), <code>-d</code> (double interligne), <code>-o N</code> (marge) ; pour imprimer : <code>pr fichier &gt; /dev/lp0</code>.</td></tr>
	<tr><td colspan="2"><b>Encodage, sommes de contrôle et comparaison</b></td></tr>
	<tr><td><b>split</b></td><td>Découpe un fichier texte en morceaux de N lignes : <code>split N fichier [préfixe]</code> ou <code>split -l N fichier [préfixe]</code> (aussi <code>-N</code>). Les morceaux se nomment <code>préfixe.001</code>, <code>préfixe.002</code>... (<code>FILESPLT</code> par défaut) ; <code>-</code> lit l'entrée standard.</td></tr>
	<tr><td><b>csplit</b></td><td>Découpe un fichier aux numéros de lignes donnés : <code>csplit [--prefix=xx] fichier ligne...</code> ; crée <code>xx00</code>, <code>xx01</code>... et affiche la taille de chaque morceau ; <code>-</code> : entrée standard.</td></tr>
	<tr><td><b>dsplit</b></td><td>Découpe un fichier binaire en morceaux numérotés : <code>dsplit [-q] [-size N] fichier [base]</code> (1 440 000 octets par défaut, morceaux <code>base000</code>, <code>base001</code>..., base <code>x</code> par défaut) ; refuse d'écraser un morceau existant.</td></tr>
	<tr><td><b>look</b></td><td>Affiche les lignes qui commencent par un texte (espaces de tête ignorés) : <code>look [-f|--ignore-case] texte fichier</code> ; code de retour 1 si rien n'est trouvé.</td></tr>
	<tr><td><b>strings</b></td><td>Chaînes affichables d'un fichier binaire : <code>strings [-N | -n N] [-o] [--print-file-name] [--output-separator=S] [fichier...]</code> (longueur minimale 4, <code>-o</code> : déplacement en octal ; sans fichier : entrée standard).</td></tr>
	<tr><td><b>sum</b></td><td>Somme de contrôle BSD (16 bits) et nombre de blocs de 1 Ko de chaque fichier : <code>sum [fichier...]</code> (sans fichier : entrée standard).</td></tr>
	<tr><td><b>cksum</b></td><td>CRC-32 (celui de ZIP, en hexadécimal) et nombre d'octets de chaque fichier : <code>cksum [fichier...]</code> (sans fichier : entrée standard).</td></tr>
	<tr><td><b>md5sum</b></td><td>Calcule ou vérifie des sommes MD5 : <code>md5sum [-b] [fichier...]</code>, <code>md5sum -c liste</code> (<code>--check</code>, <code>-v</code> détaillé), <code>md5sum -s chaîne</code> (<code>--string=</code>) ; sans fichier : entrée standard.</td></tr>
	<tr><td><b>base64</b></td><td>Encode en base64 (lignes de 76 caractères) ou décode (<code>-d</code>, <code>--decode</code>, résultat binaire exact) : <code>base64 [-d] [fichier...]</code> ; sans fichier : entrée standard.</td></tr>
	<tr><td><b>uuencode</b></td><td>Encode un fichier binaire au format UUE : <code>uuencode source [destination]</code> ; sans destination, écrit <code>NOM.UUE</code> à côté de la source, <code>-</code> : sortie standard ; refuse d'écraser une destination nommée qui existe.</td></tr>
	<tr><td><b>uudecode</b></td><td>Décode un fichier UUE : <code>uudecode [source [destination]]</code> ; le nom vient de la ligne <code>begin</code> si la destination n'est pas donnée ; source absente ou <code>-</code> : entrée standard.</td></tr>
	<tr><td><b>od</b></td><td>Vidage d'un fichier : <code>od [-b|-c|-d|-o|-x] [fichier]</code> (octets en octal par défaut, <code>-c</code> caractères avec échappements <code>\n</code>, <code>\t</code>..., <code>-d</code>/<code>-o</code> mots de 16 bits en décimal/octal, <code>-x</code> hexadécimal) ; déplacement en hexadécimal ; sans fichier : entrée standard.</td></tr>
	<tr><td><b>hd</b></td><td>Vidage hexadécimal et ASCII, 16 octets par ligne : <code>hd [fichier] [-s déplacement] [/AZTECC86]</code> (<code>/AZTECC86</code> : présentation compacte d'Aztec C86) ; sans fichier : entrée standard.</td></tr>
	<tr><td><b>hexdump</b></td><td>Vidage hexadécimal et ASCII (comme <code>hexdump -C</code>) : <code>hexdump [fichier] [-s déplacement]</code> ; sans fichier : entrée standard.</td></tr>
	<tr><td><b>dos2unix</b></td><td>Convertit les fins de ligne DOS (CR LF) en fins Unix (LF) sur place : <code>dos2unix [-a -b -e -f -o -p -v] [fichier...]</code> (mêmes options que <code>fromdos</code>) ; sans fichier : filtre de l'entrée vers la sortie standard.</td></tr>
	<tr><td><b>fromdos</b></td><td>Fins de ligne DOS vers Unix sur place (<code>-u</code> : Unix vers DOS) : <code>fromdos [options] [fichier...]</code> ; <code>-a</code> réécrit toujours, <code>-b</code> garde l'original en <code>.BAK</code>, <code>-e</code> s'arrête à la première erreur, <code>-f</code> traite les fichiers en lecture seule, <code>-o</code> sans sauvegarde, <code>-p</code> garde la date et l'heure, <code>-v</code> détaillé ; sans fichier : filtre.</td></tr>
	<tr><td><b>todos</b></td><td>Fins de ligne Unix (LF) vers DOS (CR LF) sur place (<code>-d</code> : sens inverse) : <code>todos [options] [fichier...]</code>, mêmes options que <code>fromdos</code> ; sans fichier : filtre.</td></tr>
	<tr><td><b>iconv</b></td><td>Convertit un texte d'un jeu de caractères à un autre : <code>iconv [-f format] [source] [-o destination] [-t format]</code> (aussi <code>--from-code=</code>, <code>--to-code=</code>, <code>-l</code> liste) ; formats 437, 850 (défaut), 8859_1, 8859_2, 8859_5, 8859_16, ANSI (Windows-1252), ASCII, ATARIST, UTF-8 et UTF-16 (destination seulement) ; noms acceptés aussi sous la forme CP850, IBM437, ISO-8859-1, LATIN1, UTF8... ; un caractère absent du format destination devient <code>?</code>.</td></tr>
	<tr><td><b>gettext</b></td><td>Affiche la traduction d'un message tirée d'un fichier <code>.PO</code> : <code>gettext [fichier.PO | --domain=fichier | -d fichier] msgid</code> ; sans domaine, la variable <code>TEXTDOMAIN</code> ; le fichier est cherché aussi dans <code>TEXTDOMAINDIR</code> (avec ou sans <code>.PO</code>) ; sans traduction, affiche le msgid.</td></tr>
	<tr><td><b>diff</b></td><td>Compare des fichiers ligne par ligne : <code>diff [options] fichier1 fichier2</code> ; formats normal, unifié (<code>-u</code>, <code>-U N</code>), contexte (<code>-c</code>, <code>-C N</code>), script ed (<code>-e</code>, <code>-f</code>), RCS (<code>-n</code>), côte à côte (<code>-y</code>, <code>-W N</code>), formats programmables (<code>--line-format=</code>, <code>--old-line-format=</code>, <code>--changed-group-format=</code>...) ; <code>-q</code>, <code>-s</code>, <code>-i</code>, <code>-w</code>, <code>-b</code>, <code>-B</code>, <code>-Z</code>, <code>--strip-trailing-cr</code>, <code>-N</code>, <code>-L</code>, <code>--color</code> ; deux répertoires : fichiers communs comparés, <code>-r</code> récursif ; code de retour 0, 1 ou 2.</td></tr>
	<tr><td><b>sdiff</b></td><td>Affiche deux fichiers côte à côte (30 colonnes chacun), ligne à ligne : <code>sdiff fichier1 fichier2</code> ; marques <code>|</code> lignes différentes, <code>&lt;</code> et <code>&gt;</code> lignes seulement dans l'un des fichiers ; code de retour 1 s'ils diffèrent.</td></tr>
	<tr><td><b>bdiff</b></td><td>Compare de grands fichiers texte par blocs de lignes (sortie au format de <code>diff</code>) : <code>bdiff fichier1 fichier2 [n] [-s]</code> (n de 1 à 64 lignes par bloc, <code>-s</code> sans diagnostics) ; code de retour 1 s'ils diffèrent.</td></tr>
	<tr><td><b>cmp</b></td><td>Compare deux fichiers octet par octet : <code>cmp [-b] [-i SAUT1[:SAUT2]] [-l] [-n LIMITE] [-s] fichier1 fichier2</code> (aussi <code>--print-bytes</code>, <code>--ignore-initial=</code>, <code>--verbose</code>, <code>--bytes=</code>, <code>--quiet</code>) ; <code>-</code> : entrée standard ; code de retour 0 identiques, 1 différents, 2 erreur.</td></tr>
	<tr><td><b>dircmp</b></td><td>Compare les fichiers de deux répertoires (sans récursion, octet par octet) : <code>dircmp [-d] [-s] [-w largeur] répertoire1 répertoire2</code> ; marques <code>=</code> identiques, <code>!</code> différents, <code>&lt;</code> seulement dans le premier, <code>&gt;</code> seulement dans le second.</td></tr>
	<tr><td><b>merge</b></td><td>Fusion à trois fichiers comme <code>merge</code> de RCS : <code>merge [-A -E -e -p -q] [-L étiquette]... fichier1 fichier2 fichier3</code> incorpore dans fichier1 les changements qui mènent de fichier2 à fichier3 (<code>-p</code> : résultat sur la sortie standard) ; conflits entre <code>&lt;&lt;&lt;&lt;&lt;&lt;&lt;</code>, <code>=======</code>, <code>&gt;&gt;&gt;&gt;&gt;&gt;&gt;</code> ; code de retour 0, 1 (conflits) ou 2.</td></tr>
	<tr><td colspan="2"><b>Fichiers, répertoires et système</b></td></tr>
	<tr><td><b>ls</b></td><td>contenu des répertoires : <code>ls [-a] [-A] [-l] [-h] [-R] [-d] [-F] [-m] [-1] [-r] [-t] [-S] [fichier...]</code> ; colonnes sur l'écran, une par ligne dans un tube ; -l format long (attributs, utilisateur, taille, date), -h tailles lisibles, -R récursif, motifs * et ?</td></tr>
	<tr><td><b>cp</b></td><td>copier des fichiers et des répertoires : <code>cp [-r] [-f] [-i] [-n] [-p] [-v] [-a] source... destination</code> ; -r copie récursive, -p garde la date, -i demande avant d'écraser, -n n'écrase pas, -v compte rendu</td></tr>
	<tr><td><b>mv</b></td><td>déplacer ou renommer des fichiers : <code>mv [-f] [-i] [-n] [-v] source... destination</code> ; d'une unité à l'autre, un fichier est copié puis effacé</td></tr>
	<tr><td><b>rm</b></td><td>supprimer des fichiers ou des répertoires : <code>rm [-r] [-f] [-i] [-v] [-d] fichier...</code> ; -r récursif, -d répertoire vide, -i demande confirmation</td></tr>
	<tr><td><b>rmdir</b></td><td>supprimer des répertoires vides : <code>rmdir [-p] [-v] [--ignore-fail-on-non-empty] répertoire...</code></td></tr>
	<tr><td><b>mkdirhier</b></td><td>créer un répertoire et ses parents : <code>mkdirhier chemin...</code> (comme <code>mkdir -p</code>)</td></tr>
	<tr><td><b>touch</b></td><td>créer un fichier vide ou changer sa date : <code>touch [-c] [-t AAAAMMJJhhmm[ss]] fichier...</code> ; -c ne crée pas</td></tr>
	<tr><td><b>stat</b></td><td>informations sur des fichiers (taille, blocs, type, attributs, date) : <code>stat [-t] fichier...</code> ; -t sur une ligne</td></tr>
	<tr><td><b>chmod</b></td><td>changer les attributs des fichiers : <code>chmod mode fichier...</code> (<code>+r</code>, <code>-w</code>, <code>644</code>...) ou la forme d'origine <code>chmod fichier [+/-rsha]</code> ; -v, -c ; sans mode, affiche les attributs. Sous OS2-Zero, <code>+r</code> pose l'attribut lecture seule et <code>+w</code>/<code>644</code> l'enlève</td></tr>
	<tr><td><b>unlink</b></td><td>supprimer un fichier : <code>unlink fichier</code> (refuse un répertoire)</td></tr>
	<tr><td><b>du</b></td><td>espace occupé par des répertoires : <code>du [-s] [-a] [-c] [-b] [-h] [-d N] [répertoire...]</code> ; tailles en Ko, -b en octets, -h lisibles, -d profondeur</td></tr>
	<tr><td><b>df</b></td><td>espace libre des unités : <code>df [-h] [-k] [unité:...]</code> ; taille, utilisé, disponible et pourcentage des unités C: à Z:</td></tr>
	<tr><td><b>free</b></td><td>mémoire libre et utilisée (lue dans le noyau comme MEM) : <code>free [-b|-k|-m|-g] [--kilo|--mega|--giga] [-t]</code> ; <code>free unité:</code> donne l'espace d'une unité (style 4DOS)</td></tr>
	<tr><td><b>tree</b></td><td>arbre des répertoires : <code>tree [-f] [-a] [-A] [-L niveau] [répertoire]</code> ; -f avec les fichiers, -A traits ASCII</td></tr>
	<tr><td><b>which</b></td><td>localiser une commande : <code>which [-a] [-s] nom...</code> ; signale les alias, les fonctions et les commandes internes du bash, puis cherche dans le répertoire courant et PATH (.EXE, .COM, .CMD, .BAT, .SH)</td></tr>
	<tr><td><b>dirname</b></td><td>répertoire d'un chemin : <code>dirname [-z] chemin...</code> (<code>/a/b/c.txt</code> → <code>/a/b</code>, <code>fichier</code> → <code>.</code>)</td></tr>
	<tr><td><b>env</b></td><td>afficher les variables exportées (triées), ou lancer une commande dans un environnement modifié : <code>env [-p] [-0] [-i] [-u NOM] [NOM=valeur...] [commande [arguments]]</code> ; -p pause à chaque page ; l'environnement du bash est remis ensuite</td></tr>
	<tr><td><b>logname</b></td><td>nom de connexion (LOGNAME, sinon USER) : <code>logname</code></td></tr>
	<tr><td><b>id</b></td><td>identité de l'utilisateur et ses groupes : <code>id [-u|-g|-G] [-n] [utilisateur]</code> ; <code>uid=1000(os2) gid=1000(users) groups=1000(users)</code></td></tr>
	<tr><td><b>groups</b></td><td>groupes d'un utilisateur : <code>groups [utilisateur...]</code></td></tr>
	<tr><td><b>getent</b></td><td>entrées des bases d'administration : <code>getent [--output:csv|html|tsv|xml] base [clé]</code> ; passwd, group, hosts, shells (<code>%ETC%\nom</code>, sinon C:\ETC\nom, sinon base intégrée ; ETC vaut <code>C:\MPTN\ETC</code> sur un système installé et <code>D:\MPTN\ETC</code> sur le CD-ROM en direct depuis la demande 327 : <code>getent hosts</code> affiche le fichier HOSTS de TCPIP32)</td></tr>
	<tr><td><b>uname</b></td><td>informations sur le système : <code>uname [-asnrvmpo] [--version]</code> ; <code>OS2-Zero os2-zero 3.00 ... i686 i386 OS/2</code></td></tr>
	<tr><td><b>date</b></td><td>afficher ou régler la date et l'heure : <code>date [-u] [-d date] [-s date] [-n] [-t minutes-ouest] [-a ajustement] [+format]</code> ; formats strftime (%Y %m %d %H %M %S %a %b %j %s %V...), dates AAAA-MM-JJ, AAAAMMJJhhmm, @secondes</td></tr>
	<tr><td><b>cal</b></td><td>calendrier : <code>cal</code>, <code>cal mois année</code>, <code>cal année</code>, <code>cal -y</code>, et les formes d'origine <code>/yAAAA</code>, <code>mm</code>, <code>AAAA-mm</code></td></tr>
	<tr><td><b>gcal</b></td><td>calendrier julien ou grégorien avec notes : <code>gcal [-g|-j] [-m|-s] [-y année] [mois [année]] [%AAAA-MM-JJ] [@fichier-notes]</code> ; notes au format <code>AAAA-MM-JJ texte</code></td></tr>
	<tr><td><b>sleep</b></td><td>attendre : <code>sleep nombre[s|m|h|d]...</code> ; fractions (0.5) et durées additionnées ; Ctrl+C interrompt</td></tr>
	<tr><td><b>clear</b></td><td>effacer l'écran (séquence ANSI, aussi sur la console série) : <code>clear</code></td></tr>
	<tr><td><b>access</b></td><td>vérifier les droits sur un fichier : <code>access mode fichier</code> ; mode r (lecture), w (écriture, sans tronquer), x (exécutable), f (existence) ; code 0, 255 (refusé) ou 2</td></tr>
	<tr><td><b>mktemp</b></td><td>créer un fichier ou un répertoire temporaire : <code>mktemp [-d] [-u] [-q] [-p rép|--tmpdir=rép] [modèle]</code> ; modèle à X (défaut XXXXXXXX.TMP), répertoire TMPDIR, TMP, TEMP, sinon C:\TEMP</td></tr>
	<tr><td><b>fallocate</b></td><td>allouer une plage dans un fichier : <code>fallocate -l taille[K|M|G] [-o position] [-n] [-p] fichier</code> ; la plage est remplie de zéros, -p (punch-hole) met une plage existante à zéro</td></tr>
	<tr><td><b>getopt</b></td><td>analyser les options d'une ligne de commande pour un script : <code>getopt [-a] [-qQTu] [-o courtes] [-l longues] [-n nom] [-s sh|csh] -- paramètres</code> (ex. <code>set -- $(getopt -u -o vn: -- "$@")</code>)</td></tr>
	<tr><td><b>lastlog</b></td><td>dernière connexion des utilisateurs : <code>lastlog [-u utilisateur] [-f fichier]</code> ; fichier lastlog de Linux C:\VAR\LOG\LASTLOG, sinon « Jamais connecté »</td></tr>
	<tr><td><b>ac</b></td><td>statistiques du temps de connexion : <code>ac [-d] [-p] [-z] [-f fichier] [utilisateur]</code> ; lit un fichier wtmp de Linux (C:\VAR\LOG\WTMP par défaut), totaux en heures</td></tr>
	<tr><td><b>dircolors</b></td><td>réglages de couleurs LS_COLORS : <code>dircolors [-b|-c|-p] [fichier...]</code> ; <code>eval "$(dircolors)"</code>, -p affiche la base intégrée</td></tr>
	<tr><td><b>reboot</b></td><td>redémarrer l'ordinateur : <code>reboot [-w]</code> ; les fichiers sont écrits (DosShutdown) puis le noyau redémarre ; -w écrit seulement les fichiers</td></tr>
	<tr><td><b>halt</b></td><td>arrêter l'ordinateur : <code>halt [-p] [-r]</code> ; DosShutdown puis mise hors tension (ACPI) ou redémarrage (-r)</td></tr>
	<tr><td><b>zforce</b></td><td>ajouter l'extension .gz aux fichiers au format gzip qui ne l'ont pas : <code>zforce [fichier...]</code> (sans nom : le répertoire courant)</td></tr>
	<tr><td><b>lp</b></td><td>imprimer des fichiers : <code>lp [-d destination] [-n copies] [-s] [fichier...]</code> ; vers PRN par défaut, l'entrée standard sans fichier</td></tr>
	<tr><td><b>more</b></td><td>afficher un texte un écran à la fois : <code>more [fichier...]</code> ou <code>commande | more</code> ; Espace page, Entrée ligne, q quitter ; recopie simple sans terminal</td></tr>
	<tr><td><b>less</b></td><td>visualiser un texte en avant et en arrière : <code>less [--endoffile] [fichier]</code> ou <code>commande | less</code> ; Espace/PgDn, b/PgUp, j/k, flèches, g/G, Gauche/Droite, /motif et n (recherche), q</td></tr>
	<tr><td><b>crontab</b></td><td>installer, afficher, modifier ou supprimer une table cron : <code>crontab [-u utilisateur] [-c rép] fichier|-</code>, <code>crontab [-l|-r|-e] [-i]</code> ; lignes vérifiées (5 champs ou @daily...), tables dans CRONTAB_DIR ou C:\CRONTABS</td></tr>
	<tr><td><b>repeat</b></td><td>exécuter une commande plusieurs fois : <code>repeat nombre commande [arguments]</code> ; Ctrl+C arrête</td></tr>
	<tr><td colspan="2"><b>Compression et calcul</b></td></tr>
	<tr><td><b>ar</b></td><td>Crée, met à jour, liste et extrait des archives Unix <code>ar</code> : <code>ar r|q|m|t|x|p|d [v] archive [membre ...]</code> (ajout ou remplacement, ajout en fin, déplacement, table des membres, <code>tv</code> détaillé, extraction dans le répertoire courant, contenu vers la sortie standard, suppression).</td></tr>
	<tr><td><b>banner</b></td><td>Affiche un message en grandes lettres : <code>banner message [/CHAR:c] [/FONT:nom] [/FILE:fichier] [/OUTPUT:BASH|C|PASCAL]</code> (caractère de dessin, police, fichier de sortie, ou message rendu en code source).</td></tr>
	<tr><td><b>bc</b></td><td>Calculatrice en ligne de commande : <code>+ - * / % ^</code>, parenthèses, variables, <code>scale=</code>, <code>sqrt()</code> ; <code>-l</code> ajoute <code>s() c() a() l() e()</code> et met <code>scale</code> à 12 ; lit les fichiers donnés puis l'entrée standard (ex. <code>echo 2+3*4 | bc</code>). Dépassements et division par zéro signalés.</td></tr>
	<tr><td><b>bzip2</b></td><td>Compresse ou décompresse au format bzip2 : <code>bzip2 [-d|-z|-t] [-c] [-k] [-f] [-q] [-v] [-1..-9] fichier ...</code> ; sortie <code>.bz2</code>, <code>-c</code> vers la sortie standard (refusé vers le terminal sans <code>-f</code>), <code>-t</code> vérifie les CRC.</td></tr>
	<tr><td><b>compress</b></td><td>Compresse au format Unix <code>.Z</code> (LZW, 12 bits) : <code>compress [-c] [-f] [-v] fichier ...</code> ; le fichier n'est pas remplacé si la compression le grossirait.</td></tr>
	<tr><td><b>dc</b></td><td>Calculatrice en notation polonaise inverse sur grands entiers : <code>+ - * / % ~ ^</code>, <code>p n f c d r z</code>, registres <code>s l</code>, bases <code>i o</code>, <code>?</code> (lecture d'une ligne) ; lit les fichiers puis l'entrée standard (ex. <code>echo "2 100 ^ p" | dc</code>).</td></tr>
	<tr><td><b>format</b></td><td>Met en forme une chaîne à la manière de <code>printf</code> : <code>format chaine [argument ...]</code> avec <code>%s %d %i %u %x %X %o %c %%</code>, largeur, précision, <code>-</code> et <code>0</code>, échappements <code>\n \t \r \\</code>. N'a aucun rapport avec les disques : le programme OS/2 <code>FORMAT</code> (en majuscules) reste celui qui formate.</td></tr>
	<tr><td><b>gunzip</b></td><td>Décompresse des fichiers gzip : <code>gunzip [-c] [-f] [-l] [-t] [-n|-N] [-q] [-v] [-r] [-S suffixe] [fichier ...]</code> ; sans fichier, de l'entrée standard vers la sortie standard.</td></tr>
	<tr><td><b>gzexe</b></td><td>Compresse un exécutable en script auto-décompressant d'Unix (original gardé dans <code>nom~</code>) : <code>gzexe [-d] fichier ...</code> ; <code>-d</code> remet le fichier dans son état d'origine.</td></tr>
	<tr><td><b>gzip</b></td><td>Compresse ou décompresse au format gzip : <code>gzip [-c] [-d] [-f] [-l] [-t] [-n|-N] [-q] [-v] [-1..-9] [-S suffixe] [fichier ...]</code> ; <code>fichier.gz</code> remplace l'original ; sans fichier, filtre de l'entrée standard vers la sortie standard (refusé vers le terminal sans <code>-f</code>).</td></tr>
	<tr><td><b>htdigest</b></td><td>Gère un fichier de mots de passe « digest » d'Apache : <code>htdigest [-c] fichier domaine utilisateur</code> (mot de passe demandé deux fois, sans écho au clavier, ou lu de l'entrée standard).</td></tr>
	<tr><td><b>htpasswd</b></td><td>Gère un fichier <code>.htpasswd</code> d'Apache : <code>htpasswd [-c] [-n] [-b] [-D] [-m|-d|-s|-p] [fichier] utilisateur [mot de passe]</code> ; hachages MD5 <code>$apr1$</code>, crypt (DES), SHA-1 <code>{SHA}</code> ou texte clair.</td></tr>
	<tr><td><b>pcat</b></td><td>Compresse un fichier au format Unix <code>.Z</code> en gardant l'original : <code>pcat fichier</code> crée <code>fichier.Z</code> (supprimé si la compression ne réduit pas la taille).</td></tr>
	<tr><td><b>zcat</b></td><td>Décompresse des fichiers gzip vers la sortie standard : <code>zcat [-f] [fichier ...]</code> ; sans fichier, lit l'entrée standard.</td></tr>
	<tr><td colspan="2"><b>Recherche et éditeurs</b></td></tr>
	<tr><td><b>grep</b></td><td>recherche d'une expression régulière dans des fichiers ou l'entrée standard : <code>grep [-i] [-v] [-n] [-c] [-l] [-L] [-h] [-H] [-q] [-s] [-x] [-w] [-o] [-E] [-F] [-G] [-e motif]... motif [fichier...]</code> ; expressions de base (BRE : <code>\( \) \{m,n\} \+ \? \| \1</code>, classes <code>[[:digit:]]</code>, <code>\&lt; \&gt; \b</code>), -E étendues, -F chaînes littérales, -o seulement la partie trouvée ; code de sortie 0 trouvé, 1 rien, 2 erreur. En minuscules : la commande du bash ; GREP en majuscules reste le programme OS/2</td></tr>
	<tr><td><b>egrep</b></td><td>recherche d'expressions régulières étendues : <code>egrep [-b] [-c] [-h] [-i] [-l] [-L] [-n] [-q] [-s] [-v] [-w] [-x] [-e expr] [-f fichier] [-A n] [-B n] [-C n] [-n] expression [fichier...]</code> ; <code>| () [] [[:classe:]] . ^ $ * + ? {m,n}</code>, lignes de contexte</td></tr>
	<tr><td><b>fgrep</b></td><td>recherche de chaînes littérales (sans expression régulière) : <code>fgrep [-b] [-c] [-h] [-H] [-i] [-l] [-L] [-n] [-q] [-s] [-v] [-w] [-x] [-e chaîne] [-f fichier] [-A n] [-B n] [-C n] chaîne [fichier...]</code></td></tr>
	<tr><td><b>sed</b></td><td>éditeur de flux : <code>sed [-n] [-e script] [-f fichier] [-i[SUFFIXE]] [-E|-r] [-s] [-l N] [-u] [script] [fichier...]</code> ; adresses N, $, /re/[I], \cREc, premier~pas, A1,A2, A1,+N, ! ; blocs { } ; commandes s///[g p N I w], y, a i c, d D, p P, l, =, F, q Q, n N, g G h H x, z, r R w W, : b t T, # et #n ; -i modifie les fichiers sur place (copie de sûreté avec SUFFIXE), -s fichiers séparés</td></tr>
	<tr><td><b>awk</b></td><td>langage AWK de traitement de texte : <code>awk [-F fs] [-v var=valeur] ['programme' | -f fichier] [var=valeur | fichier...]</code> ; motifs BEGIN END expression /regex/ m1,m2 ; if while do for (;;) for (k in t) break continue next nextfile exit return delete getline print printf (avec &gt; &gt;&gt; |) ; fonctions définies par function ; tableaux associatifs, SUBSEP ; NR NF FNR FS OFS ORS RS FILENAME RSTART RLENGTH CONVFMT OFMT ENVIRON ARGC ARGV ; fonctions length substr index split sub gsub match sprintf tolower toupper int sqrt exp log sin cos atan2 rand srand system close fflush</td></tr>
	<tr><td><b>ed</b></td><td>éditeur de texte ligne par ligne : <code>ed [-p invite] [-s] [fichier]</code> ; adresses N . $ /texte/ , ; commandes a i c d p n l = s/ancien/nouveau/[g] w r e q Q ; les commandes se lisent sur l'entrée standard (utilisable dans un tube)</td></tr>
	<tr><td><b>red</b></td><td>éditeur ligne par ligne restreint (comme ed, sans l, limité aux fichiers du répertoire courant : noms sans / \ : * ?) : <code>red [-p invite] [-s] [fichier]</code></td></tr>
	<tr><td><b>ispell</b></td><td>vérification d'orthographe avec un petit lexique intégré (français, anglais si LANGUAGE=EN) : <code>ispell [-l] [-a] [-c] [-e] [-s] [-D] [-d dictionnaire] [-w caractères] [fichier...]</code> ; -l liste les mots inconnus, -a mode tube (* correct, &amp; inconnu), dictionnaire personnel en plus</td></tr>
	<tr><td><b>replace</b></td><td>remplace des chaînes dans des fichiers ou un flux : <code>replace [-s] [-v] de vers [de vers]... [-- fichier...]</code> ; sans fichier, filtre de l'entrée standard vers la sortie standard ; sortie binaire exacte</td></tr>
	<tr><td><b>vi</b></td><td>éditeur de texte plein écran modal : <code>vi [+ligne] [fichier]</code> ; mode normal h j k l (et flèches) 0 ^ $ w b G gg x X D dd yy p P J r ~ o O i I a A /motif ?motif n N, avec un nombre devant (3dd, 10G) ; mode insertion (Échap pour sortir, Retour arrière, Entrée) ; commandes <code>:w [fichier]</code> <code>:q</code> <code>:q!</code> <code>:wq</code> <code>:x</code> <code>:N</code> et ZZ</td></tr>
	<tr><td><b>nano</b></td><td>éditeur de texte plein écran simple : <code>nano [options] [[+LIGNE[,COLONNE]] fichier]...</code> ; ^G aide, ^O écrire, ^R insérer un fichier, ^W chercher, ^K couper, ^U coller, ^J justifier, ^C position, ^Y/^V pages, ^X quitter ; options -B (copie de sûreté), -C rép, -c, -E, -i, -k, -L, -O, -R (restreint), -T n, -t, -v, -x, -o rép...</td></tr>
	<tr><td><b>pico</b></td><td>éditeur de texte plein écran (le compositeur de Pine) : <code>pico [fichier]</code> ; ^G aide, ^O écrire, ^R lire, ^W chercher, ^K couper, ^U coller, ^X quitter</td></tr>
	<tr><td><b>emacs</b></td><td>éditeur de texte plein écran aux touches d'Emacs : <code>emacs [fichier]</code> ; C-x C-s enregistrer, C-x C-w enregistrer sous, C-x C-f ouvrir, C-x C-c quitter, C-s / C-r chercher, C-k couper la fin de ligne, C-y coller, C-a / C-e début et fin de ligne, C-f C-b C-n C-p, Échap aide</td></tr>
	<tr><td colspan="2"><b>Mise en page (famille troff)</b></td></tr>
	<tr><td><b>groff</b></td><td>Formateur de documents troff (<code>groff [options] [fichier...]</code>, <code>-</code> ou rien : entrée standard) : requêtes <code>.br .sp .bp .ne .fi .nf .ad .na .ce .in .ti .ll .pl .po .tl .lt .ds .as .nr .rr .rm .rn .de .am .ig .if .ie .el .so .mso .tm .ab .ex</code>, macros, chaînes et registres (expressions <code>+ - * / %</code> et comparaisons), échappements <code>\* \n \$ \w \( \[ \e \&amp;</code> (<code>\f \s \h \v</code>… reconnus et ignorés en sortie texte), paquetage <code>-man</code> intégré (<code>.TH .SH .SS .PP .LP .P .TP .RS .RE .B .I .BR</code>). Options : <code>-T ascii|utf8|latin1|ps|dvi</code>, <code>-Z</code> (sortie intermédiaire ditroff), <code>-a</code>, <code>-z</code>, <code>-m nom</code>, <code>-F</code>/<code>-M rép</code>, <code>-d cs</code>, <code>-r cn</code>, <code>-n num</code>, <code>-o liste</code>, <code>-V</code>, <code>-i</code>, <code>-v</code> ; <code>-e -p -R -s -t</code> acceptées (préprocesseurs non lancés : utiliser un tube, ex. <code>gsoelim f | gpic | groff</code>).</td></tr>
	<tr><td><b>nroff</b></td><td>Version simplifiée de LINUX-0 (<code>nroff [options] [fichier]</code>) : recopie le document et accepte les options <code>-e -i -q -m -n -o -r -s -T</code> ; lit l'entrée standard sans fichier (ajout d'OS2-Zero) ; code de retour 1 si le fichier est introuvable. Pour une mise en page réelle, utiliser <code>groff -Tascii</code>.</td></tr>
	<tr><td><b>eqn</b>, <b>geqn</b></td><td>Préprocesseur d'équations (<code>geqn [options] [fichier...]</code>) : blocs <code>.EQ</code>/<code>.EN</code> et équations en ligne (<code>delim $$</code>, <code>-d cc</code>) traduits en troff ; mots <code>over sub sup sqrt bold italic sum int</code>. Options <code>-r -C -N -R -T -M -f -s -p -m -v</code>. Les deux noms appellent <b>la même procédure</b> (<code>Lx_GEQN</code>) : EQN.PAS et GEQN.PAS de LINUX-0 ne diffèrent que par les noms de variables et par GEQN qui accepte plusieurs fichiers ; l'aide affiche le nom tapé.</td></tr>
	<tr><td><b>neqn</b></td><td>Variante de eqn pour les terminaux (<code>neqn [fichier]</code>, entrée standard sans fichier) : garde les blocs <code>.EQ</code>/<code>.EN</code> et réécrit l'équation en notation linéaire (<code>a over b</code> → <code>(a/b)</code>, <code>sum</code> → <code>\(sum</code>, exposants et indices par <code>\u</code>/<code>\d</code>).</td></tr>
	<tr><td><b>gpic</b></td><td>Compilateur de dessins pic (<code>gpic [-nvCtcz] [fichier...]</code>) : blocs <code>.PS</code>/<code>.PE</code> avec <code>box circle ellipse arc line arrow move spline</code>, texte, <code>at with from to by up down left right</code>, attributs <code>wid ht rad dashed dotted</code>, variables et expressions (fonctions <code>sin cos atan2 sqrt exp log</code>…), continuation par <code>\</code> ; sortie troff (<code>\D</code>), <code>-n</code> sans les extensions groff, <code>-t</code> sortie TeX (tpic).</td></tr>
	<tr><td><b>grodvi</b></td><td>Pilote DVI de groff (<code>grodvi [-dv] [-wn] [-Fdir] [fichier...]</code>) : lit la sortie intermédiaire (<code>groff -Z</code>) et écrit un fichier TeX DVI binaire sur la sortie standard, à rediriger (<code>groff -Z doc.rof | grodvi &gt; doc.dvi</code>) ; polices et <code>DESC</code> cherchés dans <code>devdvi</code>, <code>-F</code>, <code>GROFF_FONT_PATH</code> (facultatifs) ; <code>-d</code> dessins en règles, <code>-w</code> épaisseur des traits.</td></tr>
	<tr><td><b>grefer</b></td><td>Préprocesseur de références bibliographiques (<code>grefer [options] [fichier...]</code>) : remplace chaque citation <code>.[ mots-clés .]</code> par les chaînes <code>.ds [A</code>, <code>[T</code>… trouvées dans les bases <code>-p fichier</code> (format <code>%A %T %D %J</code>…) ; blocs <code>.R1</code>/<code>.R2</code>, options <code>-b -e -n -C -P -R -S -a -c -f -i -k -l -s -t -B -v</code>.</td></tr>
	<tr><td><b>glookbib</b></td><td>Recherche interactive dans une base bibliographique (<code>glookbib [-v] [-istring] [-tn] fichier...</code>) : lit des mots-clés ligne par ligne et affiche les références qui les contiennent ; l'invite <code>&gt;</code> ne s'affiche que si l'entrée standard est le clavier (on peut donc écrire <code>echo mot | glookbib base</code>).</td></tr>
	<tr><td><b>lkbib</b></td><td>Recherche de références par mots-clés (<code>lkbib [-v] [-ifields] [-pfilename] [-tn] clé...</code>) ; base par défaut : variable <code>REFER</code> ; code de retour 1 si rien n'est trouvé.</td></tr>
	<tr><td><b>ref</b></td><td>Affiche l'en-tête d'une fonction C d'après le fichier <code>tags</code> du répertoire courant (<code>ref [-t] [-x] [-c classe]... [-f fichier]... tag</code>) : adresses par motif <code>/^...$/</code> ou par numéro de ligne, champs <code>class:</code> et <code>line:</code> ; <code>-t</code> affiche l'entrée de <code>tags</code>, <code>-x</code> une ligne de références croisées.</td></tr>
	<tr><td><b>gsoelim</b></td><td>Remplace les requêtes <code>.so fichier</code> par le contenu du fichier, récursivement (<code>gsoelim [-Cv] [-Idir] [fichier...]</code>, entrée standard sans fichier) ; ajoute les lignes <code>.lf</code> pour les numéros de ligne.</td></tr>
	<tr><td><b>checknr</b></td><td>Vérifie un document nroff/troff (<code>checknr [-f] [-s] [-a .x .y ...] [-c .x ...] [fichier...]</code>) : paires de macros ouvertes et non fermées, ou fermées sans ouverture (<code>.EQ/.EN .TS/.TE .PS/.PE .DS/.DE .FS/.FE .KS/.KE .RS/.RE</code> et celles de <code>-a</code>), échappements de police <code>\f</code> et de taille <code>\s</code> (vérification coupée par <code>-f</code>, <code>-s</code>) ; code de retour 1 en cas d'erreur.</td></tr>
	<tr><td><b>checkeq</b></td><td>Vérifie l'appariement des blocs <code>.EQ</code>/<code>.EN</code> et des délimiteurs d'équation (<code>checkeq [fichier...]</code>) ; code de retour 1 en cas d'erreur.</td></tr>
	<tr><td><b>dpost</b></td><td>Convertit la sortie ditroff (<code>groff -Z</code>) ou un sous-ensemble de requêtes troff en PostScript sur la sortie standard (<code>dpost [-c num] [-e num] [-m num] [-n num] [-o liste] [-p mode] [-w num] [-x num] [-y num] [-F rép] [-H rép] [-L fichier] [-O] [-T nom] [fichier]</code>).</td></tr>
	<tr><td><b>afmtodit</b></td><td>Crée un fichier de police groff à partir d'un fichier de métriques Adobe AFM (<code>afmtodit [-nsv] [-d DESC] [-e ENCODAGE] [-i N] [-a N] AFM MAP POLICE</code>) : largeurs, hauteurs et profondeurs, noms groff donnés par le fichier MAP, ligatures (<code>-n</code> pour les omettre), corrections italiques (<code>-i</code>), oblique (<code>-a</code>), police spéciale (<code>-s</code>).</td></tr>
	<tr><td><b>addftinfo</b></td><td>Ajoute les métriques (hauteur, profondeur, corrections) aux caractères d'un fichier de police troff et l'affiche (<code>addftinfo [OPTION]... résolution largeur-unité police</code>) ; options <code>-asc-height -body-height -body-depth -cap-height -comma-depth -desc-depth -fig-height -x-height</code>.</td></tr>
	<tr><td><b>mtest</b></td><td>Vérifie la syntaxe d'un fichier de configuration mtools (<code>mtest [fichier]</code>) : directives <code>drive x:</code> et leurs <code>clé=valeur</code>, variables globales, guillemets ; compte les lignes, directives et lecteurs, code de retour 1 en cas d'erreur.</td></tr>
	<tr><td colspan="2"><b>Outils de développement</b></td></tr>
	<tr><td><b>make</b></td><td>Moteur de production : refait les cibles d'un <code>Makefile</code> (ou <code>makefile</code>, <code>GNUmakefile</code>) dont les dépendances sont plus récentes. <code>make [-f fichier] [-C rép] [-n] [-s] [-i] [-k] [-B] [-q] [-t] [-p] [-e] [-r] [-R] [-I rép] [-o fichier] [-W fichier] [VAR=valeur] [cible...]</code>. Variables (<code>=</code>, <code>:=</code>, <code>+=</code>, <code>?=</code>, <code>!=</code>), variables automatiques (<code>$@ $&lt; $^ $+ $? $* $%</code>), règles à motif <code>%</code> et suffixes, <code>.PHONY</code>, <code>include</code>, <code>ifeq/ifdef</code>, fonctions <code>$(subst)</code>, <code>$(patsubst)</code>, <code>$(wildcard)</code>, <code>$(shell)</code>, <code>$(foreach)</code>, <code>$(if)</code>... Les commandes des règles sont exécutées par l'interpréteur du bash lui-même (sous-shell) : commandes internes, tubes, redirections et commandes portées y sont permis. Préfixes <code>@</code> (silence), <code>-</code> (erreur ignorée), <code>+</code>. Les variables exportées du bash sont importées ; <code>SHELL</code> vaut <code>bash</code>.</td></tr>
	<tr><td><b>lex</b></td><td>Générateur d'analyseurs lexicaux : lit une spécification lex (définitions, règles <code>%%</code>, code utilisateur) et écrit l'analyseur en C dans <code>lex.yy.c</code>. <code>lex [-t] [-v] [-n] [-c] [-e|-w] [-V] [-Q y|n] [fichier]</code> ; <code>-t</code> : sur la sortie standard ; <code>-v</code> : statistiques (règles, états NFA et DFA, classes) sur la sortie d'erreur ; sans fichier : entrée standard. Expressions régulières, classes, conditions de démarrage <code>%s</code>/<code>%x</code>, contexte <code>/</code>, ancrage <code>^</code>.</td></tr>
	<tr><td><b>gperf</b></td><td>Générateur de fonction de hachage parfaite : lit une liste de mots-clefs (avec ou sans sections <code>%%</code>) et écrit en C la fonction <code>hash</code> et la fonction de recherche. <code>gperf [-a] [-d] [-g] [-l] [-n] [-o] [-p] [-r] [-S] [-t] [-i n] [-j n] [-k positions] [-s n] [fichier]</code> ; <code>-k 1,2,$</code> ou <code>*</code> : positions des caractères ; sans fichier : entrée standard.</td></tr>
	<tr><td><b>cpp</b></td><td>Préprocesseur C minimal : remplace les macros <code>#define</code> (sans paramètre) dans le source et retire les directives. <code>cpp source [destination]</code> ; sans destination ou avec <code>-</code> : sortie standard.</td></tr>
	<tr><td><b>ctags</b></td><td>Index des fonctions, macros (<code>#define</code>), types (<code>typedef</code>, <code>struct</code>) des sources C dans le fichier <code>tags</code> (format de vi). <code>ctags [-BSstvraT] fichiers...</code> ; <code>-s</code> : structures, unions, énumérations ; <code>-t</code> : typedef ; <code>-a</code> : ajouter ; <code>-r</code> : parcourir les répertoires ; <code>-S</code> : noms en majuscules ; <code>-B</code> : recherche arrière ; <code>-v</code>, <code>-T</code> : formats vgrind et cxref.</td></tr>
	<tr><td><b>etags</b></td><td>Index des sources C et Pascal pour Emacs, dans le fichier <code>TAGS</code> (sections par fichier, numéro de ligne et position exacte en octets). <code>etags [-a] [-o fichier] [-d|-D] [-l langage] [-r texte] [-i fichier] fichiers...</code>.</td></tr>
	<tr><td><b>h2ph</b></td><td>Convertit les directives des en-têtes C (<code>#define</code>, <code>#ifdef</code>, <code>#ifndef</code>, <code>#if</code>, <code>#include</code>...) en fichiers Perl <code>.ph</code>. <code>h2ph [-d rép] [-r|-a] [-l] [-D] [-Q] [en-têtes...]</code> ; sans fichier : de l'entrée standard vers la sortie standard ; <code>-d</code> : répertoire de sortie (<code>T.H</code> donne <code>T.ph</code>) ; <code>-r</code> : sous-répertoires ; <code>-a</code> : suivre les <code>#include</code> locaux.</td></tr>
	<tr><td><b>a2p</b></td><td>Traduit un script AWK simple en script Perl (champs <code>$1</code> → <code>$F[0]</code>, <code>print</code>, <code>BEGIN</code>/<code>END</code>, <code>FS</code>). <code>a2p [-Dniveau] [-Fcaractère] [-nchamps] [-o] [script.awk]</code> ; résultat sur la sortie standard.</td></tr>
	<tr><td><b>s2p</b></td><td>Traduit un script sed simple en script Perl (<code>s///</code>, <code>d</code>, <code>p</code>, <code>q</code>, adresses par numéro ou expression). <code>s2p [-n] [-D] [-e script] [-f fichier-script] [fichier]</code> ; le script peut aussi venir de l'entrée standard (tube).</td></tr>
	<tr><td><b>ansi2knr</b></td><td>Convertit les définitions de fonctions ANSI C en C K&amp;R (paramètres déclarés après l'en-tête, <code>(void)</code> → <code>()</code>). <code>ansi2knr [--filename nom] [entrée [sortie]]</code> ; sans fichier : entrée et sortie standard.</td></tr>
	<tr><td><b>aclocal</b></td><td>Lit <code>configure.ac</code> (sinon <code>configure.in</code>) du répertoire courant, relève les macros autoconf et écrit <code>aclocal.m4</code>. <code>aclocal [--verbose] [--output=fichier] [-I rép] [--force] [--dry-run] [--install]</code>.</td></tr>
	<tr><td><b>addr2line</b></td><td>Traduit des adresses en fichier source et numéro de ligne d'après les informations DWARF (<code>.debug_line</code>) et les symboles d'un fichier ELF32. <code>addr2line [-a] [-f] [-s] [-p] [-e fichier] adresses...</code> (adresses en hexadécimal ; DWARF 2 à 4, ELF32 petit-boutiste). Un exécutable MZ/PE/LX d'OS2-Zero est reconnu et signalé (pas d'informations DWARF), statut 1.</td></tr>
	<tr><td><b>ldd</b></td><td>Liste les bibliothèques dont dépend un programme. Pour les exécutables et DLL d'OS2-Zero et d'OS/2 : PE (table d'importation), LX (table des modules importés) et NE (table des références de modules), compressés (OS2Z, lus par le noyau) ou non ; liste transitive, avec la base préférée de chaque DLL PE ; DLL cherchées dans le répertoire du programme, le répertoire courant, <code>LIBPATH</code>, <code>PATH</code>, <code>C:\</code> et <code>C:\OS2\DLL</code>. Pour l'ELF : <code>DT_NEEDED</code>, RPATH/RUNPATH, <code>LD_LIBRARY_PATH</code>, <code>/etc/ld.so.conf</code>. <code>ldd [-s] [-i] [-d|-r] [-v] fichiers...</code> ; <code>-s</code> : chemins essayés et format ; <code>-i</code> : ordre d'initialisation.</td></tr>
	<tr><td><b>readelf</b></td><td>Affiche l'en-tête d'un fichier ELF (<code>-h</code>, comme l'original) ; reconnaît aussi les exécutables PE (format, machine, sections, point d'entrée, base, DLL), LX (type, processeur, objets, pages, modules importés), NE et MZ, et signale la compression OS2Z. <code>readelf -h|-a|--all fichier...</code>.</td></tr>
	<tr><td><b>mkmanifest</b></td><td>Produit un script de commandes <code>mv</code> pour redonner leurs noms UNIX à des fichiers copiés en noms 8.3 (noms longs, points multiples, noms réservés, majuscules). <code>mkmanifest [--] fichiers...</code>.</td></tr>
	<tr><td><b>cvs</b></td><td>Gestion de versions locale simplifiée (sans serveur) : dépôt dans un répertoire (<code>.cvs</code> par défaut), copies des révisions <code>Rnnnnnnn.DAT</code>, index <code>Entries</code>, historique <code>History</code>. <code>cvs [-q] [-f] [-n] [-d dépôt] init|add|commit [-m message]|status|diff|log|checkout|update|remove [fichiers...]</code> ; <code>-f</code> : remplacer un fichier modifié au <code>checkout</code>.</td></tr>
	<tr><td colspan="2"><b>Langages et images</b></td></tr>
	<tr><td><b>perl</b></td><td>Interpréteur Perl simplifié (clone Pascal de LINUX-0) : <code>perl fichier.PL</code>, <code>perl -e 'code'</code> (le code est coupé en lignes après <code>;</code> et <code>{</code> ; dans un fichier, une ligne de plusieurs instructions sans accolade, ex. <code>$x = 6*7; print "$x\n";</code>, est coupée de même), programme lu sur l'entrée standard sans fichier ni <code>-e</code> ; <code>-v</code>/<code>--version</code>, <code>-h</code>/<code>--help</code>. Variables scalaires (interpolées dans les chaînes entre guillemets : <code>"x=$x"</code>), tableaux (<code>@a = (...)</code>, <code>$a[1]</code>, <code>push</code>, <code>pop</code>, <code>join</code>, <code>split</code>), hachages (<code>my %h = (cle =&gt; valeur)</code>, <code>$h{cle}</code>, <code>keys</code>, <code>each</code>, <code>exists</code>, <code>delete</code>), <code>my</code>/<code>local</code>, <code>if/elsif/else</code>, <code>while</code>, <code>for (;;)</code>, <code>foreach</code>, <code>sub</code>/<code>return</code> (arguments dans <code>@_</code>), <code>print</code>, <code>printf</code>, <code>sprintf</code>, fonctions de chaînes et de calcul (<code>uc lc length substr index chr ord hex oct int sqrt sin cos exp log abs rand</code>...), fichiers (<code>open</code> &lt; &gt; &gt;&gt;, <code>read</code>, <code>getc</code>, <code>eof</code>, <code>close</code>, <code>unlink</code>, <code>rename</code>, <code>mkdir</code>, <code>rmdir</code>, <code>chdir</code>), répertoires (<code>opendir</code>, <code>readdir</code>, <code>closedir</code>, <code>glob</code>), <code>system</code>, <code>exec</code> et <code>`commande`</code>/<code>qx</code> (par un bash fils), <code>use strict</code>, <code>use lib</code>, modules <code>.pm</code>, <code>format</code>/<code>write</code>, <code>die</code>, <code>exit</code>.</td></tr>
	<tr><td><b>python</b></td><td>Lance le vrai Python 3 (<code>C:\PYTHON3.EXE</code>, Developer Kit) s'il est installé, avec les mêmes arguments ; sinon, ou avec <code>python --mini ...</code>, interpréteur Python minimal (clone Pascal de LINUX-0) : <code>python fichier.PY</code>, <code>python -c "instructions"</code> (séparées par <code>;</code>), invite <code>&gt;&gt;&gt;</code> sur l'entrée standard sans paramètre (<code>quit</code> pour sortir) ; <code>--version</code>, <code>-h</code>. Seule l'instruction <code>print</code> (<code>print("texte")</code> ou <code>print 'texte'</code>) est mise en œuvre ; les autres mots réservés donnent un message (statut 1). Le vrai Python 3 se lance aussi directement par <code>python3</code>.</td></tr>
	<tr><td><b>anytopnm</b></td><td>Convertit une image en Netpbm : <code>anytopnm fichier &gt; image.pnm</code>. Un fichier Netpbm P1 à P7 est recopié tel quel ; un BMP non compressé de 1, 4, 8, 24 ou 32 bits devient un PPM brut P6. Sortie binaire exacte sur la sortie standard.</td></tr>
	<tr><td><b>asciitopgm</b></td><td>Convertit un dessin ASCII en image PGM brute P5 (valeur maximale 127) : <code>asciitopgm [-d diviseur] hauteur largeur [fichier]</code> ; chaque caractère est un pixel plus ou moins foncé, un <code>+</code> en début de ligne surimprime la ligne précédente ; sans fichier, lit l'entrée standard.</td></tr>
	<tr><td><b>atktopbm</b></td><td>Convertit un objet raster Andrew Toolkit (BE2, version 2 et suivantes, <code>\begindata{raster,N}</code> ... <code>\enddata{raster,N}</code>) en PBM brut P4 : <code>atktopbm [fichier]</code> (entrée standard sans fichier).</td></tr>
	<tr><td><b>lispmtopgm</b></td><td>Convertit un bitmap de machine Lisp (« This is a BitMap file », profondeur 1 à 16 bits) en PGM brut P5 : <code>lispmtopgm [fichier]</code> (entrée standard sans fichier).</td></tr>
	<tr><td><b>macptopbm</b></td><td>Convertit une image MacPaint (en-tête de 512 octets, lignes compressées PackBits, 576 × 720 au plus) en PBM brut P4 : <code>macptopbm [-extraskip N] [fichier]</code> ; <code>-extraskip N</code> (abrégeable en <code>-e</code>) saute N octets de plus au début (ex. 128 pour un en-tête MacBinary) ; avertissement sur la sortie d'erreur si l'image a moins de 720 lignes.</td></tr>
	<tr><td><b>mtvtoppm</b></td><td>Convertit une image du traceur de rayons MTV ou PRT (ligne « largeur hauteur » puis 3 octets RVB par pixel) en PPM brut P6 : <code>mtvtoppm [fichier | -]</code>, <code>--</code> termine les options ; messages en anglais si <code>LANGUAGE=EN</code>.</td></tr>
	<tr><td><b>bfs</b></td><td>Parcours d'un grand fichier texte en lecture seule (« big file scanner » d'Unix System V, et non une recherche de fichiers) : <code>bfs [-] fichier</code> affiche la taille (sauf avec <code>-</code>), puis lit des commandes à l'invite <code>*</code> : <code>N</code> ou <code>N,Mp</code> afficher, <code>n</code> afficher numérotées, <code>=</code> et <code>$=</code> numéro de ligne, <code>/texte/</code> et <code>?texte?</code> chercher en avant ou en arrière, <code>g/texte/p</code> afficher toutes les correspondances, <code>f</code> nom du fichier, <code>h</code> aide, <code>q</code> quitter ; la fin de l'entrée standard (tube, fichier) termine comme <code>q</code>.</td></tr>
	<tr><td colspan="2"><b>Comptes, réseau et données</b></td></tr>
	<tr><td><b>dd</b></td><td>Copie et conversion d'un fichier par blocs, octets binaires transmis tels quels : <code>dd [if=source] [of=cible] [bs=n] [ibs=n] [obs=n] [count=n] [skip=n] [seek=n] [conv=...] [status=none|noxfer|progress] [oflag=append]</code> ; sans <code>if=</code> l'entrée standard, sans <code>of=</code> la sortie standard (tubes et redirections) ; tailles avec suffixes c, w, b, kB, K, MB, M, GB, G et produit <code>2x512</code> ; conversions <code>ucase</code>, <code>lcase</code>, <code>ascii</code>, <code>ebcdic</code>, <code>ibm</code>, <code>ascii7</code>, <code>not</code>, <code>rot13</code>, <code>rot13c5d</code>, <code>ansito437</code>, <code>437toansi</code> (de LINUX-0) et <code>notrunc</code>, <code>sync</code>, <code>swab</code>, <code>noerror</code>, <code>excl</code>, <code>nocreat</code> ; sans <code>notrunc</code>, le fichier cible est coupé après <code>seek</code> comme sous Linux ; résumé « n+m enregistrements lus / écrits », octets, durée et débit sur la sortie d'erreur.</td></tr>
	<tr><td><b>chsh</b></td><td>Change l'interpréteur de commande (<code>-s</code>, <code>--shell</code>) et le répertoire (<code>-R</code>, <code>--root</code>) d'un utilisateur dans <code>C:\ETC\PASSWD</code> (utilisateur courant si aucun nom) ; <code>-l</code>, <code>--list-shells</code> liste <code>C:\ETC\SHELLS</code> (sinon /BASH.EXE et /CMD.EXE) ; un interpréteur qui existe et n'est pas dans la liste y est ajouté ; <code>--dos -s programme</code> change la ligne <code>SHELL=</code> de CONFIG.SYS (interpréteur des sessions DOS) ; <code>--dos -l</code> cherche COMMAND.COM, 4DOS, NDOS et les interpréteurs de Corail.</td></tr>
	<tr><td><b>groupdel</b></td><td>Supprime un groupe (nom ou numéro) de <code>C:\ETC\GROUP</code> : <code>groupdel groupe</code> ; refuse un groupe qui est le groupe principal d'un utilisateur.</td></tr>
	<tr><td><b>useradd</b></td><td>Ajoute un compte à <code>C:\ETC\PASSWD</code> : <code>useradd [-c commentaire] [-d répertoire] [-g groupe] [-m] [-r] [-s interpréteur] [-u uid] nom</code> ; numéro suivant à partir de 1000 (100 à 999 avec <code>-r</code>), groupe personnel du même nom ajouté à <code>C:\ETC\GROUP</code> sans <code>-g</code> (<code>-g</code> accepte un nom ou un numéro), répertoire <code>/home/nom</code> créé avec <code>-m</code> (parents compris), interpréteur /BASH.EXE par défaut ; messages en français, anglais, allemand, italien, espagnol ou albanais selon LANGUAGE.</td></tr>
	<tr><td><b>userdel</b></td><td>Supprime un utilisateur (nom ou uid) de <code>C:\ETC\PASSWD</code>, le retire des listes de membres de <code>C:\ETC\GROUP</code> et supprime son groupe personnel ; efface aussi son tampon de courriel <code>/usr/spool/mail/nom</code> s'il existe.</td></tr>
	<tr><td><b>ifconfig</b></td><td>Interfaces réseau au format de Linux, avec les vraies valeurs de TCPIP32.DLL (comme IPCONFIG) : <code>eth0</code> (carte, adresse, masque, diffusion, passerelle, DNS, DHCP et bail, adresse MAC, paquets et octets reçus et envoyés) et <code>lo</code> (127.0.0.1) ; <code>ifconfig</code>, <code>-a</code> (aussi les interfaces arrêtées), <code>-s</code> (tableau résumé), <code>ifconfig eth0|lan0|lo</code> ; réglages : <code>ifconfig eth0 a.b.c.d [netmask m]</code>, <code>ifconfig eth0 dhcp</code>, <code>ifconfig eth0 up|down</code> (variables IP_ADDRESS, IP_NETMASK, IP_INTERFACE de l'environnement du système, puis nouvelle configuration par TCPIPRENEW).</td></tr>
	<tr><td><b>myisamchk</b></td><td>Vérification et réparation prudente des tables MyISAM de MySQL 3.23 à 8.0 et MariaDB 5.2/5.3 sans index (statiques, dynamiques, BLOB, CHECKSUM) et du format MALL (MALLMYD1/MALLMYI1) : <code>myisamchk [-c|-e|-r|--optimize|-d] [-s] [-v] [--mysql-version=...|--mariadb-version=...] table[.MYI|.MYD] ...</code>, motifs <code>*.MYI</code> et <code>*.MYD</code> ; la réparation garde les originaux (.DMB/.IMB) et passe par des temporaires vérifiés (.TMD/.TMI) ; <code>--version</code>, <code>--help</code> ; anglais avec LANGUAGE=EN.</td></tr>
</table>

Limites connues, par famille :
<ul>
	<li><b>Texte</b> : les commandes qui traitent le texte ligne par ligne (head -n, tac, nl, cut, paste, join, comm, uniq, sort, expand, unexpand, fold, fmt, column, pr, et cat avec une option) coupent les lignes à 255 caractères ; cat sans option, rev, tail, tac, head -c, tr, tee et wc lisent par blocs et n'ont pas cette limite. Les étages d'un tube s'exécutent l'un après l'autre et la sortie écrite passe en fins de ligne CR LF (celles d'OS/2), ce qui compte dans <code>wc -c</code> et <code>head -c</code>. sort garde au plus 20 000 lignes, column 4 000 lignes et 100 champs (80 caractères chacun), join 200 lignes par clé ; tail -n et tail -c ne voient que les 128 à 256 derniers Ko de leur entrée. seq, factor et expr calculent sur des entiers 32 bits (pas de nombres à virgule, pas de l'opérateur <code>:</code> d'expr). tail -f ne surveille le fichier que si l'entrée standard est le clavier (Ctrl+C l'arrête) ; il n'a pas été essayé par la console série. Par rapport à LINUX-0, pr écrit les pages sur la sortie standard (au lieu de les envoyer à l'imprimante), comm sépare ses colonnes par des tabulations et ses colonnes sont celles de GNU, et l'aide anglaise (LANGUAGE=EN) n'est pas reprise.</li>
	<li><b>Encodage, sommes de contrôle et comparaison</b> : les commandes qui travaillent par lignes (split, csplit, look, gettext, diff, sdiff, bdiff, merge, uudecode, md5sum -c) lisent des lignes de 255 caractères au plus (le reste d'une ligne plus longue est ignoré) et écrivent leurs fichiers avec des fins de ligne CR LF ; strings, sum, cksum, md5sum, base64, uuencode, uudecode, od, hd, hexdump, dsplit, cmp, dircmp, iconv, dos2unix, fromdos et todos lisent les fichiers en binaire, sans limite de longueur, et base64 -d, uudecode, dsplit, iconv et les filtres dos2unix/fromdos/todos écrivent les octets tels quels dans un fichier ou un tube (vers l'écran, LF devient CR LF). diff compare au plus 4000 lignes par fichier et merge 3000 ; le format unifié et le format contexte de diff montrent un seul bloc, du premier au dernier changement. cksum affiche le CRC-32 de ZIP en hexadécimal, pas le CRC POSIX en décimal de GNU cksum ; sum suit l'algorithme BSD (comme <code>sum -r</code>). sdiff compare ligne à ligne, sans réalignement après une ligne ajoutée ou retirée. iconv ne lit pas l'UTF-16. dos2unix, fromdos et todos remplacent le fichier par un temporaire renommé (noms 8.3 : <code>NOM.T00</code>, <code>NOM.S00</code>, <code>NOM.BAK</code>). Comme dans tout bash, une barre oblique inverse hors apostrophes est retirée : écrire les chemins <code>'C:\FICHIER.TXT'</code> ou <code>C:/FICHIER.TXT</code>.</li>
	<li><b>Fichiers, répertoires et système</b> : <code>umask</code> n'est pas porté (c'est déjà une commande interne du bash, qui passe avant les commandes Linux). OS2-Zero n'a qu'un utilisateur (uid 1000, groupe users) : <code>id</code>, <code>groups</code>, <code>getent</code>, <code>lastlog</code> utilisent C:\ETC\PASSWD et C:\ETC\GROUP s'ils existent, sinon une base intégrée. Il n'y a ni démon cron (crontab ne fait qu'entreposer les tables), ni fichier wtmp ou lastlog tenu par le système, ni fichier d'échange (ligne Échange de <code>free</code> à zéro), ni fichier creux (<code>fallocate</code> écrit des zéros). <code>chmod</code> ne connaît que les attributs d'OS/2 (lecture seule, caché, système, archive). <code>env</code> et <code>repeat</code> lancent une commande qui n'est pas une commande Linux intégrée dans un bash fils (<code>BASH -c</code>) : les variables non exportées et les fonctions ne la suivent pas, et la ligne est limitée à 250 caractères. Sur un CD, <code>ls -la</code> affiche l'entrée « .. » sous le nom « . » (lu tel quel du noyau). <code>more</code> et <code>less</code> lisent les touches au clavier (ReadKey) ; <code>less</code> garde au plus 16 000 lignes.</li>
	<li><b>Compression et calcul</b> : le compresseur de <code>gzip</code> n'emploie que le Huffman fixe de DEFLATE (blocs de 1 Ko, fenêtre LZ77 limitée au bloc), ses fichiers se lisent partout mais sont moins petits que ceux de GNU gzip ; <code>compress</code> et <code>pcat</code> s'arrêtent à 12 bits et il n'y a pas de décompresseur <code>.Z</code> (ni <code>uncompress</code>) dans ce lot ; <code>pcat</code> est ici un compresseur et non l'<code>unpack</code> d'Unix ; <code>bzip2</code> écrit des blocs de 512 octets, ne décode que des blocs de 8 Ko au plus (au-delà : « bloc bzip2 invalide ou trop volumineux ») et ne lit pas l'entrée standard ; le script produit par <code>gzexe</code> demande <code>/bin/sh</code> et ne s'exécute pas sous OS2-Zero (<code>gzexe -d</code> le restaure) ; <code>bc</code> calcule en <code>Real</code> (environ 15 chiffres, <code>scale</code> au plus 12) ; <code>dc</code> affiche au plus 255 chiffres ; <code>ar</code> n'écrit pas d'index de symboles.</li>
	<li><b>Recherche et éditeurs</b> : les lignes, les motifs et l'espace de travail de sed sont limités à 255 caractères (les lignes plus longues sont tronquées à la lecture). grep, sed, awk et vi utilisent un même moteur d'expressions régulières à retour arrière (BRE et ERE POSIX, références arrière, classes [[:alpha:]]...) écrit pour ce lot : le moteur propre du GREP.PAS de LINUX-0 a été remplacé ; pas de -r (récursif) dans grep. ed et red cherchent et remplacent du texte littéral (comme leurs originaux), pas des expressions régulières. Le AWK.PAS de LINUX-0 ne savait que <code>print</code> et <code>cos</code> : awk est un interprète complet écrit pour OS2-Zero (POSIX, sans les extensions de gawk : ni <code>IGNORECASE</code>, ni <code>gensub</code>, ni coprocessus <code>|&amp;</code>, ni tableaux de tableaux ; 200 champs au plus) ; ses <code>system()</code> et tubes (<code>print | "cmd"</code>, <code>"cmd" | getline</code>) lancent un bash fils sur un script temporaire (répertoire TMPDIR, TEMP, TMP ou C:\) : ils ne fonctionnent pas si ce répertoire est en lecture seule, et la commande s'exécute à la fermeture du tube (pas en parallèle). Le lexique d'ispell est celui de l'original (quelques centaines de mots seulement). vi, nano, pico et emacs se commandent au clavier de la console et, si l'entrée standard est redirigée, depuis un fichier de touches (<i>demande 307</i> ; leur écran s'affiche aussi correctement sur la console série) ; vi n'a pas d'annulation (u) ni de registres nommés ; le vi de LINUX-0 n'avait qu'un mode insertion : celui-ci est réécrit (même écran, mêmes messages) avec les commandes usuelles.</li>
	<li><b>Mise en page (famille troff)</b> : ce sont des versions simplifiées de LINUX-0, pas les outils GNU complets. <b>groff</b> ne lance pas lui-même les préprocesseurs (<code>-e -p -R -s -t</code> sont acceptées sans effet) : il faut les enchaîner par un tube. Seul le paquetage <code>-man</code> est intégré (pas de <code>-ms</code> ni de <code>-me</code>). <b>nroff</b> ne met pas en page, il recopie le document comme celui de LINUX-0. <b>grefer</b> et <b>ref</b>, ainsi que <b>glookbib</b> et <b>lkbib</b>, viennent de programmes différents de LINUX-0 et restent donc des procédures séparées ; seuls <b>eqn</b> et <b>geqn</b> partagent une procédure. <b>ref</b> lit toujours le fichier <code>tags</code> du répertoire courant. Les lignes des fichiers sont lues jusqu'à 255 caractères.</li>
	<li><b>Outils de développement</b> : make exécute les règles l'une après l'autre (<code>-j</code> est accepté sans effet), et une ligne de commande, comme le résultat de <code>$(shell ...)</code>, est limitée à 255 caractères ; <code>-C</code> change le répertoire du bash le temps de make, puis revient au répertoire de départ. lex et gperf produisent du C qu'aucun compilateur C d'OS2-Zero ne compile (il n'y en a pas). cpp ne traite que les <code>#define</code> sans paramètre (pas de <code>#if</code> ni de macro à paramètres). a2p et s2p ne traduisent que des scripts simples. ldd ne vérifie les symboles (<code>-d</code>, <code>-r</code>) que pour l'ELF ; les noms importés d'une DLL PE ne sont pas comparés à ses exportations ; le format NE est lu mais n'a pas été essayé (aucun NE sur le CD). addr2line et la plus grande partie de readelf ne lisent que l'ELF, qu'OS2-Zero n'exécute pas. cvs n'a qu'un dépôt local, sans branches ni fusion ; les copies de révision s'appellent <code>R</code> + 7 chiffres (8.3) au lieu de 8 chiffres dans l'original.</li>
	<li><b>Langages et images</b> : <b>perl</b> et <b>python</b> sont les petits clones pédagogiques de LINUX-0, pas des interpréteurs complets. Le Perl ne connaît ni les expressions régulières (<code>=~</code>, <code>s///</code>), ni la lecture ligne à ligne <code>&lt;FH&gt;</code>/<code>&lt;STDIN&gt;</code>, ni <code>print FH</code>, ni les comparaisons de chaînes (<code>eq</code>, <code>lt</code>), ni <code>++</code>/<code>--</code> en dehors de l'en-tête d'un <code>for</code> ; ses comparaisons sont numériques, une instruction tient sur une ligne (255 caractères au plus), un programme a au plus 1024 lignes, <code>split</code> s'utilise dans un appel (<code>join("+", split(",", $x))</code>), <code>die</code> s'arrête sans message ni statut d'erreur. L'interpolation des variables scalaires dans les chaînes (<code>"x=$x"</code>), les options <code>-e</code> et <code>-v</code>, la lecture du programme sur l'entrée standard et la forme <code>print(...)</code> ont été ajoutées pour OS2-Zero. <code>system</code>, <code>exec</code> et <code>qx</code> passent par un bash fils (<code>BASH -c</code>) ; <code>qx</code> passe par un fichier temporaire (répertoire <code>TMP</code> ou <code>TEMP</code>, sinon <code>C:\</code>). Le Python ne met en œuvre que <code>print</code> (les lignes vides et les commentaires <code>#</code> sont ignorés). Les convertisseurs d'images écrivent des en-têtes Netpbm avec LF seul (comme sous Linux) et leurs messages d'erreur vont sur la sortie d'erreur ; <b>anytopnm</b> lit tout le fichier en mémoire.</li>
	<li><b>Comptes, réseau et données</b> : OS2-Zero n'a pas de comptes d'utilisateurs ; useradd, userdel, groupdel et chsh tiennent seulement les bases texte <code>C:\ETC\PASSWD</code>, <code>C:\ETC\GROUP</code> et <code>C:\ETC\SHELLS</code> (variable ETC pour un autre répertoire), créées au premier changement à partir de la base virtuelle (root et l'utilisateur courant, uid 1000, groupe users) que lisent aussi getent, id et groups : rien ne change pour la connexion ni pour les droits, il n'y a ni mot de passe ni fichier shadow (<code>-e</code> et <code>-f</code> de useradd sont acceptés sans effet) ; les chemins y sont écrits sans unité, avec des / (les champs sont séparés par des deux-points). Sur le CD-ROM en direct, ces fichiers vont dans le disque virtuel de C: (perdus à l'arrêt). ifconfig : les compteurs de <code>lo</code> valent 0 (la boucle locale de TCPIP32 ne compte pas), erreurs, pertes et collisions toujours 0, MTU fixe ; un changement d'adresse vaut pour la session (l'application Configuration TCP/IP l'écrit dans CONFIG.SYS) ; broadcast et mtu sont ignorés. dd : tailles et compteurs sur 32 bits (fichiers de moins de 2 Gio), blocs de 16 Mo au plus, <code>conv=block/unblock</code> non pris en charge ; une lecture incomplète d'un tube est complétée jusqu'à la taille du bloc (comme <code>iflag=fullblock</code>). myisamchk : la réparation renomme les fichiers de la table ; sur le CD en direct, un fichier qui vient du CD-ROM peut maintenant être renommé ou supprimé (copie sur écriture dans le disque virtuel de C:, perdue à l'arrêt, voir [Systèmes de fichiers](Systèmes-de-fichiers#cd-en-direct--fichiers-du-cd-modifiables-copie-sur-écriture)) ; pour garder la table réparée, la copier d'abord sur un disque dur.</li>
</ul>

<b>Corrigé (OS2PC, portée des types et constantes locales).</b> En réunissant ces commandes dans BASH.PAS, on a trouvé deux défauts du compilateur : un type ou une constante déclarés dans une procédure restaient visibles après elle (le dernier du même nom l'emportait partout), et un alias local comme <code>TText = String[255]</code> renommait le type <code>String</code> lui-même, si bien que <code>make</code> plantait dès que <code>format</code> était présent. Pour livrer Bash, les noms déclarés dans plusieurs commandes avaient reçu un suffixe <code>_Bn</code> et les alias de chaînes avaient été écrits en entier. Les deux défauts sont maintenant corrigés dans OS2PC (voir [Construction](Construction#os2pc--types-et-constantes-locales-dune-procédure-portée)) : une nouvelle commande peut déclarer ses types et ses constantes sous n'importe quel nom. Les suffixes déjà en place restent, sans effet sur le fonctionnement. Le Bash reconstruit sans ces contournements passe le script d'intégration (<code>make ok 42</code>). La correction change aussi un détail de <code>lex</code> : ses rangées étaient allouées avec <code>SizeOf(Integer)</code> = 4, parce que <code>TLanguage = Integer</code> de <code>mkmanifest</code> avait renommé <code>Integer</code> ; c'est maintenant 2, la bonne taille.

## Commande GIT : Zero Git (GIT.PAS)

<b>Nouveau.</b> <code>GIT.EXE</code> (<code>GIT.PAS</code>, un seul fichier compilé par OS2PC, compressé au format OS2Z sur le CD) est <b>Zero Git</b>, la commande <code>git</code> d'OS2-Zero. Elle reprend le moteur du Client GitHub (<code>APPS/GITCLI.PAS</code>, venu de Pasdows 95) et se comporte comme git 2.47 : mêmes commandes, mêmes options principales, mêmes sorties (couleurs ANSI dans une fenêtre OS/2, texte simple quand la sortie est redirigée) et même dépôt <code>.git</code>, lisible par le git d'origine et inversement. <code>git --version</code> répond « git version 2.47.0 (Zero Git, OS2-Zero) ».

<ul>
	<li><b>Commencer</b> : <code>init</code>, <code>clone</code> (<code>--bare --mirror -b -o --depth -n -q</code>).</li>
	<li><b>Modification en cours</b> : <code>add</code>, <code>mv</code>, <code>rm</code>, <code>restore</code>, <code>status</code> (<code>-s -b --porcelain</code>), <code>clean</code>.</li>
	<li><b>Historique et état</b> : <code>log</code> (<code>--graph --oneline --all --decorate --stat -p --format</code>, plages, chemins), <code>show</code>, <code>diff</code>, <code>shortlog</code>, <code>blame</code>/<code>annotate</code>, <code>grep</code>, <code>describe</code>, <code>whatchanged</code>, <code>range-diff</code>, <code>bisect</code> (avec <code>run</code>).</li>
	<li><b>Historique commun</b> : <code>branch</code>, <code>tag</code>, <code>commit</code>, <code>merge</code> (<code>--no-ff --ff-only --squash -s -X --abort</code>), <code>rebase</code> (<code>-i</code>, <code>--onto</code>), <code>cherry-pick</code>, <code>revert</code>, <code>reset</code>, <code>switch</code>, <code>checkout</code>, <code>stash</code>, <code>notes</code>, <code>worktree</code>, <code>submodule</code>.</li>
	<li><b>Collaborer</b> : <code>fetch</code>, <code>pull</code>, <code>push</code>, <code>remote</code>, <code>ls-remote</code>, <code>bundle</code>, <code>format-patch</code>, <code>am</code>, <code>apply</code>, <code>archive</code> (tar, tgz, zip) ; dépôts locaux, <b>http://</b> et <b>https://</b> (TLS32.DLL) avec authentification ; mandataire par <code>http.proxy</code> ou <code>HTTPS_PROXY</code>/<code>HTTP_PROXY</code>/<code>ALL_PROXY</code> ; identifiants pris dans l'URL, <code>GIT_USERNAME</code>/<code>GIT_PASSWORD</code>, <code>GITHUB_TOKEN</code>, <code>.git-credentials</code> ou demandés à la console (mot de passe caché), jamais écrits dans un journal.</li>
	<li><b>Entretien et plomberie</b> : <code>gc</code>, <code>repack</code>, <code>prune</code>, <code>pack-refs</code>, <code>count-objects</code>, <code>fsck</code>, <code>reflog</code>, <code>config</code>, <code>rev-parse</code>, <code>rev-list</code>, <code>cat-file</code>, <code>hash-object</code>, <code>ls-files</code>, <code>ls-tree</code>, <code>update-ref</code>, <code>symbolic-ref</code>, <code>show-ref</code>, <code>for-each-ref</code>, <code>write-tree</code>, <code>read-tree</code>, <code>commit-tree</code>, <code>merge-base</code>, <code>name-rev</code>, <code>check-ignore</code>, <code>update-index</code>, <code>var</code>, <code>stripspace</code>, <code>cherry</code>, <code>version</code>.</li>
	<li><b>Aide en français</b> : <code>git help</code>, <code>git help -a</code>, <code>git help &lt;commande&gt;</code> et <code>git &lt;commande&gt; -h</code> (75 commandes décrites). <code>git gui</code> et <code>git citool</code> ouvrent le <b>Client GitHub</b> (GITCLI) sur le dépôt courant. <code>HELP</code> de CMD.EXE liste aussi GIT.</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : git log --graph --oneline --all et git status dans une fenêtre OS/2" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/GIT_LOG.png" />
<img width="640" height="480" alt="OS2-Zero : git diff, git blame, git describe --dirty et git --version" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/GIT_DIFF.png" />
<img width="640" height="480" alt="OS2-Zero : git help en français" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/GIT_HELP.png" />
<img width="640" height="480" alt="OS2-Zero : git gui ouvre le Client GitHub sur le dépôt courant" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/GIT_GUI.png" />

<b>Nouveau : <code>git /?</code>.</b> Comme les autres commandes d'OS2-Zero, GIT accepte <code>/?</code> pour son aide : <code>git /?</code> donne l'aide générale, comme <code>git help</code> ou <code>git --help</code>, et <code>git clone /?</code> donne celle de clone, comme <code>git help clone</code>. Essai dans QEMU : <code>git /? | more</code> et <code>git clone /? | more</code> affichent l'aide en français.

<img width="720" height="400" alt="OS2-Zero : git /? dans une fenêtre de CMD.EXE (aide en français)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/GIT_AIDE.png" />

<b>Différences avec git</b> : les paquets écrits (push, gc, bundle) n'ont pas de deltas (git les lit sans difficulté ; les paquets avec deltas sont lus) ; pas de <code>ssh://</code>, pas de signature GPG, pas de pagineur ; <code>gc</code> ne supprime les objets inaccessibles qu'avec <code>--prune=now</code> ; pendant un conflit, <code>git diff</code> n'affiche pas le diff combiné. Le clonage de <code>https://github.com</code> n'a pas pu être essayé dans l'environnement de construction (son mandataire demande un échange de clés que TLS32.DLL ne fait pas encore) ; HTTPS a été vérifié contre un serveur git local.

<b>Essais</b> (QEMU, console série et fenêtre OS/2, exécutable compressé) : init, add, commit, branches, fusions avec et sans conflit, rebase, cherry-pick, revert, stash, reset, tag, describe, notes, bisect, worktree, submodule, bundle, format-patch, am, apply, gc, fsck, blame, range-diff ; clone, fetch, pull et push vers un dépôt local et vers <code>git http-backend</code> en HTTP et HTTPS (authentification, refus d'un push en retard). Sur l'hôte, le vrai git trouve les dépôts poussés depuis OS2-Zero sans erreur (<code>git fsck --full --strict</code>), <code>git archive</code> en tar est identique octet pour octet, et les correctifs de <code>format-patch</code> passent dans les deux sens par <code>git am</code>.

### Nouveau (demande 274) : option --stderr-to-stdout

Zero Git accepte une option globale propre à OS2-Zero, <code>git --stderr-to-stdout commande ...</code> : les messages d'erreur (<code>fatal:</code>, <code>error:</code>, <code>hint:</code>, la progression...) sont écrits dans la <b>sortie standard</b> au lieu de la sortie d'erreur, et git ne pose <b>aucune question à la console</b> (comme <code>GIT_TERMINAL_PROMPT=0</code> : une demande d'identifiants échoue par « terminal prompts disabled » au lieu d'attendre). Le noyau ne sait rediriger que la sortie standard d'un programme lancé (<code>SetStdHandle(-11)</code>) : sans cette option, un programme qui lit la sortie de git dans un fichier n'en recevait pas les erreurs, qui partaient à l'écran. C'est ce qu'utilise <a href="Programmes-Developer-Kit#zero-lazygit-lazygitpas-nouveau-demande-274">Zero Lazygit</a> pour chaque commande git qu'il lance ; <code>git help</code> mentionne l'option dans la liste des ajouts de Zero Git.

### Corrigé (demande 375) : github.com sans mandataire et accents en page 850

<b>Corrigé (demande 375) : téléchargement direct depuis github.com.</b> Sans mandataire, <code>git clone https://github.com/gladir/corail-Purple C:\SOURCE\corail-Purple</code> échouait (code 128) : « fatal: unable to access '...': connexion sécurisée impossible à github.com (TLS : Le serveur TLS demande un autre groupe que X25519 (HelloRetryRequest).) ». Le premier message du client TLS (ClientHello) n'offre qu'une clé X25519 ; le serveur rencontré en voulait une autre et répondait par un <b>HelloRetryRequest</b>, que TLS32.DLL ne savait pas traiter : il fallait passer par <code>SET HTTPS_PROXY=http://hôte:port</code>. TLS32.DLL renvoie maintenant un deuxième ClientHello avec une clé du groupe demandé, <b>secp256r1</b> ou <b>secp384r1</b> (voir [HTTPS : TLS32.DLL](Applications-principales#https--tls32dll)) ; GIT.EXE n'a pas eu à changer pour cela, et les autres clients de TLS32 (Navigateur Web, CURL, WGET, PIP, NPM...) en profitent aussi.

<b>Corrigé (demande 375) : accents en page 850.</b> Une cinquantaine de messages de Zero Git (erreurs du réseau et de TLS, des paquets, progression : « connexion sécurisée impossible à ... », « mémoire insuffisante », « Réception des objets »...) avaient leurs accents en ISO 8859-1 (<code>#233</code>, <code>#224</code>, <code>#244</code>...) alors que le reste de GIT.PAS, comme tout OS2-Zero, est en page de codes 850 : une Fenêtre OS/2 montrait « connexion sÚcurisÚe impossible Ó », et les EDI qui lisent la sortie de git aussi. Ils sont maintenant en page 850 (<code>#130</code> é, <code>#133</code> à, <code>#147</code> ô...) ; la progression n'applique plus la conversion ANSI → 850 à son texte. Les conversions ajoutées pour contourner le défaut dans <a href="Programmes-Developer-Kit#corrigé-demande-375--accents-de-git-dans-la-fenêtre-messages">C++ Developer</a> (<code>GitTo850</code>) et dans <a href="Programmes-Developer-Kit#télécharger-un-projet-nouveau-demande-319">Vitrine Studio</a> (<code>Lat1To850</code>) sont retirées : elles n'ont plus qu'à convertir l'UTF-8 du contenu du dépôt. Les clients graphiques GITCLI et SVNCLI, portés de Pasdows 95, écrivent leurs textes en ANSI et les convertissent eux-mêmes en page 850 à l'affichage : ils ne changent pas ; SVN, CVS, HG et Zero Lazygit n'avaient pas de message en ISO 8859-1.

<img width="640" height="480" alt="OS2-Zero : git clone depuis github.com sans mandataire (HelloRetryRequest), git log, puis un échec TLS avec ses accents en page 850" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/GIT_HRR.png" />

<i>Fenêtre OS/2, sans <code>HTTPS_PROXY</code> : <code>git clone https://github.com/gladir/corail-Purple C:\SOURCE\HRR2</code> réussit (la connexion passe par un HelloRetryRequest), <code>git -C C:\SOURCE\HRR2 log --oneline --no-decorate -3</code> montre les trois commits ; puis un clone vers un serveur d'essai qui refuse la connexion affiche « connexion sécurisée impossible à 10.0.2.2 » avec ses accents.</i>

<b>Essais (QEMU, CD en direct, carte e1000, sans mandataire).</b> Console série et Fenêtre OS/2 : <code>git clone https://github.com/gladir/corail-Purple C:\SOURCE\corail-Purple</code> réussit (LICENSE, README.md, gwbasic.c de 137 259 octets ; <code>git log</code> : 13826dc, 21af805, 623da67), deux fois sur deux démarrages ; <code>git /?</code> et « connexion impossible à 10.0.2.2:1 » ont leurs accents justes ; un serveur OpenSSL de l'hôte qui ne connaît que secp521r1 (<code>openssl s_server -groups P-521</code>) donne « connexion sécurisée impossible à 10.0.2.2 (TLS : Le serveur refuse la connexion TLS (alerte handshake_failure).) ». Dans le réseau du bac à sable où les essais ont été faits, une connexion directe à github.com passe par une passerelle de sortie qui termine elle-même TLS et demande <b>secp384r1</b> par HelloRetryRequest (OpenSSL le montre aussi sur l'hôte : « Server Temp Key: ECDH, secp384r1 ») : c'est cet échange que l'essai a négocié. Ce que demande le vrai github.com depuis un autre réseau n'a pas pu être observé d'ici ; TLS32 accepte secp256r1 et secp384r1, et un autre groupe donne un message qui le nomme.

## Commande LAZYGIT : Zero Lazygit (LAZYGIT.PAS)

<b>Nouveau (demande 274).</b> <code>LAZYGIT [chemin] [-p chemin] [-h] [-v] [/TEST]</code> ouvre <b>Zero Lazygit</b>, une interface texte de git en panneaux dans l'esprit de lazygit (réalisation propre, en français), dans la session où elle est tapée : plein écran, fenêtre OS/2 ou <b>session SSH</b> (SSHSRV). <code>HELP</code> de CMD.EXE la liste (« Zero Lazygit : interface texte de git en panneaux ») et la Référence des commandes (<code>VIEW CMDREF LAZYGIT</code>) a sa page. Description complète, touches et captures : [Zero Lazygit](Programmes-Developer-Kit#zero-lazygit-lazygitpas-nouveau-demande-274).

<img width="640" height="400" alt="OS2-Zero : Zero Lazygit dans une session SSH (rendu du flux ANSI reçu par le client)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/LAZYGIT4.png" />

## Commande SVN : client Subversion (SVN.PAS)

`SVN.EXE` (source [`SVN.PAS`](https://github.com/gladir/OS2-0/blob/main/SVN.PAS), un seul fichier) est un clone de la commande `svn` de Subversion 1.14. Il parle les protocoles **svn://** (svnserve, authentification CRAM-MD5) et **http://** (WebDAV d'Apache/mod_dav_svn), sans aucune bibliothèque externe, et reprend les mots-clés et les options de svn (`svn up`, `svn ci -m`, `svn st -u`, `svn log -v -l 5`...).

<ul>
<li>Copie de travail : <code>checkout</code> (<code>co</code>), <code>update</code> (<code>up</code>), <code>switch</code>, <code>relocate</code>, <code>status</code> (<code>st</code>, avec <code>-u</code> et <code>-v</code>), <code>info</code>, <code>cleanup</code>, <code>revert</code>, <code>resolve</code>, <code>resolved</code>, <code>changelist</code>, <code>upgrade</code> ;</li>
<li>Modifications : <code>add</code>, <code>delete</code> (<code>rm</code>), <code>copy</code> (<code>cp</code>), <code>move</code> (<code>mv</code>), <code>mkdir</code> (sur la copie de travail ou directement sur une URL), <code>commit</code> (<code>ci</code>), <code>import</code>, <code>export</code>, <code>lock</code>, <code>unlock</code> ;</li>
<li>Consultation : <code>log</code> (<code>-v</code>, <code>-q</code>, <code>--xml</code>), <code>diff</code> (<code>-r</code>, <code>-c</code>, <code>--summarize</code>), <code>blame</code>, <code>cat</code>, <code>list</code> (<code>ls -v</code>), <code>mergeinfo</code> (avec son graphe), propriétés (<code>propset</code>, <code>propget</code>, <code>proplist</code>, <code>propdel</code>, <code>propedit</code>) ;</li>
<li>Branches : <code>merge</code> automatique ou par révisions (<code>-c</code>, <code>-r</code>, <code>--dry-run</code>), avec svn:mergeinfo ;</li>
<li>Conflits : fichiers <code>.mine</code>/<code>.rN</code>, <code>resolve --accept</code> (working, base, mine-full, theirs-full, mine-conflict, theirs-conflict).</li>
</ul>

Les messages sont en français (traduction officielle de Subversion) et suivent la mise en page de svn, ce qui permet de comparer la sortie avec un vrai svn. Sous OS/2, les noms de fichiers ne tiennent pas compte de la casse : `svn diff src\bonjour.pas` trouve `src\BONJOUR.PAS`. La copie de travail se range dans un dossier `.svn` d'un format propre à OS2-Zero (fichier texte `entries`, pas de base SQLite) : elle n'est pas lisible par un svn d'origine.

Limites : pas d'accès `file://` ni `https://`, pas de svn:externals, pas de `svn patch` ni de fusion entre deux URL ; la résolution interactive des conflits se limite aux choix p, mf, tf et r.

<img width="640" height="480" alt="SVN : checkout dans une fenêtre OS/2" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SVN_CHECKOUT.png" />

<img width="640" height="480" alt="SVN : info en français" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SVN_INFO.png" />

<img width="640" height="480" alt="SVN : status et diff" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SVN_DIFF.png" />

<img width="640" height="480" alt="SVN : commit, update et blame" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SVN_COMMIT.png" />

<img width="640" height="480" alt="SVN : update et log -v" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SVN_UPDATE_LOG.png" />

Essai de contrôle (QEMU, carte e1000, svnserve sur l'ordinateur hôte) : <code>SVN co svn://10.0.2.2/repo/trunk T</code>, <code>ECHO ... >> LISEZ.TXT</code>, <code>SVN st</code>, <code>SVN diff</code>, <code>SVN ci -m ... --username ... --password ...</code> (révision 2 propagée, contenu vérifié sur l'hôte par <code>svn cat</code>), <code>SVN up</code> et <code>SVN log -v</code>. L'agent qui l'a écrit a comparé la sortie à celle du vrai svn 1.14.3, en svn:// et en http://, pour toutes les commandes de la liste.

<b>Nouveau : <code>svn /?</code>.</b> SVN accepte aussi <code>/?</code> pour son aide, comme les autres commandes d'OS2-Zero : <code>svn /?</code> donne l'aide générale, comme <code>svn help</code>, et <code>svn checkout /?</code> celle de checkout, comme <code>svn help checkout</code>. L'aide générale le rappelle par une ligne : « Sous OS2-Zero, 'svn /?' et 'svn &lt;sous-commande&gt; /?' donnent la même aide. » Essai dans QEMU : <code>svn /? | more</code> et <code>svn checkout /? | more</code>. Essai sous Linux (Free Pascal) : <code>svn /?</code> et <code>svn checkout /?</code>.

<img width="720" height="400" alt="OS2-Zero : svn /? dans une fenêtre de CMD.EXE" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SVN_AIDE.png" />

<b>Défauts d'OS2PC</b> trouvés en l'écrivant et contournés dans SVN.PAS : une fonction qui renvoie un <code>Char</code>, concaténée à une chaîne (<code>'[' + F(x) + ']'</code>), donne un octet faux ; une AnsiString renvoyée à travers plusieurs fonctions puis rangée dans un tableau d'enregistrements peut être libérée trop tôt (compteur de références trop bas d'une unité).

## Commande CVS : Zero CVS (CVS.PAS, nouveau, demande 301)

<b>Nouveau (demande 301).</b> <code>CVS.EXE</code> (source <a href="https://github.com/gladir/OS2-0/blob/main/CVS.PAS">CVS.PAS</a>, un seul fichier compilé par OS2PC, aussi compilable par Free Pascal pour les essais sous Linux) est <b>Zero CVS</b>, la commande <code>cvs</code> d'OS2-Zero : un clone de CVS 1.12 (Concurrent Versions System), écrit pour aller avec l'application Migration de VCS (demande 300). Il garde les sorties, les options et les codes de retour de cvs (en anglais, comme cvs, pour les scripts) ; l'aide (<code>cvs --help</code>, <code>cvs -H commande</code>, <code>cvs /?</code>, <code>cvs commande /?</code>) est en français. <code>cvs version</code> répond « Concurrent Versions System (CVS) 1.12.13 (client/server) - Zero CVS 1.0 ».
<ul>
	<li><b>Sous-commandes</b> : <code>init</code>, <code>import</code> (branche du fournisseur 1.1.1, étiquettes, « No conflicts created by this import »), <code>checkout</code> (<code>co</code>, <code>get</code> ; <code>-r</code>, <code>-D</code>, <code>-d</code>, <code>-A</code>, <code>-P</code>, <code>-p</code>), <code>update</code> (<code>up</code> ; fusion à trois voies avec marques de conflit, copie <code>.#fichier.révision</code>, fichiers perdus rétablis), <code>commit</code> (<code>ci</code> ; refusé tant qu'un conflit reste), <code>add</code>, <code>remove</code> (<code>rm</code> ; fichiers rangés dans <code>Attic</code>), <code>status</code> (<code>-v</code> : étiquettes), <code>log</code> et <code>rlog</code> (<code>-r</code>, <code>-b</code>, <code>-h</code>, <code>-N</code>...), <code>diff</code> (<code>-u</code>, <code>-c</code>, <code>-r</code>, code de retour 1 s'il y a des différences), <code>annotate</code> et <code>rannotate</code>, <code>tag</code> et <code>rtag</code> (<code>-b</code> : branche, <code>-d</code>, <code>-F</code>), <code>export</code>, <code>history</code>, <code>release</code>, <code>version</code>, <code>login</code> et <code>logout</code>. Options globales <code>-d</code>, <code>-q</code>, <code>-Q</code>, <code>-n</code>, <code>-f</code>, <code>-H</code>.</li>
	<li><b>Dépôt</b> : celui de cvs, un répertoire de fichiers RCS <code>,v</code> (deltas inverses sur le tronc, deltas avant sur les branches, numéros de branche « magiques », <code>Attic</code> pour les fichiers retirés, <code>CVSROOT/history</code>, <code>modules</code>, <code>val-tags</code>...). Un dépôt créé par Zero CVS est lu et modifié par le cvs d'origine et inversement. La copie de travail a ses répertoires <code>CVS</code> (<code>Root</code>, <code>Repository</code>, <code>Entries</code>, <code>Tag</code>), écrits en CR LF sous OS2-Zero comme le CVS d'OS/2. Le dépôt se donne par <code>-d</code>, par la variable <code>CVSROOT</code> ou par <code>CVS\Root</code> : <code>D:\ARCHIVES</code>, <code>:local:D:\ARCHIVES</code>, ou <code>:pserver:utilisateur@hôte[:port]/chemin</code>.</li>
	<li><b>Réseau</b> : client du protocole <b>pserver</b> (port 2401) ; <code>cvs login</code> demande le mot de passe sans l'afficher et l'écrit dans <code>.cvspass</code> (variable <code>CVS_PASSFILE</code>, sinon <code>HOME</code>, sinon <code>C:\.cvspass</code>) brouillé comme le fait cvs ; le mot de passe n'est jamais écrit en clair, ni à l'écran ni dans la trace du réseau (<code>SET CVS_ZERO_TRACE=fichier</code>, où la ligne du mot de passe est omise). L'auteur d'une révision est <code>USER</code>, <code>LOGNAME</code> ou <code>USERNAME</code>.</li>
	<li><b>Essais sous Linux</b> contre le cvs 1.12.13 d'origine : import, checkout, status, diff, commit, log, add, remove, tag, branche, fusion avec conflit, annotate, export, rtag, history sur un dépôt local ; le vrai cvs lit, modifie et valide dans un dépôt de Zero CVS, et Zero CVS dans un dépôt du vrai cvs ; mêmes sorties que cvs pour log, status -v, annotate, log -r, log -b et diff -c ; en pserver (serveur <code>cvs pserver</code> d'origine) : login (même <code>.cvspass</code> que cvs), import, checkout, status, diff, commit, add, remove, tag, update, annotate et version.</li>
	<li><b>Essais dans OS2-Zero</b> (QEMU, fenêtre OS/2, dépôt sur le disque virtuel D:) : la suite des captures ci-dessous, puis <code>cvs login</code>, <code>checkout</code>, <code>version</code> et <code>logout</code> contre le serveur pserver de l'ordinateur hôte (10.0.2.2). La commande s'emploie aussi en plein écran et dans une session SSH (sortie texte simple).</li>
	<li><b>Limites</b> : pas de serveur (<code>cvs pserver</code> n'est pas fourni), pas de méthode <code>:ext:</code> ni <code>:gserver:</code>, pas d'exécution des scripts de <code>CVSROOT/loginfo</code> et <code>commitinfo</code>, pas de <code>watch</code>, <code>edit</code>, <code>admin</code>, <code>rdiff</code> ni <code>ls</code>, pas de fusion <code>-j</code> (ignorée avec un avertissement) ; les fins de ligne des fichiers sont gardées telles quelles (pas de conversion CR LF comme CVSNT) ; quelques messages rares diffèrent de cvs (par exemple <code>cvs diff -r</code> sur un fichier retiré).</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : cvs init et cvs import dans une fenêtre OS/2" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CVS_IMPORT.png" />
<img width="640" height="480" alt="OS2-Zero : cvs checkout et les fichiers CVS\Entries, CVS\Root et CVS\Repository" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CVS_CHECKOUT.png" />
<img width="640" height="480" alt="OS2-Zero : cvs -q status" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CVS_STATUS.png" />
<img width="640" height="480" alt="OS2-Zero : cvs -q update et cvs diff -u" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CVS_DIFF.png" />
<img width="640" height="480" alt="OS2-Zero : cvs commit, cvs add et commit de la révision initiale" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CVS_COMMIT.png" />
<img width="640" height="480" alt="OS2-Zero : cvs log -r1.2 et cvs annotate" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CVS_LOG.png" />
<img width="640" height="480" alt="OS2-Zero : cvs tag REL1_1 et cvs status -v (étiquettes)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CVS_TAG.png" />
<img width="640" height="480" alt="OS2-Zero : cvs update dans une deuxième copie de travail, conflit marqué dans LISEZMOI.TXT" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CVS_UPDATE.png" />
<img width="640" height="480" alt="OS2-Zero : cvs login, checkout, version et logout sur un serveur pserver" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CVS_PSERVER.png" />
<img width="640" height="480" alt="OS2-Zero : cvs --help en français" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CVS_AIDE.png" />

## Commande HG : Zero Hg, clone de Mercurial (HG.PAS, nouveau, demande 301)

<b>Nouveau (demande 301).</b> <code>HG.EXE</code> (source <a href="https://github.com/gladir/OS2-0/blob/main/HG.PAS">HG.PAS</a>, un seul fichier compilé par OS2PC, aussi compilable par Free Pascal pour les essais sous Linux) est <b>Zero Hg</b>, la commande <code>hg</code> d'OS2-Zero : un clone de Mercurial, écrit pour aller avec l'application Migration de VCS (demande 300). Il garde les sous-commandes, les alias (<code>st</code>, <code>ci</code>, <code>up</code>, <code>co</code>, <code>rm</code>, <code>id</code>, <code>sum</code>, <code>in</code>, <code>out</code>...), les options principales, les sorties et les codes de retour de hg (0 ; 1 pour « nothing changed », « no changes found » ou des fichiers non résolus ; 255 pour « abort: ») ; l'aide (<code>hg help</code>, <code>hg help commande</code>, <code>hg commande --help</code>, <code>hg /?</code>) est en français. <code>hg version</code> répond « Mercurial Distributed SCM (version 6.9) » et nomme Zero Hg.
<ul>
	<li><b>Sous-commandes</b> : <code>init</code>, <code>clone</code> (<code>-U</code>, <code>-r</code>, <code>-u</code>), <code>add</code>, <code>addremove</code>, <code>forget</code>, <code>remove</code>, <code>status</code> (<code>-A</code>, <code>-mardui</code>, <code>--rev</code>, <code>--change</code> ; fichier <code>.hgignore</code> en <code>syntax: regexp</code> ou <code>glob</code>), <code>commit</code> (<code>-m</code>, <code>-l</code>, <code>-A</code>, <code>-u</code>, <code>-d</code>, <code>--close-branch</code> ; sans <code>-m</code>, l'éditeur : <code>HGEDITOR</code>, <code>[ui] editor</code>, <code>EDITOR</code>, sinon <code>C:\TEDIT.EXE</code>), <code>log</code> (<code>-r</code>, <code>-l</code>, <code>-v</code>, <code>--debug</code>, <code>-p</code>, <code>-G</code> : graphe, <code>-b</code>, <code>-u</code>, <code>-k</code>, <code>-M</code>, <code>-f</code>), <code>diff</code> (<code>-r</code>, <code>-c</code>, <code>--git</code>), <code>update</code> (<code>-C</code> ; les modifications locales sont fusionnées), <code>merge</code>, <code>resolve</code>, <code>revert</code> (copie <code>.orig</code>), <code>cat</code>, <code>manifest</code>, <code>files</code>, <code>annotate</code>, <code>branch</code>, <code>branches</code>, <code>tag</code> (<code>-l</code>, <code>--remove</code>), <code>tags</code>, <code>heads</code>, <code>parents</code>, <code>identify</code>, <code>summary</code>, <code>root</code>, <code>paths</code>, <code>config</code>, <code>pull</code>, <code>push</code>, <code>incoming</code>, <code>outgoing</code>, <code>serve</code>, <code>version</code>, <code>help</code>. Révisions : numéro, intervalle <code>A:B</code>, préfixe hexadécimal, étiquette, branche, <code>tip</code>, <code>.</code>, <code>null</code>. Options globales <code>-R</code>, <code>--cwd</code>, <code>-q</code>, <code>-v</code>, <code>--debug</code>, <code>-y</code>, <code>--config section.clé=valeur</code>.</li>
	<li><b>Dépôt</b> : celui de Mercurial. <code>.hg\requires</code> (<code>dotencode fncache generaldelta revlogv1 store</code>), <code>.hg\store\00changelog.i</code>, <code>00manifest.i</code>, <code>data\*.i</code> (revlogs de format 1, noms encodés comme Mercurial : majuscule → <code>_</code> + minuscule, <code>fncache</code>), <code>.hg\dirstate</code> (format 1), <code>.hg\branch</code>, <code>.hg\hgrc</code>, <code>.hgtags</code>, <code>.hg\localtags</code>. L'identifiant d'un changeset est le SHA-1 de ses parents et de son texte, comme dans Mercurial : un même changeset a le même identifiant dans Zero Hg et dans Mercurial. Zero Hg écrit des revlogs « inline » avec des deltas binaires non compressés et lit les morceaux compressés par zlib de Mercurial.</li>
	<li><b>Auteur</b> : <code>HGUSER</code>, sinon <code>[ui] username</code> du <code>.hg\hgrc</code> du dépôt, de <code>C:\MERCURIAL.INI</code> (OS2-Zero), de <code>mercurial.ini</code> ou <code>.hgrc</code> du répertoire <code>HOME</code>, sinon <code>EMAIL</code>.</li>
	<li><b>Échanges</b> : <code>clone</code>, <code>pull</code>, <code>push</code>, <code>incoming</code> et <code>outgoing</code> entre dépôts locaux (chemins ou <code>file://</code>, <code>[paths] default</code> écrit par <code>clone</code>) ; <code>clone</code> et <code>pull</code> aussi par <b>http://</b> (protocole de Mercurial : <code>capabilities</code>, <code>heads</code>, <code>known</code>, <code>getbundle</code>, changegroup version 1) depuis un <code>hg serve</code> ou un serveur Mercurial ; <code>hg serve [-p port]</code> (port 8000 par défaut) sert un dépôt en lecture (<code>capabilities</code>, <code>heads</code>, <code>known</code>, <code>lookup</code>, <code>branchmap</code>, <code>batch</code>, <code>getbundle</code>, page HTML de l'historique) ; Ctrl+C l'arrête (« interrupted! »), en plein écran comme dans une fenêtre OS/2.</li>
	<li><b>Essais sous Linux</b> contre Mercurial 7.2 (dépôts créés avec <code>--config format.revlog-compression=zlib</code>) : un dépôt fait par Zero Hg passe <code>hg verify</code> du vrai Mercurial ; le vrai hg y lit l'historique, y valide (deltas compressés) et Zero Hg relit ces changesets ; mêmes sorties que hg pour status (-A, -i, --rev, --change), log (-v, --debug, -r, -b, -k, -G, -q), diff (-r, -c, --git), annotate, heads, branches, tags, manifest (--debug, -v), summary, identify, parents, cat, files ; push et pull locaux, fusion (avec et sans conflit), resolve ; <code>clone</code> et <code>pull</code> de Zero Hg depuis <code>hg serve</code> de Mercurial, et <code>hg clone</code>, <code>hg pull</code> du vrai Mercurial depuis <code>hg serve</code> de Zero Hg (<code>hg verify</code> sans erreur).</li>
	<li><b>Essais dans OS2-Zero</b> (QEMU, fenêtre OS/2, disque virtuel D:) : la suite des captures ci-dessous (init, add, commit, log, status, diff, tag, log -G, clone, update vers une révision plus ancienne, help, version) ; <code>hg clone http://10.0.2.2:8613/</code> depuis le <code>hg serve</code> de Mercurial sur l'ordinateur hôte (8 changesets, deux branches) ; <code>hg serve -v</code> dans OS2-Zero, cloné depuis l'hôte par le vrai Mercurial (redirection de port de QEMU), <code>hg verify</code> sans erreur ; affichage aussi vérifié en plein écran.</li>
	<li><b>Limites</b> : pas de compression zstd (format par défaut des Mercurial récents : un tel dépôt est refusé avec un message ; créer le dépôt avec <code>--config format.revlog-compression=zlib</code>), pas de dirstate-v2, pas de bundle2, pas de push par HTTP ni par SSH, pas d'extensions, pas de revsets (seulement les formes ci-dessus), pas de signets (bookmarks), pas de phases (tout est public), pas de suivi des copies et des renommages ; <code>log -G</code> suit l'algorithme de Mercurial pour les historiques linéaires, les branches et les fusions simples.</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : hg init, status, add, commit et log dans une fenêtre OS/2" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/HG_INIT.png" />
<img width="640" height="480" alt="OS2-Zero : hg status, hg diff et hg commit" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/HG_DIFF.png" />
<img width="640" height="480" alt="OS2-Zero : hg tag puis hg log -G (graphe)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/HG_LOG.png" />
<img width="640" height="480" alt="OS2-Zero : hg clone, hg update 1 (révision plus ancienne), hg identify, hg update" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/HG_CLONE.png" />
<img width="640" height="480" alt="OS2-Zero : hg serve -v cloné par le Mercurial d'origine, arrêté par Ctrl+C" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/HG_SERVE.png" />
<img width="640" height="480" alt="OS2-Zero : hg help commit, hg help pull et hg version" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/HG_AIDE.png" />

<b>Défauts d'OS2PC</b> trouvés en écrivant Zero CVS et Zero Hg et contournés dans CVS.PAS et HG.PAS : une AnsiString temporaire passée à un paramètre <code>Const ... : AnsiString</code> n'est pas comptée ; si la fonction appelée la range dans son résultat ou dans une variable locale, elle est libérée à la fin de l'instruction de l'appelant (une variable de l'appelant prenait le contenu d'un fichier lu ensuite) : les deux programmes passent les AnsiString par valeur. Une suite de constantes de chaîne concaténées (<code>'...' + '...'</code>) est réunie par le compilateur en une seule chaîne coupée à 255 caractères : les longues listes commencent par <code>StrClone('') + ...</code>. Côté noyau, la date « FILETIME » rendue par la recherche de fichiers porte en fait la date et l'heure DOS (mot haut <code>OS2T</code>) : Zero CVS et Zero Hg la décodent.

## Commande GREP (GREP.PAS)


La commande <b>GREP</b> (<code>GREP.EXE</code>, invite de commandes) cherche des motifs dans des fichiers ou dans son entrée standard. C'est le portage de <code>/bin/grep</code> du dépôt <b>LINUX-0</b> (<code>KERNEL32/USR/GREP.PAS</code>) ; Grep pour OS2Zero (<code>ZGREP.EXE</code>, fenêtre de Presentation Manager) avait déjà repris son moteur d'expressions régulières, mais il manquait la commande elle-même.
<ul>
	<li><b>Motifs</b> : expressions régulières de base (par défaut) ou étendues (<code>-E</code> : <code>| + ? {n,m} ()</code>), chaînes fixes (<code>-F</code>), plusieurs motifs (<code>-e</code>, <code>-f fichier</code>), sans égard à la casse (<code>-i</code>), mot entier (<code>-w</code>), ligne entière (<code>-x</code>), lignes sans le motif (<code>-v</code>).</li>
	<li><b>Sortie</b> : numéros de ligne (<code>-n</code>), décalage en octets (<code>-b</code>), nombre de lignes (<code>-c</code>), noms des fichiers trouvés ou non (<code>-l</code>, <code>-L</code>), seulement la partie trouvée (<code>-o</code>), contexte (<code>-A</code>, <code>-B</code>, <code>-C</code>), au plus N lignes (<code>-m</code>), silencieux (<code>-q</code>) ; un fichier binaire donne « Fichier binaire X : motif trouvé » (<code>-a</code> pour le lire comme du texte). Les options à la DOS de l'ancien GREP (<code>/I /V /N /C /L /W /X</code>) restent acceptées ; <code>GREP /?</code> affiche l'aide.</li>
	<li><b>Fichiers</b> : CMD.EXE ne développe pas les jokers, GREP le fait (<code>GREP -n Begin *.PAS</code>, <code>GREP mot C:\DOC\*.TXT</code>) et écrit alors le nom du fichier devant chaque ligne ; <code>-r</code> parcourt un dossier et ses sous-dossiers, et <code>GREP -r mot *.PAS</code> n'y lit que les fichiers <code>.PAS</code> (<code>--include</code>, <code>--exclude</code>, <code>--exclude-dir</code> aussi).</li>
	<li><b>Entrée standard</b> : sans fichier, GREP se place à droite d'un tube (<code>DIR *.EXE | SORT | GREP -i "^z"</code>, <code>TYPE A.TXT | GREP -B 1 revoir</code>) ou après une redirection (<code>GREP Paris &lt; A.TXT</code>) ; au clavier, Ctrl+Z puis Entrée termine la saisie.</li>
	<li><b>OS/2</b> : le CR des lignes CR LF n'appartient pas à la ligne (<code>$</code> et <code>-x</code> fonctionnent), les lignes écrites finissent par CR LF, noms de fichiers sans égard à la casse, chemins avec <code>\</code> ; code de retour 0 (trouvé), 1 (rien) ou 2 (erreur), pour <code>IF ERRORLEVEL</code>. Messages en français.</li>
	<li><b>Portage</b> : les appels système de Linux-0 (<code>SysOpen</code>, <code>SysRead</code>, <code>SysOpenDir</code>...) sont remplacés par une petite couche sur le noyau (<code>CreateFileA</code>, <code>ReadFile</code>, <code>WriteFile</code>, <code>GetFileAttributesA</code>, <code>FindFirst</code>) ; le moteur lit la ligne par un pointeur au lieu de <code>Mem[0:x]</code>. Un seul fichier source, compilé par OS2PC.</li>
	<li><b>CMD.EXE</b> : un <code>|</code> ou un <code>&gt;</code> entre guillemets fait maintenant partie du paramètre (<code>GREP -E "^(Begin|End)" B.PAS</code>) ; avant, CMD y voyait un tube.</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : la commande GREP dans une fenêtre OS/2 (joker, expression étendue, -r -l, après un tube, contexte -B)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/GREP_EXEMPLES.png" />

<img width="640" height="480" alt="OS2-Zero : aide de la commande GREP (GREP /?)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/GREP_AIDE.png" />

Essais faits dans OS2-Zero (QEMU, console série et fenêtre OS/2) : <code>-i</code>, <code>-n</code> avec <code>TG\*.TXT</code>, <code>-c -v</code>, <code>-E "^(Begin|End)"</code>, <code>-x "y = 7"</code>, <code>-w -o -E "[0-9]+"</code>, <code>-r -l -i</code>, <code>-r -n monde *.TXT</code>, <code>DIR *.EXE | GREP -i -c "\.exe"</code>, <code>DIR *.EXE | SORT | GREP -i "^z" | WC -l</code>, <code>-B 1</code> et <code>-A 1</code>, <code>GREP Paris &lt; A.TXT</code>, <code>"fichier$"</code> sur un fichier CR LF, code de retour avec <code>IF ERRORLEVEL 1</code>, fichier absent, dossier sans <code>-r</code>, expression invalide (<code>"(ab"</code>), fichier binaire, saisie au clavier terminée par Ctrl+Z, <code>GREP /?</code>.

## Corrections : fenêtres OS/2, clavier, SORT, FIND et OS2PC


Défauts relevés pendant le portage de Bash, corrigés ensuite :
<ul>
	<li><b>Fenêtre OS/2 (PMVIOP.DLL)</b> : les 80 colonnes de l'écran d'une session sont visibles. Sur un écran de 640 points, 80 cellules de 8 points plus le cadre et la barre de défilement ne tenaient pas : la fenêtre cachait les dernières colonnes (77 visibles dans la fenêtre de Bash, 78 dans celle de CMD.EXE), parce que le <code>WM_SIZE</code> de la première mise en place recalculait le nombre de colonnes avant que la largeur de la barre de défilement soit rajoutée. Les cellules font maintenant 7 points quand les colonnes ne tiennent pas en 8 points : le glyphe 8 × 16 perd sa dernière colonne, presque toujours vide (les caractères semi-graphiques restent jointifs) ; la sélection à la souris, le curseur et le menu suivent la nouvelle largeur. Sur un écran plus large (800 × 600 et plus), les cellules restent de 8 points.</li>
	<li><b>Focus du clavier (PMWIN.DLL)</b> : quand la fenêtre active est détruite (fin de Bash en fenêtre, <code>EXIT</code> dans une fenêtre OS/2...), <code>WinDestroyWindow</code> active la fenêtre de premier niveau qui était dessous (message <code>WM_ACTIVATE</code>, barre de titre) et lui rend le focus (sa zone client, ou le contrôle qui l'avait) : le dossier du bureau obéit de nouveau aux flèches et à Entrée sans clic.</li>
	<li><b>Ctrl+flèches (runtime d'OS2PC)</b> : <code>ReadKey</code> rend les codes du BIOS pour Ctrl et une touche de déplacement, comme Turbo Pascal sous DOS : Ctrl+← 115, Ctrl+→ 116, Ctrl+Origine 119, Ctrl+Fin 117, Ctrl+Pg.préc. 132, Ctrl+Pg.suiv. 118, Ctrl+↑ 141, Ctrl+↓ 145, Ctrl+Inser 146, Ctrl+Suppr 147. Avant, il rendait le code de balayage de la touche seule : en plein écran, Ctrl+← déplaçait d'un caractère dans Bash au lieu d'un mot. Les programmes compilés par OS2PC en profitent après une nouvelle compilation (c'est le cas de tout le CD).</li>
	<li><b>SORT</b> : un fichier absent donne « Fichier introuvable : NOM » et le code de retour 2, au lieu de « Runtime error 2 ».</li>
	<li><b>FIND</b> : option <code>/C</code> (nombre de lignes trouvées, par fichier : <code>-------- A.TXT : 3</code> ; seul le nombre pour l'entrée standard : <code>DIR | FIND /C "EXE"</code>), plusieurs fichiers et jokers avec leur répertoire (<code>FIND "Begin" C:\SRC\*.PAS</code>), fichier absent signalé, entrée standard vide sans ligne fantôme, code de retour 0 (trouvé), 1 (rien) ou 2 (erreur) pour <code>IF ERRORLEVEL</code>. L'aide (<code>FIND /?</code>) décrit <code>/C</code>.</li>
	<li><b>OS2PC, appel d'une procédure inconnue</b> : <code>Inconnue(3);</code> ne donnait qu'un avertissement (l'appel partait n'importe où) et <code>Inconnue;</code> seul ne donnait rien (l'instruction était ignorée). Les deux sont refusés comme un identificateur non déclaré, avec le numéro de ligne : « identificateur(s) non declare(s) (ligne) : INCONNUE(6) », puis « erreur 3 ».</li>
	<li><b>OS2PC, accolade dans un commentaire</b> : en Turbo Pascal, les commentaires <code>{ }</code> ne s'imbriquent pas ; un commentaire qui contient <code>${nom}</code> (bash) ou <code>{a,b}</code> se termine à la première <code>}</code>, et la suite du commentaire était lue comme du code, sans message clair (fausses « erreur 3 » sur des constantes déclarées plus loin). Une <code>}</code> hors d'un commentaire est maintenant une erreur, qui nomme le commentaire en cause : « le commentaire { } ouvert ligne 3 contient une '{' (ligne 3) : il se termine a la premiere '}' (ligne 3) ; les commentaires { } ne s'imbriquent pas (ecrire (* *) ou retirer l'accolade) », puis « '}' sans '{' ligne 4 ». Les modes <code>{$MODE FPC}</code> et <code>{$MODE OBJFPC}</code> imbriquent toujours les commentaires, comme Free Pascal.</li>
	<li><b>OS2PC, caractère <code>^Z</code></b> : après <code>=</code> et devant <code>;</code> ou <code>)</code>, <code>^Z</code> était toujours pris pour un type pointeur (<code>Type P = ^T;</code>) : <code>Until S = ^Z;</code> (EDLIN), <code>If (C = ^C) Then</code> ou <code>Const Fin = ^Z;</code> comparaient à autre chose que le caractère 26. Ce n'est plus un type que dans une section <code>Type</code>.</li>
	<li><b>Ce que ces contrôles ont trouvé dans le dépôt</b> : BROWSER appelait une procédure <code>FpuQuiet</code> qui n'existe pas (appel retiré : le mot de contrôle x87 est déjà chargé juste avant) ; COMP appelait <code>CursorOff</code> et <code>CursorOn</code>, propres à l'unité Crt de Free Pascal (déclarées vides pour OS2PC) ; des commentaires de CSDEV, ZGREP, WEBDEV, IRCCLI et PMWIN contenaient des accolades (<code>{expr}</code>, <code>{m,n}</code>, <code>{id, cb, ab}</code>...) et se terminaient trop tôt (réécrits sans accolades). Tous les programmes du CD se compilent avec ces contrôles.</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : fenêtre OS/2 qui montre les 80 colonnes (ligne de 79 chiffres, FIND /C sur un tube et sur plusieurs fichiers)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/FENETRE_80COL.png" />

Essais faits dans OS2-Zero (QEMU, console série, plein écran et fenêtre) : une fenêtre OS/2 montre les 80 colonnes (<code>ECHO</code> de 79 chiffres, invite comprise) ; après <code>exit</code> dans Bash en fenêtre ou en plein écran, le dossier Système OS2-Zero reprend le clavier (flèches sans clic) ; dans Bash plein écran, <code>echo abc def</code> corrigé par Ctrl+← et Ctrl+→ donne <code>YabcZ Xdef</code> (déplacements d'un mot) ; <code>FIND /C "e" F1.TXT</code> (4), <code>FIND /C /I "BEGIN" F*.PAS F1.TXT</code> (2 et 0), <code>DIR *.EXE | FIND /C "EXE"</code> (272), <code>FIND /N "an" &lt; F1.TXT</code>, <code>IF ERRORLEVEL</code> après FIND sans résultat (1) et sur un fichier absent (2), <code>SORT ABSENT.TXT</code> (« Fichier introuvable », code 2) ; un programme d'essai compilé par OS2PC : <code>If S = ^Z</code>, <code>C := ^A</code> (1), <code>Repeat ... Until S = ^Z</code> (3 tours), <code>Type P = ^T</code> et <code>Const K = ^Z</code> (26).

## Commande HELP de CMD.EXE : toutes les commandes

<b>Corrigé.</b> <code>HELP</code> ne montrait que les commandes internes de CMD.EXE : GREP, IPCONFIG, XCOPY, FORMAT et les autres programmes en mode texte n'y étaient pas. HELP affiche maintenant deux listes :
<ul>
	<li>« Commandes internes de CMD.EXE » ;</li>
	<li>« Commandes externes » : les 69 commandes en mode texte livrées sur le CD (APPEND, ARJ, ATTRIB, BACKUP, BASH, CHKDSK, CURL, FDISK, FORMAT, GREP, IPCONFIG, MEM, MODE, PING, SORT, UNZIP, WGET, XCOPY...), une ligne chacune. Une commande n'est montrée que si son programme est présent (C:\NOM.EXE, ou dans le répertoire de CMD.EXE).</li>
</ul>
Quand la sortie n'est pas redirigée, la liste s'arrête à chaque écran plein (« Presse une touche pour continuer (Echap : fin)... » ; Échap ou Q arrête la liste). Les descriptions trop longues sont coupées entre deux mots, la suite étant placée sous la description. <code>HELP commande</code> donne l'aide d'une commande interne, comme avant, et maintenant aussi celle d'une commande externe : <code>HELP GREP</code> lance <code>GREP /?</code>. <code>HELP | MORE</code> et <code>HELP &gt; AIDE.TXT</code> donnent la liste sans pause.

<img width="640" height="480" alt="OS2-Zero : HELP dans une fenêtre OS/2, page des commandes externes (GREP, IPCONFIG...)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CMD_HELP.png" />

<img width="640" height="480" alt="OS2-Zero : HELP GREP affiche l'aide de la commande GREP" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CMD_HELP_GREP.png" />

<b>Corrigé (OS2PC, FindFirst).</b> En faisant cette liste, on a trouvé un défaut du runtime d'OS2PC. <code>FindFirst</code> (unité Dos) n'avait qu'un handle de recherche et ne fermait pas la recherche précédente quand elle n'avait pas été menée jusqu'au bout, et <code>FindClose</code> ne faisait rien. Chaque test d'existence d'un fichier par FindFirst (comme la fonction FileExist de CMD.EXE) gardait donc une recherche ouverte dans le noyau. Après une soixantaine de recherches, FindFirst échouait : HELP s'arrêtait à VMDISK, et une session de CMD.EXE ouverte longtemps finissait par ne plus trouver ses fichiers. Maintenant, FindFirst ferme d'abord la recherche précédente, et FindClose la ferme vraiment. Tous les programmes sont recompilés avec ce runtime.

Essayé dans OS2-Zero (QEMU, fenêtre OS/2) : HELP montre les deux listes page par page jusqu'à XDFCOPY ; HELP GREP et HELP IPCONFIG affichent l'aide de ces commandes.

<b>Corrigé (descriptions décalées).</b> Les quatorze désassembleurs ajoutés à la liste des commandes externes (DIS6502, DIS6809, DIS8080, DISCRAY1, DISDCU, DISEXE, DISNT, DISOBJ, DISOVL, DISPAK, DISPCODE, DISPRG, DISSYS, DISZ80) n'avaient pas reçu de description : le tableau des descriptions de CMD.PAS avait 14 lignes de moins que celui des noms, et HELP montrait à partir de DIS6502 la description d'une autre commande (« Comparer deux disquettes » pour DIS6502… « Copier une disquette par un fichier image » pour SQLCMD, rien pour les dernières). Chaque désassembleur a maintenant sa ligne, à sa place dans l'ordre alphabétique, et la commande <b>ST</b> (Zero Scream Tracker) est ajoutée entre SQLCMD et SUBST. Essayé dans QEMU (HELP par la console COM1) : DIS6502 « Désassembleur du MOS 6502 », DISOBJ « Analyser et désassembler un fichier objet .OBJ », SQLCMD, ST et SUBST avec leur propre description.

<b>Nouveau (demande 250).</b> WEBSRV (Serveur Web) est dans la liste des commandes externes : <code>HELP WEBSRV</code> affiche l'aide de <code>WEBSRV /?</code> (voir [Serveurs](Serveurs#ligne-de-commande--websrv--nouveau-demande-250)).

<b>Nouveau (demande 273).</b> La liste des commandes externes de HELP contient <b>HTOP</b> (« Processus, processeur et mémoire en direct (façon htop ; SSH) ») ; <code>HELP HTOP</code> et <code>VIEW CMDREF HTOP</code> (page HTOP de la Référence des commandes) décrivent la commande.

<b>Nouveau (demande 301).</b> La liste des commandes externes de HELP contient <b>CVS</b> (« Zero CVS : gestion de versions CVS (checkout, update, commit, pserver) ») et <b>HG</b> (« Zero Hg : gestion de versions Mercurial (clone, commit, log, pull, push) ») ; la Référence des commandes a leurs pages (<code>VIEW CMDREF CVS</code>, <code>VIEW CMDREF HG</code>). Voir [Commande CVS](#commande-cvs--zero-cvs-cvspas-nouveau-demande-301) et [Commande HG](#commande-hg--zero-hg-clone-de-mercurial-hgpas-nouveau-demande-301).

## %VARIABLE% à l'invite de CMD.EXE et avec CMD /C (nouveau)

CMD.EXE remplace maintenant les <code>%VARIABLE%</code> d'une ligne tapée à l'invite ou donnée par <code>CMD /C</code>, comme le CMD.EXE d'OS/2 et de Windows (avant, seulement dans les fichiers de commandes). <code>ECHO %PATH%</code> ou <code>SET PATH=%PATH%;D:\OUTILS</code> marchent donc à l'invite. Une variable absente ou vide reste écrite telle quelle, et <code>%%</code> et <code>%0</code> à <code>%9</code> ne sont pas touchés (ils ne servent que dans les fichiers de commandes et dans FOR). Les scripts de npm de style Windows (<code>"hello": "echo %npm_package_name%"</code>) passent par <code>CMD /C</code> et voient ainsi leurs valeurs.

HELP liste aussi les commandes <b>NODE</b>, <b>NPM</b> et <b>NPX</b> de Zero Node.js quand elles sont installées.

HELP liste aussi <b>TSC</b>, le compilateur TypeScript, entre TREE et TURBO (demande 269 ; 126 commandes externes dans la table <code>ExtCmdName</code> de CMD.PAS) : « Compilateur TypeScript (JavaScript, exécutables OS/2, Windows et DOS) ». <code>HELP TSC</code> affiche l'aide de <code>TSC /?</code>, et la Référence des commandes a une page TSC (<code>VIEW CMDREF TSC</code> : syntaxe, options <code>--init</code>, <code>-p</code>, <code>--target</code>, <code>--outDir</code>, <code>--noEmit</code>, <code>--noCheck</code>, <code>--declaration</code>, <code>--sourceMap</code>, <code>--watch</code>, cibles natives <code>/T:OS2</code>, <code>/T:WIN</code>, <code>/T:DOS</code>, codes de sortie et exemples). Essai (QEMU, console COM1) : <code>HELP</code> montre TSC avec sa description entre TREE et TURBO, sans décalage des descriptions suivantes ; <code>HELP TSC</code> affiche l'aide de TSC.

HELP liste aussi <b>HC</b> (entre GREP et HOST) et <b>RC</b> (entre QP et REPLACE) depuis la demande 272 : la table <code>ExtCmdName</code> de CMD.PAS compte maintenant 128 commandes externes ; voir [HC et RC](#commandes-hc-et-rc--aide-winhelp-et-ressources-dos2-et-de-windows-hcpas-et-rcpas).

HELP liste aussi <b>RUBYC</b>, le compilateur Ruby, entre RESTORE et RUSTC (demandes 266 et 266B ; 130 commandes externes avec PL1C, TSC, HC et RC) : « Compilateur Ruby (exécutables OS/2, Windows et DOS) ». <code>HELP RUBYC</code> affiche l'aide de <code>RUBYC /?</code>, et la Référence des commandes a sa page (<code>VIEW CMDREF RUBYC</code> : options <code>/T:OS2</code>, <code>/T:WIN</code>, <code>/T:DOS</code>, <code>/O:</code>, <code>/I:</code>, <code>/SYNTAX</code>, codes de sortie et exemples).

HELP liste aussi <b>SASS</b>, le compilateur SCSS vers CSS, entre RUSTC et SETVER (demande 272 ; la table <code>ExtCmdName</code> de CMD.PAS compte maintenant 131 commandes externes) : « Compilateur SCSS (Sass) vers CSS : feuilles de style pour le Web ». <code>HELP SASS</code> affiche l'aide de <code>SASS /?</code>, et la Référence des commandes a sa page (<code>VIEW CMDREF SASS</code> : options, ce que comprend SASS, codes de sortie et exemples) ; voir [SASS](#commande-sass--compilateur-scss-vers-css-sasspas).

HELP liste aussi <b>PERL</b> (Zero Perl) et <b>CPAN</b> (Zero CPAN) quand ils sont installés (demande 219 ; 122 commandes externes dans la table <code>ExtCmdName</code> de CMD.PAS). La Référence des commandes (<code>VIEW CMDREF PERL</code>, <code>VIEW CMDREF CPAN</code>) a une page pour chacune.

HELP liste aussi <b>UPTIME</b> (demande 388), entre UNZIP et VMDISK, avec la description « Temps écoulé depuis le démarrage du système (clone de uptime) » (une entrée de plus dans la table <code>ExtCmdName</code> de CMD.PAS), et, parmi les commandes internes, entre TIME et TRACE, la ligne de l'alias prédéfini <b>TPC</b> (demande 387) ; <code>HELP TPC</code> donne l'aide courte de l'alias.

## CMD /K : la commande, puis l'invite (nouveau)

CMD.EXE reconnaît maintenant <code>/K</code>, comme le CMD.EXE d'OS/2. <code>CMD /K commande paramètres...</code> exécute la commande, puis garde l'invite ouverte dans la même fenêtre ; <code>EXIT</code> la ferme. <code>CMD /C commande</code> exécute la commande puis se termine, comme avant. Avec <code>/K</code>, la bannière « Operating System/2 Command Interpreter » s'affiche avant la commande, pour que la sortie de celle-ci reste visible. <code>CMD /?</code> décrit les deux options.

<b>Corrigé</b> : jusqu'ici, CMD.EXE répondait « Parametre non reconnu : /K » puis s'arrêtait. Or l'Explorateur OS2-Zero lançait déjà <code>CMD /K CHKDSK X:</code> pour <b>Vérifier maintenant…</b> (onglet Outils des propriétés d'un lecteur) ; ce bouton fonctionne maintenant. L'Explorateur se sert aussi de <code>/K</code> pour <a href="Applications-principales#explorateur-os2-zero-explorerpas">Git clone... et SVN Checkout...</a> : la fenêtre garde la sortie de Git ou de SVN.

<img width="720" height="400" alt="OS2-Zero : CMD /K lancé par l'Explorateur (git clone), l'invite reste ouverte après la commande" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/EXPLORER_GITCLONE_FAIT.png" />

## Commandes enchaînées de CMD.EXE : &, && et || (nouveau)

CMD.EXE accepte maintenant plusieurs commandes sur une même ligne, comme le CMD.EXE d'OS/2 : à l'invite, avec <code>CMD /C</code> ou <code>CMD /K</code>, et dans les fichiers de commandes (.CMD, .BAT).

<table>
	<tr><th>Ligne</th><th>Effet</th></tr>
	<tr><td><code>A &amp; B</code></td><td>exécute A, puis B</td></tr>
	<tr><td><code>A &amp;&amp; B</code></td><td>exécute B seulement si A a réussi (code de retour 0)</td></tr>
	<tr><td><code>A || B</code></td><td>exécute B seulement si A a échoué (code de retour différent de 0, ou commande introuvable)</td></tr>
	<tr><td><code>^&amp;</code></td><td>un <code>&amp;</code> écrit tel quel (<code>ECHO a ^&amp; b</code> affiche « a &amp; b ») ; entre guillemets, <code>&amp;</code> et <code>|</code> ne séparent rien</td></tr>
</table>

Une commande interne qui ne fixe pas de code de retour (ECHO, CD, SET...) compte comme réussie. Les <code>%VARIABLE%</code> de chaque commande sont remplacées au moment où elle s'exécute, et <b>%ERRORLEVEL%</b> (quand aucune variable de ce nom n'existe) donne le code de retour du dernier programme : <code>MONPROG &amp; ECHO code %ERRORLEVEL%</code> affiche celui de MONPROG. Un tube garde sa place dans une commande : <code>ECHO p | FIND "p" &amp; ECHO fin</code> fonctionne. Entre les commandes enchaînées, CMD n'ajoute pas de ligne vide ; il n'en met qu'une à la fin, comme pour une commande seule.

<b>Corrigé</b> : plusieurs programmes lançaient une commande dans une fenêtre OS/2 avec <code>CMD /C commande /C PAUSE</code>, pour garder la fenêtre ouverte à la fin. Or <code>/C</code> prend tout le reste de la ligne comme une seule commande : « /C PAUSE » devenait un paramètre de la commande, il n'y avait pas de pause et la fenêtre disparaissait aussitôt. Ces programmes passent maintenant par <code>&amp; PAUSE</code> : <a href="Programmes-Developer-Kit#pascal-developer-pasdevpas-et-dossier-developer-kit">Pascal Developer</a> (Exécuter d'un programme console), <a href="Programmes-Système#north-commander-appsncpas--gestionnaire-de-fichiers-à-deux-panneaux">North Commander</a> (commande lancée dans une fenêtre), <a href="Programmes-Developer-Kit#zero-gw-basic-appsgwbasicpas">Zero GW-BASIC</a> et Zero QBasic (<code>SHELL "commande"</code>), et PMREXX (<code>ADDRESS CMD</code>).

Essayé dans OS2-Zero (QEMU, console série) : <code>echo un &amp; echo deux</code> affiche les deux lignes ; <code>nexiste &amp;&amp; echo OK || echo ECHEC</code> affiche « ECHEC » ; <code>echo x &amp;&amp; echo y</code> affiche les deux ; <code>nexiste &amp; echo code %ERRORLEVEL%</code> affiche « code 1 » ; <code>echo a ^&amp; b</code> affiche « a &amp; b » et <code>echo "x &amp; y"</code> garde les guillemets ; <code>cmd /C echo debut &amp; echo %ERRORLEVEL% &amp; echo fin</code> affiche les trois lignes.

<b>Corrigé (demande 252) : %ERRORLEVEL% dans un fichier de commandes.</b> À l'invite et avec <code>CMD /C</code>, <code>%ERRORLEVEL%</code> donnait bien le code de retour du dernier programme ; dans un fichier <code>.CMD</code>, la ligne passait par une autre fonction (celle qui remplace aussi <code>%0</code> à <code>%9</code>), qui le remplaçait par une chaîne vide. Les deux suivent maintenant la même règle : une variable d'environnement nommée ERRORLEVEL garde la priorité, sinon c'est le code de retour. Essayé dans OS2-Zero (QEMU, console série) : un fichier de commandes qui lance <code>find "zzz" c:\lf.txt</code> (rien de trouvé) puis <code>echo %ERRORLEVEL%</code> affiche 1, <code>IF ERRORLEVEL 1</code> est vrai, puis après <code>find "deux" c:\lf.txt</code> il affiche 0.

<b>Corrigé (demande 318) : %* dans un fichier de commandes.</b> Dans un fichier <code>.CMD</code> ou <code>.BAT</code>, <code>%*</code> n'était pas remplacé : il fallait écrire <code>%1 %2 ... %9</code>, et un dixième paramètre était perdu (les scripts installés par PIP en souffraient). <code>%*</code> donne maintenant <b>tous les paramètres</b>, tels qu'ils ont été tapés (guillemets compris), sans le nom du fichier ; comme dans CMD.EXE de Windows, SHIFT ne le change pas. Autre défaut corrigé au passage : un paramètre entre guillemets compte pour un seul (<code>T a "b c" d</code> : <code>%2</code> vaut <code>"b c"</code> ; il valait <code>"b</code>). L'aide de CALL (<code>CALL /?</code>) cite <code>%*</code>. Les scripts que PIP crée pour les points d'entrée des paquets (<code>D:\PYTHON38\Scripts\NOM.CMD</code>) utilisent maintenant <code>%*</code>. Essayé dans OS2-Zero (QEMU, console série) : un fichier de commandes qui affiche <code>%*</code>, <code>%1</code>, <code>%2</code>, <code>%9</code>, puis <code>%*</code> et <code>%1</code> après SHIFT, appelé avec 13 paramètres dont <code>"b c"</code>, sans paramètre, et par <code>CALL T318 un deux</code> ; <code>%%</code> et <code>%COMSPEC%</code> inchangés ; un fichier <code>@C:\PYTHON3.EXE D:\A.PY %*</code> appelé avec 12 paramètres : Python reçoit les 12, dont <code>douze treize</code> en un seul ; <code>pip install tabulate</code> écrit <code>tabulate.CMD</code> avec <code>%*</code>.

<b>Corrigé (CMD /C et CMD /K : guillemets et code de retour).</b> Défaut relevé en écrivant PHP Developer (demande 251) :
<ul>
	<li>CMD refaisait la commande qui suit <code>/C</code> ou <code>/K</code> à partir des paramètres déjà découpés, sans leurs guillemets. <code>CMD /C ECHO "a=6&amp;b=7"</code> coupait donc au <code>&amp;</code>. CMD prend maintenant la ligne de commande brute (<code>GetCommandLineA</code>) après le premier <code>/C</code> ou <code>/K</code> hors des guillemets. Des guillemets qui entourent toute la commande sont retirés, comme dans CMD.EXE : <code>CMD /C "ECHO x &amp; ECHO y"</code> exécute les deux commandes.</li>
	<li>Le code de retour de la commande devient celui de CMD.EXE : après <code>CMD /C WEBSRV /PSP erreur.php</code>, <code>%ERRORLEVEL%</code> vaut 1.</li>
</ul>
Essayé dans OS2-Zero (QEMU, console série) :
<ul>
	<li><code>cmd /c echo "a=6&amp;b=7"</code> affiche <code>"a=6&amp;b=7"</code> ; <code>cmd /c "echo x &amp; echo y"</code> affiche x puis y ;</li>
	<li><code>cmd /c websrv /PSP formul.php "a=6&amp;b=7"</code> rend 42 ; <code>cmd /c websrv /PSP erreur.php</code> donne <code>%ERRORLEVEL%</code> 1, et une page sans erreur donne 0 ;</li>
	<li><code>cmd /k echo "q&amp;r"</code> affiche <code>"q&amp;r"</code> puis l'invite, et <code>exit</code> revient à la session d'avant.</li>
</ul>

## Commande PSCRIPT : interpréteur PascalScript (PSCRIPT.PAS)

<b>Nouveau.</b> <b>PSCRIPT</b> (PSCRIPT.EXE, source [PSCRIPT.PAS](https://github.com/gladir/OS2-0/blob/main/PSCRIPT.PAS)) est le portage pour OS2-Zero de la commande PSCRIPT du dépôt DEV-COOLS : un interpréteur de <b>PascalScript</b> en mode console. <code>PSCRIPT script.psc [arguments]</code> lit le script en mémoire et l'exécute directement, une instruction par ligne ; le bloc principal est le <code>BEGIN ... END.</code> qui n'appartient à aucune procédure.

<ul>
<li><b>Langage</b> : variables créées à la première affectation (les déclarations <code>Var</code>, <code>Type</code> et <code>Array[a..b]</code> sont lues pour <code>Low</code> et <code>High</code>) ; nombres réels et chaînes, <code>True</code>, <code>False</code>, Variant ; <code>+ - * / div mod</code>, comparaisons, parenthèses ; <code>If ... Then ... Else If ... Else</code>, <code>For ... To/DownTo</code>, <code>While</code>, <code>Repeat ... Until</code>, <code>Case ... Of ... Else</code>, <code>Try ... Except</code>, <code>Exit</code> ; procédures et fonctions du script (paramètres par valeur, <code>Const</code> et <code>Var</code>, <code>Result</code>, récursion).</li>
<li><b>Fonctions intégrées</b> : <code>IntToStr</code>, <code>FloatToStr</code>, <code>VarToStr</code>, <code>Length</code>, <code>Low</code>, <code>High</code>, <code>UpperCase</code>, <code>LowerCase</code>, <code>Copy</code>, <code>Pos</code>, <code>SetLength</code>, <code>Write</code>, <code>WriteLn</code> ; objet <code>WScript</code> d'un hôte ActiveScript : <code>WScript.Echo</code>, <code>WScript.Arguments.Count</code>, <code>WScript.Arguments.Item(n)</code>, <code>WScript.ScriptName</code>, <code>WScript.FullName</code>.</li>
<li><b>Erreurs</b> : une division par zéro ou une routine inconnue est interceptée par <code>Try ... Except</code> ; sinon le script s'arrête sur « erreur d'exécution » avec le code de sortie 1 (aussi pour un fichier introuvable).</li>
<li><b>Apports du portage</b> : <code>Write</code> et <code>WriteLn</code> (avec plusieurs expressions séparées par des virgules) en plus de <code>WScript.Echo</code> ; <code>Begin</code> à la fin de la ligne de contrôle (<code>While X Do Begin</code>, <code>For ... Do Begin</code>, <code>If X Then Begin</code>, <code>Else Begin</code>) — dans l'original, seule la première instruction du corps était exécutée et la boucle ne finissait pas ; aide (<code>PSCRIPT /?</code>, aussi par <code>HELP PSCRIPT</code>) en français avec les accents.</li>
<li><b>North Commander</b> : Entrée sur un fichier <code>.PSC</code> l'exécute avec PSCRIPT.</li>
<li><b>Exemples</b> dans <code>C:\PSCRIPT</code> : les 13 exemples de DEV-COOLS (01HELLO, 02CALCUL, 03CHAINE, 04COND, 05BOUCLE, 06TABLX, 07PROC, 08FONCT, 09ENREG, 10ARGS, 11VARIAN, 12EXCEPT, 13EXIT) et 14BLOCS (apports du portage). Les exemples 14 à 16 de DEV-COOLS (objets Database, DatabaseConnection et RecordSet) appartiennent à l'hôte PascalScript de l'EDI DEVENV de DEV-COOLS, pas à cette commande : ils ne sont pas livrés.</li>
</ul>

Essayé dans OS2-Zero (QEMU) : les 14 exemples donnent la même sortie qu'avec la commande d'origine compilée par Free Pascal sous Linux ; 14BLOCS (boucles imbriquées avec <code>Begin</code> en fin de ligne) donne la somme 18 ; un fichier introuvable donne ERRORLEVEL 1.

<img width="640" height="480" alt="PSCRIPT : 14BLOCS.PSC, 10ARGS.PSC et 03CHAINE.PSC dans une fenêtre OS/2" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PSCRIPT.png" />
<img width="640" height="480" alt="PSCRIPT : HELP PSCRIPT" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PSCRIPT_AIDE.png" />

<b>Nouveau (HELP).</b> La liste « Commandes externes » de <code>HELP</code> montre maintenant aussi PSCRIPT et les compilateurs ADAC, COBOLC, CPPC, F77C, MODULA2C et OBERONC (88 commandes).

## Commande CSCRIPT : hôte de script VBScript (CSCRIPT.PAS)

<b>Nouveau.</b> <b>CSCRIPT</b> (CSCRIPT.EXE, source [CSCRIPT.PAS](https://github.com/gladir/OS2-0/blob/main/CSCRIPT.PAS)) est le portage pour OS2-Zero de la commande CSCRIPT du dépôt DEV-COOLS, un clone de l'hôte de script en mode console de Windows (Windows Script Host 5.812). <code>CSCRIPT [options] script.vbs [arguments]</code> lit le script VBScript en mémoire et l'interprète directement, instruction par instruction.

<ul>
<li><b>Langage</b> : <code>Dim</code>, <code>ReDim [Preserve]</code>, <code>Erase</code>, <code>Set</code>, <code>Let</code>, <code>LSet</code>, <code>RSet</code>, tableaux (<code>Array</code>, <code>LBound</code>, <code>UBound</code>, <code>For Each</code>) ; <code>If ... Then ... ElseIf ... Else ... End If</code> (bloc ou une ligne), <code>Select Case</code>, <code>For ... To ... Step ... Next</code>, <code>Do [While|Until] ... Loop [While|Until]</code>, <code>While ... Wend</code>, <code>Exit Do/For/Sub/Function</code> ; <code>Sub</code> et <code>Function</code> (<code>ByVal</code>, <code>ByRef</code>, <code>Static</code>), <code>Call</code> ; plusieurs instructions par ligne avec <code>:</code>, suite de ligne <code>_</code>, commentaires <code>'</code> et <code>Rem</code>.</li>
<li><b>Opérateurs</b> : <code>^ - * / \ Mod + &amp; = &lt;&gt; &lt; &gt; &lt;= &gt;= Is Not And Or Xor Eqv Imp</code>, avec les priorités de VBScript ; <code>True</code>, <code>False</code>, <code>Nothing</code>, <code>Empty</code>, <code>Null</code>, constantes <code>1E3</code>, <code>&amp;HFF</code>, <code>&amp;O17</code>.</li>
<li><b>Fonctions</b> (67) : Abs, Asc, CBool, CDbl, Chr, CInt, CLng, CStr, Date, DateSerial, Day, Hex, Hour, InStr, Int, IsArray, IsNumeric, LCase, Left, Len, LTrim, Mid, MsgBox et InputBox (posées dans la console), Now, Oct, Right, Rnd, Sqr, StrComp, String, Time, Trim, UBound, UCase, Val, VarType, Weekday, Year...</li>
<li><b>Objets</b> : <code>WScript</code> (<code>Echo</code>, <code>Quit</code>, <code>Sleep</code>, <code>StdOut.Write</code>, <code>StdOut.WriteLine</code>, <code>Arguments.Count</code>, <code>Arguments(n)</code>, <code>ScriptName</code>, <code>FullName</code>) et <code>Err</code> (<code>Number</code>, <code>Description</code>, <code>Clear</code>, <code>Raise</code>) avec <code>On Error Resume Next</code> et <code>On Error GoTo 0</code>.</li>
<li><b>Options de l'hôte</b> : <code>//B</code> (mode lot), <code>//Nologo</code>, <code>//Logo</code>, <code>//T:secondes</code> (délai maximal), <code>//E:VBScript</code>, <code>//I</code>, <code>//D</code>, <code>//X</code>, <code>//Job:</code>, <code>//H:</code>, <code>//S</code>, <code>//U</code>, <code>//?</code> (aide, aussi par <code>HELP CSCRIPT</code>). Code de sortie : celui de <code>WScript.Quit n</code>, 1 en cas d'erreur ou de fichier introuvable.</li>
<li><b>Exemples</b> dans <code>C:\CSCRIPT</code> : les 13 exemples de DEV-COOLS (01HELLO, 02CALCUL, 03CHAINE, 04COND, 05BOUCLE, 06TABLX, 07FONCT, 08SUBS, 09DATES, 10CONV, 11ERREUR, 12ARGS, 13ALEA) et 14SELECT (apports du portage). Dans North Commander, Entrée sur un fichier <code>.VBS</code> l'exécute avec CSCRIPT.</li>
</ul>

<b>Corrigé dans le portage</b> (défauts de l'original trouvés en exécutant ses exemples) :
<ul>
<li><code>a Mod b</code> ne marchait pas : le mot <code>Mod</code> n'était jamais reconnu (<code>100 Mod 37</code> donnait 100 au lieu de 26) ;</li>
<li><code>WScript.Echo</code> coupait ses arguments à chaque virgule, même entre parenthèses : <code>Left(Trim(texte), 6)</code> affichait « 6 » au lieu de « Gladir » (de même <code>Right</code> et <code>Mid</code> dans 03CHAINE) ;</li>
<li><code>And</code>, <code>Or</code>, <code>Xor</code>, <code>Eqv</code>, <code>Imp</code> et <code>^</code> n'étaient pas compris, et <code>Select Case</code> n'existait pas ; les comparaisons rendent maintenant <code>True</code>/<code>False</code> comme VBScript ;</li>
<li>un <code>If ... Then instruction</code> d'une seule ligne placé dans un bloc <code>If</code> était compté comme un bloc (le <code>End If</code> correspondant était faux) ;</li>
<li>les nombres s'affichent comme VBScript (123.75 et non 123.75000000 ; <code>Rnd</code> en simple précision) ; <code>CLng</code> arrondit ; une division par zéro est l'erreur 11 (interceptée par <code>On Error Resume Next</code>) ; <code>Option Explicit</code> est accepté ; les messages d'erreur donnent le fichier et la ligne.</li>
</ul>

Essayé dans OS2-Zero (QEMU) : les 14 exemples s'exécutent ; 02CALCUL donne <code>a MOD b = 26</code>, 03CHAINE « Gladir », « VBScript » et « com », 10CONV <code>CDbl = 123.75</code> ; 14SELECT (Select Case, And, Mod, ^, objet Err) donne les résultats attendus ; un fichier introuvable donne ERRORLEVEL 1.

<img width="640" height="480" alt="CSCRIPT : 14SELECT.VBS et 03CHAINE.VBS dans une fenêtre OS/2" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CSCRIPT.png" />
<img width="640" height="480" alt="CSCRIPT : HELP CSCRIPT" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CSCRIPT_AIDE.png" />

<b>Nouveau (HELP).</b> La liste « Commandes externes » de <code>HELP</code> montre aussi le compilateur Rust RUSTC (90 commandes), et la Référence des commandes (<code>HELP RUSTC</code>, CMDREF.INF) a sa page : syntaxe, cibles, options et codes de sortie.

<b>Nouveau (HELP, demande 270).</b> La liste « Commandes externes » de <code>HELP</code> montre aussi le compilateur PL/I PL1C, entre PING et PMSHELL (129 commandes externes avec TSC, HC et RC), et la Référence des commandes (CMDREF.INF) a sa page : syntaxe, cibles, options, exemples ; <code>HELP PL1C</code> à l'invite affiche l'aide de <code>PL1C /?</code>.

<b>Nouveau (HELP, demande 386).</b> La liste « Commandes externes » de <code>HELP</code> montre aussi le compilateur Jovial 73 JOVIALC, entre JOIN et KEYB (139 commandes externes), et la Référence des commandes (CMDREF.INF) a sa page : syntaxe, cibles, options, langage accepté, exemples (<code>VIEW CMDREF JOVIALC</code>) ; <code>HELP JOVIALC</code> à l'invite affiche l'aide de <code>JOVIALC /?</code>. Voir <a href="Programmes-Developer-Kit#jovialc--compilateur-jovial-73-demande-386">JOVIALC</a>.

## Masques sans extension : DIR A*. et DIR *. (corrigé)

<b>Corrigé.</b> <code>DIR a*.</code> ne trouvait rien (« Les 0 fichier(s) ») sur un disque dur ou sur le disque virtuel D:, alors que <code>DIR ADA.*</code> trouvait le répertoire ADA. Sous OS/2 et MS-DOS, un masque terminé par un point désigne les noms <b>sans extension</b>. La cause n'était ni dans CMD.EXE ni dans DosFindFirst : CMD passe le masque tel quel, et le noyau le confie au système de fichiers de l'unité. La comparaison du CD-ROM et du disque virtuel du noyau (<code>MatchMask</code>, partie 11 de <code>OS2KRNL.PAS</code>) séparait déjà le nom et l'extension. En revanche, les FSD comparaient le nom entier au masque : « ADA » ne contient pas de point, donc <code>A*.</code> ne pouvait pas lui correspondre. Les FSD concernés sont HPFS.IFS, FAT32.IFS et NTFS.IFS (<code>Glob</code> et <code>MatchMask</code>). SMB.IFS et VBOXSF.IFS, eux, acceptaient au contraire tous les noms en A, extensions comprises.

Les cinq FSD suivent maintenant les mêmes règles que le noyau, celles d'OS/2 :
<ul>
<li><code>*</code> et <code>*.*</code> : tous les noms, avec ou sans extension ;</li>
<li>un masque terminé par un point (<code>*.</code>, <code>A*.</code>, <code>A?.</code>) : seulement les noms sans point (<code>.</code> et <code>..</code> restent listés par <code>DIR *.</code>, comme sous OS/2) ;</li>
<li><code>NOM.*</code> accepte aussi <code>NOM</code> (extension vide) ;</li>
<li><code>?</code> remplace un caractère, ou aucun en fin de nom ou devant le point : <code>A?.TXT</code> trouve <code>A.TXT</code> et <code>AB.TXT</code> (aussi dans le noyau, pour le CD-ROM).</li>
</ul>

Toutes les commandes qui cherchent des fichiers profitent de ces règles : <code>DIR</code>, <code>COPY</code> (<code>COPY *. \ADA</code>), <code>FOR</code>, <code>IF EXIST</code>, les programmes qui appellent DosFindFirst. <b>Nouveau en même temps</b> : <code>DEL</code> et <code>ERASE</code> acceptent les masques (<code>DEL A*.</code>, <code>DEL ADA\*.TMP</code>). Ils suppriment les fichiers qui conviennent, jamais les répertoires, et affichent « N fichier(s) supprimé(s) ». Comme sous OS/2, <code>DEL *.*</code> demande d'abord une confirmation (O/N). Les paramètres de CMD peuvent aussi être <b>entre guillemets</b> : <code>MD "Mon dossier"</code>, <code>CD "Mon dossier"</code>, <code>DIR "C:\Mes textes\*.TXT"</code>. Les guillemets sont enlevés et les espaces entre guillemets ne séparent plus les paramètres.

Essais faits dans OS2-Zero (QEMU, console série et fenêtre OS/2). Sur le CD-ROM, <code>DIR A*.</code> donne les 6 répertoires ACCES, ADA, AMIGA, ANYMP4, ASMDEV et ATARIST. Sur D: (HPFS) avec ADA, ABC.D, AB, AC.TXT, A.TXT et B :
<ul>
<li><code>DIR A*.</code> : AB et ADA ; <code>DIR *.</code> : AB, ADA et B ; <code>DIR A?.</code> : AB ; <code>DIR A?.TXT</code> : A.TXT et AC.TXT ;</li>
<li><code>DIR *</code>, <code>DIR *.*</code> et <code>DIR A*</code> : les 6 noms ; <code>DIR ADA</code> et <code>DIR \ADA\*.*</code> : le contenu de ADA ; <code>DIR *.TXT</code> : A.TXT et AC.TXT ; <code>DIR *.EXE</code> sur C: : inchangé ;</li>
<li><code>COPY *. \ADA</code> : AB et B copiés ; <code>DEL A*.</code> : 1 fichier supprimé (AB, le répertoire ADA reste) ; <code>DEL ADA\*.</code> : 2 fichiers supprimés.</li>
</ul>

<img width="640" height="480" alt="DIR A*. (noms sans extension) puis DIR A*.* sur le disque virtuel HPFS, dans une fenêtre OS/2" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CMD_DIR_SANS_EXT.png" />

## Complétion des noms par Tab dans CMD.EXE (nouveau)

<b>Nouveau.</b> À l'invite de CMD.EXE, <b>Tab</b> complète le dernier mot de la ligne avec un nom de fichier ou de répertoire, comme dans les invites modernes : <code>CD \AT</code> puis Tab donne <code>CD \ATARIST\</code>.
<ul>
<li>Le mot est pris du dernier espace (ou <code>&lt;</code>, <code>&gt;</code>, <code>|</code>), hors guillemets, jusqu'au curseur. Sa partie jusqu'au dernier <code>\</code> ou <code>:</code> est le répertoire où chercher : chemin relatif (<code>ADA\B</code>), absolu (<code>\AT</code>) ou avec l'unité (<code>C:\CONF</code>, <code>D:Mo</code>). Le reste est le début du nom ; majuscules et minuscules sont confondues.</li>
<li>S'il y a plusieurs noms, les <b>Tab</b> suivants les font défiler dans l'ordre alphabétique et reviennent au premier après le dernier ; <b>Maj+Tab</b> les fait défiler en arrière. C'est le comportement de cmd.exe de Windows. Tab sur un mot vide propose tous les noms du répertoire courant.</li>
<li>Un répertoire reçoit <code>\</code> à la fin. S'il est le seul nom possible, le Tab suivant continue dans ce répertoire.</li>
<li>Un nom avec des espaces est mis entre guillemets : <code>CD Mo</code> puis Tab donne <code>CD "Mon dossier\"</code>. CMD enlève les guillemets des paramètres.</li>
<li>Le texte après le curseur est gardé. Toute autre touche arrête le défilement. Les flèches, l'historique (KEYS), F3 et Échap ne changent pas.</li>
</ul>

La complétion est faite par l'éditeur de ligne du noyau (<code>ReadLine</code>, partie 6 de <code>OS2KRNL.PAS</code>), celui qui gère déjà les flèches et l'historique. Elle marche donc de la même façon en plein écran, dans une fenêtre OS/2 (PMVIOP) et sur la console série COM1. CMD.EXE la demande pour son invite par <code>KrnTaskCtl 124</code> (P1 = 1 oui, 0 non, autre valeur : lire l'état), réglage propre à chaque processus. Les programmes que CMD lance (SORT, FIND, un programme qui lit une ligne) ne l'ont pas : chez eux, Tab reste ignoré comme avant. À chaque Tab, le noyau relit le répertoire (<code>TabNext</code> : FindFirstFileA, FindNextFileA et FindClose, sur le CD-ROM comme sur les FSD) et retient le nom qui suit le précédent dans l'ordre alphabétique. Il ne garde aucune liste, parce qu'une autre session peut lire une ligne pendant l'attente du clavier. Sur la console série, Maj+Tab n'existe pas, mais Tab marche.

Essais faits dans OS2-Zero (QEMU) :
<ul>
<li>En plein écran (« Invite de commandes OS/2 ») : <code>CD \AT</code>, puis Tab, Tab et Maj+Tab donnent <code>\ATARIST\</code>, <code>\ATARIST.EXE</code> et de nouveau <code>\ATARIST\</code> ; Entrée change de répertoire.</li>
<li>Dans une « Fenêtre OS/2 » : les mêmes essais, plus les suivants. <code>CD Mo</code> puis Tab, sur D:, donne <code>CD "Mon dossier\"</code> et entre dans le répertoire. <code>DIR A</code> puis Tab, Tab, Tab donne AB, <code>ADA\</code> puis <code>ADA.TXT</code>. <code>DIR ADA\B</code> puis Tab donne <code>ADA\BONJOUR.ADB</code>, et <code>TYPE C:\CONF</code> puis Tab donne <code>C:\CONFIG.SYS</code>. Haut et Gauche rappellent et corrigent toujours une ligne.</li>
<li>Sur la console série COM1 : les mêmes complétions, avec l'écho corrigé par le terminal. Dans <code>SORT</code> lancé par CMD, Tab ne complète rien.</li>
</ul>

<img width="640" height="480" alt="Complétion par Tab dans une fenêtre OS/2 : CD \ATARIST\, CD &quot;Mon dossier\&quot;, DIR ADA.TXT, TYPE C:\CONFIG.SYS" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CMD_TAB.png" />

## CMD.EXE en plein écran : défilement, scintillement et Ctrl+C (corrigé)

<b>Corrigé (lignes du bas qui ne changeaient plus).</b> CMD.EXE garde la ligne bleue « OS/2 … Type HELP = aide » en haut de l'écran et fait défiler le reste dans une fenêtre de texte (<code>Window</code> de Crt). Pour en fixer le bas, <code>HomeMessage</code> (appelé par CLS) et la ligne d'aide (<code>$I</code> de PROMPT) utilisaient <code>Hi(WindMax)</code>, numéroté à partir de 0 : la fenêtre perdait une ligne à chaque CLS. Après quelques CLS, un DIR ne défilait plus que sur une partie de l'écran, et les lignes du bas gardaient d'anciens textes (« [C:\]cls », « Le volume… »). Le nombre de lignes de l'écran est maintenant lu une seule fois au démarrage (<code>CmdRows</code>), et le défilement va toujours jusqu'à la 25<sup>e</sup> ligne.

<b>Corrigé (scintillement de DIR).</b> Le défilement d'une fenêtre de texte passe par <code>ScrollConsoleScreenBufferA</code> du noyau. Cette fonction effaçait d'abord tout le rectangle dans la mémoire vidéo, puis y recopiait les lignes déplacées : l'écran se vidait un instant à chaque ligne affichée, ce qui se voit surtout sous VirtualBox, où chaque écriture en mémoire vidéo coûte cher. Le noyau n'efface plus que les cellules que la destination ne recouvre pas, puis recopie chaque ligne d'un seul coup.

<b>Nouveau (Ctrl+C et Ctrl+Break).</b> Une longue sortie de <code>DIR</code> (toutes les formes : normale, <code>/2</code>, <code>/W</code>) ou de <code>TYPE</code> s'arrête par <b>Ctrl+C</b> ou <b>Ctrl+Break</b> (Ctrl+Pause) : CMD.EXE affiche <code>^C</code> et revient à l'invite. Le noyau note l'appui pour la session au premier plan (<code>KrnKbdCtl 11</code>, voir [Amorce et noyau](Amorce-et-noyau)), ce qui laisse les autres touches tapées d'avance dans le tampon pendant la liste. Après l'interruption, CMD vide le tampon du clavier (le ^C lui-même).

Essais dans QEMU, en plein écran, avec le nouveau noyau et le nouveau CMD.EXE :
<ul>
<li>Quatre CLS de suite puis <code>DIR C:\</code> : la liste occupe les 25 lignes, jusqu'à l'invite en bas. Avec l'ancien noyau et l'ancien CMD.EXE, elle s'arrêtait vers la 18<sup>e</sup> ligne.</li>
<li>40 captures d'écran prises pendant le défilement de <code>DIR C:\</code> : aucune ne montre de zone vide. Dans QEMU, l'écriture en mémoire vidéo est trop rapide pour que l'ancien scintillement se voie ; l'essai qui compte est sous VirtualBox.</li>
<li><code>DIR C:\</code> suivi aussitôt de Ctrl+C, puis de Ctrl+Pause : la liste s'arrête au bout d'une vingtaine de fichiers avec <code>^C</code>, et la commande <code>VER</code> tapée ensuite s'exécute normalement.</li>
</ul>

<img width="640" height="480" alt="CMD.EXE plein écran : DIR C:\ sur les 25 lignes après plusieurs CLS" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CMD_DIR25.png" />
<img width="640" height="480" alt="CMD.EXE plein écran : DIR C:\ interrompu par Ctrl+C (^C)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CMD_CTRLC.png" />

## Commandes ALIAS, UNALIAS et HISTORY de CMD.EXE (nouveau, demandes 233 et 234)

<b>Nouveau (demande 233).</b> CMD.EXE (session plein écran, fenêtre OS/2, console série COM1 et SSH) a maintenant les commandes internes <b>ALIAS</b> et <b>UNALIAS</b>, comme 4DOS. Un alias est un raccourci de commande : quand le premier mot d'une commande est le nom d'un alias, CMD.EXE le remplace par la valeur de l'alias avant de l'exécuter.

<pre>
ALIAS [/P] [/R fichier [fichier...]] [nom[=][valeur]]
UNALIAS [/Q] [/R fichier [fichier...]] nom [nom...] | *
</pre>

<table>
	<tr><th>Ligne</th><th>Effet</th></tr>
	<tr><td><code>ALIAS</code></td><td>la liste triée des alias, sous la forme <code>nom=valeur</code> ; <code>/P</code> : pause à chaque page (« Presse une touche pour continuer (Echap : fin)... », Échap ou Q arrête la liste ; pas de pause quand la sortie est redirigée)</td></tr>
	<tr><td><code>ALIAS nom=valeur</code> ou <code>ALIAS nom valeur</code></td><td>définit (ou redéfinit) l'alias ; majuscules et minuscules confondues dans le nom</td></tr>
	<tr><td><code>ALIAS nom</code></td><td>affiche la valeur de l'alias (« Alias introuvable : nom » et code de retour 1 s'il n'existe pas)</td></tr>
	<tr><td><code>ALIAS nom=</code>, <code>UNALIAS nom</code></td><td>supprime l'alias ; <code>UNALIAS *</code> les supprime tous, <code>UNALIAS /Q</code> ne signale pas un alias introuvable, <code>UNALIAS /R fichier</code> supprime les alias nommés dans le fichier</td></tr>
	<tr><td><code>ALIAS /R fichier [...]</code></td><td>charge les lignes <code>nom=valeur</code> des fichiers ; les lignes vides et les commentaires (<code>;</code>, <code>#</code>, <code>REM</code>, <code>::</code>) sont ignorés, une ligne peut commencer par <code>ALIAS </code></td></tr>
	<tr><td><code>*nom</code></td><td>exécute la commande <code>nom</code> sans remplacer d'alias (<code>*DIR</code> quand DIR est un alias)</td></tr>
</table>

Règles du remplacement (relevées dans <code>AliasExpand</code> et <code>RunSeg</code> de CMD.PAS) :
<ul>
	<li>Le remplacement se fait à l'invite, avec <code>CMD /C</code> et <code>CMD /K</code>, dans les fichiers de commandes, pour chaque commande d'une ligne enchaînée (<code>&amp;</code>, <code>&amp;&amp;</code>, <code>||</code>), après <code>IF</code> et <code>FOR</code>, et à droite d'un tube (<code>TYPE F | MAJ</code> avec <code>ALIAS MAJ=SORT</code>).</li>
	<li><code>%1</code> à <code>%9</code> dans la valeur sont les paramètres de la commande, <code>%0</code> le nom de l'alias. Comme dans 4DOS, les paramètres jusqu'au plus grand <code>%n</code> utilisé sont consommés et les suivants sont ajoutés à la fin (<code>ALIAS E2=ECHO [%2]</code> puis <code>E2 un deux trois</code> affiche « [deux] trois »). <code>%&amp;</code> ou <code>%*</code> : tous les paramètres ; <code>%n&amp;</code> : le paramètre n et les suivants (rien n'est alors ajouté) ; <code>%%</code> : un %. Sans %, les paramètres suivent la valeur. Les <code>%VARIABLE%</code> de la valeur sont remplacées au moment de l'exécution.</li>
	<li>Les redirections et le tube de la commande (<code>&lt;</code>, <code>&gt;</code>, <code>&gt;&gt;</code>, <code>|</code>) restent à la fin de la commande obtenue : <code>D C:\*.SYS &gt; LISTE.TXT</code>.</li>
	<li>Une valeur peut contenir plusieurs commandes séparées par <code>&amp;</code>, <code>&amp;&amp;</code> ou <code>||</code>. Pour les taper avec ALIAS, mettre la valeur entre accents graves, comme dans 4DOS : <code>ALIAS CC=`CLS &amp; DIR /W`</code> (les accents graves protègent aussi <code>|</code>, <code>&lt;</code> et <code>&gt;</code> : <code>ALIAS VOIR=`TYPE %1 | MORE`</code>), ou écrire <code>^&amp;</code>. Sur une ligne ALIAS, <code>%&amp;</code> et <code>%n&amp;</code> ne séparent pas les commandes.</li>
	<li>Un alias peut en appeler un autre (8 niveaux au plus), mais jamais lui-même : le nom d'un alias en cours de remplacement n'est plus remplacé. <code>ALIAS DIR=DIR /P</code> donne donc la commande interne DIR /P, et deux alias qui s'appellent l'un l'autre s'arrêtent sur « Programme introuvable » au lieu de boucler.</li>
	<li>Le nom d'un alias ne contient ni espace ni <code>= &lt; &gt; | " / &amp; % ^ `</code>, ne commence pas par <code>*</code> et a 40 caractères au plus ; 128 alias au plus.</li>
</ul>

<b>Alias prédéfinis.</b> Au démarrage, CMD.EXE définit sept alias ; aucun ne cache une commande existante (TPC s'efface devant un vrai programme TPC), et on peut les redéfinir ou les supprimer :
<table>
	<tr><th>Alias</th><th>Valeur</th></tr>
	<tr><td><code>EXCEL</code></td><td><code>EXCELSIO</code> : lance le tableur Excelsior (demandé)</td></tr>
	<tr><td><code>WORD</code></td><td><code>WORDIUM</code> : lance le traitement de texte WorDium</td></tr>
	<tr><td><code>PHP</code></td><td><code>WEBSRV /PSP</code> : exécute un programme PHP en ligne de commande (demande 354)</td></tr>
	<tr><td><code>PYTHON</code></td><td><code>PYTHON3</code> : lance l'interpréteur Python 3 (demande 364)</td></tr>
	<tr><td><code>TPC</code></td><td><code>OS2PC -tp7 -CD</code> : compile un programme Turbo Pascal 7 en exécutable MS-DOS, comme TPC.EXE de Turbo Pascal 7 (demande 387)</td></tr>
	<tr><td><code>..</code></td><td><code>CD ..</code> : remonte d'un répertoire</td></tr>
	<tr><td><code>...</code></td><td><code>CD ..\..</code> : remonte de deux répertoires</td></tr>
</table>

<b>Nouveau (demande 354) : alias PHP.</b> <code>PHP fichier.php paramètres</code> remplace <code>WEBSRV /PSP fichier.php paramètres</code> : le programme PHP est exécuté par le PHP du Serveur Web, en ligne de commande, comme avec l'interpréteur <code>php</code> d'autres systèmes (<code>$argv</code>, <code>STDIN</code>, code de sortie de <code>exit(n)</code> dans ERRORLEVEL : voir le [PHP du Serveur Web](Serveurs)). Les paramètres et les redirections suivent : <code>PHP C:\PHP\BONJOUR.PHP</code>, <code>PHP CAT.PHP -n &lt; A.TXT</code>. Comme les autres alias prédéfinis, il ne cache aucune commande (il n'y a pas de PHP.EXE) et se redéfinit ou se supprime (<code>UNALIAS PHP</code>) ; <code>ALIAS /?</code> le cite.

<b>Nouveau (demande 364) : alias PYTHON.</b> L'interpréteur Python 3 d'OS2-Zero s'appelle <code>PYTHON3.EXE</code> ; taper <code>python</code>, par habitude, donnait « commande ou nom de fichier incorrect ». CMD.EXE définit maintenant l'alias <code>PYTHON=PYTHON3</code> : <code>python</code> ouvre l'invite interactive, <code>python fichier.py paramètres</code> exécute un programme, et les options passent telles quelles (<code>python -c "..."</code>). Comme pour tout alias, seul le premier mot de la commande est remplacé : <code>CD PYTHON</code> va toujours dans le répertoire d'exemples <code>C:\PYTHON</code>. L'alias se redéfinit ou se supprime (<code>UNALIAS PYTHON</code>), <code>*PYTHON</code> l'évite, et <code>ALIAS /?</code> le cite. Essai (QEMU, Fenêtre OS/2 et console COM1) : <code>ALIAS PYTHON</code> affiche <code>PYTHON3</code> ; <code>python C:\PYTHON\BONJOUR.PY</code>, <code>python -c "..."</code> et <code>python</code> (invite <code>&gt;&gt;&gt;</code>) marchent ; <code>CD PYTHON</code> donne <code>[C:\PYTHON]</code>.

<img width="640" height="480" alt="OS2-Zero : python tapé dans une Fenêtre OS/2 lance PYTHON3 (alias prédéfini PYTHON=PYTHON3)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CMD_ALIAS_PYTHON.png" />

<b>Fichier d'alias.</b> Ensuite, CMD.EXE lit le fichier nommé par la variable <code>ALIASFILE</code>, sinon <code>C:\ALIAS.LST</code> s'il existe (même format que <code>ALIAS /R</code>). <code>ALIAS &gt; C:\ALIAS.LST</code> garde donc les alias de la session pour les suivantes. Les alias valent pour l'interpréteur courant : un CMD.EXE lancé depuis celui-ci (<code>CMD /C</code>, une autre fenêtre) repart des alias prédéfinis et du fichier ; les alias tapés dans une session ne passent pas aux autres sans ce fichier.

<img width="640" height="480" alt="OS2-Zero : ALIAS dans une fenêtre OS/2 (alias avec %1 et deux commandes, UNALIAS, liste triée)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CMD_ALIAS.png" />

<img width="640" height="480" alt="OS2-Zero : EXCEL tapé dans une fenêtre OS/2 ouvre Excelsior (alias prédéfini EXCEL=EXCELSIO)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CMD_ALIAS_EXCEL.png" />

<img width="720" height="400" alt="OS2-Zero : ALIAS /P en plein écran, pause à la fin de la première page" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CMD_ALIAS_P.png" />

<b>Nouveau (demande 234).</b> La commande interne <b>HISTORY</b>, comme celle de 4DOS, affiche et modifie l'historique des commandes. C'est celui de l'éditeur de ligne du noyau : les flèches haut et bas rappellent exactement les lignes que HISTORY montre, y compris celles ajoutées par <code>/A</code> et <code>/R</code>.

<pre>
HISTORY [/A commande] [/F] [/P] [/R fichier]
</pre>

<ul>
	<li><code>HISTORY</code> : la liste, la plus ancienne en premier (la ligne HISTORY qui vient d'être tapée est la dernière) ; <code>/P</code> : pause à chaque page.</li>
	<li><code>/A commande</code> : ajoute la commande (le reste de la ligne) à l'historique, comme si elle avait été tapée.</li>
	<li><code>/F</code> : efface l'historique (le rappel reste actif).</li>
	<li><code>/R fichier</code> : ajoute les lignes du fichier (une commande par ligne, lignes vides ignorées). <code>HISTORY &gt; fichier</code> garde l'historique, <code>HISTORY /R fichier</code> le reprend.</li>
	<li>Les options se suivent : <code>HISTORY /F /R C:\HIST.TXT</code> remplace l'historique par le fichier.</li>
</ul>

L'historique garde maintenant les <b>64</b> dernières lignes (16 avant), de 127 caractères au plus ; une ligne égale à la précédente n'est gardée qu'une fois. Il est commun aux sessions en mode texte (plein écran, fenêtres OS/2, console série) ; <code>KEYS OFF</code> le vide et arrête le rappel. Côté noyau, <code>KrnTaskCtl 98</code> (qui servait déjà à <code>KEYS LIST</code>) accepte deux nouvelles valeurs de P1 : <code>-2</code> ajoute la ligne ASCIIZ donnée en P2 (procédure <code>HistAdd</code>, la même que celle de l'éditeur de ligne) et <code>-3</code> vide l'historique.

<img width="640" height="480" alt="OS2-Zero : HISTORY, HISTORY /A et HISTORY | FIND dans une fenêtre OS/2 ; la flèche haut rappelle la ligne ajoutée par /A" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CMD_HISTORY.png" />

<img width="720" height="400" alt="OS2-Zero : HISTORY /P en plein écran après HISTORY /R" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CMD_HISTORY_P.png" />

<b>Nouveau (demande 293) : <code>HISTORY | EDIT</code>.</b> L'historique s'ouvre dans l'éditeur EDIT, dans une fenêtre OS/2 comme en plein écran : EDIT lit son entrée standard quand elle est redirigée et qu'aucun fichier n'est donné, et la met dans un document <code>SANSNOM1</code> (voir <a href="#nouveau-demande-293--history--edit-lentrée-standard-dans-léditeur">EDIT</a>).

<b>Nouveau (demande 307) : <code>HISTORY EDIT</code>.</b> La même chose sans tube à taper : <code>HISTORY EDIT</code> ouvre l'historique dans EDIT, en plein écran dans une session plein écran, dans la fenêtre dans une fenêtre OS/2, et dans le terminal (console série, SSH). Voir <a href="#history-edit--lhistorique-dans-léditeur-demande-307">HISTORY EDIT</a>.

HELP liste ALIAS, HISTORY et UNALIAS ; <code>ALIAS /?</code>, <code>UNALIAS /?</code> et <code>HISTORY /?</code> donnent leur aide, et la Référence des commandes a une page pour chacune (<code>VIEW CMDREF ALIAS</code>, <code>VIEW CMDREF HISTORY</code>, <code>VIEW CMDREF UNALIAS</code>).

<img width="640" height="480" alt="OS2-Zero : VIEW CMDREF ALIAS, page ALIAS de la Référence des commandes" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CMD_ALIAS_VIEW.png" />

<b>Corrigé (redirection des commandes internes dans une fenêtre OS/2 et en plein écran).</b> En essayant <code>HISTORY | FIND "DIR"</code>, on a vu qu'aucune commande interne ne se redirigeait dans une fenêtre OS/2 ni en plein écran : <code>SET | FIND "PATH"</code> affichait toutes les variables, <code>VER &gt; C:\V.TXT</code> écrivait à l'écran et laissait le fichier vide (l'image ISO précédente fait de même). Seule la console série redirigeait. Cause : sous la ligne bleue d'aide, CMD.EXE écrit dans une fenêtre de texte (<code>Window</code> de Crt) plus petite que l'écran ; le runtime d'OS2PC y pose alors le texte cellule par cellule sur la console, sans passer par la sortie standard que le noyau redirige. Correction : pendant une redirection (<code>&gt;</code>, <code>&gt;&gt;</code>, <code>|</code>), CMD.EXE met la fenêtre de texte à tout l'écran (<code>WindMin</code>/<code>WindMax</code>, sans déplacer le curseur), puis la remet après avoir vidé le tampon de sortie (le dernier morceau d'un <code>DIR /W</code> va encore dans le fichier). Et <code>FOR %v IN (...) DO ECHO %v &gt;&gt; F</code> n'écrit plus l'écho de chaque commande dans le fichier, seulement la sortie des ECHO.

Essayé dans OS2-Zero (QEMU), dans une fenêtre OS/2, en plein écran et sur la console série : <code>ALIAS</code> (les quatre alias prédéfinis, triés) ; <code>EXCEL</code> ouvre Excelsior (fenêtre OS/2 et plein écran ; <code>EXCEL /?</code> affiche l'aide d'EXCELSIO) ; <code>ALIAS VOIR=ECHO premier=%1 tous=%&amp; fin</code> puis <code>VOIR a b c</code> → « premier=a tous=a b c fin » ; <code>%2&amp;</code>, <code>%*</code> ; <code>ALIAS CC=`ECHO un &amp; ECHO deux`</code> puis <code>CC</code> ; <code>ALIAS DIR=DIR /B</code> puis <code>DIR</code> et <code>*DIR</code> ; deux alias qui s'appellent l'un l'autre (pas de boucle) ; <code>ALIAS &gt; C:\AL.TXT</code>, <code>UNALIAS *</code>, <code>ALIAS /R C:\AL.TXT</code> ; <code>ALIAS /R</code> d'un fichier de 27 lignes puis <code>ALIAS /P</code> (pause, Échap) ; <code>UNALIAS LS ZZZ</code> (« Alias introuvable : ZZZ », <code>%ERRORLEVEL%</code> 1), <code>UNALIAS /Q</code>, <code>ALIAS nom=</code> ; <code>ALIAS | FIND "EXCEL"</code> ; un alias défini et utilisé dans un fichier .CMD, aussi après <code>IF EXIST</code> ; <code>TYPE C:\T.CMD | MAJ</code> (alias à droite d'un tube) ; <code>..</code> dans <code>C:\MATH</code> ; <code>C:\ALIAS.LST</code> lu par <code>CMD /C ALIAS</code>, et <code>SET ALIASFILE=C:\MES.LST</code> puis <code>CMD /C QQ</code> ; <code>HISTORY</code>, <code>/F</code>, <code>/A</code>, <code>HISTORY &gt; C:\H.TXT</code> puis <code>HISTORY /F /R C:\H.TXT</code>, flèches haut après <code>/R</code> (fenêtre, plein écran et console série), <code>HISTORY /P</code> (pause, Échap), <code>HISTORY | FIND "ECHO"</code>, <code>HISTORY /X</code> et <code>HISTORY /R</code> d'un fichier absent ; 70 lignes ajoutées par <code>HISTORY /A</code> : 64 gardées. Toujours bons : <code>&amp;&amp;</code> et <code>||</code>, un fichier .CMD, la complétion par Tab, <code>HELP</code>, <code>DIR /W &gt; F</code>, <code>VER &gt;&gt; F</code>.

### Nouveau (demande 387) : alias TPC

<b>Nouveau (demande 387) : alias TPC.</b> Dans CMD.EXE (Fenêtre OS/2, Invite de commandes OS/2 en plein écran, console série et SSH), <code>TPC</code> fait comme si l'on lançait le compilateur en ligne de commande de Turbo Pascal 7, mais c'est le compilateur d'OS2-Zero qui travaille : CMD.EXE définit au démarrage l'alias prédéfini <code>TPC=OS2PC -tp7 -CD</code> (<code>AliasInit</code> de CMD.PAS, constante <code>TpcAliasVal</code>). <code>TPC BONJOUR.PAS</code> exécute donc <code>OS2PC -tp7 -CD BONJOUR.PAS</code> : <code>-tp7</code> choisit le dialecte Turbo Pascal 7 (celui d'OS2PC par défaut, écrit pour être explicite) et <code>-CD</code> la cible MS-DOS 16 bits en mode réel ; le résultat, <code>BONJOUR.EXE</code>, tourne dans la machine DOS d'OS2-Zero (dans la Fenêtre OS/2 ou le plein écran d'où on le lance, ou dans une session DOS). <code>C:\OS2PC.EXE</code> est sur le chemin de recherche ; les autres paramètres passent tels quels (<code>TPC -B PROJET.PAS</code>, <code>TPC BONJOUR.PAS D:\SORTIE.EXE</code>, <code>OS2PC /?</code> donne toutes les options).
<ul>
	<li><b>Code de retour</b> : celui d'OS2PC (0, ou 1 pour une erreur de compilation) va dans <code>ERRORLEVEL</code> ; <code>TPC FAUX.PAS &amp;&amp; FAUX || ECHO echec</code> marche comme avec un programme.</li>
	<li><b>Aide</b> : <code>TPC /?</code> (seul, sans redirection) et <code>HELP TPC</code> affichent une aide courte de l'alias (ce qu'il exécute, ERRORLEVEL, comment l'éviter) ; <code>HELP</code> le liste avec les commandes internes, <code>ALIAS /?</code> le cite avec les autres alias prédéfinis, <code>ALIAS TPC</code> affiche sa valeur, et la Référence des commandes a sa page (<code>VIEW CMDREF TPC</code>).</li>
	<li><b>Un vrai TPC passe avant</b> : si un <code>TPC.EXE</code>, <code>TPC.COM</code>, <code>TPC.CMD</code> ou <code>TPC.BAT</code> se trouve dans le répertoire courant ou dans un répertoire du <code>PATH</code> (un Turbo Pascal 7 installé, un fichier de commandes de l'utilisateur), l'alias s'efface et c'est ce programme qui est lancé, avec ses paramètres (<code>TpcExternal</code>, vérifié à chaque commande) ; <code>*TPC</code> lance toujours le programme, <code>UNALIAS TPC</code> supprime l'alias, <code>ALIAS TPC=...</code> le remplace (un alias redéfini n'est plus concerné par cette règle).</li>
	<li>Les autres interpréteurs ne sont pas changés : COMMAND.COM (sessions DOS) n'a pas d'alias, Bash a ses propres alias (<code>alias tpc='OS2PC -tp7 -CD'</code> s'y définit à la main) ; CMD.EXE est l'interpréteur de la Fenêtre OS/2 comme du plein écran, une seule modification suffit donc pour les deux.</li>
</ul>

Essai (QEMU, CD d'essai) : un petit programme Turbo Pascal 7 (<code>Uses Crt</code>, boucle <code>For</code> et <code>WriteLn</code>) écrit sur <code>D:</code> par <code>ECHO</code> ; dans une Fenêtre OS/2 puis en plein écran, <code>TPC BONJOUR.PAS</code> compile (« 6 lignes, 8030 octets de code ») et <code>BONJOUR</code> affiche ses trois lignes dans la machine DOS ; sur la console série, <code>ECHO %ERRORLEVEL%</code> donne 0 après <code>TPC BONJOUR.PAS</code> et 1 après un source erroné, <code>TPC FAUX.PAS &amp;&amp; ECHO reussi || ECHO echec</code> donne « echec », un <code>TPC.CMD</code> posé dans <code>D:\</code> est lancé à la place de l'alias (même pour <code>TPC /?</code>), et l'alias revient quand on l'efface.

<img width="640" height="480" alt="OS2-Zero : TPC BONJOUR.PAS dans une Fenêtre OS/2 compile un programme Turbo Pascal 7 avec OS2PC -tp7 -CD, puis BONJOUR s'exécute" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CMD_TPC.png" />

<img width="720" height="400" alt="OS2-Zero : TPC dans l'Invite de commandes OS/2 en plein écran, puis TPC /?" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CMD_TPC_PLEIN.png" />

## DIR /W, /B, /S, /L, alias de touches et vitesse de CMD.EXE (demande 236)

<b>Corrigé : DIR /W et DIR /2.</b> La dernière rangée de noms n'était pas terminée quand elle était incomplète : l'invite (ou la sortie de la commande suivante) se collait à la fin ; sur la console série, <code>DIR /W</code> suivi de <code>DIR /2</code> sortait sur une seule ligne. Une rangée complète faisait 80 caractères, ce qui ajoutait une ligne vide dans une fenêtre de 80 colonnes. Maintenant chaque rangée se termine par un retour à la ligne, la dernière aussi ; les espaces d'une colonne ne sont écrits qu'avant la colonne suivante (pas d'espaces en fin de ligne) ; <code>DIR /W &gt; F</code> donne une ligne par rangée.

<b>Corrigé : DIR /B.</b> L'option était acceptée mais sans effet : DIR écrivait les lignes complètes (taille, date), avec <code>.</code> et <code>..</code>, l'en-tête et le résumé. <code>DIR /B</code> n'écrit plus que les noms, un par ligne, sans <code>.</code> ni <code>..</code>, sans en-tête ni résumé, comme le CMD.EXE d'OS/2 ; avec <code>/S</code>, le chemin complet de chaque fichier (<code>DIR /B /S C:\MATH</code> → <code>C:\MATH\ALGEBRE.M</code>...). <code>/B</code> l'emporte sur <code>/W</code> et <code>/2</code>.

<b>Nouveau : DIR /S et DIR /L.</b> <code>/S</code> parcourt aussi les sous-répertoires : un titre « Répertoire de ... » par répertoire qui a des fichiers, puis « Total des fichiers » à la fin ; <code>DIR *.CMD /S</code> cherche le masque dans toute l'arborescence. <code>/L</code> écrit les noms en minuscules. Le parcours ramasse les noms des sous-répertoires avant d'y descendre (le runtime d'OS2PC n'a qu'une recherche FindFirst à la fois).

<b>Corrigé aussi</b> : le résumé additionnait la taille des répertoires (sur le CD, l'étendue du répertoire : « Les 5 fichier(s) utilisent 29792 octet(s) » pour trois fichiers de 1 120 octets) ; il compte toujours toutes les entrées mais n'additionne plus que la taille des fichiers. <code>/P</code> compte les lignes écrites (et non plus les noms) et ne s'arrête pas quand la sortie est redirigée. Une option inconnue (<code>/A</code>, <code>/O</code>... du CMD.EXE d'OS/2) est ignorée au lieu d'être prise pour un nom de fichier. <code>DIR /?</code> et <code>VIEW CMDREF DIR</code> décrivent <code>/B</code>, <code>/L</code> et <code>/S</code>. <code>TIME</code> écrit les centièmes sur deux chiffres (<code>17:19:50,05</code> et non <code>17:19:50,5</code>).

<img width="640" height="480" alt="OS2-Zero : DIR /W (rangées terminées), DIR /B, DIR /B /S /L et DIR /2 dans une fenêtre OS/2" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CMD_DIR_W_B.png" />

<b>Nouveau : alias de touches (comme 4DOS).</b> Un alias dont le nom commence par <code>@</code> est une touche de fonction de l'invite :
<table>
	<tr><th>Commande</th><th>Effet</th></tr>
	<tr><td><code>ALIAS @F5=DIR /W</code></td><td>F5 insère « DIR /W » au curseur, comme si le texte était tapé ; on peut le compléter ou le corriger avant Entrée</td></tr>
	<tr><td><code>ALIAS @@F6=CLS</code></td><td>F6 exécute CLS tout de suite, sans Entrée ; la ligne qui était en train d'être tapée revient ensuite à l'invite, et la commande ne va pas dans l'historique</td></tr>
	<tr><td><code>ALIAS @Alt-F7=...</code>, <code>@Ctrl-F8</code>, <code>@Shift-F9</code></td><td>F1 à F12, seules ou avec Alt, Ctrl ou Maj (aussi écrites <code>Alt+F7</code>, <code>Ctl-F8</code>, <code>Maj-F9</code>, en majuscules ou en minuscules)</td></tr>
	<tr><td><code>UNALIAS @F5</code>, <code>ALIAS @F5=</code></td><td>retire la touche ; <code>UNALIAS *</code> les retire toutes</td></tr>
</table>
<ul>
	<li>Les noms sont rangés sous une forme unique (<code>@alt+f7</code> devient <code>@Alt-F7</code>) et la liste d'<code>ALIAS</code> les montre avec les autres alias. <code>@F5</code> et <code>@@F5</code> sont la même touche : définir l'un retire l'autre. Une touche inconnue est refusée : « Touche inconnue : @Z9 (@F1 à @F12, @Alt-F1, @Ctrl-F1, @Shift-F1) ».</li>
	<li>Ils se chargent de <code>C:\ALIAS.LST</code>, du fichier de <code>ALIASFILE</code> ou d'<code>ALIAS /R</code>, comme les autres alias (<code>@@F4=VER</code> sur une ligne du fichier).</li>
	<li>Ils marchent dans une <b>fenêtre OS/2</b>, en <b>plein écran</b> et sur la <b>console série</b> (un terminal qui envoie les séquences VT de F1..F12, <code>ESC [15~</code> pour F5...), à l'invite de ce CMD.EXE seulement : un CMD.EXE lancé depuis celui-ci a ses propres touches, et celles du premier reviennent après <code>EXIT</code>. Ils passent avant F3 et les autres touches d'édition.</li>
	<li>C'est l'éditeur de ligne du noyau qui lit les touches : CMD.EXE lui donne la liste des touches par <code>KrnTaskCtl 125</code> après chaque ALIAS, UNALIAS et au démarrage (voir <a href="Amorce-et-noyau#éditeur-de-ligne--alias-de-touches-krntaskctl-125--environnement-et-disque-virtuel-plus-rapides-nouveau-demande-236">Amorce et noyau</a>). 48 touches au plus pour tout le système, 250 caractères par texte (« Trop d'alias de touches » quand la table est pleine).</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : ALIAS @F5, @@F6, @alt+f7, @Ctrl-F8 et @Shift-F9 dans une fenêtre OS/2, touche inconnue @Z9 refusée, liste triée" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CMD_ALIAS_TOUCHES.png" />

<img width="640" height="480" alt="OS2-Zero : F5 insère DIR /W C:\MATH, Alt-F7 et Ctrl-F8, puis F6 (@@F6=VER) exécute VER et rend la ligne ECHO abc en cours de frappe" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CMD_ALIAS_TOUCHES_F.png" />

<img width="720" height="400" alt="OS2-Zero : alias de touches en plein écran, @@Alt-F6 exécute VER pendant la frappe de ECHO texte garde, puis F5, Maj-F11 et Ctrl-F2" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CMD_ALIAS_TOUCHES_PE.png" />

<b>Nouveau : CMD.EXE plus rapide (optimisations d'OS2PC et du noyau).</b> CMD.EXE a été mesuré dans OS2-Zero sous QEMU en mode déterministe (<code>-icount shift=1</code>), avec un fichier de commandes d'essai minuté par GetTickCount (10 ms près), puis profilé (échantillons du registre EIP par le moniteur de QEMU, ramenés aux routines par les cartes <code>.map</code> d'OS2PC). Les changements :
<ul>
	<li><b>Compilateur</b> : <code>{$R-,S-}</code> (OS2PC mettait une garde des bornes à chaque indice et à chaque affectation d'octet) et <code>{$OPTIMIZATION REGVAR,PEEPHOLE}</code> (entourée de <code>{$IFDEF OS2PC}</code>), avec des compteurs LongInt dans les petites routines de chaînes (<code>TrimL</code>, <code>PadRight</code>, <code>StrToUpper</code>, <code>ExtractParam</code>...) pour qu'ils aillent dans les registres. CMD.EXE passe de 270 336 à 246 272 octets.</li>
	<li><b>Ensembles constants</b> : un ensemble écrit dans le code (<code>C In ['A'..'Z']</code>) est reconstruit par OS2PC à chaque évaluation (32 octets mis à zéro, puis un appel du runtime par élément) ; c'était la première cause de lenteur des fichiers de commandes. Les 21 ensembles de CMD.PAS sont devenus des constantes typées (<code>CsBlank</code>, <code>CsDigit</code>, <code>CsLetter</code>...) : un seul test.</li>
	<li><b>Commandes internes</b> : <code>CmdIndex</code> trouve la commande par sa longueur et sa première lettre avant de comparer, au lieu de comparer le nom à chaque commande de la liste ; <code>%VARIABLE%</code> et les paramètres <code>%1</code> ne parcourent plus une ligne sans <code>%</code>, et recopient les morceaux sans % d'un bloc.</li>
	<li><b>TYPE</b> lit le fichier par blocs de 8 Ko et l'écrit par morceaux, au lieu d'une ligne à la fois (ReadLn caractère par caractère, WriteLn et test de Ctrl+C à chaque ligne) ; une ligne de plus de 254 caractères n'est plus coupée, et la lecture s'arrête toujours à Ctrl+Z. <b>COPY</b> copie par blocs de 16 Ko au lieu de 1 000 octets. <b>DIR</b> forme la date et la ligne sans conversions de chaînes.</li>
	<li><b>Noyau</b> : variables d'environnement (<code>PStr</code>, <code>EnvFind</code>, <code>EnvSet</code>) et recherche dans le disque virtuel (<code>RamFind</code>) plus rapides ; voir <a href="Amorce-et-noyau#éditeur-de-ligne--alias-de-touches-krntaskctl-125--environnement-et-disque-virtuel-plus-rapides-nouveau-demande-236">Amorce et noyau</a>.</li>
</ul>
Mesures (ms, temps de l'invité ; CD en direct ; les deux dernières colonnes séparent la part du noyau et celle de CMD.EXE) :
<table>
	<tr><th>Essai</th><th>Avant</th><th>Nouveau noyau, ancien CMD</th><th>Nouveau CMD, ancien noyau</th><th>Après, sans REGVAR</th><th>Après</th></tr>
	<tr><td>20 × <code>DIR C:\ &gt; NUL</code> (CD, 565 entrées)</td><td>320</td><td>260</td><td>300</td><td>240</td><td>240 (−25 %)</td></tr>
	<tr><td>20 × <code>DIR /W C:\ &gt; NUL</code></td><td>280</td><td>220</td><td>250</td><td>200</td><td>200 (−29 %)</td></tr>
	<tr><td>700 <code>SET</code> par <code>FOR</code></td><td>140</td><td>90</td><td>110</td><td>60</td><td>50 (−64 %)</td></tr>
	<tr><td>Fichier de commandes de 450 lignes (SET, IF, REM), 10 fois</td><td>1 410</td><td>890</td><td>950</td><td>470</td><td>440 (−69 %)</td></tr>
	<tr><td>10 × <code>TYPE</code> d'un texte de 145 Ko (CD) <code>&gt; NUL</code></td><td>220</td><td>220</td><td>110</td><td>170</td><td>80 à 110 (−55 %)</td></tr>
	<tr><td>10 × <code>TYPE</code> du même texte sur D: <code>&gt; NUL</code></td><td>240</td><td>250</td><td>70</td><td>100</td><td>70 (−71 %)</td></tr>
	<tr><td>3 × <code>TYPE ... | SORT &gt; NUL</code></td><td>640</td><td>610</td><td>580</td><td>560</td><td>540 (−16 %)</td></tr>
	<tr><td>Total</td><td>3 250</td><td>2 540</td><td>2 370</td><td>1 800</td><td>1 620 (−50 %)</td></tr>
</table>
Deux tours de mesure de la version finale donnent les mêmes chiffres à 10 ou 30 ms près. Exactitude : un fichier de commandes d'essai de 59 lignes (variables, IF, IF EXIST, FOR, CALL et SHIFT, GOTO, SETLOCAL/ENDLOCAL, <code>&amp;</code>, <code>&amp;&amp;</code>, <code>||</code>, alias avec <code>%1</code>, tubes, redirections, COPY, TYPE, FIND, TRUENAME, PATH) donne la même sortie avec l'ancien et le nouveau CMD.EXE, à part les corrections de DIR ci-dessus ; un texte de 145 Ko copié par COPY ou par <code>TYPE &gt;</code> garde sa taille et son contenu (<code>FIND /C</code> identique).

Essais faits dans OS2-Zero (QEMU), fenêtre OS/2, plein écran et console série : <code>DIR /W C:\OPENVSP</code> puis <code>ECHO SUITE</code> sur sa propre ligne ; <code>DIR /W &gt; D:\W.TXT</code> puis <code>TYPE</code> (une ligne par rangée) ; <code>DIR /B</code>, <code>DIR /B /S D:\T</code>, <code>DIR /S /L</code>, <code>DIR /2 C:\MATH</code>, <code>DIR /B *.CMD /S</code> ; dans une fenêtre OS/2 : <code>ALIAS @F5=DIR /W C:\MATH</code>, <code>@@F6=VER</code>, <code>@alt+f7</code>, <code>@Ctrl-F8</code>, <code>@Shift-F9</code>, <code>UNALIAS @f5</code> (F5 ne fait plus rien), <code>@Z9</code> refusé ; <code>SET ALIASFILE=D:\A.LST</code> avec <code>@@F4</code> et <code>@Ctrl-F12</code>, lus par un CMD.EXE enfant, puis <code>EXIT</code> : F6 du premier marche encore ; en plein écran : <code>@F5</code>, <code>@@Alt-F6</code> (la ligne en cours revient), <code>@Shift-F11</code>, <code>@Ctrl-F2</code> ; sur la console série : F5, <code>@@F6</code> pendant la frappe de « ECHO abc » (la ligne revient), F11 ; <code>SET Foo=bar</code>, <code>SET FOO=baz</code>, <code>SET FOOBAR=1</code>, <code>SET FOO=</code> et <code>CMD /C SET</code>.

<b>Version Free Pascal.</b> CMD.PAS se compile de nouveau avec Free Pascal (<code>fpc -Mtp CMD.PAS</code>, pour des essais sous Linux) : <code>KKbdCtl</code>, <code>KSesCtl</code>, <code>UserBreak</code> et <code>TextModeBack</code> ont des versions vides hors d'OS2PC, et une parenthèse en trop à la fin du tableau <code>ExtCmdDesc</code> est retirée (OS2PC l'acceptait).

## Commande EDIT : éditeur de texte plein écran (EDIT.PAS)

La commande <b>EDIT</b> (<code>EDIT.EXE</code>, source [EDIT.PAS](https://github.com/gladir/OS2-0/blob/main/EDIT.PAS), un seul fichier) est un éditeur de texte <b>en mode texte</b>, à la manière de l'éditeur de MS-DOS. C'est le portage d'<code>EDIT.PAS</code> du dépôt [Pasdows95](https://github.com/gladir/Pasdows95) (dossier <code>DOS</code>), un clone de l'éditeur de MS-DOS écrit pour Turbo Pascal avec l'unité Crt. Il fonctionne aussi bien dans une <b>session plein écran</b> (objet « Invite de commandes OS/2 », puis <code>EDIT</code>) que dans une <b>fenêtre OS/2</b> (objet « Fenêtre OS/2 », puis <code>EDIT</code>, ou l'objet <b>Edit (mode texte)</b> du dossier <a href="Programmes-Productivité#edit-editpas--éditeur-en-mode-texte-de-pasdows95">Productivité</a>).

<img width="720" height="400" alt="EDIT en session plein écran : HELLO.PAS, « Pascal » trouvé par Recherche" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/EDIT_PLEINECRAN.png" />

<img width="720" height="400" alt="EDIT en session plein écran : le menu Recherche ouvert par Alt+R" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/EDIT_MENU.png" />

<img width="640" height="480" alt="EDIT dans une fenêtre OS/2 (objet Edit du dossier Productivité) : HELLO.PAS dans une fenêtre fragmentée" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/EDIT_FENETRE.png" />

<b>Ce qui est gardé de l'original</b> :
<ul>
	<li>L'écran : barre de menus grise en ligne 1 (Fichier, Edition, Recherche, Vue, Options, Aide, à partir de la colonne 4 ; menu ouvert en blanc sur noir), cadre du haut avec le nom du fichier au centre (<code>SANSNOM1</code> pour un nouveau texte) et une étoile quand le texte est modifié, texte gris clair sur noir entre deux traits verticaux, ligne d'état grise (« Mode : Insertion », « | Colonne : », « Ligne : »).</li>
	<li>Les mêmes menus et les mêmes articles : Nouveau, Ouvrir..., Sauvegarde, Sauvegarde sous..., Fermer, Imprimer..., Sortir ; Couper, Copier, Coller, Efface ; Recherche..., Répète la dernière recherche, Remplace... ; Fragmente une fenêtre, Taille de la fenêtre, Ferme la fenêtre ; Ajustements..., Couleurs... ; Commandes..., A propos....</li>
	<li>Les langues de la variable <code>LANGUAGE</code> (français par défaut, <code>EN</code> anglais, <code>GR</code> ou <code>DE</code> allemand pour les menus), l'option <code>/ASCII128</code> (cadres en <code>- | +</code>), <code>EDIT /?</code>, Alt+F, Alt+E, Alt+R (ou Alt+S), Alt+V, Alt+O, Alt+A (ou Alt+H) et Échap pour quitter.</li>
</ul>

<b>Ce qui est ajouté</b> : dans l'original, la plupart des articles affichaient « Cette fonctionnalité n'est pas implemented », Entrée ne coupait pas la ligne et il n'y avait pas de mode Écrasement. Tout est fait ici :
<ul>
	<li><b>Fichier</b> : Ouvrir (nom, répertoire courant, liste des répertoires et des fichiers, masque <code>*.TXT</code>, changement d'unité par <code>D:</code>), Sauvegarde sous (confirmation avant de remplacer), Fermer et Nouveau, Imprimer (texte entier ou sélection, vers <code>PRN</code>, <code>LPT1</code> à <code>LPT3</code> ou un fichier), Sortir ; la question « Le sauvegarder maintenant ? » (Oui, Non, Annuler) avant de perdre un texte modifié.</li>
	<li><b>Édition</b> : insertion et écrasement (Inser), Entrée coupe la ligne et garde le retrait, Retour arrière et Suppr joignent les lignes, Tab (taquets de 8), Ctrl+Y supprime la ligne, Début (premier caractère non blanc, puis colonne 1), Fin, Pg.Préc, Pg.Suiv, Ctrl+Début, Ctrl+Fin, Ctrl+flèches (mot par mot, défilement), Ctrl+Pg.Préc et Ctrl+Pg.Suiv (défilement horizontal).</li>
	<li><b>Sélection et presse-papiers</b> : Maj+déplacement ; Couper (Maj+Suppr, Ctrl+X), Copier (Ctrl+Inser, Ctrl+C), Coller (Maj+Inser, Ctrl+V), Efface (Suppr). Le presse-papiers est celui du système (<code>KrnTaskCtl</code> 140 et 141), commun aux sessions plein écran, aux fenêtres OS/2 et aux programmes de Presentation Manager.</li>
	<li><b>Recherche</b> (respecter la casse, mot entier, reprise au début du texte), <b>F3</b> la répète, <b>Remplace</b> (« Rechercher et vérifier » occurrence par occurrence, ou « Remplacer tout » avec le nombre de remplacements).</li>
	<li><b>Vue</b> : deux vues du même texte (F6 passe de l'une à l'autre), Taille de la fenêtre (Haut et Bas déplacent la séparation), Ferme la fenêtre.</li>
	<li><b>Options</b> : Ajustements (taquets de tabulation, retrait automatique, cadres ASCII, fins de ligne LF seul) et Couleurs (texte et fond parmi les 16 couleurs, aperçu). <b>Aide</b> : Commandes (F1, liste des touches) et A propos.</li>
	<li><b>Souris</b> (session plein écran et, depuis la demande 207, fenêtre OS/2) : clic sur un titre ou un article de menu, curseur placé dans le texte, sélection en glissant, double clic sur un mot, molette ; boutons, cases et listes des boîtes ; barres de défilement (voir plus bas).</li>
</ul>

<img width="640" height="480" alt="EDIT dans une fenêtre OS/2 : la boîte Ouvrir (nom, répertoire, liste des répertoires et des fichiers)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/EDIT_OUVRIR.png" />

<b>Portage vers OS/2</b> : l'unité Crt, la mémoire vidéo B800h et les interruptions de MS-DOS sont remplacées par les services d'OS/2. L'écran est un tableau de cellules de la taille du mode courant (<code>VioGetMode</code>, 80 × 25 au moins) recopié par <code>VioWrtCellStr</code> (VIOCALLS.DLL) seulement pour les lignes qui ont changé ; le curseur passe par <code>VioSetCurPos</code> et <code>VioSetCurType</code> (souligné en insertion, demi-bloc en écrasement). Le clavier est lu par <code>KbdCharIn</code> (KBDCALLS.DLL) sans attente, avec l'état des touches Maj, Ctrl et Alt ; la lettre d'Alt+lettre suit la disposition du clavier (<code>KrnKbdCtl</code> 8). En session plein écran, la souris passe par MOUCALLS.DLL (<code>MouReadEventQue</code>, <code>MouDrawPtr</code>) ; dans une fenêtre OS/2, par la file de la console de PMVIOP.DLL (demande 207, voir plus bas). Le texte est un tableau dynamique de lignes au lieu de la liste chaînée de l'original : pas de limite de 64 Ko (un fichier de 20 000 lignes se lit en 0,2 à 0,3 seconde). Les noms longs et les chemins d'OS/2 sont acceptés ; un fichier qui n'existe pas est créé à la première sauvegarde. Les fichiers sont lus par blocs de 32 Ko (CR LF, LF seul ou CR seul, Ctrl+Z final, tabulations développées en espaces comme dans l'éditeur de MS-DOS) et écrits en CR LF, ou en LF seul si le fichier lu n'avait que des LF.

<b>Plein écran et fenêtre OS/2</b> : le même programme sert dans les deux cas. Dans une fenêtre OS/2, PMVIOP.DLL relit le tampon vidéo logique de la session et lui remet les touches frappées dans la fenêtre. MOUCALLS et Alt seul (qui ouvre la barre de menus) ne sont lus que lorsque la session a l'écran (<code>KrnSesCtl</code> 9) : dans une fenêtre OS/2, la file de la souris du noyau appartient à Presentation Manager, et EDIT lit la souris de sa fenêtre par PMVIOP.DLL (demande 207). Quelques touches appartiennent à la fenêtre et n'arrivent pas à EDIT : Maj+Inser et Ctrl+Inser (coller et copier de la fenêtre), Maj+Haut, Maj+Bas et Maj+Pg.Préc/Pg.Suiv (historique de la fenêtre) ; F10, qui ouvrait le menu de la fenêtre, arrive au programme depuis la demande 148 (le menu système s'ouvre par Alt+Espace, voir <a href="Presentation-Manager#bibliothèque-pmviopdll-et-fenêtres-os2">PMVIOP.DLL</a>) ; Ctrl+V, Ctrl+C, Maj+Gauche/Droite/Fin, Maj+Début et Alt+lettre les remplacent. L'aide (F1) le rappelle.

<b>Limites</b> : une ligne a au plus 254 caractères (chaîne courte, comme l'original ; les chaînes d'OS2PC ont 254 caractères utiles) ; une ligne plus longue est coupée en plusieurs lignes à la lecture, avec un avertissement. Les réglages (taquets, couleurs) ne sont pas enregistrés d'une fois à l'autre. L'original n'avait pas d'annulation (l'éditeur de MS-DOS non plus) ; <b>Annuler</b> (Ctrl+Z, un niveau, un second Annuler rétablit) existe depuis la demande 291 (voir plus bas).

<b>Corrigé en chemin (PMVIOP.DLL).</b> Dans une fenêtre OS/2, Ctrl+flèches, Ctrl+Début, Ctrl+Fin, Ctrl+Pg.Préc/Pg.Suiv, Alt+touches de déplacement et Maj/Ctrl/Alt+F1 à F12 étaient perdus pour tous les programmes en mode texte : voir <a href="Presentation-Manager#bibliothèque-pmviopdll-et-fenêtres-os2">PMVIOP.DLL</a>.

<b>Nouveau (demande 207) : la souris partout, en plein écran et dans une fenêtre OS/2.</b> EDIT ne lisait la souris qu'en session plein écran (MOUCALLS.DLL) ; dans une fenêtre OS/2, la souris ne faisait rien. Il la lit maintenant aussi dans la fenêtre : la console de la session (<code>ScreenGroupToFPConsole</code>) est attachée par <code>WinConsoleAttachMouseUser</code> et lue par <code>WinConsoleReadPointerEvent</code> (PMVIOP.DLL), qui rend les mêmes événements que MOUCALLS (ligne et colonne de la cellule). Un seul décodeur (<code>MouDecode</code>) sert aux deux : appui, double clic (moins d'une demi-seconde, même cellule), glisser, relâchement, molette, et un événement « répétition » toutes les 60 ms tant qu'un bouton reste appuyé sans bouger. En plein écran, le pointeur est la cellule inversée de MOUCALLS ; dans la fenêtre, c'est la flèche de PM. Ce que fait la souris :
<ul>
	<li><b>Barre de menus</b> : clic sur un titre (le menu s'ouvre), ou appui sur un titre et glisser vers un autre titre puis sur un article : l'article est choisi au <b>relâchement</b> ; relâcher hors du menu ou cliquer ailleurs le ferme sans rien faire ; un clic sur le cadre du menu ou sur un séparateur est ignoré.</li>
	<li><b>Texte</b> : clic = curseur ; glisser = sélection, avec <b>défilement automatique</b> quand le pointeur passe au-dessus, au-dessous, à gauche ou à droite de la vue (même hors de la fenêtre OS/2 : PMVIOP capture la souris pendant le glisser) ; double clic = mot ; Maj+clic étend la sélection ; molette = trois lignes dans la vue sous le pointeur. Un simple clic ne laisse pas de sélection vide, et le curseur déplacé par la molette ou une barre de défilement n'étend pas la sélection.</li>
	<li><b>Barres de défilement</b>, comme dans l'éditeur de MS-DOS : une barre verticale dans le cadre de droite de chaque vue et une barre horizontale en ligne 24 (flèches ↑ ↓ ← →, piste ▒, curseur █ ; en <code>/ASCII128</code> : <code>^ v &lt; &gt; . #</code>). Flèche = une ligne ou une colonne, répétée tant que le bouton est tenu ; piste = une page (ou un écran à droite, à gauche) ; le curseur se glisse.</li>
	<li><b>Fenêtre fragmentée</b> : clic dans une vue = vue active ; la ligne de titre de la vue du bas se glisse pour changer la taille des deux vues (comme Vue → Taille de la fenêtre).</li>
	<li><b>Ligne d'état</b> : clic sur <code>F1=Aide</code> = aide ; clic sur « Mode : ... » = Insertion ou Écrasement. L'<b>aide</b> a sa barre de défilement (flèches, piste, curseur, molette) ; un clic hors de la boîte ou sur sa ligne du bas la ferme.</li>
	<li><b>Boîtes</b> (Ouvrir, Sauvegarde sous, Imprimer, Recherche, Remplace, Ajustements, Couleurs, questions) : boutons choisis au relâchement sur le même bouton (relâcher ailleurs annule le clic) ; cases et boutons radio ; flèches ◄ ► des choix (Couleurs) ; clic dans un champ = curseur à cet endroit ; listes : clic = élément (et nom du fichier dans le champ), glisser, <b>double clic</b> = Entrée (ouvre un fichier ou entre dans un répertoire), barre de défilement dans le cadre de droite (flèches répétées, piste, curseur), molette.</li>
</ul>

<img width="640" height="480" alt="EDIT dans une fenêtre OS/2 : sélection faite en glissant la souris, barres de défilement verticale et horizontale" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/EDIT_SOURIS_FENETRE.png" />

<img width="640" height="480" alt="EDIT dans une fenêtre OS/2 : menu Fichier ouvert à la souris, pointeur sur Ouvrir" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/EDIT_SOURIS_MENUF.png" />

<img width="640" height="480" alt="EDIT dans une fenêtre OS/2 : la boîte Ouvrir et la barre de défilement de sa liste" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/EDIT_SOURIS_OUVRIR.png" />

<img width="640" height="480" alt="EDIT dans une fenêtre OS/2 : après un double clic sur ADA\ dans la liste, la boîte montre C:\ADA" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/EDIT_SOURIS_LISTE.png" />

<img width="720" height="400" alt="EDIT en session plein écran : sélection faite en glissant la souris (pointeur de MOUCALLS)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/EDIT_SOURIS_PLEINECRAN.png" />

<img width="720" height="400" alt="EDIT en session plein écran : glisser de Fichier à Options puis sur Couleurs, bouton tenu" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/EDIT_SOURIS_MENU.png" />

<img width="720" height="400" alt="EDIT en session plein écran : boîte Couleurs, fond changé deux fois par la flèche de droite (Vert)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/EDIT_SOURIS_COULEURS.png" />

<img width="720" height="400" alt="EDIT en session plein écran : fenêtre fragmentée, séparation remontée à la souris, vue du bas active" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/EDIT_SOURIS_FRAGMENTE.png" />

<b>Essais de la souris (demande 207).</b> <code>EDIT /TEST</code> ajoute 26 essais de la souris (événements simulés, passés par le même décodeur que les vrais) : clic dans le texte, glisser = sélection, menu Edition → Copier, glisser de Fichier à Vue puis sur Fragmente et relâcher, clic dans la vue du bas, séparation glissée de 3 lignes, Vue → Ferme la fenêtre, molette, flèche du bas et flèche tenue (3 répétitions), piste, curseur de la barre verticale glissé, flèche, piste et curseur de la barre horizontale, double clic sur un mot, Maj+clic, glisser sous le texte (défilement automatique), clic sur Mode (deux fois), F1=Aide (molette, flèche, clic dehors), Ajustements (case cochée, Annuler relâché dehors, OK), Couleurs (flèches de droite et de gauche), Ouvrir (clic dans la liste, double clic = ouvrir <code>D:\EDT1.TXT</code>) ; dans QEMU, 40 réussis sur 40. Essayé aussi à la main dans QEMU, avec la vraie souris : dans une fenêtre OS/2 (menus au clic et en glissant, article choisi au relâchement, sélection en glissant avec défilement automatique, barres verticale et horizontale, curseur glissé, boîte Ouvrir : curseur de la liste glissé, molette, double clic sur un répertoire), et en session plein écran (sélection, menus en glissant, boîte Couleurs, flèche tenue, molette, <code>F1=Aide</code> et clic dehors, fenêtre fragmentée et séparation glissée). Le double clic dans la fenêtre a fait trouver un défaut de PMVIOP.DLL (second clic perdu), corrigé : voir <a href="Presentation-Manager#bibliothèque-pmviopdll-et-fenêtres-os2">PMVIOP.DLL</a>.

<b>Essais faits dans OS2-Zero (QEMU)</b> :
<ul>
	<li><code>EDIT /TEST</code> (lancé par <code>STARTUP.CMD</code>, résultats sur COM1) : 40 essais sur 40 réussis depuis la demande 207 (14 avant, puis 26 essais de la souris, voir plus bas) — écriture et lecture d'un fichier de 20 000 lignes (<code>D:\EDT2.TXT</code>), lecture d'un fichier avec une tabulation et une ligne de 300 caractères, frappe et Entrée, Maj+Fin et Ctrl+Inser (presse-papiers du système), Maj+Inser, Retour arrière et écrasement, Recherche par le menu (Alt+R), Remplacer tout, fragmenter la fenêtre, F6 et fermer la vue, Sauvegarde par le menu et comparaison octet par octet du fichier écrit, Couper puis Ctrl+V, Sortir avec la question d'enregistrement (Non) et fichier inchangé.</li>
	<li>Session plein écran : <code>EDIT HELLO.PAS</code>, flèches, Alt seul, Alt+F, Alt+O (Ajustements), Alt+V (fragmenter), F1, boîte Ouvrir, sélection par Maj+Gauche, menus et articles cliqués à la souris, Couper par le menu Edition puis Ctrl+V à l'endroit cliqué, Échap puis « Non » : retour à l'invite, écran rétabli.</li>
	<li>Fenêtre OS/2 (objet « Fenêtre OS/2 » puis <code>EDIT HELLO.PAS</code>, et objet Edit du dossier Productivité) : frappe, Ctrl+C, Ctrl+V, Alt+F, Alt+R (Recherche), Fichier → Ouvrir, Vue → Fragmente, F6, Ctrl+Fin, Ctrl+Gauche et Ctrl+Droite (après la correction de PMVIOP), Sortir : la fenêtre se ferme.</li>
	<li><code>HELP EDIT</code> affiche l'aide d'<code>EDIT /?</code> ; <code>HELP</code> range EDIT parmi les commandes externes ; <code>VIEW CMDREF EDIT</code> ouvre sa page de la Référence des commandes (syntaxe, paramètres, description).</li>
</ul>

<b>Corrigé (demande 249) : EDIT dans une session SSH.</b> Lancé d'une session SSH ou de la console série COM1, EDIT n'affichait rien (son écran passe par <code>VioWrtCellStr</code>, que le terminal ne voyait pas). Le noyau recopie maintenant sur le terminal l'écran écrit par VIOCALLS (<code>KrnSesCtl</code> 31) : EDIT s'affiche dans le client SSH (barre de menus, fenêtre SANSNOM1, ascenseurs) et Alt+lettre ouvre ses menus. Essayé dans QEMU avec le client OpenSSH. Voir [Serveur SSH](Serveurs#outils-réseau--serveur-ssh-appssshsrvpas).

<b>Corrigé (demande 258) : EDIT occupe toute la fenêtre du client SSH, et la souris passe.</b> L'écran de la session a maintenant la taille du terminal du client (de 80 × 25 à 160 × 64) ; EDIT, qui lisait déjà la taille par <code>VioGetMode</code>, l'occupe toute. La souris du client (suivi xterm, séquences SGR décodées par le noyau, lues par MOUCALLS) ouvre les menus et place le curseur. Essayé dans QEMU avec le client OpenSSH à 120 × 40 : EDIT occupe les 40 lignes, un clic sur « Fichier » ouvre le menu. Voir [Serveur SSH](Serveurs#outils-réseau--serveur-ssh-appssshsrvpas).

### Nouveau (demande 280) : sélection en bloc (Alt+Maj+flèches)

EDIT sait maintenant sélectionner un <b>bloc rectangulaire</b>, comme Notepad++ : <b>Alt+Maj+flèches</b> (et Alt+Maj+Début, Fin, Pg.Préc, Pg.Suiv) étendent le bloc depuis la position du curseur ; avec la souris, <b>Alt+glisser</b> le trace. Le bloc est montré en vidéo inverse et la ligne d'état affiche sa taille (« Bloc 4x4 » : lignes × colonnes) ; ses colonnes peuvent dépasser la fin d'une ligne courte.
<ul>
	<li><b>Copier</b> (Ctrl+C, Ctrl+Inser, menu Edition), <b>Couper</b> (Ctrl+X, Maj+Suppr) et <b>Efface</b> (Suppr) agissent sur le rectangle ; le texte copié est mis dans le presse-papiers du système, une ligne par ligne du bloc.</li>
	<li><b>Coller</b> (Ctrl+V, Maj+Inser) : un bloc copié dans EDIT (reconnu par la longueur et l'empreinte du presse-papiers) se recolle <b>en colonne</b> à partir du curseur, chaque ligne du bloc dans la ligne suivante du texte (les lignes trop courtes sont complétées par des espaces, des lignes sont ajoutées à la fin du texte au besoin) ; un autre texte se colle normalement.</li>
	<li><b>Frappe sur plusieurs lignes</b> : un caractère tapé remplace le bloc et s'écrit sur <b>toutes ses lignes</b> ; Retour arrière et Suppr effacent sur toutes les lignes. Un bloc de largeur nulle (Alt+Maj+Haut/Bas seulement) est un curseur sur plusieurs lignes : par exemple <code>REM </code> tapé devant sept lignes à la fois.</li>
	<li>Échap, un clic ou un déplacement sans Alt+Maj termine le bloc. Annuler (Ctrl+Z) défait l'opération faite sur le bloc.</li>
</ul>

Dans une <b>fenêtre OS/2</b>, PMVIOP.DLL prenait toutes les touches Maj+flèches pour l'historique de la fenêtre : Alt+Maj+flèches et Ctrl+Maj+Haut/Bas arrivent maintenant au programme (Maj+Haut, Maj+Bas et Maj+Pg.Préc/Pg.Suiv seuls restent à l'historique de la fenêtre, voir <a href="Presentation-Manager#bibliothèque-pmviopdll-et-fenêtres-os2">PMVIOP.DLL</a>).

<img width="640" height="480" alt="EDIT dans une fenêtre OS/2 : bloc de 4 lignes sur 4 colonnes sélectionné par Alt+Maj+flèches, « Bloc 4x4 » dans la ligne d'état" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/EDIT_BLOCWIN.png" />

<img width="640" height="480" alt="EDIT dans une fenêtre OS/2 : « REM » tapé en une fois devant les sept lignes d'un bloc de largeur nulle" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/EDIT_BLOCFRAPPE.png" />

### Nouveau (demande 290) : menus à la souris, sous-menus en cascade

Les menus se conduisent maintenant à la souris comme ceux d'OS/2 : un <b>clic</b> sur un titre ouvre le menu et le laisse ouvert ; le <b>survol</b> met en évidence l'article sous le pointeur et, sur la barre de menus, passe d'un menu à l'autre ; un article qui a un <b>sous-menu</b> (marqué ►) l'ouvre au survol, en cascade (Edition → Ligne → Trier les lignes) ; un clic sur un article le choisit, un clic hors des menus les ferme. Appuyer sur un titre, glisser et relâcher sur un article marche toujours. Un sous-menu qui cacherait le menu parent (écran de 80 colonnes) est placé au-dessus ou au-dessous de l'article parent. Les articles sans effet à ce moment (Annuler sans rien à annuler ; Couper, Copier, Efface sans sélection ; Coller avec un presse-papiers vide) sont grisés et ne se choisissent pas. Le clavier ne change pas (flèches, Entrée, Échap, lettres soulignées ; Droite ouvre un sous-menu, Gauche le ferme).

<img width="720" height="400" alt="EDIT en plein écran : menu Edition ouvert à la souris, sous-menu Ligne ouvert au survol" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/EDIT_SOUSMENU.png" />

<img width="720" height="400" alt="EDIT en plein écran : Edition → Ligne → Trier les lignes, troisième niveau ouvert au survol" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/EDIT_CASCADE.png" />

<img width="640" height="480" alt="EDIT dans une fenêtre OS/2 : menu Edition ouvert par un clic, sous-menu Commentaire ouvert au survol" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/EDIT_MENUWIN.png" />

### Nouveau (demande 291) : le menu Edition du Bloc-notes

Le menu <b>Edition</b> d'EDIT reçoit tous les articles du menu Edition du <a href="Programmes-Productivité">Bloc-notes</a> d'OS2-Zero, en gardant ceux de l'original :
<ul>
	<li><b>Annuler</b> (Ctrl+Z) : un niveau, comme le Bloc-notes ; un second Annuler <b>rétablit</b>. Une suite de caractères tapés compte pour une seule opération. Chaque commande garde seulement les lignes qu'elle change (le texte entier pour Remplacer tout).</li>
	<li>Couper, Copier, Coller, Efface (ceux de l'original) ; <b>Sélectionner tout</b> (Ctrl+A) ; <b>Heure/Date</b> (F5, format <code>HH:MM JJ/MM/AAAA</code>, comme le Bloc-notes).</li>
	<li><b>Indentation</b> : augmenter (Tab sur une sélection de plusieurs lignes) ou diminuer (Maj+Tab).</li>
	<li><b>MAJUSCULE/minuscule</b> : MAJUSCULES (Ctrl+Maj+U), minuscules (Ctrl+U), Première Lettre En Majuscule, Première lettre de la phrase, Inverser la casse, Casse aléatoire ; les lettres accentuées de la page de code 850 sont traitées.</li>
	<li><b>Ligne</b> : dupliquer la ligne (Ctrl+D), supprimer les lignes en double ou les doubles consécutifs, séparer en plusieurs lignes (aux blancs, à la largeur de l'écran), joindre plusieurs lignes (Ctrl+J), déplacer vers le haut ou le bas (Ctrl+Maj+Haut/Bas), enlever les lignes vides (ou blanches), insérer une ligne vide avant ou après, inverser l'ordre, trier aléatoirement, et <b>Trier les lignes</b> : lexicographique, sans casse, ordre d'entier, décimal (virgule ou point), croissant ou décroissant (tri par fusion, stable).</li>
	<li><b>Commentaire</b> : commenter/décommenter (Ctrl+Q), commenter, décommenter ; le préfixe dépend de l'extension du fichier (<code>REM</code> pour .CMD, .BAT, .SYS ; <code>;</code> pour .INI, .ASM ; <code>--</code> pour .SQL, .ADA ; <code>'</code> pour .BAS ; <code>%</code> pour .TEX ; <code>#</code> pour .PY, .SH, .TXT... ; <code>//</code> sinon).</li>
	<li><b>Traitement des espacements</b> : supprimer les blancs de fin de ligne, de début de ligne, des deux côtés ; tabulations en espaces ; espaces en tabulations (au début de ligne ou partout).</li>
</ul>
Chaque outil agit sur la sélection (ou le bloc) ; sans sélection, les tris, les doubles, les lignes vides, Séparer et le Traitement des espacements prennent tout le texte, Dupliquer, Déplacer, Indentation et Commentaire la ligne du curseur, Joindre la ligne du curseur et la suivante, MAJUSCULE/minuscule le mot sous le curseur. Les menus anglais et allemands (<code>LANGUAGE=EN</code>, <code>GR</code>) ont les mêmes articles. L'aide (F1) donne les nouveaux raccourcis.

### Nouveau (demande 292) : optimisations d'OS2PC et mode /BENCH

EDIT reçoit les optimisations d'OS2PC (voir <a href="Construction#os2pc--optimiseur-optimization-regvar-et-directive-register-nouveau">Construction</a>) : la directive <code>{$OPTIMIZATION REGVAR,PEEPHOLE}</code> pour tout le programme et la convention <code>Register</code> sur douze petites routines (MinL, MaxL, LnLen, FreeLn, DupLine, BlkHash, IsLetter, IsDigit, LnEq, LnHash, NumCmp, LineCmp ; toutes vérifiées dans le listage <code>-asm</code>, entrée <code>NOM_R</code>). Les algorithmes changent là où le temps se passe : la recherche lit les lignes sur place et compare par une table de majuscules (au lieu de copier et de convertir chaque ligne), la lecture d'un fichier remplit la ligne caractère par caractère sans concaténer de chaînes, une sélection de plusieurs lignes est supprimée par un seul décalage du tableau des lignes, l'affichage lit les lignes sans les copier, et la copie pour Annuler reprend les lignes enlevées elles-mêmes au lieu d'en faire une copie puis de libérer les originales.

<code>EDIT /BENCH</code> écrit un texte de 20 000 lignes (<code>D:\EDB.TXT</code>, une ligne sur dix en double, une tabulation toutes les sept lignes), fait les opérations ci-dessous avec les routines des commandes, et écrit sur COM1 le temps de chacune, le nombre de lignes et une empreinte du texte (identique entre les deux versions pour chaque étape faite par les deux). Mesures dans QEMU en mode déterministe (<code>-icount shift=1</code>), trois tours par version (les trois tours donnent les mêmes temps à 10 ms près ; médiane), avant et après la demande 292 (même source, mêmes fonctions, sans puis avec les optimisations) :

<table>
	<tr><th>Opération</th><th>Avant</th><th>Après</th></tr>
	<tr><td>lecture du fichier de 20 000 lignes (× 3)</td><td>3 930 ms</td><td>770 ms (−80 %)</td></tr>
	<tr><td>affichage de 300 écrans</td><td>640 ms</td><td>520 ms (−19 %)</td></tr>
	<tr><td>recherche d'un texte absent, sans la casse (× 5)</td><td>12 720 ms</td><td>350 ms (−97 %)</td></tr>
	<tr><td>recherche d'un texte absent, avec la casse (× 5)</td><td>1 570 ms</td><td>290 ms (−82 %)</td></tr>
	<tr><td>remplacer tout (18 000 remplacements)</td><td>2 750 ms</td><td>310 ms (−89 %)</td></tr>
	<tr><td>trier les 20 000 lignes (sans la casse)</td><td>pas fini (voir ci-dessous)</td><td>320 ms</td></tr>
	<tr><td>supprimer les doubles</td><td>—</td><td>180 ms</td></tr>
	<tr><td>annuler</td><td>—</td><td>0 ms</td></tr>
	<tr><td>MAJUSCULES sur tout le texte</td><td>—</td><td>220 ms</td></tr>
	<tr><td>supprimer une sélection de 14 900 lignes</td><td>—</td><td>90 ms</td></tr>
	<tr><td>annuler</td><td>—</td><td>0 ms</td></tr>
	<tr><td>sauvegarde</td><td>—</td><td>90 ms</td></tr>
	<tr><td><b>total</b></td><td>—</td><td><b>3 150 ms</b></td></tr>
</table>

Avant, le tri ne finissait pas : la copie pour Annuler réservait 20 000 lignes puis libérait les 20 000 originales, et le tas du noyau devenait très lent après des milliers de <code>FreeMem</code> (liste des blocs libres parcourue à chaque réservation ; corrigé par la demande 303, voir [Amorce et noyau](Amorce-et-noyau#tas-du-noyau-rapide-corrigé-demande-303)). La boucle sans fin elle-même venait d'un défaut d'OS2PC : <code>NI := Ord(P^[0])</code> écrit aussi un octet nul dans la pile de l'appelant et remettait à 0 une variable du tri ; l'ancienne version ne finit pas davantage avec le nouveau tas. Ce défaut d'OS2PC est corrigé par la demande 305 (voir « Corrigé (demande 305) » plus bas). EDIT.EXE passe de 306 176 à 283 136 octets (−7,5 %). <code>EDIT /TEST</code> donne les mêmes 66 résultats.

### Nouveau (demande 293) : HISTORY | EDIT, l'entrée standard dans l'éditeur

Quand son entrée standard est redirigée (tube de CMD.EXE) et qu'aucun fichier n'est donné, EDIT lit tout le texte reçu et l'ouvre dans un document sans nom (<code>SANSNOM1</code>, non modifié) : <code>HISTORY | EDIT</code> ouvre l'historique des commandes dans l'éditeur, <code>DIR | EDIT</code> la liste d'un répertoire, <code>TYPE C:\CONFIG.SYS | EDIT</code> un fichier. Le clavier et la souris restent ceux de la session (EDIT lit le clavier par KBDCALLS, pas par l'entrée standard). Fonctionne dans une fenêtre OS/2 et en plein écran. Les lignes trop longues sont coupées comme à la lecture d'un fichier ; Sauvegarde demande un nom.

<b>Nouveau (demande 307).</b> La commande <code>HISTORY EDIT</code> de CMD.EXE passe par ce même chemin (un fichier temporaire donné comme entrée standard à EDIT) : voir <a href="#history-edit--lhistorique-dans-léditeur-demande-307">HISTORY EDIT</a>. Essayé aussi sur la console série et par SSH : EDIT s'y affiche par les séquences ANSI du terminal.

<img width="720" height="400" alt="EDIT en plein écran : HISTORY | EDIT ouvre l'historique des commandes dans SANSNOM1" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/EDIT_HISTORY.png" />

<img width="640" height="480" alt="EDIT dans une fenêtre OS/2 : HISTORY | EDIT, l'historique de la fenêtre dans SANSNOM1" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/EDIT_HISTORYWIN.png" />

<b>Essais faits dans OS2-Zero (QEMU), demandes 280 à 293.</b> <code>EDIT /TEST</code> : <b>66 essais sur 66 réussis</b> (les 40 d'avant, plus 26 : bloc par Alt+Maj+flèches, Copier en colonne, frappe et Retour arrière sur trois lignes, Annuler et second Annuler, collage en colonne, Alt+glisser, Suppr sur un bloc ; par le menu Edition au clavier : Trier sans la casse et en ordre d'entier, Supprimer les doubles, Indentation ; Ctrl+A puis Ctrl+Maj+U (MAJUSCULES, accents de la page 850) et Annuler, Ctrl+Q (commenter puis décommenter), Ctrl+D, Ctrl+Maj+Bas, Maj+Tab, Ctrl+J, F5 ; à la souris, survol de Ligne puis de Trier les lignes et clic sur un tri ; Annuler d'une frappe groupée, second Annuler, Annuler après Entrée). À la main, en plein écran (STARTUP.CMD puis <code>CMD</code>) : <code>HISTORY | EDIT</code>, <code>TYPE C:\CONFIG.SYS | EDIT</code> ; menu Edition ouvert d'un clic, Ligne et Trier les lignes ouverts au survol, tri choisi d'un clic (les trois lignes triées), Ctrl+Z ; aide F1 (nouvelles sections Sélection en bloc et Entrée standard). Dans une fenêtre OS/2 : <code>HISTORY | EDIT</code>, bloc 4 × 4 par Alt+Maj+flèches, <code>REM </code> tapé sur sept lignes, Ctrl+Maj+Haut (ligne déplacée), menu Edition au clic et sous-menu Commentaire au survol, clic hors du menu (fermé) ; Maj+Pg.Préc parcourt toujours l'historique de la fenêtre.

### Corrigé (demande 305) : plantage SYS3175 avec LnNew/LnDispose (défaut d'OS2PC)

Pendant les optimisations de la demande 292, deux petites routines <code>LnNew</code> (réserve une ligne de L caractères, L + 1 octets) et <code>LnDispose</code> (la libère), qui ne faisaient qu'appeler <code>GetMem</code> et <code>FreeMem</code>, plantaient EDIT de façon reproductible (SYS3175, <code>EIP=0000000B</code>) ou le bloquaient, dans <code>Snap</code> ou <code>ReplaceLines</code>, avec ou sans <code>Register</code> et la directive d'optimisation ; elles avaient été remplacées par des <code>GetMem</code>/<code>FreeMem</code> directs sans que la cause soit trouvée. Reconstruite, cette version plante bien : <code>EDIT /TEST</code> s'arrête après 46 essais réussis, au tri par le menu Edition (Ligne, Trier), sur « EXCEPTION 06 EDIT.EXE EIP=0000000B ... Runtime error 216 ».

<b>La cause est un défaut de génération de code d'OS2PC</b>, ni le tas du noyau ni EDIT. Depuis qu'OS2PC garde un NUL après les caractères d'une chaîne, une affectation <code>S[0] := n</code> est suivie d'un petit bloc qui écrit un octet 0 en <code>[EBX + n + 1]</code> (EBX = adresse de S). OS2PC décidait de l'émettre d'après un drapeau global, « la dernière expression indexée est un S[0] », lu <b>après</b> le membre de droite. Dans <code>P := LnNew(Ord(Lines^[J]^[0]))</code> (DupLine), le <code>[0]</code> du membre de droite mettait ce drapeau : OS2PC traitait P comme l'octet de longueur d'une chaîne et écrivait un 0 en <code>[@P + (octet bas du pointeur rendu) + 1]</code>, jusqu'à 256 octets au-dessus de P dans la pile : EBP sauvegardé, adresse de retour ou variables de l'appelant. D'où le retour à une adresse fausse (EIP=0B) ou le blocage, selon la disposition de la pile. Le listage <code>-asm</code> le montre (DupLine) :

<pre>
        CALL _TPF_LNNEW
        ADD ESP,4
        POP EBX                    ; EBX = @P (pile)
        MOV DWORD PTR [EBX],EAX    ; P := resultat
        MOVZX ECX,AL               ; octet bas du pointeur pris pour une longueur
        CMP ECX,255
        JAE ...
        ADD ECX,EBX
        MOV BYTE PTR [ECX+1],0     ; octet 0 ecrit dans la pile
</pre>

Le même défaut touchait déjà <b>l'EDIT livré</b> (demande 292), sans fonction : <code>Len := Ord(Q^[0])</code> dans DrawPane, <code>NI := Ord(P^[0])</code> et <code>NJ := Ord(Q^[0])</code> dans LineCmp, et la même forme dans SearchFrom. Là, EBX valait 0 (il venait du test <code>Q &lt;&gt; Nil</code>) : chaque affichage d'une ligne écrivait un 0 à l'adresse <i>longueur + 1</i>, dans la table des vecteurs d'interruption du mode réel (les programmes tournent en anneau 0, la page 0 est accessible). Relevé dans QEMU par le moniteur (<code>xp /64xw 0</code>) avant et après <code>EDIT /TEST</code> : avec l'ancien EDIT.EXE, les vecteurs 00h à 06h, 0Bh et 3Fh sont abîmés (<code>F000FF53</code> devient <code>0000FF53</code>, <code>00000000</code>...) ; avec le nouveau, la table est inchangée. Le défaut inverse existait aussi : un indice dans le membre de droite (<code>S[0] := Chr(MinI(P^[K + 6], 60))</code>, MIGTOOLS) effaçait le drapeau, et le NUL de la vraie affectation <code>S[0] := n</code> était oublié (MIGTOOLS l'écrivait lui-même juste après).

<b>Correction</b> (<code>TOOLS/OS2PC.PAS</code>, voir <a href="Construction#os2pc--s0--n-décidé-daprès-le-membre-de-droite-corrigé-demande-305">Construction</a>) : la destination est relevée juste après son analyse et le bloc du NUL n'est émis que si elle est un <code>S[0]</code>. EDIT garde maintenant <code>LnNew</code> et <code>LnDispose</code> pour toutes ses lignes (SetLn, FreeLn, DupLine, FreeLines, NlAdd, NlDrop) ; EDIT.EXE passe de 283 136 à 282 624 octets (les cinq blocs fautifs ont disparu). Le « pool » de lignes essayé avant la demande 292, qui rendait des blocs remis à zéro, a sans doute été victime du même défaut (version non conservée : non vérifié).

<b>Essais faits dans OS2-Zero (QEMU).</b> <code>EDIT /TEST</code> : 66 essais sur 66 avec <code>-m 128</code>, <code>-m 256</code> et <code>-m 256 -icount shift=1</code> (la même source compilée par l'ancien OS2PC : plantage après 46 essais). <code>EDIT /BENCH</code> (lancé par STARTUP.CMD, <code>-icount shift=1</code>, trois tours de chaque version, médianes) : mêmes empreintes à chaque étape que l'EDIT d'avant, mêmes temps à 10 ms près (lecture 780 ms, affichage 520, recherches 350 et 290, remplacer tout 300, tri 320, doubles 190, MAJUSCULES 230, suppression 90, sauvegarde 90 ; total 3 160 ms contre 3 170 pour l'ancien). À la main, en plein écran (STARTUP.CMD qui écrit un petit fichier puis lance EDIT) : menu Edition, Ligne, Trier les lignes, Lexicographique sans casse croissant, Ctrl+Z, Recherche, Remplace, « Remplacer tout » (3 remplacements), Ctrl+Z.

<img width="720" height="400" alt="EDIT en plein écran : lignes triées sans la casse par le menu Edition, Ligne, Trier les lignes" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/EDIT_TRI305.png" />

## Commande SQLCMD : clone de SQL Server pour les fichiers .MDF (SQLCMD.PAS)

<b>SQLCMD.EXE</b> (SQLCMD.PAS, copie de SQLCMD.PAS du dépôt DEV-COOLS) lit et écrit directement les fichiers <b>.MDF</b> de SQL Server, sans serveur : <code>SQLCMD -S base.mdf [-q "requête"] [-i script.sql] [-o sortie.txt] [-s séparateur] [-W] [--vertical]</code>, <code>SQLCMD --createmdf=base.mdf</code> (base vide de 10 pages), <code>SQLCMD --selftest</code> (259 essais internes : lexeur, parseur, encodage des lignes et, depuis la demande 171, exécution sur une base d'essai) et <code>SQLCMD -h</code>. Un script est découpé en lots par les lignes <code>GO</code> ; sans <code>-q</code> ni <code>-i</code>, SQLCMD ouvre une invite <code>1&gt;</code>. C'est un programme séparé, lancé par [SQL Developer](Programmes-Developer-Kit#sql-developer-appssqldevpas) pour chaque instruction sur une base .MDF ; il n'est pas compressé (<code>MKZEXE /SAUF:SQLCMD.EXE</code>, voir [Construction](Construction)).

<b>Nouveau (demande 167) : optimiseur d'OS2PC.</b> SQLCMD.PAS est maintenant compilé avec <code>{$OPTIMIZATION REGVAR,PEEPHOLE}</code> (voir [Construction](Construction#os2pc--optimiseur-optimization-regvar-et-directive-register-nouveau)), entouré de <code>{$IFDEF OS2PC}</code> : Free Pascal ne voit pas la directive, et le SQLCMD des essais sous Linux (<code>fpc -Mtp -O1 SQLCMD.PAS</code>) est identique octet pour octet à celui d'avant. Quinze petites routines appelées sans arrêt reçoivent leurs paramètres dans EAX, EDX et ECX (<code>Register</code>) : <code>SqlTypeCategory</code>, <code>SqlTypeFixedSize</code> et <code>SqlTypeIsVariable</code> (type d'une colonne, à chaque valeur décodée), <code>InitSqlValue</code> (mise à NULL d'une valeur), <code>WriteWord</code> et <code>WriteLong</code> (écriture d'une ligne dans une page), <code>ReadPage</code>, <code>WritePage</code> et <code>AppendRowToPage</code> (pages du .MDF), <code>TokIs</code>, <code>KwIs</code> et <code>AddChild</code> (parseur et arbre syntaxique), <code>QEQuickSort</code> (ORDER BY), <code>QEWinQuickSort</code> et <code>QEWinCompare</code> (fonctions de fenêtre). SQLCMD.EXE passe de 749 568 à 672 768 octets (−10 %).

Mesures dans OS2-Zero sous QEMU en mode déterministe (<code>-icount shift=1</code> : le temps de l'invité ne dépend pas de la charge de l'ordinateur hôte), l'ancien et le nouveau SQLCMD.EXE dans le même système, tour à tour, trois tours chacun. Pour que le disque IDE n'entre pas dans les temps, programmes, scripts et bases sont sur le disque virtuel E: (HPFS en mémoire) ; le temps est celui du système (<code>GetTickCount</code>, au centième de seconde) avant et après chaque commande lancée par un <code>STARTUP.CMD</code> :

<table>
<tr><th>Opération</th><th>Avant</th><th>Après</th><th>Écart</th></tr>
<tr><td>Création de la base (<code>--createmdf</code>)</td><td>40 ms</td><td>40 ms</td><td>0</td></tr>
<tr><td>Script 1 : 3 CREATE TABLE et 10 INSERT</td><td>290 ms</td><td>290 ms</td><td>0</td></tr>
<tr><td>Script 2 : 1 000 INSERT (table de 6 colonnes, un lot GO par INSERT)</td><td>39 580 ms</td><td>39 580 ms</td><td>0</td></tr>
<tr><td>Script 3 : 1 000 INSERT (table de 5 colonnes)</td><td>39 590 ms</td><td>39 620 ms</td><td>+0,1 %</td></tr>
<tr><td>Script 4 : 8 SELECT (COUNT, SUM, MIN, MAX ; WHERE avec LIKE et ORDER BY ... DESC ; GROUP BY avec AVG ; GROUP BY et HAVING ; INNER JOIN et ORDER BY ; JOIN et GROUP BY ; UPPER, LEN, SUBSTRING ; DISTINCT) sur 1 000 et 1 000 lignes</td><td>1 840 ms</td><td>1 780 ms</td><td><b>−3,3 %</b></td></tr>
<tr><td>Script 5 : 2 UPDATE, 2 DELETE et 2 CREATE INDEX (analysés, voir plus bas), puis 4 SELECT (WHERE, BETWEEN, JOIN et GROUP BY)</td><td>870 ms</td><td>840 ms</td><td><b>−3,4 %</b></td></tr>
<tr><td>Script 6 : DECLARE et boucle WHILE de 50 tours (3 SET par tour : arithmétique, LEFT, CAST), SELECT des variables</td><td>5 960 ms</td><td>5 960 ms</td><td>0</td></tr>
<tr><td>20 lancements de <code>SQLCMD -S BASE.MDF -q "SELECT ... WHERE Id = n"</code> (comme SQL Developer, un programme par instruction)</td><td>3 230 ms</td><td>3 160 ms</td><td><b>−2,2 %</b></td></tr>
<tr><td><b>Total</b></td><td>91 410 ms</td><td>91 260 ms</td><td>−0,2 %</td></tr>
</table>

Chaque script est exécuté par un seul lancement (<code>-i</code>) ; les temps sont les médianes des trois tours, qui donnent les mêmes temps à 150 ms près pour les INSERT (0,4 %) et à 20 ms près pour le reste. Le gain est faible, et c'est le profil qui l'explique : pendant un passage complet du même essai (sur le disque D:, échantillons d'EIP relevés par le moniteur de QEMU), 20 % des échantillons tombent dans <code>ExecInsertStmt</code> (le <code>REP STOSB</code> d'un <code>FillChar</code>), 75 % dans le noyau (attente du disque, mise à zéro des pages allouées) et moins de 5 % dans le reste de SQLCMD. Le temps se passe donc presque entièrement hors du code que l'optimiseur peut améliorer :

<ul>
	<li>Chaque <b>INSERT</b>, chaque <b>SET</b> et chaque <b>PRINT</b> crée un jeu de résultats de travail (<code>TQEResult</code> : 1 000 lignes de 9 346 octets, plus de 9 Mo) par <code>New</code>, puis le remet à zéro par <code>FillChar</code> avant de le rendre par <code>Dispose</code> : l'allocation et la mise à zéro des pages par le noyau, puis le <code>REP STOSB</code> de <code>FillChar</code>, font l'essentiel des 40 ms d'un INSERT et des 120 ms d'un tour de la boucle WHILE. Ni les registres ni les optimisations à lucarne n'y changent rien.</li>
	<li>Chaque lancement de SQLCMD (une commande <code>-q</code>, une instruction de SQL Developer) charge 670 à 750 Ko de programme et relit le catalogue de la base : un SELECT simple lancé par <code>-q</code> prend 160 ms en tout.</li>
	<li>SQLCMD est écrit pour Turbo Pascal (<code>{$MODE TP}</code>) : <code>Integer</code> y fait 16 bits, et REGVAR ne place que les variables de 32 bits (LongInt, pointeurs, paramètres <code>Var</code>). Sur les 353 routines que traite l'optimiseur, 22 seulement gardent des variables dans ESI, EDI ou EBX (35 variables) ; les autres ne reçoivent que les optimisations à lucarne.</li>
	<li>Les routines les plus appelées (d'après un profil de la version Free Pascal sous Linux), <code>ReadWord</code> et <code>ReadLong</code> (lecture d'un mot dans une page de 8 Ko), et <code>ParseRowHeader</code>, reçoivent la page en <code>Const Buf : TMdfPageBuf</code> : OS2PC refuse <code>Register</code> pour un paramètre tableau ou enregistrement qui n'est pas <code>Var</code> (directive sans effet), même s'il est passé par adresse.</li>
	<li>Dans cette version de SQLCMD, <code>UPDATE</code>, <code>DELETE</code> et <code>CREATE INDEX</code> sont analysés mais ne modifient pas le .MDF (seuls <code>CREATE TABLE</code> et <code>INSERT</code> y écrivent) : leur ligne du tableau mesure l'analyse et les quatre SELECT qui suivent. <i>Corrigé par la demande 171 : ces trois instructions modifient maintenant le .MDF (voir plus bas).</i></li>
</ul>

Exactitude, vérifiée dans QEMU : à chacun des trois tours, les sorties des six scripts et des vingt <code>-q</code> de l'ancien et du nouveau programme sont identiques octet pour octet, et les fichiers <code>BASE.MDF</code> produits aussi (196 608 octets, même empreinte MD5 aux six passages : le fichier ne contient ni date ni heure) ; <code>SQLCMD --selftest</code> donne 227 réussis sur 227 avec les deux programmes, et <code>SQLCMD -h</code> le même texte.

<b>Corrigé (demande 167) : défaut de l'optimiseur d'OS2PC.</b> La première version optimisée de SQLCMD.EXE ne finissait jamais : sa boucle des paramètres (<code>ParseArgs</code>, <code>Inc(I)</code> sur un <code>Integer</code> de 16 bits) tournait sans fin. SQLCMD est le premier programme optimisé compilé avec la vérification des bornes (pas de <code>{$R-}</code> : <code>{$R+}</code> est le réglage par défaut d'OS2PC) ; dans l'affectation, la garde des bornes (<code>JGE</code>, <code>CALL _TPRT_RANGEERR</code>, étiquette) se place entre la lecture et l'écriture de la variable, et <code>RvNormalize</code> la prenait pour la fin de l'instruction Pascal : la lecture devenait directe, <code>POP EBX</code> était retiré, mais l'écriture restait <code>MOV WORD PTR [EBX],AX</code> avec un EBX quelconque (la variable ne changeait pas, et deux octets étaient écrits ailleurs). 41 écritures de ce genre étaient dans SQLCMD.EXE. OS2PC reconnaît maintenant cette garde (<code>RvRangeGuard</code>) et la traverse ; voir [Construction](Construction#os2pc--optimiseur-optimization-regvar-et-directive-register-nouveau) pour le cas minimal.

<b>Corrigé (demande 171) : UPDATE, DELETE et CREATE INDEX modifient vraiment le .MDF.</b> Jusqu'ici, ces trois instructions étaient analysées (l'arbre syntaxique était construit) mais aucune routine ne les exécutait : le fichier ne changeait pas, aucun message ne le disait, et « Supprimer l'enregistrement » de [SQL Developer](Programmes-Developer-Kit#sql-developer-appssqldevpas) n'avait aucun effet sur une base .MDF. Elles sont maintenant exécutées (essai de « Supprimer l'enregistrement » sur une base .MDF, avec captures : voir [SQL Developer](Programmes-Developer-Kit#sql-developer-appssqldevpas)) :

<ul>
	<li><b>DELETE</b> <code>[TOP (n)] FROM table [alias] [WHERE ...]</code> (ou <code>DELETE table ...</code>, <code>DELETE a FROM table a ...</code>) : toutes les lignes qui vérifient la condition sont retirées de leurs pages ; chaque page touchée est réécrite (lignes restantes tassées, tableau des emplacements refait). Une page qui n'a plus de ligne reste à la table.</li>
	<li><b>UPDATE</b> <code>[TOP (n)] table SET col = expr [, col = expr ...] [WHERE ...]</code> (ou <code>UPDATE a SET ... FROM table a WHERE ...</code>), avec aussi <code>+=</code>, <code>-=</code>, <code>*=</code>, <code>/=</code> : toutes les expressions sont évaluées sur l'ancienne ligne (<code>SET a = b, b = a</code> échange bien les deux valeurs), puis converties au type de la colonne avec les vérifications de SQL Server (NOT NULL, bornes de TINYINT/SMALLINT/INT/BIGINT, précision d'un DECIMAL, chaîne trop longue, valeur hors du type) ; un calcul entier qui dépasse l'INT donne « Msg 8115 » et arrête l'instruction (avant, 3 000 000 000 devenait −1 294 967 296 et était écrit). Une ligne qui grandit et ne tient plus dans sa page est déplacée dans une autre page de la table (ou une nouvelle).</li>
	<li><b>CREATE [UNIQUE] [CLUSTERED | NONCLUSTERED] INDEX nom ON table (col, ...)</b> : l'index est écrit dans le catalogue de la base (<code>sysidxstats</code> et <code>sysiscols</code>), il est relu au lancement suivant ; nom en double (Msg 1913), colonne inconnue (Msg 1911), deuxième index cluster (Msg 1902) sont refusés. Un index UNIQUE vérifie les données existantes (Msg 1505) puis chaque INSERT et chaque UPDATE (Msg 2601, l'instruction est annulée). SQLCMD n'a pas d'arbre B : l'index ne sert pas à accélérer les recherches et il n'y a donc pas de pages d'index à mettre à jour ; seule la contrainte d'unicité est appliquée.</li>
	<li>Nouveaux aussi : <b>DROP TABLE</b> (une ou plusieurs tables, <code>IF EXISTS</code> ; les pages sont rendues et réutilisées par la table suivante), <b>DROP INDEX</b> (<code>nom ON table</code> ou <code>table.nom</code>) et <b>TRUNCATE TABLE</b>.</li>
	<li>Chaque instruction affiche, comme sqlcmd, <code>(1 ligne affectée)</code> ou <code>(n lignes affectées)</code> (sauf avec <code>SET NOCOUNT ON</code>) et met à jour <code>@@ROWCOUNT</code>.</li>
	<li>Chaque instruction est <b>atomique</b> : SQLCMD garde l'image d'origine de chaque page qu'il va écrire (journal des pages, 2 048 pages au plus) ; si une erreur survient au milieu (valeur hors bornes à la 500<sup>e</sup> ligne, doublon dans un index UNIQUE), les pages sont remises dans leur état d'avant et « L'instruction a été arrêtée. » s'affiche. Le même journal rend les <b>transactions</b> réelles : <code>BEGIN TRAN</code>, <code>COMMIT</code>, <code>ROLLBACK</code> (le fichier revient à son état du BEGIN TRAN, même les tables créées entre-temps), <code>SAVE TRAN point</code> et <code>ROLLBACK TRAN point</code>. Avant, <code>ROLLBACK</code> ne faisait que remettre <code>@@TRANCOUNT</code> à 0, et <code>BEGIN TRAN</code> suivi d'un <code>UPDATE</code> sur la ligne suivante prenait UPDATE pour le nom de la transaction.</li>
	<li><b>INSERT</b> accepte maintenant des expressions dans VALUES (<code>VALUES (1 + 2, UPPER('a'), @v)</code>), <code>INSERT ... SELECT</code>, et applique les mêmes conversions et vérifications qu'UPDATE ; un INSERT de plusieurs lignes est entier ou n'est pas fait.</li>
</ul>

<b>Corrigé (demande 171) : DISTINCT, HAVING et SUBSTRING.</b>

<ul>
	<li><b>DISTINCT</b> ne retirait aucun doublon : le parseur marque le nœud <code>SELECT DISTINCT</code>, mais l'exécution cherchait le texte <code>DISTINCT</code> seul et ne le trouvait jamais. Les doublons sont maintenant retirés (tri stable sur toutes les colonnes affichées, la première ligne de chaque groupe est gardée), avant ORDER BY, TOP et OFFSET comme dans SQL Server ; <code>COUNT(DISTINCT col)</code> (que le parseur refusait), <code>SUM(DISTINCT col)</code> et <code>AVG(DISTINCT col)</code> fonctionnent aussi.</li>
	<li><b>HAVING</b> donnait un résultat vide : la condition était évaluée sur la ligne déjà regroupée, hors du groupe ; <code>COUNT(*)</code> ou <code>SUM(x)</code> y valaient NULL, et aucune ligne ne passait. Elle est maintenant évaluée dans le contexte du groupe (les agrégats de HAVING sont calculés sur les lignes du groupe, même s'ils ne sont pas dans la liste du SELECT), avec AND, OR, NOT.</li>
	<li><b>SUBSTRING</b> (et toutes les fonctions scalaires : UPPER, LEFT, REPLACE, CHARINDEX, LEN...) donnait NULL dans un SELECT : la valeur rendue par la fonction gardait la marque NULL de son initialisation. Elle est maintenant juste, y compris dans WHERE, ORDER BY, GROUP BY et HAVING.</li>
</ul>

<b>Corrigé (demande 171) : vitesse.</b> Chaque instruction (INSERT, SET, PRINT, IF, WHILE, chaque SELECT) réservait un jeu de résultats de travail de plus de 9 Mo (<code>New</code>), le remettait à zéro (<code>FillChar</code>) et le rendait (<code>Dispose</code>) ; le SELECT en réservait plusieurs, et l'ancien ORDER BY recopiait les lignes de 9 346 octets à chaque échange du tri rapide. Maintenant :

<ul>
	<li>trois zones de résultats sont réservées une seule fois, à la première requête, et réutilisées par échange de pointeurs (FROM, jointure, projection) ; INSERT, SET, PRINT, IF et WHILE n'en utilisent plus aucune ;</li>
	<li>ORDER BY, GROUP BY et DISTINCT trient un tableau d'indices (tri par fusion, stable : à clé égale, l'ordre de la table est gardé), puis les lignes sont permutées sur place, une seule fois ;</li>
	<li>WHERE est filtré en tassant les lignes dans la même zone ; ;</li>
	<li>une page où il reste de la place pour la table est retenue (la recherche de place d'un INSERT ne relit plus toute la base) ;</li>
	<li>OPEN d'un curseur garde le résultat par pointeur au lieu de le recopier.</li>
</ul>

Mesures dans OS2-Zero sous QEMU en mode déterministe (<code>-icount shift=1</code>), même méthode qu'à la demande 167 (ancien et nouveau SQLCMD.EXE dans le même système, tour à tour, trois tours chacun, programmes, scripts et bases sur le disque virtuel E:, médianes des trois tours) :

<table>
<tr><th>Opération</th><th>Avant (demande 167)</th><th>Après (demande 171)</th><th>Rapport</th></tr>
<tr><td>Création de la base (<code>--createmdf</code>)</td><td>40 ms</td><td>40 ms</td><td>= (à 10 ms près)</td></tr>
<tr><td>Script 1 : 3 CREATE TABLE et 10 INSERT</td><td>280 ms</td><td>50 ms</td><td><b>÷ 5,6</b></td></tr>
<tr><td>Script 2 : 1 000 INSERT (table de 6 colonnes, un lot GO par INSERT)</td><td>39 540 ms</td><td>950 ms</td><td><b>÷ 42</b></td></tr>
<tr><td>Script 3 : 1 000 INSERT (table de 5 colonnes)</td><td>39 570 ms</td><td>700 ms</td><td><b>÷ 57</b></td></tr>
<tr><td>Script 4 : 8 SELECT (agrégats ; WHERE, LIKE, ORDER BY sur deux colonnes ; GROUP BY et AVG ; HAVING ; INNER JOIN ; JOIN et GROUP BY ; UPPER, LEN, SUBSTRING ; DISTINCT)</td><td>1 780 ms</td><td>640 ms</td><td><b>÷ 2,8</b></td></tr>
<tr><td>Script 5 : 2 UPDATE, 2 DELETE et 2 CREATE INDEX (avant : analysés seulement ; maintenant : exécutés), puis 4 SELECT</td><td>850 ms</td><td>510 ms</td><td><b>÷ 1,7</b></td></tr>
<tr><td>Script 6 : DECLARE et boucle WHILE de 50 tours (3 SET par tour), SELECT des variables</td><td>5 960 ms</td><td>80 ms</td><td><b>÷ 74</b></td></tr>
<tr><td>20 lancements de <code>SQLCMD -S BASE.MDF -q "SELECT ... WHERE Id = n"</code></td><td>3 160 ms</td><td>2 070 ms</td><td><b>÷ 1,5</b></td></tr>
<tr><td><b>Total</b></td><td>91 170 ms</td><td>5 040 ms</td><td><b>÷ 18</b></td></tr>
</table>

Les trois tours donnent les mêmes temps à 30 ms près pour le nouveau programme, à 110 ms près (0,3 %) pour l'ancien. Le script 5 fait maintenant vraiment ses 2 UPDATE, 2 DELETE et 2 CREATE INDEX (l'ancien programme les analysait seulement) ; malgré ce travail de plus, il est plus rapide. Les 20 lancements <code>-q</code> restent dominés par le chargement du programme (743 Ko) et la lecture du catalogue. SQLCMD.EXE passe de 680 960 à 760 832 octets (nouveau moteur, DML, journal des pages). Dans QEMU, aux trois tours, les sorties des six scripts et des vingt <code>-q</code> du nouveau programme sont identiques entre elles et à celles de la version Linux (à l'accent près), et le <code>BASE.MDF</code> produit est le même octet pour octet que celui de la version Linux (212 992 octets ; l'ancien, 196 608 octets, n'avait reçu ni les UPDATE ni les DELETE) ; <code>SQLCMD --selftest</code> y donne 259 réussis sur 259.

<b>Nouveau (demande 171) : moteur de SELECT réécrit.</b> En plus des trois défauts demandés, la vérification du T-SQL de base a fait corriger :

<ul>
	<li><b>ORDER BY</b> sur plusieurs colonnes (chacune ASC ou DESC), sur un numéro de colonne (<code>ORDER BY 2</code>), sur un alias, sur <code>alias.colonne</code> ou sur une expression absente de la liste du SELECT ; NULL vient en premier, comme dans SQL Server ;</li>
	<li><b>TOP n</b>, <b>TOP n PERCENT</b>, <b>TOP n WITH TIES</b>, <b>OFFSET ... FETCH</b> ; <b>GROUP BY</b> sur plusieurs colonnes ou sur une expression (CASE) ; agrégats sur une table vide (<code>COUNT(*)</code> = 0, <code>SUM</code> = NULL) ;</li>
	<li><b>AVG</b> d'entiers rend un entier tronqué (2977 et non 2977.079208) ; SUM et AVG d'un DECIMAL gardent un DECIMAL ; <code>10.0 / 4</code> donne 2.5 (et non 0.0) ; la division par zéro donne « Msg 8134 » ;</li>
	<li><b>comparaisons</b> : chaînes sans tenir compte de la casse ni des espaces de fin (comme la collation par défaut de SQL Server), chaîne comparée à un nombre (<code>WHERE Id = '3'</code>, ce qu'envoie SQL Developer), logique à trois valeurs avec NULL (AND, OR, NOT, IN, NOT IN, BETWEEN, LIKE) ;</li>
	<li><b>LIKE</b> avec <code>%</code>, <code>_</code>, <code>[abc]</code>, <code>[a-f]</code> et <code>[^abc]</code> ; <b>JOIN</b> (INNER, LEFT, RIGHT, CROSS) avec <code>alias.colonne</code> et <code>alias.*</code>, alias de table sans AS ;</li>
	<li><b>UNION</b>, <b>UNION ALL</b>, <b>EXCEPT</b>, <b>INTERSECT</b> n'affichent plus que le résultat combiné (avant, chaque branche était aussi affichée) ; <b>ROW_NUMBER()</b> et les autres fonctions de fenêtre ne rendent plus NULL ; <code>SELECT @v = COUNT(*) FROM t</code> ; <code>SET @s += 'x'</code> ; <b>FETCH NEXT FROM curseur</b> affiche la ligne (avant, OPEN affichait tout et FETCH rien) ; <code>GETDATE()</code> rend la date et l'heure du système (et non le 1<sup>er</sup> janvier 2026) ;</li>
	<li>l'<b>affichage</b> ne coupe plus les lignes à 255 caractères ni les colonnes à 40 ; avec <code>-W</code>, la ligne de tirets suit la longueur du nom de colonne ; les erreurs de syntaxe donnent la ligne et la colonne (<code>-- Erreur : syntaxe, ligne L col C : ...</code>) ; une base qui n'a encore aucune table donne « table 'T' introuvable » et non plus « catalogue système non chargé » ; un lot (entre deux GO) peut dépasser 255 caractères, et une ligne aussi : elle était coupée à 255 caractères, ce qui rendait faux le DELETE que SQL Developer écrit sur une seule ligne pour une table de plusieurs colonnes.</li>
</ul>

Exactitude : <code>SQLCMD --selftest</code> passe de 227 à <b>259 essais</b>, tous réussis (groupe « [6] Tests du moteur (demande 171) » : 31 essais qui créent une base, exécutent UPDATE, DELETE, CREATE INDEX, DISTINCT, HAVING, SUBSTRING, transactions, dépassement d'un INT et un script à ligne de plus de 255 caractères, et vérifient les valeurs obtenues ; plus l'essai COUNT(DISTINCT) du parseur, qui était en commentaire). Sous Linux (<code>fpc -Mtp -O1</code>), 81 requêtes et suites d'instructions ont été comparées une à une avec SQLite 3 de Python sur la même base (scripts 1 à 3 : 1 000 clients, 1 000 ventes, 10 villes) : toutes donnent le même résultat et le même nombre de lignes affectées (agrégats, GROUP BY, HAVING, jointures, DISTINCT, IN, BETWEEN, LIKE, ORDER BY, TOP, OFFSET, UNION, UPDATE, DELETE, INSERT ... SELECT, transactions, index UNIQUE, DROP, TRUNCATE ; 5 d'entre elles vérifient qu'une erreur est bien signalée et que la base n'a pas changé). Dans QEMU, les sorties des six scripts et des vingt <code>-q</code> sont celles de Linux, à l'accent près (« affectée » en page de code 850).

Limites qui restent : pas d'arbre B (toute recherche lit la table entière ; un index ne sert qu'à la contrainte UNIQUE) ; au plus 1 000 lignes lues par table dans un SELECT, une jointure ou un UPDATE (un avertissement le dit) ; chaînes de 120 caractères au plus dans une expression (un UPDATE qui écrirait plus est refusé au lieu de couper) ; sous-requêtes (scalaire, <code>IN (SELECT ...)</code>, <code>EXISTS</code>), <code>WITH</code> (CTE), <code>SELECT ... INTO</code>, <code>OUTPUT</code>, <code>MERGE</code>, <code>ALTER TABLE</code>, <code>CREATE VIEW</code>, <code>CREATE TRIGGER</code> et <code>WITH ROLLUP</code> ne sont pas pris en charge (un message <code>-- Erreur : non supporté par SQLCMD : ...</code> le dit, sauf pour ROLLUP, ignoré ; avant, MERGE, ALTER TABLE et CREATE VIEW ne faisaient rien, sans message) ; une transaction ne peut toucher plus de 2 048 pages (16 Mo) ; DECIMAL de 9 chiffres au plus à la création d'une table ; <code>CREATE PROCEDURE p AS SELECT ...</code> exécute le SELECT à la création au lieu de le garder (défaut antérieur, non corrigé).

<b>Nouveau (demande 326) : moteur du SqlClient de Zero C# et base du site boso.</b> SQLCMD sert maintenant de moteur au <code>System.Data.SqlClient</code> de [Zero C#](Programmes-Developer-Kit#nouveau-demande-326--sqlclient-sur-les-bases-mdf-sqlcmd), qui le lance pour chaque commande, et il crée la base complète du site ASP.NET boso à partir de son <code>Script/boso.sql</code> d'origine. Ajouts :
<ul>
	<li><code>--client</code> : sortie faite pour un programme, une ligne par événement, champs séparés par une tabulation : <code>R n</code> (début d'un jeu de résultats), <code>C nom type</code> (I int, L bigint, B bit, F float, M decimal, D date <code>aaaa-mm-jj hh:mm:ss.fff</code>, S chaîne, G guid, X binaire), <code>D valeurs</code> (<code>\N</code> pour NULL ; <code>\\</code>, <code>\t</code>, <code>\r</code>, <code>\n</code> échappés), <code>E n</code>, <code>A n</code> (lignes touchées, sauf SET NOCOUNT ON), <code>X numéro niveau message</code> (erreur, avec le numéro de SQL Server : 208, 102, 245, 544, 2714, 2812, 5120 si le .MDF ne s'ouvre pas...), <code>M texte</code>, et à la fin <code>I n</code> (dernière identité) ; <code>--lastid=n</code> donne la valeur de départ de <code>@@IDENTITY</code>.</li>
	<li><code>IDENTITY(graine, pas)</code> (types entiers ; la colonne devient NOT NULL ; Msg 544 pour une valeur explicite), <code>SET IDENTITY_INSERT table ON|OFF</code>, <code>SCOPE_IDENTITY()</code> et <code>@@IDENTITY</code> (NULL tant que rien n'a été inséré), <code>DEFAULT</code> constant ou fonction sans argument (<code>DEFAULT 'A'</code>, <code>DEFAULT 0</code>, <code>DEFAULT GETDATE()</code>), le mot-clé <code>DEFAULT</code> dans VALUES et <code>INSERT ... DEFAULT VALUES</code> ; identité et défaut sont rangés dans syscolpars du .MDF et retrouvés à la réouverture.</li>
	<li>Colonnes <code>TEXT</code>, <code>NTEXT</code>, <code>VARCHAR(MAX)</code>, <code>NVARCHAR(MAX)</code> (rangées en VARCHAR(8000) / NVARCHAR(4000)).</li>
	<li>Variables typées : <code>DECLARE @a int = 5, @b varchar(3) = 'abcdef'</code> (plusieurs par DECLARE, valeur initiale) ; <code>SET</code> convertit vers le type déclaré (<code>SET @i = '12'</code> puis <code>@i + 1</code> vaut 13 ; chaîne coupée à la longueur déclarée ; Msg 245 si la conversion échoue).</li>
	<li>Littéraux binaires <code>0x...</code>, <code>CAST(0x00009A4D00F82327 AS DateTime)</code> (2008-02-25 15:03:26, la forme des scripts générés par SQL Server), <code>CAST</code>/<code>CONVERT</code> d'une chaîne en DATETIME avec les millisecondes, <code>COLLATE</code> accepté et ignoré ; un nom seul sur une ligne donne <code>Msg 2812</code> (procédure stockée introuvable), une expression seule <code>Msg 102</code>.</li>
	<li><code>-f i:1252</code> (aussi 28591, ou 65001 pour UTF-8) : le script est en Windows-1252 / ISO-8859-1 (comme <code>Script/boso.sql</code>) et ses lettres accentuées sont rangées en page 850, celle d'OS2-Zero.</li>
	<li><code>--alias=serveur[/base]=fichier.mdf</code> (ou un dossier) : écrit ou remplace l'alias dans SQLALIAS.INI (variable <code>SQLALIAS</code>, sinon racine du lecteur de la cible, sinon dossier courant) ; <code>--alias</code> seul affiche les fichiers d'alias.</li>
</ul>

<b>Corrigé (demande 326).</b> Une chaîne vide (<code>''</code>) rangée dans une colonne VARCHAR ou NVARCHAR était relue NULL (une longueur nulle était prise pour NULL, alors que le bitmap des NULL le dit déjà) : <code>Password varchar(100) DEFAULT ''</code> de boso, ou une adresse IP vide, devenaient NULL. Une jointure par égalité entre un entier et une chaîne (<code>bosolog.TypeAction=bosotypeaction.MID</code> de boso) ne trouvait aucune ligne : la jointure par hachage plaçait 1 et '1' dans deux seaux différents ; elle passe maintenant à la boucle imbriquée, qui compare comme SQL Server, et le hachage suit la comparaison (casse et espaces de fin ignorés, 5 = 5.0). Dans cette jointure, <code>NULL = NULL</code> n'est plus vrai.

Pour la base de démonstration de boso : <code>C:\SQLDATA\BOSODB.CMD</code> (voir [SqlClient sur les bases .MDF](Programmes-Developer-Kit#nouveau-demande-326--sqlclient-sur-les-bases-mdf-sqlcmd)). Essayé sur l'hôte (Free Pascal, <code>--selftest</code> toujours réussi) avec les 54 requêtes distinctes de boso et dans OS2-Zero sous QEMU (création de boso.mdf en 2,0 s, programmes C# d'essai) ; un lancement de SQLCMD sur boso.mdf coûte de 200 à 280 ms sous QEMU (démarrage 78 ms, ouverture de la base 120 ms).

## Commande CONDA : clone de conda (CONDA.PAS)

<b>Nouveau (demande 169).</b> <b>CONDA</b> (<code>CONDA.PAS</code>, à la racine, compilé par la boucle des <code>*.PAS</code> de BUILD) est un clone de la commande <b>conda</b> 24.11 d'Anaconda : il crée des environnements Python, y installe des paquets conda (<code>.tar.bz2</code>), résout les dépendances et les contraintes de version, et tient les mêmes fichiers que conda (<code>conda-meta\*.json</code>, <code>conda-meta\history</code>, <code>.condarc</code>, <code>environments.txt</code>, cache <code>pkgs\</code>). Les messages sont en français, la mise en page reprend celle de conda (plan de la transaction, tableau des téléchargements, « Préparation de la transaction : terminée »...). <code>conda --help</code>, <code>conda /?</code> et <code>conda COMMANDE --help</code> donnent l'aide.

<ul>
	<li><b>Commandes</b> : <code>create</code> (<code>-n nom</code>, <code>-p chemin</code>, <code>--clone</code>, <code>--file</code>, liste de paquets avec contraintes : <code>python=3.8</code>, <code>"toml&gt;=0.10"</code>, <code>pkg=ver=build</code>, <code>canal::pkg</code>), <code>install</code>, <code>remove</code>/<code>uninstall</code> (les paquets qui en dépendent sont retirés aussi ; <code>--all</code> retire l'environnement), <code>update</code>/<code>upgrade</code>, <code>list</code> (<code>--export</code>, <code>--explicit</code>, <code>--revisions</code>, <code>--canonical</code>), <code>search</code> (motifs <code>*</code>, <code>--info</code>), <code>activate</code>/<code>deactivate</code>, <code>env list|export|create|update|remove</code> (fichiers <code>environment.yml</code>), <code>run -n nom commande</code>, <code>info</code> (<code>--envs</code>, <code>--base</code>), <code>config</code> (<code>--show</code>, <code>--get</code>, <code>--add</code>, <code>--append</code>, <code>--prepend</code>, <code>--remove</code>, <code>--set</code>, <code>--remove-key</code>, <code>--show-sources</code>), <code>clean</code> (<code>-a</code>, <code>-i</code>, <code>-p</code>, <code>-t</code>), <code>rename</code>, <code>notices</code>, <code>init</code>.</li>
	<li><b>Options communes</b> : <code>-y</code>/<code>--yes</code>, <code>-q</code>, <code>--dry-run</code>, <code>-c canal</code>, <code>--override-channels</code>, <code>--json</code> (réponse JSON comme celle de conda : c'est par elle que travaille <a href="Programmes-Developer-Kit#zeroconda-appszcondapas">ZeroConda</a>). Sans <code>-y</code>, CONDA demande <code>Continuer ([y]/n) ?</code>. Les erreurs ont les noms de conda (<code>PackagesNotFoundError</code>, <code>EnvironmentNameNotFound</code>, <code>UnsatisfiableError</code>...) et le code de sortie 1.</li>
	<li><b>Racine</b> : <code>C:\CONDA</code> sur un système installé ; sur le CD en direct (où C: n'a qu'une petite zone inscriptible en mémoire), <code>D:\CONDA</code>, sur le disque virtuel. La variable <code>CONDA_ROOT</code> choisit une autre racine. Environnements dans <code>envs\NOM</code>.</li>
	<li><b>Canal local « zero »</b> : <code>C:\CONDAPKG</code> (IMAGE/CONDAPKG dans le dépôt, <code>CONDA_ZERO_CHANNEL</code> pour un autre dossier) : <code>REPODATA.JSN</code> (le <code>repodata.json</code> du canal, noms de fichiers 8.3) et treize paquets Python purs de conda-forge (licences MIT, BSD ou Apache, fichiers de licence inclus) : appdirs 1.4.4, colorama 0.4.5 et 0.4.6, idna 2.10 et 3.4, jmespath 1.0.1, packaging 21.3, ply 3.11, pyparsing 3.0.9, toml 0.10.1 et 0.10.2, tomli 2.0.1, et le paquet <b>python 3.8.20</b> propre à OS2-Zero (sous-répertoire <code>os2-32</code>), qui représente C:\PYTHON3.EXE. Le canal <code>defaults</code> désigne ce canal local.</li>
	<li><b>Paquets</b> : CONDA décompresse lui-même le bzip2 (plusieurs flux, contrôle CRC) et l'archive tar, vérifie l'empreinte SHA-256 donnée par le <code>repodata.json</code>, place les paquets <code>noarch: python</code> dans <code>Lib\site-packages</code> et <code>Scripts</code>, et écrit le <code>python.exe</code> de l'environnement : un lanceur (copie de CONDA.EXE) qui met <code>Lib\site-packages</code> de l'environnement dans <code>PYTHONPATH</code> et lance C:\PYTHON3.EXE.</li>
	<li><b>Activation</b> : <code>conda activate NOM</code> met <code>CONDA_PREFIX</code>, <code>CONDA_DEFAULT_ENV</code>, <code>CONDA_SHLVL</code>, <code>PATH</code>, <code>PYTHONPATH</code> et l'invite (<code>(NOM) [D:\]</code>) ; <code>conda deactivate</code> rétablit l'état précédent (pile d'environnements comme conda). Dans OS2-Zero, l'environnement des processus est commun au système : l'activation vaut pour toutes les sessions.</li>
	<li><b>Canaux distants</b> : <code>-c conda-forge</code>, <code>-c pkgs/main</code> ou une adresse <code>https://</code> : CONDA lit <code>noarch/repodata.json.bz2</code> en HTTPS (TLS32) et ne garde que les paquets <code>noarch</code> Python ; le cache va dans <code>pkgs\cache</code>.</li>
</ul>

Exemple sur le CD en direct :

<pre>
D:
conda create -n demo python=3.8 packaging -y
conda activate demo
conda install appdirs -y
python -c "import appdirs as a; print(a.__version__)"
conda env export -f D:\DEMO.YML
conda deactivate
</pre>

Essais dans QEMU (CD en direct, console COM1 et fenêtre OS/2) : <code>--version</code>, <code>info</code>, <code>create</code> avec dépendances (packaging entraîne pyparsing), <code>activate</code> (invite et variables), lanceur <code>python</code> (<code>import appdirs</code>), <code>install</code>, <code>list</code>, <code>remove</code>, <code>update</code> (toml 0.10.1 vers 0.10.2), <code>env export -f</code>, <code>env create -f</code>, <code>env list</code>, <code>remove --all</code>, <code>search</code>, <code>config --add/--show/--remove channels</code>, <code>run -n demo python -c</code>, <code>clean --all</code>, <code>env list --json</code>. Les canaux distants n'ont été essayés que dans la version Linux de CONDA (Free Pascal), avec <code>conda.anaconda.org</code> : la lecture d'un <code>repodata.json.bz2</code> de 1 Mo et le téléchargement d'un paquet sont vérifiés là, pas encore dans OS2-Zero.

<b>Limites</b> : les paquets qui contiennent du code compilé (sous-répertoires <code>win-*</code>, <code>linux-*</code>) ne peuvent pas tourner sous OS2-Zero et ne sont pas proposés ; format <code>.conda</code> et points d'entrée (<code>entry_points</code>) non pris en charge ; <code>PYTHONPATH</code> est écrit sans lettre d'unité (PYTHON3 ne séparait <code>PYTHONPATH</code> que par <code>:</code>) : lancer Python depuis l'unité de la racine (D: sur le CD en direct). Avant la demande 172, un paquet à sous-modules (packaging, toml, pyparsing...) s'installait bien mais son importation échouait (<code>ImportError: cannot import name ... (unknown location)</code>) : c'était un défaut de PYTHON3 (le <code>__path__</code> d'un paquet n'y était pas une liste), pas de CONDA.

<b>Corrigé (demande 177) : défauts d'OS2PC trouvés avec CONDA.</b> Le <code>__path__</code> qui n'était pas une liste venait d'un défaut d'OS2PC (un constructeur de tableau <code>[x]</code> passé à un paramètre de type tableau dynamique était compilé comme un ensemble), contourné dans PYTHON3 ; et en écrivant CONDA, une fonction <code>Char</code> qui affecte un littéral à <code>Result</code> rendait un octet faux, d'où la constante <code>DIRSEP</code>. Les deux défauts sont corrigés dans OS2PC (voir [Construction](Construction#os2pc--quatre-défauts-corrigés-variables-initialisées-constructeur-de-tableau-dynamique-fonction-char-with)) ; CONDA.PAS ne change pas.

<b>Corrigé (demande 172, PYTHON3)</b> : les paquets à sous-modules s'importent ; <code>PYTHONPATH</code> accepte aussi <code>;</code> comme séparateur et les lettres d'unité (<code>D:\CONDA\envs\demo\Lib\site-packages;C:\</code>) ; six, attrs, toolz, tabulate, docopt, pyparsing 2, appdirs et idna, qui butaient sur d'autres manques de PYTHON3, s'importent aussi (voir <a href="Programmes-Outils-IA#outils-ia--python-3-résumé-automatique-sumy-et-agent-conversationnel">Python 3</a>).

<img width="640" height="480" alt="OS2-Zero : commande CONDA dans une fenêtre OS/2 (env list, search, list)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CONDA.png" />

<b>Nouveau (demande 212) : fiche complète d'un paquet, <code>conda search --info</code>.</b> Avec <code>-i</code>/<code>--info</code>, <code>conda search</code> ajoute à la fiche de chaque paquet (fichier, version, build, taille, licence, date, résumé, dépendances) ce que le paquet dit de lui-même : <b>auteur</b> et courriel, responsable, <b>site</b>, sources, documentation et la <b>description complète</b> (en fin de fiche, en retrait). Ces données sont lues dans <code>info/about.json</code> et dans le <code>METADATA</code> du <code>.dist-info</code> (en-tête Author, Author-email, Maintainer, Home-page, Summary, Project-URL ; description après la ligne vide ou champ Description), dans le cache <code>pkgs\nom-version-build</code> si le paquet y est déjà extrait, sinon dans l'archive <code>.tar.bz2</code> du canal local, décompressée en mémoire (rien n'est écrit ; une archive distante absente du cache n'est pas téléchargée pour cela). Un paquet sans <code>METADATA</code> (le paquet python d'OS2-Zero, simple lanceur) donne « auteur : (non fourni) ». Avec <code>--json</code>, chaque enregistrement reçoit <code>"channel_name"</code> et un objet <code>"about"</code> (<code>author</code>, <code>author_email</code>, <code>maintainer</code>, <code>maintainer_email</code>, <code>home</code>, <code>dev_url</code>, <code>doc_url</code>, <code>license</code>, <code>summary</code>, <code>description</code>, <code>source</code> : <code>cache</code> ou <code>archive</code>) : c'est ce que lit la boîte <a href="Programmes-Developer-Kit#zeroconda-appszcondapas">Propriétés du paquet</a> de ZeroConda. Exemple : <code>conda search appdirs==1.4.4 --info</code> ; <code>conda search --help</code> le décrit. <b>Corrigé en passant :</b> dans la sortie <code>--json</code> de <code>search</code>, <code>env list</code> et <code>config --show</code>, un guillemet typographique (U+201C, U+201D) devenu <code>"</code> en page 850 fermait la chaîne JSON ; il est maintenant protégé (<code>\"</code>). Essais : sous Linux (version Free Pascal) et dans QEMU par <code>ZCONDA /TEST</code> (appdirs, python, pyparsing, idna, paquet absent : 34 essais, 0 échec).

HELP de CMD.EXE liste maintenant aussi <b>CONDA</b> (111 commandes externes), et la Référence des commandes (VIEW CMDREF CONDA) a sa page.

## Commande PIP : clone de pip (PIP.PAS)

<b>Nouveau (demande 317).</b> <b>PIP</b> (<code>PIP.PAS</code>, à la racine, compilé par la boucle des <code>*.PAS</code> de BUILD) est un clone de la commande <b>pip</b> de Python, version <b>24.3.1</b> : la dernière version de pip qui accepte Python 3.8, celui de <code>C:\PYTHON3.EXE</code> (3.8.20). Il installe des paquets distribués en <b>wheels</b> (<code>.whl</code>) avec leurs dépendances, depuis <b>PyPI</b> (https://pypi.org) ou depuis l'<b>index local</b> du CD (<code>C:\PIPPKG</code>), les met à jour, les désinstalle, les liste et les décrit. Les commandes, les options et les sorties lues par des programmes (<code>pip list</code>, <code>freeze</code>, <code>show</code>, <code>inspect</code>, <code>--format=json</code>, <code>--report</code>) sont celles de pip ; les messages sont en français (« Collecte de six », « Installé avec succès : six-1.17.0 », <code>ERREUR :</code>, <code>AVERTISSEMENT :</code>). <code>pip --help</code>, <code>pip /?</code>, <code>pip help COMMANDE</code> et <code>pip COMMANDE --help</code> donnent l'aide ; <code>pip --version</code> (ou <code>-V</code>) répond <code>pip 24.3.1 from D:\PYTHON38\Lib\site-packages\pip (python 3.8)</code>.

<ul>
	<li><b>Commandes</b> : <code>install</code>, <code>download</code> (<code>-d</code>), <code>wheel</code> (<code>-w</code> : copie des wheels déjà construites), <code>uninstall</code> (<code>-y</code>, <code>-r</code>), <code>list</code> (<code>--outdated</code>, <code>--uptodate</code>, <code>--not-required</code>, <code>--format=columns|freeze|json</code>, <code>--exclude</code>, <code>-v</code>), <code>freeze</code> (<code>--all</code>), <code>show</code> (Name, Version, Summary, Home-page, Author, Author-email, License, Location, Requires, Required-by ; <code>-f</code> : Files ; <code>-v</code> : classificateurs, points d'entrée, adresses), <code>check</code>, <code>inspect</code> (JSON), <code>index versions</code>, <code>cache dir|info|list|remove|purge</code>, <code>config list|get|set|unset|edit|debug</code>, <code>hash</code>, <code>debug</code>, <code>completion</code>. <code>pip search</code> rend l'erreur du pip actuel (PyPI a retiré son API de recherche XML-RPC), puis cherche dans l'index local.</li>
	<li><b>Exigences</b> (PEP 508) : <code>six</code>, <code>six==1.16.0</code>, <code>"idna&gt;=3,&lt;4"</code>, <code>requests[socks]</code>, marqueurs (<code>; python_version &lt; "3.9"</code>), <code>nom @ adresse</code>, chemin d'une wheel ; fichiers <code>-r</code> (lignes de suite, commentaires, <code>${VARIABLE}</code>, <code>-r</code>/<code>-c</code> imbriqués, <code>-i</code>, <code>--extra-index-url</code>, <code>-f</code>, <code>--hash=sha256:...</code>) et de contraintes <code>-c</code>. Options d'installation : <code>-U</code> (<code>--upgrade-strategy only-if-needed|eager</code>), <code>--no-deps</code>, <code>--force-reinstall</code>, <code>-I</code>, <code>-t</code>/<code>--target</code>, <code>--user</code>, <code>--prefix</code>, <code>--root</code>, <code>--pre</code>, <code>--dry-run</code>, <code>--report</code>, <code>--require-hashes</code>, <code>--python-version</code>, <code>--no-warn-script-location</code>, <code>-q</code>, <code>-v</code>.</li>
	<li><b>Résolution des dépendances</b> : versions PEP 440 complètes (époques, pré-versions, <code>.post</code>, <code>.dev</code>, versions locales ; <code>==</code>, <code>!=</code>, <code>&gt;=</code>, <code>&lt;=</code>, <code>&gt;</code>, <code>&lt;</code>, <code>~=</code>, <code>===</code>, <code>==1.*</code>), Requires-Dist et extras du <code>METADATA</code>, marqueurs (Python 3.8, <code>sys_platform</code> win32 et <code>os_name</code> nt, comme PYTHON3.EXE : colorama vient donc avec click), Requires-Python ; retour arrière sur les candidats ; en cas d'échec, le message de conflit de pip (« ResolutionImpossible ») avec les exigences en cause.</li>
	<li><b>Wheels</b> : seules les wheels en <b>Python pur</b> (<code>py3-none-any</code>, <code>py2.py3-none-any</code>...) s'installent ; une wheel compilée est refusée (« ... is not a supported wheel on this platform ») et une archive source (sdist) n'est pas construite : un message demande une wheel. PIP lit lui-même le ZIP (inflate en Pascal, CRC-32), vérifie le sha256 de l'archive (donné par l'index) et de chaque fichier (RECORD d'origine), place les <code>.data/</code>, écrit <code>INSTALLER</code> (« pip »), <code>REQUESTED</code>, <code>direct_url.json</code> et un <code>RECORD</code> (sha256 en base64, tailles, lignes triées, fins de ligne CR LF) identique octet pour octet à celui du vrai pip. La désinstallation suit le RECORD.</li>
	<li><b>Scripts</b> : chaque point d'entrée <code>console_scripts</code> devient <code>Scripts\nom-script.py</code> et <code>Scripts\nom.CMD</code> (<code>C:\PYTHON3.EXE ...-script.py %1 ... %9</code>) ; un avertissement dit, comme pip, quand ce dossier n'est pas dans <code>PATH</code>.</li>
	<li><b>Emplacements</b> : <code>site-packages</code> = <code>D:\PYTHON38\Lib\site-packages</code> sur le CD en direct (D:, le disque virtuel, est le seul inscriptible), <code>C:\PYTHON38\Lib\site-packages</code> sur un disque dur, <code>PYTHONHOME</code> pour un autre préfixe, l'environnement de <a href="#commande-conda--clone-de-conda-condapas">CONDA</a> actif (<code>CONDA_PREFIX</code>) s'il y en a un ; <code>--user</code> : <code>%APPDATA%\Python\Python38\site-packages</code>. Configuration : <code>C:\PIP\pip.ini</code>, <code>%APPDATA%\pip\pip.ini</code>, <code>&lt;préfixe&gt;\pip.ini</code>, <code>PIP_CONFIG_FILE</code> et les variables <code>PIP_&lt;OPTION&gt;</code>. Cache : <code>%APPDATA%\pip\Cache\wheels</code>.</li>
	<li><b>Index</b> : par défaut PyPI (API simple en JSON, PEP 691, sinon la page HTML PEP 503 ; METADATA seul quand PyPI le propose, PEP 658), en HTTPS par TLS32.DLL, redirections et transfert « chunked ». Si le réseau manque, un avertissement le dit et l'<b>index local</b> <code>C:\PIPPKG</code> prend le relais ; <code>--zero-index</code> : l'index local seulement ; <code>--no-zero-index</code> : jamais (<code>zero-index-mode = only|never</code> dans pip.ini ; <code>PIP_ZERO_DIR</code> ou <code>--zero-dir</code> pour un autre dossier).</li>
	<li><b>Index local</b> (IMAGE/PIPPKG dans le dépôt) : <code>INDEX.JSN</code> et 18 wheels pures copiées de PyPI octet pour octet, sous des noms 8.3 (<code>SIX1170.WHL</code>...) : six 1.16.0 et 1.17.0, idna 3.7 et 3.10, packaging 24.2, pyparsing 3.1.4, colorama 0.4.6, attrs 24.2.0, tabulate 0.9.0, python-dateutil 2.9.0.post0, tomli 2.2.1, toml 0.10.2, certifi 2024.8.30, urllib3 2.2.3, charset-normalizer 3.4.0, requests 2.32.3, typing_extensions 4.12.2, click 8.1.7 ; licences MIT, BSD, Apache 2.0, MPL 2.0 (certifi) et PSF (typing_extensions) ; 1,26 Mo.</li>
	<li><b>python3 -m pip</b> : PIP pose dans le <code>site-packages</code> un petit paquet <code>pip</code> (<code>pip\__main__.py</code>, qui relance PIP.EXE avec les mêmes arguments) et <code>pip-24.3.1.dist-info</code> ; <code>python3 -m pip list</code> fonctionne et <code>pip list</code> montre pip, comme sous Windows.</li>
	<li><b>PYTHON3.EXE</b> : pour que les paquets installés s'importent, PYTHON3 ajoute maintenant à <code>sys.path</code>, comme le module <code>site</code> de CPython sous Windows et seulement s'ils existent, le site utilisateur (<code>PYTHONUSERBASE</code>, sinon <code>%APPDATA%\Python</code>, <code>\Python38\site-packages</code> ; pas avec <code>-s</code>, <code>-I</code> ni <code>PYTHONNOUSERSITE</code>) puis <code>&lt;préfixe&gt;\Lib\site-packages</code> (<code>PYTHONHOME</code>, sinon <code>D:\PYTHON38</code> sur le CD en direct, <code>C:\PYTHON38</code> sur disque dur ; pas avec <code>-S</code>).</li>
	<li><b>Essais</b> : <code>pip /TEST</code> (ou <code>--test</code>) fait 64 essais (versions, spécifications, marqueurs, inflate, SHA-256, CRC-32, étiquettes, index local, résolution de requests, conflits, installation dans un dossier temporaire, RECORD, list, show, freeze, désinstallation) et finit par « PIP /TEST : 64 essais, 64 OK, 0 ECHEC ».</li>
</ul>

```
pip install six
pip install "idna>=3,<4" python-dateutil
pip install -r D:\REQ.TXT
pip list --outdated
pip show -f six
pip freeze > D:\REQ.TXT
pip uninstall -y six
python3 -m pip --version
```

<img width="640" height="480" alt="OS2-Zero : pip install requests dans une fenêtre OS/2 (PyPI injoignable, index local C:\PIPPKG)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PIP_INSTALL.png" />

<img width="640" height="480" alt="OS2-Zero : pip list, python3 qui importe six et dateutil, pip check" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PIP_LIST.png" />

Essais dans QEMU (CD en direct, console COM1 et fenêtre OS/2) : <code>pip --version</code> ; <code>pip install six</code> sans réseau (PyPI refusé, index local) ; <code>python3 -c "import six"</code> ; <code>pip list</code>, <code>pip show -f six</code>, <code>pip freeze</code> (<code>six @ file:///D:/DL/...</code> après une installation par fichier), <code>pip uninstall -y</code>, <code>pip install -r</code> (tabulate et python-dateutil, avec six en dépendance), <code>pip check</code>, <code>pip download -d</code>, <code>pip install fichier.whl</code>, <code>--target</code> puis <code>uninstall --path</code>, <code>python3 -m pip --version</code> et <code>python3 -m pip list</code>, le script <code>tabulate.CMD --help</code>, <code>pip /TEST</code>. Sous Linux (version Free Pascal) : installation de requests, python-dateutil, tabulate et click par <code>--target</code>, comparée à celle du vrai pip (<code>pip install --target</code>) : mêmes fichiers, octet pour octet, RECORD compris ; paquets importés par le Python de l'hôte et lus par <code>importlib.metadata</code> et par le vrai <code>pip list --path</code> ; PyPI réel (six, tomli 2.0.*, iniconfig : iniconfig 2.1.0 est choisi parce que les versions suivantes demandent Python 3.10) ; <code>pip download</code> comparé à celui du vrai pip avec <code>--python-version 3.8</code> (mêmes versions).

<b>Limites</b> : dans QEMU, la connexion à PyPI s'arrêtait à la négociation TLS (« Le serveur TLS demande un autre groupe que X25519 », limite de TLS32.DLL avec le serveur rencontré) et PIP passait alors à l'index local ; <b>corrigé par la demande 375</b> (TLS32.DLL répond maintenant au HelloRetryRequest, voir [Zero Git](#corrigé-demande-375--githubcom-sans-mandataire-et-accents-en-page-850)) : dans QEMU, sans mandataire, <code>PIP download six --no-deps -d D:\DL</code> télécharge la wheel depuis PyPI (« Téléchargé avec succès : six », 11 050 octets). Sur le C: du CD en direct, <code>-d C:\DL</code> s'arrête à « impossible d'écrire C:\DL\six-1.17.0-py2.py3-none-any.whl » après le téléchargement (disque virtuel du CD, non examiné). Pas de construction de sdist ni de wheels compilées, pas d'installations modifiables (<code>-e</code>), pas de fichiers <code>.pyc</code>. Les scripts <code>.CMD</code> passaient au plus 9 arguments (CMD.EXE ne connaissait pas <code>%*</code> dans un fichier de commandes) ; corrigé par la demande 318 : ils passent maintenant tous les arguments par <code>%*</code> (voir « %* dans un fichier de commandes »). Tous les paquets ne s'importent pas encore dans PYTHON3.EXE : six, python-dateutil, idna, tomli, toml, packaging, tabulate et colorama s'importent ; requests (urllib3 arrête PYTHON3), certifi (<code>importlib.resources</code>), charset-normalizer (<code>encodings.aliases</code>), attrs, pyparsing, click (<code>ctypes</code>) et typing_extensions butent sur des manques de PYTHON3, pas de PIP (ils s'installent et s'importent avec un CPython).

<b>Défauts d'OS2PC contournés dans PIP.PAS</b> : (1) une wheel gardée en mémoire dans un tableau global d'<code>AnsiString</code> (<code>AddStr(CacheData, Data)</code> depuis un paramètre <code>Var</code>, puis relue par <code>Data := CacheData[K]</code>) revenait abîmée (8 ou 45 octets au lieu de 11 050) : PIP relit maintenant le fichier vérifié ; de petits programmes d'essai (T318 à T321) s'arrêtent aussi sans finir dans OS2-Zero après <code>AddStr</code> d'une chaîne dans un tableau global puis la relecture de l'élément, alors que les mêmes programmes marchent avec Free Pascal ; (2) dans <code>Check('texte', WheelSupported('six-...whl'))</code>, la fonction recevait une autre chaîne que son littéral : PIP calcule maintenant ces valeurs avant l'appel.

HELP de CMD.EXE liste maintenant aussi <b>PIP</b> (136 commandes externes).

## Commande DBASE : Zero dBASE (DBASE.PAS)

<code>DBASE</code> lance Zero dBASE, le gestionnaire de bases de données en mode texte à la manière de dBASE III Plus (objet « Zero dBASE » du dossier Productivité). Tapée dans l'« Invite de commandes OS/2 », la commande l'ouvre en plein écran ; sans programme, elle se place dans <code>C:\DBASE</code> (bases, index, rapports et programmes d'exemple). <code>DBASE MENU</code> exécute <code>MENU.PRG</code> (cherché aussi dans <code>C:\DBASE</code>), puis donne le point d'invite ; <code>DBASE base.DBF</code> ouvre la base dans l'Assistant ; <code>DBASE /INVITE</code> commence au point d'invite ; <code>/FR</code> et <code>/EN</code> choisissent la langue (sinon <code>SET LANGUAGE</code>) ; <code>DBASE /TEST [répertoire]</code> fait les essais (résultats sur COM1) et <code>DBASE /EXEMPLES [répertoire]</code> écrit les exemples. HELP de CMD.EXE la liste, et la page DBASE de la référence des commandes (VIEW CMDREF) la décrit.

<img width="720" height="400" alt="Le point d'invite de Zero dBASE" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DBASE_INVITE.png" />

Description complète : [Zero dBASE](Programmes-Productivité#zero-dbase-dbasepas--bases-de-données-en-mode-texte-façon-dbase-iii-plus).

HELP de CMD.EXE liste maintenant aussi <b>DBASE</b> (113 commandes externes, avec CONDA et ST), et la Référence des commandes (VIEW CMDREF DBASE) a sa page.

## Commande SOUND : régler le son et l'égaliseur (SOUND.PAS)

<b>Nouveau (demande 189).</b> <code>SOUND</code> sans paramètre ouvre toujours l'objet Son (carnet Volume, Égaliseur, Sons, Matériel). Avec des réglages, la commande n'ouvre plus de fenêtre : elle les applique par MDM.DLL (pour tout le système, programmes qui jouent déjà compris), les garde dans OS2.INI comme le carnet, puis affiche l'état. <code>SOUND /?</code> (ou <code>/H</code>, <code>/AIDE</code>) affiche l'aide en un écran.

<img width="720" height="400" alt="SOUND /? dans une session OS/2 plein écran" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SOUND_AIDE.png" />

<table>
	<tr><th>Paramètre</th><th>Effet</th></tr>
	<tr><td><code>/GENERAL:n</code> (ou <code>/VOL:n</code>)</td><td>volume général, 0 à 100 ; <code>+n</code> ou <code>-n</code> : relatif (<code>/GENERAL:-10</code>)</td></tr>
	<tr><td><code>/BALANCE:n</code></td><td>0 = gauche, 50 = centre, 100 = droite (relatif aussi)</td></tr>
	<tr><td><code>/MUET[:OUI|NON]</code> (ou <code>/MUTE</code>)</td><td>couper ou rendre le son (sans valeur : couper)</td></tr>
	<tr><td><code>/NUMERIQUE:n</code>, <code>/SYNTHE:n</code>, <code>/CD:n</code>, <code>/LIGNE:n</code>, <code>/MICRO:n</code></td><td>volume de chaque source, 0 à 100</td></tr>
	<tr><td><code>/EGALISEUR:OUI|NON</code></td><td>activer l'égaliseur</td></tr>
	<tr><td><code>/PREAMPLI:n</code></td><td>préamplification, -12 à +12 dB</td></tr>
	<tr><td><code>/EQ:b1,...,b10</code></td><td>les dix bandes (31, 62, 125, 250, 500 Hz, 1, 2, 4, 8, 16 kHz), -12 à +12 dB</td></tr>
	<tr><td><code>/BANDE:f:n</code></td><td>une seule bande : <code>f</code> = 31, 62, 125, 250, 500, 1K, 2K, 4K, 8K, 16K (ou 1000, 16000...) ou son rang 1 à 10</td></tr>
	<tr><td><code>/PREREGLAGE:nom</code></td><td>Plat, Rock, Pop, Jazz, Classique, Voix, Graves+, Aigus+ : bandes et préamplification du préréglage du carnet, égaliseur activé</td></tr>
	<tr><td><code>/SONS:OUI|NON</code>, <code>/VOLSONS:n</code></td><td>sons du système et leur volume</td></tr>
	<tr><td><code>/DEFAUT</code></td><td>volumes d'origine (80, balance 50, son rendu, numérique 100, synthé et CD 80, ligne 60, micro 0), égaliseur arrêté et à plat</td></tr>
	<tr><td><code>/ETAT</code> (ou <code>/STATUS</code>)</td><td>affiche les réglages sans rien changer</td></tr>
</table>

Les paramètres sont lus dans l'ordre (<code>/DEFAUT /GENERAL:60</code> remet tout à l'origine puis met le volume à 60) ; les mots OUI/NON acceptent aussi O, N, ON, OFF, 1, 0. Si un paramètre est faux (valeur hors limites, bande inconnue, dix bandes attendues, paramètre inconnu), un message le dit, suivi de « Aucun réglage n'a été changé. » : rien n'est appliqué, même les paramètres justes de la même ligne, et le code de retour est 1 (0 sinon, utilisable dans un .CMD avec <code>&amp;&amp;</code> et <code>||</code>). <code>/TEST</code>, <code>/VOLUME</code> et <code>/PAGE:n</code> gardent leur sens et ne se mêlent pas aux réglages.

<img width="720" height="400" alt="SOUND /GENERAL:45 /BALANCE:30 /MUET /PREREGLAGE:JAZZ et l'état affiché" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SOUND_REGLAGES.png" />

Le carnet ouvert ensuite (<code>SOUND /PAGE:2</code>) montre les réglages faits en ligne de commande : égaliseur activé, préamplification -2 dB, bandes du préréglage Jazz.

<img width="640" height="480" alt="Page Égaliseur de l'objet Son après SOUND /PREREGLAGE:JAZZ" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SOUND_CLI_JAZZ.png" />

Essais (QEMU, session OS/2 plein écran) : <code>SOUND /?</code> ; <code>SOUND /GENERAL:60 /BALANCE:+10 /PREREGLAGE:ROCK</code> (général 60, balance 60, égaliseur activé, préamplification -3 dB, bandes Rock) ; <code>SOUND /BANDE:1K:-3 /MUET /VOLSONS:-30</code> ; les erreurs <code>/GENERAL:150</code>, <code>/EQ:1,2,3</code> et <code>/BIDON</code> (message, rien de changé) ; <code>SOUND /ETAT</code>. HELP de CMD.EXE liste maintenant <b>SOUND</b> (114 commandes externes) et la Référence des commandes (VIEW CMDREF SOUND) a sa page. Description de l'objet : [Son](Programmes-Système#son-soundpas-nouveau-demande-174).

## Commande SHUTDOWN : fermer l'ordinateur (SHUTDOWN.PAS)

<b>Nouveau (demande 222).</b> <code>SHUTDOWN</code> (SHUTDOWN.EXE, source [SHUTDOWN.PAS](https://github.com/gladir/OS2-0/blob/main/SHUTDOWN.PAS)) ferme l'ordinateur depuis CMD.EXE, une fenêtre OS/2, la console série ou un fichier de commandes. Sans paramètre, elle demande confirmation et n'arrête l'ordinateur que sur <b>O</b> (ou <b>Y</b>, pour l'anglais) ; toute autre réponse (N, Échap) laisse l'ordinateur allumé.

<img width="640" height="480" alt="SHUTDOWN sans paramètre dans une fenêtre OS/2 : Voulez-vous fermer l'ordinateur (O/N) ?" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SHUTDOWN.png" />

<pre>
SHUTDOWN [/S | /R | /L | /A | /W] [/T:n | now | +m | hh:mm] [/F] [/Y] [/C "texte"]
</pre>

<table>
	<tr><th>Paramètre</th><th>Effet</th></tr>
	<tr><td>(aucun)</td><td>demande « Voulez-vous fermer l'ordinateur (O/N) ? » puis arrête l'ordinateur sur O</td></tr>
	<tr><td><code>/S</code> (<code>-h</code>, <code>-P</code>, <code>--poweroff</code>)</td><td>arrêter l'ordinateur (mise hors tension), sans confirmation</td></tr>
	<tr><td><code>/R</code> (<code>-r</code>, <code>--reboot</code>)</td><td>redémarrer l'ordinateur</td></tr>
	<tr><td><code>/L</code> (<code>--logoff</code>)</td><td>fermer la session : les programmes ouverts sont arrêtés (sauf le bureau, le LaunchPad et SHUTDOWN), comme « Fermer la session » de la boîte Ctrl+Alt+Suppr ; l'interpréteur qui a lancé SHUTDOWN est arrêté en dernier</td></tr>
	<tr><td><code>/A</code> (<code>-c</code>, <code>--cancel</code>)</td><td>annuler l'arrêt programmé par un autre <code>SHUTDOWN /T</code> (lancé dans une autre fenêtre ou par DETACH)</td></tr>
	<tr><td><code>/W</code> (<code>-w</code>)</td><td>écrire seulement les fichiers sur les disques (vider les tampons), sans arrêter</td></tr>
	<tr><td><code>/T:n</code> (<code>/T n</code>, <code>-t n</code>)</td><td>attendre n secondes (0 à 86400) : la ligne montre les secondes restantes, Échap (ou A) annule</td></tr>
	<tr><td><code>now</code>, <code>+m</code>, <code>hh:mm</code></td><td>tout de suite, dans m minutes, à l'heure indiquée (aujourd'hui, sinon demain), comme le shutdown d'Unix</td></tr>
	<tr><td><code>/F</code> (<code>-f</code>, <code>--force</code>)</td><td>forcer : pas de confirmation, et le compte à rebours ne s'annule plus au clavier (seulement par <code>SHUTDOWN /A</code>)</td></tr>
	<tr><td><code>/Y</code>, <code>/Q</code> (<code>-y</code>)</td><td>ne pas demander de confirmation</td></tr>
	<tr><td><code>/C "texte"</code> (<code>/C:"texte"</code>)</td><td>message affiché avant l'action</td></tr>
	<tr><td><code>/?</code>, <code>/H</code>, <code>--help</code></td><td>aide (en anglais avec <code>SET LANGUAGE=EN</code>)</td></tr>
</table>

Une action explicite (<code>/S</code>, <code>/R</code>, <code>/L</code>) s'exécute sans confirmation, comme le shutdown de Windows ; seule la forme sans action (<code>SHUTDOWN</code>, <code>SHUTDOWN /T:30</code>...) demande confirmation, sauf avec <code>/Y</code> ou <code>/F</code>. <code>/M</code> (autre ordinateur) n'est pas pris en charge. Codes de sortie : 0 fait, 1 annulé ou impossible, 2 paramètre incorrect.

SHUTDOWN suit le même chemin que l'objet <b>Arrêt</b> du bureau : <code>DosShutdown(0)</code> écrit les fichiers ouverts, puis le noyau vide les tampons de tous les volumes (FlushAllVolumes) et coupe l'alimentation par l'ACPI, état S5 (<code>KrnDiskCtl 16</code>) ; s'il ne le peut pas, SHUTDOWN indique que l'ordinateur peut être éteint, ou redémarré par Ctrl+Alt+Suppr. Le redémarrage passe par <code>KrnDiskCtl 9</code> (vidage des tampons, commande FEh du contrôleur clavier, puis remise à zéro du processeur). Les programmes ne reçoivent pas de message de fermeture (OS2-Zero n'en envoie pas, avec ou sans <code>/F</code>).

Un arrêt programmé (<code>/T</code>) est décrit dans la mémoire partagée nommée <code>\SHAREMEM\SHUTDOWN</code> (action, échéance, message et battement de cœur mis à jour plusieurs fois par seconde) : <code>SHUTDOWN /A</code> y lève le drapeau d'annulation ; un battement de plus de 3 secondes veut dire que le SHUTDOWN qui attendait n'existe plus. Un seul arrêt programmé à la fois : un second SHUTDOWN est refusé tant que le premier attend.

<img width="640" height="480" alt="SHUTDOWN /R /T:30 /C dans une fenêtre OS/2 : compte à rebours annulé par Échap" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SHUTDOWN_DELAI.png" />

Exemples :

<pre>
SHUTDOWN                                  demande confirmation (O/N)
SHUTDOWN /S                               arrête tout de suite
SHUTDOWN /R /T:30 /C "Mise a jour"        redémarre dans 30 s (Échap annule)
DETACH SHUTDOWN /S /T:600                 arrêt dans 10 minutes, en arrière-plan
SHUTDOWN /A                               annule cet arrêt
SHUTDOWN 23:30                            arrête à 23 h 30 (avec confirmation)
SHUTDOWN /W                               écrit seulement les fichiers
</pre>

Essais (QEMU, console série COM1 et fenêtre OS/2) : <code>SHUTDOWN /?</code> ; <code>SHUTDOWN</code> puis N (l'ordinateur reste allumé, code 1) ; <code>SHUTDOWN</code> puis O (écriture des fichiers, « Arrêt du système. », le processus QEMU se termine : mise hors tension ACPI) ; <code>SHUTDOWN /R</code> (la machine redémarre : nouvel écran de démarrage du noyau sur COM1) ; <code>SHUTDOWN /S /T:8 /C "..."</code> annulé par A, <code>SHUTDOWN /R /T:8</code> et <code>/T:30</code> annulés par Échap ; <code>DETACH SHUTDOWN /S /T:40</code> puis <code>SHUTDOWN /R</code> (refusé : un SHUTDOWN attend déjà) et <code>SHUTDOWN /A</code> (le compte à rebours détaché s'arrête : « Annulé par SHUTDOWN /A ») ; <code>SHUTDOWN /F /T:3 /W</code> ; <code>SHUTDOWN /X</code> (paramètre invalide, code 2) ; <code>SHUTDOWN /L</code> depuis la console série (« Programmes arrêtés : 3 » : la fenêtre Gestion de l'alimentation et les dossiers ouverts se ferment, le bureau reste, la console série se ferme) ; <code>HELP</code> de CMD.EXE (lignes POWER et SHUTDOWN).

## Commande POWER : gestion de l'alimentation (POWER.PAS)

<b>Nouveau (demande 223).</b> <code>POWER</code> (POWER.EXE, source [POWER.PAS](https://github.com/gladir/OS2-0/blob/main/POWER.PAS)) est le portage de [POWER.PAS de MSDOS-0](https://github.com/gladir/MSDOS-0/blob/master/POWER.PAS), avec les mêmes paramètres et la même aide.

<pre>
POWER [ADV:MAX | ADV:MIN | ADV:OFF | ADV:REG | ADV:STD]
</pre>

<table>
	<tr><th>Paramètre</th><th>MSDOS-0 (BIOS APM, INT 15h)</th><th>OS2-Zero (ce qui est vraiment appliqué)</th></tr>
	<tr><td>(aucun)</td><td>rien</td><td>affiche l'état, comme le POWER de MS-DOS 6</td></tr>
	<tr><td><code>ADV:REG</code> (défaut)</td><td>APM état 0 (prêt)</td><td>processeur arrêté (instruction HLT) dès que toutes les tâches attendent</td></tr>
	<tr><td><code>ADV:STD</code></td><td>APM état 0</td><td>comme REG : il n'y a pas de pilote APM, la gestion est celle du noyau</td></tr>
	<tr><td><code>ADV:MIN</code></td><td>APM état 2 (suspension)</td><td>comme REG, et l'écran s'éteint après 5 minutes sans clavier ni souris ; il n'y a pas de mise en veille : l'ordinateur n'est pas suspendu, POWER le dit</td></tr>
	<tr><td><code>ADV:MAX</code></td><td>APM état 0</td><td>aucune économie : le processeur n'est plus jamais arrêté au repos (temps de repos 0 %), l'écran ne s'éteint pas</td></tr>
	<tr><td><code>ADV:OFF</code></td><td>APM état 3 (hors tension)</td><td>mise hors tension, comme <code>SHUTDOWN /S</code> : fichiers écrits, tampons vidés, ACPI état S5</td></tr>
	<tr><td><code>/?</code>, <code>--help</code>, <code>-h</code>, <code>/h</code></td><td colspan="2">aide de l'original</td></tr>
</table>

Le noyau 32 bits d'OS2-Zero n'appelle jamais le BIOS APM (l'interruption 15h n'existe que dans la machine DOS virtuelle). Le réglage est donc gardé par le <b>noyau</b> (nouvelle opération <code>KrnDiskCtl 40</code>, procédure <code>PwrCtl</code> d'OS2KRNL.PAS), jusqu'au redémarrage : en ADV:MAX, la procédure <code>Idle</code> cède sans exécuter HLT ; l'extinction de l'écran (bit PAS du contrôleur d'attributs du VGA à 0 : seule la couleur du bord, noire, est affichée) est demandée par la minuterie et appliquée par <code>Idle</code> quand toutes les tâches attendent ; la première touche ou le premier mouvement de la souris rallume l'écran, et PM redessine alors tout l'écran (comme au retour d'une session plein écran). Le même état est montré et réglé par l'objet <a href="Programmes-Système#gestion-de-lalimentation-appsalimentpas-nouveau-demande-225">Gestion de l'alimentation</a> du dossier Configuration du système (demande 225) : les deux disent toujours la même chose. Plusieurs paramètres peuvent se suivre (<code>POWER ADV:STD ADV:MAX</code>) ; un paramètre inconnu affiche « Paramètre inconnu ...! ».

<img width="640" height="480" alt="POWER sans paramètre : réglage ADV:REG, économie d'énergie active, temps de repos 95 %, ACPI présent" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/POWER.png" />

<code>POWER</code> sans paramètre montre ce que le noyau applique et mesure : le réglage, l'économie d'énergie (active ou non), le temps de repos du processeur pendant une seconde (tops de la minuterie à 100 Hz passés processeur arrêté), l'extinction de l'écran et son état, l'APM (absent), ce que déclarent les tables ACPI (révision, constructeur, mode ACPI actif, batterie déclarée dans la DSDT, objet S5 de mise hors tension). La charge d'une batterie n'est pas lue (il faudrait un interpréteur AML) ; la mise en veille n'existe pas.

<img width="640" height="480" alt="POWER ADV:MAX puis POWER : économie d'énergie inactive, temps de repos 0 %" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/POWER_MAX.png" />

Essais (QEMU, console série et fenêtre OS/2) : <code>POWER</code> (ADV:REG, temps de repos 95 à 100 %, ACPI présent, révision 0, BOCHS, secteur) ; <code>POWER ADV:MAX</code> puis <code>POWER</code> (temps de repos 0 %) ; <code>POWER ADV:MIN</code> (écran noir au bout de 5 minutes sans entrée) ; extinction et rallumage par la souris et par une touche (Maj), trois fois de suite, l'image du bureau revient entière ; <code>POWER ADV:MAX</code> tapé pendant que Gestion de l'alimentation est ouverte (elle coche ADV:MAX à la seconde suivante) ; <code>POWER adv:std ADV:MAX</code> ; <code>POWER ADV:XYZ</code> ; <code>POWER /?</code> ; <code>POWER ADV:OFF</code> (« Écriture des fichiers sur les disques... Arrêt du système. », le processus QEMU se termine).

## Programmes Linux (ELF) dans CMD.EXE et Bash (nouveau, demande 230)

Les programmes Linux liés statiquement (ELF x86-64 ou i386, par exemple les commandes <code>BINLINUX</code> du dépôt DEV-COOLS) s'exécutent comme les autres commandes : le chargeur du noyau reconnaît un fichier ELF et le fait exécuter par la couche Linux <b>ELFRUN.EXE</b> (voir <a href="Compatibilité-et-virtualisation#programmes-linux-elf--couche-elfrun-nouveau">Programmes Linux (ELF)</a>).

<ul>
	<li><b>CMD.EXE</b> (plein écran, Fenêtre OS/2, console COM1) : un programme Linux n'a pas d'extension ; on tape son nom exact, avec ou sans chemin (<code>ASM68 TEST.ASM</code>, <code>C:\LINUX\HC</code>), il est cherché dans le répertoire courant puis dans le <code>PATH</code> (<code>PATH C:\LINUX;%PATH%</code>). Redirections et tubes : <code>ASC2C DATA.TXT &gt; OUT.TXT</code>, <code>BASIC &lt; CMDS.BAS</code>, <code>ASC2C DATA.TXT | FIND "printf"</code> ; <code>%ERRORLEVEL%</code> reçoit le code de sortie du programme. Les arguments se découpent comme dans les bibliothèques C : <code>PROG "un \"deux\"" trois</code> donne deux arguments, <code>un "deux"</code> et <code>trois</code>.</li>
	<li><b>Bash</b> : <code>./ADA2C HELLO.ADB HELLO.C</code>, ou le nom seul s'il est dans le <code>PATH</code> ; <code>$?</code> reçoit le code de sortie. Bash reconnaît un programme Linux à sa signature <code>7Fh 'ELF'</code> (comme il reconnaissait <code>MZ</code>) et écrit ses arguments à la manière des bibliothèques C (guillemets, <code>\"</code>) : <code>./ARGS 'un "deux"' trois</code> donne deux arguments, guillemets compris.</li>
	<li><b>HELP ELFRUN</b> et la page ELFRUN de la Référence des commandes (<code>VIEW CMDREF ELFRUN</code>) décrivent la commande.</li>
</ul>

<img width="640" height="480" alt="Fenêtre OS/2 : ADA2C, ASC2C avec redirection et HEXDUMP, programmes Linux de DEV-COOLS" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ELF_CMD.png" />

<img width="640" height="480" alt="Bash : programmes Linux lancés par ./nom, tube, code de sortie, arguments entre guillemets" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ELF_BASH.png" />

<b>Corrigé (CMD.EXE).</b> Un programme lancé avec son extension (<code>C:\ZEROXDER.EXE</code>) pouvait donner « Problème de lecture du fichier de traitement par lot C:\ZEROXDER.EXE.CMD » : la recherche d'un fichier de commandes (<code>BatchName</code>) ajoutait <code>.CMD</code> puis <code>.BAT</code> à tout nom, même quand il avait déjà une extension. Elle ne le fait plus que pour un nom sans extension ; <code>D:\T.CMD</code> et <code>D:\T</code> exécutent toujours le fichier de commandes. Essai (QEMU) : <code>C:\ZEROXDER.EXE</code> tapé dans une Fenêtre OS/2 ouvre le jeu.

Essais (QEMU, console série et Fenêtre OS/2) : 15 commandes de DEV-COOLS (ASM68, ASM8080, 8080Z80, ADA2C, ASC2C, BIN2C, PAS2C, ROT13PAS, HEXDUMP, CSV2SQL, CC8086, PC8086, PYTHON86, LISP86, TPCW32) donnent la même sortie et le même code de sortie qu'en natif sous Linux ; un programme C lié statiquement avec glibc, un programme ELF 32 bits et un programme d'essai de Free Pascal (exceptions, fichiers, Halt(3)) aussi ; <code>LOGO</code>, lié dynamiquement, est refusé avec un message (code 126). Régression : un programme PE, un LX (<code>PYTHON3 -c "print(6*7)"</code>), un programme MS-DOS (TESTVDM) et un fichier <code>.CMD</code> se lancent comme avant.

## Programmes macOS (Mach-O) dans CMD.EXE et Bash (nouveau, demande 240)

Les programmes macOS en mode console (Mach-O 64 bits pour Mac Intel x86-64 ou pour Apple Silicon arm64, et fichiers universels) s'exécutent comme les autres commandes : le chargeur du noyau reconnaît un fichier Mach-O et le fait exécuter par la couche macOS <b>MACHORUN.EXE</b> (voir <a href="Compatibilité-et-virtualisation#programmes-macos-mach-o-64-bits-x86-64-et-arm64--couche-machorun-nouveau">Programmes macOS (Mach-O)</a>).

<ul>
	<li><b>CMD.EXE</b> (plein écran, Fenêtre OS/2, console COM1) : comme un programme Linux, un programme macOS n'a pas d'extension ; on tape son nom exact, avec ou sans chemin (<code>BONJOURA un "deux mots"</code>, <code>C:\MACTEST\CALCX</code>) ; redirections (<code>&lt;</code>, <code>&gt;</code>) et tubes marchent, <code>%ERRORLEVEL%</code> reçoit le code de sortie (la valeur rendue par <code>main</code> ou passée à <code>exit</code>).</li>
	<li><b>Bash</b> : <code>./CPPX</code>, <code>cat TEXTE.TXT | ./LIGNESX</code>, <code>./SORTIEX; echo $?</code>. Le <code>cat</code> intégré à Bash écrit CR LF : un programme qui compte les caractères de son entrée les compte donc aussi.</li>
	<li><b>Fichier universel</b> : la tranche x86_64 est exécutée si elle est là, sinon la tranche arm64 ; <code>MACHORUN /ARCH:ARM64 programme</code> force la tranche arm64.</li>
	<li><b>HELP MACHORUN</b> et la page MACHORUN de la Référence des commandes (<code>VIEW CMDREF MACHORUN</code>) décrivent la commande.</li>
</ul>

<img width="640" height="480" alt="Fenêtre OS/2 : programme macOS x86-64, code de sortie, entrée redirigée" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/MACHO_CMD.png" />

<i>Fenêtre OS/2 : BONJOURX (Mach-O x86-64) avec deux arguments, son code de sortie, puis LIGNESX qui lit l'entrée redirigée.</i>

<img width="640" height="480" alt="Bash : programmes macOS arm64" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/MACHO_ARM64_BASH.png" />

<i>Bash : programmes macOS arm64 (classes C++, qsort et bsearch, tube, programme sans libSystem et son code de sortie).</i>

## Commandes HC et RC : aide WinHelp et ressources d'OS/2 et de Windows (HC.PAS et RC.PAS)

<b>Nouveau (demande 272).</b> Les commandes <b>HC</b> et <b>RC</b> du dépôt [DEV-COOLS](https://github.com/gladir/DEV-COOLS) sont portées dans OS2-Zero (un seul fichier chacune, `HC.PAS` et `RC.PAS` à la racine, compilés par OS2PC ; ils se compilent aussi par Free Pascal, `fpc -Mtp HC.PAS` et `fpc -Mtp RC.PAS`, pour Linux). Leurs exemples sont dans `C:\HC` et `C:\RC` ; `HELP HC`, `HELP RC`, `HC /?`, `RC /?` et la Référence des commandes (`VIEW CMDREF HC`, `VIEW CMDREF RC`) les décrivent.

### HC : compilateur d'aide WinHelp

`HC [options] projet[.HPJ]` compile un projet d'aide WinHelp 3.x, ou WinHelp 4 depuis la demande 277 (clone du Microsoft Help Compiler) : le `.HPJ` (format INI : `[OPTIONS]`, `[FILES]`, `[MAP]`, `[ALIAS]`, `[BITMAPS]`, `[CONFIG]`) cite les sources `.RTF` ; chaque topic finit par `\page`, ses notes de bas de page donnent le contexte (`#`), le titre (`$`) et les mots-clés (`K`). HC écrit `projet.HLP` : fichiers internes |SYSTEM, |TOPIC (compression LZ77 de WinHelp, sauf `/N`), |CONTEXT, |CTXOMAP et |TTLBTREE (et, depuis la demande 277, |KWBTREE, |KWDATA, |KWMAP), dans le répertoire interne en arbre B. Options : `/A /C /E /L /M /N /P /Q /T /V` (et `/W30 /W31 /W4`, demande 277).

<ul>
	<li><b>Nouveau :</b> <code>HC /DUMP fichier.HLP</code> vérifie un fichier d'aide (magie 00035F3F, répertoire interne, chaque fichier interne avec sa taille et son CRC-32, CRC-32 du fichier) ; code de sortie 0 si la structure est valide, 1 sinon, 2 si le fichier manque.</li>
	<li><b>Corrigé :</b> l'en-tête de |SYSTEM était annoncé sur 10 octets alors qu'il en a 12 (Magic, Minor, Major, GenDate, Flags) : le champ « taille utilisée » du fichier interne est juste.</li>
	<li>Exemple <code>C:\HC\EXEMPLE.HPJ</code> (EXEMPLE.RTF, COMMANDS.RTF) : 2 fichiers RTF, 5 topics, 18 mots-clés, 5 entrées [MAP] résolues, |TOPIC 2053 → 1012 octets, EXEMPLE.HLP de 2395 octets (8648 octets depuis la demande 277 : |CONTEXT, |TTLBTREE et l'index des mots-clés sont des arbres B à pages de 2048 octets ; |TOPIC 2051 → 1011 octets).</li>
</ul>

<img width="640" height="480" alt="Fenêtre OS/2 : HC /T EXEMPLE.HPJ" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/HC_COMPILATION.png" />

<i>Fenêtre OS/2 : <code>HC /T EXEMPLE.HPJ</code> (statistiques de compilation).</i>

<img width="640" height="480" alt="Fenêtre OS/2 : HC /DUMP EXEMPLE.HLP" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/HC_DUMP.png" />

<i>Fenêtre OS/2 : <code>HC /DUMP EXEMPLE.HLP</code> (fichiers internes et CRC-32).</i>

#### Index des mots-clés et WinHelp 4 (nouveau, demande 277)

<b>Nouveau (demande 277).</b> HC écrit maintenant l'<b>index des mots-clés</b> de WinHelp et sait produire des fichiers <b>WinHelp 4 (Windows 95)</b> en plus de WinHelp 3.0 et 3.1. Le format suit la description « Windows Help File Format » (helpfile.txt de HELPDECO).

<ul>
	<li><b>|KWBTREE, |KWDATA, |KWMAP</b> : les mots-clés des notes <code>K</code> (<code>K{\footnote K mot1;mot2}</code>) forment un arbre B (structure <code>F24</code>) : chaque mot-clé distinct (chaîne terminée par 0, nombre de topics, position dans |KWDATA), trié sans tenir compte des majuscules ni des accents ; un mot-clé cité dans plusieurs topics n'a qu'une entrée. |KWDATA contient les positions (TOPICOFFSET) des topics de chaque mot-clé, |KWMAP le numéro du premier mot-clé de chaque page feuille (liste de la boîte « Rechercher » de WinHelp).</li>
	<li><b>Arbres B à plusieurs pages</b> : pages de 2048 octets (1024 pour le répertoire), pages feuilles chaînées dans les deux sens, pages d'index (clé + numéro de page) sur autant de niveaux qu'il faut. Le même code écrit maintenant |CONTEXT (structure <code>L4</code>, triée par la valeur de hachage de WinHelp 3.1, avec les contextes de [ALIAS]), |TTLBTREE (<code>Lz</code>) et le répertoire (<code>z4</code>) : ce sont de vrais arbres B, et plus des listes. WinHelp 4 garde des pages de 2048 octets (helpfile.txt : « 1 Ko pour le répertoire, 2 Ko sinon, ou 4 Ko ») ; un lecteur prend la taille dans l'en-tête.</li>
	<li><b>Version</b> : <code>/W30</code>, <code>/W31</code> (défaut) ou <code>/W4</code> (aussi <code>/4</code>) ; sans option, <code>VERSION=3.0</code>, <code>3.1</code> ou <code>4</code> de [OPTIONS] ; sinon un projet de Help Workshop (ligne <code>HCW=</code>) donne WinHelp 4. |SYSTEM porte Minor 15 (3.0 : titre seul, sans compression, fichier |TOMAP en plus), 21 (3.1, drapeaux 8 avec LZ77) ou 33 (4.0, drapeaux 4 avec LZ77).</li>
	<li><b>Enregistrements de |SYSTEM</b> (3.1 et 4) : TITLE, COPYRIGHT, CONTENTS (désormais la position du topic de <code>CONTENTS=</code>, et non plus son nom), CONFIG (une macro de [CONFIG] par enregistrement), WINDOW (une fenêtre de [WINDOWS] : <code>nom="titre",(x,y,l,h),état,(r,g,b),(r,g,b),f2</code>), CITATION ; en WinHelp 4 seulement : LCID (<code>LCID=0x40c 0x0 0x0</code>), CNT, CHARSET, DEFFONT (<code>DEFFONT=MS Sans Serif,8,0</code>), INDEX_SEPARATORS. Compilées en 3.x, ces options et les mots-clés <code>A</code> donnent un avertissement (W1102, W1105).</li>
	<li><b>Mots-clés A</b> (ALink de WinHelp 4) : |AWBTREE, |AWDATA, |AWMAP, comme les mots-clés K.</li>
	<li><b>Fichier de contenu .CNT</b> : la section <code>[CONTENTS]</code> du projet (extension de HC d'OS2-Zero : lignes <code>:Base</code>, <code>:Title</code>, <code>:Index</code>, <code>1 Livre</code>, <code>2 Titre=contexte</code>) est écrite dans <code>projet.CNT</code> (ou le nom de <code>CNT=</code>), avec <code>:Base</code> et <code>:Title</code> ajoutées si elles manquent ; sans [CONTENTS], le fichier de <code>CNT=</code> est seulement vérifié. Un contexte cité qui n'existe pas donne l'avertissement W1401.</li>
	<li><b>HC /DUMP</b> reconnaît WinHelp 3.0, 3.1 et 4.0, liste les enregistrements de |SYSTEM, contrôle chaque arbre B (pages, niveaux, chaînage des feuilles, nombre d'entrées) et liste l'index des mots-clés K et A (mot-clé, nombre de topics, titres) ; il contrôle aussi |KWMAP.</li>
	<li><b>Corrigé (lecture du RTF)</b> : <code>\'e9</code> donne le caractère (Windows ANSI) dans les titres et les mots-clés (« table des mati'e8res » devient « table des matières ») ; un mot de contrôle suivi d'un autre (<code>\par\page</code>) ne fait plus manquer le second ; le caractère de référence d'une note est celui qui précède <code>\footnote</code> (notes de Word <code>{\super K}{\footnote {\super K} ...}</code>) ; une liste de mots-clés peut dépasser 255 caractères.</li>
	<li><b>Exemples</b> (<code>C:\HC</code>) : <code>CMDINDEX.HPJ</code> (CMDINDEX.RTF : 138 topics, 600 mots-clés dont 286 distincts ; |KWBTREE de 3 pages feuilles et une page d'index, 2 niveaux ; le mot-clé « commandes » renvoie aux 138 topics) et <code>AIDE95.HPJ</code> (AIDE95.RTF, projet WinHelp 4 : ligne HCW=, notes à la manière de Word, mots-clés K et A, deux fenêtres, [CONTENTS] → AIDE95.CNT). Les .HLP et .CNT ne sont pas livrés : <code>HC CMDINDEX.HPJ</code> et <code>HC AIDE95.HPJ</code> les produisent.</li>
	<li><b>Non pris en charge</b> : compression de phrases (|Phrases, |PhrIndex et |PhrImage, « Hall » de Help Workshop : <code>COMPRESS=12 Hall Zeck</code> ne donne que le LZ77), |FONT, [MACROS] (|Rose), [CONFIG:n] ; les topics restent en RTF dans |TOPIC. OS2-Zero n'a pas de visualiseur WinHelp (WIN-OS/2 répond que WINHELP n'est pas disponible) : les fichiers ont été vérifiés par <code>HC /DUMP</code> et par un lecteur indépendant écrit d'après helpfile.txt (chaque mot-clé retrouvé en descendant les pages d'index, chaque contexte par son hachage), jusqu'à un index de 4904 mots-clés sur 169 pages feuilles et 3 niveaux.</li>
</ul>

<img width="640" height="480" alt="Fenêtre OS/2 : HC /DUMP CMDINDEX.HLP, index des mots-clés sur plusieurs pages" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/HC_KWBTREE.png" />

<i>Fenêtre OS/2 : <code>HC /DUMP CMDINDEX.HLP</code> : |KWBTREE de 4 pages (3 feuilles et une page d'index, 2 niveaux), 286 mots-clés, puis la liste de l'index.</i>

<img width="640" height="480" alt="Fenêtre OS/2 : HC /DUMP AIDE95.HLP, fichier WinHelp 4" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/HC_WINHELP4.png" />

<i>Fenêtre OS/2 : <code>HC /DUMP AIDE95.HLP</code> (première page) : WinHelp 4.0 (|SYSTEM 33, LZ77), fichiers internes dont |AWBTREE, |AWDATA, |AWMAP (mots-clés A), enregistrements TITLE, COPYRIGHT, CONTENTS, CONFIG et WINDOW.</i>

<img width="640" height="480" alt="Fenêtre OS/2 : HC /DUMP AIDE95.HLP, deuxième page" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/HC_DUMP4.png" />

<i>Deuxième page : enregistrements LCID, CNT, CHARSET, DEFFONT et INDEX_SEPARATORS de WinHelp 4, les arbres B, puis l'index des mots-clés (mots-clés de deuxième niveau <code>dossiers:Jeux</code>).</i>

<img width="640" height="480" alt="Fenêtre OS/2 : AIDE95.CNT écrit par HC, HC /W31 AIDE95.HPJ" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/HC_CNT.png" />

<i>Fenêtre OS/2 : <code>TYPE AIDE95.CNT</code> (fichier de contenu écrit par HC d'après [CONTENTS], <code>:Title</code> ajoutée), la version lue par <code>HC /DUMP</code>, puis <code>HC /Q /W31 AIDE95.HPJ</code> : les options de WinHelp 4 et les mots-clés A sont signalés.</i>

<img width="640" height="480" alt="VIEW CMDREF HC : options /W30, /W31, /W4" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/HC_CMDREF.png" />

<i>Référence des commandes : page HC (<code>VIEW CMDREF HC</code>) avec les options <code>/W30</code>, <code>/W31</code>, <code>/W4</code> et le nouveau <code>/DUMP</code>.</i>

Essais (QEMU, console série et Fenêtre OS/2, HC compilé par OS2PC) : <code>HC /T EXEMPLE.HPJ</code>, <code>HC /T CMDINDEX.HPJ</code>, <code>HC /T AIDE95.HPJ</code> (et <code>TYPE AIDE95.CNT</code>), <code>HC /W30 EXEMPLE.HPJ</code>, <code>HC /W31 AIDE95.HPJ</code> (deux avertissements), <code>HC /WX</code> (code 2) ; <code>HC /DUMP</code> de chaque fichier donne « Structure : valide » (code 0) et les mêmes sommes CRC-32 de chaque fichier interne que HC compilé par Free Pascal sous Linux.

### RC : compilateur de ressources d'OS/2 et de Windows

`RC [options] fichier.RC [fichier.RES | programme.EXE]` compile un script de ressources pour **les deux cibles** :

<table>
	<tr><th>Cible</th><th>Instructions</th><th>Sortie</th></tr>
	<tr><td><b>OS/2</b> (Presentation Manager)</td><td>ICON, POINTER, BITMAP, FONT, MENU (SUBMENU, MENUITEM, SEPARATOR, <code>MIS_*</code>, <code>MIA_*</code>), DLGTEMPLATE et DIALOG avec tous les contrôles de PM (CONTROL, WINDOW, FRAME, LTEXT, CTEXT, RTEXT, GROUPBOX, PUSHBUTTON, DEFPUSHBUTTON, CHECKBOX, AUTOCHECKBOX, RADIOBUTTON, AUTORADIOBUTTON, ENTRYFIELD, LISTBOX, COMBOBOX, MLE, SPINBUTTON, VALUESET, NOTEBOOK, CONTAINER, SLIDER, ICON...) avec PRESPARAMS et CTLDATA, STRINGTABLE, MESSAGETABLE, ACCELTABLE, RCDATA, RESOURCE, HELPTABLE, HELPSUBTABLE, DLGINCLUDE, CODEPAGE, RCINCLUDE ; les quelque 400 symboles <code>FCF_*</code>, <code>WS_*</code>, <code>FS_*</code>, <code>DT_*</code>, <code>BS_*</code>, <code>ES_*</code>, <code>SS_*</code>, <code>VK_*</code>, <code>DID_*</code>, <code>PP_*</code>, <code>CLR_*</code>... sont connus sans <code>os2.h</code></td><td><code>.RES</code> d'OS/2 (en-tête FF type FF id, drapeaux, taille), lu par le RC d'IBM et lié par RC lui-même</td></tr>
	<tr><td><b>Windows</b></td><td>MENU/POPUP, DIALOG, DIALOGEX, STRINGTABLE, ACCELERATORS, VERSIONINFO, ICON, CURSOR, BITMAP, RCDATA, MANIFEST, MESSAGETABLE...</td><td><code>.RES</code> 32 bits (<code>-32</code>, par défaut) ou 16 bits de Windows 3.x (<code>-16</code>)</td></tr>
</table>

<ul>
	<li><b>Choix de la cible</b> : <code>/OS2</code>, <code>-OS2</code>, <code>-T:OS2</code> ou <code>/WIN</code>, <code>-WIN</code>, <code>-T:WIN</code>. Sans option, RC lit le script et compte les mots propres à chaque système (DLGTEMPLATE, SUBMENU, ACCELTABLE, RCINCLUDE, HELPTABLE, CODEPAGE, PRESPARAMS, <code>MIS_</code>, <code>FCF_</code>, <code>&lt;os2.h&gt;</code>... pour OS/2 ; POPUP, ACCELERATORS, VERSIONINFO, DIALOGEX, CAPTION, STYLE, LANGUAGE, <code>&lt;windows.h&gt;</code>... pour Windows) : OS/2 doit avoir plus de points, sinon la cible est Windows (celle de DEV-COOLS). RC affiche la cible choisie et la raison.</li>
	<li><b>Options du RC d'OS/2</b> : <code>-r</code> (compiler seulement), <code>-i rep</code> (fichiers inclus), <code>-d sym</code>, <code>-x</code> (ignorer INCLUDE) ; aussi <code>-I</code>, <code>-D sym=val</code>, <code>/u sym</code>, <code>-o nom</code>, <code>/fo nom</code>, <code>-v</code>.</li>
	<li><b>Préprocesseur</b> : <code>#include</code> ("fichier" ou &lt;fichier&gt;, variable INCLUDE), <code>#define</code>, <code>#undef</code>, <code>#if</code>/<code>#elif</code> (expressions de C, <code>defined</code>), <code>#ifdef</code>, <code>#ifndef</code>, <code>#else</code>, <code>#endif</code>, <code>#pragma code_page</code>, <code>#error</code> ; macros à paramètres <code>#define F(a,b)</code> avec <code>#a</code> et <code>a ## b</code> (demande 276) ; d'un fichier <code>.H</code> RC ne garde que les <code>#define</code>. <code>os2.h</code> et <code>windows.h</code> n'ont pas besoin d'exister. Chaînes : <code>\n \t \a \b \xHH \ooo</code> et <code>""</code> ; accents en page de codes 850 (<code>\x82</code> é).</li>
	<li><b>Liaison</b> : <code>RC fichier.RC programme.EXE</code> compile puis lie le <code>.RES</code> au programme produit par OS2PC (section <code>.rsrc</code> du PE, agrandissement des en-têtes si la table des sections est pleine) ; <code>RC fichier.RES programme.EXE</code> lie seulement ; une ancienne section <code>.rsrc</code> est remplacée. Depuis la demande 276, le programme peut aussi être un exécutable <b>LX</b> (OS2PC <code>-COS2LX</code>, ou un LX d'OS/2) : voir plus bas. <code>WinLoadString</code>, <code>WinLoadMenu</code>, <code>FCF_MENU</code>, <code>FCF_ACCELTABLE</code>, <code>WinDlgBox</code>, <code>WinLoadDlg</code> et <code>DosGetResource</code> trouvent ensuite les ressources (voir <a href="Presentation-Manager#menus-et-dialogues-des-ressources-du-rc-dos2-corrigé-demande-272">Presentation Manager</a>).</li>
	<li><b>Vérification</b> : <code>RC /DUMP fichier.RES</code> reconnaît les trois formats (OS/2, Windows 16 et 32 bits), liste chaque ressource (type, numéro, langue, drapeaux, taille, CRC-32), donne le CRC-32 du fichier et vérifie la structure (code de sortie 0 valide, 1 anomalie, 2 fichier absent).</li>
	<li><b>Corrigé</b> (par rapport à DEV-COOLS) : en cible Windows, MENU, DIALOG, ACCELERATORS, STRINGTABLE et VERSIONINFO sont écrits avec leur en-tête de ressource et leur taille (le .RES de DEV-COOLS n'avait que leurs données : il n'était pas lisible) ; pas de bourrage d'alignement dans un .RES 16 bits ; <code>IDOK</code>, <code>IDCANCEL</code>... sont connus ; le préprocesseur, présent mais jamais appelé, est branché ; la variable <code>Continue</code> de l'analyseur, que OS2PC lisait comme l'instruction <code>Continue</code> (boucle sans fin), est renommée.</li>
</ul>

Exemples dans `C:\RC` : <b>RCDEMO.RC</b> (OS/2 : icône RCDEMO.ICO, menu avec sous-menus, séparateur, coche et <code>MIS_HELP</code>, ACCELTABLE F1, F3, Ctrl+B, Ctrl+R, DLGTEMPLATE « A propos » avec texte, cadre de groupe, case à cocher, boutons radio, zone de saisie, boutons et PRESPARAMS, STRINGTABLE, RCDATA, HELPTABLE et HELPSUBTABLE ; numéros dans RCDEMO.H), <b>RCDEMO.PAS</b> (programme de PM sans menu ni texte : tout vient des ressources) et <b>RCDEMO.EXE</b> (déjà lié par la construction), <b>WINDEMO.RC</b> (Windows : menu POPUP, ACCELERATORS, DIALOG avec STYLE et CAPTION, STRINGTABLE, VERSIONINFO).

```
CD C:\RC
RC RCDEMO.RC                     -> RCDEMO.RES (OS/2, cible détectée)
RC /DUMP RCDEMO.RES
OS2PC RCDEMO.PAS RCDEMO.EXE
RC RCDEMO.RC RCDEMO.EXE          -> ressources liées au programme
RCDEMO
RC WINDEMO.RC                    -> WINDEMO.RES (Windows 32 bits)
RC -16 WINDEMO.RC -o WIN16.RES   -> Windows 3.x
```

Essais (QEMU, disque dur HPFS, console COM1 et Fenêtre OS/2) :

<ul>
	<li><code>RC RCDEMO.RC</code> : cible OS/2 détectée (34 contre 0), 10 ressources (POINTER 1, DEFAULTICON 22, MENU 1, ACCELTABLE 1, DIALOG 500, RCDATA 1, HELPTABLE 1000, HELPSUBTABLE 1001, STRING 1 et 2), 1659 octets ; <code>RC /DUMP</code> : structure valide, même CRC-32 du fichier que sous Linux (version Free Pascal et version OS2PC <code>-CLINUX32</code>).</li>
	<li><code>RC WINDEMO.RC</code> (Windows 32 bits, 724 octets) et <code>RC -16 WINDEMO.RC</code> (582 octets) : 5 ressources, structure valide, CRC-32 identiques à ceux de Linux.</li>
	<li><code>OS2PC RCDEMO.PAS</code> puis <code>RC RCDEMO.RC RCDEMO2.EXE</code> dans OS2-Zero : programme identique octet pour octet (COMP) à RCDEMO.EXE lié par la construction ; RCDEMO affiche le titre, les textes de la STRINGTABLE et le RCDATA, le menu (coches déplacées par Ctrl+B / Ctrl+R), et F1 ouvre le dialogue avec tous ses contrôles.</li>
	<li>Le .RES d'OS/2 a été vérifié octet par octet contre le format du RC d'IBM (en-têtes, gabarit de menu, DLGTEMPLATE et DLGTITEM, paquets de 16 chaînes, ACCELTABLE). Sur un .RC de Windows sans <code>#define</code> ni ressource à en-tête manquant (RCDATA), les .RES 16 et 32 bits sont identiques à ceux du RC de DEV-COOLS.</li>
</ul>

<img width="640" height="480" alt="Fenêtre OS/2 : RC RCDEMO.RC RCDEMO.EXE" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/RC_LIAISON.png" />

<i>Fenêtre OS/2 : <code>RC RCDEMO.RC RCDEMO.EXE</code> compile les 10 ressources d'OS/2 et les lie au programme (l'ancienne section .rsrc est remplacée).</i>

<img width="640" height="480" alt="Fenêtre OS/2 : RC /DUMP RCDEMO.RES" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/RC_DUMP.png" />

<i>Fenêtre OS/2 : <code>RC /DUMP RCDEMO.RES</code>.</i>

<img width="640" height="480" alt="RCDEMO : menu et textes lus dans les ressources" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/RC_MENU.png" />

<i>RCDEMO : titre, textes (STRINGTABLE), RCDATA et menu Couleur (Ctrl+R a déplacé la coche) viennent des ressources liées par RC.</i>

<img width="640" height="480" alt="RCDEMO : dialogue A propos (DLGTEMPLATE)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/RC_DIALOGUE.png" />

<i>RCDEMO : F1 ouvre le dialogue « A propos » du DLGTEMPLATE 500 (cadre de groupe, case à cocher, boutons radio, zone de saisie ; couleur du bouton Annuler par PRESPARAMS).</i>

<img width="640" height="480" alt="VIEW CMDREF RC" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/RC_CMDREF.png" />

<i>Référence des commandes : page RC (<code>VIEW CMDREF RC</code>).</i>

### RC : ASSOCTABLE, macros, BITMAP et FONT de Windows, liaison LX (nouveau, demande 276)

<ul>
	<li><b>Nouveau : ASSOCTABLE</b> (syntaxe d'IBM) : <code>ASSOCTABLE id BEGIN "nom", "filtre", drapeaux [, icône] ... END</code> est compilé (il était ignoré). La ressource a le type 17 (<code>RT_FKALONG</code>, le numéro que RC donne à <code>RT_ASSOCTABLE</code>) : un USHORT nombre d'entrées, puis pour chaque entrée le nom et le filtre en ASCIIZ, un USHORT de drapeaux (<code>EAF_DEFAULTOWNER</code> 1, <code>EAF_UNCHANGEABLE</code> 2, <code>EAF_REUSEICON</code> 4, combinables par <code>|</code>), un USHORT taille de l'icône et les octets du fichier d'icône (0 sans icône). IBM ne publie pas le détail de ce format : c'est celui d'OS2-Zero, lu par LXDEMO. <code>RC /DUMP</code> liste les entrées.</li>
	<li><b>Nouveau : vrai préprocesseur</b> : <code>#define</code> à expression entière ou à chaîne, <b>macros à paramètres</b> <code>#define F(a,b) corps</code> (texte de plusieurs instructions possible, <code>#a</code> met un paramètre entre guillemets, <code>a ## b</code> colle deux éléments ; une macro ne se développe pas dans son propre corps), <code>#undef</code>, <code>#if</code>/<code>#elif</code> avec <code>defined()</code> et des appels de macros (<code>#if IDM(13) == 113</code>), <code>#ifdef</code>, <code>#ifndef</code>, <code>#else</code>, <code>#endif</code>, <code>#include "x.h"</code> ; le remplacement se fait sur tout identificateur, partout dans le script. Les constantes d'OS/2 sont prédéfinies en cible OS/2 ; en cible Windows, celles de Windows (<code>IDOK</code>, <code>WS_*</code>, <code>DS_*</code>, <code>BS_*</code>, <code>ES_*</code>, <code>VK_*</code>...). <code>/D NOM=valeur</code>, <code>-DNOM=valeur</code>, <code>-d NOM</code> définissent une macro depuis la ligne de commande.</li>
	<li><b>Nouveau : BITMAP converti</b> : un BMP de Windows (1, 4, 8, 16, 24 ou 32 bits par pel, compressé RLE4 ou RLE8, BITFIELDS, ou rangé de haut en bas) devient un bitmap d'OS/2 1.x (BITMAPFILEHEADER « BM », en-tête de 12 octets, table de couleurs RGB de 3 octets ; 16 et 32 bits deviennent 24 bits) ; un bitmap d'OS/2 (« BM » à en-tête de 12 ou 64 octets, tableau « BA », icônes et pointeurs) passe tel quel. <code>GpiLoadBitmap</code> charge le résultat.</li>
	<li><b>Nouveau : FONT convertie</b> : une police d'OS/2 (<code>.FNT</code> à signature FFFFFFFEh) passe telle quelle ; une police <code>.FNT</code> matricielle de Windows 2.0 ou 3.0 devient une police d'OS/2 (signature « OS/2 FONT », FOCAMETRICS, FONTDEFINITIONHEADER, un FONTCHARDEF de 6 octets par caractère, images en colonnes de 8 pels, bloc de fin) ; RC ajoute le répertoire des polices <b>FONTDIR</b> (RT_FONTDIR 1) avec les mesures de chaque police. Les polices vectorielles et les fichiers <code>.FON</code> de Windows sont refusés.</li>
	<li><b>Nouveau : liaison dans un LX</b>, comme le RC d'IBM : <code>RC fichier.RC programme.EXE</code> reconnaît un exécutable LX (OS/2 2.x et Warp) ; RC ajoute un objet de ressources (pages à la fin du fichier), remplit la table des ressources de l'en-tête LX, recopie les autres tables, prolonge la table des pages de corrections et décale les données. Relier le même programme remplace l'objet de ressources posé par RC. Le noyau (partie 13c) lit cette table : <code>DosGetResource</code>, <code>WinLoadString</code>, <code>FCF_MENU</code>, <code>FCF_ACCELTABLE</code>, <code>WinDlgBox</code> et <code>GpiLoadBitmap</code> trouvent les ressources du LX. Un NE d'OS/2 1.x est refusé avec un message.</li>
	<li><b>Nouveau : <code>RC /DUMP</code></b> détaille, pour un .RES d'OS/2, les BITMAP (format, dimensions, bits par pel), FONT (nom, points, caractères, chasse, hauteur de la cellule), FONTDIR et ASSOCTABLE.</li>
	<li><b>Nouvel exemple</b> dans <code>C:\RC</code> : <b>LXDEMO.RC</b> (ASSOCTABLE, macros <code>IDM(n)</code>, <code>BOUTON(texte, id, x)</code>, <code>TEXTE(t, y)</code> et <code>CHOIX(texte, id)</code>, <code>#if VERSION &gt;= 2 &amp;&amp; defined(IDM_BITMAP) &amp;&amp; IDM(13) == 113</code>, <code>#ifndef SANS_POLICE</code>, BITMAP <b>LXDEMO.BMP</b> — BMP de Windows de 96 × 64 en 16 couleurs —, FONT <b>LXDEMO.FNT</b> — police .FNT 3.0 de Windows « Zero Bloc », 16 pels, proportionnelle, dessinée pour OS2-Zero —, menu, touches, dialogue, chaînes ; numéros dans <b>LXDEMO.H</b>) et <b>LXDEMO.PAS</b>, programme de PM compilé par <code>OS2PC -COS2LX</code> : son menu, ses touches F1/F3, son dialogue et ses textes viennent des ressources du LX ; il dessine le BITMAP 10 par <code>GpiLoadBitmap</code> et <code>GpiWCBitBlt</code> (tel quel et agrandi), lit la FONT 20 par <code>DosGetResource</code> et dessine lui-même ses caractères, et liste l'ASSOCTABLE 30. Sans ressources, il dit quelle commande RC lancer. La construction compile et lie <b>LXDEMO.EXE</b>.</li>
</ul>

```
CD C:\RC
OS2PC -COS2LX LXDEMO.PAS LXDEMO.EXE
RC LXDEMO.RC LXDEMO.EXE          -> 10 ressources liees dans l'objet 4 du LX
RC /DUMP LXDEMO.RES
RC -D SANS_POLICE LXDEMO.RC      -> sans la FONT ni le FONTDIR
LXDEMO
```

Essais (QEMU, CD en direct, console COM1 et Fenêtre OS/2) :

<ul>
	<li>Sous Linux (RC compilé par Free Pascal) puis dans OS2-Zero (RC.EXE compilé par OS2PC) : <code>RC LXDEMO.RC</code> donne 10 ressources (POINTER 1, DEFAULTICON 22, BITMAP 10 de 3146 octets, FONT 20 de 3658 octets, ASSOCTABLE 30, MENU 1, ACCELTABLE 1, DIALOG 500, STRING 1, FONTDIR 1), 8947 octets, même CRC-32 du fichier (459FF727) des deux côtés ; RCDEMO.RES et les .RES 16 et 32 bits de WINDEMO.RC sont restés identiques octet pour octet à ceux de la demande 272.</li>
	<li>Le même BMP enregistré en 4 bits, en 24 bits, en 24 bits de haut en bas et en RLE8 donne, après conversion, des pels identiques ; une police et un bitmap d'OS/2 passent tels quels.</li>
	<li>Dans OS2-Zero : <code>COPY LXNU.EXE LX2.EXE</code> (LXDEMO sans ressources) puis <code>RC LXDEMO.RC LX2.EXE</code> : le noyau charge LX2.EXE (« 4 objets ») et le programme affiche son titre, son menu, le bitmap, la police et l'ASSOCTABLE ; F1 ouvre le dialogue dont le titre vient de la macro <code>TITRE_APROPOS</code> choisie par <code>#if</code> ; le menu Affichage, fait de la macro <code>CHOIX()</code>, montre et cache chaque partie.</li>
	<li>Pour un programme LX, PMWIN appelle la procédure de fenêtre avec la convention <code>_System</code> d'OS/2 : dans un LX d'OS2PC, la procédure se déclare <code>Cdecl</code> (comme <code>ClientProc</code> de LXDEMO.PAS).</li>
</ul>

<img width="640" height="480" alt="LXDEMO : programme LX dont les ressources sont liées par RC" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/RC_LXDEMO.png" />

<i>LXDEMO (exécutable LX) : titre, menu et textes de la STRINGTABLE, BITMAP 10 (BMP de Windows converti, tel quel et agrandi), FONT 20 (police .FNT de Windows convertie, dessinée à partir de la ressource) et ASSOCTABLE 30.</i>

<img width="640" height="480" alt="LXDEMO : menu Affichage fait de la macro CHOIX" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/RC_LXMENU.png" />

<i>LXDEMO : le menu Affichage (éléments écrits par la macro à paramètres <code>CHOIX(texte, id)</code>, cochés par <code>MIA_CHECKED</code>).</i>

<img width="640" height="480" alt="LXDEMO : dialogue A propos" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/RC_LXDLG.png" />

<i>LXDEMO : F1 ouvre le DLGTEMPLATE 500 du LX ; titre choisi par <code>#if</code>, textes et boutons écrits par les macros <code>TEXTE()</code> et <code>BOUTON()</code>.</i>

<img width="640" height="480" alt="Fenêtre OS/2 : RC LXDEMO.RC LX3.EXE" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/RC_LXLIEN.png" />

<i>Fenêtre OS/2 : <code>RC LXDEMO.RC LX3.EXE</code> convertit le BMP et la police de Windows, compile les 10 ressources et les lie dans l'objet de ressources 4 de l'exécutable LX.</i>

<img width="640" height="480" alt="Fenêtre OS/2 : RC /DUMP LXDEMO.RES" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/RC_LXDUMP.png" />

<i>Fenêtre OS/2 : <code>RC /DUMP LXDEMO.RES</code> avec le détail du BITMAP, de la FONT, de l'ASSOCTABLE et du FONTDIR.</i>

Limites : la liaison vise les programmes PE (ceux d'OS2PC) et, depuis la demande 276, les LX ; pas les NE d'OS/2 1.x ; un LX qui a un répertoire des modules est refusé et les sommes de contrôle par page d'un LX sont mises à 0 ; une seule langue par ressource dans le PE ; le GPI d'OS2-Zero n'a que la police du système (une FONT liée se lit par <code>DosGetResource</code>, comme dans LXDEMO) ; seules les polices <code>.FNT</code> matricielles de Windows sont converties. HC écrit l'index des mots-clés (|KWBTREE, |KWDATA, |KWMAP) et compile les projets WinHelp 3.0, 3.1 et 4 (Windows 95) depuis la demande 277 (voir [Index des mots-clés et WinHelp 4](#index-des-mots-clés-et-winhelp-4-nouveau-demande-277)) ; il ne compile pas les .HHP de HTML Help, ne fait pas la compression de phrases de WinHelp et ne remplace pas IPFC (documents .INF d'OS/2).

## Commande SASS : compilateur SCSS vers CSS (SASS.PAS)

<b>Nouveau (demande 272).</b> La commande <b>SASS</b> du dépôt [DEV-COOLS](https://github.com/gladir/DEV-COOLS) est portée dans OS2-Zero : un seul fichier, `SASS.PAS` à la racine, compilé par OS2PC (programme en mode texte) ; il se compile aussi par Free Pascal (`fpc -Mtp SASS.PAS`) pour les essais sous Linux. SASS compile une feuille de style **SCSS** (la syntaxe à accolades de Sass) en **CSS**.

```
SASS [options] entree.scss [sortie.css | -]

  /C, /COMPRESSED, --style compressed   CSS compact
  /E, /EXPANDED, --style expanded       CSS lisible (par défaut)
  /I:chemin, -I chemin                  répertoire de plus pour @import (8 au plus)
  /STDOUT ou sortie -                   CSS à l'écran
  /NOLOGO, --no-logo                    sans bannière
  /Q                                    silencieux (ni bannière ni ligne « OK »)
  /V, --version                         version
  /?, --help                            aide
```

Sans sortie, le CSS prend le nom de l'entrée avec `.css`, dans son répertoire. Codes de sortie : 0 réussite (avec ou sans avertissements), 1 erreurs dans la feuille, 2 ligne de commande incorrecte ou fichier introuvable. Les messages ont la forme `fichier(ligne,colonne): erreur: ...` ou `... avertissement: ...` (sur la sortie standard, comme les autres commandes d'OS2-Zero).

<ul>
	<li><b>Variables</b> : <code>$nom: valeur</code>, <code>!default</code>, <code>!global</code>, portée par bloc ; listes (virgules ou espaces) et tables <code>(cle: valeur, ...)</code>.</li>
	<li><b>Règles</b> : imbrication, référence au parent <code>&amp;</code> (<code>&amp;:hover</code>, <code>&amp;__element</code>, <code>.theme &amp;</code>), propriétés imbriquées (<code>border: { width: 1px; }</code>), interpolation <code>#{...}</code> dans les sélecteurs, les propriétés et les valeurs, <code>@at-root</code>.</li>
	<li><b>Réutilisation</b> : <code>@mixin</code> / <code>@include</code> (paramètres par défaut et nommés, <code>@content</code>), <code>@function</code> / <code>@return</code> (récursives), <code>@extend</code> et substituts <code>%nom</code> (le substitut n'est pas écrit), <code>@import</code> (fichier, <code>.scss</code>, <code>.scs</code>, partiel <code>_nom</code> ; <code>@import url(...)</code> et <code>.css</code> restent dans le CSS).</li>
	<li><b>Contrôle</b> : <code>@if</code> / <code>@else if</code> / <code>@else</code>, <code>@for $i from 1 through 3</code> (et <code>to</code>, à rebours), <code>@each</code> sur une liste ou une table (<code>@each $cle, $val in $table</code>), <code>@while</code>, <code>@debug</code>, <code>@warn</code>, <code>@error</code>.</li>
	<li><b>Règles @</b> : <code>@media</code>, <code>@supports</code>, <code>@keyframes</code>, <code>@font-face</code>, <code>@page</code>... sont recopiées ; un <code>@media</code> placé dans une règle remonte autour du sélecteur, comme dans Sass.</li>
	<li><b>Expressions</b> : <code>+ - * / %</code> avec les unités, chaînes (<code>"a" + "b"</code>), comparaisons, <code>and</code>, <code>or</code>, <code>not</code> ; la barre <code>/</code> reste un séparateur CSS (<code>font: 12px/1.5</code>, <code>100% / 3</code>) sauf avec une variable, un appel de fonction ou entre parenthèses, comme dans dart-sass.</li>
	<li><b>Fonctions</b> : couleurs (<code>rgb</code>, <code>rgba</code>, <code>hsl</code>, <code>lighten</code>, <code>darken</code>, <code>saturate</code>, <code>desaturate</code>, <code>adjust-hue</code>, <code>mix</code>, <code>transparentize</code>, <code>invert</code>, <code>grayscale</code>, <code>complement</code>, <code>red</code>, <code>hue</code>...), nombres (<code>percentage</code>, <code>round</code>, <code>ceil</code>, <code>floor</code>, <code>abs</code>, <code>min</code>, <code>max</code>, <code>math.div</code>...), chaînes (<code>quote</code>, <code>unquote</code>, <code>str-length</code>, <code>to-upper-case</code>...), listes (<code>length</code>, <code>nth</code>, <code>join</code>, <code>index</code>), tables (<code>map-get</code>, <code>map-keys</code>, <code>map-has-key</code>...), <code>type-of</code>, <code>unit</code>, <code>if()</code> ; <code>calc()</code>, <code>var()</code>, <code>url()</code> et les fonctions inconnues sont recopiées.</li>
	<li><b>Sortie</b> : lisible (deux espaces de retrait, une ligne vide entre les groupes de règles, comme dart-sass ; les commentaires <code>/* */</code> sont gardés, <code>//</code> enlevés) ou compacte (<code>/C</code> : une seule ligne, seuls les commentaires <code>/*! */</code> restent).</li>
</ul>

<b>Adapté et corrigé par rapport à DEV-COOLS</b> : le source d'origine ne se compilait ni par OS2PC ni par Free Pascal en mode TP (commentaires imbriqués, mot réservé <code>unit</code>) ; il est réécrit autour d'une pile d'entrées (fichiers, corps de mixins et de fonctions, blocs <code>@content</code>) et d'une sortie mise en tampon, ce qui permet l'<code>@extend</code>, les règles parentes écrites avant leurs enfants et les <code>@media</code> remontés ; l'arrondi des couleurs suit dart-sass (moitié vers le haut : <code>darken(#336699, 10%)</code> donne <code>#264d73</code>) ; le marqueur d'une division n'est plus confondu avec un espace ; une liste passée en paramètre reste une seule valeur ; un <code>50%</code> de <code>@keyframes</code> n'est plus pris pour un substitut ; options à la DOS, messages en français, noms 8.3 du CD (<code>.SCS</code>).

Exemples dans `C:\SASS` (le CD d'OS2-Zero est en ISO 9660 niveau 1 : les feuilles s'appellent `.SCS` ; `@import "base"` trouve `_BASE.SCS`) :

<table>
	<tr><th>Fichier</th><th>Montre</th></tr>
	<tr><td>VARIABLE.SCS</td><td>variables, imbrication, <code>&amp;</code>, interpolation, propriétés imbriquées, calculs avec unités</td></tr>
	<tr><td>MIXINS.SCS</td><td><code>@mixin</code> avec valeurs par défaut et paramètre nommé, <code>@content</code> pour un <code>@media</code>, substitut <code>%message</code> et <code>@extend</code>, <code>@at-root</code></td></tr>
	<tr><td>BOUCLES.SCS</td><td><code>@function</code>, <code>@each</code> sur une liste et sur une table, <code>@for</code>, <code>@while</code>, <code>@if</code> / <code>@else</code>, <code>map-get</code>, <code>length</code></td></tr>
	<tr><td>COULEURS.SCS</td><td>fonctions de couleur</td></tr>
	<tr><td>THEME.SCS, _BASE.SCS</td><td><code>@import</code> d'un partiel, <code>@import url()</code>, <code>@media</code> remonté, <code>@keyframes</code></td></tr>
</table>

```
CD C:\SASS
SASS VARIABLE.SCS                  -> VARIABLE.css
SASS BOUCLES.SCS -                 CSS à l'écran
SASS /C THEME.SCS THEMEMIN.CSS     CSS compact
```

North Commander ouvre un `.SCS` ou un `.SCSS` avec SASS (le CSS est écrit à côté) ; l'Explorateur OS2-Zero l'ouvre dans le Bloc-notes.

Essais :

<ul>
	<li>Sous Linux, contre dart-sass 1.69 sur les cinq exemples et sur une feuille d'essai de toutes les fonctions : VARIABLE.SCS, THEME.SCS et la feuille d'essai donnent un CSS identique ; les seules différences sont l'ordre des sélecteurs ajoutés par <code>@extend</code> (<code>.message, .succes, .erreur</code> au lieu de <code>.erreur, .succes, .message</code>), 8 décimales au lieu de 10 (<code>33.33333333%</code>) et <code>hsl(...)</code> / <code>rgb(...)</code> littéraux écrits en hexadécimal (<code>#336699</code>).</li>
	<li>Le programme compilé par OS2PC pour Linux (<code>-CLINUX32</code>) et celui de Free Pascal donnent des sorties identiques octet pour octet sur tous les exemples, en sortie lisible et compacte.</li>
	<li>Dans QEMU (CD en direct, console COM1 et Fenêtre OS/2) : <code>SASS VARIABLE.SCS</code> écrit VARIABLE.css ; <code>SASS MIXINS.SCS -</code>, <code>SASS BOUCLES.SCS -</code>, <code>SASS COULEURS.SCS -</code> et <code>SASS THEME.SCS -</code> donnent exactement le CSS de Linux ; <code>SASS /C THEME.SCS THEMEMIN.CSS</code> aussi ; une feuille avec une variable non définie et un mixin inconnu donne deux avertissements et une erreur (code de sortie 1) ; <code>SASS</code> seul affiche l'aide (code 2), un fichier absent donne le code 2 ; <code>HELP</code> liste SASS et <code>HELP SASS</code> affiche son aide.</li>
</ul>

<img width="640" height="480" alt="Fenêtre OS/2 : SASS MIXINS.SCS, SASS /C THEME.SCS THEMEMIN.CSS et SASS /C BOUCLES.SCS -" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SASS_COMPILATION.png" />

<i>Fenêtre OS/2 : <code>SASS MIXINS.SCS</code>, <code>SASS /C THEME.SCS THEMEMIN.CSS</code> et <code>SASS /C /NOLOGO BOUCLES.SCS -</code> (CSS compact à l'écran : boucles <code>@each</code> et <code>@for</code>, fonction <code>rem()</code>).</i>

<img width="640" height="480" alt="Fenêtre OS/2 : CSS produit par SASS VARIABLE.SCS" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SASS_CSS.png" />

<i>Fenêtre OS/2 : <code>SASS VARIABLE.SCS</code> puis <code>MORE VARIABLE.css</code> : règles imbriquées dépliées, variables et <code>font: 14px/1.5</code> gardé tel quel.</i>

<img width="640" height="480" alt="VIEW CMDREF SASS" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SASS_CMDREF.png" />

<i>Référence des commandes : page SASS (<code>VIEW CMDREF SASS</code>).</i>

Limites : pas de syntaxe indentée (`.sass`) ; `@use` et `@forward` se comportent comme `@import` (pas d'espaces de noms ni de `with`) ; pas de fusion des `@media` imbriqués ni d'arithmétique des couleurs (`#111 + #222`) ; une valeur ou un sélecteur fait au plus 255 caractères (chaînes de Turbo Pascal) ; avec la sortie `-`, les messages se mêlent au CSS à l'écran.

## Commande HTOP : processus en direct, façon htop (HTOP.PAS, nouveau, demande 273)

<b>HTOP</b> est un visualiseur interactif des processus à la manière de <code>htop</code> de Linux, écrit en un seul fichier Pascal (<a href="https://github.com/gladir/OS2-0/blob/main/HTOP.PAS">HTOP.PAS</a>, compilé par OS2PC). Il a été fait d'abord pour être utilisé dans une <b>session SSH</b> (<a href="Serveurs">SSHSRV</a>), mais il marche aussi en plein écran, dans une fenêtre OS/2 du bureau et sur la console série (COM1). L'écran reprend celui de htop : jauges en haut, en-tête des colonnes noir sur vert, ligne choisie en cyan, barre des touches F1 à F10 en bas ; les libellés sont en français.

<img width="640" height="480" alt="HTOP dans un terminal SSH : jauges, liste des processus, barre des touches" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/HTOP_SSH.png" />

<i>HTOP dans une session SSH (client paramiko, terminal de 80 × 25) : les deux CMD.EXE et le HTOP de l'utilisateur « essai » sont en bas de la liste.</i>

<img width="640" height="480" alt="HTOP en vue arborescente dans un terminal SSH" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/HTOP_SSH_ARBRE.png" />

<i>F5 : vue arborescente (OS2KRNL, puis PMSHELL et ses enfants ; SSHSRV, puis le CMD.EXE de la session SSH et HTOP).</i>

<table>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/HTOP_SSH_SIGNAL.png" width="400" alt="HTOP : panneau des signaux (F9)"><br><i>F9 ou k : le panneau des signaux, à gauche de la liste</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/HTOP_SSH_CHERCHE.png" width="400" alt="HTOP : recherche (F3 ou /)"><br><i>F3 ou / : recherche « CMD » (la ligne trouvée est choisie)</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/HTOP_SSH_CONFIG.png" width="400" alt="HTOP : configuration (F2)"><br><i>F2 : configuration (jauges, affichage, couleurs, colonnes), gardée dans C:\HTOP.CFG</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/HTOP_TRI.png" width="400" alt="HTOP en plein écran : panneau Trier par"><br><i>F6 (plein écran) : le panneau « Trier par », 15 colonnes</i></td>
	</tr>
</table>

Les images de la session SSH sont le rendu, par un émulateur de terminal (pyte), du flux reçu par le client SSH depuis OS2-Zero dans QEMU ; les images en plein écran et en fenêtre OS/2 sont des captures de l'écran de QEMU (<code>screendump</code>).

<img width="720" height="400" alt="HTOP dans une session OS/2 plein écran" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/HTOP_PLEINECRAN.png" />

<i>Session OS/2 plein écran (lancé par STARTUP.CMD) : même écran, rendu par VIOCALLS.</i>

<img width="640" height="480" alt="HTOP dans une fenêtre OS/2 du bureau" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/HTOP_FENETRE.png" />

<i>Fenêtre OS/2 du bureau (PMVIOP) : <code>a:\htop</code>.</i>

<table>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/HTOP_FENETRE_ARBRE.png" width="400" alt="HTOP en vue arborescente dans une fenêtre OS/2"><br><i>Fenêtre OS/2 : touche t, la vue arborescente</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/HTOP_AIDE.png" width="400" alt="HTOP : écran d'aide"><br><i>F1 ou h : l'aide (légende des jauges, toutes les touches)</i></td>
	</tr>
</table>

<b>Ce qui est affiché</b>
<ul>
	<li><b>Jauges</b> : processeur (« 1 », programmes en vert et noyau en rouge, pourcentage), mémoire (« Mem » : utilisée en vert, tas du noyau en bleu, fichiers en mémoire en jaune ; utilisée/totale), échange (« Éch » : toujours 0K/0K, OS2-Zero n'a pas de fichier d'échange) ; à droite : « Tâches: N, M fils; R en cours », « Charge moyenne: » (1, 5 et 15 minutes) et « En marche depuis: ». Une horloge peut s'ajouter (F2, Jauges).</li>
	<li><b>Colonnes</b> (15) : PID, PPID, USER, PRI, NI, VIRT, RES, SHR, S, CPU%, MEM%, TIME+, NLWP (nombre de fils), SESN (session), Commande ; PPID, NLWP et SESN sont cachées au départ (F2, Colonnes). Comme dans htop, les milliers de VIRT et RES sont en cyan, au-delà de 100 Mo l'unité est M, les heures de TIME+ sont en cyan, les valeurs nulles sont grisées et la commande montre le nom du programme en évidence dans son chemin.</li>
	<li><b>OS2KRNL</b> (PID 0, utilisateur <i>system</i>) représente le noyau : son temps est celui que le noyau passe hors des processus ; K le cache ou le montre.</li>
	<li><b>USER</b> : l'utilisateur SSH pour les processus d'une session SSH (lu dans le titre « SSH utilisateur (adresse) » que SSHSRV donne à la session), <i>root</i> pour les autres. <b>PRI/NI</b> : la classe de priorité OS/2 du processus traduite en valeur nice (temps libre 19, normale 0, serveur de premier plan -10, temps critique -20 ; PRI = 20 + NI).</li>
</ul>

<b>Touches</b> (les mêmes que htop quand la fonction existe)
<table>
	<tr><th>Touche</th><th>Effet</th></tr>
	<tr><td>Flèches, Pg.préc, Pg.suiv, Début, Fin</td><td>choisir un processus ; Gauche et Droite font défiler horizontalement</td></tr>
	<tr><td>F1, h, ?</td><td>aide</td></tr>
	<tr><td>F2, S, C</td><td>configuration : jauges, affichage (arbre, noyau, chemin complet, nom en évidence, jauges cachées, délai), couleurs (htop ou monochrome), colonnes ; F10 la garde dans <code>C:\HTOP.CFG</code> (ou <code>D:\HTOP.CFG</code> si C: est en lecture seule), relue au démarrage</td></tr>
	<tr><td>F3, /</td><td>chercher dans les noms (F3 : suivant, Maj+F3 : précédent)</td></tr>
	<tr><td>F4, \</td><td>filtrer : seulement les processus dont le nom contient le texte</td></tr>
	<tr><td>F5, t</td><td>vue arborescente ou liste ; + et - déplient et replient une branche</td></tr>
	<tr><td>F6, &lt; &gt;</td><td>panneau « Trier par » ; P (CPU%), M (MEM%), T (TIME+), N (PID) ; I inverse l'ordre</td></tr>
	<tr><td>F7, ] et F8, [</td><td>priorité : plus prioritaire (nice -) ou moins prioritaire (nice +), dans l'ordre temps libre, normale, serveur de premier plan, temps critique</td></tr>
	<tr><td>F9, k</td><td>panneau des signaux : 15 SIGTERM, 9 SIGKILL, 1 SIGHUP, 2 SIGINT, 3 SIGQUIT ; tous arrêtent le processus (<code>DosKillProcess</code>), sur la ligne choisie ou sur les processus marqués</td></tr>
	<tr><td>Espace, c, U</td><td>marquer un processus, marquer avec ses enfants, tout démarquer</td></tr>
	<tr><td>u</td><td>panneau des utilisateurs : seulement les processus de l'un d'eux</td></tr>
	<tr><td>0 à 9</td><td>aller au PID tapé</td></tr>
	<tr><td>p, K, Z, #, Ctrl+L</td><td>chemin complet ou nom, noyau montré ou caché, pause (« EN PAUSE »), jauges cachées, redessiner</td></tr>
	<tr><td>F10, q</td><td>quitter (l'écran d'avant revient)</td></tr>
</table>

<b>Options</b> : <code>HTOP [-d délai] [-s colonne] [-u [utilisateur]] [-p pid[,pid...]] [-t] [-C] [-F filtre] [--readonly] [-h] [-v] [/TEST]</code>. <code>-d</code> est en dixièmes de seconde (15 = 1,5 s, comme htop) ; <code>-s</code> prend les noms de htop (PID, PERCENT_CPU, PERCENT_MEM, TIME, M_RESIDENT...) ou ceux des colonnes, <code>-s help</code> les liste ; <code>-u</code> sans nom prend l'utilisateur de la session ; <code>-C</code> ou <code>--no-color</code> est monochrome ; <code>--readonly</code> interdit signaux et priorité ; les formes longues (<code>--delay=20</code>, <code>--sort-key=PID</code>, <code>--tree</code>, <code>--pid=</code>, <code>--user=</code>, <code>--filter=</code>, <code>--help</code>, <code>--version</code>) et <code>/?</code> sont acceptées. <code>/TEST</code> fait deux mesures, écrit l'écran rendu en texte (80 × 25), un résumé et huit essais (HTOP dans la liste, barre des touches, tri par PID, arbre, filtre, recherche, tri par processeur, priorité).

<b>Écran.</b> Dans un terminal SSH ou sur la console série (<code>KrnSesCtl</code> 30), HTOP écrit des séquences ANSI (écran alterne, curseur caché, couleurs ; seules les cellules changées sont réécrites) ; le noyau les passe au client en UTF-8. Le client SSH ne transmet pas sa taille à la session : HTOP prend 80 × 25, ou les variables <code>COLUMNS</code> et <code>LINES</code> (<code>SET COLUMNS=100</code>, <code>SET LINES=40</code> avant <code>HTOP</code> pour un terminal plus grand ; jusqu'à 200 × 100). En plein écran et en fenêtre OS/2, HTOP écrit ses cellules par <code>VioWrtCellStr</code>, prend la taille de <code>VioGetMode</code> et rend l'écran d'avant en quittant. Le délai est découpé en attentes de 10 ms (<code>DosSleep</code>) : une touche est prise tout de suite.

<b>D'où viennent les valeurs.</b> <code>KrnTaskCtl</code> 34 (tops depuis le démarrage, tops de repos, du noyau et des appels système, mémoire totale et libre, tas du noyau, fichiers en mémoire, tâches) et 35 (pour chacun des 64 processus : PID, parent, fils, tops du processeur, mémoire, session, taille de l'image, nom, chemin et, nouveau, classe de priorité), <code>KrnSesCtl</code> 7 (titre de la session). CPU% est la part des tops du processus entre deux mesures ; MEM% sa mémoire sur la mémoire totale ; la charge moyenne est calculée par HTOP (moyennes glissantes exponentielles sur 1, 5 et 15 minutes de l'occupation du processeur), parce qu'OS2-Zero n'a pas de file de processus prêts comme Linux. La priorité est changée par <code>KrnTaskCtl</code> 38 (nouveau, voir <a href="Amorce-et-noyau#htop--classe-de-priorité-dans-krntaskctl-35-et-krntaskctl-38-nouveau-demande-273">Amorce et noyau</a>).

<b>Ce qui n'est pas repris de htop</b>, faute d'équivalent dans OS2-Zero : la liste des fils un par un (NLWP en donne le nombre), lsof, strace, l'environnement d'un processus, l'affinité et la priorité d'E/S, les signaux autres que l'arrêt (STOP, CONT, USR1...), les arguments de la ligne de commande des processus (le noyau ne garde que le chemin du programme), la mémoire partagée (SHR vaut 0), l'échange (0K/0K), un processeur par jauge (un seul processeur), la souris et la taille du terminal SSH lue automatiquement (un rapport de position <code>ESC[r;cR</code> serait pris pour F3 par le noyau). VIRT est une estimation (fenêtre de 4 Mo d'un processus ou mémoire résidente) et l'état S n'a que R (a eu du processeur pendant la dernière mesure) et S.

<b>Essais (QEMU, demande 273).</b> Console série : <code>HTOP /TEST</code> (« Essais : 8/8 réussis », écran rendu juste), <code>HTOP -h</code>, <code>-v</code>, <code>-s help</code>, <code>-t</code>, options inconnues ou sans valeur (message d'erreur). Session SSH (SSHSRV, client paramiko 80 × 25 et 100 × 40) : écran en couleurs, flèches, F1, F2 (configuration gardée dans C:\HTOP.CFG), F3 et / (« LAUNCH », « CMD »), F4 (« cmd » : trois CMD.EXE), F5 et t, + et -, F6 (tri par PID), P, M, T, I, F7 (NI -10, PRI 10), F8 (NI 19, PRI 39), F9 puis Entrée (le CMD.EXE de la console série est arrêté, Tâches passe de 7 à 6), k puis Échap, u (root), Espace, U, Gauche, Droite, Z, q (l'invite d'avant revient), <code>-C --readonly</code> (monochrome ; F9 et F7 refusés avec un message), <code>-p 2,18 -u root</code>. Plein écran (lancé par STARTUP.CMD, amené au premier plan par Alt+Échap) : couleurs, F1, F6. Fenêtre OS/2 du bureau : couleurs, vue arborescente (traits de l'arbre dessinés par la police de PM).

## Commandes de 4DOS : DESCRIBE, COLOR, BEEP, CTTY (nouveau, demandes 294 à 297)

<b>Nouveau (demandes 294 à 297).</b> CMD.EXE (`CMD.PAS`) a quatre commandes internes de plus, reprises de 4DOS, en session plein écran, dans une fenêtre OS/2, sur la console série COM1 et en session SSH. Elles sont dans la liste de `HELP`, chacune a son aide (`HELP DESCRIBE`, `DESCRIBE /?`...) et sa page dans la Référence des commandes (`VIEW CMDREF DESCRIBE`, `VIEW CMDREF COLOR`, `VIEW CMDREF BEEP`, `VIEW CMDREF CTTY`).

<pre>
DESCRIBE fichier ["description"] ...
COLOR [[BRIght] [BLInk] texte ON fond] [BORder cadre]
COLOR fond_texte
BEEP [fréquence durée ...]
CTTY [COM1 | AUX | CON]
</pre>

### DESCRIBE : description des fichiers (demande 294)

<code>DESCRIBE</code> crée, modifie ou supprime la description d'un ou de plusieurs fichiers (jokers <code>*</code> et <code>?</code> acceptés, répertoires compris). Chaque description entre guillemets s'applique aux fichiers nommés avant elle : <code>DESCRIBE *.CMD "Fichier de commandes" A.TXT "Premier essai"</code>. Un texte entre guillemets sans fichier avant lui est un nom de fichier (nom long avec des espaces). <code>""</code> supprime la description. Un fichier nommé sans description : CMD.EXE la demande (« Description de NOTES.TXT : »), et la ligne d'édition du noyau commence avec l'ancienne description, qu'on corrige avec les flèches, Retour arrière, Début, Fin... ; une ligne vide la supprime (Échap efface la ligne). Une description fait au plus 200 caractères ; la ligne d'édition reçoit au plus les 60 premiers de l'ancienne.

Comme sous 4DOS, les descriptions sont gardées dans le fichier caché <b>DESCRIPT.ION</b> du répertoire, une ligne par fichier (<code>NOM description</code>, le nom entre guillemets s'il contient des espaces). <b>DIR</b> affiche la description à droite de la date, coupée à la largeur de l'écran (pas avec <code>/W</code>, <code>/2</code> ni <code>/B</code>) ; DESCRIPT.ION n'y est ni montré ni compté, sauf avec la nouvelle option <code>DIR /A</code>. <b>COPY</b> recopie la description avec chaque fichier copié (DESCRIPT.ION lui-même n'est plus copié en bloc par <code>COPY *.*</code>), <b>REN</b> la fait suivre au nouveau nom (aussi dans un autre répertoire) et <b>DEL</b> / <b>ERASE</b> la retirent (<code>DEL *.*</code> laisse DESCRIPT.ION, qui est effacé quand il ne garde plus aucune description). CMD.EXE n'a pas de commande MOVE interne : MOVE.EXE ne fait pas suivre les descriptions. Sur un volume où l'on ne peut pas écrire (disquette A:, lue sans écriture par le noyau), DESCRIBE affiche « DESCRIBE : impossible d'écrire A:\DESCRIPT.ION : Disque protégé en écriture » et rend le code 1 ; un fichier introuvable donne « Fichier introuvable : nom » et le code 2. Sur le CD en direct, l'écriture va au disque virtuel (copie à l'écriture du noyau), comme pour tout fichier.

<img width="720" height="400" alt="OS2-Zero : DESCRIBE en plein écran, puis DIR avec les descriptions à droite de la date" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CMD_DESCRIBE.png" />

<i>Plein écran : descriptions données sur la ligne de commande, avec un joker (<code>*.CMD</code>), puis demandées (BUDGET.WK1) ; pour NOTES.TXT, la ligne d'édition commençait par « Notes de la reunion du lundi », corrigé en « mardi » ; DIR les affiche.</i>

### COLOR : couleurs du texte et du fond (demande 295)

<code>COLOR BRIGHT WHITE ON BLUE</code> change la couleur du texte écrit ensuite et de l'effacement (<code>CLS</code>) ; l'invite remet cette couleur après un programme qui l'aurait changée. Noms de couleurs de 4DOS, trois lettres au moins : Black, Blue, Green, Cyan, Red, Magenta, Yellow (le brun, Yellow intense avec BRIght), White (le gris clair), plus Brown, Gray et Grey ; en français : Noir, Bleu, Vert, Cyan, Rouge, Magenta, Jaune, Brun, Blanc, Gris. Mots-clés : <code>BRIght</code> (BRI, BRIllant) texte intense, <code>BLInk</code> (BLI, CLIgnotant), <code>ON</code> (ou SUR), <code>BORder</code> (BOR, BORdure) couleur du cadre de l'écran ; BRIght devant le fond donne le fond intense. <code>COLOR</code> seul affiche la couleur courante (« COLOR BRIGHT White ON Blue »). La syntaxe de Windows reste acceptée : <code>COLOR 1F</code> (fond puis texte en hexadécimal ; refusé quand les deux sont égaux, comme sous Windows). CMD.EXE n'avait pas de commande COLOR avant.

Ce que donne <b>BLInk</b> (bit 7 de l'attribut) : en plein écran, OS2-Zero est en mode « fond intense » (voir VIOCALLS dans [Construction](Construction)) : le fond devient clair au lieu de clignoter (<code>COLOR BLINK WHI ON RED</code> : blanc sur rouge clair). Dans une fenêtre OS/2 et dans un terminal (console série, SSH), le bit 7 est sans effet : ni clignotement ni fond clair (vérifié sur trois captures de la fenêtre à 0,35 s d'intervalle et sur les séquences ANSI reçues). <b>BORder</b> passe par <code>VioSetState</code> (type 1, cadre) seulement en plein écran au premier plan ; dans une fenêtre OS/2 ou un terminal, il est ignoré sans message (l'écran de Presentation Manager n'est pas touché). L'écran de QEMU ne dessine pas le cadre : il n'est pas visible sur les captures. Sur la console série et en SSH, les couleurs arrivent par les séquences ANSI que le noyau envoie quand l'attribut change (<code>ESC[0;97;44m</code> pour COLOR BRI WHI ON BLU).

<img width="720" height="400" alt="OS2-Zero : COLOR en plein écran (blanc intense sur bleu, jaune sur noir, BLINK en fond intense)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CMD_COLOR.png" />

<img width="640" height="480" alt="OS2-Zero : COLOR et DESCRIBE dans une fenêtre OS/2" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CMD_COLOR_WIN.png" />

<i>Plein écran (en haut) : <code>COLOR BRI WHI ON BLU BORDER CYAN</code> puis CLS, <code>COLOR BRI YEL ON BLA</code>, <code>COLOR BLINK WHI ON RED</code> (fond rouge clair), <code>COLOR 1F</code>. Fenêtre OS/2 (en bas) : noir sur blanc, DIR avec les descriptions, puis cyan intense sur bleu et <code>COLOR BLI YEL ON BLU</code> (brun sur bleu : le bit 7 est sans effet).</i>

### BEEP : son du haut-parleur (demande 296)

<code>BEEP</code> seul donne le bip habituel : 440 Hz pendant 2/18 s sur le haut-parleur du PC ; dans un terminal (console série, SSH), le caractère BEL, que le terminal fait sonner (le noyau joue aussi son bip de 800 Hz). Avec des paramètres, les paires fréquence (Hz) / durée (en 1/18 s, comme 4DOS) sont jouées dans l'ordre par <code>DosBeep</code> : <code>BEEP 262 4 330 4 392 4 523 8</code>. Une fréquence de 0 (ou de moins de 37 Hz, le minimum de DosBeep) donne un silence de la durée ; une fréquence seule à la fin dure 2/18 s ; Ctrl+C arrête la suite ; un paramètre qui n'est pas un nombre de 0 à 32767 donne « BEEP : paramètre invalide » et le code 1. Le son sort toujours du haut-parleur de l'ordinateur, même quand BEEP est tapé dans une fenêtre OS/2 ou par SSH.

### CTTY : console de l'interpréteur sur COM1 (demande 297)

<code>CTTY</code> n'était pas mise en œuvre (« Cette commande n'est pas mise en oeuvre »). <code>CTTY COM1</code> (ou <code>AUX</code>), tapé dans une fenêtre OS/2 ou en plein écran, fait de la console série du noyau (COM1, 115200 bauds) celle de cette session : CMD.EXE lit les commandes reçues par le port et y écrit, ainsi que les programmes qu'il lance (ils sont dans la même session). L'écran de la session continue d'afficher et son clavier de servir (CTTY de DOS coupait la console ; ici, les deux marchent ensemble). <code>CTTY CON</code>, tapé sur le terminal série ou dans la session, rend le port : le terminal reçoit « CTTY CON : la console revient a l'ecran et au clavier de la session n » puis « Console serie fermee. Appuyez sur une touche pour en ouvrir une autre. », et la touche suivante reçue par COM1 ouvre une nouvelle session CMD.EXE, comme au démarrage. Tapé sur la console série ouverte par le port, CTTY CON rend le port sans arrêter le CMD.EXE de cette session (« Console serie (COM1) ») : la session reste ouverte, seulement à l'écran. <code>CTTY</code> seul affiche la console courante (CON, COM1 ou terminal SSH).

Le noyau fait le travail (<code>KrnSesCtl</code> 40, voir [Amorce et noyau](Amorce-et-noyau#console-série--ctty-krnsesctl-40-nouveau-demande-297)) : la session attachée est traitée comme celle que la console série ouvre d'elle-même. Refus (message et code 1) : COM1 sert déjà de console à une autre session, c'est-à-dire qu'une touche reçue par le port a ouvert la console série (« CTTY : COM1 sert déjà de console à la session 3 (EXIT ou CTTY CON sur COM1). ») ; pas de port COM1 ; <code>SET SERIALCONSOLE=NON</code> dans CONFIG.SYS ; session SSH (elle a déjà son terminal ; <code>CTTY CON</code> y répond que seule la console série COM1 se rend). COM2 à COM4 ne sont pas des terminaux du système (les programmes comme TM les pilotent eux-mêmes) : « CTTY : COM2 n'est pas un terminal du système (seul COM1, la console série du noyau). » ; un autre nom donne « CTTY : périphérique inconnu : NUL (COM1, AUX ou CON) ».

<img width="640" height="480" alt="OS2-Zero : CTTY COM1 dans une fenêtre OS/2, les commandes suivantes sont tapées sur le terminal série" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CMD_CTTY.png" />

<i>Fenêtre OS/2 : après <code>CTTY COM1</code>, VOL, DESCRIBE (ligne d'édition corrigée depuis le terminal) et DIR ont été tapés sur le terminal série ; la fenêtre affiche tout, le terminal aussi.</i>

<b>Essais (QEMU).</b> Console série : DESCRIBE sur plusieurs fichiers, avec joker, interactif (Retour arrière, flèche gauche puis insertion, Échap puis Entrée : description supprimée), <code>""</code>, fichier introuvable (code 2), disquette A: (message, code 1) ; DIR, <code>DIR /A</code>, COPY (un fichier et <code>*.TXT</code> vers un sous-répertoire), REN, DEL, contenu de DESCRIPT.ION et attribut caché (ATTRIB : <code>---h--</code>) ; COLOR (séquences ANSI reçues, erreurs, <code>COLOR 11</code> refusé) ; BEEP enregistré par QEMU dans un fichier WAV et mesuré : <code>BEEP 440 18 0 9 880 9</code> donne 440,2 Hz pendant 1,000 s puis 880,4 Hz pendant 0,494 s, <code>BEEP 262 4 330 4 392 4 523 8</code> 262,0 / 330,1 / 392,3 / 523,1 Hz pendant 0,21 à 0,23 s puis 0,43 s ; le silence (<code>BEEP 0 36</code>) dure 2,00 s (mesuré par le temps de retour de l'invite) ; en plein écran, <code>BEEP</code> seul donne 440 Hz pendant 0,12 s ; CTTY sans paramètre, COM2, NUL, LPT1, COM1 et AUX: (déjà), CTTY CON puis nouvelle console à la touche suivante. Plein écran et fenêtre OS/2 : captures ci-dessus, CTTY COM1 refusé tant que la console série est ouverte, accepté après EXIT sur le terminal, puis commandes tapées sur le terminal et CTTY CON tapé sur le terminal (la ligne d'aide revient). SSH (SSHSRV, <code>ssh hôte commande</code> et session interactive) : CTTY refusé proprement, BEEP (BEL), COLOR (ANSI), DESCRIBE et DIR, DESCRIBE interactif avec l'ancienne description dans la ligne d'édition. Limite : Ctrl+C n'interrompt la ligne d'édition de DESCRIBE qu'en plein écran (le noyau ne note Ctrl+C que pour le clavier de la session au premier plan), et il faut ensuite appuyer sur Entrée ; ailleurs, Échap puis Entrée supprime la description, et on garde l'ancienne en appuyant simplement sur Entrée.

## Sortie d'erreur de CMD.EXE : 2>, 2>> et 2>&1 (nouveau, demande 302)

<b>Nouveau (demande 302).</b> CMD.EXE redirige la sortie d'erreur des programmes qu'il lance, comme celui d'OS/2 :
<ul>
	<li><code>PROG 2&gt; ERR.TXT</code> : la sortie d'erreur va dans le fichier (remplacé), la sortie standard reste à l'écran ; <code>PROG 2&gt;&gt; ERR.TXT</code> ajoute à la fin du fichier.</li>
	<li><code>PROG &gt; TOUT.TXT 2&gt;&amp;1</code> : la sortie d'erreur suit la sortie standard (les deux dans le fichier) ; <code>PROG 2&gt;&amp;1 | SORT</code> : les deux dans le tube. <code>2&gt;&amp;1</code> se place après <code>&gt;</code> (il prend la sortie standard redirigée), et le <code>&amp;</code> de <code>2&gt;&amp;1</code> ne sépare pas deux commandes (<code>A &amp; B</code> marche comme avant).</li>
	<li><code>2&gt;</code> doit commencer un mot (<code>ECHO a2&gt;F</code> reste une redirection de la sortie standard) ; un nom avec des espaces s'écrit entre guillemets. Avec un tube, le <code>2&gt;</code> vaut pour la commande où il est écrit (<code>A 2&gt; E.TXT | B</code>).</li>
	<li>Mécanisme : CMD ouvre le fichier et le donne comme sortie d'erreur du noyau (<code>SetStdHandle(-12)</code>, nouveau, voir <a href="Amorce-et-noyau#redirection--sortie-derreur-et-tuyaux-de-doscreatepipe-vers-un-enfant-krntaskctl-143-et-144-corrigé-demande-302">Amorce et noyau</a>), dont héritent les programmes lancés : ce qu'ils écrivent par <code>WriteFile(GetStdHandle(-12))</code> ou <code>DosWrite(2)</code> va au fichier. Avant, <code>PROG 2&gt; F</code> envoyait la <i>sortie standard</i> dans F et passait « 2 » en paramètre au programme.</li>
	<li>Les messages de CMD.EXE lui-même (« Fichier introuvable »...) et ceux de ses commandes internes vont toujours à la sortie standard : <code>DIR ABSENT 2&gt; E.TXT</code> affiche son message à l'écran.</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : 2&gt;, 2&gt;&amp;1 et 2&gt;&amp;1 | SORT de CMD.EXE dans une fenêtre OS/2" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CMD_2ERR.png" />

<i>Fenêtre OS/2 : ERRW (programme d'essai) écrit une ligne sur la sortie standard et deux sur la sortie d'erreur (<code>WriteFile(STD_ERROR_HANDLE)</code> et <code>DosWrite(2)</code>) ; <code>2&gt; D:\ERR.TXT</code> ne laisse à l'écran que la première, <code>&gt; D:\TOUT.TXT 2&gt;&amp;1</code> met les trois dans le fichier, <code>2&gt;&amp;1 | SORT</code> les trie ensemble.</i>

<b>Essais</b> (QEMU, console série et fenêtre OS/2) : <code>ERRW 2&gt; D:\E1.TXT</code> (deux lignes d'erreur dans le fichier, la sortie standard à l'écran), <code>ERRW 2&gt;&gt; D:\E1.TXT</code> (quatre lignes), <code>ERRW &gt; D:\E2.TXT 2&gt;&amp;1</code> (trois lignes dans le fichier, rien à l'écran), <code>ERRW 2&gt;&amp;1 | SORT</code> (trois lignes triées), <code>ERRW 2&gt; D:\E3.TXT | SORT</code> (la sortie standard triée, les erreurs dans le fichier), <code>ERRW | SORT</code> (les erreurs à l'écran) ; avant la correction, <code>ERRW 2&gt; D:\E1.TXT</code> mettait la sortie standard dans le fichier. Les redirections existantes (<code>&gt;</code>, <code>&gt;&gt;</code>, <code>&lt;</code>, tubes, <code>A &amp; B</code>) donnent les mêmes résultats qu'avant.

## Commandes de 4DOS : HISTORY EDIT, REBOOT, PUSHD, POPD, FREE (nouveau, demandes 307 à 311)

<b>Nouveau (demandes 307 à 311).</b> CMD.EXE (`CMD.PAS`) reçoit <code>HISTORY EDIT</code> et quatre commandes internes de 4DOS de plus (avec DIRS), en session plein écran, dans une fenêtre OS/2, sur la console série COM1 et en session SSH. Elles sont dans la liste de `HELP`, chacune a son aide (`HELP REBOOT`, `FREE /?`...) et sa page dans la Référence des commandes (`VIEW CMDREF REBOOT`, `VIEW CMDREF PUSHD`, `VIEW CMDREF POPD`, `VIEW CMDREF DIRS`, `VIEW CMDREF FREE` ; la page HISTORY décrit `HISTORY EDIT`).

<pre>
HISTORY EDIT
REBOOT [/C] [/V] [/M] [/S]
PUSHD [chemin]
POPD [*]
DIRS
FREE [unité: ...]
</pre>

### HISTORY EDIT : l'historique dans l'éditeur (demande 307)

<code>HISTORY EDIT</code> ouvre l'historique des commandes (celui des flèches haut et bas, que <code>HISTORY</code> affiche) dans l'éditeur <a href="#commande-edit--éditeur-de-texte-plein-écran-editpas">EDIT</a>, dans un document sans nom (<code>SANSNOM1</code>) : en plein écran dans une session plein écran, dans la fenêtre dans une fenêtre OS/2, et dans le terminal sur la console série ou par SSH (le noyau y traduit l'écran de la session en séquences ANSI). On le lit, on le corrige, on le garde par Fichier → Sauvegarde sous ; Échap (ou Fichier → Sortir) rend l'invite, après la question d'enregistrement si le texte a changé.

Mécanisme (le plus sûr des moyens essayés pour HISTORY | EDIT, demande 293) : CMD.EXE écrit l'historique dans un fichier temporaire, <code>HISTEDIT.TMP</code> dans le répertoire de <code>%TEMP%</code> (sinon <code>%TMP%</code>, sinon <code>C:\</code>, comme les fichiers des tubes), le donne comme entrée standard à EDIT (<code>SetStdHandle(-10)</code>, héritée par le programme lancé), lance EDIT sans nom de fichier, puis rend le clavier comme entrée standard et supprime le fichier quand EDIT se termine. EDIT lit le clavier et la souris de la session (KBDCALLS, MOUCALLS), pas l'entrée standard : il reste interactif. Le fichier temporaire n'est partagé avec aucune autre commande (pas de tube) et ne reste pas après EDIT. <code>HISTORY /?</code> donne la syntaxe.

<img width="720" height="400" alt="OS2-Zero : HISTORY EDIT en plein écran, l'historique dans le document SANSNOM1 d'EDIT, une ligne ajoutée" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CMD_HISTEDIT.png" />

<i>Plein écran : après DIR, ECHO a &amp; ECHO b, des redirections, PUSHD, FREE et POPD, <code>HISTORY EDIT</code> ouvre l'historique dans EDIT ; la dernière ligne a été tapée dans l'éditeur.</i>

<img width="640" height="480" alt="OS2-Zero : HISTORY EDIT dans une fenêtre OS/2" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CMD_HISTEDITWIN.png" />

<i>Fenêtre OS/2 : <code>HISTORY EDIT</code> ouvre EDIT dans la fenêtre (une ligne répétée de suite n'est gardée qu'une fois dans l'historique : un seul POPD).</i>

### REBOOT : redémarrer l'ordinateur (demande 308)

<code>REBOOT</code> redémarre l'ordinateur, comme celle de 4DOS, mais demande <b>toujours</b> une confirmation, avec ou sans <code>/V</code> : « Confirmer le redémarrage du système (O/N) ? » (« Confirm system reboot (Y/N)? » avec <code>SET LANGUAGE=EN</code>). Seule la touche O (ou Y) redémarre ; toute autre réponse (N, Échap, Entrée...) affiche « Redémarrage annulé. » et rend l'invite avec ERRORLEVEL 1. La réponse est une touche du clavier de la session, ou du terminal sur la console série et par SSH ; elle n'est jamais lue dans une entrée redirigée (<code>ECHO O | REBOOT</code> pose quand même la question).
<ul>
	<li>Après l'accord, le chemin de <code>SHUTDOWN /R</code> et de l'objet Arrêt du bureau : « Écriture des fichiers sur les disques... » (<code>DosShutdown(0)</code> écrit les fichiers ouverts, <code>KrnDiskCtl 8</code> vide les tampons de tous les volumes), puis <code>KrnDiskCtl 9</code> (vidage encore, fin de la sortie série, impulsion de remise à zéro du contrôleur du clavier, commande FEh, et en dernier recours remise à zéro du processeur). Aucun ajout au noyau.</li>
	<li><b>À chaud</b> (par défaut) et <b>à froid</b> (<code>/C</code>) : comme 4DOS, CMD.EXE écrit le drapeau de redémarrage du BIOS (mot de 0040h:0072h) avant la remise à zéro : 1234h à chaud, le BIOS saute le test de la mémoire ; 0 à froid, le BIOS refait tout son autotest. Sous QEMU, les deux donnent une remise à zéro complète de la machine (SeaBIOS repart, puis le CD).</li>
	<li><code>/V</code> (confirmation) est accepté, pour les fichiers de commandes de 4DOS ; les options peuvent être collées (<code>/C/V</code>).</li>
	<li><code>/M</code> (4DOS 7.96 : désactiver la surveillance) : OS2-Zero n'a pas de surveillance matérielle (chien de garde) à arrêter avant de redémarrer ; l'option est acceptée et sans effet (« /M : aucune surveillance à désactiver. »).</li>
	<li><code>/S</code> (4DOS 7.96 : suspendre l'alimentation) : OS2-Zero n'a pas de mise en veille (ni APM ni état ACPI S3, voir <a href="#commande-power--gestion-de-lalimentation-powerpas">POWER</a>) : message, ERRORLEVEL 1, rien n'est redémarré ; <code>SHUTDOWN /S</code> ou <code>POWER ADV:OFF</code> éteignent l'ordinateur.</li>
	<li>Une autre option donne « REBOOT : paramètre invalide » et ERRORLEVEL 1.</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : REBOOT refusé, REBOOT /S, puis REBOOT /C qui attend la réponse dans une fenêtre OS/2" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CMD_REBOOT.png" />

<i>Fenêtre OS/2 : <code>REBOOT</code> refusé par N (ERRORLEVEL 1), <code>REBOOT /S</code> (pas de mise en veille), puis <code>REBOOT /C</code> qui attend la réponse ; O a ensuite redémarré l'ordinateur.</i>

<img width="720" height="400" alt="OS2-Zero : l'écran 0,7 s après avoir répondu O à REBOOT en plein écran : SeaBIOS, OS2LDR puis le noyau" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CMD_REBOOTBIOS.png" />

<i>0,7 s après la réponse O à <code>REBOOT</code> en plein écran : le BIOS (SeaBIOS) est reparti, puis OS2LDR et le noyau ; le bureau revient ensuite.</i>

### PUSHD, POPD et DIRS : pile des répertoires (demandes 309 et 310)

<code>PUSHD</code> sauvegarde dans la pile l'unité de disque et le répertoire courants, pour y revenir ensuite avec <code>POPD</code>. Avec un chemin, PUSHD change aussi d'unité et de répertoire (<code>PUSHD D:\TRAVAIL</code>, <code>PUSHD ..</code> ; <code>PUSHD D:</code> va au répertoire courant de D:) — contrairement à CD, qui ne change pas d'unité. Un chemin introuvable donne un message (« PUSHD : Z:\RIEN : ... ») et ERRORLEVEL 1, et rien n'est empilé.

<code>POPD</code> retourne à l'unité et au répertoire du sommet de la pile et l'en retire. Pile vide : « POPD : la pile des répertoires est vide. » et ERRORLEVEL 1, comme 4DOS ; un répertoire sauvegardé qui n'existe plus donne un message (ERRORLEVEL 1) et est retiré. <code>POPD *</code> vide complètement la pile sans changer de répertoire. <code>DIRS</code> (de 4DOS aussi) affiche la pile, le prochain répertoire de POPD en premier.

La pile est propre à l'interpréteur (un CMD.EXE lancé depuis un autre a la sienne, comme 4DOS) et garde 32 répertoires (« PUSHD : la pile des répertoires est pleine (32). » au-delà) ; SETLOCAL et ENDLOCAL n'y touchent pas.

<img width="640" height="480" alt="OS2-Zero : PUSHD, DIRS et POPD dans une fenêtre OS/2, avec changement d'unité C: et D:" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CMD_PUSHD.png" />

<i>Fenêtre OS/2 : trois PUSHD (de C:\ à D:\, puis D:\TRAVAIL, puis C:\MATH), DIRS, puis quatre POPD : le dernier trouve la pile vide.</i>

### FREE : espace des disques (demande 311)

<code>FREE</code> affiche, pour chaque unité nommée (l'unité courante sans paramètre ; <code>FREE C: D: E:</code>), comme 4DOS : le nom du volume et son numéro de série, puis l'espace disque total, l'espace disque utilisé et l'espace libre, en octets, avec des séparateurs de milliers (une espace en français, une virgule avec <code>SET LANGUAGE=EN</code> : « 4,194,304 bytes total disk space »). Les octets sont calculés en base 1000 : un disque de plus de 2 Go (au-delà d'un entier de 32 bits) s'affiche juste (essayé avec un disque FAT32 de 3 Go : les mêmes nombres que <code>mdir</code> de mtools sous Linux).

Une lettre sans unité donne « FREE : l'unité X: n'existe pas. », une unité pas prête (lecteur A: sans disquette, CD sans disque) « FREE : l'unité A: n'est pas prête. », avec ERRORLEVEL 1 ; les autres unités de la ligne sont quand même affichées. Les nombres viennent de <code>GetDiskFreeSpaceA</code> du noyau, qui dit si l'unité est prête ; <code>DosQueryFSInfo</code> sert au nom et au numéro de série. Sur le CD en direct, C: est l'unité du CD que le noyau tient en mémoire : son espace libre suit la mémoire libre du noyau.

<b>Corrigé (DIR et LABEL sur une unité pas prête).</b> <code>DosQueryFSInfo</code> de DOSCALLS rend maintenant <code>ERROR_NOT_READY</code> (21) pour une unité présente mais pas prête au lieu de « réussi » avec des valeurs au hasard (voir [DOSCALLS.DLL](Bibliothèques-du-système#bibliothèque-doscallsdll)). <code>DIR A:</code> sans disquette affiche « SYS0021: L'unité A: n'est pas prête. » avec ERRORLEVEL 1, au lieu d'un nom de volume vide, de 0 fichier et de « -1 octet(s) de libre » ; <code>LABEL A:</code> affiche « SYS0021: L'unité n'est pas prête (lecteur sans disque ?). » au lieu de « Le nom de volume de l'unité A: est C:\ » suivi de la question du nouveau nom. FREE garde son second essai par <code>GetDiskFreeSpaceA</code> comme garde.

<img width="640" height="480" alt="OS2-Zero : FREE et FREE D: E: A: dans une fenêtre OS/2, avec un disque FAT32 de 3 Go" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CMD_FREE.png" />

<i>Fenêtre OS/2, disque dur FAT32 de 3 Go en D: (un fichier de 150 Mo) et disque virtuel en E: : <code>FREE</code>, puis <code>FREE D: E: A:</code> (A: sans disquette : pas prête, ERRORLEVEL 1).</i>

<b>Essais (QEMU).</b> Console série : PUSHD et POPD sur plusieurs niveaux avec changement d'unité (C:, D:\, D:\SUB, C:\MATH), DIRS, <code>PUSHD Z:\RIEN</code> (message, code 1), <code>PUSHD D:</code>, <code>POPD *</code>, POPD sur pile vide (code 1) ; FREE, <code>FREE C: D:</code>, <code>FREE C: A: D:</code>, <code>FREE Q: D:</code>, <code>FREE X</code>, <code>FREE 12</code> ; <code>HISTORY EDIT</code> (EDIT dans le terminal, Échap rend l'invite, HISTEDIT.TMP supprimé ; une modification puis Échap pose la question d'enregistrement) ; <code>REBOOT</code> refusé par N, par Échap et par Entrée, <code>REBOOT /S</code>, <code>REBOOT /X</code>, <code>REBOOT /C/M</code>, <code>ECHO O | REBOOT</code> (la question est posée), puis <code>REBOOT</code> accepté : le noyau redémarre et le bureau revient. Fenêtre OS/2 : PUSHD, DIRS, POPD, FREE, <code>HISTORY EDIT</code> puis Échap, <code>REBOOT</code> refusé, <code>REBOOT /S</code>, <code>REBOOT /C</code> accepté (redémarrage complet, retour au bureau), <code>VIEW CMDREF PUSHD</code>. Plein écran : <code>HISTORY EDIT</code> (ligne ajoutée, Échap, Non), <code>REBOOT</code> accepté (SeaBIOS repart 0,7 s après). SSH (SSHSRV, client paramiko 80 × 25) : PUSHD, DIRS, POPD, <code>FREE C: D: A:</code>, <code>REBOOT</code> refusé, <code>REBOOT /S</code>, <code>HISTORY EDIT</code> (EDIT s'affiche dans le terminal). Avec <code>SET LANGUAGE=EN</code> : <code>CMD /C FREE E:</code>, <code>CMD /C REBOOT /S</code>. Toujours bons : CD, DIR, <code>ECHO x &gt; F</code>, <code>&gt;&gt;</code>, <code>TYPE F | FIND</code>, <code>2&gt;</code>, <code>ECHO a &amp; ECHO b</code>, <code>SET | FIND</code>, HISTORY, <code>HISTORY /?</code>, HELP (liste paginée, avec DIRS, FREE, POPD, PUSHD et REBOOT), <code>HELP REBOOT</code>.
