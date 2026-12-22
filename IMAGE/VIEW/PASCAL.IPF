.* Reference du langage Pascal d'OS2-Zero : source IPF de PASCAL.INF
.* Compile par TOOLS/IPFC.PAS (KERNEL/BUILD.sh) ; lu par VIEW (APPS/VIEW.PAS) :
.*   VIEW PASCAL            VIEW PASCAL WriteLn         VIEW PASCAL /INDEX
.* Ouvert par Pascal Developer (PASDEV.EXE), menu Aide : Index, Sommaire,
.* Aide sur le mot (Ctrl+F1), Mots reserves.
.* Accents ecrits en symboles IPF (&ea. = e aigu, &eg. = e grave...).
:userdoc.
:title.R&ea.f&ea.rence du langage Pascal d'OS2-Zero
:h1 res=1000 id=I_BIENVENUE.Bienvenue
:i1.Bienvenue
:i1.Pascal d'OS2-Zero
:p.Ce livre est la r&ea.f&ea.rence du langage :hp2.Pascal d'OS2-Zero:ehp2. &colon. le langage compris par le compilateur :hp2.OS2PC:ehp2. (OS/2 Pascal Compiler) et l'environnement :hp2.Pascal Developer:ehp2. du dossier Developer Kit.
:p.OS2-Zero est enti&eg.rement &ea.crit en Pascal et compil&ea. par OS2PC &colon. le noyau, les DLL du syst&eg.me (DOSCALLS, PMWIN, PMGPI...), le bureau, les commandes, les applications et les jeux. Ce que vous lisez ici est donc l'outil avec lequel tout le syst&eg.me a &ea.t&ea. construit.
:p.:hp7.Comment lire ce livre:ehp7.
:ul compact.
:li.:link reftype=hd refid=I__CRIRE_UN_PROGRAMME_POUR_OS2_Z.&Ea.crire un programme pour OS2-Zero:elink. &colon. premiers pas, structure d'un programme, compilation, Pascal Developer.
:li.:link reftype=hd refid=W_MOTS_R_SERV_S.Mots r&ea.serv&ea.s:elink. &colon. chaque mot r&ea.serv&ea. du langage, son r&oc.le et un exemple.
:li.:link reftype=hd refid=W_DIRECTIVES_DE_D_CLARATION.Directives de d&ea.claration:elink. &colon. Absolute, External, Forward, Assembler...
:li.:link reftype=hd refid=U_UNIT_S.Unit&ea.s:elink. &colon. System, Crt, Dos, Strings et les autres ; une page par proc&ea.dure et fonction.
:li.:link reftype=hd refid=T_TYPES_DE_DONN_ES.Types de donn&ea.es:elink. &colon. tailles et bornes exactes sous OS2-Zero.
:li.:link reftype=hd refid=C_CONSTANTES_ET_VARIABLES_PR_D_F.Constantes et variables pr&ea.d&ea.finies:elink..
:li.:link reftype=hd refid=D_DIRECTIVES_DE_COMPILATION.Directives de compilation:elink. &colon. {$R-}, {$I-}, {$MODE}, {$IFDEF}...
:li.:link reftype=hd refid=E_ERREURS.Erreurs:elink. &colon. erreurs d'ex&ea.cution, codes d'entr&ea.e-sortie, messages du compilateur.
:li.:link reftype=hd refid=A_APPELER_L_API_D_OS_2.Appeler l'API d'OS/2:elink. &colon. External, programme Presentation Manager minimal, listes des fonctions Dos, Win et Gpi.
:eul.
:p.:hp7.Trouver une page:ehp7.
:ul compact.
:li.:hp2.Index:ehp2. (Ctrl+I dans VIEW, ou menu Aide -> Index de Pascal Developer) &colon. tous les mots r&ea.serv&ea.s, unit&ea.s, proc&ea.dures, fonctions, types, constantes et directives, par ordre alphab&ea.tique.
:li.:hp2.Rechercher:ehp2. (Ctrl+S dans VIEW, menu Services) &colon. un mot dans tout le livre.
:li.Dans Pascal Developer, placez le curseur sur un mot du source et appuyez sur :hp2.Ctrl+F1:ehp2. &colon. la page de ce mot s'ouvre.
:li.En ligne de commande &colon. VIEW PASCAL WriteLn ouvre la page de WriteLn ; VIEW PASCAL /INDEX ouvre l'index.
:eul.
:p.:hp7.Conventions:ehp7.
:p.Dans les syntaxes, les crochets [ ] entourent une partie facultative, les points de suspension ... une r&ea.p&ea.tition. Les mots du langage s'&ea.crivent avec une majuscule (WriteLn, Begin) comme dans les sources d'OS2-Zero, mais Pascal ne distingue pas les majuscules des minuscules. Les exemples se compilent tels quels avec OS2PC (destination -COS2, la destination par d&ea.faut).
:h1 res=1001 id=I__CRIRE_UN_PROGRAMME_POUR_OS2_Z.&Ea.crire un programme pour OS2-Zero
:i1.&Ea.crire un programme pour OS2-Zero
:p.Un programme pour OS2-Zero est un :hp2.fichier source Pascal (.PAS):ehp2. compil&ea. par OS2PC en un ex&ea.cutable :hp2..EXE:ehp2. de 32 bits (format PE, li&ea. &ag. l'adresse 00400000h), qui tourne sous OS2-Zero.
:p.:hp7.Ce qu'il faut savoir d'abord:ehp7.
:ul compact.
:li.Un programme = :hp2.un seul fichier .PAS autonome:ehp2. &colon. il d&ea.clare lui-m&ec.me ses constantes et les fonctions de l'API d'OS/2 qu'il appelle (External). C'est la r&eg.gle de tout OS2-Zero.
:li.Le compilateur suit :hp2.Turbo Pascal 7:ehp2. (unit&ea.s System, Crt, Dos, Strings...) avec des apports de Free Pascal (Int64, AnsiString, Result, valeurs par d&ea.faut des param&eg.tres, tableaux dynamiques, exceptions en mode OBJFPC).
:li.:hp2.Integer fait 16 bits:ehp2. comme dans Turbo Pascal &colon. utilisez :hp2.LongInt:ehp2. pour les compteurs, les tailles et les param&eg.tres de l'API.
:li.Le contr&oc.le des bornes :hp2.{$R+} est actif par d&ea.faut:ehp2. &colon. un d&ea.bordement d'Integer ou un indice hors bornes arr&ec.te le programme (Runtime error 201). &Ea.crivez {$R-} pour le couper, comme le font les programmes d'OS2-Zero.
:li.Un programme :hp2.console:ehp2. (sans fen&ec.tre Presentation Manager) s'ex&ea.cute dans une fen&ec.tre OS/2 ; un programme :hp2.Presentation Manager:ehp2. importe PMWIN et cr&ea.e ses fen&ec.tres. Voir :link reftype=hd refid=I_PROGRAMME_CONSOLE_OU_PRESENTAT.Programme console ou Presentation Manager:elink..
:li.Les cha&ic.nes affich&ea.es utilisent la :hp2.page de codes 850:ehp2. &colon. &ea. s'&ea.crit #130 dans le source.
:eul.
:p.:hp7.Pages de cette partie:ehp7.
:p.:link reftype=hd refid=I_PREMIER_PROGRAMME.Premier programme:elink., :link reftype=hd refid=I_STRUCTURE_D_UN_PROGRAMME.Structure d'un programme:elink., :link reftype=hd refid=I_STRUCTURE_D_UNE_UNIT_.Structure d'une unit&ea.:elink., :link reftype=hd refid=I_BIBLIOTH_QUES__DLL_.Biblioth&eg.ques (DLL):elink., :link reftype=hd refid=I_COMPILER_AVEC_OS2PC.Compiler avec OS2PC:elink., :link reftype=hd refid=I_DESTINATIONS_DU_COMPILATEUR.Destinations du compilateur:elink., :link reftype=hd refid=I_PROGRAMME_CONSOLE_OU_PRESENTAT.Programme console ou Presentation Manager:elink., :link reftype=hd refid=I_PASCAL_DEVELOPER.Pascal Developer:elink., :link reftype=hd refid=I_PARTICULARIT_S_D_OS2PC.Particularit&ea.s d'OS2PC:elink., :link reftype=hd refid=I_MODES_TP__OBJFPC_ET_DELPHI.Modes TP, OBJFPC et DELPHI:elink., :link reftype=hd refid=I__L_MENTS_DU_LANGAGE.&Ea.l&ea.ments du langage:elink..
:h2 res=1002 id=I_PREMIER_PROGRAMME.Premier programme
:i1.Premier programme
:i1.Bonjour
:p.Le plus petit programme &colon.
:xmp.
Program Bonjour;
Begin
  WriteLn('Bonjour, OS2-Zero !');
End.
:exmp.
:p.:hp7.Avec Pascal Developer:ehp7.
:ul compact.
:li.Ouvrez :hp2.Developer Kit:ehp2. sur le bureau, puis :hp2.Pascal Developer:ehp2..
:li.Fichier -> Nouveau, tapez le programme, Fichier -> Enregistrer sous (par exemple C&colon.\BONJOUR.PAS ; le CD-ROM &ea.tant en lecture seule, enregistrez sur C&colon. ou D&colon.).
:li.Compiler -> Destination -> :hp2.OS/2 Console:ehp2., puis :hp2.F9:ehp2. (Compiler). Les messages du compilateur s'affichent dans la fen&ec.tre Messages ; un double clic sur une erreur am&eg.ne &ag. la ligne en cause.
:li.:hp2.Ctrl+F9:ehp2. (Ex&ea.cuter) &colon. le programme s'ex&ea.cute dans une fen&ec.tre OS/2.
:eul.
:p.:hp7.En ligne de commande:ehp7.
:p.Dans une fen&ec.tre OS/2 (CMD.EXE) &colon.
:xmp.
C&colon.\> OS2PC BONJOUR.PAS
C&colon.\> BONJOUR
Bonjour, OS2-Zero !
:exmp.
:p.:hp7.Un programme qui fait quelque chose:ehp7.
:xmp.
Program Table;
{$R-}
Var I, N &colon. LongInt;
Begin
  Write('Table de quel nombre ? ');
  ReadLn(N);
  For I &colon.= 1 To 10 Do
    WriteLn(I&colon.2, ' x ', N, ' = ', I * N);
End.
:exmp.
:p.Pour un programme avec une fen&ec.tre, des menus et la souris, voir :link reftype=hd refid=A_PROGRAMME_PRESENTATION_MANAGER.Programme Presentation Manager minimal:elink..
:h2 res=1003 id=I_STRUCTURE_D_UN_PROGRAMME.Structure d'un programme
:i1.Structure d'un programme
:p.Un programme Pascal se compose, dans l'ordre &colon.
:xmp.
Program Nom;                 { en-tete (facultatif) }
{$R-,S-,I-}                  { directives de compilation }
Uses Crt, Dos;               { unites utilisees (facultatif) }
Label ...;                   { etiquettes }
Const ...;                   { constantes }
Type ...;                    { types }
Var ...;                     { variables globales }
Procedure ...; Function ...; { sous-programmes }
Begin                        { programme principal }
  Instructions
End.                         { point final }
:exmp.
:p.Les sections Label, Const, Type, Var et les routines peuvent se r&ea.p&ea.ter et se m&ea.langer, &ag. condition qu'un identificateur soit d&ea.clar&ea. avant d'&ec.tre utilis&ea. (ou annonc&ea. par Forward).
:p.:hp7.Convention des sources d'OS2-Zero:ehp7.
:p.Les programmes d'OS2-Zero commencent par un en-t&ec.te de commentaire (@author, @created, @website, @abstract(Target&colon. OS2PC -COS2), @description) suivi d'un long commentaire qui explique le fonctionnement, puis Program Nom; et {$R-,S-,I-}. Le source est en ASCII ; les commentaires sont sans accents ; les accents des cha&ic.nes affich&ea.es s'&ea.crivent en page de codes 850 (#130 &ea., #138 &eg., #133 &ag., #135 &cc.).
:p.:hp7.Port&ea.e:ehp7.
:p.Un identificateur d&ea.clar&ea. dans une routine est local &ag. cette routine (et aux routines qu'elle contient). Les variables globales sont initialis&ea.es &ag. z&ea.ro ; les variables locales ne le sont pas.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=W_PROGRAM.Program:elink., :link reftype=hd refid=W_USES.Uses:elink., :link reftype=hd refid=W_CONST.Const:elink., :link reftype=hd refid=W_TYPE.Type:elink., :link reftype=hd refid=W_VAR.Var:elink., :link reftype=hd refid=W_PROCEDURE.Procedure:elink., :link reftype=hd refid=W_FUNCTION.Function:elink., :link reftype=hd refid=W_BEGIN.Begin:elink..
:h2 res=1004 id=I_STRUCTURE_D_UNE_UNIT_.Structure d'une unit&ea.
:i1.Structure d'une unit&ea.
:i1.Unit&ea. utilisateur
:p.Une unit&ea. regroupe des d&ea.clarations r&ea.utilisables &colon.
:xmp.
Unit Outils;
Interface
  Function Max(A, B &colon. LongInt) &colon. LongInt;
Implementation
  Function Max(A, B &colon. LongInt) &colon. LongInt;
  Begin
    If A > B Then Max &colon.= A Else Max &colon.= B;
  End;
End.
:exmp.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.OS2PC fournit les unit&ea.s pr&ea.d&ea.finies (System, Crt, Dos, Strings, Printer, Overlay, Objects, WinDos, Graph, Graph3, Turbo3, MSGraph, SANE, TRANSCEND &colon. voir :link reftype=hd refid=U_UNIT_S.Unit&ea.s:elink.), mais :hp2.un programme -COS2 ne peut pas utiliser une unit&ea. &ea.crite par vous:ehp2. &colon. Uses Outils est accept&ea., mais les identificateurs de l'unit&ea. restent &laquo. non d&ea.clar&ea.s &raquo. (erreur 3).
:p.C'est aussi la r&eg.gle de conception d'OS2-Zero &colon. :hp2.un programme = un seul fichier .PAS autonome:ehp2.. Pour partager du code entre plusieurs programmes, deux solutions &colon.
:ul compact.
:li.recopier les routines dans chaque programme (c'est ce que font les programmes d'OS2-Zero pour leurs d&ea.clarations de l'API) ;
:li.&ea.crire une :hp2.biblioth&eg.que DLL:ehp2. (Library) et l'appeler par External &colon. voir :link reftype=hd refid=I_BIBLIOTH_QUES__DLL_.Biblioth&eg.ques (DLL):elink..
:eul.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=W_UNIT.Unit:elink., :link reftype=hd refid=W_INTERFACE.Interface:elink., :link reftype=hd refid=W_IMPLEMENTATION.Implementation:elink., :link reftype=hd refid=W_USES.Uses:elink..
:h2 res=1005 id=I_BIBLIOTH_QUES__DLL_.Biblioth&eg.ques (DLL)
:i1.Biblioth&eg.ques (DLL)
:i1.DLL
:p.Une biblioth&eg.que &ag. liaison dynamique (DLL) commence par :hp2.Library:ehp2. au lieu de Program et liste ses routines publiques dans :hp2.Exports:ehp2.. OS2PC produit alors un fichier .DLL que les programmes appellent par :hp2.External:ehp2..
:p.:hp7.La DLL:ehp7.
:xmp.
Library Outils;
{$IMAGEBASE $00D80000}
Function Max(A, B &colon. LongInt) &colon. LongInt;
Begin
  If A > B Then Max &colon.= A Else Max &colon.= B;
End;
Function Min(A, B &colon. LongInt) &colon. LongInt;
Begin
  If A < B Then Min &colon.= A Else Min &colon.= B;
End;
Exports
  Max Name 'Max',
  Min Name 'Min';
Begin
End.
:exmp.
:p.Compilation &colon. OS2PC OUTILS.PAS OUTILS.DLL, puis copier OUTILS.DLL &ag. la racine de C&colon.\.
:p.:hp7.Le programme:ehp7.
:xmp.
Program Essai;
Function Max(A, B &colon. LongInt) &colon. LongInt; External 'OUTILS';
Begin
  WriteLn(Max(3, 8));
End.
:exmp.
:p.:hp7.R&eg.gles:ehp7.
:ul compact.
:li.Les param&eg.tres et le r&ea.sultat doivent &ec.tre des :hp2.valeurs de 32 bits:ehp2. (LongInt, pointeurs) ; passez les cha&ic.nes et les structures par leur adresse (LongInt(@X)).
:li.L'importation se fait :hp2.par nom:ehp2. (Name dans Exports) &colon. une importation par ordinal d'un programme PE &ea.choue (SYS0191).
:li.La base pr&ea.f&ea.r&ea.e ({$IMAGEBASE}) se choisit entre 00800000h et 00FFFFFFh ; &ag. d&ea.faut, le noyau reloge la DLL.
:li.Le code d'une DLL n'est jamais pr&ea.empt&ea. &colon. une longue boucle dans une DLL bloque le bureau.
:li.Si une fonction import&ea.e manque, le programme ne se charge pas &colon. &laquo. SYS1804 &colon. La fonction X de Y.DLL n'est pas disponible &raquo..
:eul.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=W_LIBRARY.Library:elink., :link reftype=hd refid=W_EXPORTS.Exports:elink., :link reftype=hd refid=W_EXTERNAL.External:elink., :link reftype=hd refid=D__IMAGEBASE.$IMAGEBASE:elink., :link reftype=hd refid=A_APPELER_L_API_D_OS_2.Appeler l'API d'OS/2:elink..
:h2 res=1006 id=I_COMPILER_AVEC_OS2PC.Compiler avec OS2PC
:i1.Compiler avec OS2PC
:i1.OS2PC
:i1.Options du compilateur
:p.OS2PC (OS/2 Pascal Compiler, C&colon.\OS2PC.EXE) compile un fichier source en ex&ea.cutable &colon.
:xmp.
OS2PC [options] source.PAS [sortie.EXE] [options]
:exmp.
:p.Sans nom de sortie, l'ex&ea.cutable prend le nom du source avec l'extension .EXE.
:p.:hp7.Options principales:ehp7.
:dl tsize=22 break=fit.
:dt.-Q
:dd.compilation silencieuse (seules les erreurs s'affichent)
:dt.-v
:dd.mode verbeux &colon. banni&eg.re et statistiques (lignes, taille du code et des donn&ea.es, importations)
:dt.-w
:dd.afficher les avertissements (dont les identificateurs inutilis&ea.s)
:dt.-D<sym>[;<sym>]
:dd.d&ea.finir des symboles pour {$IFDEF} (ex. -DDEBUG;TEST)
:dt.-$<sw>
:dd.directive de compilation (ex. -$R-)
:dt.-asm
:dd.&ea.crire aussi le code assembleur produit (fichier .ASM)
:dt.-obj
:dd.produire seulement un fichier objet .OBJ (COFF)
:dt.-tp1 ... -tp8
:dd.version de Turbo Pascal suivie (-tp7 par d&ea.faut)
:dt.--quickpascal
:dd.mode QuickPascal (unit&ea. MSGraph)
:dt.--applepascal, --sane
:dd.mode Apple Pascal (unit&ea.s SANE et TRANSCEND)
:dt.-h
:dd.aide de toutes les options
:edl.
:p.:hp7.Destinations OS/2:ehp7.
:dl tsize=22 break=fit.
:dt.-COS2
:dd.programme OS2-Zero 32 bits (par d&ea.faut)
:dt.-COS2LX
:dd.ex&ea.cutable LX pour un OS/2 d'origine (Warp 3, Warp 4, ArcaOS) et OS2-Zero
:dt.-COS2KRNL
:dd.noyau OS2KRNL (mode prot&ea.g&ea.)
:dt.-COS2LDR
:dd.chargeur OS2LDR (mode r&ea.el, 2000&colon.0000)
:dt.-COS2BOOT
:dd.secteur d'amorce El Torito (07C0&colon.0000)
:dt.-CD
:dd.programme DOS 16 bits (ex&ea.cut&ea. dans la machine virtuelle DOS d'OS2-Zero)
:edl.
:p.OS2PC sait aussi produire pour d'autres plates-formes (-CW32, -CZ80, -C6502...) &colon. ces destinations viennent de TPCW32 et ne concernent pas OS2-Zero.
:p.:hp7.Messages:ehp7.
:p.Une erreur arr&ec.te la compilation &colon. &laquo. OS2PC&colon. FATAL&colon. ligne N &colon. message &raquo.. Voir :link reftype=hd refid=E_MESSAGES_DU_COMPILATEUR.Messages du compilateur:elink..
:p.:hp7.Exemples:ehp7.
:xmp.
OS2PC BONJOUR.PAS
OS2PC -Q -w JEU.PAS C&colon.\JEU.EXE
OS2PC -COS2LX OUTIL.PAS OUTIL.EXE
OS2PC -DDEBUG PROG.PAS
:exmp.
:h2 res=1007 id=I_DESTINATIONS_DU_COMPILATEUR.Destinations du compilateur
:i1.Destinations du compilateur
:i1.-COS2
:i1.-COS2LX
:i1.-CD
:dl tsize=22 break=fit.
:dt.-COS2 (par d&ea.faut)
:dd.ex&ea.cutable PE de 32 bits pour OS2-Zero. Il importe ses fonctions des DLL d'OS2-Zero (DOSCALLS.DLL pour le runtime, PMWIN et PMGPI s'il les d&ea.clare). Symbole OS2PC d&ea.fini.
:dt.-COS2LX
:dd.ex&ea.cutable :hp2.LX:ehp2. (format d'OS/2 2.x et Warp) qui n'importe que DOSCALLS.DLL, par ordinal, avec une couche d'ex&ea.cution (LXRT) qui ram&eg.ne les fonctions du runtime aux Dos* &colon. le programme tourne aussi sur un OS/2 d'origine. R&ea.serv&ea. aux programmes console qui n'appellent que l'API Dos* (exemple &colon. APPS/PYTHON3.PAS). Symbole OS2LX d&ea.fini.
:dt.-CD
:dd.programme MS-DOS 16 bits (.EXE r&ea.el) &colon. OS2-Zero l'ex&ea.cute dans sa machine virtuelle DOS (mode V86). Int 21h et le BIOS y sont disponibles.
:dt.-COS2KRNL, -COS2LDR, -COS2BOOT
:dd.noyau, chargeur et secteur d'amorce d'OS2-Zero (construction du syst&eg.me).
:edl.
:p.Dans Pascal Developer, le menu :hp2.Compiler -> Destination:ehp2. choisit entre :hp2.OS/2 Presentation Manager:ehp2. et :hp2.OS/2 Console:ehp2. &colon. les deux produisent un programme -COS2 ; la destination d&ea.finit le symbole OS2PM ou OS2CONSOLE et r&eg.gle la fa&cc.on dont Ctrl+F9 lance le programme.
:h2 res=1008 id=I_PROGRAMME_CONSOLE_OU_PRESENTAT.Programme console ou Presentation Manager
:i1.Programme console ou Presentation Manager
:i1.Console
:i1.Presentation Manager
:p.Un programme -COS2 est l'un ou l'autre selon ce qu'il importe &colon.
:dl tsize=22 break=fit.
:dt.Programme console
:dd.n'appelle pas PMWIN. Write, Read, Crt (ClrScr, GotoXY, couleurs, ReadKey) s'emploient comme sous DOS. Lanc&ea. du bureau, il s'ouvre dans une :hp2.fen&ec.tre OS/2:ehp2. (ou en plein &ea.cran) ; lanc&ea. d'une fen&ec.tre OS/2, il s'y ex&ea.cute.
:dt.Programme Presentation Manager
:dd.importe PMWIN (et PMGPI) &colon. il cr&ea.e sa fen&ec.tre (WinCreateStdWindow), traite les messages (WM_PAINT, WM_COMMAND, WM_CHAR...) et dessine avec GPI. Il n'a pas de console &colon. Write n'affiche rien.
:edl.
:p.Le bureau (PMSHELL) et Pascal Developer reconnaissent un programme Presentation Manager &ag. l'importation de PMWIN, PMGPI ou PMMERGE dans son ex&ea.cutable.
:p.:hp7.R&eg.gles d'un programme Presentation Manager:ehp7.
:ul compact.
:li.Les programmes PM ne sont :hp2.pas pr&ea.empt&ea.s:ehp2. entre eux &colon. une longue boucle bloque le bureau. D&ea.coupez le travail (minuterie WM_TIMER, fil DosCreateThread, DosSleep).
:li.Police de 8 x 16 points ; l'&ea.cran de base fait 640 x 480 en 16 couleurs &colon. la fen&ec.tre principale doit y tenir.
:li.Apparence d'OS/2 Warp 3 &colon. menus Fichier, &Ea.dition..., Aide, avec mn&ea.moniques (~), bo&ic.tes de dialogue grises.
:li.Un dessin lourd se fait dans une image en m&ea.moire recopi&ea.e par GpiDrawBits.
:eul.
:p.Voir :link reftype=hd refid=A_PROGRAMME_PRESENTATION_MANAGER.Programme Presentation Manager minimal:elink..
:h2 res=1009 id=I_PASCAL_DEVELOPER.Pascal Developer
:i1.Pascal Developer
:i1.PASDEV
:i1.Ctrl+F1
:p.:hp2.Pascal Developer:ehp2. (PASDEV.EXE, dossier Developer Kit) est l'environnement de d&ea.veloppement int&ea.gr&ea. d'OS2-Zero &colon. &ea.diteur de sources &ag. fen&ec.tres multiples avec coloration syntaxique, compilation par OS2PC, ex&ea.cution, et cette aide.
:p.:hp7.Menus:ehp7.
:dl tsize=22 break=fit.
:dt.Fichier
:dd.Nouveau, Ouvrir (F3), Enregistrer (F2), Enregistrer sous, Enregistrer tout, Fermer (Alt+F3), Quitter (Alt+X)
:dt.&Ea.dition
:dd.Couper (Maj+Suppr, Ctrl+X), Copier (Ctrl+Inser, Ctrl+C), Coller (Maj+Inser, Ctrl+V), Effacer (Ctrl+Suppr), Tout s&ea.lectionner (Ctrl+A)
:dt.Recherche
:dd.Rechercher (Ctrl+F), Occurrence suivante (Ctrl+L), Aller &ag. la ligne (Ctrl+G), Ouvrir le fichier au curseur (Ctrl+Entr&ea.e)
:dt.Ex&ea.cuter
:dd.Ex&ea.cuter (Ctrl+F9), Param&eg.tres
:dt.Compiler
:dd.Compiler (F9), Information, Destination (OS/2 Presentation Manager ou OS/2 Console)
:dt.Fen&ec.tre
:dd.Mosa&ie.que, Cascade, Suivante (F6), Messages, Fermer tout, liste des fen&ec.tres
:dt.Aide
:dd.:hp2.Index:ehp2. (ce livre, sur l'index), :hp2.Sommaire:ehp2., :hp2.Aide sur le mot:ehp2. (Ctrl+F1 &colon. la page du mot sous le curseur), :hp2.Mots r&ea.serv&ea.s:ehp2., Touches (F1), &Ag. propos
:edl.
:p.:hp7.Autres touches:ehp7.
:p.Ins &colon. insertion ou refrappe ; Maj+fl&eg.ches &colon. s&ea.lection ; Ctrl+Y &colon. supprimer la ligne ; Ctrl+fl&eg.ches &colon. mot par mot ; Ctrl+Origine / Ctrl+Fin &colon. d&ea.but et fin du fichier ; Maj+F10 ou bouton 2 de la souris &colon. menu contextuel.
:p.:hp7.Compilation:ehp7.
:p.F9 lance OS2PC sur le source de la fen&ec.tre active ; les messages s'affichent dans la fen&ec.tre Messages (double clic ou Entr&ea.e &colon. la ligne en cause). Le .EXE est &ea.crit &ag. c&oc.t&ea. du source, ou dans le r&ea.pertoire de travail si le source est sur le CD-ROM.
:h2 res=1010 id=I_PARTICULARIT_S_D_OS2PC.Particularit&ea.s d'OS2PC
:i1.Particularit&ea.s d'OS2PC
:i1.Pi&eg.ges
:i1.Limites
:p.Ce qu'il faut savoir pour ne pas &ec.tre surpris (tout a &ea.t&ea. v&ea.rifi&ea. sous OS2-Zero) &colon.
:p.:hp7.Types et calculs:ehp7.
:ul compact.
:li.:hp2.Integer = 16 bits:ehp2. (32 bits en {$MODE OBJFPC} ou DELPHI). Pr&ea.f&ea.rez LongInt.
:li.:hp2.{$R+} est actif par d&ea.faut:ehp2. &colon. d&ea.bordement d'Integer, de Byte ou indice hors bornes -> Runtime error 201. Les programmes d'OS2-Zero commencent par {$R-,S-,I-}.
:li.:hp2.Real = Double:ehp2. (8 octets), pas le Real de 6 octets de Turbo Pascal.
:li.Les exceptions du coprocesseur (division par z&ea.ro, d&ea.bordement, op&ea.ration invalide) :hp2.ne sont pas masqu&ea.es:ehp2. &colon. 1.0 / 0.0 arr&ec.te le programme. Prot&ea.gez les conversions &colon. If Abs(R) < 2.0E9 Then L &colon.= Round(R).
:li.Round arrondit au pair &colon. Round(2.5) = 2, Round(3.5) = 4.
:li.Les enregistrements ne sont pas align&ea.s ; un ensemble fait 32 octets ; un &ea.num&ea.r&ea. 4 octets.
:eul.
:p.:hp7.Cha&ic.nes:ehp7.
:ul compact.
:li.:hp2.Toute String occupe 256 octets:ehp2., m&ec.me String[10].
:li.Une constante cha&ic.ne de plus de 255 caract&eg.res n'est pas signal&ea.e mais ab&ic.me les donn&ea.es &colon. d&ea.coupez.
:li.Une fonction qui rend une String doit affecter son r&ea.sultat &ag. la fin (les cha&ic.nes temporaires sont r&ea.utilis&ea.es).
:li.{$H+} ne fait pas de String une AnsiString (String reste la cha&ic.ne courte) &colon. d&ea.clarez AnsiString pour une cha&ic.ne de plus de 255 caract&eg.res.
:eul.
:p.:hp7.Identificateurs:ehp7.
:ul compact.
:li.Dans son propre corps, le nom d'une fonction lu dans une expression est un :hp2.appel r&ea.cursif:ehp2. (m&ec.me sans param&eg.tres) &colon. utilisez une variable locale ou Result.
:li.Constantes, variables et proc&ea.dures partagent les m&ec.mes noms sans distinction de majuscules &colon. une variable Mono ou Red serait lue comme la constante de Crt.
:li.Un identificateur non d&ea.clar&ea. arr&ec.te la compilation avec la liste NOM(ligne) (erreur 3).
:eul.
:p.:hp7.Ce qui n'est pas pris en charge:ehp7.
:ul compact.
:li.Les :hp2.m&ea.thodes d'objets et de classes:ehp2. (Procedure TObj.Methode) &colon. utilisez des Record et des proc&ea.dures.
:li.La :hp2.surcharge:ehp2. (Overload) &colon. deux routines ne peuvent pas avoir le m&ec.me nom.
:li.Les :hp2.unit&ea.s &ea.crites par l'utilisateur:ehp2. &colon. un programme = un fichier.
:li.L'unit&ea. :hp2.Graph:ehp2. (et Graph3, MSGraph) &colon. compile, mais s'arr&ec.te sous OS2-Zero (SYS1804) ; dessinez avec GPI.
:li.Les variables Input et Output (sauf comme premier param&eg.tre de Write/Read), Lst (unit&ea. Printer), ExitCode, ExitProc, les types TextRec, FileRec, TObject, PString, TSearchRec, la fonction IntToStr (utilisez Str).
:li.La forme On E &colon. Classe Do des exceptions.
:li.Exit(Valeur) &colon. accept&ea., mais la valeur n'est pas rendue (la fonction rend 0) ; affectez le r&ea.sultat puis Exit.
:li.Passer une routine en param&eg.tre d'un type proc&ea.dural (Table(MaFonction)) &colon. Runtime error 216 &ag. l'ex&ea.cution ; une variable proc&ea.durale fonctionne.
:li.Les unit&ea.s Objects (NewStr) et SANE &colon. accept&ea.es, mais non fonctionnelles.
:eul.
:p.:hp7.M&ea.moire:ehp7.
:ul compact.
:li.M&ea.moire plate de 32 bits &colon. Seg = 0, Ptr(S, O) = O, Mem[S&colon.O] adresse O.
:li.MemAvail et MaxAvail rendent des valeurs fixes (16 Mo et 1 Mo) &colon. ne vous y fiez pas.
:li.{$M} fixe la pile (1 Mo au moins).
:eul.
:h2 res=1011 id=I_MODES_TP__OBJFPC_ET_DELPHI.Modes TP, OBJFPC et DELPHI
:i1.Modes TP, OBJFPC et DELPHI
:i1.OBJFPC
:i1.DELPHI
:p.La directive :hp2.{$MODE}:ehp2. change le dialecte &colon.
:dl tsize=22 break=fit.
:dt.(par d&ea.faut)
:dd.Turbo Pascal 7 &colon. Integer = 16 bits, String = cha&ic.ne courte, @P donne l'adresse de la routine P.
:dt.{$MODE OBJFPC}
:dd.Free Pascal objet &colon. Integer = 32 bits ; Try, Except, Finally, Raise deviennent des mots r&ea.serv&ea.s ; commentaires { } imbriqu&ea.s. {$H+} est accept&ea., mais String reste la cha&ic.ne courte &colon. d&ea.clarez AnsiString pour les cha&ic.nes longues.
:dt.{$MODE DELPHI}
:dd.comme OBJFPC pour Integer et les exceptions.
:dt.{$MODE FPC}
:dd.commentaires imbriqu&ea.s.
:dt.{$MODE TP}
:dd.Turbo Pascal.
:edl.
:p.:hp2.{$MODESWITCH EXCEPTIONS}:ehp2. active seulement les exceptions ; :hp2.{$MODESWITCH CLASS}:ehp2. fait lire Class comme Object.
:p.Les portages de Free Pascal livr&ea.s avec OS2-Zero (ex. APPS/AGENTIA.PAS) sont en {$MODE OBJFPC}.
:p.:hp7.Exemple:ehp7.
:xmp.
{$MODE OBJFPC}
Var S &colon. AnsiString; { chaine longue }
    I &colon. Integer;    { 32 bits }
Begin
  I &colon.= 100000;
  S &colon.= 'x';
  Try
    If I > 50000 Then Raise Pointer(I);
  Except
    WriteLn('exception ', LongInt(ExceptObject));
  End;
End.
:exmp.
:h1 res=1012 id=I__L_MENTS_DU_LANGAGE.&Ea.l&ea.ments du langage
:i1.&Ea.l&ea.ments du langage
:p.Les &ea.l&ea.ments du langage Pascal d'OS2-Zero &colon.
:ul compact.
:li.:link reftype=hd refid=L_IDENTIFICATEURS_ET_LITT_RAUX.Identificateurs et litt&ea.raux:elink.
:li.:link reftype=hd refid=L_OP_RATEURS.Op&ea.rateurs:elink.
:li.:link reftype=hd refid=L_INSTRUCTIONS.Instructions:elink.
:li.:link reftype=hd refid=L_PROC_DURES_ET_FONCTIONS.Proc&ea.dures et fonctions:elink.
:li.:link reftype=hd refid=L_CONSTANTES_TYP_ES.Constantes typ&ea.es:elink.
:li.:link reftype=hd refid=L_EXCEPTIONS.Exceptions:elink.
:eul.
:p.Les mots du langage ont chacun leur page &colon. voir :link reftype=hd refid=W_MOTS_R_SERV_S.Mots r&ea.serv&ea.s:elink. et :link reftype=hd refid=W_DIRECTIVES_DE_D_CLARATION.Directives de d&ea.claration:elink..
:h2 res=1013 id=L_IDENTIFICATEURS_ET_LITT_RAUX.Identificateurs et litt&ea.raux
:i1.Identificateurs et litt&ea.raux
:i1.Commentaires
:i1.Litt&ea.raux
:i1.Hexad&ea.cimal
:p.:hp7.Identificateurs:ehp7.
:p.Un identificateur commence par une lettre ou _ et continue par des lettres, des chiffres ou _ (pas d'accents). Majuscules et minuscules sont &ea.quivalentes &colon. WriteLn = WRITELN = writeln.
:p.:hp7.Nombres:ehp7.
:dl tsize=22 break=fit.
:dt.123, -45
:dd.entiers d&ea.cimaux
:dt.$FF, $0040
:dd.entiers hexad&ea.cimaux
:dt.3.14, 1.5E-3, 2E10
:dd.r&ea.els (le point d&ea.cimal ; au moins un chiffre de chaque c&oc.t&ea.)
:edl.
:p.:hp7.Caract&eg.res et cha&ic.nes:ehp7.
:dl tsize=22 break=fit.
:dt.'A', 'Bonjour'
:dd.entre apostrophes ; une apostrophe se double &colon. 'l''eau'
:dt.#65, #$41
:dd.caract&eg.re par son code
:dt.^M, ^G
:dd.caract&eg.re de contr&oc.le (Ctrl+M = #13)
:dt.'Ligne 1'#13#10'Ligne 2'
:dd.concat&ea.nation directe de morceaux
:edl.
:p.:hp7.Commentaires:ehp7.
:p.{ commentaire }, (* commentaire *) et // jusqu'&ag. la fin de la ligne. Un commentaire qui commence par $ est une directive de compilation &colon. {$R-}.
:h2 res=1014 id=L_OP_RATEURS.Op&ea.rateurs
:i1.Op&ea.rateurs
:i1.Priorit&ea. des op&ea.rateurs
:p.Par ordre de priorit&ea. d&ea.croissante &colon.
:dl tsize=22 break=fit.
:dt.@, Not
:dd.adresse, n&ea.gation
:dt.*, /, Div, Mod, And, Shl, Shr
:dd.op&ea.rateurs multiplicatifs
:dt.+, -, Or, Xor
:dd.op&ea.rateurs additifs
:dt.=, <>, <, >, <=, >=, In
:dd.comparaisons (priorit&ea. la plus faible)
:edl.
:p.:hp7.Remarques:ehp7.
:ul compact.
:li.:hp2./:ehp2. rend toujours un r&ea.el ; :hp2.Div:ehp2. et :hp2.Mod:ehp2. sont les divisions enti&eg.res.
:li.And et Or sont :hp2.plus prioritaires:ehp2. que les comparaisons &colon. &ea.crivez If (A > 0) And (B > 0).
:li.+ concat&eg.ne les cha&ic.nes ; sur les ensembles, + - * sont l'union, la diff&ea.rence et l'intersection.
:li.Les comparaisons de cha&ic.nes suivent l'ordre des codes de caract&eg.res ('Z' < 'a').
:li.Avec {$B-} (par d&ea.faut), And et Or s'arr&ec.tent d&eg.s que le r&ea.sultat est connu.
:eul.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=W_AND.And:elink., :link reftype=hd refid=W_OR.Or:elink., :link reftype=hd refid=W_NOT.Not:elink., :link reftype=hd refid=W_XOR.Xor:elink., :link reftype=hd refid=W_DIV.Div:elink., :link reftype=hd refid=W_MOD.Mod:elink., :link reftype=hd refid=W_SHL.Shl:elink., :link reftype=hd refid=W_SHR.Shr:elink., :link reftype=hd refid=W_IN.In:elink..
:h2 res=1015 id=L_INSTRUCTIONS.Instructions
:i1.Instructions
:dl tsize=22 break=fit.
:dt.Affectation
:dd.Variable &colon.= Expression;
:dt.Appel
:dd.Procedure(Param&eg.tres);
:dt.Bloc
:dd.Begin ... End
:dt.Choix
:dd.:link reftype=hd refid=W_IF.If:elink. ... Then ... Else, :link reftype=hd refid=W_CASE.Case:elink. ... Of
:dt.Boucles
:dd.:link reftype=hd refid=W_FOR.For:elink. ... To/DownTo ... Do, :link reftype=hd refid=W_WHILE.While:elink. ... Do, :link reftype=hd refid=W_REPEAT.Repeat:elink. ... Until
:dt.Sorties de boucle
:dd.:link reftype=hd refid=R_BREAK.Break:elink., :link reftype=hd refid=R_CONTINUE.Continue:elink.
:dt.Sortie de routine
:dd.:link reftype=hd refid=R_EXIT.Exit:elink. ; fin du programme &colon. :link reftype=hd refid=R_HALT.Halt:elink.
:dt.Saut
:dd.:link reftype=hd refid=W_GOTO.Goto:elink. (avec :link reftype=hd refid=W_LABEL.Label:elink.)
:dt.Port&ea.e d'enregistrement
:dd.:link reftype=hd refid=W_WITH.With:elink. ... Do
:dt.Exceptions
:dd.:link reftype=hd refid=W_TRY.Try:elink. ... Except / Finally ... End, :link reftype=hd refid=W_RAISE.Raise:elink.
:dt.Assembleur
:dd.:link reftype=hd refid=W_ASM.Asm:elink. ... End
:edl.
:p.Le point-virgule :hp2.s&ea.pare:ehp2. les instructions &colon. il n'en faut pas avant Else.
:h2 res=1016 id=L_PROC_DURES_ET_FONCTIONS.Proc&ea.dures et fonctions
:i1.Proc&ea.dures et fonctions
:i1.Param&eg.tres
:i1.R&ea.cursivit&ea.
:i1.Valeur par d&ea.faut
:p.:hp7.D&ea.claration:ehp7.
:xmp.
Procedure Nom(Parametres);
Function Nom(Parametres) &colon. TypeResultat;
:exmp.
:p.:hp7.Modes de passage des param&eg.tres:ehp7.
:dl tsize=22 break=fit.
:dt.(valeur)
:dd.la routine re&cc.oit une copie &colon. X &colon. LongInt
:dt.Var
:dd.par adresse, la routine modifie la variable de l'appelant &colon. Var X &colon. LongInt
:dt.Const
:dd.lecture seule (les gros types passent par adresse) &colon. Const S &colon. String
:dt.Out
:dd.sortie seule &colon. Out X &colon. LongInt
:dt.sans type
:dd.Var Tampon (n'importe quelle variable, comme pour Move, BlockRead)
:dt.tableau ouvert
:dd.Const A &colon. Array Of LongInt
:dt.valeur par d&ea.faut
:dd.Procedure P(N &colon. LongInt = 10);
:edl.
:p.:hp7.R&ea.sultat:ehp7.
:p.On affecte le nom de la fonction (Carre &colon.= X * X) ou Result. Exit(Valeur) est accept&ea. mais ne rend pas la valeur sous OS2PC &colon. affectez le r&ea.sultat, puis Exit.
:p.:hp7.Routines imbriqu&ea.es:ehp7.
:p.Une routine peut en contenir d'autres, qui voient ses param&eg.tres et ses variables locales.
:p.:hp7.R&ea.cursivit&ea.:ehp7.
:p.Une routine peut s'appeler elle-m&ec.me. Attention &colon. dans une fonction, son nom lu dans une expression est un appel.
:xmp.
Function Fact(N &colon. LongInt) &colon. LongInt;
Begin
  If N <= 1 Then Fact &colon.= 1 Else Fact &colon.= N * Fact(N - 1);
End;
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=W_PROCEDURE.Procedure:elink., :link reftype=hd refid=W_FUNCTION.Function:elink., :link reftype=hd refid=W_FORWARD.Forward:elink., :link reftype=hd refid=W_EXTERNAL.External:elink., :link reftype=hd refid=T_TYPES_PROC_DURAUX.Types proc&ea.duraux:elink., :link reftype=hd refid=A_PARAM_TRES_32_BITS_ET_ADRESSES.Param&eg.tres 32 bits et adresses:elink..
:h2 res=1017 id=L_EXCEPTIONS.Exceptions
:i1.Exceptions
:p.Les exceptions de Free Pascal sont disponibles en {$MODE OBJFPC}, {$MODE DELPHI} ou avec {$MODESWITCH EXCEPTIONS} &colon.
:xmp.
{$MODE OBJFPC}
Procedure Verifier(N &colon. LongInt);
Begin
  If N < 0 Then Raise Pointer(N);
End;
Begin
  Try
    Verifier(-5);
    WriteLn('pas affiche');
  Except
    WriteLn('erreur ', LongInt(ExceptObject));   { erreur -5 }
  End;
End.
:exmp.
:p.:hp7.Ce qu'il faut savoir:ehp7.
:ul compact.
:li.Raise prend une valeur de 32 bits (pointeur, ou entier transtyp&ea. en Pointer) ; il n'y a pas de classes d'exceptions (TObject, On E &colon. Exception Do ne sont pas pris en charge).
:li.Seules les exceptions de :hp2.Raise:ehp2. sont attrap&ea.es par Except. Une division par z&ea.ro, un acc&eg.s &ag. Nil, un d&ea.bordement du coprocesseur arr&ec.tent le programme avec une erreur d'ex&ea.cution (200, 216, 205...).
:li.Une exception non attrap&ea.e &colon. &laquo. Runtime error 217 &raquo..
:li.Finally s'ex&ea.cute toujours, puis l'exception continue.
:eul.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=W_TRY.Try:elink., :link reftype=hd refid=W_EXCEPT.Except:elink., :link reftype=hd refid=W_FINALLY.Finally:elink., :link reftype=hd refid=W_RAISE.Raise:elink., :link reftype=hd refid=R_EXCEPTOBJECT.ExceptObject:elink., :link reftype=hd refid=E_CODES_D_ERREUR_D_EX_CUTION.Codes d'erreur d'ex&ea.cution:elink..
:h2 res=1018 id=L_CONSTANTES_TYP_ES.Constantes typ&ea.es
:i1.Constantes typ&ea.es
:i1.Variable initialis&ea.e
:p.Une constante typ&ea.e se d&ea.clare dans une section Const avec un type et une valeur ; c'est en fait une :hp2.variable initialis&ea.e:ehp2. &colon.
:xmp.
Const
  Compteur &colon. LongInt = 0;
  Nom &colon. String[20] = 'OS2-Zero';
  Couleurs &colon. Array[0..2] Of Byte = (4, 2, 1);
  Origine &colon. Record X, Y &colon. LongInt; End = (X &colon. 10; Y &colon. 20);
:exmp.
:p.:hp7.Remarques:ehp7.
:ul compact.
:li.Sa valeur peut &ec.tre modifi&ea.e par le programme ; d&ea.clar&ea.e dans une routine, elle garde sa valeur d'un appel &ag. l'autre (comme une variable statique).
:li.Les tableaux de constantes servent aux tables du programme &colon. textes, palettes, images et sons sont &ea.crits ainsi dans les sources d'OS2-Zero (pas de fichiers inclus).
:li.Une constante cha&ic.ne fait au plus 255 caract&eg.res &colon. d&ea.coupez les longs textes en plusieurs constantes.
:eul.
:xmp.
Procedure Appel;
Const N &colon. LongInt = 0;
Begin
  Inc(N);
  WriteLn('appel numero ', N);
End;
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=W_CONST.Const:elink., :link reftype=hd refid=T_TABLEAUX.Tableaux:elink., :link reftype=hd refid=T_ENREGISTREMENTS.Enregistrements:elink..
:h1 res=1019 id=W_MOTS_R_SERV_S.Mots r&ea.serv&ea.s
:i1.Mots r&ea.serv&ea.s
:i1.R&ea.serv&ea.s (mots)
:p.Les :hp2.mots r&ea.serv&ea.s:ehp2. ont un sens fixe &colon. on ne peut pas les employer comme identificateurs (nom de variable, de type, de routine). OS2PC reconna&ic.t ceux de Turbo Pascal 7 ; Try, Except, Finally et Raise s'ajoutent en mode OBJFPC ou DELPHI, Class avec {$MODESWITCH CLASS}.
:p.Les :hp2.directives:ehp2. (Absolute, External, Forward, Name...) ne sont r&ea.serv&ea.es qu'&ag. leur place &colon. voir :link reftype=hd refid=W_DIRECTIVES_DE_D_CLARATION.Directives de d&ea.claration:elink..
:p.:hp7.Mots r&ea.serv&ea.s de Turbo Pascal:ehp7.
:p.:link reftype=hd refid=W_AND.And:elink., :link reftype=hd refid=W_ARRAY.Array:elink., :link reftype=hd refid=W_ASM.Asm:elink., :link reftype=hd refid=W_BEGIN.Begin:elink., :link reftype=hd refid=W_CASE.Case:elink., :link reftype=hd refid=W_CONST.Const:elink., :link reftype=hd refid=W_CONSTRUCTOR.Constructor:elink., :link reftype=hd refid=W_DESTRUCTOR.Destructor:elink., :link reftype=hd refid=W_DIV.Div:elink., :link reftype=hd refid=W_DO.Do:elink., :link reftype=hd refid=W_DOWNTO.DownTo:elink., :link reftype=hd refid=W_ELSE.Else:elink., :link reftype=hd refid=W_END.End:elink., :link reftype=hd refid=W_EXPORTS.Exports:elink., :link reftype=hd refid=W_FILE_MR.File (mot r&ea.serv&ea.):elink., :link reftype=hd refid=W_FOR.For:elink., :link reftype=hd refid=W_FUNCTION.Function:elink., :link reftype=hd refid=W_GOTO.Goto:elink., :link reftype=hd refid=W_IF.If:elink., :link reftype=hd refid=W_IMPLEMENTATION.Implementation:elink., :link reftype=hd refid=W_IN.In:elink., :link reftype=hd refid=W_INHERITED.Inherited:elink., :link reftype=hd refid=W_INLINE.Inline:elink., :link reftype=hd refid=W_INTERFACE.Interface:elink., :link reftype=hd refid=W_LABEL.Label:elink., :link reftype=hd refid=W_LIBRARY.Library:elink., :link reftype=hd refid=W_MOD.Mod:elink., :link reftype=hd refid=W_NIL.Nil:elink., :link reftype=hd refid=W_NOT.Not:elink., :link reftype=hd refid=W_OBJECT.Object:elink., :link reftype=hd refid=W_OF.Of:elink., :link reftype=hd refid=W_OR.Or:elink., :link reftype=hd refid=W_PACKED.Packed:elink., :link reftype=hd refid=W_PROCEDURE.Procedure:elink., :link reftype=hd refid=W_PROGRAM.Program:elink., :link reftype=hd refid=W_RECORD.Record:elink., :link reftype=hd refid=W_REPEAT.Repeat:elink., :link reftype=hd refid=W_SET.Set:elink., :link reftype=hd refid=W_SHL.Shl:elink., :link reftype=hd refid=W_SHR.Shr:elink., :link reftype=hd refid=W_STRING_MR.String (mot r&ea.serv&ea.):elink., :link reftype=hd refid=W_THEN.Then:elink., :link reftype=hd refid=W_TO.To:elink., :link reftype=hd refid=W_TYPE.Type:elink., :link reftype=hd refid=W_UNIT.Unit:elink., :link reftype=hd refid=W_UNTIL.Until:elink., :link reftype=hd refid=W_USES.Uses:elink., :link reftype=hd refid=W_VAR.Var:elink., :link reftype=hd refid=W_WHILE.While:elink., :link reftype=hd refid=W_WITH.With:elink., :link reftype=hd refid=W_XOR.Xor:elink..
:p.:hp7.Mots r&ea.serv&ea.s des modes OBJFPC et DELPHI:ehp7.
:p.:link reftype=hd refid=W_CLASS.Class:elink., :link reftype=hd refid=W_EXCEPT.Except:elink., :link reftype=hd refid=W_FINALLY.Finally:elink., :link reftype=hd refid=W_RAISE.Raise:elink., :link reftype=hd refid=W_TRY.Try:elink..
:p.:hp7.R&oc.le de chaque mot:ehp7.
:dl tsize=22 break=fit.
:dt.And
:dd.Op&ea.rateur &laquo. et &raquo.
:dt.Array
:dd.D&ea.clare un type tableau &colon. une suite d'&ea.l&ea.ments du m&ec.me type, rep&ea.r&ea.s par un ou plusieurs indices
:dt.Asm
:dd.Commence un bloc d'instructions en assembleur 80386, termin&ea. par End
:dt.Begin
:dd.Commence une instruction compos&ea.e (un bloc d'instructions), termin&ea.e par End
:dt.Case
:dd.Instruction de choix multiple &colon. ex&ea.cute la branche dont la liste de valeurs contient la valeur du s&ea.lecteur
:dt.Class
:dd.Avec {$MODESWITCH CLASS}, Class est lu comme Object
:dt.Const
:dd.Commence une section de constantes
:dt.Constructor
:dd.D&ea.clare le constructeur d'un objet (Turbo Pascal 5.5 et plus)
:dt.Destructor
:dd.D&ea.clare le destructeur d'un objet
:dt.Div
:dd.Division enti&eg.re &colon. quotient tronqu&ea. vers z&ea.ro
:dt.Do
:dd.Introduit l'instruction r&ea.p&ea.t&ea.e d'une boucle For ou While, ou l'instruction d'un With
:dt.DownTo
:dd.Dans une boucle For, compte en descendant
:dt.Else
:dd.Branche &laquo. sinon &raquo. d'un If, ou branche par d&ea.faut d'un Case
:dt.End
:dd.Termine un bloc Begin, un Case, un Record, un Object, un Asm, un Try, une unit&ea. ou le programme (End.)
:dt.Except
:dd.Commence le gestionnaire d'un bloc Try &colon. ses instructions s'ex&ea.cutent seulement si une exception a &ea.t&ea. d&ea.clench&ea.e
:dt.Exports
:dd.Dans une biblioth&eg.que (Library), liste les routines export&ea.es par la DLL, avec leur nom externe et leur ordinal
:dt.File
:dd.D&ea.clare un type fichier &colon. File Of T (fichier typ&ea. d'enregistrements T) ou File (fichier non typ&ea., lu par BlockRead)
:dt.Finally
:dd.Commence la partie d'un bloc Try ex&ea.cut&ea.e dans tous les cas (fin normale ou exception) ; l'exception &ea.ventuelle est ensuite relanc&ea.e
:dt.For
:dd.Boucle &ag. compteur &colon. la variable de contr&oc.le prend une &ag. une toutes les valeurs de Debut &ag. Fin, en montant (To) ou en descendant (DownTo)
:dt.Function
:dd.D&ea.clare une fonction &colon. un sous-programme qui rend une valeur
:dt.Goto
:dd.Saute &ag. une &ea.tiquette d&ea.clar&ea.e par Label, dans la m&ec.me routine
:dt.If
:dd.Instruction conditionnelle &colon. ex&ea.cute une instruction si la condition est vraie, une autre (Else) sinon
:dt.Implementation
:dd.Dans une unit&ea., commence la partie priv&ea.e &colon. le corps des routines d&ea.clar&ea.es dans Interface, et les d&ea.clarations internes
:dt.In
:dd.Op&ea.rateur d'appartenance &ag. un ensemble
:dt.Inherited
:dd.Appelle la m&ea.thode du m&ec.me nom de l'objet anc&ec.tre
:dt.Inline
:dd.Ins&eg.re des octets de code machine (Turbo Pascal) &colon. Inline($90/$90)
:dt.Interface
:dd.Dans une unit&ea., commence la partie publique &colon. constantes, types, variables et en-t&ec.tes de routines visibles des programmes qui l'utilisent
:dt.Label
:dd.D&ea.clare des &ea.tiquettes (identificateurs ou nombres) cibles d'un Goto
:dt.Library
:dd.Commence une biblioth&eg.que &ag. liaison dynamique (DLL) au lieu d'un programme
:dt.Mod
:dd.Reste de la division enti&eg.re
:dt.Nil
:dd.Valeur du pointeur qui ne d&ea.signe rien (adresse 0)
:dt.Not
:dd.Op&ea.rateur de n&ea.gation &colon. bool&ea.enne (Not True = False) ou bit &ag. bit sur un entier
:dt.Object
:dd.D&ea.clare un type objet de Turbo Pascal 5.5 (enregistrement avec m&ea.thodes, h&ea.ritage, m&ea.thodes virtuelles)
:dt.Of
:dd.Utilis&ea. dans Array
:dt.Or
:dd.Op&ea.rateur &laquo. ou &raquo. &colon. bool&ea.en ou bit &ag. bit
:dt.Packed
:dd.Demande un stockage compact d'un tableau ou d'un enregistrement
:dt.Procedure
:dd.D&ea.clare une proc&ea.dure &colon. un sous-programme qui ne rend pas de valeur
:dt.Program
:dd.Premi&eg.re ligne d'un programme &colon. donne son nom
:dt.Raise
:dd.D&ea.clenche une exception, avec une valeur de 32 bits (pointeur ou entier transtyp&ea.) ; sans valeur, relance l'exception en cours
:dt.Record
:dd.D&ea.clare un type enregistrement &colon. un groupe de champs de types diff&ea.rents
:dt.Repeat
:dd.Boucle &ag. test final &colon. r&ea.p&eg.te les instructions jusqu'&ag. ce que la condition soit vraie (au moins une fois)
:dt.Set
:dd.D&ea.clare un type ensemble d'&ea.l&ea.ments ordinaux (256 valeurs au plus)
:dt.Shl
:dd.D&ea.calage des bits vers la gauche
:dt.Shr
:dd.D&ea.calage des bits vers la droite (logique &colon. des z&ea.ros entrent &ag. gauche)
:dt.String
:dd.Type cha&ic.ne de caract&eg.res (mot r&ea.serv&ea.)
:dt.Then
:dd.Introduit l'instruction ex&ea.cut&ea.e quand la condition d'un If est vraie
:dt.To
:dd.Dans une boucle For, compte en montant
:dt.Try
:dd.Commence un bloc prot&ea.g&ea., termin&ea. par Except
:dt.Type
:dd.Commence une section de d&ea.clarations de types
:dt.Unit
:dd.Commence une unit&ea. &colon. un module de d&ea.clarations et de routines r&ea.utilisables
:dt.Until
:dd.Termine une boucle Repeat &colon. la boucle s'arr&ec.te quand la condition devient vraie
:dt.Uses
:dd.Indique les unit&ea.s utilis&ea.es par le programme
:dt.Var
:dd.Commence une section de variables
:dt.While
:dd.Boucle &ag. test initial &colon. r&ea.p&eg.te l'instruction tant que la condition est vraie (peut ne jamais l'ex&ea.cuter)
:dt.With
:dd.Ouvre la port&ea.e des champs d'un enregistrement &colon. &ag. l'int&ea.rieur, les champs s'&ea.crivent sans le nom de la variable
:dt.Xor
:dd.Op&ea.rateur &laquo. ou exclusif &raquo. &colon. bool&ea.en ou bit &ag. bit
:edl.
:h2 res=1020 id=W_AND.And
:i1.And
:p.:hp2.And:ehp2. (mot r&ea.serv&ea.) &colon. Op&ea.rateur &laquo. et &raquo.. Entre deux bool&ea.ens &colon. vrai si les deux sont vrais. Entre deux entiers &colon. &laquo. et &raquo. bit &ag. bit.
:p.:hp7.Syntaxe:ehp7.
:xmp.
A And B
:exmp.
:p.:hp7.Remarques:ehp7.
:p.Avec {$B-} (par d&ea.faut), l'&ea.valuation bool&ea.enne est courte &colon. si A est faux, B n'est pas &ea.valu&ea.. Priorit&ea. des op&ea.rateurs multiplicatifs &colon. mettez les comparaisons entre parenth&eg.ses &colon. If (X > 0) And (X < 10).
:p.:hp7.Exemple:ehp7.
:xmp.
If (Age >= 18) And (Age < 65) Then WriteLn('actif');
Masque &colon.= Valeur And $FF;
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=W_OR.Or:elink., :link reftype=hd refid=W_NOT.Not:elink., :link reftype=hd refid=W_XOR.Xor:elink., :link reftype=hd refid=L_OP_RATEURS.Op&ea.rateurs:elink..
:h2 res=1021 id=W_ARRAY.Array
:i1.Array
:p.:hp2.Array:ehp2. (mot r&ea.serv&ea.) &colon. D&ea.clare un type tableau &colon. une suite d'&ea.l&ea.ments du m&ec.me type, rep&ea.r&ea.s par un ou plusieurs indices.
:p.:hp7.Syntaxe:ehp7.
:xmp.
Array[Bas..Haut] Of TypeElement
Array[I1, I2] Of TypeElement
Array Of TypeElement      { tableau ouvert (param&eg.tre) ou dynamique }
:exmp.
:p.:hp7.Remarques:ehp7.
:p.Les bornes sont des constantes ordinales (entiers, caract&eg.res, &ea.num&ea.r&ea.s). Sous {$R+} (par d&ea.faut), un indice hors bornes arr&ec.te le programme (erreur 201). Un tableau global peut &ec.tre tr&eg.s grand (l'image du programme est limit&ea.e &ag. 4 Mo par le chargeur &colon. au-del&ag., allouez par GetMem). :hp2.Array Of T:ehp2. en param&eg.tre accepte tout tableau de T (Low = 0, High = nombre - 1) ; en variable, c'est un tableau dynamique (SetLength).
:p.:hp7.Exemple:ehp7.
:xmp.
Var Notes &colon. Array[1..30] Of Integer;
    Grille &colon. Array[0..7, 0..7] Of Char;
Begin
  Notes[1] &colon.= 15;
  Grille[0, 0] &colon.= 'T';
End.
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=W_OF.Of:elink., :link reftype=hd refid=T_TABLEAUX.Tableaux:elink., :link reftype=hd refid=R_SETLENGTH.SetLength:elink., :link reftype=hd refid=R_HIGH.High:elink., :link reftype=hd refid=R_LOW.Low:elink..
:h2 res=1022 id=W_ASM.Asm
:i1.Asm
:p.:hp2.Asm:ehp2. (mot r&ea.serv&ea.) &colon. Commence un bloc d'instructions en assembleur 80386, termin&ea. par End. Les variables Pascal s'y d&ea.signent par leur nom.
:p.:hp7.Syntaxe:ehp7.
:xmp.
Asm
  instruction
  ...
End;
:exmp.
:p.:hp7.Remarques:ehp7.
:p.OS2PC assemble lui-m&ec.me les instructions (syntaxe Intel &colon. mov eax, 42). Une routine enti&eg.re en assembleur se d&ea.clare Assembler. Le code tourne en anneau 0 &colon. les instructions privil&ea.gi&ea.es sont possibles, mais r&ea.serv&ea.es au noyau et aux pilotes. Un message &laquo. [asm] instruction non assembl&ea.e &raquo. signale une instruction que l'assembleur int&ea.gr&ea. ne conna&ic.t pas.
:p.:hp7.Exemple:ehp7.
:xmp.
Function Deux(X &colon. LongInt) &colon. LongInt; Assembler;
Asm
  mov eax, X
  shl eax, 1
End;
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=W_ASSEMBLER.Assembler:elink., :link reftype=hd refid=W_INLINE.Inline:elink..
:h2 res=1023 id=W_BEGIN.Begin
:i1.Begin
:p.:hp2.Begin:ehp2. (mot r&ea.serv&ea.) &colon. Commence une instruction compos&ea.e (un bloc d'instructions), termin&ea.e par End. Le corps d'un programme, d'une proc&ea.dure ou d'une fonction est un bloc Begin ... End.
:p.:hp7.Syntaxe:ehp7.
:xmp.
Begin
  instruction1;
  instruction2
End
:exmp.
:p.:hp7.Remarques:ehp7.
:p.Le point-virgule s&ea.pare les instructions &colon. il n'est pas obligatoire avant End. Le corps du programme se termine par End suivi d'un point.
:p.:hp7.Exemple:ehp7.
:xmp.
If X > 0 Then
Begin
  WriteLn('positif');
  Inc(N);
End;
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=W_END.End:elink., :link reftype=hd refid=L_INSTRUCTIONS.Instructions:elink..
:h2 res=1024 id=W_CASE.Case
:i1.Case
:p.:hp2.Case:ehp2. (mot r&ea.serv&ea.) &colon. Instruction de choix multiple &colon. ex&ea.cute la branche dont la liste de valeurs contient la valeur du s&ea.lecteur. Sert aussi &ag. d&ea.clarer la partie variante d'un Record.
:p.:hp7.Syntaxe:ehp7.
:xmp.
Case Selecteur Of
  Valeur1 &colon. Instruction;
  Valeur2, Valeur3 &colon. Instruction;
  Bas..Haut &colon. Instruction;
Else
  Instructions
End;
:exmp.
:p.:hp7.Remarques:ehp7.
:p.Le s&ea.lecteur est ordinal (entier, caract&eg.re, &ea.num&ea.r&ea., bool&ea.en) ; OS2PC accepte aussi une cha&ic.ne (extension). Les bornes peuvent &ec.tre des expressions constantes (Ord('0')..Ord('9')). Otherwise est accept&ea. comme synonyme de Else.
:p.:hp7.Exemple:ehp7.
:xmp.
Case Touche Of
  'O', 'o' &colon. WriteLn('Oui');
  'N', 'n' &colon. WriteLn('Non');
  '0'..'9' &colon. WriteLn('Chiffre');
Else
  WriteLn('?');
End;
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=W_OF.Of:elink., :link reftype=hd refid=W_ELSE.Else:elink., :link reftype=hd refid=W_IF.If:elink., :link reftype=hd refid=W_RECORD.Record:elink..
:h2 res=1025 id=W_CLASS.Class
:i1.Class
:p.:hp2.Mot r&ea.serv&ea. avec {$MODESWITCH CLASS}.:ehp2.
:p.:hp2.Class:ehp2. (mot r&ea.serv&ea.) &colon. Avec {$MODESWITCH CLASS}, Class est lu comme Object.
:p.:hp7.Syntaxe:ehp7.
:xmp.
Type TNom = Class ... End;
:exmp.
:p.:hp7.Remarques:ehp7.
:p.Comme pour :link reftype=hd refid=W_OBJECT.Object:elink., les m&ea.thodes ne sont pas prises en charge par la cible OS/2 &colon. TC.Create, C.Free... ne compilent pas. Le mode {$MODE OBJFPC} seul ne fait pas de Class un mot r&ea.serv&ea..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=W_OBJECT.Object:elink., :link reftype=hd refid=D__MODE.$MODE:elink..
:h2 res=1026 id=W_CONST.Const
:i1.Const
:p.:hp2.Const:ehp2. (mot r&ea.serv&ea.) &colon. Commence une section de constantes. Une constante typ&ea.e (Nom &colon. Type = valeur) est une variable initialis&ea.e. Devant un param&eg.tre, Const le passe en lecture seule (par adresse pour les gros types).
:p.:hp7.Syntaxe:ehp7.
:xmp.
Const
  Nom = Expression;
  Nom &colon. Type = Valeur;
Procedure P(Const S &colon. String);
:exmp.
:p.:hp7.Remarques:ehp7.
:p.Les constantes typ&ea.es gardent leur valeur entre deux appels d'une routine. Une constante cha&ic.ne fait au plus 255 caract&eg.res (au-del&ag., OS2PC ne signale rien mais les donn&ea.es suivantes sont ab&ic.m&ea.es &colon. d&ea.coupez les longs textes). Les constantes peuvent &ec.tre des expressions &colon. Taille = 80 * 25; Titre = 'OS2' + '-Zero';
:p.:hp7.Exemple:ehp7.
:xmp.
Const
  MaxJoueurs = 4;
  Nom = 'OS2-Zero';
  Jours &colon. Array[1..7] Of String[9] = ('Lundi', 'Mardi', 'Mercredi', 'Jeudi', 'Vendredi', 'Samedi', 'Dimanche');
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=W_VAR.Var:elink., :link reftype=hd refid=W_TYPE.Type:elink., :link reftype=hd refid=L_CONSTANTES_TYP_ES.Constantes typ&ea.es:elink..
:h2 res=1027 id=W_CONSTRUCTOR.Constructor
:i1.Constructor
:p.:hp2.Constructor:ehp2. (mot r&ea.serv&ea.) &colon. D&ea.clare le constructeur d'un objet (Turbo Pascal 5.5 et plus).
:p.:hp7.Syntaxe:ehp7.
:xmp.
Constructor Init(Parametres);
:exmp.
:p.:hp7.Remarques:ehp7.
:p.Reconnu par l'analyseur, mais la cible OS/2 d'OS2PC ne prend pas en charge les m&ea.thodes d'objet (voir :link reftype=hd refid=W_OBJECT.Object:elink.) &colon. utilisez des enregistrements et des proc&ea.dures.
:p.:hp7.Exemple:ehp7.
:xmp.
{ a la place d un objet &colon. }
Type TPoint = Record X, Y &colon. Integer; End;
Procedure PointInit(Var P &colon. TPoint; AX, AY &colon. Integer);
Begin P.X &colon.= AX; P.Y &colon.= AY; End;
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=W_DESTRUCTOR.Destructor:elink., :link reftype=hd refid=W_OBJECT.Object:elink..
:h2 res=1028 id=W_DESTRUCTOR.Destructor
:i1.Destructor
:p.:hp2.Destructor:ehp2. (mot r&ea.serv&ea.) &colon. D&ea.clare le destructeur d'un objet.
:p.:hp7.Syntaxe:ehp7.
:xmp.
Destructor Done;
:exmp.
:p.:hp7.Remarques:ehp7.
:p.Comme :link reftype=hd refid=W_CONSTRUCTOR.Constructor:elink. &colon. m&ea.thodes non prises en charge par la cible OS/2.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=W_CONSTRUCTOR.Constructor:elink., :link reftype=hd refid=W_OBJECT.Object:elink..
:h2 res=1029 id=W_DIV.Div
:i1.Div
:p.:hp2.Div:ehp2. (mot r&ea.serv&ea.) &colon. Division enti&eg.re &colon. quotient tronqu&ea. vers z&ea.ro.
:p.:hp7.Syntaxe:ehp7.
:xmp.
A Div B
:exmp.
:p.:hp7.Remarques:ehp7.
:p.-7 Div 2 = -3. Une division par z&ea.ro arr&ec.te le programme (erreur 200).
:p.:hp7.Exemple:ehp7.
:xmp.
Pages &colon.= (Lignes + 59) Div 60;
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=W_MOD.Mod:elink., :link reftype=hd refid=L_OP_RATEURS.Op&ea.rateurs:elink..
:h2 res=1030 id=W_DO.Do
:i1.Do
:p.:hp2.Do:ehp2. (mot r&ea.serv&ea.) &colon. Introduit l'instruction r&ea.p&ea.t&ea.e d'une boucle For ou While, ou l'instruction d'un With.
:p.:hp7.Syntaxe:ehp7.
:xmp.
While Condition Do Instruction
For I &colon.= A To B Do Instruction
With Variable Do Instruction
:exmp.
:p.:hp7.Exemple:ehp7.
:xmp.
For I &colon.= 1 To 10 Do WriteLn(I);
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=W_FOR.For:elink., :link reftype=hd refid=W_WHILE.While:elink., :link reftype=hd refid=W_WITH.With:elink..
:h2 res=1031 id=W_DOWNTO.DownTo
:i1.DownTo
:p.:hp2.DownTo:ehp2. (mot r&ea.serv&ea.) &colon. Dans une boucle For, compte en descendant.
:p.:hp7.Syntaxe:ehp7.
:xmp.
For Variable &colon.= Debut DownTo Fin Do Instruction
:exmp.
:p.:hp7.Remarques:ehp7.
:p.La boucle ne s'ex&ea.cute pas si Debut < Fin.
:p.:hp7.Exemple:ehp7.
:xmp.
For I &colon.= 10 DownTo 1 Do Write(I, ' ');
WriteLn('Partez !');
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=W_FOR.For:elink., :link reftype=hd refid=W_TO.To:elink..
:h2 res=1032 id=W_ELSE.Else
:i1.Else
:p.:hp2.Else:ehp2. (mot r&ea.serv&ea.) &colon. Branche &laquo. sinon &raquo. d'un If, ou branche par d&ea.faut d'un Case.
:p.:hp7.Syntaxe:ehp7.
:xmp.
If Condition Then Instruction1 Else Instruction2
:exmp.
:p.:hp7.Remarques:ehp7.
:p.Pas de point-virgule juste avant Else dans un If. Un Else se rapporte au If le plus proche qui n'en a pas.
:p.:hp7.Exemple:ehp7.
:xmp.
If N Mod 2 = 0 Then WriteLn('pair') Else WriteLn('impair');
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=W_IF.If:elink., :link reftype=hd refid=W_CASE.Case:elink..
:h2 res=1033 id=W_END.End
:i1.End
:p.:hp2.End:ehp2. (mot r&ea.serv&ea.) &colon. Termine un bloc Begin, un Case, un Record, un Object, un Asm, un Try, une unit&ea. ou le programme (End.).
:p.:hp7.Syntaxe:ehp7.
:xmp.
Begin ... End
Case ... End
Record ... End
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=W_BEGIN.Begin:elink..
:h2 res=1034 id=W_EXCEPT.Except
:i1.Except
:p.:hp2.Mot r&ea.serv&ea. avec {$MODE OBJFPC}, {$MODE DELPHI} ou {$MODESWITCH EXCEPTIONS}.:ehp2.
:p.:hp2.Except:ehp2. (mot r&ea.serv&ea.) &colon. Commence le gestionnaire d'un bloc Try &colon. ses instructions s'ex&ea.cutent seulement si une exception a &ea.t&ea. d&ea.clench&ea.e.
:p.:hp7.Syntaxe:ehp7.
:xmp.
Try ... Except ... End;
:exmp.
:p.:hp7.Remarques:ehp7.
:p.Dans le gestionnaire, :link reftype=hd refid=R_EXCEPTOBJECT.ExceptObject:elink. rend la valeur pass&ea.e &ag. Raise ; Raise sans param&eg.tre relance l'exception.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=W_TRY.Try:elink., :link reftype=hd refid=W_RAISE.Raise:elink., :link reftype=hd refid=W_FINALLY.Finally:elink..
:h2 res=1035 id=W_EXPORTS.Exports
:i1.Exports
:p.:hp2.Exports:ehp2. (mot r&ea.serv&ea.) &colon. Dans une biblioth&eg.que (Library), liste les routines export&ea.es par la DLL, avec leur nom externe et leur ordinal.
:p.:hp7.Syntaxe:ehp7.
:xmp.
Exports
  Routine1 [Index N] [Name 'NomExterne'],
  Routine2;
:exmp.
:p.:hp7.Remarques:ehp7.
:p.Reconnu par sa position (apr&eg.s les routines d'une Library). Jusqu'&ag. 4095 exportations. Les programmes l'importent par External 'NOMDLL' (par nom &colon. une importation par ordinal d'un PE &ea.choue avec SYS0191).
:p.:hp7.Exemple:ehp7.
:xmp.
Library MaDll;
Function Ajoute(A, B &colon. LongInt) &colon. LongInt;
Begin Ajoute &colon.= A + B; End;
Exports
  Ajoute Name 'Ajoute';
Begin
End.
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=W_LIBRARY.Library:elink., :link reftype=hd refid=W_EXTERNAL.External:elink., :link reftype=hd refid=I_BIBLIOTH_QUES__DLL_.Biblioth&eg.ques (DLL):elink..
:h2 res=1036 id=W_FILE_MR.File (mot r&ea.serv&ea.)
:i1.File (mot r&ea.serv&ea.)
:p.:hp2.File:ehp2. (mot r&ea.serv&ea.) &colon. D&ea.clare un type fichier &colon. File Of T (fichier typ&ea. d'enregistrements T) ou File (fichier non typ&ea., lu par BlockRead).
:p.:hp7.Syntaxe:ehp7.
:xmp.
Var F &colon. File Of TypeEnregistrement;
Var G &colon. File;
:exmp.
:p.:hp7.Remarques:ehp7.
:p.Voir le type :link reftype=hd refid=T_FILE__TYPE_.File:elink..
:p.:hp7.Exemple:ehp7.
:xmp.
Var Fiches &colon. File Of TFiche;
    Brut &colon. File;
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=T_FILE__TYPE_.File (type):elink., :link reftype=hd refid=T_TEXT.Text:elink., :link reftype=hd refid=R_ASSIGN.Assign:elink..
:h2 res=1037 id=W_FINALLY.Finally
:i1.Finally
:p.:hp2.Mot r&ea.serv&ea. avec {$MODE OBJFPC}, {$MODE DELPHI} ou {$MODESWITCH EXCEPTIONS}.:ehp2.
:p.:hp2.Finally:ehp2. (mot r&ea.serv&ea.) &colon. Commence la partie d'un bloc Try ex&ea.cut&ea.e dans tous les cas (fin normale ou exception) ; l'exception &ea.ventuelle est ensuite relanc&ea.e.
:p.:hp7.Syntaxe:ehp7.
:xmp.
Try ... Finally ... End;
:exmp.
:p.:hp7.Remarques:ehp7.
:p.Sert &ag. lib&ea.rer une ressource (fichier, m&ea.moire) quoi qu'il arrive.
:p.:hp7.Exemple:ehp7.
:xmp.
GetMem(P, 1000);
Try
  Traiter(P);
Finally
  FreeMem(P, 1000);
End;
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=W_TRY.Try:elink., :link reftype=hd refid=W_EXCEPT.Except:elink..
:h2 res=1038 id=W_FOR.For
:i1.For
:p.:hp2.For:ehp2. (mot r&ea.serv&ea.) &colon. Boucle &ag. compteur &colon. la variable de contr&oc.le prend une &ag. une toutes les valeurs de Debut &ag. Fin, en montant (To) ou en descendant (DownTo).
:p.:hp7.Syntaxe:ehp7.
:xmp.
For Variable &colon.= Debut To Fin Do Instruction
For Variable &colon.= Debut DownTo Fin Do Instruction
:exmp.
:p.:hp7.Remarques:ehp7.
:p.La variable est ordinale et locale &ag. la routine de pr&ea.f&ea.rence ; les bornes sont &ea.valu&ea.es une seule fois. Ne modifiez pas la variable dans la boucle. Break et Continue s'y emploient.
:p.:hp7.Exemple:ehp7.
:xmp.
Somme &colon.= 0;
For I &colon.= 1 To 100 Do Somme &colon.= Somme + I;
For C &colon.= 'A' To 'Z' Do Write(C);
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=W_TO.To:elink., :link reftype=hd refid=W_DOWNTO.DownTo:elink., :link reftype=hd refid=W_DO.Do:elink., :link reftype=hd refid=R_BREAK.Break:elink., :link reftype=hd refid=W_WHILE.While:elink..
:h2 res=1039 id=W_FUNCTION.Function
:i1.Function
:p.:hp2.Function:ehp2. (mot r&ea.serv&ea.) &colon. D&ea.clare une fonction &colon. un sous-programme qui rend une valeur.
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function Nom(Parametres) &colon. TypeResultat;
Declarations
Begin
  Nom &colon.= Valeur;    { ou Result &colon.= Valeur }
End;
:exmp.
:p.:hp7.Remarques:ehp7.
:p.Le r&ea.sultat s'affecte au nom de la fonction (ou &ag. Result). Attention &colon. lu dans son propre corps, le nom de la fonction est un appel r&ea.cursif (m&ec.me sans param&eg.tres) &colon. gardez le r&ea.sultat dans une variable locale. Une fonction qui rend une String et qui en appelle d'autres doit affecter son r&ea.sultat &ag. la fin. Les param&eg.tres doivent &ec.tre des valeurs 32 bits pour une fonction export&ea.e par une DLL.
:p.:hp7.Exemple:ehp7.
:xmp.
Function Carre(X &colon. LongInt) &colon. LongInt;
Begin
  Carre &colon.= X * X;
End;
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=W_PROCEDURE.Procedure:elink., :link reftype=hd refid=W_RESULT.Result:elink., :link reftype=hd refid=R_EXIT.Exit:elink., :link reftype=hd refid=L_PROC_DURES_ET_FONCTIONS.Proc&ea.dures et fonctions:elink..
:h2 res=1040 id=W_GOTO.Goto
:i1.Goto
:p.:hp2.Goto:ehp2. (mot r&ea.serv&ea.) &colon. Saute &ag. une &ea.tiquette d&ea.clar&ea.e par Label, dans la m&ec.me routine.
:p.:hp7.Syntaxe:ehp7.
:xmp.
Goto Etiquette;
:exmp.
:p.:hp7.Remarques:ehp7.
:p.&Ag. &ea.viter ; Break, Continue et Exit couvrent la plupart des besoins.
:p.:hp7.Exemple:ehp7.
:xmp.
Label Fin;
Begin
  If ParamCount = 0 Then Goto Fin;
  WriteLn(ParamStr(1));
Fin&colon.
End.
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=W_LABEL.Label:elink., :link reftype=hd refid=R_BREAK.Break:elink., :link reftype=hd refid=R_EXIT.Exit:elink..
:h2 res=1041 id=W_IF.If
:i1.If
:p.:hp2.If:ehp2. (mot r&ea.serv&ea.) &colon. Instruction conditionnelle &colon. ex&ea.cute une instruction si la condition est vraie, une autre (Else) sinon.
:p.:hp7.Syntaxe:ehp7.
:xmp.
If Condition Then Instruction
If Condition Then Instruction1 Else Instruction2
:exmp.
:p.:hp7.Remarques:ehp7.
:p.La condition est une expression bool&ea.enne. Pour plusieurs instructions, utilisez Begin ... End.
:p.:hp7.Exemple:ehp7.
:xmp.
If Erreur <> 0 Then
Begin
  WriteLn('Erreur ', Erreur);
  Halt(1);
End
Else WriteLn('OK');
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=W_THEN.Then:elink., :link reftype=hd refid=W_ELSE.Else:elink., :link reftype=hd refid=W_CASE.Case:elink..
:h2 res=1042 id=W_IMPLEMENTATION.Implementation
:i1.Implementation
:p.:hp2.Implementation:ehp2. (mot r&ea.serv&ea.) &colon. Dans une unit&ea., commence la partie priv&ea.e &colon. le corps des routines d&ea.clar&ea.es dans Interface, et les d&ea.clarations internes.
:p.:hp7.Syntaxe:ehp7.
:xmp.
Unit Nom;
Interface
  ...
Implementation
  ...
End.
:exmp.
:p.:hp7.Remarques:ehp7.
:p.Voir :link reftype=hd refid=I_STRUCTURE_D_UNE_UNIT_.Structure d'une unit&ea.:elink. &colon. un programme pour OS2-Zero ne peut pas utiliser une unit&ea. &ea.crite par vous (ses identificateurs restent &laquo. non d&ea.clar&ea.s &raquo.).
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=W_UNIT.Unit:elink., :link reftype=hd refid=W_INTERFACE.Interface:elink..
:h2 res=1043 id=W_IN.In
:i1.In
:p.:hp2.In:ehp2. (mot r&ea.serv&ea.) &colon. Op&ea.rateur d'appartenance &ag. un ensemble.
:p.:hp7.Syntaxe:ehp7.
:xmp.
Element In Ensemble
:exmp.
:p.:hp7.Remarques:ehp7.
:p.Rend un bool&ea.en.
:p.:hp7.Exemple:ehp7.
:xmp.
If C In ['0'..'9'] Then WriteLn('chiffre');
If Jour In [Samedi, Dimanche] Then WriteLn('repos');
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=W_SET.Set:elink., :link reftype=hd refid=R_INCLUDE.Include:elink..
:h2 res=1044 id=W_INHERITED.Inherited
:i1.Inherited
:p.:hp2.Inherited:ehp2. (mot r&ea.serv&ea.) &colon. Appelle la m&ea.thode du m&ec.me nom de l'objet anc&ec.tre.
:p.:hp7.Syntaxe:ehp7.
:xmp.
Inherited Nom(Parametres);
:exmp.
:p.:hp7.Remarques:ehp7.
:p.M&ea.thodes d'objet non prises en charge par la cible OS/2 (voir :link reftype=hd refid=W_OBJECT.Object:elink.).
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=W_OBJECT.Object:elink..
:h2 res=1045 id=W_INLINE.Inline
:i1.Inline
:p.:hp2.Inline:ehp2. (mot r&ea.serv&ea.) &colon. Ins&eg.re des octets de code machine (Turbo Pascal) &colon. Inline($90/$90). Comme directive, demande l'expansion en ligne d'une routine.
:p.:hp7.Syntaxe:ehp7.
:xmp.
Inline(Octet1/Octet2/...);
:exmp.
:p.:hp7.Remarques:ehp7.
:p.Les octets sont &ea.mis tels quels dans le code 32 bits &colon. r&ea.serv&ea. aux sp&ea.cialistes. Comme directive de routine, Inline est accept&ea. et ignor&ea..
:p.:hp7.Exemple:ehp7.
:xmp.
Inline($90);   { NOP }
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=W_ASM.Asm:elink..
:h2 res=1046 id=W_INTERFACE.Interface
:i1.Interface
:p.:hp2.Interface:ehp2. (mot r&ea.serv&ea.) &colon. Dans une unit&ea., commence la partie publique &colon. constantes, types, variables et en-t&ec.tes de routines visibles des programmes qui l'utilisent.
:p.:hp7.Syntaxe:ehp7.
:xmp.
Unit Nom;
Interface
  Uses ...;
  Declarations publiques
Implementation
  ...
:exmp.
:p.:hp7.Remarques:ehp7.
:p.Voir :link reftype=hd refid=I_STRUCTURE_D_UNE_UNIT_.Structure d'une unit&ea.:elink..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=W_UNIT.Unit:elink., :link reftype=hd refid=W_IMPLEMENTATION.Implementation:elink., :link reftype=hd refid=W_USES.Uses:elink..
:h2 res=1047 id=W_LABEL.Label
:i1.Label
:p.:hp2.Label:ehp2. (mot r&ea.serv&ea.) &colon. D&ea.clare des &ea.tiquettes (identificateurs ou nombres) cibles d'un Goto.
:p.:hp7.Syntaxe:ehp7.
:xmp.
Label Etiq1, Etiq2;
:exmp.
:p.:hp7.Exemple:ehp7.
:xmp.
Label 10;
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=W_GOTO.Goto:elink..
:h2 res=1048 id=W_LIBRARY.Library
:i1.Library
:p.:hp2.Library:ehp2. (mot r&ea.serv&ea.) &colon. Commence une biblioth&eg.que &ag. liaison dynamique (DLL) au lieu d'un programme. OS2PC produit alors un fichier .DLL.
:p.:hp7.Syntaxe:ehp7.
:xmp.
Library Nom;
Declarations et routines
Exports
  Routine [Index N] [Name 'NomExterne'];
Begin
  { initialisation }
End.
:exmp.
:p.:hp7.Remarques:ehp7.
:p.La base pr&ea.f&ea.r&ea.e de la DLL se donne par {$IMAGEBASE $00D00000} (entre 00800000h et 00FFFFFFh) ; sinon le noyau la reloge. Les DLL d'OS2-Zero (DOSCALLS, PMWIN, PMGPI...) sont &ea.crites ainsi. Le nom du fichier est en 8.3 (MADLL.DLL), &ag. la racine de C&colon.\, comme les DLL du syst&eg.me.
:p.:hp7.Exemple:ehp7.
:xmp.
Library Outils;
{$IMAGEBASE $00D80000}
Function Max(A, B &colon. LongInt) &colon. LongInt;
Begin
  If A > B Then Max &colon.= A Else Max &colon.= B;
End;
Exports
  Max Name 'Max';
Begin
End.
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=W_EXPORTS.Exports:elink., :link reftype=hd refid=W_EXTERNAL.External:elink., :link reftype=hd refid=I_BIBLIOTH_QUES__DLL_.Biblioth&eg.ques (DLL):elink., :link reftype=hd refid=D__IMAGEBASE.$IMAGEBASE:elink..
:h2 res=1049 id=W_MOD.Mod
:i1.Mod
:p.:hp2.Mod:ehp2. (mot r&ea.serv&ea.) &colon. Reste de la division enti&eg.re.
:p.:hp7.Syntaxe:ehp7.
:xmp.
A Mod B
:exmp.
:p.:hp7.Remarques:ehp7.
:p.Le signe du r&ea.sultat est celui de A &colon. -7 Mod 2 = -1. Division par z&ea.ro &colon. erreur 200.
:p.:hp7.Exemple:ehp7.
:xmp.
If Annee Mod 4 = 0 Then WriteLn('bissextile ?');
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=W_DIV.Div:elink., :link reftype=hd refid=R_ODD.Odd:elink..
:h2 res=1050 id=W_NIL.Nil
:i1.Nil
:p.:hp2.Nil:ehp2. (mot r&ea.serv&ea.) &colon. Valeur du pointeur qui ne d&ea.signe rien (adresse 0).
:p.:hp7.Syntaxe:ehp7.
:xmp.
P &colon.= Nil;
If P = Nil Then ...
:exmp.
:p.:hp7.Remarques:ehp7.
:p.D&ea.r&ea.f&ea.rencer Nil (P^) provoque une exception d'acc&eg.s m&ea.moire &colon. erreur 216.
:p.:hp7.Exemple:ehp7.
:xmp.
If Liste = Nil Then WriteLn('liste vide');
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=T_POINTER.Pointer:elink., :link reftype=hd refid=R_ASSIGNED.Assigned:elink., :link reftype=hd refid=R_NEW.New:elink..
:h2 res=1051 id=W_NOT.Not
:i1.Not
:p.:hp2.Not:ehp2. (mot r&ea.serv&ea.) &colon. Op&ea.rateur de n&ea.gation &colon. bool&ea.enne (Not True = False) ou bit &ag. bit sur un entier.
:p.:hp7.Syntaxe:ehp7.
:xmp.
Not A
:exmp.
:p.:hp7.Remarques:ehp7.
:p.Priorit&ea. la plus forte &colon. Not A = B se lit (Not A) = B.
:p.:hp7.Exemple:ehp7.
:xmp.
While Not Eof(F) Do ReadLn(F, S);
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=W_AND.And:elink., :link reftype=hd refid=W_OR.Or:elink..
:h2 res=1052 id=W_OBJECT.Object
:i1.Object
:p.:hp2.Object:ehp2. (mot r&ea.serv&ea.) &colon. D&ea.clare un type objet de Turbo Pascal 5.5 (enregistrement avec m&ea.thodes, h&ea.ritage, m&ea.thodes virtuelles).
:p.:hp7.Syntaxe:ehp7.
:xmp.
Type TNom = Object [(TAncetre)]
  Champs;
  Methodes;
End;
:exmp.
:p.:hp7.Remarques:ehp7.
:p.La cible OS/2 d'OS2PC accepte un Object sans m&ea.thodes (il se comporte comme un Record), mais :hp2.pas les m&ea.thodes:ehp2. &colon. une m&ea.thode &ea.crite Procedure TNom.Methode est refus&ea.e (&laquo. identificateur d&ea.j&ag. d&ea.clar&ea. &colon. TNOM &raquo.). &Ea.crivez des enregistrements et des proc&ea.dures qui re&cc.oivent l'enregistrement en param&eg.tre Var. Les programmes d'OS2-Zero sont tous &ea.crits ainsi.
:p.:hp7.Exemple:ehp7.
:xmp.
Type TCompte = Record
  Titulaire &colon. String[40];
  Solde &colon. LongInt;
End;
Procedure Deposer(Var C &colon. TCompte; Montant &colon. LongInt);
Begin
  Inc(C.Solde, Montant);
End;
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=W_RECORD.Record:elink., :link reftype=hd refid=W_CLASS.Class:elink., :link reftype=hd refid=W_CONSTRUCTOR.Constructor:elink..
:h2 res=1053 id=W_OF.Of
:i1.Of
:p.:hp2.Of:ehp2. (mot r&ea.serv&ea.) &colon. Utilis&ea. dans Array ... Of, Set Of, File Of, Case ... Of et Array Of Const.
:p.:hp7.Syntaxe:ehp7.
:xmp.
Array[1..10] Of Integer
Set Of Char
Case X Of
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=W_ARRAY.Array:elink., :link reftype=hd refid=W_SET.Set:elink., :link reftype=hd refid=W_CASE.Case:elink., :link reftype=hd refid=T_FILE__TYPE_.File:elink..
:h2 res=1054 id=W_OR.Or
:i1.Or
:p.:hp2.Or:ehp2. (mot r&ea.serv&ea.) &colon. Op&ea.rateur &laquo. ou &raquo. &colon. bool&ea.en ou bit &ag. bit.
:p.:hp7.Syntaxe:ehp7.
:xmp.
A Or B
:exmp.
:p.:hp7.Remarques:ehp7.
:p.&Ea.valuation courte sous {$B-} &colon. si A est vrai, B n'est pas &ea.valu&ea..
:p.:hp7.Exemple:ehp7.
:xmp.
If (C = 'q') Or (C = 'Q') Then Halt;
Attr &colon.= Attr Or ReadOnly;
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=W_AND.And:elink., :link reftype=hd refid=W_XOR.Xor:elink., :link reftype=hd refid=W_NOT.Not:elink..
:h2 res=1055 id=W_PACKED.Packed
:i1.Packed
:p.:hp2.Packed:ehp2. (mot r&ea.serv&ea.) &colon. Demande un stockage compact d'un tableau ou d'un enregistrement.
:p.:hp7.Syntaxe:ehp7.
:xmp.
Packed Record ... End
Packed Array[...] Of ...
:exmp.
:p.:hp7.Remarques:ehp7.
:p.Sous OS2-Zero, les enregistrements ne sont de toute fa&cc.on pas align&ea.s (Record A &colon. Byte; B &colon. LongInt End fait 5 octets) &colon. Packed ne change rien, mais documente l'intention, en particulier pour les structures pass&ea.es &ag. l'API d'OS/2.
:p.:hp7.Exemple:ehp7.
:xmp.
Type TEntete = Packed Record
  Signature &colon. Array[0..1] Of Char;
  Taille &colon. LongInt;
End;
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=W_RECORD.Record:elink., :link reftype=hd refid=W_ARRAY.Array:elink..
:h2 res=1056 id=W_PROCEDURE.Procedure
:i1.Procedure
:p.:hp2.Procedure:ehp2. (mot r&ea.serv&ea.) &colon. D&ea.clare une proc&ea.dure &colon. un sous-programme qui ne rend pas de valeur.
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure Nom[(Parametres)];
Declarations
Begin
  Instructions
End;
:exmp.
:p.:hp7.Remarques:ehp7.
:p.Les param&eg.tres sont pass&ea.s par valeur, par adresse (Var), en lecture seule (Const) ou en sortie (Out). Une proc&ea.dure peut en contenir d'autres (imbriqu&ea.es), qui voient ses variables. Voir :link reftype=hd refid=L_PROC_DURES_ET_FONCTIONS.Proc&ea.dures et fonctions:elink..
:p.:hp7.Exemple:ehp7.
:xmp.
Procedure Echanger(Var A, B &colon. LongInt);
Var T &colon. LongInt;
Begin
  T &colon.= A; A &colon.= B; B &colon.= T;
End;
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=W_FUNCTION.Function:elink., :link reftype=hd refid=W_VAR.Var:elink., :link reftype=hd refid=W_FORWARD.Forward:elink., :link reftype=hd refid=W_EXTERNAL.External:elink..
:h2 res=1057 id=W_PROGRAM.Program
:i1.Program
:p.:hp2.Program:ehp2. (mot r&ea.serv&ea.) &colon. Premi&eg.re ligne d'un programme &colon. donne son nom.
:p.:hp7.Syntaxe:ehp7.
:xmp.
Program Nom;
:exmp.
:p.:hp7.Remarques:ehp7.
:p.Le nom est libre (il ne fixe pas le nom du .EXE, qui est celui donn&ea. &ag. OS2PC). Une liste de fichiers entre parenth&eg.ses (Program X(Input, Output);) est accept&ea.e.
:p.:hp7.Exemple:ehp7.
:xmp.
Program Bonjour;
Begin
  WriteLn('Bonjour');
End.
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=I_STRUCTURE_D_UN_PROGRAMME.Structure d'un programme:elink., :link reftype=hd refid=W_USES.Uses:elink..
:h2 res=1058 id=W_RAISE.Raise
:i1.Raise
:p.:hp2.Mot r&ea.serv&ea. avec {$MODE OBJFPC}, {$MODE DELPHI} ou {$MODESWITCH EXCEPTIONS}.:ehp2.
:p.:hp2.Raise:ehp2. (mot r&ea.serv&ea.) &colon. D&ea.clenche une exception, avec une valeur de 32 bits (pointeur ou entier transtyp&ea.) ; sans valeur, relance l'exception en cours.
:p.:hp7.Syntaxe:ehp7.
:xmp.
Raise Valeur;
Raise;
:exmp.
:p.:hp7.Remarques:ehp7.
:p.Une exception qui n'est attrap&ea.e par aucun Try arr&ec.te le programme &colon. &laquo. Runtime error 217 &raquo..
:p.:hp7.Exemple:ehp7.
:xmp.
If Diviseur = 0 Then Raise Pointer(1);
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=W_TRY.Try:elink., :link reftype=hd refid=R_EXCEPTOBJECT.ExceptObject:elink..
:h2 res=1059 id=W_RECORD.Record
:i1.Record
:p.:hp2.Record:ehp2. (mot r&ea.serv&ea.) &colon. D&ea.clare un type enregistrement &colon. un groupe de champs de types diff&ea.rents. Une partie variante (Case) permet de superposer des champs.
:p.:hp7.Syntaxe:ehp7.
:xmp.
Record
  Champ1 &colon. Type1;
  Champ2, Champ3 &colon. Type2;
  Case [Selecteur &colon.] TypeOrdinal Of
    Valeur1 &colon. (ChampsA);
    Valeur2 &colon. (ChampsB);
End
:exmp.
:p.:hp7.Remarques:ehp7.
:p.Les champs se suivent sans alignement. Les structures de l'API d'OS/2 (rectangles, QMSG...) se d&ea.clarent souvent en Array[0..n] Of LongInt plut&oc.t qu'en Record.
:p.:hp7.Exemple:ehp7.
:xmp.
Type TFiche = Record
  Nom &colon. String[30];
  Age &colon. Byte;
  Case Salarie &colon. Boolean Of
    True &colon. (Salaire &colon. LongInt);
    False &colon. (Ecole &colon. String[20]);
End;
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=W_WITH.With:elink., :link reftype=hd refid=W_PACKED.Packed:elink., :link reftype=hd refid=W_CASE.Case:elink., :link reftype=hd refid=T_ENREGISTREMENTS.Enregistrements:elink..
:h2 res=1060 id=W_REPEAT.Repeat
:i1.Repeat
:p.:hp2.Repeat:ehp2. (mot r&ea.serv&ea.) &colon. Boucle &ag. test final &colon. r&ea.p&eg.te les instructions jusqu'&ag. ce que la condition soit vraie (au moins une fois).
:p.:hp7.Syntaxe:ehp7.
:xmp.
Repeat
  Instructions
Until Condition;
:exmp.
:p.:hp7.Remarques:ehp7.
:p.Pas besoin de Begin ... End entre Repeat et Until.
:p.:hp7.Exemple:ehp7.
:xmp.
Repeat
  Write('Continuer (O/N) ? ');
  ReadLn(Rep);
Until (Rep = 'O') Or (Rep = 'N');
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=W_UNTIL.Until:elink., :link reftype=hd refid=W_WHILE.While:elink., :link reftype=hd refid=W_FOR.For:elink..
:h2 res=1061 id=W_SET.Set
:i1.Set
:p.:hp2.Set:ehp2. (mot r&ea.serv&ea.) &colon. D&ea.clare un type ensemble d'&ea.l&ea.ments ordinaux (256 valeurs au plus).
:p.:hp7.Syntaxe:ehp7.
:xmp.
Set Of TypeOrdinal
:exmp.
:p.:hp7.Remarques:ehp7.
:p.Un ensemble occupe toujours 32 octets sous OS2-Zero. Op&ea.rateurs &colon. + union, - diff&ea.rence, * intersection, = <> <= >= comparaison, In appartenance.
:p.:hp7.Exemple:ehp7.
:xmp.
Type TJours = Set Of (Lun, Mar, Mer, Jeu, Ven, Sam, Dim);
Var Ouvert &colon. TJours;
Begin
  Ouvert &colon.= [Lun..Ven];
  If Sam In Ouvert Then WriteLn('ouvert le samedi');
End.
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=W_IN.In:elink., :link reftype=hd refid=R_INCLUDE.Include:elink., :link reftype=hd refid=R_EXCLUDE.Exclude:elink., :link reftype=hd refid=T_ENSEMBLES.Ensembles:elink..
:h2 res=1062 id=W_SHL.Shl
:i1.Shl
:p.:hp2.Shl:ehp2. (mot r&ea.serv&ea.) &colon. D&ea.calage des bits vers la gauche.
:p.:hp7.Syntaxe:ehp7.
:xmp.
A Shl N
:exmp.
:p.:hp7.Remarques:ehp7.
:p.&Ea.quivaut &ag. multiplier par 2 puissance N. Sur 32 bits &colon. 1 Shl 31 = -2147483648.
:p.:hp7.Exemple:ehp7.
:xmp.
Masque &colon.= 1 Shl Bit;
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=W_SHR.Shr:elink..
:h2 res=1063 id=W_SHR.Shr
:i1.Shr
:p.:hp2.Shr:ehp2. (mot r&ea.serv&ea.) &colon. D&ea.calage des bits vers la droite (logique &colon. des z&ea.ros entrent &ag. gauche).
:p.:hp7.Syntaxe:ehp7.
:xmp.
A Shr N
:exmp.
:p.:hp7.Remarques:ehp7.
:p.Sur un nombre n&ea.gatif, le r&ea.sultat est positif &colon. -8 Shr 1 = 2147483644.
:p.:hp7.Exemple:ehp7.
:xmp.
Haut &colon.= (Valeur Shr 16) And $FFFF;
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=W_SHL.Shl:elink..
:h2 res=1064 id=W_STRING_MR.String (mot r&ea.serv&ea.)
:i1.String (mot r&ea.serv&ea.)
:p.:hp2.String:ehp2. (mot r&ea.serv&ea.) &colon. Type cha&ic.ne de caract&eg.res (mot r&ea.serv&ea.). Voir le type :link reftype=hd refid=T_STRING__TYPE_.String:elink..
:p.:hp7.Syntaxe:ehp7.
:xmp.
String
String[Longueur]
:exmp.
:p.:hp7.Remarques:ehp7.
:p.Voir :link reftype=hd refid=T_STRING__TYPE_.String:elink., :link reftype=hd refid=T_ANSISTRING.AnsiString:elink., :link reftype=hd refid=T_PCHAR.PChar:elink..
:p.:hp7.Exemple:ehp7.
:xmp.
Var Nom &colon. String;
    Code &colon. String[8];
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=T_STRING__TYPE_.String (type):elink., :link reftype=hd refid=T_ANSISTRING.AnsiString:elink., :link reftype=hd refid=T_PCHAR.PChar:elink..
:h2 res=1065 id=W_THEN.Then
:i1.Then
:p.:hp2.Then:ehp2. (mot r&ea.serv&ea.) &colon. Introduit l'instruction ex&ea.cut&ea.e quand la condition d'un If est vraie.
:p.:hp7.Syntaxe:ehp7.
:xmp.
If Condition Then Instruction
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=W_IF.If:elink., :link reftype=hd refid=W_ELSE.Else:elink..
:h2 res=1066 id=W_TO.To
:i1.To
:p.:hp2.To:ehp2. (mot r&ea.serv&ea.) &colon. Dans une boucle For, compte en montant.
:p.:hp7.Syntaxe:ehp7.
:xmp.
For Variable &colon.= Debut To Fin Do Instruction
:exmp.
:p.:hp7.Exemple:ehp7.
:xmp.
For I &colon.= 1 To 10 Do Write(I);
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=W_FOR.For:elink., :link reftype=hd refid=W_DOWNTO.DownTo:elink..
:h2 res=1067 id=W_TRY.Try
:i1.Try
:p.:hp2.Mot r&ea.serv&ea. avec {$MODE OBJFPC}, {$MODE DELPHI} ou {$MODESWITCH EXCEPTIONS}.:ehp2.
:p.:hp2.Try:ehp2. (mot r&ea.serv&ea.) &colon. Commence un bloc prot&ea.g&ea., termin&ea. par Except ... End ou Finally ... End.
:p.:hp7.Syntaxe:ehp7.
:xmp.
Try
  Instructions
Except
  Instructions du gestionnaire
End;

Try
  Instructions
Finally
  Instructions toujours executees
End;
:exmp.
:p.:hp7.Remarques:ehp7.
:p.Le bloc Except re&cc.oit les exceptions d&ea.clench&ea.es par :link reftype=hd refid=W_RAISE.Raise:elink. dans le bloc Try (et dans les routines qu'il appelle). Les erreurs du processeur (division par z&ea.ro, acc&eg.s m&ea.moire) ne sont pas des exceptions Pascal &colon. elles arr&ec.tent le programme (erreurs 200, 216...). La forme On E &colon. Classe Do n'est pas prise en charge.
:p.:hp7.Exemple:ehp7.
:xmp.
{$MODE OBJFPC}
Begin
  Try
    WriteLn('avant');
    Raise Pointer(1234);
  Except
    WriteLn('attrape ', LongInt(ExceptObject));
  End;
  Try
    WriteLn('corps');
  Finally
    WriteLn('toujours');
  End;
End.
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=W_EXCEPT.Except:elink., :link reftype=hd refid=W_FINALLY.Finally:elink., :link reftype=hd refid=W_RAISE.Raise:elink., :link reftype=hd refid=R_EXCEPTOBJECT.ExceptObject:elink., :link reftype=hd refid=L_EXCEPTIONS.Exceptions:elink..
:h2 res=1068 id=W_TYPE.Type
:i1.Type
:p.:hp2.Type:ehp2. (mot r&ea.serv&ea.) &colon. Commence une section de d&ea.clarations de types.
:p.:hp7.Syntaxe:ehp7.
:xmp.
Type
  Nom = DefinitionDeType;
:exmp.
:p.:hp7.Exemple:ehp7.
:xmp.
Type
  TCouleur = (Rouge, Vert, Bleu);
  TNote = 0..20;
  PNoeud = ^TNoeud;
  TNoeud = Record Valeur &colon. LongInt; Suivant &colon. PNoeud; End;
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=W_VAR.Var:elink., :link reftype=hd refid=W_CONST.Const:elink., :link reftype=hd refid=T_TYPES_DE_DONN_ES.Types de donn&ea.es:elink..
:h2 res=1069 id=W_UNIT.Unit
:i1.Unit
:p.:hp2.Unit:ehp2. (mot r&ea.serv&ea.) &colon. Commence une unit&ea. &colon. un module de d&ea.clarations et de routines r&ea.utilisables.
:p.:hp7.Syntaxe:ehp7.
:xmp.
Unit Nom;
Interface
  ...
Implementation
  ...
[Begin
  initialisation]
End.
:exmp.
:p.:hp7.Remarques:ehp7.
:p.Un programme pour OS2-Zero ne peut utiliser que les unit&ea.s pr&ea.d&ea.finies (System, Crt, Dos, Strings...). La r&eg.gle d'OS2-Zero est d'ailleurs un programme = un seul fichier .PAS autonome. Voir :link reftype=hd refid=I_STRUCTURE_D_UNE_UNIT_.Structure d'une unit&ea.:elink..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=W_INTERFACE.Interface:elink., :link reftype=hd refid=W_IMPLEMENTATION.Implementation:elink., :link reftype=hd refid=W_USES.Uses:elink..
:h2 res=1070 id=W_UNTIL.Until
:i1.Until
:p.:hp2.Until:ehp2. (mot r&ea.serv&ea.) &colon. Termine une boucle Repeat &colon. la boucle s'arr&ec.te quand la condition devient vraie.
:p.:hp7.Syntaxe:ehp7.
:xmp.
Repeat ... Until Condition;
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=W_REPEAT.Repeat:elink..
:h2 res=1071 id=W_USES.Uses
:i1.Uses
:p.:hp2.Uses:ehp2. (mot r&ea.serv&ea.) &colon. Indique les unit&ea.s utilis&ea.es par le programme.
:p.:hp7.Syntaxe:ehp7.
:xmp.
Uses Unite1, Unite2;
:exmp.
:p.:hp7.Remarques:ehp7.
:p.Unit&ea.s reconnues &colon. System (implicite), Crt, Dos, Strings, WinDos, Printer, Overlay, Objects, Graph, Graph3, Turbo3, MSGraph (avec --quickpascal), SANE et TRANSCEND (Apple Pascal). Les routines de Crt et Dos sont reconnues m&ec.me sans Uses ; &ea.crivez quand m&ec.me la clause, par clart&ea. et pour Turbo Pascal. Une unit&ea. inconnue n'est pas charg&ea.e &colon. ses identificateurs sont signal&ea.s non d&ea.clar&ea.s (erreur 3).
:p.:hp7.Exemple:ehp7.
:xmp.
Program Liste;
Uses Crt, Dos;
Begin
  ClrScr;
  WriteLn(GetEnv('PATH'));
End.
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_UNIT_S.Unit&ea.s:elink., :link reftype=hd refid=W_UNIT.Unit:elink..
:h2 res=1072 id=W_VAR.Var
:i1.Var
:p.:hp2.Var:ehp2. (mot r&ea.serv&ea.) &colon. Commence une section de variables. Devant un param&eg.tre, Var le passe par adresse &colon. la routine modifie la variable de l'appelant.
:p.:hp7.Syntaxe:ehp7.
:xmp.
Var
  Nom1, Nom2 &colon. Type;
Procedure P(Var X &colon. Integer);
:exmp.
:p.:hp7.Remarques:ehp7.
:p.Les variables globales sont mises &ag. z&ea.ro au d&ea.marrage ; les variables locales ne sont pas initialis&ea.es. Une variable Var Nom &colon. Type Absolute Autre; occupe la m&ec.me place qu'Autre.
:p.:hp7.Exemple:ehp7.
:xmp.
Var
  Compteur &colon. LongInt;
  Nom &colon. String;
Procedure Raz(Var C &colon. LongInt);
Begin C &colon.= 0; End;
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=W_CONST.Const:elink., :link reftype=hd refid=W_TYPE.Type:elink., :link reftype=hd refid=W_ABSOLUTE.Absolute:elink., :link reftype=hd refid=L_PROC_DURES_ET_FONCTIONS.Proc&ea.dures et fonctions:elink..
:h2 res=1073 id=W_WHILE.While
:i1.While
:p.:hp2.While:ehp2. (mot r&ea.serv&ea.) &colon. Boucle &ag. test initial &colon. r&ea.p&eg.te l'instruction tant que la condition est vraie (peut ne jamais l'ex&ea.cuter).
:p.:hp7.Syntaxe:ehp7.
:xmp.
While Condition Do Instruction
:exmp.
:p.:hp7.Exemple:ehp7.
:xmp.
While Not Eof(F) Do
Begin
  ReadLn(F, S);
  WriteLn(S);
End;
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=W_DO.Do:elink., :link reftype=hd refid=W_REPEAT.Repeat:elink., :link reftype=hd refid=W_FOR.For:elink..
:h2 res=1074 id=W_WITH.With
:i1.With
:p.:hp2.With:ehp2. (mot r&ea.serv&ea.) &colon. Ouvre la port&ea.e des champs d'un enregistrement &colon. &ag. l'int&ea.rieur, les champs s'&ea.crivent sans le nom de la variable.
:p.:hp7.Syntaxe:ehp7.
:xmp.
With Variable Do Instruction
:exmp.
:p.:hp7.Remarques:ehp7.
:p.Dans un With, un champ masque une routine ou une variable du m&ec.me nom (un champ Pos est le champ, pas la fonction Pos).
:p.:hp7.Exemple:ehp7.
:xmp.
With Fiche Do
Begin
  Nom &colon.= 'Dupont';
  Age &colon.= 40;
End;
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=W_RECORD.Record:elink., :link reftype=hd refid=W_DO.Do:elink..
:h2 res=1075 id=W_XOR.Xor
:i1.Xor
:p.:hp2.Xor:ehp2. (mot r&ea.serv&ea.) &colon. Op&ea.rateur &laquo. ou exclusif &raquo. &colon. bool&ea.en ou bit &ag. bit.
:p.:hp7.Syntaxe:ehp7.
:xmp.
A Xor B
:exmp.
:p.:hp7.Exemple:ehp7.
:xmp.
Etat &colon.= Etat Xor True;   { bascule }
Code &colon.= Code Xor $5A;
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=W_AND.And:elink., :link reftype=hd refid=W_OR.Or:elink., :link reftype=hd refid=W_NOT.Not:elink..
:h1 res=1076 id=W_DIRECTIVES_DE_D_CLARATION.Directives de d&ea.claration
:i1.Directives de d&ea.claration
:p.Les directives sont des mots qui n'ont un sens particulier qu'&ag. une place donn&ea.e d'une d&ea.claration (apr&eg.s l'en-t&ec.te d'une routine, dans Exports, dans un Object...). Ailleurs, ce sont des identificateurs ordinaires.
:dl tsize=22 break=fit.
:dt.Absolute
:dd.Place une variable &ag. la m&ec.me adresse qu'une autre variable (superposition)
:dt.Assembler
:dd.D&ea.clare une routine &ea.crite enti&eg.rement en assembleur &colon. son corps est un bloc Asm
:dt.Cdecl
:dd.Convention d'appel du C &colon. param&eg.tres de droite &ag. gauche, pile nettoy&ea.e par l'appelant
:dt.Export
:dd.Marque une routine destin&ea.e &ag. &ec.tre export&ea.e (Turbo Pascal pour Windows)
:dt.External
:dd.D&ea.clare une routine dont le code est dans une DLL &colon. External 'NOMDLL' [Name 'NomExporte']
:dt.Far
:dd.Mod&eg.le d'appel lointain (mode r&ea.el 16 bits)
:dt.Forward
:dd.Annonce une routine dont le corps est &ea.crit plus loin (pour deux routines qui s'appellent l'une l'autre)
:dt.Index
:dd.Dans Exports, donne l'ordinal d'une routine export&ea.e
:dt.Interrupt
:dd.D&ea.clare une routine de traitement d'interruption (sauvegarde de tous les registres, retour par IRET)
:dt.Name
:dd.Apr&eg.s External, donne le nom de la routine dans la DLL ; dans Exports, donne son nom export&ea.
:dt.Near
:dd.Mod&eg.le d'appel proche (mode r&ea.el 16 bits)
:dt.Nostackframe
:dd.Routine assembleur sans cadre de pile (Free Pascal)
:dt.Otherwise
:dd.Synonyme de Else dans un Case (Pascal ISO et Apple)
:dt.Out
:dd.Mode de passage d'un param&eg.tre de sortie (Free Pascal) &colon. comme Var, mais la valeur d'entr&ea.e n'est pas utilis&ea.e
:dt.Overload
:dd.Dans Free Pascal, permet plusieurs routines de m&ec.me nom avec des param&eg.tres diff&ea.rents
:dt.Private
:dd.Dans un Object, marque les d&ea.clarations priv&ea.es
:dt.Public
:dd.Dans un Object, marque les d&ea.clarations publiques
:dt.Result
:dd.Dans une fonction, variable implicite qui contient le r&ea.sultat (Free Pascal, Delphi)
:dt.Stdcall
:dd.Convention d'appel de Win32 &colon. param&eg.tres empil&ea.s de droite &ag. gauche, pile nettoy&ea.e par la routine appel&ea.e
:dt.Virtual
:dd.Marque une m&ea.thode virtuelle d'un objet
:edl.
:p.Les directives Pascal, Register, Safecall, Varargs, WinApi et Mwpascal sont aussi accept&ea.es apr&eg.s l'en-t&ec.te d'une routine (Safecall et WinApi comme Stdcall).
:h2 res=1077 id=W_ABSOLUTE.Absolute
:i1.Absolute
:p.:hp2.Absolute:ehp2. (directive) &colon. Place une variable &ag. la m&ec.me adresse qu'une autre variable (superposition).
:p.:hp7.Syntaxe:ehp7.
:xmp.
Var Nom &colon. Type Absolute AutreVariable;
:exmp.
:p.:hp7.Remarques:ehp7.
:p.Absolute Seg&colon.Ofs (adresse physique du mode r&ea.el) n'a pas de sens en 32 bits.
:p.:hp7.Exemple:ehp7.
:xmp.
Var L &colon. LongInt;
    Octets &colon. Array[0..3] Of Byte Absolute L;
Begin
  L &colon.= $01020304;
  WriteLn(Octets[0]);   { 4 &colon. petit-boutiste }
End.
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=W_VAR.Var:elink..
:h2 res=1078 id=W_ASSEMBLER.Assembler
:i1.Assembler
:p.:hp2.Assembler:ehp2. (directive) &colon. D&ea.clare une routine &ea.crite enti&eg.rement en assembleur &colon. son corps est un bloc Asm ... End.
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function Nom(...) &colon. Type; Assembler;
Asm
  ...
End;
:exmp.
:p.:hp7.Remarques:ehp7.
:p.Le r&ea.sultat d'une fonction se rend dans EAX. Une routine Assembler peut avoir des constantes locales.
:p.:hp7.Exemple:ehp7.
:xmp.
Function Lire &colon. LongInt; Assembler;
Asm
  mov eax, 42
End;
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=W_ASM.Asm:elink..
:h2 res=1079 id=W_CDECL.Cdecl
:i1.Cdecl
:p.:hp2.Cdecl:ehp2. (directive) &colon. Convention d'appel du C &colon. param&eg.tres de droite &ag. gauche, pile nettoy&ea.e par l'appelant.
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function F(A, B &colon. LongInt) &colon. LongInt; Cdecl;
:exmp.
:p.:hp7.Remarques:ehp7.
:p.Voir :link reftype=hd refid=W_STDCALL.Stdcall:elink..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=W_STDCALL.Stdcall:elink..
:h2 res=1080 id=W_EXPORT.Export
:i1.Export
:p.:hp2.Export:ehp2. (directive) &colon. Marque une routine destin&ea.e &ag. &ec.tre export&ea.e (Turbo Pascal pour Windows).
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure P; Export;
:exmp.
:p.:hp7.Remarques:ehp7.
:p.Accept&ea. et sans effet &colon. les exportations d'une DLL se d&ea.clarent par Exports.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=W_EXPORTS.Exports:elink..
:h2 res=1081 id=W_EXTERNAL.External
:i1.External
:p.:hp2.External:ehp2. (directive) &colon. D&ea.clare une routine dont le code est dans une DLL &colon. External 'NOMDLL' [Name 'NomExporte']. C'est ainsi qu'un programme appelle l'API d'OS/2.
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function Nom(Parametres) &colon. Type; External 'DLL';
Function Nom(Parametres) &colon. Type; External 'DLL' Name 'NomDansLaDll';
:exmp.
:p.:hp7.Remarques:ehp7.
:p.Le nom de la DLL s'&ea.crit sans .DLL ('PMWIN', 'DOSCALLS', 'PMGPI'). L'importation se fait par nom ; sans Name, le nom Pascal est utilis&ea.. Les param&eg.tres doivent &ec.tre des valeurs de 32 bits (LongInt) &colon. passez les adresses par LongInt(@Variable). Voir :link reftype=hd refid=A_D_CLARER_UNE_FONCTION_EXTERNAL.D&ea.clarer une fonction External:elink..
:p.:hp7.Exemple:ehp7.
:xmp.
Function DosSleep(Ms &colon. LongInt) &colon. LongInt; External 'DOSCALLS';
Function KTaskCtl(Op, P1, P2, P3 &colon. LongInt) &colon. LongInt; External 'DOSCALLS' Name 'KrnTaskCtl';
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=W_NAME.Name:elink., :link reftype=hd refid=W_LIBRARY.Library:elink., :link reftype=hd refid=A_APPELER_L_API_D_OS_2.Appeler l'API d'OS/2:elink..
:h2 res=1082 id=W_FAR.Far
:i1.Far
:p.:hp2.Far:ehp2. (directive) &colon. Mod&eg.le d'appel lointain (mode r&ea.el 16 bits).
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure P; Far;
:exmp.
:p.:hp7.Remarques:ehp7.
:p.Accept&ea. et sans effet en 32 bits.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=W_NEAR.Near:elink..
:h2 res=1083 id=W_FORWARD.Forward
:i1.Forward
:p.:hp2.Forward:ehp2. (directive) &colon. Annonce une routine dont le corps est &ea.crit plus loin (pour deux routines qui s'appellent l'une l'autre).
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure Nom(Parametres); Forward;
:exmp.
:p.:hp7.Remarques:ehp7.
:p.Le corps se d&ea.clare ensuite avec le m&ec.me en-t&ec.te.
:p.:hp7.Exemple:ehp7.
:xmp.
Procedure B; Forward;
Procedure A; Begin B; End;
Procedure B; Begin WriteLn('B'); End;
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=W_PROCEDURE.Procedure:elink..
:h2 res=1084 id=W_INDEX.Index
:i1.Index
:p.:hp2.Index:ehp2. (directive) &colon. Dans Exports, donne l'ordinal d'une routine export&ea.e.
:p.:hp7.Syntaxe:ehp7.
:xmp.
Exports Routine Index N Name 'Nom';
:exmp.
:p.:hp7.Remarques:ehp7.
:p.Les programmes importent par nom ; l'ordinal sert aux programmes LX d'OS/2 d'origine (DOSCALLS par ordinal).
:p.:hp7.Exemple:ehp7.
:xmp.
Exports
  Sock_Init Index 26 Name 'sock_init';
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=W_EXPORTS.Exports:elink., :link reftype=hd refid=W_NAME.Name:elink..
:h2 res=1085 id=W_INTERRUPT.Interrupt
:i1.Interrupt
:p.:hp2.Interrupt:ehp2. (directive) &colon. D&ea.clare une routine de traitement d'interruption (sauvegarde de tous les registres, retour par IRET).
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure Gestion; Interrupt;
:exmp.
:p.:hp7.Remarques:ehp7.
:p.Utile seulement dans le noyau (-COS2KRNL) ; un programme -COS2 n'installe pas de gestionnaire d'interruption.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_SETINTVEC.SetIntVec:elink..
:h2 res=1086 id=W_NAME.Name
:i1.Name
:p.:hp2.Name:ehp2. (directive) &colon. Apr&eg.s External, donne le nom de la routine dans la DLL ; dans Exports, donne son nom export&ea..
:p.:hp7.Syntaxe:ehp7.
:xmp.
External 'DLL' Name 'NomExterne'
Exports Routine Name 'NomExterne';
:exmp.
:p.:hp7.Remarques:ehp7.
:p.Le nom est sensible aux majuscules dans la table des exportations.
:p.:hp7.Exemple:ehp7.
:xmp.
Function KSes(Op, P1, P2 &colon. LongInt) &colon. LongInt; External 'DOSCALLS' Name 'KrnSesCtl';
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=W_EXTERNAL.External:elink., :link reftype=hd refid=W_EXPORTS.Exports:elink., :link reftype=hd refid=W_INDEX.Index:elink..
:h2 res=1087 id=W_NEAR.Near
:i1.Near
:p.:hp2.Near:ehp2. (directive) &colon. Mod&eg.le d'appel proche (mode r&ea.el 16 bits).
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure P; Near;
:exmp.
:p.:hp7.Remarques:ehp7.
:p.Accept&ea. et sans effet en 32 bits.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=W_FAR.Far:elink..
:h2 res=1088 id=W_NOSTACKFRAME.Nostackframe
:i1.Nostackframe
:p.:hp2.Nostackframe:ehp2. (directive) &colon. Routine assembleur sans cadre de pile (Free Pascal).
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure P; Assembler; Nostackframe;
:exmp.
:p.:hp7.Remarques:ehp7.
:p.Accept&ea..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=W_ASSEMBLER.Assembler:elink..
:h2 res=1089 id=W_OTHERWISE.Otherwise
:i1.Otherwise
:p.:hp2.Otherwise:ehp2. (directive) &colon. Synonyme de Else dans un Case (Pascal ISO et Apple).
:p.:hp7.Syntaxe:ehp7.
:xmp.
Case X Of ... Otherwise Instructions End;
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=W_CASE.Case:elink..
:h2 res=1090 id=W_OUT.Out
:i1.Out
:p.:hp2.Out:ehp2. (directive) &colon. Mode de passage d'un param&eg.tre de sortie (Free Pascal) &colon. comme Var, mais la valeur d'entr&ea.e n'est pas utilis&ea.e.
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure P(Out X &colon. LongInt);
:exmp.
:p.:hp7.Exemple:ehp7.
:xmp.
Procedure Lire(Out N &colon. LongInt);
Begin N &colon.= 42; End;
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=W_VAR.Var:elink., :link reftype=hd refid=L_PROC_DURES_ET_FONCTIONS.Proc&ea.dures et fonctions:elink..
:h2 res=1091 id=W_OVERLOAD.Overload
:i1.Overload
:p.:hp2.Overload:ehp2. (directive) &colon. Dans Free Pascal, permet plusieurs routines de m&ec.me nom avec des param&eg.tres diff&ea.rents.
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure P(A &colon. LongInt); Overload;
:exmp.
:p.:hp7.Remarques:ehp7.
:p.Accept&ea. comme directive, mais OS2PC ne surcharge pas &colon. deux routines de m&ec.me nom sont refus&ea.es (&laquo. identificateur d&ea.j&ag. d&ea.clar&ea. &raquo.). Donnez-leur des noms diff&ea.rents (PInt, PStr).
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=W_PROCEDURE.Procedure:elink..
:h2 res=1092 id=W_PRIVATE.Private
:i1.Private
:p.:hp2.Private:ehp2. (directive) &colon. Dans un Object, marque les d&ea.clarations priv&ea.es.
:p.:hp7.Syntaxe:ehp7.
:xmp.
Private
:exmp.
:p.:hp7.Remarques:ehp7.
:p.Accept&ea. et sans effet (objets sans m&ea.thodes sur la cible OS/2).
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=W_OBJECT.Object:elink., :link reftype=hd refid=W_PUBLIC.Public:elink..
:h2 res=1093 id=W_PUBLIC.Public
:i1.Public
:p.:hp2.Public:ehp2. (directive) &colon. Dans un Object, marque les d&ea.clarations publiques.
:p.:hp7.Syntaxe:ehp7.
:xmp.
Public
:exmp.
:p.:hp7.Remarques:ehp7.
:p.Accept&ea. et sans effet.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=W_OBJECT.Object:elink., :link reftype=hd refid=W_PRIVATE.Private:elink..
:h2 res=1094 id=W_RESULT.Result
:i1.Result
:p.:hp2.Result:ehp2. (directive) &colon. Dans une fonction, variable implicite qui contient le r&ea.sultat (Free Pascal, Delphi).
:p.:hp7.Syntaxe:ehp7.
:xmp.
Result &colon.= Valeur;
:exmp.
:p.:hp7.Remarques:ehp7.
:p.&Ea.quivaut &ag. affecter le nom de la fonction, mais Result peut aussi &ec.tre lu sans provoquer d'appel r&ea.cursif.
:p.:hp7.Exemple:ehp7.
:xmp.
Function Somme(A, B &colon. LongInt) &colon. LongInt;
Begin
  Result &colon.= A;
  Result &colon.= Result + B;
End;
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=W_FUNCTION.Function:elink., :link reftype=hd refid=R_EXIT.Exit:elink..
:h2 res=1095 id=W_STDCALL.Stdcall
:i1.Stdcall
:p.:hp2.Stdcall:ehp2. (directive) &colon. Convention d'appel de Win32 &colon. param&eg.tres empil&ea.s de droite &ag. gauche, pile nettoy&ea.e par la routine appel&ea.e. WinApi et Safecall sont des synonymes.
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function F(A, B &colon. LongInt) &colon. LongInt; Stdcall;
:exmp.
:p.:hp7.Remarques:ehp7.
:p.Sans directive, OS2PC empile les param&eg.tres de gauche &ag. droite et l'appelant nettoie la pile ; c'est la convention des DLL d'OS2-Zero, toutes compil&ea.es par OS2PC &colon. d&ea.clarez-les sans directive. Stdcall et Cdecl servent aux fonctions de rappel attendues par du code &ea.crit ailleurs.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=W_CDECL.Cdecl:elink., :link reftype=hd refid=W_EXTERNAL.External:elink..
:h2 res=1096 id=W_VIRTUAL.Virtual
:i1.Virtual
:p.:hp2.Virtual:ehp2. (directive) &colon. Marque une m&ea.thode virtuelle d'un objet.
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure Dessiner; Virtual;
:exmp.
:p.:hp7.Remarques:ehp7.
:p.Accept&ea. par l'analyseur ; les m&ea.thodes ne sont pas prises en charge par la cible OS/2.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=W_OBJECT.Object:elink..
:h1 res=1097 id=U_UNIT_S.Unit&ea.s
:i1.Unit&ea.s
:i1.Uses (unit&ea.s)
:p.Une unit&ea. regroupe des constantes, des types, des proc&ea.dures et des fonctions. OS2PC conna&ic.t les unit&ea.s suivantes (System est toujours pr&ea.sente ; les autres se nomment dans Uses) &colon.
:ul compact.
:li.:link reftype=hd refid=U_SYSTEM.System:elink.
:li.:link reftype=hd refid=U_CRT.Crt:elink.
:li.:link reftype=hd refid=U_DOS.Dos:elink.
:li.:link reftype=hd refid=U_STRINGS.Strings:elink.
:li.:link reftype=hd refid=U_WINDOS.WinDos:elink.
:li.:link reftype=hd refid=U_PRINTER.Printer:elink.
:li.:link reftype=hd refid=U_OVERLAY.Overlay:elink.
:li.:link reftype=hd refid=U_OBJECTS.Objects:elink.
:li.:link reftype=hd refid=U_GRAPH.Graph:elink.
:li.:link reftype=hd refid=U_GRAPH3.Graph3:elink.
:li.:link reftype=hd refid=U_TURBO3.Turbo3:elink.
:li.:link reftype=hd refid=U_MSGRAPH.MSGraph:elink.
:li.:link reftype=hd refid=U_SANE.SANE:elink.
:li.:link reftype=hd refid=U_TRANSCEND.Transcend:elink.
:eul.
:p.Les unit&ea.s utilisables dans un programme OS2-Zero sont :hp2.System, Crt, Dos, Strings et Printer:ehp2. ; Overlay, WinDos et Turbo3 sont accept&ea.es pour compiler d'anciens sources (sans routines utiles) ; Objects, Graph, Graph3 et MSGraph se compilent mais ne fonctionnent pas sous OS2-Zero ; SANE et TRANSCEND sont celles du mode Apple Pascal (SANE rend des r&ea.sultats faux).
:p.Un programme ne peut pas utiliser une unit&ea. &ea.crite par vous &colon. voir :link reftype=hd refid=I_STRUCTURE_D_UNE_UNIT_.Structure d'une unit&ea.:elink..
:h2 res=1098 id=U_SYSTEM.Unit&ea. System
:i1.System
:i1.Unit&ea. System
:p.L'unit&ea. :hp2.System:ehp2. est toujours pr&ea.sente (sans Uses) &colon. entr&ea.es-sorties, fichiers, cha&ic.nes, conversions, calcul, m&ea.moire, contr&oc.le du programme.
:p.Ses routines sont produites directement par OS2PC (runtime int&ea.gr&ea. &ag. l'ex&ea.cutable) &colon. elles n'importent que DOSCALLS.DLL.
:p.:hp7.Proc&ea.dures et fonctions (101):ehp7.
:p.:link reftype=hd refid=R_ABS.Abs:elink., :link reftype=hd refid=R_ADDR.Addr:elink., :link reftype=hd refid=R_APPEND.Append:elink., :link reftype=hd refid=R_ARCTAN.ArcTan:elink., :link reftype=hd refid=R_ASSIGN.Assign:elink., :link reftype=hd refid=R_ASSIGNED.Assigned:elink., :link reftype=hd refid=R_BLOCKREAD.BlockRead:elink., :link reftype=hd refid=R_BLOCKWRITE.BlockWrite:elink., :link reftype=hd refid=R_BREAK.Break:elink., :link reftype=hd refid=R_CHDIR.ChDir:elink., :link reftype=hd refid=R_CHR.Chr:elink., :link reftype=hd refid=R_CLOSE.Close:elink., :link reftype=hd refid=R_COMPAREBYTE.CompareByte:elink., :link reftype=hd refid=R_CONCAT.Concat:elink., :link reftype=hd refid=R_CONTINUE.Continue:elink., :link reftype=hd refid=R_COPY.Copy:elink., :link reftype=hd refid=R_COS.Cos:elink., :link reftype=hd refid=R_CSEG.CSeg:elink., :link reftype=hd refid=R_DEC.Dec:elink., :link reftype=hd refid=R_DELETE.Delete:elink., :link reftype=hd refid=R_DISPOSE.Dispose:elink., :link reftype=hd refid=R_DSEG.DSeg:elink., :link reftype=hd refid=R_EOF.Eof:elink., :link reftype=hd refid=R_EOLN.Eoln:elink., :link reftype=hd refid=R_ERASE.Erase:elink., :link reftype=hd refid=R_EXCEPTOBJECT.ExceptObject:elink., :link reftype=hd refid=R_EXCLUDE.Exclude:elink., :link reftype=hd refid=R_EXIT.Exit:elink., :link reftype=hd refid=R_EXP.Exp:elink., :link reftype=hd refid=R_FILEPOS.FilePos:elink., :link reftype=hd refid=R_FILESIZE.FileSize:elink., :link reftype=hd refid=R_FILLCHAR.FillChar:elink., :link reftype=hd refid=R_FLUSH.Flush:elink., :link reftype=hd refid=R_FRAC.Frac:elink., :link reftype=hd refid=R_FREEMEM.FreeMem:elink., :link reftype=hd refid=R_GETDIR.GetDir:elink., :link reftype=hd refid=R_GETMEM.GetMem:elink., :link reftype=hd refid=R_HALT.Halt:elink., :link reftype=hd refid=R_HI.Hi:elink., :link reftype=hd refid=R_HIGH.High:elink., :link reftype=hd refid=R_INC.Inc:elink., :link reftype=hd refid=R_INCLUDE.Include:elink., :link reftype=hd refid=R_INSERT.Insert:elink., :link reftype=hd refid=R_INT.Int:elink., :link reftype=hd refid=R_IORESULT.IOResult:elink., :link reftype=hd refid=R_LENGTH.Length:elink., :link reftype=hd refid=R_LN.Ln:elink., :link reftype=hd refid=R_LO.Lo:elink., :link reftype=hd refid=R_LOW.Low:elink., :link reftype=hd refid=R_MARK.Mark:elink., :link reftype=hd refid=R_MAXAVAIL.MaxAvail:elink., :link reftype=hd refid=R_MEM.Mem:elink., :link reftype=hd refid=R_MEMAVAIL.MemAvail:elink., :link reftype=hd refid=R_MKDIR.MkDir:elink., :link reftype=hd refid=R_MOVE.Move:elink., :link reftype=hd refid=R_NEW.New:elink., :link reftype=hd refid=R_ODD.Odd:elink., :link reftype=hd refid=R_OFS.Ofs:elink., :link reftype=hd refid=R_ORD.Ord:elink., :link reftype=hd refid=R_PARAMCOUNT.ParamCount:elink., :link reftype=hd refid=R_PARAMSTR.ParamStr:elink., :link reftype=hd refid=R_PI.Pi:elink., :link reftype=hd refid=R_PORT.Port:elink., :link reftype=hd refid=R_POS.Pos:elink., :link reftype=hd refid=R_PRED.Pred:elink., :link reftype=hd refid=R_PTR.Ptr:elink., :link reftype=hd refid=R_RANDOM.Random:elink., :link reftype=hd refid=R_RANDOMIZE.Randomize:elink., :link reftype=hd refid=R_READ.Read:elink., :link reftype=hd refid=R_READLN.ReadLn:elink., :link reftype=hd refid=R_REALLOCMEM.ReallocMem:elink., :link reftype=hd refid=R_RELEASE.Release:elink., :link reftype=hd refid=R_RENAME.Rename:elink., :link reftype=hd refid=R_RESET.Reset:elink., :link reftype=hd refid=R_REWRITE.Rewrite:elink., :link reftype=hd refid=R_RMDIR.RmDir:elink., :link reftype=hd refid=R_ROUND.Round:elink., :link reftype=hd refid=R_RUNERROR.RunError:elink., :link reftype=hd refid=R_SEEK.Seek:elink., :link reftype=hd refid=R_SEEKEOF.SeekEof:elink., :link reftype=hd refid=R_SEEKEOLN.SeekEoln:elink., :link reftype=hd refid=R_SEG.Seg:elink., :link reftype=hd refid=R_SETLENGTH.SetLength:elink., :link reftype=hd refid=R_SETTEXTBUF.SetTextBuf:elink., :link reftype=hd refid=R_SIN.Sin:elink., :link reftype=hd refid=R_SIZEOF.SizeOf:elink., :link reftype=hd refid=R_SPTR.SPtr:elink., :link reftype=hd refid=R_SQR.Sqr:elink., :link reftype=hd refid=R_SQRT.Sqrt:elink., :link reftype=hd refid=R_SSEG.SSeg:elink., :link reftype=hd refid=R_STR.Str:elink., :link reftype=hd refid=R_SUCC.Succ:elink., :link reftype=hd refid=R_SWAP.Swap:elink., :link reftype=hd refid=R_TEST8087.Test8087:elink., :link reftype=hd refid=R_TRUNC.Trunc:elink., :link reftype=hd refid=R_TRUNCATE.Truncate:elink., :link reftype=hd refid=R_TYPEOF.TypeOf:elink., :link reftype=hd refid=R_UPCASE.UpCase:elink., :link reftype=hd refid=R_VAL.Val:elink., :link reftype=hd refid=R_WRITE.Write:elink., :link reftype=hd refid=R_WRITELN.WriteLn:elink..
:h3 res=1099 id=R_ABS.Abs
:i1.Abs
:p.:hp2.Abs:ehp2. (fonction de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function Abs(X) &colon. TypeDeX;
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.X:ehp2.
:pd.expression num&ea.rique
:eparml.
:p.:hp7.Valeur rendue:ehp7.
:p.|X|, du m&ec.me type que X.
:p.:hp7.Description:ehp7.
:p.Rend la valeur absolue d'un entier ou d'un r&ea.el.
:p.:hp7.Exemple:ehp7.
:xmp.
WriteLn(Abs(-7));        { 7 }
WriteLn(Abs(-2.5)&colon.0&colon.1);  { 2.5 }
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_SQR.Sqr:elink., :link reftype=hd refid=R_SQRT.Sqrt:elink..
:h3 res=1100 id=R_ADDR.Addr
:i1.Addr
:p.:hp2.Addr:ehp2. (fonction de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function Addr(X) &colon. Pointer;
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.X:ehp2.
:pd.variable, proc&ea.dure ou fonction
:eparml.
:p.:hp7.Valeur rendue:ehp7.
:p.Un pointeur 32 bits.
:p.:hp7.Description:ehp7.
:p.Rend l'adresse de la variable ou de la routine X ; &ea.quivaut &ag. l'op&ea.rateur @.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Pour passer une adresse &ag. l'API d'OS/2, &ea.crivez LongInt(@X) &colon. voir :link reftype=hd refid=A_PARAM_TRES_32_BITS_ET_ADRESSES.Param&eg.tres 32 bits et adresses:elink..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_PTR.Ptr:elink., :link reftype=hd refid=R_OFS.Ofs:elink., :link reftype=hd refid=T_POINTER.Pointer:elink..
:h3 res=1101 id=R_APPEND.Append
:i1.Append
:p.:hp2.Append:ehp2. (proc&ea.dure de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure Append(Var F &colon. Text);
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.F:ehp2.
:pd.fichier texte associ&ea. par Assign
:eparml.
:p.:hp7.Description:ehp7.
:p.Ouvre un fichier texte existant en &ea.criture, positionn&ea. &ag. sa fin &colon. les WriteLn suivants ajoutent des lignes.
:p.:hp7.Exemple:ehp7.
:xmp.
Var F &colon. Text;
Begin
  Assign(F, 'D&colon.\JOURNAL.TXT');
  {$I-} Append(F); {$I+}
  If IOResult <> 0 Then Rewrite(F);
  WriteLn(F, 'Nouvelle entr'#130'e');
  Close(F);
End.
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_REWRITE.Rewrite:elink., :link reftype=hd refid=R_RESET.Reset:elink., :link reftype=hd refid=T_TEXT.Text:elink..
:h3 res=1102 id=R_ARCTAN.ArcTan
:i1.ArcTan
:p.:hp2.ArcTan:ehp2. (fonction de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function ArcTan(X &colon. Real) &colon. Real;
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.X:ehp2.
:pd.nombre r&ea.el
:eparml.
:p.:hp7.Valeur rendue:ehp7.
:p.L'angle en radians.
:p.:hp7.Description:ehp7.
:p.Rend l'arc tangente de X, en radians, entre -Pi/2 et Pi/2.
:p.:hp7.Exemple:ehp7.
:xmp.
WriteLn(4 * ArcTan(1)&colon.0&colon.10);   { 3.1415926536 }
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_SIN.Sin:elink., :link reftype=hd refid=R_COS.Cos:elink., :link reftype=hd refid=R_PI.Pi:elink..
:h3 res=1103 id=R_ASSIGN.Assign
:i1.Assign
:p.:hp2.Assign:ehp2. (proc&ea.dure de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure Assign(Var F; Nom &colon. String);
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.F:ehp2.
:pd.variable fichier, ferm&ea.e
:pt.:hp2.Nom:ehp2.
:pd.nom du fichier &colon. [unit&ea.&colon.][chemin]nom, par exemple C&colon.\DONNEES\LISTE.TXT
:eparml.
:p.:hp7.Description:ehp7.
:p.Associe le nom d'un fichier externe &ag. la variable fichier F (Text, File ou File Of T). Assign n'ouvre rien &colon. il faut ensuite :link reftype=hd refid=R_RESET.Reset:elink., :link reftype=hd refid=R_REWRITE.Rewrite:elink. ou :link reftype=hd refid=R_APPEND.Append:elink.. Un nom vide d&ea.signe l'entr&ea.e ou la sortie standard.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Les noms suivent les r&eg.gles du syst&eg.me de fichiers de l'unit&ea. (8.3 sur FAT et sur le CD-ROM, noms longs sur HPFS, NTFS et FAT32). Les noms de p&ea.riph&ea.riques CON, NUL, PRN et COM1 sont reconnus par le noyau.
:p.:hp7.Exemple:ehp7.
:xmp.
Var F &colon. Text;
Begin
  Assign(F, 'C&colon.\NOTES.TXT');
  Rewrite(F);
  WriteLn(F, 'Premi'#138're ligne');
  Close(F);
End.
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_RESET.Reset:elink., :link reftype=hd refid=R_REWRITE.Rewrite:elink., :link reftype=hd refid=R_APPEND.Append:elink., :link reftype=hd refid=R_CLOSE.Close:elink., :link reftype=hd refid=R_ERASE.Erase:elink., :link reftype=hd refid=R_RENAME.Rename:elink..
:h3 res=1104 id=R_ASSIGNED.Assigned
:i1.Assigned
:p.:hp2.Assigned:ehp2. (fonction de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function Assigned(P &colon. Pointer) &colon. Boolean;
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.P:ehp2.
:pd.pointeur ou variable proc&ea.durale
:eparml.
:p.:hp7.Valeur rendue:ehp7.
:p.P <> Nil.
:p.:hp7.Description:ehp7.
:p.Rend True si le pointeur (ou la variable proc&ea.durale) P n'est pas Nil.
:p.:hp7.Exemple:ehp7.
:xmp.
If Assigned(Tampon) Then FreeMem(Tampon, Taille);
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=W_NIL.Nil:elink., :link reftype=hd refid=R_NEW.New:elink..
:h3 res=1105 id=R_BLOCKREAD.BlockRead
:i1.BlockRead
:p.:hp2.BlockRead:ehp2. (proc&ea.dure de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure BlockRead(Var F &colon. File; Var Tampon; Nombre &colon. Word [; Var Lus &colon. Word]);
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.F:ehp2.
:pd.fichier non typ&ea. ouvert par Reset
:pt.:hp2.Tampon:ehp2.
:pd.variable qui re&cc.oit les donn&ea.es
:pt.:hp2.Nombre:ehp2.
:pd.nombre d'enregistrements demand&ea.s
:pt.:hp2.Lus:ehp2.
:pd.facultatif &colon. nombre lu (Word, Integer ou LongInt)
:eparml.
:p.:hp7.Description:ehp7.
:p.Lit au plus Nombre enregistrements d'un fichier non typ&ea. dans Tampon. Si Lus est donn&ea., il re&cc.oit le nombre d'enregistrements r&ea.ellement lus (moins que Nombre en fin de fichier) ; sinon une lecture incompl&eg.te est une erreur (100).
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Avec Reset(F, 1), les enregistrements sont des octets. Lire de grands blocs (4 Ko et plus) est beaucoup plus rapide que lire octet par octet &colon. chaque appel devient un DosRead.
:p.:hp7.Exemple:ehp7.
:xmp.
Var F &colon. File; Buf &colon. Array[0..4095] Of Byte; N &colon. LongInt; Total &colon. LongInt;
Begin
  Assign(F, 'C&colon.\OS2KRNL'); Reset(F, 1); Total &colon.= 0;
  Repeat
    BlockRead(F, Buf, SizeOf(Buf), N);
    Total &colon.= Total + N;
  Until N = 0;
  Close(F);
  WriteLn(Total, ' octets lus');
End.
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_BLOCKWRITE.BlockWrite:elink., :link reftype=hd refid=R_RESET.Reset:elink., :link reftype=hd refid=T_FILE__TYPE_.File:elink..
:h3 res=1106 id=R_BLOCKWRITE.BlockWrite
:i1.BlockWrite
:p.:hp2.BlockWrite:ehp2. (proc&ea.dure de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure BlockWrite(Var F &colon. File; Var Tampon; Nombre &colon. Word [; Var Ecrits &colon. Word]);
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.F:ehp2.
:pd.fichier non typ&ea. ouvert
:pt.:hp2.Tampon:ehp2.
:pd.donn&ea.es &ag. &ea.crire
:pt.:hp2.Nombre:ehp2.
:pd.nombre d'enregistrements
:pt.:hp2.Ecrits:ehp2.
:pd.facultatif &colon. nombre &ea.crit
:eparml.
:p.:hp7.Description:ehp7.
:p.&Ea.crit Nombre enregistrements de Tampon dans un fichier non typ&ea.. Ecrits re&cc.oit le nombre &ea.crit (moins que Nombre si le disque est plein).
:p.:hp7.Exemple:ehp7.
:xmp.
Assign(G, 'D&colon.\COPIE.BIN'); Rewrite(G, 1);
BlockWrite(G, Buf, N);
Close(G);
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_BLOCKREAD.BlockRead:elink., :link reftype=hd refid=R_REWRITE.Rewrite:elink..
:h3 res=1107 id=R_BREAK.Break
:i1.Break
:p.:hp2.Break:ehp2. (proc&ea.dure de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure Break;
:exmp.
:p.:hp7.Description:ehp7.
:p.Sort imm&ea.diatement de la boucle For, While ou Repeat la plus proche.
:p.:hp7.Exemple:ehp7.
:xmp.
For I &colon.= 1 To 100 Do
Begin
  If T[I] = 0 Then Break;
  Inc(Somme, T[I]);
End;
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_CONTINUE.Continue:elink., :link reftype=hd refid=R_EXIT.Exit:elink., :link reftype=hd refid=W_FOR.For:elink..
:h3 res=1108 id=R_CHDIR.ChDir
:i1.ChDir
:p.:hp2.ChDir:ehp2. (proc&ea.dure de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure ChDir(Chemin &colon. String);
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.Chemin:ehp2.
:pd.r&ea.pertoire, par exemple C&colon.\OS2 ou ..
:eparml.
:p.:hp7.Description:ehp7.
:p.Change le r&ea.pertoire courant ; si Chemin commence par une lettre d'unit&ea., l'unit&ea. courante change aussi.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sous {$I-}, IOResult vaut 3 si le chemin n'existe pas.
:p.:hp7.Exemple:ehp7.
:xmp.
{$I-} ChDir('C&colon.\TRAVAIL'); {$I+}
If IOResult <> 0 Then WriteLn('R'#130'pertoire absent');
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_GETDIR.GetDir:elink., :link reftype=hd refid=R_MKDIR.MkDir:elink., :link reftype=hd refid=R_RMDIR.RmDir:elink..
:h3 res=1109 id=R_CHR.Chr
:i1.Chr
:p.:hp2.Chr:ehp2. (fonction de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function Chr(N &colon. Byte) &colon. Char;
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.N:ehp2.
:pd.code du caract&eg.re
:eparml.
:p.:hp7.Valeur rendue:ehp7.
:p.Le caract&eg.re.
:p.:hp7.Description:ehp7.
:p.Rend le caract&eg.re de code N (0 &ag. 255). La notation #N est la forme constante &colon. Chr(13) = #13.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Les accents de la page de codes 850 s'&ea.crivent par leur code &colon. Chr(130) ou #130 = &ea., #138 = &eg., #133 = &ag., #135 = &cc..
:p.:hp7.Exemple:ehp7.
:xmp.
WriteLn('Caf', Chr(130));   { Cafe avec e accent aigu }
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_ORD.Ord:elink., :link reftype=hd refid=T_CHAR.Char:elink..
:h3 res=1110 id=R_CLOSE.Close
:i1.Close
:p.:hp2.Close:ehp2. (proc&ea.dure de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure Close(Var F);
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.F:ehp2.
:pd.variable fichier ouverte
:eparml.
:p.:hp7.Description:ehp7.
:p.Vide les tampons et ferme le fichier F. Le fichier reste associ&ea. &ag. son nom (on peut le rouvrir par Reset). Fermer un fichier qui n'est pas ouvert donne l'erreur 103.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Les fichiers ouverts sont ferm&ea.s par le noyau &ag. la fin du processus, mais le dernier tampon d'un fichier texte n'est &ea.crit que par Close (ou :link reftype=hd refid=R_FLUSH.Flush:elink.) &colon. fermez toujours vos fichiers.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_RESET.Reset:elink., :link reftype=hd refid=R_REWRITE.Rewrite:elink., :link reftype=hd refid=R_FLUSH.Flush:elink..
:h3 res=1111 id=R_COMPAREBYTE.CompareByte
:i1.CompareByte
:p.:hp2.CompareByte:ehp2. (fonction de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function CompareByte(Var Buf1, Buf2; N &colon. LongInt) &colon. LongInt;
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.Buf1, Buf2:ehp2.
:pd.zones compar&ea.es
:pt.:hp2.N:ehp2.
:pd.nombre d'octets
:eparml.
:p.:hp7.Valeur rendue:ehp7.
:p.0 si les N octets sont &ea.gaux, sinon la diff&ea.rence des premiers octets diff&ea.rents (n&ea.gative si Buf1 est plus petit).
:p.:hp7.Description:ehp7.
:p.Compare N octets de deux zones de m&ea.moire (fonction de Free Pascal).
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_MOVE.Move:elink., :link reftype=hd refid=R_FILLCHAR.FillChar:elink..
:h3 res=1112 id=R_CONCAT.Concat
:i1.Concat
:p.:hp2.Concat:ehp2. (fonction de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function Concat(S1, S2 [, S3, ...] &colon. String) &colon. String;
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.S1...:ehp2.
:pd.cha&ic.nes ou caract&eg.res
:eparml.
:p.:hp7.Valeur rendue:ehp7.
:p.La cha&ic.ne jointe (coup&ea.e &ag. 255 caract&eg.res pour une String).
:p.:hp7.Description:ehp7.
:p.Rend la concat&ea.nation de ses param&eg.tres ; &ea.quivaut &ag. l'op&ea.rateur +.
:p.:hp7.Exemple:ehp7.
:xmp.
S &colon.= Concat('OS', '2', '-Zero');   { comme 'OS' + '2' + '-Zero' }
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_COPY.Copy:elink., :link reftype=hd refid=R_INSERT.Insert:elink..
:h3 res=1113 id=R_CONTINUE.Continue
:i1.Continue
:p.:hp2.Continue:ehp2. (proc&ea.dure de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure Continue;
:exmp.
:p.:hp7.Description:ehp7.
:p.Passe directement &ag. l'it&ea.ration suivante de la boucle la plus proche.
:p.:hp7.Exemple:ehp7.
:xmp.
For I &colon.= 1 To 10 Do
Begin
  If Odd(I) Then Continue;
  WriteLn(I);   { nombres pairs }
End;
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_BREAK.Break:elink., :link reftype=hd refid=W_WHILE.While:elink..
:h3 res=1114 id=R_COPY.Copy
:i1.Copy
:p.:hp2.Copy:ehp2. (fonction de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function Copy(S &colon. String; Index, Nombre &colon. Integer) &colon. String;
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.S:ehp2.
:pd.cha&ic.ne source
:pt.:hp2.Index:ehp2.
:pd.position du premier caract&eg.re
:pt.:hp2.Nombre:ehp2.
:pd.nombre de caract&eg.res
:eparml.
:p.:hp7.Valeur rendue:ehp7.
:p.La sous-cha&ic.ne.
:p.:hp7.Description:ehp7.
:p.Rend la sous-cha&ic.ne de S qui commence au caract&eg.re Index (le premier est 1) et compte au plus Nombre caract&eg.res. Si Index d&ea.passe la longueur, le r&ea.sultat est vide ; s'il reste moins de Nombre caract&eg.res, Copy rend ce qui reste.
:p.:hp7.Exemple:ehp7.
:xmp.
S &colon.= 'Bonjour';
WriteLn(Copy(S, 4, 4));     { jour }
WriteLn(Copy(S, 5, 100));   { our }
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_DELETE.Delete:elink., :link reftype=hd refid=R_INSERT.Insert:elink., :link reftype=hd refid=R_POS.Pos:elink., :link reftype=hd refid=R_CONCAT.Concat:elink..
:h3 res=1115 id=R_COS.Cos
:i1.Cos
:p.:hp2.Cos:ehp2. (fonction de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function Cos(X &colon. Real) &colon. Real;
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.X:ehp2.
:pd.angle en radians
:eparml.
:p.:hp7.Valeur rendue:ehp7.
:p.Le cosinus.
:p.:hp7.Description:ehp7.
:p.Rend le cosinus de X (radians).
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_SIN.Sin:elink., :link reftype=hd refid=R_ARCTAN.ArcTan:elink., :link reftype=hd refid=R_PI.Pi:elink..
:h3 res=1116 id=R_CSEG.CSeg
:i1.CSeg
:p.:hp2.CSeg:ehp2. (fonction de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function CSeg &colon. Word;
:exmp.
:p.:hp7.Valeur rendue:ehp7.
:p.0 en 32 bits.
:p.:hp7.Description:ehp7.
:p.Segment de code (mode r&ea.el).
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_DSEG.DSeg:elink., :link reftype=hd refid=R_SSEG.SSeg:elink..
:h3 res=1117 id=R_DEC.Dec
:i1.Dec
:p.:hp2.Dec:ehp2. (proc&ea.dure de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure Dec(Var X [; N &colon. LongInt]);
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.X:ehp2.
:pd.variable ordinale ou pointeur
:pt.:hp2.N:ehp2.
:pd.pas, 1 par d&ea.faut
:eparml.
:p.:hp7.Description:ehp7.
:p.Retranche 1 (ou N) &ag. la variable X.
:p.:hp7.Exemple:ehp7.
:xmp.
Dec(Vies);
If Vies = 0 Then WriteLn('Partie perdue');
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_INC.Inc:elink., :link reftype=hd refid=R_PRED.Pred:elink..
:h3 res=1118 id=R_DELETE.Delete
:i1.Delete
:p.:hp2.Delete:ehp2. (proc&ea.dure de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure Delete(Var S &colon. String; Index, Nombre &colon. Integer);
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.S:ehp2.
:pd.cha&ic.ne modifi&ea.e
:pt.:hp2.Index:ehp2.
:pd.position du premier caract&eg.re supprim&ea.
:pt.:hp2.Nombre:ehp2.
:pd.nombre de caract&eg.res
:eparml.
:p.:hp7.Description:ehp7.
:p.Supprime Nombre caract&eg.res de S &ag. partir de la position Index.
:p.:hp7.Exemple:ehp7.
:xmp.
S &colon.= 'OS2-Zero';
Delete(S, 4, 1);   { 'OS2Zero' }
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_INSERT.Insert:elink., :link reftype=hd refid=R_COPY.Copy:elink..
:h3 res=1119 id=R_DISPOSE.Dispose
:i1.Dispose
:p.:hp2.Dispose:ehp2. (proc&ea.dure de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure Dispose(Var P &colon. ^T);
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.P:ehp2.
:pd.pointeur allou&ea. par New
:eparml.
:p.:hp7.Description:ehp7.
:p.Lib&eg.re une variable dynamique allou&ea.e par :link reftype=hd refid=R_NEW.New:elink.. P n'est pas remis &ag. Nil.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_NEW.New:elink., :link reftype=hd refid=R_FREEMEM.FreeMem:elink..
:h3 res=1120 id=R_DSEG.DSeg
:i1.DSeg
:p.:hp2.DSeg:ehp2. (fonction de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function DSeg &colon. Word;
:exmp.
:p.:hp7.Valeur rendue:ehp7.
:p.0 en 32 bits.
:p.:hp7.Description:ehp7.
:p.Segment de donn&ea.es (mode r&ea.el).
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_CSEG.CSeg:elink., :link reftype=hd refid=R_SSEG.SSeg:elink..
:h3 res=1121 id=R_EOF.Eof
:i1.Eof
:p.:hp2.Eof:ehp2. (fonction de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function Eof [(Var F)] &colon. Boolean;
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.F:ehp2.
:pd.fichier ouvert (texte, typ&ea. ou non typ&ea.)
:eparml.
:p.:hp7.Valeur rendue:ehp7.
:p.True &ag. la fin du fichier, False sinon.
:p.:hp7.Description:ehp7.
:p.Rend True quand la position du fichier est &ag. la fin (plus rien &ag. lire). Sans param&eg.tre, Eof s'applique &ag. l'entr&ea.e standard.
:p.:hp7.Exemple:ehp7.
:xmp.
While Not Eof(F) Do
Begin
  ReadLn(F, Ligne);
  Inc(N);
End;
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_EOLN.Eoln:elink., :link reftype=hd refid=R_SEEKEOF.SeekEof:elink., :link reftype=hd refid=R_READLN.ReadLn:elink..
:h3 res=1122 id=R_EOLN.Eoln
:i1.Eoln
:p.:hp2.Eoln:ehp2. (fonction de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function Eoln [(Var F &colon. Text)] &colon. Boolean;
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.F:ehp2.
:pd.fichier texte ouvert en lecture ; par d&ea.faut l'entr&ea.e standard
:eparml.
:p.:hp7.Valeur rendue:ehp7.
:p.True en fin de ligne.
:p.:hp7.Description:ehp7.
:p.Rend True si le prochain caract&eg.re du fichier texte est une fin de ligne (ou si la fin du fichier est atteinte).
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_EOF.Eof:elink., :link reftype=hd refid=R_SEEKEOLN.SeekEoln:elink., :link reftype=hd refid=R_READ.Read:elink..
:h3 res=1123 id=R_ERASE.Erase
:i1.Erase
:p.:hp2.Erase:ehp2. (proc&ea.dure de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure Erase(Var F);
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.F:ehp2.
:pd.variable fichier associ&ea.e par Assign
:eparml.
:p.:hp7.Description:ehp7.
:p.Supprime le fichier externe associ&ea. &ag. F. Le fichier doit &ec.tre ferm&ea..
:p.:hp7.Exemple:ehp7.
:xmp.
Assign(F, 'D&colon.\TEMP.TXT');
{$I-} Erase(F); {$I+}
If IOResult <> 0 Then WriteLn('Impossible de supprimer');
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_RENAME.Rename:elink., :link reftype=hd refid=R_ASSIGN.Assign:elink..
:h3 res=1124 id=R_EXCEPTOBJECT.ExceptObject
:i1.ExceptObject
:p.:hp2.ExceptObject:ehp2. (fonction de l'unit&ea. System)
:p.:hp8.Mode {$MODE OBJFPC}, {$MODE DELPHI} ou {$MODESWITCH EXCEPTIONS}.:ehp8.
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function ExceptObject &colon. Pointer;
:exmp.
:p.:hp7.Valeur rendue:ehp7.
:p.La valeur 32 bits pass&ea.e &ag. Raise.
:p.:hp7.Description:ehp7.
:p.Dans un bloc Except, rend la valeur donn&ea.e &ag. :link reftype=hd refid=W_RAISE.Raise:elink..
:p.:hp7.Exemple:ehp7.
:xmp.
{$MODE OBJFPC}
Begin
  Try
    Raise Pointer(1234);
  Except
    WriteLn('attrape ', LongInt(ExceptObject));   { attrape 1234 }
  End;
End.
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=W_RAISE.Raise:elink., :link reftype=hd refid=W_TRY.Try:elink., :link reftype=hd refid=W_EXCEPT.Except:elink..
:h3 res=1125 id=R_EXCLUDE.Exclude
:i1.Exclude
:p.:hp2.Exclude:ehp2. (proc&ea.dure de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure Exclude(Var S &colon. Set Of T; E &colon. T);
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.S:ehp2.
:pd.variable ensemble
:pt.:hp2.E:ehp2.
:pd.&ea.l&ea.ment
:eparml.
:p.:hp7.Description:ehp7.
:p.Retire l'&ea.l&ea.ment E de l'ensemble S (S &colon.= S - [E]).
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_INCLUDE.Include:elink., :link reftype=hd refid=W_SET.Set:elink..
:h3 res=1126 id=R_EXIT.Exit
:i1.Exit
:p.:hp2.Exit:ehp2. (proc&ea.dure de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure Exit;
:exmp.
:p.:hp7.Description:ehp7.
:p.Quitte tout de suite la proc&ea.dure ou la fonction en cours (le programme si elle est appel&ea.e dans le corps principal). Dans une fonction, affectez d'abord le r&ea.sultat (au nom de la fonction ou &ag. Result), puis appelez Exit.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.OS2PC accepte la forme Exit(Valeur) de Free Pascal, mais :hp2.la valeur n'est pas rendue:ehp2. (la fonction rend 0 &colon. v&ea.rifi&ea. sous OS2-Zero). &Ea.crivez Cherche &colon.= I; Exit; ou Result &colon.= I; Exit;.
:p.:hp7.Exemple:ehp7.
:xmp.
Function Cherche(X &colon. LongInt) &colon. LongInt;
Var I &colon. LongInt;
Begin
  Cherche &colon.= 0;
  For I &colon.= 1 To N Do
    If T[I] = X Then
    Begin
      Cherche &colon.= I;
      Exit;
    End;
End;
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_HALT.Halt:elink., :link reftype=hd refid=R_BREAK.Break:elink., :link reftype=hd refid=W_RESULT.Result:elink..
:h3 res=1127 id=R_EXP.Exp
:i1.Exp
:p.:hp2.Exp:ehp2. (fonction de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function Exp(X &colon. Real) &colon. Real;
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.X:ehp2.
:pd.exposant
:eparml.
:p.:hp7.Valeur rendue:ehp7.
:p.e puissance X.
:p.:hp7.Description:ehp7.
:p.Rend e (2,71828...) &ag. la puissance X.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Un r&ea.sultat trop grand (X > 709 environ) est un d&ea.bordement &colon. erreur 205.
:p.:hp7.Exemple:ehp7.
:xmp.
{ A puissance B, pour A > 0 }
P &colon.= Exp(B * Ln(A));
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_LN.Ln:elink..
:h3 res=1128 id=R_FILEPOS.FilePos
:i1.FilePos
:p.:hp2.FilePos:ehp2. (fonction de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function FilePos(Var F) &colon. LongInt;
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.F:ehp2.
:pd.fichier ouvert
:eparml.
:p.:hp7.Valeur rendue:ehp7.
:p.La position, 0 au d&ea.but.
:p.:hp7.Description:ehp7.
:p.Rend la position courante (num&ea.ro d'enregistrement) d'un fichier typ&ea. ou non typ&ea..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_SEEK.Seek:elink., :link reftype=hd refid=R_FILESIZE.FileSize:elink..
:h3 res=1129 id=R_FILESIZE.FileSize
:i1.FileSize
:p.:hp2.FileSize:ehp2. (fonction de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function FileSize(Var F) &colon. LongInt;
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.F:ehp2.
:pd.fichier ouvert
:eparml.
:p.:hp7.Valeur rendue:ehp7.
:p.Le nombre d'enregistrements.
:p.:hp7.Description:ehp7.
:p.Rend la taille d'un fichier typ&ea. ou non typ&ea., en nombre d'enregistrements (en octets pour un File ouvert par Reset(F, 1)).
:p.:hp7.Exemple:ehp7.
:xmp.
Assign(G, 'C&colon.\OS2KRNL'); Reset(G, 1);
WriteLn('Taille &colon. ', FileSize(G), ' octets');
Close(G);
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_FILEPOS.FilePos:elink., :link reftype=hd refid=R_SEEK.Seek:elink..
:h3 res=1130 id=R_FILLCHAR.FillChar
:i1.FillChar
:p.:hp2.FillChar:ehp2. (proc&ea.dure de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure FillChar(Var X; Nombre &colon. LongInt; Valeur &colon. Byte);
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.X:ehp2.
:pd.variable
:pt.:hp2.Nombre:ehp2.
:pd.nombre d'octets
:pt.:hp2.Valeur:ehp2.
:pd.octet (ou Char)
:eparml.
:p.:hp7.Description:ehp7.
:p.Remplit Nombre octets de X avec Valeur (octet ou caract&eg.re).
:p.:hp7.Exemple:ehp7.
:xmp.
FillChar(Ecran, SizeOf(Ecran), ' ');
FillChar(Compte, SizeOf(Compte), 0);
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_MOVE.Move:elink., :link reftype=hd refid=R_SIZEOF.SizeOf:elink..
:h3 res=1131 id=R_FLUSH.Flush
:i1.Flush
:p.:hp2.Flush:ehp2. (proc&ea.dure de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure Flush(Var F &colon. Text);
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.F:ehp2.
:pd.fichier texte ouvert par Rewrite ou Append
:eparml.
:p.:hp7.Description:ehp7.
:p.&Ea.crit sur le disque le tampon d'un fichier texte ouvert en &ea.criture, sans le fermer.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_CLOSE.Close:elink., :link reftype=hd refid=R_WRITE.Write:elink..
:h3 res=1132 id=R_FRAC.Frac
:i1.Frac
:p.:hp2.Frac:ehp2. (fonction de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function Frac(X &colon. Real) &colon. Real;
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.X:ehp2.
:pd.r&ea.el
:eparml.
:p.:hp7.Valeur rendue:ehp7.
:p.Frac(2.75) = 0.75.
:p.:hp7.Description:ehp7.
:p.Rend la partie fractionnaire de X &colon. X - Int(X).
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_INT.Int:elink..
:h3 res=1133 id=R_FREEMEM.FreeMem
:i1.FreeMem
:p.:hp2.FreeMem:ehp2. (proc&ea.dure de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure FreeMem(Var P &colon. Pointer [; Taille &colon. LongInt]);
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.P:ehp2.
:pd.pointeur du bloc
:pt.:hp2.Taille:ehp2.
:pd.taille donn&ea.e &ag. GetMem (facultative)
:eparml.
:p.:hp7.Description:ehp7.
:p.Lib&eg.re un bloc allou&ea. par :link reftype=hd refid=R_GETMEM.GetMem:elink..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_GETMEM.GetMem:elink., :link reftype=hd refid=R_DISPOSE.Dispose:elink..
:h3 res=1134 id=R_GETDIR.GetDir
:i1.GetDir
:p.:hp2.GetDir:ehp2. (proc&ea.dure de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure GetDir(Unite &colon. Byte; Var Chemin &colon. String);
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.Unite:ehp2.
:pd.0 &colon. unit&ea. courante, 1 &colon. A&colon., 2 &colon. B&colon., 3 &colon. C&colon....
:pt.:hp2.Chemin:ehp2.
:pd.re&cc.oit le chemin complet
:eparml.
:p.:hp7.Description:ehp7.
:p.Rend le r&ea.pertoire courant d'une unit&ea., avec la lettre d'unit&ea. (C&colon.\OS2).
:p.:hp7.Exemple:ehp7.
:xmp.
Var S &colon. String;
Begin
  GetDir(0, S);
  WriteLn('R'#130'pertoire courant &colon. ', S);
End.
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_CHDIR.ChDir:elink., :link reftype=hd refid=R_FEXPAND.FExpand:elink..
:h3 res=1135 id=R_GETMEM.GetMem
:i1.GetMem
:p.:hp2.GetMem:ehp2. (proc&ea.dure de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure GetMem(Var P &colon. Pointer; Taille &colon. LongInt);
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.P:ehp2.
:pd.pointeur
:pt.:hp2.Taille:ehp2.
:pd.taille en octets
:eparml.
:p.:hp7.Description:ehp7.
:p.Alloue un bloc de Taille octets et met son adresse dans P.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Un grand bloc vient de la m&ea.moire au-del&ag. de 16 Mo (DosAllocMem). Si la m&ea.moire manque, P vaut Nil &colon. testez-le. Pour un tr&eg.s grand tableau, DosAllocMem appel&ea. directement donne plus de contr&oc.le.
:p.:hp7.Exemple:ehp7.
:xmp.
Type TBytes = Array[0..$3FFFFFF] Of Byte; PBytes = ^TBytes;
Var B &colon. PBytes;
Begin
  GetMem(Pointer(B), 1000000);
  If B = Nil Then Halt(8);
  B^[0] &colon.= 1;
  FreeMem(Pointer(B), 1000000);
End.
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_FREEMEM.FreeMem:elink., :link reftype=hd refid=R_REALLOCMEM.ReallocMem:elink., :link reftype=hd refid=R_NEW.New:elink., :link reftype=hd refid=R_MEMAVAIL.MemAvail:elink..
:h3 res=1136 id=R_HALT.Halt
:i1.Halt
:p.:hp2.Halt:ehp2. (proc&ea.dure de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure Halt [(Code &colon. Integer)];
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.Code:ehp2.
:pd.code de retour, lu par ERRORLEVEL dans un fichier .CMD
:eparml.
:p.:hp7.Description:ehp7.
:p.Termine le programme avec le code de retour Code (0 par d&ea.faut). Les fichiers ouverts sont ferm&ea.s par le syst&eg.me.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Le code est rendu au processus parent (DosWaitChild) ; Pascal Developer l'affiche &ag. la fin d'un programme console (&laquo. programme termin&ea. (code de retour n) &raquo.).
:p.:hp7.Exemple:ehp7.
:xmp.
If ParamCount = 0 Then
Begin
  WriteLn('Syntaxe &colon. COPIE source destination');
  Halt(1);
End;
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_EXIT.Exit:elink., :link reftype=hd refid=R_RUNERROR.RunError:elink..
:h3 res=1137 id=R_HI.Hi
:i1.Hi
:p.:hp2.Hi:ehp2. (fonction de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function Hi(X &colon. Word) &colon. Byte;
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.X:ehp2.
:pd.expression enti&eg.re
:eparml.
:p.:hp7.Valeur rendue:ehp7.
:p.(X Shr 8) And $FF.
:p.:hp7.Description:ehp7.
:p.Rend l'octet de poids fort d'un mot de 16 bits (bits 8 &ag. 15).
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Hi ne regarde que les 16 bits de poids faible &colon. Hi($12345678) = $56.
:p.:hp7.Exemple:ehp7.
:xmp.
WriteLn(Hi($1234));   { 18 = $12 }
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_LO.Lo:elink., :link reftype=hd refid=R_SWAP.Swap:elink..
:h3 res=1138 id=R_HIGH.High
:i1.High
:p.:hp2.High:ehp2. (fonction de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function High(X) &colon. T;
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.X:ehp2.
:pd.type, variable ou tableau
:eparml.
:p.:hp7.Valeur rendue:ehp7.
:p.La borne sup&ea.rieure.
:p.:hp7.Description:ehp7.
:p.Rend la plus grande valeur d'un type ordinal, le dernier indice d'un tableau (Length - 1 pour un tableau ouvert ou dynamique) ou la longueur maximale d'une cha&ic.ne courte.
:p.:hp7.Exemple:ehp7.
:xmp.
WriteLn(High(Word));     { 65535 }
WriteLn(High(Integer));  { 32767 }
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_LOW.Low:elink., :link reftype=hd refid=R_LENGTH.Length:elink..
:h3 res=1139 id=R_INC.Inc
:i1.Inc
:p.:hp2.Inc:ehp2. (proc&ea.dure de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure Inc(Var X [; N &colon. LongInt]);
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.X:ehp2.
:pd.variable ordinale ou pointeur typ&ea. (avance de N &ea.l&ea.ments)
:pt.:hp2.N:ehp2.
:pd.pas, 1 par d&ea.faut
:eparml.
:p.:hp7.Description:ehp7.
:p.Ajoute 1 (ou N) &ag. la variable ordinale ou au pointeur X. Inc(X, N) &ea.quivaut &ag. X &colon.= X + N, mais produit un code plus court.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sous {$R+} (actif par d&ea.faut avec OS2PC), Inc sur un Integer qui vaut 32767 arr&ec.te le programme (erreur 201) ; sous {$R-}, la valeur reboucle (-32768).
:p.:hp7.Exemple:ehp7.
:xmp.
Inc(I);
Inc(Total, Prix * Qte);
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_DEC.Dec:elink., :link reftype=hd refid=R_SUCC.Succ:elink..
:h3 res=1140 id=R_INCLUDE.Include
:i1.Include
:p.:hp2.Include:ehp2. (proc&ea.dure de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure Include(Var S &colon. Set Of T; E &colon. T);
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.S:ehp2.
:pd.variable ensemble
:pt.:hp2.E:ehp2.
:pd.&ea.l&ea.ment
:eparml.
:p.:hp7.Description:ehp7.
:p.Ajoute l'&ea.l&ea.ment E &ag. l'ensemble S (S &colon.= S + [E]).
:p.:hp7.Exemple:ehp7.
:xmp.
Include(Touches, 'A');
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_EXCLUDE.Exclude:elink., :link reftype=hd refid=W_SET.Set:elink., :link reftype=hd refid=W_IN.In:elink..
:h3 res=1141 id=R_INSERT.Insert
:i1.Insert
:p.:hp2.Insert:ehp2. (proc&ea.dure de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure Insert(Source &colon. String; Var S &colon. String; Index &colon. Integer);
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.Source:ehp2.
:pd.texte ins&ea.r&ea. (cha&ic.ne ou caract&eg.re)
:pt.:hp2.S:ehp2.
:pd.cha&ic.ne modifi&ea.e
:pt.:hp2.Index:ehp2.
:pd.position d'insertion
:eparml.
:p.:hp7.Description:ehp7.
:p.Ins&eg.re la cha&ic.ne Source dans S avant la position Index. Une String trop longue est coup&ea.e &ag. 255 caract&eg.res.
:p.:hp7.Exemple:ehp7.
:xmp.
S &colon.= 'OSZero';
Insert('2-', S, 3);   { 'OS2-Zero' }
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_DELETE.Delete:elink., :link reftype=hd refid=R_CONCAT.Concat:elink..
:h3 res=1142 id=R_INT.Int
:i1.Int
:p.:hp2.Int:ehp2. (fonction de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function Int(X &colon. Real) &colon. Real;
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.X:ehp2.
:pd.r&ea.el
:eparml.
:p.:hp7.Valeur rendue:ehp7.
:p.Int(-2.7) = -2.0.
:p.:hp7.Description:ehp7.
:p.Rend la partie enti&eg.re de X, vers z&ea.ro, sous forme de r&ea.el.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_FRAC.Frac:elink., :link reftype=hd refid=R_TRUNC.Trunc:elink., :link reftype=hd refid=R_ROUND.Round:elink..
:h3 res=1143 id=R_IORESULT.IOResult
:i1.IOResult
:p.:hp2.IOResult:ehp2. (fonction de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function IOResult &colon. Integer;
:exmp.
:p.:hp7.Valeur rendue:ehp7.
:p.0 si l'op&ea.ration a r&ea.ussi, sinon un code d'erreur (voir :link reftype=hd refid=E_CODES_D_ERREUR_D_ENTR_E_SORTIE.Codes d'erreur d'entr&ea.e-sortie:elink.).
:p.:hp7.Description:ehp7.
:p.Rend le code de la derni&eg.re erreur d'entr&ea.e-sortie et le remet &ag. 0. Sous {$I+} (par d&ea.faut), une erreur arr&ec.te le programme ; sous {$I-}, le programme continue et doit appeler IOResult apr&eg.s chaque op&ea.ration.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Codes rencontr&ea.s &colon. 2 fichier introuvable (aussi pour un chemin absent), 3 chemin introuvable, 4 trop de fichiers ouverts, 5 acc&eg.s refus&ea., 100 lecture incompl&eg.te (BlockRead sans variable Lus), 101 &ea.criture incompl&eg.te (BlockWrite), 103 fichier non ouvert.
:p.:hp7.Exemple:ehp7.
:xmp.
Assign(F, Nom);
{$I-} Reset(F); {$I+}
Case IOResult Of
  0 &colon. WriteLn('ouvert');
  2 &colon. WriteLn('introuvable');
Else WriteLn('autre erreur');
End;
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=D__I.$I:elink., :link reftype=hd refid=R_RESET.Reset:elink., :link reftype=hd refid=C_INOUTRES.InOutRes:elink..
:h3 res=1144 id=R_LENGTH.Length
:i1.Length
:p.:hp2.Length:ehp2. (fonction de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function Length(S &colon. String) &colon. Integer;
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.S:ehp2.
:pd.cha&ic.ne ou tableau dynamique
:eparml.
:p.:hp7.Valeur rendue:ehp7.
:p.La longueur (0 pour une cha&ic.ne vide).
:p.:hp7.Description:ehp7.
:p.Rend le nombre de caract&eg.res d'une cha&ic.ne (String, AnsiString) ; pour un tableau dynamique, son nombre d'&ea.l&ea.ments.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Pour une String (ShortString), la longueur est l'octet S[0] ; elle vaut au plus 255.
:p.:hp7.Exemple:ehp7.
:xmp.
WriteLn(Length('OS2-Zero'));   { 8 }
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_COPY.Copy:elink., :link reftype=hd refid=R_SETLENGTH.SetLength:elink., :link reftype=hd refid=T_STRING__TYPE_.String:elink..
:h3 res=1145 id=R_LN.Ln
:i1.Ln
:p.:hp2.Ln:ehp2. (fonction de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function Ln(X &colon. Real) &colon. Real;
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.X:ehp2.
:pd.nombre strictement positif
:eparml.
:p.:hp7.Valeur rendue:ehp7.
:p.ln X.
:p.:hp7.Description:ehp7.
:p.Rend le logarithme naturel (n&ea.p&ea.rien) de X.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Ln(0) ou un nombre n&ea.gatif arr&ec.te le programme (erreur 207 ou 200).
:p.:hp7.Exemple:ehp7.
:xmp.
Log10 &colon.= Ln(X) / Ln(10);
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_EXP.Exp:elink..
:h3 res=1146 id=R_LO.Lo
:i1.Lo
:p.:hp2.Lo:ehp2. (fonction de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function Lo(X &colon. Word) &colon. Byte;
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.X:ehp2.
:pd.expression enti&eg.re
:eparml.
:p.:hp7.Valeur rendue:ehp7.
:p.X And $FF.
:p.:hp7.Description:ehp7.
:p.Rend l'octet de poids faible de X.
:p.:hp7.Exemple:ehp7.
:xmp.
WriteLn(Lo($1234));   { 52 = $34 }
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_HI.Hi:elink., :link reftype=hd refid=R_SWAP.Swap:elink..
:h3 res=1147 id=R_LOW.Low
:i1.Low
:p.:hp2.Low:ehp2. (fonction de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function Low(X) &colon. T;
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.X:ehp2.
:pd.type, variable ordinale ou tableau
:eparml.
:p.:hp7.Valeur rendue:ehp7.
:p.La borne inf&ea.rieure.
:p.:hp7.Description:ehp7.
:p.Rend la plus petite valeur d'un type ordinal, ou le premier indice d'un tableau (0 pour un tableau ouvert ou dynamique).
:p.:hp7.Exemple:ehp7.
:xmp.
WriteLn(Low(Integer));   { -32768 }
For I &colon.= Low(T) To High(T) Do T[I] &colon.= 0;
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_HIGH.High:elink., :link reftype=hd refid=R_SIZEOF.SizeOf:elink..
:h3 res=1148 id=R_MARK.Mark
:i1.Mark
:p.:hp2.Mark:ehp2. (proc&ea.dure de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure Mark(Var P &colon. Pointer);
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.P:ehp2.
:pd.pointeur
:eparml.
:p.:hp7.Description:ehp7.
:p.Dans Turbo Pascal, m&ea.morise l'&ea.tat du tas.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sans effet sous OS2-Zero (P re&cc.oit Nil).
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_RELEASE.Release:elink..
:h3 res=1149 id=R_MAXAVAIL.MaxAvail
:i1.MaxAvail
:p.:hp2.MaxAvail:ehp2. (fonction de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function MaxAvail &colon. LongInt;
:exmp.
:p.:hp7.Valeur rendue:ehp7.
:p.Toujours 1048576 (1 Mo) sous OS2-Zero.
:p.:hp7.Description:ehp7.
:p.Dans Turbo Pascal, rend la taille du plus grand bloc libre.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Valeur fixe &colon. un bloc plus grand peut tr&eg.s bien &ec.tre allou&ea..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_MEMAVAIL.MemAvail:elink..
:h3 res=1150 id=R_MEM.Mem
:i1.Mem
:i1.MemW
:i1.MemL
:p.:hp2.Mem:ehp2. (fonction de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Mem[Adresse] &colon. Byte
MemW[Adresse] &colon. Word
MemL[Adresse] &colon. LongInt
:exmp.
:p.:hp7.Description:ehp7.
:p.Tableaux pr&ea.d&ea.finis qui donnent acc&eg.s direct &ag. la m&ea.moire, en lecture et en &ea.criture &colon. Mem[$B8000] &colon.= 65.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Les programmes d'OS2-Zero tournent en anneau 0 avec une m&ea.moire plate &colon. Mem[adresse lin&ea.aire] fonctionne, mais &ea.crire au hasard peut planter tout le syst&eg.me. Pr&ea.f&ea.rez les pointeurs typ&ea.s. Dans un programme -COS2 ordinaire, Mem[Seg&colon.Ofs] n'a pas de sens (pas de segments).
:p.:hp7.Exemple:ehp7.
:xmp.
Var P &colon. ^Byte;
Begin
  P &colon.= Ptr(0, $400000);   { debut de l image du programme }
  WriteLn(Chr(P^), Chr(Mem[$400001]));   { MZ }
End.
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_PORT.Port:elink., :link reftype=hd refid=R_PTR.Ptr:elink..
:h3 res=1151 id=R_MEMAVAIL.MemAvail
:i1.MemAvail
:p.:hp2.MemAvail:ehp2. (fonction de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function MemAvail &colon. LongInt;
:exmp.
:p.:hp7.Valeur rendue:ehp7.
:p.Toujours 16777216 (16 Mo) sous OS2-Zero.
:p.:hp7.Description:ehp7.
:p.Dans Turbo Pascal, rend la m&ea.moire libre du tas.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Valeur fixe, pour la compatibilit&ea. &colon. la m&ea.moire r&ea.elle se conna&ic.t par la commande MEM ou DosQuerySysInfo.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_MAXAVAIL.MaxAvail:elink., :link reftype=hd refid=R_GETMEM.GetMem:elink..
:h3 res=1152 id=R_MKDIR.MkDir
:i1.MkDir
:p.:hp2.MkDir:ehp2. (proc&ea.dure de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure MkDir(Chemin &colon. String);
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.Chemin:ehp2.
:pd.r&ea.pertoire &ag. cr&ea.er (le parent doit exister)
:eparml.
:p.:hp7.Description:ehp7.
:p.Cr&ea.e un r&ea.pertoire.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_RMDIR.RmDir:elink., :link reftype=hd refid=R_CHDIR.ChDir:elink..
:h3 res=1153 id=R_MOVE.Move
:i1.Move
:p.:hp2.Move:ehp2. (proc&ea.dure de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure Move(Var Source, Dest; Nombre &colon. LongInt);
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.Source:ehp2.
:pd.variable d'origine
:pt.:hp2.Dest:ehp2.
:pd.variable de destination
:pt.:hp2.Nombre:ehp2.
:pd.nombre d'octets
:eparml.
:p.:hp7.Description:ehp7.
:p.Copie Nombre octets de Source vers Dest. Les deux zones peuvent se recouvrir.
:p.:hp7.Exemple:ehp7.
:xmp.
Move(Tab[0], Tab[1], 9 * SizeOf(LongInt));   { decaler d un element }
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_FILLCHAR.FillChar:elink., :link reftype=hd refid=R_SIZEOF.SizeOf:elink..
:h3 res=1154 id=R_NEW.New
:i1.New
:p.:hp2.New:ehp2. (proc&ea.dure de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure New(Var P &colon. ^T);
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.P:ehp2.
:pd.pointeur typ&ea.
:eparml.
:p.:hp7.Description:ehp7.
:p.Alloue une variable dynamique du type point&ea. par P et met son adresse dans P.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Les petits blocs viennent d'une ar&eg.ne propre au processus, rendue &ag. la fin du programme. Si la m&ea.moire manque, P vaut Nil. La forme New(P, Constructeur) des objets n'est pas prise en charge.
:p.:hp7.Exemple:ehp7.
:xmp.
Type PNoeud = ^TNoeud;
     TNoeud = Record Valeur &colon. LongInt; Suivant &colon. PNoeud; End;
Var P &colon. PNoeud;
Begin
  New(P); P^.Valeur &colon.= 1; P^.Suivant &colon.= Nil;
  Dispose(P);
End.
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_DISPOSE.Dispose:elink., :link reftype=hd refid=R_GETMEM.GetMem:elink., :link reftype=hd refid=W_NIL.Nil:elink., :link reftype=hd refid=T_POINTER.Pointer:elink..
:h3 res=1155 id=R_ODD.Odd
:i1.Odd
:p.:hp2.Odd:ehp2. (fonction de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function Odd(X &colon. LongInt) &colon. Boolean;
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.X:ehp2.
:pd.entier
:eparml.
:p.:hp7.Valeur rendue:ehp7.
:p.True pour un nombre impair.
:p.:hp7.Description:ehp7.
:p.Rend True si X est impair.
:p.:hp7.Exemple:ehp7.
:xmp.
If Odd(Ligne) Then Couleur &colon.= 7 Else Couleur &colon.= 15;
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=W_MOD.Mod:elink..
:h3 res=1156 id=R_OFS.Ofs
:i1.Ofs
:p.:hp2.Ofs:ehp2. (fonction de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function Ofs(X) &colon. LongInt;
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.X:ehp2.
:pd.variable
:eparml.
:p.:hp7.Valeur rendue:ehp7.
:p.L'adresse 32 bits.
:p.:hp7.Description:ehp7.
:p.Rend le d&ea.placement de X. En m&ea.moire plate 32 bits, c'est son adresse.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_SEG.Seg:elink., :link reftype=hd refid=R_ADDR.Addr:elink..
:h3 res=1157 id=R_ORD.Ord
:i1.Ord
:p.:hp2.Ord:ehp2. (fonction de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function Ord(X) &colon. LongInt;
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.X:ehp2.
:pd.expression ordinale
:eparml.
:p.:hp7.Valeur rendue:ehp7.
:p.Le rang.
:p.:hp7.Description:ehp7.
:p.Rend le rang ordinal d'une valeur ordinale &colon. code d'un caract&eg.re, rang d'une valeur &ea.num&ea.r&ea.e (la premi&eg.re vaut 0), 0 ou 1 pour un bool&ea.en, valeur d'un entier.
:p.:hp7.Exemple:ehp7.
:xmp.
WriteLn(Ord('A'));     { 65 }
WriteLn(Ord(True));    { 1 }
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_CHR.Chr:elink., :link reftype=hd refid=R_SUCC.Succ:elink., :link reftype=hd refid=R_PRED.Pred:elink..
:h3 res=1158 id=R_PARAMCOUNT.ParamCount
:i1.ParamCount
:p.:hp2.ParamCount:ehp2. (fonction de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function ParamCount &colon. Integer;
:exmp.
:p.:hp7.Valeur rendue:ehp7.
:p.Le nombre de param&eg.tres (0 s'il n'y en a pas).
:p.:hp7.Description:ehp7.
:p.Rend le nombre de param&eg.tres pass&ea.s au programme sur la ligne de commande.
:p.:hp7.Exemple:ehp7.
:xmp.
For I &colon.= 1 To ParamCount Do WriteLn(I, ' &colon. ', ParamStr(I));
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_PARAMSTR.ParamStr:elink..
:h3 res=1159 id=R_PARAMSTR.ParamStr
:i1.ParamStr
:p.:hp2.ParamStr:ehp2. (fonction de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function ParamStr(N &colon. Integer) &colon. String;
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.N:ehp2.
:pd.0 &ag. ParamCount
:eparml.
:p.:hp7.Valeur rendue:ehp7.
:p.Le param&eg.tre, ou une cha&ic.ne vide si N > ParamCount.
:p.:hp7.Description:ehp7.
:p.Rend le param&eg.tre num&ea.ro N de la ligne de commande ; ParamStr(0) rend le chemin complet du programme (C&colon.\FAITS.EXE).
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Les param&eg.tres sont s&ea.par&ea.s par des espaces ; un param&eg.tre entre guillemets peut contenir des espaces. Dans Pascal Developer, Ex&ea.cuter -> Param&eg.tres donne la ligne de commande.
:p.:hp7.Exemple:ehp7.
:xmp.
If (ParamCount > 0) And (ParamStr(1) = '/?') Then
  WriteLn('Aide du programme');
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_PARAMCOUNT.ParamCount:elink..
:h3 res=1160 id=R_PI.Pi
:i1.Pi
:p.:hp2.Pi:ehp2. (fonction de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function Pi &colon. Real;
:exmp.
:p.:hp7.Valeur rendue:ehp7.
:p.Pi.
:p.:hp7.Description:ehp7.
:p.Rend la valeur de pi (3,14159265358979...).
:p.:hp7.Exemple:ehp7.
:xmp.
Aire &colon.= Pi * Sqr(Rayon);
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_SIN.Sin:elink., :link reftype=hd refid=R_COS.Cos:elink., :link reftype=hd refid=R_ARCTAN.ArcTan:elink..
:h3 res=1161 id=R_PORT.Port
:i1.Port
:i1.PortW
:p.:hp2.Port:ehp2. (fonction de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Port[N] &colon. Byte
PortW[N] &colon. Word
:exmp.
:p.:hp7.Description:ehp7.
:p.Tableaux pr&ea.d&ea.finis d'acc&eg.s aux ports d'entr&ea.e-sortie du processeur (IN et OUT).
:p.:hp7.Sous OS2-Zero:ehp7.
:p.R&ea.serv&ea. au noyau et aux pilotes &colon. un programme qui &ea.crit dans les ports du mat&ea.riel court-circuite les pilotes d'OS2-Zero.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_MEM.Mem:elink..
:h3 res=1162 id=R_POS.Pos
:i1.Pos
:p.:hp2.Pos:ehp2. (fonction de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function Pos(Sous, S &colon. String) &colon. Integer;
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.Sous:ehp2.
:pd.cha&ic.ne cherch&ea.e
:pt.:hp2.S:ehp2.
:pd.cha&ic.ne o&ug. chercher
:eparml.
:p.:hp7.Valeur rendue:ehp7.
:p.Position (1 et plus) ou 0.
:p.:hp7.Description:ehp7.
:p.Cherche la cha&ic.ne Sous dans S et rend la position de son premier caract&eg.re, ou 0 si elle n'y est pas. La recherche tient compte des majuscules.
:p.:hp7.Exemple:ehp7.
:xmp.
If Pos('.PAS', UpStr(Nom)) > 0 Then WriteLn('source Pascal');
WriteLn(Pos('jour', 'Bonjour'));   { 4 }
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_COPY.Copy:elink., :link reftype=hd refid=R_DELETE.Delete:elink..
:h3 res=1163 id=R_PRED.Pred
:i1.Pred
:p.:hp2.Pred:ehp2. (fonction de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function Pred(X) &colon. TypeOrdinal;
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.X:ehp2.
:pd.expression ordinale
:eparml.
:p.:hp7.Valeur rendue:ehp7.
:p.Le pr&ea.d&ea.cesseur.
:p.:hp7.Description:ehp7.
:p.Rend la valeur ordinale qui pr&ea.c&eg.de X.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_SUCC.Succ:elink., :link reftype=hd refid=R_DEC.Dec:elink..
:h3 res=1164 id=R_PTR.Ptr
:i1.Ptr
:p.:hp2.Ptr:ehp2. (fonction de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function Ptr(Seg, Ofs &colon. LongInt) &colon. Pointer;
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.Seg:ehp2.
:pd.segment (ignor&ea. en 32 bits)
:pt.:hp2.Ofs:ehp2.
:pd.adresse
:eparml.
:p.:hp7.Valeur rendue:ehp7.
:p.Le pointeur.
:p.:hp7.Description:ehp7.
:p.Fabrique un pointeur. En m&ea.moire plate, Seg est ignor&ea. et le pointeur vaut Ofs.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_ADDR.Addr:elink., :link reftype=hd refid=R_MEM.Mem:elink..
:h3 res=1165 id=R_RANDOM.Random
:i1.Random
:p.:hp2.Random:ehp2. (fonction de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function Random [(N &colon. LongInt)] &colon. TypeDuResultat;
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.N:ehp2.
:pd.borne (exclue) ; facultatif
:eparml.
:p.:hp7.Valeur rendue:ehp7.
:p.Un entier dans 0..N-1, ou un r&ea.el dans [0, 1[.
:p.:hp7.Description:ehp7.
:p.Sans param&eg.tre, rend un r&ea.el au hasard dans [0, 1[. Avec N, rend un entier au hasard dans 0..N-1. La suite d&ea.pend de :link reftype=hd refid=C_RANDSEED.RandSeed:elink. &colon. appelez :link reftype=hd refid=R_RANDOMIZE.Randomize:elink. au d&ea.but du programme pour qu'elle change &ag. chaque ex&ea.cution.
:p.:hp7.Exemple:ehp7.
:xmp.
Randomize;
De &colon.= Random(6) + 1;   { 1 a 6 }
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_RANDOMIZE.Randomize:elink., :link reftype=hd refid=C_RANDSEED.RandSeed:elink..
:h3 res=1166 id=R_RANDOMIZE.Randomize
:i1.Randomize
:p.:hp2.Randomize:ehp2. (proc&ea.dure de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure Randomize;
:exmp.
:p.:hp7.Description:ehp7.
:p.Initialise le g&ea.n&ea.rateur de nombres al&ea.atoires (:link reftype=hd refid=C_RANDSEED.RandSeed:elink.) &ag. partir de l'horloge.
:p.:hp7.Exemple:ehp7.
:xmp.
Randomize;
WriteLn(Random(100));
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_RANDOM.Random:elink., :link reftype=hd refid=C_RANDSEED.RandSeed:elink..
:h3 res=1167 id=R_READ.Read
:i1.Read
:p.:hp2.Read:ehp2. (proc&ea.dure de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure Read([Var F &colon. Text;] Var V1 [, V2, ...]);
Procedure Read(Var F &colon. File Of T; Var V1 [, V2, ...]);
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.F:ehp2.
:pd.fichier facultatif ; sans lui, l'entr&ea.e standard (clavier)
:pt.:hp2.V1...:ehp2.
:pd.variables qui re&cc.oivent les valeurs lues
:eparml.
:p.:hp7.Description:ehp7.
:p.Lit une ou plusieurs valeurs de l'entr&ea.e standard (Input) ou du fichier F. Pour un fichier texte, un entier ou un r&ea.el est lu apr&eg.s les espaces et fins de ligne ; une cha&ic.ne est lue jusqu'&ag. la fin de la ligne (sans la consommer) ; un caract&eg.re est lu tel quel.
:p.Pour un fichier typ&ea., Read lit des enregistrements entiers.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Au clavier, la ligne est tap&ea.e dans la console avec &ea.dition (Retour arri&eg.re) et valid&ea.e par Entr&ea.e. OS2PC ne signale pas un nombre mal &ea.crit (pas d'erreur 106 comme dans Turbo Pascal) &colon. pour contr&oc.ler une saisie, lisez une cha&ic.ne par ReadLn puis convertissez-la par :link reftype=hd refid=R_VAL.Val:elink., qui rend la position de l'erreur.
:p.:hp7.Exemple:ehp7.
:xmp.
Program Lire;
Var A, B &colon. LongInt;
Begin
  Write('Deux nombres &colon. ');
  Read(A, B);
  ReadLn;
  WriteLn('Somme = ', A + B);
End.
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_READLN.ReadLn:elink., :link reftype=hd refid=R_EOF.Eof:elink., :link reftype=hd refid=R_EOLN.Eoln:elink., :link reftype=hd refid=R_WRITE.Write:elink., :link reftype=hd refid=C_INPUT_ET_OUTPUT.Input:elink..
:h3 res=1168 id=R_READLN.ReadLn
:i1.ReadLn
:p.:hp2.ReadLn:ehp2. (proc&ea.dure de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure ReadLn([Var F &colon. Text;] [Var V1, V2, ...]);
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.F:ehp2.
:pd.fichier texte facultatif
:pt.:hp2.V1...:ehp2.
:pd.variables lues
:eparml.
:p.:hp7.Description:ehp7.
:p.Comme :link reftype=hd refid=R_READ.Read:elink., puis passe au d&ea.but de la ligne suivante (le reste de la ligne est ignor&ea.). Sans variable, ReadLn attend simplement la touche Entr&ea.e au clavier, ou saute une ligne du fichier.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.ReadLn sans param&eg.tre sert souvent &ag. garder la fen&ec.tre ouverte &ag. la fin d'un programme console. Une ligne de plus de 255 caract&eg.res est coup&ea.e si elle est lue dans une String.
:p.:hp7.Exemple:ehp7.
:xmp.
Program Nom;
Var S &colon. String;
Begin
  Write('Votre nom &colon. ');
  ReadLn(S);
  WriteLn('Bonjour ', S);
End.
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_READ.Read:elink., :link reftype=hd refid=R_EOF.Eof:elink., :link reftype=hd refid=T_TEXT.Text:elink..
:h3 res=1169 id=R_REALLOCMEM.ReallocMem
:i1.ReallocMem
:p.:hp2.ReallocMem:ehp2. (proc&ea.dure de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure ReallocMem(Var P &colon. Pointer; NouvelleTaille &colon. LongInt);
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.P:ehp2.
:pd.pointeur du bloc
:pt.:hp2.NouvelleTaille:ehp2.
:pd.nouvelle taille en octets
:eparml.
:p.:hp7.Description:ehp7.
:p.Change la taille d'un bloc allou&ea. par GetMem (Free Pascal) ; le contenu est conserv&ea. et P peut changer.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_GETMEM.GetMem:elink., :link reftype=hd refid=R_FREEMEM.FreeMem:elink..
:h3 res=1170 id=R_RELEASE.Release
:i1.Release
:p.:hp2.Release:ehp2. (proc&ea.dure de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure Release(Var P &colon. Pointer);
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.P:ehp2.
:pd.pointeur
:eparml.
:p.:hp7.Description:ehp7.
:p.Dans Turbo Pascal, lib&eg.re tout ce qui a &ea.t&ea. allou&ea. depuis :link reftype=hd refid=R_MARK.Mark:elink..
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sans effet sous OS2-Zero &colon. utilisez Dispose ou FreeMem.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_MARK.Mark:elink., :link reftype=hd refid=R_DISPOSE.Dispose:elink..
:h3 res=1171 id=R_RENAME.Rename
:i1.Rename
:p.:hp2.Rename:ehp2. (proc&ea.dure de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure Rename(Var F; NouveauNom &colon. String);
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.F:ehp2.
:pd.variable fichier
:pt.:hp2.NouveauNom:ehp2.
:pd.nouveau nom, sur la m&ec.me unit&ea.
:eparml.
:p.:hp7.Description:ehp7.
:p.Renomme le fichier externe associ&ea. &ag. F (ferm&ea.). F prend ensuite le nouveau nom.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_ERASE.Erase:elink., :link reftype=hd refid=R_ASSIGN.Assign:elink..
:h3 res=1172 id=R_RESET.Reset
:i1.Reset
:p.:hp2.Reset:ehp2. (proc&ea.dure de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure Reset(Var F [&colon. File; TailleEnr &colon. Word]);
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.F:ehp2.
:pd.variable fichier associ&ea.e par Assign
:pt.:hp2.TailleEnr:ehp2.
:pd.taille d'un enregistrement, fichier non typ&ea. seulement
:eparml.
:p.:hp7.Description:ehp7.
:p.Ouvre un fichier existant. Un fichier texte est ouvert en lecture seule et positionn&ea. au d&ea.but ; un fichier typ&ea. ou non typ&ea. est ouvert selon :link reftype=hd refid=C_FILEMODE.FileMode:elink. (2 &colon. lecture et &ea.criture, par d&ea.faut). Pour un fichier non typ&ea. (File), TailleEnr donne la taille d'un enregistrement (128 octets par d&ea.faut ; Reset(F, 1) pour lire octet par octet).
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Si le fichier n'existe pas, IOResult vaut 2 (m&ec.me quand c'est le r&ea.pertoire qui manque). Sous {$I+} (par d&ea.faut), l'erreur arr&ec.te le programme &colon. &laquo. Runtime error 2 at $... &raquo.. &Ea.crivez {$I-} avant Reset et testez :link reftype=hd refid=R_IORESULT.IOResult:elink..
:p.:hp7.Exemple:ehp7.
:xmp.
Var F &colon. Text; S &colon. String;
Begin
  Assign(F, 'C&colon.\CONFIG.SYS');
  {$I-} Reset(F); {$I+}
  If IOResult <> 0 Then Begin WriteLn('Fichier absent'); Halt(1); End;
  While Not Eof(F) Do Begin ReadLn(F, S); WriteLn(S); End;
  Close(F);
End.
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_ASSIGN.Assign:elink., :link reftype=hd refid=R_REWRITE.Rewrite:elink., :link reftype=hd refid=R_APPEND.Append:elink., :link reftype=hd refid=R_CLOSE.Close:elink., :link reftype=hd refid=R_IORESULT.IOResult:elink., :link reftype=hd refid=C_FILEMODE.FileMode:elink..
:h3 res=1173 id=R_REWRITE.Rewrite
:i1.Rewrite
:p.:hp2.Rewrite:ehp2. (proc&ea.dure de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure Rewrite(Var F [&colon. File; TailleEnr &colon. Word]);
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.F:ehp2.
:pd.variable fichier associ&ea.e par Assign
:pt.:hp2.TailleEnr:ehp2.
:pd.taille d'un enregistrement (fichier non typ&ea.)
:eparml.
:p.:hp7.Description:ehp7.
:p.Cr&ea.e un fichier (ou le vide s'il existe) et l'ouvre en &ea.criture, au d&ea.but. Pour un fichier non typ&ea., TailleEnr donne la taille d'un enregistrement (128 par d&ea.faut).
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Le CD-ROM est en lecture seule &colon. Rewrite sur une unit&ea. du CD &ea.choue (IOResult 5, acc&eg.s refus&ea., ou 19). Utilisez le disque dur, ou D&colon. (disque virtuel du CD en direct).
:p.:hp7.Exemple:ehp7.
:xmp.
Var F &colon. File Of LongInt; I &colon. LongInt;
Begin
  Assign(F, 'D&colon.\NOMBRES.DAT');
  Rewrite(F);
  For I &colon.= 1 To 10 Do Write(F, I);
  Close(F);
End.
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_RESET.Reset:elink., :link reftype=hd refid=R_APPEND.Append:elink., :link reftype=hd refid=R_ASSIGN.Assign:elink., :link reftype=hd refid=R_CLOSE.Close:elink..
:h3 res=1174 id=R_RMDIR.RmDir
:i1.RmDir
:p.:hp2.RmDir:ehp2. (proc&ea.dure de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure RmDir(Chemin &colon. String);
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.Chemin:ehp2.
:pd.r&ea.pertoire &ag. supprimer
:eparml.
:p.:hp7.Description:ehp7.
:p.Supprime un r&ea.pertoire vide.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_MKDIR.MkDir:elink., :link reftype=hd refid=R_CHDIR.ChDir:elink..
:h3 res=1175 id=R_ROUND.Round
:i1.Round
:p.:hp2.Round:ehp2. (fonction de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function Round(X &colon. Real) &colon. LongInt;
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.X:ehp2.
:pd.r&ea.el
:eparml.
:p.:hp7.Valeur rendue:ehp7.
:p.L'entier arrondi (Int64 si le r&ea.sultat est affect&ea. &ag. un Int64).
:p.:hp7.Description:ehp7.
:p.Arrondit X &ag. l'entier le plus proche.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.L'arrondi est celui du coprocesseur &colon. une valeur exactement &ag. mi-chemin va vers l'entier pair (Round(2.5) = 2, Round(3.5) = 4, Round(-2.5) = -2), comme Free Pascal et non comme Turbo Pascal.
:p.:hp7.Exemple:ehp7.
:xmp.
WriteLn(Round(2.6));   { 3 }
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_TRUNC.Trunc:elink., :link reftype=hd refid=R_INT.Int:elink..
:h3 res=1176 id=R_RUNERROR.RunError
:i1.RunError
:p.:hp2.RunError:ehp2. (proc&ea.dure de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure RunError [(Code &colon. Integer)];
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.Code:ehp2.
:pd.num&ea.ro de l'erreur (0 par d&ea.faut)
:eparml.
:p.:hp7.Description:ehp7.
:p.Arr&ec.te le programme avec une erreur d'ex&ea.cution &colon. affiche &laquo. Runtime error Code at $adresse &raquo. et termine avec ce code.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_HALT.Halt:elink., :link reftype=hd refid=E_CODES_D_ERREUR_D_EX_CUTION.Codes d'erreur d'ex&ea.cution:elink..
:h3 res=1177 id=R_SEEK.Seek
:i1.Seek
:p.:hp2.Seek:ehp2. (proc&ea.dure de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure Seek(Var F; N &colon. LongInt);
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.F:ehp2.
:pd.fichier typ&ea. ou non typ&ea. ouvert
:pt.:hp2.N:ehp2.
:pd.num&ea.ro d'enregistrement
:eparml.
:p.:hp7.Description:ehp7.
:p.Place la position d'un fichier typ&ea. ou non typ&ea. sur l'enregistrement N (le premier est 0). Ne s'applique pas aux fichiers texte.
:p.:hp7.Exemple:ehp7.
:xmp.
Seek(F, FileSize(F));   { aller a la fin pour ajouter }
Write(F, Fiche);
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_FILEPOS.FilePos:elink., :link reftype=hd refid=R_FILESIZE.FileSize:elink., :link reftype=hd refid=R_TRUNCATE.Truncate:elink..
:h3 res=1178 id=R_SEEKEOF.SeekEof
:i1.SeekEof
:p.:hp2.SeekEof:ehp2. (fonction de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function SeekEof [(Var F &colon. Text)] &colon. Boolean;
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.F:ehp2.
:pd.fichier texte
:eparml.
:p.:hp7.Valeur rendue:ehp7.
:p.True s'il ne reste que des blancs.
:p.:hp7.Description:ehp7.
:p.Comme :link reftype=hd refid=R_EOF.Eof:elink., mais saute d'abord les espaces, tabulations et fins de ligne &colon. utile pour lire des nombres jusqu'&ag. la fin d'un fichier.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_EOF.Eof:elink., :link reftype=hd refid=R_SEEKEOLN.SeekEoln:elink..
:h3 res=1179 id=R_SEEKEOLN.SeekEoln
:i1.SeekEoln
:p.:hp2.SeekEoln:ehp2. (fonction de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function SeekEoln [(Var F &colon. Text)] &colon. Boolean;
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.F:ehp2.
:pd.fichier texte
:eparml.
:p.:hp7.Valeur rendue:ehp7.
:p.True si le reste de la ligne est vide.
:p.:hp7.Description:ehp7.
:p.Comme :link reftype=hd refid=R_EOLN.Eoln:elink., mais saute d'abord les espaces et tabulations.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_EOLN.Eoln:elink., :link reftype=hd refid=R_SEEKEOF.SeekEof:elink..
:h3 res=1180 id=R_SEG.Seg
:i1.Seg
:p.:hp2.Seg:ehp2. (fonction de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function Seg(X) &colon. Word;
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.X:ehp2.
:pd.variable
:eparml.
:p.:hp7.Valeur rendue:ehp7.
:p.0 en m&ea.moire plate 32 bits.
:p.:hp7.Description:ehp7.
:p.Rend le segment de X (mode r&ea.el).
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_OFS.Ofs:elink., :link reftype=hd refid=R_PTR.Ptr:elink..
:h3 res=1181 id=R_SETLENGTH.SetLength
:i1.SetLength
:p.:hp2.SetLength:ehp2. (proc&ea.dure de l'unit&ea. System)
:p.:hp8.Syntaxe Free Pascal (AnsiString, tableaux dynamiques), cible OS/2 32 bits.:ehp8.
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure SetLength(Var S &colon. AnsiString; N &colon. LongInt);
Procedure SetLength(Var A &colon. Array Of T; N &colon. LongInt);
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.S ou A:ehp2.
:pd.cha&ic.ne ou tableau dynamique
:pt.:hp2.N:ehp2.
:pd.nouvelle longueur
:eparml.
:p.:hp7.Description:ehp7.
:p.Change la longueur d'une AnsiString ou d'un tableau dynamique (les &ea.l&ea.ments ajout&ea.s sont mis &ag. z&ea.ro). Pour une String courte, fixe S[0].
:p.:hp7.Exemple:ehp7.
:xmp.
Var A &colon. Array Of LongInt; S &colon. AnsiString;
Begin
  SetLength(A, 10); A[9] &colon.= 1;
  S &colon.= 'abcdef'; SetLength(S, 3);   { 'abc' }
End.
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_LENGTH.Length:elink., :link reftype=hd refid=T_ANSISTRING.AnsiString:elink., :link reftype=hd refid=W_ARRAY.Array:elink..
:h3 res=1182 id=R_SETTEXTBUF.SetTextBuf
:i1.SetTextBuf
:p.:hp2.SetTextBuf:ehp2. (proc&ea.dure de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure SetTextBuf(Var F &colon. Text; Var Tampon [; Taille &colon. Word]);
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.F:ehp2.
:pd.fichier texte
:pt.:hp2.Tampon:ehp2.
:pd.variable tampon
:pt.:hp2.Taille:ehp2.
:pd.taille du tampon
:eparml.
:p.:hp7.Description:ehp7.
:p.Dans Turbo Pascal, donne un tampon plus grand &ag. un fichier texte.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Accept&ea. pour la compatibilit&ea., sans effet &colon. le runtime d'OS2PC a son propre tampon.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=T_TEXT.Text:elink..
:h3 res=1183 id=R_SIN.Sin
:i1.Sin
:p.:hp2.Sin:ehp2. (fonction de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function Sin(X &colon. Real) &colon. Real;
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.X:ehp2.
:pd.angle en radians
:eparml.
:p.:hp7.Valeur rendue:ehp7.
:p.Le sinus.
:p.:hp7.Description:ehp7.
:p.Rend le sinus de X, exprim&ea. en radians.
:p.:hp7.Exemple:ehp7.
:xmp.
Y &colon.= Round(100 * Sin(Angle * Pi / 180));
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_COS.Cos:elink., :link reftype=hd refid=R_ARCTAN.ArcTan:elink., :link reftype=hd refid=R_PI.Pi:elink..
:h3 res=1184 id=R_SIZEOF.SizeOf
:i1.SizeOf
:p.:hp2.SizeOf:ehp2. (fonction de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function SizeOf(X) &colon. LongInt;
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.X:ehp2.
:pd.variable ou type
:eparml.
:p.:hp7.Valeur rendue:ehp7.
:p.La taille en octets.
:p.:hp7.Description:ehp7.
:p.Rend la taille en octets d'une variable ou d'un type. &Ea.valu&ea.e &ag. la compilation.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Tailles relev&ea.es sous OS2-Zero &colon. Integer 2, Word 2, LongInt 4, Real 8, Extended 10, String 256 (m&ec.me String[10]), Text et File 552, SearchRec 268, ensemble 32, type &ea.num&ea.r&ea. 4, pointeur 4. Les champs d'un Record ne sont pas align&ea.s (Record A &colon. Byte; B &colon. LongInt End fait 5 octets).
:p.:hp7.Exemple:ehp7.
:xmp.
FillChar(Tampon, SizeOf(Tampon), 0);
GetMem(P, 100 * SizeOf(LongInt));
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_FILLCHAR.FillChar:elink., :link reftype=hd refid=R_GETMEM.GetMem:elink., :link reftype=hd refid=T_TYPES_DE_DONN_ES.Types de donn&ea.es:elink..
:h3 res=1185 id=R_SPTR.SPtr
:i1.SPtr
:p.:hp2.SPtr:ehp2. (fonction de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function SPtr &colon. LongInt;
:exmp.
:p.:hp7.Valeur rendue:ehp7.
:p.Valeur de ESP.
:p.:hp7.Description:ehp7.
:p.Rend le pointeur de pile courant (ESP).
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_SSEG.SSeg:elink..
:h3 res=1186 id=R_SQR.Sqr
:i1.Sqr
:p.:hp2.Sqr:ehp2. (fonction de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function Sqr(X) &colon. TypeDeX;
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.X:ehp2.
:pd.expression num&ea.rique
:eparml.
:p.:hp7.Valeur rendue:ehp7.
:p.X au carr&ea..
:p.:hp7.Description:ehp7.
:p.Rend le carr&ea. de X (X * X).
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_SQRT.Sqrt:elink., :link reftype=hd refid=R_ABS.Abs:elink..
:h3 res=1187 id=R_SQRT.Sqrt
:i1.Sqrt
:p.:hp2.Sqrt:ehp2. (fonction de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function Sqrt(X &colon. Real) &colon. Real;
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.X:ehp2.
:pd.nombre positif ou nul
:eparml.
:p.:hp7.Valeur rendue:ehp7.
:p.La racine carr&ea.e (Real).
:p.:hp7.Description:ehp7.
:p.Rend la racine carr&ea.e de X.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Le runtime d&ea.masque les exceptions du coprocesseur (mot de contr&oc.le 1332h) &colon. Sqrt d'un nombre n&ea.gatif arr&ec.te le programme (erreur 207, op&ea.ration flottante invalide).
:p.:hp7.Exemple:ehp7.
:xmp.
WriteLn(Sqrt(2)&colon.0&colon.6);   { 1.414214 }
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_SQR.Sqr:elink., :link reftype=hd refid=R_EXP.Exp:elink., :link reftype=hd refid=R_LN.Ln:elink..
:h3 res=1188 id=R_SSEG.SSeg
:i1.SSeg
:p.:hp2.SSeg:ehp2. (fonction de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function SSeg &colon. Word;
:exmp.
:p.:hp7.Valeur rendue:ehp7.
:p.0 en 32 bits.
:p.:hp7.Description:ehp7.
:p.Segment de pile (mode r&ea.el).
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_CSEG.CSeg:elink., :link reftype=hd refid=R_SPTR.SPtr:elink..
:h3 res=1189 id=R_STR.Str
:i1.Str
:p.:hp2.Str:ehp2. (proc&ea.dure de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure Str(X [&colon. Largeur [&colon. Decimales]]; Var S &colon. String);
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.X:ehp2.
:pd.expression enti&eg.re ou r&ea.elle, avec un format facultatif
:pt.:hp2.S:ehp2.
:pd.re&cc.oit le texte
:eparml.
:p.:hp7.Description:ehp7.
:p.Convertit le nombre X (entier ou r&ea.el) en cha&ic.ne, avec les m&ec.mes formats que :link reftype=hd refid=R_WRITE.Write:elink..
:p.:hp7.Exemple:ehp7.
:xmp.
Str(42, S);            { '42' }
Str(3.14159&colon.8&colon.2, S);   { '    3.14' }
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_VAL.Val:elink., :link reftype=hd refid=R_WRITE.Write:elink..
:h3 res=1190 id=R_SUCC.Succ
:i1.Succ
:p.:hp2.Succ:ehp2. (fonction de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function Succ(X) &colon. TypeOrdinal;
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.X:ehp2.
:pd.expression ordinale
:eparml.
:p.:hp7.Valeur rendue:ehp7.
:p.Le successeur.
:p.:hp7.Description:ehp7.
:p.Rend la valeur ordinale qui suit X (X + 1 pour un entier).
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sous {$R+} (par d&ea.faut), d&ea.passer la borne du type est l'erreur 201.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_PRED.Pred:elink., :link reftype=hd refid=R_INC.Inc:elink., :link reftype=hd refid=R_ORD.Ord:elink..
:h3 res=1191 id=R_SWAP.Swap
:i1.Swap
:p.:hp2.Swap:ehp2. (fonction de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function Swap(X &colon. Word) &colon. Word;
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.X:ehp2.
:pd.mot
:eparml.
:p.:hp7.Valeur rendue:ehp7.
:p.Les octets invers&ea.s &colon. Swap($1234) = $3412.
:p.:hp7.Description:ehp7.
:p.&Ea.change les deux octets d'un mot de 16 bits.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_HI.Hi:elink., :link reftype=hd refid=R_LO.Lo:elink..
:h3 res=1192 id=R_TEST8087.Test8087
:i1.Test8087
:i1.Test8086
:p.:hp2.Test8087:ehp2. (fonction de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Test8087 &colon. Byte
:exmp.
:p.:hp7.Valeur rendue:ehp7.
:p.Toujours 3 (80387 ou plus) sous OS2-Zero ; Test8086 vaut 2 (80386 ou plus).
:p.:hp7.Description:ehp7.
:p.Variable de l'unit&ea. System (Free Pascal) qui donne le coprocesseur arithm&ea.tique pr&ea.sent.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=T_REAL.Real:elink..
:h3 res=1193 id=R_TRUNC.Trunc
:i1.Trunc
:p.:hp2.Trunc:ehp2. (fonction de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function Trunc(X &colon. Real) &colon. LongInt;
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.X:ehp2.
:pd.r&ea.el
:eparml.
:p.:hp7.Valeur rendue:ehp7.
:p.Trunc(-2.7) = -2.
:p.:hp7.Description:ehp7.
:p.Rend la partie enti&eg.re de X (vers z&ea.ro), en entier.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_ROUND.Round:elink., :link reftype=hd refid=R_INT.Int:elink..
:h3 res=1194 id=R_TRUNCATE.Truncate
:i1.Truncate
:p.:hp2.Truncate:ehp2. (proc&ea.dure de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure Truncate(Var F);
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.F:ehp2.
:pd.fichier typ&ea. ou non typ&ea. ouvert
:eparml.
:p.:hp7.Description:ehp7.
:p.Coupe le fichier &ag. la position courante &colon. tout ce qui suit est supprim&ea..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_SEEK.Seek:elink., :link reftype=hd refid=R_FILEPOS.FilePos:elink..
:h3 res=1195 id=R_TYPEOF.TypeOf
:i1.TypeOf
:p.:hp2.TypeOf:ehp2. (fonction de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function TypeOf(X) &colon. Pointer;
:exmp.
:p.:hp7.Description:ehp7.
:p.Dans Turbo Pascal 5.5 et plus, rend l'adresse de la table des m&ea.thodes virtuelles d'un objet.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Reconnue par l'analyseur ; les m&ea.thodes d'objets n'&ea.tant pas prises en charge par la cible OS/2 (voir :link reftype=hd refid=W_OBJECT.Object:elink.), elle n'a pas d'usage utile.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=W_OBJECT.Object:elink..
:h3 res=1196 id=R_UPCASE.UpCase
:i1.UpCase
:p.:hp2.UpCase:ehp2. (fonction de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function UpCase(C &colon. Char) &colon. Char;
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.C:ehp2.
:pd.caract&eg.re
:eparml.
:p.:hp7.Valeur rendue:ehp7.
:p.La majuscule.
:p.:hp7.Description:ehp7.
:p.Rend la majuscule d'une lettre a &ag. z ; les autres caract&eg.res sont rendus tels quels.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Les lettres accentu&ea.es de la page 850 (&ea. = #130) ne sont pas converties.
:p.:hp7.Exemple:ehp7.
:xmp.
Function UpStr(S &colon. String) &colon. String;
Var I &colon. Integer;
Begin
  For I &colon.= 1 To Length(S) Do S[I] &colon.= UpCase(S[I]);
  UpStr &colon.= S;
End;
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_CHR.Chr:elink., :link reftype=hd refid=R_ORD.Ord:elink..
:h3 res=1197 id=R_VAL.Val
:i1.Val
:p.:hp2.Val:ehp2. (proc&ea.dure de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure Val(S &colon. String; Var V; Var Code &colon. Integer);
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.S:ehp2.
:pd.texte du nombre
:pt.:hp2.V:ehp2.
:pd.variable enti&eg.re ou r&ea.elle qui re&cc.oit la valeur
:pt.:hp2.Code:ehp2.
:pd.position de l'erreur ou 0 (Integer ou LongInt)
:eparml.
:p.:hp7.Description:ehp7.
:p.Convertit la cha&ic.ne S en nombre (entier ou r&ea.el, selon le type de V). Code vaut 0 si la conversion a r&ea.ussi, sinon la position du premier caract&eg.re invalide (V vaut alors 0). Les entiers peuvent s'&ea.crire en hexad&ea.cimal ($1F).
:p.:hp7.Exemple:ehp7.
:xmp.
Val('12x', I, E);   { I = 0, E = 3 }
Val('-45', L, E);   { L = -45, E = 0 }
Val('3.5', R, E);   { R = 3.5 }
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_STR.Str:elink..
:h3 res=1198 id=R_WRITE.Write
:i1.Write
:p.:hp2.Write:ehp2. (proc&ea.dure de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure Write([Var F &colon. Text;] V1 [, V2, ...]);
Procedure Write(Var F &colon. File Of T; V1 [, V2, ...]);
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.F:ehp2.
:pd.variable fichier facultative (Text ou File Of T) ; sans elle, la sortie standard
:pt.:hp2.V1...:ehp2.
:pd.expressions &ag. &ea.crire, chacune avec un format &colon.L ou &colon.L&colon.D facultatif
:eparml.
:p.:hp7.Description:ehp7.
:p.&Ea.crit une ou plusieurs valeurs sur la sortie standard (Output) ou dans le fichier F, sans passer &ag. la ligne. Les valeurs peuvent &ec.tre des entiers, des r&ea.els, des caract&eg.res, des cha&ic.nes (String, AnsiString, PChar, tableau de Char) ou des bool&ea.ens (&ea.crits TRUE ou FALSE).
:p.Chaque valeur peut &ec.tre suivie d'un format &colon. :hp2.V&colon.Largeur:ehp2. cadre la valeur &ag. droite sur Largeur caract&eg.res ; pour un r&ea.el, :hp2.V&colon.Largeur&colon.D&ea.cimales:ehp2. l'&ea.crit en notation fixe avec ce nombre de d&ea.cimales. Sans format, un r&ea.el s'&ea.crit en notation scientifique (:hp2. 6.6666666666666660E-001:ehp2.).
:p.Dans un fichier typ&ea. (File Of T), Write &ea.crit des enregistrements entiers, sans conversion en texte.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.La sortie standard est celle de la session &colon. fen&ec.tre OS/2 ou plein &ea.cran pour un programme console, console s&ea.rie (COM1) si le programme y est lanc&ea.. Un programme Presentation Manager n'a pas de console visible &colon. ce qu'il &ea.crit par Write est perdu (utiliser WinMessageBox ou dessiner dans la fen&ec.tre). Les caract&eg.res sont ceux de la page de codes 850 (&ea. = #130). La sortie est mise en tampon et vid&ea.e &ag. chaque fin de ligne.
:p.:hp7.Exemple:ehp7.
:xmp.
Program Ecrire;
Var I &colon. Integer; R &colon. Real;
Begin
  I &colon.= 42; R &colon.= 2.0 / 3.0;
  Write('I = ', I&colon.5);
  Write(' ; R = ', R&colon.8&colon.3);
  WriteLn;
End.
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_WRITELN.WriteLn:elink., :link reftype=hd refid=R_READ.Read:elink., :link reftype=hd refid=R_STR.Str:elink., :link reftype=hd refid=T_TEXT.Text:elink., :link reftype=hd refid=C_INPUT_ET_OUTPUT.Output:elink..
:h3 res=1199 id=R_WRITELN.WriteLn
:i1.WriteLn
:p.:hp2.WriteLn:ehp2. (proc&ea.dure de l'unit&ea. System)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure WriteLn([Var F &colon. Text;] [V1, V2, ...]);
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.F:ehp2.
:pd.fichier texte facultatif ; sans lui, la sortie standard
:pt.:hp2.V1...:ehp2.
:pd.valeurs &ag. &ea.crire, avec un format &colon.L ou &colon.L&colon.D facultatif
:eparml.
:p.:hp7.Description:ehp7.
:p.Comme :link reftype=hd refid=R_WRITE.Write:elink., puis &ea.crit une fin de ligne (CR LF, #13#10). Sans param&eg.tre, WriteLn ne fait que passer &ag. la ligne. WriteLn ne s'applique qu'aux fichiers texte.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.La fin de ligne vide le tampon de sortie &colon. le texte appara&ic.t aussit&oc.t dans la fen&ec.tre OS/2. Dans Pascal Developer, un programme console est lanc&ea. dans une nouvelle fen&ec.tre OS/2 (destination OS/2 Console, ou un programme sans fen&ec.tre PM) &colon. ce qu'il &ea.crit par WriteLn y est affich&ea., puis la fen&ec.tre attend une touche.
:p.:hp7.Exemple:ehp7.
:xmp.
Program Bonjour;
Begin
  WriteLn('Bonjour, OS2-Zero !');
  WriteLn('Valeur &colon. ', 3.14159&colon.0&colon.2);
End.
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_WRITE.Write:elink., :link reftype=hd refid=R_READLN.ReadLn:elink., :link reftype=hd refid=T_TEXT.Text:elink..
:h2 res=1200 id=U_CRT.Unit&ea. Crt
:i1.Crt
:i1.Unit&ea. Crt
:p.L'unit&ea. :hp2.Crt:ehp2. g&eg.re l'&ea.cran texte et le clavier d'un :hp2.programme console:ehp2. &colon. couleurs, position du curseur, fen&ec.tres de texte, lecture des touches, son et temporisation.
:p.Sous OS2-Zero, l'&ea.cran est celui de la session (fen&ec.tre OS/2 ou plein &ea.cran, 80 x 25) ; les routines de Crt sont reconnues m&ec.me sans Uses Crt. Dans un programme Presentation Manager, elles n'ont pas d'effet visible.
:p.Constantes &colon. :link reftype=hd refid=C_COULEURS_DE_CRT.Couleurs de Crt:elink., :link reftype=hd refid=C_MODES_TEXTE_DE_CRT.Modes texte de Crt:elink.. Variables &colon. :link reftype=hd refid=C_TEXTATTR.TextAttr:elink., :link reftype=hd refid=C_WINDMIN.WindMin:elink., :link reftype=hd refid=C_LASTMODE.LastMode:elink., :link reftype=hd refid=C_DIRECTVIDEO.DirectVideo:elink..
:p.:hp7.Proc&ea.dures et fonctions (20):ehp7.
:p.:link reftype=hd refid=R_ASSIGNCRT.AssignCrt:elink., :link reftype=hd refid=R_CLREOL.ClrEol:elink., :link reftype=hd refid=R_CLRSCR.ClrScr:elink., :link reftype=hd refid=R_DELAY.Delay:elink., :link reftype=hd refid=R_DELLINE.DelLine:elink., :link reftype=hd refid=R_GOTOXY.GotoXY:elink., :link reftype=hd refid=R_HIGHVIDEO.HighVideo:elink., :link reftype=hd refid=R_INSLINE.InsLine:elink., :link reftype=hd refid=R_KEYPRESSED.KeyPressed:elink., :link reftype=hd refid=R_LOWVIDEO.LowVideo:elink., :link reftype=hd refid=R_NORMVIDEO.NormVideo:elink., :link reftype=hd refid=R_NOSOUND.NoSound:elink., :link reftype=hd refid=R_READKEY.ReadKey:elink., :link reftype=hd refid=R_SOUND.Sound:elink., :link reftype=hd refid=R_TEXTBACKGROUND.TextBackground:elink., :link reftype=hd refid=R_TEXTCOLOR.TextColor:elink., :link reftype=hd refid=R_TEXTMODE.TextMode:elink., :link reftype=hd refid=R_WHEREX.WhereX:elink., :link reftype=hd refid=R_WHEREY.WhereY:elink., :link reftype=hd refid=R_WINDOW.Window:elink..
:h3 res=1201 id=R_ASSIGNCRT.AssignCrt
:i1.AssignCrt
:p.:hp2.AssignCrt:ehp2. (proc&ea.dure de l'unit&ea. Crt)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure AssignCrt(Var F &colon. Text);
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.F:ehp2.
:pd.variable Text
:eparml.
:p.:hp7.Description:ehp7.
:p.Associe le fichier texte F &ag. l'&ea.cran de Crt (comme Assign(F, '') mais par les routines de Crt).
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Input et Output ne sont pas des variables pr&ea.d&ea.finies d'OS2PC &colon. AssignCrt s'emploie avec vos propres variables Text.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_ASSIGN.Assign:elink..
:h3 res=1202 id=R_CLREOL.ClrEol
:i1.ClrEol
:p.:hp2.ClrEol:ehp2. (proc&ea.dure de l'unit&ea. Crt)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure ClrEol;
:exmp.
:p.:hp7.Description:ehp7.
:p.Efface la ligne depuis le curseur jusqu'au bord droit de la fen&ec.tre ; le curseur ne bouge pas.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_CLRSCR.ClrScr:elink., :link reftype=hd refid=R_DELLINE.DelLine:elink..
:h3 res=1203 id=R_CLRSCR.ClrScr
:i1.ClrScr
:p.:hp2.ClrScr:ehp2. (proc&ea.dure de l'unit&ea. Crt)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure ClrScr;
:exmp.
:p.:hp7.Description:ehp7.
:p.Efface la fen&ec.tre de texte courante (tout l'&ea.cran par d&ea.faut) avec la couleur de fond :link reftype=hd refid=C_TEXTATTR.TextAttr:elink. et place le curseur en haut &ag. gauche (1, 1).
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Programme console (fen&ec.tre OS/2, plein &ea.cran ou console s&ea.rie) ; sans effet visible dans un programme Presentation Manager.
:p.:hp7.Exemple:ehp7.
:xmp.
Uses Crt;
Begin
  TextBackground(Blue); ClrScr;
  TextColor(Yellow);
  GotoXY(30, 12); Write('OS2-Zero');
  ReadLn;
End.
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_CLREOL.ClrEol:elink., :link reftype=hd refid=R_WINDOW.Window:elink., :link reftype=hd refid=R_GOTOXY.GotoXY:elink..
:h3 res=1204 id=R_DELAY.Delay
:i1.Delay
:p.:hp2.Delay:ehp2. (proc&ea.dure de l'unit&ea. Crt)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure Delay(Ms &colon. Word);
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.Ms:ehp2.
:pd.dur&ea.e en millisecondes
:eparml.
:p.:hp7.Description:ehp7.
:p.Attend Ms millisecondes.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Le fil est endormi (DosSleep) &colon. les autres programmes continuent. La pr&ea.cision est celle de l'horloge du noyau (100 Hz, 10 ms).
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_SOUND.Sound:elink., :link reftype=hd refid=R_KEYPRESSED.KeyPressed:elink..
:h3 res=1205 id=R_DELLINE.DelLine
:i1.DelLine
:p.:hp2.DelLine:ehp2. (proc&ea.dure de l'unit&ea. Crt)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure DelLine;
:exmp.
:p.:hp7.Description:ehp7.
:p.Supprime la ligne du curseur ; les lignes suivantes remontent.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_INSLINE.InsLine:elink., :link reftype=hd refid=R_CLREOL.ClrEol:elink..
:h3 res=1206 id=R_GOTOXY.GotoXY
:i1.GotoXY
:p.:hp2.GotoXY:ehp2. (proc&ea.dure de l'unit&ea. Crt)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure GotoXY(X, Y &colon. Byte);
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.X:ehp2.
:pd.colonne, 1 &ag. 80
:pt.:hp2.Y:ehp2.
:pd.ligne, 1 &ag. 25
:eparml.
:p.:hp7.Description:ehp7.
:p.Place le curseur &ag. la colonne X et &ag. la ligne Y de la fen&ec.tre courante (1, 1 est le coin sup&ea.rieur gauche).
:p.:hp7.Sous OS2-Zero:ehp7.
:p.L'&ea.cran texte d'une fen&ec.tre OS/2 fait 80 x 25 caract&eg.res.
:p.:hp7.Exemple:ehp7.
:xmp.
GotoXY(1, 25); Write('F1 Aide  F10 Quitter');
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_WHEREX.WhereX:elink., :link reftype=hd refid=R_WHEREY.WhereY:elink., :link reftype=hd refid=R_WINDOW.Window:elink..
:h3 res=1207 id=R_HIGHVIDEO.HighVideo
:i1.HighVideo
:p.:hp2.HighVideo:ehp2. (proc&ea.dure de l'unit&ea. Crt)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure HighVideo;
:exmp.
:p.:hp7.Description:ehp7.
:p.Passe en intensit&ea. forte &colon. met le bit 3 de la couleur des caract&eg.res (gris clair devient blanc).
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_LOWVIDEO.LowVideo:elink., :link reftype=hd refid=R_NORMVIDEO.NormVideo:elink..
:h3 res=1208 id=R_INSLINE.InsLine
:i1.InsLine
:p.:hp2.InsLine:ehp2. (proc&ea.dure de l'unit&ea. Crt)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure InsLine;
:exmp.
:p.:hp7.Description:ehp7.
:p.Ins&eg.re une ligne vide &ag. la ligne du curseur ; les lignes suivantes descendent, la derni&eg.re de la fen&ec.tre dispara&ic.t.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_DELLINE.DelLine:elink..
:h3 res=1209 id=R_KEYPRESSED.KeyPressed
:i1.KeyPressed
:p.:hp2.KeyPressed:ehp2. (fonction de l'unit&ea. Crt)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function KeyPressed &colon. Boolean;
:exmp.
:p.:hp7.Valeur rendue:ehp7.
:p.True si une touche est disponible.
:p.:hp7.Description:ehp7.
:p.Rend True si une touche attend dans le tampon du clavier, sans la lire.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Programme console seulement (clavier de la session). Une boucle d'attente doit appeler Delay ou DosSleep pour ne pas occuper le processeur.
:p.:hp7.Exemple:ehp7.
:xmp.
Repeat
  Write('.'); Delay(200);
Until KeyPressed;
C &colon.= ReadKey;
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_READKEY.ReadKey:elink., :link reftype=hd refid=R_DELAY.Delay:elink..
:h3 res=1210 id=R_LOWVIDEO.LowVideo
:i1.LowVideo
:p.:hp2.LowVideo:ehp2. (proc&ea.dure de l'unit&ea. Crt)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure LowVideo;
:exmp.
:p.:hp7.Description:ehp7.
:p.Passe en intensit&ea. faible &colon. efface le bit 3 de la couleur des caract&eg.res.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_HIGHVIDEO.HighVideo:elink., :link reftype=hd refid=R_NORMVIDEO.NormVideo:elink..
:h3 res=1211 id=R_NORMVIDEO.NormVideo
:i1.NormVideo
:p.:hp2.NormVideo:ehp2. (proc&ea.dure de l'unit&ea. Crt)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure NormVideo;
:exmp.
:p.:hp7.Description:ehp7.
:p.Revient &ag. l'attribut normal (gris clair sur noir, 7).
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_HIGHVIDEO.HighVideo:elink., :link reftype=hd refid=R_TEXTCOLOR.TextColor:elink..
:h3 res=1212 id=R_NOSOUND.NoSound
:i1.NoSound
:p.:hp2.NoSound:ehp2. (proc&ea.dure de l'unit&ea. Crt)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure NoSound;
:exmp.
:p.:hp7.Description:ehp7.
:p.Arr&ec.te le son du haut-parleur.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sans effet &colon. :link reftype=hd refid=R_SOUND.Sound:elink. s'arr&ec.te de lui-m&ec.me.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_SOUND.Sound:elink..
:h3 res=1213 id=R_READKEY.ReadKey
:i1.ReadKey
:p.:hp2.ReadKey:ehp2. (fonction de l'unit&ea. Crt)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function ReadKey &colon. Char;
:exmp.
:p.:hp7.Valeur rendue:ehp7.
:p.Le caract&eg.re lu.
:p.:hp7.Description:ehp7.
:p.Lit un caract&eg.re au clavier, sans l'afficher, en attendant si besoin. Une touche &ea.tendue (fl&eg.ches, F1...) rend d'abord #0, puis son code de balayage au second appel.
:p.:hp7.Exemple:ehp7.
:xmp.
C &colon.= ReadKey;
If C = #0 Then
  Case ReadKey Of
    #72 &colon. WriteLn('Haut');
    #80 &colon. WriteLn('Bas');
    #59 &colon. WriteLn('F1');
  End
Else If C = #27 Then WriteLn('Echap');
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_KEYPRESSED.KeyPressed:elink..
:h3 res=1214 id=R_SOUND.Sound
:i1.Sound
:p.:hp2.Sound:ehp2. (proc&ea.dure de l'unit&ea. Crt)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure Sound(Hz &colon. Word);
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.Hz:ehp2.
:pd.fr&ea.quence en hertz
:eparml.
:p.:hp7.Description:ehp7.
:p.&Ea.met un son de fr&ea.quence Hz sur le haut-parleur.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Le son dure environ 200 ms (appel de DosBeep) et le programme attend sa fin ; :link reftype=hd refid=R_NOSOUND.NoSound:elink. n'a donc rien &ag. arr&ec.ter.
:p.:hp7.Exemple:ehp7.
:xmp.
Sound(440); Delay(100); NoSound;
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_NOSOUND.NoSound:elink., :link reftype=hd refid=R_DELAY.Delay:elink..
:h3 res=1215 id=R_TEXTBACKGROUND.TextBackground
:i1.TextBackground
:p.:hp2.TextBackground:ehp2. (proc&ea.dure de l'unit&ea. Crt)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure TextBackground(Couleur &colon. Byte);
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.Couleur:ehp2.
:pd.Black..LightGray (0 &ag. 7)
:eparml.
:p.:hp7.Description:ehp7.
:p.Choisit la couleur du fond (0 &ag. 7) des caract&eg.res &ea.crits ensuite.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_TEXTCOLOR.TextColor:elink., :link reftype=hd refid=R_CLRSCR.ClrScr:elink..
:h3 res=1216 id=R_TEXTCOLOR.TextColor
:i1.TextColor
:p.:hp2.TextColor:ehp2. (proc&ea.dure de l'unit&ea. Crt)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure TextColor(Couleur &colon. Byte);
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.Couleur:ehp2.
:pd.Black..White (0 &ag. 15), &ea.ventuellement + Blink
:eparml.
:p.:hp7.Description:ehp7.
:p.Choisit la couleur des caract&eg.res &ea.crits ensuite (0 &ag. 15, plus :link reftype=hd refid=C_COULEURS_DE_CRT.Blink:elink. = 128 pour le clignotement). Modifie :link reftype=hd refid=C_TEXTATTR.TextAttr:elink..
:p.:hp7.Exemple:ehp7.
:xmp.
TextColor(LightRed); WriteLn('Erreur');
TextColor(LightGray);
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_TEXTBACKGROUND.TextBackground:elink., :link reftype=hd refid=C_COULEURS_DE_CRT.Couleurs de Crt:elink., :link reftype=hd refid=C_TEXTATTR.TextAttr:elink..
:h3 res=1217 id=R_TEXTMODE.TextMode
:i1.TextMode
:p.:hp2.TextMode:ehp2. (proc&ea.dure de l'unit&ea. Crt)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure TextMode(Mode &colon. Word);
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.Mode:ehp2.
:pd.constante de mode (CO80 = 3 en g&ea.n&ea.ral)
:eparml.
:p.:hp7.Description:ehp7.
:p.Choisit le mode texte (BW40, CO40, BW80, CO80, Mono, Font8x8) ; r&ea.initialise la fen&ec.tre et les couleurs. :link reftype=hd refid=C_LASTMODE.LastMode:elink. garde le mode courant.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.La console d'OS2-Zero reste en 80 x 25 couleurs.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=C_MODES_TEXTE_DE_CRT.Modes texte de Crt:elink., :link reftype=hd refid=C_LASTMODE.LastMode:elink..
:h3 res=1218 id=R_WHEREX.WhereX
:i1.WhereX
:p.:hp2.WhereX:ehp2. (fonction de l'unit&ea. Crt)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function WhereX &colon. Byte;
:exmp.
:p.:hp7.Valeur rendue:ehp7.
:p.La colonne (1 et plus).
:p.:hp7.Description:ehp7.
:p.Rend la colonne du curseur, relative &ag. la fen&ec.tre courante.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_WHEREY.WhereY:elink., :link reftype=hd refid=R_GOTOXY.GotoXY:elink..
:h3 res=1219 id=R_WHEREY.WhereY
:i1.WhereY
:p.:hp2.WhereY:ehp2. (fonction de l'unit&ea. Crt)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function WhereY &colon. Byte;
:exmp.
:p.:hp7.Valeur rendue:ehp7.
:p.La ligne (1 et plus).
:p.:hp7.Description:ehp7.
:p.Rend la ligne du curseur, relative &ag. la fen&ec.tre courante.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_WHEREX.WhereX:elink., :link reftype=hd refid=R_GOTOXY.GotoXY:elink..
:h3 res=1220 id=R_WINDOW.Window
:i1.Window
:p.:hp2.Window:ehp2. (proc&ea.dure de l'unit&ea. Crt)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure Window(X1, Y1, X2, Y2 &colon. Byte);
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.X1, Y1:ehp2.
:pd.coin sup&ea.rieur gauche
:pt.:hp2.X2, Y2:ehp2.
:pd.coin inf&ea.rieur droit
:eparml.
:p.:hp7.Description:ehp7.
:p.D&ea.finit une fen&ec.tre de texte &colon. ClrScr, GotoXY, le d&ea.filement et l'&ea.criture se limitent ensuite &ag. ce rectangle (coordonn&ea.es absolues de l'&ea.cran). :link reftype=hd refid=C_WINDMIN.WindMin:elink. et :link reftype=hd refid=C_WINDMIN.WindMax:elink. la m&ea.morisent.
:p.:hp7.Exemple:ehp7.
:xmp.
Window(10, 5, 70, 20);
TextBackground(Cyan); ClrScr;
WriteLn('Dans la fen'#136'tre');
Window(1, 1, 80, 25);   { tout l ecran }
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_CLRSCR.ClrScr:elink., :link reftype=hd refid=C_WINDMIN.WindMin:elink., :link reftype=hd refid=R_GOTOXY.GotoXY:elink..
:h2 res=1221 id=U_DOS.Unit&ea. Dos
:i1.Dos
:i1.Unit&ea. Dos
:p.L'unit&ea. :hp2.Dos:ehp2. donne acc&eg.s au syst&eg.me &colon. date et heure, fichiers et r&ea.pertoires (recherche, attributs), espace disque, environnement, lancement de programmes.
:p.Sous OS2-Zero, ces routines appellent le noyau (pas d'interruption DOS) ; les fonctions de bas niveau (Intr, MsDos, vecteurs d'interruption) sont &ea.mul&ea.es ou sans effet. Types &colon. :link reftype=hd refid=T_SEARCHREC.SearchRec:elink., :link reftype=hd refid=T_DATETIME.DateTime:elink., :link reftype=hd refid=T_REGISTERS.Registers:elink., :link reftype=hd refid=T_PATHSTR.PathStr:elink.. Constantes &colon. :link reftype=hd refid=C_ATTRIBUTS_DE_FICHIER.Attributs de fichier:elink., :link reftype=hd refid=C_INDICATEURS_DU_PROCESSEUR.Indicateurs du processeur:elink.. Variable &colon. :link reftype=hd refid=C_DOSERROR.DosError:elink..
:p.:hp7.Proc&ea.dures et fonctions (34):ehp7.
:p.:link reftype=hd refid=R_DISKFREE.DiskFree:elink., :link reftype=hd refid=R_DISKSIZE.DiskSize:elink., :link reftype=hd refid=R_DOSEXITCODE.DosExitCode:elink., :link reftype=hd refid=R_DOSVERSION.DosVersion:elink., :link reftype=hd refid=R_ENVCOUNT.EnvCount:elink., :link reftype=hd refid=R_ENVSTR.EnvStr:elink., :link reftype=hd refid=R_EXEC.Exec:elink., :link reftype=hd refid=R_FEXPAND.FExpand:elink., :link reftype=hd refid=R_FINDCLOSE.FindClose:elink., :link reftype=hd refid=R_FINDFIRST.FindFirst:elink., :link reftype=hd refid=R_FINDNEXT.FindNext:elink., :link reftype=hd refid=R_FSEARCH.FSearch:elink., :link reftype=hd refid=R_FSPLIT.FSplit:elink., :link reftype=hd refid=R_GETCBREAK.GetCBreak:elink., :link reftype=hd refid=R_GETDATE.GetDate:elink., :link reftype=hd refid=R_GETENV.GetEnv:elink., :link reftype=hd refid=R_GETFATTR.GetFAttr:elink., :link reftype=hd refid=R_GETFTIME.GetFTime:elink., :link reftype=hd refid=R_GETINTVEC.GetIntVec:elink., :link reftype=hd refid=R_GETTIME.GetTime:elink., :link reftype=hd refid=R_GETVERIFY.GetVerify:elink., :link reftype=hd refid=R_INTR.Intr:elink., :link reftype=hd refid=R_KEEP.Keep:elink., :link reftype=hd refid=R_MSDOS.MsDos:elink., :link reftype=hd refid=R_PACKTIME.PackTime:elink., :link reftype=hd refid=R_SETCBREAK.SetCBreak:elink., :link reftype=hd refid=R_SETDATE.SetDate:elink., :link reftype=hd refid=R_SETFATTR.SetFAttr:elink., :link reftype=hd refid=R_SETFTIME.SetFTime:elink., :link reftype=hd refid=R_SETINTVEC.SetIntVec:elink., :link reftype=hd refid=R_SETTIME.SetTime:elink., :link reftype=hd refid=R_SETVERIFY.SetVerify:elink., :link reftype=hd refid=R_SWAPVECTORS.SwapVectors:elink., :link reftype=hd refid=R_UNPACKTIME.UnpackTime:elink..
:h3 res=1222 id=R_DISKFREE.DiskFree
:i1.DiskFree
:p.:hp2.DiskFree:ehp2. (fonction de l'unit&ea. Dos)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function DiskFree(Unite &colon. Byte) &colon. LongInt;
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.Unite:ehp2.
:pd.0 &colon. unit&ea. courante, 1 &colon. A&colon., 3 &colon. C&colon....
:eparml.
:p.:hp7.Valeur rendue:ehp7.
:p.Octets libres (valeur 32 bits).
:p.:hp7.Description:ehp7.
:p.Rend l'espace libre d'une unit&ea., en octets.
:p.:hp7.Exemple:ehp7.
:xmp.
WriteLn('Libre sur C&colon. ', DiskFree(3) Div 1024, ' Ko');
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_DISKSIZE.DiskSize:elink..
:h3 res=1223 id=R_DISKSIZE.DiskSize
:i1.DiskSize
:p.:hp2.DiskSize:ehp2. (fonction de l'unit&ea. Dos)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function DiskSize(Unite &colon. Byte) &colon. LongInt;
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.Unite:ehp2.
:pd.0 &colon. courante, 3 &colon. C&colon....
:eparml.
:p.:hp7.Valeur rendue:ehp7.
:p.Taille en octets (valeur 32 bits).
:p.:hp7.Description:ehp7.
:p.Rend la taille totale d'une unit&ea., en octets.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_DISKFREE.DiskFree:elink..
:h3 res=1224 id=R_DOSEXITCODE.DosExitCode
:i1.DosExitCode
:p.:hp2.DosExitCode:ehp2. (fonction de l'unit&ea. Dos)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function DosExitCode &colon. Word;
:exmp.
:p.:hp7.Valeur rendue:ehp7.
:p.Le code pass&ea. &ag. Halt par ce programme.
:p.:hp7.Description:ehp7.
:p.Rend le code de retour du dernier programme lanc&ea. par Exec.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_EXEC.Exec:elink..
:h3 res=1225 id=R_DOSVERSION.DosVersion
:i1.DosVersion
:p.:hp2.DosVersion:ehp2. (fonction de l'unit&ea. Dos)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function DosVersion &colon. Word;
:exmp.
:p.:hp7.Valeur rendue:ehp7.
:p.Sous OS2-Zero &colon. 20 (Lo = 20, Hi = 0), la num&ea.rotation d'OS/2 2.x (20 = OS/2 2.0).
:p.:hp7.Description:ehp7.
:p.Rend la version du syst&eg.me &colon. octet faible = version majeure, octet fort = version mineure.
:p.:hp7.Exemple:ehp7.
:xmp.
WriteLn('Version ', Lo(DosVersion), '.', Hi(DosVersion));
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_GETENV.GetEnv:elink..
:h3 res=1226 id=R_ENVCOUNT.EnvCount
:i1.EnvCount
:p.:hp2.EnvCount:ehp2. (fonction de l'unit&ea. Dos)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function EnvCount &colon. Integer;
:exmp.
:p.:hp7.Valeur rendue:ehp7.
:p.Le nombre de cha&ic.nes NOM=valeur.
:p.:hp7.Description:ehp7.
:p.Rend le nombre de variables d'environnement.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_ENVSTR.EnvStr:elink., :link reftype=hd refid=R_GETENV.GetEnv:elink..
:h3 res=1227 id=R_ENVSTR.EnvStr
:i1.EnvStr
:p.:hp2.EnvStr:ehp2. (fonction de l'unit&ea. Dos)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function EnvStr(Index &colon. Integer) &colon. String;
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.Index:ehp2.
:pd.1 &ag. EnvCount
:eparml.
:p.:hp7.Valeur rendue:ehp7.
:p.La cha&ic.ne NOM=valeur.
:p.:hp7.Description:ehp7.
:p.Rend la variable d'environnement num&ea.ro Index, sous la forme NOM=valeur.
:p.:hp7.Exemple:ehp7.
:xmp.
For I &colon.= 1 To EnvCount Do WriteLn(EnvStr(I));
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_ENVCOUNT.EnvCount:elink., :link reftype=hd refid=R_GETENV.GetEnv:elink..
:h3 res=1228 id=R_EXEC.Exec
:i1.Exec
:p.:hp2.Exec:ehp2. (proc&ea.dure de l'unit&ea. Dos)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure Exec(Programme, Ligne &colon. String);
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.Programme:ehp2.
:pd.chemin complet du .EXE
:pt.:hp2.Ligne:ehp2.
:pd.param&eg.tres
:eparml.
:p.:hp7.Description:ehp7.
:p.Lance le programme Programme avec la ligne de commande Ligne et attend sa fin. :link reftype=hd refid=C_DOSERROR.DosError:elink. vaut 0 si le lancement a r&ea.ussi ; :link reftype=hd refid=R_DOSEXITCODE.DosExitCode:elink. donne ensuite son code de retour.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Le programme est lanc&ea. dans la m&ec.me session (comme CreateProcess suivi d'une attente). Pour une commande interne de CMD.EXE (DIR, COPY...), lancez GetEnv('COMSPEC') avec '/C commande'. SwapVectors n'est pas n&ea.cessaire.
:p.:hp7.Exemple:ehp7.
:xmp.
Uses Dos;
Begin
  Exec(GetEnv('COMSPEC'), '/C DIR C&colon.\*.SYS');
  If DosError <> 0 Then WriteLn('Erreur ', DosError)
  Else WriteLn('Code de retour &colon. ', DosExitCode);
End.
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_DOSEXITCODE.DosExitCode:elink., :link reftype=hd refid=C_DOSERROR.DosError:elink., :link reftype=hd refid=R_SWAPVECTORS.SwapVectors:elink..
:h3 res=1229 id=R_FEXPAND.FExpand
:i1.FExpand
:p.:hp2.FExpand:ehp2. (fonction de l'unit&ea. Dos)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function FExpand(Nom &colon. PathStr) &colon. PathStr;
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.Nom:ehp2.
:pd.nom relatif
:eparml.
:p.:hp7.Valeur rendue:ehp7.
:p.Le chemin complet, en majuscules &colon. FExpand('A.TXT') = C&colon.\A.TXT.
:p.:hp7.Description:ehp7.
:p.Rend le nom complet d'un fichier (unit&ea., r&ea.pertoire), &ag. partir du r&ea.pertoire courant.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_FSPLIT.FSplit:elink., :link reftype=hd refid=R_FSEARCH.FSearch:elink..
:h3 res=1230 id=R_FINDCLOSE.FindClose
:i1.FindClose
:p.:hp2.FindClose:ehp2. (proc&ea.dure de l'unit&ea. Dos)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure FindClose(Var S &colon. SearchRec);
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.S:ehp2.
:pd.enregistrement de la recherche
:eparml.
:p.:hp7.Description:ehp7.
:p.Termine une recherche et lib&eg.re son descripteur.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_FINDFIRST.FindFirst:elink..
:h3 res=1231 id=R_FINDFIRST.FindFirst
:i1.FindFirst
:p.:hp2.FindFirst:ehp2. (proc&ea.dure de l'unit&ea. Dos)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure FindFirst(Chemin &colon. String; Attr &colon. Word; Var S &colon. SearchRec);
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.Chemin:ehp2.
:pd.masque, par exemple C&colon.\OS2\*.EXE
:pt.:hp2.Attr:ehp2.
:pd.attributs accept&ea.s &colon. AnyFile, Directory...
:pt.:hp2.S:ehp2.
:pd.re&cc.oit Name, Size, Time, Attr
:eparml.
:p.:hp7.Description:ehp7.
:p.Cherche le premier fichier qui correspond au masque Chemin (caract&eg.res g&ea.n&ea.riques * et ?) et aux attributs Attr. Le r&ea.sultat est dans S ; :link reftype=hd refid=C_DOSERROR.DosError:elink. vaut 0 si un fichier a &ea.t&ea. trouv&ea., 18 s'il n'y en a plus (2 ou 3 si le chemin est faux).
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Fermez la recherche par :link reftype=hd refid=R_FINDCLOSE.FindClose:elink. &colon. le noyau garde un descripteur de recherche ouvert.
:p.:hp7.Exemple:ehp7.
:xmp.
Uses Dos;
Var S &colon. SearchRec;
Begin
  FindFirst('C&colon.\*.EXE', AnyFile, S);
  While DosError = 0 Do
  Begin
    WriteLn(S.Name&colon.14, S.Size&colon.10);
    FindNext(S);
  End;
  FindClose(S);
End.
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_FINDNEXT.FindNext:elink., :link reftype=hd refid=R_FINDCLOSE.FindClose:elink., :link reftype=hd refid=T_SEARCHREC.SearchRec:elink., :link reftype=hd refid=C_DOSERROR.DosError:elink..
:h3 res=1232 id=R_FINDNEXT.FindNext
:i1.FindNext
:p.:hp2.FindNext:ehp2. (proc&ea.dure de l'unit&ea. Dos)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure FindNext(Var S &colon. SearchRec);
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.S:ehp2.
:pd.enregistrement rempli par FindFirst
:eparml.
:p.:hp7.Description:ehp7.
:p.Continue la recherche commenc&ea.e par FindFirst. DosError vaut 18 quand il n'y a plus de fichier.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_FINDFIRST.FindFirst:elink., :link reftype=hd refid=R_FINDCLOSE.FindClose:elink..
:h3 res=1233 id=R_FSEARCH.FSearch
:i1.FSearch
:p.:hp2.FSearch:ehp2. (fonction de l'unit&ea. Dos)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function FSearch(Nom &colon. PathStr; ListeRep &colon. String) &colon. PathStr;
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.Nom:ehp2.
:pd.nom du fichier
:pt.:hp2.ListeRep:ehp2.
:pd.liste de r&ea.pertoires, par exemple GetEnv('PATH')
:eparml.
:p.:hp7.Valeur rendue:ehp7.
:p.Le nom trouv&ea. (avec son r&ea.pertoire s'il vient de ListeRep), ou une cha&ic.ne vide.
:p.:hp7.Description:ehp7.
:p.Cherche un fichier dans le r&ea.pertoire courant, puis dans chacun des r&ea.pertoires de ListeRep (s&ea.par&ea.s par ;).
:p.:hp7.Exemple:ehp7.
:xmp.
S &colon.= FSearch('CMD.EXE', GetEnv('PATH'));
If S = '' Then WriteLn('introuvable');
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_FEXPAND.FExpand:elink., :link reftype=hd refid=R_FSPLIT.FSplit:elink..
:h3 res=1234 id=R_FSPLIT.FSplit
:i1.FSplit
:p.:hp2.FSplit:ehp2. (proc&ea.dure de l'unit&ea. Dos)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure FSplit(Chemin &colon. PathStr; Var Rep &colon. DirStr; Var Nom &colon. NameStr; Var Ext &colon. ExtStr);
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.Chemin:ehp2.
:pd.nom complet
:pt.:hp2.Rep:ehp2.
:pd.re&cc.oit C&colon.\OS2\
:pt.:hp2.Nom:ehp2.
:pd.re&cc.oit CMD
:pt.:hp2.Ext:ehp2.
:pd.re&cc.oit .EXE
:eparml.
:p.:hp7.Description:ehp7.
:p.S&ea.pare un nom de fichier en r&ea.pertoire (avec le \ final), nom et extension (avec le point).
:p.:hp7.Exemple:ehp7.
:xmp.
FSplit('C&colon.\OS2\CMD.EXE', D, N, E);
WriteLn(D, ' | ', N, ' | ', E);
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_FEXPAND.FExpand:elink., :link reftype=hd refid=T_PATHSTR.PathStr:elink..
:h3 res=1235 id=R_GETCBREAK.GetCBreak
:i1.GetCBreak
:p.:hp2.GetCBreak:ehp2. (proc&ea.dure de l'unit&ea. Dos)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure GetCBreak(Var Etat &colon. Boolean);
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.Etat:ehp2.
:pd.re&cc.oit l'&ea.tat
:eparml.
:p.:hp7.Description:ehp7.
:p.Lit l'&ea.tat de la v&ea.rification de Ctrl+Break.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sans effet r&ea.el (OS/2 g&eg.re Ctrl+C lui-m&ec.me).
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_SETCBREAK.SetCBreak:elink..
:h3 res=1236 id=R_GETDATE.GetDate
:i1.GetDate
:p.:hp2.GetDate:ehp2. (proc&ea.dure de l'unit&ea. Dos)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure GetDate(Var Annee, Mois, Jour, JourSemaine &colon. Word);
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.Annee:ehp2.
:pd.1980 &ag. 2099
:pt.:hp2.Mois:ehp2.
:pd.1 &ag. 12
:pt.:hp2.Jour:ehp2.
:pd.1 &ag. 31
:pt.:hp2.JourSemaine:ehp2.
:pd.0 dimanche &ag. 6 samedi
:eparml.
:p.:hp7.Description:ehp7.
:p.Lit la date du syst&eg.me.
:p.:hp7.Exemple:ehp7.
:xmp.
Uses Dos;
Var A, M, J, S &colon. Word;
Begin
  GetDate(A, M, J, S);
  WriteLn(J, '/', M, '/', A);
End.
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_GETTIME.GetTime:elink., :link reftype=hd refid=R_SETDATE.SetDate:elink..
:h3 res=1237 id=R_GETENV.GetEnv
:i1.GetEnv
:p.:hp2.GetEnv:ehp2. (fonction de l'unit&ea. Dos)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function GetEnv(Nom &colon. String) &colon. String;
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.Nom:ehp2.
:pd.nom de la variable (sans le signe =)
:eparml.
:p.:hp7.Valeur rendue:ehp7.
:p.Sa valeur.
:p.:hp7.Description:ehp7.
:p.Rend la valeur d'une variable d'environnement (PATH, COMSPEC, TEMP...), ou une cha&ic.ne vide si elle n'existe pas.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Les variables viennent de CONFIG.SYS (SET) et de la commande SET de CMD.EXE.
:p.:hp7.Exemple:ehp7.
:xmp.
WriteLn('Interpr'#130'teur &colon. ', GetEnv('COMSPEC'));
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_ENVCOUNT.EnvCount:elink., :link reftype=hd refid=R_ENVSTR.EnvStr:elink..
:h3 res=1238 id=R_GETFATTR.GetFAttr
:i1.GetFAttr
:p.:hp2.GetFAttr:ehp2. (proc&ea.dure de l'unit&ea. Dos)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure GetFAttr(Var F; Var Attr &colon. Word);
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.F:ehp2.
:pd.variable fichier associ&ea.e
:pt.:hp2.Attr:ehp2.
:pd.re&cc.oit ReadOnly, Hidden, SysFile, Directory, Archive...
:eparml.
:p.:hp7.Description:ehp7.
:p.Lit les attributs du fichier associ&ea. &ag. F (par Assign, fichier ferm&ea.). DosError donne l'erreur.
:p.:hp7.Exemple:ehp7.
:xmp.
Assign(F, 'C&colon.\CONFIG.SYS'); GetFAttr(F, A);
If A And ReadOnly <> 0 Then WriteLn('lecture seule');
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_SETFATTR.SetFAttr:elink., :link reftype=hd refid=C_ATTRIBUTS_DE_FICHIER.Attributs de fichier:elink..
:h3 res=1239 id=R_GETFTIME.GetFTime
:i1.GetFTime
:p.:hp2.GetFTime:ehp2. (proc&ea.dure de l'unit&ea. Dos)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure GetFTime(Var F; Var Heure &colon. LongInt);
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.F:ehp2.
:pd.fichier ouvert
:pt.:hp2.Heure:ehp2.
:pd.date et heure compact&ea.es
:eparml.
:p.:hp7.Description:ehp7.
:p.Lit la date et l'heure de derni&eg.re &ea.criture d'un fichier ouvert, sous forme compact&ea.e (&ag. d&ea.coder par UnpackTime).
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_SETFTIME.SetFTime:elink., :link reftype=hd refid=R_UNPACKTIME.UnpackTime:elink..
:h3 res=1240 id=R_GETINTVEC.GetIntVec
:i1.GetIntVec
:p.:hp2.GetIntVec:ehp2. (proc&ea.dure de l'unit&ea. Dos)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure GetIntVec(N &colon. Byte; Var Vecteur &colon. Pointer);
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.N:ehp2.
:pd.num&ea.ro
:pt.:hp2.Vecteur:ehp2.
:pd.adresse
:eparml.
:p.:hp7.Description:ehp7.
:p.Dans Turbo Pascal, lit un vecteur d'interruption.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sans effet sous OS2-Zero &colon. les programmes n'ont pas de table d'interruptions DOS.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_SETINTVEC.SetIntVec:elink..
:h3 res=1241 id=R_GETTIME.GetTime
:i1.GetTime
:p.:hp2.GetTime:ehp2. (proc&ea.dure de l'unit&ea. Dos)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure GetTime(Var Heure, Minute, Seconde, Centieme &colon. Word);
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.Heure:ehp2.
:pd.0 &ag. 23
:pt.:hp2.Minute:ehp2.
:pd.0 &ag. 59
:pt.:hp2.Seconde:ehp2.
:pd.0 &ag. 59
:pt.:hp2.Centieme:ehp2.
:pd.centi&eg.mes de seconde
:eparml.
:p.:hp7.Description:ehp7.
:p.Lit l'heure du syst&eg.me.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_GETDATE.GetDate:elink., :link reftype=hd refid=R_SETTIME.SetTime:elink..
:h3 res=1242 id=R_GETVERIFY.GetVerify
:i1.GetVerify
:p.:hp2.GetVerify:ehp2. (proc&ea.dure de l'unit&ea. Dos)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure GetVerify(Var Etat &colon. Boolean);
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.Etat:ehp2.
:pd.re&cc.oit l'&ea.tat
:eparml.
:p.:hp7.Description:ehp7.
:p.Lit l'&ea.tat de la v&ea.rification des &ea.critures (VERIFY).
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sans effet.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_SETVERIFY.SetVerify:elink..
:h3 res=1243 id=R_INTR.Intr
:i1.Intr
:p.:hp2.Intr:ehp2. (proc&ea.dure de l'unit&ea. Dos)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure Intr(N &colon. Byte; Var Regs &colon. Registers);
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.N:ehp2.
:pd.num&ea.ro d'interruption
:pt.:hp2.Regs:ehp2.
:pd.registres
:eparml.
:p.:hp7.Description:ehp7.
:p.Appelle l'interruption logicielle N avec les registres Regs.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.&Ea.mul&ea.e pour INT 21h comme :link reftype=hd refid=R_MSDOS.MsDos:elink. ; les interruptions du BIOS ne sont pas accessibles &ag. un programme 32 bits (seuls les programmes DOS, compil&ea.s par -CD, tournent dans la machine virtuelle DOS).
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_MSDOS.MsDos:elink., :link reftype=hd refid=T_REGISTERS.Registers:elink..
:h3 res=1244 id=R_KEEP.Keep
:i1.Keep
:p.:hp2.Keep:ehp2. (proc&ea.dure de l'unit&ea. Dos)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure Keep(Code &colon. Word);
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.Code:ehp2.
:pd.code de retour
:eparml.
:p.:hp7.Description:ehp7.
:p.Dans Turbo Pascal, termine le programme en le laissant r&ea.sident (TSR).
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Pour un programme -COS2, Keep termine simplement le programme ; la r&ea.sidence n'existe que pour un programme DOS (-CD).
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_HALT.Halt:elink..
:h3 res=1245 id=R_MSDOS.MsDos
:i1.MsDos
:p.:hp2.MsDos:ehp2. (proc&ea.dure de l'unit&ea. Dos)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure MsDos(Var Regs &colon. Registers);
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.Regs:ehp2.
:pd.registres AX, BX... (type Registers)
:eparml.
:p.:hp7.Description:ehp7.
:p.Appelle une fonction du DOS (INT 21h) avec les registres Regs.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.&Ea.mulation partielle, sans vraie interruption &colon. fonctions 4Ch (fin du programme, AL = code), 30h (version), 2Ah (date) et quelques autres. Pour le reste, appelez l'API d'OS/2 (DosOpen, DosRead...).
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_INTR.Intr:elink., :link reftype=hd refid=T_REGISTERS.Registers:elink..
:h3 res=1246 id=R_PACKTIME.PackTime
:i1.PackTime
:p.:hp2.PackTime:ehp2. (proc&ea.dure de l'unit&ea. Dos)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure PackTime(Var DT &colon. DateTime; Var Heure &colon. LongInt);
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.DT:ehp2.
:pd.date et heure
:pt.:hp2.Heure:ehp2.
:pd.re&cc.oit la valeur compact&ea.e
:eparml.
:p.:hp7.Description:ehp7.
:p.Compacte un enregistrement :link reftype=hd refid=T_DATETIME.DateTime:elink. dans le format des dates de fichiers (DOS).
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_UNPACKTIME.UnpackTime:elink., :link reftype=hd refid=T_DATETIME.DateTime:elink..
:h3 res=1247 id=R_SETCBREAK.SetCBreak
:i1.SetCBreak
:p.:hp2.SetCBreak:ehp2. (proc&ea.dure de l'unit&ea. Dos)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure SetCBreak(Etat &colon. Boolean);
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.Etat:ehp2.
:pd.True ou False
:eparml.
:p.:hp7.Description:ehp7.
:p.Change l'&ea.tat de la v&ea.rification de Ctrl+Break.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sans effet.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_GETCBREAK.GetCBreak:elink..
:h3 res=1248 id=R_SETDATE.SetDate
:i1.SetDate
:p.:hp2.SetDate:ehp2. (proc&ea.dure de l'unit&ea. Dos)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure SetDate(Annee, Mois, Jour &colon. Word);
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.Annee, Mois, Jour:ehp2.
:pd.nouvelle date
:eparml.
:p.:hp7.Description:ehp7.
:p.R&eg.gle la date du syst&eg.me (horloge CMOS).
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_GETDATE.GetDate:elink., :link reftype=hd refid=R_SETTIME.SetTime:elink..
:h3 res=1249 id=R_SETFATTR.SetFAttr
:i1.SetFAttr
:p.:hp2.SetFAttr:ehp2. (proc&ea.dure de l'unit&ea. Dos)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure SetFAttr(Var F; Attr &colon. Word);
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.F:ehp2.
:pd.variable fichier
:pt.:hp2.Attr:ehp2.
:pd.nouveaux attributs
:eparml.
:p.:hp7.Description:ehp7.
:p.Change les attributs du fichier associ&ea. &ag. F (fichier ferm&ea.).
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_GETFATTR.GetFAttr:elink..
:h3 res=1250 id=R_SETFTIME.SetFTime
:i1.SetFTime
:p.:hp2.SetFTime:ehp2. (proc&ea.dure de l'unit&ea. Dos)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure SetFTime(Var F; Heure &colon. LongInt);
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.F:ehp2.
:pd.fichier ouvert
:pt.:hp2.Heure:ehp2.
:pd.valeur compact&ea.e (PackTime)
:eparml.
:p.:hp7.Description:ehp7.
:p.Change la date et l'heure d'un fichier ouvert.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_GETFTIME.GetFTime:elink., :link reftype=hd refid=R_PACKTIME.PackTime:elink..
:h3 res=1251 id=R_SETINTVEC.SetIntVec
:i1.SetIntVec
:p.:hp2.SetIntVec:ehp2. (proc&ea.dure de l'unit&ea. Dos)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure SetIntVec(N &colon. Byte; Vecteur &colon. Pointer);
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.N:ehp2.
:pd.num&ea.ro
:pt.:hp2.Vecteur:ehp2.
:pd.adresse
:eparml.
:p.:hp7.Description:ehp7.
:p.Dans Turbo Pascal, installe un gestionnaire d'interruption.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sans effet sous OS2-Zero.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_GETINTVEC.GetIntVec:elink..
:h3 res=1252 id=R_SETTIME.SetTime
:i1.SetTime
:p.:hp2.SetTime:ehp2. (proc&ea.dure de l'unit&ea. Dos)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure SetTime(Heure, Minute, Seconde, Centieme &colon. Word);
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.Heure...:ehp2.
:pd.nouvelle heure
:eparml.
:p.:hp7.Description:ehp7.
:p.R&eg.gle l'heure du syst&eg.me.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_GETTIME.GetTime:elink., :link reftype=hd refid=R_SETDATE.SetDate:elink..
:h3 res=1253 id=R_SETVERIFY.SetVerify
:i1.SetVerify
:p.:hp2.SetVerify:ehp2. (proc&ea.dure de l'unit&ea. Dos)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure SetVerify(Etat &colon. Boolean);
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.Etat:ehp2.
:pd.True ou False
:eparml.
:p.:hp7.Description:ehp7.
:p.Change l'&ea.tat de VERIFY.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sans effet.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_GETVERIFY.GetVerify:elink..
:h3 res=1254 id=R_SWAPVECTORS.SwapVectors
:i1.SwapVectors
:p.:hp2.SwapVectors:ehp2. (proc&ea.dure de l'unit&ea. Dos)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure SwapVectors;
:exmp.
:p.:hp7.Description:ehp7.
:p.Dans Turbo Pascal, &ea.change les vecteurs d'interruption avant et apr&eg.s Exec.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sans effet (mode prot&ea.g&ea. 32 bits).
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_EXEC.Exec:elink..
:h3 res=1255 id=R_UNPACKTIME.UnpackTime
:i1.UnpackTime
:p.:hp2.UnpackTime:ehp2. (proc&ea.dure de l'unit&ea. Dos)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure UnpackTime(Heure &colon. LongInt; Var DT &colon. DateTime);
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.Heure:ehp2.
:pd.valeur compact&ea.e
:pt.:hp2.DT:ehp2.
:pd.re&cc.oit l'ann&ea.e, le mois, le jour, l'heure...
:eparml.
:p.:hp7.Description:ehp7.
:p.D&ea.code une date et heure compact&ea.e (GetFTime, SearchRec.Time) dans un :link reftype=hd refid=T_DATETIME.DateTime:elink..
:p.:hp7.Exemple:ehp7.
:xmp.
FindFirst('C&colon.\*.SYS', AnyFile, S);
UnpackTime(S.Time, DT);
WriteLn(S.Name, ' ', DT.Day, '/', DT.Month, '/', DT.Year);
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_PACKTIME.PackTime:elink., :link reftype=hd refid=T_DATETIME.DateTime:elink., :link reftype=hd refid=T_SEARCHREC.SearchRec:elink..
:h2 res=1256 id=U_STRINGS.Unit&ea. Strings
:i1.Strings
:i1.Unit&ea. Strings
:p.L'unit&ea. :hp2.Strings:ehp2. manipule les cha&ic.nes &ag. z&ea.ro terminal (:link reftype=hd refid=T_PCHAR.PChar:elink.), celles de l'API d'OS/2 et du langage C.
:p.:hp7.Proc&ea.dures et fonctions (20):ehp7.
:p.:link reftype=hd refid=R_STRCAT.StrCat:elink., :link reftype=hd refid=R_STRCOMP.StrComp:elink., :link reftype=hd refid=R_STRCOPY.StrCopy:elink., :link reftype=hd refid=R_STRDISPOSE.StrDispose:elink., :link reftype=hd refid=R_STRECOPY.StrECopy:elink., :link reftype=hd refid=R_STREND.StrEnd:elink., :link reftype=hd refid=R_STRICOMP.StrIComp:elink., :link reftype=hd refid=R_STRLCAT.StrLCat:elink., :link reftype=hd refid=R_STRLCOPY.StrLCopy:elink., :link reftype=hd refid=R_STRLEN.StrLen:elink., :link reftype=hd refid=R_STRLICOMP.StrLIComp:elink., :link reftype=hd refid=R_STRLOWER.StrLower:elink., :link reftype=hd refid=R_STRMOVE.StrMove:elink., :link reftype=hd refid=R_STRNEW.StrNew:elink., :link reftype=hd refid=R_STRPAS.StrPas:elink., :link reftype=hd refid=R_STRPCOPY.StrPCopy:elink., :link reftype=hd refid=R_STRPOS.StrPos:elink., :link reftype=hd refid=R_STRRSCAN.StrRScan:elink., :link reftype=hd refid=R_STRSCAN.StrScan:elink., :link reftype=hd refid=R_STRUPPER.StrUpper:elink..
:h3 res=1257 id=R_STRCAT.StrCat
:i1.StrCat
:p.:hp2.StrCat:ehp2. (fonction de l'unit&ea. Strings)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function StrCat(Dest, Source &colon. PChar) &colon. PChar;
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.Dest:ehp2.
:pd.cha&ic.ne compl&ea.t&ea.e
:pt.:hp2.Source:ehp2.
:pd.cha&ic.ne ajout&ea.e
:eparml.
:p.:hp7.Valeur rendue:ehp7.
:p.Dest.
:p.:hp7.Description:ehp7.
:p.Ajoute Source &ag. la fin de Dest.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_STRLCAT.StrLCat:elink., :link reftype=hd refid=R_STRCOPY.StrCopy:elink..
:h3 res=1258 id=R_STRCOMP.StrComp
:i1.StrComp
:p.:hp2.StrComp:ehp2. (fonction de l'unit&ea. Strings)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function StrComp(S1, S2 &colon. PChar) &colon. LongInt;
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.S1, S2:ehp2.
:pd.cha&ic.nes compar&ea.es
:eparml.
:p.:hp7.Valeur rendue:ehp7.
:p.< 0 si S1 < S2, 0 si &ea.gales, > 0 si S1 > S2.
:p.:hp7.Description:ehp7.
:p.Compare deux cha&ic.nes, en tenant compte des majuscules.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_STRICOMP.StrIComp:elink., :link reftype=hd refid=R_STRLICOMP.StrLIComp:elink..
:h3 res=1259 id=R_STRCOPY.StrCopy
:i1.StrCopy
:p.:hp2.StrCopy:ehp2. (fonction de l'unit&ea. Strings)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function StrCopy(Dest, Source &colon. PChar) &colon. PChar;
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.Dest:ehp2.
:pd.tampon de destination
:pt.:hp2.Source:ehp2.
:pd.cha&ic.ne copi&ea.e
:eparml.
:p.:hp7.Valeur rendue:ehp7.
:p.Dest.
:p.:hp7.Description:ehp7.
:p.Copie Source (avec son #0) dans Dest et rend Dest. Dest doit &ec.tre assez grand.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_STRLCOPY.StrLCopy:elink., :link reftype=hd refid=R_STRECOPY.StrECopy:elink., :link reftype=hd refid=R_STRPCOPY.StrPCopy:elink..
:h3 res=1260 id=R_STRDISPOSE.StrDispose
:i1.StrDispose
:p.:hp2.StrDispose:ehp2. (proc&ea.dure de l'unit&ea. Strings)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure StrDispose(S &colon. PChar);
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.S:ehp2.
:pd.cha&ic.ne de StrNew
:eparml.
:p.:hp7.Description:ehp7.
:p.Lib&eg.re une cha&ic.ne allou&ea.e par StrNew.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_STRNEW.StrNew:elink..
:h3 res=1261 id=R_STRECOPY.StrECopy
:i1.StrECopy
:p.:hp2.StrECopy:ehp2. (fonction de l'unit&ea. Strings)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function StrECopy(Dest, Source &colon. PChar) &colon. PChar;
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.Dest:ehp2.
:pd.tampon
:pt.:hp2.Source:ehp2.
:pd.cha&ic.ne
:eparml.
:p.:hp7.Valeur rendue:ehp7.
:p.Pointeur sur la fin de Dest.
:p.:hp7.Description:ehp7.
:p.Copie Source dans Dest et rend l'adresse du #0 final de Dest (pour encha&ic.ner les copies).
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_STRCOPY.StrCopy:elink., :link reftype=hd refid=R_STREND.StrEnd:elink..
:h3 res=1262 id=R_STREND.StrEnd
:i1.StrEnd
:p.:hp2.StrEnd:ehp2. (fonction de l'unit&ea. Strings)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function StrEnd(S &colon. PChar) &colon. PChar;
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.S:ehp2.
:pd.cha&ic.ne
:eparml.
:p.:hp7.Valeur rendue:ehp7.
:p.Pointeur sur le #0.
:p.:hp7.Description:ehp7.
:p.Rend l'adresse du #0 final de S.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_STRLEN.StrLen:elink..
:h3 res=1263 id=R_STRICOMP.StrIComp
:i1.StrIComp
:p.:hp2.StrIComp:ehp2. (fonction de l'unit&ea. Strings)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function StrIComp(S1, S2 &colon. PChar) &colon. LongInt;
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.S1, S2:ehp2.
:pd.cha&ic.nes
:eparml.
:p.:hp7.Valeur rendue:ehp7.
:p.< 0, 0 ou > 0.
:p.:hp7.Description:ehp7.
:p.Compare deux cha&ic.nes sans tenir compte des majuscules.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_STRCOMP.StrComp:elink..
:h3 res=1264 id=R_STRLCAT.StrLCat
:i1.StrLCat
:p.:hp2.StrLCat:ehp2. (fonction de l'unit&ea. Strings)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function StrLCat(Dest, Source &colon. PChar; Max &colon. LongInt) &colon. PChar;
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.Dest:ehp2.
:pd.cha&ic.ne
:pt.:hp2.Source:ehp2.
:pd.ajout
:pt.:hp2.Max:ehp2.
:pd.longueur maximale de Dest
:eparml.
:p.:hp7.Valeur rendue:ehp7.
:p.Dest.
:p.:hp7.Description:ehp7.
:p.Ajoute Source &ag. Dest sans que Dest d&ea.passe Max caract&eg.res.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_STRCAT.StrCat:elink..
:h3 res=1265 id=R_STRLCOPY.StrLCopy
:i1.StrLCopy
:p.:hp2.StrLCopy:ehp2. (fonction de l'unit&ea. Strings)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function StrLCopy(Dest, Source &colon. PChar; Max &colon. LongInt) &colon. PChar;
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.Dest:ehp2.
:pd.tampon
:pt.:hp2.Source:ehp2.
:pd.cha&ic.ne
:pt.:hp2.Max:ehp2.
:pd.nombre maximal de caract&eg.res
:eparml.
:p.:hp7.Valeur rendue:ehp7.
:p.Dest.
:p.:hp7.Description:ehp7.
:p.Copie au plus Max caract&eg.res de Source dans Dest, puis un #0.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_STRCOPY.StrCopy:elink..
:h3 res=1266 id=R_STRLEN.StrLen
:i1.StrLen
:p.:hp2.StrLen:ehp2. (fonction de l'unit&ea. Strings)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function StrLen(S &colon. PChar) &colon. LongInt;
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.S:ehp2.
:pd.cha&ic.ne &ag. z&ea.ro terminal
:eparml.
:p.:hp7.Valeur rendue:ehp7.
:p.La longueur.
:p.:hp7.Description:ehp7.
:p.Rend le nombre de caract&eg.res de la cha&ic.ne &ag. z&ea.ro terminal S (sans le #0).
:p.:hp7.Exemple:ehp7.
:xmp.
Uses Strings;
Var Z &colon. Array[0..79] Of Char;
Begin
  StrPCopy(Z, 'OS2-Zero');
  WriteLn(StrLen(Z));   { 8 }
End.
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_STRPCOPY.StrPCopy:elink., :link reftype=hd refid=R_STRPAS.StrPas:elink., :link reftype=hd refid=T_PCHAR.PChar:elink..
:h3 res=1267 id=R_STRLICOMP.StrLIComp
:i1.StrLIComp
:p.:hp2.StrLIComp:ehp2. (fonction de l'unit&ea. Strings)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function StrLIComp(S1, S2 &colon. PChar; Max &colon. LongInt) &colon. LongInt;
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.S1, S2:ehp2.
:pd.cha&ic.nes
:pt.:hp2.Max:ehp2.
:pd.nombre de caract&eg.res
:eparml.
:p.:hp7.Valeur rendue:ehp7.
:p.< 0, 0 ou > 0.
:p.:hp7.Description:ehp7.
:p.Compare au plus Max caract&eg.res, sans tenir compte des majuscules.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_STRICOMP.StrIComp:elink..
:h3 res=1268 id=R_STRLOWER.StrLower
:i1.StrLower
:p.:hp2.StrLower:ehp2. (fonction de l'unit&ea. Strings)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function StrLower(S &colon. PChar) &colon. PChar;
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.S:ehp2.
:pd.cha&ic.ne modifi&ea.e
:eparml.
:p.:hp7.Valeur rendue:ehp7.
:p.S.
:p.:hp7.Description:ehp7.
:p.Met S en minuscules (A &ag. Z) et rend S.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_STRUPPER.StrUpper:elink..
:h3 res=1269 id=R_STRMOVE.StrMove
:i1.StrMove
:p.:hp2.StrMove:ehp2. (fonction de l'unit&ea. Strings)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function StrMove(Dest, Source &colon. PChar; N &colon. LongInt) &colon. PChar;
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.Dest:ehp2.
:pd.destination
:pt.:hp2.Source:ehp2.
:pd.source
:pt.:hp2.N:ehp2.
:pd.nombre de caract&eg.res
:eparml.
:p.:hp7.Valeur rendue:ehp7.
:p.Dest.
:p.:hp7.Description:ehp7.
:p.Copie exactement N caract&eg.res (zones qui peuvent se recouvrir).
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_MOVE.Move:elink., :link reftype=hd refid=R_STRCOPY.StrCopy:elink..
:h3 res=1270 id=R_STRNEW.StrNew
:i1.StrNew
:p.:hp2.StrNew:ehp2. (fonction de l'unit&ea. Strings)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function StrNew(S &colon. PChar) &colon. PChar;
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.S:ehp2.
:pd.cha&ic.ne
:eparml.
:p.:hp7.Valeur rendue:ehp7.
:p.La copie (&ag. lib&ea.rer par StrDispose), ou Nil si S est vide.
:p.:hp7.Description:ehp7.
:p.Alloue sur le tas une copie de S.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_STRDISPOSE.StrDispose:elink..
:h3 res=1271 id=R_STRPAS.StrPas
:i1.StrPas
:p.:hp2.StrPas:ehp2. (fonction de l'unit&ea. Strings)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function StrPas(S &colon. PChar) &colon. String;
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.S:ehp2.
:pd.cha&ic.ne &ag. z&ea.ro terminal
:eparml.
:p.:hp7.Valeur rendue:ehp7.
:p.La String.
:p.:hp7.Description:ehp7.
:p.Convertit une cha&ic.ne &ag. z&ea.ro terminal en String (255 caract&eg.res au plus).
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Les cha&ic.nes &ag. z&ea.ro terminal (PChar) sont celles de l'API d'OS/2 &colon. un nom de fichier pass&ea. &ag. DosOpen, un texte pass&ea. &ag. WinMessageBox...
:p.:hp7.Exemple:ehp7.
:xmp.
Uses Strings;
Var Z &colon. Array[0..255] Of Char;
Begin
  StrPCopy(Z, 'abc');
  WriteLn(StrPas(StrUpper(Z)));   { ABC }
End.
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_STRPCOPY.StrPCopy:elink., :link reftype=hd refid=T_PCHAR.PChar:elink..
:h3 res=1272 id=R_STRPCOPY.StrPCopy
:i1.StrPCopy
:p.:hp2.StrPCopy:ehp2. (fonction de l'unit&ea. Strings)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function StrPCopy(Dest &colon. PChar; S &colon. String) &colon. PChar;
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.Dest:ehp2.
:pd.tampon (au moins Length(S) + 1 octets)
:pt.:hp2.S:ehp2.
:pd.cha&ic.ne Pascal
:eparml.
:p.:hp7.Valeur rendue:ehp7.
:p.Dest.
:p.:hp7.Description:ehp7.
:p.Copie la String S dans le tampon Dest et ajoute un #0.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Les cha&ic.nes &ag. z&ea.ro terminal (PChar) sont celles de l'API d'OS/2 &colon. un nom de fichier pass&ea. &ag. DosOpen, un texte pass&ea. &ag. WinMessageBox...
:p.:hp7.Exemple:ehp7.
:xmp.
Var Nom &colon. Array[0..259] Of Char;
StrPCopy(Nom, 'C&colon.\CONFIG.SYS');
Rc &colon.= DosOpen(LongInt(@Nom), ...);
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_STRPAS.StrPas:elink., :link reftype=hd refid=R_STRCOPY.StrCopy:elink..
:h3 res=1273 id=R_STRPOS.StrPos
:i1.StrPos
:p.:hp2.StrPos:ehp2. (fonction de l'unit&ea. Strings)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function StrPos(S, Sous &colon. PChar) &colon. PChar;
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.S:ehp2.
:pd.cha&ic.ne
:pt.:hp2.Sous:ehp2.
:pd.cha&ic.ne cherch&ea.e
:eparml.
:p.:hp7.Valeur rendue:ehp7.
:p.L'adresse de la premi&eg.re occurrence dans S, ou Nil.
:p.:hp7.Description:ehp7.
:p.Cherche Sous dans S.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_STRSCAN.StrScan:elink., :link reftype=hd refid=R_POS.Pos:elink..
:h3 res=1274 id=R_STRRSCAN.StrRScan
:i1.StrRScan
:p.:hp2.StrRScan:ehp2. (fonction de l'unit&ea. Strings)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function StrRScan(S &colon. PChar; C &colon. Char) &colon. PChar;
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.S:ehp2.
:pd.cha&ic.ne
:pt.:hp2.C:ehp2.
:pd.caract&eg.re
:eparml.
:p.:hp7.Valeur rendue:ehp7.
:p.Son adresse ou Nil.
:p.:hp7.Description:ehp7.
:p.Cherche le dernier caract&eg.re C dans S.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_STRSCAN.StrScan:elink..
:h3 res=1275 id=R_STRSCAN.StrScan
:i1.StrScan
:p.:hp2.StrScan:ehp2. (fonction de l'unit&ea. Strings)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function StrScan(S &colon. PChar; C &colon. Char) &colon. PChar;
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.S:ehp2.
:pd.cha&ic.ne
:pt.:hp2.C:ehp2.
:pd.caract&eg.re
:eparml.
:p.:hp7.Valeur rendue:ehp7.
:p.Son adresse ou Nil.
:p.:hp7.Description:ehp7.
:p.Cherche le premier caract&eg.re C dans S.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_STRRSCAN.StrRScan:elink., :link reftype=hd refid=R_STRPOS.StrPos:elink..
:h3 res=1276 id=R_STRUPPER.StrUpper
:i1.StrUpper
:p.:hp2.StrUpper:ehp2. (fonction de l'unit&ea. Strings)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function StrUpper(S &colon. PChar) &colon. PChar;
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.S:ehp2.
:pd.cha&ic.ne modifi&ea.e
:eparml.
:p.:hp7.Valeur rendue:ehp7.
:p.S.
:p.:hp7.Description:ehp7.
:p.Met S en majuscules (a &ag. z) et rend S.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_STRLOWER.StrLower:elink., :link reftype=hd refid=R_UPCASE.UpCase:elink..
:h2 res=1277 id=U_WINDOS.Unit&ea. WinDos
:i1.WinDos
:i1.Unit&ea. WinDos
:p.L'unit&ea. :hp2.WinDos:ehp2. de Turbo Pascal pour Windows (versions PChar des routines de Dos) &colon. OS2PC accepte son nom dans Uses, mais ne fournit ni ses types (TSearchRec, TDateTime) ni ses routines propres (GetCurDir, SetCurDir, CreateDir, FileSearch...). Utilisez l'unit&ea. :link reftype=hd refid=U_DOS.Dos:elink. et l'unit&ea. :link reftype=hd refid=U_STRINGS.Strings:elink..
:h2 res=1278 id=U_PRINTER.Unit&ea. Printer
:i1.Printer
:i1.Unit&ea. Printer
:p.L'unit&ea. :hp2.Printer:ehp2. envoie du texte &ag. l'imprimante. La variable Lst de Turbo Pascal n'est pas pr&ea.d&ea.finie &colon. utilisez :link reftype=hd refid=R_ASSIGNLST.AssignLst:elink. avec votre propre variable Text.
:p.:hp7.Proc&ea.dures et fonctions (1):ehp7.
:p.:link reftype=hd refid=R_ASSIGNLST.AssignLst:elink..
:h3 res=1279 id=R_ASSIGNLST.AssignLst
:i1.AssignLst
:p.:hp2.AssignLst:ehp2. (proc&ea.dure de l'unit&ea. Printer)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure AssignLst(Var F &colon. Text);
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.F:ehp2.
:pd.variable Text
:eparml.
:p.:hp7.Description:ehp7.
:p.Associe le fichier texte F &ag. l'imprimante (p&ea.riph&ea.rique PRN).
:p.:hp7.Sous OS2-Zero:ehp7.
:p.La variable Lst de Turbo Pascal n'est pas pr&ea.d&ea.finie par OS2PC &colon. d&ea.clarez votre propre variable Text et appelez AssignLst (ou Assign(F, 'PRN')), puis Rewrite. Les lignes vont au port parall&eg.le LPT1 par le noyau.
:p.:hp7.Exemple:ehp7.
:xmp.
Uses Printer;
Var Imp &colon. Text;
Begin
  AssignLst(Imp);
  Rewrite(Imp);
  WriteLn(Imp, 'Bonjour de OS2-Zero');
  Close(Imp);
End.
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_ASSIGN.Assign:elink., :link reftype=hd refid=T_TEXT.Text:elink..
:h2 res=1280 id=U_OVERLAY.Unit&ea. Overlay
:i1.Overlay
:i1.Unit&ea. Overlay
:p.L'unit&ea. :hp2.Overlay:ehp2. g&ea.rait les recouvrements (overlays) de Turbo Pascal en mode r&ea.el. En m&ea.moire plate de 32 bits, ils n'ont plus de raison d'&ec.tre &colon. les routines sont accept&ea.es pour compiler les anciens sources et ne font rien. La variable OvrResult n'est pas pr&ea.d&ea.finie.
:p.:hp7.Proc&ea.dures et fonctions (7):ehp7.
:p.:link reftype=hd refid=R_OVRCLEARBUF.OvrClearBuf:elink., :link reftype=hd refid=R_OVRGETBUF.OvrGetBuf:elink., :link reftype=hd refid=R_OVRGETRETURNCODE.OvrGetReturnCode:elink., :link reftype=hd refid=R_OVRINIT.OvrInit:elink., :link reftype=hd refid=R_OVRINITEMS.OvrInitEMS:elink., :link reftype=hd refid=R_OVRSETBUF.OvrSetBuf:elink., :link reftype=hd refid=R_OVRSETRETRY.OvrSetRetry:elink..
:h3 res=1281 id=R_OVRCLEARBUF.OvrClearBuf
:i1.OvrClearBuf
:p.:hp2.OvrClearBuf:ehp2. (proc&ea.dure de l'unit&ea. Overlay)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure OvrClearBuf;
:exmp.
:p.:hp7.Description:ehp7.
:p.Vide le tampon des recouvrements. (Turbo Pascal.)
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Les recouvrements (overlays) n'existent pas en m&ea.moire plate 32 bits &colon. la routine est accept&ea.e pour compiler les anciens sources et ne fait rien.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_OVERLAY.Overlay:elink..
:h3 res=1282 id=R_OVRGETBUF.OvrGetBuf
:i1.OvrGetBuf
:p.:hp2.OvrGetBuf:ehp2. (fonction de l'unit&ea. Overlay)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function OvrGetBuf &colon. LongInt;
:exmp.
:p.:hp7.Description:ehp7.
:p.Rend la taille du tampon des recouvrements. (Turbo Pascal.)
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Les recouvrements (overlays) n'existent pas en m&ea.moire plate 32 bits &colon. la routine est accept&ea.e pour compiler les anciens sources et ne fait rien.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_OVERLAY.Overlay:elink..
:h3 res=1283 id=R_OVRGETRETURNCODE.OvrGetReturnCode
:i1.OvrGetReturnCode
:p.:hp2.OvrGetReturnCode:ehp2. (fonction de l'unit&ea. Overlay)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function OvrGetReturnCode &colon. Integer;
:exmp.
:p.:hp7.Description:ehp7.
:p.Rend le code de la derni&eg.re op&ea.ration sur les recouvrements. (Turbo Pascal.)
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Les recouvrements (overlays) n'existent pas en m&ea.moire plate 32 bits &colon. la routine est accept&ea.e pour compiler les anciens sources et ne fait rien.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_OVERLAY.Overlay:elink..
:h3 res=1284 id=R_OVRINIT.OvrInit
:i1.OvrInit
:p.:hp2.OvrInit:ehp2. (proc&ea.dure de l'unit&ea. Overlay)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure OvrInit(NomFichier &colon. String);
:exmp.
:p.:hp7.Description:ehp7.
:p.Ouvre le fichier de recouvrement (.OVR). (Turbo Pascal.)
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Les recouvrements (overlays) n'existent pas en m&ea.moire plate 32 bits &colon. la routine est accept&ea.e pour compiler les anciens sources et ne fait rien.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_OVERLAY.Overlay:elink..
:h3 res=1285 id=R_OVRINITEMS.OvrInitEMS
:i1.OvrInitEMS
:p.:hp2.OvrInitEMS:ehp2. (proc&ea.dure de l'unit&ea. Overlay)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure OvrInitEMS;
:exmp.
:p.:hp7.Description:ehp7.
:p.Charge les recouvrements en m&ea.moire EMS. (Turbo Pascal.)
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Les recouvrements (overlays) n'existent pas en m&ea.moire plate 32 bits &colon. la routine est accept&ea.e pour compiler les anciens sources et ne fait rien.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_OVERLAY.Overlay:elink..
:h3 res=1286 id=R_OVRSETBUF.OvrSetBuf
:i1.OvrSetBuf
:p.:hp2.OvrSetBuf:ehp2. (proc&ea.dure de l'unit&ea. Overlay)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure OvrSetBuf(Taille &colon. LongInt);
:exmp.
:p.:hp7.Description:ehp7.
:p.Fixe la taille du tampon des recouvrements. (Turbo Pascal.)
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Les recouvrements (overlays) n'existent pas en m&ea.moire plate 32 bits &colon. la routine est accept&ea.e pour compiler les anciens sources et ne fait rien.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_OVERLAY.Overlay:elink..
:h3 res=1287 id=R_OVRSETRETRY.OvrSetRetry
:i1.OvrSetRetry
:p.:hp2.OvrSetRetry:ehp2. (proc&ea.dure de l'unit&ea. Overlay)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure OvrSetRetry(Taille &colon. LongInt);
:exmp.
:p.:hp7.Description:ehp7.
:p.Fixe la zone d'essai du tampon. (Turbo Pascal.)
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Les recouvrements (overlays) n'existent pas en m&ea.moire plate 32 bits &colon. la routine est accept&ea.e pour compiler les anciens sources et ne fait rien.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_OVERLAY.Overlay:elink..
:h2 res=1288 id=U_OBJECTS.Unit&ea. Objects
:i1.Objects
:i1.Unit&ea. Objects
:p.L'unit&ea. :hp2.Objects:ehp2. de Turbo Vision (TObject, TCollection, TStream...). La cible OS/2 d'OS2PC ne prend pas en charge les m&ea.thodes d'objets &colon. les types TObject, TCollection, PString ne sont pas pr&ea.d&ea.finis. :link reftype=hd refid=R_NEWSTR.NewStr:elink., :link reftype=hd refid=R_DISPOSESTR.DisposeStr:elink. et :link reftype=hd refid=R_REGISTERTYPE.RegisterType:elink. sont accept&ea.es, mais NewStr s'arr&ec.te &ag. l'ex&ea.cution (Runtime error 216) &colon. l'unit&ea. Objects n'est pas utilisable sous OS2-Zero.
:p.OS2PC conna&ic.t aussi les noms internes TObject_Init, TObject_Done, TObject_Free, TStream_Get, TStream_GetPos, TStream_GetSize, TStream_Read, TStream_Write, TStream_Seek, TStream_Reset, TStream_Flush, TStream_Truncate, TDosStream_Init, TDosStream_Done, TBufStream_Init, TBufStream_Done, TBufStream_Flush, TCollection_Init, TCollection_Done, TCollection_Insert, TCollection_Delete, TCollection_At, TCollection_Count et TCollection_IndexOf &colon. ce sont les points d'entr&ea.e du runtime pr&ea.vus pour les m&ea.thodes de Turbo Vision ; sans m&ea.thodes d'objets, ils ne s'emploient pas dans un programme.
:p.:hp7.Proc&ea.dures et fonctions (3):ehp7.
:p.:link reftype=hd refid=R_DISPOSESTR.DisposeStr:elink., :link reftype=hd refid=R_NEWSTR.NewStr:elink., :link reftype=hd refid=R_REGISTERTYPE.RegisterType:elink..
:h3 res=1289 id=R_DISPOSESTR.DisposeStr
:i1.DisposeStr
:p.:hp2.DisposeStr:ehp2. (proc&ea.dure de l'unit&ea. Objects)
:p.:hp8.Comme NewStr &colon. non fonctionnel sous OS2-Zero.:ehp8.
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure DisposeStr(P &colon. PString);
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.P:ehp2.
:pd.pointeur rendu par NewStr
:eparml.
:p.:hp7.Description:ehp7.
:p.Lib&eg.re une cha&ic.ne allou&ea.e par NewStr.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_NEWSTR.NewStr:elink..
:h3 res=1290 id=R_NEWSTR.NewStr
:i1.NewStr
:p.:hp2.NewStr:ehp2. (fonction de l'unit&ea. Objects)
:p.:hp8.Accept&ea. par OS2PC mais non fonctionnel sous OS2-Zero &colon. l'appel s'arr&ec.te (Runtime error 216, v&ea.rifi&ea.). Allouez la copie vous-m&ec.me avec GetMem et Move (voir l'exemple).:ehp8.
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function NewStr(S &colon. String) &colon. PString;
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.S:ehp2.
:pd.cha&ic.ne copi&ea.e
:eparml.
:p.:hp7.Valeur rendue:ehp7.
:p.Pointeur sur la copie.
:p.:hp7.Description:ehp7.
:p.Alloue sur le tas une copie de la cha&ic.ne S et rend son adresse (Nil si S est vide).
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Le type PString n'est pas pr&ea.d&ea.fini. Remplacement qui fonctionne &colon.
:p.:hp7.Exemple:ehp7.
:xmp.
Type PString = ^String;
Function MaNewStr(S &colon. String) &colon. PString;
Var P &colon. PString;
Begin
  GetMem(P, Length(S) + 1);
  Move(S, P^, Length(S) + 1);
  MaNewStr &colon.= P;
End;
Var P &colon. PString;
Begin
  P &colon.= MaNewStr('OS2-Zero');
  WriteLn(P^);
  FreeMem(P, Length(P^) + 1);
End.
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_DISPOSESTR.DisposeStr:elink., :link reftype=hd refid=R_GETMEM.GetMem:elink., :link reftype=hd refid=R_MOVE.Move:elink..
:h3 res=1291 id=R_REGISTERTYPE.RegisterType
:i1.RegisterType
:p.:hp2.RegisterType:ehp2. (proc&ea.dure de l'unit&ea. Objects)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure RegisterType(Var S &colon. TStreamRec);
:exmp.
:p.:hp7.Description:ehp7.
:p.Dans Turbo Vision, enregistre un type d'objet pour les flux.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sans effet sous OS2-Zero.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_OBJECTS.Objects:elink..
:h2 res=1292 id=U_GRAPH.Unit&ea. Graph
:i1.Graph
:i1.Unit&ea. Graph
:p.L'unit&ea. :hp2.Graph:ehp2. (BGI) de Turbo Pascal &colon. graphisme en mode VGA (lignes, cercles, remplissage, texte).
:p.:hp2.Elle n'est pas utilisable sous OS2-Zero:ehp2. &colon. un programme qui l'utilise se compile, mais s'arr&ec.te au chargement (&laquo. SYS1804 &colon. La fonction LoadCursorA de DOSCALLS.DLL n'est pas disponible &raquo.), car le runtime de Graph d'OS2PC repose sur des fonctions graphiques de Windows. Pour dessiner, &ea.crivez un programme Presentation Manager et utilisez GPI &colon. voir :link reftype=hd refid=A_PROGRAMME_PRESENTATION_MANAGER.Programme Presentation Manager minimal:elink. et :link reftype=hd refid=A_PMGPI.Fonctions Gpi* de PMGPI.DLL:elink..
:p.Les pages qui suivent d&ea.crivent les routines reconnues par OS2PC (pour comprendre et porter d'anciens sources). Constantes &colon. :link reftype=hd refid=C_CONSTANTES_DE_GRAPH.Constantes de Graph:elink.. Les types ViewPortType, FillSettingsType, LineSettingsType, TextSettingsType, PaletteType, ArcCoordsType et FillPatternType ne sont pas pr&ea.d&ea.finis.
:p.:hp7.Proc&ea.dures et fonctions (79):ehp7.
:p.:link reftype=hd refid=R_ARC.Arc:elink., :link reftype=hd refid=R_BAR.Bar:elink., :link reftype=hd refid=R_BAR3D.Bar3D:elink., :link reftype=hd refid=R_CIRCLE.Circle:elink., :link reftype=hd refid=R_CLEARDEVICE.ClearDevice:elink., :link reftype=hd refid=R_CLEARVIEWPORT.ClearViewPort:elink., :link reftype=hd refid=R_CLOSEGRAPH.CloseGraph:elink., :link reftype=hd refid=R_DETECTGRAPH.DetectGraph:elink., :link reftype=hd refid=R_DRAWPOLY.DrawPoly:elink., :link reftype=hd refid=R_ELLIPSE.Ellipse:elink., :link reftype=hd refid=R_FILLELLIPSE.FillEllipse:elink., :link reftype=hd refid=R_FILLPOLY.FillPoly:elink., :link reftype=hd refid=R_FLOODFILL.FloodFill:elink., :link reftype=hd refid=R_GETARCCOORDS.GetArcCoords:elink., :link reftype=hd refid=R_GETASPECTRATIO.GetAspectRatio:elink., :link reftype=hd refid=R_GETBKCOLOR.GetBkColor:elink., :link reftype=hd refid=R_GETCOLOR.GetColor:elink., :link reftype=hd refid=R_GETDEFAULTPALETTE.GetDefaultPalette:elink., :link reftype=hd refid=R_GETDRIVERNAME.GetDriverName:elink., :link reftype=hd refid=R_GETFILLPATTERN.GetFillPattern:elink., :link reftype=hd refid=R_GETFILLSETTINGS.GetFillSettings:elink., :link reftype=hd refid=R_GETGRAPHMODE.GetGraphMode:elink., :link reftype=hd refid=R_GETIMAGE.GetImage:elink., :link reftype=hd refid=R_GETLINESETTINGS.GetLineSettings:elink., :link reftype=hd refid=R_GETMAXCOLOR.GetMaxColor:elink., :link reftype=hd refid=R_GETMAXMODE.GetMaxMode:elink., :link reftype=hd refid=R_GETMAXX.GetMaxX:elink., :link reftype=hd refid=R_GETMAXY.GetMaxY:elink., :link reftype=hd refid=R_GETMODENAME.GetModeName:elink., :link reftype=hd refid=R_GETMODERANGE.GetModeRange:elink., :link reftype=hd refid=R_GETPALETTE.GetPalette:elink., :link reftype=hd refid=R_GETPALETTESIZE.GetPaletteSize:elink., :link reftype=hd refid=R_GETPIXEL.GetPixel:elink., :link reftype=hd refid=R_GETTEXTSETTINGS.GetTextSettings:elink., :link reftype=hd refid=R_GETVIEWSETTINGS.GetViewSettings:elink., :link reftype=hd refid=R_GETX.GetX:elink., :link reftype=hd refid=R_GETY.GetY:elink., :link reftype=hd refid=R_GRAPHDEFAULTS.GraphDefaults:elink., :link reftype=hd refid=R_GRAPHERRORMSG.GraphErrorMsg:elink., :link reftype=hd refid=R_GRAPHRESULT.GraphResult:elink., :link reftype=hd refid=R_IMAGESIZE.ImageSize:elink., :link reftype=hd refid=R_INITGRAPH.InitGraph:elink., :link reftype=hd refid=R_INSTALLUSERDRIVER.InstallUserDriver:elink., :link reftype=hd refid=R_INSTALLUSERFONT.InstallUserFont:elink., :link reftype=hd refid=R_LINE.Line:elink., :link reftype=hd refid=R_LINEREL.LineRel:elink., :link reftype=hd refid=R_LINETO.LineTo:elink., :link reftype=hd refid=R_MOVEREL.MoveRel:elink., :link reftype=hd refid=R_MOVETO.MoveTo:elink., :link reftype=hd refid=R_OUTTEXT.OutText:elink., :link reftype=hd refid=R_OUTTEXTXY.OutTextXY:elink., :link reftype=hd refid=R_PIESLICE.PieSlice:elink., :link reftype=hd refid=R_PUTIMAGE.PutImage:elink., :link reftype=hd refid=R_PUTPIXEL.PutPixel:elink., :link reftype=hd refid=R_RECTANGLE.Rectangle:elink., :link reftype=hd refid=R_REGISTERBGIDRIVER.RegisterBGIDriver:elink., :link reftype=hd refid=R_REGISTERBGIFONT.RegisterBGIFont:elink., :link reftype=hd refid=R_RESTORECRTMODE.RestoreCrtMode:elink., :link reftype=hd refid=R_SECTOR.Sector:elink., :link reftype=hd refid=R_SETACTIVEPAGE.SetActivePage:elink., :link reftype=hd refid=R_SETALLPALETTE.SetAllPalette:elink., :link reftype=hd refid=R_SETASPECTRATIO.SetAspectRatio:elink., :link reftype=hd refid=R_SETBKCOLOR.SetBkColor:elink., :link reftype=hd refid=R_SETCOLOR.SetColor:elink., :link reftype=hd refid=R_SETFILLPATTERN.SetFillPattern:elink., :link reftype=hd refid=R_SETFILLSTYLE.SetFillStyle:elink., :link reftype=hd refid=R_SETGRAPHBUFSIZE.SetGraphBufSize:elink., :link reftype=hd refid=R_SETGRAPHMODE.SetGraphMode:elink., :link reftype=hd refid=R_SETLINESTYLE.SetLineStyle:elink., :link reftype=hd refid=R_SETPALETTE.SetPalette:elink., :link reftype=hd refid=R_SETRGBPALETTE.SetRGBPalette:elink., :link reftype=hd refid=R_SETTEXTJUSTIFY.SetTextJustify:elink., :link reftype=hd refid=R_SETTEXTSTYLE.SetTextStyle:elink., :link reftype=hd refid=R_SETUSERCHARSIZE.SetUserCharSize:elink., :link reftype=hd refid=R_SETVIEWPORT.SetViewPort:elink., :link reftype=hd refid=R_SETVISUALPAGE.SetVisualPage:elink., :link reftype=hd refid=R_SETWRITEMODE.SetWriteMode:elink., :link reftype=hd refid=R_TEXTHEIGHT.TextHeight:elink., :link reftype=hd refid=R_TEXTWIDTH.TextWidth:elink..
:h3 res=1293 id=R_ARC.Arc
:i1.Arc
:p.:hp2.Arc:ehp2. (proc&ea.dure de l'unit&ea. Graph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure Arc(X, Y &colon. Integer; AngleDebut, AngleFin, Rayon &colon. Word);
:exmp.
:p.:hp7.Description:ehp7.
:p.Trace un arc de cercle (angles en degr&ea.s, sens trigonom&ea.trique).
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sous OS2-Zero, l'unit&ea. Graph n'est pas utilisable &colon. le programme se compile, mais InitGraph s'arr&ec.te au chargement (&laquo. SYS1804 &colon. la fonction LoadCursorA de DOSCALLS.DLL n'est pas disponible &raquo.), car le runtime de Graph repose sur des fonctions graphiques de Windows qu'OS2-Zero ne fournit pas. Pour dessiner, &ea.crivez un programme Presentation Manager et utilisez GPI (GpiLine, GpiBox, GpiCharStringAt...) &colon. voir :link reftype=hd refid=A_PROGRAMME_PRESENTATION_MANAGER.Programme Presentation Manager minimal:elink..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_CIRCLE.Circle:elink., :link reftype=hd refid=R_GETARCCOORDS.GetArcCoords:elink., :link reftype=hd refid=U_GRAPH.Graph:elink..
:h3 res=1294 id=R_BAR.Bar
:i1.Bar
:p.:hp2.Bar:ehp2. (proc&ea.dure de l'unit&ea. Graph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure Bar(X1, Y1, X2, Y2 &colon. Integer);
:exmp.
:p.:hp7.Description:ehp7.
:p.Remplit un rectangle avec le motif et la couleur de remplissage courants (sans contour).
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sous OS2-Zero, l'unit&ea. Graph n'est pas utilisable &colon. le programme se compile, mais InitGraph s'arr&ec.te au chargement (&laquo. SYS1804 &colon. la fonction LoadCursorA de DOSCALLS.DLL n'est pas disponible &raquo.), car le runtime de Graph repose sur des fonctions graphiques de Windows qu'OS2-Zero ne fournit pas. Pour dessiner, &ea.crivez un programme Presentation Manager et utilisez GPI (GpiLine, GpiBox, GpiCharStringAt...) &colon. voir :link reftype=hd refid=A_PROGRAMME_PRESENTATION_MANAGER.Programme Presentation Manager minimal:elink..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_BAR3D.Bar3D:elink., :link reftype=hd refid=R_SETFILLSTYLE.SetFillStyle:elink., :link reftype=hd refid=U_GRAPH.Graph:elink..
:h3 res=1295 id=R_BAR3D.Bar3D
:i1.Bar3D
:p.:hp2.Bar3D:ehp2. (proc&ea.dure de l'unit&ea. Graph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure Bar3D(X1, Y1, X2, Y2 &colon. Integer; Profondeur &colon. Word; Dessus &colon. Boolean);
:exmp.
:p.:hp7.Description:ehp7.
:p.Trace une barre en relief (histogrammes).
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sous OS2-Zero, l'unit&ea. Graph n'est pas utilisable &colon. le programme se compile, mais InitGraph s'arr&ec.te au chargement (&laquo. SYS1804 &colon. la fonction LoadCursorA de DOSCALLS.DLL n'est pas disponible &raquo.), car le runtime de Graph repose sur des fonctions graphiques de Windows qu'OS2-Zero ne fournit pas. Pour dessiner, &ea.crivez un programme Presentation Manager et utilisez GPI (GpiLine, GpiBox, GpiCharStringAt...) &colon. voir :link reftype=hd refid=A_PROGRAMME_PRESENTATION_MANAGER.Programme Presentation Manager minimal:elink..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_BAR.Bar:elink., :link reftype=hd refid=U_GRAPH.Graph:elink..
:h3 res=1296 id=R_CIRCLE.Circle
:i1.Circle
:p.:hp2.Circle:ehp2. (proc&ea.dure de l'unit&ea. Graph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure Circle(X, Y &colon. Integer; Rayon &colon. Word);
:exmp.
:p.:hp7.Description:ehp7.
:p.Trace un cercle.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sous OS2-Zero, l'unit&ea. Graph n'est pas utilisable &colon. le programme se compile, mais InitGraph s'arr&ec.te au chargement (&laquo. SYS1804 &colon. la fonction LoadCursorA de DOSCALLS.DLL n'est pas disponible &raquo.), car le runtime de Graph repose sur des fonctions graphiques de Windows qu'OS2-Zero ne fournit pas. Pour dessiner, &ea.crivez un programme Presentation Manager et utilisez GPI (GpiLine, GpiBox, GpiCharStringAt...) &colon. voir :link reftype=hd refid=A_PROGRAMME_PRESENTATION_MANAGER.Programme Presentation Manager minimal:elink..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_ELLIPSE.Ellipse:elink., :link reftype=hd refid=R_ARC.Arc:elink., :link reftype=hd refid=U_GRAPH.Graph:elink..
:h3 res=1297 id=R_CLEARDEVICE.ClearDevice
:i1.ClearDevice
:p.:hp2.ClearDevice:ehp2. (proc&ea.dure de l'unit&ea. Graph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure ClearDevice;
:exmp.
:p.:hp7.Description:ehp7.
:p.Efface tout l'&ea.cran graphique.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sous OS2-Zero, l'unit&ea. Graph n'est pas utilisable &colon. le programme se compile, mais InitGraph s'arr&ec.te au chargement (&laquo. SYS1804 &colon. la fonction LoadCursorA de DOSCALLS.DLL n'est pas disponible &raquo.), car le runtime de Graph repose sur des fonctions graphiques de Windows qu'OS2-Zero ne fournit pas. Pour dessiner, &ea.crivez un programme Presentation Manager et utilisez GPI (GpiLine, GpiBox, GpiCharStringAt...) &colon. voir :link reftype=hd refid=A_PROGRAMME_PRESENTATION_MANAGER.Programme Presentation Manager minimal:elink..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_CLEARVIEWPORT.ClearViewPort:elink., :link reftype=hd refid=U_GRAPH.Graph:elink..
:h3 res=1298 id=R_CLEARVIEWPORT.ClearViewPort
:i1.ClearViewPort
:p.:hp2.ClearViewPort:ehp2. (proc&ea.dure de l'unit&ea. Graph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure ClearViewPort;
:exmp.
:p.:hp7.Description:ehp7.
:p.Efface la fen&ec.tre graphique courante.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sous OS2-Zero, l'unit&ea. Graph n'est pas utilisable &colon. le programme se compile, mais InitGraph s'arr&ec.te au chargement (&laquo. SYS1804 &colon. la fonction LoadCursorA de DOSCALLS.DLL n'est pas disponible &raquo.), car le runtime de Graph repose sur des fonctions graphiques de Windows qu'OS2-Zero ne fournit pas. Pour dessiner, &ea.crivez un programme Presentation Manager et utilisez GPI (GpiLine, GpiBox, GpiCharStringAt...) &colon. voir :link reftype=hd refid=A_PROGRAMME_PRESENTATION_MANAGER.Programme Presentation Manager minimal:elink..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_SETVIEWPORT.SetViewPort:elink., :link reftype=hd refid=R_CLEARDEVICE.ClearDevice:elink., :link reftype=hd refid=U_GRAPH.Graph:elink..
:h3 res=1299 id=R_CLOSEGRAPH.CloseGraph
:i1.CloseGraph
:p.:hp2.CloseGraph:ehp2. (proc&ea.dure de l'unit&ea. Graph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure CloseGraph;
:exmp.
:p.:hp7.Description:ehp7.
:p.Ferme le mode graphique et revient au mode texte.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sous OS2-Zero, l'unit&ea. Graph n'est pas utilisable &colon. le programme se compile, mais InitGraph s'arr&ec.te au chargement (&laquo. SYS1804 &colon. la fonction LoadCursorA de DOSCALLS.DLL n'est pas disponible &raquo.), car le runtime de Graph repose sur des fonctions graphiques de Windows qu'OS2-Zero ne fournit pas. Pour dessiner, &ea.crivez un programme Presentation Manager et utilisez GPI (GpiLine, GpiBox, GpiCharStringAt...) &colon. voir :link reftype=hd refid=A_PROGRAMME_PRESENTATION_MANAGER.Programme Presentation Manager minimal:elink..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_INITGRAPH.InitGraph:elink., :link reftype=hd refid=U_GRAPH.Graph:elink..
:h3 res=1300 id=R_DETECTGRAPH.DetectGraph
:i1.DetectGraph
:p.:hp2.DetectGraph:ehp2. (proc&ea.dure de l'unit&ea. Graph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure DetectGraph(Var Pilote, Mode &colon. Integer);
:exmp.
:p.:hp7.Description:ehp7.
:p.D&ea.tecte la carte graphique et le meilleur mode.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sous OS2-Zero, l'unit&ea. Graph n'est pas utilisable &colon. le programme se compile, mais InitGraph s'arr&ec.te au chargement (&laquo. SYS1804 &colon. la fonction LoadCursorA de DOSCALLS.DLL n'est pas disponible &raquo.), car le runtime de Graph repose sur des fonctions graphiques de Windows qu'OS2-Zero ne fournit pas. Pour dessiner, &ea.crivez un programme Presentation Manager et utilisez GPI (GpiLine, GpiBox, GpiCharStringAt...) &colon. voir :link reftype=hd refid=A_PROGRAMME_PRESENTATION_MANAGER.Programme Presentation Manager minimal:elink..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_INITGRAPH.InitGraph:elink., :link reftype=hd refid=U_GRAPH.Graph:elink..
:h3 res=1301 id=R_DRAWPOLY.DrawPoly
:i1.DrawPoly
:p.:hp2.DrawPoly:ehp2. (proc&ea.dure de l'unit&ea. Graph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure DrawPoly(N &colon. Word; Var Points);
:exmp.
:p.:hp7.Description:ehp7.
:p.Trace le contour d'un polygone de N sommets (tableau de couples X, Y).
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sous OS2-Zero, l'unit&ea. Graph n'est pas utilisable &colon. le programme se compile, mais InitGraph s'arr&ec.te au chargement (&laquo. SYS1804 &colon. la fonction LoadCursorA de DOSCALLS.DLL n'est pas disponible &raquo.), car le runtime de Graph repose sur des fonctions graphiques de Windows qu'OS2-Zero ne fournit pas. Pour dessiner, &ea.crivez un programme Presentation Manager et utilisez GPI (GpiLine, GpiBox, GpiCharStringAt...) &colon. voir :link reftype=hd refid=A_PROGRAMME_PRESENTATION_MANAGER.Programme Presentation Manager minimal:elink..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_FILLPOLY.FillPoly:elink., :link reftype=hd refid=U_GRAPH.Graph:elink..
:h3 res=1302 id=R_ELLIPSE.Ellipse
:i1.Ellipse
:p.:hp2.Ellipse:ehp2. (proc&ea.dure de l'unit&ea. Graph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure Ellipse(X, Y &colon. Integer; AngleDebut, AngleFin &colon. Word; RayonX, RayonY &colon. Word);
:exmp.
:p.:hp7.Description:ehp7.
:p.Trace un arc d'ellipse.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sous OS2-Zero, l'unit&ea. Graph n'est pas utilisable &colon. le programme se compile, mais InitGraph s'arr&ec.te au chargement (&laquo. SYS1804 &colon. la fonction LoadCursorA de DOSCALLS.DLL n'est pas disponible &raquo.), car le runtime de Graph repose sur des fonctions graphiques de Windows qu'OS2-Zero ne fournit pas. Pour dessiner, &ea.crivez un programme Presentation Manager et utilisez GPI (GpiLine, GpiBox, GpiCharStringAt...) &colon. voir :link reftype=hd refid=A_PROGRAMME_PRESENTATION_MANAGER.Programme Presentation Manager minimal:elink..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_FILLELLIPSE.FillEllipse:elink., :link reftype=hd refid=R_CIRCLE.Circle:elink., :link reftype=hd refid=U_GRAPH.Graph:elink..
:h3 res=1303 id=R_FILLELLIPSE.FillEllipse
:i1.FillEllipse
:p.:hp2.FillEllipse:ehp2. (proc&ea.dure de l'unit&ea. Graph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure FillEllipse(X, Y &colon. Integer; RayonX, RayonY &colon. Word);
:exmp.
:p.:hp7.Description:ehp7.
:p.Trace une ellipse pleine.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sous OS2-Zero, l'unit&ea. Graph n'est pas utilisable &colon. le programme se compile, mais InitGraph s'arr&ec.te au chargement (&laquo. SYS1804 &colon. la fonction LoadCursorA de DOSCALLS.DLL n'est pas disponible &raquo.), car le runtime de Graph repose sur des fonctions graphiques de Windows qu'OS2-Zero ne fournit pas. Pour dessiner, &ea.crivez un programme Presentation Manager et utilisez GPI (GpiLine, GpiBox, GpiCharStringAt...) &colon. voir :link reftype=hd refid=A_PROGRAMME_PRESENTATION_MANAGER.Programme Presentation Manager minimal:elink..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_ELLIPSE.Ellipse:elink., :link reftype=hd refid=U_GRAPH.Graph:elink..
:h3 res=1304 id=R_FILLPOLY.FillPoly
:i1.FillPoly
:p.:hp2.FillPoly:ehp2. (proc&ea.dure de l'unit&ea. Graph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure FillPoly(N &colon. Word; Var Points);
:exmp.
:p.:hp7.Description:ehp7.
:p.Trace un polygone plein.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sous OS2-Zero, l'unit&ea. Graph n'est pas utilisable &colon. le programme se compile, mais InitGraph s'arr&ec.te au chargement (&laquo. SYS1804 &colon. la fonction LoadCursorA de DOSCALLS.DLL n'est pas disponible &raquo.), car le runtime de Graph repose sur des fonctions graphiques de Windows qu'OS2-Zero ne fournit pas. Pour dessiner, &ea.crivez un programme Presentation Manager et utilisez GPI (GpiLine, GpiBox, GpiCharStringAt...) &colon. voir :link reftype=hd refid=A_PROGRAMME_PRESENTATION_MANAGER.Programme Presentation Manager minimal:elink..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_DRAWPOLY.DrawPoly:elink., :link reftype=hd refid=U_GRAPH.Graph:elink..
:h3 res=1305 id=R_FLOODFILL.FloodFill
:i1.FloodFill
:p.:hp2.FloodFill:ehp2. (proc&ea.dure de l'unit&ea. Graph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure FloodFill(X, Y &colon. Integer; Bordure &colon. Word);
:exmp.
:p.:hp7.Description:ehp7.
:p.Remplit la zone qui contient (X, Y), limit&ea.e par la couleur Bordure.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sous OS2-Zero, l'unit&ea. Graph n'est pas utilisable &colon. le programme se compile, mais InitGraph s'arr&ec.te au chargement (&laquo. SYS1804 &colon. la fonction LoadCursorA de DOSCALLS.DLL n'est pas disponible &raquo.), car le runtime de Graph repose sur des fonctions graphiques de Windows qu'OS2-Zero ne fournit pas. Pour dessiner, &ea.crivez un programme Presentation Manager et utilisez GPI (GpiLine, GpiBox, GpiCharStringAt...) &colon. voir :link reftype=hd refid=A_PROGRAMME_PRESENTATION_MANAGER.Programme Presentation Manager minimal:elink..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_SETFILLSTYLE.SetFillStyle:elink., :link reftype=hd refid=U_GRAPH.Graph:elink..
:h3 res=1306 id=R_GETARCCOORDS.GetArcCoords
:i1.GetArcCoords
:p.:hp2.GetArcCoords:ehp2. (proc&ea.dure de l'unit&ea. Graph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure GetArcCoords(Var Info &colon. ArcCoordsType);
:exmp.
:p.:hp7.Description:ehp7.
:p.Lit le centre et les extr&ea.mit&ea.s du dernier arc trac&ea..
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sous OS2-Zero, l'unit&ea. Graph n'est pas utilisable &colon. le programme se compile, mais InitGraph s'arr&ec.te au chargement (&laquo. SYS1804 &colon. la fonction LoadCursorA de DOSCALLS.DLL n'est pas disponible &raquo.), car le runtime de Graph repose sur des fonctions graphiques de Windows qu'OS2-Zero ne fournit pas. Pour dessiner, &ea.crivez un programme Presentation Manager et utilisez GPI (GpiLine, GpiBox, GpiCharStringAt...) &colon. voir :link reftype=hd refid=A_PROGRAMME_PRESENTATION_MANAGER.Programme Presentation Manager minimal:elink..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_ARC.Arc:elink., :link reftype=hd refid=U_GRAPH.Graph:elink..
:h3 res=1307 id=R_GETASPECTRATIO.GetAspectRatio
:i1.GetAspectRatio
:p.:hp2.GetAspectRatio:ehp2. (proc&ea.dure de l'unit&ea. Graph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure GetAspectRatio(Var XAsp, YAsp &colon. Word);
:exmp.
:p.:hp7.Description:ehp7.
:p.Lit le rapport d'aspect de l'&ea.cran.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sous OS2-Zero, l'unit&ea. Graph n'est pas utilisable &colon. le programme se compile, mais InitGraph s'arr&ec.te au chargement (&laquo. SYS1804 &colon. la fonction LoadCursorA de DOSCALLS.DLL n'est pas disponible &raquo.), car le runtime de Graph repose sur des fonctions graphiques de Windows qu'OS2-Zero ne fournit pas. Pour dessiner, &ea.crivez un programme Presentation Manager et utilisez GPI (GpiLine, GpiBox, GpiCharStringAt...) &colon. voir :link reftype=hd refid=A_PROGRAMME_PRESENTATION_MANAGER.Programme Presentation Manager minimal:elink..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_SETASPECTRATIO.SetAspectRatio:elink., :link reftype=hd refid=U_GRAPH.Graph:elink..
:h3 res=1308 id=R_GETBKCOLOR.GetBkColor
:i1.GetBkColor
:p.:hp2.GetBkColor:ehp2. (fonction de l'unit&ea. Graph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function GetBkColor &colon. Word;
:exmp.
:p.:hp7.Description:ehp7.
:p.Rend la couleur du fond.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sous OS2-Zero, l'unit&ea. Graph n'est pas utilisable &colon. le programme se compile, mais InitGraph s'arr&ec.te au chargement (&laquo. SYS1804 &colon. la fonction LoadCursorA de DOSCALLS.DLL n'est pas disponible &raquo.), car le runtime de Graph repose sur des fonctions graphiques de Windows qu'OS2-Zero ne fournit pas. Pour dessiner, &ea.crivez un programme Presentation Manager et utilisez GPI (GpiLine, GpiBox, GpiCharStringAt...) &colon. voir :link reftype=hd refid=A_PROGRAMME_PRESENTATION_MANAGER.Programme Presentation Manager minimal:elink..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_SETBKCOLOR.SetBkColor:elink., :link reftype=hd refid=U_GRAPH.Graph:elink..
:h3 res=1309 id=R_GETCOLOR.GetColor
:i1.GetColor
:p.:hp2.GetColor:ehp2. (fonction de l'unit&ea. Graph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function GetColor &colon. Word;
:exmp.
:p.:hp7.Description:ehp7.
:p.Rend la couleur du trait.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sous OS2-Zero, l'unit&ea. Graph n'est pas utilisable &colon. le programme se compile, mais InitGraph s'arr&ec.te au chargement (&laquo. SYS1804 &colon. la fonction LoadCursorA de DOSCALLS.DLL n'est pas disponible &raquo.), car le runtime de Graph repose sur des fonctions graphiques de Windows qu'OS2-Zero ne fournit pas. Pour dessiner, &ea.crivez un programme Presentation Manager et utilisez GPI (GpiLine, GpiBox, GpiCharStringAt...) &colon. voir :link reftype=hd refid=A_PROGRAMME_PRESENTATION_MANAGER.Programme Presentation Manager minimal:elink..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_SETCOLOR.SetColor:elink., :link reftype=hd refid=U_GRAPH.Graph:elink..
:h3 res=1310 id=R_GETDEFAULTPALETTE.GetDefaultPalette
:i1.GetDefaultPalette
:p.:hp2.GetDefaultPalette:ehp2. (proc&ea.dure de l'unit&ea. Graph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure GetDefaultPalette(Var Palette &colon. PaletteType);
:exmp.
:p.:hp7.Description:ehp7.
:p.Lit la palette par d&ea.faut du pilote.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sous OS2-Zero, l'unit&ea. Graph n'est pas utilisable &colon. le programme se compile, mais InitGraph s'arr&ec.te au chargement (&laquo. SYS1804 &colon. la fonction LoadCursorA de DOSCALLS.DLL n'est pas disponible &raquo.), car le runtime de Graph repose sur des fonctions graphiques de Windows qu'OS2-Zero ne fournit pas. Pour dessiner, &ea.crivez un programme Presentation Manager et utilisez GPI (GpiLine, GpiBox, GpiCharStringAt...) &colon. voir :link reftype=hd refid=A_PROGRAMME_PRESENTATION_MANAGER.Programme Presentation Manager minimal:elink..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_GETPALETTE.GetPalette:elink., :link reftype=hd refid=U_GRAPH.Graph:elink..
:h3 res=1311 id=R_GETDRIVERNAME.GetDriverName
:i1.GetDriverName
:p.:hp2.GetDriverName:ehp2. (fonction de l'unit&ea. Graph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function GetDriverName &colon. String;
:exmp.
:p.:hp7.Description:ehp7.
:p.Rend le nom du pilote graphique courant.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sous OS2-Zero, l'unit&ea. Graph n'est pas utilisable &colon. le programme se compile, mais InitGraph s'arr&ec.te au chargement (&laquo. SYS1804 &colon. la fonction LoadCursorA de DOSCALLS.DLL n'est pas disponible &raquo.), car le runtime de Graph repose sur des fonctions graphiques de Windows qu'OS2-Zero ne fournit pas. Pour dessiner, &ea.crivez un programme Presentation Manager et utilisez GPI (GpiLine, GpiBox, GpiCharStringAt...) &colon. voir :link reftype=hd refid=A_PROGRAMME_PRESENTATION_MANAGER.Programme Presentation Manager minimal:elink..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_GETMODENAME.GetModeName:elink., :link reftype=hd refid=U_GRAPH.Graph:elink..
:h3 res=1312 id=R_GETFILLPATTERN.GetFillPattern
:i1.GetFillPattern
:p.:hp2.GetFillPattern:ehp2. (proc&ea.dure de l'unit&ea. Graph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure GetFillPattern(Var Motif &colon. FillPatternType);
:exmp.
:p.:hp7.Description:ehp7.
:p.Lit le motif de remplissage d&ea.fini par l'utilisateur.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sous OS2-Zero, l'unit&ea. Graph n'est pas utilisable &colon. le programme se compile, mais InitGraph s'arr&ec.te au chargement (&laquo. SYS1804 &colon. la fonction LoadCursorA de DOSCALLS.DLL n'est pas disponible &raquo.), car le runtime de Graph repose sur des fonctions graphiques de Windows qu'OS2-Zero ne fournit pas. Pour dessiner, &ea.crivez un programme Presentation Manager et utilisez GPI (GpiLine, GpiBox, GpiCharStringAt...) &colon. voir :link reftype=hd refid=A_PROGRAMME_PRESENTATION_MANAGER.Programme Presentation Manager minimal:elink..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_SETFILLPATTERN.SetFillPattern:elink., :link reftype=hd refid=U_GRAPH.Graph:elink..
:h3 res=1313 id=R_GETFILLSETTINGS.GetFillSettings
:i1.GetFillSettings
:p.:hp2.GetFillSettings:ehp2. (proc&ea.dure de l'unit&ea. Graph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure GetFillSettings(Var Info &colon. FillSettingsType);
:exmp.
:p.:hp7.Description:ehp7.
:p.Lit le motif et la couleur de remplissage.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sous OS2-Zero, l'unit&ea. Graph n'est pas utilisable &colon. le programme se compile, mais InitGraph s'arr&ec.te au chargement (&laquo. SYS1804 &colon. la fonction LoadCursorA de DOSCALLS.DLL n'est pas disponible &raquo.), car le runtime de Graph repose sur des fonctions graphiques de Windows qu'OS2-Zero ne fournit pas. Pour dessiner, &ea.crivez un programme Presentation Manager et utilisez GPI (GpiLine, GpiBox, GpiCharStringAt...) &colon. voir :link reftype=hd refid=A_PROGRAMME_PRESENTATION_MANAGER.Programme Presentation Manager minimal:elink..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_SETFILLSTYLE.SetFillStyle:elink., :link reftype=hd refid=U_GRAPH.Graph:elink..
:h3 res=1314 id=R_GETGRAPHMODE.GetGraphMode
:i1.GetGraphMode
:p.:hp2.GetGraphMode:ehp2. (fonction de l'unit&ea. Graph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function GetGraphMode &colon. Integer;
:exmp.
:p.:hp7.Description:ehp7.
:p.Rend le mode graphique courant.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sous OS2-Zero, l'unit&ea. Graph n'est pas utilisable &colon. le programme se compile, mais InitGraph s'arr&ec.te au chargement (&laquo. SYS1804 &colon. la fonction LoadCursorA de DOSCALLS.DLL n'est pas disponible &raquo.), car le runtime de Graph repose sur des fonctions graphiques de Windows qu'OS2-Zero ne fournit pas. Pour dessiner, &ea.crivez un programme Presentation Manager et utilisez GPI (GpiLine, GpiBox, GpiCharStringAt...) &colon. voir :link reftype=hd refid=A_PROGRAMME_PRESENTATION_MANAGER.Programme Presentation Manager minimal:elink..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_SETGRAPHMODE.SetGraphMode:elink., :link reftype=hd refid=U_GRAPH.Graph:elink..
:h3 res=1315 id=R_GETIMAGE.GetImage
:i1.GetImage
:p.:hp2.GetImage:ehp2. (proc&ea.dure de l'unit&ea. Graph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure GetImage(X1, Y1, X2, Y2 &colon. Integer; Var Tampon);
:exmp.
:p.:hp7.Description:ehp7.
:p.Copie un rectangle de l'&ea.cran dans un tampon.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sous OS2-Zero, l'unit&ea. Graph n'est pas utilisable &colon. le programme se compile, mais InitGraph s'arr&ec.te au chargement (&laquo. SYS1804 &colon. la fonction LoadCursorA de DOSCALLS.DLL n'est pas disponible &raquo.), car le runtime de Graph repose sur des fonctions graphiques de Windows qu'OS2-Zero ne fournit pas. Pour dessiner, &ea.crivez un programme Presentation Manager et utilisez GPI (GpiLine, GpiBox, GpiCharStringAt...) &colon. voir :link reftype=hd refid=A_PROGRAMME_PRESENTATION_MANAGER.Programme Presentation Manager minimal:elink..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_PUTIMAGE.PutImage:elink., :link reftype=hd refid=R_IMAGESIZE.ImageSize:elink., :link reftype=hd refid=U_GRAPH.Graph:elink..
:h3 res=1316 id=R_GETLINESETTINGS.GetLineSettings
:i1.GetLineSettings
:p.:hp2.GetLineSettings:ehp2. (proc&ea.dure de l'unit&ea. Graph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure GetLineSettings(Var Info &colon. LineSettingsType);
:exmp.
:p.:hp7.Description:ehp7.
:p.Lit le style du trait.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sous OS2-Zero, l'unit&ea. Graph n'est pas utilisable &colon. le programme se compile, mais InitGraph s'arr&ec.te au chargement (&laquo. SYS1804 &colon. la fonction LoadCursorA de DOSCALLS.DLL n'est pas disponible &raquo.), car le runtime de Graph repose sur des fonctions graphiques de Windows qu'OS2-Zero ne fournit pas. Pour dessiner, &ea.crivez un programme Presentation Manager et utilisez GPI (GpiLine, GpiBox, GpiCharStringAt...) &colon. voir :link reftype=hd refid=A_PROGRAMME_PRESENTATION_MANAGER.Programme Presentation Manager minimal:elink..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_SETLINESTYLE.SetLineStyle:elink., :link reftype=hd refid=U_GRAPH.Graph:elink..
:h3 res=1317 id=R_GETMAXCOLOR.GetMaxColor
:i1.GetMaxColor
:p.:hp2.GetMaxColor:ehp2. (fonction de l'unit&ea. Graph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function GetMaxColor &colon. Word;
:exmp.
:p.:hp7.Description:ehp7.
:p.Rend le plus grand num&ea.ro de couleur (15 en 16 couleurs).
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sous OS2-Zero, l'unit&ea. Graph n'est pas utilisable &colon. le programme se compile, mais InitGraph s'arr&ec.te au chargement (&laquo. SYS1804 &colon. la fonction LoadCursorA de DOSCALLS.DLL n'est pas disponible &raquo.), car le runtime de Graph repose sur des fonctions graphiques de Windows qu'OS2-Zero ne fournit pas. Pour dessiner, &ea.crivez un programme Presentation Manager et utilisez GPI (GpiLine, GpiBox, GpiCharStringAt...) &colon. voir :link reftype=hd refid=A_PROGRAMME_PRESENTATION_MANAGER.Programme Presentation Manager minimal:elink..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_SETCOLOR.SetColor:elink., :link reftype=hd refid=U_GRAPH.Graph:elink..
:h3 res=1318 id=R_GETMAXMODE.GetMaxMode
:i1.GetMaxMode
:p.:hp2.GetMaxMode:ehp2. (fonction de l'unit&ea. Graph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function GetMaxMode &colon. Integer;
:exmp.
:p.:hp7.Description:ehp7.
:p.Rend le plus grand num&ea.ro de mode du pilote.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sous OS2-Zero, l'unit&ea. Graph n'est pas utilisable &colon. le programme se compile, mais InitGraph s'arr&ec.te au chargement (&laquo. SYS1804 &colon. la fonction LoadCursorA de DOSCALLS.DLL n'est pas disponible &raquo.), car le runtime de Graph repose sur des fonctions graphiques de Windows qu'OS2-Zero ne fournit pas. Pour dessiner, &ea.crivez un programme Presentation Manager et utilisez GPI (GpiLine, GpiBox, GpiCharStringAt...) &colon. voir :link reftype=hd refid=A_PROGRAMME_PRESENTATION_MANAGER.Programme Presentation Manager minimal:elink..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_GETMODERANGE.GetModeRange:elink., :link reftype=hd refid=U_GRAPH.Graph:elink..
:h3 res=1319 id=R_GETMAXX.GetMaxX
:i1.GetMaxX
:p.:hp2.GetMaxX:ehp2. (fonction de l'unit&ea. Graph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function GetMaxX &colon. Integer;
:exmp.
:p.:hp7.Description:ehp7.
:p.Rend la plus grande abscisse de l'&ea.cran graphique (639 en VGA).
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sous OS2-Zero, l'unit&ea. Graph n'est pas utilisable &colon. le programme se compile, mais InitGraph s'arr&ec.te au chargement (&laquo. SYS1804 &colon. la fonction LoadCursorA de DOSCALLS.DLL n'est pas disponible &raquo.), car le runtime de Graph repose sur des fonctions graphiques de Windows qu'OS2-Zero ne fournit pas. Pour dessiner, &ea.crivez un programme Presentation Manager et utilisez GPI (GpiLine, GpiBox, GpiCharStringAt...) &colon. voir :link reftype=hd refid=A_PROGRAMME_PRESENTATION_MANAGER.Programme Presentation Manager minimal:elink..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_GETMAXY.GetMaxY:elink., :link reftype=hd refid=U_GRAPH.Graph:elink..
:h3 res=1320 id=R_GETMAXY.GetMaxY
:i1.GetMaxY
:p.:hp2.GetMaxY:ehp2. (fonction de l'unit&ea. Graph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function GetMaxY &colon. Integer;
:exmp.
:p.:hp7.Description:ehp7.
:p.Rend la plus grande ordonn&ea.e de l'&ea.cran graphique (479 en VGA).
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sous OS2-Zero, l'unit&ea. Graph n'est pas utilisable &colon. le programme se compile, mais InitGraph s'arr&ec.te au chargement (&laquo. SYS1804 &colon. la fonction LoadCursorA de DOSCALLS.DLL n'est pas disponible &raquo.), car le runtime de Graph repose sur des fonctions graphiques de Windows qu'OS2-Zero ne fournit pas. Pour dessiner, &ea.crivez un programme Presentation Manager et utilisez GPI (GpiLine, GpiBox, GpiCharStringAt...) &colon. voir :link reftype=hd refid=A_PROGRAMME_PRESENTATION_MANAGER.Programme Presentation Manager minimal:elink..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_GETMAXX.GetMaxX:elink., :link reftype=hd refid=U_GRAPH.Graph:elink..
:h3 res=1321 id=R_GETMODENAME.GetModeName
:i1.GetModeName
:p.:hp2.GetModeName:ehp2. (fonction de l'unit&ea. Graph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function GetModeName(Mode &colon. Integer) &colon. String;
:exmp.
:p.:hp7.Description:ehp7.
:p.Rend le nom d'un mode graphique.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sous OS2-Zero, l'unit&ea. Graph n'est pas utilisable &colon. le programme se compile, mais InitGraph s'arr&ec.te au chargement (&laquo. SYS1804 &colon. la fonction LoadCursorA de DOSCALLS.DLL n'est pas disponible &raquo.), car le runtime de Graph repose sur des fonctions graphiques de Windows qu'OS2-Zero ne fournit pas. Pour dessiner, &ea.crivez un programme Presentation Manager et utilisez GPI (GpiLine, GpiBox, GpiCharStringAt...) &colon. voir :link reftype=hd refid=A_PROGRAMME_PRESENTATION_MANAGER.Programme Presentation Manager minimal:elink..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_GETMAXMODE.GetMaxMode:elink., :link reftype=hd refid=U_GRAPH.Graph:elink..
:h3 res=1322 id=R_GETMODERANGE.GetModeRange
:i1.GetModeRange
:p.:hp2.GetModeRange:ehp2. (proc&ea.dure de l'unit&ea. Graph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure GetModeRange(Pilote &colon. Integer; Var Bas, Haut &colon. Integer);
:exmp.
:p.:hp7.Description:ehp7.
:p.Rend les modes extr&ec.mes d'un pilote.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sous OS2-Zero, l'unit&ea. Graph n'est pas utilisable &colon. le programme se compile, mais InitGraph s'arr&ec.te au chargement (&laquo. SYS1804 &colon. la fonction LoadCursorA de DOSCALLS.DLL n'est pas disponible &raquo.), car le runtime de Graph repose sur des fonctions graphiques de Windows qu'OS2-Zero ne fournit pas. Pour dessiner, &ea.crivez un programme Presentation Manager et utilisez GPI (GpiLine, GpiBox, GpiCharStringAt...) &colon. voir :link reftype=hd refid=A_PROGRAMME_PRESENTATION_MANAGER.Programme Presentation Manager minimal:elink..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_GETMAXMODE.GetMaxMode:elink., :link reftype=hd refid=U_GRAPH.Graph:elink..
:h3 res=1323 id=R_GETPALETTE.GetPalette
:i1.GetPalette
:p.:hp2.GetPalette:ehp2. (proc&ea.dure de l'unit&ea. Graph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure GetPalette(Var Palette &colon. PaletteType);
:exmp.
:p.:hp7.Description:ehp7.
:p.Lit la palette courante.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sous OS2-Zero, l'unit&ea. Graph n'est pas utilisable &colon. le programme se compile, mais InitGraph s'arr&ec.te au chargement (&laquo. SYS1804 &colon. la fonction LoadCursorA de DOSCALLS.DLL n'est pas disponible &raquo.), car le runtime de Graph repose sur des fonctions graphiques de Windows qu'OS2-Zero ne fournit pas. Pour dessiner, &ea.crivez un programme Presentation Manager et utilisez GPI (GpiLine, GpiBox, GpiCharStringAt...) &colon. voir :link reftype=hd refid=A_PROGRAMME_PRESENTATION_MANAGER.Programme Presentation Manager minimal:elink..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_SETPALETTE.SetPalette:elink., :link reftype=hd refid=U_GRAPH.Graph:elink..
:h3 res=1324 id=R_GETPALETTESIZE.GetPaletteSize
:i1.GetPaletteSize
:p.:hp2.GetPaletteSize:ehp2. (fonction de l'unit&ea. Graph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function GetPaletteSize &colon. Integer;
:exmp.
:p.:hp7.Description:ehp7.
:p.Rend le nombre d'entr&ea.es de la palette.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sous OS2-Zero, l'unit&ea. Graph n'est pas utilisable &colon. le programme se compile, mais InitGraph s'arr&ec.te au chargement (&laquo. SYS1804 &colon. la fonction LoadCursorA de DOSCALLS.DLL n'est pas disponible &raquo.), car le runtime de Graph repose sur des fonctions graphiques de Windows qu'OS2-Zero ne fournit pas. Pour dessiner, &ea.crivez un programme Presentation Manager et utilisez GPI (GpiLine, GpiBox, GpiCharStringAt...) &colon. voir :link reftype=hd refid=A_PROGRAMME_PRESENTATION_MANAGER.Programme Presentation Manager minimal:elink..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_GETPALETTE.GetPalette:elink., :link reftype=hd refid=U_GRAPH.Graph:elink..
:h3 res=1325 id=R_GETPIXEL.GetPixel
:i1.GetPixel
:p.:hp2.GetPixel:ehp2. (fonction de l'unit&ea. Graph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function GetPixel(X, Y &colon. Integer) &colon. Word;
:exmp.
:p.:hp7.Description:ehp7.
:p.Rend la couleur du point (X, Y).
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sous OS2-Zero, l'unit&ea. Graph n'est pas utilisable &colon. le programme se compile, mais InitGraph s'arr&ec.te au chargement (&laquo. SYS1804 &colon. la fonction LoadCursorA de DOSCALLS.DLL n'est pas disponible &raquo.), car le runtime de Graph repose sur des fonctions graphiques de Windows qu'OS2-Zero ne fournit pas. Pour dessiner, &ea.crivez un programme Presentation Manager et utilisez GPI (GpiLine, GpiBox, GpiCharStringAt...) &colon. voir :link reftype=hd refid=A_PROGRAMME_PRESENTATION_MANAGER.Programme Presentation Manager minimal:elink..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_PUTPIXEL.PutPixel:elink., :link reftype=hd refid=U_GRAPH.Graph:elink..
:h3 res=1326 id=R_GETTEXTSETTINGS.GetTextSettings
:i1.GetTextSettings
:p.:hp2.GetTextSettings:ehp2. (proc&ea.dure de l'unit&ea. Graph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure GetTextSettings(Var Info &colon. TextSettingsType);
:exmp.
:p.:hp7.Description:ehp7.
:p.Lit la police, la direction, la taille et le cadrage du texte.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sous OS2-Zero, l'unit&ea. Graph n'est pas utilisable &colon. le programme se compile, mais InitGraph s'arr&ec.te au chargement (&laquo. SYS1804 &colon. la fonction LoadCursorA de DOSCALLS.DLL n'est pas disponible &raquo.), car le runtime de Graph repose sur des fonctions graphiques de Windows qu'OS2-Zero ne fournit pas. Pour dessiner, &ea.crivez un programme Presentation Manager et utilisez GPI (GpiLine, GpiBox, GpiCharStringAt...) &colon. voir :link reftype=hd refid=A_PROGRAMME_PRESENTATION_MANAGER.Programme Presentation Manager minimal:elink..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_SETTEXTSTYLE.SetTextStyle:elink., :link reftype=hd refid=U_GRAPH.Graph:elink..
:h3 res=1327 id=R_GETVIEWSETTINGS.GetViewSettings
:i1.GetViewSettings
:p.:hp2.GetViewSettings:ehp2. (proc&ea.dure de l'unit&ea. Graph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure GetViewSettings(Var Info &colon. ViewPortType);
:exmp.
:p.:hp7.Description:ehp7.
:p.Lit la fen&ec.tre graphique courante.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sous OS2-Zero, l'unit&ea. Graph n'est pas utilisable &colon. le programme se compile, mais InitGraph s'arr&ec.te au chargement (&laquo. SYS1804 &colon. la fonction LoadCursorA de DOSCALLS.DLL n'est pas disponible &raquo.), car le runtime de Graph repose sur des fonctions graphiques de Windows qu'OS2-Zero ne fournit pas. Pour dessiner, &ea.crivez un programme Presentation Manager et utilisez GPI (GpiLine, GpiBox, GpiCharStringAt...) &colon. voir :link reftype=hd refid=A_PROGRAMME_PRESENTATION_MANAGER.Programme Presentation Manager minimal:elink..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_SETVIEWPORT.SetViewPort:elink., :link reftype=hd refid=U_GRAPH.Graph:elink..
:h3 res=1328 id=R_GETX.GetX
:i1.GetX
:p.:hp2.GetX:ehp2. (fonction de l'unit&ea. Graph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function GetX &colon. Integer;
:exmp.
:p.:hp7.Description:ehp7.
:p.Rend l'abscisse de la position courante.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sous OS2-Zero, l'unit&ea. Graph n'est pas utilisable &colon. le programme se compile, mais InitGraph s'arr&ec.te au chargement (&laquo. SYS1804 &colon. la fonction LoadCursorA de DOSCALLS.DLL n'est pas disponible &raquo.), car le runtime de Graph repose sur des fonctions graphiques de Windows qu'OS2-Zero ne fournit pas. Pour dessiner, &ea.crivez un programme Presentation Manager et utilisez GPI (GpiLine, GpiBox, GpiCharStringAt...) &colon. voir :link reftype=hd refid=A_PROGRAMME_PRESENTATION_MANAGER.Programme Presentation Manager minimal:elink..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_GETY.GetY:elink., :link reftype=hd refid=R_MOVETO.MoveTo:elink., :link reftype=hd refid=U_GRAPH.Graph:elink..
:h3 res=1329 id=R_GETY.GetY
:i1.GetY
:p.:hp2.GetY:ehp2. (fonction de l'unit&ea. Graph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function GetY &colon. Integer;
:exmp.
:p.:hp7.Description:ehp7.
:p.Rend l'ordonn&ea.e de la position courante.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sous OS2-Zero, l'unit&ea. Graph n'est pas utilisable &colon. le programme se compile, mais InitGraph s'arr&ec.te au chargement (&laquo. SYS1804 &colon. la fonction LoadCursorA de DOSCALLS.DLL n'est pas disponible &raquo.), car le runtime de Graph repose sur des fonctions graphiques de Windows qu'OS2-Zero ne fournit pas. Pour dessiner, &ea.crivez un programme Presentation Manager et utilisez GPI (GpiLine, GpiBox, GpiCharStringAt...) &colon. voir :link reftype=hd refid=A_PROGRAMME_PRESENTATION_MANAGER.Programme Presentation Manager minimal:elink..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_GETX.GetX:elink., :link reftype=hd refid=U_GRAPH.Graph:elink..
:h3 res=1330 id=R_GRAPHDEFAULTS.GraphDefaults
:i1.GraphDefaults
:p.:hp2.GraphDefaults:ehp2. (proc&ea.dure de l'unit&ea. Graph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure GraphDefaults;
:exmp.
:p.:hp7.Description:ehp7.
:p.Remet les r&ea.glages graphiques par d&ea.faut (couleurs, styles, fen&ec.tre).
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sous OS2-Zero, l'unit&ea. Graph n'est pas utilisable &colon. le programme se compile, mais InitGraph s'arr&ec.te au chargement (&laquo. SYS1804 &colon. la fonction LoadCursorA de DOSCALLS.DLL n'est pas disponible &raquo.), car le runtime de Graph repose sur des fonctions graphiques de Windows qu'OS2-Zero ne fournit pas. Pour dessiner, &ea.crivez un programme Presentation Manager et utilisez GPI (GpiLine, GpiBox, GpiCharStringAt...) &colon. voir :link reftype=hd refid=A_PROGRAMME_PRESENTATION_MANAGER.Programme Presentation Manager minimal:elink..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_INITGRAPH.InitGraph:elink., :link reftype=hd refid=U_GRAPH.Graph:elink..
:h3 res=1331 id=R_GRAPHERRORMSG.GraphErrorMsg
:i1.GraphErrorMsg
:p.:hp2.GraphErrorMsg:ehp2. (fonction de l'unit&ea. Graph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function GraphErrorMsg(Code &colon. Integer) &colon. String;
:exmp.
:p.:hp7.Description:ehp7.
:p.Rend le texte d'un code d'erreur de GraphResult.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sous OS2-Zero, l'unit&ea. Graph n'est pas utilisable &colon. le programme se compile, mais InitGraph s'arr&ec.te au chargement (&laquo. SYS1804 &colon. la fonction LoadCursorA de DOSCALLS.DLL n'est pas disponible &raquo.), car le runtime de Graph repose sur des fonctions graphiques de Windows qu'OS2-Zero ne fournit pas. Pour dessiner, &ea.crivez un programme Presentation Manager et utilisez GPI (GpiLine, GpiBox, GpiCharStringAt...) &colon. voir :link reftype=hd refid=A_PROGRAMME_PRESENTATION_MANAGER.Programme Presentation Manager minimal:elink..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_GRAPHRESULT.GraphResult:elink., :link reftype=hd refid=U_GRAPH.Graph:elink..
:h3 res=1332 id=R_GRAPHRESULT.GraphResult
:i1.GraphResult
:p.:hp2.GraphResult:ehp2. (fonction de l'unit&ea. Graph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function GraphResult &colon. Integer;
:exmp.
:p.:hp7.Description:ehp7.
:p.Rend le code de la derni&eg.re op&ea.ration graphique (grOk = 0, grNotDetected, grFileNotFound...) et le remet &ag. 0.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sous OS2-Zero, l'unit&ea. Graph n'est pas utilisable &colon. le programme se compile, mais InitGraph s'arr&ec.te au chargement (&laquo. SYS1804 &colon. la fonction LoadCursorA de DOSCALLS.DLL n'est pas disponible &raquo.), car le runtime de Graph repose sur des fonctions graphiques de Windows qu'OS2-Zero ne fournit pas. Pour dessiner, &ea.crivez un programme Presentation Manager et utilisez GPI (GpiLine, GpiBox, GpiCharStringAt...) &colon. voir :link reftype=hd refid=A_PROGRAMME_PRESENTATION_MANAGER.Programme Presentation Manager minimal:elink..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_GRAPHERRORMSG.GraphErrorMsg:elink., :link reftype=hd refid=U_GRAPH.Graph:elink..
:h3 res=1333 id=R_IMAGESIZE.ImageSize
:i1.ImageSize
:p.:hp2.ImageSize:ehp2. (fonction de l'unit&ea. Graph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function ImageSize(X1, Y1, X2, Y2 &colon. Integer) &colon. Word;
:exmp.
:p.:hp7.Description:ehp7.
:p.Rend la taille du tampon n&ea.cessaire &ag. GetImage pour ce rectangle.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sous OS2-Zero, l'unit&ea. Graph n'est pas utilisable &colon. le programme se compile, mais InitGraph s'arr&ec.te au chargement (&laquo. SYS1804 &colon. la fonction LoadCursorA de DOSCALLS.DLL n'est pas disponible &raquo.), car le runtime de Graph repose sur des fonctions graphiques de Windows qu'OS2-Zero ne fournit pas. Pour dessiner, &ea.crivez un programme Presentation Manager et utilisez GPI (GpiLine, GpiBox, GpiCharStringAt...) &colon. voir :link reftype=hd refid=A_PROGRAMME_PRESENTATION_MANAGER.Programme Presentation Manager minimal:elink..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_GETIMAGE.GetImage:elink., :link reftype=hd refid=R_PUTIMAGE.PutImage:elink., :link reftype=hd refid=U_GRAPH.Graph:elink..
:h3 res=1334 id=R_INITGRAPH.InitGraph
:i1.InitGraph
:p.:hp2.InitGraph:ehp2. (proc&ea.dure de l'unit&ea. Graph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure InitGraph(Var Pilote, Mode &colon. Integer; Chemin &colon. String);
:exmp.
:p.:hp7.Description:ehp7.
:p.Ouvre le mode graphique. Pilote &colon.= Detect choisit le pilote et le mode ; GraphResult donne le r&ea.sultat.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sous OS2-Zero, l'unit&ea. Graph n'est pas utilisable &colon. le programme se compile, mais InitGraph s'arr&ec.te au chargement (&laquo. SYS1804 &colon. la fonction LoadCursorA de DOSCALLS.DLL n'est pas disponible &raquo.), car le runtime de Graph repose sur des fonctions graphiques de Windows qu'OS2-Zero ne fournit pas. Pour dessiner, &ea.crivez un programme Presentation Manager et utilisez GPI (GpiLine, GpiBox, GpiCharStringAt...) &colon. voir :link reftype=hd refid=A_PROGRAMME_PRESENTATION_MANAGER.Programme Presentation Manager minimal:elink..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_CLOSEGRAPH.CloseGraph:elink., :link reftype=hd refid=R_DETECTGRAPH.DetectGraph:elink., :link reftype=hd refid=R_GRAPHRESULT.GraphResult:elink., :link reftype=hd refid=U_GRAPH.Graph:elink..
:h3 res=1335 id=R_INSTALLUSERDRIVER.InstallUserDriver
:i1.InstallUserDriver
:p.:hp2.InstallUserDriver:ehp2. (fonction de l'unit&ea. Graph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function InstallUserDriver(Nom &colon. String; Detection &colon. Pointer) &colon. Integer;
:exmp.
:p.:hp7.Description:ehp7.
:p.Ajoute un pilote .BGI.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sous OS2-Zero, l'unit&ea. Graph n'est pas utilisable &colon. le programme se compile, mais InitGraph s'arr&ec.te au chargement (&laquo. SYS1804 &colon. la fonction LoadCursorA de DOSCALLS.DLL n'est pas disponible &raquo.), car le runtime de Graph repose sur des fonctions graphiques de Windows qu'OS2-Zero ne fournit pas. Pour dessiner, &ea.crivez un programme Presentation Manager et utilisez GPI (GpiLine, GpiBox, GpiCharStringAt...) &colon. voir :link reftype=hd refid=A_PROGRAMME_PRESENTATION_MANAGER.Programme Presentation Manager minimal:elink..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_REGISTERBGIDRIVER.RegisterBGIDriver:elink., :link reftype=hd refid=U_GRAPH.Graph:elink..
:h3 res=1336 id=R_INSTALLUSERFONT.InstallUserFont
:i1.InstallUserFont
:p.:hp2.InstallUserFont:ehp2. (fonction de l'unit&ea. Graph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function InstallUserFont(Nom &colon. String) &colon. Integer;
:exmp.
:p.:hp7.Description:ehp7.
:p.Ajoute une police .CHR.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sous OS2-Zero, l'unit&ea. Graph n'est pas utilisable &colon. le programme se compile, mais InitGraph s'arr&ec.te au chargement (&laquo. SYS1804 &colon. la fonction LoadCursorA de DOSCALLS.DLL n'est pas disponible &raquo.), car le runtime de Graph repose sur des fonctions graphiques de Windows qu'OS2-Zero ne fournit pas. Pour dessiner, &ea.crivez un programme Presentation Manager et utilisez GPI (GpiLine, GpiBox, GpiCharStringAt...) &colon. voir :link reftype=hd refid=A_PROGRAMME_PRESENTATION_MANAGER.Programme Presentation Manager minimal:elink..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_REGISTERBGIFONT.RegisterBGIFont:elink., :link reftype=hd refid=U_GRAPH.Graph:elink..
:h3 res=1337 id=R_LINE.Line
:i1.Line
:p.:hp2.Line:ehp2. (proc&ea.dure de l'unit&ea. Graph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure Line(X1, Y1, X2, Y2 &colon. Integer);
:exmp.
:p.:hp7.Description:ehp7.
:p.Trace un segment dans la couleur et le style de trait courants.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sous OS2-Zero, l'unit&ea. Graph n'est pas utilisable &colon. le programme se compile, mais InitGraph s'arr&ec.te au chargement (&laquo. SYS1804 &colon. la fonction LoadCursorA de DOSCALLS.DLL n'est pas disponible &raquo.), car le runtime de Graph repose sur des fonctions graphiques de Windows qu'OS2-Zero ne fournit pas. Pour dessiner, &ea.crivez un programme Presentation Manager et utilisez GPI (GpiLine, GpiBox, GpiCharStringAt...) &colon. voir :link reftype=hd refid=A_PROGRAMME_PRESENTATION_MANAGER.Programme Presentation Manager minimal:elink..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_LINETO.LineTo:elink., :link reftype=hd refid=R_SETLINESTYLE.SetLineStyle:elink., :link reftype=hd refid=R_SETCOLOR.SetColor:elink., :link reftype=hd refid=U_GRAPH.Graph:elink..
:h3 res=1338 id=R_LINEREL.LineRel
:i1.LineRel
:p.:hp2.LineRel:ehp2. (proc&ea.dure de l'unit&ea. Graph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure LineRel(Dx, Dy &colon. Integer);
:exmp.
:p.:hp7.Description:ehp7.
:p.Trace un segment relatif &ag. la position courante.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sous OS2-Zero, l'unit&ea. Graph n'est pas utilisable &colon. le programme se compile, mais InitGraph s'arr&ec.te au chargement (&laquo. SYS1804 &colon. la fonction LoadCursorA de DOSCALLS.DLL n'est pas disponible &raquo.), car le runtime de Graph repose sur des fonctions graphiques de Windows qu'OS2-Zero ne fournit pas. Pour dessiner, &ea.crivez un programme Presentation Manager et utilisez GPI (GpiLine, GpiBox, GpiCharStringAt...) &colon. voir :link reftype=hd refid=A_PROGRAMME_PRESENTATION_MANAGER.Programme Presentation Manager minimal:elink..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_LINETO.LineTo:elink., :link reftype=hd refid=R_MOVEREL.MoveRel:elink., :link reftype=hd refid=U_GRAPH.Graph:elink..
:h3 res=1339 id=R_LINETO.LineTo
:i1.LineTo
:p.:hp2.LineTo:ehp2. (proc&ea.dure de l'unit&ea. Graph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure LineTo(X, Y &colon. Integer);
:exmp.
:p.:hp7.Description:ehp7.
:p.Trace un segment de la position courante jusqu'&ag. (X, Y), qui devient la position courante.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sous OS2-Zero, l'unit&ea. Graph n'est pas utilisable &colon. le programme se compile, mais InitGraph s'arr&ec.te au chargement (&laquo. SYS1804 &colon. la fonction LoadCursorA de DOSCALLS.DLL n'est pas disponible &raquo.), car le runtime de Graph repose sur des fonctions graphiques de Windows qu'OS2-Zero ne fournit pas. Pour dessiner, &ea.crivez un programme Presentation Manager et utilisez GPI (GpiLine, GpiBox, GpiCharStringAt...) &colon. voir :link reftype=hd refid=A_PROGRAMME_PRESENTATION_MANAGER.Programme Presentation Manager minimal:elink..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_LINEREL.LineRel:elink., :link reftype=hd refid=R_MOVETO.MoveTo:elink., :link reftype=hd refid=U_GRAPH.Graph:elink..
:h3 res=1340 id=R_MOVEREL.MoveRel
:i1.MoveRel
:p.:hp2.MoveRel:ehp2. (proc&ea.dure de l'unit&ea. Graph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure MoveRel(Dx, Dy &colon. Integer);
:exmp.
:p.:hp7.Description:ehp7.
:p.D&ea.place la position courante d'un vecteur.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sous OS2-Zero, l'unit&ea. Graph n'est pas utilisable &colon. le programme se compile, mais InitGraph s'arr&ec.te au chargement (&laquo. SYS1804 &colon. la fonction LoadCursorA de DOSCALLS.DLL n'est pas disponible &raquo.), car le runtime de Graph repose sur des fonctions graphiques de Windows qu'OS2-Zero ne fournit pas. Pour dessiner, &ea.crivez un programme Presentation Manager et utilisez GPI (GpiLine, GpiBox, GpiCharStringAt...) &colon. voir :link reftype=hd refid=A_PROGRAMME_PRESENTATION_MANAGER.Programme Presentation Manager minimal:elink..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_MOVETO.MoveTo:elink., :link reftype=hd refid=U_GRAPH.Graph:elink..
:h3 res=1341 id=R_MOVETO.MoveTo
:i1.MoveTo
:p.:hp2.MoveTo:ehp2. (proc&ea.dure de l'unit&ea. Graph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure MoveTo(X, Y &colon. Integer);
:exmp.
:p.:hp7.Description:ehp7.
:p.D&ea.place la position courante.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sous OS2-Zero, l'unit&ea. Graph n'est pas utilisable &colon. le programme se compile, mais InitGraph s'arr&ec.te au chargement (&laquo. SYS1804 &colon. la fonction LoadCursorA de DOSCALLS.DLL n'est pas disponible &raquo.), car le runtime de Graph repose sur des fonctions graphiques de Windows qu'OS2-Zero ne fournit pas. Pour dessiner, &ea.crivez un programme Presentation Manager et utilisez GPI (GpiLine, GpiBox, GpiCharStringAt...) &colon. voir :link reftype=hd refid=A_PROGRAMME_PRESENTATION_MANAGER.Programme Presentation Manager minimal:elink..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_MOVEREL.MoveRel:elink., :link reftype=hd refid=R_LINETO.LineTo:elink., :link reftype=hd refid=U_GRAPH.Graph:elink..
:h3 res=1342 id=R_OUTTEXT.OutText
:i1.OutText
:p.:hp2.OutText:ehp2. (proc&ea.dure de l'unit&ea. Graph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure OutText(S &colon. String);
:exmp.
:p.:hp7.Description:ehp7.
:p.&Ea.crit un texte &ag. la position courante.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sous OS2-Zero, l'unit&ea. Graph n'est pas utilisable &colon. le programme se compile, mais InitGraph s'arr&ec.te au chargement (&laquo. SYS1804 &colon. la fonction LoadCursorA de DOSCALLS.DLL n'est pas disponible &raquo.), car le runtime de Graph repose sur des fonctions graphiques de Windows qu'OS2-Zero ne fournit pas. Pour dessiner, &ea.crivez un programme Presentation Manager et utilisez GPI (GpiLine, GpiBox, GpiCharStringAt...) &colon. voir :link reftype=hd refid=A_PROGRAMME_PRESENTATION_MANAGER.Programme Presentation Manager minimal:elink..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_OUTTEXTXY.OutTextXY:elink., :link reftype=hd refid=R_SETTEXTSTYLE.SetTextStyle:elink., :link reftype=hd refid=U_GRAPH.Graph:elink..
:h3 res=1343 id=R_OUTTEXTXY.OutTextXY
:i1.OutTextXY
:p.:hp2.OutTextXY:ehp2. (proc&ea.dure de l'unit&ea. Graph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure OutTextXY(X, Y &colon. Integer; S &colon. String);
:exmp.
:p.:hp7.Description:ehp7.
:p.&Ea.crit un texte &ag. la position (X, Y).
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sous OS2-Zero, l'unit&ea. Graph n'est pas utilisable &colon. le programme se compile, mais InitGraph s'arr&ec.te au chargement (&laquo. SYS1804 &colon. la fonction LoadCursorA de DOSCALLS.DLL n'est pas disponible &raquo.), car le runtime de Graph repose sur des fonctions graphiques de Windows qu'OS2-Zero ne fournit pas. Pour dessiner, &ea.crivez un programme Presentation Manager et utilisez GPI (GpiLine, GpiBox, GpiCharStringAt...) &colon. voir :link reftype=hd refid=A_PROGRAMME_PRESENTATION_MANAGER.Programme Presentation Manager minimal:elink..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_OUTTEXT.OutText:elink., :link reftype=hd refid=R_SETTEXTJUSTIFY.SetTextJustify:elink., :link reftype=hd refid=U_GRAPH.Graph:elink..
:h3 res=1344 id=R_PIESLICE.PieSlice
:i1.PieSlice
:p.:hp2.PieSlice:ehp2. (proc&ea.dure de l'unit&ea. Graph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure PieSlice(X, Y &colon. Integer; AngleDebut, AngleFin, Rayon &colon. Word);
:exmp.
:p.:hp7.Description:ehp7.
:p.Trace un secteur de cercle plein (camembert).
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sous OS2-Zero, l'unit&ea. Graph n'est pas utilisable &colon. le programme se compile, mais InitGraph s'arr&ec.te au chargement (&laquo. SYS1804 &colon. la fonction LoadCursorA de DOSCALLS.DLL n'est pas disponible &raquo.), car le runtime de Graph repose sur des fonctions graphiques de Windows qu'OS2-Zero ne fournit pas. Pour dessiner, &ea.crivez un programme Presentation Manager et utilisez GPI (GpiLine, GpiBox, GpiCharStringAt...) &colon. voir :link reftype=hd refid=A_PROGRAMME_PRESENTATION_MANAGER.Programme Presentation Manager minimal:elink..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_SECTOR.Sector:elink., :link reftype=hd refid=U_GRAPH.Graph:elink..
:h3 res=1345 id=R_PUTIMAGE.PutImage
:i1.PutImage
:p.:hp2.PutImage:ehp2. (proc&ea.dure de l'unit&ea. Graph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure PutImage(X, Y &colon. Integer; Var Tampon; Mode &colon. Word);
:exmp.
:p.:hp7.Description:ehp7.
:p.Affiche une image copi&ea.e par GetImage (CopyPut, XorPut, OrPut, AndPut, NotPut).
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sous OS2-Zero, l'unit&ea. Graph n'est pas utilisable &colon. le programme se compile, mais InitGraph s'arr&ec.te au chargement (&laquo. SYS1804 &colon. la fonction LoadCursorA de DOSCALLS.DLL n'est pas disponible &raquo.), car le runtime de Graph repose sur des fonctions graphiques de Windows qu'OS2-Zero ne fournit pas. Pour dessiner, &ea.crivez un programme Presentation Manager et utilisez GPI (GpiLine, GpiBox, GpiCharStringAt...) &colon. voir :link reftype=hd refid=A_PROGRAMME_PRESENTATION_MANAGER.Programme Presentation Manager minimal:elink..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_GETIMAGE.GetImage:elink., :link reftype=hd refid=U_GRAPH.Graph:elink..
:h3 res=1346 id=R_PUTPIXEL.PutPixel
:i1.PutPixel
:p.:hp2.PutPixel:ehp2. (proc&ea.dure de l'unit&ea. Graph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure PutPixel(X, Y &colon. Integer; Couleur &colon. Word);
:exmp.
:p.:hp7.Description:ehp7.
:p.Allume le point (X, Y) dans la couleur donn&ea.e.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sous OS2-Zero, l'unit&ea. Graph n'est pas utilisable &colon. le programme se compile, mais InitGraph s'arr&ec.te au chargement (&laquo. SYS1804 &colon. la fonction LoadCursorA de DOSCALLS.DLL n'est pas disponible &raquo.), car le runtime de Graph repose sur des fonctions graphiques de Windows qu'OS2-Zero ne fournit pas. Pour dessiner, &ea.crivez un programme Presentation Manager et utilisez GPI (GpiLine, GpiBox, GpiCharStringAt...) &colon. voir :link reftype=hd refid=A_PROGRAMME_PRESENTATION_MANAGER.Programme Presentation Manager minimal:elink..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_GETPIXEL.GetPixel:elink., :link reftype=hd refid=U_GRAPH.Graph:elink..
:h3 res=1347 id=R_RECTANGLE.Rectangle
:i1.Rectangle
:p.:hp2.Rectangle:ehp2. (proc&ea.dure de l'unit&ea. Graph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure Rectangle(X1, Y1, X2, Y2 &colon. Integer);
:exmp.
:p.:hp7.Description:ehp7.
:p.Trace le contour d'un rectangle.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sous OS2-Zero, l'unit&ea. Graph n'est pas utilisable &colon. le programme se compile, mais InitGraph s'arr&ec.te au chargement (&laquo. SYS1804 &colon. la fonction LoadCursorA de DOSCALLS.DLL n'est pas disponible &raquo.), car le runtime de Graph repose sur des fonctions graphiques de Windows qu'OS2-Zero ne fournit pas. Pour dessiner, &ea.crivez un programme Presentation Manager et utilisez GPI (GpiLine, GpiBox, GpiCharStringAt...) &colon. voir :link reftype=hd refid=A_PROGRAMME_PRESENTATION_MANAGER.Programme Presentation Manager minimal:elink..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_BAR.Bar:elink., :link reftype=hd refid=R_BAR3D.Bar3D:elink., :link reftype=hd refid=U_GRAPH.Graph:elink..
:h3 res=1348 id=R_REGISTERBGIDRIVER.RegisterBGIDriver
:i1.RegisterBGIDriver
:p.:hp2.RegisterBGIDriver:ehp2. (fonction de l'unit&ea. Graph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function RegisterBGIDriver(Pilote &colon. Pointer) &colon. Integer;
:exmp.
:p.:hp7.Description:ehp7.
:p.Enregistre un pilote li&ea. au programme.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sous OS2-Zero, l'unit&ea. Graph n'est pas utilisable &colon. le programme se compile, mais InitGraph s'arr&ec.te au chargement (&laquo. SYS1804 &colon. la fonction LoadCursorA de DOSCALLS.DLL n'est pas disponible &raquo.), car le runtime de Graph repose sur des fonctions graphiques de Windows qu'OS2-Zero ne fournit pas. Pour dessiner, &ea.crivez un programme Presentation Manager et utilisez GPI (GpiLine, GpiBox, GpiCharStringAt...) &colon. voir :link reftype=hd refid=A_PROGRAMME_PRESENTATION_MANAGER.Programme Presentation Manager minimal:elink..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_INSTALLUSERDRIVER.InstallUserDriver:elink., :link reftype=hd refid=U_GRAPH.Graph:elink..
:h3 res=1349 id=R_REGISTERBGIFONT.RegisterBGIFont
:i1.RegisterBGIFont
:p.:hp2.RegisterBGIFont:ehp2. (fonction de l'unit&ea. Graph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function RegisterBGIFont(Police &colon. Pointer) &colon. Integer;
:exmp.
:p.:hp7.Description:ehp7.
:p.Enregistre une police li&ea.e au programme.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sous OS2-Zero, l'unit&ea. Graph n'est pas utilisable &colon. le programme se compile, mais InitGraph s'arr&ec.te au chargement (&laquo. SYS1804 &colon. la fonction LoadCursorA de DOSCALLS.DLL n'est pas disponible &raquo.), car le runtime de Graph repose sur des fonctions graphiques de Windows qu'OS2-Zero ne fournit pas. Pour dessiner, &ea.crivez un programme Presentation Manager et utilisez GPI (GpiLine, GpiBox, GpiCharStringAt...) &colon. voir :link reftype=hd refid=A_PROGRAMME_PRESENTATION_MANAGER.Programme Presentation Manager minimal:elink..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_INSTALLUSERFONT.InstallUserFont:elink., :link reftype=hd refid=U_GRAPH.Graph:elink..
:h3 res=1350 id=R_RESTORECRTMODE.RestoreCrtMode
:i1.RestoreCrtMode
:p.:hp2.RestoreCrtMode:ehp2. (proc&ea.dure de l'unit&ea. Graph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure RestoreCrtMode;
:exmp.
:p.:hp7.Description:ehp7.
:p.Revient provisoirement au mode texte.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sous OS2-Zero, l'unit&ea. Graph n'est pas utilisable &colon. le programme se compile, mais InitGraph s'arr&ec.te au chargement (&laquo. SYS1804 &colon. la fonction LoadCursorA de DOSCALLS.DLL n'est pas disponible &raquo.), car le runtime de Graph repose sur des fonctions graphiques de Windows qu'OS2-Zero ne fournit pas. Pour dessiner, &ea.crivez un programme Presentation Manager et utilisez GPI (GpiLine, GpiBox, GpiCharStringAt...) &colon. voir :link reftype=hd refid=A_PROGRAMME_PRESENTATION_MANAGER.Programme Presentation Manager minimal:elink..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_SETGRAPHMODE.SetGraphMode:elink., :link reftype=hd refid=U_GRAPH.Graph:elink..
:h3 res=1351 id=R_SECTOR.Sector
:i1.Sector
:p.:hp2.Sector:ehp2. (proc&ea.dure de l'unit&ea. Graph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure Sector(X, Y &colon. Integer; AngleDebut, AngleFin, RayonX, RayonY &colon. Word);
:exmp.
:p.:hp7.Description:ehp7.
:p.Trace un secteur d'ellipse plein.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sous OS2-Zero, l'unit&ea. Graph n'est pas utilisable &colon. le programme se compile, mais InitGraph s'arr&ec.te au chargement (&laquo. SYS1804 &colon. la fonction LoadCursorA de DOSCALLS.DLL n'est pas disponible &raquo.), car le runtime de Graph repose sur des fonctions graphiques de Windows qu'OS2-Zero ne fournit pas. Pour dessiner, &ea.crivez un programme Presentation Manager et utilisez GPI (GpiLine, GpiBox, GpiCharStringAt...) &colon. voir :link reftype=hd refid=A_PROGRAMME_PRESENTATION_MANAGER.Programme Presentation Manager minimal:elink..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_PIESLICE.PieSlice:elink., :link reftype=hd refid=U_GRAPH.Graph:elink..
:h3 res=1352 id=R_SETACTIVEPAGE.SetActivePage
:i1.SetActivePage
:p.:hp2.SetActivePage:ehp2. (proc&ea.dure de l'unit&ea. Graph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure SetActivePage(Page &colon. Word);
:exmp.
:p.:hp7.Description:ehp7.
:p.Choisit la page graphique o&ug. l'on dessine.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sous OS2-Zero, l'unit&ea. Graph n'est pas utilisable &colon. le programme se compile, mais InitGraph s'arr&ec.te au chargement (&laquo. SYS1804 &colon. la fonction LoadCursorA de DOSCALLS.DLL n'est pas disponible &raquo.), car le runtime de Graph repose sur des fonctions graphiques de Windows qu'OS2-Zero ne fournit pas. Pour dessiner, &ea.crivez un programme Presentation Manager et utilisez GPI (GpiLine, GpiBox, GpiCharStringAt...) &colon. voir :link reftype=hd refid=A_PROGRAMME_PRESENTATION_MANAGER.Programme Presentation Manager minimal:elink..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_SETVISUALPAGE.SetVisualPage:elink., :link reftype=hd refid=U_GRAPH.Graph:elink..
:h3 res=1353 id=R_SETALLPALETTE.SetAllPalette
:i1.SetAllPalette
:p.:hp2.SetAllPalette:ehp2. (proc&ea.dure de l'unit&ea. Graph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure SetAllPalette(Var Palette);
:exmp.
:p.:hp7.Description:ehp7.
:p.Change toute la palette.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sous OS2-Zero, l'unit&ea. Graph n'est pas utilisable &colon. le programme se compile, mais InitGraph s'arr&ec.te au chargement (&laquo. SYS1804 &colon. la fonction LoadCursorA de DOSCALLS.DLL n'est pas disponible &raquo.), car le runtime de Graph repose sur des fonctions graphiques de Windows qu'OS2-Zero ne fournit pas. Pour dessiner, &ea.crivez un programme Presentation Manager et utilisez GPI (GpiLine, GpiBox, GpiCharStringAt...) &colon. voir :link reftype=hd refid=A_PROGRAMME_PRESENTATION_MANAGER.Programme Presentation Manager minimal:elink..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_SETPALETTE.SetPalette:elink., :link reftype=hd refid=U_GRAPH.Graph:elink..
:h3 res=1354 id=R_SETASPECTRATIO.SetAspectRatio
:i1.SetAspectRatio
:p.:hp2.SetAspectRatio:ehp2. (proc&ea.dure de l'unit&ea. Graph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure SetAspectRatio(XAsp, YAsp &colon. Word);
:exmp.
:p.:hp7.Description:ehp7.
:p.Change le rapport d'aspect utilis&ea. pour les cercles.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sous OS2-Zero, l'unit&ea. Graph n'est pas utilisable &colon. le programme se compile, mais InitGraph s'arr&ec.te au chargement (&laquo. SYS1804 &colon. la fonction LoadCursorA de DOSCALLS.DLL n'est pas disponible &raquo.), car le runtime de Graph repose sur des fonctions graphiques de Windows qu'OS2-Zero ne fournit pas. Pour dessiner, &ea.crivez un programme Presentation Manager et utilisez GPI (GpiLine, GpiBox, GpiCharStringAt...) &colon. voir :link reftype=hd refid=A_PROGRAMME_PRESENTATION_MANAGER.Programme Presentation Manager minimal:elink..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_GETASPECTRATIO.GetAspectRatio:elink., :link reftype=hd refid=U_GRAPH.Graph:elink..
:h3 res=1355 id=R_SETBKCOLOR.SetBkColor
:i1.SetBkColor
:p.:hp2.SetBkColor:ehp2. (proc&ea.dure de l'unit&ea. Graph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure SetBkColor(Couleur &colon. Word);
:exmp.
:p.:hp7.Description:ehp7.
:p.Choisit la couleur du fond.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sous OS2-Zero, l'unit&ea. Graph n'est pas utilisable &colon. le programme se compile, mais InitGraph s'arr&ec.te au chargement (&laquo. SYS1804 &colon. la fonction LoadCursorA de DOSCALLS.DLL n'est pas disponible &raquo.), car le runtime de Graph repose sur des fonctions graphiques de Windows qu'OS2-Zero ne fournit pas. Pour dessiner, &ea.crivez un programme Presentation Manager et utilisez GPI (GpiLine, GpiBox, GpiCharStringAt...) &colon. voir :link reftype=hd refid=A_PROGRAMME_PRESENTATION_MANAGER.Programme Presentation Manager minimal:elink..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_GETBKCOLOR.GetBkColor:elink., :link reftype=hd refid=U_GRAPH.Graph:elink..
:h3 res=1356 id=R_SETCOLOR.SetColor
:i1.SetColor
:p.:hp2.SetColor:ehp2. (proc&ea.dure de l'unit&ea. Graph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure SetColor(Couleur &colon. Word);
:exmp.
:p.:hp7.Description:ehp7.
:p.Choisit la couleur du trait.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sous OS2-Zero, l'unit&ea. Graph n'est pas utilisable &colon. le programme se compile, mais InitGraph s'arr&ec.te au chargement (&laquo. SYS1804 &colon. la fonction LoadCursorA de DOSCALLS.DLL n'est pas disponible &raquo.), car le runtime de Graph repose sur des fonctions graphiques de Windows qu'OS2-Zero ne fournit pas. Pour dessiner, &ea.crivez un programme Presentation Manager et utilisez GPI (GpiLine, GpiBox, GpiCharStringAt...) &colon. voir :link reftype=hd refid=A_PROGRAMME_PRESENTATION_MANAGER.Programme Presentation Manager minimal:elink..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_GETCOLOR.GetColor:elink., :link reftype=hd refid=R_SETBKCOLOR.SetBkColor:elink., :link reftype=hd refid=U_GRAPH.Graph:elink..
:h3 res=1357 id=R_SETFILLPATTERN.SetFillPattern
:i1.SetFillPattern
:p.:hp2.SetFillPattern:ehp2. (proc&ea.dure de l'unit&ea. Graph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure SetFillPattern(Motif &colon. FillPatternType; Couleur &colon. Word);
:exmp.
:p.:hp7.Description:ehp7.
:p.D&ea.finit un motif de remplissage de 8 x 8 points.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sous OS2-Zero, l'unit&ea. Graph n'est pas utilisable &colon. le programme se compile, mais InitGraph s'arr&ec.te au chargement (&laquo. SYS1804 &colon. la fonction LoadCursorA de DOSCALLS.DLL n'est pas disponible &raquo.), car le runtime de Graph repose sur des fonctions graphiques de Windows qu'OS2-Zero ne fournit pas. Pour dessiner, &ea.crivez un programme Presentation Manager et utilisez GPI (GpiLine, GpiBox, GpiCharStringAt...) &colon. voir :link reftype=hd refid=A_PROGRAMME_PRESENTATION_MANAGER.Programme Presentation Manager minimal:elink..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_SETFILLSTYLE.SetFillStyle:elink., :link reftype=hd refid=U_GRAPH.Graph:elink..
:h3 res=1358 id=R_SETFILLSTYLE.SetFillStyle
:i1.SetFillStyle
:p.:hp2.SetFillStyle:ehp2. (proc&ea.dure de l'unit&ea. Graph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure SetFillStyle(Motif &colon. Word; Couleur &colon. Word);
:exmp.
:p.:hp7.Description:ehp7.
:p.Choisit le motif (SolidFill, HatchFill...) et la couleur de remplissage.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sous OS2-Zero, l'unit&ea. Graph n'est pas utilisable &colon. le programme se compile, mais InitGraph s'arr&ec.te au chargement (&laquo. SYS1804 &colon. la fonction LoadCursorA de DOSCALLS.DLL n'est pas disponible &raquo.), car le runtime de Graph repose sur des fonctions graphiques de Windows qu'OS2-Zero ne fournit pas. Pour dessiner, &ea.crivez un programme Presentation Manager et utilisez GPI (GpiLine, GpiBox, GpiCharStringAt...) &colon. voir :link reftype=hd refid=A_PROGRAMME_PRESENTATION_MANAGER.Programme Presentation Manager minimal:elink..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_SETFILLPATTERN.SetFillPattern:elink., :link reftype=hd refid=R_BAR.Bar:elink., :link reftype=hd refid=U_GRAPH.Graph:elink..
:h3 res=1359 id=R_SETGRAPHBUFSIZE.SetGraphBufSize
:i1.SetGraphBufSize
:p.:hp2.SetGraphBufSize:ehp2. (proc&ea.dure de l'unit&ea. Graph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure SetGraphBufSize(Taille &colon. Word);
:exmp.
:p.:hp7.Description:ehp7.
:p.Fixe la taille du tampon de FloodFill.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sous OS2-Zero, l'unit&ea. Graph n'est pas utilisable &colon. le programme se compile, mais InitGraph s'arr&ec.te au chargement (&laquo. SYS1804 &colon. la fonction LoadCursorA de DOSCALLS.DLL n'est pas disponible &raquo.), car le runtime de Graph repose sur des fonctions graphiques de Windows qu'OS2-Zero ne fournit pas. Pour dessiner, &ea.crivez un programme Presentation Manager et utilisez GPI (GpiLine, GpiBox, GpiCharStringAt...) &colon. voir :link reftype=hd refid=A_PROGRAMME_PRESENTATION_MANAGER.Programme Presentation Manager minimal:elink..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_FLOODFILL.FloodFill:elink., :link reftype=hd refid=U_GRAPH.Graph:elink..
:h3 res=1360 id=R_SETGRAPHMODE.SetGraphMode
:i1.SetGraphMode
:p.:hp2.SetGraphMode:ehp2. (proc&ea.dure de l'unit&ea. Graph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure SetGraphMode(Mode &colon. Integer);
:exmp.
:p.:hp7.Description:ehp7.
:p.Passe dans un autre mode graphique du m&ec.me pilote.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sous OS2-Zero, l'unit&ea. Graph n'est pas utilisable &colon. le programme se compile, mais InitGraph s'arr&ec.te au chargement (&laquo. SYS1804 &colon. la fonction LoadCursorA de DOSCALLS.DLL n'est pas disponible &raquo.), car le runtime de Graph repose sur des fonctions graphiques de Windows qu'OS2-Zero ne fournit pas. Pour dessiner, &ea.crivez un programme Presentation Manager et utilisez GPI (GpiLine, GpiBox, GpiCharStringAt...) &colon. voir :link reftype=hd refid=A_PROGRAMME_PRESENTATION_MANAGER.Programme Presentation Manager minimal:elink..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_GETGRAPHMODE.GetGraphMode:elink., :link reftype=hd refid=R_RESTORECRTMODE.RestoreCrtMode:elink., :link reftype=hd refid=U_GRAPH.Graph:elink..
:h3 res=1361 id=R_SETLINESTYLE.SetLineStyle
:i1.SetLineStyle
:p.:hp2.SetLineStyle:ehp2. (proc&ea.dure de l'unit&ea. Graph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure SetLineStyle(Style, Motif, Epaisseur &colon. Word);
:exmp.
:p.:hp7.Description:ehp7.
:p.Choisit le style du trait (SolidLn, DottedLn...) et son &ea.paisseur (NormWidth, ThickWidth).
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sous OS2-Zero, l'unit&ea. Graph n'est pas utilisable &colon. le programme se compile, mais InitGraph s'arr&ec.te au chargement (&laquo. SYS1804 &colon. la fonction LoadCursorA de DOSCALLS.DLL n'est pas disponible &raquo.), car le runtime de Graph repose sur des fonctions graphiques de Windows qu'OS2-Zero ne fournit pas. Pour dessiner, &ea.crivez un programme Presentation Manager et utilisez GPI (GpiLine, GpiBox, GpiCharStringAt...) &colon. voir :link reftype=hd refid=A_PROGRAMME_PRESENTATION_MANAGER.Programme Presentation Manager minimal:elink..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_GETLINESETTINGS.GetLineSettings:elink., :link reftype=hd refid=U_GRAPH.Graph:elink..
:h3 res=1362 id=R_SETPALETTE.SetPalette
:i1.SetPalette
:p.:hp2.SetPalette:ehp2. (proc&ea.dure de l'unit&ea. Graph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure SetPalette(N &colon. Word; Couleur &colon. ShortInt);
:exmp.
:p.:hp7.Description:ehp7.
:p.Change une entr&ea.e de la palette.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sous OS2-Zero, l'unit&ea. Graph n'est pas utilisable &colon. le programme se compile, mais InitGraph s'arr&ec.te au chargement (&laquo. SYS1804 &colon. la fonction LoadCursorA de DOSCALLS.DLL n'est pas disponible &raquo.), car le runtime de Graph repose sur des fonctions graphiques de Windows qu'OS2-Zero ne fournit pas. Pour dessiner, &ea.crivez un programme Presentation Manager et utilisez GPI (GpiLine, GpiBox, GpiCharStringAt...) &colon. voir :link reftype=hd refid=A_PROGRAMME_PRESENTATION_MANAGER.Programme Presentation Manager minimal:elink..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_SETALLPALETTE.SetAllPalette:elink., :link reftype=hd refid=R_SETRGBPALETTE.SetRGBPalette:elink., :link reftype=hd refid=R_GETPALETTE.GetPalette:elink., :link reftype=hd refid=U_GRAPH.Graph:elink..
:h3 res=1363 id=R_SETRGBPALETTE.SetRGBPalette
:i1.SetRGBPalette
:p.:hp2.SetRGBPalette:ehp2. (proc&ea.dure de l'unit&ea. Graph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure SetRGBPalette(N, R, V, B &colon. Integer);
:exmp.
:p.:hp7.Description:ehp7.
:p.Change une couleur de la palette VGA en rouge, vert, bleu.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sous OS2-Zero, l'unit&ea. Graph n'est pas utilisable &colon. le programme se compile, mais InitGraph s'arr&ec.te au chargement (&laquo. SYS1804 &colon. la fonction LoadCursorA de DOSCALLS.DLL n'est pas disponible &raquo.), car le runtime de Graph repose sur des fonctions graphiques de Windows qu'OS2-Zero ne fournit pas. Pour dessiner, &ea.crivez un programme Presentation Manager et utilisez GPI (GpiLine, GpiBox, GpiCharStringAt...) &colon. voir :link reftype=hd refid=A_PROGRAMME_PRESENTATION_MANAGER.Programme Presentation Manager minimal:elink..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_SETPALETTE.SetPalette:elink., :link reftype=hd refid=U_GRAPH.Graph:elink..
:h3 res=1364 id=R_SETTEXTJUSTIFY.SetTextJustify
:i1.SetTextJustify
:p.:hp2.SetTextJustify:ehp2. (proc&ea.dure de l'unit&ea. Graph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure SetTextJustify(Horiz, Vert &colon. Word);
:exmp.
:p.:hp7.Description:ehp7.
:p.Choisit le cadrage du texte (LeftText, CenterText, RightText ; BottomText, TopText).
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sous OS2-Zero, l'unit&ea. Graph n'est pas utilisable &colon. le programme se compile, mais InitGraph s'arr&ec.te au chargement (&laquo. SYS1804 &colon. la fonction LoadCursorA de DOSCALLS.DLL n'est pas disponible &raquo.), car le runtime de Graph repose sur des fonctions graphiques de Windows qu'OS2-Zero ne fournit pas. Pour dessiner, &ea.crivez un programme Presentation Manager et utilisez GPI (GpiLine, GpiBox, GpiCharStringAt...) &colon. voir :link reftype=hd refid=A_PROGRAMME_PRESENTATION_MANAGER.Programme Presentation Manager minimal:elink..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_OUTTEXTXY.OutTextXY:elink., :link reftype=hd refid=U_GRAPH.Graph:elink..
:h3 res=1365 id=R_SETTEXTSTYLE.SetTextStyle
:i1.SetTextStyle
:p.:hp2.SetTextStyle:ehp2. (proc&ea.dure de l'unit&ea. Graph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure SetTextStyle(Police, Direction &colon. Word; Taille &colon. Word);
:exmp.
:p.:hp7.Description:ehp7.
:p.Choisit la police (DefaultFont, TriplexFont...), la direction et la taille du texte.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sous OS2-Zero, l'unit&ea. Graph n'est pas utilisable &colon. le programme se compile, mais InitGraph s'arr&ec.te au chargement (&laquo. SYS1804 &colon. la fonction LoadCursorA de DOSCALLS.DLL n'est pas disponible &raquo.), car le runtime de Graph repose sur des fonctions graphiques de Windows qu'OS2-Zero ne fournit pas. Pour dessiner, &ea.crivez un programme Presentation Manager et utilisez GPI (GpiLine, GpiBox, GpiCharStringAt...) &colon. voir :link reftype=hd refid=A_PROGRAMME_PRESENTATION_MANAGER.Programme Presentation Manager minimal:elink..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_OUTTEXT.OutText:elink., :link reftype=hd refid=R_GETTEXTSETTINGS.GetTextSettings:elink., :link reftype=hd refid=U_GRAPH.Graph:elink..
:h3 res=1366 id=R_SETUSERCHARSIZE.SetUserCharSize
:i1.SetUserCharSize
:p.:hp2.SetUserCharSize:ehp2. (proc&ea.dure de l'unit&ea. Graph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure SetUserCharSize(MultX, DivX, MultY, DivY &colon. Word);
:exmp.
:p.:hp7.Description:ehp7.
:p.Fixe l'&ea.chelle des polices vectorielles.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sous OS2-Zero, l'unit&ea. Graph n'est pas utilisable &colon. le programme se compile, mais InitGraph s'arr&ec.te au chargement (&laquo. SYS1804 &colon. la fonction LoadCursorA de DOSCALLS.DLL n'est pas disponible &raquo.), car le runtime de Graph repose sur des fonctions graphiques de Windows qu'OS2-Zero ne fournit pas. Pour dessiner, &ea.crivez un programme Presentation Manager et utilisez GPI (GpiLine, GpiBox, GpiCharStringAt...) &colon. voir :link reftype=hd refid=A_PROGRAMME_PRESENTATION_MANAGER.Programme Presentation Manager minimal:elink..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_SETTEXTSTYLE.SetTextStyle:elink., :link reftype=hd refid=U_GRAPH.Graph:elink..
:h3 res=1367 id=R_SETVIEWPORT.SetViewPort
:i1.SetViewPort
:p.:hp2.SetViewPort:ehp2. (proc&ea.dure de l'unit&ea. Graph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure SetViewPort(X1, Y1, X2, Y2 &colon. Integer; Decoupe &colon. Boolean);
:exmp.
:p.:hp7.Description:ehp7.
:p.D&ea.finit la fen&ec.tre graphique (cl&oc.ture) ; les coordonn&ea.es deviennent relatives &ag. son coin.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sous OS2-Zero, l'unit&ea. Graph n'est pas utilisable &colon. le programme se compile, mais InitGraph s'arr&ec.te au chargement (&laquo. SYS1804 &colon. la fonction LoadCursorA de DOSCALLS.DLL n'est pas disponible &raquo.), car le runtime de Graph repose sur des fonctions graphiques de Windows qu'OS2-Zero ne fournit pas. Pour dessiner, &ea.crivez un programme Presentation Manager et utilisez GPI (GpiLine, GpiBox, GpiCharStringAt...) &colon. voir :link reftype=hd refid=A_PROGRAMME_PRESENTATION_MANAGER.Programme Presentation Manager minimal:elink..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_GETVIEWSETTINGS.GetViewSettings:elink., :link reftype=hd refid=R_CLEARVIEWPORT.ClearViewPort:elink., :link reftype=hd refid=U_GRAPH.Graph:elink..
:h3 res=1368 id=R_SETVISUALPAGE.SetVisualPage
:i1.SetVisualPage
:p.:hp2.SetVisualPage:ehp2. (proc&ea.dure de l'unit&ea. Graph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure SetVisualPage(Page &colon. Word);
:exmp.
:p.:hp7.Description:ehp7.
:p.Choisit la page graphique affich&ea.e.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sous OS2-Zero, l'unit&ea. Graph n'est pas utilisable &colon. le programme se compile, mais InitGraph s'arr&ec.te au chargement (&laquo. SYS1804 &colon. la fonction LoadCursorA de DOSCALLS.DLL n'est pas disponible &raquo.), car le runtime de Graph repose sur des fonctions graphiques de Windows qu'OS2-Zero ne fournit pas. Pour dessiner, &ea.crivez un programme Presentation Manager et utilisez GPI (GpiLine, GpiBox, GpiCharStringAt...) &colon. voir :link reftype=hd refid=A_PROGRAMME_PRESENTATION_MANAGER.Programme Presentation Manager minimal:elink..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_SETACTIVEPAGE.SetActivePage:elink., :link reftype=hd refid=U_GRAPH.Graph:elink..
:h3 res=1369 id=R_SETWRITEMODE.SetWriteMode
:i1.SetWriteMode
:p.:hp2.SetWriteMode:ehp2. (proc&ea.dure de l'unit&ea. Graph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure SetWriteMode(Mode &colon. Integer);
:exmp.
:p.:hp7.Description:ehp7.
:p.Choisit le mode d'&ea.criture des traits (CopyPut ou XorPut).
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sous OS2-Zero, l'unit&ea. Graph n'est pas utilisable &colon. le programme se compile, mais InitGraph s'arr&ec.te au chargement (&laquo. SYS1804 &colon. la fonction LoadCursorA de DOSCALLS.DLL n'est pas disponible &raquo.), car le runtime de Graph repose sur des fonctions graphiques de Windows qu'OS2-Zero ne fournit pas. Pour dessiner, &ea.crivez un programme Presentation Manager et utilisez GPI (GpiLine, GpiBox, GpiCharStringAt...) &colon. voir :link reftype=hd refid=A_PROGRAMME_PRESENTATION_MANAGER.Programme Presentation Manager minimal:elink..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_SETLINESTYLE.SetLineStyle:elink., :link reftype=hd refid=U_GRAPH.Graph:elink..
:h3 res=1370 id=R_TEXTHEIGHT.TextHeight
:i1.TextHeight
:p.:hp2.TextHeight:ehp2. (fonction de l'unit&ea. Graph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function TextHeight(S &colon. String) &colon. Word;
:exmp.
:p.:hp7.Description:ehp7.
:p.Rend la hauteur en points du texte S.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sous OS2-Zero, l'unit&ea. Graph n'est pas utilisable &colon. le programme se compile, mais InitGraph s'arr&ec.te au chargement (&laquo. SYS1804 &colon. la fonction LoadCursorA de DOSCALLS.DLL n'est pas disponible &raquo.), car le runtime de Graph repose sur des fonctions graphiques de Windows qu'OS2-Zero ne fournit pas. Pour dessiner, &ea.crivez un programme Presentation Manager et utilisez GPI (GpiLine, GpiBox, GpiCharStringAt...) &colon. voir :link reftype=hd refid=A_PROGRAMME_PRESENTATION_MANAGER.Programme Presentation Manager minimal:elink..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_TEXTWIDTH.TextWidth:elink., :link reftype=hd refid=U_GRAPH.Graph:elink..
:h3 res=1371 id=R_TEXTWIDTH.TextWidth
:i1.TextWidth
:p.:hp2.TextWidth:ehp2. (fonction de l'unit&ea. Graph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function TextWidth(S &colon. String) &colon. Word;
:exmp.
:p.:hp7.Description:ehp7.
:p.Rend la largeur en points du texte S.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Sous OS2-Zero, l'unit&ea. Graph n'est pas utilisable &colon. le programme se compile, mais InitGraph s'arr&ec.te au chargement (&laquo. SYS1804 &colon. la fonction LoadCursorA de DOSCALLS.DLL n'est pas disponible &raquo.), car le runtime de Graph repose sur des fonctions graphiques de Windows qu'OS2-Zero ne fournit pas. Pour dessiner, &ea.crivez un programme Presentation Manager et utilisez GPI (GpiLine, GpiBox, GpiCharStringAt...) &colon. voir :link reftype=hd refid=A_PROGRAMME_PRESENTATION_MANAGER.Programme Presentation Manager minimal:elink..
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_TEXTHEIGHT.TextHeight:elink., :link reftype=hd refid=U_GRAPH.Graph:elink..
:h2 res=1372 id=U_GRAPH3.Unit&ea. Graph3
:i1.Graph3
:i1.Unit&ea. Graph3
:p.L'unit&ea. :hp2.Graph3:ehp2. reprend le graphisme CGA de Turbo Pascal 3. Comme :link reftype=hd refid=U_GRAPH.Graph:elink., elle n'est pas utilisable sous OS2-Zero.
:p.:hp7.Proc&ea.dures et fonctions (10):ehp7.
:p.:link reftype=hd refid=R_COLORTABLE.ColorTable:elink., :link reftype=hd refid=R_DRAW.Draw:elink., :link reftype=hd refid=R_GRAPHBACKGROUND.GraphBackground:elink., :link reftype=hd refid=R_GRAPHCOLORMODE.GraphColorMode:elink., :link reftype=hd refid=R_GRAPHMODE.GraphMode:elink., :link reftype=hd refid=R_GRAPHWINDOW.GraphWindow:elink., :link reftype=hd refid=R_HIRES.HiRes:elink., :link reftype=hd refid=R_HIRESCOLOR.HiResColor:elink., :link reftype=hd refid=R_PALETTE.Palette:elink., :link reftype=hd refid=R_PLOT.Plot:elink..
:h3 res=1373 id=R_COLORTABLE.ColorTable
:i1.ColorTable
:p.:hp2.ColorTable:ehp2. (proc&ea.dure de l'unit&ea. Graph3)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure ColorTable(C1, C2, C3, C4 &colon. Integer);
:exmp.
:p.:hp7.Description:ehp7.
:p.D&ea.finit la table de traduction des couleurs.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. de compatibilit&ea. Turbo Pascal 3 (graphisme CGA). Comme l'unit&ea. Graph, elle n'est pas utilisable sous OS2-Zero &colon. un programme -COS2 qui ouvre le mode graphique s'arr&ec.te (SYS1804). Dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_GRAPH3.Graph3:elink..
:h3 res=1374 id=R_DRAW.Draw
:i1.Draw
:p.:hp2.Draw:ehp2. (proc&ea.dure de l'unit&ea. Graph3)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure Draw(X1, Y1, X2, Y2, Couleur &colon. Integer);
:exmp.
:p.:hp7.Description:ehp7.
:p.Trace un segment.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. de compatibilit&ea. Turbo Pascal 3 (graphisme CGA). Comme l'unit&ea. Graph, elle n'est pas utilisable sous OS2-Zero &colon. un programme -COS2 qui ouvre le mode graphique s'arr&ec.te (SYS1804). Dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_GRAPH3.Graph3:elink..
:h3 res=1375 id=R_GRAPHBACKGROUND.GraphBackground
:i1.GraphBackground
:p.:hp2.GraphBackground:ehp2. (proc&ea.dure de l'unit&ea. Graph3)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure GraphBackground(Couleur &colon. Integer);
:exmp.
:p.:hp7.Description:ehp7.
:p.Choisit la couleur du fond.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. de compatibilit&ea. Turbo Pascal 3 (graphisme CGA). Comme l'unit&ea. Graph, elle n'est pas utilisable sous OS2-Zero &colon. un programme -COS2 qui ouvre le mode graphique s'arr&ec.te (SYS1804). Dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_GRAPH3.Graph3:elink..
:h3 res=1376 id=R_GRAPHCOLORMODE.GraphColorMode
:i1.GraphColorMode
:p.:hp2.GraphColorMode:ehp2. (proc&ea.dure de l'unit&ea. Graph3)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure GraphColorMode;
:exmp.
:p.:hp7.Description:ehp7.
:p.Passe en mode graphique CGA 320 x 200, 4 couleurs.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. de compatibilit&ea. Turbo Pascal 3 (graphisme CGA). Comme l'unit&ea. Graph, elle n'est pas utilisable sous OS2-Zero &colon. un programme -COS2 qui ouvre le mode graphique s'arr&ec.te (SYS1804). Dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_GRAPH3.Graph3:elink..
:h3 res=1377 id=R_GRAPHMODE.GraphMode
:i1.GraphMode
:p.:hp2.GraphMode:ehp2. (proc&ea.dure de l'unit&ea. Graph3)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure GraphMode;
:exmp.
:p.:hp7.Description:ehp7.
:p.Passe en mode graphique CGA 320 x 200 monochrome.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. de compatibilit&ea. Turbo Pascal 3 (graphisme CGA). Comme l'unit&ea. Graph, elle n'est pas utilisable sous OS2-Zero &colon. un programme -COS2 qui ouvre le mode graphique s'arr&ec.te (SYS1804). Dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_GRAPH3.Graph3:elink..
:h3 res=1378 id=R_GRAPHWINDOW.GraphWindow
:i1.GraphWindow
:p.:hp2.GraphWindow:ehp2. (proc&ea.dure de l'unit&ea. Graph3)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure GraphWindow(X1, Y1, X2, Y2 &colon. Integer);
:exmp.
:p.:hp7.Description:ehp7.
:p.D&ea.finit la fen&ec.tre graphique.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. de compatibilit&ea. Turbo Pascal 3 (graphisme CGA). Comme l'unit&ea. Graph, elle n'est pas utilisable sous OS2-Zero &colon. un programme -COS2 qui ouvre le mode graphique s'arr&ec.te (SYS1804). Dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_GRAPH3.Graph3:elink..
:h3 res=1379 id=R_HIRES.HiRes
:i1.HiRes
:p.:hp2.HiRes:ehp2. (proc&ea.dure de l'unit&ea. Graph3)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure HiRes;
:exmp.
:p.:hp7.Description:ehp7.
:p.Passe en mode graphique CGA 640 x 200, 2 couleurs.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. de compatibilit&ea. Turbo Pascal 3 (graphisme CGA). Comme l'unit&ea. Graph, elle n'est pas utilisable sous OS2-Zero &colon. un programme -COS2 qui ouvre le mode graphique s'arr&ec.te (SYS1804). Dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_GRAPH3.Graph3:elink..
:h3 res=1380 id=R_HIRESCOLOR.HiResColor
:i1.HiResColor
:p.:hp2.HiResColor:ehp2. (proc&ea.dure de l'unit&ea. Graph3)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure HiResColor(Couleur &colon. Integer);
:exmp.
:p.:hp7.Description:ehp7.
:p.Choisit la couleur des points en haute r&ea.solution.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. de compatibilit&ea. Turbo Pascal 3 (graphisme CGA). Comme l'unit&ea. Graph, elle n'est pas utilisable sous OS2-Zero &colon. un programme -COS2 qui ouvre le mode graphique s'arr&ec.te (SYS1804). Dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_GRAPH3.Graph3:elink..
:h3 res=1381 id=R_PALETTE.Palette
:i1.Palette
:p.:hp2.Palette:ehp2. (proc&ea.dure de l'unit&ea. Graph3)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure Palette(N &colon. Integer);
:exmp.
:p.:hp7.Description:ehp7.
:p.Choisit une des palettes CGA (0 &ag. 3).
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. de compatibilit&ea. Turbo Pascal 3 (graphisme CGA). Comme l'unit&ea. Graph, elle n'est pas utilisable sous OS2-Zero &colon. un programme -COS2 qui ouvre le mode graphique s'arr&ec.te (SYS1804). Dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_GRAPH3.Graph3:elink..
:h3 res=1382 id=R_PLOT.Plot
:i1.Plot
:p.:hp2.Plot:ehp2. (proc&ea.dure de l'unit&ea. Graph3)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Procedure Plot(X, Y, Couleur &colon. Integer);
:exmp.
:p.:hp7.Description:ehp7.
:p.Allume un point.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. de compatibilit&ea. Turbo Pascal 3 (graphisme CGA). Comme l'unit&ea. Graph, elle n'est pas utilisable sous OS2-Zero &colon. un programme -COS2 qui ouvre le mode graphique s'arr&ec.te (SYS1804). Dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_GRAPH3.Graph3:elink..
:h2 res=1383 id=U_TURBO3.Unit&ea. Turbo3
:i1.Turbo3
:i1.Unit&ea. Turbo3
:p.L'unit&ea. :hp2.Turbo3:ehp2. assurait la compatibilit&ea. avec Turbo Pascal 3. OS2PC accepte son nom dans Uses, mais n'en fournit aucune routine propre (Kbd, CBreak, LongFileSize, LongSeek... ne sont pas pr&ea.d&ea.finis).
:h2 res=1384 id=U_MSGRAPH.Unit&ea. MSGraph
:i1.MSGraph
:i1.Unit&ea. MSGraph
:p.L'unit&ea. :hp2.MSGraph:ehp2. de Microsoft QuickPascal (graphisme &colon. _SetVideoMode, _Rectangle, _OutGText...). Elle n'est reconnue qu'avec l'option :hp2.--quickpascal:ehp2. d'OS2PC ; :hp2.MSGrUtil:ehp2. est accept&ea. dans Uses. Elle sert &ag. compiler les anciens sources de QuickPascal ; sous OS2-Zero, dessinez avec GPI. Type &colon. :link reftype=hd refid=T__VIDEOCONFIG._VideoConfig:elink..
:p.:hp7.Proc&ea.dures et fonctions (84):ehp7.
:p.:link reftype=hd refid=R__ARC._Arc:elink., :link reftype=hd refid=R__ARC_WXY._Arc_WXY:elink., :link reftype=hd refid=R__CLEARSCREEN._ClearScreen:elink., :link reftype=hd refid=R__DISPLAYCURSOR._DisplayCursor:elink., :link reftype=hd refid=R__ELLIPSE._Ellipse:elink., :link reftype=hd refid=R__ELLIPSE_W._Ellipse_W:elink., :link reftype=hd refid=R__ELLIPSE_WXY._Ellipse_WXY:elink., :link reftype=hd refid=R__FLOODFILL._FloodFill:elink., :link reftype=hd refid=R__FLOODFILL_W._FloodFill_W:elink., :link reftype=hd refid=R__GETACTIVEPAGE._GetActivePage:elink., :link reftype=hd refid=R__GETARCINFO._GetArcInfo:elink., :link reftype=hd refid=R__GETBKCOLOR._GetBkColor:elink., :link reftype=hd refid=R__GETCOLOR._GetColor:elink., :link reftype=hd refid=R__GETCURRENTPOSITION._GetCurrentPosition:elink., :link reftype=hd refid=R__GETCURRENTPOSITION_WXY._GetCurrentPosition_WXY:elink., :link reftype=hd refid=R__GETFILLMASK._GetFillMask:elink., :link reftype=hd refid=R__GETFONTINFO._GetFontInfo:elink., :link reftype=hd refid=R__GETGTEXTEXTENT._GetGTextExtent:elink., :link reftype=hd refid=R__GETGTEXTVECTOR._GetGTextVector:elink., :link reftype=hd refid=R__GETIMAGE._GetImage:elink., :link reftype=hd refid=R__GETIMAGE_W._GetImage_W:elink., :link reftype=hd refid=R__GETIMAGE_WXY._GetImage_WXY:elink., :link reftype=hd refid=R__GETLINESTYLE._GetLineStyle:elink., :link reftype=hd refid=R__GETPHYSCOORD._GetPhysCoord:elink., :link reftype=hd refid=R__GETPIXEL._GetPixel:elink., :link reftype=hd refid=R__GETPIXEL_W._GetPixel_W:elink., :link reftype=hd refid=R__GETTEXTCOLOR._GetTextColor:elink., :link reftype=hd refid=R__GETTEXTCURSOR._GetTextCursor:elink., :link reftype=hd refid=R__GETTEXTPOSITION._GetTextPosition:elink., :link reftype=hd refid=R__GETTEXTWINDOW._GetTextWindow:elink., :link reftype=hd refid=R__GETVIDEOCONFIG._GetVideoConfig:elink., :link reftype=hd refid=R__GETVIEWCOORD._GetViewCoord:elink., :link reftype=hd refid=R__GETVIEWCOORD_W._GetViewCoord_W:elink., :link reftype=hd refid=R__GETVIEWCOORD_WXY._GetViewCoord_WXY:elink., :link reftype=hd refid=R__GETVISUALPAGE._GetVisualPage:elink., :link reftype=hd refid=R__GETWINDOWCOORD._GetWindowCoord:elink., :link reftype=hd refid=R__GETWRITEMODE._GetWriteMode:elink., :link reftype=hd refid=R__GRSTATUS._GrStatus:elink., :link reftype=hd refid=R__IMAGESIZE._ImageSize:elink., :link reftype=hd refid=R__IMAGESIZE_W._ImageSize_W:elink., :link reftype=hd refid=R__IMAGESIZE_WXY._ImageSize_WXY:elink., :link reftype=hd refid=R__LINETO._LineTo:elink., :link reftype=hd refid=R__LINETO_W._LineTo_W:elink., :link reftype=hd refid=R__MOVETO._MoveTo:elink., :link reftype=hd refid=R__MOVETO_W._MoveTo_W:elink., :link reftype=hd refid=R__OUTGTEXT._OutGText:elink., :link reftype=hd refid=R__OUTMEM._OutMem:elink., :link reftype=hd refid=R__OUTTEXT._OutText:elink., :link reftype=hd refid=R__PIE._Pie:elink., :link reftype=hd refid=R__PIE_WXY._Pie_WXY:elink., :link reftype=hd refid=R__PUTIMAGE._PutImage:elink., :link reftype=hd refid=R__PUTIMAGE_W._PutImage_W:elink., :link reftype=hd refid=R__RECTANGLE._Rectangle:elink., :link reftype=hd refid=R__RECTANGLE_W._Rectangle_W:elink., :link reftype=hd refid=R__RECTANGLE_WXY._Rectangle_WXY:elink., :link reftype=hd refid=R__REGISTERFONTS._RegisterFonts:elink., :link reftype=hd refid=R__REMAPALLPALETTE._RemapAllPalette:elink., :link reftype=hd refid=R__REMAPPALETTE._RemapPalette:elink., :link reftype=hd refid=R__SCROLLTEXTWINDOW._ScrollTextWindow:elink., :link reftype=hd refid=R__SELECTPALETTE._SelectPalette:elink., :link reftype=hd refid=R__SETACTIVEPAGE._SetActivePage:elink., :link reftype=hd refid=R__SETBKCOLOR._SetBkColor:elink., :link reftype=hd refid=R__SETCLIPRGN._SetClipRgn:elink., :link reftype=hd refid=R__SETCOLOR._SetColor:elink., :link reftype=hd refid=R__SETFILLMASK._SetFillMask:elink., :link reftype=hd refid=R__SETFONT._SetFont:elink., :link reftype=hd refid=R__SETGTEXTVECTOR._SetGTextVector:elink., :link reftype=hd refid=R__SETLINESTYLE._SetLineStyle:elink., :link reftype=hd refid=R__SETPIXEL._SetPixel:elink., :link reftype=hd refid=R__SETPIXEL_W._SetPixel_W:elink., :link reftype=hd refid=R__SETTEXTCOLOR._SetTextColor:elink., :link reftype=hd refid=R__SETTEXTCURSOR._SetTextCursor:elink., :link reftype=hd refid=R__SETTEXTPOSITION._SetTextPosition:elink., :link reftype=hd refid=R__SETTEXTROWS._SetTextRows:elink., :link reftype=hd refid=R__SETTEXTWINDOW._SetTextWindow:elink., :link reftype=hd refid=R__SETVIDEOMODE._SetVideoMode:elink., :link reftype=hd refid=R__SETVIDEOMODEROWS._SetVideoModeRows:elink., :link reftype=hd refid=R__SETVIEWORG._SetViewOrg:elink., :link reftype=hd refid=R__SETVIEWPORT._SetViewport:elink., :link reftype=hd refid=R__SETVISUALPAGE._SetVisualPage:elink., :link reftype=hd refid=R__SETWINDOW._SetWindow:elink., :link reftype=hd refid=R__SETWRITEMODE._SetWriteMode:elink., :link reftype=hd refid=R__UNREGISTERFONTS._UnRegisterFonts:elink., :link reftype=hd refid=R__WRAPON._WrapOn:elink..
:h3 res=1385 id=R__ARC._Arc
:i1._Arc
:p.:hp2._Arc:ehp2. (proc&ea.dure de l'unit&ea. MSGraph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
_Arc(X1, Y1, X2, Y2, X3, Y3, X4, Y4)
:exmp.
:p.:hp7.Description:ehp7.
:p.Trace un arc d'ellipse entre deux rayons.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. MSGraph de QuickPascal, reconnue seulement avec l'option --quickpascal d'OS2PC (ou {$DEFINE QUICKPASCAL}). Comme Graph, elle sert les destinations DOS et Windows de TPCW32 ; sous OS2-Zero, dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_MSGRAPH.MSGraph:elink..
:h3 res=1386 id=R__ARC_WXY._Arc_WXY
:i1._Arc_WXY
:p.:hp2._Arc_WXY:ehp2. (proc&ea.dure de l'unit&ea. MSGraph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
_Arc_WXY(Var WXY1, Var WXY2, Var WXY3, Var WXY4)
:exmp.
:p.:hp7.Description:ehp7.
:p.Idem en coordonn&ea.es de fen&ec.tre.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. MSGraph de QuickPascal, reconnue seulement avec l'option --quickpascal d'OS2PC (ou {$DEFINE QUICKPASCAL}). Comme Graph, elle sert les destinations DOS et Windows de TPCW32 ; sous OS2-Zero, dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_MSGRAPH.MSGraph:elink..
:h3 res=1387 id=R__CLEARSCREEN._ClearScreen
:i1._ClearScreen
:p.:hp2._ClearScreen:ehp2. (proc&ea.dure de l'unit&ea. MSGraph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
_ClearScreen(Zone)
:exmp.
:p.:hp7.Description:ehp7.
:p.Efface l'&ea.cran (_GCLEARSCREEN), la cl&oc.ture (_GVIEWPORT) ou la fen&ec.tre de texte (_GWINDOW).
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. MSGraph de QuickPascal, reconnue seulement avec l'option --quickpascal d'OS2PC (ou {$DEFINE QUICKPASCAL}). Comme Graph, elle sert les destinations DOS et Windows de TPCW32 ; sous OS2-Zero, dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_MSGRAPH.MSGraph:elink..
:h3 res=1388 id=R__DISPLAYCURSOR._DisplayCursor
:i1._DisplayCursor
:p.:hp2._DisplayCursor:ehp2. (fonction de l'unit&ea. MSGraph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
_DisplayCursor(Afficher)
:exmp.
:p.:hp7.Description:ehp7.
:p.Montre ou cache le curseur en mode graphique.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. MSGraph de QuickPascal, reconnue seulement avec l'option --quickpascal d'OS2PC (ou {$DEFINE QUICKPASCAL}). Comme Graph, elle sert les destinations DOS et Windows de TPCW32 ; sous OS2-Zero, dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_MSGRAPH.MSGraph:elink..
:h3 res=1389 id=R__ELLIPSE._Ellipse
:i1._Ellipse
:p.:hp2._Ellipse:ehp2. (proc&ea.dure de l'unit&ea. MSGraph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
_Ellipse(Controle, X1, Y1, X2, Y2)
:exmp.
:p.:hp7.Description:ehp7.
:p.Trace l'ellipse inscrite dans un rectangle.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. MSGraph de QuickPascal, reconnue seulement avec l'option --quickpascal d'OS2PC (ou {$DEFINE QUICKPASCAL}). Comme Graph, elle sert les destinations DOS et Windows de TPCW32 ; sous OS2-Zero, dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_MSGRAPH.MSGraph:elink..
:h3 res=1390 id=R__ELLIPSE_W._Ellipse_W
:i1._Ellipse_W
:p.:hp2._Ellipse_W:ehp2. (proc&ea.dure de l'unit&ea. MSGraph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
_Ellipse_W(Controle, Wx1, Wy1, Wx2, Wy2)
:exmp.
:p.:hp7.Description:ehp7.
:p.Idem en coordonn&ea.es de fen&ec.tre.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. MSGraph de QuickPascal, reconnue seulement avec l'option --quickpascal d'OS2PC (ou {$DEFINE QUICKPASCAL}). Comme Graph, elle sert les destinations DOS et Windows de TPCW32 ; sous OS2-Zero, dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_MSGRAPH.MSGraph:elink..
:h3 res=1391 id=R__ELLIPSE_WXY._Ellipse_WXY
:i1._Ellipse_WXY
:p.:hp2._Ellipse_WXY:ehp2. (proc&ea.dure de l'unit&ea. MSGraph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
_Ellipse_WXY(Controle, Var WXY1, Var WXY2)
:exmp.
:p.:hp7.Description:ehp7.
:p.Idem avec des enregistrements.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. MSGraph de QuickPascal, reconnue seulement avec l'option --quickpascal d'OS2PC (ou {$DEFINE QUICKPASCAL}). Comme Graph, elle sert les destinations DOS et Windows de TPCW32 ; sous OS2-Zero, dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_MSGRAPH.MSGraph:elink..
:h3 res=1392 id=R__FLOODFILL._FloodFill
:i1._FloodFill
:p.:hp2._FloodFill:ehp2. (proc&ea.dure de l'unit&ea. MSGraph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
_FloodFill(X, Y, Bordure)
:exmp.
:p.:hp7.Description:ehp7.
:p.Remplit une zone limit&ea.e par la couleur Bordure.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. MSGraph de QuickPascal, reconnue seulement avec l'option --quickpascal d'OS2PC (ou {$DEFINE QUICKPASCAL}). Comme Graph, elle sert les destinations DOS et Windows de TPCW32 ; sous OS2-Zero, dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_MSGRAPH.MSGraph:elink..
:h3 res=1393 id=R__FLOODFILL_W._FloodFill_W
:i1._FloodFill_W
:p.:hp2._FloodFill_W:ehp2. (proc&ea.dure de l'unit&ea. MSGraph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
_FloodFill_W(Wx, Wy, Bordure)
:exmp.
:p.:hp7.Description:ehp7.
:p.Idem en coordonn&ea.es de fen&ec.tre.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. MSGraph de QuickPascal, reconnue seulement avec l'option --quickpascal d'OS2PC (ou {$DEFINE QUICKPASCAL}). Comme Graph, elle sert les destinations DOS et Windows de TPCW32 ; sous OS2-Zero, dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_MSGRAPH.MSGraph:elink..
:h3 res=1394 id=R__GETACTIVEPAGE._GetActivePage
:i1._GetActivePage
:p.:hp2._GetActivePage:ehp2. (fonction de l'unit&ea. MSGraph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
_GetActivePage
:exmp.
:p.:hp7.Description:ehp7.
:p.Rend la page active.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. MSGraph de QuickPascal, reconnue seulement avec l'option --quickpascal d'OS2PC (ou {$DEFINE QUICKPASCAL}). Comme Graph, elle sert les destinations DOS et Windows de TPCW32 ; sous OS2-Zero, dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_MSGRAPH.MSGraph:elink..
:h3 res=1395 id=R__GETARCINFO._GetArcInfo
:i1._GetArcInfo
:p.:hp2._GetArcInfo:ehp2. (fonction de l'unit&ea. MSGraph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
_GetArcInfo(Var Debut, Fin, Remplissage)
:exmp.
:p.:hp7.Description:ehp7.
:p.Rend les extr&ea.mit&ea.s du dernier arc ou secteur.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. MSGraph de QuickPascal, reconnue seulement avec l'option --quickpascal d'OS2PC (ou {$DEFINE QUICKPASCAL}). Comme Graph, elle sert les destinations DOS et Windows de TPCW32 ; sous OS2-Zero, dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_MSGRAPH.MSGraph:elink..
:h3 res=1396 id=R__GETBKCOLOR._GetBkColor
:i1._GetBkColor
:p.:hp2._GetBkColor:ehp2. (fonction de l'unit&ea. MSGraph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
_GetBkColor
:exmp.
:p.:hp7.Description:ehp7.
:p.Rend la couleur du fond.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. MSGraph de QuickPascal, reconnue seulement avec l'option --quickpascal d'OS2PC (ou {$DEFINE QUICKPASCAL}). Comme Graph, elle sert les destinations DOS et Windows de TPCW32 ; sous OS2-Zero, dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_MSGRAPH.MSGraph:elink..
:h3 res=1397 id=R__GETCOLOR._GetColor
:i1._GetColor
:p.:hp2._GetColor:ehp2. (fonction de l'unit&ea. MSGraph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
_GetColor
:exmp.
:p.:hp7.Description:ehp7.
:p.Rend la couleur de dessin.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. MSGraph de QuickPascal, reconnue seulement avec l'option --quickpascal d'OS2PC (ou {$DEFINE QUICKPASCAL}). Comme Graph, elle sert les destinations DOS et Windows de TPCW32 ; sous OS2-Zero, dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_MSGRAPH.MSGraph:elink..
:h3 res=1398 id=R__GETCURRENTPOSITION._GetCurrentPosition
:i1._GetCurrentPosition
:p.:hp2._GetCurrentPosition:ehp2. (proc&ea.dure de l'unit&ea. MSGraph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
_GetCurrentPosition(Var XY)
:exmp.
:p.:hp7.Description:ehp7.
:p.Rend la position courante.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. MSGraph de QuickPascal, reconnue seulement avec l'option --quickpascal d'OS2PC (ou {$DEFINE QUICKPASCAL}). Comme Graph, elle sert les destinations DOS et Windows de TPCW32 ; sous OS2-Zero, dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_MSGRAPH.MSGraph:elink..
:h3 res=1399 id=R__GETCURRENTPOSITION_WXY._GetCurrentPosition_WXY
:i1._GetCurrentPosition_WXY
:p.:hp2._GetCurrentPosition_WXY:ehp2. (proc&ea.dure de l'unit&ea. MSGraph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
_GetCurrentPosition_WXY(Var WXY)
:exmp.
:p.:hp7.Description:ehp7.
:p.Rend la position courante en coordonn&ea.es de fen&ec.tre.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. MSGraph de QuickPascal, reconnue seulement avec l'option --quickpascal d'OS2PC (ou {$DEFINE QUICKPASCAL}). Comme Graph, elle sert les destinations DOS et Windows de TPCW32 ; sous OS2-Zero, dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_MSGRAPH.MSGraph:elink..
:h3 res=1400 id=R__GETFILLMASK._GetFillMask
:i1._GetFillMask
:p.:hp2._GetFillMask:ehp2. (fonction de l'unit&ea. MSGraph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
_GetFillMask(Var Masque)
:exmp.
:p.:hp7.Description:ehp7.
:p.Lit le motif de remplissage.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. MSGraph de QuickPascal, reconnue seulement avec l'option --quickpascal d'OS2PC (ou {$DEFINE QUICKPASCAL}). Comme Graph, elle sert les destinations DOS et Windows de TPCW32 ; sous OS2-Zero, dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_MSGRAPH.MSGraph:elink..
:h3 res=1401 id=R__GETFONTINFO._GetFontInfo
:i1._GetFontInfo
:p.:hp2._GetFontInfo:ehp2. (fonction de l'unit&ea. MSGraph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
_GetFontInfo(Var Info)
:exmp.
:p.:hp7.Description:ehp7.
:p.Lit les caract&ea.ristiques de la police courante.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. MSGraph de QuickPascal, reconnue seulement avec l'option --quickpascal d'OS2PC (ou {$DEFINE QUICKPASCAL}). Comme Graph, elle sert les destinations DOS et Windows de TPCW32 ; sous OS2-Zero, dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_MSGRAPH.MSGraph:elink..
:h3 res=1402 id=R__GETGTEXTEXTENT._GetGTextExtent
:i1._GetGTextExtent
:p.:hp2._GetGTextExtent:ehp2. (fonction de l'unit&ea. MSGraph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
_GetGTextExtent(S)
:exmp.
:p.:hp7.Description:ehp7.
:p.Rend la largeur en points d'un texte graphique.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. MSGraph de QuickPascal, reconnue seulement avec l'option --quickpascal d'OS2PC (ou {$DEFINE QUICKPASCAL}). Comme Graph, elle sert les destinations DOS et Windows de TPCW32 ; sous OS2-Zero, dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_MSGRAPH.MSGraph:elink..
:h3 res=1403 id=R__GETGTEXTVECTOR._GetGTextVector
:i1._GetGTextVector
:p.:hp2._GetGTextVector:ehp2. (proc&ea.dure de l'unit&ea. MSGraph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
_GetGTextVector(Var X, Y)
:exmp.
:p.:hp7.Description:ehp7.
:p.Lit l'orientation du texte graphique.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. MSGraph de QuickPascal, reconnue seulement avec l'option --quickpascal d'OS2PC (ou {$DEFINE QUICKPASCAL}). Comme Graph, elle sert les destinations DOS et Windows de TPCW32 ; sous OS2-Zero, dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_MSGRAPH.MSGraph:elink..
:h3 res=1404 id=R__GETIMAGE._GetImage
:i1._GetImage
:p.:hp2._GetImage:ehp2. (proc&ea.dure de l'unit&ea. MSGraph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
_GetImage(X1, Y1, X2, Y2, Var Tampon)
:exmp.
:p.:hp7.Description:ehp7.
:p.Copie un rectangle de l'&ea.cran.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. MSGraph de QuickPascal, reconnue seulement avec l'option --quickpascal d'OS2PC (ou {$DEFINE QUICKPASCAL}). Comme Graph, elle sert les destinations DOS et Windows de TPCW32 ; sous OS2-Zero, dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_MSGRAPH.MSGraph:elink..
:h3 res=1405 id=R__GETIMAGE_W._GetImage_W
:i1._GetImage_W
:p.:hp2._GetImage_W:ehp2. (proc&ea.dure de l'unit&ea. MSGraph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
_GetImage_W(Wx1, Wy1, Wx2, Wy2, Var Tampon)
:exmp.
:p.:hp7.Description:ehp7.
:p.Idem en coordonn&ea.es de fen&ec.tre.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. MSGraph de QuickPascal, reconnue seulement avec l'option --quickpascal d'OS2PC (ou {$DEFINE QUICKPASCAL}). Comme Graph, elle sert les destinations DOS et Windows de TPCW32 ; sous OS2-Zero, dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_MSGRAPH.MSGraph:elink..
:h3 res=1406 id=R__GETIMAGE_WXY._GetImage_WXY
:i1._GetImage_WXY
:p.:hp2._GetImage_WXY:ehp2. (proc&ea.dure de l'unit&ea. MSGraph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
_GetImage_WXY(Var WXY1, Var WXY2, Var Tampon)
:exmp.
:p.:hp7.Description:ehp7.
:p.Idem avec des enregistrements.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. MSGraph de QuickPascal, reconnue seulement avec l'option --quickpascal d'OS2PC (ou {$DEFINE QUICKPASCAL}). Comme Graph, elle sert les destinations DOS et Windows de TPCW32 ; sous OS2-Zero, dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_MSGRAPH.MSGraph:elink..
:h3 res=1407 id=R__GETLINESTYLE._GetLineStyle
:i1._GetLineStyle
:p.:hp2._GetLineStyle:ehp2. (fonction de l'unit&ea. MSGraph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
_GetLineStyle
:exmp.
:p.:hp7.Description:ehp7.
:p.Rend le motif du trait.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. MSGraph de QuickPascal, reconnue seulement avec l'option --quickpascal d'OS2PC (ou {$DEFINE QUICKPASCAL}). Comme Graph, elle sert les destinations DOS et Windows de TPCW32 ; sous OS2-Zero, dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_MSGRAPH.MSGraph:elink..
:h3 res=1408 id=R__GETPHYSCOORD._GetPhysCoord
:i1._GetPhysCoord
:p.:hp2._GetPhysCoord:ehp2. (proc&ea.dure de l'unit&ea. MSGraph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
_GetPhysCoord(X, Y, Var XY)
:exmp.
:p.:hp7.Description:ehp7.
:p.Convertit des coordonn&ea.es de la cl&oc.ture en coordonn&ea.es physiques.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. MSGraph de QuickPascal, reconnue seulement avec l'option --quickpascal d'OS2PC (ou {$DEFINE QUICKPASCAL}). Comme Graph, elle sert les destinations DOS et Windows de TPCW32 ; sous OS2-Zero, dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_MSGRAPH.MSGraph:elink..
:h3 res=1409 id=R__GETPIXEL._GetPixel
:i1._GetPixel
:p.:hp2._GetPixel:ehp2. (fonction de l'unit&ea. MSGraph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
_GetPixel(X, Y)
:exmp.
:p.:hp7.Description:ehp7.
:p.Rend la couleur d'un point.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. MSGraph de QuickPascal, reconnue seulement avec l'option --quickpascal d'OS2PC (ou {$DEFINE QUICKPASCAL}). Comme Graph, elle sert les destinations DOS et Windows de TPCW32 ; sous OS2-Zero, dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_MSGRAPH.MSGraph:elink..
:h3 res=1410 id=R__GETPIXEL_W._GetPixel_W
:i1._GetPixel_W
:p.:hp2._GetPixel_W:ehp2. (fonction de l'unit&ea. MSGraph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
_GetPixel_W(Wx, Wy)
:exmp.
:p.:hp7.Description:ehp7.
:p.Idem en coordonn&ea.es de fen&ec.tre.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. MSGraph de QuickPascal, reconnue seulement avec l'option --quickpascal d'OS2PC (ou {$DEFINE QUICKPASCAL}). Comme Graph, elle sert les destinations DOS et Windows de TPCW32 ; sous OS2-Zero, dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_MSGRAPH.MSGraph:elink..
:h3 res=1411 id=R__GETTEXTCOLOR._GetTextColor
:i1._GetTextColor
:p.:hp2._GetTextColor:ehp2. (fonction de l'unit&ea. MSGraph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
_GetTextColor
:exmp.
:p.:hp7.Description:ehp7.
:p.Rend la couleur du texte.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. MSGraph de QuickPascal, reconnue seulement avec l'option --quickpascal d'OS2PC (ou {$DEFINE QUICKPASCAL}). Comme Graph, elle sert les destinations DOS et Windows de TPCW32 ; sous OS2-Zero, dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_MSGRAPH.MSGraph:elink..
:h3 res=1412 id=R__GETTEXTCURSOR._GetTextCursor
:i1._GetTextCursor
:p.:hp2._GetTextCursor:ehp2. (fonction de l'unit&ea. MSGraph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
_GetTextCursor
:exmp.
:p.:hp7.Description:ehp7.
:p.Rend la forme du curseur texte.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. MSGraph de QuickPascal, reconnue seulement avec l'option --quickpascal d'OS2PC (ou {$DEFINE QUICKPASCAL}). Comme Graph, elle sert les destinations DOS et Windows de TPCW32 ; sous OS2-Zero, dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_MSGRAPH.MSGraph:elink..
:h3 res=1413 id=R__GETTEXTPOSITION._GetTextPosition
:i1._GetTextPosition
:p.:hp2._GetTextPosition:ehp2. (proc&ea.dure de l'unit&ea. MSGraph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
_GetTextPosition(Var Ligne, Colonne)
:exmp.
:p.:hp7.Description:ehp7.
:p.Lit la position de texte.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. MSGraph de QuickPascal, reconnue seulement avec l'option --quickpascal d'OS2PC (ou {$DEFINE QUICKPASCAL}). Comme Graph, elle sert les destinations DOS et Windows de TPCW32 ; sous OS2-Zero, dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_MSGRAPH.MSGraph:elink..
:h3 res=1414 id=R__GETTEXTWINDOW._GetTextWindow
:i1._GetTextWindow
:p.:hp2._GetTextWindow:ehp2. (proc&ea.dure de l'unit&ea. MSGraph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
_GetTextWindow(Var L1, C1, L2, C2)
:exmp.
:p.:hp7.Description:ehp7.
:p.Lit la fen&ec.tre de texte.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. MSGraph de QuickPascal, reconnue seulement avec l'option --quickpascal d'OS2PC (ou {$DEFINE QUICKPASCAL}). Comme Graph, elle sert les destinations DOS et Windows de TPCW32 ; sous OS2-Zero, dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_MSGRAPH.MSGraph:elink..
:h3 res=1415 id=R__GETVIDEOCONFIG._GetVideoConfig
:i1._GetVideoConfig
:p.:hp2._GetVideoConfig:ehp2. (proc&ea.dure de l'unit&ea. MSGraph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
_GetVideoConfig(Var Config &colon. _VideoConfig)
:exmp.
:p.:hp7.Description:ehp7.
:p.Remplit un enregistrement _VideoConfig (r&ea.solution, couleurs, pages, adaptateur, moniteur).
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. MSGraph de QuickPascal, reconnue seulement avec l'option --quickpascal d'OS2PC (ou {$DEFINE QUICKPASCAL}). Comme Graph, elle sert les destinations DOS et Windows de TPCW32 ; sous OS2-Zero, dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_MSGRAPH.MSGraph:elink..
:h3 res=1416 id=R__GETVIEWCOORD._GetViewCoord
:i1._GetViewCoord
:p.:hp2._GetViewCoord:ehp2. (proc&ea.dure de l'unit&ea. MSGraph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
_GetViewCoord(X, Y, Var XY)
:exmp.
:p.:hp7.Description:ehp7.
:p.Convertit des coordonn&ea.es physiques en coordonn&ea.es de la cl&oc.ture.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. MSGraph de QuickPascal, reconnue seulement avec l'option --quickpascal d'OS2PC (ou {$DEFINE QUICKPASCAL}). Comme Graph, elle sert les destinations DOS et Windows de TPCW32 ; sous OS2-Zero, dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_MSGRAPH.MSGraph:elink..
:h3 res=1417 id=R__GETVIEWCOORD_W._GetViewCoord_W
:i1._GetViewCoord_W
:p.:hp2._GetViewCoord_W:ehp2. (proc&ea.dure de l'unit&ea. MSGraph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
_GetViewCoord_W(Wx, Wy, Var XY)
:exmp.
:p.:hp7.Description:ehp7.
:p.Convertit des coordonn&ea.es de fen&ec.tre en coordonn&ea.es de la cl&oc.ture.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. MSGraph de QuickPascal, reconnue seulement avec l'option --quickpascal d'OS2PC (ou {$DEFINE QUICKPASCAL}). Comme Graph, elle sert les destinations DOS et Windows de TPCW32 ; sous OS2-Zero, dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_MSGRAPH.MSGraph:elink..
:h3 res=1418 id=R__GETVIEWCOORD_WXY._GetViewCoord_WXY
:i1._GetViewCoord_WXY
:p.:hp2._GetViewCoord_WXY:ehp2. (proc&ea.dure de l'unit&ea. MSGraph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
_GetViewCoord_WXY(Var WXY, Var XY)
:exmp.
:p.:hp7.Description:ehp7.
:p.Idem, avec un enregistrement de coordonn&ea.es r&ea.elles.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. MSGraph de QuickPascal, reconnue seulement avec l'option --quickpascal d'OS2PC (ou {$DEFINE QUICKPASCAL}). Comme Graph, elle sert les destinations DOS et Windows de TPCW32 ; sous OS2-Zero, dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_MSGRAPH.MSGraph:elink..
:h3 res=1419 id=R__GETVISUALPAGE._GetVisualPage
:i1._GetVisualPage
:p.:hp2._GetVisualPage:ehp2. (fonction de l'unit&ea. MSGraph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
_GetVisualPage
:exmp.
:p.:hp7.Description:ehp7.
:p.Rend la page affich&ea.e.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. MSGraph de QuickPascal, reconnue seulement avec l'option --quickpascal d'OS2PC (ou {$DEFINE QUICKPASCAL}). Comme Graph, elle sert les destinations DOS et Windows de TPCW32 ; sous OS2-Zero, dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_MSGRAPH.MSGraph:elink..
:h3 res=1420 id=R__GETWINDOWCOORD._GetWindowCoord
:i1._GetWindowCoord
:p.:hp2._GetWindowCoord:ehp2. (proc&ea.dure de l'unit&ea. MSGraph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
_GetWindowCoord(X, Y, Var WXY)
:exmp.
:p.:hp7.Description:ehp7.
:p.Convertit des coordonn&ea.es de la cl&oc.ture en coordonn&ea.es de fen&ec.tre.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. MSGraph de QuickPascal, reconnue seulement avec l'option --quickpascal d'OS2PC (ou {$DEFINE QUICKPASCAL}). Comme Graph, elle sert les destinations DOS et Windows de TPCW32 ; sous OS2-Zero, dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_MSGRAPH.MSGraph:elink..
:h3 res=1421 id=R__GETWRITEMODE._GetWriteMode
:i1._GetWriteMode
:p.:hp2._GetWriteMode:ehp2. (fonction de l'unit&ea. MSGraph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
_GetWriteMode
:exmp.
:p.:hp7.Description:ehp7.
:p.Rend le mode d'&ea.criture.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. MSGraph de QuickPascal, reconnue seulement avec l'option --quickpascal d'OS2PC (ou {$DEFINE QUICKPASCAL}). Comme Graph, elle sert les destinations DOS et Windows de TPCW32 ; sous OS2-Zero, dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_MSGRAPH.MSGraph:elink..
:h3 res=1422 id=R__GRSTATUS._GrStatus
:i1._GrStatus
:p.:hp2._GrStatus:ehp2. (fonction de l'unit&ea. MSGraph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
_GrStatus
:exmp.
:p.:hp7.Description:ehp7.
:p.Rend l'&ea.tat de la derni&eg.re op&ea.ration graphique (_GROK, _GRERROR...).
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. MSGraph de QuickPascal, reconnue seulement avec l'option --quickpascal d'OS2PC (ou {$DEFINE QUICKPASCAL}). Comme Graph, elle sert les destinations DOS et Windows de TPCW32 ; sous OS2-Zero, dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_MSGRAPH.MSGraph:elink..
:h3 res=1423 id=R__IMAGESIZE._ImageSize
:i1._ImageSize
:p.:hp2._ImageSize:ehp2. (fonction de l'unit&ea. MSGraph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
_ImageSize(X1, Y1, X2, Y2)
:exmp.
:p.:hp7.Description:ehp7.
:p.Rend la taille du tampon d'une image.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. MSGraph de QuickPascal, reconnue seulement avec l'option --quickpascal d'OS2PC (ou {$DEFINE QUICKPASCAL}). Comme Graph, elle sert les destinations DOS et Windows de TPCW32 ; sous OS2-Zero, dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_MSGRAPH.MSGraph:elink..
:h3 res=1424 id=R__IMAGESIZE_W._ImageSize_W
:i1._ImageSize_W
:p.:hp2._ImageSize_W:ehp2. (fonction de l'unit&ea. MSGraph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
_ImageSize_W(Wx1, Wy1, Wx2, Wy2)
:exmp.
:p.:hp7.Description:ehp7.
:p.Idem en coordonn&ea.es de fen&ec.tre.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. MSGraph de QuickPascal, reconnue seulement avec l'option --quickpascal d'OS2PC (ou {$DEFINE QUICKPASCAL}). Comme Graph, elle sert les destinations DOS et Windows de TPCW32 ; sous OS2-Zero, dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_MSGRAPH.MSGraph:elink..
:h3 res=1425 id=R__IMAGESIZE_WXY._ImageSize_WXY
:i1._ImageSize_WXY
:p.:hp2._ImageSize_WXY:ehp2. (fonction de l'unit&ea. MSGraph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
_ImageSize_WXY(Var WXY1, Var WXY2)
:exmp.
:p.:hp7.Description:ehp7.
:p.Idem avec des enregistrements.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. MSGraph de QuickPascal, reconnue seulement avec l'option --quickpascal d'OS2PC (ou {$DEFINE QUICKPASCAL}). Comme Graph, elle sert les destinations DOS et Windows de TPCW32 ; sous OS2-Zero, dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_MSGRAPH.MSGraph:elink..
:h3 res=1426 id=R__LINETO._LineTo
:i1._LineTo
:p.:hp2._LineTo:ehp2. (proc&ea.dure de l'unit&ea. MSGraph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
_LineTo(X, Y)
:exmp.
:p.:hp7.Description:ehp7.
:p.Trace un segment depuis la position courante.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. MSGraph de QuickPascal, reconnue seulement avec l'option --quickpascal d'OS2PC (ou {$DEFINE QUICKPASCAL}). Comme Graph, elle sert les destinations DOS et Windows de TPCW32 ; sous OS2-Zero, dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_MSGRAPH.MSGraph:elink..
:h3 res=1427 id=R__LINETO_W._LineTo_W
:i1._LineTo_W
:p.:hp2._LineTo_W:ehp2. (proc&ea.dure de l'unit&ea. MSGraph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
_LineTo_W(Wx, Wy)
:exmp.
:p.:hp7.Description:ehp7.
:p.Idem en coordonn&ea.es de fen&ec.tre.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. MSGraph de QuickPascal, reconnue seulement avec l'option --quickpascal d'OS2PC (ou {$DEFINE QUICKPASCAL}). Comme Graph, elle sert les destinations DOS et Windows de TPCW32 ; sous OS2-Zero, dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_MSGRAPH.MSGraph:elink..
:h3 res=1428 id=R__MOVETO._MoveTo
:i1._MoveTo
:p.:hp2._MoveTo:ehp2. (proc&ea.dure de l'unit&ea. MSGraph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
_MoveTo(X, Y)
:exmp.
:p.:hp7.Description:ehp7.
:p.D&ea.place la position courante.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. MSGraph de QuickPascal, reconnue seulement avec l'option --quickpascal d'OS2PC (ou {$DEFINE QUICKPASCAL}). Comme Graph, elle sert les destinations DOS et Windows de TPCW32 ; sous OS2-Zero, dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_MSGRAPH.MSGraph:elink..
:h3 res=1429 id=R__MOVETO_W._MoveTo_W
:i1._MoveTo_W
:p.:hp2._MoveTo_W:ehp2. (proc&ea.dure de l'unit&ea. MSGraph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
_MoveTo_W(Wx, Wy)
:exmp.
:p.:hp7.Description:ehp7.
:p.Idem en coordonn&ea.es de fen&ec.tre.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. MSGraph de QuickPascal, reconnue seulement avec l'option --quickpascal d'OS2PC (ou {$DEFINE QUICKPASCAL}). Comme Graph, elle sert les destinations DOS et Windows de TPCW32 ; sous OS2-Zero, dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_MSGRAPH.MSGraph:elink..
:h3 res=1430 id=R__OUTGTEXT._OutGText
:i1._OutGText
:p.:hp2._OutGText:ehp2. (proc&ea.dure de l'unit&ea. MSGraph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
_OutGText(S)
:exmp.
:p.:hp7.Description:ehp7.
:p.&Ea.crit un texte avec la police graphique courante.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. MSGraph de QuickPascal, reconnue seulement avec l'option --quickpascal d'OS2PC (ou {$DEFINE QUICKPASCAL}). Comme Graph, elle sert les destinations DOS et Windows de TPCW32 ; sous OS2-Zero, dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_MSGRAPH.MSGraph:elink..
:h3 res=1431 id=R__OUTMEM._OutMem
:i1._OutMem
:p.:hp2._OutMem:ehp2. (proc&ea.dure de l'unit&ea. MSGraph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
_OutMem(Var Texte, Longueur)
:exmp.
:p.:hp7.Description:ehp7.
:p.&Ea.crit un texte d'une longueur donn&ea.e.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. MSGraph de QuickPascal, reconnue seulement avec l'option --quickpascal d'OS2PC (ou {$DEFINE QUICKPASCAL}). Comme Graph, elle sert les destinations DOS et Windows de TPCW32 ; sous OS2-Zero, dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_MSGRAPH.MSGraph:elink..
:h3 res=1432 id=R__OUTTEXT._OutText
:i1._OutText
:p.:hp2._OutText:ehp2. (proc&ea.dure de l'unit&ea. MSGraph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
_OutText(S)
:exmp.
:p.:hp7.Description:ehp7.
:p.&Ea.crit un texte &ag. la position de texte courante.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. MSGraph de QuickPascal, reconnue seulement avec l'option --quickpascal d'OS2PC (ou {$DEFINE QUICKPASCAL}). Comme Graph, elle sert les destinations DOS et Windows de TPCW32 ; sous OS2-Zero, dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_MSGRAPH.MSGraph:elink..
:h3 res=1433 id=R__PIE._Pie
:i1._Pie
:p.:hp2._Pie:ehp2. (proc&ea.dure de l'unit&ea. MSGraph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
_Pie(Controle, X1, Y1, X2, Y2, X3, Y3, X4, Y4)
:exmp.
:p.:hp7.Description:ehp7.
:p.Trace un secteur d'ellipse.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. MSGraph de QuickPascal, reconnue seulement avec l'option --quickpascal d'OS2PC (ou {$DEFINE QUICKPASCAL}). Comme Graph, elle sert les destinations DOS et Windows de TPCW32 ; sous OS2-Zero, dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_MSGRAPH.MSGraph:elink..
:h3 res=1434 id=R__PIE_WXY._Pie_WXY
:i1._Pie_WXY
:p.:hp2._Pie_WXY:ehp2. (proc&ea.dure de l'unit&ea. MSGraph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
_Pie_WXY(Controle, Var WXY1, Var WXY2, Var WXY3, Var WXY4)
:exmp.
:p.:hp7.Description:ehp7.
:p.Idem en coordonn&ea.es de fen&ec.tre.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. MSGraph de QuickPascal, reconnue seulement avec l'option --quickpascal d'OS2PC (ou {$DEFINE QUICKPASCAL}). Comme Graph, elle sert les destinations DOS et Windows de TPCW32 ; sous OS2-Zero, dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_MSGRAPH.MSGraph:elink..
:h3 res=1435 id=R__PUTIMAGE._PutImage
:i1._PutImage
:p.:hp2._PutImage:ehp2. (proc&ea.dure de l'unit&ea. MSGraph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
_PutImage(X, Y, Var Tampon, Action)
:exmp.
:p.:hp7.Description:ehp7.
:p.Affiche une image (_GPSET, _GPRESET, _GAND, _GOR, _GXOR).
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. MSGraph de QuickPascal, reconnue seulement avec l'option --quickpascal d'OS2PC (ou {$DEFINE QUICKPASCAL}). Comme Graph, elle sert les destinations DOS et Windows de TPCW32 ; sous OS2-Zero, dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_MSGRAPH.MSGraph:elink..
:h3 res=1436 id=R__PUTIMAGE_W._PutImage_W
:i1._PutImage_W
:p.:hp2._PutImage_W:ehp2. (proc&ea.dure de l'unit&ea. MSGraph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
_PutImage_W(Wx, Wy, Var Tampon, Action)
:exmp.
:p.:hp7.Description:ehp7.
:p.Idem en coordonn&ea.es de fen&ec.tre.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. MSGraph de QuickPascal, reconnue seulement avec l'option --quickpascal d'OS2PC (ou {$DEFINE QUICKPASCAL}). Comme Graph, elle sert les destinations DOS et Windows de TPCW32 ; sous OS2-Zero, dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_MSGRAPH.MSGraph:elink..
:h3 res=1437 id=R__RECTANGLE._Rectangle
:i1._Rectangle
:p.:hp2._Rectangle:ehp2. (proc&ea.dure de l'unit&ea. MSGraph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
_Rectangle(Controle, X1, Y1, X2, Y2)
:exmp.
:p.:hp7.Description:ehp7.
:p.Trace un rectangle &colon. contour (_GBORDER) ou plein (_GFILLINTERIOR).
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. MSGraph de QuickPascal, reconnue seulement avec l'option --quickpascal d'OS2PC (ou {$DEFINE QUICKPASCAL}). Comme Graph, elle sert les destinations DOS et Windows de TPCW32 ; sous OS2-Zero, dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_MSGRAPH.MSGraph:elink..
:h3 res=1438 id=R__RECTANGLE_W._Rectangle_W
:i1._Rectangle_W
:p.:hp2._Rectangle_W:ehp2. (proc&ea.dure de l'unit&ea. MSGraph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
_Rectangle_W(Controle, Wx1, Wy1, Wx2, Wy2)
:exmp.
:p.:hp7.Description:ehp7.
:p.Idem en coordonn&ea.es de fen&ec.tre.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. MSGraph de QuickPascal, reconnue seulement avec l'option --quickpascal d'OS2PC (ou {$DEFINE QUICKPASCAL}). Comme Graph, elle sert les destinations DOS et Windows de TPCW32 ; sous OS2-Zero, dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_MSGRAPH.MSGraph:elink..
:h3 res=1439 id=R__RECTANGLE_WXY._Rectangle_WXY
:i1._Rectangle_WXY
:p.:hp2._Rectangle_WXY:ehp2. (proc&ea.dure de l'unit&ea. MSGraph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
_Rectangle_WXY(Controle, Var WXY1, Var WXY2)
:exmp.
:p.:hp7.Description:ehp7.
:p.Idem avec des enregistrements de coordonn&ea.es.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. MSGraph de QuickPascal, reconnue seulement avec l'option --quickpascal d'OS2PC (ou {$DEFINE QUICKPASCAL}). Comme Graph, elle sert les destinations DOS et Windows de TPCW32 ; sous OS2-Zero, dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_MSGRAPH.MSGraph:elink..
:h3 res=1440 id=R__REGISTERFONTS._RegisterFonts
:i1._RegisterFonts
:p.:hp2._RegisterFonts:ehp2. (fonction de l'unit&ea. MSGraph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
_RegisterFonts(Chemin)
:exmp.
:p.:hp7.Description:ehp7.
:p.Charge les polices graphiques (.FON).
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. MSGraph de QuickPascal, reconnue seulement avec l'option --quickpascal d'OS2PC (ou {$DEFINE QUICKPASCAL}). Comme Graph, elle sert les destinations DOS et Windows de TPCW32 ; sous OS2-Zero, dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_MSGRAPH.MSGraph:elink..
:h3 res=1441 id=R__REMAPALLPALETTE._RemapAllPalette
:i1._RemapAllPalette
:p.:hp2._RemapAllPalette:ehp2. (proc&ea.dure de l'unit&ea. MSGraph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
_RemapAllPalette(Var Couleurs)
:exmp.
:p.:hp7.Description:ehp7.
:p.Change toute la palette.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. MSGraph de QuickPascal, reconnue seulement avec l'option --quickpascal d'OS2PC (ou {$DEFINE QUICKPASCAL}). Comme Graph, elle sert les destinations DOS et Windows de TPCW32 ; sous OS2-Zero, dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_MSGRAPH.MSGraph:elink..
:h3 res=1442 id=R__REMAPPALETTE._RemapPalette
:i1._RemapPalette
:p.:hp2._RemapPalette:ehp2. (fonction de l'unit&ea. MSGraph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
_RemapPalette(Index, Couleur)
:exmp.
:p.:hp7.Description:ehp7.
:p.Change une entr&ea.e de la palette.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. MSGraph de QuickPascal, reconnue seulement avec l'option --quickpascal d'OS2PC (ou {$DEFINE QUICKPASCAL}). Comme Graph, elle sert les destinations DOS et Windows de TPCW32 ; sous OS2-Zero, dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_MSGRAPH.MSGraph:elink..
:h3 res=1443 id=R__SCROLLTEXTWINDOW._ScrollTextWindow
:i1._ScrollTextWindow
:p.:hp2._ScrollTextWindow:ehp2. (proc&ea.dure de l'unit&ea. MSGraph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
_ScrollTextWindow(Lignes)
:exmp.
:p.:hp7.Description:ehp7.
:p.Fait d&ea.filer la fen&ec.tre de texte.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. MSGraph de QuickPascal, reconnue seulement avec l'option --quickpascal d'OS2PC (ou {$DEFINE QUICKPASCAL}). Comme Graph, elle sert les destinations DOS et Windows de TPCW32 ; sous OS2-Zero, dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_MSGRAPH.MSGraph:elink..
:h3 res=1444 id=R__SELECTPALETTE._SelectPalette
:i1._SelectPalette
:p.:hp2._SelectPalette:ehp2. (fonction de l'unit&ea. MSGraph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
_SelectPalette(N)
:exmp.
:p.:hp7.Description:ehp7.
:p.Choisit une palette CGA.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. MSGraph de QuickPascal, reconnue seulement avec l'option --quickpascal d'OS2PC (ou {$DEFINE QUICKPASCAL}). Comme Graph, elle sert les destinations DOS et Windows de TPCW32 ; sous OS2-Zero, dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_MSGRAPH.MSGraph:elink..
:h3 res=1445 id=R__SETACTIVEPAGE._SetActivePage
:i1._SetActivePage
:p.:hp2._SetActivePage:ehp2. (proc&ea.dure de l'unit&ea. MSGraph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
_SetActivePage(Page)
:exmp.
:p.:hp7.Description:ehp7.
:p.Choisit la page o&ug. l'on dessine.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. MSGraph de QuickPascal, reconnue seulement avec l'option --quickpascal d'OS2PC (ou {$DEFINE QUICKPASCAL}). Comme Graph, elle sert les destinations DOS et Windows de TPCW32 ; sous OS2-Zero, dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_MSGRAPH.MSGraph:elink..
:h3 res=1446 id=R__SETBKCOLOR._SetBkColor
:i1._SetBkColor
:p.:hp2._SetBkColor:ehp2. (proc&ea.dure de l'unit&ea. MSGraph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
_SetBkColor(Couleur)
:exmp.
:p.:hp7.Description:ehp7.
:p.Choisit la couleur du fond.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. MSGraph de QuickPascal, reconnue seulement avec l'option --quickpascal d'OS2PC (ou {$DEFINE QUICKPASCAL}). Comme Graph, elle sert les destinations DOS et Windows de TPCW32 ; sous OS2-Zero, dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_MSGRAPH.MSGraph:elink..
:h3 res=1447 id=R__SETCLIPRGN._SetClipRgn
:i1._SetClipRgn
:p.:hp2._SetClipRgn:ehp2. (proc&ea.dure de l'unit&ea. MSGraph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
_SetClipRgn(X1, Y1, X2, Y2)
:exmp.
:p.:hp7.Description:ehp7.
:p.D&ea.finit la zone de d&ea.coupage.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. MSGraph de QuickPascal, reconnue seulement avec l'option --quickpascal d'OS2PC (ou {$DEFINE QUICKPASCAL}). Comme Graph, elle sert les destinations DOS et Windows de TPCW32 ; sous OS2-Zero, dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_MSGRAPH.MSGraph:elink..
:h3 res=1448 id=R__SETCOLOR._SetColor
:i1._SetColor
:p.:hp2._SetColor:ehp2. (proc&ea.dure de l'unit&ea. MSGraph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
_SetColor(Couleur)
:exmp.
:p.:hp7.Description:ehp7.
:p.Choisit la couleur de dessin.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. MSGraph de QuickPascal, reconnue seulement avec l'option --quickpascal d'OS2PC (ou {$DEFINE QUICKPASCAL}). Comme Graph, elle sert les destinations DOS et Windows de TPCW32 ; sous OS2-Zero, dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_MSGRAPH.MSGraph:elink..
:h3 res=1449 id=R__SETFILLMASK._SetFillMask
:i1._SetFillMask
:p.:hp2._SetFillMask:ehp2. (proc&ea.dure de l'unit&ea. MSGraph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
_SetFillMask(Var Masque)
:exmp.
:p.:hp7.Description:ehp7.
:p.D&ea.finit le motif de remplissage de 8 x 8.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. MSGraph de QuickPascal, reconnue seulement avec l'option --quickpascal d'OS2PC (ou {$DEFINE QUICKPASCAL}). Comme Graph, elle sert les destinations DOS et Windows de TPCW32 ; sous OS2-Zero, dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_MSGRAPH.MSGraph:elink..
:h3 res=1450 id=R__SETFONT._SetFont
:i1._SetFont
:p.:hp2._SetFont:ehp2. (fonction de l'unit&ea. MSGraph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
_SetFont(Options)
:exmp.
:p.:hp7.Description:ehp7.
:p.Choisit une police ('t''helv''h12w8' ...).
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. MSGraph de QuickPascal, reconnue seulement avec l'option --quickpascal d'OS2PC (ou {$DEFINE QUICKPASCAL}). Comme Graph, elle sert les destinations DOS et Windows de TPCW32 ; sous OS2-Zero, dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_MSGRAPH.MSGraph:elink..
:h3 res=1451 id=R__SETGTEXTVECTOR._SetGTextVector
:i1._SetGTextVector
:p.:hp2._SetGTextVector:ehp2. (proc&ea.dure de l'unit&ea. MSGraph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
_SetGTextVector(X, Y)
:exmp.
:p.:hp7.Description:ehp7.
:p.Choisit l'orientation du texte graphique.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. MSGraph de QuickPascal, reconnue seulement avec l'option --quickpascal d'OS2PC (ou {$DEFINE QUICKPASCAL}). Comme Graph, elle sert les destinations DOS et Windows de TPCW32 ; sous OS2-Zero, dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_MSGRAPH.MSGraph:elink..
:h3 res=1452 id=R__SETLINESTYLE._SetLineStyle
:i1._SetLineStyle
:p.:hp2._SetLineStyle:ehp2. (proc&ea.dure de l'unit&ea. MSGraph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
_SetLineStyle(Masque)
:exmp.
:p.:hp7.Description:ehp7.
:p.Choisit le motif du trait (16 bits).
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. MSGraph de QuickPascal, reconnue seulement avec l'option --quickpascal d'OS2PC (ou {$DEFINE QUICKPASCAL}). Comme Graph, elle sert les destinations DOS et Windows de TPCW32 ; sous OS2-Zero, dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_MSGRAPH.MSGraph:elink..
:h3 res=1453 id=R__SETPIXEL._SetPixel
:i1._SetPixel
:p.:hp2._SetPixel:ehp2. (proc&ea.dure de l'unit&ea. MSGraph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
_SetPixel(X, Y)
:exmp.
:p.:hp7.Description:ehp7.
:p.Allume un point dans la couleur courante.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. MSGraph de QuickPascal, reconnue seulement avec l'option --quickpascal d'OS2PC (ou {$DEFINE QUICKPASCAL}). Comme Graph, elle sert les destinations DOS et Windows de TPCW32 ; sous OS2-Zero, dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_MSGRAPH.MSGraph:elink..
:h3 res=1454 id=R__SETPIXEL_W._SetPixel_W
:i1._SetPixel_W
:p.:hp2._SetPixel_W:ehp2. (proc&ea.dure de l'unit&ea. MSGraph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
_SetPixel_W(Wx, Wy)
:exmp.
:p.:hp7.Description:ehp7.
:p.Idem en coordonn&ea.es de fen&ec.tre.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. MSGraph de QuickPascal, reconnue seulement avec l'option --quickpascal d'OS2PC (ou {$DEFINE QUICKPASCAL}). Comme Graph, elle sert les destinations DOS et Windows de TPCW32 ; sous OS2-Zero, dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_MSGRAPH.MSGraph:elink..
:h3 res=1455 id=R__SETTEXTCOLOR._SetTextColor
:i1._SetTextColor
:p.:hp2._SetTextColor:ehp2. (proc&ea.dure de l'unit&ea. MSGraph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
_SetTextColor(Couleur)
:exmp.
:p.:hp7.Description:ehp7.
:p.Choisit la couleur du texte.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. MSGraph de QuickPascal, reconnue seulement avec l'option --quickpascal d'OS2PC (ou {$DEFINE QUICKPASCAL}). Comme Graph, elle sert les destinations DOS et Windows de TPCW32 ; sous OS2-Zero, dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_MSGRAPH.MSGraph:elink..
:h3 res=1456 id=R__SETTEXTCURSOR._SetTextCursor
:i1._SetTextCursor
:p.:hp2._SetTextCursor:ehp2. (proc&ea.dure de l'unit&ea. MSGraph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
_SetTextCursor(Forme)
:exmp.
:p.:hp7.Description:ehp7.
:p.Change la forme du curseur texte.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. MSGraph de QuickPascal, reconnue seulement avec l'option --quickpascal d'OS2PC (ou {$DEFINE QUICKPASCAL}). Comme Graph, elle sert les destinations DOS et Windows de TPCW32 ; sous OS2-Zero, dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_MSGRAPH.MSGraph:elink..
:h3 res=1457 id=R__SETTEXTPOSITION._SetTextPosition
:i1._SetTextPosition
:p.:hp2._SetTextPosition:ehp2. (proc&ea.dure de l'unit&ea. MSGraph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
_SetTextPosition(Ligne, Colonne)
:exmp.
:p.:hp7.Description:ehp7.
:p.Place la position de texte.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. MSGraph de QuickPascal, reconnue seulement avec l'option --quickpascal d'OS2PC (ou {$DEFINE QUICKPASCAL}). Comme Graph, elle sert les destinations DOS et Windows de TPCW32 ; sous OS2-Zero, dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_MSGRAPH.MSGraph:elink..
:h3 res=1458 id=R__SETTEXTROWS._SetTextRows
:i1._SetTextRows
:p.:hp2._SetTextRows:ehp2. (fonction de l'unit&ea. MSGraph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
_SetTextRows(Lignes)
:exmp.
:p.:hp7.Description:ehp7.
:p.Choisit le nombre de lignes de texte.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. MSGraph de QuickPascal, reconnue seulement avec l'option --quickpascal d'OS2PC (ou {$DEFINE QUICKPASCAL}). Comme Graph, elle sert les destinations DOS et Windows de TPCW32 ; sous OS2-Zero, dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_MSGRAPH.MSGraph:elink..
:h3 res=1459 id=R__SETTEXTWINDOW._SetTextWindow
:i1._SetTextWindow
:p.:hp2._SetTextWindow:ehp2. (proc&ea.dure de l'unit&ea. MSGraph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
_SetTextWindow(L1, C1, L2, C2)
:exmp.
:p.:hp7.Description:ehp7.
:p.D&ea.finit la fen&ec.tre de texte.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. MSGraph de QuickPascal, reconnue seulement avec l'option --quickpascal d'OS2PC (ou {$DEFINE QUICKPASCAL}). Comme Graph, elle sert les destinations DOS et Windows de TPCW32 ; sous OS2-Zero, dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_MSGRAPH.MSGraph:elink..
:h3 res=1460 id=R__SETVIDEOMODE._SetVideoMode
:i1._SetVideoMode
:p.:hp2._SetVideoMode:ehp2. (fonction de l'unit&ea. MSGraph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
_SetVideoMode(Mode)
:exmp.
:p.:hp7.Description:ehp7.
:p.Choisit le mode vid&ea.o (_VRES16COLOR, _DEFAULTMODE...) ; rend le nombre de lignes de texte, 0 en cas d'&ea.chec.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. MSGraph de QuickPascal, reconnue seulement avec l'option --quickpascal d'OS2PC (ou {$DEFINE QUICKPASCAL}). Comme Graph, elle sert les destinations DOS et Windows de TPCW32 ; sous OS2-Zero, dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_MSGRAPH.MSGraph:elink..
:h3 res=1461 id=R__SETVIDEOMODEROWS._SetVideoModeRows
:i1._SetVideoModeRows
:p.:hp2._SetVideoModeRows:ehp2. (fonction de l'unit&ea. MSGraph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
_SetVideoModeRows(Mode, Lignes)
:exmp.
:p.:hp7.Description:ehp7.
:p.Choisit le mode vid&ea.o et le nombre de lignes de texte.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. MSGraph de QuickPascal, reconnue seulement avec l'option --quickpascal d'OS2PC (ou {$DEFINE QUICKPASCAL}). Comme Graph, elle sert les destinations DOS et Windows de TPCW32 ; sous OS2-Zero, dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_MSGRAPH.MSGraph:elink..
:h3 res=1462 id=R__SETVIEWORG._SetViewOrg
:i1._SetViewOrg
:p.:hp2._SetViewOrg:ehp2. (proc&ea.dure de l'unit&ea. MSGraph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
_SetViewOrg(X, Y)
:exmp.
:p.:hp7.Description:ehp7.
:p.D&ea.place l'origine des coordonn&ea.es.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. MSGraph de QuickPascal, reconnue seulement avec l'option --quickpascal d'OS2PC (ou {$DEFINE QUICKPASCAL}). Comme Graph, elle sert les destinations DOS et Windows de TPCW32 ; sous OS2-Zero, dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_MSGRAPH.MSGraph:elink..
:h3 res=1463 id=R__SETVIEWPORT._SetViewport
:i1._SetViewport
:p.:hp2._SetViewport:ehp2. (proc&ea.dure de l'unit&ea. MSGraph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
_SetViewport(X1, Y1, X2, Y2)
:exmp.
:p.:hp7.Description:ehp7.
:p.D&ea.finit la cl&oc.ture et l'origine.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. MSGraph de QuickPascal, reconnue seulement avec l'option --quickpascal d'OS2PC (ou {$DEFINE QUICKPASCAL}). Comme Graph, elle sert les destinations DOS et Windows de TPCW32 ; sous OS2-Zero, dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_MSGRAPH.MSGraph:elink..
:h3 res=1464 id=R__SETVISUALPAGE._SetVisualPage
:i1._SetVisualPage
:p.:hp2._SetVisualPage:ehp2. (proc&ea.dure de l'unit&ea. MSGraph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
_SetVisualPage(Page)
:exmp.
:p.:hp7.Description:ehp7.
:p.Choisit la page affich&ea.e.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. MSGraph de QuickPascal, reconnue seulement avec l'option --quickpascal d'OS2PC (ou {$DEFINE QUICKPASCAL}). Comme Graph, elle sert les destinations DOS et Windows de TPCW32 ; sous OS2-Zero, dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_MSGRAPH.MSGraph:elink..
:h3 res=1465 id=R__SETWINDOW._SetWindow
:i1._SetWindow
:p.:hp2._SetWindow:ehp2. (proc&ea.dure de l'unit&ea. MSGraph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
_SetWindow(Inverser, X1, Y1, X2, Y2)
:exmp.
:p.:hp7.Description:ehp7.
:p.D&ea.finit un rep&eg.re r&ea.el (coordonn&ea.es de fen&ec.tre).
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. MSGraph de QuickPascal, reconnue seulement avec l'option --quickpascal d'OS2PC (ou {$DEFINE QUICKPASCAL}). Comme Graph, elle sert les destinations DOS et Windows de TPCW32 ; sous OS2-Zero, dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_MSGRAPH.MSGraph:elink..
:h3 res=1466 id=R__SETWRITEMODE._SetWriteMode
:i1._SetWriteMode
:p.:hp2._SetWriteMode:ehp2. (proc&ea.dure de l'unit&ea. MSGraph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
_SetWriteMode(Mode)
:exmp.
:p.:hp7.Description:ehp7.
:p.Choisit le mode d'&ea.criture (_GPSET, _GXOR...).
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. MSGraph de QuickPascal, reconnue seulement avec l'option --quickpascal d'OS2PC (ou {$DEFINE QUICKPASCAL}). Comme Graph, elle sert les destinations DOS et Windows de TPCW32 ; sous OS2-Zero, dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_MSGRAPH.MSGraph:elink..
:h3 res=1467 id=R__UNREGISTERFONTS._UnRegisterFonts
:i1._UnRegisterFonts
:p.:hp2._UnRegisterFonts:ehp2. (proc&ea.dure de l'unit&ea. MSGraph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
_UnRegisterFonts
:exmp.
:p.:hp7.Description:ehp7.
:p.Lib&eg.re les polices graphiques.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. MSGraph de QuickPascal, reconnue seulement avec l'option --quickpascal d'OS2PC (ou {$DEFINE QUICKPASCAL}). Comme Graph, elle sert les destinations DOS et Windows de TPCW32 ; sous OS2-Zero, dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_MSGRAPH.MSGraph:elink..
:h3 res=1468 id=R__WRAPON._WrapOn
:i1._WrapOn
:p.:hp2._WrapOn:ehp2. (fonction de l'unit&ea. MSGraph)
:p.:hp7.Syntaxe:ehp7.
:xmp.
_WrapOn(Option)
:exmp.
:p.:hp7.Description:ehp7.
:p.Active ou coupe le retour &ag. la ligne automatique.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. MSGraph de QuickPascal, reconnue seulement avec l'option --quickpascal d'OS2PC (ou {$DEFINE QUICKPASCAL}). Comme Graph, elle sert les destinations DOS et Windows de TPCW32 ; sous OS2-Zero, dessinez avec GPI dans une fen&ec.tre Presentation Manager.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_MSGRAPH.MSGraph:elink..
:h2 res=1469 id=U_SANE.Unit&ea. SANE
:i1.SANE
:i1.Unit&ea. SANE
:p.L'unit&ea. :hp2.SANE:ehp2. d'Apple Pascal (Standard Apple Numerics Environment) &colon. conversions d&ea.cimales, fonctions math&ea.matiques, environnement IEEE (arrondis, exceptions). Reconnue seulement avec l'option :hp2.--applepascal:ehp2. ou :hp2.--sane:ehp2. d'OS2PC. :hp2.Essay&ea.e sous OS2-Zero, elle rend des r&ea.sultats faux:ehp2. (Log2(8.0) = 8, Tan(0.5) = 0.5, XPwrY(2.0, 10.0) = 10) &colon. utilisez les fonctions de System. Constantes &colon. :link reftype=hd refid=C_CONSTANTES_DE_SANE.Constantes de SANE:elink..
:p.:hp7.Proc&ea.dures et fonctions (52):ehp7.
:p.:link reftype=hd refid=R_ANNUITY.Annuity:elink., :link reftype=hd refid=R_CLASSCOMP.ClassComp:elink., :link reftype=hd refid=R_CLASSDOUBLE.ClassDouble:elink., :link reftype=hd refid=R_CLASSEXTENDED.ClassExtended:elink., :link reftype=hd refid=R_CLASSREAL.ClassReal:elink., :link reftype=hd refid=R_COMPOUND.Compound:elink., :link reftype=hd refid=R_COPYSIGN.CopySign:elink., :link reftype=hd refid=R_CSTR2DEC.CStr2Dec:elink., :link reftype=hd refid=R_DEC2NUM.Dec2Num:elink., :link reftype=hd refid=R_DEC2STR.Dec2Str:elink., :link reftype=hd refid=R_EXP1.Exp1:elink., :link reftype=hd refid=R_EXP2.Exp2:elink., :link reftype=hd refid=R_GETENVIRONMENT.GetEnvironment:elink., :link reftype=hd refid=R_GETHALTVECTOR.GetHaltVector:elink., :link reftype=hd refid=R_GETPRECISION.GetPrecision:elink., :link reftype=hd refid=R_GETROUND.GetRound:elink., :link reftype=hd refid=R_LN1.Ln1:elink., :link reftype=hd refid=R_LOG2.Log2:elink., :link reftype=hd refid=R_LOGB.Logb:elink., :link reftype=hd refid=R_NAN.NaN:elink., :link reftype=hd refid=R_NEXTDOUBLE.NextDouble:elink., :link reftype=hd refid=R_NEXTEXTENDED.NextExtended:elink., :link reftype=hd refid=R_NEXTREAL.NextReal:elink., :link reftype=hd refid=R_NUM2COMP.Num2Comp:elink., :link reftype=hd refid=R_NUM2DEC.Num2Dec:elink., :link reftype=hd refid=R_NUM2DOUBLE.Num2Double:elink., :link reftype=hd refid=R_NUM2EXTENDED.Num2Extended:elink., :link reftype=hd refid=R_NUM2INTEGER.Num2Integer:elink., :link reftype=hd refid=R_NUM2LONGINT.Num2LongInt:elink., :link reftype=hd refid=R_NUM2REAL.Num2Real:elink., :link reftype=hd refid=R_NUM2STR.Num2Str:elink., :link reftype=hd refid=R_PROCENTRY.ProcEntry:elink., :link reftype=hd refid=R_PROCEXIT.ProcExit:elink., :link reftype=hd refid=R_RANDOMX.RandomX:elink., :link reftype=hd refid=R_RELATION.Relation:elink., :link reftype=hd refid=R_REMAINDER.Remainder:elink., :link reftype=hd refid=R_RINT.Rint:elink., :link reftype=hd refid=R_SCALB.Scalb:elink., :link reftype=hd refid=R_SETENVIRONMENT.SetEnvironment:elink., :link reftype=hd refid=R_SETEXCEPTION.SetException:elink., :link reftype=hd refid=R_SETHALT.SetHalt:elink., :link reftype=hd refid=R_SETHALTVECTOR.SetHaltVector:elink., :link reftype=hd refid=R_SETPRECISION.SetPrecision:elink., :link reftype=hd refid=R_SETROUND.SetRound:elink., :link reftype=hd refid=R_SIGNNUM.SignNum:elink., :link reftype=hd refid=R_STR2DEC.Str2Dec:elink., :link reftype=hd refid=R_STR2NUM.Str2Num:elink., :link reftype=hd refid=R_TAN.Tan:elink., :link reftype=hd refid=R_TESTEXCEPTION.TestException:elink., :link reftype=hd refid=R_TESTHALT.TestHalt:elink., :link reftype=hd refid=R_XPWRI.XPwrI:elink., :link reftype=hd refid=R_XPWRY.XPwrY:elink..
:h3 res=1470 id=R_ANNUITY.Annuity
:i1.Annuity
:p.:hp2.Annuity:ehp2. (fonction de l'unit&ea. SANE)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Annuity(Taux, N)
:exmp.
:p.:hp7.Description:ehp7.
:p.Facteur d'annuit&ea..
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. SANE d'Apple Pascal (arithm&ea.tique num&ea.rique standard d'Apple), reconnue seulement avec les options --applepascal ou --sane d'OS2PC. Elle sert aux sources d'Apple Pascal ; un programme &ea.crit pour OS2-Zero utilise les fonctions de System (Sqrt, Exp, Ln...) et les types Single, Double, Extended. Attention &colon. essay&ea.es sous OS2-Zero, ces fonctions rendent des r&ea.sultats faux (Log2(8.0) = 8, Tan(0.5) = 0.5, XPwrY(2.0, 10.0) = 10) &colon. ne vous y fiez pas.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_SANE.SANE:elink..
:h3 res=1471 id=R_CLASSCOMP.ClassComp
:i1.ClassComp
:p.:hp2.ClassComp:ehp2. (fonction de l'unit&ea. SANE)
:p.:hp7.Syntaxe:ehp7.
:xmp.
ClassComp(X)
:exmp.
:p.:hp7.Description:ehp7.
:p.Classe d'un Comp.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. SANE d'Apple Pascal (arithm&ea.tique num&ea.rique standard d'Apple), reconnue seulement avec les options --applepascal ou --sane d'OS2PC. Elle sert aux sources d'Apple Pascal ; un programme &ea.crit pour OS2-Zero utilise les fonctions de System (Sqrt, Exp, Ln...) et les types Single, Double, Extended. Attention &colon. essay&ea.es sous OS2-Zero, ces fonctions rendent des r&ea.sultats faux (Log2(8.0) = 8, Tan(0.5) = 0.5, XPwrY(2.0, 10.0) = 10) &colon. ne vous y fiez pas.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_SANE.SANE:elink..
:h3 res=1472 id=R_CLASSDOUBLE.ClassDouble
:i1.ClassDouble
:p.:hp2.ClassDouble:ehp2. (fonction de l'unit&ea. SANE)
:p.:hp7.Syntaxe:ehp7.
:xmp.
ClassDouble(X)
:exmp.
:p.:hp7.Description:ehp7.
:p.Classe d'un Double.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. SANE d'Apple Pascal (arithm&ea.tique num&ea.rique standard d'Apple), reconnue seulement avec les options --applepascal ou --sane d'OS2PC. Elle sert aux sources d'Apple Pascal ; un programme &ea.crit pour OS2-Zero utilise les fonctions de System (Sqrt, Exp, Ln...) et les types Single, Double, Extended. Attention &colon. essay&ea.es sous OS2-Zero, ces fonctions rendent des r&ea.sultats faux (Log2(8.0) = 8, Tan(0.5) = 0.5, XPwrY(2.0, 10.0) = 10) &colon. ne vous y fiez pas.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_SANE.SANE:elink..
:h3 res=1473 id=R_CLASSEXTENDED.ClassExtended
:i1.ClassExtended
:p.:hp2.ClassExtended:ehp2. (fonction de l'unit&ea. SANE)
:p.:hp7.Syntaxe:ehp7.
:xmp.
ClassExtended(X)
:exmp.
:p.:hp7.Description:ehp7.
:p.Classe d'un Extended.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. SANE d'Apple Pascal (arithm&ea.tique num&ea.rique standard d'Apple), reconnue seulement avec les options --applepascal ou --sane d'OS2PC. Elle sert aux sources d'Apple Pascal ; un programme &ea.crit pour OS2-Zero utilise les fonctions de System (Sqrt, Exp, Ln...) et les types Single, Double, Extended. Attention &colon. essay&ea.es sous OS2-Zero, ces fonctions rendent des r&ea.sultats faux (Log2(8.0) = 8, Tan(0.5) = 0.5, XPwrY(2.0, 10.0) = 10) &colon. ne vous y fiez pas.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_SANE.SANE:elink..
:h3 res=1474 id=R_CLASSREAL.ClassReal
:i1.ClassReal
:p.:hp2.ClassReal:ehp2. (fonction de l'unit&ea. SANE)
:p.:hp7.Syntaxe:ehp7.
:xmp.
ClassReal(X)
:exmp.
:p.:hp7.Description:ehp7.
:p.Classe d'un Real (z&ea.ro, normal, infini, NaN...).
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. SANE d'Apple Pascal (arithm&ea.tique num&ea.rique standard d'Apple), reconnue seulement avec les options --applepascal ou --sane d'OS2PC. Elle sert aux sources d'Apple Pascal ; un programme &ea.crit pour OS2-Zero utilise les fonctions de System (Sqrt, Exp, Ln...) et les types Single, Double, Extended. Attention &colon. essay&ea.es sous OS2-Zero, ces fonctions rendent des r&ea.sultats faux (Log2(8.0) = 8, Tan(0.5) = 0.5, XPwrY(2.0, 10.0) = 10) &colon. ne vous y fiez pas.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_SANE.SANE:elink..
:h3 res=1475 id=R_COMPOUND.Compound
:i1.Compound
:p.:hp2.Compound:ehp2. (fonction de l'unit&ea. SANE)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Compound(Taux, N)
:exmp.
:p.:hp7.Description:ehp7.
:p.Int&ea.r&ec.t compos&ea. &colon. (1 + Taux) puissance N.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. SANE d'Apple Pascal (arithm&ea.tique num&ea.rique standard d'Apple), reconnue seulement avec les options --applepascal ou --sane d'OS2PC. Elle sert aux sources d'Apple Pascal ; un programme &ea.crit pour OS2-Zero utilise les fonctions de System (Sqrt, Exp, Ln...) et les types Single, Double, Extended. Attention &colon. essay&ea.es sous OS2-Zero, ces fonctions rendent des r&ea.sultats faux (Log2(8.0) = 8, Tan(0.5) = 0.5, XPwrY(2.0, 10.0) = 10) &colon. ne vous y fiez pas.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_SANE.SANE:elink..
:h3 res=1476 id=R_COPYSIGN.CopySign
:i1.CopySign
:p.:hp2.CopySign:ehp2. (fonction de l'unit&ea. SANE)
:p.:hp7.Syntaxe:ehp7.
:xmp.
CopySign(X, Y)
:exmp.
:p.:hp7.Description:ehp7.
:p.Y avec le signe de X.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. SANE d'Apple Pascal (arithm&ea.tique num&ea.rique standard d'Apple), reconnue seulement avec les options --applepascal ou --sane d'OS2PC. Elle sert aux sources d'Apple Pascal ; un programme &ea.crit pour OS2-Zero utilise les fonctions de System (Sqrt, Exp, Ln...) et les types Single, Double, Extended. Attention &colon. essay&ea.es sous OS2-Zero, ces fonctions rendent des r&ea.sultats faux (Log2(8.0) = 8, Tan(0.5) = 0.5, XPwrY(2.0, 10.0) = 10) &colon. ne vous y fiez pas.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_SANE.SANE:elink..
:h3 res=1477 id=R_CSTR2DEC.CStr2Dec
:i1.CStr2Dec
:p.:hp2.CStr2Dec:ehp2. (proc&ea.dure de l'unit&ea. SANE)
:p.:hp7.Syntaxe:ehp7.
:xmp.
CStr2Dec(S, Var Index, Var D, Var Valide)
:exmp.
:p.:hp7.Description:ehp7.
:p.Idem pour une cha&ic.ne &ag. z&ea.ro terminal.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. SANE d'Apple Pascal (arithm&ea.tique num&ea.rique standard d'Apple), reconnue seulement avec les options --applepascal ou --sane d'OS2PC. Elle sert aux sources d'Apple Pascal ; un programme &ea.crit pour OS2-Zero utilise les fonctions de System (Sqrt, Exp, Ln...) et les types Single, Double, Extended. Attention &colon. essay&ea.es sous OS2-Zero, ces fonctions rendent des r&ea.sultats faux (Log2(8.0) = 8, Tan(0.5) = 0.5, XPwrY(2.0, 10.0) = 10) &colon. ne vous y fiez pas.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_SANE.SANE:elink..
:h3 res=1478 id=R_DEC2NUM.Dec2Num
:i1.Dec2Num
:p.:hp2.Dec2Num:ehp2. (fonction de l'unit&ea. SANE)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Dec2Num(D)
:exmp.
:p.:hp7.Description:ehp7.
:p.Convertit un enregistrement d&ea.cimal en nombre.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. SANE d'Apple Pascal (arithm&ea.tique num&ea.rique standard d'Apple), reconnue seulement avec les options --applepascal ou --sane d'OS2PC. Elle sert aux sources d'Apple Pascal ; un programme &ea.crit pour OS2-Zero utilise les fonctions de System (Sqrt, Exp, Ln...) et les types Single, Double, Extended. Attention &colon. essay&ea.es sous OS2-Zero, ces fonctions rendent des r&ea.sultats faux (Log2(8.0) = 8, Tan(0.5) = 0.5, XPwrY(2.0, 10.0) = 10) &colon. ne vous y fiez pas.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_SANE.SANE:elink..
:h3 res=1479 id=R_DEC2STR.Dec2Str
:i1.Dec2Str
:p.:hp2.Dec2Str:ehp2. (proc&ea.dure de l'unit&ea. SANE)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Dec2Str(Format, D, Var S)
:exmp.
:p.:hp7.Description:ehp7.
:p.Convertit un enregistrement d&ea.cimal en cha&ic.ne.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. SANE d'Apple Pascal (arithm&ea.tique num&ea.rique standard d'Apple), reconnue seulement avec les options --applepascal ou --sane d'OS2PC. Elle sert aux sources d'Apple Pascal ; un programme &ea.crit pour OS2-Zero utilise les fonctions de System (Sqrt, Exp, Ln...) et les types Single, Double, Extended. Attention &colon. essay&ea.es sous OS2-Zero, ces fonctions rendent des r&ea.sultats faux (Log2(8.0) = 8, Tan(0.5) = 0.5, XPwrY(2.0, 10.0) = 10) &colon. ne vous y fiez pas.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_SANE.SANE:elink..
:h3 res=1480 id=R_EXP1.Exp1
:i1.Exp1
:p.:hp2.Exp1:ehp2. (fonction de l'unit&ea. SANE)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Exp1(X)
:exmp.
:p.:hp7.Description:ehp7.
:p.e puissance X moins 1.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. SANE d'Apple Pascal (arithm&ea.tique num&ea.rique standard d'Apple), reconnue seulement avec les options --applepascal ou --sane d'OS2PC. Elle sert aux sources d'Apple Pascal ; un programme &ea.crit pour OS2-Zero utilise les fonctions de System (Sqrt, Exp, Ln...) et les types Single, Double, Extended. Attention &colon. essay&ea.es sous OS2-Zero, ces fonctions rendent des r&ea.sultats faux (Log2(8.0) = 8, Tan(0.5) = 0.5, XPwrY(2.0, 10.0) = 10) &colon. ne vous y fiez pas.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_SANE.SANE:elink..
:h3 res=1481 id=R_EXP2.Exp2
:i1.Exp2
:p.:hp2.Exp2:ehp2. (fonction de l'unit&ea. SANE)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Exp2(X)
:exmp.
:p.:hp7.Description:ehp7.
:p.2 puissance X.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. SANE d'Apple Pascal (arithm&ea.tique num&ea.rique standard d'Apple), reconnue seulement avec les options --applepascal ou --sane d'OS2PC. Elle sert aux sources d'Apple Pascal ; un programme &ea.crit pour OS2-Zero utilise les fonctions de System (Sqrt, Exp, Ln...) et les types Single, Double, Extended. Attention &colon. essay&ea.es sous OS2-Zero, ces fonctions rendent des r&ea.sultats faux (Log2(8.0) = 8, Tan(0.5) = 0.5, XPwrY(2.0, 10.0) = 10) &colon. ne vous y fiez pas.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_SANE.SANE:elink..
:h3 res=1482 id=R_GETENVIRONMENT.GetEnvironment
:i1.GetEnvironment
:p.:hp2.GetEnvironment:ehp2. (proc&ea.dure de l'unit&ea. SANE)
:p.:hp7.Syntaxe:ehp7.
:xmp.
GetEnvironment(Var E)
:exmp.
:p.:hp7.Description:ehp7.
:p.Sauve l'environnement num&ea.rique.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. SANE d'Apple Pascal (arithm&ea.tique num&ea.rique standard d'Apple), reconnue seulement avec les options --applepascal ou --sane d'OS2PC. Elle sert aux sources d'Apple Pascal ; un programme &ea.crit pour OS2-Zero utilise les fonctions de System (Sqrt, Exp, Ln...) et les types Single, Double, Extended. Attention &colon. essay&ea.es sous OS2-Zero, ces fonctions rendent des r&ea.sultats faux (Log2(8.0) = 8, Tan(0.5) = 0.5, XPwrY(2.0, 10.0) = 10) &colon. ne vous y fiez pas.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_SANE.SANE:elink..
:h3 res=1483 id=R_GETHALTVECTOR.GetHaltVector
:i1.GetHaltVector
:p.:hp2.GetHaltVector:ehp2. (fonction de l'unit&ea. SANE)
:p.:hp7.Syntaxe:ehp7.
:xmp.
GetHaltVector
:exmp.
:p.:hp7.Description:ehp7.
:p.Rend l'adresse de la routine d'arr&ec.t.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. SANE d'Apple Pascal (arithm&ea.tique num&ea.rique standard d'Apple), reconnue seulement avec les options --applepascal ou --sane d'OS2PC. Elle sert aux sources d'Apple Pascal ; un programme &ea.crit pour OS2-Zero utilise les fonctions de System (Sqrt, Exp, Ln...) et les types Single, Double, Extended. Attention &colon. essay&ea.es sous OS2-Zero, ces fonctions rendent des r&ea.sultats faux (Log2(8.0) = 8, Tan(0.5) = 0.5, XPwrY(2.0, 10.0) = 10) &colon. ne vous y fiez pas.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_SANE.SANE:elink..
:h3 res=1484 id=R_GETPRECISION.GetPrecision
:i1.GetPrecision
:p.:hp2.GetPrecision:ehp2. (fonction de l'unit&ea. SANE)
:p.:hp7.Syntaxe:ehp7.
:xmp.
GetPrecision
:exmp.
:p.:hp7.Description:ehp7.
:p.Rend la pr&ea.cision des calculs.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. SANE d'Apple Pascal (arithm&ea.tique num&ea.rique standard d'Apple), reconnue seulement avec les options --applepascal ou --sane d'OS2PC. Elle sert aux sources d'Apple Pascal ; un programme &ea.crit pour OS2-Zero utilise les fonctions de System (Sqrt, Exp, Ln...) et les types Single, Double, Extended. Attention &colon. essay&ea.es sous OS2-Zero, ces fonctions rendent des r&ea.sultats faux (Log2(8.0) = 8, Tan(0.5) = 0.5, XPwrY(2.0, 10.0) = 10) &colon. ne vous y fiez pas.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_SANE.SANE:elink..
:h3 res=1485 id=R_GETROUND.GetRound
:i1.GetRound
:p.:hp2.GetRound:ehp2. (fonction de l'unit&ea. SANE)
:p.:hp7.Syntaxe:ehp7.
:xmp.
GetRound
:exmp.
:p.:hp7.Description:ehp7.
:p.Rend le mode d'arrondi.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. SANE d'Apple Pascal (arithm&ea.tique num&ea.rique standard d'Apple), reconnue seulement avec les options --applepascal ou --sane d'OS2PC. Elle sert aux sources d'Apple Pascal ; un programme &ea.crit pour OS2-Zero utilise les fonctions de System (Sqrt, Exp, Ln...) et les types Single, Double, Extended. Attention &colon. essay&ea.es sous OS2-Zero, ces fonctions rendent des r&ea.sultats faux (Log2(8.0) = 8, Tan(0.5) = 0.5, XPwrY(2.0, 10.0) = 10) &colon. ne vous y fiez pas.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_SANE.SANE:elink..
:h3 res=1486 id=R_LN1.Ln1
:i1.Ln1
:p.:hp2.Ln1:ehp2. (fonction de l'unit&ea. SANE)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Ln1(X)
:exmp.
:p.:hp7.Description:ehp7.
:p.ln(1 + X), pr&ea.cis pour X petit.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. SANE d'Apple Pascal (arithm&ea.tique num&ea.rique standard d'Apple), reconnue seulement avec les options --applepascal ou --sane d'OS2PC. Elle sert aux sources d'Apple Pascal ; un programme &ea.crit pour OS2-Zero utilise les fonctions de System (Sqrt, Exp, Ln...) et les types Single, Double, Extended. Attention &colon. essay&ea.es sous OS2-Zero, ces fonctions rendent des r&ea.sultats faux (Log2(8.0) = 8, Tan(0.5) = 0.5, XPwrY(2.0, 10.0) = 10) &colon. ne vous y fiez pas.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_SANE.SANE:elink..
:h3 res=1487 id=R_LOG2.Log2
:i1.Log2
:p.:hp2.Log2:ehp2. (fonction de l'unit&ea. SANE)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Log2(X)
:exmp.
:p.:hp7.Description:ehp7.
:p.Logarithme en base 2.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. SANE d'Apple Pascal (arithm&ea.tique num&ea.rique standard d'Apple), reconnue seulement avec les options --applepascal ou --sane d'OS2PC. Elle sert aux sources d'Apple Pascal ; un programme &ea.crit pour OS2-Zero utilise les fonctions de System (Sqrt, Exp, Ln...) et les types Single, Double, Extended. Attention &colon. essay&ea.es sous OS2-Zero, ces fonctions rendent des r&ea.sultats faux (Log2(8.0) = 8, Tan(0.5) = 0.5, XPwrY(2.0, 10.0) = 10) &colon. ne vous y fiez pas.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_SANE.SANE:elink..
:h3 res=1488 id=R_LOGB.Logb
:i1.Logb
:p.:hp2.Logb:ehp2. (fonction de l'unit&ea. SANE)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Logb(X)
:exmp.
:p.:hp7.Description:ehp7.
:p.Exposant binaire de X.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. SANE d'Apple Pascal (arithm&ea.tique num&ea.rique standard d'Apple), reconnue seulement avec les options --applepascal ou --sane d'OS2PC. Elle sert aux sources d'Apple Pascal ; un programme &ea.crit pour OS2-Zero utilise les fonctions de System (Sqrt, Exp, Ln...) et les types Single, Double, Extended. Attention &colon. essay&ea.es sous OS2-Zero, ces fonctions rendent des r&ea.sultats faux (Log2(8.0) = 8, Tan(0.5) = 0.5, XPwrY(2.0, 10.0) = 10) &colon. ne vous y fiez pas.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_SANE.SANE:elink..
:h3 res=1489 id=R_NAN.NaN
:i1.NaN
:p.:hp2.NaN:ehp2. (fonction de l'unit&ea. SANE)
:p.:hp7.Syntaxe:ehp7.
:xmp.
NaN(Code)
:exmp.
:p.:hp7.Description:ehp7.
:p.Rend un NaN de code donn&ea..
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. SANE d'Apple Pascal (arithm&ea.tique num&ea.rique standard d'Apple), reconnue seulement avec les options --applepascal ou --sane d'OS2PC. Elle sert aux sources d'Apple Pascal ; un programme &ea.crit pour OS2-Zero utilise les fonctions de System (Sqrt, Exp, Ln...) et les types Single, Double, Extended. Attention &colon. essay&ea.es sous OS2-Zero, ces fonctions rendent des r&ea.sultats faux (Log2(8.0) = 8, Tan(0.5) = 0.5, XPwrY(2.0, 10.0) = 10) &colon. ne vous y fiez pas.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_SANE.SANE:elink..
:h3 res=1490 id=R_NEXTDOUBLE.NextDouble
:i1.NextDouble
:p.:hp2.NextDouble:ehp2. (fonction de l'unit&ea. SANE)
:p.:hp7.Syntaxe:ehp7.
:xmp.
NextDouble(X, Y)
:exmp.
:p.:hp7.Description:ehp7.
:p.Double suivant X vers Y.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. SANE d'Apple Pascal (arithm&ea.tique num&ea.rique standard d'Apple), reconnue seulement avec les options --applepascal ou --sane d'OS2PC. Elle sert aux sources d'Apple Pascal ; un programme &ea.crit pour OS2-Zero utilise les fonctions de System (Sqrt, Exp, Ln...) et les types Single, Double, Extended. Attention &colon. essay&ea.es sous OS2-Zero, ces fonctions rendent des r&ea.sultats faux (Log2(8.0) = 8, Tan(0.5) = 0.5, XPwrY(2.0, 10.0) = 10) &colon. ne vous y fiez pas.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_SANE.SANE:elink..
:h3 res=1491 id=R_NEXTEXTENDED.NextExtended
:i1.NextExtended
:p.:hp2.NextExtended:ehp2. (fonction de l'unit&ea. SANE)
:p.:hp7.Syntaxe:ehp7.
:xmp.
NextExtended(X, Y)
:exmp.
:p.:hp7.Description:ehp7.
:p.Extended suivant X vers Y.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. SANE d'Apple Pascal (arithm&ea.tique num&ea.rique standard d'Apple), reconnue seulement avec les options --applepascal ou --sane d'OS2PC. Elle sert aux sources d'Apple Pascal ; un programme &ea.crit pour OS2-Zero utilise les fonctions de System (Sqrt, Exp, Ln...) et les types Single, Double, Extended. Attention &colon. essay&ea.es sous OS2-Zero, ces fonctions rendent des r&ea.sultats faux (Log2(8.0) = 8, Tan(0.5) = 0.5, XPwrY(2.0, 10.0) = 10) &colon. ne vous y fiez pas.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_SANE.SANE:elink..
:h3 res=1492 id=R_NEXTREAL.NextReal
:i1.NextReal
:p.:hp2.NextReal:ehp2. (fonction de l'unit&ea. SANE)
:p.:hp7.Syntaxe:ehp7.
:xmp.
NextReal(X, Y)
:exmp.
:p.:hp7.Description:ehp7.
:p.R&ea.el suivant X dans la direction de Y.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. SANE d'Apple Pascal (arithm&ea.tique num&ea.rique standard d'Apple), reconnue seulement avec les options --applepascal ou --sane d'OS2PC. Elle sert aux sources d'Apple Pascal ; un programme &ea.crit pour OS2-Zero utilise les fonctions de System (Sqrt, Exp, Ln...) et les types Single, Double, Extended. Attention &colon. essay&ea.es sous OS2-Zero, ces fonctions rendent des r&ea.sultats faux (Log2(8.0) = 8, Tan(0.5) = 0.5, XPwrY(2.0, 10.0) = 10) &colon. ne vous y fiez pas.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_SANE.SANE:elink..
:h3 res=1493 id=R_NUM2COMP.Num2Comp
:i1.Num2Comp
:p.:hp2.Num2Comp:ehp2. (fonction de l'unit&ea. SANE)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Num2Comp(X)
:exmp.
:p.:hp7.Description:ehp7.
:p.Convertit en Comp.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. SANE d'Apple Pascal (arithm&ea.tique num&ea.rique standard d'Apple), reconnue seulement avec les options --applepascal ou --sane d'OS2PC. Elle sert aux sources d'Apple Pascal ; un programme &ea.crit pour OS2-Zero utilise les fonctions de System (Sqrt, Exp, Ln...) et les types Single, Double, Extended. Attention &colon. essay&ea.es sous OS2-Zero, ces fonctions rendent des r&ea.sultats faux (Log2(8.0) = 8, Tan(0.5) = 0.5, XPwrY(2.0, 10.0) = 10) &colon. ne vous y fiez pas.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_SANE.SANE:elink..
:h3 res=1494 id=R_NUM2DEC.Num2Dec
:i1.Num2Dec
:p.:hp2.Num2Dec:ehp2. (proc&ea.dure de l'unit&ea. SANE)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Num2Dec(Format, X, Var D)
:exmp.
:p.:hp7.Description:ehp7.
:p.Convertit un nombre en enregistrement d&ea.cimal.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. SANE d'Apple Pascal (arithm&ea.tique num&ea.rique standard d'Apple), reconnue seulement avec les options --applepascal ou --sane d'OS2PC. Elle sert aux sources d'Apple Pascal ; un programme &ea.crit pour OS2-Zero utilise les fonctions de System (Sqrt, Exp, Ln...) et les types Single, Double, Extended. Attention &colon. essay&ea.es sous OS2-Zero, ces fonctions rendent des r&ea.sultats faux (Log2(8.0) = 8, Tan(0.5) = 0.5, XPwrY(2.0, 10.0) = 10) &colon. ne vous y fiez pas.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_SANE.SANE:elink..
:h3 res=1495 id=R_NUM2DOUBLE.Num2Double
:i1.Num2Double
:p.:hp2.Num2Double:ehp2. (fonction de l'unit&ea. SANE)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Num2Double(X)
:exmp.
:p.:hp7.Description:ehp7.
:p.Convertit en Double.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. SANE d'Apple Pascal (arithm&ea.tique num&ea.rique standard d'Apple), reconnue seulement avec les options --applepascal ou --sane d'OS2PC. Elle sert aux sources d'Apple Pascal ; un programme &ea.crit pour OS2-Zero utilise les fonctions de System (Sqrt, Exp, Ln...) et les types Single, Double, Extended. Attention &colon. essay&ea.es sous OS2-Zero, ces fonctions rendent des r&ea.sultats faux (Log2(8.0) = 8, Tan(0.5) = 0.5, XPwrY(2.0, 10.0) = 10) &colon. ne vous y fiez pas.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_SANE.SANE:elink..
:h3 res=1496 id=R_NUM2EXTENDED.Num2Extended
:i1.Num2Extended
:p.:hp2.Num2Extended:ehp2. (fonction de l'unit&ea. SANE)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Num2Extended(X)
:exmp.
:p.:hp7.Description:ehp7.
:p.Convertit en Extended.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. SANE d'Apple Pascal (arithm&ea.tique num&ea.rique standard d'Apple), reconnue seulement avec les options --applepascal ou --sane d'OS2PC. Elle sert aux sources d'Apple Pascal ; un programme &ea.crit pour OS2-Zero utilise les fonctions de System (Sqrt, Exp, Ln...) et les types Single, Double, Extended. Attention &colon. essay&ea.es sous OS2-Zero, ces fonctions rendent des r&ea.sultats faux (Log2(8.0) = 8, Tan(0.5) = 0.5, XPwrY(2.0, 10.0) = 10) &colon. ne vous y fiez pas.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_SANE.SANE:elink..
:h3 res=1497 id=R_NUM2INTEGER.Num2Integer
:i1.Num2Integer
:p.:hp2.Num2Integer:ehp2. (fonction de l'unit&ea. SANE)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Num2Integer(X)
:exmp.
:p.:hp7.Description:ehp7.
:p.Convertit un r&ea.el en Integer.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. SANE d'Apple Pascal (arithm&ea.tique num&ea.rique standard d'Apple), reconnue seulement avec les options --applepascal ou --sane d'OS2PC. Elle sert aux sources d'Apple Pascal ; un programme &ea.crit pour OS2-Zero utilise les fonctions de System (Sqrt, Exp, Ln...) et les types Single, Double, Extended. Attention &colon. essay&ea.es sous OS2-Zero, ces fonctions rendent des r&ea.sultats faux (Log2(8.0) = 8, Tan(0.5) = 0.5, XPwrY(2.0, 10.0) = 10) &colon. ne vous y fiez pas.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_SANE.SANE:elink..
:h3 res=1498 id=R_NUM2LONGINT.Num2LongInt
:i1.Num2LongInt
:p.:hp2.Num2LongInt:ehp2. (fonction de l'unit&ea. SANE)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Num2LongInt(X)
:exmp.
:p.:hp7.Description:ehp7.
:p.Convertit un r&ea.el en LongInt.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. SANE d'Apple Pascal (arithm&ea.tique num&ea.rique standard d'Apple), reconnue seulement avec les options --applepascal ou --sane d'OS2PC. Elle sert aux sources d'Apple Pascal ; un programme &ea.crit pour OS2-Zero utilise les fonctions de System (Sqrt, Exp, Ln...) et les types Single, Double, Extended. Attention &colon. essay&ea.es sous OS2-Zero, ces fonctions rendent des r&ea.sultats faux (Log2(8.0) = 8, Tan(0.5) = 0.5, XPwrY(2.0, 10.0) = 10) &colon. ne vous y fiez pas.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_SANE.SANE:elink..
:h3 res=1499 id=R_NUM2REAL.Num2Real
:i1.Num2Real
:p.:hp2.Num2Real:ehp2. (fonction de l'unit&ea. SANE)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Num2Real(X)
:exmp.
:p.:hp7.Description:ehp7.
:p.Convertit en Real.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. SANE d'Apple Pascal (arithm&ea.tique num&ea.rique standard d'Apple), reconnue seulement avec les options --applepascal ou --sane d'OS2PC. Elle sert aux sources d'Apple Pascal ; un programme &ea.crit pour OS2-Zero utilise les fonctions de System (Sqrt, Exp, Ln...) et les types Single, Double, Extended. Attention &colon. essay&ea.es sous OS2-Zero, ces fonctions rendent des r&ea.sultats faux (Log2(8.0) = 8, Tan(0.5) = 0.5, XPwrY(2.0, 10.0) = 10) &colon. ne vous y fiez pas.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_SANE.SANE:elink..
:h3 res=1500 id=R_NUM2STR.Num2Str
:i1.Num2Str
:p.:hp2.Num2Str:ehp2. (proc&ea.dure de l'unit&ea. SANE)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Num2Str(Format, X, Var S)
:exmp.
:p.:hp7.Description:ehp7.
:p.Convertit un nombre en cha&ic.ne d&ea.cimale.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. SANE d'Apple Pascal (arithm&ea.tique num&ea.rique standard d'Apple), reconnue seulement avec les options --applepascal ou --sane d'OS2PC. Elle sert aux sources d'Apple Pascal ; un programme &ea.crit pour OS2-Zero utilise les fonctions de System (Sqrt, Exp, Ln...) et les types Single, Double, Extended. Attention &colon. essay&ea.es sous OS2-Zero, ces fonctions rendent des r&ea.sultats faux (Log2(8.0) = 8, Tan(0.5) = 0.5, XPwrY(2.0, 10.0) = 10) &colon. ne vous y fiez pas.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_SANE.SANE:elink..
:h3 res=1501 id=R_PROCENTRY.ProcEntry
:i1.ProcEntry
:p.:hp2.ProcEntry:ehp2. (proc&ea.dure de l'unit&ea. SANE)
:p.:hp7.Syntaxe:ehp7.
:xmp.
ProcEntry(Var E)
:exmp.
:p.:hp7.Description:ehp7.
:p.Sauve l'environnement et le remet par d&ea.faut.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. SANE d'Apple Pascal (arithm&ea.tique num&ea.rique standard d'Apple), reconnue seulement avec les options --applepascal ou --sane d'OS2PC. Elle sert aux sources d'Apple Pascal ; un programme &ea.crit pour OS2-Zero utilise les fonctions de System (Sqrt, Exp, Ln...) et les types Single, Double, Extended. Attention &colon. essay&ea.es sous OS2-Zero, ces fonctions rendent des r&ea.sultats faux (Log2(8.0) = 8, Tan(0.5) = 0.5, XPwrY(2.0, 10.0) = 10) &colon. ne vous y fiez pas.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_SANE.SANE:elink..
:h3 res=1502 id=R_PROCEXIT.ProcExit
:i1.ProcExit
:p.:hp2.ProcExit:ehp2. (proc&ea.dure de l'unit&ea. SANE)
:p.:hp7.Syntaxe:ehp7.
:xmp.
ProcExit(E)
:exmp.
:p.:hp7.Description:ehp7.
:p.Restaure l'environnement et l&eg.ve les exceptions en attente.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. SANE d'Apple Pascal (arithm&ea.tique num&ea.rique standard d'Apple), reconnue seulement avec les options --applepascal ou --sane d'OS2PC. Elle sert aux sources d'Apple Pascal ; un programme &ea.crit pour OS2-Zero utilise les fonctions de System (Sqrt, Exp, Ln...) et les types Single, Double, Extended. Attention &colon. essay&ea.es sous OS2-Zero, ces fonctions rendent des r&ea.sultats faux (Log2(8.0) = 8, Tan(0.5) = 0.5, XPwrY(2.0, 10.0) = 10) &colon. ne vous y fiez pas.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_SANE.SANE:elink..
:h3 res=1503 id=R_RANDOMX.RandomX
:i1.RandomX
:p.:hp2.RandomX:ehp2. (fonction de l'unit&ea. SANE)
:p.:hp7.Syntaxe:ehp7.
:xmp.
RandomX(Var Graine)
:exmp.
:p.:hp7.Description:ehp7.
:p.Nombre pseudo-al&ea.atoire de SANE.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. SANE d'Apple Pascal (arithm&ea.tique num&ea.rique standard d'Apple), reconnue seulement avec les options --applepascal ou --sane d'OS2PC. Elle sert aux sources d'Apple Pascal ; un programme &ea.crit pour OS2-Zero utilise les fonctions de System (Sqrt, Exp, Ln...) et les types Single, Double, Extended. Attention &colon. essay&ea.es sous OS2-Zero, ces fonctions rendent des r&ea.sultats faux (Log2(8.0) = 8, Tan(0.5) = 0.5, XPwrY(2.0, 10.0) = 10) &colon. ne vous y fiez pas.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_SANE.SANE:elink..
:h3 res=1504 id=R_RELATION.Relation
:i1.Relation
:p.:hp2.Relation:ehp2. (fonction de l'unit&ea. SANE)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Relation(X, Y)
:exmp.
:p.:hp7.Description:ehp7.
:p.Relation entre deux r&ea.els (GreaterThan, LessThan, EqualTo, Unordered).
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. SANE d'Apple Pascal (arithm&ea.tique num&ea.rique standard d'Apple), reconnue seulement avec les options --applepascal ou --sane d'OS2PC. Elle sert aux sources d'Apple Pascal ; un programme &ea.crit pour OS2-Zero utilise les fonctions de System (Sqrt, Exp, Ln...) et les types Single, Double, Extended. Attention &colon. essay&ea.es sous OS2-Zero, ces fonctions rendent des r&ea.sultats faux (Log2(8.0) = 8, Tan(0.5) = 0.5, XPwrY(2.0, 10.0) = 10) &colon. ne vous y fiez pas.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_SANE.SANE:elink..
:h3 res=1505 id=R_REMAINDER.Remainder
:i1.Remainder
:p.:hp2.Remainder:ehp2. (fonction de l'unit&ea. SANE)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Remainder(X, Y, Var Quotient)
:exmp.
:p.:hp7.Description:ehp7.
:p.Reste IEEE de X / Y.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. SANE d'Apple Pascal (arithm&ea.tique num&ea.rique standard d'Apple), reconnue seulement avec les options --applepascal ou --sane d'OS2PC. Elle sert aux sources d'Apple Pascal ; un programme &ea.crit pour OS2-Zero utilise les fonctions de System (Sqrt, Exp, Ln...) et les types Single, Double, Extended. Attention &colon. essay&ea.es sous OS2-Zero, ces fonctions rendent des r&ea.sultats faux (Log2(8.0) = 8, Tan(0.5) = 0.5, XPwrY(2.0, 10.0) = 10) &colon. ne vous y fiez pas.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_SANE.SANE:elink..
:h3 res=1506 id=R_RINT.Rint
:i1.Rint
:p.:hp2.Rint:ehp2. (fonction de l'unit&ea. SANE)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Rint(X)
:exmp.
:p.:hp7.Description:ehp7.
:p.Arrondit &ag. l'entier selon le mode d'arrondi.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. SANE d'Apple Pascal (arithm&ea.tique num&ea.rique standard d'Apple), reconnue seulement avec les options --applepascal ou --sane d'OS2PC. Elle sert aux sources d'Apple Pascal ; un programme &ea.crit pour OS2-Zero utilise les fonctions de System (Sqrt, Exp, Ln...) et les types Single, Double, Extended. Attention &colon. essay&ea.es sous OS2-Zero, ces fonctions rendent des r&ea.sultats faux (Log2(8.0) = 8, Tan(0.5) = 0.5, XPwrY(2.0, 10.0) = 10) &colon. ne vous y fiez pas.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_SANE.SANE:elink..
:h3 res=1507 id=R_SCALB.Scalb
:i1.Scalb
:p.:hp2.Scalb:ehp2. (fonction de l'unit&ea. SANE)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Scalb(N, X)
:exmp.
:p.:hp7.Description:ehp7.
:p.X multipli&ea. par 2 puissance N.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. SANE d'Apple Pascal (arithm&ea.tique num&ea.rique standard d'Apple), reconnue seulement avec les options --applepascal ou --sane d'OS2PC. Elle sert aux sources d'Apple Pascal ; un programme &ea.crit pour OS2-Zero utilise les fonctions de System (Sqrt, Exp, Ln...) et les types Single, Double, Extended. Attention &colon. essay&ea.es sous OS2-Zero, ces fonctions rendent des r&ea.sultats faux (Log2(8.0) = 8, Tan(0.5) = 0.5, XPwrY(2.0, 10.0) = 10) &colon. ne vous y fiez pas.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_SANE.SANE:elink..
:h3 res=1508 id=R_SETENVIRONMENT.SetEnvironment
:i1.SetEnvironment
:p.:hp2.SetEnvironment:ehp2. (proc&ea.dure de l'unit&ea. SANE)
:p.:hp7.Syntaxe:ehp7.
:xmp.
SetEnvironment(E)
:exmp.
:p.:hp7.Description:ehp7.
:p.Restaure l'environnement num&ea.rique.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. SANE d'Apple Pascal (arithm&ea.tique num&ea.rique standard d'Apple), reconnue seulement avec les options --applepascal ou --sane d'OS2PC. Elle sert aux sources d'Apple Pascal ; un programme &ea.crit pour OS2-Zero utilise les fonctions de System (Sqrt, Exp, Ln...) et les types Single, Double, Extended. Attention &colon. essay&ea.es sous OS2-Zero, ces fonctions rendent des r&ea.sultats faux (Log2(8.0) = 8, Tan(0.5) = 0.5, XPwrY(2.0, 10.0) = 10) &colon. ne vous y fiez pas.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_SANE.SANE:elink..
:h3 res=1509 id=R_SETEXCEPTION.SetException
:i1.SetException
:p.:hp2.SetException:ehp2. (proc&ea.dure de l'unit&ea. SANE)
:p.:hp7.Syntaxe:ehp7.
:xmp.
SetException(E, Etat)
:exmp.
:p.:hp7.Description:ehp7.
:p.L&eg.ve ou efface une exception (Invalid, Underflow, Overflow, DivByZero, Inexact).
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. SANE d'Apple Pascal (arithm&ea.tique num&ea.rique standard d'Apple), reconnue seulement avec les options --applepascal ou --sane d'OS2PC. Elle sert aux sources d'Apple Pascal ; un programme &ea.crit pour OS2-Zero utilise les fonctions de System (Sqrt, Exp, Ln...) et les types Single, Double, Extended. Attention &colon. essay&ea.es sous OS2-Zero, ces fonctions rendent des r&ea.sultats faux (Log2(8.0) = 8, Tan(0.5) = 0.5, XPwrY(2.0, 10.0) = 10) &colon. ne vous y fiez pas.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_SANE.SANE:elink..
:h3 res=1510 id=R_SETHALT.SetHalt
:i1.SetHalt
:p.:hp2.SetHalt:ehp2. (proc&ea.dure de l'unit&ea. SANE)
:p.:hp7.Syntaxe:ehp7.
:xmp.
SetHalt(E, Etat)
:exmp.
:p.:hp7.Description:ehp7.
:p.Arr&ec.te ou non le programme sur une exception.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. SANE d'Apple Pascal (arithm&ea.tique num&ea.rique standard d'Apple), reconnue seulement avec les options --applepascal ou --sane d'OS2PC. Elle sert aux sources d'Apple Pascal ; un programme &ea.crit pour OS2-Zero utilise les fonctions de System (Sqrt, Exp, Ln...) et les types Single, Double, Extended. Attention &colon. essay&ea.es sous OS2-Zero, ces fonctions rendent des r&ea.sultats faux (Log2(8.0) = 8, Tan(0.5) = 0.5, XPwrY(2.0, 10.0) = 10) &colon. ne vous y fiez pas.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_SANE.SANE:elink..
:h3 res=1511 id=R_SETHALTVECTOR.SetHaltVector
:i1.SetHaltVector
:p.:hp2.SetHaltVector:ehp2. (proc&ea.dure de l'unit&ea. SANE)
:p.:hp7.Syntaxe:ehp7.
:xmp.
SetHaltVector(P)
:exmp.
:p.:hp7.Description:ehp7.
:p.Change la routine d'arr&ec.t.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. SANE d'Apple Pascal (arithm&ea.tique num&ea.rique standard d'Apple), reconnue seulement avec les options --applepascal ou --sane d'OS2PC. Elle sert aux sources d'Apple Pascal ; un programme &ea.crit pour OS2-Zero utilise les fonctions de System (Sqrt, Exp, Ln...) et les types Single, Double, Extended. Attention &colon. essay&ea.es sous OS2-Zero, ces fonctions rendent des r&ea.sultats faux (Log2(8.0) = 8, Tan(0.5) = 0.5, XPwrY(2.0, 10.0) = 10) &colon. ne vous y fiez pas.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_SANE.SANE:elink..
:h3 res=1512 id=R_SETPRECISION.SetPrecision
:i1.SetPrecision
:p.:hp2.SetPrecision:ehp2. (proc&ea.dure de l'unit&ea. SANE)
:p.:hp7.Syntaxe:ehp7.
:xmp.
SetPrecision(P)
:exmp.
:p.:hp7.Description:ehp7.
:p.Choisit la pr&ea.cision des calculs.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. SANE d'Apple Pascal (arithm&ea.tique num&ea.rique standard d'Apple), reconnue seulement avec les options --applepascal ou --sane d'OS2PC. Elle sert aux sources d'Apple Pascal ; un programme &ea.crit pour OS2-Zero utilise les fonctions de System (Sqrt, Exp, Ln...) et les types Single, Double, Extended. Attention &colon. essay&ea.es sous OS2-Zero, ces fonctions rendent des r&ea.sultats faux (Log2(8.0) = 8, Tan(0.5) = 0.5, XPwrY(2.0, 10.0) = 10) &colon. ne vous y fiez pas.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_SANE.SANE:elink..
:h3 res=1513 id=R_SETROUND.SetRound
:i1.SetRound
:p.:hp2.SetRound:ehp2. (proc&ea.dure de l'unit&ea. SANE)
:p.:hp7.Syntaxe:ehp7.
:xmp.
SetRound(Mode)
:exmp.
:p.:hp7.Description:ehp7.
:p.Choisit le mode d'arrondi.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. SANE d'Apple Pascal (arithm&ea.tique num&ea.rique standard d'Apple), reconnue seulement avec les options --applepascal ou --sane d'OS2PC. Elle sert aux sources d'Apple Pascal ; un programme &ea.crit pour OS2-Zero utilise les fonctions de System (Sqrt, Exp, Ln...) et les types Single, Double, Extended. Attention &colon. essay&ea.es sous OS2-Zero, ces fonctions rendent des r&ea.sultats faux (Log2(8.0) = 8, Tan(0.5) = 0.5, XPwrY(2.0, 10.0) = 10) &colon. ne vous y fiez pas.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_SANE.SANE:elink..
:h3 res=1514 id=R_SIGNNUM.SignNum
:i1.SignNum
:p.:hp2.SignNum:ehp2. (fonction de l'unit&ea. SANE)
:p.:hp7.Syntaxe:ehp7.
:xmp.
SignNum(X)
:exmp.
:p.:hp7.Description:ehp7.
:p.0 si X est positif, 1 s'il est n&ea.gatif.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. SANE d'Apple Pascal (arithm&ea.tique num&ea.rique standard d'Apple), reconnue seulement avec les options --applepascal ou --sane d'OS2PC. Elle sert aux sources d'Apple Pascal ; un programme &ea.crit pour OS2-Zero utilise les fonctions de System (Sqrt, Exp, Ln...) et les types Single, Double, Extended. Attention &colon. essay&ea.es sous OS2-Zero, ces fonctions rendent des r&ea.sultats faux (Log2(8.0) = 8, Tan(0.5) = 0.5, XPwrY(2.0, 10.0) = 10) &colon. ne vous y fiez pas.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_SANE.SANE:elink..
:h3 res=1515 id=R_STR2DEC.Str2Dec
:i1.Str2Dec
:p.:hp2.Str2Dec:ehp2. (proc&ea.dure de l'unit&ea. SANE)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Str2Dec(S, Var Index, Var D, Var Valide)
:exmp.
:p.:hp7.Description:ehp7.
:p.Analyse une cha&ic.ne d&ea.cimale.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. SANE d'Apple Pascal (arithm&ea.tique num&ea.rique standard d'Apple), reconnue seulement avec les options --applepascal ou --sane d'OS2PC. Elle sert aux sources d'Apple Pascal ; un programme &ea.crit pour OS2-Zero utilise les fonctions de System (Sqrt, Exp, Ln...) et les types Single, Double, Extended. Attention &colon. essay&ea.es sous OS2-Zero, ces fonctions rendent des r&ea.sultats faux (Log2(8.0) = 8, Tan(0.5) = 0.5, XPwrY(2.0, 10.0) = 10) &colon. ne vous y fiez pas.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_SANE.SANE:elink..
:h3 res=1516 id=R_STR2NUM.Str2Num
:i1.Str2Num
:p.:hp2.Str2Num:ehp2. (fonction de l'unit&ea. SANE)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Str2Num(S)
:exmp.
:p.:hp7.Description:ehp7.
:p.Convertit une cha&ic.ne d&ea.cimale en nombre.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. SANE d'Apple Pascal (arithm&ea.tique num&ea.rique standard d'Apple), reconnue seulement avec les options --applepascal ou --sane d'OS2PC. Elle sert aux sources d'Apple Pascal ; un programme &ea.crit pour OS2-Zero utilise les fonctions de System (Sqrt, Exp, Ln...) et les types Single, Double, Extended. Attention &colon. essay&ea.es sous OS2-Zero, ces fonctions rendent des r&ea.sultats faux (Log2(8.0) = 8, Tan(0.5) = 0.5, XPwrY(2.0, 10.0) = 10) &colon. ne vous y fiez pas.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_SANE.SANE:elink..
:h3 res=1517 id=R_TAN.Tan
:i1.Tan
:p.:hp2.Tan:ehp2. (fonction de l'unit&ea. SANE)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Tan(X)
:exmp.
:p.:hp7.Description:ehp7.
:p.Tangente de X (radians).
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. SANE d'Apple Pascal (arithm&ea.tique num&ea.rique standard d'Apple), reconnue seulement avec les options --applepascal ou --sane d'OS2PC. Elle sert aux sources d'Apple Pascal ; un programme &ea.crit pour OS2-Zero utilise les fonctions de System (Sqrt, Exp, Ln...) et les types Single, Double, Extended. Attention &colon. essay&ea.es sous OS2-Zero, ces fonctions rendent des r&ea.sultats faux (Log2(8.0) = 8, Tan(0.5) = 0.5, XPwrY(2.0, 10.0) = 10) &colon. ne vous y fiez pas.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_SANE.SANE:elink..
:h3 res=1518 id=R_TESTEXCEPTION.TestException
:i1.TestException
:p.:hp2.TestException:ehp2. (fonction de l'unit&ea. SANE)
:p.:hp7.Syntaxe:ehp7.
:xmp.
TestException(E)
:exmp.
:p.:hp7.Description:ehp7.
:p.Rend l'&ea.tat d'une exception.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. SANE d'Apple Pascal (arithm&ea.tique num&ea.rique standard d'Apple), reconnue seulement avec les options --applepascal ou --sane d'OS2PC. Elle sert aux sources d'Apple Pascal ; un programme &ea.crit pour OS2-Zero utilise les fonctions de System (Sqrt, Exp, Ln...) et les types Single, Double, Extended. Attention &colon. essay&ea.es sous OS2-Zero, ces fonctions rendent des r&ea.sultats faux (Log2(8.0) = 8, Tan(0.5) = 0.5, XPwrY(2.0, 10.0) = 10) &colon. ne vous y fiez pas.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_SANE.SANE:elink..
:h3 res=1519 id=R_TESTHALT.TestHalt
:i1.TestHalt
:p.:hp2.TestHalt:ehp2. (fonction de l'unit&ea. SANE)
:p.:hp7.Syntaxe:ehp7.
:xmp.
TestHalt(E)
:exmp.
:p.:hp7.Description:ehp7.
:p.Rend l'&ea.tat d'arr&ec.t d'une exception.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. SANE d'Apple Pascal (arithm&ea.tique num&ea.rique standard d'Apple), reconnue seulement avec les options --applepascal ou --sane d'OS2PC. Elle sert aux sources d'Apple Pascal ; un programme &ea.crit pour OS2-Zero utilise les fonctions de System (Sqrt, Exp, Ln...) et les types Single, Double, Extended. Attention &colon. essay&ea.es sous OS2-Zero, ces fonctions rendent des r&ea.sultats faux (Log2(8.0) = 8, Tan(0.5) = 0.5, XPwrY(2.0, 10.0) = 10) &colon. ne vous y fiez pas.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_SANE.SANE:elink..
:h3 res=1520 id=R_XPWRI.XPwrI
:i1.XPwrI
:p.:hp2.XPwrI:ehp2. (fonction de l'unit&ea. SANE)
:p.:hp7.Syntaxe:ehp7.
:xmp.
XPwrI(X, I)
:exmp.
:p.:hp7.Description:ehp7.
:p.X puissance enti&eg.re I.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. SANE d'Apple Pascal (arithm&ea.tique num&ea.rique standard d'Apple), reconnue seulement avec les options --applepascal ou --sane d'OS2PC. Elle sert aux sources d'Apple Pascal ; un programme &ea.crit pour OS2-Zero utilise les fonctions de System (Sqrt, Exp, Ln...) et les types Single, Double, Extended. Attention &colon. essay&ea.es sous OS2-Zero, ces fonctions rendent des r&ea.sultats faux (Log2(8.0) = 8, Tan(0.5) = 0.5, XPwrY(2.0, 10.0) = 10) &colon. ne vous y fiez pas.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_SANE.SANE:elink..
:h3 res=1521 id=R_XPWRY.XPwrY
:i1.XPwrY
:p.:hp2.XPwrY:ehp2. (fonction de l'unit&ea. SANE)
:p.:hp7.Syntaxe:ehp7.
:xmp.
XPwrY(X, Y)
:exmp.
:p.:hp7.Description:ehp7.
:p.X puissance Y.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. SANE d'Apple Pascal (arithm&ea.tique num&ea.rique standard d'Apple), reconnue seulement avec les options --applepascal ou --sane d'OS2PC. Elle sert aux sources d'Apple Pascal ; un programme &ea.crit pour OS2-Zero utilise les fonctions de System (Sqrt, Exp, Ln...) et les types Single, Double, Extended. Attention &colon. essay&ea.es sous OS2-Zero, ces fonctions rendent des r&ea.sultats faux (Log2(8.0) = 8, Tan(0.5) = 0.5, XPwrY(2.0, 10.0) = 10) &colon. ne vous y fiez pas.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_SANE.SANE:elink..
:h2 res=1522 id=U_TRANSCEND.Unit&ea. Transcend
:i1.Transcend
:i1.Unit&ea. Transcend
:p.L'unit&ea. :hp2.TRANSCEND:ehp2. d'Apple Pascal (fonctions transcendantes). Reconnue seulement avec l'option :hp2.--applepascal:ehp2. (et pas avec --sane).
:p.:hp7.Proc&ea.dures et fonctions (3):ehp7.
:p.:link reftype=hd refid=R_ATAN.ATan:elink., :link reftype=hd refid=R_LOG.Log:elink., :link reftype=hd refid=R_PWROFTEN.PwrOfTen:elink..
:h3 res=1523 id=R_ATAN.ATan
:i1.ATan
:p.:hp2.ATan:ehp2. (fonction de l'unit&ea. Transcend)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function ATan(X &colon. Real) &colon. Real;
:exmp.
:p.:hp7.Description:ehp7.
:p.Arc tangente (comme ArcTan).
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. TRANSCEND d'Apple Pascal, reconnue seulement avec l'option --applepascal (sans --sane).
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_TRANSCEND.Transcend:elink..
:h3 res=1524 id=R_LOG.Log
:i1.Log
:p.:hp2.Log:ehp2. (fonction de l'unit&ea. Transcend)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function Log(X &colon. Real) &colon. Real;
:exmp.
:p.:hp7.Description:ehp7.
:p.Logarithme d&ea.cimal (base 10).
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. TRANSCEND d'Apple Pascal, reconnue seulement avec l'option --applepascal (sans --sane).
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_TRANSCEND.Transcend:elink..
:h3 res=1525 id=R_PWROFTEN.PwrOfTen
:i1.PwrOfTen
:p.:hp2.PwrOfTen:ehp2. (fonction de l'unit&ea. Transcend)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Function PwrOfTen(N &colon. Integer) &colon. Real;
:exmp.
:p.:hp7.Description:ehp7.
:p.10 puissance N.
:p.:hp7.Sous OS2-Zero:ehp7.
:p.Unit&ea. TRANSCEND d'Apple Pascal, reconnue seulement avec l'option --applepascal (sans --sane).
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=U_TRANSCEND.Transcend:elink..
:h1 res=1526 id=T_TYPES_DE_DONN_ES.Types de donn&ea.es
:i1.Types de donn&ea.es
:i1.SizeOf (tailles)
:i1.Taille des types
:p.Tailles et bornes :hp2.sous OS2-Zero:ehp2. (v&ea.rifi&ea.es par SizeOf, Low et High dans un programme -COS2) &colon.
:table cols='14 14 28'.
:row.
:c.:hp2.Type:ehp2.
:c.:hp2.Octets:ehp2.
:c.:hp2.Valeurs:ehp2.
:row.
:c.:link reftype=hd refid=T_INTEGER.Integer:elink.
:c.2 (4 en OBJFPC)
:c.-32768..32767
:row.
:c.:link reftype=hd refid=T_SHORTINT.ShortInt:elink.
:c.1
:c.-128..127
:row.
:c.:link reftype=hd refid=T_SMALLINT.SmallInt:elink.
:c.2
:c.-32768..32767
:row.
:c.:link reftype=hd refid=T_LONGINT.LongInt:elink.
:c.4
:c.-2147483648..2147483647
:row.
:c.:link reftype=hd refid=T_INT64.Int64:elink.
:c.8
:c.-9.2E18..9.2E18
:row.
:c.:link reftype=hd refid=T_BYTE.Byte:elink.
:c.1
:c.0..255
:row.
:c.:link reftype=hd refid=T_WORD.Word:elink.
:c.2
:c.0..65535
:row.
:c.:link reftype=hd refid=T_LONGWORD.LongWord:elink.
:c.4
:c.0..4294967295
:row.
:c.:link reftype=hd refid=T_QWORD.QWord:elink.
:c.8
:c.0..1.8E19
:row.
:c.:link reftype=hd refid=T_REAL.Real:elink.
:c.8
:c.5.0E-324..1.7E308
:row.
:c.:link reftype=hd refid=T_SINGLE.Single:elink.
:c.4
:c.1.5E-45..3.4E38
:row.
:c.:link reftype=hd refid=T_DOUBLE.Double:elink.
:c.8
:c.5.0E-324..1.7E308
:row.
:c.:link reftype=hd refid=T_EXTENDED.Extended:elink.
:c.10
:c.3.6E-4951..1.1E4932
:row.
:c.:link reftype=hd refid=T_COMP.Comp:elink.
:c.8
:c.entiers de 64 bits
:row.
:c.:link reftype=hd refid=T_BOOLEAN.Boolean:elink.
:c.1
:c.False, True
:row.
:c.:link reftype=hd refid=T_CHAR.Char:elink.
:c.1
:c.#0..#255
:row.
:c.:link reftype=hd refid=T_STRING__TYPE_.String:elink.
:c.256
:c.0 &ag. 255 caract&eg.res
:row.
:c.:link reftype=hd refid=T_ANSISTRING.AnsiString:elink.
:c.4 (pointeur)
:c.sans limite
:row.
:c.:link reftype=hd refid=T_PCHAR.PChar:elink.
:c.4
:c.adresse
:row.
:c.:link reftype=hd refid=T_POINTER.Pointer:elink.
:c.4
:c.adresse
:row.
:c.:link reftype=hd refid=T_TEXT.Text:elink.
:c.552
:c.fichier texte
:row.
:c.:link reftype=hd refid=T_FILE__TYPE_.File:elink.
:c.552
:c.fichier
:row.
:c.:link reftype=hd refid=T_ENSEMBLES.Set Of:elink.
:c.32
:c.256 &ea.l&ea.ments
:row.
:c.:link reftype=hd refid=T_TYPES__NUM_R_S.&ea.num&ea.r&ea.:elink.
:c.4
:c.0..n-1
:etable.
:p.Les types structur&ea.s &colon. :link reftype=hd refid=T_TYPES__NUM_R_S.Types &ea.num&ea.r&ea.s:elink., :link reftype=hd refid=T_TYPES_INTERVALLES.Types intervalles:elink., :link reftype=hd refid=T_TABLEAUX.Tableaux:elink., :link reftype=hd refid=T_ENREGISTREMENTS.Enregistrements:elink., :link reftype=hd refid=T_ENSEMBLES.Ensembles:elink., :link reftype=hd refid=T_TYPES_PROC_DURAUX.Types proc&ea.duraux:elink., :link reftype=hd refid=T_POINTER.Pointer:elink., :link reftype=hd refid=T_FILE__TYPE_.File:elink., :link reftype=hd refid=T_TEXT.Text:elink..
:p.Types des unit&ea.s &colon. :link reftype=hd refid=T_SEARCHREC.SearchRec:elink., :link reftype=hd refid=T_DATETIME.DateTime:elink., :link reftype=hd refid=T_REGISTERS.Registers:elink., :link reftype=hd refid=T_PATHSTR.PathStr:elink., :link reftype=hd refid=T__VIDEOCONFIG._VideoConfig:elink..
:p.Les types TextRec, FileRec, TObject, PString, TSearchRec et TDateTime de Turbo Pascal ne sont pas pr&ea.d&ea.finis.
:h2 res=1527 id=T_INTEGER.Integer
:i1.Integer
:p.:hp2.Integer:ehp2. &colon. type entier.
:dl tsize=22 break=fit.
:dt.Taille
:dd.2 octets (4 octets en {$MODE OBJFPC} ou {$MODE DELPHI})
:dt.Valeurs
:dd.-32768 &ag. 32767 (MaxInt)
:edl.
:p.Le type entier de Turbo Pascal. Attention &colon. sous OS2-Zero, Integer reste sur 16 bits (comme dans Turbo Pascal) ; avec {$R+} (par d&ea.faut), d&ea.passer 32767 arr&ec.te le programme (erreur 201). Pour les compteurs, les tailles de fichiers, les adresses et les param&eg.tres de l'API d'OS/2, utilisez :hp2.LongInt:ehp2.. En mode OBJFPC ou DELPHI, Integer devient un entier de 32 bits.
:p.:hp7.Exemple:ehp7.
:xmp.
Var I &colon. Integer;
Begin
  I &colon.= MaxInt;      { 32767 }
  WriteLn(I, ' ', Low(Integer));   { 32767 -32768 }
End.
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=T_LONGINT.LongInt:elink., :link reftype=hd refid=T_SMALLINT.SmallInt:elink., :link reftype=hd refid=T_WORD.Word:elink., :link reftype=hd refid=C_MAXINT.MaxInt:elink., :link reftype=hd refid=D__R.$R:elink..
:h2 res=1528 id=T_SHORTINT.ShortInt
:i1.ShortInt
:p.:hp2.ShortInt:ehp2. &colon. type entier.
:dl tsize=22 break=fit.
:dt.Taille
:dd.1 octet
:dt.Valeurs
:dd.-128 &ag. 127
:edl.
:p.Entier sign&ea. sur 8 bits.
:p.:hp7.Exemple:ehp7.
:xmp.
Var Delta &colon. ShortInt;
Begin Delta &colon.= -5; End.
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=T_BYTE.Byte:elink., :link reftype=hd refid=T_INTEGER.Integer:elink..
:h2 res=1529 id=T_SMALLINT.SmallInt
:i1.SmallInt
:p.:hp2.SmallInt:ehp2. &colon. type entier.
:dl tsize=22 break=fit.
:dt.Taille
:dd.2 octets
:dt.Valeurs
:dd.-32768 &ag. 32767
:edl.
:p.Entier sign&ea. de 16 bits de Free Pascal ; ne change pas de taille selon le mode (contrairement &ag. Integer).
:p.:hp7.Exemple:ehp7.
:xmp.
Var S &colon. SmallInt;
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=T_INTEGER.Integer:elink., :link reftype=hd refid=T_WORD.Word:elink..
:h2 res=1530 id=T_LONGINT.LongInt
:i1.LongInt
:p.:hp2.LongInt:ehp2. &colon. type entier.
:dl tsize=22 break=fit.
:dt.Taille
:dd.4 octets
:dt.Valeurs
:dd.-2147483648 &ag. 2147483647 (MaxLongInt)
:edl.
:p.Le type entier &ag. privil&ea.gier sous OS2-Zero &colon. c'est la taille naturelle du processeur (32 bits), celle des registres, des pointeurs et de tous les param&eg.tres de l'API d'OS/2 (descripteurs de fen&ec.tres, adresses pass&ea.es par LongInt(@Variable), codes de retour). Les calculs entiers se font sur 32 bits.
:p.:hp7.Exemple:ehp7.
:xmp.
Var Taille &colon. LongInt;
Begin
  Taille &colon.= 1024 * 1024 * 64;
  WriteLn(Taille);   { 67108864 }
End.
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=T_INTEGER.Integer:elink., :link reftype=hd refid=T_INT64.Int64:elink., :link reftype=hd refid=T_LONGWORD.LongWord:elink., :link reftype=hd refid=C_MAXLONGINT.MaxLongInt:elink..
:h2 res=1531 id=T_INT64.Int64
:i1.Int64
:p.:hp2.Int64:ehp2. &colon. type entier.
:dl tsize=22 break=fit.
:dt.Taille
:dd.8 octets
:dt.Valeurs
:dd.-9223372036854775808 &ag. 9223372036854775807
:edl.
:p.Entier sign&ea. de 64 bits. Les quatre op&ea.rations, la comparaison et Write sont disponibles.
:p.:hp7.Exemple:ehp7.
:xmp.
Var Gros &colon. Int64;
Begin
  Gros &colon.= 9000000000;
  Gros &colon.= Gros * 3;
  WriteLn(Gros);   { 27000000000 }
End.
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=T_LONGINT.LongInt:elink., :link reftype=hd refid=T_QWORD.QWord:elink..
:h2 res=1532 id=T_BYTE.Byte
:i1.Byte
:p.:hp2.Byte:ehp2. &colon. type entier.
:dl tsize=22 break=fit.
:dt.Taille
:dd.1 octet
:dt.Valeurs
:dd.0 &ag. 255
:edl.
:p.Entier non sign&ea. sur 8 bits ; sert aussi d'octet brut (tampons &colon. Array[0..N] Of Byte).
:p.:hp7.Exemple:ehp7.
:xmp.
Var Tampon &colon. Array[0..511] Of Byte;
    B &colon. Byte;
Begin B &colon.= Tampon[0] Xor $FF; End.
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=T_SHORTINT.ShortInt:elink., :link reftype=hd refid=T_WORD.Word:elink., :link reftype=hd refid=T_CHAR.Char:elink..
:h2 res=1533 id=T_WORD.Word
:i1.Word
:p.:hp2.Word:ehp2. &colon. type entier.
:dl tsize=22 break=fit.
:dt.Taille
:dd.2 octets
:dt.Valeurs
:dd.0 &ag. 65535
:edl.
:p.Entier non sign&ea. sur 16 bits. Avec {$R-}, 0 - 1 donne 65535.
:p.:hp7.Exemple:ehp7.
:xmp.
Var Port &colon. Word;
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=T_BYTE.Byte:elink., :link reftype=hd refid=T_LONGWORD.LongWord:elink., :link reftype=hd refid=T_INTEGER.Integer:elink..
:h2 res=1534 id=T_LONGWORD.LongWord
:i1.LongWord
:i1.Cardinal
:i1.DWord
:p.:hp2.LongWord:ehp2. &colon. type entier.
:dl tsize=22 break=fit.
:dt.Taille
:dd.4 octets
:dt.Valeurs
:dd.0 &ag. 4294967295
:edl.
:p.Entier non sign&ea. de 32 bits. Synonymes &colon. :hp2.Cardinal:ehp2. et :hp2.DWord:ehp2..
:p.:hp7.Exemple:ehp7.
:xmp.
Var Masque &colon. LongWord;
Begin Masque &colon.= $FFFFFFFF; End.
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=T_LONGINT.LongInt:elink., :link reftype=hd refid=T_QWORD.QWord:elink..
:h2 res=1535 id=T_QWORD.QWord
:i1.QWord
:i1.UInt64
:p.:hp2.QWord:ehp2. &colon. type entier.
:dl tsize=22 break=fit.
:dt.Taille
:dd.8 octets
:dt.Valeurs
:dd.0 &ag. 18446744073709551615
:edl.
:p.Entier non sign&ea. de 64 bits (synonyme &colon. UInt64).
:p.:hp7.Exemple:ehp7.
:xmp.
Var Q &colon. QWord;
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=T_INT64.Int64:elink., :link reftype=hd refid=T_LONGWORD.LongWord:elink..
:h2 res=1536 id=T_PTRINT.PtrInt, PtrUInt, SizeInt, NativeInt
:i1.PtrInt
:i1.PtrUInt
:i1.SizeInt
:i1.SizeUInt
:i1.NativeInt
:i1.NativeUInt
:p.:hp2.PtrInt:ehp2., :hp2.PtrUInt:ehp2., :hp2.SizeInt:ehp2., :hp2.SizeUInt:ehp2., :hp2.NativeInt:ehp2., :hp2.NativeUInt:ehp2. &colon. entiers de la taille d'un pointeur (Free Pascal).
:dl tsize=22 break=fit.
:dt.Taille
:dd.4 octets sous OS2-Zero (32 bits)
:dt.PtrInt, SizeInt, NativeInt
:dd.sign&ea.s, comme LongInt
:dt.PtrUInt, SizeUInt, NativeUInt
:dd.non sign&ea.s, comme LongWord
:edl.
:p.Ils servent &ag. &ea.crire du code qui convertit des pointeurs en entiers (PtrUInt(P)) sans supposer leur taille.
:h2 res=1537 id=T_REAL.Real
:i1.Real
:p.:hp2.Real:ehp2. &colon. type r&ea.el (virgule flottante).
:dl tsize=22 break=fit.
:dt.Taille
:dd.8 octets (identique &ag. Double)
:dt.Plage
:dd.5.0E-324 &ag. 1.7E308
:dt.Pr&ea.cision
:dd.15 &ag. 16 chiffres
:edl.
:p.Dans Turbo Pascal, Real &ea.tait un format propre de 6 octets ; avec OS2PC, Real est un Double de 8 octets. Write(R) sans format &ea.crit 6.6666666666666660E-001 ; Write(R&colon.10&colon.4) &ea.crit     0.6667. Les calculs se font dans le coprocesseur x87. Le runtime d'OS2PC d&ea.masque les exceptions de d&ea.bordement, de division par z&ea.ro et d'op&ea.ration invalide &colon. 1.0 / 0.0 ou Sqrt(-1) arr&ec.te le programme (erreurs 200, 205, 207). Prot&ea.gez les conversions qui peuvent d&ea.border (If Abs(R) < 2.0E9 Then L &colon.= Round(R)).
:p.:hp7.Exemple:ehp7.
:xmp.
Var R &colon. Real;
Begin
  R &colon.= 2.0 / 3.0;
  WriteLn(R);        {  6.6666666666666660E-001 }
  WriteLn(R&colon.10&colon.4);   {     0.6667 }
End.
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=T_DOUBLE.Double:elink., :link reftype=hd refid=T_SINGLE.Single:elink., :link reftype=hd refid=T_EXTENDED.Extended:elink., :link reftype=hd refid=R_ROUND.Round:elink., :link reftype=hd refid=R_STR.Str:elink..
:h2 res=1538 id=T_SINGLE.Single
:i1.Single
:p.:hp2.Single:ehp2. &colon. type r&ea.el (virgule flottante).
:dl tsize=22 break=fit.
:dt.Taille
:dd.4 octets
:dt.Plage
:dd.1.5E-45 &ag. 3.4E38
:dt.Pr&ea.cision
:dd.7 &ag. 8 chiffres
:edl.
:p.R&ea.el simple pr&ea.cision (format IEEE). Les calculs se font dans le coprocesseur x87. Le runtime d'OS2PC d&ea.masque les exceptions de d&ea.bordement, de division par z&ea.ro et d'op&ea.ration invalide &colon. 1.0 / 0.0 ou Sqrt(-1) arr&ec.te le programme (erreurs 200, 205, 207). Prot&ea.gez les conversions qui peuvent d&ea.border (If Abs(R) < 2.0E9 Then L &colon.= Round(R)).
:p.:hp7.Exemple:ehp7.
:xmp.
Var S &colon. Single;
Begin S &colon.= 1.5; WriteLn(S&colon.0&colon.2); End.
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=T_REAL.Real:elink., :link reftype=hd refid=T_DOUBLE.Double:elink..
:h2 res=1539 id=T_DOUBLE.Double
:i1.Double
:p.:hp2.Double:ehp2. &colon. type r&ea.el (virgule flottante).
:dl tsize=22 break=fit.
:dt.Taille
:dd.8 octets
:dt.Plage
:dd.5.0E-324 &ag. 1.7E308
:dt.Pr&ea.cision
:dd.15 &ag. 16 chiffres
:edl.
:p.R&ea.el double pr&ea.cision (format IEEE) ; m&ec.me format que Real. Les calculs se font dans le coprocesseur x87. Le runtime d'OS2PC d&ea.masque les exceptions de d&ea.bordement, de division par z&ea.ro et d'op&ea.ration invalide &colon. 1.0 / 0.0 ou Sqrt(-1) arr&ec.te le programme (erreurs 200, 205, 207). Prot&ea.gez les conversions qui peuvent d&ea.border (If Abs(R) < 2.0E9 Then L &colon.= Round(R)).
:p.:hp7.Exemple:ehp7.
:xmp.
Var D &colon. Double;
Begin
  D &colon.= 1.5E300;
  WriteLn(D);   {  1.4999999999999995E+300 }
End.
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=T_REAL.Real:elink., :link reftype=hd refid=T_EXTENDED.Extended:elink..
:h2 res=1540 id=T_EXTENDED.Extended
:i1.Extended
:p.:hp2.Extended:ehp2. &colon. type r&ea.el (virgule flottante).
:dl tsize=22 break=fit.
:dt.Taille
:dd.10 octets
:dt.Plage
:dd.3.6E-4951 &ag. 1.1E4932
:dt.Pr&ea.cision
:dd.19 &ag. 20 chiffres
:edl.
:p.R&ea.el &ea.tendu, le format interne du coprocesseur. Write(X) &ea.crit 20 chiffres &colon.  3.33333333333333303727E-0001 pour 1/3. Les calculs se font dans le coprocesseur x87. Le runtime d'OS2PC d&ea.masque les exceptions de d&ea.bordement, de division par z&ea.ro et d'op&ea.ration invalide &colon. 1.0 / 0.0 ou Sqrt(-1) arr&ec.te le programme (erreurs 200, 205, 207). Prot&ea.gez les conversions qui peuvent d&ea.border (If Abs(R) < 2.0E9 Then L &colon.= Round(R)).
:p.:hp7.Exemple:ehp7.
:xmp.
Var X &colon. Extended;
Begin X &colon.= 1.0 / 3.0; WriteLn(X); End.
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=T_REAL.Real:elink., :link reftype=hd refid=T_DOUBLE.Double:elink..
:h2 res=1541 id=T_COMP.Comp
:i1.Comp
:p.:hp2.Comp:ehp2. &colon. type r&ea.el (virgule flottante).
:dl tsize=22 break=fit.
:dt.Taille
:dd.8 octets
:dt.Plage
:dd.-9.2E18 &ag. 9.2E18 (entiers seulement)
:dt.Pr&ea.cision
:dd.19 chiffres
:edl.
:p.Entier de 64 bits manipul&ea. par le coprocesseur (calculs financiers de Turbo Pascal). Pr&ea.f&ea.rez Int64.
:p.:hp7.Exemple:ehp7.
:xmp.
Var C &colon. Comp;
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=T_INT64.Int64:elink., :link reftype=hd refid=T_EXTENDED.Extended:elink..
:h2 res=1542 id=T_BOOLEAN.Boolean
:i1.Boolean
:i1.ByteBool
:i1.WordBool
:i1.LongBool
:p.:hp2.Boolean:ehp2. &colon. type logique, valeurs :hp2.False:ehp2. et :hp2.True:ehp2. (Ord(False) = 0, Ord(True) = 1).
:dl tsize=22 break=fit.
:dt.Taille
:dd.1 octet
:dt.Op&ea.rateurs
:dd.Not, And, Or, Xor, comparaisons
:edl.
:p.Variantes de Free Pascal et Delphi, utiles pour les structures de l'API &colon. :hp2.ByteBool:ehp2. (1 octet), :hp2.WordBool:ehp2. (2 octets), :hp2.LongBool:ehp2. (4 octets, c'est le BOOL de l'API d'OS/2 &colon. toute valeur non nulle est vraie).
:p.Write(B) &ea.crit TRUE ou FALSE. Avec {$B-} (par d&ea.faut), And et Or s'arr&ec.tent d&eg.s que le r&ea.sultat est connu.
:p.:hp7.Exemple:ehp7.
:xmp.
Var Fini &colon. Boolean;
Begin
  Fini &colon.= (N > 100) Or Eof(F);
  If Not Fini Then WriteLn('on continue');
End.
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=W_AND.And:elink., :link reftype=hd refid=W_OR.Or:elink., :link reftype=hd refid=W_NOT.Not:elink., :link reftype=hd refid=D__B.$B:elink..
:h2 res=1543 id=T_CHAR.Char
:i1.Char
:i1.AnsiChar
:i1.WideChar
:p.:hp2.Char:ehp2. &colon. un caract&eg.re (1 octet), de #0 &ag. #255.
:p.Sous OS2-Zero, les caract&eg.res suivent la :hp2.page de codes 850:ehp2. &colon. &ea. = #130, &eg. = #138, &ec. = #136, &ag. = #133, &cc. = #135, &oc. = #147, &Ea. = #144. Dans un source Pascal (en ASCII), &ea.crivez les accents sous la forme 'Syst'#138'me'.
:dl tsize=22 break=fit.
:dt.Taille
:dd.1 octet
:dt.Litt&ea.raux
:dd.'A', #65, #$41, ^M (Ctrl+M = #13)
:dt.Fonctions
:dd.Ord, Chr, UpCase, Succ, Pred
:edl.
:p.:hp2.AnsiChar:ehp2. est un synonyme ; :hp2.WideChar:ehp2. est un caract&eg.re Unicode de 2 octets (Free Pascal).
:p.:hp7.Exemple:ehp7.
:xmp.
Var C &colon. Char;
Begin
  C &colon.= 'a';
  WriteLn(UpCase(C), ' ', Ord(C), ' ', Chr(66));   { A 97 B }
  WriteLn('Caract'#138're accentu'#130);
End.
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_ORD.Ord:elink., :link reftype=hd refid=R_CHR.Chr:elink., :link reftype=hd refid=R_UPCASE.UpCase:elink., :link reftype=hd refid=T_STRING__TYPE_.String:elink., :link reftype=hd refid=T_PCHAR.PChar:elink..
:h2 res=1544 id=T_STRING__TYPE_.String
:i1.String
:i1.ShortString
:i1.String (type)
:p.:hp2.String:ehp2. &colon. cha&ic.ne de caract&eg.res &laquo. courte &raquo. de Turbo Pascal (ShortString) &colon. un octet de longueur (S[0]) suivi de 255 caract&eg.res au plus.
:dl tsize=22 break=fit.
:dt.Taille
:dd.256 octets, :hp2.m&ec.me pour String[N]:ehp2.
:dt.Longueur
:dd.0 &ag. 255 (Length(S) ou Ord(S[0]))
:dt.Op&ea.rations
:dd.+ (concat&ea.nation), comparaisons (ordre des codes), S[I] (I-&eg.me caract&eg.re)
:edl.
:p.String[N] limite la longueur &ag. N caract&eg.res (les caract&eg.res en trop sont coup&ea.s &ag. l'affectation), mais occupe 256 octets sous OS2-Zero &colon. un tableau de 1000 String[10] occupe 256 000 octets.
:p.Une constante cha&ic.ne fait au plus 255 caract&eg.res &colon. au-del&ag., OS2PC ne signale rien mais les donn&ea.es suivantes sont ab&ic.m&ea.es ; d&ea.coupez les longs textes. M&ec.me avec {$H+}, String reste la cha&ic.ne courte sous OS2PC ; pour une cha&ic.ne longue, d&ea.clarez :link reftype=hd refid=T_ANSISTRING.AnsiString:elink.. :hp2.ShortString:ehp2. est un synonyme de la cha&ic.ne courte.
:p.Une fonction qui rend une String et appelle d'autres fonctions de cha&ic.ne doit calculer son r&ea.sultat dans une variable locale et l'affecter &ag. la fin (les cha&ic.nes temporaires peuvent &ec.tre r&ea.utilis&ea.es).
:p.Les cha&ic.nes de l'API d'OS/2 sont termin&ea.es par #0 (ASCIIZ) &colon. convertissez-les par StrPCopy et StrPas (unit&ea. Strings), ou copiez les caract&eg.res vous-m&ec.me.
:p.:hp7.Exemple:ehp7.
:xmp.
Var Nom &colon. String;
    Code &colon. String[5];
Begin
  Nom &colon.= 'OS2' + '-Zero';
  Code &colon.= 'ABCDEFGH';           { Code = 'ABCDE' }
  WriteLn(Length(Nom), ' ', Nom[1], ' ', Copy(Nom, 5, 4));   { 8 O Zero }
  If Nom > 'OS2' Then WriteLn('plus grand');
End.
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_LENGTH.Length:elink., :link reftype=hd refid=R_COPY.Copy:elink., :link reftype=hd refid=R_POS.Pos:elink., :link reftype=hd refid=R_INSERT.Insert:elink., :link reftype=hd refid=R_DELETE.Delete:elink., :link reftype=hd refid=R_STR.Str:elink., :link reftype=hd refid=R_VAL.Val:elink., :link reftype=hd refid=T_ANSISTRING.AnsiString:elink., :link reftype=hd refid=T_PCHAR.PChar:elink..
:h2 res=1545 id=T_ANSISTRING.AnsiString
:i1.AnsiString
:i1.RawByteString
:i1.UTF8String
:p.:hp2.AnsiString:ehp2. &colon. cha&ic.ne longue de Free Pascal, allou&ea.e sur le tas, sans limite de 255 caract&eg.res.
:dl tsize=22 break=fit.
:dt.Taille de la variable
:dd.4 octets (un pointeur ; Nil pour la cha&ic.ne vide)
:dt.Longueur
:dd.jusqu'&ag. la m&ea.moire disponible
:dt.Disponible
:dd.dans tous les modes, en d&ea.clarant le type AnsiString (avec OS2PC, {$H+} ne change pas String)
:edl.
:p.SetLength(S, N) fixe la longueur ; S[I] donne le I-&eg.me caract&eg.re ; PChar(S) donne l'adresse des caract&eg.res (termin&ea.s par #0). Synonymes &colon. :hp2.RawByteString:ehp2., :hp2.UTF8String:ehp2..
:p.Les cha&ic.nes temporaires d'AnsiString du runtime sont communes au programme &colon. dans un programme Presentation Manager &ag. deux fils, un seul fil doit utiliser les AnsiString.
:p.:hp7.Exemple:ehp7.
:xmp.
Var S &colon. AnsiString;
    I &colon. LongInt;
Begin
  S &colon.= '';
  For I &colon.= 1 To 1000 Do S &colon.= S + '*';
  WriteLn(Length(S));   { 1000 }
  SetLength(S, 10);
  WriteLn(S);           { ********** }
End.
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=T_STRING__TYPE_.String:elink., :link reftype=hd refid=R_SETLENGTH.SetLength:elink., :link reftype=hd refid=D__H.$H:elink., :link reftype=hd refid=D__MODE.$MODE:elink..
:h2 res=1546 id=T_PCHAR.PChar
:i1.PChar
:i1.PPChar
:p.:hp2.PChar:ehp2. &colon. pointeur sur une cha&ic.ne de caract&eg.res termin&ea.e par #0 (cha&ic.ne ASCIIZ, celle du langage C et de l'API d'OS/2).
:dl tsize=22 break=fit.
:dt.Taille
:dd.4 octets
:dt.Unit&ea.
:dd.les routines de manipulation sont dans :link reftype=hd refid=U_STRINGS.Strings:elink.
:edl.
:p.Un tableau Array[0..N] Of Char se passe l&ag. o&ug. un PChar est attendu. Pour l'API d'OS/2 d&ea.clar&ea.e avec des param&eg.tres LongInt, passez LongInt(@Tampon).
:p.:hp7.Exemple:ehp7.
:xmp.
Uses Strings;
Var Z &colon. Array[0..79] Of Char;
    P &colon. PChar;
Begin
  StrPCopy(Z, 'C&colon.\CONFIG.SYS');
  P &colon.= Z;
  WriteLn(StrLen(P), ' ', StrPas(P));
End.
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_STRPCOPY.StrPCopy:elink., :link reftype=hd refid=R_STRPAS.StrPas:elink., :link reftype=hd refid=U_STRINGS.Strings:elink., :link reftype=hd refid=A_PARAM_TRES_32_BITS_ET_ADRESSES.Param&eg.tres 32 bits et adresses:elink..
:h2 res=1547 id=T_POINTER.Pointer
:i1.Pointer
:i1.PByte
:i1.PWord
:i1.PInteger
:i1.PLongInt
:i1.PLongWord
:i1.PDWord
:i1.PCardinal
:i1.PSmallInt
:i1.PShortInt
:i1.PInt64
:i1.PQWord
:i1.PSingle
:i1.PDouble
:i1.PExtended
:i1.PBoolean
:i1.PPointer
:i1.PPtrInt
:i1.PPtrUInt
:i1.PAnsiChar
:i1.PWideChar
:p.:hp2.Pointer:ehp2. &colon. adresse m&ea.moire sans type (32 bits).
:dl tsize=22 break=fit.
:dt.Taille
:dd.4 octets
:dt.Valeur vide
:dd.Nil (adresse 0)
:dt.Op&ea.rations
:dd.@X (adresse de X), P^ (pour un pointeur typ&ea.), comparaison =, <>, Assigned(P)
:edl.
:p.Un pointeur typ&ea. se d&ea.clare ^T &colon. P^ d&ea.signe alors la variable de type T point&ea.e. OS2PC pr&ea.d&ea.finit les pointeurs :hp2.PByte:ehp2., :hp2.PShortInt:ehp2., :hp2.PWord:ehp2., :hp2.PSmallInt:ehp2., :hp2.PInteger:ehp2., :hp2.PLongInt:ehp2., :hp2.PLongWord:ehp2., :hp2.PDWord:ehp2., :hp2.PCardinal:ehp2., :hp2.PInt64:ehp2., :hp2.PQWord:ehp2., :hp2.PSingle:ehp2., :hp2.PDouble:ehp2., :hp2.PExtended:ehp2., :hp2.PBoolean:ehp2., :hp2.PPointer:ehp2., :hp2.PPChar:ehp2., :hp2.PPtrInt:ehp2., :hp2.PPtrUInt:ehp2., :hp2.PAnsiChar:ehp2., :hp2.PWideChar:ehp2..
:p.Sous OS2-Zero, la m&ea.moire est plate (pas de segments) &colon. Ptr(Seg, Ofs) rend simplement Ofs, Seg(X) rend 0. Pour l'API d'OS/2, convertissez une adresse en entier &colon. LongInt(@Variable) ou LongInt(P).
:p.:hp7.Exemple:ehp7.
:xmp.
Type PNoeud = ^TNoeud;
     TNoeud = Record
       Valeur &colon. LongInt;
       Suivant &colon. PNoeud;
     End;
Var Tete, N &colon. PNoeud;
    I &colon. LongInt;
Begin
  Tete &colon.= Nil;
  For I &colon.= 1 To 3 Do
  Begin
    New(N); N^.Valeur &colon.= I; N^.Suivant &colon.= Tete; Tete &colon.= N;
  End;
  N &colon.= Tete;
  While N <> Nil Do Begin Write(N^.Valeur, ' '); N &colon.= N^.Suivant; End;
  WriteLn;   { 3 2 1 }
End.
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_NEW.New:elink., :link reftype=hd refid=R_DISPOSE.Dispose:elink., :link reftype=hd refid=R_GETMEM.GetMem:elink., :link reftype=hd refid=W_NIL.Nil:elink., :link reftype=hd refid=R_ADDR.Addr:elink., :link reftype=hd refid=R_ASSIGNED.Assigned:elink..
:h2 res=1548 id=T_TEXT.Text
:i1.Text
:i1.TextRec
:p.:hp2.Text:ehp2. &colon. fichier texte, lu et &ea.crit ligne par ligne (Read, ReadLn, Write, WriteLn).
:dl tsize=22 break=fit.
:dt.Taille
:dd.552 octets (descripteur, tampon compris)
:dt.Ouverture
:dd.Assign puis Reset (lecture), Rewrite (cr&ea.ation) ou Append (ajout)
:dt.Fin de ligne
:dd.CR LF (#13#10) en &ea.criture ; LF seul accept&ea. en lecture
:edl.
:p.Les noms de fichiers sont ceux d'OS2-Zero (C&colon.\DOSSIER\NOM.TXT ; noms longs sur HPFS, NTFS et FAT32). TextFile (Delphi) n'est pas pr&ea.d&ea.fini &colon. &ea.crivez Text.
:p.Le type :hp2.TextRec:ehp2. de Turbo Pascal (structure interne d'un Text) n'est pas pr&ea.d&ea.fini par OS2PC.
:p.:hp7.Exemple:ehp7.
:xmp.
Var F &colon. Text;
    Ligne &colon. String;
    N &colon. LongInt;
Begin
  Assign(F, 'C&colon.\CONFIG.SYS');
  {$I-} Reset(F); {$I+}
  If IOResult <> 0 Then Begin WriteLn('Absent'); Halt(1); End;
  N &colon.= 0;
  While Not Eof(F) Do
  Begin
    ReadLn(F, Ligne);
    Inc(N);
  End;
  Close(F);
  WriteLn(N, ' lignes');
End.
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_ASSIGN.Assign:elink., :link reftype=hd refid=R_RESET.Reset:elink., :link reftype=hd refid=R_REWRITE.Rewrite:elink., :link reftype=hd refid=R_APPEND.Append:elink., :link reftype=hd refid=R_READLN.ReadLn:elink., :link reftype=hd refid=R_WRITELN.WriteLn:elink., :link reftype=hd refid=R_EOF.Eof:elink., :link reftype=hd refid=R_CLOSE.Close:elink., :link reftype=hd refid=T_FILE__TYPE_.File:elink..
:h2 res=1549 id=T_FILE__TYPE_.File et File Of
:i1.File (type)
:i1.File Of
:i1.FileRec
:p.:hp2.File Of T:ehp2. &colon. fichier typ&ea. (suite d'enregistrements de type T) ; :hp2.File:ehp2. &colon. fichier non typ&ea. (blocs d'octets).
:dl tsize=22 break=fit.
:dt.Taille
:dd.552 octets (descripteur)
:dt.File Of T
:dd.Read, Write, Seek, FilePos, FileSize comptent en enregistrements
:dt.File
:dd.BlockRead, BlockWrite ; Reset(F, 1) et Rewrite(F, 1) fixent des enregistrements de 1 octet (128 par d&ea.faut)
:edl.
:p.:link reftype=hd refid=C_FILEMODE.FileMode:elink. (2 par d&ea.faut &colon. lecture et &ea.criture) choisit le mode d'ouverture de Reset. Le type :hp2.FileRec:ehp2. de Turbo Pascal n'est pas pr&ea.d&ea.fini.
:p.:hp7.Exemple:ehp7.
:xmp.
Type TFiche = Record Nom &colon. String[20]; Age &colon. Byte; End;
Var F &colon. File Of TFiche;
    Fiche &colon. TFiche;
Begin
  Assign(F, 'C&colon.\FICHES.DAT');
  Rewrite(F);
  Fiche.Nom &colon.= 'Alice'; Fiche.Age &colon.= 30;
  Write(F, Fiche);
  Close(F);
  Reset(F);
  WriteLn(FileSize(F), ' fiche(s)');
  Read(F, Fiche); WriteLn(Fiche.Nom);
  Close(F);
End.
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_BLOCKREAD.BlockRead:elink., :link reftype=hd refid=R_BLOCKWRITE.BlockWrite:elink., :link reftype=hd refid=R_SEEK.Seek:elink., :link reftype=hd refid=R_FILESIZE.FileSize:elink., :link reftype=hd refid=T_FILE__TYPE_.File:elink., :link reftype=hd refid=T_TEXT.Text:elink..
:h2 res=1550 id=T_TYPES__NUM_R_S.Types &ea.num&ea.r&ea.s
:i1.Types &ea.num&ea.r&ea.s
:i1.&ea.num&ea.r&ea.
:p.Un type &ea.num&ea.r&ea. est une liste de noms &colon. Type TCouleur = (Rouge, Vert, Bleu);
:dl tsize=22 break=fit.
:dt.Taille
:dd.4 octets sous OS2-Zero
:dt.Ord
:dd.position &ag. partir de 0 (Ord(Vert) = 1)
:dt.Fonctions
:dd.Succ, Pred, Low, High, Inc, Dec ; s'emploie dans For, Case et Set Of
:edl.
:p.Write ne sait pas &ea.crire le nom d'une valeur &ea.num&ea.r&ea.e &colon. &ea.crivez Ord(X) ou utilisez un tableau de noms.
:p.:hp7.Exemple:ehp7.
:xmp.
Type TJour = (Lun, Mar, Mer, Jeu, Ven, Sam, Dim);
Const Noms &colon. Array[TJour] Of String[3] = ('lun', 'mar', 'mer', 'jeu', 'ven', 'sam', 'dim');
Var J &colon. TJour;
Begin
  For J &colon.= Lun To Dim Do Write(Noms[J], ' ');
  WriteLn(Ord(High(TJour)));   { 6 }
End.
:exmp.
:h2 res=1551 id=T_TYPES_INTERVALLES.Types intervalles
:i1.Types intervalles
:i1.intervalle
:p.Un intervalle restreint un type ordinal &colon. Type TNote = 0..20; TMaj = 'A'..'Z';
:p.La variable a la taille du type de base. Avec {$R+} (par d&ea.faut), une affectation hors de l'intervalle arr&ec.te le programme (erreur 201).
:p.:hp7.Exemple:ehp7.
:xmp.
Type TNote = 0..20;
Var N &colon. TNote;
Begin
  N &colon.= 15;
  WriteLn(Low(N), '..', High(N));   { 0..20 }
End.
:exmp.
:h2 res=1552 id=T_TABLEAUX.Tableaux
:i1.Tableaux
:i1.Tableau ouvert
:i1.Tableau dynamique
:p.Types tableaux &colon. Array[Bas..Haut] Of T, &ag. plusieurs dimensions (Array[1..3, 1..3] Of Real), tableaux ouverts en param&eg.tre (Array Of T) et tableaux dynamiques (Array Of T en variable, avec SetLength).
:dl tsize=22 break=fit.
:dt.Taille
:dd.nombre d'&ea.l&ea.ments x taille d'un &ea.l&ea.ment
:dt.Indices
:dd.tout type ordinal ; contr&oc.l&ea.s avec {$R+}
:dt.Constantes
:dd.Const T &colon. Array[1..3] Of Integer = (1, 2, 3);
:dt.Affectation
:dd.un tableau entier se copie par A &colon.= B (m&ec.me type)
:edl.
:p.Un tableau ouvert re&cc.u en param&eg.tre s'indexe de 0 &ag. High(A). On peut passer un tableau litt&ea.ral &colon. Somme([5, 6, 7]).
:p.:hp7.Exemple:ehp7.
:xmp.
Function Somme(Const A &colon. Array Of LongInt) &colon. LongInt;
Var I, S &colon. LongInt;
Begin
  S &colon.= 0;
  For I &colon.= 0 To High(A) Do S &colon.= S + A[I];
  Somme &colon.= S;
End;
Var T &colon. Array[1..4] Of LongInt;
Begin
  T[1] &colon.= 1; T[2] &colon.= 2; T[3] &colon.= 3; T[4] &colon.= 4;
  WriteLn(Somme(T), ' ', Somme([5, 6]));   { 10 11 }
End.
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=W_ARRAY.Array:elink., :link reftype=hd refid=R_SETLENGTH.SetLength:elink., :link reftype=hd refid=R_HIGH.High:elink., :link reftype=hd refid=R_LOW.Low:elink..
:h2 res=1553 id=T_ENREGISTREMENTS.Enregistrements
:i1.Enregistrements
:i1.Champ
:p.Types enregistrements (Record) &colon. groupes de champs ; voir le mot r&ea.serv&ea. :link reftype=hd refid=W_RECORD.Record:elink..
:p.Sous OS2-Zero, les champs ne sont :hp2.pas align&ea.s:ehp2. &colon. Record A &colon. Byte; B &colon. LongInt; End fait 5 octets (Packed ne change rien). Les structures de l'API d'OS/2 se reproduisent donc champ par champ, dans l'ordre et avec les tailles exactes (les champs ULONG en LongInt, USHORT en Word).
:p.Un enregistrement se copie par affectation ; on ne peut pas comparer deux enregistrements avec =.
:p.:hp7.Exemple:ehp7.
:xmp.
Type TRectl = Record          { RECTL d'OS/2 }
       xLeft, yBottom, xRight, yTop &colon. LongInt;
     End;
Var R &colon. TRectl;
Begin
  R.xLeft &colon.= 0; R.yBottom &colon.= 0; R.xRight &colon.= 640; R.yTop &colon.= 480;
  WriteLn(SizeOf(R));   { 16 }
End.
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=W_RECORD.Record:elink., :link reftype=hd refid=W_WITH.With:elink., :link reftype=hd refid=W_PACKED.Packed:elink..
:h2 res=1554 id=T_ENSEMBLES.Ensembles
:i1.Ensembles
:p.Types ensembles &colon. Set Of T, o&ug. T est un type ordinal de 256 valeurs au plus.
:dl tsize=22 break=fit.
:dt.Taille
:dd.toujours 32 octets sous OS2-Zero
:dt.Op&ea.rations
:dd.+ union, - diff&ea.rence, * intersection, In, =, <>, <= (inclus), >= (contient), Include, Exclude
:edl.
:p.:hp7.Exemple:ehp7.
:xmp.
Var Voyelles &colon. Set Of Char;
    C &colon. Char;
    N &colon. LongInt;
Begin
  Voyelles &colon.= ['a', 'e', 'i', 'o', 'u', 'y'];
  N &colon.= 0;
  For C &colon.= 'a' To 'z' Do If C In Voyelles Then Inc(N);
  WriteLn(N);   { 6 }
End.
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=W_SET.Set:elink., :link reftype=hd refid=W_IN.In:elink., :link reftype=hd refid=R_INCLUDE.Include:elink., :link reftype=hd refid=R_EXCLUDE.Exclude:elink..
:h2 res=1555 id=T_TYPES_PROC_DURAUX.Types proc&ea.duraux
:i1.Types proc&ea.duraux
:i1.Proc&ea.dure (type)
:p.Un type proc&ea.dural contient l'adresse d'une proc&ea.dure ou d'une fonction &colon. Type TFonc = Function(X &colon. LongInt) &colon. LongInt;
:dl tsize=22 break=fit.
:dt.Taille
:dd.4 octets
:dt.Affectation
:dd.F &colon.= MaFonction; (ou F &colon.= @MaFonction)
:dt.Appel
:dd.Y &colon.= F(3);
:edl.
:p.Les proc&ea.dures de fen&ec.tre de Presentation Manager sont pass&ea.es &ag. l'API par leur adresse &colon. LongInt(@ProcFenetre).
:p.:hp7.Attention sous OS2-Zero:ehp7.
:p.Une variable de type proc&ea.dural fonctionne (affectation, puis appel). En revanche, :hp2.passer une routine en param&eg.tre:ehp2. d'un type proc&ea.dural (Table(Doubler) avec Procedure Table(F &colon. TFonc)) se compile mais s'arr&ec.te &ag. l'ex&ea.cution (Runtime error 216) &colon. passez plut&oc.t une variable proc&ea.durale globale, ou l'adresse en LongInt. Ne donnez pas &ag. une fonction le nom d'un type (Double, Single...).
:p.:hp7.Exemple:ehp7.
:xmp.
Type TFonc = Function(X &colon. LongInt) &colon. LongInt;
Var F &colon. TFonc;
Function Doubler(X &colon. LongInt) &colon. LongInt; Begin Doubler &colon.= 2 * X; End;
Function Carre(X &colon. LongInt) &colon. LongInt; Begin Carre &colon.= X * X; End;
Procedure Table;
Var I &colon. LongInt;
Begin
  For I &colon.= 1 To 5 Do Write(F(I), ' ');
  WriteLn;
End;
Begin
  F &colon.= Doubler; Table;   { 2 4 6 8 10 }
  F &colon.= Carre; Table;     { 1 4 9 16 25 }
End.
:exmp.
:h2 res=1556 id=T_SEARCHREC.SearchRec
:i1.SearchRec
:i1.TSearchRec
:p.:hp2.SearchRec:ehp2. (unit&ea. Dos) &colon. r&ea.sultat d'une recherche de fichiers par FindFirst et FindNext.
:xmp.
Type SearchRec = Record
       Attr &colon. Word;         { position 0 &colon. attributs (ReadOnly, Directory...) }
       Time &colon. LongInt;      { position 4 &colon. date et heure compactees }
       Size &colon. LongInt;      { position 8 &colon. taille en octets }
       Name &colon. String;       { position 12 &colon. nom du fichier }
     End;
:exmp.
:dl tsize=22 break=fit.
:dt.Taille
:dd.268 octets sous OS2-Zero
:dt.Time
:dd.&ag. d&ea.coder par UnpackTime
:dt.Size
:dd.32 bits (fichiers de moins de 2 Go)
:edl.
:p.Le type TSearchRec de l'unit&ea. WinDos n'est pas pr&ea.d&ea.fini.
:p.:hp7.Exemple:ehp7.
:xmp.
Uses Dos;
Var S &colon. SearchRec;
Begin
  FindFirst('C&colon.\*.*', Directory, S);
  While DosError = 0 Do
  Begin
    If S.Attr And Directory <> 0 Then WriteLn('[', S.Name, ']')
    Else WriteLn(S.Name, ' ', S.Size);
    FindNext(S);
  End;
  FindClose(S);
End.
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_FINDFIRST.FindFirst:elink., :link reftype=hd refid=R_FINDNEXT.FindNext:elink., :link reftype=hd refid=R_UNPACKTIME.UnpackTime:elink., :link reftype=hd refid=C_ATTRIBUTS_DE_FICHIER.Attributs de fichier:elink..
:h2 res=1557 id=T_DATETIME.DateTime
:i1.DateTime
:p.:hp2.DateTime:ehp2. (unit&ea. Dos) &colon. date et heure d&ea.cod&ea.es.
:xmp.
Type DateTime = Record
       Year, Month, Day, Hour, Min, Sec &colon. Word;
     End;
:exmp.
:dl tsize=22 break=fit.
:dt.Taille
:dd.12 octets
:edl.
:p.:hp7.Exemple:ehp7.
:xmp.
Uses Dos;
Var DT &colon. DateTime;
    T &colon. LongInt;
Begin
  DT.Year &colon.= 2026; DT.Month &colon.= 12; DT.Day &colon.= 25;
  DT.Hour &colon.= 8; DT.Min &colon.= 30; DT.Sec &colon.= 0;
  PackTime(DT, T);
  UnpackTime(T, DT);
  WriteLn(DT.Day, '/', DT.Month, '/', DT.Year);
End.
:exmp.
:p.:hp7.Voir aussi:ehp7.
:p.:link reftype=hd refid=R_PACKTIME.PackTime:elink., :link reftype=hd refid=R_UNPACKTIME.UnpackTime:elink., :link reftype=hd refid=R_GETFTIME.GetFTime:elink..
:h2 res=1558 id=T_REGISTERS.Registers
:i1.Registers
:p.:hp2.Registers:ehp2. (unit&ea. Dos) &colon. registres du processeur pour MsDos et Intr.
:xmp.
Type Registers = Record
       Case Integer Of
         0 &colon. (AX, BX, CX, DX, BP, SI, DI, DS, ES, Flags &colon. Word);
         1 &colon. (AL, AH, BL, BH, CL, CH, DL, DH &colon. Byte);
     End;
:exmp.
:dl tsize=22 break=fit.
:dt.Taille
:dd.40 octets sous OS2-Zero (chaque registre de 16 bits occupe 4 octets)
:dt.Indicateurs
:dd.FCarry, FParity, FAuxiliary, FZero, FSign, FOverflow
:edl.
:p.MsDos et Intr n'&ea.mulent que quelques fonctions de l'INT 21h sous OS2-Zero &colon. voir :link reftype=hd refid=R_MSDOS.MsDos:elink..
:h2 res=1559 id=T_PATHSTR.PathStr, DirStr, NameStr, ExtStr, ComStr
:i1.PathStr
:i1.DirStr
:i1.NameStr
:i1.ExtStr
:i1.ComStr
:p.Types cha&ic.nes de l'unit&ea. Dos, pour les noms de fichiers &colon.
:dl tsize=22 break=fit.
:dt.PathStr
:dd.chemin complet (String[79] dans Turbo Pascal)
:dt.DirStr
:dd.r&ea.pertoire (String[67])
:dt.NameStr
:dd.nom sans extension (String[8])
:dt.ExtStr
:dd.extension avec le point (String[4])
:dt.ComStr
:dd.ligne de commande (String[127])
:edl.
:p.Sous OS2PC, ces cinq types sont des String de 256 octets &colon. ils acceptent les noms longs d'HPFS, NTFS et FAT32.
:h2 res=1560 id=T__VIDEOCONFIG._VideoConfig
:i1._VideoConfig
:p.:hp2._VideoConfig:ehp2. (unit&ea. MSGraph de QuickPascal) &colon. configuration vid&ea.o remplie par _GetVideoConfig (NumXPixels, NumYPixels, NumTextCols, NumTextRows, NumColors, BitsPerPixel, NumVideoPages, Mode, Adapter, Monitor, Memory).
:p.Disponible avec l'option --quickpascal d'OS2PC. Voir :link reftype=hd refid=U_MSGRAPH.MSGraph:elink..
:h1 res=1561 id=C_CONSTANTES_ET_VARIABLES_PR_D_F.Constantes et variables pr&ea.d&ea.finies
:i1.Constantes et variables pr&ea.d&ea.finies
:i1.Constantes
:i1.Variables pr&ea.d&ea.finies
:p.Constantes et variables connues d'OS2PC sans d&ea.claration &colon.
:p.:hp7.Constantes:ehp7.
:p.:link reftype=hd refid=C_TRUE_ET_FALSE.True et False:elink., :link reftype=hd refid=C_NIL__CONSTANTE_.Nil (constante):elink., :link reftype=hd refid=C_MAXINT.MaxInt:elink., :link reftype=hd refid=C_MAXLONGINT.MaxLongInt:elink., :link reftype=hd refid=C_COULEURS_DE_CRT.Couleurs de Crt:elink., :link reftype=hd refid=C_MODES_TEXTE_DE_CRT.Modes texte de Crt:elink., :link reftype=hd refid=C_ATTRIBUTS_DE_FICHIER.Attributs de fichier:elink., :link reftype=hd refid=C_INDICATEURS_DU_PROCESSEUR.Indicateurs du processeur:elink., :link reftype=hd refid=C_MODES_DE_FICHIER.Modes de fichier:elink., :link reftype=hd refid=C_CONSTANTES_DE_GRAPH.Constantes de Graph:elink., :link reftype=hd refid=C_CONSTANTES_DE_SANE.Constantes de SANE:elink., :link reftype=hd refid=C_SYMBOLES_PR_D_FINIS.Symboles pr&ea.d&ea.finis:elink..
:p.:hp7.Variables:ehp7.
:dl tsize=22 break=fit.
:dt.DosError
:dd.code d'erreur de l'unit&ea. Dos (:link reftype=hd refid=C_DOSERROR.DosError:elink.)
:dt.FileMode
:dd.mode d'ouverture de Reset (:link reftype=hd refid=C_FILEMODE.FileMode:elink.)
:dt.InOutRes
:dd.derni&eg.re erreur d'entr&ea.e-sortie (:link reftype=hd refid=C_INOUTRES.InOutRes:elink.)
:dt.RandSeed
:dd.graine de Random (:link reftype=hd refid=C_RANDSEED.RandSeed:elink.)
:dt.TextAttr, WindMin, WindMax, LastMode
:dd.&ea.tat de l'&ea.cran de Crt (:link reftype=hd refid=C_TEXTATTR.TextAttr:elink., :link reftype=hd refid=C_WINDMIN.WindMin:elink., :link reftype=hd refid=C_LASTMODE.LastMode:elink.)
:dt.DirectVideo, CheckSnow, CheckBreak, CheckEOF
:dd.options de Crt (:link reftype=hd refid=C_DIRECTVIDEO.DirectVideo:elink.)
:edl.
:p.Input, Output, ExitCode, ExitProc... &colon. voir :link reftype=hd refid=C_INPUT_ET_OUTPUT.Input et Output:elink..
:h2 res=1562 id=C_TRUE_ET_FALSE.True et False
:i1.True
:i1.False
:p.:hp2.True:ehp2. et :hp2.False:ehp2. &colon. les deux valeurs du type :link reftype=hd refid=T_BOOLEAN.Boolean:elink. (Ord(False) = 0, Ord(True) = 1, False < True).
:h2 res=1563 id=C_NIL__CONSTANTE_.Nil (constante)
:i1.Nil (constante)
:p.:hp2.Nil:ehp2. &colon. le pointeur vide (adresse 0). Voir le mot r&ea.serv&ea. :link reftype=hd refid=W_NIL.Nil:elink..
:h2 res=1564 id=C_MAXINT.MaxInt
:i1.MaxInt
:p.:hp2.MaxInt:ehp2. = 32767 &colon. la plus grande valeur d'un :link reftype=hd refid=T_INTEGER.Integer:elink. (16 bits). Low(Integer) = -32768.
:xmp.
If N > MaxInt Then WriteLn('trop grand pour un Integer');
:exmp.
:h2 res=1565 id=C_MAXLONGINT.MaxLongInt
:i1.MaxLongInt
:p.:hp2.MaxLongInt:ehp2. = 2147483647 &colon. la plus grande valeur d'un :link reftype=hd refid=T_LONGINT.LongInt:elink.. Low(LongInt) = -2147483648.
:h2 res=1566 id=C_COULEURS_DE_CRT.Couleurs de Crt
:i1.Couleurs de Crt
:i1.Black
:i1.Blue
:i1.Green
:i1.Cyan
:i1.Red
:i1.Magenta
:i1.Brown
:i1.LightGray
:i1.DarkGray
:i1.LightBlue
:i1.LightGreen
:i1.LightCyan
:i1.LightRed
:i1.LightMagenta
:i1.Yellow
:i1.White
:i1.Blink
:p.Couleurs du texte de l'unit&ea. Crt (TextColor, TextBackground) &colon.
:dl tsize=22 break=fit.
:dt.Black = 0
:dd.noir
:dt.Blue = 1
:dd.bleu
:dt.Green = 2
:dd.vert
:dt.Cyan = 3
:dd.cyan
:dt.Red = 4
:dd.rouge
:dt.Magenta = 5
:dd.magenta
:dt.Brown = 6
:dd.brun
:dt.LightGray = 7
:dd.gris clair
:dt.DarkGray = 8
:dd.gris fonc&ea.
:dt.LightBlue = 9
:dd.bleu clair
:dt.LightGreen = 10
:dd.vert clair
:dt.LightCyan = 11
:dd.cyan clair
:dt.LightRed = 12
:dd.rouge clair
:dt.LightMagenta = 13
:dd.magenta clair
:dt.Yellow = 14
:dd.jaune
:dt.White = 15
:dd.blanc
:dt.Blink = 128
:dd.clignotement (ajout&ea. &ag. la couleur du texte)
:edl.
:p.Le fond n'accepte que les couleurs 0 &ag. 7. Ces constantes sont pr&ea.d&ea.finies m&ec.me sans Uses Crt (attention &ag. ne pas nommer une variable Red ou White).
:xmp.
TextColor(Yellow + Blink);
TextBackground(Blue);
:exmp.
:h2 res=1567 id=C_MODES_TEXTE_DE_CRT.Modes texte de Crt
:i1.Modes texte de Crt
:i1.BW40
:i1.CO40
:i1.C40
:i1.BW80
:i1.CO80
:i1.C80
:i1.Mono
:i1.Font8x8
:p.Modes de TextMode (unit&ea. Crt) &colon.
:dl tsize=22 break=fit.
:dt.BW40 = 0
:dd.40 colonnes, noir et blanc
:dt.CO40 = 1
:dd.40 colonnes, couleur (synonyme C40)
:dt.BW80 = 2
:dd.80 colonnes, noir et blanc
:dt.CO80 = 3
:dd.80 colonnes, couleur (synonyme C80)
:dt.Mono = 7
:dd.monochrome
:dt.Font8x8 = 256
:dd.&ag. ajouter pour 43 ou 50 lignes
:edl.
:p.Sous OS2-Zero, :link reftype=hd refid=C_LASTMODE.LastMode:elink. vaut 3 (CO80). Une variable ne doit pas porter le nom d'une de ces constantes (une variable Mono serait lue comme la constante).
:h2 res=1568 id=C_ATTRIBUTS_DE_FICHIER.Attributs de fichier
:i1.Attributs de fichier
:i1.ReadOnly
:i1.Hidden
:i1.SysFile
:i1.VolumeID
:i1.Directory
:i1.Archive
:i1.AnyFile
:p.Attributs de fichiers de l'unit&ea. Dos (FindFirst, GetFAttr, SetFAttr, SearchRec.Attr) &colon.
:dl tsize=22 break=fit.
:dt.ReadOnly = $01
:dd.lecture seule
:dt.Hidden = $02
:dd.cach&ea.
:dt.SysFile = $04
:dd.fichier syst&eg.me
:dt.VolumeID = $08
:dd.nom de volume
:dt.Directory = $10
:dd.r&ea.pertoire
:dt.Archive = $20
:dd.&ag. archiver
:dt.AnyFile = $3F
:dd.tous les fichiers (masque de recherche)
:edl.
:p.Les attributs se combinent par Or et se testent par And &colon. If S.Attr And Directory <> 0 Then ...
:h2 res=1569 id=C_INDICATEURS_DU_PROCESSEUR.Indicateurs du processeur
:i1.Indicateurs du processeur
:i1.FCarry
:i1.FParity
:i1.FAuxiliary
:i1.FZero
:i1.FSign
:i1.FOverflow
:p.Masques du champ Flags de :link reftype=hd refid=T_REGISTERS.Registers:elink. (unit&ea. Dos) &colon.
:dl tsize=22 break=fit.
:dt.FCarry = $0001
:dd.retenue (erreur d'une fonction DOS)
:dt.FParity = $0004
:dd.parit&ea.
:dt.FAuxiliary = $0010
:dd.retenue auxiliaire
:dt.FZero = $0040
:dd.z&ea.ro
:dt.FSign = $0080
:dd.signe
:dt.FOverflow = $0800
:dd.d&ea.bordement
:edl.
:h2 res=1570 id=C_MODES_DE_FICHIER.Modes de fichier
:i1.Modes de fichier
:i1.fmClosed
:i1.fmInput
:i1.fmOutput
:i1.fmInOut
:p.&Ea.tat d'un fichier (champ Mode des descripteurs de Turbo Pascal) &colon.
:dl tsize=22 break=fit.
:dt.fmClosed = $D7B0
:dd.ferm&ea.
:dt.fmInput = $D7B1
:dd.ouvert en lecture (Reset d'un Text)
:dt.fmOutput = $D7B2
:dd.ouvert en &ea.criture (Rewrite, Append)
:dt.fmInOut = $D7B3
:dd.ouvert en lecture et &ea.criture
:edl.
:p.Ne pas confondre avec :link reftype=hd refid=C_FILEMODE.FileMode:elink., qui choisit le mode d'ouverture de Reset.
:h2 res=1571 id=C_CONSTANTES_DE_GRAPH.Constantes de Graph
:i1.Constantes de Graph
:i1.Detect
:i1.VGA
:i1.VGAHi
:i1.grOk
:i1.SolidLn
:i1.SolidFill
:i1.DefaultFont
:i1.CopyPut
:i1.XorPut
:p.Constantes de l'unit&ea. :link reftype=hd refid=U_GRAPH.Graph:elink. (pr&ea.d&ea.finies par OS2PC ; l'unit&ea. Graph ne fonctionne pas sous OS2-Zero) &colon.
:dl tsize=22 break=fit.
:dt.Pilotes
:dd.Detect 0, CGA 1, MCGA 2, EGA 3, EGA64 4, EGAMono 5, IBM8514 6, HercMono 7, ATT400 8, VGA 9, PC3270 10
:dt.Modes VGA
:dd.VGALo 0, VGAMed 1, VGAHi 2
:dt.Erreurs
:dd.grOk 0, grNoInitGraph -1, grNotDetected -2, grFileNotFound -3, grInvalidDriver -4, grNoMem -5, grInvalidMode -10, grError -11, grIOerror -12, grInvalidFont -13, grInvalidFontNum -14, grInvalidVersion -18
:dt.Traits
:dd.SolidLn 0, DottedLn 1, CenterLn 2, DashedLn 3, UserBitLn 4 ; NormWidth 1, ThickWidth 3
:dt.Remplissage
:dd.EmptyFill 0, SolidFill 1, LineFill 2, LtSlashFill 3, SlashFill 4, BkSlashFill 5, LtBkSlashFill 6, HatchFill 7, XHatchFill 8, InterleaveFill 9, WideDotFill 10, CloseDotFill 11, UserFill 12
:dt.Polices
:dd.DefaultFont 0, TriplexFont 1, SmallFont 2, SansSerifFont 3, GothicFont 4 ; HorizDir 0, VertDir 1
:dt.Cadrage
:dd.LeftText 0, CenterText 1, RightText 2, BottomText 0, TopText 2
:dt.&Ea.criture
:dd.CopyPut 0, XorPut 1, OrPut 2, AndPut 3, NotPut 4
:edl.
:h2 res=1572 id=C_CONSTANTES_DE_SANE.Constantes de SANE
:i1.Constantes de SANE
:i1.DecStrLen
:i1.SigDigLen
:i1.Invalid
:i1.Underflow
:i1.Overflow
:i1.DivByZero
:i1.Inexact
:p.Constantes de l'unit&ea. :link reftype=hd refid=U_SANE.SANE:elink. (options --applepascal ou --sane) &colon. DecStrLen = 255, SigDigLen = 20 ; exceptions Invalid = 1, Underflow = 2, Overflow = 4, DivByZero = 8, Inexact = 16.
:h2 res=1573 id=C_DOSERROR.DosError
:i1.DosError
:p.:hp2.DosError:ehp2. &colon. Integer, variable de l'unit&ea. Dos. Code d'erreur de la derni&eg.re routine de l'unit&ea. Dos (FindFirst, FindNext, GetFAttr, SetFAttr, GetFTime, Exec...).
:dl tsize=22 break=fit.
:dt.0
:dd.succ&eg.s
:dt.2
:dd.fichier introuvable
:dt.3
:dd.chemin introuvable
:dt.5
:dd.acc&eg.s refus&ea.
:dt.18
:dd.plus de fichiers (fin de FindFirst / FindNext)
:edl.
:xmp.
FindFirst('C&colon.\*.BAK', AnyFile, S);
If DosError = 18 Then WriteLn('Aucun fichier .BAK');
:exmp.
:h2 res=1574 id=C_FILEMODE.FileMode
:i1.FileMode
:p.:hp2.FileMode:ehp2. &colon. Byte, mode d'ouverture utilis&ea. par :link reftype=hd refid=R_RESET.Reset:elink. pour les fichiers typ&ea.s et non typ&ea.s (pas pour les Text).
:dl tsize=22 break=fit.
:dt.0
:dd.lecture seule (pour lire un fichier en lecture seule ou sur CD-ROM)
:dt.1
:dd.&ea.criture seule
:dt.2
:dd.lecture et &ea.criture (valeur par d&ea.faut)
:edl.
:xmp.
FileMode &colon.= 0;
Assign(F, 'D&colon.\DONNEES.BIN');
Reset(F, 1);
:exmp.
:h2 res=1575 id=C_INOUTRES.InOutRes
:i1.InOutRes
:p.:hp2.InOutRes:ehp2. &colon. Integer, code de la derni&eg.re erreur d'entr&ea.e-sortie, rendu (et remis &ag. 0) par :link reftype=hd refid=R_IORESULT.IOResult:elink.. Tant qu'il n'est pas nul, les op&ea.rations d'entr&ea.e-sortie suivantes sont ignor&ea.es en mode {$I-}.
:h2 res=1576 id=C_RANDSEED.RandSeed
:i1.RandSeed
:p.:hp2.RandSeed:ehp2. &colon. LongInt, graine du g&ea.n&ea.rateur de :link reftype=hd refid=R_RANDOM.Random:elink.. :link reftype=hd refid=R_RANDOMIZE.Randomize:elink. l'initialise avec l'horloge ; une valeur fixe donne toujours la m&ec.me suite (RandSeed &colon.= 42 donne Random(100) = 81, puis 33, sous OS2-Zero).
:h2 res=1577 id=C_TEXTATTR.TextAttr
:i1.TextAttr
:p.:hp2.TextAttr:ehp2. &colon. Byte (unit&ea. Crt), attribut courant des caract&eg.res &colon. couleur du texte (bits 0 &ag. 3), du fond (bits 4 &ag. 6), clignotement (bit 7). Valeur de d&ea.part &colon. 7 (gris clair sur noir).
:xmp.
TextAttr &colon.= Yellow + Blue * 16;
WriteLn('Jaune sur bleu');
:exmp.
:h2 res=1578 id=C_WINDMIN.WindMin et WindMax
:i1.WindMin
:i1.WindMax
:p.:hp2.WindMin:ehp2. et :hp2.WindMax:ehp2. &colon. Word (unit&ea. Crt), coins de la fen&ec.tre de texte d&ea.finie par Window. Octet faible = colonne - 1, octet fort = ligne - 1. Sous OS2-Zero, WindMax vaut au d&ea.part 6223 ($184F &colon. 80 colonnes, 25 lignes).
:h2 res=1579 id=C_LASTMODE.LastMode
:i1.LastMode
:p.:hp2.LastMode:ehp2. &colon. Word (unit&ea. Crt), mode texte courant (3 = CO80 sous OS2-Zero). Voir :link reftype=hd refid=C_MODES_TEXTE_DE_CRT.Modes texte de Crt:elink..
:h2 res=1580 id=C_DIRECTVIDEO.DirectVideo, CheckSnow, CheckBreak, CheckEOF
:i1.DirectVideo
:i1.CheckSnow
:i1.CheckBreak
:i1.CheckEOF
:p.:hp2.DirectVideo:ehp2., :hp2.CheckSnow:ehp2., :hp2.CheckBreak:ehp2., :hp2.CheckEOF:ehp2. &colon. Boolean (unit&ea. Crt).
:dl tsize=22 break=fit.
:dt.DirectVideo
:dd.&ea.criture directe dans la m&ea.moire vid&ea.o (Turbo Pascal) ; sans effet sous OS2-Zero
:dt.CheckSnow
:dd.attente du retour de balayage des cartes CGA ; sans effet
:dt.CheckBreak
:dd.Ctrl+Break arr&ec.te le programme
:dt.CheckEOF
:dd.Ctrl+Z marque la fin de l'entr&ea.e au clavier
:edl.
:h2 res=1581 id=C_INPUT_ET_OUTPUT.Input et Output
:i1.Input
:i1.Output
:i1.ErrOutput
:i1.StdErr
:i1.ExitCode
:i1.ExitProc
:i1.ErrorAddr
:p.:hp2.Input:ehp2. et :hp2.Output:ehp2. &colon. dans Turbo Pascal, les fichiers texte standard (clavier et &ea.cran).
:p.Sous OS2PC, ces deux noms sont accept&ea.s :hp2.comme premier param&eg.tre:ehp2. de Write, WriteLn, Read, ReadLn et Eof (WriteLn(Output, 'x') &ea.quivaut &ag. WriteLn('x')), mais ce ne sont pas des variables &colon. Flush(Output), Close(Output), Assign(Output, ...) ou AssignCrt(Output) sont refus&ea.s (&laquo. identificateur non d&ea.clar&ea. &raquo.). Pour rediriger la sortie, &ea.crivez dans votre propre variable Text.
:p.Les variables :hp2.ErrOutput:ehp2., :hp2.StdErr:ehp2., :hp2.ExitCode:ehp2., :hp2.ExitProc:ehp2. et :hp2.ErrorAddr:ehp2. de Turbo Pascal et de Free Pascal n'existent pas &colon. passez le code de retour &ag. :link reftype=hd refid=R_HALT.Halt:elink..
:h2 res=1582 id=C_SYMBOLES_PR_D_FINIS.Symboles pr&ea.d&ea.finis
:i1.Symboles pr&ea.d&ea.finis
:i1.OS2PC (symbole)
:i1.OS2LX
:i1.WIN32
:i1.FPC
:i1.MSDOS
:i1.VER70
:p.Symboles de compilation conditionnelle d&ea.finis par OS2PC (&ag. tester par {$IFDEF}) &colon.
:dl tsize=22 break=fit.
:dt.OS2PC
:dd.destination -COS2 (programme OS2-Zero, la destination par d&ea.faut) et -COS2KRNL
:dt.OS2LX
:dd.destination -COS2LX (ex&ea.cutable LX)
:dt.WIN32, WINDOWS, MSWINDOWS, FPC
:dd.d&ea.finis pour toutes les destinations 32 bits (le runtime d'OS2PC suit Free Pascal et Win32)
:dt.MSDOS, CPU86, CPU87
:dd.toujours d&ea.finis (compatibilit&ea. avec les sources de Turbo Pascal) &colon. MSDOS ne permet donc pas de reconna&ic.tre un programme DOS
:dt.VER10 &ag. VER70
:dd.versions de Turbo Pascal (VER80 avec -tp8)
:edl.
:p.Pour s&ea.parer le code propre &ag. OS2-Zero du code compil&ea. par Free Pascal sous Linux (essais) &colon.
:xmp.
{$IFDEF OS2PC}
Function DosSleep(Ms &colon. LongInt) &colon. LongInt; External 'DOSCALLS';
{$ELSE}
Uses SysUtils;
{$ENDIF}
:exmp.
:h1 res=1583 id=D_DIRECTIVES_DE_COMPILATION.Directives de compilation
:i1.Directives de compilation
:i1.{$
:p.Une directive de compilation est un commentaire qui commence par $ &colon. {$R-}. Plusieurs options d'une lettre se combinent &colon. {$R-,S-,I-}. Elles peuvent aussi se donner &ag. OS2PC par l'option -$ (-$R-).
:ul compact.
:li.:link reftype=hd refid=D__R.$R:elink.
:li.:link reftype=hd refid=D__I.$I:elink.
:li.:link reftype=hd refid=D__B.$B:elink.
:li.:link reftype=hd refid=D__H.$H:elink.
:li.:link reftype=hd refid=D__Q___S___A___N___G___X.$Q, $S, $A, $N, $G, $X:elink.
:li.:link reftype=hd refid=D__M.$M:elink.
:li.:link reftype=hd refid=D__MODE.$MODE:elink.
:li.:link reftype=hd refid=D__APPTYPE.$APPTYPE:elink.
:li.:link reftype=hd refid=D__IMAGEBASE.$IMAGEBASE:elink.
:li.:link reftype=hd refid=D__DEFINE.$DEFINE, $IFDEF et compilation conditionnelle:elink.
:eul.
:p.R&ea.glages par d&ea.faut d'OS2PC &colon. $R+ (bornes), $I+ (entr&ea.es-sorties), $B- (&ea.valuation courte), $H- (cha&ic.nes courtes), $Q-, $A+, $X+.
:h2 res=1584 id=D__R.$R
:i1.$R
:i1.Range checking
:i1.Contr&oc.le des bornes
:p.:hp2.{$R+}:ehp2. / :hp2.{$R-}:ehp2. &colon. contr&oc.le des bornes (range checking).
:dl tsize=22 break=fit.
:dt.Par d&ea.faut
:dd.:hp2.actif:ehp2. ({$R+}) pour les programmes -COS2
:dt.Effet
:dd.un indice de tableau hors bornes, une valeur hors d'un intervalle, le d&ea.bordement d'un Integer, d'un Byte ou d'un Word par Inc, Dec ou une affectation arr&ec.tent le programme &colon. Runtime error 201 at $adresse
:edl.
:p.Avec {$R-}, les valeurs &laquo. tournent &raquo. &colon. Inc d'un Integer &ag. 32767 donne -32768 ; un Word &ag. 0 moins 1 donne 65535. Les programmes d'OS2-Zero commencent par {$R-,S-,I-}.
:xmp.
{$R-}
Var I &colon. Integer;
Begin
  I &colon.= 32767; Inc(I);
  WriteLn(I);   { -32768 }
End.
:exmp.
:h2 res=1585 id=D__I.$I
:i1.$I
:i1.$INCLUDE
:p.:hp2.{$I+}:ehp2. / :hp2.{$I-}:ehp2. &colon. contr&oc.le des erreurs d'entr&ea.e-sortie.
:dl tsize=22 break=fit.
:dt.{$I+} (par d&ea.faut)
:dd.une erreur (fichier absent, disque plein) arr&ec.te le programme avec son code
:dt.{$I-}
:dd.l'erreur est m&ea.moris&ea.e ; le programme la lit par :link reftype=hd refid=R_IORESULT.IOResult:elink. (qui la remet &ag. 0)
:edl.
:p.{$I fichier} ou {$INCLUDE fichier} inclut un autre source &colon. OS2PC le sait faire, mais les sources d'OS2-Zero n'en utilisent pas (un programme = un fichier).
:xmp.
Assign(F, 'C&colon.\ABSENT.TXT');
{$I-} Reset(F); {$I+}
If IOResult <> 0 Then WriteLn('Fichier introuvable');
:exmp.
:h2 res=1586 id=D__B.$B
:i1.$B
:p.:hp2.{$B+}:ehp2. / :hp2.{$B-}:ehp2. &colon. &ea.valuation bool&ea.enne compl&eg.te ou courte.
:dl tsize=22 break=fit.
:dt.{$B-} (par d&ea.faut)
:dd.&ea.valuation courte &colon. dans A And B, B n'est pas &ea.valu&ea. si A est faux ; dans A Or B, B n'est pas &ea.valu&ea. si A est vrai
:dt.{$B+}
:dd.les deux op&ea.randes sont toujours &ea.valu&ea.s
:edl.
:xmp.
If (P <> Nil) And (P^.Valeur > 0) Then ...   { sur grace a B- }
:exmp.
:h2 res=1587 id=D__H.$H
:i1.$H
:i1.$PUSH
:i1.$POP
:p.:hp2.{$H+}:ehp2. / :hp2.{$H-}:ehp2. &colon. dans Free Pascal, String d&ea.signe AnsiString ({$H+}) ou la cha&ic.ne courte de 255 caract&eg.res ({$H-}).
:p.:hp2.Sous OS2PC, la directive est accept&ea.e mais String reste la cha&ic.ne courte:ehp2. &colon. en {$MODE OBJFPC}{$H+}, SizeOf(String) = 256 et une concat&ea.nation s'arr&ec.te &ag. 254 caract&eg.res (v&ea.rifi&ea. sous OS2-Zero). Pour une cha&ic.ne longue, d&ea.clarez explicitement la variable :hp2.AnsiString:ehp2.. {$PUSH} et {$POP} sauvent et r&ea.tablissent ce r&ea.glage.
:h2 res=1588 id=D__Q___S___A___N___G___X.$Q, $S, $A, $N, $G, $X
:i1.$Q
:i1.$S
:i1.$A
:i1.$N
:i1.$G
:i1.$X
:i1.$D
:i1.$L
:p.Autres directives d'une lettre reconnues (seules ou en liste &colon. {$R-,S-,I-}) &colon.
:dl tsize=22 break=fit.
:dt.$Q
:dd.contr&oc.le des d&ea.bordements arithm&ea.tiques (Q- par d&ea.faut)
:dt.$S
:dd.contr&oc.le de la pile (accept&ea. ; la pile fait 1 Mo au moins)
:dt.$A
:dd.alignement (A+ par d&ea.faut ; les enregistrements ne sont pas align&ea.s)
:dt.$N
:dd.coprocesseur (le coprocesseur est toujours utilis&ea. en 32 bits)
:dt.$G
:dd.instructions 80286 (sans effet en 32 bits)
:dt.$X
:dd.syntaxe &ea.tendue &colon. appel d'une fonction comme une proc&ea.dure, PChar (X+ par d&ea.faut)
:edl.
:p.Les autres directives de Turbo Pascal ($D, $L, $E, $F, $O, $V...) sont accept&ea.es et ignor&ea.es.
:h2 res=1589 id=D__M.$M
:i1.$M
:p.:hp2.{$M Pile, TasMin, TasMax}:ehp2. &colon. taille de la pile (et du tas dans Turbo Pascal). Sous OS2-Zero, la pile d'un programme fait au moins 1 Mo ; une valeur plus grande l'agrandit. Les param&eg.tres du tas sont ignor&ea.s (le tas grandit &ag. la demande).
:h2 res=1590 id=D__MODE.$MODE
:i1.$MODE
:i1.$MODESWITCH
:p.:hp2.{$MODE nom}:ehp2. &colon. dialecte du langage (TP, FPC, OBJFPC, DELPHI). Voir :link reftype=hd refid=I_MODES_TP__OBJFPC_ET_DELPHI.Modes TP, OBJFPC et DELPHI:elink..
:p.:hp2.{$MODESWITCH EXCEPTIONS}:ehp2. active Try, Except, Finally, Raise ; :hp2.{$MODESWITCH CLASS}:ehp2. fait lire Class comme Object.
:h2 res=1591 id=D__APPTYPE.$APPTYPE
:i1.$APPTYPE
:p.:hp2.{$APPTYPE GUI}:ehp2. ou :hp2.{$APPTYPE CONSOLE}:ehp2. &colon. type d'application de Free Pascal ; accept&ea.. Sous OS2-Zero, c'est l'importation de PMWIN qui fait d'un programme un programme Presentation Manager.
:h2 res=1592 id=D__IMAGEBASE.$IMAGEBASE
:i1.$IMAGEBASE
:p.:hp2.{$IMAGEBASE $adresse}:ehp2. &colon. adresse de chargement pr&ea.f&ea.r&ea.e d'une biblioth&eg.que (Library). Les DLL d'OS2-Zero se placent entre 00800000h et 00FFFFFFh, chacune &ag. une adresse diff&ea.rente (DOSCALLS, PMWIN, PMGPI... ont la leur) ; &ag. d&ea.faut, le noyau reloge la DLL. Les programmes sont toujours li&ea.s &ag. 00400000h.
:xmp.
Library MaDll;
{$IMAGEBASE $00D80000}
:exmp.
:h2 res=1593 id=D__DEFINE.$DEFINE, $IFDEF et compilation conditionnelle
:i1.$DEFINE
:i1.$UNDEF
:i1.$IFDEF
:i1.$IFNDEF
:i1.$IFOPT
:i1.$ELSE
:i1.$ENDIF
:p.Compilation conditionnelle &colon.
:dl tsize=22 break=fit.
:dt.{$DEFINE Sym}
:dd.d&ea.finit le symbole Sym
:dt.{$UNDEF Sym}
:dd.le supprime
:dt.{$IFDEF Sym}
:dd.compile la suite si Sym est d&ea.fini
:dt.{$IFNDEF Sym}
:dd.compile la suite si Sym n'est pas d&ea.fini
:dt.{$IFOPT R+}
:dd.compile la suite si l'option R est active
:dt.{$ELSE}
:dd.sinon
:dt.{$ENDIF}
:dd.fin du bloc conditionnel
:edl.
:p.Les symboles se d&ea.finissent aussi par l'option -D d'OS2PC (-DDEBUG). {$DEFINE QUICKPASCAL}, {$DEFINE APPLEPASCAL} et {$DEFINE SANE} activent les modes correspondants. Voir :link reftype=hd refid=C_SYMBOLES_PR_D_FINIS.Symboles pr&ea.d&ea.finis:elink..
:xmp.
{$IFDEF OS2PC}
Function DosBeep(Freq, Duree &colon. LongInt) &colon. LongInt; External 'DOSCALLS';
{$ENDIF}
Begin
  {$IFDEF DEBUG} WriteLn('mode debogage'); {$ENDIF}
  {$IFDEF OS2PC} DosBeep(440, 100); {$ENDIF}
End.
:exmp.
:h1 res=1594 id=E_ERREURS.Erreurs
:i1.Erreurs
:ul compact.
:li.:link reftype=hd refid=E_CODES_D_ERREUR_D_EX_CUTION.Codes d'erreur d'ex&ea.cution:elink. &colon. Runtime error N at $adresse.
:li.:link reftype=hd refid=E_CODES_D_ERREUR_D_ENTR_E_SORTIE.Codes d'erreur d'entr&ea.e-sortie:elink. &colon. IOResult.
:li.:link reftype=hd refid=E_MESSAGES_DU_COMPILATEUR.Messages du compilateur:elink. &colon. OS2PC&colon. FATAL&colon. ...
:eul.
:h2 res=1595 id=E_CODES_D_ERREUR_D_EX_CUTION.Codes d'erreur d'ex&ea.cution
:i1.Codes d'erreur d'ex&ea.cution
:i1.Runtime error
:i1.SYS1804
:i1.Erreur 200
:i1.Erreur 201
:i1.Erreur 216
:p.Une erreur d'ex&ea.cution arr&ec.te le programme avec le message &colon.
:xmp.
Runtime error N at $00401234
:exmp.
:p.L'adresse est celle de l'instruction en cause (le programme est li&ea. &ag. 00400000h ; l'option -asm d'OS2PC donne le code produit pour la retrouver).
:dl tsize=22 break=fit.
:dt.2, 3, 5...
:dd.erreur d'entr&ea.e-sortie non contr&oc.l&ea.e ({$I+}) &colon. voir :link reftype=hd refid=E_CODES_D_ERREUR_D_ENTR_E_SORTIE.Codes d'erreur d'entr&ea.e-sortie:elink.
:dt.200
:dd.division par z&ea.ro (enti&eg.re ou r&ea.elle)
:dt.201
:dd.hors bornes ({$R+}) &colon. indice de tableau, intervalle, d&ea.bordement d'un Integer, Byte ou Word
:dt.202
:dd.d&ea.bordement de la pile (r&ea.cursivit&ea. trop profonde)
:dt.205
:dd.d&ea.bordement du coprocesseur (r&ea.sultat r&ea.el trop grand)
:dt.206
:dd.sous-d&ea.passement du coprocesseur
:dt.207
:dd.op&ea.ration r&ea.elle invalide (Sqrt(-1), Ln(0), conversion impossible)
:dt.215
:dd.d&ea.bordement arithm&ea.tique entier
:dt.216
:dd.acc&eg.s m&ea.moire interdit (pointeur Nil ou invalide)
:dt.217
:dd.exception (Raise) non attrap&ea.e
:dt.N
:dd.code pass&ea. &ag. :link reftype=hd refid=R_RUNERROR.RunError:elink.
:edl.
:p.Les erreurs du processeur sont re&cc.ues par le filtre d'exceptions du runtime d'OS2PC (codes de Free Pascal).
:p.:hp7.Erreurs de chargement:ehp7.
:p.Avant m&ec.me son d&ea.marrage, le noyau peut refuser un programme &colon. &laquo. SYS1804 &colon. La fonction X de Y.DLL n'est pas disponible &raquo. (une fonction import&ea.e par External n'existe pas dans la DLL), &laquo. SYS0191 &raquo. (importation par ordinal d'un programme PE).
:h2 res=1596 id=E_CODES_D_ERREUR_D_ENTR_E_SORTIE.Codes d'erreur d'entr&ea.e-sortie
:i1.Codes d'erreur d'entr&ea.e-sortie
:i1.IOResult (codes)
:p.Codes rendus par :link reftype=hd refid=R_IORESULT.IOResult:elink. (en {$I-}) ou affich&ea.s en erreur d'ex&ea.cution (en {$I+}) &colon.
:dl tsize=22 break=fit.
:dt.2
:dd.fichier introuvable
:dt.3
:dd.chemin introuvable (r&ea.pertoire ou unit&ea. absents)
:dt.4
:dd.trop de fichiers ouverts
:dt.5
:dd.acc&eg.s refus&ea. (fichier en lecture seule, CD-ROM, r&ea.pertoire)
:dt.6
:dd.descripteur invalide
:dt.15
:dd.unit&ea. invalide
:dt.16
:dd.suppression du r&ea.pertoire courant
:dt.18
:dd.plus de fichiers (DosError de FindFirst / FindNext)
:dt.32
:dd.fichier utilis&ea. par un autre programme
:dt.100
:dd.lecture incompl&eg.te (BlockRead sans variable Lus)
:dt.101
:dd.&ea.criture incompl&eg.te (disque plein ; BlockWrite)
:dt.103
:dd.fichier non ouvert
:edl.
:p.Les codes de 1 &ag. 99 sont ceux du noyau (m&ec.mes num&ea.ros que les SYSnnnn d'OS/2 &colon. 2 = SYS0002). La lecture d'un nombre mal &ea.crit par Read ne produit pas d'erreur 106 &colon. lisez une cha&ic.ne puis convertissez-la par :link reftype=hd refid=R_VAL.Val:elink..
:xmp.
{$I-}
MkDir('C&colon.\TRAVAIL');
Case IOResult Of
  0 &colon. WriteLn('Cr'#130#130);
  5 &colon. WriteLn('Existe d'#130'j'#133);
Else WriteLn('Erreur');
End;
:exmp.
:h2 res=1597 id=E_MESSAGES_DU_COMPILATEUR.Messages du compilateur
:i1.Messages du compilateur
:i1.Erreur 3
:i1.Identificateur non d&ea.clar&ea.
:i1.Identificateur d&ea.j&ag. d&ea.clar&ea.
:p.OS2PC s'arr&ec.te &ag. la premi&eg.re erreur et l'&ea.crit sur sa sortie standard &colon.
:xmp.
OS2PC&colon. FATAL&colon. ligne 12 &colon. Type non declare&colon. TFICHE
:exmp.
:p.Pascal Developer lit ces lignes et les affiche dans la fen&ec.tre Messages (double clic &colon. la ligne en cause).
:p.:hp7.Messages fr&ea.quents:ehp7.
:dl tsize=22 break=fit.
:dt.identificateur(s) non d&ea.clar&ea.(s) ... erreur 3
:dd.la liste NOM(ligne) donne chaque identificateur inconnu. D&ea.clarez la variable, la constante ou l'External manquant ; une routine propre &ag. Turbo Pascal ou Free Pascal non fournie par OS2PC s'entoure de {$IFNDEF OS2PC} ... {$ENDIF}
:dt.identificateur d&ea.j&ag. d&ea.clar&ea. &colon. X (lignes ...)
:dd.deux d&ea.clarations du m&ec.me nom dans la m&ec.me port&ea.e (ou m&ea.thode d'objet, ou surcharge, non prises en charge)
:dt.Type non d&ea.clar&ea. &colon. X
:dd.type inconnu (TextRec, TObject... ne sont pas pr&ea.d&ea.finis)
:dt.";" attendu, "," ou ")" attendu
:dd.erreur de syntaxe
:dt.types incompatibles
:dd.affectation ou param&eg.tre d'un mauvais type
:dt.expression bool&ea.enne attendue
:dd.condition d'un If, While ou Until
:dt.ordinal attendu, entier attendu
:dd.For, Case, Inc, indice
:dt.variable attendue
:dd.param&eg.tre Var avec une expression
:dt.les fichiers doivent &ec.tre pass&ea.s par Var
:dd.param&eg.tre fichier sans Var
:dt.champ inconnu &colon. X
:dd.champ absent de l'enregistrement
:dt.appel de fonction utilis&ea. comme instruction
:dd.(selon {$X})
:dt.fichier include introuvable
:dd.{$I fichier}
:dt.exports &colon. proc&ea.dure introuvable
:dd.nom inconnu dans Exports
:dt.[asm] instruction non assembl&ea.e
:dd.instruction que l'assembleur int&ea.gr&ea. ne conna&ic.t pas &colon. d&ea.faut du compilateur, pas du programme
:dt.m&ea.moire insuffisante (tables du compilateur)
:dd.source trop grand
:edl.
:p.:hp7.Avertissements:ehp7.
:p.Avec l'option -w &colon. &laquo. OS2PC&colon. warning&colon. ... &raquo. (identificateur inutilis&ea., conversion douteuse). Ils n'arr&ec.tent pas la compilation.
:p.:hp7.Code de retour:ehp7.
:p.OS2PC rend 0 si la compilation a r&ea.ussi, 1 sinon (utilisable dans un .CMD &colon. IF ERRORLEVEL 1).
:h1 res=1598 id=A_APPELER_L_API_D_OS_2.Appeler l'API d'OS/2
:i1.Appeler l'API d'OS/2
:i1.OS/2 (API)
:p.Un programme d'OS2-Zero utilise directement l'API d'OS/2 (Dos*, Win*, Gpi*, Vio*, Kbd*, Mou*) en d&ea.clarant les fonctions dont il a besoin par External. Il n'y a pas d'unit&ea. OS2DEF, OS2BASE ou OS2PM &colon. chaque programme d&ea.clare lui-m&ec.me ses constantes (WM_*, FCF_*...) et ses fonctions, comme le font tous les programmes du syst&eg.me.
:ul compact.
:li.:link reftype=hd refid=A_D_CLARER_UNE_FONCTION_EXTERNAL.D&ea.clarer une fonction External:elink.
:li.:link reftype=hd refid=A_PARAM_TRES_32_BITS_ET_ADRESSES.Param&eg.tres 32 bits et adresses:elink.
:li.:link reftype=hd refid=A_PROGRAMME_PRESENTATION_MANAGER.Programme Presentation Manager minimal:elink.
:li.:link reftype=hd refid=A_DOSCALLS.Fonctions Dos* de DOSCALLS.DLL:elink.
:li.:link reftype=hd refid=A_PMWIN.Fonctions Win* de PMWIN.DLL:elink.
:li.:link reftype=hd refid=A_PMGPI.Fonctions Gpi* de PMGPI.DLL:elink.
:li.:link reftype=hd refid=A_VIOKBDMOU.Fonctions Vio, Kbd et Mou:elink.
:eul.
:p.Les sources d'OS2-Zero (https&colon.//github.com/gladir/OS2-0) sont la meilleure collection d'exemples &colon. jeux (LUNAR.PAS), applications (APPS/ARCHITEC.PAS), serveurs (APPS/WEBSRV.PAS).
:h2 res=1599 id=A_D_CLARER_UNE_FONCTION_EXTERNAL.D&ea.clarer une fonction External
:i1.D&ea.clarer une fonction External
:i1.API
:p.Les programmes d'OS2-Zero appellent le syst&eg.me directement par les DLL, en d&ea.clarant chaque fonction utilis&ea.e &colon.
:xmp.
Function WinInitialize(Fl &colon. LongInt) &colon. LongInt; External 'PMWIN';
Function DosSleep(Ms &colon. LongInt) &colon. LongInt; External 'DOSCALLS';
Function GpiLine(Hps, PPt &colon. LongInt) &colon. LongInt; External 'PMGPI';
Function KTaskCtl(Op, P1, P2, P3 &colon. LongInt) &colon. LongInt; External 'DOSCALLS' Name 'KrnTaskCtl';
:exmp.
:p.:hp7.R&eg.gles:ehp7.
:ul compact.
:li.Le nom de la DLL s'&ea.crit sans .DLL &colon. 'DOSCALLS', 'PMWIN', 'PMGPI', 'VIOCALLS', 'KBDCALLS', 'MOUCALLS', 'TCPIP32', 'MDM'...
:li.L'importation se fait :hp2.par nom:ehp2.. Sans Name, le nom Pascal est cherch&ea. ; avec Name, le nom exact de la DLL.
:li.Tous les param&eg.tres sont des :hp2.valeurs de 32 bits:ehp2. (LongInt). Une adresse se passe par LongInt(@Variable) ; une cha&ic.ne par l'adresse d'un tampon termin&ea. par #0. Voir :link reftype=hd refid=A_PARAM_TRES_32_BITS_ET_ADRESSES.Param&eg.tres 32 bits et adresses:elink..
:li.La fonction rend en g&ea.n&ea.ral un code (0 = succ&eg.s pour les Dos*, un descripteur ou un bool&ea.en pour les Win* et Gpi*). Mettez le r&ea.sultat dans une variable (Dummy &colon.= WinSetFocus(...)) &colon. le r&ea.sultat est obligatoire &ag. l'appel d'une fonction.
:li.Le noyau exporte aussi sous le nom DOSCALLS ses propres fonctions (KrnTaskCtl, KrnSesCtl, KrnDiskCtl...) et des fonctions au nom Win32 (GetTickCount, Sleep, SetStdHandle...) utilis&ea.es par le runtime.
:li.Si la fonction n'existe pas, le programme ne d&ea.marre pas &colon. &laquo. SYS1804 &colon. La fonction X de Y.DLL n'est pas disponible &raquo..
:eul.
:h2 res=1600 id=A_PARAM_TRES_32_BITS_ET_ADRESSES.Param&eg.tres 32 bits et adresses
:i1.Param&eg.tres 32 bits et adresses
:i1.ASCIIZ
:i1.LongInt(@
:p.L'API d'OS/2 prend des valeurs de 32 bits &colon. descripteurs (HAB, HWND, HPS...), entiers ULONG, et adresses de structures ou de cha&ic.nes.
:p.:hp7.Passer une adresse:ehp7.
:xmp.
Var Rc &colon. Array[0..3] Of LongInt;     { RECTL }
Dummy &colon.= WinQueryWindowRect(H, LongInt(@Rc));
:exmp.
:p.:hp7.Passer une cha&ic.ne (ASCIIZ):ehp7.
:xmp.
Var ZBuf &colon. Array[0..255] Of Char;
Function Z(S &colon. String) &colon. LongInt;
Var K &colon. LongInt;
Begin
  For K &colon.= 1 To Length(S) Do ZBuf[K - 1] &colon.= S[K];
  ZBuf[Length(S)] &colon.= #0;
  Z &colon.= LongInt(@ZBuf);
End;
&period...
Dummy &colon.= WinMessageBox(HWND_DESKTOP, Fr, Z('Bonjour'), Z2('Titre'), 0, MB_OK);
:exmp.
:p.Attention &colon. un seul tampon pour deux cha&ic.nes du m&ec.me appel donnerait deux fois le m&ec.me texte &colon. utilisez deux tampons (Z et Z2), comme les programmes d'OS2-Zero.
:p.:hp7.Recevoir une valeur:ehp7.
:xmp.
Var Act, Hf &colon. LongInt;
Rc &colon.= DosOpen(Z('C&colon.\CONFIG.SYS'), LongInt(@Hf), LongInt(@Act), 0, 0, 1, $40, 0);
:exmp.
:p.:hp7.Proc&ea.dure de fen&ec.tre:ehp7.
:p.L'adresse d'une routine se passe par LongInt(@ProcFenetre) ; la routine a quatre param&eg.tres LongInt et rend un LongInt.
:p.:hp7.Structures:ehp7.
:p.Reproduisez les structures d'OS/2 avec des Array Of LongInt ou des Record aux champs exacts (pas d'alignement ajout&ea. par OS2PC) &colon. QMSG = 7 LongInt, POINTL = 2 LongInt, RECTL = 4 LongInt, SWP = 9 LongInt.
:h2 res=1601 id=A_PROGRAMME_PRESENTATION_MANAGER.Programme Presentation Manager minimal
:i1.Programme Presentation Manager minimal
:i1.WinCreateStdWindow (exemple)
:i1.Proc&ea.dure de fen&ec.tre
:p.Le squelette de tout programme Presentation Manager d'OS2-Zero &colon. une fen&ec.tre avec barre de titre, menu syst&eg.me, boutons, qui affiche un texte et se ferme proprement.
:xmp.
Program Fenetre;
{$R-,S-,I-}
Const
  WM_PAINT = $0023; WM_CLOSE = $0029; WM_QUIT = $002A;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_SIZEBORDER = 8;
  FCF_MINBUTTON = $10; FCF_MAXBUTTON = $20; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80;
  CLR_PALEGRAY = 15; CLR_BLACK = -1;
Function WinInitialize(Fl &colon. LongInt) &colon. LongInt; External 'PMWIN';
Function WinCreateMsgQueue(Hab, N &colon. LongInt) &colon. LongInt; External 'PMWIN';
Function WinRegisterClass(Hab, PName, Proc, Style, Cb &colon. LongInt) &colon. LongInt; External 'PMWIN';
Function WinCreateStdWindow(HPar, Style, PFl, PCls, PTitle, CStyle, Hmod, Id, PClient &colon. LongInt) &colon. LongInt; External 'PMWIN';
Function WinSetWindowPos(H, HB, X, Y, Cx, Cy, Fl &colon. LongInt) &colon. LongInt; External 'PMWIN';
Function WinGetMsg(Hab, P, HF, First, Last &colon. LongInt) &colon. LongInt; External 'PMWIN';
Function WinDispatchMsg(Hab, P &colon. LongInt) &colon. LongInt; External 'PMWIN';
Function WinDefWindowProc(H, Msg, Mp1, Mp2 &colon. LongInt) &colon. LongInt; External 'PMWIN';
Function WinPostMsg(H, Msg, Mp1, Mp2 &colon. LongInt) &colon. LongInt; External 'PMWIN';
Function WinBeginPaint(H, Hps, P &colon. LongInt) &colon. LongInt; External 'PMWIN';
Function WinEndPaint(Hps &colon. LongInt) &colon. LongInt; External 'PMWIN';
Function WinFillRect(Hps, P, C &colon. LongInt) &colon. LongInt; External 'PMWIN';
Function WinDestroyWindow(H &colon. LongInt) &colon. LongInt; External 'PMWIN';
Function GpiSetColor(Hps, C &colon. LongInt) &colon. LongInt; External 'PMGPI';
Function GpiCharStringAt(Hps, PPt, N, P &colon. LongInt) &colon. LongInt; External 'PMGPI';
Var
  Hab, Hmq, Fr, Cl, Fl, Dummy &colon. LongInt;
  Qmsg &colon. Array[0..7] Of LongInt;
  ZBuf, ZBuf2 &colon. Array[0..255] Of Char;
Function Z(S &colon. String) &colon. LongInt;
Var K &colon. LongInt;
Begin
  For K &colon.= 1 To Length(S) Do ZBuf[K - 1] &colon.= S[K];
  ZBuf[Length(S)] &colon.= #0;
  Z &colon.= LongInt(@ZBuf);
End;
Function Z2(S &colon. String) &colon. LongInt;
Var K &colon. LongInt;
Begin
  For K &colon.= 1 To Length(S) Do ZBuf2[K - 1] &colon.= S[K];
  ZBuf2[Length(S)] &colon.= #0;
  Z2 &colon.= LongInt(@ZBuf2);
End;
Procedure Paint(H &colon. LongInt);
Var Hps &colon. LongInt; Rc &colon. Array[0..3] Of LongInt; Pt &colon. Array[0..1] Of LongInt;
    S &colon. String;
Begin
  Hps &colon.= WinBeginPaint(H, 0, LongInt(@Rc));
  Dummy &colon.= WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
  Dummy &colon.= GpiSetColor(Hps, CLR_BLACK);
  S &colon.= 'Bonjour, Presentation Manager !';
  Pt[0] &colon.= 20; Pt[1] &colon.= 100;
  Dummy &colon.= GpiCharStringAt(Hps, LongInt(@Pt), Length(S), Z(S));
  Dummy &colon.= WinEndPaint(Hps);
End;
Function MainProc(H, Msg, Mp1, Mp2 &colon. LongInt) &colon. LongInt;
Begin
  MainProc &colon.= 0;
  Case Msg Of
    WM_PAINT &colon. Paint(H);
    WM_CLOSE &colon. Dummy &colon.= WinPostMsg(H, WM_QUIT, 0, 0);
  Else
    MainProc &colon.= WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;
Begin
  Hab &colon.= WinInitialize(0);
  Hmq &colon.= WinCreateMsgQueue(Hab, 0);
  Dummy &colon.= WinRegisterClass(Hab, Z('FenetreMain'), LongInt(@MainProc), 0, 0);
  Fl &colon.= FCF_TITLEBAR Or FCF_SYSMENU Or FCF_SIZEBORDER Or FCF_MINBUTTON Or
        FCF_MAXBUTTON Or FCF_TASKLIST;
  Fr &colon.= WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('FenetreMain'),
          Z2('Ma premi'#138're fen'#136'tre'), 0, 0, 0, LongInt(@Cl));
  Dummy &colon.= WinSetWindowPos(Fr, HWND_TOP, 100, 100, 400, 250,
          SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do
    Dummy &colon.= WinDispatchMsg(Hab, LongInt(@Qmsg));
  Dummy &colon.= WinDestroyWindow(Fr);
End.
:exmp.
:p.:hp7.Comment il marche:ehp7.
:ul compact.
:li.WinInitialize et WinCreateMsgQueue ouvrent la session Presentation Manager du programme.
:li.WinRegisterClass enregistre la classe de la zone cliente et sa :hp2.proc&ea.dure de fen&ec.tre:ehp2. (MainProc), appel&ea.e par PM pour chaque message.
:li.WinCreateStdWindow cr&ea.e le cadre (titre, menu syst&eg.me, bordure, boutons &colon. drapeaux FCF_*) et la zone cliente.
:li.La boucle WinGetMsg / WinDispatchMsg distribue les messages jusqu'&ag. WM_QUIT.
:li.WM_PAINT &colon. la fen&ec.tre se redessine entre WinBeginPaint et WinEndPaint ; les coordonn&ea.es GPI partent du coin :hp2.inf&ea.rieur gauche:ehp2..
:li.Les messages non trait&ea.s vont &ag. WinDefWindowProc.
:eul.
:p.Pour un menu, copiez la charpente d'un programme d'OS2-Zero (proc&ea.dures MSubBegin, MAdd, MSubEnd et WinCreateMenu, coches par MM_SETITEMATTR) &colon. par exemple APPS/ARCHITEC.PAS ou LUNAR.PAS.
:h2 res=1602 id=A_DOSCALLS.Fonctions Dos* de DOSCALLS.DLL
:i1.Fonctions Dos* de DOSCALLS.DLL
:i1.DOSCALLS.DLL
:i1.DosAllocMem
:i1.DosAllocSharedMem
:i1.DosBeep
:i1.DosClose
:i1.DosCopy
:i1.DosCreateDir
:i1.DosCreateEventSem
:i1.DosCreateMutexSem
:i1.DosCreateThread
:i1.DosDelete
:i1.DosDeleteDir
:i1.DosExecPgm
:i1.DosExit
:i1.DosFindClose
:i1.DosFindFirst
:i1.DosFindNext
:i1.DosFreeMem
:i1.DosFreeModule
:i1.DosGetDateTime
:i1.DosGetNamedSharedMem
:i1.DosKillProcess
:i1.DosLoadModule
:i1.DosMove
:i1.DosOpen
:i1.DosPostEventSem
:i1.DosQueryCurrentDir
:i1.DosQueryCurrentDisk
:i1.DosQueryPathInfo
:i1.DosQueryProcAddr
:i1.DosQuerySysInfo
:i1.DosRead
:i1.DosReleaseMutexSem
:i1.DosRequestMutexSem
:i1.DosScanEnv
:i1.DosSetCurrentDir
:i1.DosSetDefaultDisk
:i1.DosSetFilePtr
:i1.DosSleep
:i1.DosWaitChild
:i1.DosWaitEventSem
:i1.DosWrite
:p.Fichiers, r&ea.pertoires, m&ea.moire, processus, fils, s&ea.maphores, modules, date et heure, temporisation. Elles rendent 0 en cas de succ&eg.s, sinon un code d'erreur (m&ec.mes num&ea.ros que SYSnnnn).
:p.D&ea.claration type &colon. Function Nom(Param&eg.tres &colon. LongInt) &colon. LongInt; External 'DOSCALLS';
:p.:hp7.Fonctions principales:ehp7.
:dl tsize=30 break=all.
:dt.:hp2.DosOpen(PName, PHf, PAct, Cb, Attr, Fl, Mode, PEa):ehp2.
:dd.ouvre ou cr&ea.e un fichier ; le descripteur est &ea.crit &ag. l'adresse PHf
:dt.:hp2.DosRead(H, PBuf, Cb, PLus):ehp2.
:dd.lit Cb octets
:dt.:hp2.DosWrite(H, PBuf, Cb, PEcrits):ehp2.
:dd.&ea.crit Cb octets
:dt.:hp2.DosClose(H):ehp2.
:dd.ferme un fichier
:dt.:hp2.DosSetFilePtr(H, Dep, Methode, PPos):ehp2.
:dd.d&ea.place la position (0 d&ea.but, 1 courant, 2 fin)
:dt.:hp2.DosDelete(PName):ehp2.
:dd.supprime un fichier
:dt.:hp2.DosMove(PAncien, PNouveau):ehp2.
:dd.renomme ou d&ea.place
:dt.:hp2.DosCopy(PSrc, PDst, Opt):ehp2.
:dd.copie un fichier
:dt.:hp2.DosCreateDir(PName, PEa):ehp2.
:dd.cr&ea.e un r&ea.pertoire
:dt.:hp2.DosDeleteDir(PName):ehp2.
:dd.supprime un r&ea.pertoire
:dt.:hp2.DosFindFirst(PMasque, PHDir, Attr, PBuf, Cb, PNombre, Niveau):ehp2.
:dd.cherche des fichiers
:dt.:hp2.DosFindNext(HDir, PBuf, Cb, PNombre):ehp2.
:dd.fichier suivant
:dt.:hp2.DosFindClose(HDir):ehp2.
:dd.termine la recherche
:dt.:hp2.DosQueryPathInfo(PName, Niveau, PInfo, Cb):ehp2.
:dd.taille, dates et attributs d'un fichier
:dt.:hp2.DosQueryCurrentDisk(PUnite, PCarte):ehp2.
:dd.unit&ea. courante
:dt.:hp2.DosSetDefaultDisk(N):ehp2.
:dd.change d'unit&ea.
:dt.:hp2.DosQueryCurrentDir(Unite, PBuf, PCb):ehp2.
:dd.r&ea.pertoire courant
:dt.:hp2.DosSetCurrentDir(PName):ehp2.
:dd.change de r&ea.pertoire
:dt.:hp2.DosAllocMem(PPb, Cb, Drapeaux):ehp2.
:dd.alloue de la m&ea.moire
:dt.:hp2.DosFreeMem(P):ehp2.
:dd.la lib&eg.re
:dt.:hp2.DosAllocSharedMem(PPb, PNom, Cb, Drapeaux):ehp2.
:dd.m&ea.moire partag&ea.e nomm&ea.e (\SHAREMEM\...)
:dt.:hp2.DosGetNamedSharedMem(PPb, PNom, Drapeaux):ehp2.
:dd.acc&eg.de &ag. une m&ea.moire partag&ea.e
:dt.:hp2.DosExecPgm(PObj, CbObj, Drapeaux, PArgs, PEnv, PRes, PName):ehp2.
:dd.lance un programme (0 synchrone, 2 asynchrone avec r&ea.sultat, 4 en arri&eg.re-plan)
:dt.:hp2.DosWaitChild(Action, Option, PRes, PPid, Pid):ehp2.
:dd.attend la fin d'un processus fils
:dt.:hp2.DosKillProcess(Action, Pid):ehp2.
:dd.arr&ec.te un processus
:dt.:hp2.DosCreateThread(PTid, PFn, Param, Drapeaux, CbPile):ehp2.
:dd.cr&ea.e un fil d'ex&ea.cution
:dt.:hp2.DosSleep(Ms):ehp2.
:dd.endort le fil
:dt.:hp2.DosCreateEventSem / DosPostEventSem / DosWaitEventSem:ehp2.
:dd.s&ea.maphores d'&ea.v&ea.nement
:dt.:hp2.DosCreateMutexSem / DosRequestMutexSem / DosReleaseMutexSem:ehp2.
:dd.s&ea.maphores d'exclusion
:dt.:hp2.DosLoadModule(PObj, CbObj, PName, PHmod):ehp2.
:dd.charge une DLL
:dt.:hp2.DosQueryProcAddr(Hmod, Ordinal, PName, PPfn):ehp2.
:dd.adresse d'une fonction d'une DLL
:dt.:hp2.DosFreeModule(Hmod):ehp2.
:dd.lib&eg.re la DLL
:dt.:hp2.DosGetDateTime(P):ehp2.
:dd.date et heure (structure DATETIME d'OS/2)
:dt.:hp2.DosScanEnv(PName, PPValeur):ehp2.
:dd.lit une variable d'environnement
:dt.:hp2.DosBeep(Freq, Duree):ehp2.
:dd.son sur le haut-parleur
:dt.:hp2.DosExit(Action, Code):ehp2.
:dd.termine le fil ou le processus
:dt.:hp2.DosQuerySysInfo(Premier, Dernier, PBuf, Cb):ehp2.
:dd.informations du syst&eg.me (version, m&ea.moire...)
:edl.
:p.:hp7.Toutes les fonctions export&ea.es (319):ehp7.
:p.Liste relev&ea.e dans les exportations de DOSCALLS.DLL (DLL/DOSCALLS.PAS). Les param&eg.tres et les structures suivent la documentation d'OS/2 Warp ; pour la d&ea.claration exacte, cherchez la fonction dans les sources d'OS2-Zero.
:xmp.
DosAcknowledgeSignalException DosAddMuxWaitSem DosAliasMem DosAllocHuge
DosAllocMem DosAllocSeg DosAllocSharedMem DosAllocShrSeg
DosAllocThreadLocalMemory DosAsyncTimer DosBeep DosBufReset DosCallBack
DosCallNmPipe DosCallNPipe DosCancelLockRequest DosCancelLockRequestL
DosCaseMap DosChDir DosChgFilePtr DosCLIAccess DosClose DosCloseEventSem
DosCloseMutexSem DosCloseMuxWaitSem DosCloseSem DosCloseVDD
DosConnectNmPipe DosConnectNPipe DosCopy DosCreateCSAlias DosCreateDir
DosCreateEventSem DosCreateMutexSem DosCreateMuxWaitSem DosCreateNPipe
DosCreatePipe DosCreateSem DosCreateThread DosCreateThread2 DosCwait
DosDebug DosDelete DosDeleteDir DosDeleteMuxWaitSem DosDevConfig
DosDevIOCtl DosDevIOCtl2 DosDisconnectNmPipe DosDisConnectNPipe
DosDumpProcess DosDupHandle DosEditName DosEnterCritSec
DosEnterMustComplete DosEnumAttribute DosErrClass DosError DosExecPgm
DosExit DosExitCritSec DosExitList DosExitMustComplete DosFileIO
DosFileLocks DosFindClose DosFindFirst DosFindFirst2 DosFindNext
DosFlagProcess DosForceDelete DosForceSystemDump DosFreeMem DosFreeModule
DosFreeResource DosFreeSeg DosFreeThreadLocalMemory DosFSAttach DosFSCtl
DosFSRamSemClear DosFSRamSemRequest DosGetCollate DosGetCP DosGetCtryInfo
DosGetDateTime DosGetDBCSEv DosGetEnv DosGetHugeShift DosGetInfoBlocks
DosGetInfoSeg DosGetMachineMode DosGetMessage DosGetModHandle DosGetModName
DosGetNamedSharedMem DosGetPID DosGetPPID DosGetProcAddr
DosGetProcessorStatus DosGetPrty DosGetResource DosGetResource2 DosGetSeg
DosGetSharedMem DosGetShrSeg DosGetVersion DosGiveSeg DosGiveSharedMem
DosHoldSignal DosICreateThread DosIExecPgm DosInsertMessage DosInsMessage
DosIQueryMessageCP DosIRead DosISemRequest DosISemWait DosISysSemClear
DosISysSemSet DosIWrite DosKillProcess DosKillThread DosListIO DosListIOL
DosLoadModule DosLockSeg DosMakeNmPipe DosMakePipe DosMapCase DosMemAvail
DosMkDir DosMkDir2 DosMonClose DosMonOpen DosMonRead DosMonReg DosMonWrite
DosMove DosMuxSemWait DosNewSize DosOpen DosOpen2 DosOpenEventSem DosOpenL
DosOpenMutexSem DosOpenMuxWaitSem DosOpenSem DosOpenVDD DosPeekNmPipe
DosPeekNPipe DosPerfSysCall DosPhysicalDisk DosPortAccess DosPostEventSem
DosProtectClose DosProtectEnumAttribute DosProtectOpen DosProtectOpenL
DosProtectQueryFHState DosProtectQueryFileInfo DosProtectRead
DosProtectSetFHState DosProtectSetFileInfo DosProtectSetFileLocks
DosProtectSetFileLocksL DosProtectSetFilePtr DosProtectSetFilePtrL
DosProtectSetFileSize DosProtectSetFileSizeL DosProtectWrite DosPtrace
DosPutMessage DosQAppType DosQCurDir DosQCurDisk DosQFHandState
DosQFileInfo DosQFileMode DosQFSAttach DosQFSInfo DosQHandType
DosQNmPHandState DosQNmPipeInfo DosQNmPipeSemState DosQPathInfo DosQSysInfo
DosQueryABIOSSupport DosQueryAppType DosQueryCollate DosQueryCp
DosQueryCtryInfo DosQueryCurrentDir DosQueryCurrentDisk DosQueryDBCSEnv
DosQueryEventSem DosQueryExtLIBPATH DosQueryFHState DosQueryFileInfo
DosQueryFSAttach DosQueryFSInfo DosQueryHType DosQueryMem DosQueryMemState
DosQueryMessageCP DosQueryModFromCS DosQueryModFromEIP DosQueryModuleHandle
DosQueryModuleName DosQueryMutexSem DosQueryMuxWaitSem DosQueryNPHState
DosQueryNPipeInfo DosQueryNPipeSemState DosQueryPathInfo DosQueryProcAddr
DosQueryProcType DosQueryResourceSize DosQuerySysInfo
DosQueryThreadAffinity DosQueryThreadContext DosQueryVerify DosQVerify
DosR2StackRealloc DosRaiseException DosRead DosReadAsync DosReallocHuge
DosReallocSeg DosReleaseMutexSem DosReplaceModule DosRequestMutexSem
DosRequestVDD DosResetBuffer DosResetEventSem DosResumeThread DosRmDir
DosScanEnv DosSearchPath DosSelectDisk DosSemClear DosSemRequest DosSemSet
DosSemSetWait DosSemWait DosSendSignal DosSendSignalException DosSetCP
DosSetCurrentDir DosSetDateTime DosSetDefaultDisk DosSetExceptionHandler
DosSetExtLIBPATH DosSetFHandState DosSetFHState DosSetFileInfo
DosSetFileLocks DosSetFileLocksL DosSetFileMode DosSetFilePtr
DosSetFilePtrL DosSetFileSize DosSetFileSizeL DosSetFSInfo DosSetMaxFH
DosSetMem DosSetNmPHandState DosSetNmPipeSem DosSetNPHState DosSetNPipeSem
DosSetPathInfo DosSetPriority DosSetProcCP DosSetProcessCp
DosSetProcessorStatus DosSetPrty DosSetRelMaxFH DosSetSigHandler
DosSetSignalExceptionFocus DosSetThreadAffinity DosSetVec DosSetVerify
DosShutdown DosSizeSeg DosSleep DosStartTimer DosStopTimer DosSubAlloc
DosSubAllocMem DosSubFree DosSubFreeMem DosSubSet DosSubSetMem
DosSubUnsetMem DosSuppressPopUps DosSuspendThread DosSystemService
DosSysTrace DosTimerAsync DosTimerStart DosTimerStop DosTmrQueryFreq
DosTmrQueryTime DosTransactNmPipe DosTransactNPipe DosTrueGetMessage
DosUnlockSeg DosUnsetExceptionHandler DosUnwindException DosVerifyPidTid
DosWaitChild DosWaitEventSem DosWaitMuxWaitSem DosWaitNmPipe DosWaitNPipe
DosWaitThread DosWrite DosWriteAsync NpAllocHandle NpQueryHandle
:exmp.
:h2 res=1603 id=A_PMWIN.Fonctions Win* de PMWIN.DLL
:i1.Fonctions Win* de PMWIN.DLL
:i1.PMWIN.DLL
:i1.WinAlarm
:i1.WinBeginPaint
:i1.WinCloseClipbrd
:i1.WinCreateMenu
:i1.WinCreateMsgQueue
:i1.WinCreateStdWindow
:i1.WinCreateWindow
:i1.WinDefWindowProc
:i1.WinDestroyWindow
:i1.WinDispatchMsg
:i1.WinDrawText
:i1.WinEndPaint
:i1.WinFillRect
:i1.WinGetMsg
:i1.WinGetPS
:i1.WinInitialize
:i1.WinInvalidateRect
:i1.WinMessageBox
:i1.WinOpenClipbrd
:i1.WinPeekMsg
:i1.WinPopupMenu
:i1.WinPostMsg
:i1.WinQueryClipbrdData
:i1.WinQuerySysPointer
:i1.WinQuerySysValue
:i1.WinQueryWindowRect
:i1.WinQueryWindowText
:i1.WinRegisterClass
:i1.WinReleasePS
:i1.WinSendMsg
:i1.WinSetCapture
:i1.WinSetClipbrdData
:i1.WinSetFocus
:i1.WinSetPointer
:i1.WinSetWindowPos
:i1.WinSetWindowText
:i1.WinStartTimer
:i1.WinStopTimer
:i1.WinUpdateWindow
:i1.WinWindowFromID
:p.Fen&ec.tres, messages, menus, bo&ic.tes de dialogue, contr&oc.les, souris, clavier, minuteries, presse-papiers.
:p.D&ea.claration type &colon. Function Nom(Param&eg.tres &colon. LongInt) &colon. LongInt; External 'PMWIN';
:p.:hp7.Fonctions principales:ehp7.
:dl tsize=30 break=all.
:dt.:hp2.WinInitialize(Fl):ehp2.
:dd.ouvre la session PM &colon. rend le HAB
:dt.:hp2.WinCreateMsgQueue(Hab, N):ehp2.
:dd.cr&ea.e la file de messages
:dt.:hp2.WinRegisterClass(Hab, PNom, PProc, Style, CbDonnees):ehp2.
:dd.enregistre une classe de fen&ec.tre
:dt.:hp2.WinCreateStdWindow(HPar, Style, PFl, PCls, PTitre, StyleClient, Hmod, Id, PClient):ehp2.
:dd.cr&ea.e un cadre standard et sa zone cliente
:dt.:hp2.WinCreateWindow(HPar, PCls, PNom, Style, X, Y, Cx, Cy, HProp, HDerriere, Id, PCtl, PPres):ehp2.
:dd.cr&ea.e une fen&ec.tre ou un contr&oc.le (WC_BUTTON, WC_ENTRYFIELD, WC_LISTBOX...)
:dt.:hp2.WinDestroyWindow(H):ehp2.
:dd.d&ea.truit une fen&ec.tre
:dt.:hp2.WinSetWindowPos(H, HDerriere, X, Y, Cx, Cy, Fl):ehp2.
:dd.place, dimensionne, montre
:dt.:hp2.WinQueryWindowRect(H, PRect):ehp2.
:dd.rectangle de la fen&ec.tre
:dt.:hp2.WinGetMsg(Hab, PQmsg, HF, Premier, Dernier):ehp2.
:dd.attend le message suivant (0 pour WM_QUIT)
:dt.:hp2.WinPeekMsg(Hab, PQmsg, HF, Premier, Dernier, Fl):ehp2.
:dd.lit un message sans attendre
:dt.:hp2.WinDispatchMsg(Hab, PQmsg):ehp2.
:dd.envoie le message &ag. sa proc&ea.dure
:dt.:hp2.WinSendMsg(H, Msg, Mp1, Mp2):ehp2.
:dd.envoie un message et attend la r&ea.ponse
:dt.:hp2.WinPostMsg(H, Msg, Mp1, Mp2):ehp2.
:dd.d&ea.pose un message dans la file
:dt.:hp2.WinDefWindowProc(H, Msg, Mp1, Mp2):ehp2.
:dd.traitement par d&ea.faut
:dt.:hp2.WinBeginPaint(H, Hps, PRect):ehp2.
:dd.commence le dessin (WM_PAINT)
:dt.:hp2.WinEndPaint(Hps):ehp2.
:dd.le termine
:dt.:hp2.WinGetPS(H) / WinReleasePS(Hps):ehp2.
:dd.espace de pr&ea.sentation hors de WM_PAINT
:dt.:hp2.WinInvalidateRect(H, PRect, Enfants):ehp2.
:dd.demande un redessin
:dt.:hp2.WinUpdateWindow(H):ehp2.
:dd.redessine tout de suite
:dt.:hp2.WinFillRect(Hps, PRect, Couleur):ehp2.
:dd.remplit un rectangle
:dt.:hp2.WinDrawText(Hps, Cch, PTexte, PRect, Fg, Bg, Fl):ehp2.
:dd.&ea.crit un texte cadr&ea.
:dt.:hp2.WinMessageBox(HPar, HProp, PTexte, PTitre, Id, Fl):ehp2.
:dd.bo&ic.te de message (MB_OK, MB_YESNO, MB_INFORMATION...)
:dt.:hp2.WinCreateMenu(HPar, PGabarit):ehp2.
:dd.cr&ea.e un menu &ag. partir d'un gabarit
:dt.:hp2.WinPopupMenu(HPar, HProp, HMenu, X, Y, Id, Fl):ehp2.
:dd.menu contextuel
:dt.:hp2.WinStartTimer(Hab, H, Id, Ms) / WinStopTimer(Hab, H, Id):ehp2.
:dd.minuterie (WM_TIMER)
:dt.:hp2.WinSetFocus(HWND_DESKTOP, H):ehp2.
:dd.donne le clavier &ag. une fen&ec.tre
:dt.:hp2.WinSetWindowText(H, PTexte) / WinQueryWindowText(H, Cch, PBuf):ehp2.
:dd.texte d'une fen&ec.tre ou d'un contr&oc.le
:dt.:hp2.WinWindowFromID(HPar, Id):ehp2.
:dd.fen&ec.tre enfant par son num&ea.ro
:dt.:hp2.WinQuerySysValue(HWND_DESKTOP, Indice):ehp2.
:dd.valeurs du syst&eg.me (SV_CXSCREEN...)
:dt.:hp2.WinSetPointer / WinQuerySysPointer:ehp2.
:dd.pointeur de la souris
:dt.:hp2.WinSetCapture(HWND_DESKTOP, H):ehp2.
:dd.capture la souris
:dt.:hp2.WinOpenClipbrd / WinSetClipbrdData / WinQueryClipbrdData / WinCloseClipbrd:ehp2.
:dd.presse-papiers
:dt.:hp2.WinAlarm(HWND_DESKTOP, Type):ehp2.
:dd.signal sonore
:edl.
:p.:hp7.Toutes les fonctions export&ea.es (380):ehp7.
:p.Liste relev&ea.e dans les exportations de PMWIN.DLL (DLL/PMWIN.PAS). Les param&eg.tres et les structures suivent la documentation d'OS/2 Warp ; pour la d&ea.claration exacte, cherchez la fonction dans les sources d'OS2-Zero.
:xmp.
AabAllocReg AabGetReg AabSetReg AbnormalProcessExit DebugCls DebugCurPos
DebugInput DebugInputEnable DebugOutput DebugRedirect DestroyTimers
DummyHelpEntry FarCallHook FsrSemCheck FsrSemEnter FsrSemExit FsrSemLeave
GetPMDDCodeSelector GetScreenSelector GpiLoadBitmap IdentifyCodeSelector
InputGetDeviceInfo KbdPacket LoadModuleHandle OldWinQueryPointerInfo
StartTimer ValidateSelector VisRegionCallback WinAddAtom WinAlarm
WinAllocFarMem WinAllocMem WinAssociateHelpInstance WinAvailMem
WinBeginEnumWindows WinBeginPaint WinBroadcastMsg WinBuildPtrHandle
WinCalcFrameRect WinCallHelpHook WinCallMsgFilter WinCancelMode
WinCancelShutdown WinCatch WinCheckInput WinCloseClipbrd WinCompareStrings
WinCopyAccelTable WinCopyRect WinCpTranslateChar WinCpTranslateString
WinCreateAccelTable WinCreateAtomTable WinCreateCursor WinCreateDlg
WinCreateFarHeap WinCreateFrameControls WinCreateHeap WinCreateHelpInstance
WinCreateHelpTable WinCreateMenu WinCreateMsgQueue WinCreatePointer
WinCreatePointerIndirect WinCreateStdWindow WinCreateWindow WinDdeInitiate
WinDdePostMsg WinDdeRespond WinDebugBreak WinDefDlgProc WinDefQueueProc
WinDefWindowProc WinDeleteAtom WinDeleteLibrary WinDeleteProcedure
WinDestoryFarHeap WinDestroyAccelTable WinDestroyAniPointer
WinDestroyAtomTable WinDestroyCursor WinDestroyHeap WinDestroyHelpInstance
WinDestroyMsgQueue WinDestroyPointer WinDestroyWindow WinDismissDlg
WinDispatchMsg WinDlgBox WinDrawBitmap WinDrawBorder WinDrawPointer
WinDrawText WinEmptyClipbrd WinEnablePhysInput WinEnableWindow
WinEnableWindowUpdate WinEndEnumWindows WinEndPaint WinEnumClipbrdFmts
WinEnumDlgItem WinEnumVKeyScanIDs WinEqualRect WinExcludeUpdateRegion
WinExplodeWindow WinFillRect WinFindAtom WinFlashWindow WinFocusChange
WinForceMenuRedraw WinFormatFrame WinFreeErrorInfo WinFreeFarMem WinFreeMem
WinGetClipPS WinGetCurrentTime WinGetDlgMsg WinGetErasePS WinGetErrorInfo
WinGetFrameTreePPs WinGetFrameTreePPSize WinGetKeyState WinGetLastError
WinGetMaxPosition WinGetMinPosition WinGetMinWindowViewer WinGetMsg
WinGetNextWindow WinGetPhysKeyState WinGetPS WinGetScanState WinGetScreenPS
WinGetSysBitmap WinInflateRect WinInitialize WinInitializeSystem
WinInSendMsg WinIntersectRect WinInvalidateRect WinInvalidateRegion
WinInvertRect WinIsChild WinIsPhysInputEnabled WinIsRectEmpty
WinIsShuttingDown WinIsThreadActive WinIsWindow WinIsWindowEnabled
WinIsWindowOverlapped WinIsWindowShowing WinIsWindowVisible WinJiggleMouse
WinLangsupDlgProc WinLangsupWindowProc WinLoadAccelTable WinLoadAniPointer
WinLoadCharXlatetbl WinLoadDlg WinLoadHelpTable WinLoadLibrary WinLoadMenu
WinLoadMessage WinLoadPointer WinLoadProcedure WinLoadString
WinLoadStringTable WinLoadTranslationTable WinLoadVkeyGlyphXlatetbl
WinLockHeap WinLockInput WinLockPointerUpdate WinLockStartInput
WinLockVisRegions WinLockWindow WinLockWindowUpdate WinMakePoints
WinMakeRect WinMapDlgPoints WinMapWindowPoints WinMenuIndexFromID
WinMessageBox WinMoveCursor WinMsgMuxSemWait WinMsgSemWait
WinMultWindowFromIDs WinNextChar WinOffsetRect WinOpenClipbrd
WinOpenWindowDC WinPeekMsg WinPopupMenu WinPortHoleUtil WinPostMsg
WinPostQueueMsg WinPrevChar WinProcessDlg WinProfControl WinPtInRect
WinQueryAccelTable WinQueryAccelTableValue WinQueryActiveWindow
WinQueryAnchorBlock WinQueryAtomLength WinQueryAtomName WinQueryAtomUsage
WinQueryCapture WinQueryCharXlatetbl WinQueryClassInfo WinQueryClassName
WinQueryClassThunkProc WinQueryClipbrdData WinQueryClipbrdFmtInfo
WinQueryClipbrdOwner WinQueryClipbrdViewer WinQueryCp WinQueryCpList
WinQueryCursorInfo WinQueryDesktopBkgnd WinQueryDesktopWindow
WinQueryDlgItemShort WinQueryDlgItemText WinQueryDlgItemTextLength
WinQueryFocus WinQueryHelpInstance WinQueryHungProcess WinQueryKbdLayout
WinQueryMenuData WinQueryMsgPos WinQueryMsgTime WinQueryObjectWindow
WinQueryPointer WinQueryPointerInfo WinQueryPointerPos WinQueryPresParam
WinQueryProcessCP WinQueryPwnd WinQueryQueueInfo WinQueryQueueStatus
WinQuerySendMsg WinQueryState WinQuerySysColor WinQuerySysModalWindow
WinQuerySysPointer WinQuerySystemAtomTable WinQuerySysValue
WinQueryUpdateRect WinQueryUpdateRegion WinQueryVersion
WinQueryVkeyGlyphXlatetbl WinQueryWindow WinQueryWindowDC
WinQueryWindowLockCount WinQueryWindowModel WinQueryWindowPos
WinQueryWindowProcess WinQueryWindowPtr WinQueryWindowRect
WinQueryWindowSGId WinQueryWindowText WinQueryWindowTextLength
WinQueryWindowThunkProc WinQueryWindowULong WinQueryWindowUShort
WinQueueFromId WinRealizePalette WinReallocFarMem WinReallocMem
WinRegisterClass WinRegisterSeamlessProc WinRegisterUserDatatype
WinRegisterUserMsg WinRegisterWindowDestroy WinReleaseErasePS
WinReleaseHook WinReleasePS WinRemovePresParam WinReplyMsg
WinRequestMutexSem WinResetSystem WinSaveWindowPos WinScreenSwitch
WinScrollWindow WinSeamlessBox WinSemEnter WinSemLeave WinSemQuery
WinSendDlgItemMsg WinSendMsg WinSendQueueMsg WinSetAccelTable
WinSetAccelTableValue WinSetActiveWindow WinSetAniPointer
WinSetAtomTableOwner WinSetCapture WinSetCharXlatetbl
WinSetClassMsgInterest WinSetClassThunkProc WinSetClipbrdData
WinSetClipbrdOwner WinSetClipbrdViewer WinSetCp WinSetDesktopBkgnd
WinSetDlgItemShort WinSetDlgItemText WinSetErrorInfo WinSetFocus
WinSetFrameTreePPs WinSetHook WinSetKbdLayout WinSetKbdLayout2
WinSetKeyboardStateTable WinSetLastError WinSetMenuData WinSetMsgInterest
WinSetMsgMode WinSetMultWindowPos WinSetOwner WinSetParent WinSetPointer
WinSetPointerOwner WinSetPointerPos WinSetPresParam WinSetQueueProc
WinSetRect WinSetRectEmpty WinSetScanStateTable WinSetSynchroMode
WinSetSysClipbrdViewer WinSetSysColors WinSetSysFont WinSetSysModalWindow
WinSetSysValue WinSetVkeyGlyphXlatetbl WinSetWindowBits WinSetWindowDC
WinSetWindowPos WinSetWindowPtr WinSetWindowText WinSetWindowThunkProc
WinSetWindowULong WinSetWindowUShort WinShowCursor WinShowPointer
WinShowTrackRect WinShowWindow WinStartTimer WinStopTimer WinStretchPointer
WinSubclassWindow WinSubstituteStrings WinSubtractRect WinSyncStartPgm
WinSystemShutdown WinTerminate WinTerminateShutdown WinTerminateSystem
WinThreadAssocQueue WinThrow WinTrackRect WinTrackSeamless
WinTranslateAccel WinTranslateChar WinUnionRect WinUpdateWindow WinUpper
WinUpperChar WinValidateRect WinValidateRegion WinVisRegionNotify
WinVkeyGlyphCharXlate WinVkeyToScanId WinWaitEventSem WinWaitMsg
WinWaitMuxWaitSem WinWakeThread WinWindowFromDC WinWindowFromID
WinWindowFromPoint _WinSetErrorInfo
:exmp.
:h2 res=1604 id=A_PMGPI.Fonctions Gpi* de PMGPI.DLL
:i1.Fonctions Gpi* de PMGPI.DLL
:i1.PMGPI.DLL
:i1.GpiBeginArea
:i1.GpiBox
:i1.GpiCharStringAt
:i1.GpiCreateBitmap
:i1.GpiCreateLogColorTable
:i1.GpiCreatePS
:i1.GpiDeleteBitmap
:i1.GpiDestroyPS
:i1.GpiDrawBits
:i1.GpiEndArea
:i1.GpiFullArc
:i1.GpiLine
:i1.GpiMove
:i1.GpiPolyLine
:i1.GpiQueryPel
:i1.GpiSetBackColor
:i1.GpiSetBitmap
:i1.GpiSetColor
:i1.GpiSetLineType
:i1.GpiSetMix
:i1.GpiSetPel
:p.Dessin (Graphics Programming Interface) dans un espace de pr&ea.sentation (HPS) &colon. traits, formes, texte, couleurs, images. Les coordonn&ea.es partent du coin inf&ea.rieur gauche.
:p.D&ea.claration type &colon. Function Nom(Param&eg.tres &colon. LongInt) &colon. LongInt; External 'PMGPI';
:p.:hp7.Fonctions principales:ehp7.
:dl tsize=30 break=all.
:dt.:hp2.GpiSetColor(Hps, Couleur):ehp2.
:dd.couleur du trait et du texte (CLR_BLACK, CLR_RED... ou index RVB)
:dt.:hp2.GpiSetBackColor(Hps, Couleur):ehp2.
:dd.couleur du fond
:dt.:hp2.GpiMove(Hps, PPoint):ehp2.
:dd.position courante
:dt.:hp2.GpiLine(Hps, PPoint):ehp2.
:dd.trait jusqu'au point
:dt.:hp2.GpiBox(Hps, Ctrl, PCoin, ArrondiH, ArrondiV):ehp2.
:dd.rectangle (DRO_OUTLINE, DRO_FILL)
:dt.:hp2.GpiCharStringAt(Hps, PPoint, N, PTexte):ehp2.
:dd.&ea.crit un texte
:dt.:hp2.GpiFullArc(Hps, Ctrl, Multiplicateur):ehp2.
:dd.cercle ou ellipse (avec GpiSetArcParams)
:dt.:hp2.GpiSetPel(Hps, PPoint) / GpiQueryPel(Hps, PPoint):ehp2.
:dd.un point
:dt.:hp2.GpiDrawBits(Hps, PBits, PBmi, N, PPoints, Rop, Fl):ehp2.
:dd.affiche une image en m&ea.moire (m&ea.thode recommand&ea.e pour un dessin lourd)
:dt.:hp2.GpiCreateLogColorTable(Hps, Opt, Format, Debut, N, PTable):ehp2.
:dd.table des couleurs (mode RVB)
:dt.:hp2.GpiSetLineType(Hps, Type):ehp2.
:dd.trait plein, pointill&ea....
:dt.:hp2.GpiBeginArea(Hps, Fl) / GpiEndArea(Hps):ehp2.
:dd.zone remplie (polygones)
:dt.:hp2.GpiPolyLine(Hps, N, PPoints):ehp2.
:dd.ligne bris&ea.e
:dt.:hp2.GpiSetMix(Hps, Mode):ehp2.
:dd.mode de m&ea.lange (FM_XOR...)
:dt.:hp2.GpiCreatePS / GpiDestroyPS:ehp2.
:dd.espace de pr&ea.sentation
:dt.:hp2.GpiCreateBitmap / GpiSetBitmap / GpiDeleteBitmap:ehp2.
:dd.images (bitmaps)
:edl.
:p.:hp7.Toutes les fonctions export&ea.es (303):ehp7.
:p.Liste relev&ea.e dans les exportations de PMGPI.DLL (DLL/PMGPI.PAS). Les param&eg.tres et les structures suivent la documentation d'OS/2 Warp ; pour la d&ea.claration exacte, cherchez la fonction dans les sources d'OS2-Zero.
:xmp.
DevCloseDC DevEscape DevOpenDC DevPostDeviceModes DevQueryCaps
DevQueryDeviceNames DevQueryDisplayResolutions DevQueryHardCopyCaps
DevStdOpen DspDefaultResolution DspInitSystemDriverName FmtConvertGocaPoly
FmtOrderTable GpiAccessMetaFile GpiAnimatePalette GpiAssociate GpiBeginArea
GpiBeginElement GpiBeginPath GpiBitBlt GpiBox GpiCallSegmentMatrix
GpiCharString GpiCharStringAt GpiCharStringPos GpiCharStringPosAt
GpiCloseFigure GpiCloseMetafile GpiCloseSegment GpiCombineRegion GpiComment
GpiConvert GpiConvertWithMatrix GpiConvPSH GpiCopyMetaFile
GpiCorrelateChain GpiCorrelateFrom GpiCorrelateSegment GpiCreateBitmap
GpiCreateLogColorTable GpiCreateLogFont GpiCreatePalette GpiCreatePS
GpiCreateRegion GpiDeleteBitmap GpiDeleteElement GpiDeleteElementRange
GpiDeleteElementsBetweenLabels GpiDeleteMetaFile GpiDeletePalette
GpiDeleteSegment GpiDeleteSegments GpiDeleteSetId GpiDestroyPS
GpiDestroyRegion GpiDrawBits GpiDrawChain GpiDrawDynamics GpiDrawFrom
GpiDrawSegment GpiElement GpiEndArea GpiEndElement GpiEndPath
GpiEqualRegion GpiErase GpiErrorSegmentData GpiExcludeClipRectangle
GpiFillPath GpiFloodFill GpiFrameRegion GpiFullArc GpiGetData GpiImage
GpiInstallIFIFont GpiIntersectClipRectangle GpiLabel GpiLine GpiLoadBitmap
GpiLoadFonts GpiLoadMetaFile GpiLoadPublicFonts GpiMarker GpiModifyPath
GpiMove GpiMtAssociate GpiMtDisassociate GpiOffsetClipRegion
GpiOffsetElementPointer GpiOffsetRegion GpiOpenMetafile GpiOpenSegment
GpiOutlinePath GpiPaintRegion GpiPartialArc GpiPathToRegion GpiPlayMetaFile
GpiPointArc GpiPolyFillet GpiPolyFilletSharp GpiPolygons GpiPolyLine
GpiPolyLineDisjoint GpiPolyMarker GpiPolySpline GpiPop GpiPtInRegion
GpiPtVisible GpiPutData GpiQueryArcParams GpiQueryAttrMode GpiQueryAttrs
GpiQueryBackColor GpiQueryBackMix GpiQueryBitmapBits
GpiQueryBitmapDimension GpiQueryBitmapHandle GpiQueryBitmapInfoHeader
GpiQueryBitmapParameters GpiQueryBoundaryData GpiQueryCharAngle
GpiQueryCharBox GpiQueryCharBreakExtra GpiQueryCharDirection
GpiQueryCharExtra GpiQueryCharMode GpiQueryCharSet GpiQueryCharShear
GpiQueryCharStringPos GpiQueryCharStringPosAt GpiQueryClipBox
GpiQueryClipRegion GpiQueryColor GpiQueryColorData GpiQueryColorIndex
GpiQueryCp GpiQueryCurrentPosition GpiQueryDefArcParams GpiQueryDefAttrs
GpiQueryDefaultViewMatrix GpiQueryDefCharBox GpiQueryDefTag
GpiQueryDefViewingLimits GpiQueryDevice GpiQueryDeviceBitmapFormats
GpiQueryDrawControl GpiQueryDrawingMode GpiQueryEditMode GpiQueryElement
GpiQueryElementPointer GpiQueryElementType GpiQueryFaceString
GpiQueryFontAction GpiQueryFontFileDescriptions GpiQueryFontMetrics
GpiQueryFonts GpiQueryFullFontFileDescs GpiQueryGraphicsField
GpiQueryInitialSegmentAttrs GpiQueryKerningPairs GpiQueryLineEnd
GpiQueryLineJoin GpiQueryLineType GpiQueryLineWidth GpiQueryLineWidthGeom
GpiQueryLogColorTable GpiQueryLogicalFont GpiQueryMarker GpiQueryMarkerBox
GpiQueryMarkerSet GpiQueryMetaFileBits GpiQueryMetaFileLength GpiQueryMix
GpiQueryModelTransformMatrix GpiQueryNearestColor GpiQueryNumberSetIds
GpiQueryPageViewport GpiQueryPalette GpiQueryPaletteInfo GpiQueryPattern
GpiQueryPatternRefPoint GpiQueryPatternSet GpiQueryPel
GpiQueryPickAperturePosition GpiQueryPickApertureSize GpiQueryPS
GpiQueryRealColors GpiQueryRegionBox GpiQueryRegionRects GpiQueryRGBColor
GpiQuerySegmentAttrs GpiQuerySegmentNames GpiQuerySegmentPriority
GpiQuerySegmentTransformMatrix GpiQuerySetIds GpiQueryStopDraw GpiQueryTag
GpiQueryTextAlignment GpiQueryTextBox GpiQueryViewingLimits
GpiQueryViewingTransformMatrix GpiQueryWidthTable GpiRealizeColorTable
GpiRectInRegion GpiRectVisible GpiRemoveDynamics GpiResetBoundaryData
GpiResetPS GpiRestorePS GpiResumePlay GpiRotate GpiSaveMetaFile GpiSavePS
GpiScale GpiSelectPalette GpiSetArcParams GpiSetAttrMode GpiSetAttrs
GpiSetBackColor GpiSetBackMix GpiSetBitmap GpiSetBitmapBits
GpiSetBitmapDimension GpiSetBitmapId GpiSetBitmapOwner GpiSetCharAngle
GpiSetCharBox GpiSetCharBreakExtra GpiSetCharDirection GpiSetCharExtra
GpiSetCharMode GpiSetCharSet GpiSetCharShear GpiSetClipPath
GpiSetClipRegion GpiSetColor GpiSetCp GpiSetCurrentPosition GpiSetDCOwner
GpiSetDefArcParams GpiSetDefAttrs GpiSetDefaultViewMatrix GpiSetDefTag
GpiSetDefViewingLimits GpiSetDrawControl GpiSetDrawingMode GpiSetEditMode
GpiSetElementPointer GpiSetElementPointerAtLabel GpiSetGraphicsField
GpiSetInitialSegmentAttrs GpiSetLineEnd GpiSetLineJoin GpiSetLineType
GpiSetLineWidth GpiSetLineWidthGeom GpiSetMarker GpiSetMarkerBox
GpiSetMarkerSet GpiSetMetaFileBits GpiSetMix GpiSetModelTransformMatrix
GpiSetPageViewport GpiSetPaletteEntries GpiSetPattern GpiSetPatternRefPoint
GpiSetPatternSet GpiSetPel GpiSetPickAperturePosition
GpiSetPickApertureSize GpiSetPS GpiSetRegion GpiSetRegionOwner
GpiSetSegmentAttrs GpiSetSegmentPriority GpiSetSegmentTransformMatrix
GpiSetStopDraw GpiSetTag GpiSetTextAlignment GpiSetViewingLimits
GpiSetViewingTransformMatrix GpiStartRequest GpiStrokePath GpiSuspendPlay
GpiTranslate GpiUnloadFonts GpiUnloadPublicFonts GpiUnrealizeColorTable
GpiVectorSymbol GpiWCBitBlt MtEndReadRequest MtGetCodepage MtGetDescription
MtGetFirstFont MtGetFirstGraphicsData MtGetGDDInfo MtGetLCT MtGetNextFont
MtGetNextGraphicsData MtStartReadRequest SegsGWNewPartData SegsGWNextOrderF
SegsGWOpenSegmentWindow
:exmp.
:h2 res=1605 id=A_VIOKBDMOU.Fonctions Vio, Kbd et Mou
:i1.Fonctions Vio, Kbd et Mou
:i1.VIOCALLS.DLL
:i1.KBDCALLS.DLL
:i1.MOUCALLS.DLL
:p.Fonctions de l'&ea.cran texte (Vio*), du clavier (Kbd*) et de la souris (Mou*) des sessions texte d'OS/2, pour un programme console qui veut aller plus loin que Crt (&ea.crire directement des cellules caract&eg.re-attribut, lire les touches avec leur &ea.tat, suivre la souris).
:xmp.
Function VioWrtCharStrAtt(PTexte, Cb, Ligne, Col, PAttr, Hvio &colon. LongInt) &colon. LongInt; External 'VIOCALLS';
:exmp.
:p.:hp7.VIOCALLS.DLL (79 fonctions):ehp7.
:xmp.
Avs_Prtsc Avs_PrtscToggle VioAssociate VioCheckCharType VioCreateLogFont
VioCreatePS VioDeleteSetId VioDeRegister VioDestroyPS VioEndPopup VioFree
VioGetAnsi VioGetBuf VioGetConfig VioGetCp VioGetCurPos VioGetCurType
VioGetDeviceCellSize VioGetFont VioGetMode VioGetOrg VioGetPhysBuf
VioGetPSAddress VioGetState VioGlobalReg VioHetInit VioInit VioModeUndo
VioModeWait VioPopUp VioPrtSc VioPrtScToggle VioQueryConsole VioQueryFonts
VioQuerySetIds VioReadCellStr VioReadCharStr VioRedrawSize VioRegister
VioRestore VioSave VioSavRedrawUndo VioSavRedrawWait VioScrLock VioScrollDn
VioScrollLe VioScrollLf VioScrollRi VioScrollRt VioScrollUp VioScrUnlock
VioSetAnsi VioSetCp VioSetCurPos VioSetCursorPos VioSetCurType
VioSetDeviceCellSize VioSetFont VioSetMode VioSetOrg VioSetState
VioShellInit VioShowBuf VioShowPS VioSrfBlock VioSrfUnblock VioSswSwitch
VioWrtCellStr VioWrtCharStr VioWrtCharStrAtt VioWrtNAttr VioWrtNCell
VioWrtNChar VioWrtTty XVioCheckCharType XVioCreateCA XVioDestroyCA
XVioGetCAState XVioSetCAState
:exmp.
:p.:hp7.KBDCALLS.DLL (25 fonctions):ehp7.
:xmp.
KbdCharIn KbdClose KbdDeRegister KbdFlushBuffer KbdFree KbdFreeFocus
KbdGetCp KbdGetFocus KbdGetHWId KbdGetStatus KbdInit KbdLoadInstance
KbdOpen KbdPeek KbdRegister KbdSetCp KbdSetCustXt KbdSetFgnd KbdSetHWId
KbdSetStatus KbdShellInit KbdStringIn KbdSwitchFgnd KbdSynch KbdXlate
:exmp.
:p.:hp7.MOUCALLS.DLL (29 fonctions):ehp7.
:xmp.
MouClose MouDeRegister MouDrawPtr MouFlushQue MouFree MouGetDevStatus
MouGetEventMask MouGetHotKey MouGetNumButtons MouGetNumMickeys
MouGetNumQueEl MouGetPtrPos MouGetPtrShape MouGetScaleFact MouGetThreshold
MouInitReal MouOpen MouReadEventQue MouRegister MouRemovePtr
MouSetDevStatus MouSetEventMask MouSetHotKey MouSetPtrPos MouSetPtrShape
MouSetScaleFact MouSetThreshold MouShellInit MouSynch
:exmp.
:euserdoc.
