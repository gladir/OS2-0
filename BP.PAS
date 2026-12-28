{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: BP - Boreal Pascal 7.0, environnement de developpement
                integre (EDI) en mode texte d'OS2-Zero, dans l'esprit de
                l'EDI BP.EXE de Borland Pascal 7 (menus, fenetres,
                navigateur d'objets), qui compile avec OS2PC.
}

(* Compilation : OS2PC -Q BP.PAS BP.EXE   (programme OS/2 PE 32 bits)

  Syntaxe :

    BP [fichier...] [/TEST] [/NAVTEST:fichier [/TRACE[:NOM]]] [/BENCH[:fichier]] [/?]

    fichier   sources ouverts chacun dans une fenetre d'edition
    /?        aide de la ligne de commande en texte (aussi /H, /AIDE),
              sans ouvrir l'EDI ; une option inconnue est refusee
    /TEST     essais automatiques (editeur, recherche, expressions,
              aide, compilation d'un programme correct, d'un programme
              qui contient une erreur volontaire et d'un programme a
              unites, navigateur d'objets : heritage, unites, globaux,
              references croisees, bureau) ; resultat sur le port serie
              COM1, puis fin du programme
    /NAVTEST:fichier  analyse le projet comme le navigateur et ecrit
              sur COM1 le nombre de fichiers, de lignes, de symboles, de
              references et la duree, puis fin du programme
    /TRACE    avec /NAVTEST : modules et inclusions lus (et chaque ligne
              des fichiers dont le nom commence par NOM avec /TRACE:NOM)
    /BENCH[:fichier]  banc d'essai de l'editeur (demande 351) : lecture,
              ouverture, analyse du navigateur, affichage page par page,
              curseur, frappe, annulation, recherche, remplacement, blocs,
              enregistrement, sur le fichier donne ou sur un source de
              20 000 lignes produit par le banc ; duree et empreinte de
              chaque etape sur COM1, puis fin du programme (Partie 21b)

  Boreal Pascal reprend BP.EXE, l'EDI en mode texte de Borland Pascal 7
  (le nom, les textes et l'aide sont ceux d'OS2-Zero) ; il est derive de
  TURBO.PAS (Zero Turbo Pascal) et y ajoute ce que BP.EXE avait de plus
  que l'EDI de Turbo Pascal 7 : le navigateur d'objets (ObjectBrowser),
  le menu systeme, les cibles (mode reel, mode protege, Windows),
  l'ouverture du fichier sous le curseur, les navigateurs sur le bureau.

  Boreal Pascal est un EDI en mode texte (80 x 25 cellules) : il
  tourne dans une session OS/2 plein ecran ou dans une fenetre OS/2 du
  bureau (bouclier VIO de PMVIOP.DLL). Il reprend l'organisation, les
  menus, les boites de dialogue et les touches de l'EDI de Turbo Pascal 7
  (traduits en francais), mais le compilateur est OS2PC.EXE (OS/2 Pascal
  Compiler, TOOLS/OS2PC.PAS) au lieu du compilateur integre de TP7 : il
  est lance comme un processus et ses messages sont lus dans un fichier.
  Cible PE d'OS/2 : la memoire n'est pas limitee comme celle de l'EDI
  d'origine sous DOS (les lignes des fichiers sont dans le tas, sans
  limite de 64 Ko ; un fichier de plusieurs dizaines de milliers de
  lignes s'ouvre).

  Ecran : barre de menus en haut, bureau, fenetres numerotees (cadre
  double pour la fenetre active, case de fermeture [#], case de zoom,
  numero, ascenseurs, position ligne:colonne et etoile de modification
  en bas a gauche), ligne d'etat en bas (rappel des touches, aide de
  l'element de menu choisi, message d'erreur du compilateur en rouge).

  Ecran et clavier : VIOCALLS.DLL (VioWrtCellStr : seules les cellules
  changees sont ecrites ; VioSetCurPos, VioSetCurType : curseur souligne
  en insertion, plein en refrappe ; VioReadCellStr : ecran du programme
  utilisateur) et KBDCALLS.DLL (KbdCharIn sans attente : caractere, code
  de balayage et etat des touches Maj, Ctrl et Alt, codes etendus du
  BIOS).

  Souris : en plein ecran, MOUCALLS.DLL (MouOpen, MouReadEventQue,
  MouDrawPtr : pointeur en couleurs inversees dessine par la DLL) ; dans
  une fenetre OS/2, les evenements de la souris de la fenetre sont lus
  dans la console de PMVIOP.DLL qui montre la session
  (ScreenGroupToFPConsole, WinConsoleAttachMouseUser,
  WinConsoleReadPointerEvent) : MOUCALLS lirait sinon la file commune du
  noyau et prendrait les deplacements de la souris du bureau. Clic sur
  un titre de menu, un element, un bouton, une case, une liste, une
  fenetre (activation, case de fermeture, zoom, ascenseurs, position du
  curseur), double clic dans une liste. Le bouton droit (avec Ctrl selon
  Options, Environnement, Souris) cherche l'aide du mot sous le pointeur.

  Menus (memes elements que TP7, traduits ; la lettre en rouge choisit
  l'element, Alt+lettre ouvre le menu, F10 la barre) :

    =         (menu systeme, Alt+Espace en plein ecran) A propos,
              Rafraichir l'affichage, Effacer le bureau, Grep et les
              outils configures (assembleur MASM, Zero Turbo Debugger)
    Fichier   Nouveau, Ouvrir (F3), Enregistrer (F2), Enregistrer sous,
              Tout enregistrer, Telecharger des projets (demande 239 :
              MonsterBook et autres depots, voir la partie 17b),
              Changer de repertoire, Imprimer,
              Configuration de l'imprimante, Session OS/2 (CMD.EXE),
              Quitter (Alt+X), et les 5 derniers fichiers fermes
    Editer    Annuler (Alt+Retour arriere), Refaire, Couper (Maj+Suppr),
              Copier (Ctrl+Inser), Coller (Maj+Inser), Effacer
              (Ctrl+Suppr), Afficher le presse-papiers
    Chercher  Chercher (Ctrl+Q F), Remplacer (Ctrl+Q A), Chercher encore
              (Ctrl+L), Aller a la ligne, Derniere erreur du compilateur,
              Chercher l'erreur (adresse d'une erreur d'execution ->
              procedure par la carte .MAP d'OS2PC), Chercher la
              procedure (liste des procedures et fonctions du source),
              Objets, Unites, Globaux, Symbole..., Navigateur precedent
              (navigateur d'objets, voir plus bas)
    Executer  Executer (Ctrl+F9), Pas a pas (F8), Tracer (F7), Aller au
              curseur (F4), Reinitialiser le programme (Ctrl+F2),
              Parametres
    Compiler  Compiler (Alt+F9), Make (F9), Build, Destination
              (Disque / Memoire), Cible, Fichier principal, Effacer le
              fichier principal, Informations
    Deboguer  Points d'arret, Pile des appels (Ctrl+F3), Registres,
              Espions, Sortie, Ecran utilisateur (Alt+F5),
              Evaluer/modifier (Ctrl+F4), Ajouter un espion (Ctrl+F7),
              Ajouter un point d'arret
    Outils    Messages, Aller au suivant (Alt+F8), Aller au precedent
              (Alt+F7), Grep (Maj+F2), puis les outils configures
    Options   Compilateur, Memoire, Editeur de liens, Debogueur,
              Repertoires, Outils, Navigateur, Environnement (Preferences, Editeur,
              Souris, Demarrage, Couleurs), Ouvrir, Enregistrer
              (BP.TP), Enregistrer sous
    Fenetre   Mosaique, Cascade, Tout fermer, Rafraichir l'affichage,
              Taille/Deplacer (Ctrl+F5), Zoom (F5), Suivante (F6),
              Precedente (Maj+F6), Fermer (Alt+F3), Liste (Alt+0)
    Aide      Sommaire, Index (Maj+F1), Rubrique (Ctrl+F1), Aide
              precedente (Alt+F1), Utiliser l'aide, Fichiers d'aide,
              Directives de compilation, Mots reserves, Unites
              standard, Langage Pascal, Procedures et fonctions,
              Navigateur d'objets, Messages d'erreur, A propos

  La barre tient en 80 colonnes : le menu systeme est en colonne 0 et
  le menu d'edition s'appelle Editer.

  Editeur : touches de TP7 (WordStar et CUA) : fleches, Ctrl+S/D/E/X,
  Ctrl+A/F et Ctrl+fleches (mot), Ctrl+R/C et Pg.prec/Pg.suiv,
  Ctrl+W/Z (defilement), Debut, Fin, Ctrl+Debut/Fin (haut et bas de la
  fenetre), Ctrl+Pg.prec/Pg.suiv (debut et fin du fichier), Inser ou
  Ctrl+V (insertion/refrappe), Suppr ou Ctrl+G, Retour arriere ou
  Ctrl+H, Ctrl+T (mot), Ctrl+Y (ligne), Ctrl+N (inserer une ligne),
  Ctrl+P (caractere de controle), Ctrl+Q S/D/E/X/R/C/B/K/P/Y/F/A/[/],
  Ctrl+Q 0..9 et Ctrl+K 0..9 (marques), Ctrl+K B/K/T/L/C/V/Y/H/R/W/I/U/P
  (blocs), Maj+fleches (selection), Ctrl+O I (retrait automatique),
  Ctrl+O T (tabulations), Alt+Retour arriere (annuler), Ctrl+L
  (chercher encore). Coloration syntaxique Pascal (mots reserves,
  commentaires, chaines, nombres, directives, assembleur), insertion ou
  refrappe, retrait automatique, retrait arriere, blocs persistants ou
  non, annulation et retablissement multiples (regroupement des
  frappes), sauvegarde .BAK. Recherche et remplacement : casse, mot
  entier, expression reguliere (^ $ . * + ? [ ] [^ ] \), sens, portee
  (tout ou bloc), origine (curseur ou toute la portee), demande avant
  chaque remplacement ou tout remplacer.

  Dans une fenetre OS/2, Maj+Inser, Ctrl+Inser, Maj+fleches haut et bas,
  Maj+Pg.prec et Maj+Pg.suiv sont pris par la fenetre (presse-papiers de
  PM, historique) avant d'arriver au programme : Coller et Copier se
  font alors par le menu Edition ou par Ctrl+K C / Ctrl+K V, et Maj+Inser
  colle le presse-papiers de PM comme s'il etait tape. Les touches du
  systeme de PM y gardent aussi leur role : Alt+F9 (reduire ; Compiler par le menu ou par un clic
  sur Alt+F9 dans la ligne d'etat), Alt+F10 (agrandir), Alt+F5
  (restaurer) et Alt+F4 (fermer, apres confirmation). F10 arrive a l'EDI
  depuis la demande 148 (PMVIOP le passe au programme ; Alt+Espace ouvre
  le menu de la fenetre) : il ouvre la barre de menus, comme Ctrl+F10,
  qui reste accepte. Les touches y sont
  lues dans la file de la console de PMVIOP (WinConsoleOpenKbd,
  WinConsoleReadKeyEvent) : la file de KbdCharIn de la session ne rend
  pas Ctrl, Maj et Alt avec les touches de fonction et de deplacement ;
  le code de balayage et l'etat des touches deviennent le code du BIOS
  (Ctrl+F9 = 66h, Ctrl+fleche gauche = 73h...).

  Compilation : OS2PC.EXE (a cote de BP.EXE, sinon C:\OS2PC.EXE, ou
  le chemin donne dans Options, Repertoires). Comme l'EDI de TP7 compile
  le texte de l'editeur, Boreal Pascal ecrit le texte de la fenetre
  dans un source temporaire (BP$$$.PAS, dans le repertoire temporaire :
  TMP, sinon le repertoire de travail) dont la premiere ligne recoit les
  directives choisies dans Options, Compilateur et Memoire ($R+,I+...
  $M ...) ; le texte d'origine suit, et les numeros de ligne des
  messages d'OS2PC sont diminues de un. OS2PC est lance par DosExecPgm (asynchrone) avec -PRG -v -w, la
  cible (-COS2, -COS2LX, -CP avec le symbole DPMI, -CW ou -CW32 :
  Compiler, Cible ; la cible -CD, demande 255 : OS2PC.EXE d'OS2-Zero a
  le moteur DOS 16 bits, comme l'OS2PC hote : le source n'est pas reuni
  avec ses unites (OS2PC les compile une a une, avec $O, $L et $I), et
  -I, -U, -O recoivent le repertoire du source (DosDirArgs) ; Ctrl+F9
  lance le programme MS-DOS dans la machine virtuelle du noyau ;
  -CLINUX32 et -CLINUX64, demande 238 : executable ELF de Linux, sans
  extension, i386 ou x86-64, que Ctrl+F9 lance comme les autres : le
  noyau reconnait l'ELF et le fait executer par ELFRUN ; -CMACOS64,
  demande 242 : executable Mach-O 64 bits x86-64 de macOS en mode console,
  sans extension, que Ctrl+F9 fait executer par MACHORUN.EXE, la couche
  macOS d'OS2-Zero, lancee explicitement avec le nom du programme et ses
  parametres : cela marche que le noyau connaisse ou non le format
  Mach-O ; -CMACOSARM64, demande 253 : executable Mach-O 64 bits arm64
  de macOS (Apple Silicon), sans extension et signe ad hoc, que Ctrl+F9
  fait executer de la meme facon par MACHORUN.EXE ; -CANDROID64, demande
  259 : executable ELF64 aarch64 pour Android, statique et PIE, sans
  extension, que Ctrl+F9 fait executer par MACHORUN.EXE, dont le
  processeur AArch64 sert aussi aux programmes Linux ARM64 ; sans
  MACHORUN, un message dit de le copier sur l'appareil par adb push), les symboles (-D), la carte (-GS, -GP,
  -GD), -V, les repertoires (-U, -I, -O) ; sa sortie standard va dans un
  fichier (SetStdHandle). La boite Compilation montre le fichier
  principal, la ligne en cours (memoire partagee \SHAREMEM\OS2PC.PRG
  remplie par OS2PC -PRG, comme pour Pascal Developer), la memoire libre
  et le resultat. Une erreur place le curseur sur sa ligne (et sur
  l'identificateur en cause quand le message le nomme) avec le message
  en rouge dans la ligne d'etat ; tous les messages vont aussi dans la
  fenetre Messages. Make (F9) ne recompile que si le source a change
  depuis la derniere compilation reussie ; Build compile toujours.
  Destination Memoire : le programme est ecrit dans le repertoire
  temporaire et efface en quittant.

  Outils, Grep (Maj+F2) : la commande GREP (C:\GREP.EXE, options par
  defaut -n -H -i $WORD *.PAS, $WORD = mot du curseur) ; ses lignes
  FICHIER:LIGNE:texte vont dans la fenetre Messages (Entree ouvre le
  fichier a la ligne). Sans GREP.EXE, Grep pour OS2Zero (ZGREP.EXE, PM)
  s'ouvre sur le bureau avec le mot a chercher.

  Executer (Ctrl+F9) : compile si besoin, puis lance le programme dans
  la meme session (DosExecPgm synchrone) : l'ecran de l'EDI fait place a
  l'ecran utilisateur, que l'on revoit ensuite par Alt+F5 ou dans la
  fenetre Sortie. Un programme de Presentation Manager s'ouvre sur le
  bureau.

  Debogage : OS2PC n'ecrit pas d'informations de ligne, il n'y a donc pas
  de debogueur integre au niveau des lignes. Tracer (F7) et Pas a pas
  (F8) compilent avec la carte .MAP (-GD) et ouvrent le programme dans
  OS2-Zero Debugger (OS2DBG.EXE, sur le bureau de PM), arrete au debut du
  corps du programme (son point d'entree : OS2DBG s'y arrete de lui-meme,
  sans /ARRET:Main, inutile puisque Main et l'entree ont la meme adresse ;
  OS2DBG accepte /ARRET:Main depuis la demande 141) ; Aller au curseur (F4) l'execute
  jusqu'a l'entree de la procedure ou de la fonction du curseur
  (/ARRET:NOM, comme Pascal Developer).
  Points d'arret : gardes, montres en rouge, listes dans la boite Points
  d'arret ; Ctrl+F8 les pose ou les retire. Pile des appels, Registres :
  fenetres qui le disent honnetement tant qu'aucun programme n'est
  debogue. Evaluer/modifier et les Espions evaluent les expressions
  constantes (entiers, reels, chaines, caracteres, Ord, Chr, Hi, Lo, Abs,
  Sqr, Sqrt, Length, Succ, Pred, Odd, operateurs de Pascal, $hexa,
  format ,H ,C ,D) ; une variable du programme demande le debogueur.

  Aide : integree au programme, navigable par liens comme celle de TP7
  (Tab et Maj+Tab : lien suivant ou precedent, Entree : suivre, Alt+F1 :
  rubrique precedente, Maj+F1 : index avec recherche par les premieres
  lettres, Ctrl+F1 : aide sur le mot sous le curseur, F1 : aide de
  l'element de menu ou de la boite). Rubriques : sommaire, EDI (menus,
  touches de l'editeur, blocs, recherche, compilation, debogage,
  options), langage (mots reserves, directives, types, procedures et
  fonctions standard des unites System, Dos, Crt, Strings), messages
  d'erreur d'OS2PC et erreurs d'execution. Aide, Fichiers d'aide propose
  aussi la reference complete PASCAL.INF dans VIEW.EXE.

  Navigateur d'objets (Chercher, Objets / Unites / Globaux / Symbole...,
  Ctrl+bouton droit ou menu local de l'editeur : Parcourir le symbole) :
  un analyseur Pascal ecrit dans ce programme (parties 18 et 19) lit le
  fichier principal (Compiler, Fichier principal, sinon le fichier de la
  fenetre active), suit ses Uses (fichier NOM.PAS de l'unite dans le
  repertoire du programme, les repertoires des unites et des inclusions,
  ou le chemin d'un Uses ... In), ses inclusions $I et la compilation
  conditionnelle avec les symboles de la cible, et note chaque
  declaration (constantes, types, enregistrements, objets et classes avec
  leurs ancetres, variables, champs, parametres, procedures et
  fonctions, methodes, etiquettes, proprietes) et chaque occurrence de
  chaque identificateur (reference croisee complete : fichier, ligne,
  colonne ; resolution par la portee : routine, methode et ses champs,
  With, unite, unites utilisees, System). Les tables sont faites de
  blocs de 8192 elements dans le tas : un projet de plusieurs centaines
  de milliers de lignes s'analyse en quelques secondes. Fenetres :
  arbre de l'heritage, liste des unites, symboles globaux, et pour un
  symbole les volets Portee, Heritage (ou Dependances d'une unite) et
  References ; Entree parcourt, Ctrl+Entree va au source, Espace le suit,
  Tab change de volet, Retour arriere revient au navigateur precedent,
  la frappe d'un nom y va. Options, Navigateur : symboles montres
  (etiquettes, constantes, types, variables, procedures, membres
  herites), noms qualifies, tri, nouveau navigateur ou remplacement,
  volet prefere, suivre le source, fermer en allant au source. Les
  navigateurs ouverts sont gardes dans le bureau (BP.DSK) et rouverts
  apres une nouvelle analyse.

  Editeur, Ctrl+Entree : ouvre le fichier sous le curseur (nom de
  fichier, inclusion $I, ou source d'une unite d'un Uses).

  Configuration : BP.TP (texte CLE=VALEUR) : options du compilateur,
  memoire, editeur de liens, debogueur, repertoires, outils, preferences,
  editeur, souris, couleurs, fichiers recents ; lu au demarrage dans le
  repertoire courant puis dans celui de BP.EXE. Bureau : BP.DSK
  (fenetres ouvertes et positions du curseur) si Options, Environnement,
  Preferences le demande.

  Organisation du source :
    Partie 1  - Constantes, types, variables, appels aux DLL
    Partie 2  - Utilitaires (chaines, memoire, fichiers)
    Partie 3  - Ecran (cellules, cadres, ombres) et curseur
    Partie 4  - Clavier, souris et evenements
    Partie 5  - Textes en memoire (lignes dans le tas)
    Partie 6  - Documents, annulation, operations de base
    Partie 7  - Fenetres du bureau
    Partie 8  - Dessin de l'editeur (coloration syntaxique)
    Partie 9  - Menus
    Partie 10 - Boites de dialogue
    Partie 11 - Boites de fichiers et de repertoires
    Partie 12 - Recherche et remplacement (expressions regulieres)
    Partie 13 - Commandes de l'editeur
    Partie 14 - Compilation (OS2PC), execution, debogage
    Partie 15 - Evaluateur d'expressions constantes
    Partie 16 - Aide integree
    Partie 17 - Options et configuration
    Partie 18 - Navigateur d'objets (1) : analyseur Pascal, symboles,
                references croisees
    Partie 19 - Navigateur d'objets (2) : fenetres et commandes
    Partie 20 - Commandes des menus, dessin, evenements
    Partie 21 - Essais (/TEST)
    Partie 21b - Banc d'essai (/BENCH)
    Programme principal *)

Program BP;

{$R-,S-,I-}
{ pile de 4 Mo : le noyau ne donne que 256 Ko quand l'en-tete PE en
  demande 1 Mo ou moins ; l'analyseur du navigateur descend dans les
  unites d'un gros projet (MonsterBook) de facon recursive }
{$M 4194304}
{ demande 351 : variables en registres (ESI, EDI, EBX) et lucarne d'OS2PC
  pour tout le programme (les routines qui suivent la directive) }
{$OPTIMIZATION REGVAR,PEEPHOLE}

Uses Dos;

{ ==================================================================== }
{ Partie 1 - Constantes, types, variables, appels aux DLL              }
{ ==================================================================== }

Const
  Version = '7.0';
  { ecran : ScrW x ScrH (VioGetMode) ; jusqu'a 160 x 64 dans une session
    SSH (taille de la fenetre du client, demande 258) }
  MaxCols = 160;
  MaxRows = 64;
  MaxDoc = 65;              { 0 : presse-papiers ; 1..64 : fichiers }
  MaxWin = 64;
  MaxUndo = 4000;
  MaxLineLen = 255;
  MaxMsg = 2000;
  MaxBrk = 64;
  MaxWatch = 32;
  MaxTool = 8;
  MaxRecent = 5;
  MaxHist = 32;

  { evenements }
  evNone = 0; evKey = 1; evDown = 2; evMove = 3; evUp = 4;

  { touches (code du BIOS : caractere, ou code de balayage * 256) }
  kbEsc = 27; kbEnter = 13; kbTab = 9; kbBack = 8;
  kbF1 = $3B00; kbF2 = $3C00; kbF3 = $3D00; kbF4 = $3E00; kbF5 = $3F00;
  kbF6 = $4000; kbF7 = $4100; kbF8 = $4200; kbF9 = $4300; kbF10 = $4400;
  kbShF1 = $5400; kbShF2 = $5500; kbShF3 = $5600; kbShF6 = $5900; kbShF10 = $5D00;
  kbCtF1 = $5E00; kbCtF2 = $5F00; kbCtF3 = $6000; kbCtF4 = $6100; kbCtF5 = $6200;
  kbCtF7 = $6400; kbCtF8 = $6500; kbCtF9 = $6600; kbCtF10 = $6700;
  kbAlF1 = $6800; kbAlF3 = $6A00; kbAlF5 = $6C00; kbAlF7 = $6E00; kbAlF8 = $6F00;
  kbAlF9 = $7000; kbAlF10 = $7100;
  kbUp = $4800; kbDown = $5000; kbLeft = $4B00; kbRight = $4D00;
  kbHome = $4700; kbEnd = $4F00; kbPgUp = $4900; kbPgDn = $5100;
  kbIns = $5200; kbDel = $5300;
  kbCtLeft = $7300; kbCtRight = $7400; kbCtEnd = $7500; kbCtPgDn = $7600;
  kbCtHome = $7700; kbCtPgUp = $8400; kbCtIns = $9200; kbCtDel = $9300;
  kbAlBack = $0E00; kbShTab = $0F00;
  kbAl0 = $8100; kbAl1 = $7800; kbAl9 = $8000;
  kbAlX = $2D00;

  { genres de fenetres }
  wkEdit = 1; wkMsg = 2; wkOutput = 3; wkWatch = 4; wkStack = 5; wkRegs = 6; wkHelp = 7;
  wkBrowse = 8;               { navigateur d'objets }

  { controles des boites de dialogue }
  ckLabel = 1; ckInput = 2; ckButton = 3; ckCheck = 4; ckRadio = 5; ckList = 6;
  ckStatic = 7; ckColor = 8;

  { commandes }
  cmNone = 0; cmOK = 1; cmCancel = 2; cmYes = 3; cmNo = 4; cmHelpBtn = 5;
  cmListEnter = 6; cmListSel = 7; cmChangeAll = 8; cmReplaceBtn = 9; cmChdirBtn = 10;
  cmRevertBtn = 11; cmEditBtn = 12; cmDeleteBtn = 13; cmViewBtn = 14; cmClearBtn = 15;
  cmNewBtn = 16; cmModifyBtn = 17; cmEvalBtn = 18; cmWatchBtn = 19; cmInputChg = 20;
  cmColorChg = 21; cmClearAllBtn = 22;
  cmNew = 100; cmOpen = 101; cmSave = 102; cmSaveAs = 103; cmSaveAll = 104;
  cmChDir = 105; cmPrint = 106; cmPrinterSetup = 107; cmDosShell = 108; cmQuit = 109;
  cmRecent = 110; { 110..114 }
  cmUndo = 120; cmRedo = 121; cmCut = 122; cmCopy = 123; cmPaste = 124; cmClear = 125;
  cmShowClip = 126;
  cmFind = 130; cmReplace = 131; cmSearchAgain = 132; cmGotoLine = 133; cmLastError = 134;
  cmFindError = 135; cmFindProc = 136;
  cmRun = 140; cmStepOver = 141; cmTrace = 142; cmGotoCursor = 143; cmReset = 144;
  cmParams = 145;
  cmCompile = 150; cmMake = 151; cmBuild = 152; cmDest = 153; cmPrimary = 154;
  cmClearPrimary = 155; cmInfo = 156; cmTarget = 157;
  cmBreakpoints = 160; cmCallStack = 161; cmRegisters = 162; cmWatches = 163;
  cmOutput = 164; cmUserScreen = 165; cmEvaluate = 166; cmAddWatch = 167;
  cmAddBreak = 168; cmToggleBreak = 169;
  cmMessages = 170; cmNextMsg = 171; cmPrevMsg = 172; cmGrep = 173; cmTool = 174; { 174..181 }
  cmOptCompiler = 190; cmOptMemory = 191; cmOptLinker = 192; cmOptDebugger = 193;
  cmOptDirs = 194; cmOptTools = 195; cmOptPrefs = 196; cmOptEditor = 197;
  cmOptMouse = 198; cmOptStartup = 199; cmOptColors = 200; cmOptOpen = 201;
  cmOptSave = 202; cmOptSaveAs = 203;
  cmTile = 210; cmCascade = 211; cmCloseAll = 212; cmRefresh = 213; cmSizeMove = 214;
  cmZoom = 215; cmNext = 216; cmPrev = 217; cmClose = 218; cmWinList = 219;
  cmHelpContents = 230; cmHelpIndex = 231; cmHelpTopic = 232; cmHelpPrev = 233;
  cmHelpUsing = 234; cmHelpFiles = 235; cmHelpDirectives = 236; cmHelpReserved = 237;
  cmHelpUnits = 238; cmHelpLanguage = 239; cmHelpErrors = 240; cmAbout = 241;
  cmMenuBar = 242; cmInsertOptions = 243; cmLocalMenu = 244; cmBrowseSym = 245;
  cmCopyExample = 246; cmTopicAt = 247;
  { navigateur d'objets, menu systeme }
  cmBrObjects = 250; cmBrUnits = 251; cmBrGlobals = 252; cmBrSymbol = 253; cmBrPrev = 254;
  cmBrBrowse = 255; cmBrGoto = 256; cmBrTrack = 257; cmBrPane = 258; cmOptBrowser = 259;
  cmBrowseAt = 260; cmOpenAtCursor = 261; cmClearDesk = 262; cmHelpBrowser = 263;
  cmHelpProcs = 264;
  { Fichier, Telecharger des projets (demande 239) }
  cmProjDl = 270;

  { couleurs (index dans Pal) }
  clDesk = 0; clMenu = 1; clMenuHot = 2; clMenuSel = 3; clMenuSelHot = 4; clMenuDis = 5;
  clMenuSelDis = 6; clDlg = 7; clDlgFrame = 8; clLabel = 9; clLabelHot = 10;
  clBtn = 11; clBtnDef = 12; clBtnFocus = 13; clBtnHot = 14; clBtnShadow = 15;
  clInput = 16; clInputSel = 17; clCluster = 18; clClusterSel = 19; clClusterHot = 20;
  clList = 21; clListFocus = 22; clListSel = 23; clInfo = 24; clDisabled = 25;
  clEdFrame = 26; clEdFrameAct = 27; clEdIcons = 28; clEdScroll = 29; clEdText = 30;
  clEdBlock = 31; clEdError = 32; clEdBreak = 33;
  clSynComment = 34; clSynReserved = 35; clSynIdent = 36; clSynSymbol = 37;
  clSynString = 38; clSynNumber = 39; clSynAsm = 40; clSynDirective = 41;
  clMsgFrame = 42; clMsgFrameAct = 43; clMsgText = 44; clMsgSel = 45; clMsgScroll = 46;
  clHelpFrame = 47; clHelpText = 48; clHelpLink = 49; clHelpLinkSel = 50; clHelpHead = 51;
  clStatus = 52; clStatusHot = 53; clStatusErr = 54; clOutText = 55;
  NCol = 56;

  DefPal : Array[0..NCol - 1] Of Byte = (
    $71, $70, $74, $20, $24, $78, $28, $70, $7F, $70, $7E,
    $20, $2B, $2F, $2E, $70, $1F, $2F, $30, $3F, $3E,
    $30, $2F, $3F, $30, $78,
    $17, $1F, $1A, $31, $1E, $71, $4F, $4E,
    $17, $1F, $1E, $1E, $1B, $1B, $1A, $1A,
    $37, $3F, $30, $1F, $31,
    $3F, $30, $3E, $1E, $3F,
    $70, $74, $4F, $07);

Type
  PStr = ^String;
  PLong = ^LongInt;
  PByte = ^Byte;
  PWord = ^Word;

  { texte en memoire : tableau d'adresses de lignes (chaines Pascal dans
    le tas, capacite arrondie a 16 octets) }
  TText = Record
    A, N, Cap : LongInt;
  End;

  TUndo = Record
    Op : LongInt;              { 1 : texte insere ; 2 : texte supprime }
    L, C : LongInt;            { position du texte }
    T : TText;
    CurL, CurC : LongInt;      { curseur avant l'operation }
    Group : LongInt;
    Typing : Boolean;          { frappe (fusionnable) }
  End;

  TDoc = Record
    Used : Boolean;
    FileName : String;         { chemin complet ('' : sans nom) }
    NoName : String[12];       { NONAMEnn.PAS }
    T : TText;
    CL, CC : LongInt;          { curseur (ligne et colonne, depuis 0) }
    TopL, LeftC : LongInt;
    BBL, BBC, BEL, BEC : LongInt;  { bloc : debut et fin (fin exclue) }
    BHidden : Boolean;
    Modified : Boolean;
    UA : LongInt;              { tableau d'enregistrements TUndo }
    UN, UPos, UCap : LongInt;
    SaveUPos : LongInt;        { UPos au dernier enregistrement }
    ErrLine : LongInt;
    Marks : Array[0..9] Of LongInt;  { marques Ctrl+K n : ligne * 65536 + colonne }
    LastPosL, LastPosC : LongInt;
    SelAnchorL, SelAnchorC : LongInt;
    SelActive : Boolean;
  End;

  TWin = Record
    Used : Boolean;
    Kind : LongInt;
    Num : LongInt;
    X1, Y1, X2, Y2 : LongInt;
    SX1, SY1, SX2, SY2 : LongInt;
    Zoomed : Boolean;
    Doc : LongInt;
    TopL, LeftC, Sel : LongInt;
  End;

  TEvent = Record
    What : LongInt;
    Key : LongInt;
    Shift : LongInt;
    MX, MY : LongInt;
    Btn : LongInt;
    Dbl : Boolean;
  End;

  TCtl = Record
    Kind : LongInt;
    X, Y, W, H : LongInt;
    Text : String;
    Link : LongInt;
    Value : LongInt;
    First, Count : LongInt;    { elements (cases, boutons radio) dans DItems }
    Top : LongInt;
    Cmd : LongInt;
    Def : Boolean;
    MaxLen : LongInt;
    Disabled : Boolean;
    Cols : LongInt;            { colonnes d'une liste }
    Notify : Boolean;          { liste : rendre cmListSel a chaque changement }
    CurPos : LongInt;          { saisie : position du curseur }
    SelAll : Boolean;          { saisie : texte choisi (remplace a la frappe) }
    HelpId : String[24];
  End;

Var
  { ecran }
  ScrW, ScrH : LongInt;
  Scr, Old : Array[0..MaxRows * MaxCols - 1] Of Word;
  UserScr : Array[0..MaxRows * MaxCols - 1] Of Word;
  UserCurX, UserCurY : LongInt;
  UserValid : Boolean;
  CurOn, CurBig : Boolean;
  CurX, CurY : LongInt;
  OldCurX, OldCurY, OldCurShape : LongInt;
  Pal : Array[0..NCol - 1] Of Byte;
  SaveStack : Array[0..7, 0..MaxRows * MaxCols - 1] Of Word;
  SaveSP : LongInt;

  { evenements }
  KI : Array[0..15] Of Byte;
  MouH, MySes, Hcon, HconT, ConMouAtt, ConKbd : LongInt;
  MouB1, MouB2, MouLastX, MouLastY : LongInt;
  LastClickT, LastClickX, LastClickY : LongInt;
  PendEv : Array[0..15] Of TEvent;
  NPend : LongInt;
  LastShift : LongInt;
  DblSpeed : LongInt;

  { documents et fenetres }
  Docs : Array[0..MaxDoc - 1] Of TDoc;
  Wins : Array[0..MaxWin - 1] Of TWin;
  ZOrd : Array[0..MaxWin - 1] Of LongInt;
  NZ : LongInt;
  UndoGroup : LongInt;
  DocEdits : Array[0..MaxDoc - 1] Of LongInt;   { compteur de modifications (Make) }
  NoNameCnt : LongInt;
  Quit : Boolean;
  StatusErr : String;          { message d'erreur (ligne d'etat rouge) }
  StatusInfo : String;         { message d'information (ligne d'etat) }
  MenuHint : String;
  InMenu : Boolean;
  DlgHint : String;

  { messages (fenetre Messages) }
  MsgText : Array[0..MaxMsg - 1] Of String;
  MsgFile : Array[0..MaxMsg - 1] Of String[80];
  MsgLine : Array[0..MaxMsg - 1] Of LongInt;
  MsgCol : Array[0..MaxMsg - 1] Of LongInt;
  MsgN, MsgCur : LongInt;

  { options de l'editeur }
  OptInsert, OptAutoIndent, OptUseTabs, OptOptimalFill, OptBackUnindent,
  OptCursorTabs, OptGroupUndo, OptPersistent, OptSyntax, OptBackup : Boolean;
  OptTabSize : LongInt;
  OptHiExt : String;

  { recherche }
  FindStr, ReplStr : String;
  FindCase, FindWhole, FindRegex, FindBack, FindBlock, FindEntire, FindPrompt : Boolean;
  LastSearch : LongInt;        { 0 aucune, 1 chercher, 2 remplacer }
  FindHist : Array[0..MaxHist - 1] Of String[80];
  NFindHist : LongInt;

  { compilation }
  CompilerPath : String;
  ExeDir, WorkDir, TempDir, StartDir : String;
  PrimaryFile : String;
  DestMemory : Boolean;
  TargetKind : LongInt;        { 0 -COS2, 1 -COS2LX, 2 -CD, 3 -CP, 4 -CW, 5 -CW32,
                                 6 -CLINUX32, 7 -CLINUX64 (demande 238),
                                 8 -CMACOS64 (demande 242),
                                 9 -CMACOSARM64 (demande 253),
                                 10 -CANDROID64 (demande 259) }
  TPVer : LongInt;             { 0 tp7, 1 tp6, 2 tp55, 3 tp5, 4 tp4 }
  SwR, SwS, SwI, SwQ, SwB, SwX, SwV, SwT, SwP, SwA, SwN, SwG, SwE, SwL, SwD, SwH : Boolean;
  CondDefs : String;
  OptDebugInfo : Boolean;      { -V }
  StackSize, HeapMin, HeapMax : LongInt;
  MapKind : LongInt;           { 0 aucune, 1 -GS, 2 -GP, 3 -GD }
  LinkDisk : Boolean;
  DbgIntegrated : Boolean;
  DbgSwap : LongInt;           { 0 aucun, 1 intelligent, 2 toujours }
  DirExe, DirInc, DirUnit, DirObj : String;
  RunParams : String;
  LastOk, LastMap : Boolean;
  LastSrc, LastExe : String;
  LastOvr : String;      { fichier de recouvrement (-CD, unites $O) de la
                           derniere compilation, '' s il n y en a pas }
  LastOvrSize : LongInt; { sa taille en octets }
  LastLines, LastCode, LastData, LastSize, LastErrs, LastWarns, LastImports, LastTime : LongInt;
  LastTarget : LongInt;
  LastErrText : String;
  LastErrFile : String;
  LastErrLine, LastErrCol : LongInt;
  CompT0 : LongInt;
  PrgMem : LongInt;
  MemTmpFiles : Array[0..15] Of String[80];
  NMemTmp : LongInt;
  DbgPid : LongInt;
  TestMode : Boolean;
  TestNoWait : Boolean;

  { points d'arret, espions }
  BrkFile : Array[0..MaxBrk - 1] Of String[80];
  BrkLine : Array[0..MaxBrk - 1] Of LongInt;
  BrkCond : Array[0..MaxBrk - 1] Of String[60];
  BrkPass : Array[0..MaxBrk - 1] Of LongInt;
  NBrk : LongInt;
  WatchExpr : Array[0..MaxWatch - 1] Of String[60];
  NWatch : LongInt;

  { outils }
  ToolTitle : Array[0..MaxTool - 1] Of String[30];
  ToolPath : Array[0..MaxTool - 1] Of String[80];
  ToolArgs : Array[0..MaxTool - 1] Of String[100];
  ToolKey : Array[0..MaxTool - 1] Of LongInt;
  NTool : LongInt;
  GrepArgs : String;

  { preferences }
  PrefSaveEditor, PrefSaveEnv, PrefSaveDesk : Boolean;
  PrefDeskFile : LongInt;      { 0 aucun, 1 repertoire courant, 2 repertoire de la configuration }
  PrefAbout : Boolean;
  MouseCtrlRight : LongInt;    { 0 rien, 1 rubrique, 2 aller au curseur, 3 point d'arret, 4 evaluer, 5 espion,
                                 6 parcourir le symbole }
  MouseReverse : Boolean;
  CfgFile : String;
  Recent : Array[0..MaxRecent - 1] Of String[80];
  RecentL : Array[0..MaxRecent - 1] Of LongInt;
  NRecent : LongInt;
  PrnDest : LongInt;           { 0 PRN, 1 fichier }
  PrnFile : String;
  PrnFilter : String;

  { aide }
  HelpWin : LongInt;
  HelpTopic : LongInt;
  HelpHist : Array[0..31] Of LongInt;
  HelpHistN : LongInt;
  HelpLinkSel : LongInt;

  { navigateur d'objets : options (Options, Navigateur) et bureau }
  BrFilter, BrView, BrSub, BrPane, BrPrefs : LongInt;
  DeskBrowse : TText;          { navigateurs du bureau, ouverts apres l'analyse }

  NavTestFile : String;        { /NAVTEST:fichier }

  { divers }
  Dummy : LongInt;
  ArgBuf, FailBuf, NameZ, NameZ2 : Array[0..1023] Of Byte;

{ appels aux DLL (convention _System : valeurs de 32 bits) }
Function VioWrtCellStr(PCells, Cb, Row, Col, Hvio : LongInt) : LongInt; External 'VIOCALLS';
Function VioReadCellStr(PBuf, PCb, Row, Col, Hvio : LongInt) : LongInt; External 'VIOCALLS';
Function VioSetCurPos(Row, Col, Hvio : LongInt) : LongInt; External 'VIOCALLS';
Function VioGetCurPos(PRow, PCol, Hvio : LongInt) : LongInt; External 'VIOCALLS';
Function VioSetCurType(PInfo, Hvio : LongInt) : LongInt; External 'VIOCALLS';
Function VioGetMode(PMode, Hvio : LongInt) : LongInt; External 'VIOCALLS';
Function KbdCharIn(PInfo, Wait, Hkbd : LongInt) : LongInt; External 'KBDCALLS';
Function MouOpen(PDrv, PHmou : LongInt) : LongInt; External 'MOUCALLS';
Function MouClose(Hmou : LongInt) : LongInt; External 'MOUCALLS';
Function MouReadEventQue(PEv, PWait, Hmou : LongInt) : LongInt; External 'MOUCALLS';
Function MouDrawPtr(Hmou : LongInt) : LongInt; External 'MOUCALLS';
Function MouRemovePtr(PRect, Hmou : LongInt) : LongInt; External 'MOUCALLS';
Function ScreenGroupToFPConsole(Sg : LongInt) : LongInt; External 'PMVIOP' Name 'SCREENGROUPTOFPCONSOLE';
Function WinConsoleAttachMouseUser(Hc : LongInt) : LongInt; External 'PMVIOP' Name 'WINCONSOLEATTACHMOUSEUSER';
Function WinConsoleDetachMouseUser(Hc : LongInt) : LongInt; External 'PMVIOP' Name 'WINCONSOLEDETACHMOUSEUSER';
Function WinConsoleReadPointerEvent(Hc, PEv, Wait : LongInt) : LongInt; External 'PMVIOP' Name 'WINCONSOLEREADPOINTEREVENT';
Function WinConsoleOpenKbd(Hc : LongInt) : LongInt; External 'PMVIOP' Name 'WINCONSOLEOPENKBD';
Function WinConsoleCloseKbd(Hc : LongInt) : LongInt; External 'PMVIOP' Name 'WINCONSOLECLOSEKBD';
Function WinConsoleReadKeyEvent(Hc, PKey, Wait : LongInt) : LongInt; External 'PMVIOP' Name 'WINCONSOLEREADKEYEVENT';
Function DosSleep(Ms : LongInt) : LongInt; External 'DOSCALLS';
Function DosExecPgm(PObj, CbObj, Flags, PArg, PEnv, PRes, PName : LongInt) : LongInt; External 'DOSCALLS';
Function DosWaitChild(Action, Option, PRes, PPid, Pid : LongInt) : LongInt; External 'DOSCALLS';
Function DosKillProcess(Action, Pid : LongInt) : LongInt; External 'DOSCALLS';
Function DosQuerySysInfo(First, Last, PBuf, Cb : LongInt) : LongInt; External 'DOSCALLS';
Function DosAllocSharedMem(PPb, PName, Cb, Flag : LongInt) : LongInt; External 'DOSCALLS';
Function DosGetNamedSharedMem(PPb, PName, Flag : LongInt) : LongInt; External 'DOSCALLS';
Function DosSetDefaultDisk(Disk : LongInt) : LongInt; External 'DOSCALLS';
Function DosBeep(Freq, Dur : LongInt) : LongInt; External 'DOSCALLS';
Function SetStdHandle(N, H : LongInt) : LongInt; External 'DOSCALLS';
Function KSes(Op, P1, P2 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnSesCtl';
Function KTask(Op, P1, P2, P3 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnTaskCtl';
Function KTicks : LongInt; External 'DOSCALLS' Name 'GetTickCount';

{ ==================================================================== }
{ Partie 2 - Utilitaires (chaines, memoire, fichiers)                  }
{ ==================================================================== }

Procedure WrB(A, V : LongInt); Register;
Var Q : PByte;
Begin
  Q := Pointer(A);
  Q^ := V;
End;

Function RdB(A : LongInt) : LongInt; Register;
Var Q : PByte;
Begin
  Q := Pointer(A);
  RdB := Q^;
End;

Procedure WrL(A, V : LongInt); Register;
Var Q : PLong;
Begin
  Q := Pointer(A);
  Q^ := V;
End;

Function RdL(A : LongInt) : LongInt; Register;
Var Q : PLong;
Begin
  Q := Pointer(A);
  RdL := Q^;
End;

Procedure PutZ(A : LongInt; S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do WrB(A + K - 1, Ord(S[K]));
  WrB(A + Length(S), 0);
End;

Function Z(S : String) : LongInt;
Begin
  PutZ(LongInt(@NameZ), S);
  Z := LongInt(@NameZ);
End;

Function MinI(A, B : LongInt) : LongInt; Register;
Begin
  If A < B Then MinI := A Else MinI := B;
End;

Function MaxI(A, B : LongInt) : LongInt; Register;
Begin
  If A > B Then MaxI := A Else MaxI := B;
End;

Function IStr(V : LongInt) : String;
Var S : String;
Begin
  Str(V, S);
  IStr := S;
End;

Function IStrW(V, W : LongInt) : String;
Var S : String;
Begin
  Str(V, S);
  While Length(S) < W Do S := ' ' + S;
  IStrW := S;
End;

Function HexStr(V, W : LongInt) : String;
Const Hx : String[16] = '0123456789ABCDEF';
Var S : String; K : LongInt;
Begin
  S := '';
  For K := 7 DownTo 0 Do S := S + Hx[((V Shr (K * 4)) And 15) + 1];
  While (Length(S) > W) And (S[1] = '0') Do Delete(S, 1, 1);
  HexStr := S;
End;

Function UpStr(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do S[K] := UpCase(S[K]);
  UpStr := S;
End;

Function LoCase(C : Char) : Char; Register;
Begin
  If (C >= 'A') And (C <= 'Z') Then LoCase := Chr(Ord(C) + 32) Else LoCase := C;
End;

Function Trim(S : String) : String;
Begin
  While (Length(S) > 0) And (S[1] = ' ') Do Delete(S, 1, 1);
  While (Length(S) > 0) And (S[Length(S)] = ' ') Do Delete(S, Length(S), 1);
  Trim := S;
End;

Function RTrimS(S : String) : String;
Begin
  While (Length(S) > 0) And ((S[Length(S)] = ' ') Or (S[Length(S)] = #9)) Do Delete(S, Length(S), 1);
  RTrimS := S;
End;

Function Spaces(N : LongInt) : String;
Var S : String;
Begin
  S := '';
  If N > 255 Then N := 255;
  While Length(S) < N Do S := S + ' ';
  Spaces := S;
End;

Function Rep(C : Char; N : LongInt) : String;
Var S : String;
Begin
  S := '';
  If N > 255 Then N := 255;
  While Length(S) < N Do S := S + C;
  Rep := S;
End;

Function PadR(S : String; N : LongInt) : String;
Begin
  If Length(S) > N Then S := Copy(S, 1, N);
  While Length(S) < N Do S := S + ' ';
  PadR := S;
End;

Function StrVal(S : String; Def : LongInt) : LongInt;
Var V, E : LongInt;
Begin
  S := Trim(S);
  If (S <> '') And (S[1] = '$') Then
  Begin
    V := 0;
    For E := 2 To Length(S) Do
      Case UpCase(S[E]) Of
        '0'..'9' : V := V * 16 + Ord(S[E]) - 48;
        'A'..'F' : V := V * 16 + Ord(UpCase(S[E])) - 55;
      Else
        Begin
          StrVal := Def;
          Exit;
        End;
      End;
    StrVal := V;
    Exit;
  End;
  Val(S, V, E);
  If E = 0 Then StrVal := V Else StrVal := Def;
End;

{ Acc : accents des chaines affichees (page de code 850) : ^e e aigu,
  ^E E aigu, ^g e grave, ^a a grave, ^c c cedille, ^o o circonflexe,
  ^i i circonflexe, ^u u circonflexe, ^x e circonflexe, ^t i trema,
  ^w a circonflexe, ^v u grave, ^^ circonflexe seul }
Function Acc(S : String) : String;
Var K : LongInt; R : String;
Begin
  R := '';
  K := 1;
  While K <= Length(S) Do
  Begin
    If (S[K] = '^') And (K < Length(S)) Then
    Begin
      Inc(K);
      Case S[K] Of
        'e' : R := R + Chr(130);
        'E' : R := R + Chr(144);
        'g' : R := R + Chr(138);
        'a' : R := R + Chr(133);
        'c' : R := R + Chr(135);
        'o' : R := R + Chr(147);
        'i' : R := R + Chr(140);
        'u' : R := R + Chr(150);
        'x' : R := R + Chr(136);
        't' : R := R + Chr(139);
        'w' : R := R + Chr(131);
        'v' : R := R + Chr(151);
        '^' : R := R + '^';
      Else R := R + '^' + S[K];
      End;
    End
    Else R := R + S[K];
    Inc(K);
  End;
  Acc := R;
End;

{ texte sans accents (comparaisons, recherche dans l'index de l'aide) }
Function Plain(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    Case Ord(S[K]) Of
      130, 136, 137, 138, 144 : S[K] := 'e';
      131, 132, 133, 134 : S[K] := 'a';
      135 : S[K] := 'c';
      139, 140, 141 : S[K] := 'i';
      147, 148, 149 : S[K] := 'o';
      150, 151, 129 : S[K] := 'u';
    End;
  Plain := S;
End;

Function IsIdCh(C : Char) : Boolean; Register;
Begin
  IsIdCh := ((C >= 'A') And (C <= 'Z')) Or ((C >= 'a') And (C <= 'z')) Or ((C >= '0') And (C <= '9')) Or (C = '_');
End;

Function IsIdStart(C : Char) : Boolean; Register;
Begin
  IsIdStart := ((C >= 'A') And (C <= 'Z')) Or ((C >= 'a') And (C <= 'z')) Or (C = '_');
End;

{ tables des caracteres (demande 351) : faites au demarrage par UpCase,
  IsIdCh et IsIdStart eux-memes, elles donnent les memes reponses sans
  appel ; servent aux boucles de la coloration et de la recherche }
Var
  ChUp : Array[0..255] Of Char;
  ChId, ChIdSt : Array[0..255] Of Boolean;

Procedure InitCharTabs;
Var K : LongInt;
Begin
  For K := 0 To 255 Do
  Begin
    ChUp[K] := UpCase(Chr(K));
    ChId[K] := IsIdCh(Chr(K));
    ChIdSt[K] := IsIdStart(Chr(K));
  End;
End;

Function FileExists(N : String) : Boolean;
Var F : File; R : LongInt;
Begin
  FileExists := False;
  If N = '' Then Exit;
  Assign(F, N);
  {$I-} Reset(F, 1); {$I+}
  R := IOResult;
  If R = 0 Then
  Begin
    Close(F);
    FileExists := True;
  End;
End;

Function DirExists(D : String) : Boolean;
Var SR : SearchRec;
Begin
  DirExists := False;
  If D = '' Then Exit;
  If (Length(D) = 3) And (D[2] = ':') Then
  Begin
    FindFirst(D + '*.*', AnyFile, SR);
    DirExists := (DosError = 0) Or (DosError = 18);
    Exit;
  End;
  If D[Length(D)] = '\' Then D := Copy(D, 1, Length(D) - 1);
  FindFirst(D, Directory, SR);
  DirExists := (DosError = 0) And ((SR.Attr And Directory) <> 0);
End;

Function FileSizeOf(N : String) : LongInt;
Var F : File; R : LongInt;
Begin
  FileSizeOf := -1;
  Assign(F, N);
  {$I-} Reset(F, 1); {$I+}
  R := IOResult;
  If R <> 0 Then Exit;
  FileSizeOf := FileSize(F);
  Close(F);
End;

Function FTimeOf(N : String) : LongInt;
Var F : File; T : LongInt;
Begin
  FTimeOf := 0;
  Assign(F, N);
  {$I-} Reset(F, 1); {$I+}
  If IOResult <> 0 Then Exit;
  T := 0;
  GetFTime(F, T);
  Close(F);
  FTimeOf := T;
End;

Procedure EraseFile(N : String);
Var F : File; R : LongInt;
Begin
  If N = '' Then Exit;
  Assign(F, N);
  {$I-} Erase(F); {$I+}
  R := IOResult;
End;

Function DirOf(S : String) : String;
Var K : LongInt;
Begin
  K := Length(S);
  While (K > 0) And (S[K] <> '\') And (S[K] <> ':') Do Dec(K);
  DirOf := Copy(S, 1, K);
End;

Function NameOf(S : String) : String;
Var K : LongInt;
Begin
  K := Length(S);
  While (K > 0) And (S[K] <> '\') And (S[K] <> ':') Do Dec(K);
  NameOf := Copy(S, K + 1, 255);
End;

Function ExtOf(S : String) : String;
Var K : LongInt;
Begin
  K := Length(S);
  While (K > 0) And (S[K] <> '.') And (S[K] <> '\') And (S[K] <> ':') Do Dec(K);
  If (K > 0) And (S[K] = '.') Then ExtOf := UpStr(Copy(S, K, 255)) Else ExtOf := '';
End;

Function ChangeExt(S, E : String) : String;
Var K : LongInt;
Begin
  K := Length(S);
  While (K > 0) And (S[K] <> '.') And (S[K] <> '\') And (S[K] <> ':') Do Dec(K);
  If (K > 0) And (S[K] = '.') Then ChangeExt := Copy(S, 1, K - 1) + E
  Else ChangeExt := S + E;
End;

Function FullPath(S : String) : String;
Begin
  If S = '' Then FullPath := ''
  Else FullPath := UpStr(FExpand(S));
End;

Function AddSlash(S : String) : String;
Begin
  If (S <> '') And (S[Length(S)] <> '\') And (S[Length(S)] <> ':') Then S := S + '\';
  AddSlash := S;
End;

Function CanWrite(D : String) : Boolean;
Var F : Text; R : LongInt;
Begin
  Assign(F, AddSlash(D) + 'BP$$$.TMP');
  {$I-} Rewrite(F); {$I+}
  R := IOResult;
  CanWrite := R = 0;
  If R = 0 Then
  Begin
    Close(F);
    {$I-} Erase(F); {$I+}
    R := IOResult;
  End;
End;

Function CurDir : String;
Var S : String;
Begin
  GetDir(0, S);
  CurDir := UpStr(S);
End;

{ le fichier N peut-il etre (re)cree ? absent, ou efface avec succes }
Function CanReplace(N : String) : Boolean;
Var F : File;
Begin
  CanReplace := True;
  If Not FileExists(N) Then Exit;
  Assign(F, N);
  {$I-} Erase(F); {$I+}
  CanReplace := IOResult = 0;
End;

{ correspondance d'un nom avec un masque (* et ?, sans egard a la casse) }
Function WildMatch(Mask, Name : String) : Boolean;
Var M, N, SM, SN : LongInt;
Begin
  Mask := UpStr(Mask); Name := UpStr(Name);
  M := 1; N := 1; SM := 0; SN := 0;
  While N <= Length(Name) Do
  Begin
    If (M <= Length(Mask)) And ((Mask[M] = '?') Or (Mask[M] = Name[N])) Then
    Begin
      Inc(M); Inc(N);
    End
    Else If (M <= Length(Mask)) And (Mask[M] = '*') Then
    Begin
      SM := M; SN := N;
      Inc(M);
    End
    Else If SM > 0 Then
    Begin
      M := SM + 1; Inc(SN); N := SN;
    End
    Else
    Begin
      WildMatch := False;
      Exit;
    End;
  End;
  While (M <= Length(Mask)) And (Mask[M] = '*') Do Inc(M);
  { "*.*" accepte aussi un nom sans extension }
  If (M <= Length(Mask)) And (Copy(Mask, M, 2) = '.*') And (M + 1 = Length(Mask)) Then M := Length(Mask) + 1;
  WildMatch := M > Length(Mask);
End;

{ ecriture sur le port serie COM1 (mode /TEST) }
Procedure ComPut(C : LongInt);
Begin
  asm
    mov dx,3FDh
    mov ecx,100000
  @w:
    in al,dx
    test al,20h
    jnz @ok
    dec ecx
    jnz @w
  @ok:
    mov dx,3F8h
    mov eax,C
    out dx,al
  end;
End;

Procedure Log(S : String);
Var I : LongInt;
Begin
  For I := 1 To Length(S) Do ComPut(Ord(S[I]));
  ComPut(13);
  ComPut(10);
End;

Procedure Beep;
Begin
  If Not TestMode Then Dummy := DosBeep(800, 60);
End;

{ prepare ArgBuf : "programme#0arguments#0#0" }
Procedure SetArgs(Prog, Args : String);
Var K : LongInt;
Begin
  PutZ(LongInt(@ArgBuf), Prog);
  K := Length(Prog) + 1;
  PutZ(LongInt(@ArgBuf) + K, Args);
  WrB(LongInt(@ArgBuf) + K + Length(Args) + 1, 0);
End;

{ interpreteur de commandes }
Function ComSpec : String;
Var Cmd : String;
Begin
  Cmd := GetEnv('COMSPEC');
  If (Cmd = '') Or Not FileExists(Cmd) Then Cmd := ExeDir + 'CMD.EXE';
  If Not FileExists(Cmd) Then Cmd := 'C:\CMD.EXE';
  ComSpec := Cmd;
End;

{ ==================================================================== }
{ Partie 3 - Ecran (cellules, cadres, ombres) et curseur               }
{ ==================================================================== }

Procedure PutC(X, Y : LongInt; C : Char; At : LongInt);
Begin
  If (X >= 0) And (X < ScrW) And (Y >= 0) And (Y < ScrH) Then
    Scr[Y * ScrW + X] := Ord(C) Or ((At And 255) Shl 8);
End;

{ chaine : les cellules hors de l'ecran sont sautees (comme PutC) }
Procedure PutS(X, Y : LongInt; Const S : String; At : LongInt);
Var K, I, N, V : LongInt;
Begin
  If (Y < 0) Or (Y >= ScrH) Then Exit;
  N := Length(S);
  If X + N > ScrW Then N := ScrW - X;
  K := 1;
  If X < 0 Then K := 1 - X;
  V := (At And 255) Shl 8;
  I := Y * ScrW + X + K - 1;
  While K <= N Do
  Begin
    Scr[I] := Ord(S[K]) Or V;
    Inc(I); Inc(K);
  End;
End;

{ chaine avec ~ : le texte entre deux ~ prend l'attribut AH }
Procedure PutSH(X, Y : LongInt; S : String; At, AH : LongInt);
Var K, A : LongInt; Hot : Boolean;
Begin
  Hot := False;
  For K := 1 To Length(S) Do
    If S[K] = '~' Then Hot := Not Hot
    Else
    Begin
      If Hot Then A := AH Else A := At;
      PutC(X, Y, S[K], A);
      Inc(X);
    End;
End;

Function CLen(S : String) : LongInt;
Var K, N : LongInt;
Begin
  N := 0;
  For K := 1 To Length(S) Do If S[K] <> '~' Then Inc(N);
  CLen := N;
End;

{ lettre choisie (entre ~) d'un libelle, en majuscule ; #0 si aucune }
Function HotOf(S : String) : Char;
Var K : LongInt;
Begin
  HotOf := #0;
  K := Pos('~', S);
  If (K > 0) And (K < Length(S)) Then HotOf := UpCase(S[K + 1]);
  { lettre accentuee (E majuscule accentue de Editer) : sa lettre de base }
  If (K > 0) And (K < Length(S)) And ((S[K + 1] = #144) Or (S[K + 1] = #130)) Then HotOf := 'E';
End;

{ rectangle rempli : limite a l'ecran une fois, puis ecrit les cellules
  de chaque ligne a la suite (meme resultat que PutC cellule par cellule) }
Procedure FillR(X1, Y1, X2, Y2 : LongInt; C : Char; At : LongInt);
Var X, Y, I, V : LongInt;
Begin
  If X1 < 0 Then X1 := 0;
  If Y1 < 0 Then Y1 := 0;
  If X2 > ScrW - 1 Then X2 := ScrW - 1;
  If Y2 > ScrH - 1 Then Y2 := ScrH - 1;
  V := Ord(C) Or ((At And 255) Shl 8);
  For Y := Y1 To Y2 Do
  Begin
    I := Y * ScrW + X1;
    For X := X1 To X2 Do
    Begin
      Scr[I] := V;
      Inc(I);
    End;
  End;
End;

Procedure AttrR(X1, Y1, X2, Y2 : LongInt; At : LongInt);
Var X, Y, I, V : LongInt;
Begin
  If X1 < 0 Then X1 := 0;
  If Y1 < 0 Then Y1 := 0;
  If X2 > ScrW - 1 Then X2 := ScrW - 1;
  If Y2 > ScrH - 1 Then Y2 := ScrH - 1;
  V := (At And 255) Shl 8;
  For Y := Y1 To Y2 Do
  Begin
    I := Y * ScrW + X1;
    For X := X1 To X2 Do
    Begin
      Scr[I] := (Scr[I] And 255) Or V;
      Inc(I);
    End;
  End;
End;

{ cadre : Dbl double trait, sinon simple }
Procedure Frame(X1, Y1, X2, Y2 : LongInt; At : LongInt; Dbl : Boolean);
Var X, Y : LongInt; H, V, TL, TR, BL, BR : Char;
Begin
  If Dbl Then
  Begin
    H := #205; V := #186; TL := #201; TR := #187; BL := #200; BR := #188;
  End
  Else
  Begin
    H := #196; V := #179; TL := #218; TR := #191; BL := #192; BR := #217;
  End;
  { traits par FillR (cellules hors de l'ecran sautees, comme PutC) }
  FillR(X1 + 1, Y1, X2 - 1, Y1, H, At);
  FillR(X1 + 1, Y2, X2 - 1, Y2, H, At);
  FillR(X1, Y1 + 1, X1, Y2 - 1, V, At);
  FillR(X2, Y1 + 1, X2, Y2 - 1, V, At);
  PutC(X1, Y1, TL, At); PutC(X2, Y1, TR, At);
  PutC(X1, Y2, BL, At); PutC(X2, Y2, BR, At);
End;

{ ombre : deux colonnes a droite, une ligne en dessous }
Procedure Shadow(X1, Y1, X2, Y2 : LongInt);
Begin
  AttrR(X2 + 1, Y1 + 1, X2 + 2, Y2 + 1, $08);
  AttrR(X1 + 2, Y2 + 1, X2 + 2, Y2 + 1, $08);
End;

{ titre centre dans la ligne du haut d'un cadre }
Procedure FrameTitle(X1, X2, Y : LongInt; T : String; At : LongInt);
Var W : LongInt;
Begin
  If T = '' Then Exit;
  T := ' ' + T + ' ';
  W := X2 - X1 - 1;
  If Length(T) > W - 8 Then T := Copy(T, 1, MaxI(0, W - 8));
  PutS(X1 + 1 + (W - Length(T)) Div 2, Y, T, At);
End;

Procedure PushScreen;
Var K : LongInt;
Begin
  If SaveSP > 7 Then Exit;
  For K := 0 To ScrH * ScrW - 1 Do SaveStack[SaveSP, K] := Scr[K];
  Inc(SaveSP);
End;

Procedure PeekScreen;
Var K : LongInt;
Begin
  If SaveSP <= 0 Then Exit;
  For K := 0 To ScrH * ScrW - 1 Do Scr[K] := SaveStack[SaveSP - 1, K];
End;

Procedure PopScreen;
Begin
  If SaveSP <= 0 Then Exit;
  PeekScreen;
  Dec(SaveSP);
End;

Procedure HideMouse; Forward;
Procedure ShowMouse; Forward;

{ ecrire les cellules changees (VioWrtCellStr), puis le curseur }
Procedure Flush;
Var Y, X, X0, X1, I, Gap, Shape : LongInt; Ci : Array[0..3] Of Word; Hid : Boolean;
Begin
  If TestMode Then Exit;
  Hid := False;
  For Y := 0 To ScrH - 1 Do
  Begin
    X := 0;
    While X < ScrW Do
    Begin
      I := Y * ScrW + X;
      If Scr[I] <> Old[I] Then
      Begin
        X0 := X; X1 := X;
        Gap := 0;
        Inc(X);
        While (X < ScrW) And (Gap < 6) Do
        Begin
          If Scr[Y * ScrW + X] <> Old[Y * ScrW + X] Then
          Begin
            X1 := X; Gap := 0;
          End
          Else Inc(Gap);
          Inc(X);
        End;
        If Not Hid Then
        Begin
          HideMouse;
          Hid := True;
        End;
        Dummy := VioWrtCellStr(LongInt(@Scr[Y * ScrW + X0]), (X1 - X0 + 1) * 2, Y, X0, 0);
        For I := Y * ScrW + X0 To Y * ScrW + X1 Do Old[I] := Scr[I];
        X := X1 + 1;
      End
      Else Inc(X);
    End;
  End;
  If Hid Then ShowMouse;
  If CurOn Then
  Begin
    If CurBig Then Shape := 1 Else Shape := 2;
  End
  Else Shape := 0;
  If (Shape <> OldCurShape) Then
  Begin
    { VIOCURSORINFO : debut, fin, largeur, attribut (-1 : cache) }
    Case Shape Of
      0 : Begin Ci[0] := 0; Ci[1] := 0; Ci[2] := 1; Ci[3] := $FFFF; End;
      1 : Begin Ci[0] := 0; Ci[1] := 15; Ci[2] := 1; Ci[3] := 0; End;
    Else
      Begin Ci[0] := 13; Ci[1] := 14; Ci[2] := 1; Ci[3] := 0; End;
    End;
    Dummy := VioSetCurType(LongInt(@Ci), 0);
    OldCurShape := Shape;
  End;
  If CurOn And ((CurX <> OldCurX) Or (CurY <> OldCurY)) Then
  Begin
    Dummy := VioSetCurPos(CurY, CurX, 0);
    OldCurX := CurX; OldCurY := CurY;
  End;
End;

{ l'ecran physique a ete change par un autre programme : tout reecrire }
Procedure Invalidate;
Var K : LongInt;
Begin
  For K := 0 To MaxRows * MaxCols - 1 Do Old[K] := $FFFF;
  OldCurShape := -1; OldCurX := -1; OldCurY := -1;
End;

{ ecran du programme utilisateur : lecture et restitution }
Procedure SaveUserScreen;
Var Cb, R, C : LongInt;
Begin
  Cb := ScrH * ScrW * 2;
  Dummy := VioReadCellStr(LongInt(@UserScr), LongInt(@Cb), 0, 0, 0);
  R := 0; C := 0;
  Dummy := VioGetCurPos(LongInt(@R), LongInt(@C), 0);
  UserCurX := C; UserCurY := R;
  UserValid := True;
End;

Procedure ShowUserScreen;
Var Ci : Array[0..3] Of Word; K : LongInt;
Begin
  If Not UserValid Then
    For K := 0 To ScrH * ScrW - 1 Do UserScr[K] := $0720;
  Dummy := VioWrtCellStr(LongInt(@UserScr), ScrH * ScrW * 2, 0, 0, 0);
  Ci[0] := 13; Ci[1] := 14; Ci[2] := 1; Ci[3] := 0;
  Dummy := VioSetCurType(LongInt(@Ci), 0);
  Dummy := VioSetCurPos(UserCurY, UserCurX, 0);
  Invalidate;
End;

{ ==================================================================== }
{ Partie 4 - Clavier, souris et evenements                             }
{ ==================================================================== }

Procedure HideMouse;
Var R : Array[0..3] Of Word;
Begin
  If MouH = 0 Then Exit;
  R[0] := 0; R[1] := 0; R[2] := ScrH; R[3] := ScrW;
  Dummy := MouRemovePtr(LongInt(@R), MouH);
End;

Procedure ShowMouse;
Begin
  If MouH <> 0 Then Dummy := MouDrawPtr(MouH);
End;

Procedure PushEv(Var E : TEvent);
Begin
  If NPend < 16 Then
  Begin
    PendEv[NPend] := E;
    Inc(NPend);
  End;
End;

Function PopEv(Var E : TEvent) : Boolean;
Var K : LongInt;
Begin
  PopEv := False;
  If NPend = 0 Then Exit;
  E := PendEv[0];
  For K := 1 To NPend - 1 Do PendEv[K - 1] := PendEv[K];
  Dec(NPend);
  PopEv := True;
End;

{ touche : KbdCharIn sans attente ; dans une fenetre OS/2, la file des
  touches de la console de PMVIOP (WinConsoleReadKeyEvent), qui garde
  Ctrl, Maj et Alt avec les touches de fonction et de deplacement (la
  file de KbdCharIn de la session ne les rend pas) }
Function PollKey(Var E : TEvent) : Boolean;
Var Ch, Sc, St : LongInt;
Begin
  PollKey := False;
  FillChar(KI, SizeOf(KI), 0);
  If (Hcon <> 0) And (ConKbd = 0) And Not TestMode Then
    If WinConsoleOpenKbd(Hcon) = 0 Then ConKbd := 1;
  If (Hcon <> 0) And (ConKbd <> 0) Then
  Begin
    { la meme touche arrive aussi a KbdCharIn : ecartee }
    While KbdCharIn(LongInt(@KI), 1, 0) = 0 Do
    Begin
      If (KI[2] And $40) = 0 Then Break;
      FillChar(KI, SizeOf(KI), 0);
    End;
    FillChar(KI, SizeOf(KI), 0);
    If WinConsoleReadKeyEvent(Hcon, LongInt(@KI), 0) <> 0 Then Exit;
    St := (KI[4] Or (KI[5] Shl 8)) And $0E;
  End
  Else
  Begin
    If KbdCharIn(LongInt(@KI), 1, 0) <> 0 Then Exit;
    St := KI[4] Or (KI[5] Shl 8);
  End;
  LastShift := St;
  If (KI[2] And $40) = 0 Then Exit;
  Ch := KI[0]; Sc := KI[1];
  E.What := evKey;
  E.Shift := St;
  E.Dbl := False;
  If ((KI[2] And 2) <> 0) Or (((Ch = 0) Or (Ch = $E0)) And (Sc <> 0) And (Sc <> $E0)) Then
  Begin
    { fenetre OS/2 (PMVIOP) : code de balayage de la touche seule et etat
      des touches Maj, Ctrl et Alt a part ; on en fait le code du BIOS
      (celui du plein ecran) : Ctrl+F9 = 66h, Alt+F3 = 6Ah, Ctrl+fleche
      gauche = 73h, Alt+1 = 78h... }
    If (Sc >= $3B) And (Sc <= $44) Then
    Begin
      If (St And 8) <> 0 Then Sc := Sc + $2D
      Else If (St And 4) <> 0 Then Sc := Sc + $23
      Else If (St And 3) <> 0 Then Sc := Sc + $19;
    End
    Else If ((St And 4) <> 0) And ((St And 8) = 0) Then
      Case Sc Of
        $4B : Sc := $73;  $4D : Sc := $74;  $4F : Sc := $75;  $51 : Sc := $76;
        $47 : Sc := $77;  $49 : Sc := $84;  $48 : Sc := $8D;  $50 : Sc := $91;
        $52 : Sc := $92;  $53 : Sc := $93;
      End
    Else If ((St And 8) <> 0) And (Sc >= $02) And (Sc <= $0B) Then Sc := Sc + $76;
    E.Key := Sc Shl 8;
  End
  Else If (Ch = 9) And ((St And 3) <> 0) Then E.Key := kbShTab
  Else E.Key := Ch;
  If E.Key = 0 Then Exit;
  PollKey := True;
End;

Procedure MouseEvent(Kind, X, Y, Btn : LongInt);
Var E : TEvent; T : LongInt;
Begin
  E.What := Kind; E.Key := 0; E.Shift := LastShift;
  E.MX := X; E.MY := Y; E.Btn := Btn; E.Dbl := False;
  If MouseReverse And (Btn <> 0) Then E.Btn := 3 - Btn;
  If Kind = evDown Then
  Begin
    T := KTicks;
    If (T - LastClickT < DblSpeed) And (X = LastClickX) And (Y = LastClickY) Then
    Begin
      E.Dbl := True;
      LastClickT := 0;
    End
    Else LastClickT := T;
    LastClickX := X; LastClickY := Y;
  End;
  PushEv(E);
End;

{ souris : console de PMVIOP (fenetre OS/2) ou MOUCALLS (plein ecran) }
Procedure PollMouse;
Var Ev : Array[0..11] Of Byte; Wt, Fs, R, C, B1, B2, N : LongInt;
Begin
  If TestMode Then Exit;
  If (KTicks - HconT > 300) Or (HconT = 0) Then
  Begin
    HconT := KTicks;
    R := ScreenGroupToFPConsole(MySes);
    If R <> Hcon Then
    Begin
      If (Hcon <> 0) And (ConMouAtt <> 0) Then Dummy := WinConsoleDetachMouseUser(Hcon);
      If (Hcon <> 0) And (ConKbd <> 0) Then Dummy := WinConsoleCloseKbd(Hcon);
      ConMouAtt := 0; ConKbd := 0;
      Hcon := R;
    End;
    If Hcon <> 0 Then
    Begin
      If MouH <> 0 Then
      Begin
        Dummy := MouClose(MouH);
        MouH := 0;
      End;
      If ConMouAtt = 0 Then
        If WinConsoleAttachMouseUser(Hcon) = 0 Then ConMouAtt := 1;
    End
    Else If KSes(9, 0, 0) <> 0 Then
    Begin
      If MouH = 0 Then
      Begin
        If MouOpen(0, LongInt(@MouH)) <> 0 Then MouH := 0
        Else Dummy := MouDrawPtr(MouH);
        MouB1 := 0; MouB2 := 0;
      End;
    End
    Else If MouH <> 0 Then
    Begin
      Dummy := MouClose(MouH);
      MouH := 0;
    End;
  End;
  If (Hcon <> 0) And (ConMouAtt <> 0) Then
  Begin
    N := 0;
    While (N < 16) And (WinConsoleReadPointerEvent(Hcon, LongInt(@Ev), 0) = 0) Do
    Begin
      Inc(N);
      Fs := Ev[0] Or (Ev[1] Shl 8);
      R := Ev[6] Or (Ev[7] Shl 8); C := Ev[8] Or (Ev[9] Shl 8);
      If R >= ScrH Then R := ScrH - 1;
      If C >= ScrW Then C := ScrW - 1;
      { la fenetre ne rend pas les relachements : un clic = appui + relachement }
      If (Fs And 4) <> 0 Then
      Begin
        MouseEvent(evDown, C, R, 1);
        MouseEvent(evUp, C, R, 1);
      End
      Else If (Fs And 16) <> 0 Then
      Begin
        MouseEvent(evDown, C, R, 2);
        MouseEvent(evUp, C, R, 2);
      End;
      MouLastX := C; MouLastY := R;
    End;
  End
  Else If MouH <> 0 Then
  Begin
    N := 0;
    Repeat
      Inc(N);
      FillChar(Ev, SizeOf(Ev), 0);
      Wt := 0;
      If MouReadEventQue(LongInt(@Ev), LongInt(@Wt), MouH) <> 0 Then Break;
      If (Ev[0] Or Ev[1] Or Ev[2] Or Ev[3] Or Ev[4] Or Ev[5]) = 0 Then Break;
      Fs := Ev[0] Or (Ev[1] Shl 8);
      R := Ev[6] Or (Ev[7] Shl 8); C := Ev[8] Or (Ev[9] Shl 8);
      If R >= ScrH Then R := ScrH - 1;
      If C >= ScrW Then C := ScrW - 1;
      If (Fs And 6) <> 0 Then B1 := 1 Else B1 := 0;
      If (Fs And $18) <> 0 Then B2 := 1 Else B2 := 0;
      If (B1 = 1) And (MouB1 = 0) Then MouseEvent(evDown, C, R, 1)
      Else If (B1 = 0) And (MouB1 = 1) Then MouseEvent(evUp, C, R, 1)
      Else If (B1 = 1) And ((C <> MouLastX) Or (R <> MouLastY)) Then MouseEvent(evMove, C, R, 1);
      If (B2 = 1) And (MouB2 = 0) Then MouseEvent(evDown, C, R, 2)
      Else If (B2 = 0) And (MouB2 = 1) Then MouseEvent(evUp, C, R, 2);
      MouB1 := B1; MouB2 := B2;
      MouLastX := C; MouLastY := R;
    Until N >= 32;
  End;
End;

Procedure Idle; Forward;

{ evenement suivant (attente) }
Procedure GetEvent(Var E : TEvent);
Var N : LongInt;
Begin
  E.What := evNone; E.Key := 0; E.Shift := 0; E.Dbl := False; E.Btn := 0;
  N := 0;
  Repeat
    If PopEv(E) Then Exit;
    If PollKey(E) Then Exit;
    PollMouse;
    If PopEv(E) Then Exit;
    Inc(N);
    If N Mod 20 = 0 Then Idle;
    Dummy := DosSleep(10);
  Until False;
End;

{ evenement sans attente : vrai s'il y en a un }
Function PeekEvent(Var E : TEvent) : Boolean;
Begin
  PeekEvent := True;
  E.What := evNone;
  If PopEv(E) Then Exit;
  If PollKey(E) Then Exit;
  PollMouse;
  If PopEv(E) Then Exit;
  PeekEvent := False;
End;

{ attendre une touche ou un clic }
Procedure WaitAny;
Var E : TEvent;
Begin
  Repeat
    GetEvent(E);
  Until (E.What = evKey) Or (E.What = evDown);
End;

Function ShiftDown(Var E : TEvent) : Boolean;
Begin
  ShiftDown := (E.Shift And 3) <> 0;
End;

Function CtrlDown(Var E : TEvent) : Boolean;
Begin
  CtrlDown := (E.Shift And 4) <> 0;
End;

{ code Alt+lettre -> lettre }
Function AltLetter(K : LongInt) : Char;
Const Row1 : String[10] = 'QWERTYUIOP'; Row2 : String[9] = 'ASDFGHJKL'; Row3 : String[7] = 'ZXCVBNM';
Var Sc : LongInt;
Begin
  AltLetter := #0;
  If (K And 255) <> 0 Then Exit;
  Sc := K Shr 8;
  If (Sc >= $10) And (Sc <= $19) Then AltLetter := Row1[Sc - $10 + 1]
  Else If (Sc >= $1E) And (Sc <= $26) Then AltLetter := Row2[Sc - $1E + 1]
  Else If (Sc >= $2C) And (Sc <= $32) Then AltLetter := Row3[Sc - $2C + 1];
End;

{ ==================================================================== }
{ Partie 5 - Textes en memoire (lignes dans le tas)                    }
{ ==================================================================== }
{ Un texte (TText) est un tableau d'adresses (bloc du tas agrandi par
  doublement) ; chaque ligne est une chaine Pascal dans son propre bloc,
  de capacite arrondie a 16 octets (une ligne qui grandit change de bloc
  seulement quand elle depasse sa capacite). Inserer ou supprimer une
  ligne deplace les adresses (Move gere le chevauchement). Il n'y a pas
  d'autre limite que la memoire (programme OS/2 32 bits). }

Function MemAlloc(Size : LongInt) : LongInt; Register;
Var P : Pointer;
Begin
  GetMem(P, Size);
  MemAlloc := LongInt(P);
End;

Procedure MemFree(A, Size : LongInt); Register;
Var P : Pointer;
Begin
  If A = 0 Then Exit;
  P := Pointer(A);
  FreeMem(P, Size);
End;

Function LineCap(Len : LongInt) : LongInt; Register;
Begin
  LineCap := ((Len + 1 + 15) Div 16) * 16;
End;

Function LineNew(Const S : String) : LongInt;
Var A : LongInt; P : PStr;
Begin
  A := MemAlloc(LineCap(Length(S)));
  P := Pointer(A);
  P^ := S;
  LineNew := A;
End;

Procedure TxInit(Var T : TText);
Begin
  T.A := 0; T.N := 0; T.Cap := 0;
End;

Procedure TxNeed(Var T : TText; Need : LongInt);
Var NC, NA : LongInt;
Begin
  If Need <= T.Cap Then Exit;
  NC := T.Cap * 2;
  If NC < 64 Then NC := 64;
  While NC < Need Do NC := NC * 2;
  NA := MemAlloc(NC * 4);
  If T.N > 0 Then Move(PByte(T.A)^, PByte(NA)^, T.N * 4);
  If T.A <> 0 Then MemFree(T.A, T.Cap * 4);
  T.A := NA; T.Cap := NC;
End;

Function TxGet(Var T : TText; I : LongInt) : String;
Var P : PStr;
Begin
  If (I < 0) Or (I >= T.N) Then TxGet := ''
  Else
  Begin
    P := Pointer(RdL(T.A + I * 4));
    TxGet := P^;
  End;
End;

Function TxLen(Var T : TText; I : LongInt) : LongInt; Register;
Begin
  If (I < 0) Or (I >= T.N) Then TxLen := 0
  Else TxLen := RdB(RdL(T.A + I * 4));
End;

Procedure TxSet(Var T : TText; I : LongInt; Const S : String);
Var A, OL : LongInt; P : PStr;
Begin
  If (I < 0) Or (I >= T.N) Then Exit;
  A := RdL(T.A + I * 4);
  OL := RdB(A);
  If LineCap(OL) <> LineCap(Length(S)) Then
  Begin
    MemFree(A, LineCap(OL));
    A := LineNew(S);
    WrL(T.A + I * 4, A);
  End
  Else
  Begin
    P := Pointer(A);
    P^ := S;
  End;
End;

Procedure TxIns(Var T : TText; I : LongInt; Const S : String);
Begin
  If I < 0 Then I := 0;
  If I > T.N Then I := T.N;
  TxNeed(T, T.N + 1);
  If I < T.N Then Move(PByte(T.A + I * 4)^, PByte(T.A + I * 4 + 4)^, (T.N - I) * 4);
  WrL(T.A + I * 4, LineNew(S));
  Inc(T.N);
End;

Procedure TxAdd(Var T : TText; Const S : String);
Begin
  TxIns(T, T.N, S);
End;

{ copie de la chaine d'adresse P dans le bloc A, comme l'affectation
  P^ := S d'OS2PC (_TPRT_PSTRASSIGN : au plus 254 caracteres, suivis
  d'un octet nul : les comparaisons de chaines d'OS2PC lisent les
  caracteres jusqu'a cet octet) }
Procedure PStrCopyTo(P : PStr; A : LongInt); Register;
Var N : LongInt;
Begin
  N := Ord(P^[0]);
  If N > 254 Then N := 254;
  WrB(A, N);
  If N > 0 Then Move(P^[1], PByte(A + 1)^, N);
  WrB(A + N + 1, 0);
End;

{ ajoute la chaine d'adresse P a la fin de T (comme TxAdd, sans les
  copies d'un parametre Const String ; lecture des fichiers) }
Procedure TxAddP(Var T : TText; P : PStr); Register;
Var A : LongInt;
Begin
  TxNeed(T, T.N + 1);
  A := MemAlloc(LineCap(Ord(P^[0])));
  PStrCopyTo(P, A);
  WrL(T.A + T.N * 4, A);
  Inc(T.N);
End;

Procedure TxDel(Var T : TText; I : LongInt);
Var A : LongInt;
Begin
  If (I < 0) Or (I >= T.N) Then Exit;
  A := RdL(T.A + I * 4);
  MemFree(A, LineCap(RdB(A)));
  If I < T.N - 1 Then Move(PByte(T.A + I * 4 + 4)^, PByte(T.A + I * 4)^, (T.N - 1 - I) * 4);
  Dec(T.N);
End;

Procedure TxClear(Var T : TText);
Var I, A : LongInt;
Begin
  For I := 0 To T.N - 1 Do
  Begin
    A := RdL(T.A + I * 4);
    MemFree(A, LineCap(RdB(A)));
  End;
  If T.A <> 0 Then MemFree(T.A, T.Cap * 4);
  TxInit(T);
End;

Procedure TxCopy(Var Src, Dst : TText);
Var I : LongInt;
Begin
  TxClear(Dst);
  TxNeed(Dst, Src.N);
  For I := 0 To Src.N - 1 Do TxAddP(Dst, PStr(RdL(Src.A + I * 4)));
End;

{ nouvelle ligne : copie de la chaine d'adresse P (comme LineNew) }
Function LineNewP(P : PStr) : LongInt; Register;
Var A : LongInt;
Begin
  A := MemAlloc(LineCap(Ord(P^[0])));
  PStrCopyTo(P, A);
  LineNewP := A;
End;

{ ouvre Cnt places vides (a remplir par l'appelant) a partir de la
  ligne I : un seul deplacement des adresses au lieu d'un par ligne
  inseree (demande 351) }
Procedure TxInsGap(Var T : TText; I, Cnt : LongInt); Register;
Begin
  If Cnt <= 0 Then Exit;
  TxNeed(T, T.N + Cnt);
  If I < T.N Then Move(PByte(T.A + I * 4)^, PByte(T.A + (I + Cnt) * 4)^, (T.N - I) * 4);
  T.N := T.N + Cnt;
End;

{ supprime les lignes I1..I2 (liberees de I2 a I1, comme des TxDel
  successifs) puis un seul deplacement des adresses (demande 351) }
Procedure TxDelRange(Var T : TText; I1, I2 : LongInt); Register;
Var I, A : LongInt;
Begin
  If I1 < 0 Then I1 := 0;
  If I2 >= T.N Then I2 := T.N - 1;
  If I2 < I1 Then Exit;
  For I := I2 DownTo I1 Do
  Begin
    A := RdL(T.A + I * 4);
    MemFree(A, LineCap(RdB(A)));
  End;
  If I2 < T.N - 1 Then Move(PByte(T.A + (I2 + 1) * 4)^, PByte(T.A + I1 * 4)^, (T.N - 1 - I2) * 4);
  T.N := T.N - (I2 - I1 + 1);
End;

{ ==================================================================== }
{ Partie 6 - Documents, annulation, operations de base                 }
{ ==================================================================== }

Type
  PUndo = ^TUndo;

Function DLine(D, I : LongInt) : String;
Begin
  DLine := TxGet(Docs[D].T, I);
End;

Function DLen(D, I : LongInt) : LongInt; Register;
Begin
  DLen := TxLen(Docs[D].T, I);
End;

Function DN(D : LongInt) : LongInt; Register;
Begin
  DN := Docs[D].T.N;
End;

{ adresse de la ligne I du document D (lue en place, sans copie) ; une
  chaine vide hors du texte, comme DLine (demande 351) }
Const
  EmptyStr : String[1] = '';

Function DLineP(D, I : LongInt) : PStr; Register;
Begin
  If (I < 0) Or (I >= Docs[D].T.N) Then DLineP := @EmptyStr
  Else DLineP := PStr(RdL(Docs[D].T.A + I * 4));
End;

Function PosLess(L1, C1, L2, C2 : LongInt) : Boolean;
Begin
  PosLess := (L1 < L2) Or ((L1 = L2) And (C1 < C2));
End;

Function UndoAt(D, I : LongInt) : PUndo; Register;
Begin
  UndoAt := Pointer(Docs[D].UA + I * SizeOf(TUndo));
End;

Procedure UndoFreeRec(D, I : LongInt);
Var U : PUndo;
Begin
  U := UndoAt(D, I);
  TxClear(U^.T);
End;

Procedure UndoClear(D : LongInt);
Var I : LongInt;
Begin
  For I := 0 To Docs[D].UN - 1 Do UndoFreeRec(D, I);
  Docs[D].UN := 0; Docs[D].UPos := 0; Docs[D].SaveUPos := 0;
End;

Procedure DocInit(D : LongInt);
Var K : LongInt;
Begin
  Docs[D].Used := True;
  Docs[D].FileName := '';
  Docs[D].NoName := '';
  TxInit(Docs[D].T);
  TxAdd(Docs[D].T, '');
  Docs[D].CL := 0; Docs[D].CC := 0; Docs[D].TopL := 0; Docs[D].LeftC := 0;
  Docs[D].BBL := 0; Docs[D].BBC := 0; Docs[D].BEL := 0; Docs[D].BEC := 0;
  Docs[D].BHidden := True;
  Docs[D].Modified := False;
  If Docs[D].UA = 0 Then
  Begin
    Docs[D].UCap := 64;
    Docs[D].UA := MemAlloc(Docs[D].UCap * SizeOf(TUndo));
  End;
  Docs[D].UN := 0; Docs[D].UPos := 0; Docs[D].SaveUPos := 0;
  Docs[D].ErrLine := -1;
  For K := 0 To 9 Do Docs[D].Marks[K] := -1;
  Docs[D].LastPosL := 0; Docs[D].LastPosC := 0;
  Docs[D].SelActive := False;
End;

Procedure DocFree(D : LongInt);
Begin
  UndoClear(D);
  TxClear(Docs[D].T);
  Docs[D].Used := False;
End;

Function DocTitle(D : LongInt) : String;
Begin
  If D = 0 Then DocTitle := Acc('Presse-papiers')
  Else If Docs[D].FileName = '' Then DocTitle := Docs[D].NoName
  Else DocTitle := Docs[D].FileName;
End;

{ ajustement d'une position apres insertion (L,C)-(EL,EC) }
Procedure AdjIns(Var PL, PC : LongInt; L, C, EL, EC : LongInt);
Begin
  If PosLess(PL, PC, L, C) Then Exit;
  If PL = L Then PC := PC - C + EC;
  PL := PL + (EL - L);
End;

{ ajustement d'une position apres suppression (L1,C1)-(L2,C2) }
Procedure AdjDel(Var PL, PC : LongInt; L1, C1, L2, C2 : LongInt);
Begin
  If PosLess(PL, PC, L1, C1) Then Exit;
  If PosLess(PL, PC, L2, C2) Then
  Begin
    PL := L1; PC := C1;
    Exit;
  End;
  If PL = L2 Then PC := PC - C2 + C1;
  PL := PL - (L2 - L1);
End;

Procedure AdjustLines(D, AtLine, Delta : LongInt); Forward;
Procedure SynDirty(D, L : LongInt); Register; Forward;

Procedure AdjAllIns(D, L, C, EL, EC : LongInt);
Var K, ML, MC : LongInt;
Begin
  AdjIns(Docs[D].BBL, Docs[D].BBC, L, C, EL, EC);
  AdjIns(Docs[D].BEL, Docs[D].BEC, L, C, EL, EC);
  For K := 0 To 9 Do
    If Docs[D].Marks[K] >= 0 Then
    Begin
      ML := Docs[D].Marks[K] Shr 16; MC := Docs[D].Marks[K] And $FFFF;
      AdjIns(ML, MC, L, C, EL, EC);
      Docs[D].Marks[K] := (ML Shl 16) Or (MC And $FFFF);
    End;
  If EL > L Then AdjustLines(D, L + 1, EL - L);
End;

Procedure AdjAllDel(D, L1, C1, L2, C2 : LongInt);
Var K, ML, MC : LongInt;
Begin
  AdjDel(Docs[D].BBL, Docs[D].BBC, L1, C1, L2, C2);
  AdjDel(Docs[D].BEL, Docs[D].BEC, L1, C1, L2, C2);
  For K := 0 To 9 Do
    If Docs[D].Marks[K] >= 0 Then
    Begin
      ML := Docs[D].Marks[K] Shr 16; MC := Docs[D].Marks[K] And $FFFF;
      AdjDel(ML, MC, L1, C1, L2, C2);
      Docs[D].Marks[K] := (ML Shl 16) Or (MC And $FFFF);
    End;
  If L2 > L1 Then AdjustLines(D, L1 + 1, -(L2 - L1));
End;

{ fin du texte T insere en (L, C) }
Procedure TextEnd(Var T : TText; L, C : LongInt; Var EL, EC : LongInt);
Begin
  If T.N <= 1 Then
  Begin
    EL := L; EC := C + TxLen(T, 0);
  End
  Else
  Begin
    EL := L + T.N - 1; EC := TxLen(T, T.N - 1);
  End;
End;

{ insertion sans annulation ; faux si une ligne depasserait 255 caracteres }
Function InsRaw(D, L, C : LongInt; Var T : TText) : Boolean;
Var S, Head, Tail : String; K, EL, EC : LongInt;
Begin
  InsRaw := False;
  If T.N = 0 Then
  Begin
    InsRaw := True;
    Exit;
  End;
  S := DLine(D, L);
  If C > Length(S) Then C := Length(S);
  Head := Copy(S, 1, C); Tail := Copy(S, C + 1, 255);
  If T.N = 1 Then
  Begin
    If Length(Head) + TxLen(T, 0) + Length(Tail) > MaxLineLen Then Exit;
    TxSet(Docs[D].T, L, Head + TxGet(T, 0) + Tail);
  End
  Else
  Begin
    If (Length(Head) + TxLen(T, 0) > MaxLineLen) Or (TxLen(T, T.N - 1) + Length(Tail) > MaxLineLen) Then Exit;
    TxSet(Docs[D].T, L, Head + TxGet(T, 0));
    TxNeed(Docs[D].T, Docs[D].T.N + T.N);
    { les T.N - 1 lignes suivantes : une place ouverte d'un coup }
    TxInsGap(Docs[D].T, L + 1, T.N - 1);
    For K := 1 To T.N - 2 Do WrL(Docs[D].T.A + (L + K) * 4, LineNewP(PStr(RdL(T.A + K * 4))));
    WrL(Docs[D].T.A + (L + T.N - 1) * 4, LineNew(TxGet(T, T.N - 1) + Tail));
  End;
  TextEnd(T, L, C, EL, EC);
  SynDirty(D, L);
  Inc(DocEdits[D]);
  AdjAllIns(D, L, C, EL, EC);
  Docs[D].Modified := True;
  InsRaw := True;
End;

{ texte de (L1,C1) a (L2,C2) (fin exclue) }
Procedure GetRange(D, L1, C1, L2, C2 : LongInt; Var T : TText);
Var K : LongInt; S : String;
Begin
  TxClear(T);
  If L1 = L2 Then
  Begin
    S := DLine(D, L1);
    TxAdd(T, Copy(S, C1 + 1, C2 - C1));
    Exit;
  End;
  S := DLine(D, L1);
  TxAdd(T, Copy(S, C1 + 1, 255));
  For K := L1 + 1 To L2 - 1 Do TxAddP(T, DLineP(D, K));
  S := DLine(D, L2);
  TxAdd(T, Copy(S, 1, C2));
End;

{ suppression sans annulation ; faux si la ligne jointe serait trop longue }
Function DelRaw(D, L1, C1, L2, C2 : LongInt) : Boolean;
Var S, S2 : String; K : LongInt;
Begin
  DelRaw := False;
  If L1 = L2 Then
  Begin
    S := DLine(D, L1);
    If C1 < Length(S) Then Delete(S, C1 + 1, C2 - C1);
    TxSet(Docs[D].T, L1, S);
  End
  Else
  Begin
    S := Copy(DLine(D, L1), 1, C1);
    S2 := Copy(DLine(D, L2), C2 + 1, 255);
    If Length(S) + Length(S2) > MaxLineLen Then Exit;
    TxSet(Docs[D].T, L1, S + S2);
    TxDelRange(Docs[D].T, L1 + 1, L2);
  End;
  SynDirty(D, L1);
  Inc(DocEdits[D]);
  AdjAllDel(D, L1, C1, L2, C2);
  Docs[D].Modified := True;
  DelRaw := True;
End;

Procedure UndoNeed(D : LongInt);
Var NA, NC : LongInt;
Begin
  If Docs[D].UN < Docs[D].UCap Then Exit;
  NC := Docs[D].UCap * 2;
  NA := MemAlloc(NC * SizeOf(TUndo));
  Move(PByte(Docs[D].UA)^, PByte(NA)^, Docs[D].UN * SizeOf(TUndo));
  MemFree(Docs[D].UA, Docs[D].UCap * SizeOf(TUndo));
  Docs[D].UA := NA; Docs[D].UCap := NC;
End;

{ enregistrer une operation (le texte T est copie) }
Procedure UndoAdd(D, Op, L, C : LongInt; Var T : TText; Typing : Boolean);
Var U : PUndo; I : LongInt; S : String;
Begin
  { les operations retablissables sont perdues }
  For I := Docs[D].UPos To Docs[D].UN - 1 Do UndoFreeRec(D, I);
  Docs[D].UN := Docs[D].UPos;
  If Docs[D].SaveUPos > Docs[D].UN Then Docs[D].SaveUPos := -1;
  { frappe : ajoutee a l'operation precedente }
  If Typing And OptGroupUndo And (Docs[D].UN > 0) And (T.N = 1) Then
  Begin
    U := UndoAt(D, Docs[D].UN - 1);
    If (U^.Op = 1) And U^.Typing And (U^.T.N = 1) And (U^.L = L) And (U^.C + TxLen(U^.T, 0) = C) And
       (Docs[D].SaveUPos <> Docs[D].UN) Then
    Begin
      S := TxGet(U^.T, 0) + TxGet(T, 0);
      If Length(S) < 200 Then
      Begin
        TxSet(U^.T, 0, S);
        Exit;
      End;
    End;
  End;
  If Docs[D].UN >= MaxUndo Then
  Begin
    UndoFreeRec(D, 0);
    Move(PByte(Docs[D].UA + SizeOf(TUndo))^, PByte(Docs[D].UA)^, (Docs[D].UN - 1) * SizeOf(TUndo));
    Dec(Docs[D].UN);
    If Docs[D].SaveUPos > 0 Then Dec(Docs[D].SaveUPos) Else Docs[D].SaveUPos := -1;
  End;
  UndoNeed(D);
  U := UndoAt(D, Docs[D].UN);
  U^.Op := Op; U^.L := L; U^.C := C;
  TxInit(U^.T);
  TxCopy(T, U^.T);
  U^.CurL := Docs[D].CL; U^.CurC := Docs[D].CC;
  U^.Group := UndoGroup;
  U^.Typing := Typing;
  Inc(Docs[D].UN);
  Docs[D].UPos := Docs[D].UN;
End;

{ insertion enregistree (complete la ligne par des espaces si le
  curseur est au-dela de sa fin) }
Function InsText(D, L, C : LongInt; Var T : TText; Typing : Boolean) : Boolean;
Var Pad : TText; N : LongInt;
Begin
  InsText := False;
  N := DLen(D, L);
  If C > N Then
  Begin
    TxInit(Pad);
    TxAdd(Pad, Spaces(C - N));
    If Not InsRaw(D, L, N, Pad) Then
    Begin
      TxClear(Pad);
      Exit;
    End;
    UndoAdd(D, 1, L, N, Pad, Typing);
    TxClear(Pad);
  End;
  If Not InsRaw(D, L, C, T) Then Exit;
  UndoAdd(D, 1, L, C, T, Typing);
  InsText := True;
End;

Function InsStr(D, L, C : LongInt; S : String; Typing : Boolean) : Boolean;
Var T : TText;
Begin
  TxInit(T);
  TxAdd(T, S);
  InsStr := InsText(D, L, C, T, Typing);
  TxClear(T);
End;

{ coupure de ligne en (L, C) }
Function InsBreak(D, L, C : LongInt) : Boolean;
Var T : TText;
Begin
  TxInit(T);
  TxAdd(T, ''); TxAdd(T, '');
  If C > DLen(D, L) Then C := DLen(D, L);
  InsBreak := InsText(D, L, C, T, False);
  TxClear(T);
End;

Function DelText(D, L1, C1, L2, C2 : LongInt) : Boolean;
Var T : TText;
Begin
  DelText := False;
  If C1 > DLen(D, L1) Then C1 := DLen(D, L1);
  If C2 > DLen(D, L2) Then C2 := DLen(D, L2);
  If Not PosLess(L1, C1, L2, C2) Then
  Begin
    DelText := True;
    Exit;
  End;
  TxInit(T);
  GetRange(D, L1, C1, L2, C2, T);
  If DelRaw(D, L1, C1, L2, C2) Then
  Begin
    UndoAdd(D, 2, L1, C1, T, False);
    DelText := True;
  End;
  TxClear(T);
End;

Procedure UpdModified(D : LongInt);
Begin
  Docs[D].Modified := Docs[D].UPos <> Docs[D].SaveUPos;
End;

Function DoUndo(D : LongInt) : Boolean;
Var U : PUndo; G, EL, EC : LongInt;
Begin
  DoUndo := False;
  If Docs[D].UPos = 0 Then Exit;
  G := UndoAt(D, Docs[D].UPos - 1)^.Group;
  While (Docs[D].UPos > 0) And (UndoAt(D, Docs[D].UPos - 1)^.Group = G) Do
  Begin
    U := UndoAt(D, Docs[D].UPos - 1);
    If U^.Op = 1 Then
    Begin
      TextEnd(U^.T, U^.L, U^.C, EL, EC);
      If DelRaw(D, U^.L, U^.C, EL, EC) Then ;
    End
    Else If InsRaw(D, U^.L, U^.C, U^.T) Then ;
    Docs[D].CL := U^.CurL; Docs[D].CC := U^.CurC;
    Dec(Docs[D].UPos);
  End;
  UpdModified(D);
  DoUndo := True;
End;

Function DoRedo(D : LongInt) : Boolean;
Var U : PUndo; G, EL, EC : LongInt;
Begin
  DoRedo := False;
  If Docs[D].UPos >= Docs[D].UN Then Exit;
  G := UndoAt(D, Docs[D].UPos)^.Group;
  While (Docs[D].UPos < Docs[D].UN) And (UndoAt(D, Docs[D].UPos)^.Group = G) Do
  Begin
    U := UndoAt(D, Docs[D].UPos);
    TextEnd(U^.T, U^.L, U^.C, EL, EC);
    If U^.Op = 1 Then
    Begin
      If InsRaw(D, U^.L, U^.C, U^.T) Then ;
      Docs[D].CL := EL; Docs[D].CC := EC;
    End
    Else
    Begin
      If DelRaw(D, U^.L, U^.C, EL, EC) Then ;
      Docs[D].CL := U^.L; Docs[D].CC := U^.C;
    End;
    Inc(Docs[D].UPos);
  End;
  UpdModified(D);
  DoRedo := True;
End;

{ bloc visible et non vide ? }
Function HasBlock(D : LongInt) : Boolean; Register;
Begin
  HasBlock := (Not Docs[D].BHidden) And PosLess(Docs[D].BBL, Docs[D].BBC, Docs[D].BEL, Docs[D].BEC);
End;

Function InBlock(D, L, C : LongInt) : Boolean; Register;
Begin
  InBlock := HasBlock(D) And Not PosLess(L, C, Docs[D].BBL, Docs[D].BBC) And PosLess(L, C, Docs[D].BEL, Docs[D].BEC);
End;

Procedure SetBlock(D, L1, C1, L2, C2 : LongInt);
Var T : LongInt;
Begin
  If PosLess(L2, C2, L1, C1) Then
  Begin
    T := L1; L1 := L2; L2 := T;
    T := C1; C1 := C2; C2 := T;
  End;
  Docs[D].BBL := L1; Docs[D].BBC := C1; Docs[D].BEL := L2; Docs[D].BEC := C2;
  Docs[D].BHidden := False;
End;

{ chargement d'un fichier texte (tabulations gardees ; lignes de plus de
  255 caracteres coupees) ; rend le nombre de lignes coupees, -1 en cas
  d'erreur }
Function LoadText(N : String; Var T : TText) : LongInt;
Var F : File; Buf : Array[0..8191] Of Byte; Got, K, Cut, R, SL, B : LongInt; S : String; LastCR : Boolean;
Begin
  LoadText := -1;
  Assign(F, N);
  FileMode := 0;
  {$I-} Reset(F, 1); {$I+}
  R := IOResult;
  FileMode := 2;
  If R <> 0 Then Exit;
  TxClear(T);
  { la ligne en cours est formee dans S, sa longueur dans SL (S[0] est
    mis a jour seulement quand la ligne est ajoutee : pas de
    concatenation caractere par caractere, demande 351) }
  SL := 0; Cut := 0; LastCR := False;
  Repeat
    Got := 0;
    {$I-} BlockRead(F, Buf, SizeOf(Buf), Got); {$I+}
    If IOResult <> 0 Then Got := 0;
    For K := 0 To Got - 1 Do
    Begin
      B := Buf[K];
      If B > 26 Then
      Begin
        LastCR := False;
        If SL >= MaxLineLen Then
        Begin
          S[0] := Chr(SL);
          TxAddP(T, @S);
          SL := 0;
          Inc(Cut);
        End;
        { comme S := S + Chr(...) d'OS2PC (_TPRT_PCONCAT) : une chaine
          s'arrete a 254 caracteres, les suivants sont perdus }
        If SL < 254 Then
        Begin
          Inc(SL);
          S[SL] := Chr(B);
        End;
      End
      Else If B = 13 Then
      Begin
        S[0] := Chr(SL);
        TxAddP(T, @S);
        SL := 0;
        LastCR := True;
      End
      Else If B = 10 Then
      Begin
        If Not LastCR Then
        Begin
          S[0] := Chr(SL);
          TxAddP(T, @S);
          SL := 0;
        End;
        LastCR := False;
      End
      Else If B = 26 Then LastCR := False
      Else
      Begin
        LastCR := False;
        If SL >= MaxLineLen Then
        Begin
          S[0] := Chr(SL);
          TxAddP(T, @S);
          SL := 0;
          Inc(Cut);
        End;
        If SL < 254 Then
        Begin
          Inc(SL);
          S[SL] := Chr(B);
        End;
      End;
    End;
  Until Got < SizeOf(Buf);
  Close(F);
  { derniere ligne (vide si le fichier finit par une fin de ligne :
    l'enregistrement la remet) }
  S[0] := Chr(SL);
  TxAddP(T, @S);
  LoadText := Cut;
End;

{ enregistrement (CR LF) ; faux en cas d'erreur }
Function SaveText(N : String; Var T : TText) : Boolean;
Var F : File; Buf : Array[0..8191] Of Byte; P, K, I, R : LongInt; Q : PStr;
Begin
  SaveText := False;
  Assign(F, N);
  {$I-} Rewrite(F, 1); {$I+}
  If IOResult <> 0 Then Exit;
  P := 0;
  For I := 0 To T.N - 1 Do
  Begin
    { ligne lue en place, copiee d'un bloc dans le tampon }
    Q := PStr(RdL(T.A + I * 4));
    K := Length(Q^);
    If P + K + 2 > SizeOf(Buf) Then
    Begin
      {$I-} BlockWrite(F, Buf, P); {$I+}
      If IOResult <> 0 Then
      Begin
        Close(F);
        Exit;
      End;
      P := 0;
    End;
    If K > 0 Then Move(Q^[1], Buf[P], K);
    P := P + K;
    If I < T.N - 1 Then
    Begin
      Buf[P] := 13; Buf[P + 1] := 10;
      P := P + 2;
    End;
  End;
  {$I-} BlockWrite(F, Buf, P); {$I+}
  R := IOResult;
  Close(F);
  If IOResult <> 0 Then R := 1;
  SaveText := R = 0;
End;

{ ==================================================================== }
{ Partie 7 - Fenetres du bureau                                        }
{ ==================================================================== }

Function DeskTop : LongInt;
Begin
  DeskTop := 1;
End;

Function DeskBot : LongInt;
Begin
  DeskBot := ScrH - 2;
End;

Function ActiveWin : LongInt;
Begin
  If NZ = 0 Then ActiveWin := -1 Else ActiveWin := ZOrd[NZ - 1];
End;

{ document de la fenetre active (fenetre d'edition), -1 sinon }
Function ActiveDoc : LongInt;
Var W : LongInt;
Begin
  ActiveDoc := -1;
  W := ActiveWin;
  If W < 0 Then Exit;
  If Wins[W].Kind = wkEdit Then ActiveDoc := Wins[W].Doc;
End;

{ fenetre d'edition au premier plan la plus haute (hors presse-papiers) }
Function TopEditWin : LongInt;
Var K : LongInt;
Begin
  TopEditWin := -1;
  For K := NZ - 1 DownTo 0 Do
    If (Wins[ZOrd[K]].Kind = wkEdit) And (Wins[ZOrd[K]].Doc <> 0) Then
    Begin
      TopEditWin := ZOrd[K];
      Exit;
    End;
End;

Function WinOfDoc(D : LongInt) : LongInt;
Var K : LongInt;
Begin
  WinOfDoc := -1;
  For K := 0 To MaxWin - 1 Do
    If Wins[K].Used And (Wins[K].Kind = wkEdit) And (Wins[K].Doc = D) Then
    Begin
      WinOfDoc := K;
      Exit;
    End;
End;

Function WinOfKind(Kd : LongInt) : LongInt;
Var K : LongInt;
Begin
  WinOfKind := -1;
  For K := 0 To MaxWin - 1 Do
    If Wins[K].Used And (Wins[K].Kind = Kd) Then
    Begin
      WinOfKind := K;
      Exit;
    End;
End;

Procedure ActivateWin(W : LongInt);
Var K, P : LongInt;
Begin
  If (W < 0) Or Not Wins[W].Used Then Exit;
  P := -1;
  For K := 0 To NZ - 1 Do If ZOrd[K] = W Then P := K;
  If P < 0 Then Exit;
  For K := P To NZ - 2 Do ZOrd[K] := ZOrd[K + 1];
  ZOrd[NZ - 1] := W;
End;

Function FreeNum : LongInt;
Var N, K : LongInt; Taken : Boolean;
Begin
  N := 1;
  Repeat
    Taken := False;
    For K := 0 To MaxWin - 1 Do
      If Wins[K].Used And (Wins[K].Num = N) Then Taken := True;
    If Not Taken Then
    Begin
      FreeNum := N;
      Exit;
    End;
    Inc(N);
  Until N > 99;
  FreeNum := 0;
End;

Function NewWin(Kind, D, X1, Y1, X2, Y2 : LongInt) : LongInt;
Var W : LongInt;
Begin
  NewWin := -1;
  W := 0;
  While (W < MaxWin) And Wins[W].Used Do Inc(W);
  If W >= MaxWin Then Exit;
  Wins[W].Used := True;
  Wins[W].Kind := Kind;
  Wins[W].Num := FreeNum;
  Wins[W].X1 := X1; Wins[W].Y1 := Y1; Wins[W].X2 := X2; Wins[W].Y2 := Y2;
  Wins[W].Zoomed := False;
  Wins[W].Doc := D;
  Wins[W].TopL := 0; Wins[W].LeftC := 0; Wins[W].Sel := 0;
  ZOrd[NZ] := W;
  Inc(NZ);
  NewWin := W;
End;

Procedure CloseWinRaw(W : LongInt);
Var K, P : LongInt;
Begin
  If (W < 0) Or Not Wins[W].Used Then Exit;
  P := -1;
  For K := 0 To NZ - 1 Do If ZOrd[K] = W Then P := K;
  If P >= 0 Then
  Begin
    For K := P To NZ - 2 Do ZOrd[K] := ZOrd[K + 1];
    Dec(NZ);
  End;
  Wins[W].Used := False;
  If W = HelpWin Then HelpWin := -1;
End;

Procedure ZoomWin(W : LongInt);
Begin
  If W < 0 Then Exit;
  If Wins[W].Zoomed Then
  Begin
    Wins[W].X1 := Wins[W].SX1; Wins[W].Y1 := Wins[W].SY1;
    Wins[W].X2 := Wins[W].SX2; Wins[W].Y2 := Wins[W].SY2;
    Wins[W].Zoomed := False;
  End
  Else
  Begin
    Wins[W].SX1 := Wins[W].X1; Wins[W].SY1 := Wins[W].Y1;
    Wins[W].SX2 := Wins[W].X2; Wins[W].SY2 := Wins[W].Y2;
    Wins[W].X1 := 0; Wins[W].Y1 := DeskTop; Wins[W].X2 := ScrW - 1; Wins[W].Y2 := DeskBot;
    Wins[W].Zoomed := True;
  End;
End;

{ fenetres que l'on peut disposer (Mosaique, Cascade) : toutes sauf l'aide }
Procedure TileWins;
Var L : Array[0..MaxWin - 1] Of LongInt; N, K, Cols, Rows, R, C, X1, Y1, X2, Y2, H, W, Wd, Ht : LongInt;
Begin
  N := 0;
  For K := 0 To NZ - 1 Do
    If Wins[ZOrd[K]].Kind <> wkHelp Then
    Begin
      L[N] := ZOrd[K];
      Inc(N);
    End;
  If N = 0 Then Exit;
  Cols := 1;
  While Cols * Cols < N Do Inc(Cols);
  Rows := (N + Cols - 1) Div Cols;
  { plus de colonnes que de lignes : comme TP7, en hauteur d'abord }
  If Cols > Rows Then
  Begin
    K := Cols; Cols := Rows; Rows := K;
  End;
  Wd := ScrW; Ht := DeskBot - DeskTop + 1;
  For K := 0 To N - 1 Do
  Begin
    C := K Div Rows; R := K Mod Rows;
    H := Rows;
    If C = Cols - 1 Then H := N - C * Rows;
    If H < 1 Then H := 1;
    X1 := (C * Wd) Div Cols; X2 := ((C + 1) * Wd) Div Cols - 1;
    Y1 := DeskTop + (R * Ht) Div H; Y2 := DeskTop + ((R + 1) * Ht) Div H - 1;
    If R >= H Then Continue;
    W := L[K];
    Wins[W].X1 := X1; Wins[W].Y1 := Y1; Wins[W].X2 := X2; Wins[W].Y2 := Y2;
    Wins[W].Zoomed := False;
  End;
End;

Procedure CascadeWins;
Var K, W, N, I : LongInt;
Begin
  N := 0;
  For K := 0 To NZ - 1 Do If Wins[ZOrd[K]].Kind <> wkHelp Then Inc(N);
  I := 0;
  For K := 0 To NZ - 1 Do
  Begin
    W := ZOrd[K];
    If Wins[W].Kind = wkHelp Then Continue;
    Wins[W].X1 := MinI(I, 40); Wins[W].Y1 := DeskTop + MinI(I, DeskBot - DeskTop - 6);
    Wins[W].X2 := ScrW - 1; Wins[W].Y2 := DeskBot;
    Wins[W].Zoomed := False;
    Inc(I);
  End;
End;

{ ==================================================================== }
{ Partie 8 - Dessin de l'editeur (coloration syntaxique)               }
{ ==================================================================== }

Const
  NRes = 52;
  ResWords : Array[1..NRes] Of String[14] = (
    'AND', 'ASM', 'ARRAY', 'BEGIN', 'CASE', 'CONST', 'CONSTRUCTOR', 'DESTRUCTOR',
    'DIV', 'DO', 'DOWNTO', 'ELSE', 'END', 'EXPORTS', 'FILE', 'FOR', 'FUNCTION',
    'GOTO', 'IF', 'IMPLEMENTATION', 'IN', 'INHERITED', 'INLINE', 'INTERFACE',
    'LABEL', 'LIBRARY', 'MOD', 'NIL', 'NOT', 'OBJECT', 'OF', 'OR', 'PACKED',
    'PROCEDURE', 'PROGRAM', 'RECORD', 'REPEAT', 'SET', 'SHL', 'SHR', 'STRING',
    'THEN', 'TO', 'TYPE', 'UNIT', 'UNTIL', 'USES', 'VAR', 'WHILE', 'WITH', 'XOR',
    'OPERATOR');

Var
  StA, StCap, StValid : Array[0..MaxDoc - 1] Of LongInt;
  LAttr : Array[0..300] Of Byte;

Procedure SynDirty(D, L : LongInt); Register;
Begin
  If L < StValid[D] Then StValid[D] := MaxI(0, L);
End;

{ numero du mot reserve S[J..J+N-1] (sans egard a la casse), 0 si ce
  n'en est pas un : les caracteres sont compares sur place (table ChUp),
  sans former le mot (demande 351) }
Const
  ResASM = 2; ResEND = 13;     { ResWords[2] = 'ASM', ResWords[13] = 'END' }

Var
  { mots reserves par premiere lettre : ResHead[lettre] = premier mot,
    ResLink[K] = mot suivant de meme premiere lettre (0 : fin) }
  ResHead : Array[0..255] Of Byte;
  ResLink : Array[0..NRes] Of Byte;

Procedure InitResWords;
Var K : LongInt; C : Byte;
Begin
  FillChar(ResHead, SizeOf(ResHead), 0);
  For K := NRes DownTo 1 Do
  Begin
    C := Ord(ResWords[K][1]);
    ResLink[K] := ResHead[C];
    ResHead[C] := K;
  End;
End;

Function ResIndex(S : PStr; J, N : LongInt) : LongInt; Register;
Var K, I : LongInt;
Begin
  ResIndex := 0;
  If (N < 2) Or (N > 14) Then Exit;
  K := ResHead[Ord(ChUp[Ord(S^[J])])];
  While K <> 0 Do
  Begin
    If Ord(ResWords[K][0]) = N Then
    Begin
      I := 2;
      While (I <= N) And (ChUp[Ord(S^[J + I - 1])] = ResWords[K][I]) Do Inc(I);
      If I > N Then
      Begin
        ResIndex := K;
        Exit;
      End;
    End;
    K := ResLink[K];
  End;
End;

Function IsReserved(W : String) : Boolean;
Begin
  IsReserved := ResIndex(@W, 1, Length(W)) > 0;
End;

(* coloration d'une ligne : LAttr[1..Length(S)] ; St : etat au debut puis a
   la fin (0 normal, 1 commentaire entre accolades, 2 commentaire entre
   parentheses-etoiles, 4 directive ; bit 8 : bloc asm) *)
{ S : adresse de la ligne (lue en place : un parametre Const String est
  recopie par OS2PC a l'entree de la routine, demande 351) }
Procedure ColorLineP(S : PStr; Var St : LongInt); Register;
Var K, J, N, Cm, AsmF, A, R : LongInt; C : Char;
Begin
  Cm := St And 255; AsmF := St And 256;
  N := Ord(S^[0]);
  K := 1;
  While K <= N Do
  Begin
    C := S^[K];
    If Cm = 1 Then
    Begin
      { commentaire : jusqu'a l'accolade fermante }
      A := Pal[clSynComment];
      While (K <= N) And (S^[K] <> '}') Do
      Begin
        LAttr[K] := A;
        Inc(K);
      End;
      If K <= N Then
      Begin
        LAttr[K] := A;
        Cm := 0;
        Inc(K);
      End;
    End
    Else If Cm = 4 Then
    Begin
      A := Pal[clSynDirective];
      While (K <= N) And (S^[K] <> '}') Do
      Begin
        LAttr[K] := A;
        Inc(K);
      End;
      If K <= N Then
      Begin
        LAttr[K] := A;
        Cm := 0;
        Inc(K);
      End;
    End
    Else If Cm = 2 Then
    Begin
      LAttr[K] := Pal[clSynComment];
      If (C = '*') And (K < N) And (S^[K + 1] = ')') Then
      Begin
        LAttr[K + 1] := Pal[clSynComment];
        Cm := 0;
        Inc(K);
      End;
      Inc(K);
    End
    Else If C = '{' Then
    Begin
      If (K < N) And (S^[K + 1] = '$') Then
      Begin
        Cm := 4;
        LAttr[K] := Pal[clSynDirective];
      End
      Else
      Begin
        Cm := 1;
        LAttr[K] := Pal[clSynComment];
      End;
      Inc(K);
    End
    Else If (C = '(') And (K < N) And (S^[K + 1] = '*') Then
    Begin
      Cm := 2;
      LAttr[K] := Pal[clSynComment]; LAttr[K + 1] := Pal[clSynComment];
      K := K + 2;
    End
    Else If (C = '/') And (K < N) And (S^[K + 1] = '/') Then
    Begin
      A := Pal[clSynComment];
      For J := K To N Do LAttr[J] := A;
      K := N + 1;
    End
    Else If (C = '''') Or (C = '#') And (AsmF = 0) Then
    Begin
      A := Pal[clSynString];
      If C = '#' Then
      Begin
        LAttr[K] := A;
        Inc(K);
        If (K <= N) And (S^[K] = '$') Then
        Begin
          LAttr[K] := A;
          Inc(K);
        End;
        While (K <= N) And ChId[Ord(S^[K])] Do
        Begin
          LAttr[K] := A;
          Inc(K);
        End;
      End
      Else
      Begin
        LAttr[K] := A;
        Inc(K);
        While (K <= N) And (S^[K] <> '''') Do
        Begin
          LAttr[K] := A;
          Inc(K);
        End;
        If K <= N Then
        Begin
          LAttr[K] := A;
          Inc(K);
        End;
      End;
    End
    Else If ChIdSt[Ord(C)] Then
    Begin
      { identificateur : mot reserve cherche sur place (ResIndex) }
      J := K;
      While (K <= N) And ChId[Ord(S^[K])] Do Inc(K);
      R := ResIndex(S, J, K - J);
      If R > 0 Then
      Begin
        A := Pal[clSynReserved];
        If R = ResASM Then AsmF := 256
        Else If (R = ResEND) And (AsmF <> 0) Then AsmF := 0;
      End
      Else If AsmF <> 0 Then A := Pal[clSynAsm]
      Else A := Pal[clSynIdent];
      While J < K Do
      Begin
        LAttr[J] := A;
        Inc(J);
      End;
    End
    Else If ((C >= '0') And (C <= '9')) Or ((C = '$') And (AsmF = 0)) Then
    Begin
      A := Pal[clSynNumber];
      LAttr[K] := A;
      Inc(K);
      While (K <= N) And (ChId[Ord(S^[K])] Or (S^[K] = '.')) Do
      Begin
        If (S^[K] = '.') And (K < N) And (S^[K + 1] = '.') Then Break;
        LAttr[K] := A;
        Inc(K);
      End;
    End
    Else
    Begin
      If C = ' ' Then LAttr[K] := Pal[clEdText]
      Else If AsmF <> 0 Then LAttr[K] := Pal[clSynAsm]
      Else LAttr[K] := Pal[clSynSymbol];
      Inc(K);
    End;
  End;
  St := Cm Or AsmF;
End;

Procedure ColorLine(Const S : String; Var St : LongInt);
Begin
  ColorLineP(@S, St);
End;

{ etat de coloration au debut de la ligne L (cache par document) }
Function SynStateAt(D, L : LongInt) : LongInt;
Var I, St, NC, NA : LongInt;
Begin
  If L <= 0 Then
  Begin
    SynStateAt := 0;
    Exit;
  End;
  If L + 1 > StCap[D] Then
  Begin
    NC := MaxI(1024, StCap[D] * 2);
    While NC < L + 1 Do NC := NC * 2;
    NA := MemAlloc(NC * 2);
    If StA[D] <> 0 Then
    Begin
      Move(PByte(StA[D])^, PByte(NA)^, StCap[D] * 2);
      MemFree(StA[D], StCap[D] * 2);
    End;
    StA[D] := NA; StCap[D] := NC;
  End;
  If StValid[D] < 1 Then
  Begin
    WrB(StA[D], 0); WrB(StA[D] + 1, 0);
    StValid[D] := 1;
  End;
  I := StValid[D];
  While I <= L Do
  Begin
    St := RdB(StA[D] + (I - 1) * 2) Or (RdB(StA[D] + (I - 1) * 2 + 1) Shl 8);
    { la ligne est lue en place (sans copie) ; au-dela du texte : '' }
    ColorLineP(DLineP(D, I - 1), St);
    WrB(StA[D] + I * 2, St And 255); WrB(StA[D] + I * 2 + 1, St Shr 8);
    Inc(I);
  End;
  If I > StValid[D] Then StValid[D] := I;
  SynStateAt := RdB(StA[D] + L * 2) Or (RdB(StA[D] + L * 2 + 1) Shl 8);
End;

{ HiExtOk est appele a chaque dessin d'une fenetre d'edition : la
  reponse pour le dernier nom et la derniere liste d'extensions est
  gardee (demande 351) }
Var
  HiCacheName, HiCacheExt : String;
  HiCacheOk, HiCacheRes : Boolean;

Function HiExtOk0(D : LongInt) : Boolean;
Var E, M, P : String;
Begin
  HiExtOk0 := True;
  If Docs[D].FileName = '' Then Exit;
  E := ExtOf(Docs[D].FileName);
  M := UpStr(OptHiExt) + ';';
  While M <> '' Do
  Begin
    P := Copy(M, 1, Pos(';', M) - 1);
    Delete(M, 1, Pos(';', M));
    P := Trim(P);
    If P <> '' Then
      If WildMatch(P, NameOf(Docs[D].FileName)) Then Exit;
  End;
  HiExtOk0 := False;
End;

Function HiExtOk(D : LongInt) : Boolean;
Begin
  If Not (HiCacheOk And (HiCacheName = Docs[D].FileName) And (HiCacheExt = OptHiExt)) Then
  Begin
    HiCacheRes := HiExtOk0(D);
    HiCacheName := Docs[D].FileName;
    HiCacheExt := OptHiExt;
    HiCacheOk := True;
  End;
  HiExtOk := HiCacheRes;
End;

Function IsBreakLine(D, L : LongInt) : Boolean; Register;
Var K : LongInt;
Begin
  IsBreakLine := False;
  If Docs[D].FileName = '' Then Exit;
  For K := 0 To NBrk - 1 Do
    If (BrkLine[K] = L + 1) And (BrkFile[K] = Docs[D].FileName) Then
    Begin
      IsBreakLine := True;
      Exit;
    End;
End;

Procedure AdjustLines(D, AtLine, Delta : LongInt);
Var K : LongInt;
Begin
  If Docs[D].ErrLine >= AtLine Then Docs[D].ErrLine := MaxI(AtLine - 1, Docs[D].ErrLine + Delta);
  If Docs[D].FileName = '' Then Exit;
  For K := 0 To NBrk - 1 Do
    If (BrkFile[K] = Docs[D].FileName) And (BrkLine[K] - 1 >= AtLine) Then
      BrkLine[K] := MaxI(AtLine, BrkLine[K] + Delta);
End;

{ ascenseur vertical (colonne X, lignes Y1 a Y2) }
Procedure VScroll(X, Y1, Y2, Pos, Total, At : LongInt);
Var Y, T : LongInt;
Begin
  If Y2 - Y1 < 2 Then Exit;
  PutC(X, Y1, #30, At);
  PutC(X, Y2, #31, At);
  FillR(X, Y1 + 1, X, Y2 - 1, #177, At);
  If Total <= 1 Then T := 0 Else T := (Pos * (Y2 - Y1 - 2)) Div (Total - 1);
  If T > Y2 - Y1 - 2 Then T := Y2 - Y1 - 2;
  If T < 0 Then T := 0;
  PutC(X, Y1 + 1 + T, #254, At);
End;

Procedure HScroll(X1, X2, Y, Pos, Total, At : LongInt);
Var X, T : LongInt;
Begin
  If X2 - X1 < 2 Then Exit;
  PutC(X1, Y, #17, At);
  PutC(X2, Y, #16, At);
  FillR(X1 + 1, Y, X2 - 1, Y, #177, At);
  If Total <= 1 Then T := 0 Else T := (Pos * (X2 - X1 - 2)) Div (Total - 1);
  If T > X2 - X1 - 2 Then T := X2 - X1 - 2;
  If T < 0 Then T := 0;
  PutC(X1 + 1 + T, Y, #254, At);
End;

{ cadre de fenetre avec cases, titre et numero }
Procedure WinFrame(W : LongInt; Act : Boolean; FA, FAA, IconA : LongInt; T : String);
Var X1, Y1, X2, Y2, A : LongInt; NS : String;
Begin
  X1 := Wins[W].X1; Y1 := Wins[W].Y1; X2 := Wins[W].X2; Y2 := Wins[W].Y2;
  If Act Then A := FAA Else A := FA;
  Frame(X1, Y1, X2, Y2, A, Act);
  { titre : chemin raccourci par la gauche s'il est trop long }
  If Length(T) > X2 - X1 - 14 Then T := '..' + Copy(T, Length(T) - (X2 - X1 - 16) + 1, 255);
  FrameTitle(X1, X2, Y1, T, A);
  If Wins[W].Num > 0 Then
  Begin
    NS := IStr(Wins[W].Num);
    If Act Then PutS(X2 - 5 - Length(NS), Y1, NS, A)
    Else PutS(X2 - 1 - Length(NS), Y1, NS, A);
  End;
  If Act Then
  Begin
    PutC(X1 + 2, Y1, '[', A); PutC(X1 + 3, Y1, #254, IconA); PutC(X1 + 4, Y1, ']', A);
    PutC(X2 - 4, Y1, '[', A);
    If Wins[W].Zoomed Then PutC(X2 - 3, Y1, #18, IconA) Else PutC(X2 - 3, Y1, #24, IconA);
    PutC(X2 - 2, Y1, ']', A);
  End;
End;

{ texte de la fenetre d'edition W (document D) : routine a part, sans
  chaine, pour que ses variables restent dans les registres (demande
  351) ; meme dessin que l'ancienne boucle de DrawEditWin, cellule par
  cellule }
Procedure DrawEditText(W, D : LongInt; Syn, Blk : Boolean);
Var X1, Y1, X2, L, Y, X, K, St, Col, A, BL1, BC1, BL2, BC2, Lines : LongInt;
    NL, N, I, C, SY, XA, XB, B0, B1, LineOv, TxtA, BlkA, LeftC : LongInt;
    P : PStr;
Begin
  X1 := Wins[W].X1; Y1 := Wins[W].Y1; X2 := Wins[W].X2;
  Lines := Wins[W].Y2 - Y1 - 1;
  BL1 := Docs[D].BBL; BC1 := Docs[D].BBC; BL2 := Docs[D].BEL; BC2 := Docs[D].BEC;
  If Syn Then St := SynStateAt(D, Docs[D].TopL) Else St := 0;
  NL := DN(D);
  TxtA := Pal[clEdText];
  BlkA := Pal[clEdBlock];
  LeftC := Docs[D].LeftC;
  { colonnes de la fenetre visibles a l'ecran (les autres cellules sont
    sautees, comme par PutC) }
  XA := 0; XB := X2 - X1 - 2;
  If X1 + 1 + XA < 0 Then XA := -(X1 + 1);
  If X1 + 1 + XB > ScrW - 1 Then XB := ScrW - 1 - (X1 + 1);
  P := Nil;
  For Y := 0 To Lines - 1 Do
  Begin
    L := Docs[D].TopL + Y;
    N := 0;
    LineOv := -1;
    B0 := 0; B1 := 0;
    If L < NL Then
    Begin
      { la ligne est lue en place (sans copie) }
      P := PStr(RdL(Docs[D].T.A + L * 4));
      N := Ord(P^[0]);
      If Syn Then ColorLineP(P, St)
      Else For K := 1 To N Do LAttr[K] := TxtA;
      { couleur de toute la ligne (erreur, point d'arret) ou colonnes du
        bloc [B0, B1[ : une fois par ligne au lieu de chaque cellule }
      If L = Docs[D].ErrLine Then LineOv := Pal[clEdError]
      Else If IsBreakLine(D, L) Then LineOv := Pal[clEdBreak]
      Else If Blk And (L >= BL1) And (L <= BL2) Then
      Begin
        If L = BL1 Then B0 := BC1;
        If L = BL2 Then B1 := BC2 Else B1 := $7FFFFFFF;
      End;
    End;
    SY := Y1 + 1 + Y;
    If (SY >= 0) And (SY < ScrH) Then
    Begin
      I := SY * ScrW + X1 + 1 + XA;
      Col := LeftC + XA;
      For X := XA To XB Do
      Begin
        If Col < N Then
        Begin
          A := LAttr[Col + 1];
          C := Ord(P^[Col + 1]);
          If C = 9 Then C := 32;
        End
        Else
        Begin
          A := TxtA;
          C := 32;
        End;
        If LineOv >= 0 Then A := LineOv
        Else If (Col >= B0) And (Col < B1) Then A := BlkA;
        Scr[I] := C Or ((A And 255) Shl 8);
        Inc(I); Inc(Col);
      End;
    End;
  End;
End;

Procedure DrawEditWin(W : LongInt; Act : Boolean);
Var X1, Y1, X2, Y2, D, A : LongInt;
    T : String; Syn, Blk : Boolean;
Begin
  X1 := Wins[W].X1; Y1 := Wins[W].Y1; X2 := Wins[W].X2; Y2 := Wins[W].Y2;
  D := Wins[W].Doc;
  WinFrame(W, Act, Pal[clEdFrame], Pal[clEdFrameAct], Pal[clEdIcons], DocTitle(D));
  Syn := OptSyntax And HiExtOk(D) And (D <> 0);
  Blk := HasBlock(D);
  DrawEditText(W, D, Syn, Blk);
  { bas du cadre : modification, ligne:colonne ; ascenseurs }
  If Docs[D].Modified Then PutC(X1 + 2, Y2, '*', Pal[clEdFrameAct])
  Else If Not Act Then PutC(X1 + 2, Y2, #196, Pal[clEdFrame]);
  T := ' ' + IStr(Docs[D].CL + 1) + ':' + IStr(Docs[D].CC + 1) + ' ';
  If Act Then A := Pal[clEdFrameAct] Else A := Pal[clEdFrame];
  If X2 - X1 > 20 Then PutS(X1 + 9 - Length(T) Div 2, Y2, T, A);
  If Act Then
  Begin
    VScroll(X2, Y1 + 1, Y2 - 1, Docs[D].CL, DN(D), Pal[clEdScroll]);
    If X2 - X1 > 24 Then HScroll(X1 + 18, X2 - 2, Y2, Docs[D].LeftC, 256, Pal[clEdScroll]);
    PutC(X2 - 1, Y2, #196, Pal[clEdIcons]); PutC(X2, Y2, #217, Pal[clEdIcons]);
  End;
End;

{ ==================================================================== }
{ Partie 9 - Menus                                                     }
{ ==================================================================== }
{ Barre de 10 menus et sous-menus : elements (libelle avec ~, touche,
  commande, aide de la ligne d'etat, sous-menu, rubrique d'aide). Les
  elements sont grises selon l'etat (CmdEnabled). }

Const
  MaxMI = 200;
  MaxMenu = 16;
  NBar = 11;
  mnSys = 0;                   { menu systeme (barre a trois traits, Alt+Espace) }
  mnSearch = 3;                { Chercher (aussi Alt+S) }
  mnWindow = 9;                { Fenetre (aussi Alt+W) }
  mnEnv = 11;                  { sous-menu Options, Environnement }
  mnLocal = 12;                { menu local de l'editeur (Alt+F10) }
  mnBrLocal = 13;              { menu local du navigateur d'objets }

Var
  MTitle : Array[0..MaxMenu - 1] Of String[24];
  MFirst, MCount, MBarX : Array[0..MaxMenu - 1] Of LongInt;
  MIText : Array[0..MaxMI - 1] Of String[44];
  MIKey : Array[0..MaxMI - 1] Of String[12];
  MICmd : Array[0..MaxMI - 1] Of LongInt;
  MISub : Array[0..MaxMI - 1] Of LongInt;
  MIHint : Array[0..MaxMI - 1] Of String[78];
  MIHelp : Array[0..MaxMI - 1] Of String[20];
  NMI, CurMenu : LongInt;

Procedure MBegin(M : LongInt; T : String);
Begin
  CurMenu := M;
  MTitle[M] := Acc(T);
  MFirst[M] := NMI;
  MCount[M] := 0;
End;

Procedure MAdd(T, K : String; Cmd : LongInt; Hint, HelpId : String);
Begin
  If NMI >= MaxMI Then Exit;
  MIText[NMI] := Acc(T);
  MIKey[NMI] := K;
  MICmd[NMI] := Cmd;
  MISub[NMI] := -1;
  MIHint[NMI] := Acc(Hint);
  MIHelp[NMI] := HelpId;
  Inc(NMI);
  Inc(MCount[CurMenu]);
End;

Procedure MSub(T : String; Sub : LongInt; Hint, HelpId : String);
Begin
  MAdd(T, '', 0, Hint, HelpId);
  MISub[NMI - 1] := Sub;
End;

Procedure MSep;
Begin
  MAdd('-', '', 0, '', '');
End;

Procedure BuildMenus;
Var K, X : LongInt;
Begin
  NMI := 0;
  MBegin(mnSys, #240);
  MAdd('~A~ propos...', '', cmAbout, 'Bor'#130'al Pascal : version et auteur', 'APROPOS');
  MSep;
  MAdd('~R~afra^ichir l''affichage', '', cmRefresh, 'Redessine l''^ecran', 'MENU_SYSTEME');
  MAdd('~E~ffacer le bureau', '', cmClearDesk, 'Ferme toutes les fen^xtres et efface les historiques', 'MENU_SYSTEME');
  MSep;
  MAdd('~G~rep', 'Maj+F2', cmGrep, 'Cherche un motif dans des fichiers (GREP.EXE)', 'CMD_GREP');
  For K := 0 To MaxTool - 1 Do MAdd('', '', cmTool + K, 'Outil configur^e (Options, Outils)', 'CMD_OUTILS');

  MBegin(1, '~F~ichier');
  MAdd('~N~ouveau', '', cmNew, 'Cr^ee un nouveau fichier dans une nouvelle fen^xtre d''^edition', 'CMD_NOUVEAU');
  MAdd('~O~uvrir...', 'F3', cmOpen, 'Choisit un fichier et l''ouvre dans une fen^xtre d''^edition', 'CMD_OUVRIR');
  MAdd('~E~nregistrer', 'F2', cmSave, 'Enregistre le fichier de la fen^xtre d''^edition active', 'CMD_ENREG');
  MAdd('Enregistrer ~s~ous...', '', cmSaveAs, 'Enregistre le fichier actif sous un autre nom ou ailleurs', 'CMD_ENREG');
  MAdd('~T~out enregistrer', '', cmSaveAll, 'Enregistre tous les fichiers modifi^es', 'CMD_ENREG');
  MSep;
  MAdd('T^e~l~^echarger des projets...', '', cmProjDl, 'T^el^echarge des projets externes (MonsterBook, Corail...) dans \SOURCE\', 'CMD_PROJETS');
  MSep;
  MAdd('~C~hanger de r^epertoire...', '', cmChDir, 'Choisit un nouveau r^epertoire courant', 'CMD_CHDIR');
  MAdd('~I~mprimer', '', cmPrint, 'Imprime le fichier actif (ou le bloc marqu^e)', 'CMD_IMPRIMER');
  MAdd('Configuration de l''im~p~rimante...', '', cmPrinterSetup, 'Choisit la destination de l''impression', 'CMD_IMPRIMER');
  MAdd('Invite de comman~d~es OS/2', '', cmDosShell, 'Lance CMD.EXE dans cette session ; tapez EXIT pour revenir', 'CMD_SESSION');
  MAdd('~Q~uitter', 'Alt+X', cmQuit, 'Quitte Bor'#130'al Pascal', 'CMD_QUITTER');
  MAdd('-', '', -1, '', '');
  For K := 0 To MaxRecent - 1 Do MAdd('', '', cmRecent + K, 'Rouvre ce fichier (ferm^e r^ecemment)', 'CMD_OUVRIR');

  MBegin(2, '~'#144'~diter');
  MAdd('~A~nnuler', 'Alt+RetArr', cmUndo, 'Annule la derni^gre modification', 'CMD_ANNULER');
  MAdd('~R~efaire', '', cmRedo, 'R^etablit la derni^gre modification annul^ee', 'CMD_ANNULER');
  MSep;
  MAdd('Co~u~per', 'Maj+Suppr', cmCut, 'Retire le bloc et le place dans le presse-papiers', 'CMD_PRESSE');
  MAdd('~C~opier', 'Ctrl+Inser', cmCopy, 'Copie le bloc dans le presse-papiers', 'CMD_PRESSE');
  MAdd('Co~l~ler', 'Maj+Inser', cmPaste, 'Ins^gre le bloc du presse-papiers ^a la position du curseur', 'CMD_PRESSE');
  MAdd('~E~ffacer', 'Ctrl+Suppr', cmClear, 'Supprime le bloc sans le copier dans le presse-papiers', 'CMD_PRESSE');
  MSep;
  MAdd('Afficher le ~p~resse-papiers', '', cmShowClip, 'Ouvre la fen^xtre du presse-papiers', 'CMD_PRESSE');

  MBegin(mnSearch, 'C~h~ercher');
  MAdd('~C~hercher...', 'Ctrl+Q F', cmFind, 'Cherche un texte', 'CMD_CHERCHER');
  MAdd('~R~emplacer...', 'Ctrl+Q A', cmReplace, 'Cherche un texte et le remplace par un autre', 'CMD_REMPLACER');
  MAdd('Chercher ~e~ncore', 'Ctrl+L', cmSearchAgain, 'R^ep^ete la derni^gre recherche ou le dernier remplacement', 'CMD_CHERCHER');
  MSep;
  MAdd('~A~ller ^a la ligne...', '', cmGotoLine, 'Place le curseur sur une ligne donn^ee par son num^ero', 'CMD_LIGNE');
  MAdd('~D~erni^gre erreur', '', cmLastError, 'Revient ^a la derni^gre erreur du compilateur', 'CMD_ERREUR');
  MAdd('Chercher l''erre~u~r...', '', cmFindError, 'Trouve la proc^edure d''une adresse d''erreur d''ex^ecution', 'CMD_CHERCHERR');
  MAdd('Chercher la ~p~roc^edure...', '', cmFindProc, 'Liste les proc^edures et fonctions du source', 'CMD_PROCEDURE');
  MSep;
  MAdd('~O~bjets', '', cmBrObjects, 'Navigateur : arbre de l''h^eritage des objets et des classes', 'NAV_OBJETS');
  MAdd('U~n~it^es', '', cmBrUnits, 'Navigateur : le programme et ses unit^es', 'NAV_UNITES');
  MAdd('~G~lobaux', '', cmBrGlobals, 'Navigateur : symboles globaux du projet', 'NAV_GLOBAUX');
  MAdd('~S~ymbole...', '', cmBrSymbol, 'Navigateur : d^eclaration, port^ee et r^ef^erences d''un symbole', 'NAV_SYMBOLE');
  MAdd('Navigateur pr^e~c~^edent', '', cmBrPrev, 'Revient au navigateur pr^ec^edent', 'NAVIGATEUR');

  MBegin(4, 'Ex^ecute~r~');
  MAdd('~E~x^ecuter', 'Ctrl+F9', cmRun, 'Compile si n^ecessaire, puis ex^ecute le programme', 'CMD_EXECUTER');
  MAdd('~P~as ^a pas', 'F8', cmStepOver, 'Pas ^a pas dans OS2-Zero Debugger (proc^edures appel^ees en entier)', 'CMD_DEBOGAGE');
  MAdd('~T~racer', 'F7', cmTrace, 'Pas ^a pas dans OS2-Zero Debugger (entre dans les proc^edures)', 'CMD_DEBOGAGE');
  MAdd('~A~ller au curseur', 'F4', cmGotoCursor, 'Ex^ecute jusqu''^a la proc^edure du curseur (OS2-Zero Debugger)', 'CMD_DEBOGAGE');
  MAdd('~R~^einitialiser le programme', 'Ctrl+F2', cmReset, 'Termine la session de d^ebogage', 'CMD_DEBOGAGE');
  MAdd('Param^etre~s~...', '', cmParams, 'Param^etres de la ligne de commande du programme', 'CMD_PARAMETRES');

  MBegin(5, '~C~ompiler');
  MAdd('~C~ompiler', 'Alt+F9', cmCompile, 'Compile le source de la fen^xtre active avec OS2PC', 'CMD_COMPILER');
  MAdd('~M~ake', 'F9', cmMake, 'Compile le fichier principal s''il a chang^e', 'CMD_COMPILER');
  MAdd('~B~uild', '', cmBuild, 'Compile toujours le fichier principal', 'CMD_COMPILER');
  MSep;
  MAdd('~D~estination', '', cmDest, 'Programme ^ecrit sur disque ou en m^emoire (fichier temporaire)', 'CMD_DESTINATION');
  MAdd('C~i~ble...', '', cmTarget, 'Choisit le genre de programme produit par OS2PC', 'CMD_CIBLE');
  MAdd('Fichier ~p~rincipal...', '', cmPrimary, 'Fichier compil^e par Make, Build et Ex^ecuter', 'CMD_PRINCIPAL');
  MAdd('E~f~facer le fichier principal', '', cmClearPrimary, 'Oublie le fichier principal', 'CMD_PRINCIPAL');
  MSep;
  MAdd('~I~nformations...', '', cmInfo, 'R^esultat de la derni^gre compilation et m^emoire', 'CMD_INFO');

  MBegin(6, '~D~^eboguer');
  MAdd('~P~oints d''arr^xt...', '', cmBreakpoints, 'Liste des points d''arr^xt', 'CMD_POINTS');
  MAdd('Pile des ~a~ppels', 'Ctrl+F3', cmCallStack, 'Fen^xtre de la pile des appels', 'CMD_PILE');
  MAdd('~R~egistres', '', cmRegisters, 'Fen^xtre des registres du processeur', 'CMD_PILE');
  MAdd('~E~spions', '', cmWatches, 'Fen^xtre des espions (expressions ^evalu^ees)', 'CMD_ESPIONS');
  MAdd('~S~ortie', '', cmOutput, 'Fen^xtre de la sortie du programme', 'CMD_SORTIE');
  MAdd('^Ecran ~u~tilisateur', 'Alt+F5', cmUserScreen, 'Montre l''^ecran du programme (une touche pour revenir)', 'CMD_SORTIE');
  MSep;
  MAdd('E~v~aluer/modifier...', 'Ctrl+F4', cmEvaluate, '^Evalue une expression', 'CMD_EVALUER');
  MAdd('Ajouter un esp~i~on...', 'Ctrl+F7', cmAddWatch, 'Ajoute une expression ^a la fen^xtre des espions', 'CMD_ESPIONS');
  MAdd('Ajouter un point ~d~''arr^xt...', '', cmAddBreak, 'Ajoute un point d''arr^xt (ligne, condition)', 'CMD_POINTS');

  MBegin(7, 'Ou~t~ils');
  MAdd('~M~essages', '', cmMessages, 'Fen^xtre des messages du compilateur et des outils', 'CMD_MESSAGES');
  MAdd('Aller au ~s~uivant', 'Alt+F8', cmNextMsg, 'Ligne du message suivant', 'CMD_MESSAGES');
  MAdd('Aller au ~p~r^ec^edent', 'Alt+F7', cmPrevMsg, 'Ligne du message pr^ec^edent', 'CMD_MESSAGES');
  MSep;
  MAdd('~G~rep', 'Maj+F2', cmGrep, 'Cherche un motif dans des fichiers (GREP.EXE)', 'CMD_GREP');
  For K := 0 To MaxTool - 1 Do MAdd('', '', cmTool + K, 'Outil configur^e (Options, Outils)', 'CMD_OUTILS');

  MBegin(8, '~O~ptions');
  MAdd('~C~ompilateur...', '', cmOptCompiler, 'Directives et options d''OS2PC', 'OPT_COMPILATEUR');
  MAdd('~M~^emoire...', '', cmOptMemory, 'Taille de la pile et du tas ({$M})', 'OPT_MEMOIRE');
  MAdd('^Editeur de ~l~iens...', '', cmOptLinker, 'Carte .MAP et tampon de l''^editeur de liens', 'OPT_LIENS');
  MAdd('D^e~b~ogueur...', '', cmOptDebugger, 'Informations de d^ebogage et ^ecran utilisateur', 'OPT_DEBOGUEUR');
  MAdd('~R~^epertoires...', '', cmOptDirs, 'R^epertoires des programmes, unit^es et inclusions ; compilateur', 'OPT_REPERTOIRES');
  MAdd('~O~utils...', '', cmOptTools, 'Programmes du menu Outils', 'OPT_OUTILS');
  MAdd('~N~avigateur...', '', cmOptBrowser, 'Symboles montr^es, sous-navigation, volet pr^ef^er^e', 'OPT_NAVIGATEUR');
  MSub('~E~nvironnement', mnEnv, 'Pr^ef^erences, ^editeur, souris, d^emarrage, couleurs', 'OPT_ENV');
  MSep;
  MAdd('O~u~vrir...', '', cmOptOpen, 'Lit un fichier de configuration', 'OPT_CONFIG');
  MAdd('Enre~g~istrer BP.TP', '', cmOptSave, 'Enregistre la configuration', 'OPT_CONFIG');
  MAdd('Enregistrer ~s~ous...', '', cmOptSaveAs, 'Enregistre la configuration sous un autre nom', 'OPT_CONFIG');

  MBegin(mnWindow, 'Fe~n~^xtre');
  MAdd('~M~osa^tque', '', cmTile, 'Dispose les fen^xtres c^ote ^a c^ote', 'CMD_FENETRES');
  MAdd('~C~ascade', '', cmCascade, 'Dispose les fen^xtres en cascade', 'CMD_FENETRES');
  MAdd('~T~out fermer', '', cmCloseAll, 'Ferme toutes les fen^xtres', 'CMD_FENETRES');
  MAdd('~R~afra^ichir l''affichage', '', cmRefresh, 'Redessine l''^ecran', 'CMD_FENETRES');
  MSep;
  MAdd('Taille/~D~^eplacer', 'Ctrl+F5', cmSizeMove, 'D^eplace (fl^eches) ou change la taille (Maj+fl^eches) de la fen^xtre', 'CMD_FENETRES');
  MAdd('~Z~oom', 'F5', cmZoom, 'Agrandit ou r^eduit la fen^xtre active', 'CMD_FENETRES');
  MAdd('~S~uivante', 'F6', cmNext, 'Active la fen^xtre suivante', 'CMD_FENETRES');
  MAdd('~P~r^ec^edente', 'Maj+F6', cmPrev, 'Active la fen^xtre pr^ec^edente', 'CMD_FENETRES');
  MAdd('~F~ermer', 'Alt+F3', cmClose, 'Ferme la fen^xtre active', 'CMD_FENETRES');
  MSep;
  MAdd('~L~iste...', 'Alt+0', cmWinList, 'Liste des fen^xtres ouvertes', 'CMD_FENETRES');

  MBegin(10, '~A~ide');
  MAdd('~S~ommaire', '', cmHelpContents, 'Sommaire de l''aide', 'AIDE');
  MAdd('~I~ndex', 'Maj+F1', cmHelpIndex, 'Index des rubriques de l''aide', 'AIDE');
  MAdd('~R~ubrique', 'Ctrl+F1', cmHelpTopic, 'Aide sur le mot sous le curseur', 'AIDE');
  MAdd('Aide ~p~r^ec^edente', 'Alt+F1', cmHelpPrev, 'Revient ^a la rubrique d''aide pr^ec^edente', 'AIDE');
  MAdd('~U~tiliser l''aide', '', cmHelpUsing, 'Comment se servir de l''aide', 'AIDE');
  MAdd('~F~ichiers d''aide...', '', cmHelpFiles, 'R^ef^erence compl^gte PASCAL.INF (VIEW.EXE)', 'AIDE');
  MSep;
  MAdd('~D~irectives de compilation', '', cmHelpDirectives, 'Les directives {$...} d''OS2PC', 'AIDE');
  MAdd('~M~ots r^eserv^es', '', cmHelpReserved, 'Les mots r^eserv^es du langage Pascal', 'AIDE');
  MAdd('Unit^es s~t~andard', '', cmHelpUnits, 'System, Dos, Crt, Strings...', 'AIDE');
  MAdd('~L~angage Pascal', '', cmHelpLanguage, 'Le langage : types, instructions, proc^edures', 'AIDE');
  MAdd('Proc^edures et ~f~onctions', '', cmHelpProcs, 'Proc^edures et fonctions standard', 'AIDE');
  MAdd('~N~avigateur d''objets', '', cmHelpBrowser, 'Parcourir les objets, les unit^es et les symboles', 'NAVIGATEUR');
  MAdd('Messages d''~e~rreur', '', cmHelpErrors, 'Erreurs du compilateur et erreurs d''ex^ecution', 'AIDE');
  MSep;
  MAdd('~A~ propos...', '', cmAbout, 'Bor'#130'al Pascal : version et auteur', 'AIDE');

  MBegin(mnEnv, 'Environnement');
  MAdd('~P~r^ef^erences...', '', cmOptPrefs, 'Enregistrement automatique, bureau, ^ecran', 'OPT_ENV');
  MAdd('~E~diteur...', '', cmOptEditor, 'Options de l''^editeur', 'OPT_ENV');
  MAdd('~S~ouris...', '', cmOptMouse, 'Bouton droit, double clic, boutons invers^es', 'OPT_ENV');
  MAdd('~D~^emarrage...', '', cmOptStartup, 'Options lues au d^emarrage', 'OPT_ENV');
  MAdd('~C~ouleurs...', '', cmOptColors, 'Couleurs de l''^ecran', 'OPT_ENV');

  MBegin(mnLocal, 'Local');
  MAdd('Co~u~per', 'Maj+Suppr', cmCut, 'Retire le bloc et le place dans le presse-papiers', 'CMD_PRESSE');
  MAdd('~C~opier', 'Ctrl+Inser', cmCopy, 'Copie le bloc dans le presse-papiers', 'CMD_PRESSE');
  MAdd('Co~l~ler', 'Maj+Inser', cmPaste, 'Ins^gre le bloc du presse-papiers', 'CMD_PRESSE');
  MAdd('Copier l''~e~xemple', '', cmCopyExample, 'Copie les lignes d''exemple de la rubrique d''aide', 'AIDE');
  MSep;
  MAdd('~R~ubrique d''aide', 'Ctrl+F1', cmTopicAt, 'Aide sur le mot sous le curseur', 'AIDE');
  MAdd('~A~ller au curseur', 'F4', cmGotoCursor, 'Ex^ecute jusqu''^a la proc^edure du curseur (OS2-Zero Debugger)', 'CMD_DEBOGAGE');
  MAdd('~P~oint d''arr^xt', 'Ctrl+F8', cmToggleBreak, 'Pose ou retire un point d''arr^xt sur la ligne', 'CMD_POINTS');
  MAdd('^E~v~aluer/modifier...', 'Ctrl+F4', cmEvaluate, '^Evalue une expression', 'CMD_EVALUER');
  MAdd('Ajouter un ~e~spion...', 'Ctrl+F7', cmAddWatch, 'Ajoute une expression aux espions', 'CMD_ESPIONS');
  MSep;
  MAdd('~P~arcourir le symbole', '', cmBrowseAt, 'Navigateur : le symbole sous le curseur (Ctrl+bouton droit)', 'NAV_SYMBOLE');
  MAdd('~D~^eclaration dans ce fichier', '', cmBrowseSym, 'D^eclaration du mot sous le curseur dans ce fichier', 'CMD_CHERCHER');
  MAdd('~O~uvrir le fichier au curseur', 'Ctrl+Entr'#130'e', cmOpenAtCursor, 'Ouvre le fichier (ou l''unit^e, ou l''inclusion) sous le curseur', 'CMD_OUVRIR');

  MBegin(mnBrLocal, 'Navigateur');
  MAdd('~P~arcourir', 'Entr'#130'e', cmBrBrowse, 'Parcourt le symbole de la ligne (ou va ^a la r^ef^erence)', 'NAVIGATEUR');
  MAdd('~A~ller au source', 'Ctrl+Entr'#130'e', cmBrGoto, 'Ouvre le source ^a la d^eclaration ou ^a la r^ef^erence', 'NAVIGATEUR');
  MAdd('~S~uivre le source', 'Espace', cmBrTrack, 'Montre le source ; le navigateur reste devant', 'NAVIGATEUR');
  MAdd('~V~olet suivant', 'Tab', cmBrPane, 'Port^ee, h^eritage (ou d^ependances), r^ef^erences', 'NAVIGATEUR');
  MAdd('Navigateur pr^e~c~^edent', 'RetArr', cmBrPrev, 'Revient au navigateur pr^ec^edent', 'NAVIGATEUR');
  MSep;
  MAdd('~O~ptions...', '', cmOptBrowser, 'Options du navigateur', 'OPT_NAVIGATEUR');

  { le menu systeme en colonne 0 : les onze titres tiennent en 80 colonnes }
  X := 0;
  For K := 0 To NBar - 1 Do
  Begin
    MBarX[K] := X;
    X := X + CLen(MTitle[K]) + 1;
  End;
End;

Function CmdEnabled(Cmd : LongInt) : Boolean; Forward;
Function MenuItemText(I : LongInt) : String; Forward;

{ element visible ? (fichiers recents et outils absents : caches) }
Function MIVisible(I : LongInt) : Boolean;
Begin
  MIVisible := MenuItemText(I) <> '';
End;

Function MISelectable(I : LongInt) : Boolean;
Begin
  MISelectable := MIVisible(I) And (MIText[I] <> '-') And ((MISub[I] >= 0) Or CmdEnabled(MICmd[I]));
End;

Procedure DrawBar(Sel : LongInt);
Var K, X : LongInt;
Begin
  FillR(0, 0, ScrW - 1, 0, ' ', Pal[clMenu]);
  For K := 0 To NBar - 1 Do
  Begin
    X := MBarX[K];
    If K = Sel Then
    Begin
      FillR(MaxI(0, X - 1), 0, MinI(ScrW - 1, X + CLen(MTitle[K])), 0, ' ', Pal[clMenuSel]);
      PutSH(X, 0, MTitle[K], Pal[clMenuSel], Pal[clMenuSelHot]);
    End
    Else PutSH(X, 0, MTitle[K], Pal[clMenu], Pal[clMenuHot]);
  End;
End;

{ nombre de lignes affichees d'un menu (elements visibles) }
Function MenuRows(M : LongInt) : LongInt;
Var K, N : LongInt;
Begin
  N := 0;
  For K := MFirst[M] To MFirst[M] + MCount[M] - 1 Do If MIVisible(K) Then Inc(N);
  MenuRows := N;
End;

Procedure MenuBox(M, X, Y : LongInt; Var W, H : LongInt);
Var K, L : LongInt;
Begin
  W := 10;
  For K := MFirst[M] To MFirst[M] + MCount[M] - 1 Do
    If MIVisible(K) Then
    Begin
      L := CLen(MenuItemText(K)) + Length(MIKey[K]) + 6;
      If MIKey[K] <> '' Then L := L + 2;
      If MISub[K] >= 0 Then L := L + 2;
      If L > W Then W := L;
    End;
  H := MenuRows(M) + 2;
  { separateur en derniere position (fichiers recents absents) : retire }
End;

Procedure MenuPos(M : LongInt; Var X, Y : LongInt; ParX, ParY : LongInt);
Var W, H : LongInt;
Begin
  MenuBox(M, 0, 0, W, H);
  If M < NBar Then
  Begin
    X := MaxI(0, MBarX[M] - 1); Y := 1;
  End
  Else
  Begin
    X := ParX; Y := ParY;
  End;
  If X + W + 1 > ScrW Then X := ScrW - W - 2;
  If X < 0 Then X := 0;
  If Y + H > ScrH - 1 Then Y := MaxI(1, ScrH - 1 - H);
End;

{ dessin d'un menu deroulant ; Sel : element choisi (index global) }
Procedure DrawDrop(M, X, Y, Sel : LongInt);
Var W, H, K, R, A, AH : LongInt; T : String;
Begin
  MenuBox(M, X, Y, W, H);
  FillR(X, Y, X + W - 1, Y + H - 1, ' ', Pal[clMenu]);
  Frame(X, Y, X + W - 1, Y + H - 1, Pal[clMenu], False);
  Shadow(X, Y, X + W - 1, Y + H - 1);
  R := Y + 1;
  For K := MFirst[M] To MFirst[M] + MCount[M] - 1 Do
  Begin
    If Not MIVisible(K) Then Continue;
    T := MenuItemText(K);
    If T = '-' Then
    Begin
      PutC(X, R, #195, Pal[clMenu]);
      FillR(X + 1, R, X + W - 2, R, #196, Pal[clMenu]);
      PutC(X + W - 1, R, #180, Pal[clMenu]);
    End
    Else
    Begin
      If MISelectable(K) Then
      Begin
        If K = Sel Then
        Begin
          A := Pal[clMenuSel]; AH := Pal[clMenuSelHot];
        End
        Else
        Begin
          A := Pal[clMenu]; AH := Pal[clMenuHot];
        End;
      End
      Else
      Begin
        If K = Sel Then A := Pal[clMenuSelDis] Else A := Pal[clMenuDis];
        AH := A;
      End;
      FillR(X + 1, R, X + W - 2, R, ' ', A);
      PutSH(X + 2, R, T, A, AH);
      If MISub[K] >= 0 Then PutC(X + W - 3, R, #16, A)
      Else PutS(X + W - 2 - Length(MIKey[K]) - 1, R, MIKey[K], A);
    End;
    Inc(R);
  End;
End;

{ element sous la ligne R d'un menu affiche en Y ; -1 si aucun }
Function DropItemAt(M, Y, R : LongInt) : LongInt;
Var K, Row : LongInt;
Begin
  DropItemAt := -1;
  Row := Y + 1;
  For K := MFirst[M] To MFirst[M] + MCount[M] - 1 Do
  Begin
    If Not MIVisible(K) Then Continue;
    If Row = R Then
    Begin
      DropItemAt := K;
      Exit;
    End;
    Inc(Row);
  End;
End;

Function DropRowOf(M, Y, I : LongInt) : LongInt;
Var K, Row : LongInt;
Begin
  DropRowOf := Y + 1;
  Row := Y + 1;
  For K := MFirst[M] To MFirst[M] + MCount[M] - 1 Do
  Begin
    If Not MIVisible(K) Then Continue;
    If K = I Then
    Begin
      DropRowOf := Row;
      Exit;
    End;
    Inc(Row);
  End;
End;

Function FirstSel(M : LongInt) : LongInt;
Var K : LongInt;
Begin
  FirstSel := -1;
  For K := MFirst[M] To MFirst[M] + MCount[M] - 1 Do
    If MISelectable(K) Then
    Begin
      FirstSel := K;
      Exit;
    End;
  { aucun element actif : le premier visible (grise) }
  For K := MFirst[M] To MFirst[M] + MCount[M] - 1 Do
    If MIVisible(K) And (MIText[K] <> '-') Then
    Begin
      FirstSel := K;
      Exit;
    End;
End;

Function NextSel(M, I, Dir : LongInt) : LongInt;
Var K, N : LongInt;
Begin
  NextSel := I;
  K := I; N := 0;
  Repeat
    K := K + Dir;
    If K >= MFirst[M] + MCount[M] Then K := MFirst[M];
    If K < MFirst[M] Then K := MFirst[M] + MCount[M] - 1;
    Inc(N);
    If MIVisible(K) And (MIText[K] <> '-') Then
    Begin
      NextSel := K;
      Exit;
    End;
  Until N > MCount[M] + 1;
End;

Procedure DrawStatus; Forward;
Procedure DrawAll; Forward;
Procedure ShowHelpTopic(Id : String); Forward;

{ boucle des menus : Start = menu a ouvrir (-1 : barre seule, premier
  menu en surbrillance) ; rend la commande choisie (0 : aucune) }
Function MenuLoop(Start : LongInt; Dropped : Boolean) : LongInt;
Var Cur, Sel, Sub, SubSel, X, Y, SX, SY, W, H, K, I, R : LongInt;
    E : TEvent; C : Char; Done, ViaBar : Boolean;
Begin
  MenuLoop := 0;
  { F10 : la barre d'abord (Echap dans un menu y revient) ; Alt+lettre ou
    clic : le menu deroule (Echap ferme tout) }
  ViaBar := Not Dropped;
  Cur := Start;
  If Cur < 0 Then Cur := 1;
  Sel := FirstSel(Cur);
  Sub := -1; SubSel := -1;
  InMenu := True;
  PushScreen;
  Done := False;
  Repeat
    PeekScreen;
    DrawBar(Cur);
    X := 0; Y := 0; SX := 0; SY := 0;
    If Dropped Then
    Begin
      MenuPos(Cur, X, Y, 0, 0);
      DrawDrop(Cur, X, Y, Sel);
      If Sub >= 0 Then
      Begin
        MenuBox(Cur, X, Y, W, H);
        MenuPos(Sub, SX, SY, X + W - 4, DropRowOf(Cur, Y, Sel) + 1);
        DrawDrop(Sub, SX, SY, SubSel);
      End;
    End;
    If (Sub >= 0) And (SubSel >= 0) Then MenuHint := MIHint[SubSel]
    Else If Dropped And (Sel >= 0) Then MenuHint := MIHint[Sel]
    Else MenuHint := Acc('Fl^eches : choisir   Entr^ee : ouvrir   ^Echap : fermer');
    DrawStatus;
    CurOn := False;
    Flush;
    GetEvent(E);
    If E.What = evKey Then
    Begin
      C := AltLetter(E.Key);
      If (C <> #0) Then
      Begin
        { Alt+lettre : menu de la barre }
        For K := 0 To NBar - 1 Do
          If HotOf(MTitle[K]) = C Then
          Begin
            Cur := K; Sel := FirstSel(Cur); Sub := -1; Dropped := True;
          End;
        If C = 'S' Then Begin Cur := mnSearch; Sel := FirstSel(Cur); Sub := -1; Dropped := True; End;
        If C = 'W' Then Begin Cur := mnWindow; Sel := FirstSel(Cur); Sub := -1; Dropped := True; End;
        If C = 'X' Then
        Begin
          MenuLoop := cmQuit;
          Done := True;
        End;
      End
      Else If (E.Key = 32) And ((E.Shift And 8) <> 0) Then
      Begin
        { Alt+Espace : menu systeme }
        Cur := mnSys; Sel := FirstSel(Cur); Sub := -1; Dropped := True;
      End
      Else
        Case E.Key Of
          kbEsc :
            If Sub >= 0 Then Sub := -1
            Else If Dropped And ViaBar Then Dropped := False
            Else Done := True;
          kbF10, kbCtF10 : Done := True;
          kbLeft :
            If Sub >= 0 Then Sub := -1
            Else
            Begin
              Dec(Cur);
              If Cur < 0 Then Cur := NBar - 1;
              Sel := FirstSel(Cur);
            End;
          kbRight :
            If (Sub < 0) And Dropped And (Sel >= 0) And (MISub[Sel] >= 0) Then
            Begin
              Sub := MISub[Sel]; SubSel := FirstSel(Sub);
            End
            Else
            Begin
              Sub := -1;
              Inc(Cur);
              If Cur >= NBar Then Cur := 0;
              Sel := FirstSel(Cur);
            End;
          kbDown, kbUp :
            If Not Dropped Then
            Begin
              Dropped := True;
              Sel := FirstSel(Cur);
            End
            Else If Sub >= 0 Then
            Begin
              If E.Key = kbDown Then SubSel := NextSel(Sub, SubSel, 1) Else SubSel := NextSel(Sub, SubSel, -1);
            End
            Else If E.Key = kbDown Then Sel := NextSel(Cur, Sel, 1) Else Sel := NextSel(Cur, Sel, -1);
          kbHome :
            If Dropped Then
            Begin
              If Sub >= 0 Then SubSel := FirstSel(Sub) Else Sel := FirstSel(Cur);
            End;
          kbEnd :
            If Dropped Then
            Begin
              If Sub >= 0 Then SubSel := NextSel(Sub, FirstSel(Sub), -1)
              Else Sel := NextSel(Cur, FirstSel(Cur), -1);
            End;
          kbF1 :
            Begin
              If (Sub >= 0) And (SubSel >= 0) Then ShowHelpTopic(MIHelp[SubSel])
              Else If Dropped And (Sel >= 0) Then ShowHelpTopic(MIHelp[Sel])
              Else ShowHelpTopic('MENUS');
              Done := True;
            End;
          kbEnter :
            If Not Dropped Then
            Begin
              Dropped := True;
              Sel := FirstSel(Cur);
            End
            Else If Sub >= 0 Then
            Begin
              If (SubSel >= 0) And MISelectable(SubSel) Then
              Begin
                MenuLoop := MICmd[SubSel];
                Done := True;
              End;
            End
            Else If (Sel >= 0) And MISelectable(Sel) Then
            Begin
              If MISub[Sel] >= 0 Then
              Begin
                Sub := MISub[Sel]; SubSel := FirstSel(Sub);
              End
              Else
              Begin
                MenuLoop := MICmd[Sel];
                Done := True;
              End;
            End;
        Else
          If (E.Key > 32) And (E.Key < 256) Then
          Begin
            C := UpCase(Chr(E.Key));
            If Not Dropped Then
            Begin
              For K := 0 To NBar - 1 Do
                If HotOf(MTitle[K]) = C Then
                Begin
                  Cur := K; Sel := FirstSel(Cur); Dropped := True;
                End;
            End
            Else
            Begin
              If Sub >= 0 Then R := Sub Else R := Cur;
              For K := MFirst[R] To MFirst[R] + MCount[R] - 1 Do
                If MIVisible(K) And (HotOf(MenuItemText(K)) = C) And MISelectable(K) Then
                Begin
                  If MISub[K] >= 0 Then
                  Begin
                    Sel := K; Sub := MISub[K]; SubSel := FirstSel(Sub);
                  End
                  Else
                  Begin
                    MenuLoop := MICmd[K];
                    Done := True;
                  End;
                  Break;
                End;
            End;
          End
          Else If (E.Key >= 256) Or (E.Key < 32) Then
          Begin
            { touche de l'EDI (Alt+F9, F2, Ctrl+...) : le menu se ferme
              et la touche est traitee }
            PushEv(E);
            Done := True;
          End;
        End;
    End
    Else If E.What = evDown Then
    Begin
      If E.MY = 0 Then
      Begin
        I := -1;
        For K := 0 To NBar - 1 Do
          If (E.MX >= MBarX[K] - 1) And (E.MX <= MBarX[K] + CLen(MTitle[K])) Then I := K;
        If I >= 0 Then
        Begin
          If (I = Cur) And Dropped Then Dropped := False
          Else
          Begin
            Cur := I; Sel := FirstSel(Cur); Sub := -1; Dropped := True;
          End;
        End
        Else Done := True;
      End
      Else
      Begin
        I := -1;
        If Dropped And (Sub >= 0) Then
        Begin
          MenuBox(Sub, 0, 0, W, H);
          If (E.MX > SX) And (E.MX < SX + W - 1) And (E.MY > SY) And (E.MY < SY + H - 1) Then
          Begin
            I := DropItemAt(Sub, SY, E.MY);
            If (I >= 0) And MISelectable(I) Then
            Begin
              MenuLoop := MICmd[I];
              Done := True;
            End;
            I := -2;
          End;
        End;
        If Dropped And (I = -1) Then
        Begin
          MenuBox(Cur, 0, 0, W, H);
          If (E.MX > X) And (E.MX < X + W - 1) And (E.MY > Y) And (E.MY < Y + H - 1) Then
          Begin
            I := DropItemAt(Cur, Y, E.MY);
            If (I >= 0) And MISelectable(I) Then
            Begin
              Sel := I;
              If MISub[I] >= 0 Then
              Begin
                Sub := MISub[I]; SubSel := FirstSel(Sub);
              End
              Else
              Begin
                MenuLoop := MICmd[I];
                Done := True;
              End;
            End;
            I := -2;
          End;
        End;
        If I = -1 Then Done := True;
      End;
    End;
  Until Done;
  PopScreen;
  InMenu := False;
  MenuHint := '';
End;

{ ==================================================================== }
{ Partie 10 - Boites de dialogue                                       }
{ ==================================================================== }
{ Boites grises a cadre double comme celles de TP7 : etiquettes (lettre
  en jaune), lignes de saisie (blanc sur bleu), boutons verts avec ombre,
  cases a cocher et boutons radio (noir sur cyan), listes (colonnes,
  ascenseur), textes, grilles de couleurs. DlgExec rend la commande d'un
  bouton (ou cmCancel, cmListEnter, cmListSel, cmColorChg) en gardant la
  boite : l'appelant peut la relancer. Trois niveaux de boites
  imbriquees (DlgPush, DlgPop). }

Const
  MaxCtl = 40;
  MaxDItem = 120;
  MaxLItem = 3000;

  mbOK = 1; mbOKCancel = 2; mbYesNo = 3; mbYesNoCancel = 4;

Type
  TDlgState = Record
    X, Y, W, H, N, Focus, NI : LongInt;
    Title, Help : String;
    C : Array[0..MaxCtl - 1] Of TCtl;
    It : Array[0..MaxDItem - 1] Of String[60];
  End;

Var
  DX, DY, DW, DH, NCtl, DFocus, NDItem : LongInt;
  DTitle, DHelp : String;
  Ctl : Array[0..MaxCtl - 1] Of TCtl;
  DItems : Array[0..MaxDItem - 1] Of String[60];
  LItems : Array[0..MaxLItem - 1] Of String[80];
  NLItem : LongInt;
  DlgStk : Array[0..2] Of TDlgState;
  DlgSP : LongInt;
  DlgDragX, DlgDragY : LongInt;

Procedure DlgPush;
Var K : LongInt;
Begin
  If DlgSP > 2 Then Exit;
  DlgStk[DlgSP].X := DX; DlgStk[DlgSP].Y := DY; DlgStk[DlgSP].W := DW; DlgStk[DlgSP].H := DH;
  DlgStk[DlgSP].N := NCtl; DlgStk[DlgSP].Focus := DFocus; DlgStk[DlgSP].NI := NDItem;
  DlgStk[DlgSP].Title := DTitle; DlgStk[DlgSP].Help := DHelp;
  For K := 0 To NCtl - 1 Do DlgStk[DlgSP].C[K] := Ctl[K];
  For K := 0 To NDItem - 1 Do DlgStk[DlgSP].It[K] := DItems[K];
  Inc(DlgSP);
End;

Procedure DlgPop;
Var K : LongInt;
Begin
  If DlgSP <= 0 Then Exit;
  Dec(DlgSP);
  DX := DlgStk[DlgSP].X; DY := DlgStk[DlgSP].Y; DW := DlgStk[DlgSP].W; DH := DlgStk[DlgSP].H;
  NCtl := DlgStk[DlgSP].N; DFocus := DlgStk[DlgSP].Focus; NDItem := DlgStk[DlgSP].NI;
  DTitle := DlgStk[DlgSP].Title; DHelp := DlgStk[DlgSP].Help;
  For K := 0 To NCtl - 1 Do Ctl[K] := DlgStk[DlgSP].C[K];
  For K := 0 To NDItem - 1 Do DItems[K] := DlgStk[DlgSP].It[K];
End;

{ nouvelle boite centree (W x H, cadre compris) }
Procedure DlgBegin(W, H : LongInt; Title, HelpId : String);
Begin
  DW := W; DH := H;
  DX := (ScrW - W) Div 2;
  DY := MaxI(1, (ScrH - H) Div 2);
  DTitle := Acc(Title);
  DHelp := HelpId;
  NCtl := 0; DFocus := -1; NDItem := 0;
  PushScreen;
End;

Procedure DlgEnd;
Begin
  PopScreen;
  MenuHint := '';
End;

Function AddCtl(Kind, X, Y, W, H : LongInt; T : String) : LongInt;
Begin
  AddCtl := -1;
  If NCtl >= MaxCtl Then Exit;
  Ctl[NCtl].Kind := Kind;
  Ctl[NCtl].X := X; Ctl[NCtl].Y := Y; Ctl[NCtl].W := W; Ctl[NCtl].H := H;
  Ctl[NCtl].Text := T;
  Ctl[NCtl].Link := -1; Ctl[NCtl].Value := 0;
  Ctl[NCtl].First := 0; Ctl[NCtl].Count := 0; Ctl[NCtl].Top := 0;
  Ctl[NCtl].Cmd := 0; Ctl[NCtl].Def := False; Ctl[NCtl].MaxLen := 255;
  Ctl[NCtl].Disabled := False; Ctl[NCtl].Cols := 1; Ctl[NCtl].Notify := False;
  Ctl[NCtl].CurPos := Length(T); Ctl[NCtl].SelAll := True;
  Ctl[NCtl].HelpId := '';
  If (DFocus < 0) And (Kind In [ckInput, ckButton, ckCheck, ckRadio, ckList, ckColor]) Then DFocus := NCtl;
  AddCtl := NCtl;
  Inc(NCtl);
End;

Function AddLabel(X, Y : LongInt; T : String; Link : LongInt) : LongInt;
Var I : LongInt;
Begin
  I := AddCtl(ckLabel, X, Y, CLen(Acc(T)), 1, Acc(T));
  If I >= 0 Then Ctl[I].Link := Link;
  AddLabel := I;
End;

Function AddStatic(X, Y : LongInt; T : String) : LongInt;
Begin
  AddStatic := AddCtl(ckStatic, X, Y, Length(Acc(T)), 1, Acc(T));
End;

Function AddInput(X, Y, W : LongInt; T : String; MaxLen : LongInt) : LongInt;
Var I : LongInt;
Begin
  I := AddCtl(ckInput, X, Y, W, 1, T);
  If I >= 0 Then Ctl[I].MaxLen := MaxLen;
  AddInput := I;
End;

{ etiquette au-dessus d'une ligne de saisie }
Function AddInputL(X, Y, W : LongInt; Lbl, T : String; MaxLen : LongInt) : LongInt;
Var I : LongInt;
Begin
  I := AddInput(X, Y + 1, W, T, MaxLen);
  Dummy := AddLabel(X, Y, Lbl, I);
  AddInputL := I;
End;

Function AddButton(X, Y, W : LongInt; T : String; Cmd : LongInt; Def : Boolean) : LongInt;
Var I : LongInt;
Begin
  I := AddCtl(ckButton, X, Y, W, 2, Acc(T));
  If I >= 0 Then
  Begin
    Ctl[I].Cmd := Cmd; Ctl[I].Def := Def;
  End;
  AddButton := I;
End;

Procedure AddItem(T : String);
Begin
  If NDItem >= MaxDItem Then Exit;
  DItems[NDItem] := Acc(T);
  Inc(NDItem);
  Inc(Ctl[NCtl - 1].Count);
  Ctl[NCtl - 1].H := Ctl[NCtl - 1].Count;
End;

{ groupe de cases a cocher (Value : bits) ou de boutons radio (Value :
  rang) ; les elements suivent par AddItem ; Lbl au-dessus }
Function AddCluster(Kind, X, Y, W : LongInt; Lbl : String; V : LongInt) : LongInt;
Var I : LongInt;
Begin
  { l'etiquette d'abord : le groupe reste le dernier controle pour AddItem }
  If Lbl <> '' Then Dummy := AddLabel(X, Y, Lbl, NCtl + 1);
  I := AddCtl(Kind, X, Y + 1, W, 0, '');
  If I >= 0 Then
  Begin
    Ctl[I].Value := V;
    Ctl[I].First := NDItem;
    Ctl[I].Top := 0;          { element ou se trouve le curseur }
  End;
  AddCluster := I;
End;

Function AddList(X, Y, W, H, Cols : LongInt; Notify : Boolean) : LongInt;
Var I : LongInt;
Begin
  I := AddCtl(ckList, X, Y, W, H, '');
  If I >= 0 Then
  Begin
    Ctl[I].Cols := Cols; Ctl[I].Notify := Notify;
  End;
  AddList := I;
End;

Function AddColor(X, Y : LongInt; Bg : Boolean; V : LongInt) : LongInt;
Var I, W, H : LongInt;
Begin
  If Bg Then
  Begin
    W := 12; H := 2;
  End
  Else
  Begin
    W := 12; H := 4;
  End;
  I := AddCtl(ckColor, X, Y, W, H, '');
  If I >= 0 Then
  Begin
    Ctl[I].Value := V;
    If Bg Then Ctl[I].Count := 8 Else Ctl[I].Count := 16;
  End;
  AddColor := I;
End;

{ ajouter les elements d'un groupe quand l'etiquette a ete creee apres :
  AddItemTo(groupe, texte) }
Procedure AddItemTo(I : LongInt; T : String);
Begin
  If (I < 0) Or (NDItem >= MaxDItem) Then Exit;
  DItems[NDItem] := Acc(T);
  Inc(NDItem);
  Inc(Ctl[I].Count);
  Ctl[I].H := Ctl[I].Count;
End;

Function CanFocus(I : LongInt) : Boolean;
Begin
  CanFocus := (I >= 0) And (I < NCtl) And (Ctl[I].Kind In [ckInput, ckButton, ckCheck, ckRadio, ckList, ckColor]) And
              Not Ctl[I].Disabled;
End;

Procedure DrawCtl(I : LongInt);
Var X, Y, K, A, AH, N, Col, R, Idx, CW, VisRows, Sc : LongInt; T, S : String; Foc : Boolean;
Begin
  X := DX + Ctl[I].X; Y := DY + Ctl[I].Y;
  Foc := I = DFocus;
  Case Ctl[I].Kind Of
    ckLabel :
      Begin
        A := Pal[clLabel];
        If (Ctl[I].Link >= 0) And (Ctl[I].Link = DFocus) Then A := (Pal[clLabel] And $F0) Or $0F;
        If (Ctl[I].Link >= 0) And Ctl[Ctl[I].Link].Disabled Then A := Pal[clDisabled];
        PutSH(X, Y, Ctl[I].Text, A, Pal[clLabelHot]);
      End;
    ckStatic : PutS(X, Y, Ctl[I].Text, Pal[clDlg]);
    ckInput :
      Begin
        T := Ctl[I].Text;
        If Ctl[I].CurPos > Length(T) Then Ctl[I].CurPos := Length(T);
        Sc := 0;
        If Ctl[I].CurPos >= Ctl[I].W - 2 Then Sc := Ctl[I].CurPos - (Ctl[I].W - 3);
        A := Pal[clInput];
        If Ctl[I].Disabled Then A := Pal[clDisabled];
        FillR(X, Y, X + Ctl[I].W - 1, Y, ' ', A);
        S := Copy(T, Sc + 1, Ctl[I].W - 2);
        If Foc And Ctl[I].SelAll And (T <> '') Then PutS(X + 1, Y, S, Pal[clInputSel])
        Else PutS(X + 1, Y, S, A);
        If Sc > 0 Then PutC(X, Y, #17, (A And $F0) Or $0A);
        If Length(T) - Sc > Ctl[I].W - 2 Then PutC(X + Ctl[I].W - 1, Y, #16, (A And $F0) Or $0A);
        If Foc Then
        Begin
          CurOn := True; CurBig := False;
          CurX := X + 1 + Ctl[I].CurPos - Sc; CurY := Y;
        End;
      End;
    ckButton :
      Begin
        If Ctl[I].Disabled Then
        Begin
          A := $28; AH := A;
        End
        Else If Foc Then
        Begin
          A := Pal[clBtnFocus]; AH := Pal[clBtnHot];
        End
        Else If Ctl[I].Def Then
        Begin
          A := Pal[clBtnDef]; AH := Pal[clBtnHot];
        End
        Else
        Begin
          A := Pal[clBtn]; AH := Pal[clBtnHot];
        End;
        FillR(X, Y, X + Ctl[I].W - 2, Y, ' ', A);
        T := Ctl[I].Text;
        PutSH(X + (Ctl[I].W - 1 - CLen(T)) Div 2, Y, T, A, AH);
        If Foc Then
        Begin
          PutC(X, Y, #16, A);
          PutC(X + Ctl[I].W - 2, Y, #17, A);
        End;
        PutC(X + Ctl[I].W - 1, Y, #220, Pal[clBtnShadow]);
        FillR(X + 1, Y + 1, X + Ctl[I].W - 1, Y + 1, #223, Pal[clBtnShadow]);
      End;
    ckCheck, ckRadio :
      Begin
        For K := 0 To Ctl[I].Count - 1 Do
        Begin
          If Ctl[I].Disabled Then A := (Pal[clCluster] And $F0) Or $08
          Else If Foc And (K = Ctl[I].Top) Then A := Pal[clClusterSel]
          Else A := Pal[clCluster];
          AH := Pal[clClusterHot];
          If Ctl[I].Disabled Then AH := A;
          FillR(X, Y + K, X + Ctl[I].W - 1, Y + K, ' ', A);
          If Ctl[I].Kind = ckCheck Then
          Begin
            If (Ctl[I].Value And (1 Shl K)) <> 0 Then S := ' [X] ' Else S := ' [ ] ';
          End
          Else If Ctl[I].Value = K Then S := ' (' + #7 + ') ' Else S := ' ( ) ';
          PutS(X, Y + K, S, A);
          PutSH(X + 5, Y + K, DItems[Ctl[I].First + K], A, AH);
          If Foc And (K = Ctl[I].Top) Then
          Begin
            CurOn := True; CurBig := False; CurX := X + 2; CurY := Y + K;
          End;
        End;
      End;
    ckList :
      Begin
        N := NLItem;
        CW := (Ctl[I].W - 1) Div Ctl[I].Cols;
        VisRows := Ctl[I].H;
        If Ctl[I].Value >= N Then Ctl[I].Value := MaxI(0, N - 1);
        { premiere ligne visible : selection visible }
        If Ctl[I].Value < Ctl[I].Top Then Ctl[I].Top := (Ctl[I].Value Div VisRows) * VisRows;
        If Ctl[I].Value >= Ctl[I].Top + VisRows * Ctl[I].Cols Then
          Ctl[I].Top := Ctl[I].Value - VisRows * Ctl[I].Cols + 1;
        If Ctl[I].Cols > 1 Then Ctl[I].Top := (Ctl[I].Top Div VisRows) * VisRows;
        FillR(X, Y, X + Ctl[I].W - 2, Y + VisRows - 1, ' ', Pal[clList]);
        For Col := 0 To Ctl[I].Cols - 1 Do
        Begin
          If Col > 0 Then
            For R := 0 To VisRows - 1 Do PutC(X + Col * CW - 1, Y + R, #179, Pal[clList]);
          For R := 0 To VisRows - 1 Do
          Begin
            Idx := Ctl[I].Top + Col * VisRows + R;
            If Idx >= N Then Continue;
            A := Pal[clList];
            If Idx = Ctl[I].Value Then
            Begin
              If Foc Then A := Pal[clListFocus] Else A := Pal[clListSel];
            End;
            T := ' ' + LItems[Idx];
            FillR(X + Col * CW, Y + R, X + Col * CW + CW - 2, Y + R, ' ', A);
            PutS(X + Col * CW, Y + R, Copy(T, 1, CW - 1), A);
          End;
        End;
        { ascenseur }
        If Ctl[I].Cols > 1 Then HScroll(X, X + Ctl[I].W - 2, Y + VisRows, Ctl[I].Value, N, Pal[clEdScroll])
        Else VScroll(X + Ctl[I].W - 1, Y, Y + VisRows - 1, Ctl[I].Value, N, Pal[clEdScroll]);
      End;
    ckColor :
      Begin
        For K := 0 To Ctl[I].Count - 1 Do
        Begin
          R := K Div 4; Col := K Mod 4;
          If Ctl[I].Count = 8 Then A := K * 16 + K Else A := K;
          FillR(X + Col * 3, Y + R, X + Col * 3 + 2, Y + R, #219, A);
          If K = Ctl[I].Value Then
          Begin
            If (K And 7) = 0 Then A := $0F Else A := K * 16;
            If Ctl[I].Count = 16 Then A := ((K Xor 15) And 15) Or (K Shl 4);
            PutC(X + Col * 3 + 1, Y + R, #8, A);
            If Foc Then
            Begin
              CurOn := True; CurBig := False; CurX := X + Col * 3 + 1; CurY := Y + R;
            End;
          End;
        End;
      End;
  End;
End;

Procedure DrawDlg;
Var K : LongInt;
Begin
  FillR(DX, DY, DX + DW - 1, DY + DH - 1, ' ', Pal[clDlg]);
  Frame(DX, DY, DX + DW - 1, DY + DH - 1, Pal[clDlgFrame], True);
  FrameTitle(DX, DX + DW - 1, DY, DTitle, Pal[clDlgFrame]);
  PutS(DX + 2, DY, '[', Pal[clDlgFrame]); PutC(DX + 3, DY, #254, (Pal[clDlgFrame] And $F0) Or $0A);
  PutS(DX + 4, DY, ']', Pal[clDlgFrame]);
  Shadow(DX, DY, DX + DW - 1, DY + DH - 1);
  CurOn := False;
  For K := 0 To NCtl - 1 Do DrawCtl(K);
End;

Procedure FocusNext(Dir : LongInt);
Var K, N : LongInt;
Begin
  If NCtl = 0 Then Exit;
  K := DFocus; N := 0;
  Repeat
    K := K + Dir;
    If K >= NCtl Then K := 0;
    If K < 0 Then K := NCtl - 1;
    Inc(N);
  Until CanFocus(K) Or (N > NCtl);
  If CanFocus(K) Then DFocus := K;
End;

Procedure SetFocus(I : LongInt);
Begin
  If CanFocus(I) Then
  Begin
    DFocus := I;
    If Ctl[I].Kind = ckInput Then
    Begin
      Ctl[I].SelAll := True;
      Ctl[I].CurPos := Length(Ctl[I].Text);
    End;
  End;
End;

Function DefaultCmd : LongInt;
Var K : LongInt;
Begin
  DefaultCmd := cmOK;
  For K := 0 To NCtl - 1 Do
    If (Ctl[K].Kind = ckButton) And Ctl[K].Def And Not Ctl[K].Disabled Then
    Begin
      DefaultCmd := Ctl[K].Cmd;
      Exit;
    End;
End;

{ lettre choisie : controle qui l'a (bouton, etiquette, element de groupe) ;
  rend la commande si un bouton est presse }
Function HotKeyCtl(C : Char) : LongInt;
Var K, J : LongInt;
Begin
  HotKeyCtl := -1;
  For K := 0 To NCtl - 1 Do
  Begin
    If Ctl[K].Disabled Then Continue;
    Case Ctl[K].Kind Of
      ckButton :
        If HotOf(Ctl[K].Text) = C Then
        Begin
          DFocus := K;
          HotKeyCtl := Ctl[K].Cmd;
          Exit;
        End;
      ckLabel :
        If (HotOf(Ctl[K].Text) = C) And CanFocus(Ctl[K].Link) Then
        Begin
          SetFocus(Ctl[K].Link);
          HotKeyCtl := 0;
          Exit;
        End;
      ckCheck, ckRadio :
        For J := 0 To Ctl[K].Count - 1 Do
          If HotOf(DItems[Ctl[K].First + J]) = C Then
          Begin
            DFocus := K;
            Ctl[K].Top := J;
            If Ctl[K].Kind = ckCheck Then Ctl[K].Value := Ctl[K].Value Xor (1 Shl J)
            Else Ctl[K].Value := J;
            HotKeyCtl := 0;
            Exit;
          End;
    End;
  End;
End;

Procedure DlgStatus;
Begin
  If DlgHint <> '' Then MenuHint := DlgHint
  Else MenuHint := Acc('Tab Champ suivant   Entr^ee Accepter   ^Echap Annuler');
End;

{ boucle d'une boite : rend une commande }
Function DlgExec : LongInt;
Var E : TEvent; I, K, R, C, Old, N, VisRows, Cmd, Idx : LongInt; Ch : Char; T : String; Done : Boolean;
Begin
  DlgExec := cmCancel;
  Done := False;
  If Not CanFocus(DFocus) Then FocusNext(1);
  Repeat
    PeekScreen;
    DlgStatus;
    DrawStatus;
    DrawDlg;
    Flush;
    GetEvent(E);
    I := DFocus;
    If E.What = evKey Then
    Begin
      Ch := AltLetter(E.Key);
      If Ch <> #0 Then
      Begin
        Cmd := HotKeyCtl(Ch);
        If Cmd > 0 Then
        Begin
          DlgExec := Cmd;
          Done := True;
        End;
        Continue;
      End;
      Case E.Key Of
        kbEsc :
          Begin
            DlgExec := cmCancel;
            Done := True;
          End;
        kbTab : FocusNext(1);
        kbShTab : FocusNext(-1);
        kbF1 :
          Begin
            DlgPush;
            PushScreen;
            ShowHelpTopic(DHelp);
            PopScreen;
            DlgPop;
          End;
        kbEnter :
          Begin
            If (I >= 0) And (Ctl[I].Kind = ckButton) Then DlgExec := Ctl[I].Cmd
            Else If (I >= 0) And (Ctl[I].Kind = ckList) And Ctl[I].Notify Then DlgExec := cmListEnter
            Else DlgExec := DefaultCmd;
            Done := True;
          End;
      Else
        If I >= 0 Then
          Case Ctl[I].Kind Of
            ckInput :
              Begin
                T := Ctl[I].Text;
                Case E.Key Of
                  kbLeft : Begin If Ctl[I].CurPos > 0 Then Dec(Ctl[I].CurPos); Ctl[I].SelAll := False; End;
                  kbRight : Begin If Ctl[I].CurPos < Length(T) Then Inc(Ctl[I].CurPos); Ctl[I].SelAll := False; End;
                  kbHome : Begin Ctl[I].CurPos := 0; Ctl[I].SelAll := False; End;
                  kbEnd : Begin Ctl[I].CurPos := Length(T); Ctl[I].SelAll := False; End;
                  kbBack :
                    Begin
                      If Ctl[I].SelAll Then
                      Begin
                        T := ''; Ctl[I].CurPos := 0;
                      End
                      Else If Ctl[I].CurPos > 0 Then
                      Begin
                        Delete(T, Ctl[I].CurPos, 1);
                        Dec(Ctl[I].CurPos);
                      End;
                      Ctl[I].SelAll := False;
                    End;
                  kbDel :
                    Begin
                      If Ctl[I].SelAll Then
                      Begin
                        T := ''; Ctl[I].CurPos := 0;
                      End
                      Else Delete(T, Ctl[I].CurPos + 1, 1);
                      Ctl[I].SelAll := False;
                    End;
                  25 :
                    Begin
                      T := ''; Ctl[I].CurPos := 0; Ctl[I].SelAll := False;
                    End;
                  kbUp : ;
                  kbDown :
                    Begin
                      DlgExec := cmInputChg;
                      Done := True;
                    End;
                Else
                  If (E.Key >= 32) And (E.Key < 256) Then
                  Begin
                    If Ctl[I].SelAll Then
                    Begin
                      T := ''; Ctl[I].CurPos := 0;
                    End;
                    Ctl[I].SelAll := False;
                    If Length(T) < Ctl[I].MaxLen Then
                    Begin
                      Insert(Chr(E.Key), T, Ctl[I].CurPos + 1);
                      Inc(Ctl[I].CurPos);
                    End;
                  End;
                End;
                Ctl[I].Text := T;
              End;
            ckButton :
              If E.Key = 32 Then
              Begin
                DlgExec := Ctl[I].Cmd;
                Done := True;
              End
              Else If (E.Key > 32) And (E.Key < 256) Then
              Begin
                Cmd := HotKeyCtl(UpCase(Chr(E.Key)));
                If Cmd > 0 Then
                Begin
                  DlgExec := Cmd;
                  Done := True;
                End;
              End
              Else If (E.Key = kbRight) Or (E.Key = kbDown) Then FocusNext(1)
              Else If (E.Key = kbLeft) Or (E.Key = kbUp) Then FocusNext(-1);
            ckCheck, ckRadio :
              Case E.Key Of
                kbUp : If Ctl[I].Top > 0 Then
                       Begin
                         Dec(Ctl[I].Top);
                         If Ctl[I].Kind = ckRadio Then Ctl[I].Value := Ctl[I].Top;
                       End;
                kbDown : If Ctl[I].Top < Ctl[I].Count - 1 Then
                         Begin
                           Inc(Ctl[I].Top);
                           If Ctl[I].Kind = ckRadio Then Ctl[I].Value := Ctl[I].Top;
                         End;
                32 : If Ctl[I].Kind = ckCheck Then Ctl[I].Value := Ctl[I].Value Xor (1 Shl Ctl[I].Top)
                     Else Ctl[I].Value := Ctl[I].Top;
              Else
                If (E.Key > 32) And (E.Key < 256) Then
                Begin
                  Cmd := HotKeyCtl(UpCase(Chr(E.Key)));
                  If Cmd > 0 Then
                  Begin
                    DlgExec := Cmd;
                    Done := True;
                  End;
                End;
              End;
            ckList :
              Begin
                Old := Ctl[I].Value;
                N := NLItem;
                VisRows := Ctl[I].H;
                Case E.Key Of
                  kbUp : Dec(Ctl[I].Value);
                  kbDown : Inc(Ctl[I].Value);
                  kbLeft : If Ctl[I].Cols > 1 Then Ctl[I].Value := Ctl[I].Value - VisRows;
                  kbRight : If Ctl[I].Cols > 1 Then Ctl[I].Value := Ctl[I].Value + VisRows;
                  kbPgUp : Ctl[I].Value := Ctl[I].Value - VisRows * Ctl[I].Cols;
                  kbPgDn : Ctl[I].Value := Ctl[I].Value + VisRows * Ctl[I].Cols;
                  kbHome, kbCtPgUp : Ctl[I].Value := 0;
                  kbEnd, kbCtPgDn : Ctl[I].Value := N - 1;
                  32 :
                    If Ctl[I].Notify Then
                    Begin
                      DlgExec := cmListEnter;
                      Done := True;
                    End;
                Else
                  If (E.Key > 32) And (E.Key < 256) Then
                  Begin
                    { recherche par la premiere lettre }
                    Ch := UpCase(Chr(E.Key));
                    For K := 1 To N Do
                    Begin
                      Idx := (Old + K) Mod N;
                      T := Trim(LItems[Idx]);
                      If (T <> '') And (UpCase(T[1]) = Ch) Then
                      Begin
                        Ctl[I].Value := Idx;
                        Break;
                      End;
                    End;
                  End;
                End;
                If Ctl[I].Value >= N Then Ctl[I].Value := N - 1;
                If Ctl[I].Value < 0 Then Ctl[I].Value := 0;
                If (Ctl[I].Value <> Old) And Ctl[I].Notify And Not Done Then
                Begin
                  DlgExec := cmListSel;
                  Done := True;
                End;
              End;
            ckColor :
              Begin
                Old := Ctl[I].Value;
                Case E.Key Of
                  kbLeft : If Ctl[I].Value Mod 4 > 0 Then Dec(Ctl[I].Value);
                  kbRight : If Ctl[I].Value Mod 4 < 3 Then Inc(Ctl[I].Value);
                  kbUp : If Ctl[I].Value >= 4 Then Ctl[I].Value := Ctl[I].Value - 4;
                  kbDown : If Ctl[I].Value + 4 < Ctl[I].Count Then Ctl[I].Value := Ctl[I].Value + 4;
                End;
                If Ctl[I].Value <> Old Then
                Begin
                  DlgExec := cmColorChg;
                  Done := True;
                End;
              End;
          End;
      End;
    End
    Else If E.What = evDown Then
    Begin
      { case de fermeture }
      If (E.MY = DY) And (E.MX >= DX + 2) And (E.MX <= DX + 4) Then
      Begin
        DlgExec := cmCancel;
        Done := True;
        Continue;
      End;
      If (E.MX < DX) Or (E.MX >= DX + DW) Or (E.MY < DY) Or (E.MY >= DY + DH) Then Continue;
      For K := 0 To NCtl - 1 Do
      Begin
        R := E.MY - DY - Ctl[K].Y; C := E.MX - DX - Ctl[K].X;
        If (R < 0) Or (C < 0) Or (C >= Ctl[K].W) Or Ctl[K].Disabled Then Continue;
        Case Ctl[K].Kind Of
          ckLabel :
            If (R = 0) And CanFocus(Ctl[K].Link) Then SetFocus(Ctl[K].Link);
          ckInput :
            If R = 0 Then
            Begin
              DFocus := K;
              Ctl[K].SelAll := False;
              Ctl[K].CurPos := MinI(Length(Ctl[K].Text), MaxI(0, C - 1));
            End;
          ckButton :
            If R = 0 Then
            Begin
              DFocus := K;
              DlgExec := Ctl[K].Cmd;
              Done := True;
            End;
          ckCheck, ckRadio :
            If R < Ctl[K].Count Then
            Begin
              DFocus := K;
              Ctl[K].Top := R;
              If Ctl[K].Kind = ckCheck Then Ctl[K].Value := Ctl[K].Value Xor (1 Shl R)
              Else Ctl[K].Value := R;
            End;
          ckList :
            If R < Ctl[K].H Then
            Begin
              DFocus := K;
              Old := Ctl[K].Value;
              If (Ctl[K].Cols = 1) And (C = Ctl[K].W - 1) Then
              Begin
                { ascenseur }
                If R = 0 Then Dec(Ctl[K].Value)
                Else If R = Ctl[K].H - 1 Then Inc(Ctl[K].Value)
                Else Ctl[K].Value := (R * NLItem) Div Ctl[K].H;
              End
              Else
              Begin
                Idx := Ctl[K].Top + (C Div ((Ctl[K].W - 1) Div Ctl[K].Cols)) * Ctl[K].H + R;
                If Idx < NLItem Then Ctl[K].Value := Idx;
              End;
              If Ctl[K].Value >= NLItem Then Ctl[K].Value := NLItem - 1;
              If Ctl[K].Value < 0 Then Ctl[K].Value := 0;
              If E.Dbl And Ctl[K].Notify Then
              Begin
                DlgExec := cmListEnter;
                Done := True;
              End
              Else If (Ctl[K].Value <> Old) And Ctl[K].Notify Then
              Begin
                DlgExec := cmListSel;
                Done := True;
              End;
            End
            Else If (R = Ctl[K].H) And (Ctl[K].Cols > 1) Then
            Begin
              DFocus := K;
              If C = 0 Then Ctl[K].Value := Ctl[K].Value - Ctl[K].H
              Else If C >= Ctl[K].W - 2 Then Ctl[K].Value := Ctl[K].Value + Ctl[K].H;
              If Ctl[K].Value >= NLItem Then Ctl[K].Value := NLItem - 1;
              If Ctl[K].Value < 0 Then Ctl[K].Value := 0;
              If Ctl[K].Notify Then
              Begin
                DlgExec := cmListSel;
                Done := True;
              End;
            End;
          ckColor :
            If (R < Ctl[K].H) And (C < 12) Then
            Begin
              DFocus := K;
              Idx := R * 4 + C Div 3;
              If Idx < Ctl[K].Count Then
              Begin
                Ctl[K].Value := Idx;
                DlgExec := cmColorChg;
                Done := True;
              End;
            End;
        End;
      End;
    End;
  Until Done;
  DlgHint := '';
End;

{ decoupage d'un texte en lignes de W caracteres au plus ('|' : nouvelle
  ligne) }
Procedure WrapText(S : String; W : LongInt; Var Lines : TText);
Var Cur, Wd : String; K : LongInt;
Begin
  TxClear(Lines);
  Cur := '';
  S := S + ' ';
  Wd := '';
  For K := 1 To Length(S) Do
  Begin
    If (S[K] = ' ') Or (S[K] = '|') Then
    Begin
      If Length(Cur) + Length(Wd) + 1 > W Then
      Begin
        TxAdd(Lines, Cur);
        Cur := Wd;
      End
      Else If Cur = '' Then Cur := Wd
      Else Cur := Cur + ' ' + Wd;
      Wd := '';
      If S[K] = '|' Then
      Begin
        TxAdd(Lines, Cur);
        Cur := '';
      End;
    End
    Else Wd := Wd + S[K];
  End;
  If Cur <> '' Then TxAdd(Lines, Cur);
End;

{ boite de message ; rend cmOK, cmYes, cmNo ou cmCancel }
Function MsgBox(Txt, Title : String; Btns : LongInt) : LongInt;
Var Lines : TText; K, W, H, NB, BX, R : LongInt;
Begin
  If TestMode Then
  Begin
    Log('MsgBox : ' + Title + ' : ' + Txt);
    If Btns = mbYesNoCancel Then MsgBox := cmNo Else If Btns = mbYesNo Then MsgBox := cmNo
    Else MsgBox := cmOK;
    Exit;
  End;
  TxInit(Lines);
  WrapText(Txt, 52, Lines);
  W := 20;
  For K := 0 To Lines.N - 1 Do W := MaxI(W, TxLen(Lines, K) + 6);
  If Btns = mbYesNoCancel Then W := MaxI(W, 44) Else W := MaxI(W, 34);
  H := Lines.N + 6;
  DlgPush;
  DlgBegin(W, H, Title, 'AIDE');
  For K := 0 To Lines.N - 1 Do Dummy := AddCtl(ckStatic, 3, 2 + K, TxLen(Lines, K), 1, TxGet(Lines, K));
  Case Btns Of
    mbOK : NB := 1;
    mbOKCancel, mbYesNo : NB := 2;
  Else
    NB := 3;
  End;
  BX := (W - NB * 12 + 2) Div 2;
  R := H - 3;
  Case Btns Of
    mbOK : Dummy := AddButton(BX, R, 10, '  ~O~K  ', cmOK, True);
    mbOKCancel :
      Begin
        Dummy := AddButton(BX, R, 10, '  ~O~K  ', cmOK, True);
        Dummy := AddButton(BX + 12, R, 10, '~A~nnuler', cmCancel, False);
      End;
    mbYesNo :
      Begin
        Dummy := AddButton(BX, R, 10, '  ~O~ui  ', cmYes, True);
        Dummy := AddButton(BX + 12, R, 10, '  ~N~on  ', cmNo, False);
      End;
    mbYesNoCancel :
      Begin
        Dummy := AddButton(BX, R, 10, '  ~O~ui  ', cmYes, True);
        Dummy := AddButton(BX + 12, R, 10, '  ~N~on  ', cmNo, False);
        Dummy := AddButton(BX + 24, R, 10, '~A~nnuler', cmCancel, False);
      End;
  End;
  MsgBox := DlgExec;
  DlgEnd;
  DlgPop;
  TxClear(Lines);
End;

Procedure ErrorBox(Txt : String);
Begin
  Dummy := MsgBox(Txt, 'Erreur', mbOK);
End;

Procedure InfoBox(Txt : String);
Begin
  Dummy := MsgBox(Txt, 'Information', mbOK);
End;

{ saisie d'une valeur : faux si annule }
Function InputBox(Title, Lbl : String; Var S : String; MaxLen : LongInt; HelpId : String) : Boolean;
Var I : LongInt;
Begin
  InputBox := False;
  If TestMode Then Exit;
  DlgPush;
  DlgBegin(50, 9, Title, HelpId);
  I := AddInputL(3, 2, 44, Lbl, S, MaxLen);
  Dummy := AddButton(10, 5, 12, '  ~O~K  ', cmOK, True);
  Dummy := AddButton(26, 5, 12, '~A~nnuler', cmCancel, False);
  SetFocus(I);
  If DlgExec = cmOK Then
  Begin
    S := Ctl[I].Text;
    InputBox := True;
  End;
  DlgEnd;
  DlgPop;
End;

{ ==================================================================== }
{ Partie 11 - Boites de fichiers et de repertoires                     }
{ ==================================================================== }

Var
  LKind : Array[0..MaxLItem - 1] Of Byte;     { 0 fichier, 1 repertoire, 2 unite, 3 parent }
  LSize, LTime : Array[0..MaxLItem - 1] Of LongInt;
  DlgDir : String;                             { repertoire de la boite de fichiers }
  OpenMask : String;

Procedure LClear;
Begin
  NLItem := 0;
End;

Procedure LAdd(S : String; Kind, Sz, Tm : LongInt);
Begin
  If NLItem >= MaxLItem Then Exit;
  LItems[NLItem] := S; LKind[NLItem] := Kind; LSize[NLItem] := Sz; LTime[NLItem] := Tm;
  Inc(NLItem);
End;

Procedure LSwap(I, J : LongInt);
Var S : String[80]; B : Byte; V : LongInt;
Begin
  S := LItems[I]; LItems[I] := LItems[J]; LItems[J] := S;
  B := LKind[I]; LKind[I] := LKind[J]; LKind[J] := B;
  V := LSize[I]; LSize[I] := LSize[J]; LSize[J] := V;
  V := LTime[I]; LTime[I] := LTime[J]; LTime[J] := V;
End;

{ tri de Shell des elements [A, B] par nom }
Procedure LSort(A, B : LongInt);
Var Gap, I, J : LongInt;
Begin
  Gap := (B - A + 1) Div 2;
  While Gap > 0 Do
  Begin
    For I := A + Gap To B Do
    Begin
      J := I - Gap;
      While (J >= A) And (UpStr(LItems[J]) > UpStr(LItems[J + Gap])) Do
      Begin
        LSwap(J, J + Gap);
        J := J - Gap;
      End;
    End;
    Gap := Gap Div 2;
  End;
End;

{ liste des fichiers (masque) puis des repertoires et des unites }
Procedure ReadDir(Dir, Mask : String; WithFiles : Boolean);
Var SR : SearchRec; F0, D0 : LongInt; C : Char;
Begin
  LClear;
  Dir := AddSlash(Dir);
  If WithFiles Then
  Begin
    FindFirst(Dir + '*.*', AnyFile, SR);
    While DosError = 0 Do
    Begin
      If ((SR.Attr And (Directory Or VolumeID)) = 0) And WildMatch(Mask, SR.Name) Then
        LAdd(UpStr(SR.Name), 0, SR.Size, SR.Time);
      FindNext(SR);
    End;
    LSort(0, NLItem - 1);
  End;
  D0 := NLItem;
  If Length(Dir) > 3 Then LAdd('..\', 3, 0, 0);
  F0 := NLItem;
  FindFirst(Dir + '*.*', Directory, SR);
  While DosError = 0 Do
  Begin
    If ((SR.Attr And Directory) <> 0) And (SR.Name <> '.') And (SR.Name <> '..') Then
      LAdd(UpStr(SR.Name) + '\', 1, 0, SR.Time);
    FindNext(SR);
  End;
  LSort(F0, NLItem - 1);
  For C := 'C' To 'H' Do
    If DirExists(C + ':\') Then LAdd(C + ':\', 2, 0, 0);
  If D0 = 0 Then ;
End;

Function FmtTime(T : LongInt) : String;
Var DT : DateTime; S : String;
Begin
  UnpackTime(T, DT);
  S := IStrW(DT.Day, 2) + '/' + Copy(IStr(100 + DT.Month), 2, 2) + '/' + IStr(DT.Year) + ' ' +
       IStrW(DT.Hour, 2) + ':' + Copy(IStr(100 + DT.Min), 2, 2);
  FmtTime := S;
End;

{ boite Ouvrir / Enregistrer sous ; Mode 0 ouvrir (Ouvrir, Remplacer),
  1 enregistrer ; rend cmOK, cmReplaceBtn ou cmCancel, Name = chemin }
Function FileDialog(Title : String; Var Name : String; Mode : LongInt; HelpId : String) : LongInt;
Var IIn, ILst, IInfo1, IInfo2, R, K : LongInt; T, Mask, Full : String; Done : Boolean;

  Procedure Refresh;
  Begin
    ReadDir(DlgDir, Mask, True);
    Ctl[ILst].Value := 0; Ctl[ILst].Top := 0;
  End;

  Procedure Info;
  Var V : LongInt;
  Begin
    Ctl[IInfo1].Text := PadR(' ' + AddSlash(DlgDir) + Mask, Ctl[IInfo1].W);
    V := Ctl[ILst].Value;
    If (V >= 0) And (V < NLItem) Then
    Begin
      If LKind[V] = 0 Then
        Ctl[IInfo2].Text := PadR(' ' + PadR(LItems[V], 14) + IStrW(LSize[V], 10) + '   ' + FmtTime(LTime[V]), Ctl[IInfo2].W)
      Else If LKind[V] = 2 Then Ctl[IInfo2].Text := PadR(' ' + LItems[V] + Acc('   unit^e'), Ctl[IInfo2].W)
      Else Ctl[IInfo2].Text := PadR(' ' + LItems[V] + Acc('   r^epertoire'), Ctl[IInfo2].W);
    End
    Else Ctl[IInfo2].Text := Spaces(Ctl[IInfo2].W);
  End;

  { choix d'un element : repertoire -> y aller ; fichier -> fin }
  Function Pick(V : LongInt) : Boolean;
  Begin
    Pick := False;
    If (V < 0) Or (V >= NLItem) Then Exit;
    Case LKind[V] Of
      0 :
        Begin
          Name := AddSlash(DlgDir) + LItems[V];
          Pick := True;
        End;
      1 : Begin DlgDir := AddSlash(DlgDir) + Copy(LItems[V], 1, Length(LItems[V]) - 1); Refresh; End;
      2 : Begin DlgDir := LItems[V]; Refresh; End;
      3 :
        Begin
          T := DlgDir;
          If T[Length(T)] = '\' Then T := Copy(T, 1, Length(T) - 1);
          DlgDir := DirOf(T);
          Refresh;
        End;
    End;
    Ctl[IIn].Text := Mask; Ctl[IIn].SelAll := True; Ctl[IIn].CurPos := Length(Mask);
  End;

  { texte de la ligne de saisie : masque, repertoire ou fichier }
  Function Accept : Boolean;
  Var P : String;
  Begin
    Accept := False;
    T := Trim(Ctl[IIn].Text);
    If T = '' Then Exit;
    If (Pos('*', T) > 0) Or (Pos('?', T) > 0) Then
    Begin
      If DirOf(T) <> '' Then
      Begin
        P := DirOf(T);
        If (Length(P) >= 2) And (P[2] = ':') Then DlgDir := FullPath(P)
        Else DlgDir := FullPath(AddSlash(DlgDir) + P);
      End;
      Mask := NameOf(T);
      Refresh;
      Ctl[IIn].Text := Mask; Ctl[IIn].SelAll := True; Ctl[IIn].CurPos := Length(Mask);
      Exit;
    End;
    If (Length(T) >= 2) And (T[2] = ':') Or (Copy(T, 1, 1) = '\') Then Full := FullPath(T)
    Else Full := FullPath(AddSlash(DlgDir) + T);
    If DirExists(Full) Then
    Begin
      DlgDir := Full;
      Refresh;
      Ctl[IIn].Text := Mask; Ctl[IIn].SelAll := True; Ctl[IIn].CurPos := Length(Mask);
      Exit;
    End;
    If (ExtOf(Full) = '') And (Pos('.', NameOf(Full)) = 0) Then Full := Full + '.PAS';
    Name := Full;
    Accept := True;
  End;

Begin
  FileDialog := cmCancel;
  If DlgDir = '' Then DlgDir := CurDir;
  Mask := OpenMask;
  If Name <> '' Then
  Begin
    If (Pos('*', Name) > 0) Or (Pos('?', Name) > 0) Then Mask := NameOf(Name)
    Else If Mode = 1 Then Mask := NameOf(Name);
    If DirOf(Name) <> '' Then DlgDir := FullPath(DirOf(Name));
  End;
  DlgBegin(66, 20, Title, HelpId);
  IIn := AddInputL(3, 2, 46, '~N~om', Mask, 79);
  ILst := AddList(3, 6, 47, 9, 3, True);
  Dummy := AddLabel(3, 5, '~F~ichiers', ILst);
  If Mode = 0 Then
  Begin
    Dummy := AddButton(52, 3, 12, '~O~uvrir', cmOK, True);
    Dummy := AddButton(52, 6, 12, '~R~emplacer', cmReplaceBtn, False);
    Dummy := AddButton(52, 9, 12, 'Annuler', cmCancel, False);
    Dummy := AddButton(52, 12, 12, 'Aide', cmHelpBtn, False);
  End
  Else
  Begin
    Dummy := AddButton(52, 3, 12, '~O~K', cmOK, True);
    Dummy := AddButton(52, 6, 12, 'Annuler', cmCancel, False);
    Dummy := AddButton(52, 9, 12, 'Aide', cmHelpBtn, False);
  End;
  IInfo1 := AddCtl(ckStatic, 2, 17, 62, 1, '');
  IInfo2 := AddCtl(ckStatic, 2, 18, 62, 1, '');
  Refresh;
  SetFocus(IIn);
  Done := False;
  Repeat
    Info;
    { panneau d'information en cyan }
    R := DlgExec;
    Case R Of
      cmCancel : Done := True;
      cmHelpBtn : ShowHelpTopic(HelpId);
      cmListSel :
        If (Ctl[ILst].Value < NLItem) And (LKind[Ctl[ILst].Value] = 0) Then
        Begin
          Ctl[IIn].Text := LItems[Ctl[ILst].Value]; Ctl[IIn].SelAll := True;
          Ctl[IIn].CurPos := Length(Ctl[IIn].Text);
        End;
      cmListEnter :
        If Pick(Ctl[ILst].Value) Then
        Begin
          FileDialog := cmOK;
          Done := True;
        End;
      cmOK, cmReplaceBtn :
        Begin
          If DFocus = ILst Then
          Begin
            If Pick(Ctl[ILst].Value) Then
            Begin
              FileDialog := R;
              Done := True;
            End;
          End
          Else If Accept Then
          Begin
            FileDialog := R;
            Done := True;
          End;
        End;
    End;
  Until Done;
  K := 0;
  DlgEnd;
  OpenMask := Mask;
End;

{ boite Changer de repertoire }
Function ChDirDialog : Boolean;
Var IIn, ILst, R, K, V : LongInt; Orig, T, P : String; Done : Boolean;

  Procedure Tree;
  Var Parts : Array[0..31] Of String[80]; NP, J, I : LongInt; S, Acc0 : String; SR : SearchRec; C : Char;
      D0 : LongInt;
  Begin
    LClear;
    For C := 'C' To 'H' Do
      If DirExists(C + ':\') Then LAdd(C + ':\', 2, 0, 0);
    S := AddSlash(DlgDir);
    NP := 0;
    Acc0 := Copy(S, 1, 3);
    LAdd('  ' + Acc0, 3, 0, 0);
    LTime[NLItem - 1] := 3;
    I := 4;
    Parts[0] := Acc0;
    While I <= Length(S) Do
    Begin
      J := I;
      While (J <= Length(S)) And (S[J] <> '\') Do Inc(J);
      Inc(NP);
      Acc0 := Acc0 + Copy(S, I, J - I) + '\';
      Parts[NP] := Acc0;
      LAdd(Spaces(2 + NP * 2) + Copy(S, I, J - I), 3, 0, Length(Acc0));
      I := J + 1;
    End;
    { chemin complet de chaque element : LTime = longueur du prefixe de S }
    D0 := NLItem;
    FindFirst(S + '*.*', Directory, SR);
    While DosError = 0 Do
    Begin
      If ((SR.Attr And Directory) <> 0) And (SR.Name <> '.') And (SR.Name <> '..') Then
        LAdd(Spaces(4 + NP * 2) + UpStr(SR.Name), 1, 0, 0);
      FindNext(SR);
    End;
    LSort(D0, NLItem - 1);
  End;

  Function PathOf(V : LongInt) : String;
  Var S : String;
  Begin
    PathOf := '';
    If (V < 0) Or (V >= NLItem) Then Exit;
    S := AddSlash(DlgDir);
    Case LKind[V] Of
      2 : PathOf := LItems[V];
      3 : PathOf := Copy(S, 1, LTime[V]);
      1 : PathOf := S + Trim(LItems[V]);
    End;
  End;

Begin
  ChDirDialog := False;
  Orig := CurDir;
  DlgDir := Orig;
  DlgBegin(54, 19, 'Changer de r^epertoire', 'CMD_CHDIR');
  IIn := AddInputL(3, 2, 34, '~N~om du r^epertoire', Orig, 79);
  ILst := AddList(3, 6, 34, 10, 1, True);
  Dummy := AddLabel(3, 5, '~A~rborescence', ILst);
  Dummy := AddButton(40, 3, 12, '  ~O~K  ', cmOK, True);
  Dummy := AddButton(40, 6, 12, '~C~hdir', cmChdirBtn, False);
  Dummy := AddButton(40, 9, 12, '~R~etour', cmRevertBtn, False);
  Dummy := AddButton(40, 12, 12, 'Aide', cmHelpBtn, False);
  Tree;
  For K := 0 To NLItem - 1 Do If (LKind[K] = 3) And (LTime[K] = Length(AddSlash(DlgDir))) Then Ctl[ILst].Value := K;
  SetFocus(IIn);
  Done := False;
  Repeat
    R := DlgExec;
    Case R Of
      cmCancel : Done := True;
      cmHelpBtn : ShowHelpTopic('CMD_CHDIR');
      cmListSel :
        Begin
          Ctl[IIn].Text := PathOf(Ctl[ILst].Value);
          Ctl[IIn].SelAll := True; Ctl[IIn].CurPos := Length(Ctl[IIn].Text);
        End;
      cmRevertBtn :
        Begin
          DlgDir := Orig; Tree;
          Ctl[IIn].Text := Orig; Ctl[IIn].SelAll := True;
        End;
      cmListEnter, cmChdirBtn, cmOK :
        Begin
          If (R = cmOK) And (DFocus <> ILst) Then T := Trim(Ctl[IIn].Text)
          Else If (R = cmChdirBtn) And (DFocus <> ILst) Then T := Trim(Ctl[IIn].Text)
          Else T := PathOf(Ctl[ILst].Value);
          If T <> '' Then
          Begin
            If (Length(T) >= 2) And (T[2] = ':') Then P := FullPath(T) Else P := FullPath(AddSlash(DlgDir) + T);
            If DirExists(P) Then
            Begin
              DlgDir := P;
              If R = cmOK Then
              Begin
                {$I-} ChDir(P); {$I+}
                V := IOResult;
                If V = 0 Then
                Begin
                  ChDirDialog := True;
                  Done := True;
                End
                Else ErrorBox(Acc('Impossible de changer de r^epertoire : ') + P);
              End
              Else
              Begin
                Tree;
                Ctl[IIn].Text := P; Ctl[IIn].SelAll := True;
                For K := 0 To NLItem - 1 Do If (LKind[K] = 3) And (LTime[K] = Length(AddSlash(DlgDir))) Then Ctl[ILst].Value := K;
              End;
            End
            Else ErrorBox(Acc('R^epertoire introuvable : ') + P);
          End;
        End;
    End;
  Until Done;
  DlgEnd;
End;

{ ==================================================================== }
{ Partie 12 - Recherche et remplacement (expressions regulieres)       }
{ ==================================================================== }
{ Expressions regulieres a la GREP (celles de l'editeur de TP7) :
    ^  debut de ligne      $  fin de ligne        .  un caractere
    *  zero ou plus        +  un ou plus          ?  zero ou un
    [abc] [a-z] [^0-9]  ensemble                  \c caractere c
  Les correspondances se font ligne par ligne. }

Const
  MaxTok = 80;
  tkChar = 1; tkAny = 2; tkSet = 3; tkBol = 4; tkEol = 5;

Type
  TCharSet = Set Of Char;

Var
  RxKind, RxRep : Array[0..MaxTok - 1] Of Byte;
  RxCh : Array[0..MaxTok - 1] Of Char;
  RxSet : Array[0..MaxTok - 1] Of TCharSet;
  RxN : LongInt;
  RxOk : Boolean;
  RxErr : String;
  RxIgnCase : Boolean;
  RxSubj : String;

Function RxCompile(P : String; IgnCase : Boolean) : Boolean;
Var K : LongInt; C, C2, Lo : Char; Neg : Boolean; S : TCharSet;
Begin
  RxN := 0; RxOk := False; RxErr := '';
  RxIgnCase := IgnCase;
  RxCompile := False;
  K := 1;
  While K <= Length(P) Do
  Begin
    If RxN >= MaxTok Then
    Begin
      RxErr := Acc('Expression trop longue');
      Exit;
    End;
    RxRep[RxN] := 0;
    C := P[K];
    If (C = '^') And (K = 1) Then RxKind[RxN] := tkBol
    Else If (C = '$') And (K = Length(P)) Then RxKind[RxN] := tkEol
    Else If C = '.' Then RxKind[RxN] := tkAny
    Else If C = '[' Then
    Begin
      Inc(K);
      Neg := False;
      If (K <= Length(P)) And (P[K] = '^') Then
      Begin
        Neg := True;
        Inc(K);
      End;
      S := [];
      If (K <= Length(P)) And (P[K] = ']') Then
      Begin
        S := [']'];
        Inc(K);
      End;
      While (K <= Length(P)) And (P[K] <> ']') Do
      Begin
        C := P[K];
        If (C = '\') And (K < Length(P)) Then
        Begin
          Inc(K);
          C := P[K];
        End;
        If (K + 2 <= Length(P)) And (P[K + 1] = '-') And (P[K + 2] <> ']') Then
        Begin
          C2 := P[K + 2];
          For Lo := C To C2 Do S := S + [Lo];
          K := K + 3;
        End
        Else
        Begin
          S := S + [C];
          Inc(K);
        End;
      End;
      If K > Length(P) Then
      Begin
        RxErr := Acc('] manquant');
        Exit;
      End;
      If IgnCase Then
        For Lo := 'A' To 'Z' Do
        Begin
          If Lo In S Then S := S + [LoCase(Lo)];
          If LoCase(Lo) In S Then S := S + [Lo];
        End;
      If Neg Then RxSet[RxN] := [#0..#255] - S Else RxSet[RxN] := S;
      RxKind[RxN] := tkSet;
    End
    Else If (C = '*') Or (C = '+') Or (C = '?') Then
    Begin
      If (RxN = 0) Or (RxKind[RxN - 1] In [tkBol, tkEol]) Or (RxRep[RxN - 1] <> 0) Then
      Begin
        RxErr := Acc('R^ep^etition sans objet : ') + C;
        Exit;
      End;
      If C = '*' Then RxRep[RxN - 1] := 1 Else If C = '+' Then RxRep[RxN - 1] := 2 Else RxRep[RxN - 1] := 3;
      Inc(K);
      Continue;
    End
    Else
    Begin
      If (C = '\') And (K < Length(P)) Then
      Begin
        Inc(K);
        C := P[K];
      End;
      RxKind[RxN] := tkChar;
      If IgnCase Then RxCh[RxN] := UpCase(C) Else RxCh[RxN] := C;
    End;
    Inc(RxN);
    Inc(K);
  End;
  RxOk := True;
  RxCompile := True;
End;

Function RxOne(T, P : LongInt) : Boolean; Register;
Var C : Char;
Begin
  RxOne := False;
  If P > Length(RxSubj) Then Exit;
  C := RxSubj[P];
  Case RxKind[T] Of
    tkAny : RxOne := True;
    tkChar : If RxIgnCase Then RxOne := UpCase(C) = RxCh[T] Else RxOne := C = RxCh[T];
    tkSet : RxOne := C In RxSet[T];
  End;
End;

{ correspondance des jetons T.. a partir de la position P ; rend la
  position qui suit la correspondance, 0 si aucune }
Function RxHere(T, P : LongInt) : LongInt; Register;
Var Q, R, Mn : LongInt;
Begin
  RxHere := 0;
  If T >= RxN Then
  Begin
    RxHere := P;
    Exit;
  End;
  Case RxKind[T] Of
    tkBol :
      Begin
        If P = 1 Then RxHere := RxHere(T + 1, P);
        Exit;
      End;
    tkEol :
      Begin
        If P = Length(RxSubj) + 1 Then RxHere := P;
        Exit;
      End;
  End;
  If RxRep[T] = 0 Then
  Begin
    If RxOne(T, P) Then RxHere := RxHere(T + 1, P + 1);
    Exit;
  End;
  { repetition gloutonne avec retour arriere }
  Q := P;
  While RxOne(T, Q) Do Inc(Q);
  If RxRep[T] = 3 Then Q := MinI(Q, P + 1);
  If RxRep[T] = 2 Then Mn := P + 1 Else Mn := P;
  While Q >= Mn Do
  Begin
    R := RxHere(T + 1, Q);
    If R > 0 Then
    Begin
      RxHere := R;
      Exit;
    End;
    Dec(Q);
  End;
End;

{ premiere correspondance dans S a partir de From (1..) ; Len = longueur }
Function RxFind(Const S : String; From : LongInt; Var Len : LongInt) : LongInt;
Var P, E : LongInt;
Begin
  RxFind := 0;
  RxSubj := S;
  For P := From To Length(S) + 1 Do
  Begin
    E := RxHere(0, P);
    If E > 0 Then
    Begin
      Len := E - P;
      RxFind := P;
      Exit;
    End;
    If (RxN > 0) And (RxKind[0] = tkBol) Then Exit;
  End;
End;

{ recherche simple (ou expression) dans une ligne a partir de From ;
  respecte les options (casse, mots entiers) }
Var
  FPat : String;               { texte cherche (majuscules sans la casse) }

Procedure FindPrep;
Begin
  If FindCase Then FPat := FindStr Else FPat := UpStr(FindStr);
End;

{ S : adresse de la ligne (lue en place, sans la copie d'un parametre
  Const String) ; FindPrep doit avoir ete appele (SearchDoc) }
Function FindInLine(S : PStr; From : LongInt; Var Len : LongInt) : LongInt; Register;
Var P, K, N : LongInt; F1 : Char; Ok : Boolean;
Begin
  FindInLine := 0;
  If FindRegex Then
  Begin
    P := From;
    While P <= Ord(S^[0]) + 1 Do
    Begin
      K := RxFind(S^, P, Len);
      If K = 0 Then Exit;
      Ok := True;
      If FindWhole Then
      Begin
        If (K > 1) And IsIdCh(S^[K - 1]) Then Ok := False;
        If (K + Len <= Ord(S^[0])) And IsIdCh(S^[K + Len]) Then Ok := False;
      End;
      If Ok And ((Len > 0) Or (RxN > 0)) Then
      Begin
        FindInLine := K;
        Exit;
      End;
      P := K + 1;
    End;
    Exit;
  End;
  If Ord(FindStr[0]) = 0 Then Exit;
  { comparaison sur place : FPat (FindStr, en majuscules sans la casse)
    est prepare par FindPrep ; sans la casse, chaque caractere de la
    ligne passe par la table ChUp (= UpCase), au lieu de copier la ligne
    en majuscules (UpStr) a chaque appel (demande 351) }
  Len := Ord(FPat[0]);
  N := Ord(S^[0]);
  F1 := FPat[1];
  P := From;
  While P + Len - 1 <= N Do
  Begin
    If FindCase Then Ok := S^[P] = F1 Else Ok := ChUp[Ord(S^[P])] = F1;
    If Ok Then
    Begin
      K := 2;
      If FindCase Then
        While (K <= Len) And (S^[P + K - 1] = FPat[K]) Do Inc(K)
      Else
        While (K <= Len) And (ChUp[Ord(S^[P + K - 1])] = FPat[K]) Do Inc(K);
      Ok := K > Len;
      If Ok And FindWhole Then
      Begin
        { comme avant : caracteres de la ligne en majuscules sans la casse }
        If FindCase Then
        Begin
          If (P > 1) And ChId[Ord(S^[P - 1])] Then Ok := False;
          If (P + Len <= N) And ChId[Ord(S^[P + Len])] Then Ok := False;
        End
        Else
        Begin
          If (P > 1) And ChId[Ord(ChUp[Ord(S^[P - 1])])] Then Ok := False;
          If (P + Len <= N) And ChId[Ord(ChUp[Ord(S^[P + Len])])] Then Ok := False;
        End;
      End;
      If Ok Then
      Begin
        FindInLine := P;
        Exit;
      End;
    End;
    Inc(P);
  End;
End;

{ recherche dans le document D a partir de (L, C) ; en arriere : la
  correspondance qui commence avant (L, C). Bornes : la portee. Rend vrai
  et (FL, FC, FLen) si trouve. }
Function SearchDoc(D, L, C : LongInt; Back : Boolean; Var FL, FC, FLen : LongInt) : Boolean;
Var SL, SC, EL, EC, I, P, Len, Best, BestLen, From : LongInt; S : String; Q : PStr;
Begin
  SearchDoc := False;
  FindPrep;
  If FindBlock And HasBlock(D) Then
  Begin
    SL := Docs[D].BBL; SC := Docs[D].BBC; EL := Docs[D].BEL; EC := Docs[D].BEC;
  End
  Else
  Begin
    SL := 0; SC := 0; EL := DN(D) - 1; EC := DLen(D, EL);
  End;
  If Not Back Then
  Begin
    If PosLess(L, C, SL, SC) Then
    Begin
      L := SL; C := SC;
    End;
    I := L;
    While I <= EL Do
    Begin
      { ligne lue en place ; copiee seulement si la portee la coupe }
      Q := DLineP(D, I);
      If (I = EL) And (EC < Length(Q^)) Then
      Begin
        S := Copy(Q^, 1, EC);
        Q := @S;
      End;
      If I = L Then From := C + 1 Else From := 1;
      If (I = SL) And (From < SC + 1) Then From := SC + 1;
      P := FindInLine(Q, From, Len);
      If P > 0 Then
      Begin
        FL := I; FC := P - 1; FLen := Len;
        SearchDoc := True;
        Exit;
      End;
      Inc(I);
    End;
  End
  Else
  Begin
    If PosLess(EL, EC, L, C) Then
    Begin
      L := EL; C := EC;
    End;
    I := L;
    While I >= SL Do
    Begin
      Q := DLineP(D, I);
      If (I = EL) And (EC < Length(Q^)) Then
      Begin
        S := Copy(Q^, 1, EC);
        Q := @S;
      End;
      If (I = SL) Then From := SC + 1 Else From := 1;
      Best := 0; BestLen := 0;
      Repeat
        P := FindInLine(Q, From, Len);
        If (P > 0) And ((I <> L) Or (P - 1 < C)) Then
        Begin
          Best := P; BestLen := Len;
          From := P + 1;
        End
        Else P := 0;
      Until P = 0;
      If Best > 0 Then
      Begin
        FL := I; FC := Best - 1; FLen := BestLen;
        SearchDoc := True;
        Exit;
      End;
      Dec(I);
    End;
  End;
End;

Procedure AddHist(S : String);
Var K, J : LongInt;
Begin
  If S = '' Then Exit;
  For K := 0 To NFindHist - 1 Do
    If FindHist[K] = S Then
    Begin
      For J := K To NFindHist - 2 Do FindHist[J] := FindHist[J + 1];
      Dec(NFindHist);
      Break;
    End;
  If NFindHist >= MaxHist Then
  Begin
    For J := 0 To MaxHist - 2 Do FindHist[J] := FindHist[J + 1];
    NFindHist := MaxHist - 1;
  End;
  FindHist[NFindHist] := S;
  Inc(NFindHist);
End;

{ mot sous le curseur (texte propose dans Chercher) }
Function WordAt(D, L, C : LongInt) : String;
Var S : String; A, B : LongInt;
Begin
  WordAt := '';
  If (D < 0) Or (L >= DN(D)) Then Exit;
  S := DLine(D, L);
  If C >= Length(S) Then C := Length(S) - 1;
  If C < 0 Then Exit;
  If Not IsIdCh(S[C + 1]) Then
  Begin
    If (C > 0) And IsIdCh(S[C]) Then Dec(C) Else Exit;
  End;
  A := C + 1;
  While (A > 1) And IsIdCh(S[A - 1]) Do Dec(A);
  B := C + 1;
  While (B < Length(S)) And IsIdCh(S[B + 1]) Do Inc(B);
  WordAt := Copy(S, A, B - A + 1);
End;

{ fleche bas dans une ligne de saisie : historique ; la boite l'ouvre
  par le bouton historique ; ici, liste dans une petite boite }
Function PickHist(Var S : String) : Boolean;
Var I, K, R : LongInt;
Begin
  PickHist := False;
  If NFindHist = 0 Then Exit;
  DlgPush;
  DlgBegin(44, 14, 'Historique', 'CMD_CHERCHER');
  LClear;
  For K := NFindHist - 1 DownTo 0 Do LAdd(FindHist[K], 0, 0, 0);
  I := AddList(2, 2, 40, 8, 1, True);
  Dummy := AddButton(8, 11, 12, '  ~O~K  ', cmOK, True);
  Dummy := AddButton(24, 11, 12, 'Annuler', cmCancel, False);
  SetFocus(I);
  Repeat
    R := DlgExec;
  Until R <> cmListSel;
  If (R = cmOK) Or (R = cmListEnter) Then
  Begin
    S := LItems[Ctl[I].Value];
    PickHist := True;
  End;
  DlgEnd;
  DlgPop;
End;

{ boite Chercher (Repl = faux) ou Remplacer ; rend cmOK, cmChangeAll ou
  cmCancel }
Function FindDialog(Repl : Boolean) : LongInt;
Var IF0, IR, IOpt, IDir, IScope, IOrg, R, H, BY : LongInt; S : String;
Begin
  If Repl Then H := 19 Else H := 16;
  If Repl Then DlgBegin(56, H, 'Remplacer', 'CMD_REMPLACER')
  Else DlgBegin(56, H, 'Chercher', 'CMD_CHERCHER');
  IF0 := AddInputL(3, 2, 48, '~T~exte ^a chercher', FindStr, 80);
  If Repl Then IR := AddInputL(3, 4, 48, '~N~ouveau texte', ReplStr, 80) Else IR := -1;
  If Repl Then BY := 7 Else BY := 5;
  IOpt := AddCluster(ckCheck, 3, BY, 26, 'Options', 0);
  AddItemTo(IOpt, '~M~ajuscules/minuscules');
  AddItemTo(IOpt, 'Mots ~e~ntiers seulement');
  AddItemTo(IOpt, 'E~x~pression r^eguli^gre');
  If Repl Then AddItemTo(IOpt, '~D~emander avant');
  Ctl[IOpt].Value := Ord(FindCase) Or (Ord(FindWhole) Shl 1) Or (Ord(FindRegex) Shl 2) Or (Ord(FindPrompt) Shl 3);
  IDir := AddCluster(ckRadio, 31, BY, 22, 'Direction', Ord(FindBack));
  AddItemTo(IDir, 'En ~a~vant');
  AddItemTo(IDir, 'En a~r~ri^gre');
  If Repl Then BY := BY + 6 Else BY := BY + 5;
  IScope := AddCluster(ckRadio, 3, BY - 1, 26, 'Port^ee', Ord(FindBlock));
  AddItemTo(IScope, '~G~lobale');
  AddItemTo(IScope, 'Te~x~te choisi');
  IOrg := AddCluster(ckRadio, 31, BY - 1, 22, 'Origine', Ord(FindEntire));
  AddItemTo(IOrg, 'Depuis le ~c~urseur');
  AddItemTo(IOrg, 'Toute la ~p~ort^ee');
  If Repl Then
  Begin
    Dummy := AddButton(3, H - 3, 12, '  ~O~K  ', cmOK, True);
    Dummy := AddButton(16, H - 3, 15, 'Tout ~c~hanger', cmChangeAll, False);
    Dummy := AddButton(32, H - 3, 11, 'Annuler', cmCancel, False);
    Dummy := AddButton(44, H - 3, 9, 'Aide', cmHelpBtn, False);
  End
  Else
  Begin
    Dummy := AddButton(8, H - 3, 12, '  ~O~K  ', cmOK, True);
    Dummy := AddButton(22, H - 3, 12, 'Annuler', cmCancel, False);
    Dummy := AddButton(36, H - 3, 12, 'Aide', cmHelpBtn, False);
  End;
  SetFocus(IF0);
  DlgHint := Acc('Fl^eche bas dans le texte : historique   Entr^ee : chercher');
  Repeat
    R := DlgExec;
    If R = cmHelpBtn Then
    Begin
      If Repl Then ShowHelpTopic('CMD_REMPLACER') Else ShowHelpTopic('CMD_CHERCHER');
    End;
    If (R = cmInputChg) And (DFocus = IF0) Then
    Begin
      S := Ctl[IF0].Text;
      If PickHist(S) Then
      Begin
        Ctl[IF0].Text := S; Ctl[IF0].CurPos := Length(S); Ctl[IF0].SelAll := True;
      End;
    End;
    If (R = cmOK) Or (R = cmChangeAll) Then
    Begin
      If Ctl[IOpt].Value And 4 <> 0 Then
        If Not RxCompile(Ctl[IF0].Text, (Ctl[IOpt].Value And 1) = 0) Then
        Begin
          ErrorBox(Acc('Expression r^eguli^gre incorrecte : ') + RxErr);
          R := 0;
        End;
      If Ctl[IF0].Text = '' Then R := 0;
    End;
  Until (R = cmOK) Or (R = cmChangeAll) Or (R = cmCancel);
  If R <> cmCancel Then
  Begin
    FindStr := Ctl[IF0].Text;
    If IR >= 0 Then ReplStr := Ctl[IR].Text;
    FindCase := (Ctl[IOpt].Value And 1) <> 0;
    FindWhole := (Ctl[IOpt].Value And 2) <> 0;
    FindRegex := (Ctl[IOpt].Value And 4) <> 0;
    If Repl Then FindPrompt := (Ctl[IOpt].Value And 8) <> 0;
    FindBack := Ctl[IDir].Value = 1;
    FindBlock := Ctl[IScope].Value = 1;
    FindEntire := Ctl[IOrg].Value = 1;
    AddHist(FindStr);
  End;
  DlgEnd;
  FindDialog := R;
  S := '';
End;

{ ==================================================================== }
{ Partie 13 - Commandes de l'editeur                                   }
{ ==================================================================== }

Var
  PrefixKey : Char;            { #0, 'K', 'Q', 'O' (Ctrl+K, Ctrl+Q, Ctrl+O) }
  LiteralNext : Boolean;       { Ctrl+P : caractere suivant tel quel }
  LineSaveD, LineSaveL : LongInt;
  LineSaveS : String;
  DragW, DragKind, DragX, DragY : LongInt;  { 1 selection, 2 deplacement, 3 taille }

Procedure ShowHelpWord(W : String); Forward;

Function EdRows(W : LongInt) : LongInt; Register;
Begin
  EdRows := MaxI(1, Wins[W].Y2 - Wins[W].Y1 - 1);
End;

Function EdCols(W : LongInt) : LongInt; Register;
Begin
  EdCols := MaxI(1, Wins[W].X2 - Wins[W].X1 - 1);
End;

{ garder le curseur visible dans la fenetre W }
Procedure TrackCursor(W : LongInt);
Var D, R, C : LongInt;
Begin
  If (W < 0) Or (Wins[W].Kind <> wkEdit) Then Exit;
  D := Wins[W].Doc;
  If Docs[D].CL >= DN(D) Then Docs[D].CL := DN(D) - 1;
  If Docs[D].CL < 0 Then Docs[D].CL := 0;
  If Docs[D].CC < 0 Then Docs[D].CC := 0;
  If Docs[D].CC > MaxLineLen - 1 Then Docs[D].CC := MaxLineLen - 1;
  R := EdRows(W); C := EdCols(W);
  If Docs[D].CL < Docs[D].TopL Then Docs[D].TopL := Docs[D].CL;
  If Docs[D].CL >= Docs[D].TopL + R Then Docs[D].TopL := Docs[D].CL - R + 1;
  If Docs[D].TopL > MaxI(0, DN(D) - 1) Then Docs[D].TopL := MaxI(0, DN(D) - 1);
  If Docs[D].TopL < 0 Then Docs[D].TopL := 0;
  If Docs[D].CC < Docs[D].LeftC Then Docs[D].LeftC := Docs[D].CC;
  If Docs[D].CC >= Docs[D].LeftC + C Then Docs[D].LeftC := Docs[D].CC - C + 1;
End;

{ centrer la ligne du curseur (aller a une erreur, a une ligne) }
Procedure CenterCursor(W : LongInt);
Var D : LongInt;
Begin
  If (W < 0) Or (Wins[W].Kind <> wkEdit) Then Exit;
  D := Wins[W].Doc;
  Docs[D].TopL := MaxI(0, Docs[D].CL - EdRows(W) Div 2);
  TrackCursor(W);
End;

Function HasTab(S : PStr) : Boolean; Register;
Var K, N : LongInt;
Begin
  HasTab := False;
  N := Ord(S^[0]);
  For K := 1 To N Do
    If S^[K] = #9 Then
    Begin
      HasTab := True;
      Exit;
    End;
End;

Function ExpandTabs(Const S : String; TS : LongInt) : String;
Var R : String; K : LongInt;
Begin
  If Pos(#9, S) = 0 Then
  Begin
    ExpandTabs := S;
    Exit;
  End;
  If TS < 1 Then TS := 8;
  R := '';
  For K := 1 To Length(S) Do
    If S[K] = #9 Then
    Begin
      Repeat
        If Length(R) < 255 Then R := R + ' ';
      Until (Length(R) Mod TS = 0) Or (Length(R) >= 255);
    End
    Else If Length(R) < 255 Then R := R + S[K];
  ExpandTabs := R;
End;

{ remplissage optimal : espaces de tete en tabulations }
Function CompressLead(Const S : String; TS : LongInt) : String;
Var N, K : LongInt; R : String;
Begin
  N := 0;
  While (N < Length(S)) And (S[N + 1] = ' ') Do Inc(N);
  If (N < TS) Or (TS < 2) Then
  Begin
    CompressLead := S;
    Exit;
  End;
  R := '';
  For K := 1 To N Div TS Do R := R + #9;
  R := R + Spaces(N Mod TS) + Copy(S, N + 1, 255);
  CompressLead := R;
End;

Function Indent(Const S : String) : LongInt;
Var N : LongInt;
Begin
  N := 0;
  While (N < Length(S)) And (S[N + 1] = ' ') Do Inc(N);
  If N = Length(S) Then N := -1;    { ligne vide ou blanche }
  Indent := N;
End;

{ indentation de la premiere ligne non blanche au-dessus de L }
Function PrevIndent(D, L : LongInt) : LongInt;
Var I, N : LongInt;
Begin
  PrevIndent := 0;
  For I := L DownTo 0 Do
  Begin
    N := Indent(DLine(D, I));
    If N >= 0 Then
    Begin
      PrevIndent := N;
      Exit;
    End;
  End;
End;

Procedure BeginCmd;
Begin
  Inc(UndoGroup);
End;

Procedure SaveLineFor(D : LongInt);
Begin
  If (LineSaveD <> D) Or (LineSaveL <> Docs[D].CL) Then
  Begin
    LineSaveD := D;
    LineSaveL := Docs[D].CL;
    LineSaveS := DLine(D, Docs[D].CL);
  End;
End;

Procedure GotoPos(D, L, C : LongInt); Register;
Begin
  Docs[D].LastPosL := Docs[D].CL; Docs[D].LastPosC := Docs[D].CC;
  Docs[D].CL := MaxI(0, MinI(L, DN(D) - 1));
  Docs[D].CC := MaxI(0, MinI(C, MaxLineLen - 1));
End;

Procedure WordLeft(D : LongInt);
Var S : String; C : LongInt;
Begin
  C := Docs[D].CC;
  S := DLine(D, Docs[D].CL);
  If C > Length(S) Then C := Length(S);
  If C = 0 Then
  Begin
    If Docs[D].CL > 0 Then
    Begin
      Dec(Docs[D].CL);
      Docs[D].CC := DLen(D, Docs[D].CL);
    End;
    Exit;
  End;
  While (C > 0) And Not IsIdCh(S[C]) Do Dec(C);
  While (C > 0) And IsIdCh(S[C]) Do Dec(C);
  Docs[D].CC := C;
End;

Procedure WordRight(D : LongInt);
Var S : String; C : LongInt;
Begin
  C := Docs[D].CC;
  S := DLine(D, Docs[D].CL);
  If C >= Length(S) Then
  Begin
    If Docs[D].CL < DN(D) - 1 Then
    Begin
      Inc(Docs[D].CL);
      S := DLine(D, Docs[D].CL);
      C := 0;
      While (C < Length(S)) And (S[C + 1] = ' ') Do Inc(C);
      Docs[D].CC := C;
    End;
    Exit;
  End;
  While (C < Length(S)) And IsIdCh(S[C + 1]) Do Inc(C);
  While (C < Length(S)) And Not IsIdCh(S[C + 1]) Do Inc(C);
  Docs[D].CC := C;
End;

{ ---- presse-papiers (document 0) ---- }

{ ajoute T au presse-papiers et le choisit (comme TP7 : le presse-papiers
  garde les copies precedentes, le bloc marque la derniere) }
Procedure ClipPut(Var T : TText);
Var L, C, EL, EC : LongInt;
Begin
  L := DN(0) - 1; C := DLen(0, L);
  If (L > 0) Or (C > 0) Then
  Begin
    If InsBreak(0, L, C) Then ;
    L := L + 1; C := 0;
  End;
  If InsText(0, L, C, T, False) Then
  Begin
    TextEnd(T, L, C, EL, EC);
    SetBlock(0, L, C, EL, EC);
    Docs[0].CL := EL; Docs[0].CC := EC;
  End;
  Docs[0].Modified := False;
End;

Function BlockText(D : LongInt; Var T : TText) : Boolean;
Begin
  BlockText := False;
  If Not HasBlock(D) Then Exit;
  GetRange(D, Docs[D].BBL, Docs[D].BBC, Docs[D].BEL, Docs[D].BEC, T);
  BlockText := True;
End;

Procedure EdCopy(D : LongInt);
Var T : TText;
Begin
  TxInit(T);
  If BlockText(D, T) Then
  Begin
    If D <> 0 Then ClipPut(T);
  End;
  TxClear(T);
End;

Function EdDelBlock(D : LongInt) : Boolean;
Begin
  EdDelBlock := False;
  If Not HasBlock(D) Then Exit;
  BeginCmd;
  If DelText(D, Docs[D].BBL, Docs[D].BBC, Docs[D].BEL, Docs[D].BEC) Then
  Begin
    Docs[D].CL := Docs[D].BBL; Docs[D].CC := Docs[D].BBC;
    Docs[D].BHidden := True;
    EdDelBlock := True;
  End
  Else StatusErr := Acc('Ligne trop longue (255 caract^gres au plus)');
  UpdModified(D);
End;

Procedure EdCut(D : LongInt);
Begin
  If Not HasBlock(D) Then Exit;
  EdCopy(D);
  If EdDelBlock(D) Then ;
End;

{ insere T au curseur ; le texte insere devient le bloc }
Procedure EdInsertText(D : LongInt; Var T : TText);
Var L, C, EL, EC : LongInt;
Begin
  BeginCmd;
  L := Docs[D].CL; C := Docs[D].CC;
  If InsText(D, L, C, T, False) Then
  Begin
    TextEnd(T, L, C, EL, EC);
    SetBlock(D, L, C, EL, EC);
    If Not OptPersistent Then Docs[D].BHidden := True;
  End
  Else StatusErr := Acc('Ligne trop longue (255 caract^gres au plus)');
  UpdModified(D);
End;

Procedure EdPaste(D : LongInt);
Var T : TText;
Begin
  TxInit(T);
  If Not BlockText(0, T) Then TxCopy(Docs[0].T, T);
  If (T.N > 1) Or (TxLen(T, 0) > 0) Then
  Begin
    { coller remplace le bloc si les blocs ne sont pas persistants }
    If (Not OptPersistent) And HasBlock(D) Then If EdDelBlock(D) Then ;
    EdInsertText(D, T);
  End;
  TxClear(T);
End;

{ Ctrl+K C : copier le bloc au curseur }
Procedure EdCopyBlock(D : LongInt);
Var T : TText;
Begin
  If Not HasBlock(D) Then Exit;
  If InBlock(D, Docs[D].CL, Docs[D].CC) Then Exit;
  TxInit(T);
  If BlockText(D, T) Then EdInsertText(D, T);
  TxClear(T);
  Docs[D].BHidden := False;
End;

{ Ctrl+K V : deplacer le bloc au curseur }
Procedure EdMoveBlock(D : LongInt);
Var T : TText; L, C, EL, EC, G : LongInt;
Begin
  If Not HasBlock(D) Then Exit;
  If InBlock(D, Docs[D].CL, Docs[D].CC) Then Exit;
  TxInit(T);
  If BlockText(D, T) Then
  Begin
    BeginCmd;
    G := UndoGroup;
    L := Docs[D].CL; C := Docs[D].CC;
    { la position du curseur glisse avec la suppression du bloc }
    AdjDel(L, C, Docs[D].BBL, Docs[D].BBC, Docs[D].BEL, Docs[D].BEC);
    If DelText(D, Docs[D].BBL, Docs[D].BBC, Docs[D].BEL, Docs[D].BEC) Then
    Begin
      UndoGroup := G;
      If InsText(D, L, C, T, False) Then
      Begin
        TextEnd(T, L, C, EL, EC);
        SetBlock(D, L, C, EL, EC);
        Docs[D].CL := L; Docs[D].CC := C;
      End;
    End;
    UpdModified(D);
  End;
  TxClear(T);
End;

{ Ctrl+K I / Ctrl+K U : decaler les lignes du bloc }
Procedure EdIndentBlock(D, Dir : LongInt);
Var L, L2, N : LongInt; S : String;
Begin
  If Not HasBlock(D) Then Exit;
  BeginCmd;
  L2 := Docs[D].BEL;
  If (Docs[D].BEC = 0) And (L2 > Docs[D].BBL) Then Dec(L2);
  For L := Docs[D].BBL To L2 Do
  Begin
    S := DLine(D, L);
    If Dir > 0 Then
    Begin
      If (S <> '') And (Length(S) < MaxLineLen) Then If InsStr(D, L, 0, ' ', False) Then ;
    End
    Else
    Begin
      N := 0;
      If (S <> '') And (S[1] = ' ') Then N := 1;
      If N > 0 Then If DelText(D, L, 0, L, N) Then ;
    End;
  End;
  UpdModified(D);
End;

{ Ctrl+K T : choisir le mot du curseur }
Procedure EdMarkWord(D : LongInt);
Var S : String; A, B, C : LongInt;
Begin
  S := DLine(D, Docs[D].CL);
  C := Docs[D].CC;
  If C >= Length(S) Then C := Length(S) - 1;
  If C < 0 Then Exit;
  If Not IsIdCh(S[C + 1]) Then
  Begin
    { mot suivant }
    While (C < Length(S)) And Not IsIdCh(S[C + 1]) Do Inc(C);
    If C >= Length(S) Then Exit;
  End;
  A := C;
  While (A > 0) And IsIdCh(S[A]) Do Dec(A);
  B := C;
  While (B < Length(S)) And IsIdCh(S[B + 1]) Do Inc(B);
  SetBlock(D, Docs[D].CL, A, Docs[D].CL, B);
End;

Procedure EdMarkLine(D : LongInt);
Begin
  If Docs[D].CL < DN(D) - 1 Then SetBlock(D, Docs[D].CL, 0, Docs[D].CL + 1, 0)
  Else SetBlock(D, Docs[D].CL, 0, Docs[D].CL, DLen(D, Docs[D].CL));
End;

{ ---- frappe et effacement ---- }

Procedure EdTypeChar(D : LongInt; Ch : Char);
Var L, C : LongInt; NewG : Boolean; U : PUndo;
Begin
  L := Docs[D].CL; C := Docs[D].CC;
  SaveLineFor(D);
  If (Not OptPersistent) And HasBlock(D) Then
  Begin
    If EdDelBlock(D) Then ;
    L := Docs[D].CL; C := Docs[D].CC;
  End;
  { nouveau groupe d'annulation sauf si la frappe continue la precedente }
  NewG := True;
  If OptGroupUndo And OptInsert And (Docs[D].UPos > 0) And (Docs[D].UPos = Docs[D].UN) Then
  Begin
    U := UndoAt(D, Docs[D].UPos - 1);
    If (U^.Op = 1) And U^.Typing And (U^.T.N = 1) And (U^.L = L) And (U^.C + TxLen(U^.T, 0) = C) Then NewG := False;
  End;
  If NewG Then BeginCmd;
  If (Not OptInsert) And (C < DLen(D, L)) Then
  Begin
    If DelText(D, L, C, L, C + 1) Then ;
    UndoAt(D, Docs[D].UPos - 1)^.Typing := True;
  End
  Else If MaxI(DLen(D, L), C) >= MaxLineLen Then
  Begin
    StatusErr := Acc('Ligne trop longue (255 caract^gres au plus)');
    Beep;
    Exit;
  End;
  If InsStr(D, L, C, Ch, True) Then Docs[D].CC := C + 1;
  UpdModified(D);
End;

Procedure EdEnter(D : LongInt);
Var L, C, N : LongInt; S : String;
Begin
  BeginCmd;
  L := Docs[D].CL; C := Docs[D].CC;
  S := DLine(D, L);
  If C > Length(S) Then C := Length(S);
  N := 0;
  If OptAutoIndent Then
  Begin
    N := Indent(S);
    If N < 0 Then N := MinI(Docs[D].CC, PrevIndent(D, L));
    If N > C Then N := C;
  End;
  If InsBreak(D, L, C) Then
  Begin
    Docs[D].CL := L + 1; Docs[D].CC := 0;
    { espaces de tete deplaces avec le reste de la ligne : retires }
    S := DLine(D, L + 1);
    C := 0;
    While (C < Length(S)) And (S[C + 1] = ' ') Do Inc(C);
    If C > 0 Then If DelText(D, L + 1, 0, L + 1, C) Then ;
    If (N > 0) And (DLine(D, L + 1) <> '') Then
    Begin
      If InsStr(D, L + 1, 0, Spaces(N), False) Then ;
    End;
    Docs[D].CC := N;
  End;
  UpdModified(D);
End;

Procedure EdBackspace(D : LongInt);
Var L, C, N, P : LongInt; S : String;
Begin
  L := Docs[D].CL; C := Docs[D].CC;
  If (Not OptPersistent) And HasBlock(D) Then
  Begin
    If EdDelBlock(D) Then ;
    Exit;
  End;
  SaveLineFor(D);
  S := DLine(D, L);
  If C > Length(S) Then
  Begin
    Docs[D].CC := C - 1;
    Exit;
  End;
  If C > 0 Then
  Begin
    BeginCmd;
    N := 1;
    If OptBackUnindent And (Trim(Copy(S, 1, C)) = '') Then
    Begin
      { revenir a l'indentation precedente plus petite }
      P := 0;
      For N := L - 1 DownTo 0 Do
      Begin
        P := Indent(DLine(D, N));
        If (P >= 0) And (P < C) Then Break;
        P := 0;
      End;
      If P < 0 Then P := 0;
      N := C - P;
      If N < 1 Then N := 1;
    End;
    If DelText(D, L, C - N, L, C) Then Docs[D].CC := C - N;
  End
  Else If L > 0 Then
  Begin
    BeginCmd;
    P := DLen(D, L - 1);
    If DelText(D, L - 1, P, L, 0) Then
    Begin
      Docs[D].CL := L - 1; Docs[D].CC := P;
    End
    Else StatusErr := Acc('Ligne trop longue (255 caract^gres au plus)');
  End;
  UpdModified(D);
End;

Procedure EdDelete(D : LongInt);
Var L, C : LongInt;
Begin
  L := Docs[D].CL; C := Docs[D].CC;
  If (Not OptPersistent) And HasBlock(D) Then
  Begin
    If EdDelBlock(D) Then ;
    Exit;
  End;
  SaveLineFor(D);
  BeginCmd;
  If C < DLen(D, L) Then
  Begin
    If DelText(D, L, C, L, C + 1) Then ;
  End
  Else If L < DN(D) - 1 Then
  Begin
    { joindre la ligne suivante (completee par des espaces) }
    If C > DLen(D, L) Then If InsStr(D, L, DLen(D, L), Spaces(C - DLen(D, L)), False) Then ;
    If Not DelText(D, L, DLen(D, L), L + 1, 0) Then StatusErr := Acc('Ligne trop longue (255 caract^gres au plus)');
  End;
  UpdModified(D);
End;

Procedure EdDelWord(D : LongInt);
Var L, C, E : LongInt; S : String;
Begin
  L := Docs[D].CL; C := Docs[D].CC;
  S := DLine(D, L);
  If C >= Length(S) Then
  Begin
    EdDelete(D);
    Exit;
  End;
  BeginCmd;
  E := C;
  If IsIdCh(S[E + 1]) Then
    While (E < Length(S)) And IsIdCh(S[E + 1]) Do Inc(E)
  Else If S[E + 1] <> ' ' Then Inc(E);
  While (E < Length(S)) And (S[E + 1] = ' ') Do Inc(E);
  If DelText(D, L, C, L, E) Then ;
  UpdModified(D);
End;

Procedure EdDelLine(D : LongInt);
Var L : LongInt;
Begin
  BeginCmd;
  L := Docs[D].CL;
  If L < DN(D) - 1 Then
  Begin
    If DelText(D, L, 0, L + 1, 0) Then ;
  End
  Else If DelText(D, L, 0, L, DLen(D, L)) Then ;
  Docs[D].CC := 0;
  UpdModified(D);
End;

Procedure EdDelEol(D : LongInt);
Begin
  BeginCmd;
  If Docs[D].CC < DLen(D, Docs[D].CL) Then
    If DelText(D, Docs[D].CL, Docs[D].CC, Docs[D].CL, DLen(D, Docs[D].CL)) Then ;
  UpdModified(D);
End;

{ Ctrl+Q L : retablir la ligne }
Procedure EdRestoreLine(D : LongInt);
Var L : LongInt;
Begin
  If (LineSaveD <> D) Or (LineSaveL <> Docs[D].CL) Then Exit;
  L := Docs[D].CL;
  If DLine(D, L) = LineSaveS Then Exit;
  BeginCmd;
  If DelText(D, L, 0, L, DLen(D, L)) Then
    If InsStr(D, L, 0, LineSaveS, False) Then ;
  UpdModified(D);
End;

Procedure EdTab(D : LongInt);
Var L, C, T, I : LongInt; S, P : String;
Begin
  L := Docs[D].CC; C := L;
  T := 0;
  { tabulation intelligente : debut du mot suivant de la ligne non blanche
    precedente }
  For I := Docs[D].CL - 1 DownTo 0 Do
  Begin
    P := DLine(D, I);
    If Trim(P) = '' Then Continue;
    T := C;
    While (T < Length(P)) And (P[T + 1] <> ' ') Do Inc(T);
    While (T < Length(P)) And (P[T + 1] = ' ') Do Inc(T);
    If T >= Length(P) Then T := 0;
    Break;
  End;
  If T <= C Then T := ((C Div OptTabSize) + 1) * OptTabSize;
  If T > MaxLineLen - 1 Then Exit;
  If OptInsert Then
  Begin
    S := DLine(D, Docs[D].CL);
    If (C >= Length(S)) Then Docs[D].CC := T
    Else If Length(S) + T - C <= MaxLineLen Then
    Begin
      BeginCmd;
      If InsStr(D, Docs[D].CL, C, Spaces(T - C), False) Then Docs[D].CC := T;
      UpdModified(D);
    End;
  End
  Else Docs[D].CC := T;
End;

{ Ctrl+Q [ et Ctrl+Q ] : parenthese, crochet ou accolade correspondante }
Procedure EdMatchPair(D : LongInt; Fwd : Boolean);
Var L, C, Dep, Dir : LongInt; S : String; Op, Cl, Ch : Char;
Begin
  S := DLine(D, Docs[D].CL);
  C := Docs[D].CC;
  If C >= Length(S) Then Exit;
  Ch := S[C + 1];
  Case Ch Of
    '(' : Begin Op := '('; Cl := ')'; Dir := 1; End;
    '[' : Begin Op := '['; Cl := ']'; Dir := 1; End;
    '{' : Begin Op := '{'; Cl := '}'; Dir := 1; End;
    ')' : Begin Op := '('; Cl := ')'; Dir := -1; End;
    ']' : Begin Op := '['; Cl := ']'; Dir := -1; End;
    '}' : Begin Op := '{'; Cl := '}'; Dir := -1; End;
  Else
    Exit;
  End;
  If Fwd And (Dir < 0) Then Exit;
  If (Not Fwd) And (Dir > 0) Then Exit;
  L := Docs[D].CL;
  Dep := 0;
  Repeat
    If (C >= 0) And (C < Length(S)) Then
    Begin
      If S[C + 1] = Op Then Inc(Dep)
      Else If S[C + 1] = Cl Then Dec(Dep);
      If Dep = 0 Then
      Begin
        GotoPos(D, L, C);
        Exit;
      End;
    End;
    C := C + Dir;
    If C < 0 Then
    Begin
      Dec(L);
      If L < 0 Then Exit;
      S := DLine(D, L);
      C := Length(S) - 1;
    End
    Else If C >= Length(S) Then
    Begin
      Inc(L);
      If L >= DN(D) Then Exit;
      S := DLine(D, L);
      C := 0;
      If Length(S) = 0 Then C := -1 + 0;
    End;
  Until False;
End;

{ ---- documents : nouveau, ouvrir, enregistrer, fermer ---- }

Function FreeDoc : LongInt;
Var D : LongInt;
Begin
  FreeDoc := -1;
  For D := 1 To MaxDoc - 1 Do
    If Not Docs[D].Used Then
    Begin
      FreeDoc := D;
      Exit;
    End;
End;

Function DocCount : LongInt;
Var D, N : LongInt;
Begin
  N := 0;
  For D := 1 To MaxDoc - 1 Do If Docs[D].Used Then Inc(N);
  DocCount := N;
End;

Function DocOfFile(N : String) : LongInt;
Var D : LongInt;
Begin
  DocOfFile := -1;
  N := UpStr(N);
  For D := 1 To MaxDoc - 1 Do
    If Docs[D].Used And (UpStr(Docs[D].FileName) = N) Then
    Begin
      DocOfFile := D;
      Exit;
    End;
End;

Procedure ResetSyn(D : LongInt);
Begin
  StValid[D] := 0;
End;

{ nouvelle fenetre d'edition (decalee comme dans TP7) }
Function NewEditWin(D : LongInt) : LongInt;
Var N, X, Y : LongInt;
Begin
  N := 0;
  For X := 0 To MaxWin - 1 Do If Wins[X].Used And (Wins[X].Kind = wkEdit) Then Inc(N);
  X := N Mod 12; Y := DeskTop + N Mod 8;
  If DeskBot - Y < 6 Then Y := DeskTop;
  NewEditWin := NewWin(wkEdit, D, X, Y, ScrW - 1, DeskBot);
End;

Function NewDoc : LongInt;
Var D : LongInt;
Begin
  NewDoc := -1;
  D := FreeDoc;
  If D < 0 Then
  Begin
    ErrorBox(Acc('Trop de fichiers ouverts (64 au plus).'));
    Exit;
  End;
  DocInit(D);
  ResetSyn(D);
  Docs[D].NoName := 'NONAME' + Copy(IStr(100 + NoNameCnt Mod 100), 2, 2) + '.PAS';
  Inc(NoNameCnt);
  If NewEditWin(D) < 0 Then
  Begin
    DocFree(D);
    ErrorBox(Acc('Trop de fen^xtres ouvertes.'));
    Exit;
  End;
  NewDoc := D;
End;

Procedure RecentRemove(N : String);
Var K, J : LongInt;
Begin
  K := 0;
  While K < NRecent Do
    If UpStr(Recent[K]) = UpStr(N) Then
    Begin
      For J := K To NRecent - 2 Do
      Begin
        Recent[J] := Recent[J + 1]; RecentL[J] := RecentL[J + 1];
      End;
      Dec(NRecent);
    End
    Else Inc(K);
End;

Procedure RecentAdd(N : String; L : LongInt);
Var J : LongInt;
Begin
  If N = '' Then Exit;
  RecentRemove(N);
  If NRecent >= MaxRecent Then NRecent := MaxRecent - 1;
  For J := NRecent DownTo 1 Do
  Begin
    Recent[J] := Recent[J - 1]; RecentL[J] := RecentL[J - 1];
  End;
  Recent[0] := N; RecentL[0] := L;
  Inc(NRecent);
End;

{ document NONAME vide et intact (remplace par le premier fichier ouvert) }
Function IsBlankDoc(D : LongInt) : Boolean;
Begin
  IsBlankDoc := (D > 0) And Docs[D].Used And (Docs[D].FileName = '') And Not Docs[D].Modified And
                (DN(D) = 1) And (DLen(D, 0) = 0) And (Docs[D].UN = 0);
End;

{ ouvre un fichier (ou active sa fenetre) ; rend le document }
Function OpenFile(N : String; Line : LongInt) : LongInt;
Var D, W, K, Cut, AW : LongInt; T : TText;
Begin
  OpenFile := -1;
  N := FullPath(N);
  D := DocOfFile(N);
  If D > 0 Then
  Begin
    ActivateWin(WinOfDoc(D));
    OpenFile := D;
    Exit;
  End;
  AW := ActiveWin;
  D := FreeDoc;
  If D < 0 Then
  Begin
    ErrorBox(Acc('Trop de fichiers ouverts (64 au plus).'));
    Exit;
  End;
  DocInit(D);
  ResetSyn(D);
  Docs[D].FileName := N;
  Cut := 0;
  If FileExists(N) Then
  Begin
    TxInit(T);
    Cut := LoadText(N, T);
    If Cut < 0 Then
    Begin
      DocFree(D);
      ErrorBox(Acc('Impossible de lire ') + N);
      Exit;
    End;
    TxClear(Docs[D].T);
    Docs[D].T := T;
    { tabulations : la ligne est examinee en place, copiee seulement si
      elle en contient }
    For K := 0 To DN(D) - 1 Do
      If HasTab(PStr(RdL(Docs[D].T.A + K * 4))) Then TxSet(Docs[D].T, K, ExpandTabs(DLine(D, K), OptTabSize));
  End;
  { la fenetre NONAME vide prend la place }
  If (AW >= 0) And (Wins[AW].Kind = wkEdit) And IsBlankDoc(Wins[AW].Doc) Then
  Begin
    DocFree(Wins[AW].Doc);
    Wins[AW].Doc := D;
    W := AW;
  End
  Else W := NewEditWin(D);
  If W < 0 Then
  Begin
    DocFree(D);
    ErrorBox(Acc('Trop de fen^xtres ouvertes.'));
    Exit;
  End;
  If Line > 0 Then
  Begin
    Docs[D].CL := MinI(Line, DN(D) - 1);
    CenterCursor(W);
  End;
  RecentRemove(N);
  If Cut > 0 Then
    InfoBox(IStr(Cut) + Acc(' ligne(s) de plus de 255 caract^gres ont ^et^e coup^ees.'));
  OpenFile := D;
End;

Function DocSaveAs(D : LongInt) : Boolean; Forward;

{ enregistrement d'un document ; faux si annule ou erreur }
Function DocSave(D : LongInt) : Boolean;
Var T : TText; K : LongInt; B : String; F : File;
Begin
  DocSave := False;
  If D <= 0 Then Exit;
  If Docs[D].FileName = '' Then
  Begin
    DocSave := DocSaveAs(D);
    Exit;
  End;
  If OptBackup And FileExists(Docs[D].FileName) Then
  Begin
    B := ChangeExt(Docs[D].FileName, '.BAK');
    EraseFile(B);
    Assign(F, Docs[D].FileName);
    {$I-} Rename(F, B); {$I+}
    If IOResult <> 0 Then ;
  End;
  If OptUseTabs Then
  Begin
    TxInit(T);
    TxCopy(Docs[D].T, T);
    For K := 0 To T.N - 1 Do TxSet(T, K, CompressLead(TxGet(T, K), OptTabSize));
    If Not SaveText(Docs[D].FileName, T) Then
    Begin
      TxClear(T);
      ErrorBox(Acc('Erreur d''^ecriture : ') + Docs[D].FileName);
      Exit;
    End;
    TxClear(T);
  End
  Else If Not SaveText(Docs[D].FileName, Docs[D].T) Then
  Begin
    ErrorBox(Acc('Erreur d''^ecriture : ') + Docs[D].FileName);
    Exit;
  End;
  Docs[D].SaveUPos := Docs[D].UPos;
  Docs[D].Modified := False;
  DocSave := True;
End;

Function DocSaveAs(D : LongInt) : Boolean;
Var N : String; K : LongInt;
Begin
  DocSaveAs := False;
  If D <= 0 Then Exit;
  N := Docs[D].FileName;
  If N = '' Then N := Docs[D].NoName;
  If FileDialog('Enregistrer le fichier sous', N, 1, 'CMD_ENREG') <> cmOK Then Exit;
  N := FullPath(N);
  K := DocOfFile(N);
  If (K > 0) And (K <> D) Then
  Begin
    ErrorBox(N + Acc(' est d^ej^a ouvert dans une autre fen^xtre.'));
    Exit;
  End;
  If FileExists(N) And (UpStr(N) <> UpStr(Docs[D].FileName)) Then
    If MsgBox(N + Acc(' existe d^ej^a. Le remplacer ?'), 'Confirmation', mbYesNo) <> cmYes Then Exit;
  { points d'arret du fichier : suivent le nouveau nom }
  For K := 0 To NBrk - 1 Do
    If (Docs[D].FileName <> '') And (BrkFile[K] = Docs[D].FileName) Then BrkFile[K] := N;
  Docs[D].FileName := N;
  ResetSyn(D);
  DocSaveAs := DocSave(D);
End;

{ demande d'enregistrer un document modifie ; faux si annule }
Function DocCanClose(D : LongInt) : Boolean;
Var R : LongInt;
Begin
  DocCanClose := True;
  If (D <= 0) Or Not Docs[D].Modified Then Exit;
  R := MsgBox(NameOf(DocTitle(D)) + Acc(' a ^et^e modifi^e. Enregistrer ?'), 'Information', mbYesNoCancel);
  If R = cmCancel Then DocCanClose := False
  Else If R = cmYes Then DocCanClose := DocSave(D);
End;

Function CloseWin(W : LongInt) : Boolean;
Var D : LongInt;
Begin
  CloseWin := False;
  If (W < 0) Or Not Wins[W].Used Then Exit;
  If Wins[W].Kind = wkEdit Then
  Begin
    D := Wins[W].Doc;
    If D > 0 Then
    Begin
      If Not DocCanClose(D) Then Exit;
      If Docs[D].FileName <> '' Then RecentAdd(Docs[D].FileName, Docs[D].CL);
      DocFree(D);
    End;
  End;
  CloseWinRaw(W);
  CloseWin := True;
End;

Function SaveAllDocs : Boolean;
Var D : LongInt;
Begin
  SaveAllDocs := True;
  For D := 1 To MaxDoc - 1 Do
    If Docs[D].Used And Docs[D].Modified Then
      If Not DocSave(D) Then
      Begin
        SaveAllDocs := False;
        Exit;
      End;
End;

{ ---- Ctrl+K R / Ctrl+K W : lire et ecrire un bloc ---- }

Procedure EdReadBlock(D : LongInt);
Var N : String; T : TText; K : LongInt;
Begin
  N := '*.PAS';
  If FileDialog('Lire un bloc', N, 0, 'CMD_BLOCS') = cmCancel Then Exit;
  TxInit(T);
  If LoadText(N, T) < 0 Then
  Begin
    ErrorBox(Acc('Impossible de lire ') + N);
    TxClear(T);
    Exit;
  End;
  For K := 0 To T.N - 1 Do TxSet(T, K, ExpandTabs(TxGet(T, K), OptTabSize));
  EdInsertText(D, T);
  Docs[D].BHidden := False;
  TxClear(T);
End;

Procedure EdWriteBlock(D : LongInt);
Var N : String; T : TText;
Begin
  If Not HasBlock(D) Then Exit;
  N := '*.PAS';
  If FileDialog(Acc('^Ecrire le bloc'), N, 1, 'CMD_BLOCS') <> cmOK Then Exit;
  If FileExists(N) Then
    If MsgBox(N + Acc(' existe d^ej^a. Le remplacer ?'), 'Confirmation', mbYesNo) <> cmYes Then Exit;
  TxInit(T);
  If BlockText(D, T) Then
    If Not SaveText(N, T) Then ErrorBox(Acc('Erreur d''^ecriture : ') + N);
  TxClear(T);
End;

{ impression : PRN ou fichier }
Procedure PrintDoc(D : LongInt; BlockOnly : Boolean);
Var F : Text; T : TText; K, R : LongInt; N : String;
Begin
  If D < 0 Then Exit;
  TxInit(T);
  If BlockOnly And HasBlock(D) Then
  Begin
    If BlockText(D, T) Then ;
  End
  Else TxCopy(Docs[D].T, T);
  If PrnDest = 1 Then N := PrnFile Else N := 'PRN';
  Assign(F, N);
  {$I-} Rewrite(F); {$I+}
  R := IOResult;
  If R <> 0 Then
  Begin
    ErrorBox(Acc('Impossible d''ouvrir ') + N + Acc(' (Fichier, Configuration de l''imprimante).'));
    TxClear(T);
    Exit;
  End;
  For K := 0 To T.N - 1 Do
  Begin
    {$I-} WriteLn(F, TxGet(T, K)); {$I+}
    If IOResult <> 0 Then
    Begin
      ErrorBox(Acc('Erreur d''impression sur ') + N);
      Break;
    End;
  End;
  {$I-} Write(F, #12); Close(F); {$I+}
  If IOResult <> 0 Then ;
  StatusInfo := IStr(T.N) + Acc(' ligne(s) imprim^ee(s) sur ') + N;
  TxClear(T);
End;

{ ---- touches de l'editeur ---- }

{ deplacement avec Maj : etend le bloc depuis l'ancre }
Procedure SelStart(D : LongInt; Var E : TEvent);
Begin
  If ShiftDown(E) Then
  Begin
    If Not Docs[D].SelActive Then
    Begin
      If HasBlock(D) And (Docs[D].BEL = Docs[D].CL) And (Docs[D].BEC = Docs[D].CC) Then
      Begin
        Docs[D].SelAnchorL := Docs[D].BBL; Docs[D].SelAnchorC := Docs[D].BBC;
      End
      Else If HasBlock(D) And (Docs[D].BBL = Docs[D].CL) And (Docs[D].BBC = Docs[D].CC) Then
      Begin
        Docs[D].SelAnchorL := Docs[D].BEL; Docs[D].SelAnchorC := Docs[D].BEC;
      End
      Else
      Begin
        Docs[D].SelAnchorL := Docs[D].CL; Docs[D].SelAnchorC := Docs[D].CC;
      End;
      Docs[D].SelActive := True;
    End;
  End
  Else Docs[D].SelActive := False;
End;

Procedure SelEnd(D : LongInt; Var E : TEvent);
Begin
  If ShiftDown(E) And Docs[D].SelActive Then
  Begin
    SetBlock(D, Docs[D].SelAnchorL, Docs[D].SelAnchorC, Docs[D].CL, Docs[D].CC);
    If Not HasBlock(D) Then Docs[D].BHidden := True;
  End
  Else If (Not OptPersistent) And HasBlock(D) Then Docs[D].BHidden := True;
End;

{ touches de deplacement ; vrai si traitee }
Function EdMoveKey(W : LongInt; Var E : TEvent) : Boolean;
Var D, K, R : LongInt;
Begin
  EdMoveKey := True;
  D := Wins[W].Doc;
  K := E.Key;
  R := EdRows(W);
  { touches WordStar }
  Case K Of
    5 : K := kbUp;         { Ctrl+E }
    24 : K := kbDown;      { Ctrl+X }
    19 : K := kbLeft;      { Ctrl+S }
    4 : K := kbRight;      { Ctrl+D }
    1 : K := kbCtLeft;     { Ctrl+A }
    6 : K := kbCtRight;    { Ctrl+F }
    18 : K := kbPgUp;      { Ctrl+R }
    3 : K := kbPgDn;       { Ctrl+C }
  End;
  { les codes de touches etendues ne tiennent pas dans un ensemble }
  Begin
    If (K <> kbUp) And (K <> kbDown) And (K <> kbLeft) And (K <> kbRight) And (K <> kbHome) And
       (K <> kbEnd) And (K <> kbPgUp) And (K <> kbPgDn) And (K <> kbCtLeft) And (K <> kbCtRight) And
       (K <> kbCtHome) And (K <> kbCtEnd) And (K <> kbCtPgUp) And (K <> kbCtPgDn) And (K <> 23) And (K <> 26) Then
    Begin
      EdMoveKey := False;
      Exit;
    End;
  End;
  SelStart(D, E);
  If K = kbUp Then
  Begin
    If Docs[D].CL > 0 Then Dec(Docs[D].CL);
  End
  Else If K = kbDown Then
  Begin
    If Docs[D].CL < DN(D) - 1 Then Inc(Docs[D].CL);
  End
  Else If K = kbLeft Then
  Begin
    If Docs[D].CC > 0 Then Dec(Docs[D].CC);
  End
  Else If K = kbRight Then
  Begin
    If Docs[D].CC < MaxLineLen - 1 Then Inc(Docs[D].CC);
  End
  Else If K = kbHome Then
  Begin
    Docs[D].CC := 0;
  End
  Else If K = kbEnd Then Docs[D].CC := DLen(D, Docs[D].CL)
  Else If K = kbPgUp Then
  Begin
    Docs[D].CL := MaxI(0, Docs[D].CL - (R - 1));
    Docs[D].TopL := MaxI(0, Docs[D].TopL - (R - 1));
  End
  Else If K = kbPgDn Then
  Begin
    Docs[D].CL := MinI(DN(D) - 1, Docs[D].CL + (R - 1));
    Docs[D].TopL := MaxI(0, MinI(DN(D) - 1, Docs[D].TopL + (R - 1)));
  End
  Else If K = kbCtLeft Then WordLeft(D)
  Else If K = kbCtRight Then WordRight(D)
  Else If K = kbCtHome Then Docs[D].CL := Docs[D].TopL
  Else If K = kbCtEnd Then Docs[D].CL := MinI(DN(D) - 1, Docs[D].TopL + R - 1)
  Else If K = kbCtPgUp Then GotoPos(D, 0, 0)
  Else If K = kbCtPgDn Then GotoPos(D, DN(D) - 1, DLen(D, DN(D) - 1))
  Else If K = 23 Then
  Begin
    { Ctrl+W : defiler vers le haut }
    If Docs[D].TopL > 0 Then
    Begin
      Dec(Docs[D].TopL);
      If Docs[D].CL >= Docs[D].TopL + R Then Dec(Docs[D].CL);
    End;
  End
  Else If K = 26 Then
  Begin
    { Ctrl+Z : defiler vers le bas }
    If Docs[D].TopL < DN(D) - 1 Then
    Begin
      Inc(Docs[D].TopL);
      If Docs[D].CL < Docs[D].TopL Then Inc(Docs[D].CL);
    End;
  End;
  If Docs[D].CL >= DN(D) Then Docs[D].CL := DN(D) - 1;
  SelEnd(D, E);
  TrackCursor(W);
End;

Procedure ExecCmd(Cmd : LongInt); Forward;

{ Ctrl+K x }
Procedure EdPrefixK(W : LongInt; Ch : Char);
Var D, N : LongInt;
Begin
  D := Wins[W].Doc;
  Case UpCase(Ch) Of
    'B' :
      Begin
        If Docs[D].BHidden Then
        Begin
          Docs[D].BEL := Docs[D].CL; Docs[D].BEC := Docs[D].CC;
          If Docs[D].BEL = 0 Then ;
        End;
        Docs[D].BBL := Docs[D].CL; Docs[D].BBC := MinI(Docs[D].CC, DLen(D, Docs[D].CL));
        Docs[D].BHidden := False;
      End;
    'K' :
      Begin
        If Docs[D].BHidden Then
        Begin
          Docs[D].BBL := Docs[D].CL; Docs[D].BBC := Docs[D].CC;
        End;
        Docs[D].BEL := Docs[D].CL; Docs[D].BEC := MinI(Docs[D].CC, DLen(D, Docs[D].CL));
        Docs[D].BHidden := False;
      End;
    'T' : EdMarkWord(D);
    'L' : EdMarkLine(D);
    'C' : EdCopyBlock(D);
    'V' : EdMoveBlock(D);
    'Y' : If EdDelBlock(D) Then ;
    'H' : Docs[D].BHidden := Not Docs[D].BHidden;
    'I' : EdIndentBlock(D, 1);
    'U' : EdIndentBlock(D, -1);
    'R' : EdReadBlock(D);
    'W' : EdWriteBlock(D);
    'P' : PrintDoc(D, True);
    'S' : If DocSave(D) Then ;
    'D' : ExecCmd(cmMenuBar);
    '0'..'9' :
      Begin
        N := Ord(Ch) - 48;
        Docs[D].Marks[N] := Docs[D].CL * 256 + MinI(Docs[D].CC, 255);
        StatusInfo := Acc('Marque ') + Ch + Acc(' plac^ee');
      End;
  End;
  TrackCursor(W);
End;

{ Ctrl+Q x }
Procedure EdPrefixQ(W : LongInt; Ch : Char);
Var D, N, R : LongInt;
Begin
  D := Wins[W].Doc;
  R := EdRows(W);
  Case UpCase(Ch) Of
    'F' : ExecCmd(cmFind);
    'A' : ExecCmd(cmReplace);
    'L' : EdRestoreLine(D);
    'Y' : EdDelEol(D);
    'B' : If Not Docs[D].BHidden Then GotoPos(D, Docs[D].BBL, Docs[D].BBC);
    'K' : If Not Docs[D].BHidden Then GotoPos(D, Docs[D].BEL, Docs[D].BEC);
    'E' : Docs[D].CL := Docs[D].TopL;
    'X' : Docs[D].CL := MinI(DN(D) - 1, Docs[D].TopL + R - 1);
    'R' : GotoPos(D, 0, 0);
    'C' : GotoPos(D, DN(D) - 1, DLen(D, DN(D) - 1));
    'S' : Docs[D].CC := 0;
    'D' : Docs[D].CC := DLen(D, Docs[D].CL);
    'P' : GotoPos(D, Docs[D].LastPosL, Docs[D].LastPosC);
    'W' : ExecCmd(cmLastError);
    '[' : EdMatchPair(D, True);
    ']' : EdMatchPair(D, False);
    '0'..'9' :
      Begin
        N := Docs[D].Marks[Ord(Ch) - 48];
        If N >= 0 Then GotoPos(D, N Div 256, N Mod 256);
      End;
  End;
  TrackCursor(W);
End;

{ Ctrl+O x }
Procedure EdPrefixO(W : LongInt; Ch : Char);
Var D : LongInt;
Begin
  D := Wins[W].Doc;
  Case UpCase(Ch) Of
    'I' : Begin OptAutoIndent := Not OptAutoIndent; If OptAutoIndent Then StatusInfo := Acc('Indentation automatique') Else StatusInfo := Acc('Sans indentation automatique'); End;
    'T' : Begin OptUseTabs := Not OptUseTabs; If OptUseTabs Then StatusInfo := Acc('Tabulations ^a l''enregistrement') Else StatusInfo := Acc('Espaces ^a l''enregistrement'); End;
    'F' : Begin OptOptimalFill := Not OptOptimalFill; StatusInfo := Acc('Remplissage optimal chang^e'); End;
    'U' : Begin OptBackUnindent := Not OptBackUnindent; StatusInfo := Acc('Retour arri^gre d^esindente chang^e'); End;
    'O' : ExecCmd(cmInsertOptions);
  End;
End;

{ touche dans une fenetre d'edition ; vrai si traitee }
Function EditKey(W : LongInt; Var E : TEvent) : Boolean;
Var D, K : LongInt; Ch : Char;
Begin
  EditKey := True;
  D := Wins[W].Doc;
  K := E.Key;
  If LiteralNext Then
  Begin
    LiteralNext := False;
    If (K > 0) And (K < 256) Then
    Begin
      BeginCmd;
      EdTypeChar(D, Chr(K));
    End;
    TrackCursor(W);
    Exit;
  End;
  If PrefixKey <> #0 Then
  Begin
    Ch := #0;
    If (K > 0) And (K < 32) Then Ch := Chr(K + 64)
    Else If (K >= 32) And (K < 256) Then Ch := Chr(K);
    Case PrefixKey Of
      'K' : EdPrefixK(W, Ch);
      'Q' : EdPrefixQ(W, Ch);
      'O' : EdPrefixO(W, Ch);
    End;
    PrefixKey := #0;
    TrackCursor(W);
    Exit;
  End;
  If EdMoveKey(W, E) Then Exit;
  If (K = kbIns) And ShiftDown(E) Then EdPaste(D)
  Else If (K = kbDel) And ShiftDown(E) Then EdCut(D)
  Else If K = kbCtIns Then EdCopy(D)
  Else If K = kbCtDel Then
  Begin
    If EdDelBlock(D) Then ;
  End
  Else If (K = kbIns) Or (K = 22) Then OptInsert := Not OptInsert
  Else If (K = kbDel) Or (K = 7) Then EdDelete(D)
  Else If K = kbBack Then EdBackspace(D)
  Else If K = kbEnter Then
  Begin
    If OptInsert Then EdEnter(D)
    Else
    Begin
      { refrappe : Entree va au debut de la ligne suivante }
      If Docs[D].CL = DN(D) - 1 Then EdEnter(D)
      Else
      Begin
        Inc(Docs[D].CL);
        Docs[D].CC := MaxI(0, Indent(DLine(D, Docs[D].CL)));
      End;
    End;
  End
  Else If K = kbTab Then EdTab(D)
  Else If K = 20 Then EdDelWord(D)                        { Ctrl+T }
  Else If K = 25 Then EdDelLine(D)                        { Ctrl+Y }
  Else If K = 14 Then                                     { Ctrl+N }
  Begin
    BeginCmd;
    If InsBreak(D, Docs[D].CL, Docs[D].CC) Then ;
    UpdModified(D);
  End
  Else If K = 11 Then PrefixKey := 'K'
  Else If K = 17 Then PrefixKey := 'Q'
  Else If K = 15 Then PrefixKey := 'O'
  Else If K = 16 Then LiteralNext := True                 { Ctrl+P }
  Else If K = 12 Then ExecCmd(cmSearchAgain)              { Ctrl+L }
  Else If K = 21 Then ExecCmd(cmUndo)                     { Ctrl+U : annuler }
  Else If K = kbAlBack Then
  Begin
    If ShiftDown(E) Then ExecCmd(cmRedo) Else ExecCmd(cmUndo);
  End
  Else If (K >= 32) And (K < 256) Then
  Begin
    EdTypeChar(D, Chr(K));
  End
  Else EditKey := False;
  TrackCursor(W);
End;

{ ==================================================================== }
{ Partie 14 - Compilation (OS2PC), execution, debogage                 }
{ ==================================================================== }
{ Le texte de l'editeur (meme non enregistre) est ecrit dans
  BP$$$.PAS (repertoire temporaire) precede d'une ligne de directives
  ($R+,I-,... et $M pile,tasmin,tasmax des Options) : les numeros de
  ligne d'OS2PC sont diminues de cette ligne. OS2PC tourne en
  arriere-plan (DosExecPgm asynchrone), sa sortie standard dans
  BP$$$.OUT ; la boite Compilation suit sa progression par la memoire
  partagee \SHAREMEM\OS2PC.PRG (option -PRG). Echap l'interrompt. }

Const
  DirOffset = 1;               { ligne de directives ajoutee en tete }

Var
  CompBusy, CompCancel : Boolean;
  CompPid : LongInt;
  CompMainName, CompCurName : String;
  CompSig : String;            { options de la derniere compilation }
  CompDoc, CompEdits : LongInt;
  CompTmp : String;
  RunPid, RunKind : LongInt;   { 0 aucun, 1 PM, 2 debogueur }
  DbgSym : String;
  PendAfter : LongInt;         { 0, 1 executer, 2 deboguer apres la compilation }
  OutF : Text;

Procedure MsgClear;
Begin
  MsgN := 0; MsgCur := 0;
End;

Procedure MsgAdd(T, F : String; L, C : LongInt);
Begin
  If MsgN >= MaxMsg Then Exit;
  MsgText[MsgN] := T;
  MsgFile[MsgN] := F;
  MsgLine[MsgN] := L;
  MsgCol[MsgN] := C;
  Inc(MsgN);
End;

Function TargetName(K : LongInt) : String;
Begin
  Case K Of
    1 : TargetName := 'OS/2 LX';
    2 : TargetName := 'MS-DOS mode r'#130'el';
    3 : TargetName := 'MS-DOS mode prot'#130'g'#130;
    4 : TargetName := 'Windows 3.0';
    5 : TargetName := 'Win32';
    6 : TargetName := 'Linux 32 bits';
    7 : TargetName := 'Linux 64 bits';
    8 : TargetName := 'macOS 64 bits';
    9 : TargetName := 'macOS 64 bits ARM';
    10 : TargetName := 'Android ARM64';
  Else
    TargetName := 'OS/2 PE';
  End;
End;

Function TPVerSw(K : LongInt) : String;
Begin
  Case K Of
    1 : TPVerSw := '-tp6';
    2 : TPVerSw := '-tp55';
    3 : TPVerSw := '-tp5';
    4 : TPVerSw := '-tp4';
  Else
    TPVerSw := '-tp7';
  End;
End;

Function SwC(B : Boolean; C : Char) : String;
Begin
  If B Then SwC := C + '+' Else SwC := C + '-';
End;

{ ligne de directives ajoutee en tete du source compile (directives
  qu'OS2PC respecte : I R B Q A N G X, plus $M) }
Function DirectiveLine : String;
Var S : String;
Begin
  S := '{$' + SwC(SwA, 'A') + ',' + SwC(SwB, 'B') + ',' + SwC(SwG, 'G') + ',' + SwC(SwI, 'I') + ',' +
       SwC(SwN, 'N') + ',' + SwC(SwQ, 'Q') + ',' + SwC(SwR, 'R') + ',' + SwC(SwX, 'X') + '}';
  If (TargetKind <> 2) And (TargetKind <> 3) Then S := S + '{$M ' + IStr(StackSize) + ',' + IStr(HeapMin) + ',' + IStr(HeapMax) + '}';
  DirectiveLine := S;
End;

{ arguments d'OS2PC (sans le source et l'executable) }
Function CompilerArgs(ForDebug : Boolean) : String;
Var A : String; M : LongInt;
Begin
  A := '-v -w ';
  Case TargetKind Of
    1 : A := A + '-COS2LX ';
    2 : A := A + '-CD ';
    3 : A := A + '-CP ';
    4 : A := A + '-CW ';
    5 : A := A + '-CW32 ';
    6 : A := A + '-CLINUX32 ';
    7 : A := A + '-CLINUX64 ';
    8 : A := A + '-CMACOS64 ';
    9 : A := A + '-CMACOSARM64 ';
    10 : A := A + '-CANDROID64 ';
  End;
  A := A + TPVerSw(TPVer) + ' ';
  { mode protege du DOS : le symbole DPMI, comme le compilateur d'origine }
  If TargetKind = 3 Then
  Begin
    If CondDefs <> '' Then A := A + '-DDPMI,' + CondDefs + ' ' Else A := A + '-DDPMI ';
  End
  Else If CondDefs <> '' Then A := A + '-D' + CondDefs + ' ';
  If OptDebugInfo Then A := A + '-V ';
  M := MapKind;
  If ForDebug Then M := 3;
  Case M Of
    1 : A := A + '-GS ';
    2 : A := A + '-GP ';
    3 : A := A + '-GD ';
  End;
  { cible -CD : -I, -U et -O viennent de DosDirArgs (repertoire du source) }
  If TargetKind <> 2 Then
  Begin
    If DirInc <> '' Then A := A + '-I' + DirInc + ' ';
    If DirUnit <> '' Then A := A + '-U' + DirUnit + ' ';
    If DirObj <> '' Then A := A + '-O' + DirObj + ' ';
  End;
  CompilerArgs := A;
End;

{ cible -CD (demande 255) : le moteur DOS 16 bits d'OS2PC compile les
  unites une a une, comme Borland Pascal (le source n'est pas reuni par
  MgMerge) ; le source temporaire etant dans TempDir, les unites, les
  fichiers d'inclusion et les fichiers objets du programme sont cherches
  dans le repertoire du source, puis dans ceux d'Options, Repertoires }
Function DosDirArgs(Src : String) : String;
Var Dir, A : String;
Begin
  DosDirArgs := '';
  If TargetKind <> 2 Then Exit;
  Dir := DirOf(FullPath(Src));
  If (Length(Dir) > 3) And (Dir[Length(Dir)] = '\') Then Dir := Copy(Dir, 1, Length(Dir) - 1);
  A := '-I' + Dir;
  If DirInc <> '' Then A := A + ';' + DirInc;
  A := A + ' -U' + Dir;
  If DirUnit <> '' Then A := A + ';' + DirUnit;
  A := A + ' -O' + Dir;
  If DirObj <> '' Then A := A + ';' + DirObj;
  DosDirArgs := A + ' ';
End;

{ source a compiler : Primary = fichier principal (Make, Build,
  Executer) s'il y en a un, sinon la fenetre d'edition active }
Function SourceFor(Primary : Boolean; Var D : LongInt) : String;
Var W : LongInt;
Begin
  SourceFor := '';
  D := -1;
  If Primary And (PrimaryFile <> '') Then
  Begin
    D := DocOfFile(PrimaryFile);
    SourceFor := PrimaryFile;
    Exit;
  End;
  W := ActiveWin;
  If (W < 0) Or (Wins[W].Kind <> wkEdit) Or (Wins[W].Doc = 0) Then W := TopEditWin;
  If W < 0 Then Exit;
  D := Wins[W].Doc;
  If Docs[D].FileName <> '' Then SourceFor := Docs[D].FileName
  Else SourceFor := AddSlash(WorkDir) + Docs[D].NoName;
End;

{ executable produit pour le source Src }
Function ExeFor(Src : String) : String;
Var E, Dir : String;
Begin
  If TargetKind = 2 Then E := ChangeExt(NameOf(Src), '.EXE')
  { cibles Linux : pas d'extension, comme sous Linux ; le noyau d'OS2-Zero
    reconnait le format ELF et lance le programme par ELFRUN ; cibles
    macOS (8, et 9 : arm64, demande 253) : pas d'extension non plus,
    comme sous macOS }
  Else If TargetKind >= 6 Then E := ChangeExt(NameOf(Src), '')
  Else E := ChangeExt(NameOf(Src), '.EXE');
  If DestMemory Then Dir := TempDir
  Else If DirExe <> '' Then Dir := AddSlash(DirExe)
  Else Dir := DirOf(Src);
  If Dir = '' Then Dir := AddSlash(WorkDir);
  If Not DestMemory Then
    If Not CanReplace(Dir + E) Then
    Begin
      If CanReplace(AddSlash(WorkDir) + E) Then Dir := AddSlash(WorkDir)
      Else Dir := TempDir;
    End;
  ExeFor := Dir + E;
End;

{ ecrit le source a compiler (texte de l'editeur ou fichier) dans
  BP$$$.PAS ; faux en cas d'erreur }
{ ---- programmes a unites : fusion en un seul source pour OS2PC ----

  OS2PC compile un programme et les unites standard qu'il connait
  (System, Crt, Dos, Strings, Printer, Graph...), mais pas les unites
  du projet a partir de leur source. Comme l'EDI d'origine compilait
  chaque unite d'un Make, Boreal Pascal reunit le programme et ses unites
  dans le source temporaire (BP$$$.PAS) :

    - les unites sont trouvees comme par le navigateur : NOM.PAS dans le
      repertoire du programme (ou de l'unite qui l'utilise), dans les
      repertoires des unites et des inclusions, ou le chemin d'un
      Uses NOM In 'chemin' ; le texte vient de la fenetre d'edition si
      le fichier est ouvert, sinon du disque ;
    - ordre : une unite vient apres celles qu'elle utilise (parcours en
      profondeur des Uses de l'interface et de l'implementation) ; toutes
      les interfaces d'abord, puis toutes les implementations (une unite
      peut utiliser dans son implementation une unite qui l'utilise) ;
    - l'en-tete Unit, les mots Interface et Implementation et les
      clauses Uses sont effaces (remplaces par des espaces : les
      colonnes ne bougent pas) ; les unites standard des clauses Uses
      vont dans une seule clause Uses apres l'en-tete du programme ;
    - chaque en-tete de routine de l'interface recoit Forward (sauf
      External, Inline, Forward deja la) ;
    - la partie d'initialisation (Begin ou Initialization) devient la
      procedure BP_I_NOM, Finalization la procedure BP_F_NOM ; le corps
      du programme les appelle d'abord (BP_I__ALL), et a la fin les
      procedures de fin dans l'ordre inverse (BP_F__ALL) ;
    - un nom qualifie par une unite du projet (NOM.Ident) perd son
      prefixe ;
    - les inclusions $I relatives sont remplacees par leur chemin complet
      (le source temporaire n'est pas dans le repertoire du programme) ;
    - la compilation conditionnelle (IFDEF, IFNDEF, ELSE, ENDIF, DEFINE,
      UNDEF, y compris les DEFINE des fichiers inclus) est suivie avec les
      symboles de la cible, comme le fera OS2PC : une clause Uses d'une
      branche ecartee ne compte pas.

  Une table de segments relie chaque ligne du source fusionne a son
  fichier et a sa ligne : les messages d'OS2PC (et la ligne en rouge)
  designent l'unite en cause. Limite connue : deux unites qui declarent
  chacune un identificateur prive de meme nom (dans l'implementation)
  donnent une erreur de declaration double ; renommer l'un d'eux. }

Const
  MaxMgU = 64;                 { unites d'un programme }
  MaxMg = 200;                 { segments du source fusionne }
  MaxMgQ = 96;                 { modifications en attente sur une ligne }

Type
  TMgScan = Record
    L, C, Cm : LongInt;        { ligne (0..), colonne (1..), commentaire ouvert }
    Ln : String;               { ligne courante (non modifiee) }
    Kind : LongInt;            { 0 fin, 1 identificateur, 2 ponctuation, 3 chaine, 4 nombre }
    Tok : String;              { majuscules }
    Raw : String;              { texte d'origine }
    TL, TC, EC : LongInt;      { ligne, colonne de debut, colonne apres le jeton }
  End;

Var
  MgN : LongInt;
  MgOut, MgSrc, MgCnt, MgFil : Array[0..MaxMg - 1] Of LongInt;
  MgUN, MgNOrd : LongInt;
  MgUName : Array[0..MaxMgU - 1] Of String[63];
  MgUFile : Array[0..MaxMgU - 1] Of String;
  MgUSt : Array[0..MaxMgU - 1] Of Byte;
  MgUInit, MgUFini : Array[0..MaxMgU - 1] Of Boolean;
  MgUT, MgUUses : Array[0..MaxMgU - 1] Of TText;
  MgOrd : Array[0..MaxMgU - 1] Of LongInt;
  MgMain, MgStd, MgStdU : String;
  MgQN, MgQL : LongInt;
  MgQC1, MgQC2 : Array[0..MaxMgQ - 1] Of LongInt;
  MgQS : Array[0..MaxMgQ - 1] Of String[100];
  MgMainUL : LongInt;          { ligne du point-virgule des Uses du programme }
  MgUImplL : Array[0..MaxMgU - 1] Of LongInt;
  CompUnits, CompUnitSig : LongInt;
  { compilation conditionnelle de l'analyse }
  MgDef : Array[0..255] Of String[31];
  MgDefN, MgCondN : LongInt;
  MgCondAct, MgCondDone : Array[0..63] Of Boolean;
  MgHere : String;

Function BFindFile(N, Here, Dirs : String) : String; Forward;
Function BrDefines : String; Forward;

Function MgActive : Boolean;
Begin
  MgActive := (MgCondN = 0) Or MgCondAct[MinI(MgCondN, 64) - 1];
End;

Function MgDefIdx(Nm : String) : LongInt;
Var K : LongInt;
Begin
  MgDefIdx := -1;
  For K := 0 To MgDefN - 1 Do
    If MgDef[K] = Nm Then
    Begin
      MgDefIdx := K;
      Exit;
    End;
End;

Procedure MgDefSet(Nm : String; On : Boolean);
Var K : LongInt;
Begin
  If Nm = '' Then Exit;
  K := MgDefIdx(Nm);
  If On And (K < 0) And (MgDefN < 256) Then
  Begin
    MgDef[MgDefN] := Nm;
    Inc(MgDefN);
  End
  Else If Not On And (K >= 0) Then
  Begin
    MgDef[K] := MgDef[MgDefN - 1];
    Dec(MgDefN);
  End;
End;

Procedure MgDefReset;
Var S : String; P : LongInt;
Begin
  MgDefN := 0; MgCondN := 0;
  S := Trim(BrDefines) + ' ';
  While Trim(S) <> '' Do
  Begin
    S := Trim(S) + ' ';
    P := Pos(' ', S);
    MgDefSet(Copy(S, 1, P - 1), True);
    Delete(S, 1, P);
  End;
End;

Procedure MgIncDefs(N : String; Depth : LongInt); Forward;

{ directive D (sans l'accolade) : conditions et symboles }
Procedure MgDirective(D : String);
Var P : LongInt; Nm, Arg : String; Up : Boolean;
Begin
  D := Trim(D);
  If (D = '') Or (D[1] <> '$') Then Exit;
  Delete(D, 1, 1);
  P := 1;
  While (P <= Length(D)) And IsIdCh(D[P]) Do Inc(P);
  Nm := UpStr(Copy(D, 1, P - 1));
  Arg := Trim(Copy(D, P, 255));
  P := 1;
  While (P <= Length(Arg)) And (Arg[P] <> ' ') And (Arg[P] <> '}') Do Inc(P);
  Arg := Copy(Arg, 1, P - 1);
  Up := MgActive;
  If (Nm = 'IFDEF') Or (Nm = 'IFNDEF') Or (Nm = 'IFOPT') Or (Nm = 'IF') Then
  Begin
    If MgCondN < 64 Then
    Begin
      If Nm = 'IFDEF' Then MgCondAct[MgCondN] := Up And (MgDefIdx(UpStr(Arg)) >= 0)
      Else If Nm = 'IFNDEF' Then MgCondAct[MgCondN] := Up And (MgDefIdx(UpStr(Arg)) < 0)
      Else If Nm = 'IFOPT' Then MgCondAct[MgCondN] := Up
      Else MgCondAct[MgCondN] := False;
      MgCondDone[MgCondN] := MgCondAct[MgCondN] Or Not Up;
    End;
    Inc(MgCondN);
  End
  Else If (Nm = 'ELSE') Or (Nm = 'ELSEIF') Then
  Begin
    If (MgCondN > 0) And (MgCondN <= 64) Then
    Begin
      P := MgCondN - 1;
      If (P = 0) Or MgCondAct[MinI(P, 64) - 1] Then Up := True Else Up := False;
      If P = 0 Then Up := True;
      MgCondAct[P] := Up And Not MgCondDone[P] And (Nm = 'ELSE');
      If MgCondAct[P] Then MgCondDone[P] := True;
    End;
  End
  Else If (Nm = 'ENDIF') Or (Nm = 'IFEND') Then
  Begin
    If MgCondN > 0 Then Dec(MgCondN);
  End
  Else If Up And (Nm = 'DEFINE') Then MgDefSet(UpStr(Arg), True)
  Else If Up And (Nm = 'UNDEF') Then MgDefSet(UpStr(Arg), False)
  Else If Up And ((Nm = 'I') Or (Nm = 'INCLUDE')) And (Arg <> '') And (Arg[1] <> '+') And (Arg[1] <> '-') Then
    MgIncDefs(Arg, 0);
End;

{ symboles definis par un fichier inclus (DEF.INC...) : ses directives
  seulement }
Procedure MgIncDefs(N : String; Depth : LongInt);
Var T : TText; I, P, Q : LongInt; S, F : String;
Begin
  If Depth > 4 Then Exit;
  If (N <> '') And (N[1] = '''') And (Length(N) > 2) Then N := Copy(N, 2, Length(N) - 2);
  If ExtOf(N) = '' Then N := N + '.PAS';
  F := BFindFile(N, MgHere, DirInc);
  If F = '' Then Exit;
  TxInit(T);
  If LoadText(F, T) < 0 Then Exit;
  For I := 0 To T.N - 1 Do
  Begin
    S := TxGet(T, I);
    P := Pos('{$', S);
    While P > 0 Do
    Begin
      Q := P + 2;
      While (Q <= Length(S)) And (S[Q] <> '}') Do Inc(Q);
      MgDirective(Copy(S, P + 1, Q - P - 1));
      Delete(S, 1, Q);
      P := Pos('{$', S);
    End;
  End;
  TxClear(T);
End;

{ applique les modifications en attente (ligne MgQL), de droite a gauche }
Procedure MgFlush(Var T : TText);
Var I, J, A, B : LongInt; S : String; R : String[100];
Begin
  If MgQN = 0 Then Exit;
  For I := 1 To MgQN - 1 Do
  Begin
    J := I;
    While (J > 0) And ((MgQC1[J - 1] < MgQC1[J]) Or ((MgQC1[J - 1] = MgQC1[J]) And (MgQC2[J - 1] < MgQC2[J]))) Do
    Begin
      A := MgQC1[J]; MgQC1[J] := MgQC1[J - 1]; MgQC1[J - 1] := A;
      B := MgQC2[J]; MgQC2[J] := MgQC2[J - 1]; MgQC2[J - 1] := B;
      R := MgQS[J]; MgQS[J] := MgQS[J - 1]; MgQS[J - 1] := R;
      Dec(J);
    End;
  End;
  S := TxGet(T, MgQL);
  For I := 0 To MgQN - 1 Do
    S := Copy(S, 1, MgQC1[I] - 1) + MgQS[I] + Copy(S, MgQC2[I], 255);
  TxSet(T, MgQL, S);
  MgQN := 0;
End;

Procedure MgEdit(Var T : TText; L, C1, C2 : LongInt; R : String);
Begin
  If (MgQN > 0) And (L <> MgQL) Then MgFlush(T);
  MgQL := L;
  If MgQN >= MaxMgQ Then Exit;
  MgQC1[MgQN] := C1; MgQC2[MgQN] := C2; MgQS[MgQN] := Copy(R, 1, 100);
  Inc(MgQN);
End;

Procedure MgBlank(Var T : TText; Var S : TMgScan);
Begin
  MgEdit(T, S.TL, S.TC, S.EC, Spaces(S.EC - S.TC));
End;

{ jeton suivant (commentaires et directives sautes) }
Procedure MgNext0(Var T : TText; Var S : TMgScan);
Var Ch : Char; P, N : LongInt;
Begin
  S.Kind := 0; S.Tok := ''; S.Raw := '';
  While True Do
  Begin
    If S.L >= T.N Then Exit;
    N := Length(S.Ln);
    If S.C > N Then
    Begin
      Inc(S.L); S.C := 1;
      If S.L < T.N Then S.Ln := TxGet(T, S.L) Else S.Ln := '';
      Continue;
    End;
    Ch := S.Ln[S.C];
    If S.Cm = 1 Then
    Begin
      P := S.C;
      While (P <= N) And (S.Ln[P] <> '}') Do Inc(P);
      If P <= N Then S.Cm := 0;
      S.C := P + 1;
      Continue;
    End;
    If S.Cm = 2 Then
    Begin
      P := S.C;
      While (P < N) And Not ((S.Ln[P] = '*') And (S.Ln[P + 1] = ')')) Do Inc(P);
      If P < N Then
      Begin
        S.Cm := 0;
        S.C := P + 2;
      End
      Else S.C := N + 1;
      Continue;
    End;
    If Ch = '{' Then
    Begin
      If (S.C < N) And (S.Ln[S.C + 1] = '$') Then
      Begin
        P := S.C + 1;
        While (P <= N) And (S.Ln[P] <> '}') Do Inc(P);
        If P <= N Then
        Begin
          MgDirective(Copy(S.Ln, S.C + 1, P - S.C - 1));
          S.C := P + 1;
          Continue;
        End;
      End;
      S.Cm := 1; Inc(S.C);
      Continue;
    End;
    If (Ch = '(') And (S.C < N) And (S.Ln[S.C + 1] = '*') Then
    Begin
      S.Cm := 2; S.C := S.C + 2;
      Continue;
    End;
    If (Ch = '/') And (S.C < N) And (S.Ln[S.C + 1] = '/') Then
    Begin
      S.C := N + 1;
      Continue;
    End;
    If Ch <= ' ' Then
    Begin
      Inc(S.C);
      Continue;
    End;
    Break;
  End;
  S.TL := S.L; S.TC := S.C;
  N := Length(S.Ln);
  P := S.C;
  Ch := S.Ln[P];
  If IsIdStart(Ch) Then
  Begin
    While (P <= N) And IsIdCh(S.Ln[P]) Do Inc(P);
    S.Kind := 1;
  End
  Else If ((Ch >= '0') And (Ch <= '9')) Or (Ch = '$') Then
  Begin
    Inc(P);
    While (P <= N) And (IsIdCh(S.Ln[P]) Or ((S.Ln[P] = '.') And ((P = N) Or (S.Ln[P + 1] <> '.')))) Do Inc(P);
    S.Kind := 4;
  End
  Else If Ch = '''' Then
  Begin
    Inc(P);
    While P <= N Do
    Begin
      If S.Ln[P] = '''' Then
      Begin
        If (P < N) And (S.Ln[P + 1] = '''') Then P := P + 2
        Else
        Begin
          Inc(P);
          Break;
        End;
      End
      Else Inc(P);
    End;
    S.Kind := 3;
  End
  Else If Ch = '#' Then
  Begin
    Inc(P);
    While (P <= N) And (IsIdCh(S.Ln[P]) Or (S.Ln[P] = '$')) Do Inc(P);
    S.Kind := 3;
  End
  Else
  Begin
    Inc(P);
    If (P <= N) And (((Ch = ':') And (S.Ln[P] = '=')) Or ((Ch = '.') And (S.Ln[P] = '.')) Or
       ((Ch = '<') And ((S.Ln[P] = '=') Or (S.Ln[P] = '>'))) Or ((Ch = '>') And (S.Ln[P] = '='))) Then Inc(P);
    S.Kind := 2;
  End;
  S.Raw := Copy(S.Ln, S.C, P - S.C);
  If S.Kind = 1 Then S.Tok := UpStr(S.Raw) Else S.Tok := S.Raw;
  S.C := P;
  S.EC := P;
End;

{ jeton suivant d'une branche retenue de la compilation conditionnelle }
Procedure MgNext(Var T : TText; Var S : TMgScan);
Begin
  Repeat
    MgNext0(T, S);
  Until (S.Kind = 0) Or MgActive;
End;

Function MgUnitIdx(Nm : String) : LongInt;
Var K : LongInt;
Begin
  MgUnitIdx := -1;
  For K := 0 To MgUN - 1 Do
    If MgUName[K] = Nm Then
    Begin
      MgUnitIdx := K;
      Exit;
    End;
End;

Function MgIsDirective(Tk : String) : Boolean;
Begin
  MgIsDirective := (Tk = 'FAR') Or (Tk = 'NEAR') Or (Tk = 'EXPORT') Or (Tk = 'CDECL') Or (Tk = 'PASCAL') Or
                   (Tk = 'STDCALL') Or (Tk = 'REGISTER') Or (Tk = 'ASSEMBLER') Or (Tk = 'INTERRUPT') Or
                   (Tk = 'OVERLOAD') Or (Tk = 'SAFECALL') Or (Tk = 'EXTERNAL') Or (Tk = 'INLINE') Or
                   (Tk = 'FORWARD') Or (Tk = 'NOSTACKFRAME') Or (Tk = 'PUBLIC');
End;

{ analyse d'un texte (programme : U = -1) ; Pass 1 : les Uses seulement
  (dans MgUUses[U] ou Us), Pass 2 : les modifications }
Procedure MgProcess(Var T : TText; U, Pass : LongInt; Var Us : TText);
Var S : TMgScan; Sec, Sp, Pend, HeadSt, HeadPar, Cls, ClsPar, InUses, UnitHdr, QL, QC1, QC2 : LongInt;
    NoBody, FwdPend, FinalEnd, IsMain : Boolean; Stk : Array[0..255] Of Char; Prev, Tk, UName, Nm : String;
    K : LongInt;

  Procedure Push(C : Char);
  Begin
    If Sp < 255 Then Stk[Sp] := C;
    Inc(Sp);
  End;

  Procedure Pop;
  Begin
    If Sp > 0 Then Dec(Sp);
  End;

  Function Top : Char;
  Begin
    If (Sp > 0) And (Sp <= 255) Then Top := Stk[Sp - 1] Else Top := ' ';
  End;

  Procedure Ed(R : String);
  Begin
    If Pass = 2 Then MgEdit(T, S.TL, S.TC, S.EC, R);
  End;

  Procedure Blank;
  Begin
    If Pass = 2 Then MgBlank(T, S);
  End;

Begin
  IsMain := U < 0;
  If IsMain Then UName := '' Else UName := MgUName[U];
  If IsMain Then MgHere := DirOf(MgMain) Else MgHere := DirOf(MgUFile[U]);
  MgDefReset;
  S.L := 0; S.C := 1; S.Cm := 0;
  If T.N > 0 Then S.Ln := TxGet(T, 0) Else S.Ln := '';
  MgQN := 0;
  If IsMain Then Sec := 2 Else Sec := 0;
  Sp := 0; Pend := 0; HeadSt := 0; HeadPar := 0; Cls := 0; ClsPar := 0; InUses := 0; UnitHdr := 0;
  QL := -1; QC1 := 0; QC2 := 0;
  NoBody := False; FwdPend := False; FinalEnd := False;
  Prev := '';
  If IsMain Then MgMainUL := -1 Else MgUImplL[U] := -1;
  While True Do
  Begin
    MgNext(T, S);
    If S.Kind = 0 Then Break;
    Tk := S.Tok;
    { apres le End. final : efface (unite) }
    If Sec = 4 Then
    Begin
      If Not IsMain Then Blank;
      Continue;
    End;
    { nom qualifie par une unite du projet : prefixe efface }
    If QL >= 0 Then
    Begin
      If (Tk = '.') And (S.TL = QL) And (Pass = 2) Then
      Begin
        MgEdit(T, QL, QC1, QC2, Spaces(QC2 - QC1));
        Blank;
        QL := -1;
        Prev := '.';
        Continue;
      End;
      QL := -1;
    End;
    { en-tete Unit NOM; }
    If UnitHdr = 1 Then
    Begin
      Blank;
      If Tk = ';' Then UnitHdr := 0;
      Prev := Tk;
      Continue;
    End;
    { clause Uses }
    If InUses > 0 Then
    Begin
      If Tk = ';' Then
      Begin
        InUses := 0;
        If Pass = 2 Then
        Begin
          If IsMain Then
          Begin
            Ed(#1);
            MgMainUL := S.TL;
          End
          Else Blank;
        End;
      End
      Else
      Begin
        Blank;
        If (S.Kind = 1) And (InUses = 1) And (Tk <> 'IN') Then
        Begin
          If Pass = 1 Then TxAdd(Us, Tk);
          InUses := 2;
        End
        Else If Tk = ',' Then InUses := 1
        Else If (S.Kind = 3) And (Prev = 'IN') And (Pass = 1) And (Us.N > 0) And (Length(S.Raw) > 2) Then
        Begin
          { Uses NOM In 'chemin' : NOM|chemin }
          Nm := TxGet(Us, Us.N - 1);
          TxSet(Us, Us.N - 1, Nm + '|' + Copy(S.Raw, 2, Length(S.Raw) - 2));
        End;
      End;
      Prev := Tk;
      Continue;
    End;
    { fin d'un en-tete de routine : directives, puis corps ou Forward }
    If HeadSt = 1 Then
    Begin
      If Tk = '(' Then Inc(HeadPar)
      Else If Tk = ')' Then Dec(HeadPar)
      Else If (Tk = ';') And (HeadPar <= 0) Then HeadSt := 2;
      Prev := Tk;
      Continue;
    End;
    If HeadSt = 3 Then
    Begin
      { arguments d'une directive (External 'DLL' Name 'X', Inline(...)) }
      If Tk = '(' Then Inc(HeadPar)
      Else If Tk = ')' Then Dec(HeadPar)
      Else If (Tk = ';') And (HeadPar <= 0) Then HeadSt := 2;
      Prev := Tk;
      Continue;
    End;
    If HeadSt = 2 Then
    Begin
      If (S.Kind = 1) And MgIsDirective(Tk) Then
      Begin
        If (Tk = 'EXTERNAL') Or (Tk = 'INLINE') Or (Tk = 'FORWARD') Then NoBody := True;
        HeadSt := 3; HeadPar := 0;
        Prev := Tk;
        Continue;
      End;
      HeadSt := 0;
      If Not NoBody Then
      Begin
        If Sec = 1 Then FwdPend := True Else Inc(Pend);
      End;
    End;
    { Forward d'un en-tete de l'interface, avant le jeton qui suit }
    If FwdPend And (Tk <> 'IMPLEMENTATION') Then
    Begin
      If Pass = 2 Then MgEdit(T, S.TL, S.TC, S.TC, 'Forward; ');
      FwdPend := False;
    End;
    { classe : Class Of, Class Procedure, Class; ou Class(TBase); sans corps }
    If Cls = 1 Then
    Begin
      Cls := 0;
      If Tk = '(' Then
      Begin
        Cls := 2; ClsPar := 1;
        Prev := Tk;
        Continue;
      End;
      If Not ((Tk = 'OF') Or (Tk = ';') Or (Tk = 'PROCEDURE') Or (Tk = 'FUNCTION') Or (Tk = 'CONSTRUCTOR') Or
              (Tk = 'DESTRUCTOR') Or (Tk = 'OPERATOR') Or (Tk = 'VAR') Or (Tk = 'PROPERTY')) Then Push('R');
    End
    Else If Cls = 2 Then
    Begin
      If Tk = '(' Then Inc(ClsPar)
      Else If Tk = ')' Then
      Begin
        Dec(ClsPar);
        If ClsPar = 0 Then Cls := 3;
      End;
      Prev := Tk;
      Continue;
    End
    Else If Cls = 3 Then
    Begin
      Cls := 0;
      If Tk <> ';' Then Push('R');
    End;
    If S.Kind = 1 Then
    Begin
      If (Tk = 'UNIT') And (Sec = 0) And Not IsMain Then
      Begin
        Blank;
        UnitHdr := 1;
      End
      Else If (Tk = 'INTERFACE') And (Sec = 0) And Not IsMain Then
      Begin
        Blank;
        Sec := 1;
      End
      Else If (Tk = 'INTERFACE') And (Prev = '=') Then Push('R')
      Else If (Tk = 'IMPLEMENTATION') And (Sec = 1) And (Sp = 0) Then
      Begin
        { marque #1 : fin des interfaces ; Forward en attente avant elle }
        If FwdPend Then Ed('Forward;' + #1 + Spaces(5)) Else Ed(#1 + Spaces(13));
        FwdPend := False;
        If Not IsMain Then MgUImplL[U] := S.TL;
        Sec := 2;
      End
      Else If (Tk = 'USES') And (Sp = 0) And (Sec <= 2) Then
      Begin
        Blank;
        InUses := 1;
      End
      Else If ((Tk = 'PROCEDURE') Or (Tk = 'FUNCTION') Or (Tk = 'CONSTRUCTOR') Or (Tk = 'DESTRUCTOR') Or
               (Tk = 'OPERATOR')) And (Sp = 0) And (Sec >= 1) And (Sec <= 2) And (Prev <> '=') And (Prev <> ':') Then
      Begin
        HeadSt := 1; HeadPar := 0; NoBody := False;
      End
      Else If (Tk = 'RECORD') Or ((Tk = 'OBJECT') And (Prev <> 'OF')) Then Push('R')
      Else If Tk = 'CLASS' Then Cls := 1
      Else If ((Tk = 'BEGIN') Or (Tk = 'INITIALIZATION')) And (Sp = 0) And (Sec = 2) And (Pend = 0) Then
      Begin
        { partie d'initialisation de l'unite, corps du programme }
        Sec := 3;
        Push('B');
        If IsMain Then
        Begin
          If Pass = 2 Then
          Begin
            K := 0;
            While (K < MgNOrd) And Not MgUInit[MgOrd[K]] Do Inc(K);
            If K < MgNOrd Then MgEdit(T, S.TL, S.EC, S.EC, ' BP_I__ALL;');
          End;
        End
        Else
        Begin
          MgUInit[U] := True;
          Ed('Procedure BP_I_' + UName + '; Begin');
        End;
      End
      Else If (Tk = 'FINALIZATION') And (Sec = 3) And (Sp = 1) And Not IsMain Then
      Begin
        MgUFini[U] := True;
        Ed('End; Procedure BP_F_' + UName + '; Begin');
      End
      Else If ((Tk = 'BEGIN') Or (Tk = 'ASM')) And (Sp = 0) And (Pend > 0) Then
      Begin
        Dec(Pend);
        Push('B');
      End
      Else If (Tk = 'BEGIN') Or (Tk = 'ASM') Or (Tk = 'TRY') Then Push('B')
      Else If Tk = 'CASE' Then
      Begin
        If Top <> 'R' Then Push('B');
      End
      Else If Tk = 'END' Then
      Begin
        If (Sp = 0) And (Sec = 2) And (Pend = 0) And Not IsMain Then
        Begin
          { unite sans initialisation : End. efface }
          Blank;
          FinalEnd := True;
        End
        Else
        Begin
          Pop;
          If (Sp = 0) And (Sec = 3) Then
          Begin
            FinalEnd := True;
            If IsMain And (Pass = 2) Then
            Begin
              K := 0;
              While (K < MgNOrd) And Not MgUFini[MgOrd[K]] Do Inc(K);
              If K < MgNOrd Then MgEdit(T, S.TL, S.TC, S.TC, 'BP_F__ALL; ');
            End;
          End;
        End;
      End
      Else If (Pass = 2) And (Prev <> '.') And (MgUnitIdx(Tk) >= 0) Then
      Begin
        QL := S.TL; QC1 := S.TC; QC2 := S.EC;
      End;
    End
    Else If FinalEnd And (Tk = '.') Then
    Begin
      FinalEnd := False;
      If Not IsMain Then
      Begin
        If MgUInit[U] Then Ed(';') Else Blank;
      End;
      Sec := 4;
    End;
    If FinalEnd And (Tk <> 'END') Then FinalEnd := False;
    Prev := Tk;
  End;
  If Pass = 2 Then MgFlush(T);
End;

{ inclusions $I relatives : chemin complet }
Procedure MgFixInc(Var T : TText; Here : String);
Var I, P, Q, K : LongInt; S, U, N, F : String;
Begin
  For I := 0 To T.N - 1 Do
  Begin
    If TxLen(T, I) < 5 Then Continue;
    S := TxGet(T, I);
    U := UpStr(S);
    P := Pos('{$I ', U);
    K := 4;
    If P = 0 Then
    Begin
      P := Pos('{$INCLUDE ', U);
      K := 10;
    End;
    If P = 0 Then Continue;
    Q := P + K;
    While (Q <= Length(S)) And (S[Q] = ' ') Do Inc(Q);
    K := Q;
    While (Q <= Length(S)) And (S[Q] <> '}') And (S[Q] <> ' ') Do Inc(Q);
    N := Copy(S, K, Q - K);
    If (N = '') Or (N[1] = '+') Or (N[1] = '-') Or (Pos(':', N) > 0) Then Continue;
    If (N[1] = '''') And (Length(N) > 2) Then N := Copy(N, 2, Length(N) - 2);
    If ExtOf(N) = '' Then N := N + '.PAS';
    F := BFindFile(N, Here, DirInc);
    If (F = '') Or (Length(S) - (Q - K) + Length(F) > 255) Then Continue;
    S := Copy(S, 1, K - 1) + F + Copy(S, Q, 255);
    TxSet(T, I, S);
  End;
End;

Procedure MgFree;
Var K : LongInt;
Begin
  For K := 0 To MgUN - 1 Do
  Begin
    TxClear(MgUT[K]);
    TxClear(MgUUses[K]);
  End;
End;

Procedure MgAddStd(Nm : String);
Begin
  If (Nm = 'SYSTEM') Or (Pos(' ' + Nm + ' ', MgStdU) > 0) Then Exit;
  If Length(MgStd) + Length(Nm) > 240 Then Exit;
  MgStdU := MgStdU + Nm + ' ';
  If MgStd <> '' Then MgStd := MgStd + ', ';
  MgStd := MgStd + Nm;
End;

{ unite Nm (chemin Pth s'il est donne), cherchee depuis Here ; son index
  ou -1 (unite standard ou introuvable) }
Function MgLoad(Nm, Pth, Here : String) : LongInt;
Var K, I, D, P : LongInt; F, E, Dir : String;
Begin
  MgLoad := -1;
  K := MgUnitIdx(Nm);
  If K >= 0 Then
  Begin
    MgLoad := K;
    Exit;
  End;
  If MgUN >= MaxMgU Then Exit;
  If Pth <> '' Then F := BFindFile(Pth, Here, DirUnit + ';' + DirInc)
  Else F := BFindFile(Nm + '.PAS', Here, DirUnit + ';' + DirInc);
  If (F = '') Or (UpStr(F) = UpStr(MgMain)) Then Exit;
  K := MgUN;
  Inc(MgUN);
  MgUName[K] := Nm; MgUFile[K] := F; MgUSt[K] := 1;
  MgUInit[K] := False; MgUFini[K] := False;
  TxInit(MgUT[K]); TxInit(MgUUses[K]);
  D := DocOfFile(F);
  If D > 0 Then TxCopy(Docs[D].T, MgUT[K])
  Else If LoadText(F, MgUT[K]) < 0 Then
  Begin
    MgUSt[K] := 2;
    Exit;
  End;
  Dir := DirOf(F);
  MgFixInc(MgUT[K], Dir);
  MgProcess(MgUT[K], K, 1, MgUUses[K]);
  MgLoad := K;
  For I := 0 To MgUUses[K].N - 1 Do
  Begin
    E := TxGet(MgUUses[K], I);
    P := Pos('|', E);
    If P > 0 Then
    Begin
      Pth := Copy(E, P + 1, 255);
      E := Copy(E, 1, P - 1);
    End
    Else Pth := '';
    D := MgUnitIdx(E);
    If D < 0 Then D := MgLoad(E, Pth, Dir);
    If D < 0 Then MgAddStd(E);
  End;
  MgUSt[K] := 2;
  If MgNOrd < MaxMgU Then
  Begin
    MgOrd[MgNOrd] := K;
    Inc(MgNOrd);
  End;
End;

Procedure MgSeg(Var O : TText; F, Src, Cnt : LongInt);
Begin
  If (Cnt <= 0) Or (MgN >= MaxMg) Then Exit;
  MgOut[MgN] := O.N + 1 - Cnt;
  MgSrc[MgN] := Src;
  MgCnt[MgN] := Cnt;
  MgFil[MgN] := F;
  Inc(MgN);
End;

{ signature des unites de la derniere fusion (Make : une unite changee) }
Function MgSig : LongInt;
Var K, D, S : LongInt;
Begin
  S := 0;
  For K := 0 To MgUN - 1 Do
  Begin
    D := DocOfFile(MgUFile[K]);
    If D > 0 Then S := S * 7 + DocEdits[D] + 1
    Else S := S * 7 + FTimeOf(MgUFile[K]);
  End;
  MgSig := S;
End;

{ ligne Lr du source temporaire -> fichier F et ligne d'origine }
Function MgMapLine(Lr : LongInt; Var F : String) : LongInt;
Var Lm, K, B : LongInt;
Begin
  Lm := Lr - DirOffset;
  MgMapLine := MaxI(1, Lm);
  If (MgN = 0) Or (Lr <= 0) Then Exit;
  B := -1;
  For K := 0 To MgN - 1 Do
  Begin
    If (Lm >= MgOut[K]) And (Lm < MgOut[K] + MgCnt[K]) Then
    Begin
      B := K;
      Break;
    End;
    If MgOut[K] <= Lm Then
      If (B < 0) Or (MgOut[K] > MgOut[B]) Then B := K;
  End;
  If B < 0 Then Exit;
  If MgFil[B] >= 0 Then F := MgUFile[MgFil[B]] Else F := MgMain;
  If Lm < MgOut[B] + MgCnt[B] Then MgMapLine := MgSrc[B] + Lm - MgOut[B]
  Else MgMapLine := MgSrc[B] + MgCnt[B] - 1;
End;

{ fusionne le programme T (fichier Src) et ses unites ; T recoit le
  source fusionne ; faux s'il n'utilise aucune unite du projet }
Function MgMerge(Src : String; Var T : TText) : Boolean;
Var Us, O : TText; I, K, U, P, L : LongInt; E, Pth, Tail : String;
Begin
  MgMerge := False;
  MgN := 0; MgUN := 0; MgNOrd := 0; MgStd := ''; MgStdU := ' ';
  MgMain := FullPath(Src);
  TxInit(Us);
  MgFixInc(T, DirOf(MgMain));
  MgProcess(T, -1, 1, Us);
  For I := 0 To Us.N - 1 Do
  Begin
    E := TxGet(Us, I);
    P := Pos('|', E);
    If P > 0 Then
    Begin
      Pth := Copy(E, P + 1, 255);
      E := Copy(E, 1, P - 1);
    End
    Else Pth := '';
    If MgLoad(E, Pth, DirOf(MgMain)) < 0 Then MgAddStd(E);
  End;
  TxClear(Us);
  If MgNOrd = 0 Then
  Begin
    MgFree;
    MgUN := 0;
    Exit;
  End;
  { les modifications : unites, puis le programme }
  For K := 0 To MgNOrd - 1 Do
  Begin
    U := MgOrd[K];
    MgProcess(MgUT[U], U, 2, Us);
  End;
  MgProcess(T, -1, 2, Us);
  If MgMainUL < 0 Then
  Begin
    MgFree;
    MgUN := 0;
    Exit;
  End;
  TxInit(O);
  { programme jusqu'a ses Uses }
  For L := 0 To MgMainUL Do
  Begin
    E := TxGet(T, L);
    If L = MgMainUL Then
    Begin
      P := Pos(#1, E);
      Tail := Spaces(P) + Copy(E, P + 1, 255);
      E := Copy(E, 1, P - 1);
    End;
    TxAdd(O, E);
  End;
  MgSeg(O, -1, 1, MgMainUL + 1);
  If MgStd <> '' Then TxAdd(O, 'Uses ' + MgStd + ';');
  { interfaces }
  For K := 0 To MgNOrd - 1 Do
  Begin
    U := MgOrd[K];
    TxAdd(O, '{ ---- unite ' + MgUName[U] + ' ---- }');
    L := MgUImplL[U];
    If L < 0 Then L := MgUT[U].N - 1;
    For I := 0 To L Do
    Begin
      E := TxGet(MgUT[U], I);
      If I = MgUImplL[U] Then
      Begin
        P := Pos(#1, E);
        If P > 0 Then E := Copy(E, 1, P - 1);
      End;
      TxAdd(O, E);
    End;
    MgSeg(O, U, 1, L + 1);
  End;
  { implementations }
  For K := 0 To MgNOrd - 1 Do
  Begin
    U := MgOrd[K];
    L := MgUImplL[U];
    If L < 0 Then Continue;
    For I := L To MgUT[U].N - 1 Do
    Begin
      E := TxGet(MgUT[U], I);
      If I = L Then
      Begin
        P := Pos(#1, E);
        If P > 0 Then E := Spaces(P) + Copy(E, P + 1, 255);
      End;
      TxAdd(O, E);
    End;
    MgSeg(O, U, L + 1, MgUT[U].N - L);
  End;
  { initialisations et fins }
  P := 0;
  For K := 0 To MgNOrd - 1 Do
    If MgUInit[MgOrd[K]] Then Inc(P);
  If P > 0 Then
  Begin
    TxAdd(O, 'Procedure BP_I__ALL;');
    TxAdd(O, 'Begin');
    For K := 0 To MgNOrd - 1 Do
      If MgUInit[MgOrd[K]] Then TxAdd(O, '  BP_I_' + MgUName[MgOrd[K]] + ';');
    TxAdd(O, 'End;');
  End;
  P := 0;
  For K := 0 To MgNOrd - 1 Do
    If MgUFini[MgOrd[K]] Then Inc(P);
  If P > 0 Then
  Begin
    TxAdd(O, 'Procedure BP_F__ALL;');
    TxAdd(O, 'Begin');
    For K := MgNOrd - 1 DownTo 0 Do
      If MgUFini[MgOrd[K]] Then TxAdd(O, '  BP_F_' + MgUName[MgOrd[K]] + ';');
    TxAdd(O, 'End;');
  End;
  { la suite du programme }
  L := MgMainUL;
  If Trim(Tail) <> '' Then TxAdd(O, Tail) Else Inc(L);
  For I := MgMainUL + 1 To T.N - 1 Do TxAdd(O, TxGet(T, I));
  MgSeg(O, -1, L + 1, T.N - L);
  TxClear(T);
  T := O;
  MgFree;
  MgMerge := True;
End;

Function WriteCompSource(Src : String; D : LongInt) : Boolean;
Var T : TText; Cut : LongInt;
Begin
  WriteCompSource := False;
  TxInit(T);
  If D > 0 Then TxCopy(Docs[D].T, T)
  Else
  Begin
    Cut := LoadText(Src, T);
    If Cut < 0 Then
    Begin
      ErrorBox(Acc('Fichier introuvable : ') + Src);
      Exit;
    End;
  End;
  { unites du projet : reunies dans le source temporaire }
  CompUnits := 0; CompUnitSig := 0;
  { cible -CD : OS2PC compile lui-meme les unites (fichiers .PAS separes,
    $O, $L, $I) : pas de fusion }
  If (TargetKind <> 2) And MgMerge(Src, T) Then
  Begin
    CompUnits := MgNOrd;
    CompUnitSig := MgSig;
  End
  Else
  Begin
    MgN := 0; MgUN := 0;
  End;
  TxIns(T, 0, DirectiveLine);
  CompTmp := TempDir + 'BP$$$.PAS';
  If Not SaveText(CompTmp, T) Then
  Begin
    TxClear(T);
    ErrorBox(Acc('Impossible d''^ecrire ') + CompTmp);
    Exit;
  End;
  TxClear(T);
  WriteCompSource := True;
End;

Function FreeMemK : LongInt;
Var V : LongInt;
Begin
  V := 0;
  If DosQuerySysInfo(19, 19, LongInt(@V), 4) <> 0 Then V := 0;
  FreeMemK := V Div 1024;
End;

Function PhaseName(P : LongInt) : String;
Begin
  Case P Of
    1 : PhaseName := Acc('lecture du source');
    2 : PhaseName := Acc('d^eclarations');
    3 : PhaseName := Acc('proc^edures');
    4 : PhaseName := Acc('g^en^eration du code');
    5 : PhaseName := Acc('^ecriture de l''ex^ecutable');
    9 : PhaseName := Acc('termin^e');
  Else
    PhaseName := '';
  End;
End;

{ boite Compilation (comme celle de TP7) ; Final : '' pendant la
  compilation, sinon le message de fin }
Procedure DrawCompBox(Final : String; FinalAt : LongInt);
Var X, Y, W, H, Ln, Tot, Ph : LongInt; A : LongInt; Dst : String;
Begin
  W := 52; H := 11;
  X := (ScrW - W) Div 2; Y := MaxI(1, (ScrH - H) Div 2 - 1);
  A := Pal[clDlg];
  FillR(X, Y, X + W - 1, Y + H - 1, ' ', A);
  Frame(X, Y, X + W - 1, Y + H - 1, Pal[clDlgFrame], True);
  FrameTitle(X, X + W - 1, Y, 'Compilation', Pal[clDlgFrame]);
  Shadow(X, Y, X + W - 1, Y + H - 1);
  Ln := 0; Tot := 0; Ph := 0;
  If PrgMem <> 0 Then
  Begin
    Ph := RdL(PrgMem + 4); Ln := RdL(PrgMem + 8); Tot := RdL(PrgMem + 12);
  End;
  If Final <> '' Then
  Begin
    Ln := LastLines; Tot := LastLines;
  End;
  If Ln > 0 Then Ln := MaxI(0, Ln - DirOffset);
  If Tot > 0 Then Tot := MaxI(0, Tot - DirOffset);
  PutS(X + 3, Y + 2, Acc('Fichier principal : ') + Copy(CompMainName, 1, 24), A);
  PutS(X + 3, Y + 3, Acc('Compilation de    : ') + Copy(CompCurName, 1, 24), A);
  If DestMemory Then Dst := Acc('M^emoire') Else Dst := 'Disque';
  PutS(X + 3, Y + 5, 'Destination    : ' + Dst, A);
  PutS(X + 32, Y + 5, Acc('Ligne : ') + IStrW(Ln, 7), A);
  PutS(X + 3, Y + 6, Acc('M^emoire libre : ') + IStr(FreeMemK) + ' Ko', A);
  PutS(X + 32, Y + 6, Acc('Total : ') + IStrW(Tot, 7), A);
  If Final = '' Then
  Begin
    If Ph > 0 Then PutS(X + 3, Y + 8, PadR(Acc('Phase : ') + PhaseName(Ph), W - 6), A);
    PutS(X + 3, Y + 9, Acc('^Echap : interrompre'), (A And $F0) Or $08);
  End
  Else PutS(X + (W - Length(Final)) Div 2, Y + 8, Final, FinalAt);
End;

{ lance Prog (ArgBuf pret) en arriere-plan, sortie standard dans OutN ;
  attend sa fin (boite de compilation si Box) ; rend le code de retour,
  -1 s'il n'a pas pu etre lance (R = code d'erreur), -2 si interrompu }
Function RunCapture(Prog, OutN : String; Box : Boolean; Var R : LongInt) : LongInt;
Var Res : Array[0..1] Of LongInt; PL : ^LongInt; Pid, K, W, LastL, LastP : LongInt; E : TEvent;
Begin
  RunCapture := -1;
  Assign(OutF, OutN);
  {$I-} Rewrite(OutF); {$I+}
  R := IOResult;
  If R <> 0 Then Exit;
  PL := @OutF;
  Dummy := SetStdHandle(-11, PL^);
  Res[0] := 0; Res[1] := 0;
  R := DosExecPgm(LongInt(@FailBuf), 64, 2, LongInt(@ArgBuf), 0, LongInt(@Res), Z(Prog));
  Dummy := SetStdHandle(-11, 0);
  If R <> 0 Then
  Begin
    Close(OutF);
    Exit;
  End;
  CompPid := Res[0];
  CompBusy := True;
  LastL := -1; LastP := -1;
  If Box And Not TestMode Then
  Begin
    PushScreen;
    DrawCompBox('', 0);
    CurOn := False;
    Flush;
  End;
  Repeat
    Res[0] := 0; Res[1] := 0; Pid := 0;
    W := DosWaitChild(0, 1, LongInt(@Res), LongInt(@Pid), CompPid);
    If W <> 129 Then Break;
    If Box And Not TestMode And (PrgMem <> 0) Then
      If (RdL(PrgMem + 8) <> LastL) Or (RdL(PrgMem + 4) <> LastP) Then
      Begin
        LastL := RdL(PrgMem + 8); LastP := RdL(PrgMem + 4);
        PeekScreen;
        DrawCompBox('', 0);
        Flush;
      End;
    If Not TestMode Then
      While PeekEvent(E) Do
        If (E.What = evKey) And ((E.Key = kbEsc) Or (E.Key = 3)) Then
        Begin
          CompCancel := True;
          Dummy := DosKillProcess(1, CompPid);
        End;
    Dummy := DosSleep(30);
  Until False;
  CompBusy := False;
  Close(OutF);
  If Box And Not TestMode Then PopScreen;
  If W <> 0 Then Res[1] := 0;
  If CompCancel Then RunCapture := -2 Else RunCapture := Res[1];
  R := 0;
End;

Function NumAfter(S, Key : String) : LongInt;
Var P, V : LongInt;
Begin
  NumAfter := 0;
  P := Pos(Key, S);
  If P = 0 Then Exit;
  P := P + Length(Key);
  While (P <= Length(S)) And (S[P] = ' ') Do Inc(P);
  V := 0;
  While (P <= Length(S)) And (S[P] >= '0') And (S[P] <= '9') Do
  Begin
    V := V * 10 + Ord(S[P]) - 48;
    Inc(P);
  End;
  NumAfter := V;
End;

{ NOM(ligne) ... de la liste des identificateurs non declares : lignes
  corrigees de la ligne de directives }
Function FixIdList(S : String; Var FirstName : String; Var FirstLine : LongInt; Var FirstFile : String) : String;
Var R, Nm, F : String; K, V : LongInt;
Begin
  R := ''; FirstName := ''; FirstLine := -1;
  K := 1;
  While K <= Length(S) Do
  Begin
    If S[K] = '(' Then
    Begin
      V := 0;
      Inc(K);
      While (K <= Length(S)) And (S[K] >= '0') And (S[K] <= '9') Do
      Begin
        V := V * 10 + Ord(S[K]) - 48;
        Inc(K);
      End;
      If (K <= Length(S)) And (S[K] = ')') Then
      Begin
        F := FirstFile;
        V := MgMapLine(V, F);
        If FirstLine < 0 Then
        Begin
          FirstLine := V;
          FirstFile := F;
          { nom : mot qui precede la parenthese }
          Nm := R;
          While (Nm <> '') And (Nm[Length(Nm)] = ' ') Do Delete(Nm, Length(Nm), 1);
          V := Length(Nm);
          While (V > 0) And IsIdCh(Nm[V]) Do Dec(V);
          FirstName := Copy(Nm, V + 1, 255);
          V := FirstLine;
        End;
        If UpStr(F) <> UpStr(MgMain) Then R := R + '(' + NameOf(F) + ':' + IStr(V) + ')'
        Else R := R + '(' + IStr(V) + ')';
        Inc(K);
      End
      Else R := R + '(' + IStr(V);
    End
    Else
    Begin
      R := R + S[K];
      Inc(K);
    End;
  End;
  FixIdList := R;
End;

{ colonne de l'identificateur Nm dans la ligne L du source (0 si absent) }
Function ColOf(Src : String; D, L : LongInt; Nm : String) : LongInt;
Var S, U : String; P : LongInt;
Begin
  ColOf := -1;
  If (Nm = '') Or (D <= 0) Or (L < 1) Or (L > DN(D)) Then Exit;
  S := DLine(D, L - 1);
  U := UpStr(S); Nm := UpStr(Nm);
  P := Pos(Nm, U);
  While P > 0 Do
  Begin
    If ((P = 1) Or Not IsIdCh(U[P - 1])) And ((P + Length(Nm) > Length(U)) Or Not IsIdCh(U[P + Length(Nm)])) Then
    Begin
      ColOf := P - 1;
      Exit;
    End;
    U[P] := '#';
    P := Pos(Nm, U);
  End;
End;

{ mot entre apostrophes dans un message d'erreur : 'NOM' }
Function QuotedName(S : String) : String;
Var P, Q : LongInt;
Begin
  QuotedName := '';
  P := Pos('''', S);
  If P = 0 Then Exit;
  Q := P + 1;
  While (Q <= Length(S)) And (S[Q] <> '''') Do Inc(Q);
  If Q > Length(S) Then Exit;
  QuotedName := Copy(S, P + 1, Q - P - 1);
End;

{ une ligne de la sortie d'OS2PC -> fenetre Messages }
Procedure AddCompilerLine(S, Src : String; D : LongInt);
Var L, P, C, K : LongInt; Err : Boolean; T, Nm, F : String;

  { document du fichier F (le source compile : D) }
  Function DocFor(F : String) : LongInt;
  Begin
    If UpStr(F) = UpStr(Src) Then DocFor := D Else DocFor := DocOfFile(F);
  End;

Begin
  F := Src;
  Err := Pos('OS2PC: FATAL:', S) = 1;
  If Err Or (Pos('OS2PC: warning:', S) = 1) Or (Pos('OS2PC: avertissement', S) = 1) Then
  Begin
    P := Pos(':', S);
    T := Trim(Copy(S, P + 1, 255));
    P := Pos(':', T);
    T := Trim(Copy(T, P + 1, 255));
    L := -1;
    If Pos('ligne ', T) = 1 Then
    Begin
      L := NumAfter(T, 'ligne ');
      P := Pos(':', T);
      If P > 0 Then T := Trim(Copy(T, P + 1, 255));
      If L > 0 Then L := MgMapLine(L, F);
    End;
    C := -1;
    Nm := QuotedName(T);
    If Nm <> '' Then C := ColOf(F, DocFor(F), L, Nm);
    If Err Then
    Begin
      Inc(LastErrs);
      If LastErrText = '' Then
      Begin
        LastErrText := T; LastErrLine := L; LastErrCol := C; LastErrFile := F;
      End;
      T := 'Erreur : ' + T;
    End
    Else
    Begin
      Inc(LastWarns);
      T := 'Avertissement : ' + T;
    End;
    If L >= 1 Then MsgAdd(NameOf(F) + '(' + IStr(L) + ') ' + T, F, L, C)
    Else MsgAdd(T, '', -1, -1);
  End
  Else If Pos('identificateur(s) non declare(s)', S) > 0 Then
  Begin
    T := Trim(Copy(S, Pos(':', S) + 1, 255));
    T := FixIdList(T, Nm, L, F);
    C := ColOf(F, DocFor(F), L, Nm);
    Inc(LastErrs);
    If LastErrText = '' Then
    Begin
      LastErrText := 'Erreur 3 : identificateur inconnu (' + Nm + ')';
      LastErrLine := L; LastErrCol := C; LastErrFile := F;
    End;
    { la ligne FATAL "erreur 3" qui suit ne compte pas une deuxieme fois }
    Dec(LastErrs);
    MsgAdd(NameOf(F) + '(' + IStr(L) + ') Erreur 3 : identificateur(s) non d' + #130 + 'clar' + #130 + '(s) : ' + T, F, L, C);
  End
  Else If Pos('PE genere', S) > 0 Then
  Begin
    LastSize := NumAfter(S, '(');
    LastCode := NumAfter(S, 'code=');
    LastData := NumAfter(S, 'data=');
    LastImports := NumAfter(S, 'imports=');
  End
  Else If (Pos('ELF32 i386 :', S) = 1) Or (Pos('ELF64 x86-64 :', S) = 1) Or (Pos('Mach-O x86-64 :', S) = 1) Or
          (Pos('Mach-O arm64 :', S) = 1) Or (Pos('ELF64 aarch64', S) = 1) Then
  Begin
    { cible Android ARM64 (demande 259) : "ELF64 aarch64 (Android, PIE) :
      N octets de code, M octets de donnees, ..." }
    { cibles Linux : "ELF32 i386 : N octets de code, M octets de donnees" ;
      cible macOS : "Mach-O x86-64 : N octets de code, ..." ; cible macOS
      ARM (demande 253) : "Mach-O arm64 : N octets de code, ..." }
    LastCode := NumAfter(S, ' : ');
    LastData := NumAfter(S, 'code, ');
  End
  Else If Pos('Lignes analysees', S) > 0 Then LastLines := NumAfter(S, ':')
  Else If (Pos('OS2PC: ', S) = 1) And (Pos(') Erreur: ', S) > 0) Then
  Begin
    { moteur DOS 16 bits (-CD, demande 255) : "OS2PC: FICHIER(ligne,colonne)
      Erreur: texte" ; FICHIER est le source temporaire (BP$$$.PAS : le
      source compile, une ligne de directives en plus) ou une unite, un
      fichier d'inclusion du projet ; "SYSTEM (unite integree) (l,c)" pour
      une unite d'OS2PC }
    P := Pos(') Erreur: ', S);
    T := Trim(Copy(S, P + 10, 255));
    Nm := Copy(S, 8, P - 8);
    K := Length(Nm);
    While (K > 0) And (Nm[K] <> '(') Do Dec(K);
    L := -1; C := -1;
    If K > 0 Then
    Begin
      S := Copy(Nm, K, 255);
      L := NumAfter(S, '(');
      C := NumAfter(S, ',') - 1;
      F := Trim(Copy(Nm, 1, K - 1));
      For P := 1 To Length(F) Do If F[P] = '/' Then F[P] := '\';
    End;
    If (K = 0) Or (Pos('(unite integree)', F) > 0) Then
    Begin
      F := ''; L := -1; C := -1;
    End
    Else If UpStr(NameOf(F)) = UpStr(NameOf(CompTmp)) Then
    Begin
      F := Src;
      L := L - DirOffset;
    End
    Else If Pos('\', F) = 0 Then F := DirOf(FullPath(Src)) + F;
    Inc(LastErrs);
    If LastErrText = '' Then
    Begin
      LastErrText := T; LastErrLine := L; LastErrCol := C; LastErrFile := F;
    End;
    If (L >= 1) And (F <> '') Then MsgAdd(NameOf(F) + '(' + IStr(L) + ') Erreur : ' + T, F, L, C)
    Else MsgAdd('Erreur : ' + T, '', -1, -1);
  End
  Else If Pos('Recouvrements : ', S) = 1 Then
  Begin
    { -CD : unites en recouvrement ($O), ecrites dans le fichier .OVR ;
      "Recouvrements : C:\DIR\MB.OVR (109 segments, 1831092 octets, ...)"
      donne le nom et la taille montres par Compiler -> Information }
    MsgAdd(Trim(S), '', -1, -1);
    If Pos(' (', S) > 17 Then
    Begin
      LastOvr := Copy(S, 17, Pos(' (', S) - 17);
      LastOvrSize := NumAfter(S, 'segments, ');
    End;
  End
  Else If (Pos(' octets de code, ', S) > 0) And (Pos('unites du source)', S) > 0) Then
  Begin
    { -CD : "N lignes (U unites du source), C octets de code, D octets de donnees." }
    LastCode := NumAfter(S, '), ');
    LastData := NumAfter(S, 'code, ');
  End
  Else If (Pos('OS2PC', S) = 1) And (Pos('OS2PC v', S) <> 1) Then
  Begin
    Inc(LastErrs);
    MsgAdd(Trim(S), '', -1, -1);
  End
  Else If Pos('Runtime error', S) > 0 Then
  Begin
    Inc(LastErrs);
    MsgAdd(Acc('Erreur interne du compilateur : ') + Trim(S), '', -1, -1);
  End;
End;

Function CompilerOk : Boolean;
Begin
  CompilerOk := FileExists(CompilerPath);
  If Not FileExists(CompilerPath) Then
    ErrorBox(Acc('Compilateur introuvable : ') + CompilerPath + Acc(' (Options, R^epertoires).'));
End;

Procedure ShowMessages; Forward;
Procedure GoToError; Forward;
Function BorlandTPDefines(N : String) : String; Forward;

{ compile Src (document D ouvert, ou -1) ; vrai si reussi }
Function CompileFile(Src : String; D : LongInt; ForDebug : Boolean) : Boolean;
Var Exe, OutN, S, Args, TPNote : String; R, Code, K : LongInt; EF : Text;
Begin
  CompileFile := False;
  TPNote := '';
  { cible -CD (demande 255) : OS2PC.EXE d'OS2-Zero contient maintenant le
    moteur DOS 16 bits (unites, OMF, Overlay, Interrupt, BASM), comme
    l'OS2PC hote : la compilation est lancee comme pour les autres cibles
    (voir DosDirArgs et WriteCompSource) ; sans symboles conditionnels
    (Options, Compilateur), ceux du BP.TP de Borland Pascal 7 range avec
    le source (projet comme MonsterBook) sont repris }
  If (TargetKind = 2) And (CondDefs = '') Then
  Begin
    S := BorlandTPDefines(DirOf(FullPath(Src)) + 'BP.TP');
    If S <> '' Then
    Begin
      CondDefs := S;
      TPNote := Acc('Symboles conditionnels repris du BP.TP de Borland Pascal du projet : ') + S;
    End;
  End;
  If Not CompilerOk Then Exit;
  If (D > 0) And PrefSaveEditor And Docs[D].Modified And (Docs[D].FileName <> '') Then
    If DocSave(D) Then ;
  If Not WriteCompSource(Src, D) Then Exit;
  Exe := ExeFor(Src);
  OutN := TempDir + 'BP$$$.OUT';
  Args := CompilerArgs(ForDebug);
  LastSrc := Src; LastExe := Exe; LastTarget := TargetKind;
  LastLines := 0; LastCode := 0; LastData := 0; LastImports := 0; LastSize := 0;
  LastOvr := ''; LastOvrSize := 0;
  LastErrs := 0; LastWarns := 0; LastOk := False;
  LastErrText := ''; LastErrLine := -1; LastErrCol := -1; LastErrFile := '';
  LastMap := ForDebug Or (MapKind > 0);
  CompMainName := NameOf(Src); CompCurName := NameOf(Src);
  If PrimaryFile <> '' Then CompMainName := NameOf(PrimaryFile);
  CompCancel := False;
  If D > 0 Then Docs[D].ErrLine := -1;
  If PrgMem <> 0 Then
  Begin
    For K := 0 To 15 Do WrL(PrgMem + K * 4, 0);
    WrL(PrgMem, $31475250);
    Args := '-PRG ' + Args;
  End;
  EraseFile(Exe);
  SetArgs(CompilerPath, Args + DosDirArgs(Src) + CompTmp + ' ' + Exe);
  If TestMode Then Log('Compilation : ' + CompilerPath + ' ' + Args + DosDirArgs(Src) + CompTmp + ' ' + Exe);
  CompT0 := KTicks;
  Code := RunCapture(CompilerPath, OutN, True, R);
  LastTime := KTicks - CompT0;
  MsgClear;
  MsgAdd('Compilation de ' + Src + ' -> ' + Exe + ' (' + TargetName(TargetKind) + ')', '', -1, -1);
  If TPNote <> '' Then MsgAdd(Copy(TPNote, 1, 200), '', -1, -1);
  If CompUnits > 0 Then
  Begin
    S := '';
    For K := 0 To MgNOrd - 1 Do
      If Length(S) < 180 Then S := S + ' ' + MgUName[MgOrd[K]];
    MsgAdd(Acc('Unit^es du projet r^eunies pour OS2PC :') + S, '', -1, -1);
    If TestMode Then Log('Unites reunies :' + S);
  End;
  If Code = -1 Then
  Begin
    MsgAdd(Acc('Impossible de lancer le compilateur (erreur ') + IStr(R) + ').', '', -1, -1);
    LastErrText := Acc('Impossible de lancer ') + CompilerPath + ' (erreur ' + IStr(R) + ')';
    Inc(LastErrs);
  End
  Else
  Begin
    If Code = -2 Then
    Begin
      MsgAdd(Acc('Compilation interrompue (^Echap).'), '', -1, -1);
      LastErrText := Acc('Compilation interrompue par l''utilisateur');
      Inc(LastErrs);
    End;
    Assign(EF, OutN);
    {$I-} Reset(EF); {$I+}
    If IOResult = 0 Then
    Begin
      While Not EOF(EF) Do
      Begin
        ReadLn(EF, S);
        If TestMode Then Log('  | ' + S);
        AddCompilerLine(S, Src, D);
      End;
      Close(EF);
    End;
    If (Code > 0) And (LastErrs = 0) Then
    Begin
      MsgAdd(Acc('Le compilateur s''est termin^e avec le code ') + IStr(Code) + '.', '', -1, -1);
      LastErrText := Acc('Le compilateur s''est termin^e avec le code ') + IStr(Code);
      Inc(LastErrs);
    End;
  End;
  EraseFile(OutN);
  EraseFile(CompTmp);
  LastOk := (LastErrs = 0) And FileExists(Exe);
  If (LastErrs = 0) And Not LastOk Then
  Begin
    LastErrText := Acc('Le compilateur n''a pas produit ') + Exe;
    MsgAdd(LastErrText, '', -1, -1);
    Inc(LastErrs);
  End;
  If LastOk And (LastSize <= 0) Then LastSize := FileSizeOf(Exe);
  { recouvrement : seulement s il a ete ecrit par cette compilation (un
    ancien .OVR reste sur le disque n est pas montre) ; taille relue }
  If Not LastOk Then LastOvr := '';
  If (LastOvr <> '') And (FileSizeOf(LastOvr) > 0) Then LastOvrSize := FileSizeOf(LastOvr);
  If TestMode And LastOk Then
  Begin
    If LastOvr <> '' Then Log('Recouvrement : ' + NameOf(LastOvr) + ', ' + IStr(LastOvrSize) + ' octets')
    Else Log('Recouvrement : absent');
  End;
  If LastOk And DestMemory Then
  Begin
    K := 0;
    While (K < NMemTmp) And (MemTmpFiles[K] <> Exe) Do Inc(K);
    If (K = NMemTmp) And (NMemTmp < 16) Then
    Begin
      MemTmpFiles[NMemTmp] := Exe;
      Inc(NMemTmp);
    End;
  End;
  CompSig := Args;
  CompDoc := D;
  If D > 0 Then CompEdits := DocEdits[D] Else CompEdits := 0;
  If LastOk Then
  Begin
    MsgAdd(Acc('Compilation r^eussie : ') + IStr(MaxI(0, LastLines - DirOffset)) + Acc(' lignes, ') + NameOf(Exe) + ' (' +
           IStr(LastSize) + ' octets), ' + IStr(LastWarns) + ' avertissement(s).', '', -1, -1);
    If TestMode Then Log('Compilation reussie : ' + Exe + ' (' + IStr(LastSize) + ' octets)')
    Else If PendAfter = 0 Then
    Begin
      { comme TP7 : la boite reste jusqu'a une touche }
      PushScreen;
      DrawCompBox(Acc('Compilation r^eussie : appuyez sur une touche'), (Pal[clDlg] And $F0) Or $0F);
      CurOn := False;
      Flush;
      WaitAny;
      PopScreen;
    End;
    StatusInfo := Acc('Compilation r^eussie : ') + NameOf(Exe) + ' (' + IStr(LastSize) + ' octets)';
    If LastWarns > 0 Then ShowMessages;
    CompileFile := True;
  End
  Else
  Begin
    If TestMode Then Log('Compilation echouee : ' + LastErrText + ' ligne ' + IStr(LastErrLine) + ' colonne ' + IStr(LastErrCol + 1));
    PendAfter := 0;
    GoToError;
  End;
End;

{ le programme est-il a jour (Make, Executer) ? }
Function UpToDate(Src : String; D : LongInt; ForDebug : Boolean) : Boolean;
Begin
  UpToDate := False;
  If Not LastOk Then Exit;
  If UpStr(LastSrc) <> UpStr(Src) Then Exit;
  If Not FileExists(LastExe) Then Exit;
  If CompSig <> CompilerArgs(ForDebug) Then
    If Not ((PrgMem <> 0) And (CompSig = '-PRG ' + CompilerArgs(ForDebug))) Then Exit;
  If D > 0 Then
  Begin
    If (CompDoc <> D) Or (CompEdits <> DocEdits[D]) Then Exit;
  End
  Else If FTimeOf(Src) > FTimeOf(LastExe) Then Exit;
  { une unite du projet modifiee depuis la compilation }
  If (CompUnits > 0) And (MgSig <> CompUnitSig) Then Exit;
  UpToDate := True;
End;

Function DoCompile : Boolean;
Var D : LongInt; Src : String;
Begin
  DoCompile := False;
  Src := SourceFor(False, D);
  If Src = '' Then
  Begin
    ErrorBox(Acc('Aucun fichier ^a compiler : ouvrez un source (F3).'));
    Exit;
  End;
  DoCompile := CompileFile(Src, D, False);
End;

Function DoMake(Build, ForDebug : Boolean) : Boolean;
Var D : LongInt; Src : String;
Begin
  DoMake := False;
  Src := SourceFor(True, D);
  If Src = '' Then
  Begin
    ErrorBox(Acc('Aucun fichier ^a compiler : ouvrez un source (F3).'));
    Exit;
  End;
  If (Not Build) And UpToDate(Src, D, ForDebug) Then
  Begin
    If PendAfter = 0 Then
    Begin
      MsgClear;
      MsgAdd('Make : ' + LastExe + Acc(' est ^a jour.'), '', -1, -1);
      StatusInfo := 'Make : ' + NameOf(LastExe) + Acc(' est ^a jour, rien ^a compiler');
    End;
    DoMake := True;
    Exit;
  End;
  DoMake := CompileFile(Src, D, ForDebug);
End;

{ ---- execution ---- }

{ le programme utilise-t-il Presentation Manager ? }
Function UsesPmLine(S : String) : Boolean;
Begin
  S := UpStr(S);
  UsesPmLine := (Pos('WININITIALIZE', S) > 0) Or (Pos('WINCREATESTDWINDOW', S) > 0) Or
                (Pos('WINCREATEWINDOW', S) > 0) Or (Pos('WINMESSAGEBOX', S) > 0);
End;

Function UsesPm(Src : String; D : LongInt) : Boolean;
Var I : LongInt; F : Text; S : String;
Begin
  UsesPm := False;
  If D > 0 Then
  Begin
    For I := 0 To DN(D) - 1 Do
      If UsesPmLine(DLine(D, I)) Then
      Begin
        UsesPm := True;
        Exit;
      End;
    Exit;
  End;
  Assign(F, Src);
  {$I-} Reset(F); {$I+}
  If IOResult <> 0 Then Exit;
  While Not EOF(F) Do
  Begin
    ReadLn(F, S);
    If UsesPmLine(S) Then
    Begin
      UsesPm := True;
      Break;
    End;
  End;
  Close(F);
End;

Procedure ReleaseMouse;
Begin
  HideMouse;
  If MouH <> 0 Then
  Begin
    Dummy := MouClose(MouH);
    MouH := 0;
  End;
  If (Hcon <> 0) And (ConMouAtt <> 0) Then Dummy := WinConsoleDetachMouseUser(Hcon);
  If (Hcon <> 0) And (ConKbd <> 0) Then Dummy := WinConsoleCloseKbd(Hcon);
  ConMouAtt := 0; ConKbd := 0;
  Hcon := 0;
  HconT := 0;
End;

{ lance Prog (ArgBuf pret) dans cette session et attend sa fin (ecran
  utilisateur) ; rend le code de retour ou -1 }
Function RunHere(Prog : String; Var Rc : LongInt) : LongInt;
Var Res : Array[0..1] Of LongInt;
Begin
  RunHere := -1;
  ReleaseMouse;
  ShowUserScreen;
  Res[0] := 0; Res[1] := 0;
  Rc := DosExecPgm(LongInt(@FailBuf), 64, 0, LongInt(@ArgBuf), 0, LongInt(@Res), Z(Prog));
  If Rc = 0 Then RunHere := Res[1];
  SaveUserScreen;
  Invalidate;
End;

{ MACHORUN.EXE (couche macOS d'OS2-Zero, demande 240) : a cote de BP.EXE,
  sinon C:\MACHORUN.EXE ; '' s'il est absent }
Function MachoRunPath : String;
Var P : String;
Begin
  P := ExeDir + 'MACHORUN.EXE';
  If Not FileExists(P) Then P := 'C:\MACHORUN.EXE';
  If Not FileExists(P) Then P := '';
  MachoRunPath := P;
End;

Function DoRun : Boolean;
Var D, Rc, Code : LongInt; Src, Old, RunProg : String; Res : Array[0..1] Of LongInt;
Begin
  DoRun := False;
  Src := SourceFor(True, D);
  If Src = '' Then
  Begin
    ErrorBox(Acc('Aucun programme ^a ex^ecuter : ouvrez un source (F3).'));
    Exit;
  End;
  If Not UpToDate(Src, D, False) Then
  Begin
    PendAfter := 1;
    If Not CompileFile(Src, D, False) Then
    Begin
      PendAfter := 0;
      Exit;
    End;
    PendAfter := 0;
  End;
  If TargetKind = 2 Then
  Begin
    { programme MS-DOS : la machine virtuelle du noyau le lance }
  End;
  { programme macOS (demande 242 ; arm64, demande 253) : MACHORUN.EXE
    l'execute (nom du programme, puis ses parametres) }
  RunProg := LastExe;
  { programme Android ARM64 (ELF aarch64, demande 259) : MACHORUN.EXE,
    dont le processeur AArch64 execute aussi les programmes Linux ARM64 ;
    sans lui, le programme est a copier sur l'appareil (adb push) }
  If (TargetKind = 10) And (MachoRunPath = '') Then
  Begin
    InfoBox(Acc('Programme Android ') + NameOf(LastExe) +
            Acc(' : MACHORUN.EXE est introuvable ; copier le programme sur l''appareil par adb push, puis le lancer par adb shell.'));
    Exit;
  End;
  If (TargetKind = 8) Or (TargetKind = 9) Or (TargetKind = 10) Then
  Begin
    RunProg := MachoRunPath;
    If RunProg = '' Then
    Begin
      ErrorBox(Acc('Programme macOS ') + NameOf(LastExe) +
               Acc(' : MACHORUN.EXE, la couche macOS d''OS2-Zero, est introuvable (ni ^a c^ot^e de BP.EXE ni dans C:\).'));
      Exit;
    End;
    SetArgs(RunProg, LastExe + ' ' + RunParams);
  End
  Else SetArgs(LastExe, RunParams);
  If TargetKind = 4 Then
  Begin
    InfoBox(Acc('Programme Windows 3.0 : ') + LastExe + Acc(' (il s''ex^ecute sous Windows, pas sous OS2-Zero).'));
    Exit;
  End;
  If (TargetKind <> 2) And (TargetKind <> 3) And UsesPm(Src, D) Then
  Begin
    { Presentation Manager : le programme ouvre ses fenetres sur le bureau }
    Res[0] := 0; Res[1] := 0;
    Rc := DosExecPgm(LongInt(@FailBuf), 64, 4, LongInt(@ArgBuf), 0, LongInt(@Res), Z(LastExe));
    If Rc <> 0 Then ErrorBox(Acc('Impossible de lancer ') + LastExe + ' (erreur ' + IStr(Rc) + ').')
    Else
    Begin
      RunPid := Res[0]; RunKind := 1;
      StatusInfo := Acc('Ex^ecution de ') + NameOf(LastExe) + Acc(' sur le bureau (Presentation Manager)');
      DoRun := True;
    End;
    Exit;
  End;
  If TestMode Then
  Begin
    Code := RunCapture(RunProg, TempDir + 'BP$$$.RUN', False, Rc);
    Log('Execution : code de retour ' + IStr(Code));
    DoRun := Code >= 0;
    Exit;
  End;
  Old := '';
  Code := RunHere(RunProg, Rc);
  If Rc <> 0 Then ErrorBox(Acc('Impossible de lancer ') + LastExe + ' (erreur ' + IStr(Rc) + ').')
  Else
  Begin
    StatusInfo := NameOf(LastExe) + Acc(' termin^e (code de retour ') + IStr(Code) + Acc(') - Alt+F5 : ^ecran utilisateur');
    DoRun := True;
  End;
End;

{ ---- debogage : OS2-Zero Debugger ---- }

Function DebuggerPath : String;
Var P : String;
Begin
  P := ExeDir + 'OS2DBG.EXE';
  If Not FileExists(P) Then P := 'C:\OS2DBG.EXE';
  If Not FileExists(P) Then P := '';
  DebuggerPath := P;
End;

{ un processus et ses descendants (KrnTaskCtl 11 : parent) }
Function KillTree(Pid : LongInt) : Boolean;
Var S, P, N : LongInt; Ok : Boolean;
Begin
  Ok := False;
  For S := Pid + 64 DownTo Pid + 1 Do
  Begin
    P := S; N := 0;
    Repeat
      P := KTask(11, P, 0, 0);
      Inc(N);
    Until (P = Pid) Or (P < Pid) Or (N > 8);
    If P = Pid Then
      If DosKillProcess(1, S) = 0 Then Ok := True;
  End;
  If DosKillProcess(1, Pid) = 0 Then Ok := True;
  KillTree := Ok;
End;

Function ProgramAlive : Boolean;
Begin
  ProgramAlive := (RunKind <> 0) And (RunPid > 0) And (KTask(11, RunPid, 0, 0) <> 0);
End;

Procedure DoReset;
Begin
  If ProgramAlive Then
  Begin
    If KillTree(RunPid) Then StatusInfo := Acc('Programme arr^xt^e : ') + NameOf(LastExe)
    Else StatusInfo := Acc('Le programme ne s''est pas arr^xt^e');
  End
  Else StatusInfo := Acc('Aucun programme en cours');
  RunKind := 0; RunPid := 0;
End;

{ procedure ou fonction qui contient la ligne L du document D : nom de
  son etiquette dans la carte .MAP (EXTERNE_INTERNE, 'Main' pour le corps
  du programme) }
Function RoutineAt(D, L, C : LongInt) : String;
Var
  StN : Array[0..15] Of String[120];
  StD : Array[0..15] Of LongInt;
  StB : Array[0..15] Of Boolean;
  Blk : Array[0..63] Of Byte;
  Sp, Nb, I, K, Cm : LongInt; S, T : String; InMain, WantName : Boolean;

  Procedure DoWord(T : String);
  Begin
    If WantName Then
    Begin
      WantName := False;
      If Sp < 16 Then
      Begin
        If Sp > 0 Then StN[Sp] := StN[Sp - 1] + '_' + T Else StN[Sp] := T;
        StD[Sp] := Nb; StB[Sp] := False;
        Inc(Sp);
      End;
      Exit;
    End;
    If (T = 'PROCEDURE') Or (T = 'FUNCTION') Or (T = 'CONSTRUCTOR') Or (T = 'DESTRUCTOR') Then
    Begin
      If ((Sp = 0) And (Nb = 0)) Or ((Sp > 0) And Not StB[Sp - 1] And (Nb = StD[Sp - 1])) Then WantName := True;
    End
    Else If (T = 'FORWARD') Or (T = 'EXTERNAL') Then
    Begin
      If (Sp > 0) And Not StB[Sp - 1] And (Nb = StD[Sp - 1]) Then Dec(Sp);
    End
    Else If (T = 'BEGIN') Or (T = 'ASM') Or (T = 'CASE') Or (T = 'RECORD') Or (T = 'OBJECT') Or (T = 'TRY') Then
    Begin
      If (T = 'CASE') And (Nb > 0) And (Blk[Nb - 1] = 3) Then Exit;
      If (T = 'BEGIN') Or (T = 'ASM') Then
      Begin
        If (Sp > 0) And Not StB[Sp - 1] And (Nb = StD[Sp - 1]) Then StB[Sp - 1] := True
        Else If (Sp = 0) And (Nb = 0) Then InMain := True;
      End;
      If Nb < 64 Then
      Begin
        If (T = 'RECORD') Or (T = 'OBJECT') Then Blk[Nb] := 3 Else Blk[Nb] := 1;
        Inc(Nb);
      End;
    End
    Else If T = 'END' Then
    Begin
      If Nb > 0 Then Dec(Nb);
      If (Sp > 0) And StB[Sp - 1] And (Nb = StD[Sp - 1]) Then Dec(Sp);
    End;
  End;

Begin
  Sp := 0; Nb := 0; Cm := 0; InMain := False; WantName := False;
  For I := 0 To MinI(L, DN(D) - 1) Do
  Begin
    S := DLine(D, I);
    If I = L Then S := Copy(S, 1, C);
    K := 1;
    While K <= Length(S) Do
    Begin
      If Cm = 1 Then
      Begin
        If S[K] = '}' Then Cm := 0;
        Inc(K);
      End
      Else If Cm = 2 Then
      Begin
        If (S[K] = '*') And (K < Length(S)) And (S[K + 1] = ')') Then
        Begin
          Cm := 0;
          Inc(K);
        End;
        Inc(K);
      End
      Else If S[K] = '{' Then
      Begin
        Cm := 1;
        Inc(K);
      End
      Else If (S[K] = '(') And (K < Length(S)) And (S[K + 1] = '*') Then
      Begin
        Cm := 2;
        K := K + 2;
      End
      Else If (S[K] = '/') And (K < Length(S)) And (S[K + 1] = '/') Then K := Length(S) + 1
      Else If S[K] = '''' Then
      Begin
        WantName := False;
        Inc(K);
        While (K <= Length(S)) And (S[K] <> '''') Do Inc(K);
        Inc(K);
      End
      Else If IsIdStart(S[K]) Then
      Begin
        T := '';
        While (K <= Length(S)) And IsIdCh(S[K]) Do
        Begin
          T := T + UpCase(S[K]);
          Inc(K);
        End;
        DoWord(T);
      End
      Else
      Begin
        If S[K] > ' ' Then WantName := False;
        Inc(K);
      End;
    End;
  End;
  If Sp > 0 Then RoutineAt := StN[Sp - 1]
  Else If InMain Then RoutineAt := 'Main'
  Else RoutineAt := '';
End;

{ Tracer (F7), Pas a pas (F8), Aller au curseur (F4) : le programme est
  compile avec la carte .MAP (-GD) et ouvert dans OS2-Zero Debugger (PM),
  arrete au debut du programme (Main) ou a l'entree de la procedure du
  curseur. OS2PC n'ecrit pas d'informations de ligne : le pas a pas se
  fait par instruction dans le debogueur. }
Procedure DoDebug(ToCursor : Boolean);
Var D, Rc, W : LongInt; Src, Dbg, Args : String; Res : Array[0..1] Of LongInt;
Begin
  Dbg := DebuggerPath;
  If Dbg = '' Then
  Begin
    ErrorBox(Acc('OS2-Zero Debugger (OS2DBG.EXE) est introuvable : le pas ^a pas est impossible.'));
    Exit;
  End;
  Src := SourceFor(True, D);
  If Src = '' Then
  Begin
    ErrorBox(Acc('Aucun programme ^a d^eboguer : ouvrez un source (F3).'));
    Exit;
  End;
  DbgSym := 'Main';
  If ToCursor Then
  Begin
    W := ActiveWin;
    If (W >= 0) And (Wins[W].Kind = wkEdit) And (Wins[W].Doc > 0) Then
    Begin
      DbgSym := RoutineAt(Wins[W].Doc, Docs[Wins[W].Doc].CL, Docs[Wins[W].Doc].CC);
      If DbgSym = '' Then DbgSym := 'Main';
    End;
  End;
  If Not UpToDate(Src, D, True) Then
  Begin
    PendAfter := 2;
    If Not CompileFile(Src, D, True) Then
    Begin
      PendAfter := 0;
      Exit;
    End;
    PendAfter := 0;
  End;
  If ProgramAlive Then If KillTree(RunPid) Then ;
  RunKind := 0; RunPid := 0;
  { le point d'entree d'un programme d'OS2PC est le debut de son corps
    (_TPF_Main de la carte) : OS2-Zero Debugger s'y arrete de lui-meme,
    /ARRET:Main est donc inutile (il fonctionne depuis la demande 141) }
  If UpStr(DbgSym) = 'MAIN' Then Args := LastExe
  Else Args := '/ARRET:' + DbgSym + ' ' + LastExe;
  If RunParams <> '' Then Args := Args + ' ' + RunParams;
  SetArgs(Dbg, Args);
  Res[0] := 0; Res[1] := 0;
  Rc := DosExecPgm(LongInt(@FailBuf), 64, 4, LongInt(@ArgBuf), 0, LongInt(@Res), Z(Dbg));
  If Rc <> 0 Then
  Begin
    ErrorBox(Acc('Impossible de lancer ') + Dbg + ' (erreur ' + IStr(Rc) + ').');
    Exit;
  End;
  RunPid := Res[0]; RunKind := 2;
  StatusInfo := 'OS2-Zero Debugger : ' + NameOf(LastExe) + Acc(' arr^xt^e ^a ') + DbgSym +
                Acc(' (bureau PM ; Ctrl+F2 : r^einitialiser)');
End;

{ ---- invite de commandes et outils ---- }

Procedure DoShell;
Var Rc, Code, K : LongInt; Msg : String;
Begin
  ReleaseMouse;
  For K := 0 To ScrH * ScrW - 1 Do UserScr[K] := $0720;
  Msg := Acc('Tapez EXIT pour revenir ^a Bor'#130'al Pascal...');
  For K := 1 To Length(Msg) Do UserScr[K - 1] := $0700 Or Ord(Msg[K]);
  UserCurX := 0; UserCurY := 1;
  UserValid := True;
  SetArgs(ComSpec, '');
  Code := RunHere(ComSpec, Rc);
  If Rc <> 0 Then ErrorBox(Acc('Impossible de lancer ') + ComSpec + ' (erreur ' + IStr(Rc) + ').');
  If Code = 0 Then ;
End;

{ macros des outils : $EDNAME $EXENAME $DIR $NAME $EXT $LINE $COL
  $PROMPT (demande les arguments) $CAP (sortie dans Messages)
  $SAVE (enregistre tout) }
Function ExpandMacros(A : String; Var Cap, Prompt : Boolean) : String;
Var W, D : LongInt; Ed : String;

  Procedure Rpl(M, V : String);
  Var P : LongInt;
  Begin
    P := Pos(M, UpStr(A));
    While P > 0 Do
    Begin
      Delete(A, P, Length(M));
      Insert(V, A, P);
      P := Pos(M, UpStr(A));
    End;
  End;

Begin
  Cap := Pos('$CAP', UpStr(A)) > 0;
  Prompt := Pos('$PROMPT', UpStr(A)) > 0;
  If Pos('$SAVE', UpStr(A)) > 0 Then If SaveAllDocs Then ;
  W := ActiveWin;
  D := -1;
  If (W >= 0) And (Wins[W].Kind = wkEdit) Then D := Wins[W].Doc;
  Ed := '';
  If (D > 0) Then Ed := Docs[D].FileName;
  Rpl('$CAP MSG', ''); Rpl('$CAP', ''); Rpl('$PROMPT', ''); Rpl('$SAVE ALL', ''); Rpl('$SAVE', '');
  Rpl('$NOSWAP', '');
  Rpl('$EDNAME', Ed);
  Rpl('$EXENAME', LastExe);
  Rpl('$DIR', DirOf(Ed));
  Rpl('$NAME', ChangeExt(NameOf(Ed), ''));
  Rpl('$EXT', ExtOf(Ed));
  If D >= 0 Then
  Begin
    Rpl('$LINE', IStr(Docs[D].CL + 1));
    Rpl('$COL', IStr(Docs[D].CC + 1));
  End;
  ExpandMacros := Trim(A);
End;

{ sortie d'un outil (GREP : FICHIER:LIGNE:texte) -> Messages }
Procedure CaptureToMessages(OutN, Title : String);
Var F : Text; S, Fn : String; P, Q, L : LongInt;
Begin
  MsgClear;
  MsgAdd(Title, '', -1, -1);
  Assign(F, OutN);
  {$I-} Reset(F); {$I+}
  If IOResult <> 0 Then Exit;
  While Not EOF(F) Do
  Begin
    ReadLn(F, S);
    S := ExpandTabs(S, 8);
    { FICHIER:LIGNE:texte (le lecteur C: contient deja un deux-points) }
    P := Pos(':', S);
    If (P = 2) And (Length(S) > 2) Then
    Begin
      Q := Pos(':', Copy(S, 3, 255));
      If Q > 0 Then P := Q + 2 Else P := 0;
    End;
    L := -1; Fn := '';
    If P > 0 Then
    Begin
      Q := P + 1;
      L := 0;
      While (Q <= Length(S)) And (S[Q] >= '0') And (S[Q] <= '9') Do
      Begin
        L := L * 10 + Ord(S[Q]) - 48;
        Inc(Q);
      End;
      If (Q <= Length(S)) And (S[Q] = ':') And (Q > P + 1) Then
        Fn := FullPath(Copy(S, 1, P - 1))
      Else L := -1;
    End;
    If L > 0 Then MsgAdd(S, Fn, L, -1) Else MsgAdd(S, '', -1, -1);
  End;
  Close(F);
  EraseFile(OutN);
  If MsgN <= 1 Then MsgAdd(Acc('(aucune ligne trouv^ee)'), '', -1, -1);
End;

Procedure RunTool(I : LongInt);
Var A, P, OutN : String; Cap, Prompt : Boolean; Rc, Code : LongInt;
Begin
  If (I < 0) Or (I >= NTool) Then Exit;
  P := ToolPath[I];
  If Not FileExists(P) Then
  Begin
    ErrorBox(Acc('Programme introuvable : ') + P + Acc(' (Options, Outils).'));
    Exit;
  End;
  A := ExpandMacros(ToolArgs[I], Cap, Prompt);
  If Prompt Then
    If Not InputBox(Plain(ToolTitle[I]), 'Ligne de commande', A, 200, 'CMD_OUTILS') Then Exit;
  SetArgs(P, A);
  If Cap Then
  Begin
    OutN := TempDir + 'BP$$$.CAP';
    Code := RunCapture(P, OutN, False, Rc);
    If Code = -1 Then
    Begin
      ErrorBox(Acc('Impossible de lancer ') + P + ' (erreur ' + IStr(Rc) + ').');
      Exit;
    End;
    CaptureToMessages(OutN, Plain(ToolTitle[I]) + ' : ' + A);
    ShowMessages;
  End
  Else
  Begin
    Code := RunHere(P, Rc);
    If Rc <> 0 Then ErrorBox(Acc('Impossible de lancer ') + P + ' (erreur ' + IStr(Rc) + ').')
    Else StatusInfo := NameOf(P) + Acc(' termin^e (code de retour ') + IStr(Code) + ')';
  End;
End;

{ GREP en ligne de commande (sortie dans Messages), sinon Grep pour
  OS2Zero (ZGREP, programme de PM lance sur le bureau) }
Function GrepPath : String;
Var P : String;
Begin
  P := ExeDir + 'GREP.EXE';
  If Not FileExists(P) Then P := 'C:\GREP.EXE';
  If Not FileExists(P) Then P := 'C:\ZGREP.EXE';
  If Not FileExists(P) Then P := '';
  GrepPath := P;
End;

{ Outils, Grep (Maj+F2) : motif et fichiers, resultat dans Messages }
Procedure DoGrep;
Var P, A, OutN, W : String; Rc, Code : LongInt; Cap, Prompt : Boolean; Res : Array[0..1] Of LongInt;
Begin
  P := GrepPath;
  If P = '' Then
  Begin
    ErrorBox(Acc('GREP.EXE est introuvable (C:\ZGREP.EXE, C:\GREP.EXE).'));
    Exit;
  End;
  W := '';
  If ActiveDoc > 0 Then W := WordAt(ActiveDoc, Docs[ActiveDoc].CL, Docs[ActiveDoc].CC);
  If W = '' Then W := 'motif';
  If UpStr(NameOf(P)) = 'ZGREP.EXE' Then
  Begin
    { Grep pour OS2Zero : fenetre de PM, recherche lancee aussitot }
    A := W;
    If Not InputBox('Grep', Acc('Texte ^a chercher (Grep pour OS2Zero, *.PAS du r^epertoire courant)'), A, 120,
                    'CMD_GREP') Then Exit;
    SetArgs(P, CurDir + ' /SEARCH:' + A + ' /MASK:*.PAS /CONTENT /RUN');
    Res[0] := 0; Res[1] := 0;
    Rc := DosExecPgm(LongInt(@FailBuf), 64, 4, LongInt(@ArgBuf), 0, LongInt(@Res), Z(P));
    If Rc <> 0 Then ErrorBox(Acc('Impossible de lancer ') + P + ' (erreur ' + IStr(Rc) + ').')
    Else StatusInfo := Acc('Grep pour OS2Zero s''ouvre sur le bureau de Presentation Manager');
    Exit;
  End;
  A := GrepArgs;
  If Pos('$WORD', UpStr(A)) > 0 Then
  Begin
    Rc := Pos('$WORD', UpStr(A));
    Delete(A, Rc, 5);
    Insert(W, A, Rc);
  End
  Else A := W + ' ' + A;
  A := ExpandMacros(A, Cap, Prompt);
  If Not InputBox('Grep', Acc('Arguments (options, motif, fichiers)'), A, 200, 'CMD_GREP') Then Exit;
  SetArgs(P, A);
  OutN := TempDir + 'BP$$$.GRP';
  Code := RunCapture(P, OutN, False, Rc);
  If Code = -1 Then
  Begin
    ErrorBox(Acc('Impossible de lancer ') + P + ' (erreur ' + IStr(Rc) + ').');
    Exit;
  End;
  CaptureToMessages(OutN, 'Grep ' + A);
  ShowMessages;
End;

{ ---- Chercher l'erreur : adresse -> procedure (carte .MAP) ---- }

Procedure DoFindError;
Var A, MapN, S, Best, Nm : String; Adr, V, BestV, K, D, L, P : LongInt; F : Text; Found : Boolean;
Begin
  A := '';
  If Not InputBox('Chercher l''erreur', Acc('Adresse de l''erreur (hexad^ecimal)'), A, 20, 'CMD_CHERCHERR') Then Exit;
  A := UpStr(Trim(A));
  If (A <> '') And (A[1] <> '$') Then A := '$' + A;
  P := Pos(':', A);
  If P > 0 Then A := '$' + Copy(A, P + 1, 255);
  Adr := StrVal(A, -1);
  If Adr = -1 Then
  Begin
    ErrorBox(Acc('Adresse incorrecte.'));
    Exit;
  End;
  MapN := ChangeExt(LastExe, '.MAP');
  If (LastExe = '') Or Not FileExists(MapN) Then
  Begin
    ErrorBox(Acc('Pas de carte .MAP : compilez avec Options, ^Editeur de liens, Carte d^etaill^ee (ou F7 / F8).'));
    Exit;
  End;
  Assign(F, MapN);
  {$I-} Reset(F); {$I+}
  If IOResult <> 0 Then Exit;
  Best := ''; BestV := 0;
  While Not EOF(F) Do
  Begin
    ReadLn(F, S);
    V := StrVal('$' + Copy(S, 1, 8), -1);
    If (V <> -1) And (V <= Adr) And (V >= BestV) Then
    Begin
      BestV := V;
      Best := Trim(Copy(S, 10, 255));
    End;
  End;
  Close(F);
  If Best = '' Then
  Begin
    ErrorBox(Acc('Adresse hors du programme.'));
    Exit;
  End;
  Nm := Best;
  If (Copy(Nm, 1, 5) = '_TPF_') Or (Copy(Nm, 1, 5) = '_TPX_') Or (Copy(Nm, 1, 5) = '_TPE_') Then Delete(Nm, 1, 5);
  If Copy(Nm, 1, 6) = '_TPRT_' Then
  Begin
    InfoBox(Acc('L''adresse ') + HexStr(Adr, 8) + Acc(' est dans le runtime d''OS2PC (') + Best + ' + ' +
            HexStr(Adr - BestV, 1) + 'h).');
    Exit;
  End;
  { procedure imbriquee : EXTERNE_INTERNE -> le dernier nom }
  While Pos('_', Nm) > 0 Do Delete(Nm, 1, Pos('_', Nm));
  D := OpenFile(LastSrc, 0);
  If D <= 0 Then Exit;
  Found := False;
  For L := 0 To DN(D) - 1 Do
  Begin
    S := UpStr(DLine(D, L));
    K := Pos(Nm, S);
    If (K > 0) And ((Pos('PROCEDURE', S) > 0) Or (Pos('FUNCTION', S) > 0)) And (Pos('FORWARD', S) = 0) Then
    Begin
      GotoPos(D, L, K - 1);
      CenterCursor(WinOfDoc(D));
      Found := True;
    End;
  End;
  StatusInfo := Acc('Erreur ^a ') + HexStr(Adr, 8) + ' : ' + Best + ' + ' + HexStr(Adr - BestV, 1) + 'h';
  If Not Found Then InfoBox(StatusInfo);
End;

{ ---- Chercher la procedure : liste des en-tetes du source ---- }

Procedure DoFindProc;
Var D, W, L, I, R, K : LongInt; S, U : String; LineOf : Array[0..MaxLItem - 1] Of LongInt;
Begin
  W := TopEditWin;
  If W < 0 Then Exit;
  D := Wins[W].Doc;
  LClear;
  For L := 0 To DN(D) - 1 Do
  Begin
    S := DLine(D, L);
    U := UpStr(Trim(S));
    If (Copy(U, 1, 10) = 'PROCEDURE ') Or (Copy(U, 1, 9) = 'FUNCTION ') Or (Copy(U, 1, 12) = 'CONSTRUCTOR ') Or
       (Copy(U, 1, 11) = 'DESTRUCTOR ') Then
      If NLItem < MaxLItem Then
      Begin
        LineOf[NLItem] := L;
        LAdd(PadR(Trim(S), 60) + IStrW(L + 1, 6), 0, 0, 0);
      End;
  End;
  If NLItem = 0 Then
  Begin
    InfoBox(Acc('Aucune proc^edure ni fonction dans ce fichier.'));
    Exit;
  End;
  DlgBegin(76, 20, 'Chercher la proc^edure', 'CMD_PROCEDURE');
  I := AddList(2, 3, 72, 13, 1, True);
  Dummy := AddLabel(2, 2, '~P~roc^edures et fonctions (ligne)', I);
  Dummy := AddButton(20, 17, 12, '  ~O~K  ', cmOK, True);
  Dummy := AddButton(40, 17, 12, 'Annuler', cmCancel, False);
  For K := 0 To NLItem - 1 Do If LineOf[K] <= Docs[D].CL Then Ctl[I].Value := K;
  SetFocus(I);
  Repeat
    R := DlgExec;
  Until R <> cmListSel;
  If (R = cmOK) Or (R = cmListEnter) Then
  Begin
    GotoPos(D, LineOf[Ctl[I].Value], 0);
    CenterCursor(W);
  End;
  DlgEnd;
End;

{ ==================================================================== }
{ Partie 15 - Evaluateur d'expressions constantes                      }
{ ==================================================================== }
{ Deboguer, Evaluer/modifier et les espions calculent les expressions
  constantes : nombres entiers ($hexa) et reels, chaines ('..', #nn),
  booleens, operateurs du Pascal (+ - * / DIV MOD AND OR XOR NOT SHL SHR,
  comparaisons), fonctions standard (Ord, Chr, Length, Abs, Sqr, Sqrt,
  Sin, Cos, ArcTan, Ln, Exp, Trunc, Round, Hi, Lo, Odd, Pi, Succ, Pred,
  UpCase, SizeOf/High/Low des types simples) et les constantes declarees
  dans le source actif (Const NOM = expression;). La valeur d'une
  variable demande le programme en cours d'execution : l'evaluateur le
  dit au lieu d'inventer un resultat. Specificateurs : ,H (hexadecimal),
  ,C (caractere), ,D (decimal). Le mot de controle x87 d'OS2PC ne masque
  pas les exceptions : chaque operation reelle est gardee. }

Const
  vkInt = 1; vkReal = 2; vkStr = 3; vkBool = 4;

Type
  TVal = Record
    K : LongInt;
    I : LongInt;
    R : Real;
    S : String;
  End;

Var
  EvS : String;
  EvP : LongInt;
  EvErr : String;
  EvDoc : LongInt;
  EvDepth : LongInt;

Procedure EvSkip;
Begin
  While (EvP <= Length(EvS)) And (EvS[EvP] = ' ') Do Inc(EvP);
End;

Function EvPeekCh : Char;
Begin
  EvSkip;
  If EvP <= Length(EvS) Then EvPeekCh := EvS[EvP] Else EvPeekCh := #0;
End;

Procedure EvFail(M : String);
Begin
  If EvErr = '' Then EvErr := M;
End;

Function EvIdent : String;
Var T : String;
Begin
  EvSkip;
  T := '';
  While (EvP <= Length(EvS)) And IsIdCh(EvS[EvP]) Do
  Begin
    T := T + UpCase(EvS[EvP]);
    Inc(EvP);
  End;
  EvIdent := T;
End;

{ le prochain mot (sans le consommer) }
Function EvPeekWord : String;
Var Sv : LongInt;
Begin
  Sv := EvP;
  EvSkip;
  If (EvP <= Length(EvS)) And IsIdStart(EvS[EvP]) Then EvPeekWord := EvIdent Else EvPeekWord := '';
  EvP := Sv;
End;

Procedure SetInt(Var V : TVal; X : LongInt);
Begin
  V.K := vkInt; V.I := X; V.R := 0; V.S := '';
End;

Procedure SetReal(Var V : TVal; X : Real);
Begin
  V.K := vkReal; V.R := X; V.I := 0; V.S := '';
End;

Procedure SetBool(Var V : TVal; B : Boolean);
Begin
  V.K := vkBool; V.I := Ord(B); V.R := 0; V.S := '';
End;

Procedure SetStr(Var V : TVal; X : String);
Begin
  V.K := vkStr; V.S := X; V.I := 0; V.R := 0;
End;

Function AsReal(Var V : TVal) : Real;
Begin
  If V.K = vkReal Then AsReal := V.R Else AsReal := V.I;
End;

Function RealOk(X : Real) : Boolean;
Begin
  RealOk := (X < 1.0E300) And (X > -1.0E300);
End;

Procedure EvExpr(Var V : TVal); Forward;

{ valeur d'une constante declaree dans le source : Const NOM = expr; }
Function EvSourceConst(N : String; Var V : TVal) : Boolean;
Var L, P, Q : LongInt; S, U, Sv : String; SvP : LongInt; InConst : Boolean;
Begin
  EvSourceConst := False;
  If (EvDoc <= 0) Or (EvDepth > 8) Then Exit;
  InConst := False;
  For L := 0 To DN(EvDoc) - 1 Do
  Begin
    S := DLine(EvDoc, L);
    U := UpStr(S);
    Q := Pos('CONST', U);
    If (Q > 0) And ((Q = 1) Or Not IsIdCh(U[Q - 1])) And ((Q + 5 > Length(U)) Or Not IsIdCh(U[Q + 5])) Then InConst := True;
    If (Pos('VAR', Trim(U)) = 1) Or (Pos('TYPE', Trim(U)) = 1) Or (Pos('BEGIN', Trim(U)) = 1) Or
       (Pos('PROCEDURE', Trim(U)) = 1) Or (Pos('FUNCTION', Trim(U)) = 1) Then InConst := False;
    If Not InConst Then Continue;
    P := Pos(N, U);
    While P > 0 Do
    Begin
      If ((P = 1) Or Not IsIdCh(U[P - 1])) And ((P + Length(N) > Length(U)) Or Not IsIdCh(U[P + Length(N)])) Then
      Begin
        Q := P + Length(N);
        While (Q <= Length(U)) And (U[Q] = ' ') Do Inc(Q);
        If (Q <= Length(U)) And (U[Q] = '=') Then
        Begin
          S := Copy(S, Q + 1, 255);
          If Pos(';', S) > 0 Then S := Copy(S, 1, Pos(';', S) - 1);
          Sv := EvS; SvP := EvP;
          EvS := S; EvP := 1;
          Inc(EvDepth);
          EvExpr(V);
          Dec(EvDepth);
          EvS := Sv; EvP := SvP;
          EvSourceConst := True;
          Exit;
        End;
      End;
      U[P] := '#';
      P := Pos(N, U);
    End;
  End;
End;

Function TypeSize(N : String; Var Sz, Lo, Hi : LongInt) : Boolean;
Begin
  TypeSize := True;
  If N = 'BYTE' Then Begin Sz := 1; Lo := 0; Hi := 255; End
  Else If N = 'SHORTINT' Then Begin Sz := 1; Lo := -128; Hi := 127; End
  Else If N = 'CHAR' Then Begin Sz := 1; Lo := 0; Hi := 255; End
  Else If N = 'BOOLEAN' Then Begin Sz := 1; Lo := 0; Hi := 1; End
  Else If N = 'WORD' Then Begin Sz := 2; Lo := 0; Hi := 65535; End
  Else If N = 'INTEGER' Then Begin Sz := 2; Lo := -32768; Hi := 32767; End
  Else If N = 'LONGINT' Then Begin Sz := 4; Lo := -2147483647 - 1; Hi := 2147483647; End
  Else If N = 'LONGWORD' Then Begin Sz := 4; Lo := 0; Hi := 2147483647; End
  Else If N = 'CARDINAL' Then Begin Sz := 4; Lo := 0; Hi := 2147483647; End
  Else If N = 'POINTER' Then Begin Sz := 4; Lo := 0; Hi := 0; End
  Else If N = 'REAL' Then Begin Sz := 6; Lo := 0; Hi := 0; End
  Else If N = 'SINGLE' Then Begin Sz := 4; Lo := 0; Hi := 0; End
  Else If N = 'DOUBLE' Then Begin Sz := 8; Lo := 0; Hi := 0; End
  Else If N = 'EXTENDED' Then Begin Sz := 10; Lo := 0; Hi := 0; End
  Else If N = 'COMP' Then Begin Sz := 8; Lo := 0; Hi := 0; End
  Else If N = 'STRING' Then Begin Sz := 256; Lo := 0; Hi := 255; End
  Else TypeSize := False;
End;

Procedure EvFactor(Var V : TVal);
Var C : Char; N, T : String; X : LongInt; R, Sc : Real; A : TVal; Sz, Lo, Hi, D : LongInt; Neg : Boolean;
Begin
  SetInt(V, 0);
  If EvErr <> '' Then Exit;
  C := EvPeekCh;
  If C = '(' Then
  Begin
    Inc(EvP);
    EvExpr(V);
    If EvPeekCh <> ')' Then EvFail(Acc(') attendue')) Else Inc(EvP);
  End
  Else If (C = '-') Or (C = '+') Then
  Begin
    Inc(EvP);
    EvFactor(V);
    If C = '-' Then
    Begin
      If V.K = vkInt Then V.I := -V.I
      Else If V.K = vkReal Then V.R := -V.R
      Else EvFail(Acc('Types incompatibles'));
    End;
  End
  Else If C = '$' Then
  Begin
    Inc(EvP);
    X := 0; D := 0;
    While (EvP <= Length(EvS)) And (UpCase(EvS[EvP]) In ['0'..'9', 'A'..'F']) Do
    Begin
      If EvS[EvP] <= '9' Then X := X * 16 + Ord(EvS[EvP]) - 48
      Else X := X * 16 + Ord(UpCase(EvS[EvP])) - 55;
      Inc(EvP); Inc(D);
    End;
    If D = 0 Then EvFail(Acc('Nombre hexad^ecimal attendu'));
    If D > 8 Then EvFail(Acc('Nombre trop grand'));
    SetInt(V, X);
  End
  Else If (C >= '0') And (C <= '9') Then
  Begin
    R := 0; Neg := False;
    While (EvP <= Length(EvS)) And (EvS[EvP] >= '0') And (EvS[EvP] <= '9') Do
    Begin
      If R < 1.0E200 Then R := R * 10 + Ord(EvS[EvP]) - 48;
      Inc(EvP);
    End;
    If (EvP < Length(EvS)) And (EvS[EvP] = '.') And (EvS[EvP + 1] >= '0') And (EvS[EvP + 1] <= '9') Then
    Begin
      Neg := True;
      Inc(EvP);
      Sc := 0.1;
      While (EvP <= Length(EvS)) And (EvS[EvP] >= '0') And (EvS[EvP] <= '9') Do
      Begin
        R := R + (Ord(EvS[EvP]) - 48) * Sc;
        Sc := Sc / 10;
        Inc(EvP);
      End;
    End;
    If (EvP <= Length(EvS)) And (UpCase(EvS[EvP]) = 'E') Then
    Begin
      Neg := True;
      Inc(EvP);
      D := 1;
      If (EvP <= Length(EvS)) And (EvS[EvP] = '-') Then Begin D := -1; Inc(EvP); End
      Else If (EvP <= Length(EvS)) And (EvS[EvP] = '+') Then Inc(EvP);
      X := 0;
      While (EvP <= Length(EvS)) And (EvS[EvP] >= '0') And (EvS[EvP] <= '9') Do
      Begin
        If X < 1000 Then X := X * 10 + Ord(EvS[EvP]) - 48;
        Inc(EvP);
      End;
      If X > 300 Then
      Begin
        EvFail(Acc('Exposant trop grand'));
        Exit;
      End;
      While X > 0 Do
      Begin
        If D > 0 Then
        Begin
          If R > 1.0E299 Then
          Begin
            EvFail(Acc('D^ebordement'));
            Exit;
          End;
          R := R * 10;
        End
        Else R := R / 10;
        Dec(X);
      End;
    End;
    If Neg Or (R > 2147483647.0) Then SetReal(V, R) Else SetInt(V, Trunc(R));
  End
  Else If (C = '''') Or (C = '#') Then
  Begin
    T := '';
    While (EvP <= Length(EvS)) And ((EvS[EvP] = '''') Or (EvS[EvP] = '#')) Do
    Begin
      If EvS[EvP] = '#' Then
      Begin
        Inc(EvP);
        X := 0;
        If (EvP <= Length(EvS)) And (EvS[EvP] = '$') Then
        Begin
          Inc(EvP);
          While (EvP <= Length(EvS)) And (UpCase(EvS[EvP]) In ['0'..'9', 'A'..'F']) Do
          Begin
            If EvS[EvP] <= '9' Then X := X * 16 + Ord(EvS[EvP]) - 48 Else X := X * 16 + Ord(UpCase(EvS[EvP])) - 55;
            Inc(EvP);
          End;
        End
        Else
          While (EvP <= Length(EvS)) And (EvS[EvP] >= '0') And (EvS[EvP] <= '9') Do
          Begin
            X := X * 10 + Ord(EvS[EvP]) - 48;
            Inc(EvP);
          End;
        T := T + Chr(X And 255);
      End
      Else
      Begin
        Inc(EvP);
        Repeat
          While (EvP <= Length(EvS)) And (EvS[EvP] <> '''') Do
          Begin
            T := T + EvS[EvP];
            Inc(EvP);
          End;
          If EvP > Length(EvS) Then
          Begin
            EvFail(Acc('Cha^ine non termin^ee'));
            Exit;
          End;
          Inc(EvP);
          If (EvP <= Length(EvS)) And (EvS[EvP] = '''') Then
          Begin
            T := T + '''';
            Inc(EvP);
          End
          Else Break;
        Until False;
      End;
    End;
    SetStr(V, T);
  End
  Else If IsIdStart(C) Then
  Begin
    N := EvIdent;
    If N = 'NOT' Then
    Begin
      EvFactor(V);
      If V.K = vkBool Then V.I := 1 - V.I
      Else If V.K = vkInt Then V.I := Not V.I
      Else EvFail(Acc('Types incompatibles'));
    End
    Else If N = 'TRUE' Then SetBool(V, True)
    Else If N = 'FALSE' Then SetBool(V, False)
    Else If N = 'PI' Then SetReal(V, Pi)
    Else If N = 'MAXINT' Then SetInt(V, 32767)
    Else If N = 'MAXLONGINT' Then SetInt(V, 2147483647)
    Else If N = 'NIL' Then SetInt(V, 0)
    Else If EvPeekCh = '(' Then
    Begin
      Inc(EvP);
      If (N = 'SIZEOF') Or (N = 'HIGH') Or (N = 'LOW') Then
      Begin
        T := EvIdent;
        If Not TypeSize(T, Sz, Lo, Hi) Then
        Begin
          EvFail(Acc('Type inconnu de l''^evaluateur : ') + T);
          Exit;
        End;
        If N = 'SIZEOF' Then SetInt(V, Sz) Else If N = 'HIGH' Then SetInt(V, Hi) Else SetInt(V, Lo);
        If (T = 'CHAR') And (N <> 'SIZEOF') Then SetStr(V, Chr(V.I));
        If (T = 'BOOLEAN') And (N <> 'SIZEOF') Then SetBool(V, V.I <> 0);
      End
      Else
      Begin
        EvExpr(A);
        If EvErr <> '' Then Exit;
        If N = 'ORD' Then
        Begin
          If (A.K = vkStr) And (Length(A.S) = 1) Then SetInt(V, Ord(A.S[1]))
          Else If (A.K = vkInt) Or (A.K = vkBool) Then SetInt(V, A.I)
          Else EvFail(Acc('Ord : type ordinal attendu'));
        End
        Else If N = 'CHR' Then
        Begin
          If A.K = vkInt Then SetStr(V, Chr(A.I And 255)) Else EvFail(Acc('Chr : entier attendu'));
        End
        Else If N = 'LENGTH' Then
        Begin
          If A.K = vkStr Then SetInt(V, Length(A.S)) Else EvFail(Acc('Length : cha^ine attendue'));
        End
        Else If N = 'UPCASE' Then
        Begin
          If A.K = vkStr Then SetStr(V, UpStr(A.S)) Else EvFail(Acc('UpCase : caract^gre attendu'));
        End
        Else If (N = 'SUCC') Or (N = 'PRED') Then
        Begin
          If N = 'SUCC' Then X := 1 Else X := -1;
          If A.K = vkInt Then SetInt(V, A.I + X)
          Else If (A.K = vkStr) And (Length(A.S) = 1) Then SetStr(V, Chr((Ord(A.S[1]) + X) And 255))
          Else EvFail(Acc('Type ordinal attendu'));
        End
        Else If N = 'ODD' Then
        Begin
          If A.K = vkInt Then SetBool(V, Odd(A.I)) Else EvFail(Acc('Odd : entier attendu'));
        End
        Else If (N = 'HI') Or (N = 'LO') Then
        Begin
          If A.K <> vkInt Then EvFail(Acc('Entier attendu'))
          Else If N = 'HI' Then SetInt(V, (A.I Shr 8) And 255)
          Else SetInt(V, A.I And 255);
        End
        Else If N = 'ABS' Then
        Begin
          If A.K = vkInt Then SetInt(V, Abs(A.I))
          Else If A.K = vkReal Then SetReal(V, Abs(A.R))
          Else EvFail(Acc('Nombre attendu'));
        End
        Else If N = 'SQR' Then
        Begin
          If A.K = vkInt Then
          Begin
            If Abs(A.I) > 46340 Then SetReal(V, AsReal(A) * AsReal(A)) Else SetInt(V, A.I * A.I);
          End
          Else If A.K = vkReal Then
          Begin
            If Abs(A.R) > 1.0E150 Then EvFail(Acc('D^ebordement')) Else SetReal(V, A.R * A.R);
          End
          Else EvFail(Acc('Nombre attendu'));
        End
        Else If (N = 'SQRT') Or (N = 'SIN') Or (N = 'COS') Or (N = 'ARCTAN') Or (N = 'LN') Or (N = 'EXP') Or
                (N = 'TRUNC') Or (N = 'ROUND') Or (N = 'INT') Or (N = 'FRAC') Then
        Begin
          If (A.K <> vkInt) And (A.K <> vkReal) Then
          Begin
            EvFail(Acc('Nombre attendu'));
            Exit;
          End;
          R := AsReal(A);
          If N = 'SQRT' Then
          Begin
            If R < 0 Then EvFail(Acc('Sqrt : nombre n^egatif')) Else SetReal(V, Sqrt(R));
          End
          Else If N = 'SIN' Then
          Begin
            If Abs(R) > 1.0E15 Then EvFail(Acc('Argument trop grand')) Else SetReal(V, Sin(R));
          End
          Else If N = 'COS' Then
          Begin
            If Abs(R) > 1.0E15 Then EvFail(Acc('Argument trop grand')) Else SetReal(V, Cos(R));
          End
          Else If N = 'ARCTAN' Then SetReal(V, ArcTan(R))
          Else If N = 'LN' Then
          Begin
            If R <= 0 Then EvFail(Acc('Ln : nombre positif attendu')) Else SetReal(V, Ln(R));
          End
          Else If N = 'EXP' Then
          Begin
            If R > 690 Then EvFail(Acc('D^ebordement')) Else SetReal(V, Exp(R));
          End
          Else If (N = 'TRUNC') Or (N = 'ROUND') Then
          Begin
            If (R > 2147483647.0) Or (R < -2147483647.0) Then EvFail(Acc('Hors des bornes d''un LongInt'))
            Else If N = 'TRUNC' Then SetInt(V, Trunc(R)) Else SetInt(V, Round(R));
          End
          Else If N = 'INT' Then
          Begin
            If Abs(R) > 2147483647.0 Then SetReal(V, R) Else SetReal(V, Trunc(R));
          End
          Else
          Begin
            If Abs(R) > 2147483647.0 Then SetReal(V, 0) Else SetReal(V, R - Trunc(R));
          End;
        End
        Else EvFail(Acc('Fonction inconnue de l''^evaluateur : ') + N);
      End;
      If EvPeekCh <> ')' Then EvFail(Acc(') attendue')) Else Inc(EvP);
    End
    Else If Not EvSourceConst(N, V) Then
      EvFail(Acc('Symbole inconnu : ') + N + Acc(' (une variable demande le programme en cours d''ex^ecution, dans OS2-Zero Debugger)'));
  End
  Else If C = #0 Then EvFail(Acc('Expression incompl^gte'))
  Else EvFail(Acc('Caract^gre inattendu : ') + C);
End;

Procedure EvTerm(Var V : TVal);
Var B : TVal; Op : String; RA, RB : Real;
Begin
  EvFactor(V);
  While EvErr = '' Do
  Begin
    If EvPeekCh = '*' Then Op := '*'
    Else If EvPeekCh = '/' Then Op := '/'
    Else
    Begin
      Op := EvPeekWord;
      If (Op <> 'DIV') And (Op <> 'MOD') And (Op <> 'AND') And (Op <> 'SHL') And (Op <> 'SHR') Then Exit;
    End;
    If (Op = '*') Or (Op = '/') Then Inc(EvP) Else Op := EvIdent;
    EvFactor(B);
    If EvErr <> '' Then Exit;
    If Op = 'AND' Then
    Begin
      If (V.K = vkBool) And (B.K = vkBool) Then SetBool(V, (V.I And B.I) <> 0)
      Else If (V.K = vkInt) And (B.K = vkInt) Then SetInt(V, V.I And B.I)
      Else EvFail(Acc('Types incompatibles'));
    End
    Else If (V.K In [vkInt, vkReal]) And (B.K In [vkInt, vkReal]) Then
    Begin
      If (Op = '*') And (V.K = vkInt) And (B.K = vkInt) And (Abs(AsReal(V) * 1.0) < 46340) And (Abs(B.I) < 46340) Then
        SetInt(V, V.I * B.I)
      Else If Op = '*' Then
      Begin
        RA := AsReal(V); RB := AsReal(B);
        If (Abs(RA) > 1.0E150) And (Abs(RB) > 1.0) Or (Abs(RB) > 1.0E150) And (Abs(RA) > 1.0) Then EvFail(Acc('D^ebordement'))
        Else
        Begin
          RA := RA * RB;
          If (V.K = vkInt) And (B.K = vkInt) And (RA <= 2147483647.0) And (RA >= -2147483647.0) Then SetInt(V, V.I * B.I)
          Else SetReal(V, RA);
        End;
      End
      Else If Op = '/' Then
      Begin
        RB := AsReal(B);
        If RB = 0 Then EvFail(Acc('Division par z^ero'))
        Else
        Begin
          RA := AsReal(V);
          If (Abs(RB) < 1.0) And (Abs(RA) > 1.0E150) Then EvFail(Acc('D^ebordement')) Else SetReal(V, RA / RB);
        End;
      End
      Else If (V.K = vkInt) And (B.K = vkInt) Then
      Begin
        If Op = 'DIV' Then
        Begin
          If B.I = 0 Then EvFail(Acc('Division par z^ero')) Else SetInt(V, V.I Div B.I);
        End
        Else If Op = 'MOD' Then
        Begin
          If B.I = 0 Then EvFail(Acc('Division par z^ero')) Else SetInt(V, V.I Mod B.I);
        End
        Else If Op = 'SHL' Then SetInt(V, V.I Shl (B.I And 31))
        Else SetInt(V, V.I Shr (B.I And 31));
      End
      Else EvFail(Acc('Op^erande entier attendu pour ') + Op);
    End
    Else EvFail(Acc('Types incompatibles'));
  End;
End;

Procedure EvSimple(Var V : TVal);
Var B : TVal; Op : String; RA : Real;
Begin
  EvTerm(V);
  While EvErr = '' Do
  Begin
    If EvPeekCh = '+' Then Op := '+'
    Else If EvPeekCh = '-' Then Op := '-'
    Else
    Begin
      Op := EvPeekWord;
      If (Op <> 'OR') And (Op <> 'XOR') Then Exit;
    End;
    If (Op = '+') Or (Op = '-') Then Inc(EvP) Else Op := EvIdent;
    EvTerm(B);
    If EvErr <> '' Then Exit;
    If (Op = 'OR') Or (Op = 'XOR') Then
    Begin
      If (V.K = vkBool) And (B.K = vkBool) Then
      Begin
        If Op = 'OR' Then SetBool(V, (V.I Or B.I) <> 0) Else SetBool(V, (V.I Xor B.I) <> 0);
      End
      Else If (V.K = vkInt) And (B.K = vkInt) Then
      Begin
        If Op = 'OR' Then SetInt(V, V.I Or B.I) Else SetInt(V, V.I Xor B.I);
      End
      Else EvFail(Acc('Types incompatibles'));
    End
    Else If (Op = '+') And (V.K = vkStr) And (B.K = vkStr) Then SetStr(V, Copy(V.S + B.S, 1, 255))
    Else If (V.K In [vkInt, vkReal]) And (B.K In [vkInt, vkReal]) Then
    Begin
      If Op = '+' Then RA := AsReal(V) + AsReal(B) Else RA := AsReal(V) - AsReal(B);
      If Not RealOk(RA) Then EvFail(Acc('D^ebordement'))
      Else If (V.K = vkInt) And (B.K = vkInt) And (RA <= 2147483647.0) And (RA >= -2147483647.0) Then
      Begin
        If Op = '+' Then SetInt(V, V.I + B.I) Else SetInt(V, V.I - B.I);
      End
      Else SetReal(V, RA);
    End
    Else EvFail(Acc('Types incompatibles'));
  End;
End;

Procedure EvExpr(Var V : TVal);
Var B : TVal; Op : String; C : Char; Cmp : LongInt; RA, RB : Real;
Begin
  EvSimple(V);
  If EvErr <> '' Then Exit;
  C := EvPeekCh;
  Op := '';
  If C = '=' Then Op := '='
  Else If C = '<' Then
  Begin
    Op := '<';
    If (EvP < Length(EvS)) And (EvS[EvP + 1] = '>') Then Op := '<>'
    Else If (EvP < Length(EvS)) And (EvS[EvP + 1] = '=') Then Op := '<=';
  End
  Else If C = '>' Then
  Begin
    Op := '>';
    If (EvP < Length(EvS)) And (EvS[EvP + 1] = '=') Then Op := '>=';
  End;
  If Op = '' Then Exit;
  EvP := EvP + Length(Op);
  EvSimple(B);
  If EvErr <> '' Then Exit;
  Cmp := 0;
  If (V.K = vkStr) And (B.K = vkStr) Then
  Begin
    If V.S < B.S Then Cmp := -1 Else If V.S > B.S Then Cmp := 1;
  End
  Else If (V.K In [vkInt, vkReal]) And (B.K In [vkInt, vkReal]) Then
  Begin
    RA := AsReal(V); RB := AsReal(B);
    If RA < RB Then Cmp := -1 Else If RA > RB Then Cmp := 1;
  End
  Else If (V.K = vkBool) And (B.K = vkBool) Then
  Begin
    If V.I < B.I Then Cmp := -1 Else If V.I > B.I Then Cmp := 1;
  End
  Else
  Begin
    EvFail(Acc('Types incompatibles'));
    Exit;
  End;
  If Op = '=' Then SetBool(V, Cmp = 0)
  Else If Op = '<>' Then SetBool(V, Cmp <> 0)
  Else If Op = '<' Then SetBool(V, Cmp < 0)
  Else If Op = '>' Then SetBool(V, Cmp > 0)
  Else If Op = '<=' Then SetBool(V, Cmp <= 0)
  Else SetBool(V, Cmp >= 0);
End;

Function RealStr(R : Real) : String;
Var S : String;
Begin
  If (Abs(R) >= 1.0E-4) And (Abs(R) < 1.0E15) Or (R = 0) Then
  Begin
    Str(R : 0 : 10, S);
    If Pos('.', S) > 0 Then
    Begin
      While S[Length(S)] = '0' Do Delete(S, Length(S), 1);
      If S[Length(S)] = '.' Then S := S + '0';
    End;
  End
  Else Str(R, S);
  RealStr := Trim(S);
End;

Function QuoteStr(S : String) : String;
Var R : String; K : LongInt;
Begin
  R := '''';
  For K := 1 To Length(S) Do
  Begin
    If S[K] < ' ' Then R := R + '''#' + IStr(Ord(S[K])) + ''''
    Else If S[K] = '''' Then R := R + ''''''
    Else R := R + S[K];
  End;
  QuoteStr := Copy(R + '''', 1, 255);
End;

{ evaluation d'une expression (avec specificateur ,H ,C ,D) ; Ok faux
  si erreur (le texte rendu est alors le message) }
Function Evaluate(E : String; Var Ok : Boolean) : String;
Var V : TVal; Fmt : Char; P : LongInt;
Begin
  Ok := False;
  Fmt := ' ';
  P := Length(E);
  While (P > 0) And (E[P] = ' ') Do Dec(P);
  If (P > 2) And (E[P - 1] = ',') And (UpCase(E[P]) In ['H', 'C', 'D', 'X']) Then
  Begin
    Fmt := UpCase(E[P]);
    E := Copy(E, 1, P - 2);
  End;
  EvS := E; EvP := 1; EvErr := ''; EvDepth := 0;
  EvDoc := ActiveDoc;
  If EvDoc <= 0 Then EvDoc := -1;
  If (EvDoc < 0) And (TopEditWin >= 0) Then EvDoc := Wins[TopEditWin].Doc;
  If Trim(E) = '' Then
  Begin
    Evaluate := '';
    Exit;
  End;
  EvExpr(V);
  If (EvErr = '') And (EvPeekCh <> #0) Then EvFail(Acc('Fin d''expression attendue'));
  If EvErr <> '' Then
  Begin
    Evaluate := EvErr;
    Exit;
  End;
  Ok := True;
  Case V.K Of
    vkInt :
      If (Fmt = 'H') Or (Fmt = 'X') Then Evaluate := '$' + HexStr(V.I, 1)
      Else If Fmt = 'C' Then Evaluate := QuoteStr(Chr(V.I And 255))
      Else Evaluate := IStr(V.I);
    vkReal : Evaluate := RealStr(V.R);
    vkBool : If V.I <> 0 Then Evaluate := 'True' Else Evaluate := 'False';
    vkStr :
      If (Fmt = 'D') And (Length(V.S) = 1) Then Evaluate := IStr(Ord(V.S[1]))
      Else Evaluate := QuoteStr(V.S);
  End;
End;

{ ==================================================================== }
{ Partie 16 - Aide integree                                            }
{ ==================================================================== }
{ Les rubriques sont construites au demarrage (HT : nouvelle rubrique,
  HK : mots-cles de Ctrl+F1, H : une ligne). Un lien s'ecrit ~texte|ID~
  (ou ~MOT~ : la rubrique MOT). Fenetre d'aide : Tab / Maj+Tab
  choisissent un lien, Entree (ou double clic) le suit, Alt+F1 revient,
  Echap ferme. Dans l'index, la frappe cherche le mot. }

Const
  MaxTopic = 260;
  MaxHLink = 200;

Var
  HelpT : TText;
  HTopId : Array[0..MaxTopic - 1] Of String[20];
  HTopTitle : Array[0..MaxTopic - 1] Of String[50];
  HTopKeys : Array[0..MaxTopic - 1] Of String[80];
  HTopFirst, HTopCount : Array[0..MaxTopic - 1] Of LongInt;
  NTopic : LongInt;
  HLinkL, HLinkC, HLinkW : Array[0..MaxHLink - 1] Of LongInt;
  HLinkId : Array[0..MaxHLink - 1] Of String[20];
  NHLink : LongInt;
  HelpTop : LongInt;
  HelpSearch : String;

Procedure HT(Id, Title : String);
Begin
  If NTopic >= MaxTopic Then Exit;
  HTopId[NTopic] := Id;
  HTopTitle[NTopic] := Acc(Title);
  HTopKeys[NTopic] := ',' + Id + ',';
  HTopFirst[NTopic] := HelpT.N;
  HTopCount[NTopic] := 0;
  Inc(NTopic);
End;

Procedure HK(Keys : String);
Begin
  If NTopic > 0 Then HTopKeys[NTopic - 1] := HTopKeys[NTopic - 1] + UpStr(Keys) + ',';
End;

Procedure H(S : String);
Begin
  If NTopic = 0 Then Exit;
  TxAdd(HelpT, Acc(S));
  Inc(HTopCount[NTopic - 1]);
End;

Function FindTopic(Id : String) : LongInt;
Var K : LongInt;
Begin
  FindTopic := -1;
  Id := UpStr(Id);
  For K := 0 To NTopic - 1 Do
    If HTopId[K] = Id Then
    Begin
      FindTopic := K;
      Exit;
    End;
  For K := 0 To NTopic - 1 Do
    If Pos(',' + Id + ',', HTopKeys[K]) > 0 Then
    Begin
      FindTopic := K;
      Exit;
    End;
End;

{ texte affiche d'une ligne d'aide (liens sans leur marque) et liens }
Function HelpLineText(Const S : String; L : LongInt; Collect : Boolean) : String;
Var R, Lnk, Id : String; K, P : LongInt;
Begin
  R := '';
  K := 1;
  While K <= Length(S) Do
  Begin
    If S[K] = '~' Then
    Begin
      Inc(K);
      Lnk := '';
      While (K <= Length(S)) And (S[K] <> '~') Do
      Begin
        Lnk := Lnk + S[K];
        Inc(K);
      End;
      Inc(K);
      P := Pos('|', Lnk);
      If P > 0 Then
      Begin
        Id := Copy(Lnk, P + 1, 255);
        Lnk := Copy(Lnk, 1, P - 1);
      End
      Else Id := UpStr(Plain(Lnk));
      If Collect And (NHLink < MaxHLink) Then
      Begin
        HLinkL[NHLink] := L; HLinkC[NHLink] := Length(R); HLinkW[NHLink] := Length(Lnk);
        HLinkId[NHLink] := Id;
        Inc(NHLink);
      End;
      R := R + Lnk;
    End
    Else
    Begin
      R := R + S[K];
      Inc(K);
    End;
  End;
  HelpLineText := R;
End;

Procedure CollectLinks;
Var K : LongInt;
Begin
  NHLink := 0;
  If (HelpTopic < 0) Or (HelpTopic >= NTopic) Then Exit;
  For K := 0 To HTopCount[HelpTopic] - 1 Do
    Dummy := Length(HelpLineText(TxGet(HelpT, HTopFirst[HelpTopic] + K), K, True));
  If HelpLinkSel >= NHLink Then HelpLinkSel := NHLink - 1;
  If (HelpLinkSel < 0) And (NHLink > 0) Then HelpLinkSel := 0;
End;

Procedure OpenHelpWin;
Var W : LongInt;
Begin
  If (HelpWin >= 0) And Wins[HelpWin].Used Then
  Begin
    ActivateWin(HelpWin);
    Exit;
  End;
  W := NewWin(wkHelp, -1, 3, DeskTop + 2, ScrW - 4, DeskBot - 2);
  If W < 0 Then Exit;
  Wins[W].Num := 0;
  HelpWin := W;
End;

Procedure GoTopic(T : LongInt; Push : Boolean);
Begin
  If (T < 0) Or (T >= NTopic) Then Exit;
  If Push And (HelpTopic >= 0) And (HelpTopic <> T) Then
  Begin
    If HelpHistN >= 32 Then
    Begin
      Move(HelpHist[1], HelpHist[0], 31 * SizeOf(LongInt));
      HelpHistN := 31;
    End;
    HelpHist[HelpHistN] := HelpTopic;
    Inc(HelpHistN);
  End;
  HelpTopic := T;
  HelpTop := 0;
  HelpLinkSel := 0;
  HelpSearch := '';
  CollectLinks;
  OpenHelpWin;
End;

Procedure ShowHelpTopic(Id : String);
Var T : LongInt;
Begin
  If TestMode Then Exit;
  T := FindTopic(Id);
  If T < 0 Then T := FindTopic('AIDE');
  GoTopic(T, True);
End;

{ Ctrl+F1 : rubrique du mot du curseur ; sinon l'index }
Procedure ShowHelpWord(W : String);
Var T : LongInt;
Begin
  T := FindTopic(UpStr(W));
  If T < 0 Then
  Begin
    T := FindTopic('INDEX');
    GoTopic(T, True);
    If W <> '' Then StatusInfo := Acc('Pas de rubrique pour ') + W + Acc(' : index de l''aide');
    Exit;
  End;
  GoTopic(T, True);
End;

Procedure HelpBack;
Begin
  If HelpHistN <= 0 Then
  Begin
    StatusInfo := Acc('Pas de rubrique pr^ec^edente');
    Exit;
  End;
  Dec(HelpHistN);
  HelpTopic := HelpHist[HelpHistN];
  HelpTop := 0; HelpLinkSel := 0;
  CollectLinks;
  OpenHelpWin;
End;

Procedure DrawHelpWin(W : LongInt; Act : Boolean);
Var X1, Y1, X2, Y2, R, K, L, A, J : LongInt; S, T : String;
Begin
  X1 := Wins[W].X1; Y1 := Wins[W].Y1; X2 := Wins[W].X2; Y2 := Wins[W].Y2;
  If (HelpTopic < 0) Or (HelpTopic >= NTopic) Then T := 'Aide' Else T := 'Aide - ' + HTopTitle[HelpTopic];
  FillR(X1, Y1, X2, Y2, ' ', Pal[clHelpText]);
  WinFrame(W, Act, Pal[clHelpFrame], Pal[clHelpFrame], (Pal[clHelpFrame] And $F0) Or $0A, T);
  If (HelpTopic < 0) Or (HelpTopic >= NTopic) Then Exit;
  R := Y2 - Y1 - 1;
  For K := 0 To R - 1 Do
  Begin
    L := HelpTop + K;
    If L >= HTopCount[HelpTopic] Then Break;
    S := TxGet(HelpT, HTopFirst[HelpTopic] + L);
    T := HelpLineText(S, L, False);
    A := Pal[clHelpText];
    { titre (ligne qui commence par =) }
    If (T <> '') And (T[1] = '=') Then
    Begin
      Delete(T, 1, 1);
      A := Pal[clHelpHead];
    End;
    PutS(X1 + 2, Y1 + 1 + K, Copy(T, 1, X2 - X1 - 3), A);
  End;
  For J := 0 To NHLink - 1 Do
    If (HLinkL[J] >= HelpTop) And (HLinkL[J] < HelpTop + R) Then
    Begin
      If J = HelpLinkSel Then A := Pal[clHelpLinkSel] Else A := Pal[clHelpLink];
      For K := 0 To HLinkW[J] - 1 Do
        If X1 + 2 + HLinkC[J] + K < X2 Then
          AttrR(X1 + 2 + HLinkC[J] + K, Y1 + 1 + HLinkL[J] - HelpTop, X1 + 2 + HLinkC[J] + K,
                Y1 + 1 + HLinkL[J] - HelpTop, A);
    End;
  If Act Then VScroll(X2, Y1 + 1, Y2 - 1, HelpTop, MaxI(1, HTopCount[HelpTopic] - R + 1), Pal[clEdScroll]);
End;

Procedure HelpScrollToLink(W : LongInt);
Var R : LongInt;
Begin
  If (HelpLinkSel < 0) Or (HelpLinkSel >= NHLink) Then Exit;
  R := Wins[W].Y2 - Wins[W].Y1 - 1;
  If HLinkL[HelpLinkSel] < HelpTop Then HelpTop := HLinkL[HelpLinkSel];
  If HLinkL[HelpLinkSel] >= HelpTop + R Then HelpTop := HLinkL[HelpLinkSel] - R + 1;
End;

Procedure HelpFollow;
Var T : LongInt;
Begin
  If (HelpLinkSel < 0) Or (HelpLinkSel >= NHLink) Then Exit;
  T := FindTopic(HLinkId[HelpLinkSel]);
  If T < 0 Then StatusErr := Acc('Rubrique absente : ') + HLinkId[HelpLinkSel]
  Else GoTopic(T, True);
End;

{ touche dans la fenetre d'aide ; vrai si traitee }
Function HelpKey(W : LongInt; Var E : TEvent) : Boolean;
Var R, Mx, K, J : LongInt; C : Char;
Begin
  HelpKey := True;
  R := Wins[W].Y2 - Wins[W].Y1 - 1;
  Mx := MaxI(0, HTopCount[HelpTopic] - R);
  If E.Key = kbTab Then
  Begin
    If NHLink > 0 Then HelpLinkSel := (HelpLinkSel + 1) Mod NHLink;
    HelpScrollToLink(W);
  End
  Else If E.Key = kbShTab Then
  Begin
    If NHLink > 0 Then HelpLinkSel := (HelpLinkSel + NHLink - 1) Mod NHLink;
    HelpScrollToLink(W);
  End
  Else If E.Key = kbEnter Then HelpFollow
  Else If E.Key = kbEsc Then CloseWinRaw(W)
  Else If E.Key = kbUp Then HelpTop := MaxI(0, HelpTop - 1)
  Else If E.Key = kbDown Then HelpTop := MinI(Mx, HelpTop + 1)
  Else If E.Key = kbPgUp Then HelpTop := MaxI(0, HelpTop - R)
  Else If E.Key = kbPgDn Then HelpTop := MinI(Mx, HelpTop + R)
  Else If (E.Key = kbHome) Or (E.Key = kbCtPgUp) Then HelpTop := 0
  Else If (E.Key = kbEnd) Or (E.Key = kbCtPgDn) Then HelpTop := Mx
  Else If E.Key = kbBack Then
  Begin
    If HelpSearch <> '' Then Delete(HelpSearch, Length(HelpSearch), 1);
  End
  Else If (E.Key > 32) And (E.Key < 256) Then
  Begin
    { recherche dans les liens (index) : le texte tape }
    C := UpCase(Chr(E.Key));
    HelpSearch := HelpSearch + C;
    For J := 0 To NHLink - 1 Do
    Begin
      K := J;
      If Copy(UpStr(Plain(HelpLineText(TxGet(HelpT, HTopFirst[HelpTopic] + HLinkL[K]), -1, False))), HLinkC[K] + 1,
              Length(HelpSearch)) = HelpSearch Then
      Begin
        HelpLinkSel := K;
        HelpScrollToLink(W);
        Exit;
      End;
    End;
    HelpSearch := C;
  End
  Else HelpKey := False;
End;

{ clic dans la fenetre d'aide : un lien (double clic : le suivre) }
Procedure HelpClick(W : LongInt; Var E : TEvent);
Var L, C, J : LongInt;
Begin
  L := E.MY - Wins[W].Y1 - 1 + HelpTop;
  C := E.MX - Wins[W].X1 - 2;
  For J := 0 To NHLink - 1 Do
    If (HLinkL[J] = L) And (C >= HLinkC[J]) And (C < HLinkC[J] + HLinkW[J]) Then
    Begin
      If (HelpLinkSel = J) Or E.Dbl Then
      Begin
        HelpLinkSel := J;
        HelpFollow;
      End
      Else HelpLinkSel := J;
      Exit;
    End;
End;

{ boite A propos (comme celle de TP7 : grise, bouton OK vert) }
{ boite verte (comme celle de l'EDI d'origine), texte d'OS2-Zero }
Procedure AboutBox;
Var Sv : Array[0..NCol - 1] Of Byte; K : LongInt;
Begin
  If TestMode Then Exit;
  For K := 0 To NCol - 1 Do Sv[K] := Pal[K];
  Pal[clDlg] := $2F; Pal[clDlgFrame] := $2F; Pal[clLabel] := $2F; Pal[clLabelHot] := $2E;
  Pal[clBtn] := $70; Pal[clBtnDef] := $7F; Pal[clBtnFocus] := $70; Pal[clBtnHot] := $74; Pal[clBtnShadow] := $20;
  DlgBegin(46, 16, 'A propos', 'APROPOS');
  Dummy := AddCtl(ckStatic, 15, 2, 14, 1, 'Bor'#130'al Pascal');
  Dummy := AddCtl(ckStatic, 17, 3, 11, 1, 'Version ' + Version);
  Dummy := AddCtl(ckStatic, 9, 5, 27, 1, Acc('EDI en mode texte d''OS2-Zero'));
  Dummy := AddCtl(ckStatic, 6, 6, 33, 1, Acc('compilateur OS2PC, navigateur d''objets'));
  Dummy := AddCtl(ckStatic, 11, 8, 24, 1, '(c) 2026 Sylvain Maltais');
  Dummy := AddCtl(ckStatic, 11, 9, 23, 1, 'www.gladir.com/os2-0');
  Dummy := AddButton(17, 12, 12, '  ~O~K  ', cmOK, True);
  Dummy := DlgExec;
  DlgEnd;
  For K := 0 To NCol - 1 Do Pal[K] := Sv[K];
End;

{ Aide, Fichiers d'aide : reference complete PASCAL.INF dans VIEW.EXE }
Procedure HelpFiles;
Var Vw, Inf : String; Rc, R, I : LongInt; Res : Array[0..1] Of LongInt;
Begin
  Vw := 'C:\VIEW.EXE';
  If Not FileExists(Vw) Then Vw := ExeDir + 'VIEW.EXE';
  Inf := 'C:\PASCAL.INF';
  If Not FileExists(Inf) Then Inf := ExeDir + 'PASCAL.INF';
  DlgBegin(60, 13, 'Fichiers d''aide', 'AIDE');
  Dummy := AddStatic(3, 2, 'Aide int^egr^ee : BP.EXE (toujours charg^ee).');
  Dummy := AddStatic(3, 4, 'R^ef^erence compl^gte du langage :');
  I := AddInput(3, 5, 52, Inf, 79);
  If FileExists(Vw) Then Dummy := AddStatic(3, 7, 'Lecteur : ' + Vw + ' (bureau PM)')
  Else Dummy := AddStatic(3, 7, 'VIEW.EXE est introuvable.');
  Dummy := AddButton(8, 9, 14, '~O~uvrir', cmOK, True);
  Dummy := AddButton(24, 9, 12, 'Annuler', cmCancel, False);
  Dummy := AddButton(38, 9, 12, 'Aide', cmHelpBtn, False);
  Repeat
    R := DlgExec;
    If R = cmHelpBtn Then ShowHelpTopic('AIDE');
  Until R <> cmHelpBtn;
  Inf := Trim(Ctl[I].Text);
  DlgEnd;
  If R <> cmOK Then Exit;
  If Not FileExists(Vw) Then
  Begin
    ErrorBox(Acc('VIEW.EXE est introuvable.'));
    Exit;
  End;
  If Not FileExists(Inf) Then
  Begin
    ErrorBox(Acc('Fichier introuvable : ') + Inf);
    Exit;
  End;
  SetArgs(Vw, Inf);
  Res[0] := 0; Res[1] := 0;
  Rc := DosExecPgm(LongInt(@FailBuf), 64, 4, LongInt(@ArgBuf), 0, LongInt(@Res), Z(Vw));
  If Rc <> 0 Then ErrorBox(Acc('Impossible de lancer ') + Vw + ' (erreur ' + IStr(Rc) + ').')
  Else StatusInfo := Inf + Acc(' ouvert dans VIEW.EXE (bureau PM)');
End;

{ ---- contenu de l'aide ---- }

Procedure BuildHelpMain;
Begin
  HT('AIDE', 'Sommaire');
  H('=Bor'#130'al Pascal - Sommaire de l''aide');
  H('');
  H('  ~Utiliser l''aide|UTILISER~            ~Index|INDEX~');
  H('');
  H('=Environnement');
  H('  ~Les menus|MENUS~                  ~Touches de l''^editeur|TOUCHES~');
  H('  ~Fen^xtres|CMD_FENETRES~                     ~Souris|SOURIS~');
  H('  ~Fen^xtre OS/2 et plein ^ecran|SESSION~');
  H('  ~Compiler avec OS2PC|CMD_COMPILER~       ~Ex^ecuter|CMD_EXECUTER~');
  H('  ~Navigateur d''objets|NAVIGATEUR~       ~Menu syst^eme|MENU_SYSTEME~');
  H('  ~D^eboguer|CMD_DEBOGAGE~                   ~Configuration BP.TP|OPT_CONFIG~');
  H('');
  H('=Langage');
  H('  ~Langage Pascal|LANGAGE~             ~Mots r^eserv^es|RESERVES~');
  H('  ~Directives de compilation|DIRECTIVES~  ~Types|TYPES~');
  H('  ~Instructions|INSTRUCTIONS~               ~Proc^edures et fonctions|PROCFUNC~');
  H('  ~Unit^es standard|UNITES~            ~Op^erateurs|OPERATEURS~');
  H('');
  H('=Messages');
  H('  ~Erreurs du compilateur|ERREURS~     ~Erreurs d''ex^ecution|RUNTIME~');
  H('');
  H('  ~A propos de Bor'#130'al Pascal|APROPOS~');

  HT('UTILISER', 'Utiliser l''aide');
  H('=Utiliser l''aide');
  H('');
  H('F1 ouvre l''aide sur ce que vous faites : la commande du menu en');
  H('surbrillance, la bo^ite de dialogue ouverte, ou ce sommaire.');
  H('Ctrl+F1 donne la rubrique du mot sous le curseur de l''^editeur');
  H('(WriteLn, Begin, $R...). Maj+F1 ouvre l''~index|INDEX~.');
  H('');
  H('Dans une rubrique, les mots en surbrillance sont des liens :');
  H('  Tab, Maj+Tab   lien suivant, lien pr^ec^edent');
  H('  Entr^ee         suivre le lien choisi (ou double clic)');
  H('  Alt+F1         rubrique pr^ec^edente');
  H('  ^Echap          fermer la fen^xtre d''aide');
  H('Dans l''index, tapez le d^ebut d''un mot pour y aller.');
  H('');
  H('La r^ef^erence compl^gte du langage (PASCAL.INF) s''ouvre dans');
  H('VIEW.EXE par Aide, ~Fichiers d''aide|AIDE~.');
  H('');
  H('Retour au ~sommaire|AIDE~');

  HT('APROPOS', 'A propos');
  H('=Bor'#130'al Pascal ' + Version);
  H('');
  H('EDI texte d''OS2-Zero : un environnement de d^eveloppement dans');
  H('l''esprit de l''EDI classique des ann^ees 1990, mais qui compile avec');
  H('OS2PC, le compilateur Pascal d''OS2-Zero, et produit des programmes');
  H('OS/2 32 bits (PE ou LX) ou MS-DOS 16 bits.');
  H('');
  H('Programme OS/2 32 bits en mode texte : il fonctionne en plein ^ecran');
  H('ou dans une fen^xtre OS/2, sans la limite de 64 Ko ni celle de la');
  H('m^emoire conventionnelle.');
  H('');
  H(#184' 2026 Sylvain Maltais - www.gladir.com/os2-0');
  H('');
  H('Voir aussi : ~Sommaire|AIDE~');

  HT('SESSION', 'Fen^xtre OS/2 et plein ^ecran');
  H('=Fen^xtre OS/2 et plein ^ecran');
  H('');
  H('Bor'#130'al Pascal s''ex^ecute dans une session OS/2 en mode texte');
  H('(80 colonnes, 25 lignes). La souris fonctionne dans les deux cas.');
  H('');
  H('Dans une fen^xtre OS/2, la fen^xtre garde pour elle quelques touches :');
  H('  Maj+Inser   colle le presse-papiers de PM (comme une frappe) ;');
  H('              utilisez Ctrl+K C pour copier un bloc dans le fichier');
  H('  Ctrl+Inser  copie dans le presse-papiers de PM ; Ctrl+K K / B');
  H('  Maj+fl^eche haut / bas, Maj+PgPr^ec / PgSuiv : d^efilement de la');
  H('              fen^xtre ; utilisez Ctrl+K B et Ctrl+K K pour marquer');
  H('              un bloc, ou la souris (glisser).');
  H('  F10         ouvre la barre de menus (Ctrl+F10 aussi) ; Alt+Espace');
  H('              ouvre le menu de la fen^xtre');
  H('  Alt+F9      r^eduit la fen^xtre : Compiler, Compiler (Alt+C C) ou');
  H('              un clic sur Alt+F9 dans la ligne d''^etat');
  H('  Alt+F10     agrandit la fen^xtre : bouton droit pour le menu local');
  H('  Alt+F5      restaure la fen^xtre : D^eboguer, ^Ecran utilisateur');
  H('  Alt+F4      ferme la fen^xtre apr^gs confirmation : l''EDI est alors');
  H('              arr^xt^e sans enregistrer ; quittez plut^ot par Alt+X');
  H('En plein ^ecran, toutes les touches arrivent ^a l''EDI.');
  H('');
  H('Voir aussi : ~Touches de l''^editeur|TOUCHES~, ~Souris|SOURIS~');

  HT('SOURIS', 'Souris');
  H('=Souris');
  H('');
  H('  Clic sur la barre de menus      ouvre le menu');
  H('  Clic dans le texte              place le curseur');
  H('  Glisser dans le texte           marque un bloc (plein ^ecran)');
  H('  Maj+clic                         ^etend le bloc jusqu''au clic');
  H('  Double clic                      marque le mot');
  H('  Clic sur ['#254']                      ferme la fen^xtre');
  H('  Clic sur ['#24']                      zoom');
  H('  Glisser le titre                 d^eplace la fen^xtre');
  H('  Glisser le coin inf^erieur droit change sa taille');
  H('  Clic sur l''ascenseur             d^efile');
  H('  Bouton droit                     menu local (Alt+F10)');
  H('  Ctrl+bouton droit                action de Options, Environnement,');
  H('                                   Souris');
  H('  Clic sur la ligne d''^etat        la commande de la touche');
  H('');
  H('Dans une fen^xtre OS/2 la fen^xtre ne transmet que les clics : glisser');
  H('n''y marque pas de bloc (utilisez Maj+clic).');
End;

Procedure BuildHelpMenus;
Begin
  HT('MENUS', 'Les menus');
  H('=Les menus');
  H('');
  H('F10 ou Alt+lettre ouvre la barre de menus ; les fl^eches choisissent,');
  H('Entr^ee ex^ecute, ^Echap ferme. La lettre en surbrillance choisit une');
  H('commande directement.');
  H('');
  H('  ~'#240'|MENU_SYSTEME~            menu syst^eme : ^a propos, bureau, outils');
  H('  ~Fichier|MENU_FICHIER~      fichiers, impression, invite OS/2, quitter');
  H('  ~'#144'diter|MENU_EDITION~       annuler, presse-papiers');
  H('  ~Chercher|MENU_CHERCHER~     chercher, remplacer, navigateur d''objets');
  H('  ~Ex^ecuter|CMD_EXECUTER~     ex^ecuter, pas ^a pas, param^etres');
  H('  ~Compiler|CMD_COMPILER~     compiler, make, build, destination');
  H('  ~D^eboguer|CMD_DEBOGAGE~     points d''arr^xt, espions, ^evaluer');
  H('  ~Outils|CMD_OUTILS~       messages, grep, outils configurables');
  H('  ~Options|MENU_OPTIONS~      compilateur, r^epertoires, environnement');
  H('  ~Fen^xtre|CMD_FENETRES~      disposition et choix des fen^xtres');
  H('  ~Aide|AIDE~         cette aide');
  H('');
  H('Alt+S ouvre aussi Chercher et Alt+W Fen^xtre (touches d''origine) ;');
  H('Alt+Espace ouvre le menu syst^eme en plein ^ecran (dans une fen^xtre');
  H('OS/2, Alt+Espace est le menu de la fen^xtre : cliquez sur '#240').');

  HT('MENU_FICHIER', 'Menu Fichier');
  H('=Menu Fichier');
  H('');
  H('  ~Nouveau|CMD_NOUVEAU~                 nouvelle fen^xtre NONAMEnn.PAS');
  H('  ~Ouvrir|CMD_OUVRIR~            F3     ouvre un fichier');
  H('  ~Enregistrer|CMD_ENREG~       F2     enregistre le fichier actif');
  H('  Enregistrer sous           autre nom ou autre r^epertoire');
  H('  Tout enregistrer           tous les fichiers modifi^es');
  H('  ~T^el^echarger des projets|CMD_PROJETS~  MonsterBook et autres d^ep^ots');
  H('  ~Changer de r^epertoire|CMD_CHDIR~');
  H('  ~Imprimer|CMD_IMPRIMER~                imprime le fichier ou le bloc');
  H('  Configuration de l''imprimante');
  H('  ~Invite de commandes OS/2|CMD_SESSION~');
  H('  ~Quitter|CMD_QUITTER~           Alt+X');
  H('Les derniers fichiers ferm^es suivent : choisissez-en un pour le');
  H('rouvrir ^a la m^eme ligne.');

  HT('CMD_NOUVEAU', 'Nouveau');
  H('=Fichier, Nouveau');
  H('');
  H('Ouvre une fen^xtre d''^edition vide nomm^ee NONAME00.PAS, NONAME01.PAS...');
  H('Le nom d^efinitif est demand^e ^a l''enregistrement (F2).');
  H('Un source sans nom peut ^etre compil^e : l''ex^ecutable va dans le');
  H('r^epertoire de travail.');

  HT('CMD_OUVRIR', 'Ouvrir');
  HK('F3');
  H('=Fichier, Ouvrir (F3)');
  H('');
  H('Le champ Nom accepte un nom de fichier, un masque (*.PAS) ou un');
  H('r^epertoire. La liste montre les fichiers du masque, puis ..\, les');
  H('r^epertoires et les unit^es (C:\, D:\...). Entr^ee ou double clic sur un');
  H('r^epertoire y va ; sur un fichier, l''ouvre. Fl^eche bas dans le champ');
  H('Nom : historique. Le bas de la bo^ite montre le chemin, la taille et');
  H('la date du fichier choisi.');
  H('');
  H('Ouvrir ajoute une fen^xtre ; Remplacer met le fichier dans la fen^xtre');
  H('active (le fichier qui s''y trouvait est ferm^e). Un fichier d^ej^a ouvert');
  H('est seulement mis au premier plan.');
  H('Il n''y a pas de limite de 64 Ko : le texte est dans la m^emoire du');
  H('programme OS/2 32 bits ; une ligne fait au plus 255 caract^gres.');

  HT('CMD_ENREG', 'Enregistrer');
  HK('F2');
  H('=Fichier, Enregistrer (F2)');
  H('');
  H('Enregistre le fichier de la fen^xtre active (lignes termin^ees par');
  H('CR LF). Un fichier sans nom passe par Enregistrer sous.');
  H('Options, Environnement, ^Editeur : copie .BAK de l''ancienne version,');
  H('tabulations ^a la place des espaces de t^ete.');
  H('Enregistrer sous : choisit un nouveau nom ; Tout enregistrer :');
  H('enregistre tous les fichiers modifi^es (marqu^es * en bas du cadre).');

  HT('CMD_CHDIR', 'Changer de r^epertoire');
  H('=Fichier, Changer de r^epertoire');
  H('');
  H('Le r^epertoire courant est celui des bo^ites Ouvrir et des programmes');
  H('lanc^es. Tapez un chemin ou choisissez dans l''arborescence ; Chdir');
  H('descend dans le r^epertoire choisi, Retour revient au r^epertoire de');
  H('d^epart, OK l''adopte.');

  HT('CMD_PROJETS', 'T^el^echarger des projets');
  H('=Fichier, T^el^echarger des projets');
  H('');
  H('Copie des projets externes (d^ep^ots de sources) sur le disque, pour');
  H('les ouvrir et les compiler ici. La liste montre le nom, le r^epertoire');
  H('de destination et l''^etat de chaque projet (T^el^echarg^e, Incomplet,');
  H('Pr^esent : r^epertoire d^ej^a rempli, Non t^el^echarg^e).');
  H('');
  H('  MonsterBook  pr^ed^efini (github.com/gladir/MonsterBook), copi^e');
  H('               dans C:\SOURCE\CHANTAL\ ; ni modifi^e ni supprim^e');
  H('  Corail       pr^ed^efini (github.com/gladir/corail), copi^e dans');
  H('               C:\SOURCE\CORAIL\ ; ni modifi^e ni supprim^e');
  H('  T^el^echarger  copie le projet choisi (Entr^ee ou double clic aussi)');
  H('  Ajouter      nom, adresse du d^ep^ot, branche (vide : par d^efaut)');
  H('  Modifier     change un projet ajout^e (son ^etat est oubli^e)');
  H('  Supprimer    retire un projet de la liste (ses fichiers restent)');
  H('');
  H('Un projet ajout^e va dans C:\SOURCE\<nom du projet>\. Le nom devient');
  H('un nom de r^epertoire valable : lettres, chiffres, - _ et . gard^es,');
  H('accents retir^es, espaces et autres caract^gres remplac^es par _,');
  H('32 caract^gres au plus, CON, PRN, AUX, NUL, COM1, LPT1... suivis de _.');
  H('Si le syst^eme de fichiers refuse ce nom (FAT sans noms longs), les');
  H('8 premiers caract^gres sont pris. Deux projets n''ont jamais le m^eme');
  H('r^epertoire ; CHANTAL est r^eserv^e au MonsterBook, CORAIL ^a Corail.');
  H('');
  H('D^ep^ot GitHub ou adresse en .zip : l''archive zip est re^cue en https');
  H('(TCPIP32 et TLS32, charg^ees ^a ce moment) et d^ecompress^ee au fil de');
  H('l''eau, sans copie de l''archive sur le disque ; chaque fichier est');
  H('v^erifi^e (CRC-32). La bo^ite de progression montre les octets re^cus,');
  H('la vitesse, les fichiers ^ecrits et le fichier en cours ; ^Echap');
  H('interrompt (les fichiers d^ej^a ^ecrits restent : ^etat Incomplet).');
  H('Autre d^ep^ot (git://, autre serveur Git) : GIT.EXE clone, ou pull si');
  H('le r^epertoire est d^ej^a un d^ep^ot, sur l''^ecran utilisateur (Alt+F5).');
  H('Proxy : variable HTTPS_PROXY ou HTTP_PROXY (h^ote:port).');
  H('');
  H('R^epertoire d^ej^a rempli : Bor'#130'al Pascal propose de le mettre ^a');
  H('jour ; les fichiers du d^ep^ot remplacent ceux du r^epertoire, les');
  H('autres sont gard^es. La liste est dans BPPROJET.LST, ^a c^ot^e de BP.EXE.');
  H('Ensuite : Fichier, ~Changer de r^epertoire|CMD_CHDIR~ et ~Ouvrir|CMD_OUVRIR~.');

  HT('CMD_IMPRIMER', 'Imprimer');
  H('=Fichier, Imprimer');
  H('');
  H('Imprime le fichier actif, ou le bloc marqu^e (Ctrl+K P). La');
  H('destination (PRN ou un fichier texte) se choisit dans Configuration');
  H('de l''imprimante. Un saut de page termine l''impression.');

  HT('CMD_SESSION', 'Invite de commandes OS/2');
  H('=Fichier, Invite de commandes OS/2');
  H('');
  H('Lance l''interpr^eteur de commandes (COMSPEC, CMD.EXE) dans cette');
  H('session, ^ecran utilisateur. Tapez EXIT pour revenir ^a l''EDI :');
  H('les fichiers restent ouverts.');

  HT('CMD_QUITTER', 'Quitter');
  HK('ALT+X');
  H('=Fichier, Quitter (Alt+X)');
  H('');
  H('Quitte Bor'#130'al Pascal. Les fichiers modifi^es sont propos^es ^a');
  H('l''enregistrement. Le bureau (BP.DSK) et la configuration');
  H('(BP.TP) sont enregistr^es si Options, Environnement, Pr^ef^erences');
  H('le demande.');

  HT('MENU_EDITION', 'Menu Edition');
  H('=Menu Edition');
  H('');
  H('  ~Annuler|CMD_ANNULER~     Alt+RetArr    annule la derni^gre op^eration');
  H('  Refaire                   r^etablit ce qui a ^et^e annul^e');
  H('  ~Couper|CMD_PRESSE~      Maj+Suppr    bloc -> presse-papiers');
  H('  Copier      Ctrl+Inser   copie du bloc dans le presse-papiers');
  H('  Coller      Maj+Inser    ins^gre le bloc du presse-papiers');
  H('  Effacer     Ctrl+Suppr   supprime le bloc');
  H('  Afficher le presse-papiers');

  HT('CMD_ANNULER', 'Annuler et refaire');
  H('=Edition, Annuler et Refaire');
  H('');
  H('Les op^erations sont gard^ees (4000 au plus par fichier) : Annuler');
  H('(Alt+Retour arri^gre, Ctrl+U) les d^efait une ^a une, Refaire');
  H('(Maj+Alt+Retour arri^gre) les r^etablit. Une frappe continue compte');
  H('pour une seule op^eration si Options, Environnement, ^Editeur, Grouper');
  H('les annulations est coch^e. Ctrl+Q L r^etablit la ligne courante.');

  HT('CMD_PRESSE', 'Presse-papiers');
  H('=Le presse-papiers');
  H('');
  H('Le presse-papiers est une fen^xtre d''^edition (Edition, Afficher le');
  H('presse-papiers) : chaque copie s''y ajoute et devient son bloc ;');
  H('Coller ins^gre ce bloc. Vous pouvez y choisir un autre bloc.');
  H('Les blocs se marquent avec Maj+fl^eches, la souris, ou Ctrl+K B /');
  H('Ctrl+K K. Voir ~Touches de l''^editeur|TOUCHES~.');

  HT('MENU_CHERCHER', 'Menu Chercher');
  H('=Menu Chercher');
  H('');
  H('  ~Chercher|CMD_CHERCHER~         Ctrl+Q F');
  H('  ~Remplacer|CMD_REMPLACER~        Ctrl+Q A');
  H('  Chercher encore  Ctrl+L');
  H('  ~Aller ^a la ligne|CMD_LIGNE~');
  H('  ~Derni^gre erreur|CMD_ERREUR~        Ctrl+Q W');
  H('  ~Chercher l''erreur|CMD_CHERCHERR~');
  H('  ~Chercher la proc^edure|CMD_PROCEDURE~');
  H('  ~Objets|NAV_OBJETS~                  arbre de l''h^eritage');
  H('  ~Unit^es|NAV_UNITES~                  le programme et ses unit^es');
  H('  ~Globaux|NAV_GLOBAUX~                 symboles globaux');
  H('  ~Symbole|NAV_SYMBOLE~                 un symbole par son nom');
  H('  ~Navigateur pr^ec^edent|NAVIGATEUR~');

  HT('CMD_CHERCHER', 'Chercher');
  HK('CTRL+Q F,CTRL+L');
  H('=Chercher (Ctrl+Q F)');
  H('');
  H('Options : Majuscules/minuscules (distinguer la casse), Mots entiers');
  H('seulement, ~Expression r^eguli^gre|REGEX~.');
  H('Direction : en avant ou en arri^gre. Port^ee : tout le fichier ou');
  H('le texte choisi (bloc). Origine : depuis le curseur ou toute la');
  H('port^ee. Ctrl+L r^ep^ete la derni^gre recherche.');
  H('Le mot sous le curseur est propos^e ; fl^eche bas : historique.');

  HT('CMD_REMPLACER', 'Remplacer');
  HK('CTRL+Q A');
  H('=Remplacer (Ctrl+Q A)');
  H('');
  H('M^emes options que ~Chercher|CMD_CHERCHER~, plus le nouveau texte et');
  H('Demander avant chaque remplacement (Oui, Non, Tout, Annuler).');
  H('OK remplace la prochaine occurrence ; Tout changer les remplace');
  H('toutes dans la port^ee. Avec une expression r^eguli^gre, le nouveau');
  H('texte peut reprendre la correspondance par &.');

  HT('REGEX', 'Expressions r^eguli^gres');
  H('=Expressions r^eguli^gres');
  H('');
  H('  ^^        d^ebut de ligne         $       fin de ligne');
  H('  .        un caract^gre            *       z^ero fois ou plus');
  H('  +        une fois ou plus        ?       z^ero ou une fois');
  H('  [abc]    un des caract^gres       [a-z]   un intervalle');
  H('  [^^0-9]   tout sauf ces caract^gres');
  H('  \c       le caract^gre c (\. \* \[ ...)');
  H('Exemple : ^^ *procedure +[a-z]+ trouve les en-t^xtes de proc^edures.');

  HT('CMD_LIGNE', 'Aller ^a la ligne');
  H('=Chercher, Aller ^a la ligne');
  H('');
  H('Place le curseur sur la ligne indiqu^ee (la premi^gre ligne est 1).');

  HT('CMD_ERREUR', 'Derni^gre erreur');
  HK('CTRL+Q W');
  H('=Chercher, Derni^gre erreur (Ctrl+Q W)');
  H('');
  H('Rouvre le fichier de la derni^gre erreur de compilation, met le');
  H('curseur sur la ligne et la colonne de l''erreur et r^ep^ete le message');
  H('en rouge sur la ligne d''^etat.');

  HT('CMD_CHERCHERR', 'Chercher l''erreur');
  H('=Chercher, Chercher l''erreur');
  H('');
  H('Une erreur d''ex^ecution donne une adresse (Runtime error 200 at');
  H('0040A13C). Tapez cette adresse : la carte .MAP du programme (Options,');
  H('^Editeur de liens, Carte d^etaill^ee) donne la proc^edure qui la contient');
  H('et le curseur va ^a son en-t^xte. OS2PC n''^ecrit pas les num^eros de');
  H('ligne : la recherche s''arr^xte ^a la proc^edure.');

  HT('CMD_PROCEDURE', 'Chercher la proc^edure');
  H('=Chercher, Chercher la proc^edure');
  H('');
  H('Liste les proc^edures, fonctions, constructeurs et destructeurs du');
  H('fichier actif avec leur ligne ; Entr^ee y va.');
End;

Procedure BuildHelpRun;
Begin
  HT('CMD_EXECUTER', 'Ex^ecuter');
  HK('CTRL+F9');
  H('=Ex^ecuter, Ex^ecuter (Ctrl+F9)');
  H('');
  H('Compile le ~fichier principal|CMD_PRINCIPAL~ (ou le fichier actif) s''il a');
  H('chang^e depuis la derni^gre compilation, puis l''ex^ecute dans cette');
  H('session : l''^ecran utilisateur remplace l''EDI jusqu''^a la fin du');
  H('programme. Alt+F5 montre ensuite cet ^ecran. Un programme qui ouvre');
  H('des fen^xtres de Presentation Manager se lance sur le bureau.');
  H('Les ~param^etres|CMD_PARAMETRES~ lui sont transmis.');

  HT('CMD_PARAMETRES', 'Param^etres');
  H('=Ex^ecuter, Param^etres');
  H('');
  H('Ligne de commande du programme ex^ecut^e (ParamStr, ParamCount).');

  HT('CMD_DEBOGAGE', 'D^eboguer');
  HK('F7,F8,F4,CTRL+F2');
  H('=D^ebogage');
  H('');
  H('OS2PC n''^ecrit pas d''informations de ligne : il n''y a donc pas de');
  H('d^ebogueur int^egr^e ligne par ligne. Tracer (F7), Pas ^a pas (F8) et');
  H('Aller au curseur (F4) compilent le programme avec la carte .MAP');
  H('(-GD) et l''ouvrent dans OS2-Zero Debugger (OS2DBG.EXE, sur le bureau');
  H('PM) : arr^xt au d^ebut du programme (Main) ou ^a l''entr^ee de la');
  H('proc^edure du curseur, puis pas ^a pas par instruction (fen^xtre CPU,');
  H('proc^edures nomm^ees). En plein ^ecran, Ctrl+^Echap montre le bureau.');
  H('R^einitialiser le programme (Ctrl+F2) arr^xte le d^ebogueur.');
  H('');
  H('Les ~points d''arr^xt|CMD_POINTS~ et les ~espions|CMD_ESPIONS~ sont gard^es');
  H('avec le bureau ; ~^Evaluer|CMD_EVALUER~ calcule les expressions');
  H('constantes.');

  HT('CMD_COMPILER', 'Compiler');
  HK('ALT+F9,F9,OS2PC');
  H('=Compiler (Alt+F9), Make (F9), Build');
  H('');
  H('Le compilateur est OS2PC (C:\OS2PC.EXE ou celui d''Options,');
  H('R^epertoires). Le texte de l''^editeur est compil^e tel quel, m^eme s''il');
  H('n''est pas enregistr^e, avec les ~directives|OPT_COMPILATEUR~ d''Options,');
  H('Compilateur. La bo^ite Compilation montre le fichier, la ligne et la');
  H('phase ; ^Echap interrompt.');
  H('Une erreur ferme la bo^ite, met le curseur ^a l''endroit de l''erreur');
  H('et affiche le message en rouge sur la ligne d''^etat ; la fen^xtre');
  H('~Messages|CMD_MESSAGES~ garde toute la sortie.');
  H('');
  H('Compiler : le fichier actif. Make : le fichier principal, s''il a');
  H('chang^e. Build : le fichier principal, toujours. Un programme OS2PC');
  H('tient dans un seul source : Make et Build ne diff^erent que par ce test.');
  H('Voir ~Destination|CMD_DESTINATION~, ~Cible|CMD_CIBLE~, ~Informations|CMD_INFO~.');

  HT('CMD_DESTINATION', 'Destination');
  H('=Compiler, Destination');
  H('');
  H('Disque : l''ex^ecutable est ^ecrit ^a c^ot^e du source (ou dans le');
  H('r^epertoire EXE d''Options, R^epertoires). M^emoire : il va dans le');
  H('r^epertoire temporaire et il est effac^e en quittant (le programme');
  H('doit ^etre un fichier pour qu''OS/2 le charge).');

  HT('CMD_CIBLE', 'Cible');
  H('=Compiler, Cible');
  H('');
  H('  OS/2 PE (d^efaut)   programme 32 bits d''OS2-Zero (-COS2)');
  H('  OS/2 LX            ex^ecutable LX qui n''importe que DOSCALLS : il');
  H('                     tourne aussi sur un OS/2 d''origine (-COS2LX)');
  H('  MS-DOS mode r^eel   programme 16 bits (-CD) de Borland Pascal 7 :');
  H('                     unit^es (.PAS du r^epertoire du source), $I, $L');
  H('                     (OMF), Overlay et {$O} (fichier .OVR ^a c^ot^e de');
  H('                     l''ex^ecutable), Interrupt, assembleur int^egr^e ;');
  H('                     Ctrl+F9 le lance dans la machine virtuelle DOS');
  H('  MS-DOS mode prot^eg^e (-CP) : le symbole DPMI est d^efini, comme');
  H('                     dans l''EDI d''origine');
  H('  Windows 3.0        programme Windows 16 bits (-CW), ^a ex^ecuter sous');
  H('                     Windows');
  H('  Win32              programme Win32 (-CW32)');
  H('  Linux 32 bits      ex^ecutable ELF32 i386 statique (-CLINUX32), sans');
  H('                     extension : il tourne sous Linux et dans OS2-Zero');
  H('                     (le noyau le lance par ELFRUN) ; Ctrl+F9 l''ex^ecute');
  H('  Linux 64 bits      ex^ecutable ELF64 x86-64 statique (-CLINUX64) : m^eme');
  H('                     usage ; symboles LINUX, UNIX, LINUX32 ou LINUX64.');
  H('                     Unit^es Crt (s^equences ANSI), Dos, Strings ; pas de');
  H('                     Graph, Printer, Overlay ni de DLL d''OS/2');
  H('  macOS 64 bits      ex^ecutable Mach-O 64 bits x86-64 pour macOS en mode');
  H('                     console (-CMACOS64), sans extension ; Ctrl+F9 le fait');
  H('                     ex^ecuter par MACHORUN.EXE, la couche macOS');
  H('                     d''OS2-Zero ; symboles DARWIN, MACOS, MACOS64, UNIX.');
  H('                     Unit^es Crt, Dos, Strings ; pas de Graph, Printer,');
  H('                     Overlay, Exec ni de DLL d''OS/2');
  H('  macOS 64 bits ARM  ex^ecutable Mach-O 64 bits arm64 pour macOS sur');
  H('                     processeur Apple (M1 et suivants), en mode console');
  H('                     (-CMACOSARM64), sans extension, sign^e ad hoc ;');
  H('                     Ctrl+F9 le fait ex^ecuter par MACHORUN.EXE (qui');
  H('                     interpr^ete le code arm64) ; symboles DARWIN, MACOS,');
  H('                     MACOS64, UNIX, CPUAARCH64, CPUARM64. M^emes unit^es');
  H('                     que macOS 64 bits.');
  H('  Android ARM64      ex^ecutable ELF64 aarch64 pour Android (et Linux');
  H('                     ARM64) en mode console (-CANDROID64), statique, PIE,');
  H('                     sans extension ; sur un t^el^ephone : adb push PROG');
  H('                     /data/local/tmp, puis adb shell chmod 755 et');
  H('                     /data/local/tmp/PROG. Ctrl+F9 le fait ex^ecuter par');
  H('                     MACHORUN.EXE (processeur AArch64 interpr^et^e) ;');
  H('                     symboles LINUX, ANDROID, UNIX, CPUAARCH64, CPUARM64.');
  H('                     Unit^es Crt (s^equences ANSI), Dos, Strings.');
  H('Les symboles conditionnels de la cible servent aussi au ~navigateur|NAVIGATEUR~.');

  HT('CMD_PRINCIPAL', 'Fichier principal');
  H('=Compiler, Fichier principal');
  H('');
  H('Le fichier compil^e par Make, Build, Ex^ecuter et le d^ebogage, quelle');
  H('que soit la fen^xtre active. Effacer le fichier principal revient au');
  H('fichier de la fen^xtre active.');

  HT('CMD_INFO', 'Informations');
  H('=Compiler, Informations');
  H('');
  H('R^esultat de la derni^gre compilation : source, ex^ecutable, cible,');
  H('lignes, taille du code et des donn^ees, importations, dur^ee,');
  H('avertissements ; m^emoire libre d''OS/2 et nombre de fichiers.');

  HT('CMD_POINTS', 'Points d''arr^xt');
  HK('CTRL+F8');
  H('=Points d''arr^xt (Ctrl+F8)');
  H('');
  H('Ctrl+F8 pose ou retire un point d''arr^xt sur la ligne du curseur');
  H('(ligne en rouge). D^eboguer, Points d''arr^xt les liste : Modifier');
  H('(condition, nombre de passages), Supprimer, Voir (aller ^a la ligne),');
  H('Tout effacer. Ils suivent les lignes quand le texte change et sont');
  H('gard^es dans BP.DSK. OS2PC ne donnant pas les adresses des lignes,');
  H('OS2-Zero Debugger ne s''arr^xte pas encore sur eux : ils servent de');
  H('rep^eres (Aller au curseur s''arr^xte ^a la proc^edure).');

  HT('CMD_PILE', 'Pile des appels et registres');
  HK('CTRL+F3');
  H('=Pile des appels (Ctrl+F3) et Registres');
  H('');
  H('Ces fen^xtres montrent l''^etat du programme sous le d^ebogueur. Le pas');
  H('^a pas se fait dans OS2-Zero Debugger, qui a ses propres fen^xtres');
  H('(CPU, registres, pile, m^emoire) : les fen^xtres de l''EDI indiquent o^v');
  H('les trouver et ne montrent pas de valeurs invent^ees.');

  HT('CMD_ESPIONS', 'Espions');
  HK('CTRL+F7');
  H('=Espions (Ctrl+F7)');
  H('');
  H('La fen^xtre Espions liste des expressions et leur valeur. Les');
  H('expressions constantes (nombres, cha^ines, constantes du source,');
  H('fonctions standard) sont calcul^ees ; une variable demande le');
  H('programme en cours d''ex^ecution : la fen^xtre le dit.');
  H('Dans la fen^xtre : Inser ajoute, Suppr retire, Entr^ee modifie.');

  HT('CMD_SORTIE', 'Sortie et ^ecran utilisateur');
  HK('ALT+F5');
  H('=Sortie, ^Ecran utilisateur (Alt+F5)');
  H('');
  H('La fen^xtre Sortie montre l''^ecran laiss^e par le dernier programme ;');
  H('Alt+F5 le montre en entier (une touche pour revenir).');

  HT('CMD_EVALUER', '^Evaluer/modifier');
  HK('CTRL+F4');
  H('=^Evaluer/modifier (Ctrl+F4)');
  H('');
  H('Calcule une expression constante du Pascal :');
  H('  ($FF + 1) * 2      Chr(65) + ''BC''      Sqrt(2)      MaxLongInt');
  H('  SizeOf(LongInt)    High(Word)          ScrW * 2   (Const du source)');
  H('Sp^ecificateurs : ,H hexad^ecimal  ,C caract^gre  ,D d^ecimal.');
  H('Modifier change la valeur d''une variable du programme en cours :');
  H('ce n''est possible que dans OS2-Zero Debugger.');

  HT('CMD_MESSAGES', 'Messages');
  HK('ALT+F7,ALT+F8');
  H('=Outils, Messages');
  H('');
  H('Sortie du compilateur et des outils (Grep). Entr^ee ou double clic');
  H('sur une ligne qui cite un fichier et une ligne y va. Alt+F8 et');
  H('Alt+F7 vont au message suivant et pr^ec^edent depuis l''^editeur.');

  HT('CMD_GREP', 'Grep');
  HK('SHIFT+F2,GREP');
  H('=Outils, Grep (Maj+F2)');
  H('');
  H('Cherche un motif dans des fichiers avec la commande GREP (C:\GREP.EXE) :');
  H('-n num^eros de ligne, -i sans la casse ; $WORD est remplac^e par le mot');
  H('sous le curseur. Les lignes trouv^ees vont dans la fen^xtre Messages :');
  H('Entr^ee ouvre le fichier ^a la ligne. Arguments par d^efaut : Options,');
  H('Outils (-n -H -i $WORD *.PAS ; -H : nom du fichier). Sans GREP.EXE,');
  H('Grep pour OS2Zero (C:\ZGREP.EXE) s''ouvre sur le bureau.');

  HT('CMD_OUTILS', 'Outils');
  H('=Le menu Outils');
  H('');
  H('Options, Outils ajoute des programmes au menu Outils (8 au plus),');
  H('avec une touche (Maj+F3 ^a Maj+F10). Macros des arguments :');
  H('  $EDNAME  fichier actif      $EXENAME  dernier ex^ecutable');
  H('  $DIR $NAME $EXT  parties du fichier actif   $LINE $COL  curseur');
  H('  $PROMPT  demande les arguments    $SAVE  enregistre tout');
  H('  $CAP     sortie dans la fen^xtre Messages');
  H('Sans $CAP, le programme s''ex^ecute dans cette session (^ecran');
  H('utilisateur).');

  HT('CMD_BLOCS', 'Lire et ^ecrire un bloc');
  H('=Ctrl+K R et Ctrl+K W');
  H('');
  H('Ctrl+K R ins^gre un fichier au curseur (il devient le bloc) ; Ctrl+K W');
  H('^ecrit le bloc dans un fichier.');
End;

Procedure BuildHelpOptions;
Begin
  HT('MENU_OPTIONS', 'Menu Options');
  H('=Menu Options');
  H('');
  H('  ~Compilateur|OPT_COMPILATEUR~    directives, symboles, compatibilit^e');
  H('  ~M^emoire|OPT_MEMOIRE~        pile et tas ({$M})');
  H('  ~^Editeur de liens|OPT_LIENS~ carte .MAP');
  H('  ~D^ebogueur|OPT_DEBOGUEUR~      informations de d^ebogage');
  H('  ~R^epertoires|OPT_REPERTOIRES~    EXE, inclusions, unit^es, compilateur');
  H('  ~Outils|CMD_OUTILS~         programmes du menu Outils');
  H('  ~Navigateur|OPT_NAVIGATEUR~     symboles montr^es, sous-navigation');
  H('  ~Environnement|OPT_ENV~  pr^ef^erences, ^editeur, souris, couleurs');
  H('  ~Ouvrir, Enregistrer|OPT_CONFIG~ la configuration BP.TP');

  HT('OPT_COMPILATEUR', 'Options du compilateur');
  H('=Options, Compilateur');
  H('');
  H('Directives ajout^ees en t^ete du source compil^e (celles du source');
  H('restent prioritaires). OS2PC respecte :');
  H('  ~$R|DIR_R~ v^erification des bornes  ~$I|DIR_I~ contr^ole des E/S');
  H('  ~$Q|DIR_Q~ d^ebordement             ~$B|DIR_B~ ^evaluation bool^eenne compl^gte');
  H('  ~$A|DIR_A~ alignement               ~$X|DIR_X~ syntaxe ^etendue');
  H('  $N coprocesseur, $G code 286');
  H('Symboles conditionnels : -D (s^epar^es par ; ), pour {$IFDEF}.');
  H('Compatibilit^e : TP7 (d^efaut), TP6, TP5.5, TP5, TP4 (-tpN).');
  H('Les options ^a cocher sans effet sur OS2PC ($S, $V, $T, $P, $E, $L, $D)');
  H('sont gard^ees pour la configuration mais gris^ees.');

  HT('OPT_MEMOIRE', 'M^emoire');
  H('=Options, M^emoire');
  H('');
  H('Taille de la pile, tas minimal et maximal, ajout^es comme');
  H('{$M pile,tasmin,tasmax} : OS2PC utilise la taille de la pile pour');
  H('le fil principal du programme OS/2. Le tas d''un programme OS/2 32');
  H('bits grandit selon les besoins.');

  HT('OPT_LIENS', '^Editeur de liens');
  H('=Options, ^Editeur de liens');
  H('');
  H('Carte : aucune, segments (-GS), publics (-GP) ou d^etaill^ee (-GD) :');
  H('fichier .MAP ^a c^ot^e de l''ex^ecutable, lu par OS2-Zero Debugger et');
  H('par Chercher l''erreur. Le tampon de l''^editeur de liens n''a pas de');
  H('sens pour OS2PC (tout en m^emoire).');

  HT('OPT_DEBOGUEUR', 'D^ebogueur');
  H('=Options, D^ebogueur');
  H('');
  H('Informations de d^ebogage : -V. D^ebogage int^egr^e ou autonome : le');
  H('d^ebogueur est toujours OS2-Zero Debugger (programme PM s^epar^e).');
  H('Permutation d''^ecran : l''^ecran utilisateur est toujours gard^e.');

  HT('OPT_REPERTOIRES', 'R^epertoires');
  H('=Options, R^epertoires');
  H('');
  H('  EXE          o^v ^ecrire les ex^ecutables (vide : ^a c^ot^e du source)');
  H('  Inclusions   -I    Unit^es  -U    Objets  -O');
  H('  Compilateur  chemin d''OS2PC.EXE (d^efaut : C:\OS2PC.EXE)');

  HT('OPT_OUTILS', 'Options, Outils');
  H('=Options, Outils');
  H('');
  H('Jusqu''^a 8 programmes ajout^es au menu Outils. Pour chacun :');
  H('le titre (un tilde devant la lettre soulign^ee), le chemin du programme,');
  H('ses param^etres et sa touche (Maj+F3 ^a Maj+F10). Macros des');
  H('param^etres :');
  H('');
  H('  $EDNAME   fichier de la fen^xtre active');
  H('  $DIR $NAME $EXT   r^epertoire, nom et extension de ce fichier');
  H('  $EXENAME  dernier ex^ecutable produit');
  H('  $LINE $COL        position du curseur');
  H('  $SAVE     enregistrer les fichiers avant');
  H('  $PROMPT   demander les param^etres au lancement');
  H('  $CAP MSG  sortie du programme dans la fen^xtre Messages');
  H('');
  H('Voir aussi ~Outils|CMD_OUTILS~ et ~Grep|CMD_GREP~.');

  HT('OPT_ENV', 'Environnement');
  H('=Options, Environnement');
  H('');
  H('Pr^ef^erences : enregistrement automatique des fichiers avant');
  H('d''ex^ecuter, du bureau (BP.DSK) et de la configuration.');
  H('^Editeur : insertion, indentation automatique, tabulations,');
  H('remplissage optimal, retour arri^gre d^esindente, blocs persistants,');
  H('grouper les annulations, copie .BAK, coloration syntaxique,');
  H('taille des tabulations, fichiers color^es (*.PAS;*.INC...).');
  H('Souris : action de Ctrl+bouton droit, vitesse du double clic,');
  H('boutons invers^es. D^emarrage : options lues au lancement.');
  H('Couleurs : chaque ^el^ement de l''^ecran.');

  HT('OPT_CONFIG', 'Configuration BP.TP');
  H('=Configuration BP.TP');
  H('');
  H('Fichier texte CLE=VALEUR : options du compilateur, m^emoire,');
  H('r^epertoires, outils, pr^ef^erences, ^editeur, souris, couleurs,');
  H('derniers fichiers. Lu au d^emarrage dans le r^epertoire courant puis');
  H('dans celui de BP.EXE. Options, Ouvrir lit un autre fichier ;');
  H('Enregistrer ^ecrit BP.TP. Le bureau (fen^xtres ouvertes, curseurs,');
  H('points d''arr^xt, espions) va dans BP.DSK.');

  HT('CMD_FENETRES', 'Fen^xtres');
  HK('F5,F6,ALT+F3,ALT+0,CTRL+F5');
  H('=Menu Fen^xtre');
  H('');
  H('  Mosa^tque, Cascade    disposition des fen^xtres');
  H('  Tout fermer, Rafra^ichir l''affichage');
  H('  Taille/D^eplacer Ctrl+F5 : fl^eches d^eplacent, Maj+fl^eches changent');
  H('                  la taille, Entr^ee termine');
  H('  Zoom F5, Suivante F6, Pr^ec^edente Maj+F6, Fermer Alt+F3');
  H('  Liste Alt+0     toutes les fen^xtres ; Alt+1 ^a Alt+9 : la fen^xtre de');
  H('                  ce num^ero');
End;

Procedure BuildHelpKeys;
Begin
  HT('TOUCHES', 'Touches de l''^editeur');
  H('=Touches de l''^editeur');
  H('');
  H('=D^eplacement');
  H('  Fl^eches, Ctrl+E X S D       ligne, caract^gre');
  H('  Ctrl+Gauche/Droite, Ctrl+A F mot pr^ec^edent / suivant');
  H('  D^ebut, Fin, Ctrl+Q S / Q D   d^ebut / fin de la ligne');
  H('  PgPr^ec, PgSuiv, Ctrl+R / C   page');
  H('  Ctrl+D^ebut/Fin, Ctrl+Q E/X   haut / bas de la fen^xtre');
  H('  Ctrl+PgPr^ec/PgSuiv, Ctrl+Q R/C  d^ebut / fin du fichier');
  H('  Ctrl+W, Ctrl+Z               d^efiler d''une ligne');
  H('  Ctrl+Q B / Q K               d^ebut / fin du bloc');
  H('  Ctrl+Q P                     position pr^ec^edente');
  H('  Ctrl+Q [ / Q ]               parenth^ese correspondante');
  H('  Ctrl+K 0..9, Ctrl+Q 0..9     poser / atteindre une marque');
  H('=Insertion et suppression');
  H('  Inser, Ctrl+V                insertion / refrappe');
  H('  Suppr, Ctrl+G ; RetArr, Ctrl+H  caract^gre');
  H('  Ctrl+T mot ; Ctrl+Y ligne ; Ctrl+Q Y fin de la ligne');
  H('  Ctrl+N ins^erer une ligne ; Ctrl+P caract^gre de contr^ole suivant');
  H('  Tab                          tabulation intelligente');
  H('  Alt+RetArr, Ctrl+U annuler ; Ctrl+Q L r^etablir la ligne');
  H('=Blocs');
  H('  Maj+fl^eches, souris         marquer');
  H('  Ctrl+K B / K K               d^ebut / fin du bloc');
  H('  Ctrl+K T mot ; Ctrl+K L ligne ; Ctrl+K H cacher / montrer');
  H('  Ctrl+K C copier ; Ctrl+K V d^eplacer ; Ctrl+K Y supprimer');
  H('  Ctrl+K I / K U d^ecaler ; Ctrl+K R lire ; Ctrl+K W ^ecrire');
  H('  Ctrl+K P imprimer ; Ctrl+K S enregistrer');
  H('  Ctrl+Inser, Maj+Suppr, Maj+Inser, Ctrl+Suppr presse-papiers');
  H('=Options');
  H('  Ctrl+O I indentation ; Ctrl+O T tabulations ; Ctrl+O F remplissage');
  H('  Ctrl+O U retour arri^gre d^esindente ; Ctrl+O O ins^erer les');
  H('  directives du compilateur au curseur');
  H('=Autres');
  H('  Ctrl+F1 aide sur le mot ; Ctrl+F8 point d''arr^xt ; Alt+F10 menu local');
  H('Voir aussi ~Fen^xtre OS/2 et plein ^ecran|SESSION~.');
End;

Procedure BuildHelpLang;
Begin
  HT('LANGAGE', 'Langage Pascal');
  H('=Le langage Pascal d''OS2PC');
  H('');
  H('Un programme :');
  H('  Program Nom;              { en-t^xte }');
  H('  Uses Dos, Crt;            { unit^es }');
  H('  Const ... Type ... Var ...');
  H('  Procedure ...; Function ...;');
  H('  Begin');
  H('    { instructions }');
  H('  End.');
  H('');
  H('  ~Mots r^eserv^es|RESERVES~   ~Types|TYPES~   ~Instructions|INSTRUCTIONS~');
  H('  ~Proc^edures et fonctions|PROCFUNC~   ~Op^erateurs|OPERATEURS~');
  H('  ~Directives|DIRECTIVES~   ~Unit^es standard|UNITES~');
  H('');
  H('Programmes OS/2 : appels aux DLL par');
  H('  Function X(A : LongInt) : LongInt; External ''DOSCALLS'';');

  HT('RESERVES', 'Mots r^eserv^es');
  H('=Mots r^eserv^es');
  H('');
  H('  And Array Asm ~Begin~ ~Case~ ~Const~ Constructor Destructor Div ~Do|FOR~');
  H('  DownTo Else End Exports File ~For~ ~Function|PROCFUNC~ Goto ~If~');
  H('  Implementation In Inherited Inline Interface Label Library Mod');
  H('  Nil Not Object Of Or Packed ~Procedure|PROCFUNC~ ~Program|LANGAGE~');
  H('  ~Record|TYPES~ ~Repeat~ Set Shl Shr String Then To ~Type|TYPES~ ~Unit|UNITES~');
  H('  Until ~Uses|UNITES~ ~Var~ ~While~ ~With~ Xor');

  HT('BEGIN', 'Begin...End');
  HK('END');
  H('=Begin ... End');
  H('');
  H('Instruction compos^ee : une suite d''instructions s^epar^ees par ; .');
  H('  If X > 0 Then');
  H('  Begin');
  H('    WriteLn(X);');
  H('    Dec(X);');
  H('  End;');

  HT('CONST', 'Const');
  H('=Const');
  H('');
  H('  Const');
  H('    Max = 100;                       { constante }');
  H('    Nom : String[10] = ''OS2-Zero'';   { constante typ^ee (initialis^ee) }');
  H('    Tab : Array[1..3] Of Byte = (1, 2, 3);');
  H('^Evaluer (Ctrl+F4) conna^it les constantes simples du source.');

  HT('VAR', 'Var');
  H('=Var');
  H('');
  H('  Var');
  H('    I, J : LongInt;');
  H('    S : String;');
  H('    F : Text;');
  H('Dans un en-t^xte de proc^edure, Var passe le param^etre par adresse.');

  HT('IF', 'If...Then...Else');
  HK('THEN,ELSE');
  H('=If ... Then ... Else');
  H('');
  H('  If Condition Then Instruction1 Else Instruction2;');
  H('Pas de ; avant Else. Voir aussi ~Case~.');

  HT('CASE', 'Case...Of');
  HK('OF');
  H('=Case ... Of');
  H('');
  H('  Case C Of');
  H('    ''A''..''Z'' : WriteLn(''lettre'');');
  H('    ''0''..''9'' : WriteLn(''chiffre'');');
  H('  Else');
  H('    WriteLn(''autre'');');
  H('  End;');

  HT('FOR', 'For...Do');
  HK('DO,TO,DOWNTO');
  H('=For ... To / DownTo ... Do');
  H('');
  H('  For I := 1 To 10 Do WriteLn(I);');
  H('  For I := 10 DownTo 1 Do Write(I, '' '');');
  H('Voir aussi ~While~, ~Repeat~, Break, Continue.');

  HT('WHILE', 'While...Do');
  H('=While ... Do');
  H('');
  H('  While Not EOF(F) Do');
  H('  Begin');
  H('    ReadLn(F, S);');
  H('  End;');

  HT('REPEAT', 'Repeat...Until');
  HK('UNTIL');
  H('=Repeat ... Until');
  H('');
  H('  Repeat');
  H('    Inc(I);');
  H('  Until I >= 10;');
  H('Le corps est ex^ecut^e au moins une fois.');

  HT('WITH', 'With...Do');
  H('=With ... Do');
  H('');
  H('  With Point Do');
  H('  Begin');
  H('    X := 1; Y := 2;');
  H('  End;');

  HT('INSTRUCTIONS', 'Instructions');
  H('=Instructions');
  H('');
  H('  affectation  V := expression');
  H('  appel        NomProc(param^etres)');
  H('  ~Begin~ ... End      ~If~ ... Then ... Else    ~Case~ ... Of');
  H('  ~For~ ... Do          ~While~ ... Do           ~Repeat~ ... Until');
  H('  ~With~ ... Do         Goto ^etiquette          Asm ... End');
  H('  Exit, Halt, Break, Continue');

  HT('TYPES', 'Types');
  HK('INTEGER,LONGINT,BYTE,WORD,REAL,BOOLEAN,CHAR,STRING,RECORD,ARRAY,SET');
  H('=Types');
  H('');
  H('  Byte 0..255             ShortInt -128..127');
  H('  Word 0..65535           Integer -32768..32767');
  H('  LongInt 32 bits sign^e   Cardinal, LongWord 32 bits');
  H('  Boolean, Char           String (255), String[n], AnsiString ($H+)');
  H('  Real, Single, Double, Extended, Comp');
  H('  Pointer, ^^T             Array[a..b] Of T     Record ... End');
  H('  Set Of T                File, File Of T, Text');
  H('  Type Couleur = (Rouge, Vert, Bleu);   { ^enum^eration }');
  H('Dans un programme OS/2 32 bits, Integer reste sur 16 bits ; les');
  H('param^etres des appels aux DLL sont des LongInt.');

  HT('PROCFUNC', 'Proc^edures et fonctions');
  HK('PROCEDURE,FUNCTION,FORWARD,EXTERNAL');
  H('=Proc^edures et fonctions');
  H('');
  H('  Procedure Echange(Var A, B : LongInt);');
  H('  Var T : LongInt;');
  H('  Begin');
  H('    T := A; A := B; B := T;');
  H('  End;');
  H('');
  H('  Function Carre(X : Real) : Real;');
  H('  Begin');
  H('    Carre := X * X;');
  H('  End;');
  H('Param^etres : par valeur, Var (adresse), Const. Forward annonce une');
  H('routine d^efinie plus loin ; External ''DLL'' l''importe d''une DLL.');

  HT('OPERATEURS', 'Op^erateurs');
  HK('DIV,MOD,AND,OR,XOR,NOT,SHL,SHR');
  H('=Op^erateurs');
  H('');
  H('  Not  @          (unaires, priorit^e la plus forte)');
  H('  *  /  Div  Mod  And  Shl  Shr');
  H('  +  -  Or  Xor');
  H('  =  <>  <  >  <=  >=  In    (priorit^e la plus faible)');
  H('/ donne un r^eel ; Div et Mod des entiers. And, Or, Xor, Not : bool^eens');
  H('ou bit ^a bit.');
End;

Procedure BuildHelpDirectives;
Begin
  HT('DIRECTIVES', 'Directives de compilation');
  H('=Directives de compilation');
  H('');
  H('Une directive s''^ecrit {$X+} ou {$X-} ; plusieurs : {$R-,S-,I-}.');
  H('OS2PC les respecte :');
  H('  ~{$A}|DIR_A~ alignement des donn^ees (A+)');
  H('  ~{$B}|DIR_B~ ^evaluation bool^eenne compl^gte (B-)');
  H('  ~{$I}|DIR_I~ contr^ole des entr^ees/sorties (I+)');
  H('  ~{$Q}|DIR_Q~ contr^ole des d^ebordements (Q-)');
  H('  ~{$R}|DIR_R~ contr^ole des bornes (R-)');
  H('  ~{$X}|DIR_X~ syntaxe ^etendue (X+)');
  H('  {$N} {$G} coprocesseur, code 286 ; {$H+} AnsiString');
  H('  {$M pile,tasmin,tasmax}   taille de la pile du programme');
  H('  {$DEFINE X} {$UNDEF X} {$IFDEF X} {$IFNDEF X} {$ELSE} {$ENDIF}');
  H('  {$MODE OBJFPC} syntaxe de Free Pascal   {$IMAGEBASE adr} DLL');
  H('Le symbole OS2PC est toujours d^efini.');

  HT('DIR_R', '{$R} Contr^ole des bornes');
  HK('$R,R+,R-');
  H('=$R : contr^ole des bornes');
  H('');
  H('{$R+} v^erifie les indices des tableaux et des cha^ines et les');
  H('affectations aux intervalles (erreur d''ex^ecution 201). D^efaut R-.');
  H('Options, Compilateur, Contr^ole des bornes.');

  HT('DIR_I', '{$I} Contr^ole des E/S');
  HK('$I,I+,I-');
  H('=$I : contr^ole des entr^ees/sorties');
  H('');
  H('{$I+} arr^xte le programme sur une erreur d''E/S ; {$I-} laisse le');
  H('programme tester ~IOResult~. D^efaut I+.');
  H('  {$I-} Reset(F); {$I+}');
  H('  If IOResult <> 0 Then WriteLn(''Fichier absent'');');

  HT('DIR_Q', '{$Q} D^ebordements');
  HK('$Q');
  H('=$Q : contr^ole des d^ebordements');
  H('');
  H('{$Q+} v^erifie les op^erations enti^eres (erreur 215). D^efaut Q-.');

  HT('DIR_B', '{$B} ^Evaluation bool^eenne');
  HK('$B');
  H('=$B : ^evaluation bool^eenne');
  H('');
  H('{$B-} (d^efaut) : ^evaluation raccourcie, A And B ne calcule pas B si');
  H('A est faux. {$B+} : ^evaluation compl^gte.');

  HT('DIR_A', '{$A} Alignement');
  HK('$A');
  H('=$A : alignement');
  H('');
  H('{$A+} aligne les champs des enregistrements ; {$A-} les serre');
  H('(Packed Record).');

  HT('DIR_X', '{$X} Syntaxe ^etendue');
  HK('$X');
  H('=$X : syntaxe ^etendue');
  H('');
  H('{$X+} (d^efaut) permet d''appeler une fonction comme une proc^edure');
  H('(r^esultat ignor^e) et les cha^ines AZT (PChar).');
End;

Procedure BuildHelpUnits;
Begin
  HT('UNITES', 'Unit^es standard');
  HK('USES');
  H('=Unit^es standard');
  H('');
  H('  ~System~    toujours pr^esente : E/S, cha^ines, m^emoire, maths');
  H('  ~Dos~       fichiers, r^epertoires, date et heure, environnement');
  H('  ~Crt~       ^ecran texte, couleurs, clavier');
  H('  ~Strings~   cha^ines termin^ees par z^ero (PChar)');
  H('OS2PC lit les unit^es de son r^epertoire (-U). Un programme d''OS2-Zero');
  H('d^eclare lui-m^eme ses appels aux DLL (External).');

  HT('SYSTEM', 'Unit^e System');
  H('=Unit^e System');
  H('');
  H('=Entr^ees/sorties');
  H('  ~WriteLn~ Write ~ReadLn~ Read ~Assign~ ~Reset~ ~Rewrite~ Append ~Close~');
  H('  ~EOF~ EOLn ~BlockRead~ BlockWrite ~Seek~ FilePos FileSize ~IOResult~');
  H('  Erase Rename ChDir MkDir RmDir GetDir');
  H('=Cha^ines');
  H('  ~Length~ ~Copy~ ~Pos~ ~Delete~ ~Insert~ Concat ~Str~ ~Val~ ~UpCase~');
  H('=Ordinaux et nombres');
  H('  ~Ord~ ~Chr~ ~Inc~ Dec Succ Pred Odd High Low Abs Sqr Sqrt Sin Cos');
  H('  ArcTan Ln Exp Trunc Round Int Frac Pi ~Random~ Randomize');
  H('=M^emoire');
  H('  ~New~ Dispose ~GetMem~ FreeMem ~Move~ ~FillChar~ SizeOf Addr Ptr');
  H('=Programme');
  H('  ~Halt~ Exit ~ParamStr~ ParamCount RunError');

  HT('WRITELN', 'WriteLn, Write');
  HK('WRITE');
  H('=WriteLn, Write');
  H('');
  H('D^eclaration (unit^e ~System|SYSTEM~) :');
  H('  Procedure Write([Var F : Text;] V1 [, V2, ...]);');
  H('  Procedure WriteLn([Var F : Text;] V1 [, V2, ...]);');
  H('');
  H('^Ecrit des valeurs ^a l''^ecran (sortie standard) ou dans le fichier');
  H('texte F ouvert par ~Rewrite|REWRITE~ ou Append ; WriteLn ajoute une fin');
  H('de ligne. Chaque valeur peut ^xtre suivie de sa largeur (cadr^ee ^a');
  H('droite) et, pour un r^eel, du nombre de d^ecimales : V : 8, R : 0 : 2.');
  H('Types accept^es : entiers, r^eels, Char, String, Boolean, PChar.');
  H('Write vers un fichier typ^e (File Of T) ^ecrit des enregistrements.');
  H('');
  H('Exemple :');
  H('  WriteLn(''Total : '', Total : 8, '' moyenne '', M : 0 : 2);');
  H('  Write(''Nom ? ''); ReadLn(Nom);');
  H('');
  H('Voir aussi : ~ReadLn|READLN~, ~Assign|ASSIGN~, ~Str|STR~, ~IOResult|IORESULT~');

  HT('READLN', 'ReadLn, Read');
  HK('READ');
  H('=ReadLn, Read');
  H('');
  H('  ReadLn([F,] V1, V2);');
  H('Lit des valeurs au clavier ou dans le fichier texte F. ReadLn passe');
  H('ensuite ^a la ligne suivante.');

  HT('ASSIGN', 'Assign');
  H('=Assign');
  H('');
  H('  Assign(F, ''C:\DONNEES.TXT'');');
  H('Associe un nom de fichier ^a une variable fichier, avant ~Reset~,');
  H('~Rewrite~ ou Append.');

  HT('RESET', 'Reset');
  H('=Reset');
  H('');
  H('  Reset(F);  Reset(FB, 1);');
  H('Ouvre un fichier existant (en lecture pour un fichier texte). Avec');
  H('{$I-}, ~IOResult~ indique l''erreur. FileMode choisit le mode des');
  H('fichiers non typ^es.');

  HT('REWRITE', 'Rewrite');
  H('=Rewrite');
  H('');
  H('  Rewrite(F);  Rewrite(FB, 1);');
  H('Cr^ee (ou vide) un fichier et l''ouvre en ^ecriture.');

  HT('CLOSE', 'Close');
  H('=Close');
  H('');
  H('  Close(F);');
  H('Ferme un fichier ouvert (et ^ecrit son tampon).');

  HT('EOF', 'EOF');
  H('=EOF');
  H('');
  H('  While Not EOF(F) Do ...');
  H('Vrai ^a la fin du fichier.');

  HT('BLOCKREAD', 'BlockRead, BlockWrite');
  HK('BLOCKWRITE');
  H('=BlockRead, BlockWrite');
  H('');
  H('  BlockRead(F, Tampon, Nombre, Lus);');
  H('  BlockWrite(F, Tampon, Nombre, Ecrits);');
  H('Lit ou ^ecrit des blocs dans un fichier non typ^e (Reset(F, 1)).');

  HT('SEEK', 'Seek');
  H('=Seek');
  H('');
  H('  Seek(F, Position);');
  H('Place la position d''un fichier typ^e ou non typ^e (0 : d^ebut).');

  HT('IORESULT', 'IOResult');
  H('=IOResult');
  H('');
  H('Code de la derni^gre op^eration d''E/S faite sous {$I-} (0 : r^eussie) ;');
  H('la lecture remet le code ^a z^ero. Voir ~{$I}|DIR_I~.');

  HT('LENGTH', 'Length');
  H('=Length');
  H('');
  H('  N := Length(S);');
  H('Longueur d''une cha^ine (0 ^a 255 pour String).');

  HT('COPY', 'Copy');
  H('=Copy');
  H('');
  H('  T := Copy(S, Debut, Nombre);');
  H('Partie d''une cha^ine (la premi^gre position est 1).');

  HT('POS', 'Pos');
  H('=Pos');
  H('');
  H('  P := Pos(''abc'', S);');
  H('Position d''une sous-cha^ine dans S (0 si absente).');

  HT('DELETE', 'Delete');
  H('=Delete');
  H('');
  H('  Delete(S, Debut, Nombre);');
  H('Retire des caract^gres d''une cha^ine.');

  HT('INSERT', 'Insert');
  H('=Insert');
  H('');
  H('  Insert(''abc'', S, Position);');
  H('Ins^gre une cha^ine dans S.');

  HT('STR', 'Str');
  H('=Str');
  H('');
  H('  Str(N : 6, S);  Str(R : 0 : 2, S);');
  H('Nombre -> cha^ine (m^emes formats que ~WriteLn~).');

  HT('VAL', 'Val');
  H('=Val');
  H('');
  H('  Val(S, N, Code);');
  H('Cha^ine -> nombre ; Code est la position de l''erreur (0 : r^eussi).');

  HT('UPCASE', 'UpCase');
  H('=UpCase');
  H('');
  H('  C := UpCase(C);');
  H('Majuscule d''une lettre (a..z).');

  HT('ORD', 'Ord');
  H('=Ord');
  H('');
  H('  N := Ord(''A'');   { 65 }');
  H('Rang d''une valeur ordinale (caract^gre, bool^een, ^enum^eration).');

  HT('CHR', 'Chr');
  H('=Chr');
  H('');
  H('  C := Chr(65);    { ''A'' }');
  H('Caract^gre d''un code (0..255). S''^ecrit aussi #65.');

  HT('INC', 'Inc, Dec');
  HK('DEC');
  H('=Inc, Dec');
  H('');
  H('  Inc(I);  Inc(I, 10);  Dec(I);');
  H('Augmente ou diminue une variable ordinale.');

  HT('RANDOM', 'Random, Randomize');
  HK('RANDOMIZE');
  H('=Random, Randomize');
  H('');
  H('  Randomize;  N := Random(100);  R := Random;');
  H('Nombre pseudo-al^eatoire (0..99, ou r^eel 0 <= R < 1).');

  HT('NEW', 'New, Dispose');
  HK('DISPOSE');
  H('=New, Dispose');
  H('');
  H('  New(P);  P^^.X := 1;  Dispose(P);');
  H('Alloue et lib^gre une variable dynamique point^ee par P.');

  HT('GETMEM', 'GetMem, FreeMem');
  HK('FREEMEM');
  H('=GetMem, FreeMem');
  H('');
  H('  GetMem(P, Taille);  FreeMem(P, Taille);');
  H('Bloc de m^emoire de taille quelconque (programme 32 bits : pas de');
  H('limite de 64 Ko).');

  HT('MOVE', 'Move');
  H('=Move');
  H('');
  H('  Move(Source, Dest, Nombre);');
  H('Copie des octets (les zones peuvent se chevaucher).');

  HT('FILLCHAR', 'FillChar');
  H('=FillChar');
  H('');
  H('  FillChar(Tab, SizeOf(Tab), 0);');
  H('Remplit une zone avec un octet.');

  HT('HALT', 'Halt, Exit');
  HK('EXIT');
  H('=Halt, Exit');
  H('');
  H('Halt(Code) termine le programme (code de retour, ERRORLEVEL) ;');
  H('Exit quitte la proc^edure ou la fonction en cours.');

  HT('PARAMSTR', 'ParamStr, ParamCount');
  HK('PARAMCOUNT');
  H('=ParamStr, ParamCount');
  H('');
  H('  For I := 1 To ParamCount Do WriteLn(ParamStr(I));');
  H('Param^etres de la ligne de commande (Ex^ecuter, ~Param^etres|CMD_PARAMETRES~).');
  H('ParamStr(0) est le nom du programme.');

  HT('DOS', 'Unit^e Dos');
  HK('FINDFIRST,FINDNEXT,GETDATE,GETTIME,EXEC,FSEARCH,FEXPAND,GETENV');
  H('=Unit^e Dos');
  H('');
  H('  FindFirst(''*.PAS'', AnyFile, SR); While DosError = 0 Do ...');
  H('  FindNext(SR);  SR.Name, SR.Size, SR.Attr, SR.Time');
  H('  GetDate(A, M, J, JS); GetTime(H, M, S, C); UnpackTime, PackTime');
  H('  FExpand, FSplit, FSearch, GetEnv, DiskFree, DiskSize');
  H('  Exec(Prog, Params) ; DosExitCode');
  H('Constantes : ReadOnly Hidden SysFile VolumeID Directory Archive');
  H('AnyFile.');

  HT('CRT', 'Unit^e Crt');
  HK('CLRSCR,GOTOXY,TEXTCOLOR,TEXTBACKGROUND,KEYPRESSED,READKEY,DELAY,WHEREX,WHEREY,WINDOW,SOUND,NOSOUND');
  H('=Unit^e Crt');
  H('');
  H('  ClrScr  ClrEol  GotoXY(X, Y)  WhereX  WhereY  Window(X1,Y1,X2,Y2)');
  H('  TextColor(C)  TextBackground(C)  LowVideo  NormVideo  HighVideo');
  H('  KeyPressed  ReadKey  Delay(ms)  Sound(Hz)  NoSound');
  H('Couleurs : Black Blue Green Cyan Red Magenta Brown LightGray');
  H('DarkGray LightBlue ... Yellow White, Blink.');

  HT('STRINGS', 'Unit^e Strings');
  HK('PCHAR,STRPAS,STRPCOPY,STRLEN');
  H('=Unit^e Strings');
  H('');
  H('Cha^ines termin^ees par z^ero (PChar) : StrLen StrCopy StrPCopy');
  H('StrPas StrCat StrComp StrIComp StrPos StrUpper StrLower StrNew');
  H('StrDispose. Les appels aux DLL d''OS/2 attendent souvent un PChar.');
End;

Procedure BuildHelpErrors;
Begin
  HT('ERREURS', 'Erreurs du compilateur');
  H('=Erreurs du compilateur (OS2PC)');
  H('');
  H('OS2PC s''arr^xte ^a la premi^gre erreur ; Bor'#130'al Pascal met le');
  H('curseur sur la ligne (et sur le mot quand le message le cite) et');
  H('affiche le message en rouge. Messages fr^equents :');
  H('');
  H('  Erreur 3 : identificateur inconnu (NOM(ligne) ...)');
  H('     d^eclarez la constante, la variable, le type ou l''External ;');
  H('     une routine propre ^a TP ou FPC : entourez-la de');
  H('     {$IFNDEF OS2PC} ... {$ENDIF}');
  H('  ; attendu, ) attendu, := attendu   syntaxe');
  H('  Types incompatibles                v^erifiez les deux c^ot^es');
  H('  Fin de fichier inattendue          Begin sans End, commentaire');
  H('                                     non ferm^e');
  H('  Le commentaire { } ... contient une {   les commentaires { } ne');
  H('     s''imbriquent pas : ^ecrivez (* *)');
  H('  [asm] instruction non assembl^ee  d^efaut du compilateur, pas du');
  H('     programme');
  H('Les avertissements (option -w) vont dans la fen^xtre ~Messages|CMD_MESSAGES~.');

  HT('RUNTIME', 'Erreurs d''ex^ecution');
  HK('RUNTIME ERROR');
  H('=Erreurs d''ex^ecution');
  H('');
  H('  2 fichier introuvable        3 chemin introuvable');
  H('  4 trop de fichiers ouverts   5 acc^gs refus^e');
  H('  100 erreur de lecture        101 erreur d''^ecriture');
  H('  102 fichier non assign^e      103 fichier non ouvert');
  H('  104 non ouvert en lecture    105 non ouvert en ^ecriture');
  H('  106 format num^erique         200 division par z^ero');
  H('  201 hors des bornes ($R+)    202 d^ebordement de la pile');
  H('  203 tas plein                204 pointeur incorrect');
  H('  205 d^ebordement r^eel         207 op^eration r^eelle incorrecte');
  H('  215 d^ebordement entier ($Q+) 216 violation de protection');
  H('L''adresse donn^ee avec l''erreur se cherche avec Chercher,');
  H('~Chercher l''erreur|CMD_CHERCHERR~ (carte .MAP).');
End;

{ index : liens vers toutes les rubriques, par ordre alphabetique }
Procedure BuildHelpBrowser;
Begin
  HT('NAVIGATEUR', 'Navigateur d''objets');
  HK('NAVIGATEUR,OBJECTBROWSER,BROWSER');
  H('=Navigateur d''objets');
  H('');
  H('Le navigateur parcourt les unit^es, les objets et les symboles du');
  H('projet pendant que vous modifiez le source, avec la r^ef^erence');
  H('crois^ee compl^gte de chaque identificateur : toutes ses occurrences,');
  H('fichier par fichier, ligne par ligne.');
  H('');
  H('Bor'#130'al Pascal analyse lui-m^xme le fichier principal (Compiler,');
  H('~Fichier principal|CMD_PRINCIPAL~, sinon le fichier de la fen^xtre active), ses');
  H('unit^es (Uses : NOM.PAS dans le r^epertoire du programme ou dans les');
  H('~r^epertoires|OPT_REPERTOIRES~ des unit^es et des inclusions), ses inclusions $I et');
  H('sa compilation conditionnelle (symboles de la ~cible|CMD_CIBLE~ et d''Options,');
  H('Compilateur). L''analyse est refaite d^gs qu''un fichier a chang^e.');
  H('');
  H('  ~Objets|NAV_OBJETS~      Chercher, Objets : arbre de l''h^eritage');
  H('  ~Unit^es|NAV_UNITES~      Chercher, Unit^es');
  H('  ~Globaux|NAV_GLOBAUX~     Chercher, Globaux');
  H('  ~Symbole|NAV_SYMBOLE~     Chercher, Symbole... ; dans l''^editeur :');
  H('              menu local, Parcourir le symbole, ou Ctrl+bouton');
  H('              droit (Options, Environnement, ~Souris|SOURIS~)');
  H('');
  H('Dans une fen^xtre du navigateur :');
  H('  Entr^ee        parcourt la ligne (sur une r^ef^erence : va au source)');
  H('  Ctrl+Entr^ee   va au source (d^eclaration ou r^ef^erence)');
  H('  Espace        suit le source : le navigateur reste devant');
  H('  Tab           volet suivant : Port^ee, H^eritage ou D^ependances,');
  H('                R^ef^erences (Maj+Tab : pr^ec^edent)');
  H('  Retour arr.   navigateur pr^ec^edent (Chercher, Navigateur');
  H('                pr^ec^edent)');
  H('  lettres       va au premier nom qui commence ainsi');
  H('  Alt+F10       menu local (aussi le bouton droit)');
  H('  ^Echap         ferme la fen^xtre');
  H('Double clic : parcourir ; clic sur un onglet : ce volet.');
  H('Les ~options|OPT_NAVIGATEUR~ choisissent les symboles montr^es et la');
  H('sous-navigation. Les navigateurs ouverts sont gard^es dans le bureau');
  H('(BP.DSK, Options, Environnement, Pr^ef^erences).');

  HT('NAV_OBJETS', 'Objets');
  H('=Chercher, Objets');
  H('');
  H('L''arbre de l''h^eritage de tous les objets (Object) et de toutes les');
  H('classes (Class) du projet : chaque descendant sous son anc^xtre.');
  H('Entr^ee ouvre l''objet : ses champs et ses m^ethodes (Port^ee), ses');
  H('anc^xtres et ses descendants (H^eritage), ses r^ef^erences.');
  H('Voir aussi le ~navigateur|NAVIGATEUR~.');

  HT('NAV_UNITES', 'Unit^es');
  H('=Chercher, Unit^es');
  H('');
  H('Le programme et toutes les unit^es qu''il utilise, directement ou par');
  H('une autre unit^e. Une unit^e standard (System, Dos, Crt...) est');
  H('marqu^ee (standard) ; une unit^e dont le source manque, (source');
  H('introuvable). Entr^ee ouvre l''unit^e : les symboles de son interface');
  H('puis ceux de son impl^ementation (Port^ee), ses Uses et les unit^es qui');
  H('l''utilisent (D^ependances), ses r^ef^erences.');
  H('Voir aussi le ~navigateur|NAVIGATEUR~.');

  HT('NAV_GLOBAUX', 'Globaux');
  H('=Chercher, Globaux');
  H('');
  H('Tous les symboles globaux, tri^es : ceux du programme, ceux de');
  H('l''interface des unit^es, et ceux des unit^es standard que le projet');
  H('utilise. Tapez le d^ebut d''un nom pour y aller ; Entr^ee ouvre le');
  H('symbole, Ctrl+Entr^ee sa d^eclaration dans l''^editeur.');
  H('Voir aussi le ~navigateur|NAVIGATEUR~.');

  HT('NAV_SYMBOLE', 'Symbole');
  H('=Chercher, Symbole');
  H('');
  H('Tapez un nom (Compteur), un nom qualifi^e par son unit^e (Formes.Compteur)');
  H('ou par son objet (TCercle.Aire). Si plusieurs symboles portent ce nom,');
  H('une liste les montre avec leur fichier et leur ligne.');
  H('La fen^xtre d''un symbole a trois volets : Port^ee (membres d''un objet');
  H('ou d''un enregistrement, symboles d''une unit^e, param^etres et variables');
  H('locales d''une routine, type d''une variable), H^eritage ou D^ependances,');
  H('R^ef^erences (toutes les occurrences : d^ecl = d^eclaration, impl =');
  H('corps d''une routine). Voir aussi le ~navigateur|NAVIGATEUR~.');

  HT('OPT_NAVIGATEUR', 'Options du navigateur');
  H('=Options, Navigateur');
  H('');
  H('Symboles : ^etiquettes, constantes, types, variables, proc^edures et');
  H('fonctions montr^es ; H^erit^es : les membres des anc^xtres dans le volet');
  H('Port^ee d''un objet.');
  H('Sous-navigation : Entr^ee ouvre un nouveau navigateur, ou remplace');
  H('celui-ci (Retour arri^gre y revient).');
  H('Volet pr^ef^er^e : celui qui s''ouvre d''abord.');
  H('Affichage : noms qualifi^es (Unit^e.Nom), tri alphab^etique.');
  H('Pr^ef^erences : suivre le source en se d^epla^cant dans les');
  H('r^ef^erences ; fermer le navigateur en allant au source.');
  H('Voir aussi le ~navigateur|NAVIGATEUR~.');

  HT('MENU_SYSTEME', 'Menu syst^eme');
  H('=Menu syst^eme ('#240')');
  H('');
  H('  ~A propos|APROPOS~             version de Bor'#130'al Pascal');
  H('  Rafra^ichir l''affichage    redessine l''^ecran');
  H('  Effacer le bureau         ferme toutes les fen^xtres, efface les');
  H('                            historiques de recherche et d''aide');
  H('  ~Grep|CMD_GREP~                  Maj+F2');
  H('  puis les ~outils|CMD_OUTILS~ : assembleur MASM (Maj+F3), Zero Turbo');
  H('  Debugger (Maj+F4) et ceux d''Options, Outils.');
  H('En plein ^ecran, Alt+Espace l''ouvre ; dans une fen^xtre OS/2, cliquez');
  H('sur '#240' (Alt+Espace y est le menu de la fen^xtre).');
End;

Procedure BuildHelpIndex;
Var Ord0 : Array[0..MaxTopic - 1] Of LongInt; N, K, J, T : LongInt; S : String;
Begin
  N := NTopic;
  For K := 0 To N - 1 Do Ord0[K] := K;
  For K := 1 To N - 1 Do
  Begin
    J := K;
    While (J > 0) And (UpStr(Plain(HTopTitle[Ord0[J - 1]])) > UpStr(Plain(HTopTitle[Ord0[J]]))) Do
    Begin
      T := Ord0[J]; Ord0[J] := Ord0[J - 1]; Ord0[J - 1] := T;
      Dec(J);
    End;
  End;
  HT('INDEX', 'Index');
  H('=Index (tapez le d^ebut d''un mot)');
  H('');
  For K := 0 To N - 1 Do
  Begin
    S := HTopTitle[Ord0[K]];
    { le titre est deja accentue : pas de second passage par Acc }
    TxAdd(HelpT, '  ~' + S + '|' + HTopId[Ord0[K]] + '~');
    Inc(HTopCount[NTopic - 1]);
  End;
End;

Procedure BuildHelp;
Begin
  TxInit(HelpT);
  NTopic := 0;
  BuildHelpMain;
  BuildHelpMenus;
  BuildHelpRun;
  BuildHelpOptions;
  BuildHelpKeys;
  BuildHelpLang;
  BuildHelpDirectives;
  BuildHelpUnits;
  BuildHelpErrors;
  BuildHelpBrowser;
  BuildHelpIndex;
End;

{ ==================================================================== }
{ Partie 17 - Options et configuration                                 }
{ ==================================================================== }

Function Bit(B : Boolean; N : LongInt) : LongInt; Register;
Begin
  If B Then Bit := 1 Shl N Else Bit := 0;
End;

Function HasBit(V, N : LongInt) : Boolean; Register;
Begin
  HasBit := (V And (1 Shl N)) <> 0;
End;

Procedure OptCompilerDlg;
Var C1, C2, C3, IDef, IVer, R : LongInt;
Begin
  DlgBegin(70, 21, 'Options du compilateur', 'OPT_COMPILATEUR');
  C1 := AddCluster(ckCheck, 3, 2, 30, 'Contr^oles ^a l''ex^ecution', 0);
  AddItemTo(C1, 'Contr^ole des ~b~ornes ($R)');
  AddItemTo(C1, 'Contr^ole des ~E~/S ($I)');
  AddItemTo(C1, 'D^e~b~ordements ($Q)');
  Ctl[C1].Value := Bit(SwR, 0) Or Bit(SwI, 1) Or Bit(SwQ, 2);
  C2 := AddCluster(ckCheck, 3, 7, 30, 'Syntaxe et code', 0);
  AddItemTo(C2, '^Evaluation ~c~ompl^gte ($B)');
  AddItemTo(C2, 'Syntaxe ^e~t~endue ($X)');
  AddItemTo(C2, '~A~lignement des donn^ees ($A)');
  AddItemTo(C2, '~C~oprocesseur 8087 ($N)');
  AddItemTo(C2, 'Code ~2~86 ($G)');
  Ctl[C2].Value := Bit(SwB, 0) Or Bit(SwX, 1) Or Bit(SwA, 2) Or Bit(SwN, 3) Or Bit(SwG, 4);
  C3 := AddCluster(ckCheck, 36, 2, 31, 'Sans effet sur OS2PC', 0);
  AddItemTo(C3, 'Pile ($S)');
  AddItemTo(C3, 'Cha^ines Var strictes ($V)');
  AddItemTo(C3, 'Op^erateur @ typ^e ($T)');
  AddItemTo(C3, 'Param^etres ouverts ($P)');
  AddItemTo(C3, '^Emulation ($E)');
  AddItemTo(C3, 'Symboles locaux ($L)');
  AddItemTo(C3, 'Informations de d^ebogage ($D)');
  Ctl[C3].Value := Bit(SwS, 0) Or Bit(SwV, 1) Or Bit(SwT, 2) Or Bit(SwP, 3) Or Bit(SwE, 4) Or Bit(SwL, 5) Or Bit(SwD, 6);
  Ctl[C3].Disabled := True;
  IVer := AddCluster(ckRadio, 36, 11, 31, 'Co~m~patibilit^e (-tp)', TPVer);
  AddItemTo(IVer, 'Version 7 (d^efaut)');
  AddItemTo(IVer, 'Version 6');
  AddItemTo(IVer, 'Version 5.5');
  AddItemTo(IVer, 'Version 5');
  AddItemTo(IVer, 'Version 4');
  IDef := AddInputL(3, 14, 30, 'Symboles ~c~onditionnels (-D)', CondDefs, 120);
  Dummy := AddButton(14, 18, 12, '  ~O~K  ', cmOK, True);
  Dummy := AddButton(29, 18, 12, 'Annuler', cmCancel, False);
  Dummy := AddButton(44, 18, 12, 'Aide', cmHelpBtn, False);
  Repeat
    R := DlgExec;
    If R = cmHelpBtn Then ShowHelpTopic('OPT_COMPILATEUR');
  Until (R = cmOK) Or (R = cmCancel);
  If R = cmOK Then
  Begin
    SwR := HasBit(Ctl[C1].Value, 0); SwI := HasBit(Ctl[C1].Value, 1); SwQ := HasBit(Ctl[C1].Value, 2);
    SwB := HasBit(Ctl[C2].Value, 0); SwX := HasBit(Ctl[C2].Value, 1); SwA := HasBit(Ctl[C2].Value, 2);
    SwN := HasBit(Ctl[C2].Value, 3); SwG := HasBit(Ctl[C2].Value, 4);
    TPVer := Ctl[IVer].Value;
    CondDefs := Trim(Ctl[IDef].Text);
  End;
  DlgEnd;
End;

Procedure OptMemoryDlg;
Var I1, I2, I3, R, V1, V2, V3 : LongInt;
Begin
  DlgBegin(46, 12, 'Taille de la m^emoire', 'OPT_MEMOIRE');
  I1 := AddInput(28, 2, 14, IStr(StackSize), 10);
  Dummy := AddLabel(3, 2, 'Taille de la ~p~ile', I1);
  I2 := AddInput(28, 4, 14, IStr(HeapMin), 10);
  Dummy := AddLabel(3, 4, 'Tas ~m~inimal', I2);
  I3 := AddInput(28, 6, 14, IStr(HeapMax), 10);
  Dummy := AddLabel(3, 6, 'Tas ma~x~imal', I3);
  Dummy := AddButton(4, 9, 11, '  ~O~K  ', cmOK, True);
  Dummy := AddButton(17, 9, 11, 'Annuler', cmCancel, False);
  Dummy := AddButton(30, 9, 11, 'Aide', cmHelpBtn, False);
  Repeat
    R := DlgExec;
    If R = cmHelpBtn Then ShowHelpTopic('OPT_MEMOIRE');
    If R = cmOK Then
    Begin
      V1 := StrVal(Ctl[I1].Text, -1); V2 := StrVal(Ctl[I2].Text, -1); V3 := StrVal(Ctl[I3].Text, -1);
      If (V1 < 16384) Or (V1 > 67108864) Then
      Begin
        ErrorBox(Acc('Taille de pile : 16384 ^a 67108864 octets.'));
        R := 0;
      End
      Else If (V2 < 0) Or (V3 < V2) Then
      Begin
        ErrorBox(Acc('Tas : minimum positif et maximum sup^erieur au minimum.'));
        R := 0;
      End;
    End;
  Until (R = cmOK) Or (R = cmCancel);
  If R = cmOK Then
  Begin
    StackSize := V1; HeapMin := V2; HeapMax := V3;
  End;
  DlgEnd;
End;

Procedure OptLinkerDlg;
Var IM, IB, R : LongInt;
Begin
  DlgBegin(50, 14, '^Editeur de liens', 'OPT_LIENS');
  IM := AddCluster(ckRadio, 3, 2, 22, '~C~arte .MAP', MapKind);
  AddItemTo(IM, '~A~ucune');
  AddItemTo(IM, '~S~egments (-GS)');
  AddItemTo(IM, '~P~ublics (-GP)');
  AddItemTo(IM, '~D~^etaill^ee (-GD)');
  IB := AddCluster(ckRadio, 27, 2, 20, 'Tampon des liens', Ord(LinkDisk));
  AddItemTo(IB, '~M~^emoire');
  AddItemTo(IB, 'D~i~sque');
  Ctl[IB].Disabled := True;
  Dummy := AddStatic(27, 6, '(sans effet : OS2PC');
  Dummy := AddStatic(27, 7, ' lie en m^emoire)');
  Dummy := AddButton(5, 10, 11, '  ~O~K  ', cmOK, True);
  Dummy := AddButton(19, 10, 11, 'Annuler', cmCancel, False);
  Dummy := AddButton(33, 10, 11, 'Aide', cmHelpBtn, False);
  Repeat
    R := DlgExec;
    If R = cmHelpBtn Then ShowHelpTopic('OPT_LIENS');
  Until (R = cmOK) Or (R = cmCancel);
  If R = cmOK Then MapKind := Ctl[IM].Value;
  DlgEnd;
End;

Procedure OptDebuggerDlg;
Var IC, ID, IS, R : LongInt;
Begin
  DlgBegin(56, 15, 'D^ebogueur', 'OPT_DEBOGUEUR');
  IC := AddCluster(ckCheck, 3, 2, 50, 'Programme compil^e', Ord(OptDebugInfo));
  AddItemTo(IC, '~I~nformations de d^ebogage dans l''ex^ecutable (-V)');
  ID := AddCluster(ckRadio, 3, 5, 24, 'D^ebogage', 1 - Ord(DbgIntegrated));
  AddItemTo(ID, 'Int^egr^e');
  AddItemTo(ID, '~A~utonome (OS2DBG)');
  Ctl[ID].Value := 1;
  Ctl[ID].Disabled := True;
  IS := AddCluster(ckRadio, 29, 5, 24, 'Permutation d''^ecran', DbgSwap);
  AddItemTo(IS, 'Aucune');
  AddItemTo(IS, 'Intelligente');
  AddItemTo(IS, 'Toujours');
  Dummy := AddStatic(3, 10, 'Le pas ^a pas se fait dans OS2-Zero Debugger.');
  Dummy := AddButton(7, 12, 11, '  ~O~K  ', cmOK, True);
  Dummy := AddButton(22, 12, 11, 'Annuler', cmCancel, False);
  Dummy := AddButton(37, 12, 11, 'Aide', cmHelpBtn, False);
  Repeat
    R := DlgExec;
    If R = cmHelpBtn Then ShowHelpTopic('OPT_DEBOGUEUR');
  Until (R = cmOK) Or (R = cmCancel);
  If R = cmOK Then
  Begin
    OptDebugInfo := HasBit(Ctl[IC].Value, 0);
    DbgSwap := Ctl[IS].Value;
  End;
  DlgEnd;
End;

Procedure OptDirsDlg;
Var I1, I2, I3, I4, I5, R : LongInt;
Begin
  DlgBegin(64, 18, 'R^epertoires', 'OPT_REPERTOIRES');
  I1 := AddInputL(3, 2, 58, 'R^epertoire des ~E~XE', DirExe, 120);
  I2 := AddInputL(3, 4, 58, 'R^epertoires des ~i~nclusions (-I)', DirInc, 120);
  I3 := AddInputL(3, 6, 58, 'R^epertoires des ~u~nit^es (-U)', DirUnit, 120);
  I4 := AddInputL(3, 8, 58, 'R^epertoires des ~o~bjets (-O)', DirObj, 120);
  I5 := AddInputL(3, 10, 58, '~C~ompilateur OS2PC', CompilerPath, 120);
  Dummy := AddButton(10, 14, 12, '  ~O~K  ', cmOK, True);
  Dummy := AddButton(26, 14, 12, 'Annuler', cmCancel, False);
  Dummy := AddButton(42, 14, 12, 'Aide', cmHelpBtn, False);
  Repeat
    R := DlgExec;
    If R = cmHelpBtn Then ShowHelpTopic('OPT_REPERTOIRES');
    If (R = cmOK) And Not FileExists(Trim(Ctl[I5].Text)) Then
      If MsgBox(Acc('Compilateur introuvable : ') + Trim(Ctl[I5].Text) + Acc('. Garder ce chemin ?'), 'Confirmation', mbYesNo) <> cmYes Then R := 0;
  Until (R = cmOK) Or (R = cmCancel);
  If R = cmOK Then
  Begin
    DirExe := Trim(Ctl[I1].Text); DirInc := Trim(Ctl[I2].Text);
    DirUnit := Trim(Ctl[I3].Text); DirObj := Trim(Ctl[I4].Text);
    CompilerPath := Trim(Ctl[I5].Text);
  End;
  DlgEnd;
End;

Function KeyName(K : LongInt) : String;
Begin
  If (K >= 1) And (K <= 8) Then KeyName := 'Maj+F' + IStr(K + 2) Else KeyName := '';
End;

{ edition d'un outil ; faux si annule }
Function ToolEditDlg(Var T, P, A : String; Var K : LongInt) : Boolean;
Var I1, I2, I3, IK, R : LongInt;
Begin
  ToolEditDlg := False;
  DlgPush;
  DlgBegin(62, 18, 'Modifier l''outil', 'CMD_OUTILS');
  I1 := AddInputL(3, 2, 30, '~T~itre (avec ~ pour la lettre)', T, 30);
  I2 := AddInputL(3, 4, 56, 'C~h~emin du programme', P, 80);
  I3 := AddInputL(3, 6, 56, '~A~rguments ($EDNAME $CAP $PROMPT...)', A, 100);
  IK := AddCluster(ckRadio, 36, 1, 23, '~R~accourci', 0);
  AddItemTo(IK, 'Aucun');
  AddItemTo(IK, 'Maj+F3 ^a Maj+F10');
  If K > 0 Then Ctl[IK].Value := 1;
  Ctl[IK].Y := 2; Ctl[IK].H := 2;
  Dummy := AddStatic(3, 9, 'Raccourci : le premier libre de Maj+F3 ^a Maj+F10.');
  Dummy := AddButton(8, 14, 12, '  ~O~K  ', cmOK, True);
  Dummy := AddButton(24, 14, 12, 'Annuler', cmCancel, False);
  Dummy := AddButton(40, 14, 12, 'Aide', cmHelpBtn, False);
  Repeat
    R := DlgExec;
    If R = cmHelpBtn Then ShowHelpTopic('CMD_OUTILS');
    If (R = cmOK) And ((Trim(Ctl[I1].Text) = '') Or (Trim(Ctl[I2].Text) = '')) Then
    Begin
      ErrorBox(Acc('Le titre et le chemin sont obligatoires.'));
      R := 0;
    End;
  Until (R = cmOK) Or (R = cmCancel);
  If R = cmOK Then
  Begin
    T := Trim(Ctl[I1].Text); P := Trim(Ctl[I2].Text); A := Trim(Ctl[I3].Text);
    If Ctl[IK].Value = 0 Then K := 0 Else If K = 0 Then K := -1;
    ToolEditDlg := True;
  End;
  DlgEnd;
  DlgPop;
End;

Procedure AssignToolKeys;
Var I, J, K : LongInt; Used : Boolean;
Begin
  For I := 0 To NTool - 1 Do
    If ToolKey[I] < 0 Then
    Begin
      ToolKey[I] := 0;
      For K := 1 To 8 Do
      Begin
        Used := False;
        For J := 0 To NTool - 1 Do If ToolKey[J] = K Then Used := True;
        If Not Used Then
        Begin
          ToolKey[I] := K;
          Break;
        End;
      End;
    End;
End;

Procedure OptToolsDlg;
Var IL, IG, R, K, V : LongInt; T, P, A : String; Kk : LongInt;

  Procedure Fill;
  Var J : LongInt;
  Begin
    LClear;
    For J := 0 To NTool - 1 Do LAdd(PadR(Plain(Acc(ToolTitle[J])), 22) + PadR(KeyName(ToolKey[J]), 9) + NameOf(ToolPath[J]), 0, 0, 0);
    If NLItem = 0 Then LAdd(Acc('(aucun outil)'), 0, 0, 0);
  End;

Begin
  DlgBegin(66, 19, 'Outils', 'CMD_OUTILS');
  IL := AddList(3, 3, 46, 8, 1, False);
  Dummy := AddLabel(3, 2, '~L~iste des outils', IL);
  Dummy := AddButton(51, 3, 12, '~N~ouveau', cmNewBtn, False);
  Dummy := AddButton(51, 5, 12, '~M~odifier', cmEditBtn, False);
  Dummy := AddButton(51, 7, 12, '~S~upprimer', cmDeleteBtn, False);
  IG := AddInputL(3, 12, 46, 'Arguments par d^efaut de ~G~rep', GrepArgs, 100);
  Dummy := AddButton(10, 16, 12, '  ~O~K  ', cmOK, True);
  Dummy := AddButton(26, 16, 12, 'Annuler', cmCancel, False);
  Dummy := AddButton(42, 16, 12, 'Aide', cmHelpBtn, False);
  Fill;
  Repeat
    R := DlgExec;
    V := Ctl[IL].Value;
    Case R Of
      cmHelpBtn : ShowHelpTopic('CMD_OUTILS');
      cmNewBtn :
        If NTool >= MaxTool Then ErrorBox(Acc('8 outils au plus.'))
        Else
        Begin
          T := ''; P := 'C:\'; A := '$EDNAME'; Kk := -1;
          If ToolEditDlg(T, P, A, Kk) Then
          Begin
            ToolTitle[NTool] := T; ToolPath[NTool] := P; ToolArgs[NTool] := A; ToolKey[NTool] := Kk;
            Inc(NTool);
            AssignToolKeys;
            Fill;
          End;
        End;
      cmEditBtn :
        If V < NTool Then
        Begin
          T := ToolTitle[V]; P := ToolPath[V]; A := ToolArgs[V]; Kk := ToolKey[V];
          If ToolEditDlg(T, P, A, Kk) Then
          Begin
            ToolTitle[V] := T; ToolPath[V] := P; ToolArgs[V] := A; ToolKey[V] := Kk;
            AssignToolKeys;
            Fill;
          End;
        End;
      cmDeleteBtn :
        If V < NTool Then
        Begin
          For K := V To NTool - 2 Do
          Begin
            ToolTitle[K] := ToolTitle[K + 1]; ToolPath[K] := ToolPath[K + 1];
            ToolArgs[K] := ToolArgs[K + 1]; ToolKey[K] := ToolKey[K + 1];
          End;
          Dec(NTool);
          Fill;
        End;
    End;
  Until (R = cmOK) Or (R = cmCancel);
  GrepArgs := Trim(Ctl[IG].Text);
  DlgEnd;
End;

Procedure OptPrefsDlg;
Var IA, ID, IO, R : LongInt;
Begin
  DlgBegin(60, 15, 'Pr^ef^erences', 'OPT_ENV');
  IA := AddCluster(ckCheck, 3, 2, 30, 'Enregistrement automatique', 0);
  AddItemTo(IA, 'Fichiers de l''^e~d~iteur');
  AddItemTo(IA, '~E~nvironnement (BP.TP)');
  AddItemTo(IA, '~B~ureau (BP.DSK)');
  Ctl[IA].Value := Bit(PrefSaveEditor, 0) Or Bit(PrefSaveEnv, 1) Or Bit(PrefSaveDesk, 2);
  ID := AddCluster(ckRadio, 35, 2, 22, 'Fichier du bureau', PrefDeskFile);
  AddItemTo(ID, '~A~ucun');
  AddItemTo(ID, 'R^epertoire ~c~ourant');
  AddItemTo(ID, 'R^epertoire de ~T~URBO');
  IO := AddCluster(ckCheck, 3, 7, 30, 'D^emarrage', Ord(PrefAbout));
  AddItemTo(IO, '~M~ontrer A propos');
  Dummy := AddStatic(35, 8, '^Ecran : 80 x 25 (VIO)');
  Dummy := AddButton(9, 11, 12, '  ~O~K  ', cmOK, True);
  Dummy := AddButton(24, 11, 12, 'Annuler', cmCancel, False);
  Dummy := AddButton(39, 11, 12, 'Aide', cmHelpBtn, False);
  Repeat
    R := DlgExec;
    If R = cmHelpBtn Then ShowHelpTopic('OPT_ENV');
  Until (R = cmOK) Or (R = cmCancel);
  If R = cmOK Then
  Begin
    PrefSaveEditor := HasBit(Ctl[IA].Value, 0); PrefSaveEnv := HasBit(Ctl[IA].Value, 1);
    PrefSaveDesk := HasBit(Ctl[IA].Value, 2);
    PrefDeskFile := Ctl[ID].Value;
    PrefAbout := HasBit(Ctl[IO].Value, 0);
  End;
  DlgEnd;
End;

Procedure OptEditorDlg;
Var IC, IT, IE, R, V, D : LongInt;
Begin
  DlgBegin(64, 18, 'Options de l''^editeur', 'OPT_ENV');
  IC := AddCluster(ckCheck, 3, 2, 34, 'Options de l''^editeur', 0);
  AddItemTo(IC, 'Mode ~i~nsertion');
  AddItemTo(IC, '~I~ndentation automatique');
  AddItemTo(IC, '~T~abulations ^a l''enregistrement');
  AddItemTo(IC, 'Remplissage ~o~ptimal');
  AddItemTo(IC, 'Retour arri^gre ~d~^esindente');
  AddItemTo(IC, '~B~locs persistants');
  AddItemTo(IC, '~G~rouper les annulations');
  AddItemTo(IC, 'Copie de ~s~^uret^e (.BAK)');
  AddItemTo(IC, '~C~oloration syntaxique');
  Ctl[IC].Value := Bit(OptInsert, 0) Or Bit(OptAutoIndent, 1) Or Bit(OptUseTabs, 2) Or Bit(OptOptimalFill, 3) Or
                   Bit(OptBackUnindent, 4) Or Bit(OptPersistent, 5) Or Bit(OptGroupUndo, 6) Or Bit(OptBackup, 7) Or
                   Bit(OptSyntax, 8);
  IT := AddInput(54, 3, 6, IStr(OptTabSize), 2);
  Dummy := AddLabel(40, 3, '~L~argeur tab.', IT);
  IE := AddInputL(3, 12, 56, '~F~ichiers color^es', OptHiExt, 80);
  Dummy := AddButton(10, 15, 12, '  ~O~K  ', cmOK, True);
  Dummy := AddButton(26, 15, 12, 'Annuler', cmCancel, False);
  Dummy := AddButton(42, 15, 12, 'Aide', cmHelpBtn, False);
  Repeat
    R := DlgExec;
    If R = cmHelpBtn Then ShowHelpTopic('OPT_ENV');
    If R = cmOK Then
    Begin
      V := StrVal(Ctl[IT].Text, 0);
      If (V < 1) Or (V > 16) Then
      Begin
        ErrorBox(Acc('Largeur des tabulations : 1 ^a 16.'));
        R := 0;
      End;
    End;
  Until (R = cmOK) Or (R = cmCancel);
  If R = cmOK Then
  Begin
    V := Ctl[IC].Value;
    OptInsert := HasBit(V, 0); OptAutoIndent := HasBit(V, 1); OptUseTabs := HasBit(V, 2);
    OptOptimalFill := HasBit(V, 3); OptBackUnindent := HasBit(V, 4); OptPersistent := HasBit(V, 5);
    OptGroupUndo := HasBit(V, 6); OptBackup := HasBit(V, 7); OptSyntax := HasBit(V, 8);
    OptTabSize := StrVal(Ctl[IT].Text, 8);
    OptHiExt := Trim(Ctl[IE].Text);
    For D := 0 To MaxDoc - 1 Do StValid[D] := 0;
  End;
  DlgEnd;
End;

Procedure OptMouseDlg;
Var IA, ISp, IR, R : LongInt;
Begin
  DlgBegin(58, 16, 'Options de la souris', 'SOURIS');
  IA := AddCluster(ckRadio, 3, 2, 26, 'Ctrl+bouton ~d~roit', MouseCtrlRight);
  AddItemTo(IA, 'Rien');
  AddItemTo(IA, 'Rubrique d''aide');
  AddItemTo(IA, 'Aller au curseur');
  AddItemTo(IA, 'Point d''arr^xt');
  AddItemTo(IA, '^Evaluer');
  AddItemTo(IA, 'Ajouter un espion');
  AddItemTo(IA, 'Parcourir le symbole');
  If DblSpeed <= 300 Then ISp := 0 Else If DblSpeed <= 500 Then ISp := 1 Else ISp := 2;
  ISp := AddCluster(ckRadio, 31, 2, 24, 'Double clic', ISp);
  AddItemTo(ISp, '~R~apide');
  AddItemTo(ISp, '~M~oyen');
  AddItemTo(ISp, '~L~ent');
  IR := AddCluster(ckCheck, 31, 7, 24, '', Ord(MouseReverse));
  AddItemTo(IR, '~B~outons invers^es');
  Dummy := AddButton(8, 12, 12, '  ~O~K  ', cmOK, True);
  Dummy := AddButton(23, 12, 12, 'Annuler', cmCancel, False);
  Dummy := AddButton(38, 12, 12, 'Aide', cmHelpBtn, False);
  Repeat
    R := DlgExec;
    If R = cmHelpBtn Then ShowHelpTopic('SOURIS');
  Until (R = cmOK) Or (R = cmCancel);
  If R = cmOK Then
  Begin
    MouseCtrlRight := Ctl[IA].Value;
    Case Ctl[ISp].Value Of
      0 : DblSpeed := 300;
      1 : DblSpeed := 500;
    Else
      DblSpeed := 800;
    End;
    MouseReverse := HasBit(Ctl[IR].Value, 0);
  End;
  DlgEnd;
End;

Procedure OptStartupDlg;
Var IC, R : LongInt;
Begin
  DlgBegin(62, 15, 'Options de d^emarrage', 'OPT_ENV');
  IC := AddCluster(ckCheck, 3, 2, 54, 'Au d^emarrage', 0);
  AddItemTo(IC, '~R~estaurer le bureau (BP.DSK)');
  AddItemTo(IC, '~M~ontrer la bo^ite A propos');
  Ctl[IC].Value := Bit(PrefSaveDesk, 0) Or Bit(PrefAbout, 1);
  Dummy := AddStatic(3, 6, 'Ligne de commande :');
  Dummy := AddStatic(3, 7, '  BP [fichier...]   ouvre les fichiers');
  Dummy := AddStatic(3, 8, '  BP /TEST          essais (sortie sur COM1)');
  Dummy := AddStatic(3, 9, 'Configuration : BP.TP (r^epertoire courant, puis BP)');
  Dummy := AddButton(10, 11, 12, '  ~O~K  ', cmOK, True);
  Dummy := AddButton(26, 11, 12, 'Annuler', cmCancel, False);
  Dummy := AddButton(42, 11, 12, 'Aide', cmHelpBtn, False);
  Repeat
    R := DlgExec;
    If R = cmHelpBtn Then ShowHelpTopic('OPT_ENV');
  Until (R = cmOK) Or (R = cmCancel);
  If R = cmOK Then
  Begin
    PrefSaveDesk := HasBit(Ctl[IC].Value, 0);
    PrefAbout := HasBit(Ctl[IC].Value, 1);
  End;
  DlgEnd;
End;

{ ---- couleurs ---- }

Const
  NColGroup = 8;
  ColGroupName : Array[0..NColGroup - 1] Of String[16] = (
    'Bureau', 'Menus', 'Bo^ites', '^Editeur', 'Syntaxe', 'Messages', 'Aide', 'Ligne d''^etat');
  ColGroupFirst : Array[0..NColGroup] Of Byte = (0, 1, 7, 26, 34, 42, 47, 52, 56);
  ColName : Array[0..NCol - 1] Of String[22] = (
    'Fond',
    'Normal', 'Lettre', 'Choisi', 'Lettre choisie', 'Gris^e', 'Gris^e choisi',
    'Fond', 'Cadre', '^Etiquette', 'Lettre ^etiquette', 'Bouton', 'Bouton d^efaut',
    'Bouton actif', 'Lettre bouton', 'Ombre bouton', 'Saisie', 'Saisie choisie',
    'Cases', 'Case active', 'Lettre case', 'Liste', 'Liste active', 'Liste choisie',
    'Information', 'Gris^e',
    'Cadre', 'Cadre actif', 'Cases du cadre', 'Ascenseur', 'Texte', 'Bloc',
    'Ligne d''erreur', 'Point d''arr^xt',
    'Commentaire', 'Mot r^eserv^e', 'Identificateur', 'Symbole', 'Cha^ine',
    'Nombre', 'Assembleur', 'Directive',
    'Cadre', 'Cadre actif', 'Texte', 'Choisi', 'Ascenseur',
    'Cadre', 'Texte', 'Lien', 'Lien choisi', 'Titre',
    'Normal', 'Touche', 'Erreur', 'Sortie');

Procedure OptColorsDlg;
Var IG, II, IFg, IBg, R, G, It, K, S : LongInt; Save : Array[0..NCol - 1] Of Byte;

  Procedure FillItems;
  Var J : LongInt;
  Begin
    LClear;
    For J := ColGroupFirst[G] To ColGroupFirst[G + 1] - 1 Do LAdd(Acc(ColName[J]), 0, 0, 0);
  End;

  Procedure SyncColors;
  Begin
    It := ColGroupFirst[G] + Ctl[II].Value;
    If It >= ColGroupFirst[G + 1] Then It := ColGroupFirst[G + 1] - 1;
    Ctl[IFg].Value := Pal[It] And 15;
    Ctl[IBg].Value := (Pal[It] Shr 4) And 7;
  End;

Begin
  For K := 0 To NCol - 1 Do Save[K] := Pal[K];
  DlgBegin(64, 18, 'Couleurs', 'OPT_ENV');
  { la liste des groupes partage LItems avec celle des elements : les
    groupes sont dessines comme boutons radio }
  IG := AddCluster(ckRadio, 2, 1, 18, '~G~roupe', 0);
  For K := 0 To NColGroup - 1 Do AddItemTo(IG, ColGroupName[K]);
  II := AddList(22, 2, 20, 10, 1, True);
  Dummy := AddLabel(22, 1, '^E~l~^ement', II);
  IFg := AddColor(45, 2, False, 0);
  Dummy := AddLabel(45, 1, '~T~exte', IFg);
  IBg := AddColor(45, 8, True, 0);
  Dummy := AddLabel(45, 7, '~F~ond', IBg);
  S := AddCtl(ckStatic, 45, 11, 16, 1, '  Texte exemple ');
  Dummy := AddButton(4, 14, 12, '  ~O~K  ', cmOK, True);
  Dummy := AddButton(18, 14, 12, 'Annuler', cmCancel, False);
  Dummy := AddButton(32, 14, 12, '~D~^efaut', cmClearBtn, False);
  Dummy := AddButton(46, 14, 12, 'Aide', cmHelpBtn, False);
  G := 0;
  FillItems;
  SyncColors;
  Repeat
    { exemple : la couleur choisie }
    R := DlgExec;
    If Ctl[IG].Value <> G Then
    Begin
      G := Ctl[IG].Value;
      Ctl[II].Value := 0; Ctl[II].Top := 0;
      FillItems;
      SyncColors;
    End;
    Case R Of
      cmListSel, cmListEnter : SyncColors;
      cmColorChg :
        Begin
          It := ColGroupFirst[G] + Ctl[II].Value;
          Pal[It] := (Ctl[IBg].Value Shl 4) Or Ctl[IFg].Value;
        End;
      cmClearBtn :
        Begin
          For K := 0 To NCol - 1 Do Pal[K] := DefPal[K];
          SyncColors;
        End;
      cmHelpBtn : ShowHelpTopic('OPT_ENV');
    End;
    { la boite est redessinee avec les nouvelles couleurs (fond de l'ecran
      sauve : le bureau change au retour) }
  Until (R = cmOK) Or (R = cmCancel);
  If R = cmCancel Then For K := 0 To NCol - 1 Do Pal[K] := Save[K];
  If S = 0 Then ;
  DlgEnd;
  For K := 0 To MaxDoc - 1 Do StValid[K] := 0;
End;

{ ---- fichier de configuration BP.TP ---- }

Function BStr(B : Boolean) : String;
Begin
  If B Then BStr := '1' Else BStr := '0';
End;

Function SaveConfig(N : String) : Boolean;
Var F : Text; K : LongInt; S : String;
Begin
  SaveConfig := False;
  Assign(F, N);
  {$I-} Rewrite(F); {$I+}
  If IOResult <> 0 Then
  Begin
    ErrorBox(Acc('Impossible d''^ecrire ') + N);
    Exit;
  End;
  WriteLn(F, '; Boreal Pascal ' + Version + ' - configuration');
  WriteLn(F, 'SwR=', BStr(SwR)); WriteLn(F, 'SwI=', BStr(SwI)); WriteLn(F, 'SwQ=', BStr(SwQ));
  WriteLn(F, 'SwB=', BStr(SwB)); WriteLn(F, 'SwX=', BStr(SwX)); WriteLn(F, 'SwA=', BStr(SwA));
  WriteLn(F, 'SwN=', BStr(SwN)); WriteLn(F, 'SwG=', BStr(SwG)); WriteLn(F, 'SwS=', BStr(SwS));
  WriteLn(F, 'SwV=', BStr(SwV)); WriteLn(F, 'SwT=', BStr(SwT)); WriteLn(F, 'SwP=', BStr(SwP));
  WriteLn(F, 'SwE=', BStr(SwE)); WriteLn(F, 'SwL=', BStr(SwL)); WriteLn(F, 'SwD=', BStr(SwD));
  WriteLn(F, 'TPVer=', TPVer);
  WriteLn(F, 'Target=', TargetKind);
  WriteLn(F, 'Defines=', CondDefs);
  WriteLn(F, 'DebugInfo=', BStr(OptDebugInfo));
  WriteLn(F, 'Stack=', StackSize); WriteLn(F, 'HeapMin=', HeapMin); WriteLn(F, 'HeapMax=', HeapMax);
  WriteLn(F, 'Map=', MapKind);
  WriteLn(F, 'DbgSwap=', DbgSwap);
  WriteLn(F, 'DestMemory=', BStr(DestMemory));
  WriteLn(F, 'DirExe=', DirExe); WriteLn(F, 'DirInc=', DirInc); WriteLn(F, 'DirUnit=', DirUnit);
  WriteLn(F, 'DirObj=', DirObj); WriteLn(F, 'Compiler=', CompilerPath);
  WriteLn(F, 'Params=', RunParams);
  WriteLn(F, 'Primary=', PrimaryFile);
  WriteLn(F, 'GrepArgs=', GrepArgs);
  For K := 0 To NTool - 1 Do
    WriteLn(F, 'Tool=', ToolTitle[K], '|', ToolPath[K], '|', ToolArgs[K], '|', ToolKey[K]);
  WriteLn(F, 'SaveEditor=', BStr(PrefSaveEditor)); WriteLn(F, 'SaveEnv=', BStr(PrefSaveEnv));
  WriteLn(F, 'SaveDesk=', BStr(PrefSaveDesk)); WriteLn(F, 'DeskFile=', PrefDeskFile);
  WriteLn(F, 'About=', BStr(PrefAbout));
  WriteLn(F, 'Insert=', BStr(OptInsert)); WriteLn(F, 'AutoIndent=', BStr(OptAutoIndent));
  WriteLn(F, 'UseTabs=', BStr(OptUseTabs)); WriteLn(F, 'OptimalFill=', BStr(OptOptimalFill));
  WriteLn(F, 'BackUnindent=', BStr(OptBackUnindent)); WriteLn(F, 'Persistent=', BStr(OptPersistent));
  WriteLn(F, 'GroupUndo=', BStr(OptGroupUndo)); WriteLn(F, 'Backup=', BStr(OptBackup));
  WriteLn(F, 'Syntax=', BStr(OptSyntax)); WriteLn(F, 'TabSize=', OptTabSize);
  WriteLn(F, 'HiExt=', OptHiExt);
  WriteLn(F, 'CtrlRight=', MouseCtrlRight); WriteLn(F, 'DblSpeed=', DblSpeed);
  WriteLn(F, 'MouseReverse=', BStr(MouseReverse));
  WriteLn(F, 'PrnDest=', PrnDest); WriteLn(F, 'PrnFile=', PrnFile);
  WriteLn(F, 'BrowserFilter=', BrFilter); WriteLn(F, 'BrowserView=', BrView);
  WriteLn(F, 'BrowserSub=', BrSub); WriteLn(F, 'BrowserPane=', BrPane);
  WriteLn(F, 'BrowserPrefs=', BrPrefs);
  S := '';
  For K := 0 To NCol - 1 Do S := S + HexStr(Pal[K], 2) + ' ';
  WriteLn(F, 'Colors=', S);
  For K := 0 To NRecent - 1 Do WriteLn(F, 'Recent=', Recent[K], '|', RecentL[K]);
  For K := 0 To NFindHist - 1 Do WriteLn(F, 'Find=', FindHist[K]);
  {$I-} Close(F); {$I+}
  SaveConfig := IOResult = 0;
End;

{ BP.TP de Borland Pascal 7 (fichier binaire "Turbo Pascal Configuration
  File", demande 255) : un projet ecrit pour Borland Pascal (MonsterBook)
  garde ses symboles conditionnels dans son BP.TP. On n'en lit que les
  symboles du mode reel : dans l'enregistrement des options du compilateur
  (identifiant 2AFAh), apres les repertoires, la premiere chaine Pascal
  faite de seuls identificateurs separes par des espaces (les symboles du
  mode protege et de Windows viennent ensuite). Rend '' si le fichier
  n'est pas un BP.TP de Borland ou n'a pas de symboles ; les symboles sont
  rendus separes par ";" (forme d'OS2PC) }
Function BorlandTPDefines(N : String) : String;
Var F : File; Buf : Array[0..16383] Of Byte; Got, P, Q, L, K : LongInt; S, R : String; Ok, Sep : Boolean;
Begin
  BorlandTPDefines := '';
  Assign(F, N);
  {$I-} Reset(F, 1); {$I+}
  If IOResult <> 0 Then Exit;
  Got := 0;
  {$I-} BlockRead(F, Buf, SizeOf(Buf), Got); {$I+}
  If IOResult <> 0 Then Got := 0;
  Close(F);
  If Got < 64 Then Exit;
  S := '';
  For K := 0 To 30 Do S := S + Chr(Buf[K]);
  If S <> 'Turbo Pascal Configuration File' Then Exit;
  { enregistrement des options du compilateur }
  P := 32;
  While (P < Got - 1) And Not ((Buf[P] = $FA) And (Buf[P + 1] = $2A)) Do Inc(P);
  If P >= Got - 1 Then Exit;
  Inc(P, 2);
  While P < Got Do
  Begin
    L := Buf[P];
    If (L > 0) And (P + L < Got) And (Chr(Buf[P + 1]) In ['A'..'Z', 'a'..'z', '_']) Then
    Begin
      Ok := True;
      For Q := P + 1 To P + L Do
        If Not (Chr(Buf[Q]) In ['A'..'Z', 'a'..'z', '0'..'9', '_', ' ', ';']) Then Ok := False;
      { la chaine est suivie d'un octet nul (reste de la String[n]) }
      If Ok And (P + L + 1 < Got) And (Buf[P + L + 1] <> 0) Then Ok := False;
      If Ok Then
      Begin
        R := ''; Sep := False;
        For Q := P + 1 To P + L Do
          If Chr(Buf[Q]) In [' ', ';'] Then Sep := True
          Else
          Begin
            If Sep And (R <> '') Then R := R + ';';
            Sep := False;
            R := R + Chr(Buf[Q]);
          End;
        BorlandTPDefines := R;
        Exit;
      End;
    End;
    Inc(P);
  End;
End;

Function LoadConfig(N : String) : Boolean;
Var F : Text; S, Key, V, P : String; K, I : LongInt;

  Function B : Boolean;
  Begin
    B := V = '1';
  End;

  Function NextPart : String;
  Var Q : LongInt;
  Begin
    Q := Pos('|', V);
    If Q = 0 Then
    Begin
      NextPart := V; V := '';
    End
    Else
    Begin
      NextPart := Copy(V, 1, Q - 1);
      Delete(V, 1, Q);
    End;
  End;

Begin
  LoadConfig := False;
  { BP.TP binaire de Borland Pascal 7 : ses symboles conditionnels }
  S := BorlandTPDefines(N);
  If S <> '' Then
  Begin
    CondDefs := S;
    LoadConfig := True;
    Exit;
  End;
  Assign(F, N);
  {$I-} Reset(F); {$I+}
  If IOResult <> 0 Then Exit;
  NTool := 0; NRecent := 0; NFindHist := 0;
  While Not EOF(F) Do
  Begin
    ReadLn(F, S);
    If (S = '') Or (S[1] = ';') Then Continue;
    K := Pos('=', S);
    If K = 0 Then Continue;
    Key := UpStr(Copy(S, 1, K - 1));
    V := Copy(S, K + 1, 255);
    If Key = 'SWR' Then SwR := B Else If Key = 'SWI' Then SwI := B Else If Key = 'SWQ' Then SwQ := B
    Else If Key = 'SWB' Then SwB := B Else If Key = 'SWX' Then SwX := B Else If Key = 'SWA' Then SwA := B
    Else If Key = 'SWN' Then SwN := B Else If Key = 'SWG' Then SwG := B Else If Key = 'SWS' Then SwS := B
    Else If Key = 'SWV' Then SwV := B Else If Key = 'SWT' Then SwT := B Else If Key = 'SWP' Then SwP := B
    Else If Key = 'SWE' Then SwE := B Else If Key = 'SWL' Then SwL := B Else If Key = 'SWD' Then SwD := B
    Else If Key = 'TPVER' Then TPVer := StrVal(V, 0) Mod 5
    Else If Key = 'TARGET' Then TargetKind := StrVal(V, 0) Mod 11
    Else If Key = 'BROWSERFILTER' Then BrFilter := StrVal(V, BrFilter) And 63
    Else If Key = 'BROWSERVIEW' Then BrView := StrVal(V, BrView) And 3
    Else If Key = 'BROWSERSUB' Then BrSub := StrVal(V, BrSub) Mod 2
    Else If Key = 'BROWSERPANE' Then BrPane := StrVal(V, BrPane) Mod 2
    Else If Key = 'BROWSERPREFS' Then BrPrefs := StrVal(V, BrPrefs) And 3
    Else If Key = 'DEFINES' Then CondDefs := V
    Else If Key = 'DEBUGINFO' Then OptDebugInfo := B
    Else If Key = 'STACK' Then StackSize := StrVal(V, StackSize)
    Else If Key = 'HEAPMIN' Then HeapMin := StrVal(V, HeapMin)
    Else If Key = 'HEAPMAX' Then HeapMax := StrVal(V, HeapMax)
    Else If Key = 'MAP' Then MapKind := StrVal(V, 0) Mod 4
    Else If Key = 'DBGSWAP' Then DbgSwap := StrVal(V, 1) Mod 3
    Else If Key = 'DESTMEMORY' Then DestMemory := B
    Else If Key = 'DIREXE' Then DirExe := V Else If Key = 'DIRINC' Then DirInc := V
    Else If Key = 'DIRUNIT' Then DirUnit := V Else If Key = 'DIROBJ' Then DirObj := V
    Else If Key = 'COMPILER' Then Begin If V <> '' Then CompilerPath := V; End
    Else If Key = 'PARAMS' Then RunParams := V
    Else If Key = 'PRIMARY' Then PrimaryFile := V
    Else If Key = 'GREPARGS' Then GrepArgs := V
    Else If Key = 'TOOL' Then
    Begin
      If NTool < MaxTool Then
      Begin
        ToolTitle[NTool] := NextPart; ToolPath[NTool] := NextPart; ToolArgs[NTool] := NextPart;
        ToolKey[NTool] := StrVal(NextPart, 0);
        Inc(NTool);
      End;
    End
    Else If Key = 'SAVEEDITOR' Then PrefSaveEditor := B Else If Key = 'SAVEENV' Then PrefSaveEnv := B
    Else If Key = 'SAVEDESK' Then PrefSaveDesk := B Else If Key = 'DESKFILE' Then PrefDeskFile := StrVal(V, 1) Mod 3
    Else If Key = 'ABOUT' Then PrefAbout := B
    Else If Key = 'INSERT' Then OptInsert := B Else If Key = 'AUTOINDENT' Then OptAutoIndent := B
    Else If Key = 'USETABS' Then OptUseTabs := B Else If Key = 'OPTIMALFILL' Then OptOptimalFill := B
    Else If Key = 'BACKUNINDENT' Then OptBackUnindent := B Else If Key = 'PERSISTENT' Then OptPersistent := B
    Else If Key = 'GROUPUNDO' Then OptGroupUndo := B Else If Key = 'BACKUP' Then OptBackup := B
    Else If Key = 'SYNTAX' Then OptSyntax := B
    Else If Key = 'TABSIZE' Then Begin OptTabSize := StrVal(V, 8); If (OptTabSize < 1) Or (OptTabSize > 16) Then OptTabSize := 8; End
    Else If Key = 'HIEXT' Then OptHiExt := V
    Else If Key = 'CTRLRIGHT' Then MouseCtrlRight := StrVal(V, 1) Mod 6
    Else If Key = 'DBLSPEED' Then DblSpeed := StrVal(V, 500)
    Else If Key = 'MOUSEREVERSE' Then MouseReverse := B
    Else If Key = 'PRNDEST' Then PrnDest := StrVal(V, 0) Mod 2
    Else If Key = 'PRNFILE' Then PrnFile := V
    Else If Key = 'COLORS' Then
    Begin
      V := Trim(V) + ' ';
      For I := 0 To NCol - 1 Do
      Begin
        P := Copy(V, 1, Pos(' ', V) - 1);
        Delete(V, 1, Pos(' ', V));
        If P <> '' Then Pal[I] := StrVal('$' + P, Pal[I]) And 255;
      End;
    End
    Else If Key = 'RECENT' Then
    Begin
      If NRecent < MaxRecent Then
      Begin
        Recent[NRecent] := NextPart; RecentL[NRecent] := StrVal(NextPart, 0);
        Inc(NRecent);
      End;
    End
    Else If Key = 'FIND' Then AddHist(V);
  End;
  Close(F);
  AssignToolKeys;
  LoadConfig := True;
End;

{ ---- bureau BP.DSK ---- }

Function DeskName : String;
Begin
  If PrefDeskFile = 2 Then DeskName := ExeDir + 'BP.DSK' Else DeskName := AddSlash(CurDir) + 'BP.DSK';
End;

Function BrDeskLine(W : LongInt) : String; Forward;

Procedure SaveDesktop;
Var F : Text; K, W, D : LongInt; S : String;
Begin
  If PrefDeskFile = 0 Then Exit;
  Assign(F, DeskName);
  {$I-} Rewrite(F); {$I+}
  If IOResult <> 0 Then Exit;
  WriteLn(F, '; Boreal Pascal - bureau');
  For K := 0 To NZ - 1 Do
  Begin
    W := ZOrd[K];
    If (Wins[W].Kind = wkEdit) And (Wins[W].Doc > 0) And (Docs[Wins[W].Doc].FileName <> '') Then
    Begin
      D := Wins[W].Doc;
      WriteLn(F, 'Win=', Docs[D].FileName, '|', Docs[D].CL, '|', Docs[D].CC, '|', Wins[W].X1, '|', Wins[W].Y1, '|',
              Wins[W].X2, '|', Wins[W].Y2, '|', Ord(Wins[W].Zoomed));
    End
    Else If Wins[W].Kind = wkBrowse Then
    Begin
      S := BrDeskLine(W);
      If S <> '' Then WriteLn(F, 'Browse=', S);
    End;
  End;
  For K := 0 To NBrk - 1 Do WriteLn(F, 'Brk=', BrkFile[K], '|', BrkLine[K], '|', BrkPass[K], '|', BrkCond[K]);
  For K := 0 To NWatch - 1 Do WriteLn(F, 'Watch=', WatchExpr[K]);
  {$I-} Close(F); {$I+}
  If IOResult <> 0 Then ;
End;

Procedure LoadDesktop;
Var F : Text; S, Key, V, N : String; K, D, W, L, C : LongInt; Wd : Array[0..4] Of LongInt; Zm : Boolean;

  Function NextPart : String;
  Var Q : LongInt;
  Begin
    Q := Pos('|', V);
    If Q = 0 Then
    Begin
      NextPart := V; V := '';
    End
    Else
    Begin
      NextPart := Copy(V, 1, Q - 1);
      Delete(V, 1, Q);
    End;
  End;

Begin
  If PrefDeskFile = 0 Then Exit;
  Assign(F, DeskName);
  {$I-} Reset(F); {$I+}
  If IOResult <> 0 Then Exit;
  While Not EOF(F) Do
  Begin
    ReadLn(F, S);
    K := Pos('=', S);
    If (K = 0) Or (S[1] = ';') Then Continue;
    Key := UpStr(Copy(S, 1, K - 1));
    V := Copy(S, K + 1, 255);
    If Key = 'WIN' Then
    Begin
      N := NextPart;
      L := StrVal(NextPart, 0); C := StrVal(NextPart, 0);
      For K := 0 To 3 Do Wd[K] := StrVal(NextPart, -1);
      Zm := NextPart = '1';
      If FileExists(N) Then
      Begin
        D := OpenFile(N, 0);
        If D > 0 Then
        Begin
          W := WinOfDoc(D);
          Docs[D].CL := MinI(L, DN(D) - 1); Docs[D].CC := C;
          If (W >= 0) And (Wd[0] >= 0) And (Wd[2] > Wd[0] + 10) And (Wd[3] > Wd[1] + 3) And (Wd[2] < ScrW) And
             (Wd[3] <= DeskBot) And (Wd[1] >= DeskTop) Then
          Begin
            Wins[W].X1 := Wd[0]; Wins[W].Y1 := Wd[1]; Wins[W].X2 := Wd[2]; Wins[W].Y2 := Wd[3];
            If Zm Then ZoomWin(W);
          End;
          If W >= 0 Then CenterCursor(W);
        End;
      End;
    End
    Else If Key = 'BRK' Then
    Begin
      If NBrk < MaxBrk Then
      Begin
        BrkFile[NBrk] := NextPart; BrkLine[NBrk] := StrVal(NextPart, 1);
        BrkPass[NBrk] := StrVal(NextPart, 0); BrkCond[NBrk] := NextPart;
        Inc(NBrk);
      End;
    End
    Else If Key = 'WATCH' Then
    Begin
      If NWatch < MaxWatch Then
      Begin
        WatchExpr[NWatch] := V;
        Inc(NWatch);
      End;
    End
    Else If Key = 'BROWSE' Then TxAdd(DeskBrowse, V);
  End;
  Close(F);
End;

Procedure CfgOpenDlg;
Var N : String;
Begin
  N := '*.TP';
  If FileDialog('Ouvrir la configuration', N, 0, 'OPT_CONFIG') = cmCancel Then Exit;
  If LoadConfig(N) Then
  Begin
    CfgFile := FullPath(N);
    StatusInfo := Acc('Configuration lue : ') + CfgFile;
    Invalidate;
  End
  Else ErrorBox(Acc('Impossible de lire ') + N);
End;

Procedure CfgSaveAsDlg;
Var N : String;
Begin
  N := CfgFile;
  If N = '' Then N := 'BP.TP';
  If FileDialog('Enregistrer la configuration sous', N, 1, 'OPT_CONFIG') <> cmOK Then Exit;
  If ExtOf(N) = '.PAS' Then N := ChangeExt(N, '.TP');
  If SaveConfig(N) Then
  Begin
    CfgFile := FullPath(N);
    StatusInfo := Acc('Configuration enregistr^ee : ') + CfgFile;
  End;
End;

{ ==================================================================== }
{ Partie 17b - Telecharger des projets (menu Fichier, demande 239)     }
{ ==================================================================== }
{ Fichier, Telecharger des projets... : une boite qui liste des projets
  externes (depots de sources) a copier sur le disque, pour les ouvrir
  et les compiler dans Boreal Pascal.

  Projets :
  - MonsterBook (depot GitHub gladir/MonsterBook de l'auteur, environ
    2 300 fichiers, 63 Mo) est predefini : il va dans C:\SOURCE\CHANTAL\
    (le nom de code du MonsterBook) ; il ne se modifie pas et ne se
    supprime pas ;
  - Corail (depot GitHub gladir/corail de l'auteur, environ 1 500
    fichiers, 59 Mo : commandes et prototypes d'applications en Pascal)
    est aussi predefini (demande 239B) : il va dans C:\SOURCE\CORAIL\ ;
    il ne se modifie pas et ne se supprime pas non plus. Les PjFixed
    premiers projets de la liste sont les projets predefinis ;
  - Ajouter... : nom, adresse du depot, branche (vide : la branche par
    defaut). Un projet ajoute va dans C:\SOURCE\<nom du projet>\ (C: :
    unite du systeme, QSV_BOOT_DRIVE). Le nom devient un nom de
    repertoire valable sur tous les systemes de fichiers d'OS2-Zero :
    lettres, chiffres, - _ et . sont gardes, les accents sont retires,
    les autres caracteres (espaces, \ / : * ? " < > | ...) deviennent
    _, 32 caracteres au plus, pas de point ni de _ au debut ou a la fin,
    noms de peripheriques (CON, PRN, AUX, NUL, COM1, LPT1, CLOCK$...)
    suivis de _. Si le systeme de fichiers refuse le nom (FAT sans noms
    longs), les 8 premiers caracteres sont pris (et le nom garde pour la
    suite). Deux projets n'ont jamais le meme repertoire (CHANTAL est
    reserve au MonsterBook, CORAIL a Corail) ;
  - la liste est gardee dans BPPROJET.LST, a cote de BP.EXE (comme
    BP.TP), en sections : [nom] puis Adresse=, Branche=, Repertoire=,
    Etat= (0 jamais, 1 complet, 2 incomplet), Empreinte= (commit),
    Date=, Taille= (octets recus), Fichiers=. MonsterBook et Corail y
    gardent leur etat ; leur adresse et leur repertoire viennent du
    programme.

  Telechargement :
  - depot GitHub (https://github.com/proprietaire/depot[.git]) : archive
    zip de la branche (github.com/.../archive/refs/heads/BRANCHE.zip, ou
    HEAD.zip pour la branche par defaut), redirigee par GitHub vers
    codeload.github.com (redirections 301, 302, 303, 307, 308 suivies) ;
    une adresse http(s) qui finit par .zip est prise telle quelle ;
  - l'archive est decompressee au fil de l'eau, sans etre ecrite sur le
    disque : le corps HTTP (Content-Length, morceaux "chunked" ou
    jusqu'a la fermeture) passe dans un automate qui lit chaque en-tete
    local (PK 3 4), garde les donnees de l'entree en memoire, les
    decompresse (deflate ecrit ici : blocs stockes, Huffman fixe ou
    dynamique, codes canoniques avec une table rapide de 10 bits), les
    verifie (CRC-32) et ecrit le fichier ; le repertoire central (PK 1 2)
    n'est pas necessaire, seul le commentaire de la fin (PK 5 6 :
    empreinte du commit chez GitHub) est garde. Le premier repertoire
    de l'archive (DEPOT-BRANCHE/) est retire des chemins ; un chemin
    absolu, une unite ou un element ".." sont refuses : rien n'est ecrit
    hors du repertoire du projet. Entrees refusees : chiffrees, ZIP64,
    avec descripteur de donnees, methode autre que 0 et 8 ;
  - reseau : TCPIP32.DLL et TLS32.DLL sont chargees seulement a ce
    moment (DosLoadModule, DosQueryProcAddr) : BP.EXE demarre aussi sans
    le composant Reseau. https par TLS32 (comme GETSRC et GIT ; la
    chaine de certificats n'est pas verifiee). Proxy : HTTPS_PROXY, sinon
    HTTP_PROXY (hote:port ou http://hote:port/ ; tunnel CONNECT) ;
  - toute autre adresse (git://, serveur Git qui n'est pas GitHub) :
    GIT.EXE clone (pull si le repertoire est deja un depot Git), dans
    cette session, sur l'ecran utilisateur, comme Executer ;
  - boite de progression : etape, octets recus, vitesse, fichiers ecrits,
    fichier en cours et pourcentage (taille du dernier telechargement du
    projet comme estimation : codeload n'envoie pas la taille) ; Echap
    interrompt (apres confirmation) ; les fichiers deja ecrits restent et
    l'etat devient "incomplet" ;
  - repertoire deja rempli : Boreal Pascal propose de le mettre a jour
    (les fichiers de l'archive remplacent ceux du repertoire, les autres
    fichiers sont gardes) ; Non n'ecrit rien. }

Const
  MaxProj = 24;
  PjListName = 'BPPROJET.LST';
  PjMbUrl = 'https://github.com/gladir/MonsterBook';
  PjCoUrl = 'https://github.com/gladir/corail';
  PjFixed = 2;   { projets predefinis : 0 MonsterBook, 1 Corail }

Type
  TDlBytes = Array[0..$7FFFFFF] Of Byte;
  PDlBytes = ^TDlBytes;
  TDlHuff = Record
    Cnt : Array[0..15] Of LongInt;
    Sym : Array[0..319] Of LongInt;
    Fast : Array[0..1023] Of LongInt;   { 10 bits suivants -> symbole * 16 + longueur }
  End;

Var
  PjName : Array[0..MaxProj - 1] Of String[32];
  PjUrl : Array[0..MaxProj - 1] Of String[120];
  PjBranch : Array[0..MaxProj - 1] Of String[40];
  PjDir : Array[0..MaxProj - 1] Of String[32];
  PjState : Array[0..MaxProj - 1] Of LongInt;   { 0 jamais, 1 complet, 2 incomplet }
  PjSha : Array[0..MaxProj - 1] Of String[40];
  PjDate : Array[0..MaxProj - 1] Of String[16];
  PjSize, PjFiles : Array[0..MaxProj - 1] Of LongInt;
  NProj : LongInt;

  { reseau (TCPIP32 et TLS32 chargees a la demande) }
  DlNetOk : Boolean;
  DlFInit, DlFSocket, DlFConnect, DlFSend, DlFRecv, DlFClose, DlFErrno, DlFHost : LongInt;
  DlFTOpen, DlFTSend, DlFTRecv, DlFTClose, DlFTError : LongInt;
  DlSockReady : Boolean;
  DlSock, DlConn, DlTls : LongInt;
  DlBuf : Array[0..16383] Of Byte;
  DlPos, DlLen : LongInt;
  DlSBuf : Array[0..1023] Of Byte;
  DlScheme, DlHost, DlPath, DlErr, DlProxyHost : String;
  DlPort, DlProxyPort : LongInt;

  { progression }
  DlAbort, DlFail, DlShow : Boolean;
  DlProject, DlFrom, DlDest, DlPhase, DlCur : String;
  DlRecv, DlTotal, DlEstim, DlFiles, DlOutBytes, DlSkip, DlT0, DlLastDraw : LongInt;
  DlFirstSkip, DlLastDir : String;
  DlConsec : LongInt;          { fichiers refuses de suite }

  { archive zip lue au fil de l'eau }
  ZsState, ZsHdrN, ZsNeed, ZsNameLen, ZsExtraLen, ZsMethod, ZsFlags, ZsCrc : LongInt;
  ZsCSize, ZsUSize, ZsInN, ZsIn, ZsInCap, ZsOut, ZsOutCap, ZsTailN : LongInt;
  ZsHdr : Array[0..29] Of Byte;
  ZsTail : Array[0..1023] Of Byte;
  ZsName, ZsPrefix, ZsSha : String;
  ZsFirst : Boolean;

  { decompression (deflate) }
  FlIn, FlOut : PDlBytes;
  FlInN, FlPos, FlBit, FlBitN, FlPad, FlOutN, FlOutCap : LongInt;
  FlErr, FlFixOk : Boolean;
  FlFixL, FlFixD, FlLit, FlDst, FlCl : TDlHuff;
  DlCrcTab : Array[0..255] Of LongInt;
  DlCrcOk : Boolean;

Const
  FlLenBase : Array[0..28] Of LongInt = (3, 4, 5, 6, 7, 8, 9, 10, 11, 13, 15, 17,
    19, 23, 27, 31, 35, 43, 51, 59, 67, 83, 99, 115, 131, 163, 195, 227, 258);
  FlLenExtra : Array[0..28] Of LongInt = (0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1,
    2, 2, 2, 2, 3, 3, 3, 3, 4, 4, 4, 4, 5, 5, 5, 5, 0);
  FlDistBase : Array[0..29] Of LongInt = (1, 2, 3, 4, 5, 7, 9, 13, 17, 25, 33,
    49, 65, 97, 129, 193, 257, 385, 513, 769, 1025, 1537, 2049, 3073, 4097,
    6145, 8193, 12289, 16385, 24577);
  FlDistExtra : Array[0..29] Of LongInt = (0, 0, 0, 0, 1, 1, 2, 2, 3, 3, 4, 4,
    5, 5, 6, 6, 7, 7, 8, 8, 9, 9, 10, 10, 11, 11, 12, 12, 13, 13);
  FlClOrder : Array[0..18] Of LongInt = (16, 17, 18, 0, 8, 7, 9, 6, 10, 5, 11,
    4, 12, 3, 13, 2, 14, 1, 15);

Function DosLoadModule(PObj, CbObj, PName, PHmod : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryProcAddr(H, Ord, PName, PPfn : LongInt) : LongInt; External 'DOSCALLS';
Function DosAllocMem(PPb, Cb, Flag : LongInt) : LongInt; External 'DOSCALLS';
Function DosFreeMem(Pb : LongInt) : LongInt; External 'DOSCALLS';
Function DosOpen(PName, PHf, PAction, Cb, Attr, Flags, Mode, PEa : LongInt) : LongInt; External 'DOSCALLS';
Function DosWrite(H, Buf, Cb, PActual : LongInt) : LongInt; External 'DOSCALLS';
Function DosClose(H : LongInt) : LongInt; External 'DOSCALLS';
Function DosCreateDir(PName, PEa : LongInt) : LongInt; External 'DOSCALLS';

{ ---- projets : noms, repertoires, liste BPPROJET.LST ---- }

{ unite du systeme (QSV_BOOT_DRIVE, 3 = C:) }
Function PjDrive : String;
Var V : LongInt;
Begin
  V := 3;
  If DosQuerySysInfo(5, 5, LongInt(@V), 4) <> 0 Then V := 3;
  If (V < 3) Or (V > 26) Then V := 3;
  PjDrive := Chr(64 + V) + ':';
End;

Function PjRoot : String;
Begin
  PjRoot := PjDrive + '\SOURCE\';
End;

Function PjDest(I : LongInt) : String;
Begin
  PjDest := PjRoot + PjDir[I] + '\';
End;

{ nom de projet -> nom de repertoire valable (voir l'en-tete de la partie) }
Function PjDirName(N : String) : String;
Var K : LongInt; R, U : String; C : Char;
Begin
  N := Plain(Trim(N));
  R := '';
  For K := 1 To Length(N) Do
  Begin
    C := N[K];
    If C In ['A'..'Z', 'a'..'z', '0'..'9', '-', '_', '.'] Then R := R + C
    Else If (R <> '') And (R[Length(R)] <> '_') Then R := R + '_';
  End;
  While (R <> '') And (R[1] In ['.', '_']) Do Delete(R, 1, 1);
  If Length(R) > 32 Then R := Copy(R, 1, 32);
  While (R <> '') And (R[Length(R)] In ['.', '_']) Do Delete(R, Length(R), 1);
  If R = '' Then R := 'PROJET';
  U := UpStr(R);
  K := Pos('.', U);
  If K > 0 Then U := Copy(U, 1, K - 1);
  If (U = 'CON') Or (U = 'PRN') Or (U = 'AUX') Or (U = 'NUL') Or (U = 'CLOCK$') Or (U = 'KBD$') Or
     (U = 'SCREEN$') Or (U = 'MOUSE$') Or
     ((Length(U) = 4) And ((Copy(U, 1, 3) = 'COM') Or (Copy(U, 1, 3) = 'LPT')) And (U[4] In ['0'..'9'])) Then
    R := R + '_';
  PjDirName := R;
End;

{ nom court (FAT sans noms longs) : 8 caracteres, sans point }
Function PjShortName(N : String) : String;
Var K : LongInt; R : String;
Begin
  R := '';
  For K := 1 To Length(N) Do
    If (N[K] <> '.') And (Length(R) < 8) Then R := R + UpCase(N[K]);
  If R = '' Then R := 'PROJET';
  PjShortName := R;
End;

Function PjFind(N : String) : LongInt;
Var K : LongInt;
Begin
  PjFind := -1;
  For K := 0 To NProj - 1 Do
    If UpStr(PjName[K]) = UpStr(Trim(N)) Then
    Begin
      PjFind := K;
      Exit;
    End;
End;

{ repertoire deja pris par un autre projet que Skip }
Function PjDirUsed(D : String; Skip : LongInt) : Boolean;
Var K : LongInt;
Begin
  PjDirUsed := False;
  For K := 0 To NProj - 1 Do
    If (K <> Skip) And (UpStr(PjDir[K]) = UpStr(D)) Then PjDirUsed := True;
  If (Skip <> 0) And (UpStr(D) = 'CHANTAL') Then PjDirUsed := True;
  If (Skip <> 1) And (UpStr(D) = 'CORAIL') Then PjDirUsed := True;
End;

Procedure PjClearState(I : LongInt);
Begin
  PjState[I] := 0; PjSha[I] := ''; PjDate[I] := ''; PjSize[I] := 0; PjFiles[I] := 0;
End;

Procedure PjSetMonsterBook;
Begin
  PjName[0] := 'MonsterBook';
  PjUrl[0] := PjMbUrl;
  PjBranch[0] := '';
  PjDir[0] := 'CHANTAL';
  PjName[1] := 'Corail';
  PjUrl[1] := PjCoUrl;
  PjBranch[1] := '';
  PjDir[1] := 'CORAIL';
End;

Function PjListFile : String;
Begin
  PjListFile := ExeDir + PjListName;
End;

Procedure PjLoad;
Var F : Text; S, Key, V : String; K, Cur : LongInt;
Begin
  NProj := PjFixed;
  PjSetMonsterBook;
  PjClearState(0);
  PjClearState(1);
  Assign(F, PjListFile);
  {$I-} Reset(F); {$I+}
  If IOResult <> 0 Then Exit;
  Cur := -1;
  While Not EOF(F) Do
  Begin
    ReadLn(F, S);
    S := Trim(S);
    If (S = '') Or (S[1] = ';') Then Continue;
    If (S[1] = '[') And (S[Length(S)] = ']') Then
    Begin
      V := Trim(Copy(S, 2, Length(S) - 2));
      Cur := PjFind(V);
      If (Cur < 0) And (V <> '') And (NProj < MaxProj) Then
      Begin
        Cur := NProj;
        Inc(NProj);
        PjName[Cur] := V; PjUrl[Cur] := ''; PjBranch[Cur] := ''; PjDir[Cur] := '';
        PjClearState(Cur);
      End;
      Continue;
    End;
    K := Pos('=', S);
    If (K = 0) Or (Cur < 0) Then Continue;
    Key := UpStr(Trim(Copy(S, 1, K - 1)));
    V := Trim(Copy(S, K + 1, 255));
    If Key = 'ADRESSE' Then PjUrl[Cur] := V
    Else If Key = 'BRANCHE' Then PjBranch[Cur] := V
    Else If Key = 'REPERTOIRE' Then PjDir[Cur] := V
    Else If Key = 'ETAT' Then PjState[Cur] := StrVal(V, 0)
    Else If Key = 'EMPREINTE' Then PjSha[Cur] := V
    Else If Key = 'DATE' Then PjDate[Cur] := V
    Else If Key = 'TAILLE' Then PjSize[Cur] := StrVal(V, 0)
    Else If Key = 'FICHIERS' Then PjFiles[Cur] := StrVal(V, 0);
  End;
  Close(F);
  { MonsterBook et Corail : adresse et repertoire fixes ; projets sans
    adresse retires ; repertoire recalcule s'il manque ou s'il est deja
    pris }
  PjSetMonsterBook;
  K := PjFixed;
  While K < NProj Do
  Begin
    If PjUrl[K] = '' Then
    Begin
      For Cur := K To NProj - 2 Do
      Begin
        PjName[Cur] := PjName[Cur + 1]; PjUrl[Cur] := PjUrl[Cur + 1]; PjBranch[Cur] := PjBranch[Cur + 1];
        PjDir[Cur] := PjDir[Cur + 1]; PjState[Cur] := PjState[Cur + 1]; PjSha[Cur] := PjSha[Cur + 1];
        PjDate[Cur] := PjDate[Cur + 1]; PjSize[Cur] := PjSize[Cur + 1]; PjFiles[Cur] := PjFiles[Cur + 1];
      End;
      Dec(NProj);
      Continue;
    End;
    If (PjDir[K] = '') Or (PjDirName(PjDir[K]) <> PjDir[K]) Or PjDirUsed(PjDir[K], K) Then
      PjDir[K] := PjDirName(PjName[K]);
    Inc(K);
  End;
End;

Function PjSave : Boolean;
Var F : Text; K : LongInt;
Begin
  PjSave := False;
  Assign(F, PjListFile);
  {$I-} Rewrite(F); {$I+}
  If IOResult <> 0 Then Exit;
  WriteLn(F, '; Boreal Pascal : projets a telecharger (Fichier, Telecharger des projets)');
  WriteLn(F, '; Etat : 0 jamais telecharge, 1 complet, 2 incomplet');
  For K := 0 To NProj - 1 Do
  Begin
    WriteLn(F, '');
    WriteLn(F, '[' + PjName[K] + ']');
    WriteLn(F, 'Adresse=' + PjUrl[K]);
    WriteLn(F, 'Branche=' + PjBranch[K]);
    WriteLn(F, 'Repertoire=' + PjDir[K]);
    WriteLn(F, 'Etat=' + IStr(PjState[K]));
    WriteLn(F, 'Empreinte=' + PjSha[K]);
    WriteLn(F, 'Date=' + PjDate[K]);
    WriteLn(F, 'Taille=' + IStr(PjSize[K]));
    WriteLn(F, 'Fichiers=' + IStr(PjFiles[K]));
  End;
  {$I-} Close(F); {$I+}
  PjSave := IOResult = 0;
End;

{ repertoire qui contient au moins un fichier ou un sous-repertoire }
Function DirNotEmpty(D : String) : Boolean;
Var SR : SearchRec;
Begin
  DirNotEmpty := False;
  FindFirst(AddSlash(D) + '*.*', AnyFile, SR);
  While DosError = 0 Do
  Begin
    If (SR.Name <> '.') And (SR.Name <> '..') Then DirNotEmpty := True;
    FindNext(SR);
  End;
End;

Function Dig2(V : LongInt) : String;
Begin
  If V < 10 Then Dig2 := '0' + IStr(V) Else Dig2 := IStr(V);
End;

Function PjNow : String;
Var Y, M, D, Dw, H, Mi, S, C : Word;
Begin
  GetDate(Y, M, D, Dw);
  GetTime(H, Mi, S, C);
  PjNow := IStr(Y) + '-' + Dig2(M) + '-' + Dig2(D) + ' ' + Dig2(H) + ':' + Dig2(Mi);
End;

{ 1 234 567 }
Function NumSp(V : LongInt) : String;
Var S, R : String; K : LongInt;
Begin
  S := IStr(V); R := '';
  For K := 1 To Length(S) Do
  Begin
    R := R + S[K];
    If ((Length(S) - K) Mod 3 = 0) And (K < Length(S)) Then R := R + ' ';
  End;
  NumSp := R;
End;

{ 12,3 Mo, 456 Ko, 78 octets }
Function SizeTxt(V : LongInt) : String;
Begin
  If V >= 1048576 Then SizeTxt := IStr(V Div 1048576) + ',' + IStr((V Mod 1048576) * 10 Div 1048576) + ' Mo'
  Else If V >= 1024 Then SizeTxt := IStr(V Div 1024) + ' Ko'
  Else SizeTxt := IStr(V) + ' octets';
End;

Function PjStateText(I : LongInt) : String;
Begin
  Case PjState[I] Of
    1 : PjStateText := Acc('T^el^echarg^e');
    2 : PjStateText := 'Incomplet';
  Else
    If DirExists(PjRoot + PjDir[I]) And DirNotEmpty(PjRoot + PjDir[I]) Then PjStateText := Acc('Pr^esent')
    Else PjStateText := Acc('Non t^el^echarg^e');
  End;
End;

{ ---- adresses ---- }

{ https://github.com/proprietaire/depot[.git][/...] : vrai, et le depot }
Function GitHubRepo(Url : String; Var Owner, Repo : String) : Boolean;
Var S : String; K : LongInt;
Begin
  GitHubRepo := False;
  Owner := ''; Repo := '';
  S := Trim(Url);
  If UpStr(Copy(S, 1, 8)) = 'HTTPS://' Then Delete(S, 1, 8)
  Else If UpStr(Copy(S, 1, 7)) = 'HTTP://' Then Delete(S, 1, 7)
  Else Exit;
  If UpStr(Copy(S, 1, 4)) = 'WWW.' Then Delete(S, 1, 4);
  If UpStr(Copy(S, 1, 11)) <> 'GITHUB.COM/' Then Exit;
  Delete(S, 1, 11);
  K := Pos('/', S);
  If K < 2 Then Exit;
  Owner := Copy(S, 1, K - 1);
  Delete(S, 1, K);
  K := Pos('/', S);
  If K > 0 Then S := Copy(S, 1, K - 1);
  If UpStr(Copy(S, Length(S) - 3, 4)) = '.GIT' Then Delete(S, Length(S) - 3, 4);
  Repo := S;
  GitHubRepo := (Owner <> '') And (Repo <> '');
End;

{ adresse de l'archive zip a telecharger ('' : pas une archive -> GIT.EXE) }
Function PjZipUrl(I : LongInt) : String;
Var O, R, U : String;
Begin
  PjZipUrl := '';
  U := Trim(PjUrl[I]);
  If GitHubRepo(U, O, R) Then
  Begin
    If PjBranch[I] = '' Then PjZipUrl := 'https://github.com/' + O + '/' + R + '/archive/HEAD.zip'
    Else PjZipUrl := 'https://github.com/' + O + '/' + R + '/archive/refs/heads/' + PjBranch[I] + '.zip';
  End
  Else If ((UpStr(Copy(U, 1, 8)) = 'HTTPS://') Or (UpStr(Copy(U, 1, 7)) = 'HTTP://')) And
          (UpStr(Copy(U, Length(U) - 3, 4)) = '.ZIP') Then PjZipUrl := U;
End;

{ ---- appels aux DLL chargees a la demande ---- }

{ appel d'un point d'entree (_System : quatre arguments au plus ; ESP
  remis comme avant, quelle que soit la convention) }
Function DlCall(F, A1, A2, A3, A4 : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := -1;
  If F <> 0 Then
    asm
      push ebx
      mov ebx,esp
      mov eax,A4
      push eax
      mov eax,A3
      push eax
      mov eax,A2
      push eax
      mov eax,A1
      push eax
      mov eax,F
      call eax
      mov esp,ebx
      pop ebx
      mov R,eax
    end;
  DlCall := R;
End;

Function DlProc(H : LongInt; N : String) : LongInt;
Var F : LongInt;
Begin
  F := 0;
  If DosQueryProcAddr(H, 0, Z(N), LongInt(@F)) <> 0 Then F := 0;
  DlProc := F;
End;

{ charge TCPIP32 et TLS32 ; faux (DlErr) si le composant Reseau manque }
Function DlLoadNet : Boolean;
Var H1, H2 : LongInt;
Begin
  DlLoadNet := DlNetOk;
  If DlNetOk Then Exit;
  H1 := 0; H2 := 0;
  If (DosLoadModule(LongInt(@FailBuf), 64, Z('TCPIP32'), LongInt(@H1)) <> 0) Or
     (DosLoadModule(LongInt(@FailBuf), 64, Z('TLS32'), LongInt(@H2)) <> 0) Then
  Begin
    DlErr := Acc('TCPIP32.DLL ou TLS32.DLL est absent : installez le composant R^eseau d''OS2-Zero.');
    Exit;
  End;
  DlFInit := DlProc(H1, 'sock_init'); DlFSocket := DlProc(H1, 'socket');
  DlFConnect := DlProc(H1, 'connect'); DlFSend := DlProc(H1, 'send');
  DlFRecv := DlProc(H1, 'recv'); DlFClose := DlProc(H1, 'soclose');
  DlFErrno := DlProc(H1, 'sock_errno'); DlFHost := DlProc(H1, 'gethostbyname');
  DlFTOpen := DlProc(H2, 'TLSOPEN'); DlFTSend := DlProc(H2, 'TLSSEND');
  DlFTRecv := DlProc(H2, 'TLSRECV'); DlFTClose := DlProc(H2, 'TLSCLOSE');
  DlFTError := DlProc(H2, 'TLSERROR');
  If (DlFInit = 0) Or (DlFSocket = 0) Or (DlFConnect = 0) Or (DlFSend = 0) Or (DlFRecv = 0) Or
     (DlFClose = 0) Or (DlFHost = 0) Or (DlFTOpen = 0) Or (DlFTSend = 0) Or (DlFTRecv = 0) Or
     (DlFTClose = 0) Then
  Begin
    DlErr := Acc('TCPIP32.DLL ou TLS32.DLL ne contient pas les fonctions attendues.');
    Exit;
  End;
  DlNetOk := True;
  DlLoadNet := True;
End;

{ ---- boite de progression ---- }

Procedure DrawDlBox;
Var X, Y, W, H, A, P, Sp, Bar, K, Tot : LongInt; S : String;
Begin
  W := 64; H := 14;
  X := (ScrW - W) Div 2; Y := MaxI(1, (ScrH - H) Div 2 - 1);
  A := Pal[clDlg];
  FillR(X, Y, X + W - 1, Y + H - 1, ' ', A);
  Frame(X, Y, X + W - 1, Y + H - 1, Pal[clDlgFrame], True);
  FrameTitle(X, X + W - 1, Y, Acc('T^el^echargement'), Pal[clDlgFrame]);
  Shadow(X, Y, X + W - 1, Y + H - 1);
  PutS(X + 3, Y + 2, Acc('Projet      : ') + Copy(DlProject, 1, 44), A);
  PutS(X + 3, Y + 3, Acc('Depuis      : ') + Copy(DlFrom, 1, 44), A);
  PutS(X + 3, Y + 4, Acc('Vers        : ') + Copy(DlDest, 1, 44), A);
  PutS(X + 3, Y + 5, Copy(DlPhase, 1, W - 6), (A And $F0) Or $01);
  { barre : taille annoncee, sinon celle du dernier telechargement }
  Tot := DlTotal;
  If Tot <= 0 Then Tot := DlEstim;
  Bar := W - 14;
  FillR(X + 3, Y + 7, X + 3 + Bar - 1, Y + 7, #176, (A And $F0) Or $08);
  If Tot > 0 Then
  Begin
    If DlRecv >= Tot Then P := 100 Else P := (DlRecv Div 1024) * 100 Div MaxI(1, Tot Div 1024);
    K := Bar * P Div 100;
    If K > 0 Then FillR(X + 3, Y + 7, X + 3 + K - 1, Y + 7, #219, (A And $F0) Or $01);
    S := IStr(P) + ' %';
    If DlTotal <= 0 Then S := '~' + S;
    PutS(X + 4 + Bar, Y + 7, PadR(S, 7), A);
  End
  Else If DlRecv > 0 Then
  Begin
    { taille inconnue : un bloc qui avance avec les octets recus }
    K := (DlRecv Div 32768) Mod (Bar - 6);
    FillR(X + 3 + K, Y + 7, X + 3 + K + 5, Y + 7, #219, (A And $F0) Or $01);
  End;
  Sp := 0;
  K := KTicks - DlT0;
  If K > 500 Then Sp := (DlRecv Div 1024) * 1000 Div K;
  S := Acc('Re^cu       : ') + SizeTxt(DlRecv);
  If Sp > 0 Then S := S + '   (' + IStr(Sp) + ' Ko/s)';
  PutS(X + 3, Y + 8, PadR(S, W - 6), A);
  PutS(X + 3, Y + 9, PadR(Acc('Fichiers    : ') + NumSp(DlFiles) + ' (' + SizeTxt(DlOutBytes) + ')', W - 6), A);
  S := DlCur;
  If Length(S) > 44 Then S := '...' + Copy(S, Length(S) - 40, 41);
  PutS(X + 3, Y + 10, PadR('En cours    : ' + S, W - 6), A);
  PutS(X + 3, Y + 12, Acc('^Echap : interrompre'), (A And $F0) Or $08);
End;

{ redessine (au plus 4 fois par seconde, ou tout de suite si Now) et lit
  Echap ; rend vrai si l'utilisateur interrompt }
Procedure DlTick(Now : Boolean);
Var E : TEvent;
Begin
  If Not DlShow Then Exit;
  If Not Now And (KTicks - DlLastDraw < 250) Then Exit;
  DlLastDraw := KTicks;
  While PeekEvent(E) Do
    If (E.What = evKey) And ((E.Key = kbEsc) Or (E.Key = 3)) Then
    Begin
      If MsgBox(Acc('Interrompre le t^el^echargement ? Les fichiers d^ej^a ^ecrits restent sur le disque.'),
                Acc('T^el^echargement'), mbYesNo) = cmYes Then DlAbort := True;
    End;
  PeekScreen;
  DrawDlBox;
  CurOn := False;
  Flush;
End;

Procedure DlSetPhase(S : String);
Begin
  DlPhase := S;
  DlTick(True);
End;

{ ---- ecriture des fichiers ---- }

{ cree D (C:\A\B\C) et ses parents ; rend le code de la derniere creation }
Function DlMakeDirs(D : String) : LongInt;
Var K, R : LongInt;
Begin
  R := 0;
  While (Length(D) > 3) And (D[Length(D)] = '\') Do Delete(D, Length(D), 1);
  DlMakeDirs := 0;
  If D = DlLastDir Then Exit;
  For K := 4 To Length(D) Do
    If D[K] = '\' Then
      If Not DirExists(Copy(D, 1, K - 1)) Then R := DosCreateDir(Z(Copy(D, 1, K - 1)), 0);
  If Not DirExists(D) Then R := DosCreateDir(Z(D), 0);
  If DirExists(D) Then R := 0 Else If R = 0 Then R := 3;
  If R = 0 Then DlLastDir := D;
  DlMakeDirs := R;
End;

{ fichier refuse ; 50 de suite : arret (disque plein, volume en lecture
  seule, disque virtuel du CD en direct limite a 128 fichiers...) }
Procedure DlSkipped(N, Why : String);
Begin
  Inc(DlSkip);
  If DlFirstSkip = '' Then DlFirstSkip := N + ' (' + Why + ')';
  Inc(DlConsec);
  If (DlConsec >= 50) And Not DlFail Then
  Begin
    DlErr := Acc('50 fichiers de suite n''ont pas pu ^etre ^ecrits (dernier : ') + Copy(N, 1, 40) + ', ' + Why +
             Acc(') : disque plein, volume en lecture seule ou disque virtuel du CD (128 fichiers) ?');
    DlFail := True;
  End;
End;

{ nom de l'archive (UTF-8, /) -> chemin local sous DlDest ; '' si refuse }
Function ZsLocal(N : String) : String;
Var K, C, C2 : LongInt; R, Part : String; Ok : Boolean;
Begin
  ZsLocal := '';
  If (ZsPrefix <> '') And (Copy(N, 1, Length(ZsPrefix)) = ZsPrefix) Then Delete(N, 1, Length(ZsPrefix));
  If N = '' Then Exit;
  If (N[1] = '/') Or (N[1] = '\') Or (Pos(':', N) > 0) Then Exit;
  R := ''; Part := '';
  Ok := True;
  K := 1;
  While K <= Length(N) Do
  Begin
    C := Ord(N[K]);
    If (C = Ord('/')) Or (C = Ord('\')) Then
    Begin
      If (Part = '..') Or (Part = '.') Then Ok := False;
      If Part <> '' Then R := R + Part + '\';
      Part := '';
    End
    Else If (C >= $C0) And (K < Length(N)) Then
    Begin
      C2 := ((C And $1F) Shl 6) Or (Ord(N[K + 1]) And $3F);
      Inc(K);
      While (K < Length(N)) And (Ord(N[K + 1]) >= $80) And (Ord(N[K + 1]) < $C0) Do Inc(K);
      Case C2 Of
        $E9 : Part := Part + Chr(130);
        $E8 : Part := Part + Chr(138);
        $EA : Part := Part + Chr(136);
        $E0 : Part := Part + Chr(133);
        $E7 : Part := Part + Chr(135);
        $F4 : Part := Part + Chr(147);
        $EE : Part := Part + Chr(140);
        $FB : Part := Part + Chr(150);
        $F9 : Part := Part + Chr(151);
        $C9 : Part := Part + Chr(144);
      Else
        Part := Part + '_';
      End;
    End
    Else If (C < 32) Or (C >= $80) Or (Chr(C) In ['*', '?', '"', '<', '>', '|']) Then Part := Part + '_'
    Else Part := Part + Chr(C);
    Inc(K);
  End;
  If (Part = '..') Or (Part = '.') Then Ok := False;
  If Not Ok Then Exit;
  R := R + Part;
  If R = '' Then Exit;
  ZsLocal := DlDest + R;
End;

{ ---- decompression deflate (memoire -> memoire, taille connue) ---- }

Procedure FlBuild(Var H : TDlHuff; Var Lens : Array Of LongInt; N : LongInt);
Var Offs, Next : Array[0..16] Of LongInt; I, L, Code, Rev, K, J : LongInt;
Begin
  For I := 0 To 15 Do H.Cnt[I] := 0;
  For I := 0 To N - 1 Do Inc(H.Cnt[Lens[I] And 15]);
  H.Cnt[0] := 0;
  Offs[1] := 0;
  For I := 1 To 14 Do Offs[I + 1] := Offs[I] + H.Cnt[I];
  For I := 0 To N - 1 Do
    If Lens[I] <> 0 Then
    Begin
      H.Sym[Offs[Lens[I]]] := I;
      Inc(Offs[Lens[I]]);
    End;
  { codes canoniques ; table rapide pour les codes de 10 bits au plus
    (le code est lu bit par bit, poids fort d'abord : il est retourne) }
  For I := 0 To 1023 Do H.Fast[I] := 0;
  Code := 0;
  Next[0] := 0;
  For L := 1 To 15 Do
  Begin
    Code := (Code + H.Cnt[L - 1]) Shl 1;
    Next[L] := Code;
  End;
  For I := 0 To N - 1 Do
  Begin
    L := Lens[I];
    If L = 0 Then Continue;
    Code := Next[L];
    Inc(Next[L]);
    If L <= 10 Then
    Begin
      Rev := 0;
      For K := 0 To L - 1 Do
        If (Code And (1 Shl K)) <> 0 Then Rev := Rev Or (1 Shl (L - 1 - K));
      J := Rev;
      While J < 1024 Do
      Begin
        H.Fast[J] := I * 16 + L;
        J := J + (1 Shl L);
      End;
    End;
  End;
End;

{ au moins N bits (16 au plus) dans FlBit ; zeros apres la fin }
Procedure FlNeed(N : LongInt); Register;
Begin
  While FlBitN < N Do
  Begin
    If FlPos < FlInN Then FlBit := FlBit Or (FlIn^[FlPos] Shl FlBitN)
    Else Inc(FlPad);
    Inc(FlPos);
    FlBitN := FlBitN + 8;
  End;
End;

Function FlBits(N : LongInt) : LongInt; Register;
Begin
  If N = 0 Then
  Begin
    FlBits := 0;
    Exit;
  End;
  FlNeed(N);
  FlBits := FlBit And ((1 Shl N) - 1);
  FlBit := FlBit Shr N;
  FlBitN := FlBitN - N;
End;

Function FlDecode(Var H : TDlHuff) : LongInt;
Var E, L, Code, First, Index, Len, C : LongInt;
Begin
  FlNeed(10);
  E := H.Fast[FlBit And 1023];
  If E <> 0 Then
  Begin
    L := E And 15;
    FlBit := FlBit Shr L;
    FlBitN := FlBitN - L;
    FlDecode := E Shr 4;
    Exit;
  End;
  Code := 0; First := 0; Index := 0;
  For Len := 1 To 15 Do
  Begin
    FlNeed(1);
    Code := Code Or (FlBit And 1);
    FlBit := FlBit Shr 1;
    Dec(FlBitN);
    C := H.Cnt[Len];
    If Code - C < First Then
    Begin
      FlDecode := H.Sym[Index + (Code - First)];
      Exit;
    End;
    Index := Index + C;
    First := (First + C) Shl 1;
    Code := Code Shl 1;
  End;
  FlErr := True;
  FlDecode := -1;
End;

Procedure FlFixed;
Var L : Array[0..287] Of LongInt; I : LongInt;
Begin
  For I := 0 To 143 Do L[I] := 8;
  For I := 144 To 255 Do L[I] := 9;
  For I := 256 To 279 Do L[I] := 7;
  For I := 280 To 287 Do L[I] := 8;
  FlBuild(FlFixL, L, 288);
  For I := 0 To 29 Do L[I] := 5;
  FlBuild(FlFixD, L, 30);
  FlFixOk := True;
End;

Function FlCodes(Var Lit, Dst : TDlHuff) : Boolean;
Var S, Len, D, K : LongInt;
Begin
  FlCodes := False;
  Repeat
    S := FlDecode(Lit);
    If (S < 0) Or (FlPad > 8) Then Exit;
    If S < 256 Then
    Begin
      If FlOutN >= FlOutCap Then Exit;
      FlOut^[FlOutN] := S;
      Inc(FlOutN);
    End
    Else If S > 256 Then
    Begin
      S := S - 257;
      If S > 28 Then Exit;
      Len := FlLenBase[S] + FlBits(FlLenExtra[S]);
      D := FlDecode(Dst);
      If (D < 0) Or (D > 29) Then Exit;
      D := FlDistBase[D] + FlBits(FlDistExtra[D]);
      If (D > FlOutN) Or (FlOutN + Len > FlOutCap) Then Exit;
      For K := 0 To Len - 1 Do FlOut^[FlOutN + K] := FlOut^[FlOutN - D + K];
      FlOutN := FlOutN + Len;
    End;
  Until S = 256;
  FlCodes := Not FlErr;
End;

Function FlDynamic : Boolean;
Var L : Array[0..319] Of LongInt; NL, ND, NC, I, S, Prev, R : LongInt;
Begin
  FlDynamic := False;
  NL := FlBits(5) + 257; ND := FlBits(5) + 1; NC := FlBits(4) + 4;
  If (NL > 286) Or (ND > 30) Then Exit;
  For I := 0 To 18 Do L[I] := 0;
  For I := 0 To NC - 1 Do L[FlClOrder[I]] := FlBits(3);
  FlBuild(FlCl, L, 19);
  I := 0;
  While I < NL + ND Do
  Begin
    S := FlDecode(FlCl);
    If (S < 0) Or (FlPad > 8) Then Exit;
    If S < 16 Then
    Begin
      L[I] := S;
      Inc(I);
    End
    Else
    Begin
      Prev := 0;
      If S = 16 Then
      Begin
        If I = 0 Then Exit;
        Prev := L[I - 1];
        R := 3 + FlBits(2);
      End
      Else If S = 17 Then R := 3 + FlBits(3)
      Else R := 11 + FlBits(7);
      If I + R > NL + ND Then Exit;
      While R > 0 Do
      Begin
        L[I] := Prev;
        Inc(I);
        Dec(R);
      End;
    End;
  End;
  FlBuild(FlLit, L, NL);
  For I := 0 To ND - 1 Do L[I] := L[NL + I];
  FlBuild(FlDst, L, ND);
  FlDynamic := Not FlErr;
End;

{ flux deflate brut (InN octets en InP) -> exactement OutN octets en OutP }
Function DlInflate(InP, InN, OutP, OutN : LongInt) : Boolean;
Var Fin, Typ, Len, NLen, I : LongInt;
Begin
  DlInflate := False;
  FlIn := Pointer(InP); FlInN := InN; FlPos := 0;
  FlBit := 0; FlBitN := 0; FlPad := 0; FlErr := False;
  FlOut := Pointer(OutP); FlOutN := 0; FlOutCap := OutN;
  If Not FlFixOk Then FlFixed;
  Repeat
    Fin := FlBits(1);
    Typ := FlBits(2);
    Case Typ Of
      0 :
        Begin
          { bloc stocke : bits restants de l'octet ignores }
          Dummy := FlBits(FlBitN And 7);
          Len := FlBits(16);
          NLen := FlBits(16);
          If ((Len Xor NLen) And $FFFF) <> $FFFF Then Exit;
          If FlOutN + Len > FlOutCap Then Exit;
          For I := 1 To Len Do
          Begin
            FlOut^[FlOutN] := FlBits(8);
            Inc(FlOutN);
          End;
        End;
      1 : If Not FlCodes(FlFixL, FlFixD) Then Exit;
      2 :
        Begin
          If Not FlDynamic Then Exit;
          If Not FlCodes(FlLit, FlDst) Then Exit;
        End;
    Else
      Exit;
    End;
    If FlErr Or (FlPad > 8) Then Exit;
  Until Fin = 1;
  DlInflate := FlOutN = OutN;
End;

Procedure DlCrcInit;
Var I, J, C : LongInt;
Begin
  For I := 0 To 255 Do
  Begin
    C := I;
    For J := 0 To 7 Do
      If (C And 1) <> 0 Then C := LongInt($EDB88320) Xor (C Shr 1)
      Else C := C Shr 1;
    DlCrcTab[I] := C;
  End;
  DlCrcOk := True;
End;

Function DlCrc32(P, N : LongInt) : LongInt;
Var C, I : LongInt; B : PDlBytes;
Begin
  If Not DlCrcOk Then DlCrcInit;
  B := Pointer(P);
  C := LongInt($FFFFFFFF);
  For I := 0 To N - 1 Do C := DlCrcTab[(C Xor B^[I]) And 255] Xor (C Shr 8);
  DlCrc32 := Not C;
End;

{ ---- archive zip au fil de l'eau ---- }

{ tampon d'au moins N octets (DosAllocMem ; agrandi au besoin) }
Function DlEnsure(Var P, Cap : LongInt; N : LongInt) : Boolean;
Var Q : LongInt;
Begin
  DlEnsure := True;
  If (P <> 0) And (Cap >= N) Then Exit;
  If P <> 0 Then Dummy := DosFreeMem(P);
  P := 0; Cap := 0;
  Q := 0;
  If N < 65536 Then N := 65536;
  N := (N + 65535) And Not 65535;
  If DosAllocMem(LongInt(@Q), N, $13) <> 0 Then
  Begin
    DlEnsure := False;
    Exit;
  End;
  P := Q; Cap := N;
End;

Procedure ZsReset;
Begin
  ZsState := 0; ZsHdrN := 0; ZsNeed := 0; ZsInN := 0; ZsTailN := 0;
  ZsName := ''; ZsPrefix := ''; ZsSha := ''; ZsFirst := True;
End;

Procedure ZsFreeBufs;
Begin
  If ZsIn <> 0 Then Dummy := DosFreeMem(ZsIn);
  If ZsOut <> 0 Then Dummy := DosFreeMem(ZsOut);
  ZsIn := 0; ZsInCap := 0; ZsOut := 0; ZsOutCap := 0;
End;

Function ZsW(K : LongInt) : LongInt;
Begin
  ZsW := ZsHdr[K] Or (ZsHdr[K + 1] Shl 8);
End;

Function ZsL(K : LongInt) : LongInt;
Begin
  ZsL := ZsHdr[K] Or (ZsHdr[K + 1] Shl 8) Or (ZsHdr[K + 2] Shl 16) Or (ZsHdr[K + 3] Shl 24);
End;

{ une entree complete (en-tete lu, donnees dans ZsIn) : l'ecrire }
Procedure ZsEntry;
Var Loc, Shown : String; P, N, H, Act, W, R, K : LongInt;
Begin
  { premier element : repertoire DEPOT-BRANCHE/ de GitHub, retire des chemins }
  If ZsFirst Then
  Begin
    ZsFirst := False;
    K := Pos('/', ZsName);
    If (K = Length(ZsName)) And (K > 1) Then
    Begin
      ZsPrefix := ZsName;
      Exit;
    End;
  End;
  Shown := ZsName;
  If (ZsPrefix <> '') And (Copy(Shown, 1, Length(ZsPrefix)) = ZsPrefix) Then Delete(Shown, 1, Length(ZsPrefix));
  If Shown = '' Then Exit;
  Loc := ZsLocal(ZsName);
  If Loc = '' Then
  Begin
    DlSkipped(Shown, Acc('chemin refus^e'));
    Exit;
  End;
  DlCur := Copy(Loc, Length(DlDest) + 1, 255);
  If ZsName[Length(ZsName)] = '/' Then
  Begin
    R := DlMakeDirs(Loc);
    If R <> 0 Then DlSkipped(Shown, 'erreur ' + IStr(R));
    Exit;
  End;
  If (ZsFlags And 1) <> 0 Then
  Begin
    DlSkipped(Shown, Acc('chiffr^e'));
    Exit;
  End;
  If ZsMethod = 0 Then
  Begin
    P := ZsIn; N := ZsCSize;
  End
  Else If ZsMethod = 8 Then
  Begin
    If Not DlEnsure(ZsOut, ZsOutCap, ZsUSize + 1) Then
    Begin
      DlSkipped(Shown, Acc('m^emoire insuffisante'));
      Exit;
    End;
    If Not DlInflate(ZsIn, ZsCSize, ZsOut, ZsUSize) Then
    Begin
      DlSkipped(Shown, Acc('donn^ees compress^ees non valables'));
      Exit;
    End;
    P := ZsOut; N := ZsUSize;
  End
  Else
  Begin
    DlSkipped(Shown, Acc('m^ethode ') + IStr(ZsMethod) + ' non prise en charge');
    Exit;
  End;
  If (N > 0) And (P = 0) Then
  Begin
    DlSkipped(Shown, Acc('m^emoire insuffisante'));
    Exit;
  End;
  If (N > 0) And (DlCrc32(P, N) <> ZsCrc) Then
  Begin
    DlSkipped(Shown, 'CRC-32');
    Exit;
  End;
  R := DlMakeDirs(DirOf(Loc));
  If R <> 0 Then
  Begin
    DlSkipped(Shown, 'erreur ' + IStr(R));
    Exit;
  End;
  H := 0; Act := 0;
  R := DosOpen(Z(Loc), LongInt(@H), LongInt(@Act), 0, 0, $12, $41, 0);
  If R <> 0 Then
  Begin
    DlSkipped(Shown, 'erreur ' + IStr(R));
    Exit;
  End;
  W := 0;
  If N > 0 Then R := DosWrite(H, P, N, LongInt(@W)) Else R := 0;
  Dummy := DosClose(H);
  If (R <> 0) Or (W <> N) Then
  Begin
    If R = 112 Then
    Begin
      DlErr := Acc('Disque plein : ') + Loc;
      DlFail := True;
    End;
    DlSkipped(Shown, 'erreur ' + IStr(R));
    Exit;
  End;
  Inc(DlFiles);
  DlConsec := 0;
  DlOutBytes := DlOutBytes + N;
End;

{ octets du corps HTTP -> automate de l'archive }
Procedure ZsFeed(P, N : LongInt);
Var B, Q : PDlBytes; K, T : LongInt;
Begin
  B := Pointer(P);
  K := 0;
  While (K < N) And Not DlFail And Not DlAbort Do
    Case ZsState Of
      0 :
        Begin
          { en-tete local : 30 octets }
          ZsHdr[ZsHdrN] := B^[K];
          Inc(ZsHdrN); Inc(K);
          If ZsHdrN = 4 Then
            If (ZsHdr[0] <> $50) Or (ZsHdr[1] <> $4B) Then
            Begin
              DlErr := Acc('La r^eponse n''est pas une archive zip.');
              DlFail := True;
            End
            Else If (ZsHdr[2] = 1) Or (ZsHdr[2] = 5) Then
            Begin
              { repertoire central : la fin de l'archive est gardee }
              For T := 0 To 3 Do ZsTail[T] := ZsHdr[T];
              ZsTailN := 4;
              ZsState := 3;
            End
            Else If ZsHdr[2] <> 3 Then
            Begin
              DlErr := Acc('Archive zip non valable.');
              DlFail := True;
            End;
          If (ZsState = 0) And (ZsHdrN = 30) Then
          Begin
            ZsFlags := ZsW(6); ZsMethod := ZsW(8); ZsCrc := ZsL(14);
            ZsCSize := ZsL(18); ZsUSize := ZsL(22);
            ZsNameLen := ZsW(26); ZsExtraLen := ZsW(28);
            If (ZsFlags And 8) <> 0 Then
            Begin
              DlErr := Acc('Archive avec descripteurs de donn^ees : non prise en charge.');
              DlFail := True;
            End
            Else If (ZsCSize < 0) Or (ZsUSize < 0) Or (ZsCSize = LongInt($FFFFFFFF)) Then
            Begin
              DlErr := Acc('Archive ZIP64 : non prise en charge.');
              DlFail := True;
            End;
            ZsName := '';
            ZsNeed := ZsNameLen + ZsExtraLen;
            ZsState := 1;
            ZsHdrN := 0;
          End;
        End;
      1 :
        Begin
          { nom puis champ supplementaire }
          While (K < N) And (ZsNeed > 0) Do
          Begin
            If (ZsNameLen + ZsExtraLen - ZsNeed < ZsNameLen) And (Length(ZsName) < 255) Then
              ZsName := ZsName + Chr(B^[K]);
            Inc(K); Dec(ZsNeed);
          End;
          If ZsNeed = 0 Then
          Begin
            ZsInN := 0;
            If ZsCSize > 0 Then
            Begin
              If Not DlEnsure(ZsIn, ZsInCap, ZsCSize) Then
              Begin
                DlErr := Acc('M^emoire insuffisante pour ') + ZsName;
                DlFail := True;
              End;
              ZsState := 2;
            End
            Else
            Begin
              ZsEntry;
              ZsState := 0;
            End;
          End;
        End;
      2 :
        Begin
          { donnees de l'entree }
          T := MinI(N - K, ZsCSize - ZsInN);
          Q := Pointer(ZsIn);
          Move(B^[K], Q^[ZsInN], T);
          K := K + T; ZsInN := ZsInN + T;
          If ZsInN >= ZsCSize Then
          Begin
            ZsEntry;
            ZsState := 0;
            DlTick(False);
          End;
        End;
      3 :
        Begin
          { repertoire central et fin : les 1024 derniers octets }
          If ZsTailN >= 1024 Then
          Begin
            Move(ZsTail[512], ZsTail[0], 512);
            ZsTailN := 512;
          End;
          ZsTail[ZsTailN] := B^[K];
          Inc(ZsTailN); Inc(K);
        End;
    End;
End;

{ fin de l'archive : commentaire de PK 5 6 (empreinte du commit chez GitHub) }
Procedure ZsFinish;
Var K, J, CL : LongInt; S : String;
Begin
  ZsSha := '';
  K := ZsTailN - 22;
  While K >= 0 Do
  Begin
    If (ZsTail[K] = $50) And (ZsTail[K + 1] = $4B) And (ZsTail[K + 2] = 5) And (ZsTail[K + 3] = 6) Then
    Begin
      CL := ZsTail[K + 20] Or (ZsTail[K + 21] Shl 8);
      S := '';
      For J := 0 To MinI(CL, 40) - 1 Do
        If K + 22 + J < ZsTailN Then S := S + Chr(ZsTail[K + 22 + J]);
      If (Length(S) = 40) And (Pos(' ', S) = 0) Then ZsSha := S;
      Exit;
    End;
    Dec(K);
  End;
End;

{ ---- HTTP/1.1 (https par TLS32) ---- }

Function DlSplitUrl(Url : String) : Boolean;
Var K : LongInt; Rest : String;
Begin
  DlSplitUrl := False;
  K := Pos('://', Url);
  If K = 0 Then Exit;
  DlScheme := UpStr(Copy(Url, 1, K - 1));
  Rest := Copy(Url, K + 3, 255);
  K := Pos('/', Rest);
  If K = 0 Then
  Begin
    DlHost := Rest; DlPath := '/';
  End
  Else
  Begin
    DlHost := Copy(Rest, 1, K - 1); DlPath := Copy(Rest, K, 255);
  End;
  If DlScheme = 'HTTPS' Then DlPort := 443 Else DlPort := 80;
  K := Pos(':', DlHost);
  If K > 0 Then
  Begin
    DlPort := StrVal(Copy(DlHost, K + 1, 6), DlPort);
    DlHost := Copy(DlHost, 1, K - 1);
  End;
  DlSplitUrl := (DlHost <> '') And ((DlScheme = 'HTTP') Or (DlScheme = 'HTTPS'));
End;

{ proxy : HTTPS_PROXY ou HTTP_PROXY (hote:port, http://hote:port/) }
Procedure DlReadProxy;
Var S : String; K : LongInt;
Begin
  DlProxyHost := ''; DlProxyPort := 0;
  S := Trim(GetEnv('HTTPS_PROXY'));
  If S = '' Then S := Trim(GetEnv('https_proxy'));
  If S = '' Then S := Trim(GetEnv('HTTP_PROXY'));
  If S = '' Then S := Trim(GetEnv('http_proxy'));
  If S = '' Then Exit;
  K := Pos('://', S);
  If K > 0 Then Delete(S, 1, K + 2);
  K := Pos('@', S);
  If K > 0 Then Delete(S, 1, K);
  K := Pos('/', S);
  If K > 0 Then S := Copy(S, 1, K - 1);
  K := Pos(':', S);
  If K > 0 Then
  Begin
    DlProxyPort := StrVal(Copy(S, K + 1, 6), 0);
    DlProxyHost := Copy(S, 1, K - 1);
  End
  Else
  Begin
    DlProxyHost := S; DlProxyPort := 80;
  End;
  If DlProxyPort <= 0 Then DlProxyHost := '';
End;

Procedure DlClose;
Begin
  If DlConn <> 0 Then
  Begin
    If DlTls <> 0 Then Dummy := DlCall(DlFTClose, 1, 0, 0, 0);
    Dummy := DlCall(DlFClose, DlSock, 0, 0, 0);
  End;
  DlConn := 0; DlTls := 0; DlPos := 0; DlLen := 0;
End;

Function DlSendBuf(P, N : LongInt) : Boolean;
Begin
  If DlTls <> 0 Then DlSendBuf := DlCall(DlFTSend, 1, P, N, 0) = N
  Else DlSendBuf := DlCall(DlFSend, DlSock, P, N, 0) = N;
End;

Function DlSendStr(S : String) : Boolean;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do DlSBuf[K - 1] := Ord(S[K]);
  DlSendStr := DlSendBuf(LongInt(@DlSBuf), Length(S));
End;

{ bloc suivant de la connexion ; faux a la fermeture }
Function DlFill : Boolean;
Begin
  DlPos := 0;
  If DlTls <> 0 Then DlLen := DlCall(DlFTRecv, 1, LongInt(@DlBuf), SizeOf(DlBuf), 0)
  Else DlLen := DlCall(DlFRecv, DlSock, LongInt(@DlBuf), SizeOf(DlBuf), 0);
  If DlLen < 0 Then DlLen := 0;
  DlFill := DlLen > 0;
End;

Function DlGetLine(Var S : String) : Boolean;
Var C : LongInt;
Begin
  DlGetLine := False;
  S := '';
  Repeat
    If DlPos >= DlLen Then If Not DlFill Then Exit;
    C := DlBuf[DlPos];
    Inc(DlPos);
    If C = 10 Then
    Begin
      DlGetLine := True;
      Exit;
    End;
    If (C <> 13) And (Length(S) < 255) Then S := S + Chr(C);
  Until False;
End;

{ connexion a DlHost:DlPort (ou au proxy), tunnel CONNECT, TLS }
Function DlOpen : Boolean;
Var Ad : Array[0..15] Of Byte; Ip : Array[0..3] Of LongInt; K, R, P, St, Port, N, V : LongInt;
    Host, Line : String; B : Array[0..259] Of Byte; Num : Boolean;
Begin
  DlOpen := False;
  DlClose;
  If Not DlSockReady Then
  Begin
    If DlCall(DlFInit, 0, 0, 0, 0) <> 0 Then
    Begin
      DlErr := Acc('Le r^eseau n''est pas disponible (carte r^eseau, DHCP : voir IFCONFIG).');
      Exit;
    End;
    DlSockReady := True;
    { sock_init charge le pilote de la carte (E1000.DLL...) : le noyau
      ecrit alors sur la console, l'ecran sera redessine en entier }
    Invalidate;
  End;
  Host := DlHost; Port := DlPort;
  If DlProxyHost <> '' Then
  Begin
    Host := DlProxyHost; Port := DlProxyPort;
  End;
  { adresse : chiffres a.b.c.d ou gethostbyname }
  Num := Host <> '';
  For K := 1 To Length(Host) Do If Not (Host[K] In ['0'..'9', '.']) Then Num := False;
  If Num Then
  Begin
    N := 0; V := 0;
    For K := 1 To Length(Host) Do
      If Host[K] = '.' Then
      Begin
        If N < 4 Then Ip[N] := V And 255;
        Inc(N); V := 0;
      End
      Else V := V * 10 + Ord(Host[K]) - 48;
    If N <> 3 Then Num := False;
    Ip[3] := V And 255;
  End;
  If Not Num Then
  Begin
    R := DlCall(DlFHost, Z(Host), 0, 0, 0);
    P := 0;
    If R <> 0 Then P := RdL(RdL(R + 16));
    If (R = 0) Or (P = 0) Then
    Begin
      DlErr := Acc('H^ote inconnu : ') + Host + Acc(' (serveur de noms injoignable ?).');
      Exit;
    End;
    For K := 0 To 3 Do Ip[K] := RdB(P + K);
  End;
  For K := 0 To 15 Do Ad[K] := 0;
  Ad[0] := 16; Ad[1] := 2; Ad[2] := Port Shr 8; Ad[3] := Port And 255;
  For K := 0 To 3 Do Ad[4 + K] := Ip[K];
  DlSock := DlCall(DlFSocket, 2, 1, 0, 0);
  If DlSock < 0 Then
  Begin
    DlErr := Acc('Impossible de cr^eer une connexion (socket).');
    Exit;
  End;
  If DlCall(DlFConnect, DlSock, LongInt(@Ad), 16, 0) <> 0 Then
  Begin
    R := DlCall(DlFErrno, 0, 0, 0, 0);
    DlErr := Acc('Connexion impossible ^a ') + Host + ':' + IStr(Port) + ' (erreur ' + IStr(R) + ').';
    Dummy := DlCall(DlFClose, DlSock, 0, 0, 0);
    Exit;
  End;
  DlConn := 1; DlTls := 0; DlPos := 0; DlLen := 0;
  If DlScheme = 'HTTPS' Then
  Begin
    If DlProxyHost <> '' Then
    Begin
      If Not DlSendStr('CONNECT ' + DlHost + ':' + IStr(DlPort) + ' HTTP/1.1' + #13#10 + 'Host: ' + DlHost + ':' +
                       IStr(DlPort) + #13#10#13#10) Then
      Begin
        DlErr := Acc('Le proxy ne r^epond pas.');
        DlClose;
        Exit;
      End;
      St := 0;
      Repeat
        If Not DlGetLine(Line) Then
        Begin
          DlErr := Acc('Le proxy a ferm^e la connexion.');
          DlClose;
          Exit;
        End;
        If (St = 0) And (Line <> '') Then
        Begin
          K := Pos(' ', Line);
          If K > 0 Then St := StrVal(Copy(Line, K + 1, 3), 0);
        End;
      Until Line = '';
      If (St < 200) Or (St > 299) Then
      Begin
        DlErr := 'Le proxy refuse le tunnel vers ' + DlHost + ' (code ' + IStr(St) + ').';
        DlClose;
        Exit;
      End;
    End;
    For K := 1 To Length(DlHost) Do B[K - 1] := Ord(DlHost[K]);
    B[Length(DlHost)] := 0;
    If DlCall(DlFTOpen, DlSock, LongInt(@B), 0, 0) <> 1 Then
    Begin
      Line := '';
      If DlFTError <> 0 Then
      Begin
        B[0] := 0;
        Dummy := DlCall(DlFTError, LongInt(@B), 250, 0, 0);
        K := 0;
        While (K < 200) And (B[K] <> 0) Do
        Begin
          Line := Line + Chr(B[K]);
          Inc(K);
        End;
      End;
      DlErr := Acc('Connexion s^ecuris^ee impossible avec ') + DlHost + ' : ' + Line;
      Dummy := DlCall(DlFClose, DlSock, 0, 0, 0);
      DlConn := 0;
      Exit;
    End;
    DlTls := 1;
  End;
  DlOpen := True;
End;

{ GET de Url (redirections suivies) ; le corps passe dans ZsFeed ; faux
  en cas d'erreur (DlErr) ou d'interruption (DlAbort) }
Function DlGet(Url : String) : Boolean;
Var Hop, K, N, Chunk, Status, Clen, Got : LongInt; Chunked, Closed : Boolean;
    Line, HN, HV, Loc, PathQ : String;
Begin
  DlGet := False;
  For Hop := 1 To 6 Do
  Begin
    If Not DlSplitUrl(Url) Then
    Begin
      DlErr := Acc('Adresse non valable : ') + Url;
      Exit;
    End;
    DlFrom := DlHost;
    DlSetPhase(Acc('Connexion ^a ') + DlHost + '...');
    If Not DlOpen Then Exit;
    PathQ := DlPath;
    If (DlProxyHost <> '') And (DlScheme = 'HTTP') Then PathQ := Url;
    Line := 'GET ' + PathQ + ' HTTP/1.1' + #13#10 + 'Host: ' + DlHost;
    If ((DlScheme = 'HTTPS') And (DlPort <> 443)) Or ((DlScheme = 'HTTP') And (DlPort <> 80)) Then
      Line := Line + ':' + IStr(DlPort);
    Line := Line + #13#10 + 'User-Agent: BorealPascal/' + Version + ' (OS2-Zero)' + #13#10 + 'Accept: */*' + #13#10;
    If Not DlSendStr(Line + 'Accept-Encoding: identity' + #13#10 + 'Connection: close' + #13#10#13#10) Then
    Begin
      DlErr := Acc('Le serveur ') + DlHost + Acc(' ne r^epond pas.');
      DlClose;
      Exit;
    End;
    DlSetPhase(Acc('Demande envoy^ee ^a ') + DlHost + Acc(', attente de la r^eponse...'));
    If Not DlGetLine(Line) Then
    Begin
      DlErr := Acc('Le serveur ') + DlHost + Acc(' a ferm^e la connexion.');
      DlClose;
      Exit;
    End;
    Status := 0;
    K := Pos(' ', Line);
    If K > 0 Then Status := StrVal(Copy(Line, K + 1, 3), 0);
    Clen := -1; Chunked := False; Loc := '';
    Repeat
      If Not DlGetLine(Line) Then
      Begin
        DlErr := Acc('R^eponse incompl^gte de ') + DlHost + '.';
        DlClose;
        Exit;
      End;
      K := Pos(':', Line);
      If K > 0 Then
      Begin
        HN := UpStr(Trim(Copy(Line, 1, K - 1))); HV := Trim(Copy(Line, K + 1, 255));
        If HN = 'CONTENT-LENGTH' Then Clen := StrVal(HV, -1)
        Else If (HN = 'TRANSFER-ENCODING') And (Pos('CHUNKED', UpStr(HV)) > 0) Then Chunked := True
        Else If HN = 'LOCATION' Then Loc := HV;
      End;
    Until Line = '';
    If ((Status = 301) Or (Status = 302) Or (Status = 303) Or (Status = 307) Or (Status = 308)) And (Loc <> '') Then
    Begin
      DlClose;
      If Loc[1] = '/' Then
      Begin
        If DlScheme = 'HTTPS' Then Loc := 'https://' + DlHost + Loc Else Loc := 'http://' + DlHost + Loc;
      End;
      Url := Loc;
      Continue;
    End;
    If Status <> 200 Then
    Begin
      DlClose;
      If Status = 404 Then DlErr := Acc('D^ep^ot ou branche introuvable (') + DlHost + ' : 404).'
      Else DlErr := Acc('Le serveur ') + DlHost + Acc(' a r^epondu ') + IStr(Status) + '.';
      Exit;
    End;
    DlTotal := Clen;
    DlSetPhase(Acc('R^eception et d^ecompression de l''archive...'));
    Closed := False;
    If Chunked Then
    Begin
      Repeat
        If Not DlGetLine(Line) Then
        Begin
          Closed := True;
          Break;
        End;
        Chunk := 0;
        For K := 1 To Length(Line) Do
          If Line[K] In ['0'..'9'] Then Chunk := Chunk * 16 + Ord(Line[K]) - 48
          Else If UpCase(Line[K]) In ['A'..'F'] Then Chunk := Chunk * 16 + Ord(UpCase(Line[K])) - 55
          Else Break;
        If Chunk = 0 Then Break;
        While (Chunk > 0) And Not DlAbort And Not DlFail Do
        Begin
          If DlPos >= DlLen Then If Not DlFill Then
          Begin
            Closed := True;
            Break;
          End;
          N := MinI(Chunk, DlLen - DlPos);
          DlRecv := DlRecv + N;
          ZsFeed(LongInt(@DlBuf) + DlPos, N);
          DlPos := DlPos + N; Chunk := Chunk - N;
          DlTick(False);
        End;
        If DlAbort Or DlFail Or Closed Then Break;
        Dummy := Ord(DlGetLine(Line));
      Until False;
      If Closed And Not DlAbort And Not DlFail Then
      Begin
        DlErr := Acc('Transfert interrompu par ') + DlHost + ' (' + SizeTxt(DlRecv) + Acc(' re^cus).');
        DlClose;
        Exit;
      End;
    End
    Else
    Begin
      Got := 0;
      While ((Clen < 0) Or (Got < Clen)) And Not DlAbort And Not DlFail Do
      Begin
        If DlPos >= DlLen Then If Not DlFill Then Break;
        N := DlLen - DlPos;
        If Clen >= 0 Then N := MinI(N, Clen - Got);
        DlRecv := DlRecv + N;
        ZsFeed(LongInt(@DlBuf) + DlPos, N);
        DlPos := DlPos + N; Got := Got + N;
        DlTick(False);
      End;
      If (Clen >= 0) And (Got < Clen) And Not DlAbort And Not DlFail Then
      Begin
        DlErr := Acc('Transfert incomplet de ') + DlHost + ' (' + IStr(Got) + ' octets sur ' + IStr(Clen) + ').';
        DlClose;
        Exit;
      End;
    End;
    DlClose;
    If DlAbort Or DlFail Then Exit;
    If (ZsState <> 3) Then
    Begin
      DlErr := Acc('Archive incompl^gte (fin du repertoire central absente).');
      Exit;
    End;
    ZsFinish;
    DlGet := True;
    Exit;
  End;
  DlErr := Acc('Trop de redirections.');
End;

{ ---- telechargement d'un projet ---- }

{ telecharge l'archive Url dans Dest ; rend vrai si tout s'est bien passe }
Function DlRunZip(I : LongInt; Url, Dest : String) : Boolean;
Begin
  DlRunZip := False;
  DlAbort := False; DlFail := False; DlErr := '';
  DlRecv := 0; DlTotal := -1; DlEstim := PjSize[I]; DlFiles := 0; DlOutBytes := 0; DlSkip := 0;
  DlFirstSkip := ''; DlCur := ''; DlT0 := KTicks; DlLastDraw := 0; DlLastDir := ''; DlConsec := 0;
  DlProject := PjName[I]; DlDest := Dest; DlFrom := '';
  ZsReset;
  DlShow := Not TestMode;
  If DlShow Then
  Begin
    PushScreen;
    DlSetPhase(Acc('Chargement de TCPIP32 et TLS32...'));
  End;
  DlReadProxy;
  If DlLoadNet Then
  Begin
    { le noyau ecrit sur la console au chargement des DLL (relogement) :
      tout l'ecran sera redessine }
    Invalidate;
    DlRunZip := DlGet(Url) And (DlSkip = 0);
  End;
  DlClose;
  ZsFreeBufs;
  If DlShow Then PopScreen;
  DlShow := False;
  Invalidate;
End;

{ autre depot : GIT.EXE clone (ou pull), ecran utilisateur }
Function DlRunGit(I : LongInt; Dest : String) : Boolean;
Var Git, Args, Msg, D : String; Code, Rc, K : LongInt;
Begin
  DlRunGit := False;
  Git := ExeDir + 'GIT.EXE';
  If Not FileExists(Git) Then Git := 'C:\GIT.EXE';
  If Not FileExists(Git) Then
  Begin
    ErrorBox(Acc('Cette adresse n''est ni un d^ep^ot GitHub ni une archive .zip : il faut GIT.EXE (Zero Git), introuvable.'));
    Exit;
  End;
  D := Dest;
  While (Length(D) > 3) And (D[Length(D)] = '\') Do Delete(D, Length(D), 1);
  If DirExists(AddSlash(D) + '.git') Then Args := '-C ' + D + ' pull'
  Else
  Begin
    Args := 'clone';
    If PjBranch[I] <> '' Then Args := Args + ' -b ' + PjBranch[I];
    Args := Args + ' ' + Trim(PjUrl[I]) + ' ' + D;
  End;
  If Pos('\', D) > 3 Then Dummy := DlMakeDirs(DirOf(D));
  ReleaseMouse;
  For K := 0 To ScrH * ScrW - 1 Do UserScr[K] := $0720;
  Msg := 'Bor'#130'al Pascal : git ' + Args;
  For K := 1 To MinI(Length(Msg), ScrW) Do UserScr[K - 1] := $0700 Or Ord(Msg[K]);
  UserCurX := 0; UserCurY := 1;
  UserValid := True;
  SetArgs(Git, Args);
  Code := RunHere(Git, Rc);
  If Rc <> 0 Then
  Begin
    ErrorBox(Acc('Impossible de lancer ') + Git + ' (erreur ' + IStr(Rc) + ').');
    Exit;
  End;
  If Code <> 0 Then
  Begin
    ErrorBox('GIT.EXE ' + Acc('a ^echou^e (code ') + IStr(Code) + Acc(') : Alt+F5 montre ses messages.'));
    Exit;
  End;
  DlRunGit := True;
End;

{ nombre de fichiers d'une arborescence (etat apres git) }
Function DlCountFiles(D : String; Depth : LongInt) : LongInt;
Var SR : SearchRec; N : LongInt;
Begin
  N := 0;
  FindFirst(AddSlash(D) + '*.*', AnyFile, SR);
  While DosError = 0 Do
  Begin
    If (SR.Name <> '.') And (SR.Name <> '..') And (UpStr(SR.Name) <> '.GIT') Then
    Begin
      If (SR.Attr And Directory) <> 0 Then
      Begin
        If Depth < 12 Then N := N + DlCountFiles(AddSlash(D) + SR.Name, Depth + 1);
      End
      Else Inc(N);
    End;
    FindNext(SR);
  End;
  DlCountFiles := N;
End;

{ Telecharger (bouton) : confirmation, repertoire, transfert, etat }
Procedure PjDownload(I : LongInt);
Var Url, Dest, Msg, S : String; R : LongInt; Ok, Existed : Boolean;
Begin
  If (I < 0) Or (I >= NProj) Then Exit;
  Url := PjZipUrl(I);
  Dest := PjDest(I);
  If DirExists(Dest) And DirNotEmpty(Dest) Then
  Begin
    Msg := Acc('Le r^epertoire ') + Dest + Acc(' existe d^ej^a. Le mettre ^a jour avec ') + PjName[I] +
           Acc(' ? Les fichiers du d^ep^ot remplaceront ceux du r^epertoire ; les autres fichiers seront gard^es.');
    If MsgBox(Msg, Acc('Mettre ^a jour'), mbYesNo) <> cmYes Then Exit;
  End
  Else
  Begin
    Msg := Acc('T^el^echarger ') + PjName[I] + ' (' + Trim(PjUrl[I]) + ') dans ' + Dest + ' ?';
    If PjSize[I] > 0 Then Msg := Msg + '|' + Acc('Taille du dernier t^el^echargement : ') + SizeTxt(PjSize[I]) + '.';
    If MsgBox(Msg, Acc('T^el^echarger un projet'), mbYesNo) <> cmYes Then Exit;
  End;
  { repertoire du projet ; nom court si le systeme de fichiers refuse le nom }
  Existed := DirExists(Dest);
  R := DlMakeDirs(Dest);
  If (R <> 0) And (I > 0) And (PjShortName(PjDir[I]) <> PjDir[I]) And Not PjDirUsed(PjShortName(PjDir[I]), I) Then
  Begin
    S := PjDir[I];
    PjDir[I] := PjShortName(S);
    Dest := PjDest(I);
    R := DlMakeDirs(Dest);
    If R = 0 Then
      InfoBox(Acc('Le syst^eme de fichiers refuse le nom ') + S + Acc(' : le projet va dans ') + Dest + '.')
    Else PjDir[I] := S;
  End;
  If R <> 0 Then
  Begin
    ErrorBox(Acc('Impossible de cr^eer le r^epertoire ') + Dest + ' (erreur ' + IStr(R) + ').');
    Exit;
  End;
  If Url <> '' Then
  Begin
    Ok := DlRunZip(I, Url, Dest);
    If DlFiles > 0 Then
    Begin
      If Ok Then PjState[I] := 1 Else PjState[I] := 2;
      PjDate[I] := PjNow;
      PjFiles[I] := DlFiles;
      If Ok Or (DlRecv > PjSize[I]) Then PjSize[I] := DlRecv;
      If Ok And (ZsSha <> '') Then PjSha[I] := ZsSha;
    End;
    If Not PjSave Then ErrorBox(Acc('Impossible d''^ecrire ') + PjListFile);
    If Ok Then
    Begin
      S := PjName[I] + ' : ' + NumSp(DlFiles) + ' fichiers (' + SizeTxt(DlOutBytes) + ') dans ' + Dest + '.';
      If ZsSha <> '' Then S := S + '|Commit ' + Copy(ZsSha, 1, 12) + '.';
      InfoBox(S);
      StatusInfo := Acc('T^el^echarg^e : ') + PjName[I] + ' -> ' + Dest;
    End
    Else If DlAbort Then
      InfoBox(Acc('T^el^echargement interrompu : ') + NumSp(DlFiles) + Acc(' fichiers ^ecrits dans ') + Dest + '.')
    Else
    Begin
      S := '';
      If DlErr <> '' Then S := DlErr;
      If DlSkip > 0 Then
      Begin
        If S <> '' Then S := S + '|';
        S := S + NumSp(DlSkip) + Acc(' fichier(s) non ^ecrit(s), dont ') + Copy(DlFirstSkip, 1, 80) + '.';
      End;
      If DlFiles > 0 Then S := S + '|' + NumSp(DlFiles) + Acc(' fichiers ^ecrits dans ') + Dest + '.';
      ErrorBox(S);
    End;
  End
  Else
  Begin
    Ok := DlRunGit(I, Dest);
    If Ok Then
    Begin
      PjState[I] := 1;
      PjDate[I] := PjNow;
      PjFiles[I] := DlCountFiles(Dest, 0);
      PjSha[I] := '';
      If Not PjSave Then ErrorBox(Acc('Impossible d''^ecrire ') + PjListFile);
      InfoBox(PjName[I] + ' : ' + NumSp(PjFiles[I]) + ' fichiers dans ' + Dest + '.');
    End;
  End;
  { echec sans aucun fichier : le repertoire cree pour rien est retire }
  If (Not Existed) And DirExists(Dest) And Not DirNotEmpty(Dest) Then
  Begin
    {$I-} RmDir(Copy(Dest, 1, Length(Dest) - 1)); If IOResult <> 0 Then ; {$I+}
  End;
End;

{ ---- boites ---- }

{ Ajouter / Modifier : faux si annule }
Function PjEditDlg(Idx : LongInt; Var N, U, B : String) : Boolean;
Var I1, I2, I3, R, K : LongInt; D, T : String;
Begin
  PjEditDlg := False;
  DlgPush;
  If Idx < 0 Then T := 'Ajouter un projet' Else T := 'Modifier le projet';
  DlgBegin(68, 17, T, 'CMD_PROJETS');
  I1 := AddInputL(3, 2, 34, '~N~om du projet', N, 32);
  I2 := AddInputL(3, 4, 62, '~A~dresse du d^ep^ot (https://github.com/propri^etaire/d^ep^ot)', U, 120);
  I3 := AddInputL(3, 6, 34, '~B~ranche (vide : branche par d^efaut)', B, 40);
  Dummy := AddStatic(3, 9, 'Destination : ' + PjRoot + '<nom du projet>\ (caract^gres non');
  Dummy := AddStatic(3, 10, 'permis remplac^es par _). GitHub ou adresse .zip : archive');
  Dummy := AddStatic(3, 11, 'd^ecompress^ee ici ; autre d^ep^ot : GIT.EXE clone.');
  Dummy := AddButton(12, 13, 12, '  ~O~K  ', cmOK, True);
  Dummy := AddButton(28, 13, 12, 'Annuler', cmCancel, False);
  Dummy := AddButton(44, 13, 12, 'Aide', cmHelpBtn, False);
  SetFocus(I1);
  Repeat
    R := DlgExec;
    If R = cmHelpBtn Then ShowHelpTopic('CMD_PROJETS');
    If R = cmOK Then
    Begin
      Ctl[I1].Text := Trim(Ctl[I1].Text); Ctl[I2].Text := Trim(Ctl[I2].Text); Ctl[I3].Text := Trim(Ctl[I3].Text);
      D := PjDirName(Ctl[I1].Text);
      K := PjFind(Ctl[I1].Text);
      T := UpStr(Ctl[I2].Text);
      If (Ctl[I1].Text = '') Or (Ctl[I2].Text = '') Then
      Begin
        ErrorBox(Acc('Le nom et l''adresse sont obligatoires.'));
        R := 0;
      End
      Else If (Pos('|', Ctl[I1].Text) > 0) Or (Pos('[', Ctl[I1].Text) > 0) Or (Pos(']', Ctl[I1].Text) > 0) Then
      Begin
        ErrorBox(Acc('Le nom ne peut pas contenir [ ] ou |.'));
        R := 0;
      End
      Else If (K >= 0) And (K <> Idx) Then
      Begin
        ErrorBox(Acc('Un projet porte d^ej^a ce nom.'));
        R := 0;
      End
      Else If PjDirUsed(D, Idx) Then
      Begin
        ErrorBox(Acc('Le r^epertoire ') + PjRoot + D + Acc('\ est d^ej^a celui d''un autre projet : choisissez un autre nom.'));
        R := 0;
      End
      Else If (Copy(T, 1, 8) <> 'HTTPS://') And (Copy(T, 1, 7) <> 'HTTP://') And (Copy(T, 1, 6) <> 'GIT://') And
              (Copy(T, 1, 7) <> 'FILE://') Then
      Begin
        ErrorBox(Acc('Adresse non reconnue : elle commence par https://, http://, git:// ou file://.'));
        R := 0;
      End
      Else If (Pos(' ', Ctl[I2].Text) > 0) Or (Pos(' ', Ctl[I3].Text) > 0) Then
      Begin
        ErrorBox(Acc('L''adresse et la branche ne contiennent pas d''espace.'));
        R := 0;
      End;
    End;
  Until (R = cmOK) Or (R = cmCancel);
  If R = cmOK Then
  Begin
    N := Ctl[I1].Text; U := Ctl[I2].Text; B := Ctl[I3].Text;
    PjEditDlg := True;
  End;
  DlgEnd;
  DlgPop;
End;

{ Fichier, Telecharger des projets... }
Procedure ProjectsDialog;
Var IL, IAdr, IDst, IEta, IMod, IDel, R, V, K : LongInt; N, U, B, S : String;

  Procedure Fill;
  Var J : LongInt; Dst : String;
  Begin
    LClear;
    For J := 0 To NProj - 1 Do
    Begin
      Dst := PjDest(J);
      If Length(Dst) > 23 Then Dst := Copy(Dst, 1, 20) + '...';
      LAdd(PadR(Copy(PjName[J], 1, 13), 14) + PadR(Dst, 24) + PjStateText(J), 0, 0, 0);
    End;
  End;

  Procedure Details;
  Var J : LongInt; T : String;
  Begin
    J := Ctl[IL].Value;
    If (J < 0) Or (J >= NProj) Then J := 0;
    T := Acc('Adresse     : ') + Trim(PjUrl[J]);
    If PjBranch[J] <> '' Then T := T + ' (' + PjBranch[J] + ')';
    Ctl[IAdr].Text := PadR(Copy(T, 1, 70), 70);
    Ctl[IDst].Text := PadR(Acc('Destination : ') + PjDest(J), 70);
    T := Acc('^Etat        : ') + PjStateText(J);
    If PjState[J] <> 0 Then
    Begin
      T := T + ' ' + PjDate[J] + ' - ' + NumSp(PjFiles[J]) + ' fichiers';
      If PjSha[J] <> '' Then T := T + ' - ' + Copy(PjSha[J], 1, 7);
    End;
    Ctl[IEta].Text := PadR(Copy(T, 1, 71), 71);
    Ctl[IMod].Disabled := J < PjFixed;
    Ctl[IDel].Disabled := J < PjFixed;
  End;

Begin
  PjLoad;
  DlgBegin(76, 21, 'T^el^echarger des projets', 'CMD_PROJETS');
  IL := AddList(3, 3, 55, 9, 1, True);
  Dummy := AddLabel(3, 1, '~P~rojets', IL);
  Dummy := AddStatic(4, 2, PadR('Nom', 14) + PadR('Destination', 24) + '^Etat');
  Dummy := AddButton(60, 3, 14, '~T~^el^echarger', cmOK, True);
  Dummy := AddButton(60, 5, 14, '~A~jouter...', cmNewBtn, False);
  IMod := AddButton(60, 7, 14, '~M~odifier...', cmEditBtn, False);
  IDel := AddButton(60, 9, 14, '~S~upprimer', cmDeleteBtn, False);
  IAdr := AddStatic(3, 13, '');
  IDst := AddStatic(3, 14, '');
  IEta := AddStatic(3, 15, '');
  Dummy := AddButton(24, 17, 12, 'Fermer', cmCancel, False);
  Dummy := AddButton(40, 17, 12, 'Aide', cmHelpBtn, False);
  Fill;
  Details;
  SetFocus(IL);
  Repeat
    R := DlgExec;
    V := Ctl[IL].Value;
    Case R Of
      cmHelpBtn : ShowHelpTopic('CMD_PROJETS');
      cmListSel : ;
      cmOK, cmListEnter :
        Begin
          PjDownload(V);
          Fill;
        End;
      cmNewBtn :
        If NProj >= MaxProj Then ErrorBox(IStr(MaxProj) + ' projets au plus.')
        Else
        Begin
          N := ''; U := 'https://github.com/'; B := '';
          If PjEditDlg(-1, N, U, B) Then
          Begin
            K := NProj;
            Inc(NProj);
            PjName[K] := N; PjUrl[K] := U; PjBranch[K] := B; PjDir[K] := PjDirName(N);
            PjClearState(K);
            If Not PjSave Then ErrorBox(Acc('Impossible d''^ecrire ') + PjListFile);
            Fill;
            Ctl[IL].Value := K;
          End;
        End;
      cmEditBtn :
        If (V >= PjFixed) And (V < NProj) Then
        Begin
          N := PjName[V]; U := PjUrl[V]; B := PjBranch[V];
          If PjEditDlg(V, N, U, B) Then
          Begin
            If (UpStr(N) <> UpStr(PjName[V])) Or (U <> PjUrl[V]) Or (B <> PjBranch[V]) Then PjClearState(V);
            PjName[V] := N; PjUrl[V] := U; PjBranch[V] := B; PjDir[V] := PjDirName(N);
            If Not PjSave Then ErrorBox(Acc('Impossible d''^ecrire ') + PjListFile);
            Fill;
          End;
        End;
      cmDeleteBtn :
        If (V >= PjFixed) And (V < NProj) Then
        Begin
          S := Acc('Retirer ') + PjName[V] + Acc(' de la liste ? Les fichiers d^ej^a t^el^echarg^es dans ') + PjDest(V) +
               Acc(' restent sur le disque.');
          If MsgBox(S, 'Supprimer', mbYesNo) = cmYes Then
          Begin
            For K := V To NProj - 2 Do
            Begin
              PjName[K] := PjName[K + 1]; PjUrl[K] := PjUrl[K + 1]; PjBranch[K] := PjBranch[K + 1];
              PjDir[K] := PjDir[K + 1]; PjState[K] := PjState[K + 1]; PjSha[K] := PjSha[K + 1];
              PjDate[K] := PjDate[K + 1]; PjSize[K] := PjSize[K + 1]; PjFiles[K] := PjFiles[K + 1];
            End;
            Dec(NProj);
            If Not PjSave Then ErrorBox(Acc('Impossible d''^ecrire ') + PjListFile);
            Fill;
          End;
        End;
    End;
    Details;
  Until R = cmCancel;
  DlgEnd;
End;

{ ==================================================================== }
{ Partie 18 - Navigateur d'objets (1) : analyseur de sources Pascal    }
{ ==================================================================== }
{ Le navigateur (Chercher, Objets / Unites / Globaux / Symbole) ne lit
  pas les informations d'un compilateur : Boreal Pascal analyse lui-meme
  les sources du projet, comme le ferait la premiere passe d'un
  compilateur, et garde en memoire :

    - les symboles : programme, unites, constantes, types (objets,
      classes, enregistrements, enumerations, pointeurs...), variables,
      champs, parametres, procedures, fonctions, constructeurs,
      destructeurs, etiquettes, proprietes ; chacun avec sa portee (le
      symbole qui le contient), son fichier et sa ligne, son type et un
      court texte de declaration ;
    - les references croisees : chaque identificateur du source (dans
      les declarations comme dans les instructions) est resolu comme le
      ferait le compilateur (WITH, champs des objets et de leurs
      ancetres, Self, Inherited, Unite.Symbole, A^.B[I].C, locales,
      parametres, globales du module, interface des unites utilisees,
      unite System) ; la reference (fichier, ligne, colonne) est
      ajoutee a la liste du symbole trouve ;
    - les dependances entre unites (Uses de l'interface et de
      l'implementation).

  Le fichier analyse est le fichier principal (Compiler, Fichier
  principal), sinon celui de la fenetre d'edition active. Chaque unite
  de ses Uses est cherchee (NOM.PAS, 8 premieres lettres du nom) dans
  le repertoire du fichier principal, les repertoires des unites
  (Options, Repertoires) et le repertoire courant ; son interface est
  lue au moment du Uses (comme le compilateur), son implementation est
  mise en attente et lue a la fin (les Uses circulaires de
  l'implementation voient donc toute l'interface). Les inclusions
  ($I fichier) sont suivies ; la compilation conditionnelle ($DEFINE,
  $UNDEF, $IFDEF, $IFNDEF, $IFOPT, $IF DEFINED(), $ELSE,
  $ENDIF) suit les symboles de la cible choisie (Compiler, Cible :
  MSDOS, CPU86, DPMI, WINDOWS, OS2PC...) et ceux d'Options,
  Compilateur. Un fichier ouvert dans l'editeur est lu dans l'editeur
  (texte modifie compris). Les unites standard sans source (System,
  Dos, Crt, Strings, Overlay, Printer) ont leurs symboles integres.

  Memoire : les tables sont des blocs de 8192 elements (symboles de 72
  octets, references de 12 octets, noms de 12 octets) pris dans le tas
  a mesure ; les noms sont internes (table de hachage, une seule copie
  par nom), les textes dans des blocs de 256 Ko. Un projet comme
  MonsterBook (plusieurs centaines d'unites, centaines de milliers de
  lignes) tient en quelques dizaines de Mo ; si la memoire manque,
  l'analyse continue sans ajouter de references et le signale. }

Const
  skProgram = 1; skUnit = 2; skLibrary = 3; skConst = 4; skEnum = 5; skTConst = 6;
  skType = 7; skRecord = 8; skObject = 9; skClass = 10; skVar = 11; skField = 12;
  skParam = 13; skProc = 14; skFunc = 15; skCtor = 16; skDtor = 17; skLabel = 18;
  skProp = 19;

  sfIntf = 1; sfPriv = 2; sfVirt = 4; sfFwd = 8; sfExt = 16; sfStd = 32; sfAnon = 64;
  sfMissing = 128;

  rkUse = 0; rkDecl = 1; rkImpl = 2;

  BrCh = 8192; BrChSh = 13; BrChMask = 8191;
  MaxBrCh = 512;
  NmHashN = 65536; SyHashN = 131072;
  MaxBFile = 4096;
  MaxBDep = 16384;
  PoolChunk = 262144;
  MaxPoolCh = 512;
  MaxBQueue = 4096;
  MaxBDef = 640;      { symboles conditionnels definis a la fois }

  { jetons }
  tkEOF = 0; tkId = 1; tkKw = 2; tkNum = 3; tkStr = 4; tkSym = 5;

  NKw = 61;
  KwList : Array[1..NKw] Of String[14] = (
    'AND', 'ARRAY', 'ASM', 'BEGIN', 'CASE', 'CLASS', 'CONST', 'CONSTRUCTOR',
    'DESTRUCTOR', 'DIV', 'DO', 'DOWNTO', 'ELSE', 'END', 'EXCEPT', 'EXPORTS',
    'FILE', 'FINALIZATION', 'FINALLY', 'FOR', 'FUNCTION', 'GOTO', 'IF',
    'IMPLEMENTATION', 'IN', 'INHERITED', 'INITIALIZATION', 'INLINE', 'INTERFACE',
    'LABEL', 'LIBRARY', 'MOD', 'NIL', 'NOT', 'OBJECT', 'OF', 'OR', 'PACKED',
    'PROCEDURE', 'PROGRAM', 'PROPERTY', 'RAISE', 'RECORD', 'REPEAT',
    'RESOURCESTRING', 'SET', 'SHL', 'SHR', 'STRING', 'THEN', 'THREADVAR', 'TO',
    'TRY', 'TYPE', 'UNIT', 'UNTIL', 'USES', 'VAR', 'WHILE', 'WITH', 'XOR');
  kwAND = 1; kwARRAY = 2; kwASM = 3; kwBEGIN = 4; kwCASE = 5; kwCLASS = 6;
  kwCONST = 7; kwCONSTRUCTOR = 8; kwDESTRUCTOR = 9; kwDIV = 10; kwDO = 11;
  kwDOWNTO = 12; kwELSE = 13; kwEND = 14; kwEXCEPT = 15; kwEXPORTS = 16;
  kwFILE = 17; kwFINALIZATION = 18; kwFINALLY = 19; kwFOR = 20; kwFUNCTION = 21;
  kwGOTO = 22; kwIF = 23; kwIMPLEMENTATION = 24; kwIN = 25; kwINHERITED = 26;
  kwINITIALIZATION = 27; kwINLINE = 28; kwINTERFACE = 29; kwLABEL = 30;
  kwLIBRARY = 31; kwMOD = 32; kwNIL = 33; kwNOT = 34; kwOBJECT = 35; kwOF = 36;
  kwOR = 37; kwPACKED = 38; kwPROCEDURE = 39; kwPROGRAM = 40; kwPROPERTY = 41;
  kwRAISE = 42; kwRECORD = 43; kwREPEAT = 44; kwRESOURCESTRING = 45; kwSET = 46;
  kwSHL = 47; kwSHR = 48; kwSTRING = 49; kwTHEN = 50; kwTHREADVAR = 51; kwTO = 52;
  kwTRY = 53; kwTYPE = 54; kwUNIT = 55; kwUNTIL = 56; kwUSES = 57; kwVAR = 58;
  kwWHILE = 59; kwWITH = 60; kwXOR = 61;

  { arret de Walk (expression d'une declaration) }
  wsSemi = 1; wsEq = 2; wsParen = 4; wsBrack = 8; wsComma = 16; wsColon = 32;
  wsDo = 64; wsOf = 128;

Type
  TBSym = Record
    Name, Scope : LongInt;
    Kind, Flags : Byte;
    FileI : Word;
    Line : LongInt;
    HNext, NNext : LongInt;
    TypeSym, TypeNm, Info : LongInt;
    RefHead, RefTail, RefCnt : LongInt;
    First, Last, Next : LongInt;
    Col, Vis : Word;
  End;
  PBSym = ^TBSym;

  TBRef = Record
    Next, Line : LongInt;
    FileI : Word;
    Col, RK : Byte;
  End;
  PBRef = ^TBRef;

  TBName = Record
    S, HNext, First : LongInt;
  End;
  PBName = ^TBName;

  TBTok = Record
    K, Kw : Byte;
    FileI : Word;
    Line, Col : LongInt;
    S, U : String[63];
  End;

  TLxInc = Record
    T : TText;
    Own : Boolean;
    FileI, L, P : LongInt;
  End;

  TLxState = Record
    Inc : Array[0..7] Of TLxInc;
    Dep : LongInt;
    Ln : String;
    CondA : Array[0..47] Of Byte;
    CondN : LongInt;
    DefA : Array[0..MaxBDef - 1] Of LongInt;   { noms (index) }
    DefN : LongInt;
    Delphi, Nest : Boolean;
    Tk, Pk : TBTok;
    HasPk : Boolean;
    Cap : String;
    CapOn : Boolean;
    AfterOp : Boolean;
  End;

  TPsState = Record
    Module : LongInt;
    Scope : Array[0..31] Of LongInt;
    NScope : LongInt;
    WithT, WithD : Array[0..31] Of LongInt;
    WithB : Array[0..31] Of Boolean;
    NWith : LongInt;
    Uses0 : Array[0..255] Of LongInt;
    NUses : LongInt;
    InIntf : Boolean;
    Vis : LongInt;
    LastT, LastU : LongInt;
    InhNext, InAsm, PrevOp : Boolean;
    CommaT : LongInt;
    PendS, PendNm : Array[0..63] Of LongInt;
    PendT : Array[0..63] Of TBTok;
    NPend : LongInt;
  End;

Var
  BSymCh, BRefCh, BNmCh : Array[0..MaxBrCh - 1] Of LongInt;
  BNSym, BNRef, BNNm : LongInt;
  BNmHash, BSyHash : LongInt;
  BPoolCh : Array[0..MaxPoolCh - 1] Of LongInt;
  BNPool, BPoolUsed : LongInt;
  BFiles : TText;
  BFMod, BFLines, BFKind : Array[0..MaxBFile - 1] Of LongInt;
  BNFile : LongInt;
  BDepFrom, BDepTo, BDepLine : Array[0..MaxBDep - 1] Of LongInt;
  BDepFile : Array[0..MaxBDep - 1] Of Word;
  BDepImpl : Array[0..MaxBDep - 1] Of Boolean;
  BNDep : LongInt;
  BQMod, BQFile, BQLine, BQCol : Array[0..MaxBQueue - 1] Of LongInt;
  BQCond : TText;
  BQDefP, BQDefN : Array[0..MaxBQueue - 1] Of LongInt;
  BQDelphi, BQNest : Array[0..MaxBQueue - 1] Of Boolean;
  BNQ, BQPos : LongInt;
  BReady, BFull, BAlloc : Boolean;
  BMainFile : String;
  BDbg : Boolean;              { /TRACE : fichiers et lignes de l'analyse sur COM1 }
  BDbgFile : String;           { /TRACE:NOM : chaque ligne des fichiers NOM... }
  BMainDir : String;
  BMainSym : LongInt;
  BSystem, BImplDos, BStrType : LongInt;
  BLines, BUnres, BTime, BEdits, BMissing : LongInt;
  BLastDraw : LongInt;
  BBaseDefs : String;
  Lx : TLxState;
  Ps : TPsState;
  NmSelf, NmResult, NmPrivate, NmPublic, NmProtected, NmPublished, NmStrict : LongInt;

Procedure BrProgress(Final : Boolean); Forward;

{ ---- memoire : blocs ---- }

Function BAllocCh(Size : LongInt) : LongInt;
Var A : LongInt;
Begin
  A := MemAlloc(Size);
  If A = 0 Then BFull := True;
  BAllocCh := A;
End;

Function BSym(I : LongInt) : PBSym; Register;
Begin
  BSym := Pointer(BSymCh[I Shr BrChSh] + (I And BrChMask) * SizeOf(TBSym));
End;

Function BRef(I : LongInt) : PBRef; Register;
Begin
  BRef := Pointer(BRefCh[I Shr BrChSh] + (I And BrChMask) * SizeOf(TBRef));
End;

Function BName(I : LongInt) : PBName; Register;
Begin
  BName := Pointer(BNmCh[I Shr BrChSh] + (I And BrChMask) * SizeOf(TBName));
End;

{ texte dans le pool (chaine Pascal) ; 0 si la memoire manque }
Function BPoolStr(Const S : String) : LongInt;
Var N, A : LongInt; P : PStr;
Begin
  BPoolStr := 0;
  N := Length(S) + 1;
  If (BNPool = 0) Or (BPoolUsed + N > PoolChunk) Then
  Begin
    If BNPool >= MaxPoolCh Then Exit;
    A := BAllocCh(PoolChunk);
    If A = 0 Then Exit;
    BPoolCh[BNPool] := A;
    Inc(BNPool);
    BPoolUsed := 0;
  End;
  A := BPoolCh[BNPool - 1] + BPoolUsed;
  P := Pointer(A);
  Move(S, P^, N);
  BPoolUsed := BPoolUsed + N;
  BPoolStr := A;
End;

Function BPStr(A : LongInt) : String;
Var P : PStr;
Begin
  If A = 0 Then BPStr := ''
  Else
  Begin
    P := Pointer(A);
    BPStr := P^;
  End;
End;

{ ---- noms internes ---- }

Function NmHash(Const U : String) : LongInt;
Var H, K : LongInt;
Begin
  H := 5381;
  For K := 1 To Length(U) Do H := ((H Shl 5) + H + Ord(U[K])) And $FFFFFF;
  NmHash := H And (NmHashN - 1);
End;

{ numero du nom U (en majuscules) ; Add : le creer (texte S) }
Function NmFind(Const S, U : String; Add : Boolean) : LongInt;
Var H, I, A : LongInt; P : PBName; Q : PLong;
Begin
  NmFind := 0;
  If U = '' Then Exit;
  H := NmHash(U);
  Q := Pointer(BNmHash + H * SizeOf(LongInt));
  I := Q^;
  While I <> 0 Do
  Begin
    P := BName(I);
    A := P^.S;
    If BPStr(A + RdB(A) + 1) = U Then
    Begin
      NmFind := I;
      Exit;
    End;
    I := P^.HNext;
  End;
  If Not Add Or BFull Then Exit;
  If (BNNm And BrChMask) = 0 Then
  Begin
    If (BNNm Shr BrChSh) >= MaxBrCh Then
    Begin
      BFull := True;
      Exit;
    End;
    A := BAllocCh(BrCh * SizeOf(TBName));
    If A = 0 Then Exit;
    BNmCh[BNNm Shr BrChSh] := A;
  End;
  A := BPoolStr(S);
  If A = 0 Then Exit;
  If BPoolStr(U) = 0 Then Exit;
  I := BNNm;
  Inc(BNNm);
  P := BName(I);
  P^.S := A;
  P^.HNext := Q^;
  P^.First := 0;
  Q^ := I;
  NmFind := I;
End;

Function NmText(I : LongInt) : String;
Begin
  If (I <= 0) Or (I >= BNNm) Then NmText := '' Else NmText := BPStr(BName(I)^.S);
End;

Function NmOf(Const S : String) : LongInt;
Begin
  NmOf := NmFind(S, UpStr(S), True);
End;

{ ---- symboles ---- }

Function SyBucket(Scope, Nm : LongInt) : LongInt; Register;
Begin
  SyBucket := BSyHash + (((Nm * 31) + (Scope * 131)) And (SyHashN - 1)) * SizeOf(LongInt);
End;

Function SyFind(Scope, Nm : LongInt) : LongInt; Register;
Var I : LongInt; P : PBSym;
Begin
  SyFind := 0;
  If Nm = 0 Then Exit;
  I := RdL(SyBucket(Scope, Nm));
  While I <> 0 Do
  Begin
    P := BSym(I);
    If (P^.Name = Nm) And (P^.Scope = Scope) Then
    Begin
      SyFind := I;
      Exit;
    End;
    I := P^.HNext;
  End;
End;

Function NewSym(Nm, Scope, Kind : LongInt; Var T : TBTok) : LongInt;
Var I, A : LongInt; P, Q : PBSym;
Begin
  NewSym := 0;
  If BFull Then Exit;
  If (BNSym And BrChMask) = 0 Then
  Begin
    If (BNSym Shr BrChSh) >= MaxBrCh Then
    Begin
      BFull := True;
      Exit;
    End;
    A := BAllocCh(BrCh * SizeOf(TBSym));
    If A = 0 Then Exit;
    BSymCh[BNSym Shr BrChSh] := A;
  End;
  I := BNSym;
  Inc(BNSym);
  P := BSym(I);
  FillChar(P^, SizeOf(TBSym), 0);
  P^.Name := Nm;
  P^.Scope := Scope;
  P^.Kind := Kind;
  P^.FileI := T.FileI;
  P^.Line := T.Line;
  P^.Col := T.Col;
  P^.Vis := Ps.Vis;
  If Nm <> 0 Then
  Begin
    A := SyBucket(Scope, Nm);
    P^.HNext := RdL(A);
    WrL(A, I);
    P^.NNext := BName(Nm)^.First;
    BName(Nm)^.First := I;
  End
  Else P^.Flags := sfAnon;
  If (I > 0) And (Scope >= 0) And (Scope < I) Then
  Begin
    Q := BSym(Scope);
    If Q^.Last = 0 Then Q^.First := I Else BSym(Q^.Last)^.Next := I;
    Q^.Last := I;
  End;
  NewSym := I;
End;

Procedure AddRef(S : LongInt; Var T : TBTok; RK : LongInt);
Var I, A : LongInt; P : PBSym; R : PBRef;
Begin
  If (S <= 0) Or BFull Or (T.FileI = 0) Then Exit;
  If (BNRef And BrChMask) = 0 Then
  Begin
    If (BNRef Shr BrChSh) >= MaxBrCh Then
    Begin
      BFull := True;
      Exit;
    End;
    A := BAllocCh(BrCh * SizeOf(TBRef));
    If A = 0 Then Exit;
    BRefCh[BNRef Shr BrChSh] := A;
  End;
  I := BNRef;
  Inc(BNRef);
  R := BRef(I);
  R^.Next := 0;
  R^.Line := T.Line;
  R^.FileI := T.FileI;
  If T.Col > 255 Then R^.Col := 255 Else R^.Col := T.Col;
  R^.RK := RK;
  P := BSym(S);
  If P^.RefTail = 0 Then P^.RefHead := I Else BRef(P^.RefTail)^.Next := I;
  P^.RefTail := I;
  Inc(P^.RefCnt);
End;

Function IsTypeKind(K : LongInt) : Boolean; Register;
Begin
  IsTypeKind := (K = skType) Or (K = skRecord) Or (K = skObject) Or (K = skClass);
End;

Function IsRoutineKind(K : LongInt) : Boolean; Register;
Begin
  IsRoutineKind := (K >= skProc) And (K <= skDtor);
End;

Function IsModuleKind(K : LongInt) : Boolean; Register;
Begin
  IsModuleKind := (K = skProgram) Or (K = skUnit) Or (K = skLibrary);
End;

{ enregistrement, objet ou classe d'un type (suit les alias, les
  pointeurs et les tableaux) ; 0 si aucun }
Function RecOf(T : LongInt) : LongInt; Register;
Var N, X : LongInt; P : PBSym;
Begin
  RecOf := 0;
  N := 0;
  While (T > 0) And (T < BNSym) And (N < 16) Do
  Begin
    P := BSym(T);
    If (P^.Kind = skRecord) Or (P^.Kind = skObject) Or (P^.Kind = skClass) Then
    Begin
      RecOf := T;
      Exit;
    End;
    If (P^.TypeSym = 0) And (P^.TypeNm <> 0) Then
    Begin
      { pointeur vers un type declare plus loin : resolu maintenant }
      X := SyFind(P^.Scope, P^.TypeNm);
      If X = 0 Then X := SyFind(BSystem, P^.TypeNm);
      P^.TypeSym := X;
      P^.TypeNm := 0;
    End;
    If P^.TypeSym = T Then Exit;
    T := P^.TypeSym;
    Inc(N);
  End;
End;

{ ancetre d'un objet ou d'une classe }
Function AncOf(O : LongInt) : LongInt; Register;
Begin
  AncOf := 0;
  O := RecOf(O);
  If O > 0 Then
    If BSym(O)^.Kind <> skRecord Then AncOf := RecOf(BSym(O)^.TypeSym);
End;

{ membre Nm d'un type (champs, methodes, puis ceux des ancetres) }
Function MemberLookup(T, Nm : LongInt) : LongInt; Register;
Var R, S, N : LongInt;
Begin
  MemberLookup := 0;
  R := RecOf(T);
  N := 0;
  While (R > 0) And (N < 32) Do
  Begin
    S := SyFind(R, Nm);
    If S > 0 Then
    Begin
      MemberLookup := S;
      Exit;
    End;
    R := AncOf(R);
    Inc(N);
  End;
End;

{ type d'une operande (pour A.B, A^.B, A[I].B, F(X).B) }
Function TypeOfSym(S : LongInt) : LongInt; Register;
Var P : PBSym;
Begin
  TypeOfSym := 0;
  If S <= 0 Then Exit;
  P := BSym(S);
  If IsTypeKind(P^.Kind) Then TypeOfSym := S
  Else If P^.Kind = skCtor Then TypeOfSym := P^.Scope
  Else TypeOfSym := P^.TypeSym;
End;

Procedure SetLast(S : LongInt);
Begin
  Ps.LastU := 0;
  Ps.LastT := 0;
  Ps.PrevOp := S > 0;
  If S <= 0 Then Exit;
  If IsModuleKind(BSym(S)^.Kind) Then Ps.LastU := S
  Else Ps.LastT := TypeOfSym(S);
End;

{ symbole de l'interface d'une unite (ou de tout le module en cours) }
Function SyFindIntf(U, Nm : LongInt) : LongInt;
Var S : LongInt;
Begin
  S := SyFind(U, Nm);
  If (S > 0) And (U <> Ps.Module) Then
    If (BSym(S)^.Flags And (sfIntf Or sfStd)) = 0 Then S := 0;
  SyFindIntf := S;
End;

{ objet dont la methode en cours est membre }
Function CurObj : LongInt;
Var K, U : LongInt;
Begin
  CurObj := 0;
  For K := Ps.NScope - 1 DownTo 1 Do
  Begin
    U := Ps.Scope[K];
    If (BSym(U)^.Kind = skObject) Or (BSym(U)^.Kind = skClass) Or (BSym(U)^.Kind = skRecord) Then
    Begin
      CurObj := U;
      Exit;
    End;
    U := BSym(U)^.Scope;
    If (U > 0) And ((BSym(U)^.Kind = skObject) Or (BSym(U)^.Kind = skClass) Or (BSym(U)^.Kind = skRecord)) Then
    Begin
      CurObj := U;
      Exit;
    End;
  End;
End;

{ resolution d'un identificateur au point courant }
Function Resolve(Nm : LongInt) : LongInt;
Var K, S, U : LongInt;
Begin
  Resolve := 0;
  If Nm = 0 Then Exit;
  For K := Ps.NWith - 1 DownTo 0 Do
    If Ps.WithT[K] > 0 Then
    Begin
      S := MemberLookup(Ps.WithT[K], Nm);
      If S > 0 Then
      Begin
        Resolve := S;
        Exit;
      End;
    End;
  For K := Ps.NScope - 1 DownTo 1 Do
  Begin
    U := Ps.Scope[K];
    If (BSym(U)^.Kind = skObject) Or (BSym(U)^.Kind = skClass) Or (BSym(U)^.Kind = skRecord) Then
      S := MemberLookup(U, Nm)
    Else
    Begin
      S := SyFind(U, Nm);
      If S = 0 Then
      Begin
        U := BSym(U)^.Scope;
        If (U > 0) And ((BSym(U)^.Kind = skObject) Or (BSym(U)^.Kind = skClass) Or (BSym(U)^.Kind = skRecord)) Then
          S := MemberLookup(U, Nm);
      End;
    End;
    If S > 0 Then
    Begin
      Resolve := S;
      Exit;
    End;
  End;
  S := SyFind(Ps.Module, Nm);
  If S > 0 Then
  Begin
    Resolve := S;
    Exit;
  End;
  For K := Ps.NUses - 1 DownTo 0 Do
  Begin
    S := SyFindIntf(Ps.Uses0[K], Nm);
    If S > 0 Then
    Begin
      Resolve := S;
      Exit;
    End;
  End;
  S := SyFind(BSystem, Nm);
  { OS2PC : les routines de l'unite Dos sont connues sans Uses }
  If (S = 0) And (BImplDos > 0) Then S := SyFind(BImplDos, Nm);
  If S = 0 Then S := SyFind(0, Nm);
  Resolve := S;
End;

{ ---- fichiers du projet ---- }

Function BFileName(I : LongInt) : String;
Begin
  BFileName := TxGet(BFiles, I);
End;

Function BFileIndex(N : String) : LongInt;
Var K : LongInt; U : String;
Begin
  U := UpStr(N);
  For K := 1 To BNFile - 1 Do
    If UpStr(TxGet(BFiles, K)) = U Then
    Begin
      BFileIndex := K;
      Exit;
    End;
  BFileIndex := 0;
  If BNFile >= MaxBFile Then Exit;
  TxAdd(BFiles, N);
  BFMod[BNFile] := 0; BFLines[BNFile] := 0; BFKind[BNFile] := 0;
  BFileIndex := BNFile;
  Inc(BNFile);
End;

{ texte d'un fichier : celui de l'editeur s'il y est ouvert }
Function BLoadText(N : String; Var T : TText; Var Own : Boolean) : Boolean;
Var D : LongInt;
Begin
  BLoadText := False;
  D := DocOfFile(N);
  If D > 0 Then
  Begin
    T := Docs[D].T;
    Own := False;
    BLoadText := True;
    Exit;
  End;
  TxInit(T);
  Own := True;
  If Not FileExists(N) Then Exit;
  If LoadText(N, T) < 0 Then
  Begin
    TxClear(T);
    Exit;
  End;
  BLoadText := True;
End;

{ fichier N cherche dans le repertoire Here, puis dans les repertoires
  de la liste Dirs (separes par ;), puis le principal et le courant }
Function BFindFile1(N, Here, Dirs : String) : String;
Var P : LongInt; D : String;
Begin
  BFindFile1 := '';
  If (Pos(':', N) > 0) Or ((N <> '') And (N[1] = '\')) Then
  Begin
    If FileExists(N) Then BFindFile1 := FullPath(N);
    Exit;
  End;
  If (Here <> '') And FileExists(AddSlash(Here) + N) Then
  Begin
    BFindFile1 := FullPath(AddSlash(Here) + N);
    Exit;
  End;
  While Dirs <> '' Do
  Begin
    P := Pos(';', Dirs);
    If P = 0 Then P := Length(Dirs) + 1;
    D := Trim(Copy(Dirs, 1, P - 1));
    Delete(Dirs, 1, P);
    If (D <> '') And FileExists(AddSlash(D) + N) Then
    Begin
      BFindFile1 := FullPath(AddSlash(D) + N);
      Exit;
    End;
  End;
  If (BMainDir <> '') And FileExists(AddSlash(BMainDir) + N) Then
  Begin
    BFindFile1 := FullPath(AddSlash(BMainDir) + N);
    Exit;
  End;
  If FileExists(N) Then BFindFile1 := FullPath(N);
End;

{ un chemin absolu (\Source\Projet\Library\X.INC) ou relatif introuvable
  est cherche sans ses premiers repertoires (Library\X.INC, puis X.INC) }
Function BFindFile(N, Here, Dirs : String) : String;
Var F : String; P : LongInt;
Begin
  F := BFindFile1(N, Here, Dirs);
  P := Pos(':', N);
  If P > 0 Then Delete(N, 1, P);
  While (F = '') And (Pos('\', N) > 0) Do
  Begin
    Delete(N, 1, Pos('\', N));
    If N <> '' Then F := BFindFile1(N, Here, Dirs);
  End;
  BFindFile := F;
End;

{ ---- analyseur lexical ---- }

Function KwIndex(Const U : String) : LongInt;
Var A, B, M : LongInt;
Begin
  KwIndex := 0;
  If (Length(U) < 2) Or (Length(U) > 14) Then Exit;
  A := 1; B := NKw;
  While A <= B Do
  Begin
    M := (A + B) Div 2;
    If KwList[M] = U Then
    Begin
      KwIndex := M;
      Exit;
    End;
    If KwList[M] < U Then A := M + 1 Else B := M - 1;
  End;
End;

{ mots reserves seulement en mode Delphi / ObjFPC (directive $MODE) }
Function DelphiOnlyKw(K : LongInt) : Boolean; Register;
Begin
  DelphiOnlyKw := (K = kwCLASS) Or (K = kwEXCEPT) Or (K = kwFINALIZATION) Or (K = kwFINALLY) Or
                  (K = kwINITIALIZATION) Or (K = kwPROPERTY) Or (K = kwRAISE) Or
                  (K = kwRESOURCESTRING) Or (K = kwTHREADVAR) Or (K = kwTRY);
End;

Function LxActive : Boolean;
Begin
  LxActive := (Lx.CondN = 0) Or ((Lx.CondA[Lx.CondN - 1] And 1) <> 0);
End;

Function LxDefined(Const N : String) : Boolean;
Var X, K : LongInt;
Begin
  LxDefined := False;
  X := NmFind(N, UpStr(N), False);
  If X = 0 Then Exit;
  For K := 0 To Lx.DefN - 1 Do
    If Lx.DefA[K] = X Then
    Begin
      LxDefined := True;
      Exit;
    End;
End;

Procedure LxDefine(N : String; On : Boolean);
Var X, K : LongInt;
Begin
  N := Trim(N);
  If N = '' Then Exit;
  X := NmOf(N);
  For K := 0 To Lx.DefN - 1 Do
    If Lx.DefA[K] = X Then
    Begin
      If Not On Then
      Begin
        Lx.DefA[K] := Lx.DefA[Lx.DefN - 1];
        Dec(Lx.DefN);
      End;
      Exit;
    End;
  If On And (Lx.DefN < MaxBDef) Then
  Begin
    Lx.DefA[Lx.DefN] := X;
    Inc(Lx.DefN);
  End;
End;

{ symboles de depart (liste separee par des espaces) }
Procedure LxBaseDefs;
Var S : String; P : LongInt;
Begin
  Lx.DefN := 0;
  S := BBaseDefs + ' ';
  While S <> '' Do
  Begin
    P := Pos(' ', S);
    LxDefine(Copy(S, 1, P - 1), True);
    Delete(S, 1, P);
  End;
End;

Procedure LxPush(Act : Boolean);
Var B : LongInt;
Begin
  If Lx.CondN >= 48 Then Exit;
  B := 0;
  If LxActive Then B := 4;
  If Act And (B = 4) Then B := B Or 3;
  Lx.CondA[Lx.CondN] := B;
  Inc(Lx.CondN);
End;

Function LxSwitch(C : Char) : Boolean;
Begin
  Case UpCase(C) Of
    'A' : LxSwitch := SwA;  'B' : LxSwitch := SwB;  'D' : LxSwitch := SwD;
    'E' : LxSwitch := SwE;  'G' : LxSwitch := SwG;  'I' : LxSwitch := SwI;
    'L' : LxSwitch := SwL;  'N' : LxSwitch := SwN;  'P' : LxSwitch := SwP;
    'Q' : LxSwitch := SwQ;  'R' : LxSwitch := SwR;  'S' : LxSwitch := SwS;
    'T' : LxSwitch := SwT;  'V' : LxSwitch := SwV;  'X' : LxSwitch := SwX;
  Else
    LxSwitch := False;
  End;
End;

{ directive $IF : DEFINED(X), NOT, AND, OR ; un autre terme est faux }
Function LxEvalIf(E : String) : Boolean;
Var R, V, Neg, HaveOp, OpAnd : Boolean; P, Q : LongInt; W : String;
Begin
  E := UpStr(E) + ' ';
  R := False; HaveOp := False; OpAnd := False; Neg := False;
  P := 1;
  While P <= Length(E) Do
  Begin
    While (P <= Length(E)) And ((E[P] = ' ') Or (E[P] = '(') Or (E[P] = ')')) Do Inc(P);
    If P > Length(E) Then Break;
    Q := P;
    While (Q <= Length(E)) And (IsIdCh(E[Q])) Do Inc(Q);
    If Q = P Then
    Begin
      Inc(P);
      Continue;
    End;
    W := Copy(E, P, Q - P);
    P := Q;
    If W = 'NOT' Then Neg := Not Neg
    Else If W = 'AND' Then OpAnd := True
    Else If W = 'OR' Then OpAnd := False
    Else
    Begin
      V := False;
      If W = 'DEFINED' Then
      Begin
        While (P <= Length(E)) And ((E[P] = ' ') Or (E[P] = '(')) Do Inc(P);
        Q := P;
        While (Q <= Length(E)) And IsIdCh(E[Q]) Do Inc(Q);
        V := LxDefined(Copy(E, P, Q - P));
        P := Q;
      End
      Else If W = 'TRUE' Then V := True;
      If Neg Then V := Not V;
      Neg := False;
      If Not HaveOp Then R := V
      Else If OpAnd Then R := R And V
      Else R := R Or V;
      HaveOp := True;
    End;
  End;
  LxEvalIf := R;
End;

Procedure LxInclude(N : String); Forward;

{ directive $... (B = texte apres le $) }
Procedure LxDirective(B : String);
Var P : LongInt; W, A : String; Act : Boolean;
Begin
  P := 1;
  While (P <= Length(B)) And (UpCase(B[P]) >= 'A') And (UpCase(B[P]) <= 'Z') Do Inc(P);
  W := UpStr(Copy(B, 1, P - 1));
  A := Trim(Copy(B, P, 255));
  { premier mot de l'argument }
  If (W = 'IFDEF') Or (W = 'IFNDEF') Or (W = 'IFOPT') Or (W = 'IF') Then
  Begin
    P := Pos(' ', A);
    If (W <> 'IF') And (P > 0) Then A := Copy(A, 1, P - 1);
    If Not LxActive Then LxPush(False)
    Else If W = 'IFDEF' Then LxPush(LxDefined(A))
    Else If W = 'IFNDEF' Then LxPush(Not LxDefined(A))
    Else If W = 'IFOPT' Then
    Begin
      Act := False;
      If Length(A) >= 2 Then Act := LxSwitch(A[1]) = (A[2] = '+');
      LxPush(Act);
    End
    Else LxPush(LxEvalIf(A));
    Exit;
  End;
  If (W = 'ELSE') Or (W = 'ELSEIF') Or (W = 'ELIF') Then
  Begin
    If Lx.CondN = 0 Then Exit;
    P := Lx.CondA[Lx.CondN - 1];
    If ((P And 4) = 0) Or ((P And 2) <> 0) Then Lx.CondA[Lx.CondN - 1] := P And $FE
    Else
    Begin
      Act := True;
      If W <> 'ELSE' Then Act := LxEvalIf(A);
      If Act Then Lx.CondA[Lx.CondN - 1] := P Or 3;
    End;
    Exit;
  End;
  If (W = 'ENDIF') Or (W = 'IFEND') Then
  Begin
    If Lx.CondN > 0 Then Dec(Lx.CondN);
    Exit;
  End;
  If Not LxActive Then Exit;
  P := Pos(' ', A);
  If P > 0 Then A := Copy(A, 1, P - 1);
  If W = 'DEFINE' Then LxDefine(A, True)
  Else If W = 'UNDEF' Then LxDefine(A, False)
  Else If W = 'MODE' Then
  Begin
    A := UpStr(A);
    Lx.Delphi := (A = 'OBJFPC') Or (A = 'DELPHI');
    Lx.Nest := (A = 'OBJFPC') Or (A = 'FPC');
  End
  Else If ((W = 'I') Or (W = 'INCLUDE')) And (A <> '') And (A[1] <> '+') And (A[1] <> '-') Then
  Begin
    If (A[1] = '''') Then
    Begin
      Delete(A, 1, 1);
      P := Pos('''', A);
      If P > 0 Then A := Copy(A, 1, P - 1);
    End;
    LxInclude(A);
  End;
End;

Procedure LxSetLine;
Begin
  Lx.Ln := TxGet(Lx.Inc[Lx.Dep].T, Lx.Inc[Lx.Dep].L);
  Inc(BLines);
End;

{ ligne suivante (fin d'une inclusion : on revient au fichier qui
  l'inclut) ; faux a la fin du fichier principal }
Function LxNextLine : Boolean;
Begin
  LxNextLine := False;
  Repeat
    Inc(Lx.Inc[Lx.Dep].L);
    Lx.Inc[Lx.Dep].P := 1;
    If Lx.Inc[Lx.Dep].L < Lx.Inc[Lx.Dep].T.N Then
    Begin
      LxSetLine;
      LxNextLine := True;
      If (BLines And 1023) = 0 Then BrProgress(False);
      If BDbg And (BDbgFile <> '') And (Pos(BDbgFile, UpStr(NameOf(BFileName(Lx.Inc[Lx.Dep].FileI)))) = 1) Then
        Log('    ' + IStr(Lx.Inc[Lx.Dep].L + 1) + ':' + Copy(Lx.Ln, 1, 60));
      If BDbg And ((BLines And 255) = 0) Then
        Log('  ' + NameOf(BFileName(Lx.Inc[Lx.Dep].FileI)) + '(' + IStr(Lx.Inc[Lx.Dep].L + 1) + ') ' + IStr(BNSym) + ' symboles');
      Exit;
    End;
    If Lx.Dep = 0 Then
    Begin
      Lx.Ln := '';
      Exit;
    End;
    If Lx.Inc[Lx.Dep].Own Then TxClear(Lx.Inc[Lx.Dep].T);
    Dec(Lx.Dep);
    Lx.Ln := TxGet(Lx.Inc[Lx.Dep].T, Lx.Inc[Lx.Dep].L);
    If Lx.Inc[Lx.Dep].P <= Length(Lx.Ln) + 1 Then
    Begin
      LxNextLine := True;
      Exit;
    End;
  Until False;
End;

Procedure LxInclude(N : String);
Var F : String; I : LongInt;
Begin
  If Lx.Dep >= 7 Then Exit;
  If ExtOf(N) = '' Then N := N + '.PAS';
  F := BFindFile(N, DirOf(BFileName(Lx.Inc[Lx.Dep].FileI)), DirInc);
  If BDbg Then Log('  inclusion ' + N + ' -> ' + F);
  If F = '' Then Exit;
  I := BFileIndex(F);
  If I = 0 Then Exit;
  Inc(Lx.Dep);
  If Not BLoadText(F, Lx.Inc[Lx.Dep].T, Lx.Inc[Lx.Dep].Own) Then
  Begin
    Dec(Lx.Dep);
    Exit;
  End;
  BFKind[I] := 1;
  BFMod[I] := Ps.Module;
  BFLines[I] := Lx.Inc[Lx.Dep].T.N;
  Lx.Inc[Lx.Dep].FileI := I;
  Lx.Inc[Lx.Dep].L := 0;
  Lx.Inc[Lx.Dep].P := 1;
  { le texte de la ligne en cours (apres la directive) reprend au retour }
  Lx.Ln := TxGet(Lx.Inc[Lx.Dep].T, 0);
  Inc(BLines);
  If Lx.Inc[Lx.Dep].T.N = 0 Then Lx.Ln := '';
End;

{ commentaire entre accolades ou (* *) : saute jusqu'a la fin (Dir : directive) }
Procedure LxComment(Close2 : Boolean);
Var P, Q, Lev : LongInt; Dir : Boolean; B : String; Done : Boolean;
Begin
  P := Lx.Inc[Lx.Dep].P;
  Lev := 0;
  Dir := (P <= Length(Lx.Ln)) And (Lx.Ln[P] = '$');
  B := '';
  Done := False;
  Repeat
    If Close2 Then
    Begin
      Q := P;
      While (Q < Length(Lx.Ln)) And Not ((Lx.Ln[Q] = '*') And (Lx.Ln[Q + 1] = ')')) Do Inc(Q);
      If (Q < Length(Lx.Ln)) Then
      Begin
        If Dir Then B := B + Copy(Lx.Ln, P, Q - P);
        Lx.Inc[Lx.Dep].P := Q + 2;
        Done := True;
      End;
    End
    Else
    Begin
      Q := P;
      While (Q <= Length(Lx.Ln)) And ((Lx.Ln[Q] <> '}') Or (Lev > 0)) Do
      Begin
        { modes FPC et OBJFPC : accolades imbriquees }
        If Lx.Nest And Not Dir Then
          If Lx.Ln[Q] = '{' Then Inc(Lev)
          Else If Lx.Ln[Q] = '}' Then Dec(Lev);
        Inc(Q);
      End;
      If Q <= Length(Lx.Ln) Then
      Begin
        If Dir Then B := B + Copy(Lx.Ln, P, Q - P);
        Lx.Inc[Lx.Dep].P := Q + 1;
        Done := True;
      End;
    End;
    If Not Done Then
    Begin
      If Dir And (Length(B) < 200) Then B := B + Copy(Lx.Ln, P, 255) + ' ';
      If Not LxNextLine Then
      Begin
        Lx.Inc[Lx.Dep].P := Length(Lx.Ln) + 1;
        Done := True;
      End;
      P := 1;
    End;
  Until Done;
  If Dir Then LxDirective(Copy(B, 2, 255));
End;

{ jeton brut suivant dans Lx.Tk (les regions inactives sont sautees) }
Procedure LxScan;
Var P, Q, L : LongInt; C, C2 : Char; S : String;
Begin
  Repeat
    P := Lx.Inc[Lx.Dep].P;
    L := Length(Lx.Ln);
    While (P <= L) And ((Lx.Ln[P] = ' ') Or (Lx.Ln[P] = #9) Or (Lx.Ln[P] = #12) Or (Lx.Ln[P] = #26)) Do Inc(P);
    If P > L Then
    Begin
      If Not LxNextLine Then
      Begin
        Lx.Tk.K := tkEOF;
        Lx.Tk.Kw := 0;
        Lx.Tk.S := '';
        Lx.Tk.U := '';
        Exit;
      End;
      Continue;
    End;
    Lx.Inc[Lx.Dep].P := P;
    C := Lx.Ln[P];
    If P < L Then C2 := Lx.Ln[P + 1] Else C2 := #0;
    { commentaires }
    If C = '{' Then
    Begin
      Lx.Inc[Lx.Dep].P := P + 1;
      LxComment(False);
      Continue;
    End;
    If (C = '(') And (C2 = '*') Then
    Begin
      Lx.Inc[Lx.Dep].P := P + 2;
      LxComment(True);
      Continue;
    End;
    If (C = '/') And (C2 = '/') Then
    Begin
      Lx.Inc[Lx.Dep].P := L + 1;
      Continue;
    End;
    Lx.Tk.FileI := Lx.Inc[Lx.Dep].FileI;
    Lx.Tk.Line := Lx.Inc[Lx.Dep].L + 1;
    Lx.Tk.Col := P;
    Lx.Tk.Kw := 0;
    Q := P;
    If (C = '@') And Ps.InAsm And (IsIdStart(C2) Or (C2 = '@')) Then
    Begin
      { etiquette locale de l'assembleur : @Fin, @@1 }
      Q := P + 1;
      While (Q <= L) And (IsIdCh(Lx.Ln[Q]) Or (Lx.Ln[Q] = '@')) Do Inc(Q);
      Lx.Tk.K := tkNum;
      Lx.Tk.S := Copy(Lx.Ln, P, MinI(Q - P, 63));
      Lx.Tk.U := Lx.Tk.S;
    End
    Else If IsIdStart(C) Or ((C = '&') And (P < L) And IsIdStart(C2)) Then
    Begin
      If C = '&' Then Inc(P);
      Q := P;
      While (Q <= L) And IsIdCh(Lx.Ln[Q]) Do Inc(Q);
      S := Copy(Lx.Ln, P, Q - P);
      Lx.Tk.S := S;
      Lx.Tk.U := UpStr(Lx.Tk.S);
      Lx.Tk.K := tkId;
      If C <> '&' Then
      Begin
        Lx.Tk.Kw := KwIndex(Lx.Tk.U);
        If (Lx.Tk.Kw <> 0) And Not Lx.Delphi And DelphiOnlyKw(Lx.Tk.Kw) Then Lx.Tk.Kw := 0;
        If Lx.Tk.Kw <> 0 Then Lx.Tk.K := tkKw;
      End;
    End
    Else If ((C >= '0') And (C <= '9')) Or (C = '$') Or ((C = '%') And (C2 >= '0') And (C2 <= '1')) Then
    Begin
      Q := P + 1;
      While (Q <= L) And (IsIdCh(Lx.Ln[Q])) Do Inc(Q);
      { reel : 1.5, 1E10 (mais pas 1..10) }
      If (Q < L) And (Lx.Ln[Q] = '.') And (Lx.Ln[Q + 1] >= '0') And (Lx.Ln[Q + 1] <= '9') Then
      Begin
        Inc(Q);
        While (Q <= L) And (IsIdCh(Lx.Ln[Q])) Do Inc(Q);
      End;
      If (Q <= L) And ((Lx.Ln[Q] = '+') Or (Lx.Ln[Q] = '-')) And (UpCase(Lx.Ln[Q - 1]) = 'E') And (C <> '$') Then
      Begin
        Inc(Q);
        While (Q <= L) And (IsIdCh(Lx.Ln[Q])) Do Inc(Q);
      End;
      Lx.Tk.K := tkNum;
      Lx.Tk.S := Copy(Lx.Ln, P, MinI(Q - P, 63));
      Lx.Tk.U := Lx.Tk.S;
    End
    Else If (C = '''') Or (C = '#') Then
    Begin
      { chaine : '...' (avec '') et #nn, enchaines }
      Q := P;
      While (Q <= L) And ((Lx.Ln[Q] = '''') Or (Lx.Ln[Q] = '#')) Do
      Begin
        If Lx.Ln[Q] = '#' Then
        Begin
          Inc(Q);
          If (Q <= L) And (Lx.Ln[Q] = '$') Then Inc(Q);
          While (Q <= L) And IsIdCh(Lx.Ln[Q]) Do Inc(Q);
        End
        Else
        Begin
          Inc(Q);
          While Q <= L Do
          Begin
            If Lx.Ln[Q] = '''' Then
            Begin
              If (Q < L) And (Lx.Ln[Q + 1] = '''') Then Q := Q + 2
              Else Break;
            End
            Else Inc(Q);
          End;
          Inc(Q);
        End;
      End;
      Lx.Tk.K := tkStr;
      Lx.Tk.S := Copy(Lx.Ln, P, MinI(Q - P, 63));
      Lx.Tk.U := Lx.Tk.S;
    End
    Else If (C = '^') And (C2 > ' ') And (C2 <> '''') And Not Lx.AfterOp And
            ((P + 2 > L) Or Not IsIdCh(Lx.Ln[P + 2])) Then
    Begin
      { caractere de controle ^M, ^[ (pas apres une operande : P^) }
      Q := P + 2;
      Lx.Tk.K := tkStr;
      Lx.Tk.S := Copy(Lx.Ln, P, 2);
      Lx.Tk.U := Lx.Tk.S;
    End
    Else
    Begin
      Q := P + 1;
      If ((C = ':') And (C2 = '=')) Or ((C = '.') And (C2 = '.')) Or ((C = '<') And ((C2 = '=') Or (C2 = '>'))) Or
         ((C = '>') And (C2 = '=')) Or ((C = '(') And (C2 = '.')) Or ((C = '.') And (C2 = ')')) Or
         ((C2 = '=') And ((C = '+') Or (C = '-') Or (C = '*') Or (C = '/'))) Or ((C = '@') And (C2 = '@')) Or
         ((C = '*') And (C2 = '*')) Then Q := P + 2;
      Lx.Tk.K := tkSym;
      Lx.Tk.S := Copy(Lx.Ln, P, Q - P);
      If Lx.Tk.S = '(.' Then Lx.Tk.S := '[';
      If Lx.Tk.S = '.)' Then Lx.Tk.S := ']';
      Lx.Tk.U := Lx.Tk.S;
    End;
    Lx.Inc[Lx.Dep].P := Q;
    If LxActive Then
    Begin
      { apres une operande, ^ est le dereferencement }
      Lx.AfterOp := (Lx.Tk.K = tkId) Or (Lx.Tk.K = tkStr) Or (Lx.Tk.K = tkNum) Or
                    ((Lx.Tk.K = tkSym) And ((Lx.Tk.S = ')') Or (Lx.Tk.S = ']') Or (Lx.Tk.S = '^')));
      Exit;
    End;
  Until False;
End;

{ capture du texte des declarations (texte court de chaque symbole) }
Procedure CapAdd(Var T : TBTok);
Var A, B : Char;
Begin
  If Length(Lx.Cap) > 100 Then Exit;
  If (Lx.Cap <> '') And (T.S <> '') Then
  Begin
    A := Lx.Cap[Length(Lx.Cap)];
    B := T.S[1];
    If Not ((B = ')') Or (B = ']') Or (B = ',') Or (B = ';') Or (B = '.') Or (B = '^') And (A <> ':') Or
            (A = '(') Or (A = '[') Or (A = '.') Or (A = '^') Or (A = '@') Or
            ((B = '(') Or (B = '[')) And IsIdCh(A)) Then Lx.Cap := Lx.Cap + ' ';
  End;
  Lx.Cap := Lx.Cap + T.S;
End;

Procedure Next;
Begin
  If Lx.HasPk Then
  Begin
    Lx.Tk := Lx.Pk;
    Lx.HasPk := False;
  End
  Else LxScan;
  If Lx.CapOn Then CapAdd(Lx.Tk);
End;

{ jeton qui suit le jeton en cours (sans avancer) }
Procedure Peek;
Var Save : TBTok;
Begin
  If Lx.HasPk Then Exit;
  Save := Lx.Tk;
  LxScan;
  Lx.Pk := Lx.Tk;
  Lx.Tk := Save;
  Lx.HasPk := True;
End;

Function IsSym(Const S : String) : Boolean;
Begin
  IsSym := (Lx.Tk.K = tkSym) And (Lx.Tk.S = S);
End;

Function IsKw(K : LongInt) : Boolean; Register;
Begin
  IsKw := (Lx.Tk.K = tkKw) And (Lx.Tk.Kw = K);
End;

Function IsWord(Const U : String) : Boolean;
Begin
  IsWord := (Lx.Tk.K = tkId) And (Lx.Tk.U = U);
End;

Procedure CapStart(Const S : String);
Begin
  Lx.Cap := S;
  Lx.CapOn := True;
End;

{ fin de la capture ; le dernier jeton (le ; qui termine) est retire }
Function CapEnd : LongInt;
Var S : String;
Begin
  Lx.CapOn := False;
  S := Lx.Cap;
  If (Lx.Tk.S <> '') And (Length(S) >= Length(Lx.Tk.S)) And
     (Copy(S, Length(S) - Length(Lx.Tk.S) + 1, 255) = Lx.Tk.S) Then
    S := Copy(S, 1, Length(S) - Length(Lx.Tk.S));
  S := Trim(S);
  If Length(S) > 72 Then S := Copy(S, 1, 69) + '...';
  If S = '' Then CapEnd := 0 Else CapEnd := BPoolStr(S);
End;

{ ---- analyseur syntaxique (declarations et references) ---- }

Function TokNm : LongInt;
Begin
  TokNm := NmFind(Lx.Tk.S, Lx.Tk.U, True);
End;

Procedure PushScope(S : LongInt);
Begin
  If Ps.NScope < 32 Then
  Begin
    Ps.Scope[Ps.NScope] := S;
    Inc(Ps.NScope);
  End;
End;

Procedure PopScope;
Begin
  If Ps.NScope > 1 Then Dec(Ps.NScope);
End;

Function CurScope : LongInt;
Begin
  CurScope := Ps.Scope[Ps.NScope - 1];
End;

{ identificateur (pas apres un point) : resolution et reference }
Procedure WalkIdent;
Var S, Nm, O : LongInt;
Begin
  Nm := TokNm;
  If Ps.InhNext Then
  Begin
    O := CurObj;
    S := MemberLookup(AncOf(O), Nm);
    Ps.InhNext := False;
  End
  Else If (Nm = NmSelf) And (CurObj > 0) Then
  Begin
    Ps.LastU := 0;
    Ps.LastT := CurObj;
    Ps.PrevOp := True;
    Next;
    Exit;
  End
  Else S := Resolve(Nm);
  { New(P, Init(...)) : constructeur du type du premier argument }
  If (S = 0) And (Ps.CommaT > 0) Then S := MemberLookup(Ps.CommaT, Nm);
  If S > 0 Then AddRef(S, Lx.Tk, rkUse)
  Else If Not Ps.InAsm Then Inc(BUnres);
  SetLast(S);
  Next;
End;

{ . suivi d'un identificateur : membre du type de l'operande }
Procedure WalkDot;
Var S, Nm : LongInt;
Begin
  Next;
  If (Lx.Tk.K <> tkId) And (Lx.Tk.K <> tkKw) Then
  Begin
    SetLast(0);
    Exit;
  End;
  Nm := TokNm;
  S := 0;
  If Ps.LastU > 0 Then S := SyFindIntf(Ps.LastU, Nm)
  Else If Ps.LastT > 0 Then S := MemberLookup(Ps.LastT, Nm);
  If S > 0 Then AddRef(S, Lx.Tk, rkUse);
  SetLast(S);
  Next;
End;

Function ExprKw(K : LongInt) : Boolean; Register;
Begin
  ExprKw := (K = kwAND) Or (K = kwOR) Or (K = kwNOT) Or (K = kwDIV) Or (K = kwMOD) Or
            (K = kwSHL) Or (K = kwSHR) Or (K = kwXOR) Or (K = kwIN) Or (K = kwNIL) Or
            (K = kwSTRING) Or (K = kwINHERITED) Or (K = kwFILE);
End;

{ expression d'une declaration (constante, bornes, valeur par defaut,
  liste de WITH...) : les identificateurs sont resolus ; arret au
  premier jeton de Stop au niveau 0 (non consomme) }
Procedure Walk(Stop : LongInt);
Var D, K : LongInt; Stk : Array[0..31] Of LongInt; S : String;
Begin
  D := 0;
  Repeat
    Case Lx.Tk.K Of
      tkEOF : Exit;
      tkId :
        Begin
          { champ d'une constante enregistrement : (X: 0; Y: 1) }
          If D > 0 Then Peek;
          If (D > 0) And (Lx.Pk.K = tkSym) And (Lx.Pk.S = ':') Then
          Begin
            Next;
            Next;
          End
          Else WalkIdent;
        End;
      tkKw :
        Begin
          K := Lx.Tk.Kw;
          If D = 0 Then
          Begin
            If ((K = kwDO) And ((Stop And wsDo) <> 0)) Or ((K = kwOF) And ((Stop And wsOf) <> 0)) Then Exit;
            If Not ExprKw(K) Then Exit;
          End
          Else If (K = kwBEGIN) Or (K = kwEND) Or (K = kwIMPLEMENTATION) Or (K = kwPROCEDURE) Or
                  (K = kwFUNCTION) Or (K = kwVAR) Or (K = kwTYPE) Or (K = kwCONST) Then Exit;
          If K = kwINHERITED Then
          Begin
            Next;
            Ps.InhNext := Lx.Tk.K = tkId;
          End
          Else
          Begin
            SetLast(0);
            Next;
          End;
        End;
      tkSym :
        Begin
          S := Lx.Tk.S;
          If D = 0 Then
          Begin
            If ((S = ';') And ((Stop And wsSemi) <> 0)) Or ((S = '=') And ((Stop And wsEq) <> 0)) Or
               ((S = ')') And ((Stop And wsParen) <> 0)) Or ((S = ']') And ((Stop And wsBrack) <> 0)) Or
               ((S = ',') And ((Stop And wsComma) <> 0)) Or ((S = ':') And ((Stop And wsColon) <> 0)) Then Exit;
            If (S = ')') Or (S = ']') Or (S = ';') Then Exit;
          End;
          If S = '.' Then WalkDot
          Else If (S = '(') Or (S = '[') Then
          Begin
            { appel, transtypage, indice : type de l'operande ; sinon
              parentheses de groupement : type de l'expression interieure }
            If D < 32 Then
              If Ps.PrevOp Then Stk[D] := Ps.LastT Else Stk[D] := -1;
            Inc(D);
            SetLast(0);
            Next;
          End
          Else If (S = ')') Or (S = ']') Then
          Begin
            Dec(D);
            If (D < 32) And (Stk[D] <> -1) Then Ps.LastT := Stk[D];
            Ps.LastU := 0;
            Ps.PrevOp := True;
            Next;
          End
          Else If S = '^' Then
          Begin
            Ps.PrevOp := True;
            Next;
          End
          Else
          Begin
            SetLast(0);
            Next;
          End;
        End;
    Else
      Begin
        SetLast(0);
        Next;
      End;
    End;
  Until False;
End;

Function ParseTypeDef(S : LongInt) : LongInt; Forward;
Procedure ParseDecls(Scope : LongInt); Forward;
Procedure WalkBlock; Forward;

{ reference de type : Ident, Unite.Ident ; rend le type (0 : inconnu) }
Function WalkTypeRef : LongInt;
Begin
  SetLast(0);
  If Lx.Tk.K = tkId Then WalkIdent
  Else If IsKw(kwSTRING) Then
  Begin
    Next;
    Ps.LastT := BStrType;
  End
  Else
  Begin
    WalkTypeRef := 0;
    Exit;
  End;
  While IsSym('.') Do WalkDot;
  WalkTypeRef := Ps.LastT;
End;

Function NewAnon(Kind : LongInt) : LongInt;
Var S : LongInt;
Begin
  S := NewSym(0, CurScope, Kind, Lx.Tk);
  NewAnon := S;
End;

Procedure ParseVarDecl(Scope, Kind : LongInt); Forward;

{ champs d'un enregistrement (jusqu'a END, ou ) d'une partie variable) }
Procedure ParseFields(R : LongInt; InParen : Boolean);
Var Nm : LongInt; T : TBTok;
Begin
  PushScope(R);
  Repeat
    If Lx.Tk.K = tkEOF Then Break;
    If IsKw(kwEND) Then
    Begin
      If Not InParen Then Next;
      Break;
    End;
    If InParen And IsSym(')') Then Break;
    If IsKw(kwCASE) Then
    Begin
      Next;
      If Lx.Tk.K = tkId Then
      Begin
        Peek;
        If (Lx.Pk.K = tkSym) And (Lx.Pk.S = ':') Then
        Begin
          T := Lx.Tk;
          Nm := TokNm;
          Next;
          Next;
          Dummy := NewSym(Nm, R, skField, T);
          If Dummy > 0 Then
          Begin
            AddRef(Dummy, T, rkDecl);
            BSym(Dummy)^.TypeSym := WalkTypeRef;
          End;
        End
        Else Dummy := WalkTypeRef;
      End;
      If IsKw(kwOF) Then Next;
      { parties variables : etiquettes : ( champs ) }
      While (Lx.Tk.K <> tkEOF) And Not IsKw(kwEND) And Not (InParen And IsSym(')')) Do
      Begin
        Walk(wsColon);
        If IsSym(':') Then Next;
        If IsSym('(') Then
        Begin
          Next;
          ParseFields(R, True);
          If IsSym(')') Then Next;
        End
        Else If Not IsKw(kwEND) Then Next;
        If IsSym(';') Then Next;
      End;
      Continue;
    End;
    If Lx.Tk.K = tkId Then ParseVarDecl(R, skField)
    Else Next;
  Until False;
  PopScope;
End;

Procedure ParseRoutine(Scope : LongInt; HeadOnly : Boolean); Forward;

{ corps d'un objet ou d'une classe (jusqu'a END) }
Procedure ParseObjBody(O : LongInt);
Var SaveVis, Nm, S : LongInt; T : TBTok;
Begin
  SaveVis := Ps.Vis;
  Ps.Vis := 0;
  PushScope(O);
  Repeat
    If Lx.Tk.K = tkEOF Then Break;
    If IsKw(kwEND) Then
    Begin
      Next;
      Break;
    End;
    If (Lx.Tk.K = tkId) And ((Lx.Tk.U = 'PRIVATE') Or (Lx.Tk.U = 'PUBLIC') Or (Lx.Tk.U = 'PROTECTED') Or
       (Lx.Tk.U = 'PUBLISHED') Or (Lx.Tk.U = 'STRICT')) Then
    Begin
      If Lx.Tk.U = 'PRIVATE' Then Ps.Vis := 1
      Else If Lx.Tk.U = 'PROTECTED' Then Ps.Vis := 2
      Else If Lx.Tk.U <> 'STRICT' Then Ps.Vis := 0;
      Next;
      Continue;
    End;
    If IsKw(kwPROCEDURE) Or IsKw(kwFUNCTION) Or IsKw(kwCONSTRUCTOR) Or IsKw(kwDESTRUCTOR) Then
    Begin
      ParseRoutine(O, True);
      Continue;
    End;
    If IsKw(kwCLASS) Or IsKw(kwVAR) Or IsKw(kwCONST) Or IsKw(kwTYPE) Then
    Begin
      Next;
      Continue;
    End;
    If IsKw(kwPROPERTY) Then
    Begin
      Next;
      If Lx.Tk.K = tkId Then
      Begin
        T := Lx.Tk;
        Nm := TokNm;
        S := SyFind(O, Nm);
        If S = 0 Then S := NewSym(Nm, O, skProp, T);
        AddRef(S, T, rkDecl);
        Next;
        If IsSym('[') Then
        Begin
          Next;
          Walk(wsBrack);
          If IsSym(']') Then Next;
        End;
        If IsSym(':') Then
        Begin
          Next;
          If S > 0 Then BSym(S)^.TypeSym := WalkTypeRef;
        End;
      End;
      Walk(wsSemi);
      If IsSym(';') Then Next;
      Continue;
    End;
    If Lx.Tk.K = tkId Then ParseVarDecl(O, skField)
    Else Next;
  Until False;
  PopScope;
  Ps.Vis := SaveVis;
End;

{ parametres "(...)" d'une routine S (0 : type procedural, rien n'est cree) }
Procedure ParseParams(S : LongInt);
Var Nm : Array[0..31] Of LongInt; Tk0 : Array[0..31] Of TBTok; N, K, T, P : LongInt;
Begin
  Next;
  Repeat
    If (Lx.Tk.K = tkEOF) Or IsSym(')') Then Break;
    If IsKw(kwVAR) Or IsKw(kwCONST) Or IsWord('OUT') Or IsWord('CONSTREF') Then Next;
    N := 0;
    While Lx.Tk.K = tkId Do
    Begin
      If N < 32 Then
      Begin
        Nm[N] := TokNm;
        Tk0[N] := Lx.Tk;
        Inc(N);
      End;
      Next;
      If IsSym(',') Then Next Else Break;
    End;
    T := 0;
    If IsSym(':') Then
    Begin
      Next;
      T := ParseTypeDef(0);
    End;
    If IsSym('=') Then
    Begin
      Next;
      Walk(wsSemi Or wsParen);
    End;
    If S > 0 Then
      For K := 0 To N - 1 Do
      Begin
        P := SyFind(S, Nm[K]);
        If (P > 0) And (BSym(P)^.Kind = skParam) Then AddRef(P, Tk0[K], rkImpl)
        Else
        Begin
          P := NewSym(Nm[K], S, skParam, Tk0[K]);
          If P > 0 Then
          Begin
            BSym(P)^.TypeSym := T;
            AddRef(P, Tk0[K], rkDecl);
          End;
        End;
      End;
    If IsSym(';') Then Next
    Else If Not IsSym(')') Then
    Begin
      If (Lx.Tk.K = tkKw) And Not ExprKw(Lx.Tk.Kw) And Not IsKw(kwARRAY) Then Break;
      Next;
    End;
  Until False;
  If IsSym(')') Then Next;
End;

{ definition de type (apres le =, ou le : d'une variable) ; S : le type
  declare (0 : anonyme) ; rend le type a retenir pour la variable }
Function ParseTypeDef(S : LongInt) : LongInt;
Var X, R : LongInt; P : PBSym;
Begin
  ParseTypeDef := S;
  If IsKw(kwPACKED) Then Next;
  If IsSym('^') Then
  Begin
    Next;
    If (Lx.Tk.K = tkId) Or IsKw(kwSTRING) Then
    Begin
      R := TokNm;
      If (Lx.Tk.K = tkId) And (S > 0) And (Resolve(R) = 0) Then
      Begin
        { type declare plus loin dans la meme section (PNoeud = ^TNoeud) :
          reference et type ajoutes a la fin de la section }
        If Ps.NPend < 64 Then
        Begin
          Ps.PendS[Ps.NPend] := S;
          Ps.PendNm[Ps.NPend] := R;
          Ps.PendT[Ps.NPend] := Lx.Tk;
          Inc(Ps.NPend);
        End;
        BSym(S)^.TypeNm := R;
        Next;
        Exit;
      End;
      X := WalkTypeRef;
      If S > 0 Then
      Begin
        P := BSym(S);
        P^.TypeSym := X;
        If X = 0 Then P^.TypeNm := R;
      End
      Else ParseTypeDef := X;
    End;
    Exit;
  End;
  If IsSym('(') Then
  Begin
    { enumeration : constantes de la portee en cours }
    Next;
    While Lx.Tk.K = tkId Do
    Begin
      X := NewSym(TokNm, CurScope, skEnum, Lx.Tk);
      If X > 0 Then
      Begin
        BSym(X)^.TypeSym := S;
        If Ps.InIntf Then BSym(X)^.Flags := BSym(X)^.Flags Or sfIntf;
        AddRef(X, Lx.Tk, rkDecl);
      End;
      Next;
      If IsSym('=') Or IsSym(':=') Then
      Begin
        Next;
        Walk(wsComma Or wsParen);
      End;
      If IsSym(',') Then Next Else Break;
    End;
    If IsSym(')') Then Next;
    Exit;
  End;
  If Lx.Tk.K = tkKw Then
    Case Lx.Tk.Kw Of
      kwRECORD :
        Begin
          R := S;
          If R = 0 Then R := NewAnon(skRecord)
          Else
          Begin
            BSym(R)^.Kind := skRecord;
            If BSym(R)^.Info = 0 Then BSym(R)^.Info := BPoolStr('= record');
          End;
          Lx.CapOn := False;
          Next;
          If R > 0 Then ParseFields(R, False);
          ParseTypeDef := R;
          Exit;
        End;
      kwOBJECT, kwCLASS, kwINTERFACE :
        Begin
          X := Lx.Tk.Kw;
          Next;
          If (X = kwCLASS) And IsKw(kwOF) Then
          Begin
            Next;
            R := WalkTypeRef;
            If S > 0 Then BSym(S)^.TypeSym := R;
            Exit;
          End;
          R := S;
          If R = 0 Then R := NewAnon(skObject);
          If R = 0 Then Exit;
          If X = kwOBJECT Then BSym(R)^.Kind := skObject Else BSym(R)^.Kind := skClass;
          If (X <> kwOBJECT) And IsSym(';') Then
          Begin
            BSym(R)^.Flags := BSym(R)^.Flags Or sfFwd;
            Exit;
          End;
          BSym(R)^.Flags := BSym(R)^.Flags And Not sfFwd;
          If IsSym('(') Then
          Begin
            Next;
            BSym(R)^.TypeSym := WalkTypeRef;
            While IsSym(',') Do
            Begin
              Next;
              Dummy := WalkTypeRef;
            End;
            If IsSym(')') Then Next;
          End;
          BSym(R)^.Info := CapEnd;
          If (X <> kwOBJECT) And IsSym(';') Then
          Begin
            ParseTypeDef := R;
            Exit;
          End;
          ParseObjBody(R);
          ParseTypeDef := R;
          Exit;
        End;
      kwARRAY :
        Begin
          Next;
          If IsSym('[') Then
          Begin
            Next;
            Walk(wsBrack);
            If IsSym(']') Then Next;
          End;
          If IsKw(kwOF) Then Next;
          If IsKw(kwCONST) Then
          Begin
            Next;
            Exit;
          End;
          X := ParseTypeDef(0);
          If S > 0 Then BSym(S)^.TypeSym := X Else ParseTypeDef := X;
          Exit;
        End;
      kwSET, kwFILE :
        Begin
          Next;
          If IsKw(kwOF) Then
          Begin
            Next;
            Dummy := ParseTypeDef(0);
          End;
          Exit;
        End;
      kwSTRING :
        Begin
          Next;
          If IsSym('[') Then
          Begin
            Next;
            Walk(wsBrack);
            If IsSym(']') Then Next;
          End;
          If S > 0 Then BSym(S)^.TypeSym := BStrType Else ParseTypeDef := BStrType;
          Exit;
        End;
      kwPROCEDURE, kwFUNCTION :
        Begin
          Next;
          If IsSym('(') Then ParseParams(0);
          If IsSym(':') Then
          Begin
            Next;
            Dummy := WalkTypeRef;
          End;
          If IsKw(kwOF) Then
          Begin
            Next;
            Next;
          End;
          Exit;
        End;
    End;
  If Lx.Tk.K = tkId Then
  Begin
    X := WalkTypeRef;
    If IsSym('..') Then
    Begin
      Walk(wsSemi Or wsParen Or wsEq);
      Exit;
    End;
    If (Lx.Tk.K = tkSym) And Not (IsSym(';') Or IsSym(')') Or IsSym('=') Or IsSym(']') Or IsSym(',')) Then
    Begin
      Walk(wsSemi Or wsParen Or wsEq);
      Exit;
    End;
    If S > 0 Then BSym(S)^.TypeSym := X Else ParseTypeDef := X;
    Exit;
  End;
  { intervalle : 1..10, 'a'..'z', -5..5 }
  If (Lx.Tk.K = tkNum) Or (Lx.Tk.K = tkStr) Or IsSym('-') Or IsSym('+') Then Walk(wsSemi Or wsParen Or wsEq);
End;

{ "A, B : Type [ABSOLUTE X] [= valeur] ;" (variables, champs) }
Procedure ParseVarDecl(Scope, Kind : LongInt);
Var Nm : Array[0..31] Of LongInt; Tk0 : Array[0..31] Of TBTok; N, K, T, Inf, X : LongInt;
Begin
  N := 0;
  While Lx.Tk.K = tkId Do
  Begin
    If N < 32 Then
    Begin
      Nm[N] := TokNm;
      Tk0[N] := Lx.Tk;
      Inc(N);
    End;
    Next;
    If IsSym(',') Then Next Else Break;
  End;
  If N = 0 Then
  Begin
    Next;
    Exit;
  End;
  T := 0;
  Inf := 0;
  If IsSym(':') Then
  Begin
    CapStart(':');
    Next;
    T := ParseTypeDef(0);
    If IsWord('ABSOLUTE') Then
    Begin
      Next;
      Walk(wsSemi Or wsEq);
    End;
    If IsSym('=') Then
    Begin
      Next;
      Walk(wsSemi);
    End;
    Inf := CapEnd;
  End;
  For K := 0 To N - 1 Do
  Begin
    X := NewSym(Nm[K], Scope, Kind, Tk0[K]);
    If X > 0 Then
    Begin
      BSym(X)^.TypeSym := T;
      BSym(X)^.Info := Inf;
      If Ps.InIntf And (Scope = Ps.Module) Then BSym(X)^.Flags := BSym(X)^.Flags Or sfIntf;
      AddRef(X, Tk0[K], rkDecl);
    End;
  End;
  { directives de Free Pascal : cvar; external; public name 'x'; }
  If IsSym(';') Then Next;
  While IsWord('CVAR') Or IsWord('EXTERNAL') Or IsWord('PUBLIC') Or IsWord('EXPORT') Do
  Begin
    Walk(wsSemi);
    If IsSym(';') Then Next;
  End;
End;

Procedure ParseConsts;
Var Nm, S : LongInt; T : TBTok;
Begin
  While Lx.Tk.K = tkId Do
  Begin
    T := Lx.Tk;
    Nm := TokNm;
    Next;
    S := NewSym(Nm, CurScope, skConst, T);
    If S = 0 Then
    Begin
      Walk(wsSemi);
      If IsSym(';') Then Next;
      Continue;
    End;
    AddRef(S, T, rkDecl);
    If Ps.InIntf And (CurScope = Ps.Module) Then BSym(S)^.Flags := BSym(S)^.Flags Or sfIntf;
    CapStart(Lx.Tk.S);
    If IsSym(':') Then
    Begin
      BSym(S)^.Kind := skTConst;
      Next;
      BSym(S)^.TypeSym := ParseTypeDef(0);
    End;
    If IsSym('=') Then
    Begin
      Next;
      SetLast(0);
      Walk(wsSemi);
    End;
    BSym(S)^.Info := CapEnd;
    If IsSym(';') Then Next Else Break;
  End;
End;

Procedure ParseTypes;
Var Nm, S, X : LongInt; T : TBTok;
Begin
  While Lx.Tk.K = tkId Do
  Begin
    T := Lx.Tk;
    Nm := TokNm;
    Next;
    If Not IsSym('=') Then
    Begin
      Walk(wsSemi);
      If IsSym(';') Then Next;
      Continue;
    End;
    { classe declaree d'avance : meme symbole }
    S := SyFind(CurScope, Nm);
    If (S > 0) And ((BSym(S)^.Flags And sfFwd) <> 0) Then AddRef(S, T, rkImpl)
    Else
    Begin
      S := NewSym(Nm, CurScope, skType, T);
      If S > 0 Then
      Begin
        AddRef(S, T, rkDecl);
        If Ps.InIntf And (CurScope = Ps.Module) Then BSym(S)^.Flags := BSym(S)^.Flags Or sfIntf;
      End;
    End;
    CapStart('=');
    Next;
    If (Lx.Tk.K = tkKw) And (Lx.Tk.Kw = kwTYPE) Then Next;
    X := ParseTypeDef(S);
    If Lx.CapOn Then
    Begin
      X := CapEnd;
      If (S > 0) And (BSym(S)^.Info = 0) Then BSym(S)^.Info := X;
    End;
    Lx.CapOn := False;
    While IsWord('PLATFORM') Or IsWord('DEPRECATED') Do Next;
    If IsSym(';') Then Next;
  End;
  { pointeurs vers des types declares plus loin }
  For S := 0 To Ps.NPend - 1 Do
  Begin
    X := Resolve(Ps.PendNm[S]);
    If X > 0 Then
    Begin
      BSym(Ps.PendS[S])^.TypeSym := X;
      BSym(Ps.PendS[S])^.TypeNm := 0;
      AddRef(X, Ps.PendT[S], rkUse);
    End
    Else Inc(BUnres);
  End;
  Ps.NPend := 0;
End;

Function RoutineDirective : Boolean;
Var U : String;
Begin
  RoutineDirective := False;
  If IsKw(kwINLINE) Then
  Begin
    RoutineDirective := True;
    Exit;
  End;
  If Lx.Tk.K <> tkId Then Exit;
  U := Lx.Tk.U;
  RoutineDirective := (U = 'FORWARD') Or (U = 'EXTERNAL') Or (U = 'VIRTUAL') Or (U = 'DYNAMIC') Or
    (U = 'ABSTRACT') Or (U = 'OVERRIDE') Or (U = 'OVERLOAD') Or (U = 'REINTRODUCE') Or
    (U = 'ASSEMBLER') Or (U = 'FAR') Or (U = 'NEAR') Or (U = 'EXPORT') Or (U = 'INTERRUPT') Or
    (U = 'CDECL') Or (U = 'PASCAL') Or (U = 'STDCALL') Or (U = 'REGISTER') Or (U = 'SAFECALL') Or
    (U = 'PUBLIC') Or (U = 'PLATFORM') Or (U = 'DEPRECATED') Or (U = 'STATIC') Or (U = 'MESSAGE') Or
    (U = 'SYSCALL') Or (U = 'NOSTACKFRAME') Or (U = 'ALIAS') Or (U = 'VARARGS') Or (U = 'CVAR') Or
    (U = 'FINAL') Or (U = 'EXPERIMENTAL') Or (U = 'NAME') Or (U = 'INDEX') Or (U = 'OLDFPCCALL') Or
    (U = 'INLINE') Or (U = 'SYSTEM') Or (U = 'SMALLCALL');
End;

{ procedure, fonction, constructeur, destructeur (en-tete et corps) }
Procedure ParseRoutine(Scope : LongInt; HeadOnly : Boolean);
Var K, Nm, S, Owner, X : LongInt; T : TBTok; Fwd, Ext : Boolean; U : String;
Begin
  Case Lx.Tk.Kw Of
    kwFUNCTION : K := skFunc;
    kwCONSTRUCTOR : K := skCtor;
    kwDESTRUCTOR : K := skDtor;
  Else
    K := skProc;
  End;
  Next;
  If (Lx.Tk.K <> tkId) And (Lx.Tk.K <> tkKw) Then Exit;
  T := Lx.Tk;
  Nm := TokNm;
  Next;
  Owner := 0;
  S := 0;
  { methode : TObjet.Methode }
  While IsSym('.') Do
  Begin
    If Owner = 0 Then X := Resolve(Nm) Else X := MemberLookup(Owner, Nm);
    If X > 0 Then AddRef(X, T, rkUse);
    Owner := RecOf(X);
    Next;
    T := Lx.Tk;
    Nm := TokNm;
    Next;
  End;
  If Owner > 0 Then
  Begin
    S := SyFind(Owner, Nm);
    If S = 0 Then
    Begin
      S := NewSym(Nm, Owner, K, T);
      AddRef(S, T, rkDecl);
    End
    Else AddRef(S, T, rkImpl);
  End
  Else
  Begin
    If Not HeadOnly Then
    Begin
      X := SyFind(Scope, Nm);
      If (X > 0) And IsRoutineKind(BSym(X)^.Kind) And
         (((BSym(X)^.Flags And sfFwd) <> 0) Or (((BSym(X)^.Flags And sfIntf) <> 0) And Not Ps.InIntf)) Then
      Begin
        S := X;
        BSym(S)^.Flags := BSym(S)^.Flags And Not sfFwd;
        AddRef(S, T, rkImpl);
      End;
    End;
    If S = 0 Then
    Begin
      S := NewSym(Nm, Scope, K, T);
      If S > 0 Then
      Begin
        If Ps.InIntf And (Scope = Ps.Module) Then BSym(S)^.Flags := BSym(S)^.Flags Or sfIntf;
        AddRef(S, T, rkDecl);
      End;
    End;
  End;
  If IsSym('(') Or IsSym(':') Then CapStart(Lx.Tk.S) Else CapStart('');
  If IsSym('(') Then ParseParams(S);
  If IsSym(':') Then
  Begin
    Next;
    X := ParseTypeDef(0);
    If (S > 0) And (BSym(S)^.TypeSym = 0) Then BSym(S)^.TypeSym := X;
  End;
  X := CapEnd;
  If (S > 0) And (BSym(S)^.Info = 0) Then BSym(S)^.Info := X;
  If IsSym(';') Then Next;
  Fwd := False; Ext := False;
  While RoutineDirective Do
  Begin
    U := Lx.Tk.U;
    If IsKw(kwINLINE) Then
    Begin
      Next;
      If IsSym('(') Then
      Begin
        Ext := True;
        Next;
        Walk(wsParen);
        If IsSym(')') Then Next;
      End;
    End
    Else If U = 'FORWARD' Then
    Begin
      Fwd := True;
      Next;
    End
    Else If U = 'EXTERNAL' Then
    Begin
      { External 'DLL' Name 'nom' Index n : pas d'identificateurs du programme }
      Ext := True;
      Next;
      While Not IsSym(';') And (Lx.Tk.K <> tkEOF) And Not IsKw(kwBEGIN) Do Next;
    End
    Else If (U = 'VIRTUAL') Or (U = 'DYNAMIC') Or (U = 'MESSAGE') Or (U = 'NAME') Or (U = 'INDEX') Or
            (U = 'ALIAS') Or (U = 'PUBLIC') Then
    Begin
      If (S > 0) And ((U = 'VIRTUAL') Or (U = 'DYNAMIC')) Then BSym(S)^.Flags := BSym(S)^.Flags Or sfVirt;
      Next;
      Walk(wsSemi);
    End
    Else Next;
    If IsSym(';') Then Next;
  End;
  If S > 0 Then
  Begin
    If Fwd Then BSym(S)^.Flags := BSym(S)^.Flags Or sfFwd;
    If Ext Then BSym(S)^.Flags := BSym(S)^.Flags Or sfExt;
  End;
  If HeadOnly Or Fwd Or Ext Or (Ps.InIntf And (Owner = 0)) Then Exit;
  { corps : declarations locales puis instructions }
  If S > 0 Then PushScope(S);
  ParseDecls(S);
  If IsKw(kwBEGIN) Or IsKw(kwASM) Then WalkBlock;
  If S > 0 Then PopScope;
  If IsSym(';') Then Next;
End;

{ WITH a, b DO : les types sont empiles jusqu'a la fin de l'instruction }
Procedure ParseWith(Depth : LongInt);
Var N, K : LongInt;
Begin
  Next;
  N := 0;
  Repeat
    SetLast(0);
    Walk(wsComma Or wsDo);
    If Ps.NWith < 32 Then
    Begin
      Ps.WithT[Ps.NWith] := RecOf(Ps.LastT);
      Ps.WithD[Ps.NWith] := Depth;
      Ps.WithB[Ps.NWith] := False;
      Inc(Ps.NWith);
      Inc(N);
    End;
    If IsSym(',') Then Next Else Break;
  Until Lx.Tk.K = tkEOF;
  If IsKw(kwDO) Then Next;
  If IsKw(kwBEGIN) Then
    For K := Ps.NWith - N To Ps.NWith - 1 Do Ps.WithB[K] := True;
End;

{ fin d'instructions : les WITH termines sont retires }
Procedure PopWith(Depth : LongInt; AtEnd : Boolean);
Begin
  While Ps.NWith > 0 Do
  Begin
    If AtEnd Then
    Begin
      If Not ((Ps.WithB[Ps.NWith - 1] And (Ps.WithD[Ps.NWith - 1] >= Depth)) Or
              (Not Ps.WithB[Ps.NWith - 1] And (Ps.WithD[Ps.NWith - 1] > Depth))) Then Exit;
    End
    Else If Ps.WithB[Ps.NWith - 1] Or (Ps.WithD[Ps.NWith - 1] < Depth) Then Exit;
    Dec(Ps.NWith);
  End;
End;

{ bloc d'instructions BEGIN..END (ou ASM..END, INITIALIZATION..END) }
Procedure WalkBlock;
Var D, SD, Base : LongInt; Stk : Array[0..63] Of LongInt; S : String; SaveAsm : Boolean;
Begin
  D := 0;
  SD := 0;
  Base := Ps.NWith;
  SaveAsm := Ps.InAsm;
  Repeat
    Case Lx.Tk.K Of
      tkEOF : Break;
      tkId : WalkIdent;
      tkKw :
        Case Lx.Tk.Kw Of
          kwBEGIN, kwCASE, kwTRY, kwASM, kwINITIALIZATION, kwRECORD :
            Begin
              If Lx.Tk.Kw = kwASM Then Ps.InAsm := True;
              Inc(D);
              SetLast(0);
              Next;
            End;
          kwEND :
            Begin
              Dec(D);
              Ps.InAsm := SaveAsm;
              PopWith(D, True);
              SetLast(0);
              Next;
              If D <= 0 Then Break;
            End;
          kwWITH : ParseWith(D);
          kwINHERITED :
            Begin
              Next;
              Ps.InhNext := Lx.Tk.K = tkId;
            End;
          kwELSE, kwUNTIL :
            Begin
              PopWith(D, False);
              SetLast(0);
              Next;
            End;
          kwPROCEDURE, kwFUNCTION, kwIMPLEMENTATION :
            If Ps.InAsm Then Next Else Break;
        Else
          Begin
            SetLast(0);
            Next;
          End;
        End;
      tkSym :
        Begin
          S := Lx.Tk.S;
          If S = '.' Then
          Begin
            If D <= 0 Then Break;
            WalkDot;
          End
          Else If (S = '(') Or (S = '[') Then
          Begin
            If SD < 64 Then
              If Ps.PrevOp Then Stk[SD] := Ps.LastT Else Stk[SD] := -1;
            Inc(SD);
            SetLast(0);
            Next;
          End
          Else If (S = ')') Or (S = ']') Then
          Begin
            If SD > 0 Then Dec(SD);
            If (SD < 64) And (Stk[SD] <> -1) Then Ps.LastT := Stk[SD];
            Ps.LastU := 0;
            Ps.PrevOp := True;
            Next;
          End
          Else If S = '^' Then
          Begin
            Ps.PrevOp := True;
            Next;
          End
          Else If S = ';' Then
          Begin
            PopWith(D, False);
            SetLast(0);
            SD := 0;
            Ps.CommaT := 0;
            Next;
          End
          Else If S = ',' Then
          Begin
            Ps.CommaT := Ps.LastT;
            SetLast(0);
            Next;
          End
          Else
          Begin
            SetLast(0);
            Next;
          End;
        End;
    Else
      Begin
        SetLast(0);
        Next;
      End;
    End;
  Until False;
  Ps.NWith := Base;
  Ps.InAsm := SaveAsm;
End;

Procedure ParseLabels;
Var S : LongInt;
Begin
  While (Lx.Tk.K = tkId) Or (Lx.Tk.K = tkNum) Do
  Begin
    S := NewSym(NmFind(Lx.Tk.S, Lx.Tk.U, True), CurScope, skLabel, Lx.Tk);
    AddRef(S, Lx.Tk, rkDecl);
    Next;
    If IsSym(',') Then Next Else Break;
  End;
  If IsSym(';') Then Next;
End;

Function EnsureUnit(Nm : LongInt; Path : String; Var T : TBTok) : LongInt; Forward;

{ USES a, b IN 'fichier', c ; }
Procedure ParseUses;
Var Nm, U, K : LongInt; T : TBTok; Path : String; Dup : Boolean;
Begin
  Next;
  While Lx.Tk.K = tkId Do
  Begin
    T := Lx.Tk;
    Nm := TokNm;
    Next;
    Path := '';
    If IsKw(kwIN) Then
    Begin
      Next;
      If Lx.Tk.K = tkStr Then Path := Copy(Lx.Tk.S, 2, Length(Lx.Tk.S) - 2);
      Next;
    End;
    U := EnsureUnit(Nm, Path, T);
    If U > 0 Then
    Begin
      AddRef(U, T, rkUse);
      Dup := False;
      For K := 0 To Ps.NUses - 1 Do If Ps.Uses0[K] = U Then Dup := True;
      If Not Dup And (Ps.NUses < 256) Then
      Begin
        Ps.Uses0[Ps.NUses] := U;
        Inc(Ps.NUses);
      End;
      If BNDep < MaxBDep Then
      Begin
        BDepFrom[BNDep] := Ps.Module;
        BDepTo[BNDep] := U;
        BDepFile[BNDep] := T.FileI;
        BDepLine[BNDep] := T.Line;
        BDepImpl[BNDep] := Not Ps.InIntf;
        Inc(BNDep);
      End;
    End;
    If IsSym(',') Then Next Else Break;
  End;
  If IsSym(';') Then Next;
End;

{ sections de declarations (jusqu'a BEGIN, IMPLEMENTATION, END...) }
Procedure ParseDecls(Scope : LongInt);
Begin
  Repeat
    If Lx.Tk.K = tkEOF Then Exit;
    If Lx.Tk.K = tkKw Then
      Case Lx.Tk.Kw Of
        kwUSES : ParseUses;
        kwCONST, kwRESOURCESTRING :
          Begin
            Next;
            ParseConsts;
          End;
        kwTYPE :
          Begin
            Next;
            ParseTypes;
          End;
        kwVAR, kwTHREADVAR :
          Begin
            Next;
            While Lx.Tk.K = tkId Do ParseVarDecl(Scope, skVar);
          End;
        kwLABEL :
          Begin
            Next;
            ParseLabels;
          End;
        kwPROCEDURE, kwFUNCTION, kwCONSTRUCTOR, kwDESTRUCTOR : ParseRoutine(Scope, False);
        kwCLASS : Next;
        kwEXPORTS :
          Begin
            Next;
            Walk(wsSemi);
            If IsSym(';') Then Next;
          End;
        kwBEGIN, kwASM, kwIMPLEMENTATION, kwINITIALIZATION, kwFINALIZATION, kwEND, kwINTERFACE : Exit;
      Else
        Next;
      End
    Else If Lx.Tk.K = tkId Then WalkIdent
    Else Next;
  Until False;
End;

{ ---- modules ---- }

Procedure LxOpen(FileI : LongInt; Var T : TText; Own : Boolean);
Begin
  FillChar(Lx, SizeOf(Lx), 0);
  Lx.Dep := 0;
  Lx.Inc[0].T := T;
  Lx.Inc[0].Own := Own;
  Lx.Inc[0].FileI := FileI;
  Lx.Inc[0].L := 0;
  Lx.Inc[0].P := 1;
  LxBaseDefs;
  Lx.Delphi := (ExtOf(BFileName(FileI)) = '.PP') Or (ExtOf(BFileName(FileI)) = '.DPR') Or
               (ExtOf(BFileName(FileI)) = '.LPR');
  Lx.Nest := False;
  If T.N > 0 Then
  Begin
    Lx.Ln := TxGet(T, 0);
    Inc(BLines);
  End;
  BFLines[FileI] := T.N;
End;

Procedure LxCloseAll;
Begin
  While Lx.Dep >= 0 Do
  Begin
    If Lx.Inc[Lx.Dep].Own Then TxClear(Lx.Inc[Lx.Dep].T);
    Dec(Lx.Dep);
  End;
  Lx.Dep := 0;
End;

Procedure PsInit(M : LongInt);
Begin
  FillChar(Ps, SizeOf(Ps), 0);
  Ps.Module := M;
  Ps.Scope[0] := M;
  Ps.NScope := 1;
End;

{ fin du module : implementation (ou corps du programme) }
Procedure ParseImplementation;
Begin
  Ps.InIntf := False;
  ParseDecls(Ps.Module);
  If IsKw(kwBEGIN) Or IsKw(kwINITIALIZATION) Or IsKw(kwASM) Then WalkBlock
  Else If IsKw(kwEND) Then Next;
  If IsKw(kwFINALIZATION) Then
  Begin
    Next;
    While (Lx.Tk.K <> tkEOF) And Not IsKw(kwEND) Do
      If Lx.Tk.K = tkId Then WalkIdent Else Next;
  End;
End;

{ analyse d'un fichier source ; Defer : l'implementation d'une unite est
  mise en attente (unite lue depuis un Uses) }
Procedure ParseModuleFile(FileI, M : LongInt; Defer : Boolean);
Var T : TText; Own : Boolean; Nm : LongInt; P : PBSym;
Begin
  If BDbg Then Log('  module ' + BFileName(FileI));
  If Not BLoadText(BFileName(FileI), T, Own) Then Exit;
  LxOpen(FileI, T, Own);
  PsInit(M);
  BFMod[FileI] := M;
  Next;
  If IsKw(kwUNIT) Or IsKw(kwPROGRAM) Or IsKw(kwLIBRARY) Then
  Begin
    If M > 0 Then
    Begin
      P := BSym(M);
      If IsKw(kwPROGRAM) Then P^.Kind := skProgram
      Else If IsKw(kwLIBRARY) Then P^.Kind := skLibrary
      Else P^.Kind := skUnit;
    End;
    Next;
    If (Lx.Tk.K = tkId) And (M > 0) Then
    Begin
      P := BSym(M);
      P^.FileI := FileI;
      P^.Line := Lx.Tk.Line;
      P^.Col := Lx.Tk.Col;
      Nm := TokNm;
      If P^.Name = Nm Then AddRef(M, Lx.Tk, rkDecl);
      Next;
    End;
    Walk(wsSemi);
    If IsSym(';') Then Next;
  End;
  If IsKw(kwINTERFACE) Then
  Begin
    Next;
    Ps.InIntf := True;
    ParseDecls(M);
    If IsKw(kwIMPLEMENTATION) Then
    Begin
      If Defer And (Lx.Dep = 0) And (BNQ < MaxBQueue) Then
      Begin
        { suite plus tard, depuis la ligne et la colonne de IMPLEMENTATION }
        BQMod[BNQ] := M;
        BQFile[BNQ] := FileI;
        BQLine[BNQ] := Lx.Tk.Line - 1;
        BQCol[BNQ] := Lx.Tk.Col;
        BQDefN[BNQ] := Lx.DefN;
        BQDefP[BNQ] := 0;
        If Lx.DefN > 0 Then
        Begin
          BQDefP[BNQ] := MemAlloc(Lx.DefN * SizeOf(LongInt));
          If BQDefP[BNQ] <> 0 Then Move(Lx.DefA, Pointer(BQDefP[BNQ])^, Lx.DefN * SizeOf(LongInt))
          Else BQDefN[BNQ] := 0;
        End;
        TxAdd(BQCond, '');
        BQDelphi[BNQ] := Lx.Delphi;
        BQNest[BNQ] := Lx.Nest;
        Inc(BNQ);
        LxCloseAll;
        Exit;
      End;
      Next;
      ParseImplementation;
    End;
  End
  Else ParseImplementation;
  LxCloseAll;
End;

{ implementation mise en attente }
Procedure ParseDeferred(Q : LongInt);
Var T : TText; Own : Boolean; M, K : LongInt;
Begin
  If Not BLoadText(BFileName(BQFile[Q]), T, Own) Then Exit;
  LxOpen(BQFile[Q], T, Own);
  Lx.Inc[0].L := BQLine[Q];
  Lx.Inc[0].P := BQCol[Q];
  Lx.Ln := TxGet(T, BQLine[Q]);
  Lx.DefN := BQDefN[Q];
  If Lx.DefN > 0 Then Move(Pointer(BQDefP[Q])^, Lx.DefA, Lx.DefN * SizeOf(LongInt));
  Lx.Delphi := BQDelphi[Q];
  Lx.Nest := BQNest[Q];
  M := BQMod[Q];
  PsInit(M);
  { unites de l'interface }
  For K := 0 To BNDep - 1 Do
    If (BDepFrom[K] = M) And (Ps.NUses < 256) Then
    Begin
      Ps.Uses0[Ps.NUses] := BDepTo[K];
      Inc(Ps.NUses);
    End;
  Next;
  If IsKw(kwIMPLEMENTATION) Then Next;
  ParseImplementation;
  LxCloseAll;
End;

{ symboles des unites standard sans source }
Procedure BStd(U, Kind : LongInt; L : String);
Var P, S : LongInt; W : String; T : TBTok;
Begin
  FillChar(T, SizeOf(T), 0);
  L := L + ' ';
  While L <> '' Do
  Begin
    P := Pos(' ', L);
    W := Copy(L, 1, P - 1);
    Delete(L, 1, P);
    If W = '' Then Continue;
    S := NewSym(NmOf(W), U, Kind, T);
    If S > 0 Then BSym(S)^.Flags := sfStd Or sfIntf;
    If (U = BSystem) And (W = 'String') Then BStrType := S;
  End;
End;

{ enregistrement standard : Nom champ1 champ2 ... }
Procedure BStdRec(U : LongInt; L : String);
Var P, S, F : LongInt; W : String; T : TBTok;
Begin
  FillChar(T, SizeOf(T), 0);
  L := L + ' ';
  S := 0;
  While L <> '' Do
  Begin
    P := Pos(' ', L);
    W := Copy(L, 1, P - 1);
    Delete(L, 1, P);
    If W = '' Then Continue;
    If S = 0 Then
    Begin
      S := NewSym(NmOf(W), U, skRecord, T);
      If S = 0 Then Exit;
      BSym(S)^.Flags := sfStd Or sfIntf;
    End
    Else
    Begin
      F := NewSym(NmOf(W), S, skField, T);
      If F > 0 Then BSym(F)^.Flags := sfStd;
    End;
  End;
End;

Function BStdUnit(U : LongInt; Const Name : String) : Boolean;
Begin
  BStdUnit := True;
  If Name = 'SYSTEM' Then
  Begin
    BStd(U, skType, 'Integer ShortInt LongInt Byte Word Boolean ByteBool WordBool LongBool Char Real Single Double');
    BStd(U, skType, 'Extended Comp String Pointer Text PChar Cardinal Int64 QWord SmallInt AnsiString ShortString');
    BStd(U, skType, 'WideChar WideString Currency PtrInt PtrUInt SizeInt DWord TObject TClass PInteger PByte');
    BStd(U, skType, 'LongWord AnsiChar NativeInt NativeUInt SizeUInt RawByteString UTF8String PString PShortInt');
    BStd(U, skType, 'PWord PSmallInt PLongInt PLongWord PDWord PCardinal PSingle PDouble PExtended PBoolean');
    BStd(U, skType, 'PPointer PPChar PInt64 PQWord PPtrUInt PPtrInt PWideChar PAnsiChar UnicodeString File');
    BStd(U, skFunc, 'Abs Addr ArcTan Assigned Chr Concat Copy Cos CSeg DSeg Eof Eoln Exp FilePos FileSize Frac');
    BStd(U, skFunc, 'Hi High Int IOResult Length Ln Lo Low MaxAvail MemAvail Odd Ofs Ord ParamCount ParamStr');
    BStd(U, skFunc, 'Pi Pos Pred Ptr Random Round SeekEof SeekEoln Seg SizeOf SPtr Sqr Sqrt SSeg Succ Swap');
    BStd(U, skFunc, 'Trunc TypeOf UpCase Sin LowerCase UpperCase');
    BStd(U, skProc, 'Append Assign BlockRead BlockWrite Break ChDir Close Continue Dec Delete Dispose Erase');
    BStd(U, skProc, 'Exit FillChar Flush FreeMem GetDir GetMem Halt Inc Include Exclude Insert MkDir Move New');
    BStd(U, skProc, 'Randomize Read ReadLn Rename Reset Rewrite RmDir RunError Seek SetTextBuf Str Truncate');
    BStd(U, skProc, 'Val Write WriteLn SetLength FillWord');
    BStd(U, skVar, 'ExitCode ExitProc ErrorAddr FileMode HeapOrg HeapPtr HeapEnd Input Output InOutRes');
    BStd(U, skVar, 'PrefixSeg RandSeed Test8087 Mem MemW MemL Port PortW HeapError FreeList OvrCodeList');
    BStd(U, skVar, 'StackLimit SelectorInc Seg0040 SegA000 SegB000 SegB800 FreeZero OvrHeapOrg OvrHeapEnd');
    BStd(U, skConst, 'True False MaxInt MaxLongInt');
  End
  Else If Name = 'DOS' Then
  Begin
    BStd(U, skProc, 'GetDate SetDate GetTime SetTime GetFTime SetFTime GetFAttr SetFAttr FindFirst FindNext');
    BStd(U, skProc, 'Exec SwapVectors Intr MsDos GetIntVec SetIntVec Keep GetCBreak SetCBreak GetVerify');
    BStd(U, skProc, 'SetVerify PackTime UnpackTime FSplit FindClose');
    BStd(U, skFunc, 'DiskFree DiskSize DosVersion DosExitCode EnvCount EnvStr GetEnv FExpand FSearch');
    BStd(U, skType, 'PathStr DirStr NameStr ExtStr ComStr');
    BStdRec(U, 'Registers AX BX CX DX BP SI DI DS ES Flags AL AH BL BH CL CH DL DH');
    BStdRec(U, 'DateTime Year Month Day Hour Min Sec');
    BStdRec(U, 'SearchRec Fill Attr Time Size Name');
    BStdRec(U, 'FileRec Handle Mode RecSize Private UserData Name');
    BStdRec(U, 'TextRec Handle Mode BufSize Private BufPos BufEnd BufPtr OpenFunc InOutFunc FlushFunc CloseFunc UserData Name Buffer');
    BStd(U, skConst, 'ReadOnly Hidden SysFile VolumeID Directory Archive AnyFile FCarry FParity FAuxiliary');
    BStd(U, skConst, 'FZero FSign FOverflow fmClosed fmInput fmOutput fmInOut');
    BStd(U, skVar, 'DosError');
  End
  Else If Name = 'CRT' Then
  Begin
    BStd(U, skProc, 'AssignCrt ClrEol ClrScr Delay DelLine GotoXY HighVideo InsLine LowVideo NormVideo');
    BStd(U, skProc, 'NoSound Sound TextBackground TextColor TextMode Window');
    BStd(U, skFunc, 'KeyPressed ReadKey WhereX WhereY');
    BStd(U, skConst, 'Black Blue Green Cyan Red Magenta Brown LightGray DarkGray LightBlue LightGreen');
    BStd(U, skConst, 'LightCyan LightRed LightMagenta Yellow White Blink BW40 CO40 BW80 CO80 Mono Font8x8');
    BStd(U, skConst, 'C40 C80');
    BStd(U, skVar, 'CheckBreak CheckEOF DirectVideo CheckSnow LastMode TextAttr WindMin WindMax');
  End
  Else If Name = 'STRINGS' Then
  Begin
    BStd(U, skFunc, 'StrLen StrEnd StrMove StrCopy StrECopy StrLCopy StrPCopy StrCat StrLCat StrComp');
    BStd(U, skFunc, 'StrIComp StrLComp StrLIComp StrPos StrScan StrRScan StrUpper StrLower StrPas StrNew');
    BStd(U, skProc, 'StrDispose');
  End
  Else If Name = 'OVERLAY' Then
  Begin
    BStd(U, skProc, 'OvrInit OvrInitEMS OvrSetBuf OvrClearBuf OvrSetRetry');
    BStd(U, skFunc, 'OvrGetBuf OvrGetRetry');
    BStd(U, skVar, 'OvrResult OvrTrapCount OvrLoadCount OvrFileMode OvrReadBuf');
    BStd(U, skConst, 'ovrOk ovrError ovrNotFound ovrNoMemory ovrIOError ovrNoEMSDriver ovrNoEMSMemory');
  End
  Else If Name = 'PRINTER' Then BStd(U, skVar, 'Lst')
  Else BStdUnit := False;
End;

{ unite Nm d'un Uses : symbole (cree, interface analysee) }
Function EnsureUnit(Nm : LongInt; Path : String; Var T : TBTok) : LongInt;
Var U, F : LongInt; N, Fn : String; SaveLx : TLxState; SavePs : TPsState; Z : TBTok;
Begin
  U := SyFind(0, Nm);
  If (U > 0) And IsModuleKind(BSym(U)^.Kind) Then
  Begin
    EnsureUnit := U;
    Exit;
  End;
  FillChar(Z, SizeOf(Z), 0);
  U := NewSym(Nm, 0, skUnit, Z);
  EnsureUnit := U;
  If U = 0 Then Exit;
  N := BPStr(BName(Nm)^.S + RdB(BName(Nm)^.S) + 1);
  Fn := '';
  If Path <> '' Then Fn := BFindFile(Path, DirOf(BFileName(T.FileI)), DirUnit);
  If Fn = '' Then Fn := BFindFile(Copy(N, 1, 8) + '.PAS', DirOf(BFileName(T.FileI)), DirUnit);
  If Fn = '' Then Fn := BFindFile(N + '.PP', DirOf(BFileName(T.FileI)), DirUnit);
  If Fn = '' Then
  Begin
    BSym(U)^.Flags := sfMissing;
    If BStdUnit(U, N) Then BSym(U)^.Flags := sfStd Else Inc(BMissing);
    Exit;
  End;
  F := BFileIndex(Fn);
  If F = 0 Then Exit;
  BSym(U)^.FileI := F;
  BSym(U)^.Line := 1;
  SaveLx := Lx;
  SavePs := Ps;
  ParseModuleFile(F, U, True);
  Lx := SaveLx;
  Ps := SavePs;
End;

{ libere toutes les tables }
Procedure BrFree;
Var K : LongInt;
Begin
  For K := 0 To MaxBrCh - 1 Do
  Begin
    If BSymCh[K] <> 0 Then MemFree(BSymCh[K], BrCh * SizeOf(TBSym));
    If BRefCh[K] <> 0 Then MemFree(BRefCh[K], BrCh * SizeOf(TBRef));
    If BNmCh[K] <> 0 Then MemFree(BNmCh[K], BrCh * SizeOf(TBName));
    BSymCh[K] := 0; BRefCh[K] := 0; BNmCh[K] := 0;
  End;
  For K := 0 To BNPool - 1 Do MemFree(BPoolCh[K], PoolChunk);
  BNPool := 0; BPoolUsed := 0;
  If BAlloc Then
  Begin
    MemFree(BNmHash, NmHashN * SizeOf(LongInt));
    MemFree(BSyHash, SyHashN * SizeOf(LongInt));
  End;
  BAlloc := False;
  TxClear(BFiles);
  For K := 0 To BNQ - 1 Do
    If BQDefP[K] <> 0 Then MemFree(BQDefP[K], BQDefN[K] * SizeOf(LongInt));
  TxClear(BQCond);
  BNSym := 0; BNRef := 0; BNNm := 0; BNFile := 0; BNDep := 0; BNQ := 0;
  BReady := False;
End;

{ symboles de la cible et d'Options, Compilateur }
{ symboles conditionnels de depart : les memes que ceux d'OS2PC pour la
  cible choisie (Compiler, Cible), plus ceux d'Options, Compilateur }
Function BrDefines : String;
Var S, C : String; P : LongInt;
Begin
  If TargetKind >= 6 Then S := ' CPU86 CPU87 VER10 VER20 VER40 '
  Else S := ' CPU86 CPU87 MSDOS VER10 VER20 VER40 ';
  If TPVer <= 3 Then S := S + 'VER50 ';
  If TPVer <= 2 Then S := S + 'VER55 ';
  If TPVer <= 1 Then S := S + 'VER60 ';
  If TPVer = 0 Then S := S + 'VER70 ';
  If TargetKind = 8 Then S := S + 'FPC DARWIN MACOS MACOS64 UNIX OS2PC CPUX86_64 CPUAMD64 CPU64 '
  Else If TargetKind = 9 Then S := S + 'FPC DARWIN MACOS MACOS64 UNIX OS2PC CPUAARCH64 CPUARM64 CPU64 '
  Else If TargetKind = 10 Then S := S + 'FPC LINUX ANDROID UNIX OS2PC CPUAARCH64 CPUARM64 CPU64 '
  Else If TargetKind >= 6 Then S := S + 'FPC LINUX UNIX OS2PC '
  Else If TargetKind <> 2 Then S := S + 'WIN32 FPC WINDOWS MSWINDOWS ';
  Case TargetKind Of
    0 : S := S + 'OS2PC OS2 ';          { OS2 : demande 268 }
    1 : S := S + 'OS2PC OS2LX OS2 ';
    3 : S := S + 'DPMI ';
    6 : S := S + 'LINUX32 CPU386 CPUI386 CPU32 ';
    7 : S := S + 'LINUX64 CPUX86_64 CPUAMD64 CPU64 ';
  End;
  C := UpStr(CondDefs) + ';';
  While C <> '' Do
  Begin
    P := 1;
    While (P < Length(C)) And (C[P] <> ';') And (C[P] <> ',') Do Inc(P);
    If (Trim(Copy(C, 1, P - 1)) <> '') And (Length(S) < 240) Then S := S + Trim(Copy(C, 1, P - 1)) + ' ';
    Delete(C, 1, P);
  End;
  BrDefines := S;
End;

{ analyse complete du projet dont le fichier principal est Main }
Function BrBuild(Main : String) : Boolean;
Var T : TBTok; F, M, K : LongInt; N : String; Tx0 : TText; Own0 : Boolean;
Begin
  BrBuild := False;
  BrFree;
  BFull := False;
  BLines := 0; BUnres := 0; BMissing := 0;
  BTime := KTicks;
  BLastDraw := 0;
  BNmHash := MemAlloc(NmHashN * SizeOf(LongInt));
  BSyHash := MemAlloc(SyHashN * SizeOf(LongInt));
  If (BNmHash = 0) Or (BSyHash = 0) Then Exit;
  BAlloc := True;
  FillChar(PByte(BNmHash)^, NmHashN * SizeOf(LongInt), 0);
  FillChar(PByte(BSyHash)^, SyHashN * SizeOf(LongInt), 0);
  TxInit(BFiles);
  TxInit(BQCond);
  TxAdd(BFiles, '');
  BNFile := 1;
  BNQ := 0; BQPos := 0;
  BNNm := 1;
  { nom 0 et symbole 0 (racine : programme et unites) reserves }
  FillChar(T, SizeOf(T), 0);
  BNmCh[0] := BAllocCh(BrCh * SizeOf(TBName));
  BSymCh[0] := BAllocCh(BrCh * SizeOf(TBSym));
  BRefCh[0] := BAllocCh(BrCh * SizeOf(TBRef));
  If BFull Then Exit;
  BNSym := 1;
  BNRef := 1;
  FillChar(BSym(0)^, SizeOf(TBSym), 0);
  FillChar(Ps, SizeOf(Ps), 0);
  NmSelf := NmOf('Self');
  BBaseDefs := BrDefines;
  BMainFile := FullPath(Main);
  BMainDir := DirOf(BMainFile);
  BSystem := NewSym(NmOf('System'), 0, skUnit, T);
  BSym(BSystem)^.Flags := sfStd;
  Dummy := Ord(BStdUnit(BSystem, 'SYSTEM'));
  BImplDos := 0;
  If TargetKind <= 1 Then
  Begin
    BImplDos := NewSym(NmOf('Dos'), 0, skUnit, T);
    BSym(BImplDos)^.Flags := sfStd;
    Dummy := Ord(BStdUnit(BImplDos, 'DOS'));
  End;
  F := BFileIndex(BMainFile);
  N := ChangeExt(NameOf(BMainFile), '');
  { nom du programme : celui de la ligne PROGRAM (sinon celui du fichier) }
  If BLoadText(BMainFile, Tx0, Own0) Then
  Begin
    LxOpen(F, Tx0, Own0);
    Next;
    If IsKw(kwPROGRAM) Or IsKw(kwUNIT) Or IsKw(kwLIBRARY) Then
    Begin
      Next;
      If Lx.Tk.K = tkId Then N := Lx.Tk.S;
    End;
    LxCloseAll;
    BLines := 0;
  End
  Else
  Begin
    BrFree;
    Exit;
  End;
  M := NewSym(NmOf(N), 0, skProgram, T);
  BMainSym := M;
  BSym(M)^.FileI := F;
  BSym(M)^.Line := 1;
  ParseModuleFile(F, M, False);
  { implementations des unites, dans l'ordre des Uses }
  While BQPos < BNQ Do
  Begin
    K := BQPos;
    Inc(BQPos);
    ParseDeferred(K);
  End;
  BTime := KTicks - BTime;
  BReady := True;
  BrProgress(True);
  BrBuild := True;
End;

{ ==================================================================== }
{ Partie 19 - Navigateur d'objets (2) : fenetres et commandes          }
{ ==================================================================== }
{ Les fenetres du navigateur (genre wkBrowse) montrent une liste de
  lignes (BwT) avec, pour chacune, une valeur (BwV) : un symbole (> 0),
  une reference (< 0, -numero) ou rien (0, ligne de titre).

    Objets   (Chercher, Objets)  : arbre de l'heritage des objets et des
                                   classes du projet ;
    Unites   (Chercher, Unites)  : le programme et ses unites ;
    Globaux  (Chercher, Globaux) : symboles globaux, tries ;
    Symbole  (Entree sur une ligne, Chercher, Symbole..., Ctrl+bouton
              droit dans l'editeur) : trois volets, Portee (membres d'un
              objet ou d'un enregistrement, symboles d'une unite,
              parametres et variables locales d'une routine), Heritage
              (ancetres et descendants) ou Dependances (Uses d'une
              unite, unites qui l'utilisent) et References (toutes les
              occurrences, avec la ligne du source).

  Entree parcourt la ligne (nouveau navigateur ou remplacement, selon
  Options, Navigateur) ; sur une reference, Entree va au source.
  Ctrl+Entree va au source, Espace le suit (le navigateur reste devant),
  Tab change de volet, Retour arriere revient au navigateur precedent,
  la frappe d'un nom y va (recherche incrementale), Alt+F10 ou le bouton
  droit ouvrent le menu local. L'analyse est refaite quand un fichier a
  change dans l'editeur, quand le fichier principal, la cible ou les
  symboles conditionnels ont change. }

Const
  bkObjects = 1; bkUnits = 2; bkGlobals = 3; bkSymbol = 4;
  MaxBHist = 24;
  MaxBCache = 4;

  { BrFilter : symboles montres }
  bfLabels = 1; bfConsts = 2; bfTypes = 4; bfVars = 8; bfProcs = 16; bfInherit = 32;
  { BrView }
  bvQualified = 1; bvSort = 2;
  { BrPrefs }
  bpAutoTrack = 1; bpCloseGoto = 2;

Var
  BwKind, BwSym, BwPane, BwPar, BwN, BwV, BwCap, BwHN : Array[0..MaxWin - 1] Of LongInt;
  BwT : Array[0..MaxWin - 1] Of TText;
  BwFind : Array[0..MaxWin - 1] Of String[40];
  BwKeyNm, BwKeyScope : Array[0..MaxWin - 1] Of String[63];
  BwKeyKind : Array[0..MaxWin - 1] Of LongInt;
  BwHKind, BwHSym, BwHPane, BwHSel, BwHTop : Array[0..MaxWin - 1, 0..MaxBHist - 1] Of LongInt;
  BrDirsUsed : String;
  BCFile, BCAge : Array[0..MaxBCache - 1] Of LongInt;
  BCT : Array[0..MaxBCache - 1] Of TText;
  BCOwn : Array[0..MaxBCache - 1] Of Boolean;
  BCClock : LongInt;
  BTmp, BTmpN, BTmpCap : LongInt;
  BrProgShown : Boolean;

Function PopupMenu(M, X, Y : LongInt) : LongInt; Forward;
Procedure BrowseSymbol; Forward;

{ ---- noms et textes des symboles ---- }

{ nom en majuscules (deuxieme chaine du pool) }
Function BNmUp(I : LongInt) : String;
Var A : LongInt;
Begin
  If (I <= 0) Or (I >= BNNm) Then BNmUp := ''
  Else
  Begin
    A := BName(I)^.S;
    BNmUp := BPStr(A + RdB(A) + 1);
  End;
End;

Function BSymName(S : LongInt) : String;
Begin
  If (S <= 0) Or (S >= BNSym) Then BSymName := ''
  Else If BSym(S)^.Name = 0 Then BSymName := '(anonyme)'
  Else BSymName := NmText(BSym(S)^.Name);
End;

{ nom qualifie : Unite.Nom, Objet.Membre }
Function BQualName(S : LongInt) : String;
Var P : LongInt; K : LongInt;
Begin
  BQualName := BSymName(S);
  If (S <= 0) Or (S >= BNSym) Then Exit;
  P := BSym(S)^.Scope;
  If (P <= 0) Or (P >= BNSym) Then Exit;
  K := BSym(P)^.Kind;
  If IsModuleKind(K) Or (K = skRecord) Or (K = skObject) Or (K = skClass) Then
    If BSym(P)^.Name <> 0 Then BQualName := NmText(BSym(P)^.Name) + '.' + BSymName(S);
End;

Function BKindName(K : LongInt) : String;
Begin
  Case K Of
    skProgram : BKindName := 'program';
    skUnit : BKindName := 'unit'#130;
    skLibrary : BKindName := 'library';
    skConst, skEnum : BKindName := 'const';
    skTConst : BKindName := 'const';
    skType, skRecord : BKindName := 'type';
    skObject : BKindName := 'objet';
    skClass : BKindName := 'classe';
    skVar : BKindName := 'var';
    skField : BKindName := 'champ';
    skParam : BKindName := 'param';
    skProc : BKindName := 'proc';
    skFunc : BKindName := 'func';
    skCtor : BKindName := 'constr';
    skDtor : BKindName := 'destr';
    skLabel : BKindName := 'label';
    skProp : BKindName := 'propr';
  Else
    BKindName := '?';
  End;
End;

{ le symbole passe-t-il le filtre d'Options, Navigateur ? }
Function BFilterOk(S : LongInt) : Boolean;
Var K : LongInt;
Begin
  K := BSym(S)^.Kind;
  Case K Of
    skLabel : BFilterOk := (BrFilter And bfLabels) <> 0;
    skConst, skEnum, skTConst : BFilterOk := (BrFilter And bfConsts) <> 0;
    skType, skRecord, skObject, skClass : BFilterOk := (BrFilter And bfTypes) <> 0;
    skVar, skField, skParam, skProp : BFilterOk := (BrFilter And bfVars) <> 0;
    skProc, skFunc, skCtor, skDtor : BFilterOk := (BrFilter And bfProcs) <> 0;
  Else
    BFilterOk := True;
  End;
End;

{ fichier et ligne de la declaration : FORMES.PAS(12) }
Function BWhere(S : LongInt) : String;
Var P : PBSym;
Begin
  BWhere := '';
  If (S <= 0) Or (S >= BNSym) Then Exit;
  P := BSym(S);
  If (P^.FileI = 0) Or (P^.FileI >= BNFile) Then Exit;
  BWhere := NameOf(BFileName(P^.FileI)) + '(' + IStr(P^.Line) + ')';
End;

{ ligne d'un symbole : genre, nom, declaration }
Function BItemText(S : LongInt; Qual : Boolean) : String;
Var P : PBSym; T : String;
Begin
  P := BSym(S);
  If Qual Then T := BQualName(S) Else T := BSymName(S);
  T := PadR(BKindName(P^.Kind) + ' ', 8) + T;
  If IsModuleKind(P^.Kind) Then
  Begin
    If (P^.Flags And sfMissing) <> 0 Then T := T + Acc('  (source introuvable)')
    Else If (P^.Flags And sfStd) <> 0 Then T := T + '  (standard)';
  End
  Else
  Begin
    If P^.Info <> 0 Then
    Begin
      If (Copy(BPStr(P^.Info), 1, 1) = '(') Or (Copy(BPStr(P^.Info), 1, 1) = ':') Then T := T + BPStr(P^.Info)
      Else T := T + ' ' + BPStr(P^.Info);
    End;
    If (P^.Flags And sfVirt) <> 0 Then T := T + '; virtual';
  End;
  BItemText := T;
End;

{ ---- lignes des fenetres ---- }

Procedure BwClear(W : LongInt);
Begin
  TxClear(BwT[W]);
  BwN[W] := 0;
End;

Procedure BwFreeAll(W : LongInt);
Begin
  BwClear(W);
  If BwV[W] <> 0 Then MemFree(BwV[W], BwCap[W] * SizeOf(LongInt));
  BwV[W] := 0;
  BwCap[W] := 0;
End;

Procedure BwAdd(W : LongInt; S : String; V : LongInt);
Var A, C : LongInt;
Begin
  If BwN[W] >= BwCap[W] Then
  Begin
    C := MaxI(256, BwCap[W] * 2);
    A := MemAlloc(C * SizeOf(LongInt));
    If A = 0 Then Exit;
    If BwV[W] <> 0 Then
    Begin
      Move(Pointer(BwV[W])^, Pointer(A)^, BwN[W] * SizeOf(LongInt));
      MemFree(BwV[W], BwCap[W] * SizeOf(LongInt));
    End;
    BwV[W] := A;
    BwCap[W] := C;
  End;
  TxAdd(BwT[W], S);
  WrL(BwV[W] + BwN[W] * SizeOf(LongInt), V);
  Inc(BwN[W]);
End;

Function BwVal(W, I : LongInt) : LongInt;
Begin
  If (I < 0) Or (I >= BwN[W]) Then BwVal := 0
  Else BwVal := RdL(BwV[W] + I * SizeOf(LongInt));
End;

{ ---- tableau temporaire de symboles (tri) ---- }

Procedure BTmpClear;
Begin
  BTmpN := 0;
End;

Procedure BTmpAdd(S : LongInt);
Var A, C : LongInt;
Begin
  If BTmpN >= BTmpCap Then
  Begin
    C := MaxI(1024, BTmpCap * 2);
    A := MemAlloc(C * SizeOf(LongInt));
    If A = 0 Then Exit;
    If BTmp <> 0 Then
    Begin
      Move(Pointer(BTmp)^, Pointer(A)^, BTmpN * SizeOf(LongInt));
      MemFree(BTmp, BTmpCap * SizeOf(LongInt));
    End;
    BTmp := A;
    BTmpCap := C;
  End;
  WrL(BTmp + BTmpN * SizeOf(LongInt), S);
  Inc(BTmpN);
End;

Function BTmpGet(I : LongInt) : LongInt;
Begin
  BTmpGet := RdL(BTmp + I * SizeOf(LongInt));
End;

Procedure BTmpSet(I, S : LongInt);
Begin
  WrL(BTmp + I * SizeOf(LongInt), S);
End;

{ ordre des noms (puis du genre et de la position) }
Var BSortRefs : Boolean;     { BTmpSort : references (fichier, ligne, colonne) }

Function BLess(A, B : LongInt) : Boolean;
Var U, V : String; P, Q : PBRef;
Begin
  If BSortRefs Then
  Begin
    P := BRef(A); Q := BRef(B);
    If P^.FileI <> Q^.FileI Then BLess := P^.FileI < Q^.FileI
    Else If P^.Line <> Q^.Line Then BLess := P^.Line < Q^.Line
    Else BLess := P^.Col < Q^.Col;
    Exit;
  End;
  U := BNmUp(BSym(A)^.Name);
  V := BNmUp(BSym(B)^.Name);
  If U <> V Then BLess := U < V
  Else BLess := A < B;
End;

{ tri par tas des elements From..BTmpN-1 du tableau temporaire }
Procedure BTmpSort(From : LongInt);
Var N, I, K, C, X : LongInt;

  Procedure Sift(Root, Last : LongInt);
  Var R, Ch, V : LongInt;
  Begin
    R := Root;
    V := BTmpGet(From + R);
    While R * 2 + 1 <= Last Do
    Begin
      Ch := R * 2 + 1;
      If (Ch < Last) And BLess(BTmpGet(From + Ch), BTmpGet(From + Ch + 1)) Then Inc(Ch);
      If BLess(V, BTmpGet(From + Ch)) Then
      Begin
        BTmpSet(From + R, BTmpGet(From + Ch));
        R := Ch;
      End
      Else Break;
    End;
    BTmpSet(From + R, V);
  End;

Begin
  N := BTmpN - From;
  If N < 2 Then Exit;
  For I := (N Div 2) - 1 DownTo 0 Do Sift(I, N - 1);
  For K := N - 1 DownTo 1 Do
  Begin
    X := BTmpGet(From);
    BTmpSet(From, BTmpGet(From + K));
    BTmpSet(From + K, X);
    Sift(0, K - 1);
  End;
  C := 0;
  If C = 0 Then ;
End;

{ ---- texte des lignes du source (references) ---- }

Procedure BCacheClear;
Var K : LongInt;
Begin
  For K := 0 To MaxBCache - 1 Do
  Begin
    If (BCFile[K] <> 0) And BCOwn[K] Then TxClear(BCT[K]);
    BCFile[K] := 0;
    BCOwn[K] := False;
  End;
End;

Function BLineText(F, L : LongInt) : String;
Var K, B : LongInt; S : String;
Begin
  BLineText := '';
  If (F <= 0) Or (F >= BNFile) Then Exit;
  Inc(BCClock);
  B := -1;
  For K := 0 To MaxBCache - 1 Do
    If BCFile[K] = F Then B := K;
  If B < 0 Then
  Begin
    B := 0;
    For K := 1 To MaxBCache - 1 Do
      If BCAge[K] < BCAge[B] Then B := K;
    If (BCFile[B] <> 0) And BCOwn[B] Then TxClear(BCT[B]);
    BCFile[B] := 0;
    If Not BLoadText(BFileName(F), BCT[B], BCOwn[B]) Then Exit;
    BCFile[B] := F;
  End;
  BCAge[B] := BCClock;
  If (L >= 1) And (L <= BCT[B].N) Then
  Begin
    S := TxGet(BCT[B], L - 1);
    For K := 1 To Length(S) Do If S[K] = #9 Then S[K] := ' ';
    BLineText := Trim(S);
  End;
End;

{ ---- contenu des fenetres ---- }

Function BIsObj(S : LongInt) : Boolean;
Var K : LongInt;
Begin
  K := BSym(S)^.Kind;
  BIsObj := ((K = skObject) Or (K = skClass)) And ((BSym(S)^.Flags And sfAnon) = 0);
End;

{ volet 1 disponible : objets (heritage) et modules (dependances) }
Function BPaneOk(S, P : LongInt) : Boolean;
Var K : LongInt;
Begin
  BPaneOk := True;
  If P <> 1 Then Exit;
  If (S <= 0) Or (S >= BNSym) Then
  Begin
    BPaneOk := False;
    Exit;
  End;
  K := BSym(S)^.Kind;
  BPaneOk := (K = skObject) Or (K = skClass) Or IsModuleKind(K);
End;

{ arbre des descendants de S (prefixe des lignes : traits) }
Procedure BTreeAdd(W, S : LongInt; Pre, Pre2 : String; From, Depth : LongInt);
Var K, N, Last, C : LongInt;
Begin
  BwAdd(W, Pre + BSymName(S), S);
  If (Depth > 30) Or (Length(Pre2) > 200) Then Exit;
  N := 0; Last := -1;
  For K := From To BTmpN - 1 Do
    If AncOf(BTmpGet(K)) = S Then
    Begin
      Inc(N);
      Last := K;
    End;
  For K := From To BTmpN - 1 Do
  Begin
    C := BTmpGet(K);
    If (C <> S) And (AncOf(C) = S) Then
    Begin
      If K = Last Then BTreeAdd(W, C, Pre2 + #192#196, Pre2 + '  ', From, Depth + 1)
      Else BTreeAdd(W, C, Pre2 + #195#196, Pre2 + #179' ', From, Depth + 1);
    End;
  End;
End;

Procedure BuildObjects(W : LongInt);
Var S, K, A : LongInt; Root : Boolean;
Begin
  BTmpClear;
  For S := 1 To BNSym - 1 Do
    If BIsObj(S) Then BTmpAdd(S);
  BTmpSort(0);
  For K := 0 To BTmpN - 1 Do
  Begin
    S := BTmpGet(K);
    A := AncOf(S);
    Root := (A = 0) Or (A = S) Or Not BIsObj(A);
    If Root Then BTreeAdd(W, S, '', '', 0, 0);
  End;
  If BwN[W] = 0 Then BwAdd(W, Acc('(aucun objet ni classe dans le projet)'), 0);
End;

Procedure BuildUnits(W : LongInt);
Var S, K : LongInt; T : String;
Begin
  BTmpClear;
  For S := 1 To BNSym - 1 Do
    If IsModuleKind(BSym(S)^.Kind) And (S <> BMainSym) And (BSym(S)^.Scope = 0) Then BTmpAdd(S);
  BTmpSort(0);
  If BMainSym > 0 Then
  Begin
    T := PadR(BItemText(BMainSym, False), 34) + BWhere(BMainSym);
    BwAdd(W, T, BMainSym);
  End;
  For K := 0 To BTmpN - 1 Do
  Begin
    S := BTmpGet(K);
    T := PadR(BItemText(S, False), 34) + BWhere(S);
    BwAdd(W, T, S);
  End;
End;

Procedure BuildGlobals(W : LongInt);
Var S, Sc, K : LongInt; P, Q : PBSym; Ok : Boolean;
Begin
  BTmpClear;
  For S := 1 To BNSym - 1 Do
  Begin
    P := BSym(S);
    Sc := P^.Scope;
    If (Sc <= 0) Or (P^.Name = 0) Or IsModuleKind(P^.Kind) Then Continue;
    Q := BSym(Sc);
    If Not IsModuleKind(Q^.Kind) Then Continue;
    If (Q^.Flags And sfStd) <> 0 Then Ok := P^.RefCnt > 0
    Else If (Q^.Kind = skUnit) And (Sc <> BMainSym) Then Ok := (P^.Flags And sfIntf) <> 0
    Else Ok := True;
    If Ok And BFilterOk(S) Then BTmpAdd(S);
  End;
  BTmpSort(0);
  For K := 0 To BTmpN - 1 Do
  Begin
    S := BTmpGet(K);
    BwAdd(W, BItemText(S, (BrView And bvQualified) <> 0), S);
  End;
  If BwN[W] = 0 Then BwAdd(W, Acc('(aucun symbole global)'), 0);
End;

{ enfants de S (champs, methodes, symboles d'une unite, locales), tries
  si l'option le demande ; Intf : 1 interface, 2 implementation, 0 tous }
Procedure BAddChildren(W, S, Intf : LongInt; Qual : Boolean);
Var C, From, K : LongInt; P : PBSym; Ok : Boolean;
Begin
  From := BTmpN;
  C := BSym(S)^.First;
  K := 0;
  While (C > 0) And (C < BNSym) And (K < 200000) Do
  Begin
    P := BSym(C);
    Ok := (P^.Name <> 0) And BFilterOk(C) And Not IsModuleKind(P^.Kind);
    If Ok And (Intf = 1) Then Ok := (P^.Flags And sfIntf) <> 0;
    If Ok And (Intf = 2) Then Ok := (P^.Flags And sfIntf) = 0;
    If Ok Then BTmpAdd(C);
    C := P^.Next;
    Inc(K);
  End;
  If (BrView And bvSort) <> 0 Then BTmpSort(From);
  For K := From To BTmpN - 1 Do
    BwAdd(W, BItemText(BTmpGet(K), Qual), BTmpGet(K));
  BTmpN := From;
End;

Function BHasChildren(S, Intf : LongInt) : Boolean;
Var C, K : LongInt; P : PBSym; Ok : Boolean;
Begin
  BHasChildren := False;
  C := BSym(S)^.First;
  K := 0;
  While (C > 0) And (C < BNSym) And (K < 200000) Do
  Begin
    P := BSym(C);
    Ok := (P^.Name <> 0) And BFilterOk(C) And Not IsModuleKind(P^.Kind);
    If Ok And (Intf = 1) Then Ok := (P^.Flags And sfIntf) <> 0;
    If Ok And (Intf = 2) Then Ok := (P^.Flags And sfIntf) = 0;
    If Ok Then
    Begin
      BHasChildren := True;
      Exit;
    End;
    C := P^.Next;
    Inc(K);
  End;
End;

Procedure BuildScope(W, S : LongInt);
Var P : PBSym; R, A, N, K : LongInt;
Begin
  P := BSym(S);
  BTmpClear;
  If (P^.Kind = skObject) Or (P^.Kind = skClass) Or (P^.Kind = skRecord) Then
  Begin
    BAddChildren(W, S, 0, False);
    If (BrFilter And bfInherit) <> 0 Then
    Begin
      A := AncOf(S);
      N := 0;
      While (A > 0) And (A <> S) And (N < 32) Do
      Begin
        BAddChildren(W, A, 0, True);
        A := AncOf(A);
        Inc(N);
      End;
    End;
  End
  Else If IsModuleKind(P^.Kind) Then
  Begin
    If (P^.Kind = skUnit) And (S <> BMainSym) Then
    Begin
      BAddChildren(W, S, 1, False);
      If BHasChildren(S, 2) Then
      Begin
        BwAdd(W, Acc('   '#196#196' implementation (priv^e) '#196#196), 0);
        BAddChildren(W, S, 2, False);
      End;
    End
    Else BAddChildren(W, S, 0, False);
  End
  Else If IsRoutineKind(P^.Kind) Then
  Begin
    BAddChildren(W, S, 0, False);
    If BwN[W] = 0 Then BwAdd(W, Acc('(ni param^etre ni variable locale)'), 0);
  End
  Else
  Begin
    If (P^.Scope > 0) And (P^.Scope < BNSym) Then
      BwAdd(W, Acc('D^eclar^e dans : ') + BItemText(P^.Scope, False), P^.Scope);
    R := P^.TypeSym;
    If (R > 0) And (R < BNSym) Then
    Begin
      BwAdd(W, 'Type : ' + BItemText(R, True), R);
      R := RecOf(R);
      If (R > 0) And (R <> P^.TypeSym) Then BwAdd(W, Acc('       ') + BItemText(R, True), R);
      If R > 0 Then BAddChildren(W, R, 0, False);
    End
    Else If P^.TypeNm <> 0 Then BwAdd(W, 'Type : ' + NmText(P^.TypeNm), 0);
  End;
  If BwN[W] = 0 Then BwAdd(W, Acc('(vide)'), 0);
End;

{ heritage d'un objet : ancetres, l'objet, ses descendants }
Procedure BuildInherit(W, S : LongInt);
Var Ch : Array[0..31] Of LongInt; N, K, A, D : LongInt;
Begin
  N := 0;
  A := S;
  While (A > 0) And (N < 32) Do
  Begin
    Ch[N] := A;
    Inc(N);
    A := AncOf(A);
    If A = S Then Break;
  End;
  { ancetres, de la racine au parent : profondeur D }
  For K := N - 1 DownTo 1 Do
  Begin
    D := N - 1 - K;
    If D = 0 Then BwAdd(W, BSymName(Ch[K]), Ch[K])
    Else BwAdd(W, PadR('', 2 * (D - 1)) + #192#196 + BSymName(Ch[K]), Ch[K]);
  End;
  BTmpClear;
  For A := 1 To BNSym - 1 Do
    If BIsObj(A) Then BTmpAdd(A);
  BTmpSort(0);
  D := N - 1;
  If D = 0 Then BTreeAdd(W, S, '', '', 0, 0)
  Else BTreeAdd(W, S, PadR('', 2 * (D - 1)) + #192#196, PadR('', 2 * D), 0, 0);
End;

{ dependances d'une unite : Uses, et unites qui l'utilisent }
Procedure BuildDeps(W, S : LongInt);
Var K, N : LongInt; T : String;
Begin
  BwAdd(W, Acc('Utilise :'), 0);
  N := 0;
  For K := 0 To BNDep - 1 Do
    If BDepFrom[K] = S Then
    Begin
      T := '  ' + PadR(BSymName(BDepTo[K]), 20);
      If BDepImpl[K] Then T := T + 'implementation' Else T := T + 'interface     ';
      If (BDepFile[K] > 0) And (BDepFile[K] < BNFile) Then
        T := T + '  ' + NameOf(BFileName(BDepFile[K])) + '(' + IStr(BDepLine[K]) + ')';
      BwAdd(W, T, BDepTo[K]);
      Inc(N);
    End;
  If N = 0 Then BwAdd(W, Acc('  (aucune unit^e)'), 0);
  BwAdd(W, '', 0);
  BwAdd(W, Acc('Utilis^e par :'), 0);
  N := 0;
  For K := 0 To BNDep - 1 Do
    If BDepTo[K] = S Then
    Begin
      T := '  ' + PadR(BSymName(BDepFrom[K]), 20);
      If BDepImpl[K] Then T := T + 'implementation' Else T := T + 'interface     ';
      If (BDepFile[K] > 0) And (BDepFile[K] < BNFile) Then
        T := T + '  ' + NameOf(BFileName(BDepFile[K])) + '(' + IStr(BDepLine[K]) + ')';
      BwAdd(W, T, BDepFrom[K]);
      Inc(N);
    End;
  If N = 0 Then BwAdd(W, Acc('  (aucune unit^e)'), 0);
End;

Procedure BuildRefs(W, S : LongInt);
Var R, N, I : LongInt; Q : PBRef; T, M : String;
Begin
  { les references, triees par fichier, ligne et colonne }
  BTmpClear;
  R := BSym(S)^.RefHead;
  N := 0;
  While (R > 0) And (R < BNRef) And (N < 400000) Do
  Begin
    BTmpAdd(R);
    R := BRef(R)^.Next;
    Inc(N);
  End;
  BSortRefs := True;
  BTmpSort(0);
  BSortRefs := False;
  For I := 0 To BTmpN - 1 Do
  Begin
    R := BTmpGet(I);
    Q := BRef(R);
    Case Q^.RK Of
      rkDecl : M := 'd'#130'cl';
      rkImpl : M := 'impl';
    Else
      M := '    ';
    End;
    T := PadR(NameOf(BFileName(Q^.FileI)) + '(' + IStr(Q^.Line) + ')', 19) + M + '  ' + BLineText(Q^.FileI, Q^.Line);
    BwAdd(W, Copy(T, 1, 250), -R);
  End;
  BTmpClear;
  If BwN[W] = 0 Then BwAdd(W, Acc('(aucune r^ef^erence)'), 0);
End;

Procedure BwBuild(W : LongInt);
Var S : LongInt;
Begin
  BwClear(W);
  If Not BReady Then Exit;
  S := BwSym[W];
  Case BwKind[W] Of
    bkObjects : BuildObjects(W);
    bkUnits : BuildUnits(W);
    bkGlobals : BuildGlobals(W);
    bkSymbol :
      If (S > 0) And (S < BNSym) Then
      Begin
        If Not BPaneOk(S, BwPane[W]) Then BwPane[W] := 0;
        Case BwPane[W] Of
          0 : BuildScope(W, S);
          1 :
            If IsModuleKind(BSym(S)^.Kind) Then BuildDeps(W, S) Else BuildInherit(W, S);
          2 : BuildRefs(W, S);
        End;
      End;
  End;
  If Wins[W].Sel >= BwN[W] Then Wins[W].Sel := BwN[W] - 1;
  If Wins[W].Sel < 0 Then Wins[W].Sel := 0;
End;

{ ---- etat de l'analyse ---- }

Function BrMainName : String;
Var W, D, K : LongInt; U : String;
Begin
  BrMainName := '';
  If PrimaryFile <> '' Then
  Begin
    BrMainName := PrimaryFile;
    Exit;
  End;
  W := ActiveWin;
  If (W < 0) Or (Wins[W].Kind <> wkEdit) Or (Wins[W].Doc <= 0) Then W := TopEditWin;
  If W < 0 Then Exit;
  D := Wins[W].Doc;
  If Docs[D].FileName = '' Then Exit;
  BrMainName := Docs[D].FileName;
  { un fichier du projet deja analyse (unite, inclusion, ouverte par
    Aller au source) : le programme analyse reste le fichier principal }
  If BReady And (BMainFile <> '') And ((DocOfFile(BMainFile) > 0) Or FileExists(BMainFile)) Then
  Begin
    U := UpStr(FullPath(Docs[D].FileName));
    For K := 1 To BNFile - 1 Do
      If UpStr(TxGet(BFiles, K)) = U Then
      Begin
        BrMainName := BMainFile;
        Exit;
      End;
  End;
End;

Function BrDocSum : LongInt;
Var D, N : LongInt;
Begin
  N := 0;
  For D := 1 To MaxDoc - 1 Do
    If Docs[D].Used And (DocEdits[D] > 0) Then N := N + DocEdits[D] * 7 + D;
  BrDocSum := N;
End;

Function BrStale(M : String) : Boolean;
Begin
  BrStale := Not BReady Or (UpStr(FullPath(M)) <> UpStr(BMainFile)) Or (BBaseDefs <> BrDefines) Or
             (BrDocSum <> BEdits) Or (BrDirsUsed <> DirUnit + '|' + DirInc);
End;

{ cle d'un symbole (pour le retrouver apres une nouvelle analyse) }
Procedure BwSetKey(W : LongInt);
Var S : LongInt;
Begin
  S := BwSym[W];
  BwKeyNm[W] := ''; BwKeyScope[W] := ''; BwKeyKind[W] := 0;
  If (S <= 0) Or (S >= BNSym) Then Exit;
  BwKeyNm[W] := BSymName(S);
  BwKeyKind[W] := BSym(S)^.Kind;
  If (BSym(S)^.Scope > 0) And (BSym(S)^.Scope < BNSym) Then BwKeyScope[W] := BSymName(BSym(S)^.Scope);
End;

Function BrFindKey(Nm, Sc : String; Kd : LongInt) : LongInt;
Var N, I, Any : LongInt;
Begin
  BrFindKey := 0;
  N := NmFind(Nm, UpStr(Nm), False);
  If N = 0 Then Exit;
  I := BName(N)^.First;
  Any := 0;
  While (I > 0) And (I < BNSym) Do
  Begin
    If BSym(I)^.Kind = Kd Then
    Begin
      If Any = 0 Then Any := I;
      If (BSym(I)^.Scope > 0) And (UpStr(BSymName(BSym(I)^.Scope)) = UpStr(Sc)) Then
      Begin
        BrFindKey := I;
        Exit;
      End;
    End;
    I := BSym(I)^.NNext;
  End;
  BrFindKey := Any;
End;

{ apres une nouvelle analyse : les fenetres retrouvent leur symbole }
Procedure BrRefreshWins;
Var W, S : LongInt;
Begin
  BCacheClear;
  For W := 0 To MaxWin - 1 Do
    If Wins[W].Used And (Wins[W].Kind = wkBrowse) Then
    Begin
      BwHN[W] := 0;
      If BwKind[W] = bkSymbol Then
      Begin
        S := BrFindKey(BwKeyNm[W], BwKeyScope[W], BwKeyKind[W]);
        If S = 0 Then
        Begin
          BwFreeAll(W);
          CloseWinRaw(W);
          Continue;
        End;
        BwSym[W] := S;
      End;
      BwBuild(W);
    End;
End;

{ boite de progression de l'analyse }
Procedure BrProgress(Final : Boolean);
Var X, Y : LongInt; T : String;
Begin
  If TestMode Then Exit;
  If Not Final And (KTicks - BLastDraw < 120) Then Exit;
  BLastDraw := KTicks;
  X := (ScrW - 50) Div 2; Y := (ScrH - 7) Div 2;
  FillR(X, Y, X + 49, Y + 6, ' ', Pal[clDlg]);
  Frame(X, Y, X + 49, Y + 6, Pal[clDlgFrame], True);
  FrameTitle(X, X + 49, Y, Acc('Navigateur d''objets'), Pal[clDlgFrame]);
  If Final Then T := Acc('Analyse termin^ee') Else T := Acc('Analyse : ') + NameOf(BFileName(Lx.Inc[Lx.Dep].FileI));
  PutS(X + 3, Y + 2, PadR(Copy(T, 1, 44), 44), Pal[clDlg]);
  T := IStr(BLines) + ' lignes, ' + IStr(BNFile - 1) + ' fichiers, ' + IStr(BNSym) + Acc(' symboles');
  PutS(X + 3, Y + 4, PadR(Copy(T, 1, 44), 44), Pal[clDlg]);
  Shadow(X, Y, X + 49, Y + 6);
  BrProgShown := True;
  Flush;
End;

{ analyse a jour (refaite si besoin) ; faux si impossible }
Function BrEnsure : Boolean;
Var M : String; W : LongInt;
Begin
  BrEnsure := False;
  M := BrMainName;
  If M = '' Then
  Begin
    If BReady Then
    Begin
      BrEnsure := True;
      Exit;
    End;
    ErrorBox(Acc('Le navigateur analyse le fichier principal (Compiler, Fichier principal) ou le fichier de la fen^xtre active : enregistrez-le d''abord.'));
    Exit;
  End;
  M := FullPath(M);
  If Not BrStale(M) Then
  Begin
    BrEnsure := True;
    Exit;
  End;
  If (DocOfFile(M) < 0) And Not FileExists(M) Then
  Begin
    ErrorBox(Acc('Fichier introuvable : ') + M);
    Exit;
  End;
  BCacheClear;
  BrProgShown := False;
  If Not BrBuild(M) Then
  Begin
    { plus d'informations : les navigateurs ouverts se ferment }
    For W := 0 To MaxWin - 1 Do
      If Wins[W].Used And (Wins[W].Kind = wkBrowse) Then CloseWinRaw(W);
    Invalidate;
    ErrorBox(Acc('Analyse impossible : ') + M);
    Exit;
  End;
  BEdits := BrDocSum;
  BrDirsUsed := DirUnit + '|' + DirInc;
  If BrProgShown Then Invalidate;
  BrRefreshWins;
  StatusInfo := Acc('Navigateur : ') + IStr(BLines) + ' lignes, ' + IStr(BNSym) + Acc(' symboles, ') +
                IStr(BNRef) + Acc(' r^ef^erences (') + IStr(BTime) + ' ms)';
  If BFull Then InfoBox(Acc('M^emoire insuffisante : les informations du navigateur sont incompl^gtes.'));
  BrEnsure := True;
End;

{ ---- fenetres ---- }

Function BwTitle(W : LongInt) : String;
Begin
  If Not BReady Or ((BwKind[W] = bkSymbol) And ((BwSym[W] <= 0) Or (BwSym[W] >= BNSym))) Then
  Begin
    BwTitle := 'Navigateur';
    Exit;
  End;
  Case BwKind[W] Of
    bkObjects : BwTitle := 'Objets';
    bkUnits : BwTitle := Acc('Unit^es');
    bkGlobals : BwTitle := 'Globaux';
  Else
    BwTitle := BKindName(BSym(BwSym[W])^.Kind) + ' : ' + BQualName(BwSym[W]);
  End;
End;

Function BwListTop(W : LongInt) : LongInt;
Begin
  If BwKind[W] = bkSymbol Then BwListTop := Wins[W].Y1 + 3 Else BwListTop := Wins[W].Y1 + 1;
End;

Function BwRows(W : LongInt) : LongInt;
Begin
  BwRows := MaxI(1, Wins[W].Y2 - BwListTop(W));
End;

Function BPaneName(S, P : LongInt) : String;
Begin
  Case P Of
    0 : BPaneName := Acc('Port^ee');
    1 : If (S > 0) And (S < BNSym) And IsModuleKind(BSym(S)^.Kind) Then BPaneName := Acc('D^ependances')
        Else BPaneName := Acc('H^eritage');
  Else
    BPaneName := Acc('R^ef^erences');
  End;
End;

{ colonne du volet P sur la ligne des onglets }
Function BTabX(W, P : LongInt) : LongInt;
Var X, K : LongInt;
Begin
  X := Wins[W].X1 + 2;
  For K := 0 To P - 1 Do X := X + Length(BPaneName(BwSym[W], K)) + 4;
  BTabX := X;
End;

Procedure DrawBrowseWin(W : LongInt; Act : Boolean);
Var X1, Y1, X2, Y2, Y0, R, K, I, A, P, V, X : LongInt; T : String;
Begin
  X1 := Wins[W].X1; Y1 := Wins[W].Y1; X2 := Wins[W].X2; Y2 := Wins[W].Y2;
  FillR(X1, Y1, X2, Y2, ' ', Pal[clMsgText]);
  WinFrame(W, Act, Pal[clMsgFrame], Pal[clMsgFrameAct], (Pal[clMsgFrame] And $F0) Or $0A, BwTitle(W));
  Y0 := BwListTop(W);
  If BwKind[W] = bkSymbol Then
  Begin
    For P := 0 To 2 Do
    Begin
      X := BTabX(W, P);
      T := ' ' + BPaneName(BwSym[W], P) + ' ';
      If P = BwPane[W] Then A := Pal[clMsgSel]
      Else If BPaneOk(BwSym[W], P) Then A := Pal[clMsgText]
      Else A := (Pal[clMsgText] And $F0) Or $08;
      If X + Length(T) < X2 Then PutS(X, Y1 + 1, T, A);
    End;
    T := '';
    If (BwSym[W] > 0) And (BwSym[W] < BNSym) Then T := BItemText(BwSym[W], True) + '   ' + BWhere(BwSym[W]);
    PutS(X1 + 2, Y1 + 2, Copy(T, 1, X2 - X1 - 3), Pal[clHelpHead]);
  End;
  R := Y2 - Y0;
  If Wins[W].Sel >= BwN[W] Then Wins[W].Sel := BwN[W] - 1;
  If Wins[W].Sel < 0 Then Wins[W].Sel := 0;
  If Wins[W].Sel < Wins[W].TopL Then Wins[W].TopL := Wins[W].Sel;
  If Wins[W].Sel >= Wins[W].TopL + R Then Wins[W].TopL := Wins[W].Sel - R + 1;
  If Wins[W].TopL < 0 Then Wins[W].TopL := 0;
  For K := 0 To R - 1 Do
  Begin
    I := Wins[W].TopL + K;
    If I >= BwN[W] Then Break;
    V := BwVal(W, I);
    A := Pal[clMsgText];
    If V = 0 Then A := Pal[clHelpHead];
    If I = Wins[W].Sel Then
    Begin
      If Act Then A := Pal[clMsgSel] Else A := (Pal[clMsgText] And $F0) Or $0F;
      FillR(X1 + 1, Y0 + K, X2 - 1, Y0 + K, ' ', A);
    End;
    PutS(X1 + 2, Y0 + K, Copy(TxGet(BwT[W], I), 1 + Wins[W].LeftC, X2 - X1 - 3), A);
  End;
  If Act Then
  Begin
    VScroll(X2, Y0, Y2 - 1, Wins[W].Sel, MaxI(1, BwN[W]), Pal[clMsgScroll]);
    T := ' ' + IStr(Wins[W].Sel + 1) + '/' + IStr(BwN[W]) + ' ';
    If BwFind[W] <> '' Then T := Acc(' Chercher : ') + BwFind[W] + T;
    If X1 + 3 + Length(T) < X2 - 2 Then PutS(X1 + 3, Y2, T, Pal[clMsgFrameAct]);
  End;
End;

Procedure BwFreeHist(W : LongInt);
Begin
  BwHN[W] := 0;
End;

Function NewBrowseWin(Kind, S, Par : LongInt) : LongInt;
Var W, K, N : LongInt;
Begin
  NewBrowseWin := -1;
  N := 0;
  For K := 0 To MaxWin - 1 Do
    If Wins[K].Used And (Wins[K].Kind = wkBrowse) Then Inc(N);
  N := N Mod 6;
  W := NewWin(wkBrowse, -1, 2 + N, DeskTop + 1 + N, ScrW - 3 - (5 - N), DeskBot - 1);
  If W < 0 Then
  Begin
    ErrorBox(Acc('Trop de fen^xtres ouvertes.'));
    Exit;
  End;
  BwKind[W] := Kind;
  BwSym[W] := S;
  BwPar[W] := Par;
  BwPane[W] := 0;
  If (Kind = bkSymbol) And (BrPane = 1) Then BwPane[W] := 2;
  BwFind[W] := '';
  BwHN[W] := 0;
  { lignes d'un ancien navigateur de cette place : liberees ici }
  BwFreeAll(W);
  BwSetKey(W);
  BwBuild(W);
  NewBrowseWin := W;
End;

{ ouvre (ou ramene) la fenetre Objets, Unites ou Globaux }
Procedure BrOpenList(Kind : LongInt);
Var W : LongInt;
Begin
  If Not BrEnsure Then Exit;
  For W := 0 To MaxWin - 1 Do
    If Wins[W].Used And (Wins[W].Kind = wkBrowse) And (BwKind[W] = Kind) Then
    Begin
      ActivateWin(W);
      BwBuild(W);
      Exit;
    End;
  Dummy := NewBrowseWin(Kind, 0, -1);
End;

{ parcourir le symbole S depuis la fenetre W (W < 0 : depuis l'editeur) }
Procedure BrBrowseSym(W, S : LongInt);
Var H : LongInt;
Begin
  If (S <= 0) Or (S >= BNSym) Then Exit;
  If (W >= 0) And (BrSub = 1) Then
  Begin
    { remplacer le navigateur : l'etat actuel va dans l'historique }
    If BwHN[W] >= MaxBHist Then
    Begin
      For H := 1 To MaxBHist - 1 Do
      Begin
        BwHKind[W, H - 1] := BwHKind[W, H]; BwHSym[W, H - 1] := BwHSym[W, H];
        BwHPane[W, H - 1] := BwHPane[W, H]; BwHSel[W, H - 1] := BwHSel[W, H];
        BwHTop[W, H - 1] := BwHTop[W, H];
      End;
      BwHN[W] := MaxBHist - 1;
    End;
    H := BwHN[W];
    BwHKind[W, H] := BwKind[W]; BwHSym[W, H] := BwSym[W]; BwHPane[W, H] := BwPane[W];
    BwHSel[W, H] := Wins[W].Sel; BwHTop[W, H] := Wins[W].TopL;
    Inc(BwHN[W]);
    BwKind[W] := bkSymbol;
    BwSym[W] := S;
    If BrPane = 1 Then BwPane[W] := 2 Else BwPane[W] := 0;
    Wins[W].Sel := 0; Wins[W].TopL := 0; Wins[W].LeftC := 0;
    BwFind[W] := '';
    BwSetKey(W);
    BwBuild(W);
  End
  Else Dummy := NewBrowseWin(bkSymbol, S, W);
End;

{ navigateur precedent }
Procedure BrBack(W : LongInt);
Var H, P : LongInt;
Begin
  If (W < 0) Or (Wins[W].Kind <> wkBrowse) Then Exit;
  If BwHN[W] > 0 Then
  Begin
    Dec(BwHN[W]);
    H := BwHN[W];
    BwKind[W] := BwHKind[W, H]; BwSym[W] := BwHSym[W, H]; BwPane[W] := BwHPane[W, H];
    BwFind[W] := '';
    BwSetKey(W);
    BwBuild(W);
    Wins[W].Sel := BwHSel[W, H]; Wins[W].TopL := BwHTop[W, H];
    Exit;
  End;
  P := BwPar[W];
  If (P >= 0) And Wins[P].Used And (Wins[P].Kind = wkBrowse) Then
  Begin
    BwFreeAll(W);
    CloseWinRaw(W);
    ActivateWin(P);
  End
  Else StatusInfo := Acc('Pas de navigateur pr^ec^edent');
End;

{ colonne (dans l'editeur) du nom Nm le plus proche de la colonne C }
Function BColInDoc(D, L, C : LongInt; Nm : String) : LongInt;
Var S, U : String; P, Best, K : LongInt;
Begin
  BColInDoc := C;
  If (L < 0) Or (L >= DN(D)) Or (Nm = '') Then Exit;
  S := DLine(D, L);
  U := UpStr(S);
  Nm := UpStr(Nm);
  Best := -1;
  P := 1;
  While P + Length(Nm) - 1 <= Length(U) Do
  Begin
    If Copy(U, P, Length(Nm)) = Nm Then
      If (Best < 0) Or (Abs(P - 1 - C) < Abs(Best - C)) Then Best := P - 1;
    Inc(P);
  End;
  K := Best;
  If K >= 0 Then BColInDoc := K;
End;

Function DocOfName(N : String) : LongInt;
Begin
  DocOfName := DocOfFile(FullPath(N));
End;

{ aller au source de la ligne I de la fenetre W (Track : le navigateur
  reste devant) }
Procedure BrGoSource(W, I : LongInt; Track : Boolean);
Var V, F, L, C, D, EW : LongInt; Nm, N : String;
Begin
  V := BwVal(W, I);
  If V < 0 Then
  Begin
    F := BRef(-V)^.FileI; L := BRef(-V)^.Line; C := BRef(-V)^.Col;
    Nm := BSymName(BwSym[W]);
  End
  Else If V > 0 Then
  Begin
    F := BSym(V)^.FileI; L := BSym(V)^.Line; C := BSym(V)^.Col;
    Nm := BSymName(V);
    If IsModuleKind(BSym(V)^.Kind) Then Nm := '';
  End
  Else Exit;
  If (F <= 0) Or (F >= BNFile) Then
  Begin
    StatusInfo := Acc('Symbole standard : pas de source');
    Exit;
  End;
  N := BFileName(F);
  D := DocOfName(N);
  If D < 0 Then D := OpenFile(N, 0);
  If D <= 0 Then Exit;
  EW := WinOfDoc(D);
  ActivateWin(EW);
  GotoPos(D, L - 1, BColInDoc(D, L - 1, C - 1, Nm));
  CenterCursor(EW);
  StatusInfo := NameOf(N) + Acc(', ligne ') + IStr(L);
  If Track Then ActivateWin(W)
  Else If (BrPrefs And bpCloseGoto) <> 0 Then
  Begin
    BwFreeAll(W);
    CloseWinRaw(W);
  End;
End;

{ Entree sur la ligne I }
Procedure BrEnter(W, I : LongInt);
Var V : LongInt;
Begin
  V := BwVal(W, I);
  If V < 0 Then BrGoSource(W, I, False)
  Else If V > 0 Then BrBrowseSym(W, V);
End;

Procedure BrSetPane(W, P : LongInt);
Var K : LongInt;
Begin
  If BwKind[W] <> bkSymbol Then Exit;
  P := (P + 3) Mod 3;
  If Not BPaneOk(BwSym[W], P) Then Exit;
  BwPane[W] := P;
  Wins[W].Sel := 0; Wins[W].TopL := 0; Wins[W].LeftC := 0;
  BwFind[W] := '';
  BwBuild(W);
  { heritage : la ligne de l'objet lui-meme }
  If P = 1 Then
    For K := 0 To BwN[W] - 1 Do
      If BwVal(W, K) = BwSym[W] Then
      Begin
        Wins[W].Sel := K;
        Exit;
      End;
End;

Procedure BrNextPane(W, Dir : LongInt);
Var P, K : LongInt;
Begin
  If BwKind[W] <> bkSymbol Then Exit;
  P := BwPane[W];
  For K := 1 To 3 Do
  Begin
    P := (P + Dir + 3) Mod 3;
    If BPaneOk(BwSym[W], P) Then
    Begin
      BrSetPane(W, P);
      Exit;
    End;
  End;
End;

{ texte cherche par la frappe : le nom de la ligne (apres le genre) }
Function BwItemName(W, I : LongInt) : String;
Var V : LongInt;
Begin
  V := BwVal(W, I);
  If V > 0 Then BwItemName := BNmUp(BSym(V)^.Name)
  Else BwItemName := UpStr(Trim(TxGet(BwT[W], I)));
End;

Procedure BrIncSearch(W : LongInt);
Var K, I, N : LongInt; U : String;
Begin
  U := UpStr(BwFind[W]);
  N := BwN[W];
  For K := 0 To N - 1 Do
  Begin
    I := (Wins[W].Sel + K) Mod MaxI(1, N);
    If Copy(BwItemName(W, I), 1, Length(U)) = U Then
    Begin
      Wins[W].Sel := I;
      Exit;
    End;
  End;
End;

{ commandes du menu local (et de Chercher) sur la fenetre active }
Procedure BrLocalCmd(W, Cmd : LongInt);
Begin
  If (W < 0) Or (Wins[W].Kind <> wkBrowse) Then Exit;
  Case Cmd Of
    cmBrBrowse : BrEnter(W, Wins[W].Sel);
    cmBrGoto : BrGoSource(W, Wins[W].Sel, False);
    cmBrTrack : BrGoSource(W, Wins[W].Sel, True);
    cmBrPane : BrNextPane(W, 1);
    cmBrPrev : BrBack(W);
  End;
End;

Procedure BrowseKey(W : LongInt; Var E : TEvent);
Var R, K, Old : LongInt;
Begin
  R := BwRows(W);
  K := E.Key;
  Old := Wins[W].Sel;
  If (K = kbEnter) And CtrlDown(E) Then K := 10;
  If K = kbUp Then Dec(Wins[W].Sel)
  Else If K = kbDown Then Inc(Wins[W].Sel)
  Else If K = kbPgUp Then Wins[W].Sel := Wins[W].Sel - R
  Else If K = kbPgDn Then Wins[W].Sel := Wins[W].Sel + R
  Else If (K = kbHome) Or (K = kbCtPgUp) Then Wins[W].Sel := 0
  Else If (K = kbEnd) Or (K = kbCtPgDn) Then Wins[W].Sel := BwN[W] - 1
  Else If K = kbLeft Then Wins[W].LeftC := MaxI(0, Wins[W].LeftC - 4)
  Else If K = kbRight Then Wins[W].LeftC := MinI(200, Wins[W].LeftC + 4)
  Else If K = kbTab Then BrNextPane(W, 1)
  Else If K = kbShTab Then BrNextPane(W, -1)
  Else If K = kbEnter Then
  Begin
    BwFind[W] := '';
    BrEnter(W, Wins[W].Sel);
    Exit;
  End
  Else If K = 10 Then
  Begin
    BwFind[W] := '';
    BrGoSource(W, Wins[W].Sel, False);
    Exit;
  End
  Else If K = 32 Then
  Begin
    BrGoSource(W, Wins[W].Sel, True);
    Exit;
  End
  Else If K = kbBack Then
  Begin
    If BwFind[W] <> '' Then Delete(BwFind[W], Length(BwFind[W]), 1)
    Else BrBack(W);
    Exit;
  End
  Else If K = kbEsc Then
  Begin
    If BwFind[W] <> '' Then BwFind[W] := ''
    Else
    Begin
      BwFreeAll(W);
      CloseWinRaw(W);
    End;
    Exit;
  End
  Else If (K = Ord('-')) And (BwFind[W] = '') Then
  Begin
    BrBack(W);
    Exit;
  End
  Else If (K > 32) And (K < 256) Then
  Begin
    If Length(BwFind[W]) < 40 Then BwFind[W] := BwFind[W] + Chr(K);
    BrIncSearch(W);
  End;
  If Wins[W].Sel >= BwN[W] Then Wins[W].Sel := BwN[W] - 1;
  If Wins[W].Sel < 0 Then Wins[W].Sel := 0;
  If (K <> 0) And ((K < 32) Or (K > 255)) Then BwFind[W] := '';
  { suivre le source automatiquement (volet References) }
  If ((BrPrefs And bpAutoTrack) <> 0) And (Wins[W].Sel <> Old) And (BwVal(W, Wins[W].Sel) < 0) Then
    BrGoSource(W, Wins[W].Sel, True);
End;

Procedure BrowseMouse(W : LongInt; Var E : TEvent);
Var I, Y0, P, K : LongInt;
Begin
  Y0 := BwListTop(W);
  If E.Btn = 2 Then
  Begin
    I := Wins[W].TopL + E.MY - Y0;
    If (E.MY >= Y0) And (I < BwN[W]) Then Wins[W].Sel := I;
    K := PopupMenu(mnBrLocal, E.MX, E.MY);
    If K > 0 Then ExecCmd(K);
    Exit;
  End;
  If (BwKind[W] = bkSymbol) And (E.MY = Wins[W].Y1 + 1) Then
  Begin
    For P := 0 To 2 Do
      If (E.MX >= BTabX(W, P)) And (E.MX < BTabX(W, P) + Length(BPaneName(BwSym[W], P)) + 2) Then BrSetPane(W, P);
    Exit;
  End;
  If E.MX = Wins[W].X2 Then
  Begin
    If E.MY <= Y0 Then Wins[W].Sel := MaxI(0, Wins[W].Sel - 1)
    Else If E.MY >= Wins[W].Y2 - 1 Then Wins[W].Sel := MinI(BwN[W] - 1, Wins[W].Sel + 1)
    Else Wins[W].Sel := ((E.MY - Y0) * BwN[W]) Div MaxI(1, Wins[W].Y2 - Y0);
    If Wins[W].Sel >= BwN[W] Then Wins[W].Sel := BwN[W] - 1;
    If Wins[W].Sel < 0 Then Wins[W].Sel := 0;
    Exit;
  End;
  If E.MY < Y0 Then Exit;
  I := Wins[W].TopL + E.MY - Y0;
  If I >= BwN[W] Then Exit;
  Wins[W].Sel := I;
  BwFind[W] := '';
  If E.Dbl Then
  Begin
    If CtrlDown(E) Then BrGoSource(W, I, False) Else BrEnter(W, I);
  End;
End;

{ ---- depuis l'editeur ---- }

{ numero du fichier N dans l'analyse (0 : absent) }
Function BFileFind(N : String) : LongInt;
Var K : LongInt; U : String;
Begin
  BFileFind := 0;
  U := UpStr(FullPath(N));
  For K := 1 To BNFile - 1 Do
    If UpStr(TxGet(BFiles, K)) = U Then
    Begin
      BFileFind := K;
      Exit;
    End;
End;

{ choix dans une liste de symboles (BTmp) ; 0 si annule }
Function BrChoose(Title : String) : LongInt;
Var I, R, K, S : LongInt;
Begin
  BrChoose := 0;
  If BTmpN = 0 Then Exit;
  If BTmpN = 1 Then
  Begin
    BrChoose := BTmpGet(0);
    Exit;
  End;
  LClear;
  For K := 0 To MinI(BTmpN, MaxLItem) - 1 Do
  Begin
    S := BTmpGet(K);
    LAdd(Copy(PadR(BItemText(S, True), 48) + ' ' + BWhere(S), 1, 78), 0, 0, 0);
  End;
  DlgBegin(76, 19, Title, 'NAV_SYMBOLE');
  I := AddList(2, 3, 72, 12, 1, True);
  Dummy := AddLabel(2, 2, '~S~ymboles de ce nom', I);
  Dummy := AddButton(16, 16, 14, '~P~arcourir', cmOK, True);
  Dummy := AddButton(32, 16, 12, 'Annuler', cmCancel, False);
  Dummy := AddButton(46, 16, 12, 'Aide', cmHelpBtn, False);
  SetFocus(I);
  Repeat
    R := DlgExec;
    If R = cmHelpBtn Then ShowHelpTopic('NAV_SYMBOLE');
  Until (R <> cmListSel) And (R <> cmHelpBtn);
  K := Ctl[I].Value;
  DlgEnd;
  If ((R = cmOK) Or (R = cmListEnter)) And (K >= 0) And (K < BTmpN) Then BrChoose := BTmpGet(K);
End;

{ symboles d'un nom (Nom, Unite.Nom, Objet.Membre) dans BTmp }
Procedure BrCollect(T : String);
Var Q, N : String; P, Nm, I : LongInt;
Begin
  BTmpClear;
  T := Trim(T);
  Q := '';
  P := Length(T);
  While (P > 0) And (T[P] <> '.') Do Dec(P);
  If P > 0 Then
  Begin
    Q := UpStr(Copy(T, 1, P - 1));
    N := Copy(T, P + 1, 255);
  End
  Else N := T;
  Nm := NmFind(N, UpStr(N), False);
  If Nm = 0 Then Exit;
  I := BName(Nm)^.First;
  While (I > 0) And (I < BNSym) Do
  Begin
    If (Q = '') Or ((BSym(I)^.Scope > 0) And (UpStr(BSymName(BSym(I)^.Scope)) = Q)) Then BTmpAdd(I);
    I := BSym(I)^.NNext;
  End;
  BTmpSort(0);
End;

{ symbole du mot sous le curseur de l'editeur (d'abord par la reference
  exacte, sinon par le nom) ; 0 si aucun }
Function BrSymAtCursor(D : LongInt; Var Wd : String) : LongInt;
Var F, L, C, Nm, I, R, N : LongInt; Q : PBRef;
Begin
  BrSymAtCursor := 0;
  Wd := WordAt(D, Docs[D].CL, Docs[D].CC);
  If Wd = '' Then Exit;
  F := 0;
  If Docs[D].FileName <> '' Then F := BFileFind(Docs[D].FileName);
  L := Docs[D].CL + 1;
  C := Docs[D].CC + 1;
  Nm := NmFind(Wd, UpStr(Wd), False);
  If Nm = 0 Then Exit;
  If F > 0 Then
  Begin
    I := BName(Nm)^.First;
    While (I > 0) And (I < BNSym) Do
    Begin
      R := BSym(I)^.RefHead;
      N := 0;
      While (R > 0) And (N < 400000) Do
      Begin
        Q := BRef(R);
        If (Q^.FileI = F) And (Q^.Line = L) And (C >= Q^.Col) And (C <= Q^.Col + Length(Wd)) Then
        Begin
          BrSymAtCursor := I;
          Exit;
        End;
        R := Q^.Next;
        Inc(N);
      End;
      I := BSym(I)^.NNext;
    End;
  End;
  BrCollect(Wd);
  BrSymAtCursor := BrChoose(Acc('Parcourir le symbole'));
End;

{ editeur : Parcourir le symbole au curseur (menu local, Ctrl+bouton
  droit) }
Procedure BrowseAtCursor;
Var D, S : LongInt; Wd : String;
Begin
  D := ActiveDoc;
  If D <= 0 Then Exit;
  If Not BrEnsure Then Exit;
  S := BrSymAtCursor(D, Wd);
  If S > 0 Then BrBrowseSym(-1, S)
  Else If Wd <> '' Then
  Begin
    { mot inconnu de l'analyse : la declaration dans le fichier }
    BrowseSymbol;
  End;
End;

{ Chercher, Symbole... }
Procedure BrSymbolDlg;
Var T : String; D, S : LongInt;
Begin
  If Not BrEnsure Then Exit;
  T := '';
  D := ActiveDoc;
  If D > 0 Then T := WordAt(D, Docs[D].CL, Docs[D].CC);
  If Not InputBox('Parcourir le symbole', '~N~om du symbole (Nom, Unit^e.Nom, Objet.Membre)', T, 63, 'NAV_SYMBOLE') Then Exit;
  BrCollect(T);
  If BTmpN = 0 Then
  Begin
    ErrorBox(Acc('Symbole inconnu : ') + T);
    Exit;
  End;
  S := BrChoose(Acc('Parcourir le symbole'));
  If S > 0 Then BrBrowseSym(-1, S);
End;

{ Chercher, Navigateur precedent }
Procedure BrPrevCmd;
Var W, K : LongInt;
Begin
  W := ActiveWin;
  If (W >= 0) And (Wins[W].Kind = wkBrowse) Then BrBack(W)
  Else
  Begin
    W := -1;
    For K := NZ - 1 DownTo 0 Do
      If (W < 0) And (Wins[ZOrd[K]].Kind = wkBrowse) Then W := ZOrd[K];
    If W >= 0 Then ActivateWin(W) Else StatusInfo := Acc('Aucun navigateur ouvert');
  End;
End;

{ Options, Navigateur... }
Procedure OptBrowserDlg;
Var IF0, IV, IS0, IP, IR, R : LongInt;
Begin
  DlgBegin(66, 20, 'Options du navigateur', 'OPT_NAVIGATEUR');
  IF0 := AddCluster(ckCheck, 3, 2, 26, '~S~ymboles', BrFilter);
  AddItemTo(IF0, '^Etiquettes');
  AddItemTo(IF0, 'Constantes');
  AddItemTo(IF0, 'Types');
  AddItemTo(IF0, 'Variables');
  AddItemTo(IF0, 'Proc^edures');
  AddItemTo(IF0, 'H^erit^es');
  IS0 := AddCluster(ckRadio, 32, 2, 31, 'Sous-~n~avigation', BrSub);
  AddItemTo(IS0, 'Nouveau navigateur');
  AddItemTo(IS0, 'Remplacer le navigateur');
  IP := AddCluster(ckRadio, 32, 6, 31, '~V~olet pr^ef^er^e', BrPane);
  AddItemTo(IP, 'Port^ee');
  AddItemTo(IP, 'R^ef^erences');
  IV := AddCluster(ckCheck, 3, 10, 26, '~A~ffichage', BrView);
  AddItemTo(IV, 'Noms qualifi^es');
  AddItemTo(IV, 'Toujours trier');
  IR := AddCluster(ckCheck, 32, 10, 31, '~P~r^ef^erences', BrPrefs);
  AddItemTo(IR, 'Suivre le source');
  AddItemTo(IR, 'Fermer en allant au source');
  Dummy := AddButton(10, 16, 12, '  ~O~K  ', cmOK, True);
  Dummy := AddButton(26, 16, 12, 'Annuler', cmCancel, False);
  Dummy := AddButton(42, 16, 12, 'Aide', cmHelpBtn, False);
  Repeat
    R := DlgExec;
    If R = cmHelpBtn Then ShowHelpTopic('OPT_NAVIGATEUR');
  Until (R = cmOK) Or (R = cmCancel);
  If R = cmOK Then
  Begin
    BrFilter := Ctl[IF0].Value;
    BrSub := Ctl[IS0].Value;
    BrPane := Ctl[IP].Value;
    BrView := Ctl[IV].Value;
    BrPrefs := Ctl[IR].Value;
    For R := 0 To MaxWin - 1 Do
      If Wins[R].Used And (Wins[R].Kind = wkBrowse) Then BwBuild(R);
  End;
  DlgEnd;
End;

{ editeur, Ctrl+Entree : ouvrir le fichier sous le curseur (nom de
  fichier, directive $I, unite d'un Uses) }
Procedure OpenFileAtCursor;
Var D, P, Q, Nm, S : LongInt; L, U, F, Wd : String;
Begin
  D := ActiveDoc;
  If D <= 0 Then Exit;
  L := DLine(D, Docs[D].CL);
  P := Docs[D].CC + 1;
  If P > Length(L) Then P := Length(L);
  If P < 1 Then Exit;
  { mot de nom de fichier : lettres, chiffres, . \ : _ $ - }
  Q := P;
  While (Q > 1) And (IsIdCh(L[Q - 1]) Or (L[Q - 1] In ['.', '\', ':', '$', '-'])) Do Dec(Q);
  While (P <= Length(L)) And (IsIdCh(L[P]) Or (L[P] In ['.', '\', ':', '$', '-'])) Do Inc(P);
  F := Copy(L, Q, P - Q);
  U := UpStr(L);
  { directive d'inclusion sur la ligne : son nom }
  Q := Pos('{$I ', U);
  If Q = 0 Then Q := Pos('{$INCLUDE ', U);
  If Q > 0 Then
  Begin
    F := Copy(L, Q + 3, 255);
    If UpStr(Copy(F, 1, 7)) = 'NCLUDE ' Then Delete(F, 1, 7);
    P := Pos('}', F);
    If P > 0 Then F := Copy(F, 1, P - 1);
    F := Trim(F);
    If ExtOf(F) = '' Then F := F + '.PAS';
  End;
  If (F = '') Or (F = '.') Then Exit;
  If Docs[D].FileName <> '' Then
    U := BFindFile(F, DirOf(Docs[D].FileName), DirInc + ';' + DirUnit)
  Else U := BFindFile(F, AddSlash(CurDir), DirInc + ';' + DirUnit);
  If (U = '') And (ExtOf(F) = '') Then
  Begin
    { nom d'unite (Uses) : son source }
    Wd := F;
    If Docs[D].FileName <> '' Then U := BFindFile(Copy(Wd, 1, 8) + '.PAS', DirOf(Docs[D].FileName), DirUnit)
    Else U := BFindFile(Copy(Wd, 1, 8) + '.PAS', AddSlash(CurDir), DirUnit);
    If (U = '') And BReady Then
    Begin
      Nm := NmFind(Wd, UpStr(Wd), False);
      If Nm > 0 Then
      Begin
        S := BName(Nm)^.First;
        While (S > 0) And (U = '') Do
        Begin
          If IsModuleKind(BSym(S)^.Kind) And (BSym(S)^.FileI > 0) Then U := BFileName(BSym(S)^.FileI);
          S := BSym(S)^.NNext;
        End;
      End;
    End;
  End;
  If U = '' Then
  Begin
    ErrorBox(Acc('Fichier introuvable : ') + F);
    Exit;
  End;
  Dummy := OpenFile(U, 0);
End;

{ ---- bureau (BP.DSK) : navigateurs ouverts ---- }

{ ligne Browse= du bureau : genre|nom|portee|genre du symbole|volet|cadre }
Function BrDeskLine(W : LongInt) : String;
Begin
  BrDeskLine := '';
  If Not BReady Then Exit;
  BrDeskLine := IStr(BwKind[W]) + '|' + BwKeyNm[W] + '|' + BwKeyScope[W] + '|' + IStr(BwKeyKind[W]) + '|' +
                IStr(BwPane[W]) + '|' + IStr(Wins[W].X1) + '|' + IStr(Wins[W].Y1) + '|' + IStr(Wins[W].X2) + '|' +
                IStr(Wins[W].Y2);
End;

{ apres la lecture du bureau : nouvelle analyse, puis les navigateurs }
Procedure BrDeskRestore;
Var K, I, Kd, S, W, P, SK : LongInt; V, Nm, Sc : String; Wd : Array[0..3] Of LongInt;

  Function Part : String;
  Var Q : LongInt;
  Begin
    Q := Pos('|', V);
    If Q = 0 Then
    Begin
      Part := V; V := '';
    End
    Else
    Begin
      Part := Copy(V, 1, Q - 1);
      Delete(V, 1, Q);
    End;
  End;

Begin
  If DeskBrowse.N = 0 Then Exit;
  If BrEnsure Then
    For K := 0 To DeskBrowse.N - 1 Do
    Begin
      V := TxGet(DeskBrowse, K);
      Kd := StrVal(Part, 0);
      Nm := Part; Sc := Part;
      SK := StrVal(Part, 0);
      P := StrVal(Part, 0);
      For I := 0 To 3 Do Wd[I] := StrVal(Part, -1);
      S := 0;
      If Kd = bkSymbol Then
      Begin
        S := BrFindKey(Nm, Sc, SK);
        If S = 0 Then Continue;
      End
      Else If (Kd < bkObjects) Or (Kd > bkGlobals) Then Continue;
      W := NewBrowseWin(Kd, S, -1);
      If W < 0 Then Break;
      If (Kd = bkSymbol) And (P >= 0) And (P <= 2) And BPaneOk(S, P) Then
      Begin
        BwPane[W] := P;
        BwBuild(W);
      End;
      If (Wd[0] >= 0) And (Wd[2] > Wd[0] + 10) And (Wd[3] > Wd[1] + 3) And (Wd[2] < ScrW) And
         (Wd[3] <= DeskBot) And (Wd[1] >= DeskTop) Then
      Begin
        Wins[W].X1 := Wd[0]; Wins[W].Y1 := Wd[1]; Wins[W].X2 := Wd[2]; Wins[W].Y2 := Wd[3];
      End;
    End;
  TxClear(DeskBrowse);
End;

{ ==================================================================== }
{ Partie 20 - Commandes des menus, dessin, evenements                  }
{ ==================================================================== }

Const
  MaxSItem = 12;

Var
  SItemX1, SItemX2, SItemKey : Array[0..MaxSItem - 1] Of LongInt;
  NSItem : LongInt;

Function ShortPath(S : String; N : LongInt) : String;
Begin
  If Length(S) > N Then S := Copy(S, 1, 3) + '..' + Copy(S, Length(S) - N + 6, 255);
  ShortPath := S;
End;

Function MenuItemText(I : LongInt) : String;
Var C, K : LongInt;
Begin
  C := MICmd[I];
  MenuItemText := MIText[I];
  If C = -1 Then
  Begin
    If NRecent = 0 Then MenuItemText := '';
  End
  Else If (C >= cmRecent) And (C < cmRecent + MaxRecent) Then
  Begin
    K := C - cmRecent;
    If K < NRecent Then MenuItemText := '~' + IStr(K + 1) + '~ ' + ShortPath(Recent[K], 36)
    Else MenuItemText := '';
  End
  Else If (C >= cmTool) And (C < cmTool + MaxTool) Then
  Begin
    K := C - cmTool;
    If K < NTool Then
    Begin
      MenuItemText := Acc(ToolTitle[K]);
      MIKey[I] := KeyName(ToolKey[K]);
    End
    Else MenuItemText := '';
  End
  Else If C = cmDest Then
  Begin
    If DestMemory Then MenuItemText := Acc('~D~estination M^emoire') Else MenuItemText := '~D~estination Disque';
  End;
End;

Function AnyModified : Boolean;
Var D : LongInt;
Begin
  AnyModified := False;
  For D := 1 To MaxDoc - 1 Do
    If Docs[D].Used And Docs[D].Modified Then AnyModified := True;
End;

Function CmdEnabled(Cmd : LongInt) : Boolean;
Var D : LongInt;
Begin
  D := ActiveDoc;
  Case Cmd Of
    cmSave, cmSaveAs, cmPrint, cmToggleBreak, cmInsertOptions, cmPaste :
      Begin
        CmdEnabled := D > 0;
        If (Cmd = cmPaste) And (D > 0) Then CmdEnabled := (DN(0) > 1) Or (DLen(0, 0) > 0);
        If (Cmd = cmPrint) And (D = 0) Then CmdEnabled := True;
      End;
    cmSaveAll : CmdEnabled := AnyModified;
    cmUndo : CmdEnabled := (D >= 0) And (Docs[D].UPos > 0);
    cmRedo : CmdEnabled := (D >= 0) And (Docs[D].UPos < Docs[D].UN);
    cmCut, cmClear : CmdEnabled := (D >= 0) And HasBlock(D);
    cmCopy : CmdEnabled := (D > 0) And HasBlock(D);
    cmFind, cmReplace, cmGotoLine : CmdEnabled := D >= 0;
    cmSearchAgain : CmdEnabled := (D >= 0) And (LastSearch > 0);
    cmLastError : CmdEnabled := LastErrText <> '';
    cmFindProc, cmCompile : CmdEnabled := TopEditWin >= 0;
    cmMake, cmBuild, cmRun, cmStepOver, cmTrace, cmGotoCursor :
      CmdEnabled := (PrimaryFile <> '') Or (TopEditWin >= 0);
    cmReset : CmdEnabled := ProgramAlive;
    cmClearPrimary : CmdEnabled := PrimaryFile <> '';
    cmNextMsg, cmPrevMsg : CmdEnabled := MsgN > 1;
    cmTile, cmCascade, cmCloseAll, cmNext, cmPrev : CmdEnabled := NZ > 0;
    cmClose, cmZoom, cmSizeMove : CmdEnabled := ActiveWin >= 0;
    cmHelpPrev : CmdEnabled := HelpHistN > 0;
    cmCopyExample : CmdEnabled := (HelpWin >= 0) And (HelpTopic >= 0);
    cmTopicAt, cmBrowseSym, cmBrowseAt, cmOpenAtCursor : CmdEnabled := D > 0;
    cmBrBrowse, cmBrGoto, cmBrTrack, cmBrPane :
      CmdEnabled := (ActiveWin >= 0) And (Wins[ActiveWin].Kind = wkBrowse);
    cmBrPrev : CmdEnabled := WinOfKind(wkBrowse) >= 0;
    cmBrObjects, cmBrUnits, cmBrGlobals, cmBrSymbol :
      CmdEnabled := (PrimaryFile <> '') Or (TopEditWin >= 0) Or BReady;
  Else
    CmdEnabled := True;
  End;
End;

{ ---- dessin ---- }

Procedure AddSItem(Var X : LongInt; T : String; Key : LongInt);
Var A : LongInt;
Begin
  If NSItem >= MaxSItem Then Exit;
  If X + CLen(T) + 1 >= ScrW Then Exit;
  SItemX1[NSItem] := X; SItemX2[NSItem] := X + CLen(T) - 1; SItemKey[NSItem] := Key;
  A := Pal[clStatus];
  PutSH(X, ScrH - 1, T, A, Pal[clStatusHot]);
  X := X + CLen(T) + 2;
  Inc(NSItem);
End;

Procedure DrawStatus;
Var X, W, K : LongInt; T : String;
Begin
  NSItem := 0;
  FillR(0, ScrH - 1, ScrW - 1, ScrH - 1, ' ', Pal[clStatus]);
  If StatusErr <> '' Then
  Begin
    FillR(0, ScrH - 1, ScrW - 1, ScrH - 1, ' ', Pal[clStatusErr]);
    PutS(1, ScrH - 1, Copy(StatusErr, 1, ScrW - 2), Pal[clStatusErr]);
    Exit;
  End;
  If MenuHint <> '' Then
  Begin
    X := 1;
    AddSItem(X, '~F1~ Aide', kbF1);
    PutC(X - 1, ScrH - 1, #179, Pal[clStatus]);
    PutS(X + 1, ScrH - 1, Copy(MenuHint, 1, ScrW - X - 2), Pal[clStatus]);
    Exit;
  End;
  If StatusInfo <> '' Then
  Begin
    PutS(1, ScrH - 1, Copy(StatusInfo, 1, ScrW - 2), Pal[clStatus]);
    Exit;
  End;
  X := 1;
  If PrefixKey <> #0 Then
  Begin
    PutS(1, ScrH - 1, '^' + PrefixKey, Pal[clStatusHot]);
    Case PrefixKey Of
      'K' : T := Acc('  B d^ebut  K fin  C copier  V d^eplacer  Y supprimer  H cacher  R lire  W ^ecrire  0-9 marque');
      'Q' : T := Acc('  F chercher  A remplacer  R d^ebut  C fin  L r^etablir  Y fin de ligne  [ ] paire');
      'O' : T := Acc('  I indentation  T tabulations  F remplissage  U d^esindente  O directives');
    Else
      T := '';
    End;
    PutS(3, ScrH - 1, Copy(T, 1, ScrW - 4), Pal[clStatus]);
    Exit;
  End;
  W := ActiveWin;
  K := 0;
  If W >= 0 Then K := Wins[W].Kind;
  Case K Of
    wkHelp :
      Begin
        AddSItem(X, '~F1~ Aide sur l''aide', kbF1);
        AddSItem(X, '~Alt+F1~ Pr' + #130 + 'c' + #130 + 'dente', kbAlF1);
        AddSItem(X, '~Maj+F1~ Index', kbShF1);
        AddSItem(X, '~Tab~ Lien', kbTab);
        AddSItem(X, '~'#144'chap~ Fermer', kbEsc);
      End;
    wkBrowse :
      Begin
        AddSItem(X, '~Entr'#130'e~ Parcourir', kbEnter);
        AddSItem(X, '~Ctrl+Entr'#130'e~ Source', 10);
        AddSItem(X, '~Espace~ Suivre', 32);
        AddSItem(X, '~Tab~ Volet', kbTab);
        AddSItem(X, '~Alt+F10~ Menu', kbAlF10);
      End;
    wkMsg :
      Begin
        AddSItem(X, '~F1~ Aide', kbF1);
        AddSItem(X, '~Entr' + #130 + 'e~ Aller ' + #133 + ' la ligne', kbEnter);
        AddSItem(X, '~F6~ Suivante', kbF6);
        AddSItem(X, '~F10~ Menu', kbF10);
      End;
    wkWatch :
      Begin
        AddSItem(X, '~F1~ Aide', kbF1);
        AddSItem(X, '~Inser~ Ajouter', kbIns);
        AddSItem(X, '~Suppr~ Retirer', kbDel);
        AddSItem(X, '~Entr' + #130 + 'e~ Modifier', kbEnter);
        AddSItem(X, '~F10~ Menu', kbF10);
      End;
  Else
    Begin
      AddSItem(X, '~F1~ Aide', kbF1);
      AddSItem(X, '~F2~ Enregistrer', kbF2);
      AddSItem(X, '~F3~ Ouvrir', kbF3);
      AddSItem(X, '~Alt+F9~ Compiler', kbAlF9);
      AddSItem(X, '~F9~ Make', kbF9);
      { fenetre OS/2 : depuis la demande 148, PMVIOP passe F10 au
        programme (le menu de la fenetre est sous Alt+Espace) }
      AddSItem(X, '~F10~ Menu', kbF10);
    End;
  End;
End;

Procedure DrawMsgWin(W : LongInt; Act : Boolean);
Var X1, Y1, X2, Y2, R, K, I, A : LongInt;
Begin
  X1 := Wins[W].X1; Y1 := Wins[W].Y1; X2 := Wins[W].X2; Y2 := Wins[W].Y2;
  FillR(X1, Y1, X2, Y2, ' ', Pal[clMsgText]);
  WinFrame(W, Act, Pal[clMsgFrame], Pal[clMsgFrameAct], (Pal[clMsgFrame] And $F0) Or $0A, 'Messages');
  R := Y2 - Y1 - 1;
  If Wins[W].Sel >= MsgN Then Wins[W].Sel := MsgN - 1;
  If Wins[W].Sel < 0 Then Wins[W].Sel := 0;
  If Wins[W].Sel < Wins[W].TopL Then Wins[W].TopL := Wins[W].Sel;
  If Wins[W].Sel >= Wins[W].TopL + R Then Wins[W].TopL := Wins[W].Sel - R + 1;
  For K := 0 To R - 1 Do
  Begin
    I := Wins[W].TopL + K;
    If I >= MsgN Then Break;
    A := Pal[clMsgText];
    If (I = Wins[W].Sel) And Act Then
    Begin
      A := Pal[clMsgSel];
      FillR(X1 + 1, Y1 + 1 + K, X2 - 1, Y1 + 1 + K, ' ', A);
    End;
    PutS(X1 + 2, Y1 + 1 + K, Copy(MsgText[I], 1 + Wins[W].LeftC, X2 - X1 - 3), A);
  End;
  If Act Then VScroll(X2, Y1 + 1, Y2 - 1, Wins[W].Sel, MaxI(1, MsgN), Pal[clMsgScroll]);
End;

Var
  TL : Array[0..39] Of String;

Procedure DrawTextWin(W : LongInt; Act : Boolean; Title : String; N : LongInt);
Var X1, Y1, X2, Y2, K, A : LongInt;
Begin
  X1 := Wins[W].X1; Y1 := Wins[W].Y1; X2 := Wins[W].X2; Y2 := Wins[W].Y2;
  FillR(X1, Y1, X2, Y2, ' ', Pal[clMsgText]);
  WinFrame(W, Act, Pal[clMsgFrame], Pal[clMsgFrameAct], (Pal[clMsgFrame] And $F0) Or $0A, Title);
  For K := 0 To MinI(N, Y2 - Y1 - 1) - 1 Do
  Begin
    A := Pal[clMsgText];
    If (Wins[W].Kind = wkWatch) And (K = Wins[W].Sel) And Act Then
    Begin
      A := Pal[clMsgSel];
      FillR(X1 + 1, Y1 + 1 + K, X2 - 1, Y1 + 1 + K, ' ', A);
    End;
    PutS(X1 + 2, Y1 + 1 + K, Copy(TL[K], 1, X2 - X1 - 3), A);
  End;
End;

Procedure DrawWatchWin(W : LongInt; Act : Boolean);
Var K : LongInt; Ok : Boolean;
Begin
  For K := 0 To NWatch - 1 Do
    If K < 40 Then TL[K] := WatchExpr[K] + ' : ' + Evaluate(WatchExpr[K], Ok);
  If NWatch = 0 Then TL[0] := Acc('(Inser ou Ctrl+F7 : ajouter un espion)');
  DrawTextWin(W, Act, 'Espions', MaxI(1, MinI(NWatch, 40)));
End;

Procedure DrawInfoWin(W : LongInt; Act : Boolean);
Var N : LongInt; T : String;
Begin
  N := 0;
  If Wins[W].Kind = wkStack Then T := 'Pile des appels' Else T := 'Registres';
  If (RunKind = 2) And ProgramAlive Then
  Begin
    TL[0] := Acc('OS2-Zero Debugger ex^ecute ') + NameOf(LastExe) + '.';
    TL[1] := Acc('Ses fen^xtres CPU, Registres et Pile sont sur le');
    TL[2] := Acc('bureau PM (Ctrl+^Echap en plein ^ecran).');
    N := 3;
  End
  Else
  Begin
    TL[0] := Acc('Aucun programme sous le d^ebogueur.');
    TL[1] := Acc('F7 / F8 : ouvrir le programme dans OS2-Zero');
    TL[2] := Acc('Debugger (fen^xtres CPU, registres, pile).');
    N := 3;
  End;
  DrawTextWin(W, Act, T, N);
End;

Procedure DrawOutputWin(W : LongInt; Act : Boolean);
Var X1, Y1, X2, Y2, X, Y, R, Top : LongInt; C : Word;
Begin
  X1 := Wins[W].X1; Y1 := Wins[W].Y1; X2 := Wins[W].X2; Y2 := Wins[W].Y2;
  FillR(X1, Y1, X2, Y2, ' ', Pal[clOutText]);
  WinFrame(W, Act, Pal[clMsgFrame], Pal[clMsgFrameAct], (Pal[clMsgFrame] And $F0) Or $0A, 'Sortie');
  If Not UserValid Then Exit;
  R := Y2 - Y1 - 1;
  { les dernieres lignes ecrites : jusqu'a la ligne du curseur }
  Top := MaxI(0, UserCurY - R + 1);
  For Y := 0 To R - 1 Do
    For X := 0 To X2 - X1 - 2 Do
      If (Top + Y < ScrH) And (X < ScrW) Then
      Begin
        C := UserScr[(Top + Y) * ScrW + X];
        PutC(X1 + 1 + X, Y1 + 1 + Y, Chr(C And 255), Pal[clOutText]);
      End;
End;

Procedure DrawWin(W : LongInt; Act : Boolean);
Begin
  Case Wins[W].Kind Of
    wkEdit : DrawEditWin(W, Act);
    wkMsg : DrawMsgWin(W, Act);
    wkHelp : DrawHelpWin(W, Act);
    wkWatch : DrawWatchWin(W, Act);
    wkStack, wkRegs : DrawInfoWin(W, Act);
    wkOutput : DrawOutputWin(W, Act);
    wkBrowse : DrawBrowseWin(W, Act);
  End;
  If Wins[W].X2 < ScrW - 2 Then Shadow(Wins[W].X1, Wins[W].Y1, Wins[W].X2, Wins[W].Y2);
End;

Procedure DrawAll;
Var K, W, D : LongInt;
Begin
  DrawBar(-1);
  FillR(0, DeskTop, ScrW - 1, DeskBot, #177, Pal[clDesk]);
  For K := 0 To NZ - 1 Do
  Begin
    { le curseur de chaque fenetre d'edition reste visible (Mosaique...) }
    If Wins[ZOrd[K]].Kind = wkEdit Then TrackCursor(ZOrd[K]);
    DrawWin(ZOrd[K], K = NZ - 1);
  End;
  DrawStatus;
  CurOn := False;
  W := ActiveWin;
  If (W >= 0) And (Wins[W].Kind = wkEdit) Then
  Begin
    D := Wins[W].Doc;
    TrackCursor(W);
    CurX := Wins[W].X1 + 1 + Docs[D].CC - Docs[D].LeftC;
    CurY := Wins[W].Y1 + 1 + Docs[D].CL - Docs[D].TopL;
    CurOn := (CurX < Wins[W].X2) And (CurY < Wins[W].Y2);
    CurBig := Not OptInsert;
  End;
End;

{ ---- fenetres speciales ---- }

Function OpenToolWin(Kind, Y1, Y2 : LongInt) : LongInt;
Var W : LongInt;
Begin
  W := WinOfKind(Kind);
  If W >= 0 Then
  Begin
    ActivateWin(W);
    OpenToolWin := W;
    Exit;
  End;
  If Y1 < DeskTop Then Y1 := DeskTop;
  W := NewWin(Kind, -1, 0, Y1, ScrW - 1, Y2);
  OpenToolWin := W;
End;

Procedure ShowMessages;
Var W : LongInt;
Begin
  W := OpenToolWin(wkMsg, DeskBot - 7, DeskBot);
  If W >= 0 Then
  Begin
    Wins[W].Sel := MsgCur;
    ActivateWin(W);
  End;
End;

{ aller au fichier et a la ligne du message I }
Procedure MsgGo(I : LongInt);
Var D, W : LongInt; F : String;
Begin
  If (I < 0) Or (I >= MsgN) Or (MsgLine[I] < 1) Then Exit;
  MsgCur := I;
  F := MsgFile[I];
  If F = '' Then Exit;
  D := DocOfFile(F);
  If (D < 0) And (UpStr(F) = UpStr(LastSrc)) And (CompDoc > 0) And Docs[CompDoc].Used Then D := CompDoc;
  If D < 0 Then D := OpenFile(F, 0)
  Else ActivateWin(WinOfDoc(D));
  If D <= 0 Then Exit;
  W := WinOfDoc(D);
  ActivateWin(W);
  GotoPos(D, MsgLine[I] - 1, MaxI(0, MsgCol[I]));
  If MsgCol[I] < 0 Then Docs[D].CC := MaxI(0, Indent(DLine(D, Docs[D].CL)));
  CenterCursor(W);
  If Pos('Erreur', MsgText[I]) > 0 Then Docs[D].ErrLine := Docs[D].CL;
  StatusInfo := Copy(MsgText[I], 1, 78);
End;

Procedure MsgStep(Dir : LongInt);
Var I, N, W0 : LongInt;
Begin
  I := MsgCur; N := 0;
  Repeat
    I := I + Dir;
    Inc(N);
    If (I < 0) Or (I >= MsgN) Then
    Begin
      StatusInfo := Acc('Pas d''autre message');
      Exit;
    End;
  Until MsgLine[I] >= 1;
  MsgGo(I);
  W0 := WinOfKind(wkMsg);
  If W0 >= 0 Then Wins[W0].Sel := I;
  If N = 0 Then ;
End;

Procedure GoToError;
Var D, W : LongInt;
Begin
  If LastErrText = '' Then Exit;
  If (LastErrLine >= 1) And (LastErrFile <> '') Then
  Begin
    D := DocOfFile(LastErrFile);
    If (D < 0) And (CompDoc > 0) And Docs[CompDoc].Used And (UpStr(LastErrFile) = UpStr(LastSrc)) Then D := CompDoc;
    If D < 0 Then D := OpenFile(LastErrFile, 0);
    If D > 0 Then
    Begin
      W := WinOfDoc(D);
      ActivateWin(W);
      GotoPos(D, LastErrLine - 1, 0);
      If LastErrCol >= 0 Then Docs[D].CC := LastErrCol
      Else Docs[D].CC := MaxI(0, Indent(DLine(D, Docs[D].CL)));
      Docs[D].ErrLine := Docs[D].CL;
      CenterCursor(W);
    End;
  End
  Else ShowMessages;
  StatusErr := LastErrText;
  If (StatusErr <> '') And (Pos('rreur', StatusErr) = 0) Then StatusErr := 'Erreur : ' + StatusErr;
End;

Procedure MsgWinKey(W : LongInt; Var E : TEvent);
Var R : LongInt;
Begin
  R := Wins[W].Y2 - Wins[W].Y1 - 1;
  If E.Key = kbUp Then Dec(Wins[W].Sel)
  Else If E.Key = kbDown Then Inc(Wins[W].Sel)
  Else If E.Key = kbPgUp Then Wins[W].Sel := Wins[W].Sel - R
  Else If E.Key = kbPgDn Then Wins[W].Sel := Wins[W].Sel + R
  Else If (E.Key = kbHome) Or (E.Key = kbCtPgUp) Then Wins[W].Sel := 0
  Else If (E.Key = kbEnd) Or (E.Key = kbCtPgDn) Then Wins[W].Sel := MsgN - 1
  Else If E.Key = kbLeft Then Wins[W].LeftC := MaxI(0, Wins[W].LeftC - 8)
  Else If E.Key = kbRight Then Wins[W].LeftC := MinI(200, Wins[W].LeftC + 8)
  Else If E.Key = kbEnter Then MsgGo(Wins[W].Sel)
  Else If E.Key = 32 Then
  Begin
    MsgGo(Wins[W].Sel);
    ActivateWin(W);
  End;
  If Wins[W].Sel >= MsgN Then Wins[W].Sel := MsgN - 1;
  If Wins[W].Sel < 0 Then Wins[W].Sel := 0;
End;

{ ---- espions ---- }

Procedure AddWatchExpr(S : String);
Begin
  S := Trim(S);
  If S = '' Then Exit;
  If NWatch >= MaxWatch Then
  Begin
    ErrorBox(Acc('32 espions au plus.'));
    Exit;
  End;
  WatchExpr[NWatch] := S;
  Inc(NWatch);
End;

Procedure ShowWatches;
Var W : LongInt;
Begin
  W := OpenToolWin(wkWatch, DeskBot - 5, DeskBot);
  If W >= 0 Then ActivateWin(W);
End;

Procedure DoAddWatch;
Var S : String;
Begin
  S := '';
  If ActiveDoc > 0 Then
  Begin
    If HasBlock(ActiveDoc) And (Docs[ActiveDoc].BBL = Docs[ActiveDoc].BEL) Then
      S := Copy(DLine(ActiveDoc, Docs[ActiveDoc].BBL), Docs[ActiveDoc].BBC + 1, Docs[ActiveDoc].BEC - Docs[ActiveDoc].BBC)
    Else S := WordAt(ActiveDoc, Docs[ActiveDoc].CL, Docs[ActiveDoc].CC);
  End;
  If Not InputBox('Ajouter un espion', '~E~xpression', S, 60, 'CMD_ESPIONS') Then Exit;
  AddWatchExpr(S);
  ShowWatches;
End;

Procedure WatchWinKey(W : LongInt; Var E : TEvent);
Var K, I : LongInt; S : String;
Begin
  I := Wins[W].Sel;
  If E.Key = kbUp Then Dec(Wins[W].Sel)
  Else If E.Key = kbDown Then Inc(Wins[W].Sel)
  Else If E.Key = kbIns Then DoAddWatch
  Else If (E.Key = kbDel) And (I < NWatch) Then
  Begin
    For K := I To NWatch - 2 Do WatchExpr[K] := WatchExpr[K + 1];
    Dec(NWatch);
  End
  Else If (E.Key = kbEnter) And (I < NWatch) Then
  Begin
    S := WatchExpr[I];
    If InputBox('Modifier l''espion', '~E~xpression', S, 60, 'CMD_ESPIONS') Then
      If Trim(S) <> '' Then WatchExpr[I] := Trim(S);
  End;
  If Wins[W].Sel >= NWatch Then Wins[W].Sel := NWatch - 1;
  If Wins[W].Sel < 0 Then Wins[W].Sel := 0;
End;

{ ---- evaluer ---- }

Procedure EvaluateDlg;
Var IE, IR, IN0, R : LongInt; S, Res : String; Ok : Boolean;
Begin
  S := '';
  If ActiveDoc > 0 Then
  Begin
    If HasBlock(ActiveDoc) And (Docs[ActiveDoc].BBL = Docs[ActiveDoc].BEL) Then
      S := Copy(DLine(ActiveDoc, Docs[ActiveDoc].BBL), Docs[ActiveDoc].BBC + 1, Docs[ActiveDoc].BEC - Docs[ActiveDoc].BBC)
    Else S := WordAt(ActiveDoc, Docs[ActiveDoc].CL, Docs[ActiveDoc].CC);
  End;
  DlgBegin(62, 15, '^Evaluer et modifier', 'CMD_EVALUER');
  IE := AddInputL(3, 2, 44, '~E~xpression', S, 120);
  IR := AddInputL(3, 5, 44, '~R~^esultat', '', 255);
  IN0 := AddInputL(3, 8, 44, '~N~ouvelle valeur', '', 120);
  Dummy := AddButton(49, 3, 11, '^E~v~aluer', cmEvalBtn, True);
  Dummy := AddButton(49, 6, 11, '~M~odifier', cmModifyBtn, False);
  Dummy := AddButton(49, 9, 11, 'Annuler', cmCancel, False);
  Dummy := AddButton(49, 12, 11, 'Aide', cmHelpBtn, False);
  Dummy := AddStatic(3, 12, 'Ex. : ($FF+1)*2, Chr(65), Sqrt(2), MaxInt,H');
  SetFocus(IE);
  Repeat
    If Trim(Ctl[IE].Text) <> '' Then
    Begin
      Res := Evaluate(Ctl[IE].Text, Ok);
      Ctl[IR].Text := Res;
    End;
    R := DlgExec;
    Case R Of
      cmHelpBtn : ShowHelpTopic('CMD_EVALUER');
      cmModifyBtn :
        InfoBox(Acc('Modifier une variable demande le programme en cours d''ex^ecution : utilisez OS2-Zero Debugger (F7, F8).'));
    End;
    If R = cmOK Then R := cmEvalBtn;
  Until R = cmCancel;
  DlgEnd;
End;

{ ---- points d'arret ---- }

Function BrkIndex(F : String; L : LongInt) : LongInt;
Var K : LongInt;
Begin
  BrkIndex := -1;
  For K := 0 To NBrk - 1 Do
    If (BrkLine[K] = L) And (UpStr(BrkFile[K]) = UpStr(F)) Then
    Begin
      BrkIndex := K;
      Exit;
    End;
End;

Procedure DelBrk(K : LongInt);
Var J : LongInt;
Begin
  If (K < 0) Or (K >= NBrk) Then Exit;
  For J := K To NBrk - 2 Do
  Begin
    BrkFile[J] := BrkFile[J + 1]; BrkLine[J] := BrkLine[J + 1];
    BrkCond[J] := BrkCond[J + 1]; BrkPass[J] := BrkPass[J + 1];
  End;
  Dec(NBrk);
End;

Function AddBrk(F : String; L : LongInt; C : String; P : LongInt) : Boolean;
Begin
  AddBrk := False;
  If NBrk >= MaxBrk Then
  Begin
    ErrorBox(Acc('64 points d''arr^xt au plus.'));
    Exit;
  End;
  BrkFile[NBrk] := F; BrkLine[NBrk] := L; BrkCond[NBrk] := C; BrkPass[NBrk] := P;
  Inc(NBrk);
  AddBrk := True;
End;

Procedure ToggleBreak;
Var D, K : LongInt;
Begin
  D := ActiveDoc;
  If D <= 0 Then Exit;
  If Docs[D].FileName = '' Then
  Begin
    ErrorBox(Acc('Enregistrez d''abord le fichier (F2) : les points d''arr^xt suivent son nom.'));
    Exit;
  End;
  K := BrkIndex(Docs[D].FileName, Docs[D].CL + 1);
  If K >= 0 Then DelBrk(K)
  Else If AddBrk(Docs[D].FileName, Docs[D].CL + 1, '', 0) Then ;
End;

{ modification d'un point d'arret ; faux si annule }
Function BrkEditDlg(Var F : String; Var L : LongInt; Var C : String; Var P : LongInt) : Boolean;
Var IC, IP, IF0, IL, R : LongInt;
Begin
  BrkEditDlg := False;
  DlgPush;
  DlgBegin(60, 15, 'Modifier le point d''arr^xt', 'CMD_POINTS');
  IC := AddInputL(3, 2, 54, '~C~ondition', C, 60);
  IP := AddInputL(3, 4, 12, '~N~ombre de passages', IStr(P), 8);
  IF0 := AddInputL(3, 6, 54, '~F~ichier', F, 80);
  IL := AddInputL(3, 8, 12, '~L~igne', IStr(L), 8);
  Dummy := AddButton(10, 12, 12, '  ~O~K  ', cmOK, True);
  Dummy := AddButton(26, 12, 12, 'Annuler', cmCancel, False);
  Dummy := AddButton(42, 12, 12, 'Aide', cmHelpBtn, False);
  Repeat
    R := DlgExec;
    If R = cmHelpBtn Then ShowHelpTopic('CMD_POINTS');
    If (R = cmOK) And (StrVal(Ctl[IL].Text, 0) < 1) Then
    Begin
      ErrorBox(Acc('Num^ero de ligne incorrect.'));
      R := 0;
    End;
  Until (R = cmOK) Or (R = cmCancel);
  If R = cmOK Then
  Begin
    C := Trim(Ctl[IC].Text); P := MaxI(0, StrVal(Ctl[IP].Text, 0));
    F := FullPath(Trim(Ctl[IF0].Text)); L := StrVal(Ctl[IL].Text, 1);
    BrkEditDlg := True;
  End;
  DlgEnd;
  DlgPop;
End;

Procedure DoAddBreak;
Var F, C : String; L, P : LongInt;
Begin
  F := ''; L := 1; C := ''; P := 0;
  If ActiveDoc > 0 Then
  Begin
    F := Docs[ActiveDoc].FileName;
    L := Docs[ActiveDoc].CL + 1;
  End;
  If BrkEditDlg(F, L, C, P) Then
    If BrkIndex(F, L) < 0 Then If AddBrk(F, L, C, P) Then ;
End;

Procedure BreakpointsDlg;
Var IL, R, V, D : LongInt; F, C : String; L, P : LongInt;

  Procedure Fill;
  Var K : LongInt;
  Begin
    LClear;
    For K := 0 To NBrk - 1 Do
      LAdd(PadR(NameOf(BrkFile[K]), 13) + IStrW(BrkLine[K], 6) + '  ' + PadR(BrkCond[K], 24) + IStrW(BrkPass[K], 5), 0, 0, 0);
    If NBrk = 0 Then LAdd(Acc('(aucun point d''arr^xt : Ctrl+F8 dans l''^editeur)'), 0, 0, 0);
  End;

Begin
  DlgBegin(70, 18, 'Points d''arr^xt', 'CMD_POINTS');
  Dummy := AddStatic(3, 2, 'Fichier       Ligne  Condition               Passages');
  IL := AddList(3, 3, 64, 9, 1, True);
  Dummy := AddButton(3, 14, 12, '  ~O~K  ', cmOK, True);
  Dummy := AddButton(16, 14, 12, '~M~odifier', cmEditBtn, False);
  Dummy := AddButton(29, 14, 12, '~S~upprimer', cmDeleteBtn, False);
  Dummy := AddButton(42, 14, 11, '~V~oir', cmViewBtn, False);
  Dummy := AddButton(54, 14, 13, '~T~out effacer', cmClearAllBtn, False);
  Fill;
  Repeat
    R := DlgExec;
    V := Ctl[IL].Value;
    Case R Of
      cmEditBtn, cmListEnter :
        If V < NBrk Then
        Begin
          F := BrkFile[V]; L := BrkLine[V]; C := BrkCond[V]; P := BrkPass[V];
          If BrkEditDlg(F, L, C, P) Then
          Begin
            BrkFile[V] := F; BrkLine[V] := L; BrkCond[V] := C; BrkPass[V] := P;
            Fill;
          End;
        End;
      cmDeleteBtn : If V < NBrk Then Begin DelBrk(V); Fill; End;
      cmClearAllBtn : Begin NBrk := 0; Fill; End;
      cmViewBtn :
        If V < NBrk Then
        Begin
          D := OpenFile(BrkFile[V], 0);
          If D > 0 Then
          Begin
            GotoPos(D, BrkLine[V] - 1, 0);
            CenterCursor(WinOfDoc(D));
          End;
          R := cmOK;
        End;
    End;
  Until (R = cmOK) Or (R = cmCancel);
  DlgEnd;
End;

{ ---- autres boites ---- }

Procedure InfoDlg;
Var Y : LongInt; S : String;
Begin
  DlgBegin(62, 21, 'Informations', 'CMD_INFO');
  Y := 2;
  If LastSrc = '' Then
  Begin
    Dummy := AddStatic(3, Y, 'Aucune compilation depuis le d^emarrage.');
    Inc(Y, 2);
  End
  Else
  Begin
    Dummy := AddStatic(3, Y, 'Source       : ' + ShortPath(LastSrc, 42)); Inc(Y);
    Dummy := AddStatic(3, Y, 'Ex^ecutable   : ' + ShortPath(LastExe, 42)); Inc(Y);
    Dummy := AddStatic(3, Y, 'Cible        : ' + TargetName(LastTarget)); Inc(Y);
    If LastOk Then S := 'r^eussie' Else S := '^echou^ee (' + IStr(LastErrs) + ' erreur(s))';
    Dummy := AddStatic(3, Y, 'Compilation  : ' + S); Inc(Y);
    Dummy := AddStatic(3, Y, 'Lignes       : ' + IStr(MaxI(0, LastLines - DirOffset))); Inc(Y);
    Dummy := AddStatic(3, Y, 'Taille       : ' + IStr(LastSize) + ' octets (code ' + IStr(LastCode) + ', donn^ees ' +
                             IStr(LastData) + ')'); Inc(Y);
    If LastOvr <> '' Then
      Dummy := AddStatic(3, Y, 'Recouvrement : ' + NameOf(LastOvr) + ', ' + IStr(LastOvrSize) + ' octets')
    Else Dummy := AddStatic(3, Y, 'Recouvrement : absent');
    Inc(Y);
    Dummy := AddStatic(3, Y, 'Importations : ' + IStr(LastImports)); Inc(Y);
    Dummy := AddStatic(3, Y, 'Dur^ee        : ' + IStr(LastTime Div 1000) + ',' + Copy(IStr(1000 + LastTime Mod 1000), 2, 2) + ' s'); Inc(Y);
    Dummy := AddStatic(3, Y, 'Avertissements : ' + IStr(LastWarns)); Inc(Y);
  End;
  Inc(Y);
  Dummy := AddStatic(3, Y, 'M^emoire libre (OS/2) : ' + IStr(FreeMemK) + ' Ko'); Inc(Y);
  Dummy := AddStatic(3, Y, 'Fichiers ouverts      : ' + IStr(DocCount)); Inc(Y);
  Dummy := AddStatic(3, Y, 'Compilateur : ' + ShortPath(CompilerPath, 44)); Inc(Y);
  If BReady Then
    Dummy := AddStatic(3, Y, 'Navigateur  : ' + IStr(BNFile - 1) + ' fichiers, ' + IStr(BNSym) + ' symboles, ' +
                             IStr(BNRef) + ' r^ef^erences');
  Dummy := AddButton(25, 18, 12, '  ~O~K  ', cmOK, True);
  Dummy := DlgExec;
  DlgEnd;
End;

Procedure TargetDlg;
Var I, R : LongInt;
Begin
  DlgBegin(58, 19, 'Cible', 'CMD_CIBLE');
  I := AddCluster(ckRadio, 3, 2, 52, '~P~rogramme produit', TargetKind);
  AddItemTo(I, 'OS/2 PE 32 bits (-COS2, d^efaut)');
  AddItemTo(I, 'OS/2 LX (-COS2LX, aussi OS/2 d''origine)');
  AddItemTo(I, 'MS-DOS mode r^eel (-CD, unit^es, .OVR)');
  AddItemTo(I, 'MS-DOS mode prot^eg^e (-CP, symbole DPMI)');
  AddItemTo(I, 'Windows 3.0 (-CW)');
  AddItemTo(I, 'Win32 (-CW32)');
  AddItemTo(I, 'Linux 32 bits (-CLINUX32, ELF i386)');
  AddItemTo(I, 'Linux 64 bits (-CLINUX64, ELF x86-64)');
  AddItemTo(I, 'macOS 64 bits (-CMACOS64, Mach-O x86-64)');
  AddItemTo(I, 'macOS 64 bits ARM (-CMACOSARM64, Mach-O arm64)');
  AddItemTo(I, 'Android ARM64 (-CANDROID64, ELF aarch64)');
  Dummy := AddButton(9, 15, 12, '  ~O~K  ', cmOK, True);
  Dummy := AddButton(23, 15, 12, 'Annuler', cmCancel, False);
  Dummy := AddButton(37, 15, 12, 'Aide', cmHelpBtn, False);
  Repeat
    R := DlgExec;
    If R = cmHelpBtn Then ShowHelpTopic('CMD_CIBLE');
  Until (R = cmOK) Or (R = cmCancel);
  If R = cmOK Then TargetKind := Ctl[I].Value;
  DlgEnd;
End;

Procedure PrinterDlg;
Var I, IF0, R : LongInt;
Begin
  DlgBegin(54, 13, 'Configuration de l''imprimante', 'CMD_IMPRIMER');
  I := AddCluster(ckRadio, 3, 2, 46, '~D~estination', PrnDest);
  AddItemTo(I, 'Imprimante (PRN)');
  AddItemTo(I, 'Fichier texte');
  IF0 := AddInputL(3, 6, 46, '~F~ichier', PrnFile, 80);
  Dummy := AddButton(6, 9, 12, '  ~O~K  ', cmOK, True);
  Dummy := AddButton(21, 9, 12, 'Annuler', cmCancel, False);
  Dummy := AddButton(36, 9, 12, 'Aide', cmHelpBtn, False);
  Repeat
    R := DlgExec;
    If R = cmHelpBtn Then ShowHelpTopic('CMD_IMPRIMER');
  Until (R = cmOK) Or (R = cmCancel);
  If R = cmOK Then
  Begin
    PrnDest := Ctl[I].Value;
    PrnFile := Trim(Ctl[IF0].Text);
    If (PrnDest = 1) And (PrnFile = '') Then PrnFile := AddSlash(WorkDir) + 'BP.PRN';
  End;
  DlgEnd;
End;

Procedure PrimaryDlg;
Var N : String;
Begin
  N := PrimaryFile;
  If N = '' Then N := '*.PAS';
  If FileDialog('Fichier principal', N, 0, 'CMD_PRINCIPAL') = cmCancel Then Exit;
  PrimaryFile := FullPath(N);
  StatusInfo := Acc('Fichier principal : ') + PrimaryFile;
End;

Procedure GotoLineDlg;
Var S : String; L, D : LongInt;
Begin
  D := ActiveDoc;
  If D < 0 Then Exit;
  S := '';
  If Not InputBox('Aller ^a la ligne', '~N~um^ero de la ligne', S, 8, 'CMD_LIGNE') Then Exit;
  L := StrVal(S, 0);
  If (L < 1) Or (L > DN(D)) Then
  Begin
    ErrorBox(Acc('Num^ero de ligne incorrect (1 ^a ') + IStr(DN(D)) + ').');
    Exit;
  End;
  GotoPos(D, L - 1, 0);
  CenterCursor(ActiveWin);
End;

Procedure WinListDlg;
Var I, R, K, W : LongInt; Ids : Array[0..MaxWin - 1] Of LongInt; T : String;
Begin
  LClear;
  For K := NZ - 1 DownTo 0 Do
  Begin
    W := ZOrd[K];
    Case Wins[W].Kind Of
      wkEdit : T := DocTitle(Wins[W].Doc);
      wkMsg : T := 'Messages';
      wkHelp : T := 'Aide';
      wkWatch : T := 'Espions';
      wkStack : T := 'Pile des appels';
      wkRegs : T := 'Registres';
      wkOutput : T := 'Sortie';
      wkBrowse : T := 'Navigateur : ' + BwTitle(W);
    Else
      T := '?';
    End;
    Ids[NLItem] := W;
    If Wins[W].Num > 0 Then LAdd(IStrW(Wins[W].Num, 2) + '  ' + ShortPath(T, 50), 0, 0, 0)
    Else LAdd('    ' + ShortPath(T, 50), 0, 0, 0);
  End;
  If NLItem = 0 Then
  Begin
    InfoBox(Acc('Aucune fen^xtre ouverte.'));
    Exit;
  End;
  DlgBegin(66, 17, 'Liste des fen^xtres', 'CMD_FENETRES');
  I := AddList(3, 3, 46, 10, 1, True);
  Dummy := AddLabel(3, 2, '~F~en^xtres', I);
  Dummy := AddButton(51, 3, 12, '~A~ller ^a', cmOK, True);
  Dummy := AddButton(51, 5, 12, '~S~upprimer', cmDeleteBtn, False);
  Dummy := AddButton(51, 7, 12, 'Annuler', cmCancel, False);
  Dummy := AddButton(51, 9, 12, 'Aide', cmHelpBtn, False);
  SetFocus(I);
  Repeat
    R := DlgExec;
    If R = cmHelpBtn Then ShowHelpTopic('CMD_FENETRES');
  Until (R <> cmListSel) And (R <> cmHelpBtn);
  K := Ctl[I].Value;
  DlgEnd;
  If (R = cmOK) Or (R = cmListEnter) Then ActivateWin(Ids[K])
  Else If R = cmDeleteBtn Then If CloseWin(Ids[K]) Then ;
End;

{ Ctrl+F5 : deplacer (fleches) ou changer la taille (Maj+fleches) }
Procedure SizeMove;
Var W, X1, Y1, X2, Y2, DX0, DY0 : LongInt; E : TEvent; Done : Boolean;
Begin
  W := ActiveWin;
  If W < 0 Then Exit;
  If Wins[W].Zoomed Then ZoomWin(W);
  Done := False;
  MenuHint := Acc('Fl^eches : d^eplacer   Maj+fl^eches : taille   Entr^ee : terminer   ^Echap : annuler');
  X1 := Wins[W].X1; Y1 := Wins[W].Y1; X2 := Wins[W].X2; Y2 := Wins[W].Y2;
  Repeat
    DrawAll;
    Frame(Wins[W].X1, Wins[W].Y1, Wins[W].X2, Wins[W].Y2, (Pal[clEdFrameAct] And $F0) Or $0A, False);
    CurOn := False;
    Flush;
    GetEvent(E);
    If E.What <> evKey Then Continue;
    DX0 := 0; DY0 := 0;
    If E.Key = kbLeft Then DX0 := -1 Else If E.Key = kbRight Then DX0 := 1
    Else If E.Key = kbUp Then DY0 := -1 Else If E.Key = kbDown Then DY0 := 1
    Else If E.Key = kbEnter Then Done := True
    Else If E.Key = kbEsc Then
    Begin
      Wins[W].X1 := X1; Wins[W].Y1 := Y1; Wins[W].X2 := X2; Wins[W].Y2 := Y2;
      Done := True;
    End;
    If (DX0 <> 0) Or (DY0 <> 0) Then
    Begin
      If ShiftDown(E) Then
      Begin
        If (Wins[W].X2 + DX0 - Wins[W].X1 >= 16) And (Wins[W].X2 + DX0 < ScrW) Then Wins[W].X2 := Wins[W].X2 + DX0;
        If (Wins[W].Y2 + DY0 - Wins[W].Y1 >= 4) And (Wins[W].Y2 + DY0 <= DeskBot) Then Wins[W].Y2 := Wins[W].Y2 + DY0;
      End
      Else
      Begin
        If (Wins[W].X1 + DX0 >= 0) And (Wins[W].X2 + DX0 < ScrW) Then
        Begin
          Wins[W].X1 := Wins[W].X1 + DX0; Wins[W].X2 := Wins[W].X2 + DX0;
        End;
        If (Wins[W].Y1 + DY0 >= DeskTop) And (Wins[W].Y2 + DY0 <= DeskBot) Then
        Begin
          Wins[W].Y1 := Wins[W].Y1 + DY0; Wins[W].Y2 := Wins[W].Y2 + DY0;
        End;
      End;
    End;
  Until Done;
  MenuHint := '';
End;

{ ---- chercher et remplacer ---- }

Procedure DoFind(Again : Boolean);
Var D, W, FL, FC, Len, L, C : LongInt;
Begin
  W := ActiveWin;
  D := ActiveDoc;
  If D < 0 Then Exit;
  If Not Again Then
  Begin
    If FindStr = '' Then FindStr := WordAt(D, Docs[D].CL, Docs[D].CC);
    If FindDialog(False) = cmCancel Then Exit;
    LastSearch := 1;
  End;
  If FindRegex Then
    If Not RxCompile(FindStr, Not FindCase) Then
    Begin
      ErrorBox(Acc('Expression r^eguli^gre incorrecte : ') + RxErr);
      Exit;
    End;
  L := Docs[D].CL; C := Docs[D].CC;
  If (Not Again) And FindEntire Then
  Begin
    If FindBack Then
    Begin
      L := DN(D) - 1; C := DLen(D, L) + 1;
    End
    Else
    Begin
      L := 0; C := 0;
      If FindBlock And HasBlock(D) Then
      Begin
        L := Docs[D].BBL; C := Docs[D].BBC;
      End;
    End;
  End
  Else If Again And (Not FindBack) And HasBlock(D) And (Docs[D].BBL = L) And (Docs[D].BBC = C) And
          (Docs[D].BEC > C) Then
    { curseur au debut de la correspondance precedente : la suivante }
    C := Docs[D].BEC;
  If SearchDoc(D, L, C, FindBack, FL, FC, Len) Then
  Begin
    { la correspondance devient le bloc (cachee si recherche dans le bloc) }
    If Not (FindBlock And HasBlock(D)) Then SetBlock(D, FL, FC, FL, FC + Len);
    GotoPos(D, FL, FC + Len);
    If FindBack Then Docs[D].CC := FC;
    TrackCursor(W);
  End
  Else
  Begin
    If TestMode Then Log('Chercher : non trouve ' + FindStr)
    Else InfoBox(Acc('Cha^ine non trouv^ee : ') + FindStr);
  End;
End;

{ demande avant un remplacement : 1 oui, 2 non, 3 tout, 0 annuler }
Function AskReplace : LongInt;
Var R : LongInt;
Begin
  DlgPush;
  DlgBegin(50, 8, 'Remplacer', 'CMD_REMPLACER');
  Dummy := AddStatic(3, 2, 'Remplacer cette occurrence ?');
  Dummy := AddButton(2, 4, 10, '~O~ui', cmYes, True);
  Dummy := AddButton(14, 4, 10, '~N~on', cmNo, False);
  Dummy := AddButton(26, 4, 10, '~T~out', cmChangeAll, False);
  Dummy := AddButton(38, 4, 10, 'Annuler', cmCancel, False);
  DY := ScrH - 10;
  R := DlgExec;
  DlgEnd;
  DlgPop;
  Case R Of
    cmYes : AskReplace := 1;
    cmNo : AskReplace := 2;
    cmChangeAll : AskReplace := 3;
  Else
    AskReplace := 0;
  End;
End;

Procedure DoReplace(Again : Boolean);
Var D, W, FL, FC, Len, L, C, R, N, K : LongInt; All, Ask : Boolean; Rp, M : String;
Begin
  W := ActiveWin;
  D := ActiveDoc;
  If D < 0 Then Exit;
  All := False;
  If Not Again Then
  Begin
    If FindStr = '' Then FindStr := WordAt(D, Docs[D].CL, Docs[D].CC);
    R := FindDialog(True);
    If R = cmCancel Then Exit;
    All := R = cmChangeAll;
    LastSearch := 2;
  End;
  If FindRegex Then
    If Not RxCompile(FindStr, Not FindCase) Then
    Begin
      ErrorBox(Acc('Expression r^eguli^gre incorrecte : ') + RxErr);
      Exit;
    End;
  Ask := FindPrompt And Not TestMode;
  L := Docs[D].CL; C := Docs[D].CC;
  If (Not Again) And FindEntire Then
  Begin
    If FindBack Then
    Begin
      L := DN(D) - 1; C := DLen(D, L) + 1;
    End
    Else
    Begin
      L := 0; C := 0;
      If FindBlock And HasBlock(D) Then
      Begin
        L := Docs[D].BBL; C := Docs[D].BBC;
      End;
    End;
  End;
  BeginCmd;
  N := 0;
  While SearchDoc(D, L, C, FindBack, FL, FC, Len) Do
  Begin
    GotoPos(D, FL, FC);
    TrackCursor(W);
    R := 1;
    If Ask Then
    Begin
      If Not (FindBlock And HasBlock(D)) Then SetBlock(D, FL, FC, FL, FC + Len);
      DrawAll;
      Flush;
      R := AskReplace;
      If R = 3 Then
      Begin
        Ask := False;
        All := True;
        R := 1;
      End;
    End;
    If R = 0 Then Break;
    If R = 1 Then
    Begin
      M := Copy(DLine(D, FL), FC + 1, Len);
      Rp := ReplStr;
      If FindRegex Then
      Begin
        K := Pos('&', Rp);
        While K > 0 Do
        Begin
          Delete(Rp, K, 1);
          Insert(M, Rp, K);
          K := Pos('&', Copy(Rp, K + Length(M), 255));
          If K > 0 Then K := K + Pos(M, Rp) + Length(M) - 1;
          Break;
        End;
      End;
      If DLen(D, FL) - Len + Length(Rp) > MaxLineLen Then
      Begin
        StatusErr := Acc('Ligne trop longue : remplacement impossible ligne ') + IStr(FL + 1);
        Break;
      End;
      If DelText(D, FL, FC, FL, FC + Len) Then
        If InsStr(D, FL, FC, Rp, False) Then Inc(N);
      Docs[D].BHidden := True;
      If FindBack Then
      Begin
        L := FL; C := FC;
      End
      Else
      Begin
        L := FL; C := FC + Length(Rp);
        If Len = 0 Then Inc(C);
        Docs[D].CC := C;
      End;
    End
    Else
    Begin
      If FindBack Then
      Begin
        L := FL; C := FC;
      End
      Else
      Begin
        L := FL; C := FC + MaxI(1, Len);
      End;
    End;
    If Not All Then Break;
    If C > MaxLineLen Then
    Begin
      Inc(L); C := 0;
      If L >= DN(D) Then Break;
    End;
  End;
  UpdModified(D);
  TrackCursor(W);
  If N = 0 Then
  Begin
    If TestMode Then Log('Remplacer : aucune occurrence')
    Else If R <> 0 Then InfoBox(Acc('Cha^ine non trouv^ee : ') + FindStr);
  End
  Else StatusInfo := IStr(N) + Acc(' remplacement(s)');
End;

{ Chercher le symbole : declaration du mot sous le curseur }
Procedure BrowseSymbol;
Var D, L, P : LongInt; W, U, S : String;
Begin
  D := ActiveDoc;
  If D <= 0 Then Exit;
  W := UpStr(WordAt(D, Docs[D].CL, Docs[D].CC));
  If W = '' Then Exit;
  For L := 0 To DN(D) - 1 Do
  Begin
    S := DLine(D, L);
    U := UpStr(S);
    P := Pos(W, U);
    While P > 0 Do
    Begin
      If ((P = 1) Or Not IsIdCh(U[P - 1])) And ((P + Length(W) > Length(U)) Or Not IsIdCh(U[P + Length(W)])) Then
      Begin
        { declaration : NOM suivi de : = ou ( apres Var/Const/Type/Procedure }
        U := Copy(U, P + Length(W), 255);
        U := Trim(U);
        If (Copy(U, 1, 1) = ':') And (Copy(U, 1, 2) <> ':=') Or (Copy(U, 1, 1) = '=') Or
           (Pos('PROCEDURE ' + W, UpStr(S)) > 0) Or (Pos('FUNCTION ' + W, UpStr(S)) > 0) Then
        Begin
          GotoPos(D, L, P - 1);
          CenterCursor(ActiveWin);
          StatusInfo := Acc('D^eclaration de ') + W + Acc(', ligne ') + IStr(L + 1) + Acc(' (Ctrl+Q P : retour)');
          Exit;
        End;
        Break;
      End;
      U[P] := '#';
      P := Pos(W, U);
    End;
  End;
  StatusInfo := Acc('D^eclaration introuvable dans ce fichier : ') + W;
End;

Procedure CopyExample;
Var K : LongInt; T : TText; S : String;
Begin
  If (HelpTopic < 0) Or (HelpTopic >= NTopic) Then Exit;
  TxInit(T);
  For K := 0 To HTopCount[HelpTopic] - 1 Do
  Begin
    S := HelpLineText(TxGet(HelpT, HTopFirst[HelpTopic] + K), -1, False);
    If Copy(S, 1, 2) = '  ' Then TxAdd(T, Copy(S, 3, 255));
  End;
  If T.N > 0 Then
  Begin
    TxAdd(T, '');
    ClipPut(T);
    StatusInfo := Acc('Exemple copi^e dans le presse-papiers (Maj+Inser : coller)');
  End;
  TxClear(T);
End;

{ menu local (Alt+F10, bouton droit) }
Function PopupMenu(M, X, Y : LongInt) : LongInt;
Var Sel, W, H : LongInt; E : TEvent; Done : Boolean; C : Char; K : LongInt;
Begin
  PopupMenu := 0;
  MenuBox(M, 0, 0, W, H);
  If X + W + 1 > ScrW Then X := ScrW - W - 2;
  If Y + H > ScrH - 1 Then Y := ScrH - 1 - H;
  If X < 0 Then X := 0;
  If Y < 1 Then Y := 1;
  Sel := FirstSel(M);
  PushScreen;
  Done := False;
  Repeat
    PeekScreen;
    DrawDrop(M, X, Y, Sel);
    If Sel >= 0 Then MenuHint := MIHint[Sel];
    DrawStatus;
    CurOn := False;
    Flush;
    GetEvent(E);
    If E.What = evKey Then
    Begin
      If E.Key = kbEsc Then Done := True
      Else If E.Key = kbUp Then Sel := NextSel(M, Sel, -1)
      Else If E.Key = kbDown Then Sel := NextSel(M, Sel, 1)
      Else If E.Key = kbEnter Then
      Begin
        If (Sel >= 0) And MISelectable(Sel) Then PopupMenu := MICmd[Sel];
        Done := True;
      End
      Else If (E.Key > 32) And (E.Key < 256) Then
      Begin
        C := UpCase(Chr(E.Key));
        For K := MFirst[M] To MFirst[M] + MCount[M] - 1 Do
          If MIVisible(K) And (HotOf(MenuItemText(K)) = C) And MISelectable(K) Then
          Begin
            PopupMenu := MICmd[K];
            Done := True;
            Break;
          End;
      End;
    End
    Else If E.What = evDown Then
    Begin
      If (E.MX > X) And (E.MX < X + W - 1) And (E.MY > Y) And (E.MY < Y + H - 1) Then
      Begin
        K := DropItemAt(M, Y, E.MY);
        If (K >= 0) And MISelectable(K) Then PopupMenu := MICmd[K];
      End;
      Done := True;
    End;
  Until Done;
  PopScreen;
  MenuHint := '';
End;

Procedure DoQuit;
Var D : LongInt;
Begin
  For D := 1 To MaxDoc - 1 Do
    If Docs[D].Used Then
      If Not DocCanClose(D) Then Exit;
  Quit := True;
End;

Procedure CloseAll;
Var K : LongInt;
Begin
  K := NZ - 1;
  While K >= 0 Do
  Begin
    If K < NZ Then
      If Not CloseWin(ZOrd[K]) Then Exit;
    Dec(K);
  End;
End;

Procedure ExecCmd(Cmd : LongInt);
Var D, W, K : LongInt; N : String;
Begin
  D := ActiveDoc;
  W := ActiveWin;
  If Not CmdEnabled(Cmd) Then Exit;
  Case Cmd Of
    cmNew : Dummy := NewDoc;
    cmOpen :
      Begin
        N := OpenMask;
        If N = '' Then N := '*.PAS';
        K := FileDialog('Ouvrir un fichier', N, 0, 'CMD_OUVRIR');
        If K = cmOK Then Dummy := OpenFile(N, 0)
        Else If K = cmReplaceBtn Then
        Begin
          If (W >= 0) And (Wins[W].Kind = wkEdit) And (Wins[W].Doc > 0) Then
          Begin
            If DocCanClose(Wins[W].Doc) Then
            Begin
              If Docs[Wins[W].Doc].FileName <> '' Then RecentAdd(Docs[Wins[W].Doc].FileName, Docs[Wins[W].Doc].CL);
              DocFree(Wins[W].Doc);
              DocInit(Wins[W].Doc);
              { document vide : OpenFile le remplace dans cette fenetre }
              Docs[Wins[W].Doc].NoName := 'NONAME.PAS';
              Dummy := OpenFile(N, 0);
            End;
          End
          Else Dummy := OpenFile(N, 0);
        End;
      End;
    cmSave : If DocSave(D) Then ;
    cmSaveAs : If DocSaveAs(D) Then ;
    cmSaveAll : If SaveAllDocs Then ;
    cmChDir : If ChDirDialog Then StatusInfo := Acc('R^epertoire courant : ') + CurDir;
    cmProjDl : ProjectsDialog;
    cmPrint : PrintDoc(D, False);
    cmPrinterSetup : PrinterDlg;
    cmDosShell : DoShell;
    cmQuit : DoQuit;
    cmUndo : If DoUndo(D) Then TrackCursor(W);
    cmRedo : If DoRedo(D) Then TrackCursor(W);
    cmCut : EdCut(D);
    cmCopy : EdCopy(D);
    cmPaste : EdPaste(D);
    cmClear : If EdDelBlock(D) Then ;
    cmShowClip :
      Begin
        K := WinOfDoc(0);
        If K >= 0 Then ActivateWin(K)
        Else Dummy := NewWin(wkEdit, 0, 10, DeskTop + 3, ScrW - 11, DeskBot - 3);
      End;
    cmFind : DoFind(False);
    cmReplace : DoReplace(False);
    cmSearchAgain : If LastSearch = 2 Then DoReplace(True) Else DoFind(True);
    cmGotoLine : GotoLineDlg;
    cmLastError : GoToError;
    cmFindError : DoFindError;
    cmFindProc : DoFindProc;
    cmRun : If DoRun Then ;
    cmStepOver, cmTrace : DoDebug(False);
    cmGotoCursor : DoDebug(True);
    cmReset : DoReset;
    cmParams :
      Begin
        N := RunParams;
        If InputBox(Acc('Param^etres du programme'), '~P~aram^etres', N, 200, 'CMD_PARAMETRES') Then RunParams := N;
      End;
    cmCompile : If DoCompile Then ;
    cmMake : If DoMake(False, False) Then ;
    cmBuild : If DoMake(True, False) Then ;
    cmDest : DestMemory := Not DestMemory;
    cmTarget : TargetDlg;
    cmPrimary : PrimaryDlg;
    cmClearPrimary : PrimaryFile := '';
    cmInfo : InfoDlg;
    cmBreakpoints : BreakpointsDlg;
    cmCallStack : Dummy := OpenToolWin(wkStack, DeskBot - 6, DeskBot);
    cmRegisters :
      Begin
        K := WinOfKind(wkRegs);
        If K >= 0 Then ActivateWin(K) Else Dummy := NewWin(wkRegs, -1, ScrW - 48, DeskTop, ScrW - 1, DeskTop + 6);
      End;
    cmWatches : ShowWatches;
    cmOutput : Dummy := OpenToolWin(wkOutput, DeskBot - 8, DeskBot);
    cmUserScreen :
      Begin
        ShowUserScreen;
        Dummy := DosSleep(150);
        WaitAny;
        Invalidate;
      End;
    cmEvaluate : EvaluateDlg;
    cmAddWatch : DoAddWatch;
    cmAddBreak : DoAddBreak;
    cmToggleBreak : ToggleBreak;
    cmMessages : ShowMessages;
    cmNextMsg : MsgStep(1);
    cmPrevMsg : MsgStep(-1);
    cmGrep : DoGrep;
    cmOptCompiler : OptCompilerDlg;
    cmOptMemory : OptMemoryDlg;
    cmOptLinker : OptLinkerDlg;
    cmOptDebugger : OptDebuggerDlg;
    cmOptDirs : OptDirsDlg;
    cmOptTools : OptToolsDlg;
    cmOptPrefs : OptPrefsDlg;
    cmOptEditor : OptEditorDlg;
    cmOptMouse : OptMouseDlg;
    cmOptStartup : OptStartupDlg;
    cmOptColors : OptColorsDlg;
    cmOptOpen : CfgOpenDlg;
    cmOptSave :
      Begin
        If CfgFile = '' Then CfgFile := AddSlash(CurDir) + 'BP.TP';
        If SaveConfig(CfgFile) Then StatusInfo := Acc('Configuration enregistr^ee : ') + CfgFile;
      End;
    cmOptSaveAs : CfgSaveAsDlg;
    cmTile : TileWins;
    cmCascade : CascadeWins;
    cmCloseAll : CloseAll;
    cmRefresh : Invalidate;
    cmSizeMove : SizeMove;
    cmZoom : ZoomWin(W);
    cmNext : If NZ > 1 Then ActivateWin(ZOrd[0]);
    cmPrev :
      If NZ > 1 Then
      Begin
        { la fenetre active passe sous les autres }
        K := ZOrd[NZ - 1];
        Move(ZOrd[0], ZOrd[1], (NZ - 1) * SizeOf(LongInt));
        ZOrd[0] := K;
      End;
    cmClose : If CloseWin(W) Then ;
    cmWinList : WinListDlg;
    cmHelpContents : ShowHelpTopic('AIDE');
    cmHelpIndex : ShowHelpTopic('INDEX');
    cmHelpTopic, cmTopicAt :
      If D > 0 Then ShowHelpWord(WordAt(D, Docs[D].CL, Docs[D].CC)) Else ShowHelpTopic('AIDE');
    cmHelpPrev : HelpBack;
    cmHelpUsing : ShowHelpTopic('UTILISER');
    cmHelpFiles : HelpFiles;
    cmHelpDirectives : ShowHelpTopic('DIRECTIVES');
    cmHelpReserved : ShowHelpTopic('RESERVES');
    cmHelpUnits : ShowHelpTopic('UNITES');
    cmHelpLanguage : ShowHelpTopic('LANGAGE');
    cmHelpErrors : ShowHelpTopic('ERREURS');
    cmAbout : AboutBox;
    cmMenuBar : ExecCmd(MenuLoop(-1, False));
    cmInsertOptions :
      Begin
        BeginCmd;
        If InsStr(D, Docs[D].CL, Docs[D].CC, DirectiveLine, False) Then ;
        UpdModified(D);
      End;
    cmLocalMenu : ;
    cmBrowseSym : BrowseSymbol;
    cmCopyExample : CopyExample;
    cmBrObjects : BrOpenList(bkObjects);
    cmBrUnits : BrOpenList(bkUnits);
    cmBrGlobals : BrOpenList(bkGlobals);
    cmBrSymbol : BrSymbolDlg;
    cmBrPrev : BrPrevCmd;
    cmBrBrowse, cmBrGoto, cmBrTrack, cmBrPane : BrLocalCmd(W, Cmd);
    cmOptBrowser : OptBrowserDlg;
    cmBrowseAt : BrowseAtCursor;
    cmOpenAtCursor : OpenFileAtCursor;
    cmClearDesk :
      Begin
        CloseAll;
        NFindHist := 0; HelpHistN := 0;
        If NZ = 0 Then StatusInfo := Acc('Bureau effac^e');
      End;
    cmHelpBrowser : ShowHelpTopic('NAVIGATEUR');
    cmHelpProcs : ShowHelpTopic('PROCFUNC');
  Else
    If (Cmd >= cmRecent) And (Cmd < cmRecent + MaxRecent) Then
    Begin
      K := Cmd - cmRecent;
      If K < NRecent Then
      Begin
        N := Recent[K];
        W := RecentL[K];
        If FileExists(N) Then Dummy := OpenFile(N, W)
        Else ErrorBox(Acc('Fichier introuvable : ') + N);
      End;
    End
    Else If (Cmd >= cmTool) And (Cmd < cmTool + MaxTool) Then RunTool(Cmd - cmTool);
  End;
End;

{ ---- souris dans les fenetres ---- }

Function WinAt(X, Y : LongInt) : LongInt;
Var K, W : LongInt;
Begin
  WinAt := -1;
  For K := NZ - 1 DownTo 0 Do
  Begin
    W := ZOrd[K];
    If (X >= Wins[W].X1) And (X <= Wins[W].X2) And (Y >= Wins[W].Y1) And (Y <= Wins[W].Y2) Then
    Begin
      WinAt := W;
      Exit;
    End;
  End;
End;

Procedure CtrlRightAction(W : LongInt);
Begin
  Case MouseCtrlRight Of
    1 : ExecCmd(cmTopicAt);
    2 : ExecCmd(cmGotoCursor);
    3 : ExecCmd(cmToggleBreak);
    4 : ExecCmd(cmEvaluate);
    5 : ExecCmd(cmAddWatch);
    6 : ExecCmd(cmBrowseAt);
  End;
End;

{ clic dans le texte d'une fenetre d'edition }
Procedure EditMouse(W : LongInt; Var E : TEvent);
Var D, L, C, R, K0 : LongInt;
Begin
  D := Wins[W].Doc;
  R := EdRows(W);
  { ascenseur vertical }
  If E.MX = Wins[W].X2 Then
  Begin
    If E.MY = Wins[W].Y1 + 1 Then
    Begin
      If Docs[D].CL > 0 Then Dec(Docs[D].CL);
    End
    Else If E.MY = Wins[W].Y2 - 1 Then
    Begin
      If Docs[D].CL < DN(D) - 1 Then Inc(Docs[D].CL);
    End
    Else If (E.MY > Wins[W].Y1 + 1) And (E.MY < Wins[W].Y2 - 1) Then
    Begin
      Docs[D].CL := ((E.MY - Wins[W].Y1 - 2) * DN(D)) Div MaxI(1, Wins[W].Y2 - Wins[W].Y1 - 3);
      If Docs[D].CL >= DN(D) Then Docs[D].CL := DN(D) - 1;
      Docs[D].TopL := MaxI(0, Docs[D].CL - R Div 2);
    End;
    TrackCursor(W);
    Exit;
  End;
  { ascenseur horizontal }
  If E.MY = Wins[W].Y2 Then
  Begin
    If (E.MX >= Wins[W].X1 + 18) And (E.MX <= Wins[W].X2 - 2) Then
    Begin
      If E.MX = Wins[W].X1 + 18 Then Docs[D].LeftC := MaxI(0, Docs[D].LeftC - 8)
      Else If E.MX = Wins[W].X2 - 2 Then Docs[D].LeftC := MinI(200, Docs[D].LeftC + 8);
      If Docs[D].CC < Docs[D].LeftC Then Docs[D].CC := Docs[D].LeftC;
      If Docs[D].CC >= Docs[D].LeftC + EdCols(W) Then Docs[D].CC := Docs[D].LeftC + EdCols(W) - 1;
    End;
    Exit;
  End;
  L := Docs[D].TopL + E.MY - Wins[W].Y1 - 1;
  C := Docs[D].LeftC + E.MX - Wins[W].X1 - 1;
  If L >= DN(D) Then L := DN(D) - 1;
  If L < 0 Then L := 0;
  If C < 0 Then C := 0;
  If E.What = evMove Then
  Begin
    If (DragW = W) And (DragKind = 1) Then
    Begin
      Docs[D].CL := L; Docs[D].CC := C;
      SetBlock(D, Docs[D].SelAnchorL, Docs[D].SelAnchorC, L, C);
      If Not HasBlock(D) Then Docs[D].BHidden := True;
      TrackCursor(W);
    End;
    Exit;
  End;
  If E.Btn = 2 Then
  Begin
    Docs[D].CL := L; Docs[D].CC := C;
    If CtrlDown(E) Then CtrlRightAction(W)
    Else
    Begin
      K0 := PopupMenu(mnLocal, E.MX, E.MY);
      If K0 > 0 Then ExecCmd(K0);
    End;
    Exit;
  End;
  If ShiftDown(E) Then
  Begin
    If Not Docs[D].SelActive Then
    Begin
      Docs[D].SelAnchorL := Docs[D].CL; Docs[D].SelAnchorC := Docs[D].CC;
      If HasBlock(D) Then
      Begin
        Docs[D].SelAnchorL := Docs[D].BBL; Docs[D].SelAnchorC := Docs[D].BBC;
      End;
    End;
    Docs[D].CL := L; Docs[D].CC := C;
    SetBlock(D, Docs[D].SelAnchorL, Docs[D].SelAnchorC, L, C);
    Docs[D].SelActive := True;
    TrackCursor(W);
    Exit;
  End;
  Docs[D].CL := L; Docs[D].CC := C;
  If E.Dbl Then
  Begin
    EdMarkWord(D);
    TrackCursor(W);
    Exit;
  End;
  Docs[D].SelActive := False;
  If Not OptPersistent Then Docs[D].BHidden := True;
  Docs[D].SelAnchorL := L; Docs[D].SelAnchorC := C;
  DragW := W; DragKind := 1;
  TrackCursor(W);
End;

Procedure WinMouse(Var E : TEvent);
Var W, X, Y, R, I : LongInt;
Begin
  If E.What = evUp Then
  Begin
    DragKind := 0; DragW := -1;
    Exit;
  End;
  If E.What = evMove Then
  Begin
    If DragW < 0 Then Exit;
    W := DragW;
    If Not Wins[W].Used Then Exit;
    Case DragKind Of
      1 : If Wins[W].Kind = wkEdit Then EditMouse(W, E);
      2 :
        Begin
          X := E.MX - DragX; Y := E.MY - DragY;
          If X < 0 Then X := 0;
          If X + Wins[W].X2 - Wins[W].X1 >= ScrW Then X := ScrW - 1 - (Wins[W].X2 - Wins[W].X1);
          If Y < DeskTop Then Y := DeskTop;
          If Y + Wins[W].Y2 - Wins[W].Y1 > DeskBot Then Y := DeskBot - (Wins[W].Y2 - Wins[W].Y1);
          Wins[W].X2 := X + Wins[W].X2 - Wins[W].X1; Wins[W].Y2 := Y + Wins[W].Y2 - Wins[W].Y1;
          Wins[W].X1 := X; Wins[W].Y1 := Y;
        End;
      3 :
        Begin
          If (E.MX - Wins[W].X1 >= 16) And (E.MX < ScrW) Then Wins[W].X2 := E.MX;
          If (E.MY - Wins[W].Y1 >= 4) And (E.MY <= DeskBot) Then Wins[W].Y2 := E.MY;
        End;
    End;
    Exit;
  End;
  { appui }
  W := WinAt(E.MX, E.MY);
  If W < 0 Then Exit;
  If W <> ActiveWin Then
  Begin
    ActivateWin(W);
    { un clic sur le cadre d'une fenetre inactive l'active seulement }
    If (E.MY = Wins[W].Y1) Or (E.MY = Wins[W].Y2) Or (E.MX = Wins[W].X1) Or (E.MX = Wins[W].X2) Then Exit;
  End;
  If E.MY = Wins[W].Y1 Then
  Begin
    If (E.MX >= Wins[W].X1 + 2) And (E.MX <= Wins[W].X1 + 4) Then
    Begin
      If CloseWin(W) Then ;
    End
    Else If (E.MX >= Wins[W].X2 - 4) And (E.MX <= Wins[W].X2 - 2) Then ZoomWin(W)
    Else If E.Dbl Then ZoomWin(W)
    Else If Not Wins[W].Zoomed Then
    Begin
      DragW := W; DragKind := 2;
      DragX := E.MX - Wins[W].X1; DragY := E.MY - Wins[W].Y1;
    End;
    Exit;
  End;
  If (E.MY = Wins[W].Y2) And (E.MX >= Wins[W].X2 - 1) Then
  Begin
    If Wins[W].Zoomed Then ZoomWin(W);
    DragW := W; DragKind := 3;
    Exit;
  End;
  If (E.MX = Wins[W].X1) Or ((E.MY = Wins[W].Y2) And (Wins[W].Kind <> wkEdit)) Then Exit;
  Case Wins[W].Kind Of
    wkEdit : EditMouse(W, E);
    wkHelp :
      If E.MX = Wins[W].X2 Then
      Begin
        R := Wins[W].Y2 - Wins[W].Y1 - 1;
        If E.MY <= Wins[W].Y1 + 1 Then HelpTop := MaxI(0, HelpTop - 1)
        Else If E.MY >= Wins[W].Y2 - 1 Then HelpTop := MinI(MaxI(0, HTopCount[HelpTopic] - R), HelpTop + 1)
        Else HelpTop := MinI(MaxI(0, HTopCount[HelpTopic] - R), HelpTop + R);
      End
      Else If E.Btn = 2 Then
      Begin
        If PopupMenu(mnLocal, E.MX, E.MY) = cmCopyExample Then CopyExample;
      End
      Else HelpClick(W, E);
    wkMsg :
      If E.MX < Wins[W].X2 Then
      Begin
        I := Wins[W].TopL + E.MY - Wins[W].Y1 - 1;
        If I < MsgN Then
        Begin
          Wins[W].Sel := I;
          If E.Dbl Then MsgGo(I);
        End;
      End
      Else If E.MY <= Wins[W].Y1 + 1 Then Wins[W].Sel := MaxI(0, Wins[W].Sel - 1)
      Else Wins[W].Sel := MinI(MsgN - 1, Wins[W].Sel + 1);
    wkBrowse : BrowseMouse(W, E);
    wkWatch :
      Begin
        I := E.MY - Wins[W].Y1 - 1;
        If I < NWatch Then
        Begin
          Wins[W].Sel := I;
          If E.Dbl Then
          Begin
            E.Key := kbEnter;
            WatchWinKey(W, E);
          End;
        End;
      End;
  End;
End;

Procedure StatusClick(Var E : TEvent);
Var K : LongInt; E2 : TEvent;
Begin
  For K := 0 To NSItem - 1 Do
    If (E.MX >= SItemX1[K]) And (E.MX <= SItemX2[K]) Then
    Begin
      E2.What := evKey; E2.Key := SItemKey[K]; E2.Shift := 0; E2.Dbl := False;
      PushEv(E2);
      Exit;
    End;
End;

{ ---- clavier ---- }

{ touches globales ; vrai si traitee }
Function GlobalKey(Var E : TEvent) : Boolean;
Var K, W, I : LongInt; C : Char;
Begin
  GlobalKey := True;
  K := E.Key;
  W := ActiveWin;
  C := AltLetter(K);
  If (C <> #0) And (PrefixKey = #0) Then
  Begin
    If C = 'X' Then ExecCmd(cmQuit)
    Else
    Begin
      For I := 0 To NBar - 1 Do
        If HotOf(MTitle[I]) = C Then
        Begin
          ExecCmd(MenuLoop(I, True));
          Exit;
        End;
      If C = 'S' Then ExecCmd(MenuLoop(mnSearch, True))
      Else If C = 'W' Then ExecCmd(MenuLoop(mnWindow, True))
      Else GlobalKey := False;
    End;
    Exit;
  End;
  If (K = 32) And ((E.Shift And 8) <> 0) And (PrefixKey = #0) Then
  Begin
    { Alt+Espace (plein ecran) : menu systeme }
    ExecCmd(MenuLoop(mnSys, True));
    Exit;
  End;
  If K = kbF1 Then
  Begin
    If W < 0 Then ShowHelpTopic('AIDE')
    Else
      Case Wins[W].Kind Of
        wkEdit : ShowHelpTopic('TOUCHES');
        wkMsg : ShowHelpTopic('CMD_MESSAGES');
        wkWatch : ShowHelpTopic('CMD_ESPIONS');
        wkHelp : ShowHelpTopic('UTILISER');
        wkBrowse : ShowHelpTopic('NAVIGATEUR');
      Else
        ShowHelpTopic('AIDE');
      End;
  End
  Else If K = kbShF1 Then ExecCmd(cmHelpIndex)
  Else If K = kbCtF1 Then ExecCmd(cmHelpTopic)
  Else If K = kbAlF1 Then ExecCmd(cmHelpPrev)
  Else If K = kbF2 Then ExecCmd(cmSave)
  Else If K = kbF3 Then ExecCmd(cmOpen)
  Else If K = kbF4 Then ExecCmd(cmGotoCursor)
  Else If K = kbF5 Then ExecCmd(cmZoom)
  Else If K = kbF6 Then ExecCmd(cmNext)
  Else If K = kbShF6 Then ExecCmd(cmPrev)
  Else If K = kbF7 Then ExecCmd(cmTrace)
  Else If K = kbF8 Then ExecCmd(cmStepOver)
  Else If K = kbF9 Then ExecCmd(cmMake)
  Else If (K = kbF10) Or (K = kbCtF10) Then ExecCmd(MenuLoop(-1, False))
  Else If K = kbAlF9 Then ExecCmd(cmCompile)
  Else If K = kbCtF9 Then ExecCmd(cmRun)
  Else If K = kbCtF2 Then ExecCmd(cmReset)
  Else If K = kbCtF3 Then ExecCmd(cmCallStack)
  Else If K = kbCtF4 Then ExecCmd(cmEvaluate)
  Else If K = kbCtF5 Then ExecCmd(cmSizeMove)
  Else If K = kbCtF7 Then ExecCmd(cmAddWatch)
  Else If K = kbCtF8 Then ExecCmd(cmToggleBreak)
  Else If K = kbAlF3 Then ExecCmd(cmClose)
  Else If K = kbAlF5 Then ExecCmd(cmUserScreen)
  Else If K = kbAlF7 Then ExecCmd(cmPrevMsg)
  Else If K = kbAlF8 Then ExecCmd(cmNextMsg)
  Else If K = kbAlF10 Then
  Begin
    If (W >= 0) And (Wins[W].Kind = wkEdit) Then
    Begin
      I := PopupMenu(mnLocal, CurX, CurY + 1);
      If I > 0 Then ExecCmd(I);
    End
    Else If (W >= 0) And (Wins[W].Kind = wkHelp) Then
    Begin
      If PopupMenu(mnLocal, 10, 5) = cmCopyExample Then CopyExample;
    End
    Else If (W >= 0) And (Wins[W].Kind = wkBrowse) Then
    Begin
      I := PopupMenu(mnBrLocal, Wins[W].X1 + 4, MinI(Wins[W].Y1 + 4, ScrH - 10));
      If I > 0 Then ExecCmd(I);
    End;
  End
  Else If K = kbAl0 Then ExecCmd(cmWinList)
  Else If (K >= kbAl1) And (K <= kbAl9) Then
  Begin
    I := ((K - kbAl1) Shr 8) + 1;
    For W := 0 To MaxWin - 1 Do
      If Wins[W].Used And (Wins[W].Num = I) Then ActivateWin(W);
  End
  Else If K = kbShF2 Then ExecCmd(cmGrep)
  Else If (K >= kbShF3) And (K <= kbShF10) Then
  Begin
    I := ((K - kbShF3) Shr 8) + 1;
    For W := 0 To NTool - 1 Do
      If ToolKey[W] = I Then
      Begin
        RunTool(W);
        Exit;
      End;
    GlobalKey := False;
  End
  Else GlobalKey := False;
End;

Procedure HandleKey(Var E : TEvent);
Var W : LongInt;
Begin
  { une touche efface les messages de la ligne d'etat et la ligne de
    l'erreur en rouge }
  StatusErr := ''; StatusInfo := '';
  If ActiveDoc > 0 Then Docs[ActiveDoc].ErrLine := -1;
  If PrefixKey = #0 Then
    If GlobalKey(E) Then Exit;
  W := ActiveWin;
  { Ctrl+Entree dans l'editeur : ouvrir le fichier sous le curseur }
  If (W >= 0) And (Wins[W].Kind = wkEdit) And (PrefixKey = #0) And Not LiteralNext And
     ((E.Key = 10) Or ((E.Key = kbEnter) And CtrlDown(E))) Then
  Begin
    ExecCmd(cmOpenAtCursor);
    Exit;
  End;
  If W < 0 Then
  Begin
    If E.Key = kbEsc Then ;
    Exit;
  End;
  Case Wins[W].Kind Of
    wkEdit : If Not EditKey(W, E) Then ;
    wkHelp : If Not HelpKey(W, E) Then ;
    wkMsg : MsgWinKey(W, E);
    wkWatch : WatchWinKey(W, E);
    wkBrowse : BrowseKey(W, E);
  Else
    If E.Key = kbEsc Then CloseWinRaw(W);
  End;
End;

Procedure HandleMouse(Var E : TEvent);
Var I, K : LongInt;
Begin
  If (E.What = evDown) And (E.MY = 0) Then
  Begin
    I := -1;
    For K := 0 To NBar - 1 Do
      If (E.MX >= MBarX[K] - 1) And (E.MX <= MBarX[K] + CLen(MTitle[K])) Then I := K;
    If I >= 0 Then ExecCmd(MenuLoop(I, True));
    Exit;
  End;
  If (E.What = evDown) And (E.MY = ScrH - 1) Then
  Begin
    StatusClick(E);
    Exit;
  End;
  If E.What = evDown Then
  Begin
    StatusErr := ''; StatusInfo := '';
  End;
  WinMouse(E);
End;

Procedure Idle;
Begin
  If (RunKind <> 0) And Not ProgramAlive Then
  Begin
    RunKind := 0; RunPid := 0;
  End;
End;

{ ==================================================================== }
{ Partie 21 - Essais (/TEST)                                           }
{ ==================================================================== }
{ BP /TEST : essais sans ecran, resultats sur COM1 (console serie) :
  editeur et annulation, blocs, recherche et expressions regulieres,
  remplacement, evaluateur, liens de l'aide, coloration, lecture et
  ecriture d'un fichier, puis compilation d'un petit programme (et son
  execution, sortie comparee), et d'un programme avec une erreur
  volontaire (ligne et colonne verifiees). }

Var
  TestOk, TestBad : LongInt;

Procedure Check(Name : String; Ok : Boolean; Info : String);
Begin
  If Ok Then
  Begin
    Inc(TestOk);
    Log('[OK]    ' + Name);
  End
  Else
  Begin
    Inc(TestBad);
    Log('[ECHEC] ' + Name + ' : ' + Info);
  End;
End;

Function DocText(D : LongInt) : String;
Var K : LongInt; S : String;
Begin
  S := '';
  For K := 0 To DN(D) - 1 Do
  Begin
    If K > 0 Then S := S + '|';
    S := S + DLine(D, K);
  End;
  DocText := Copy(S, 1, 255);
End;

Procedure SetDocText(D : LongInt; Lines : String);
Var P : LongInt;
Begin
  TxClear(Docs[D].T);
  Lines := Lines + '|';
  While Lines <> '' Do
  Begin
    P := Pos('|', Lines);
    TxAdd(Docs[D].T, Copy(Lines, 1, P - 1));
    Delete(Lines, 1, P);
  End;
  UndoClear(D);
  Docs[D].CL := 0; Docs[D].CC := 0;
  Docs[D].BHidden := True;
  StValid[D] := 0;
End;

Procedure TestEditor;
Var D, W, K, N, FL, FC, Len, St : LongInt; S, R : String; Ok : Boolean; E : TEvent; T : TText;
Begin
  D := NewDoc;
  W := WinOfDoc(D);
  Check('Nouveau document', (D > 0) And (W >= 0) And (Docs[D].NoName = 'NONAME00.PAS'), Docs[D].NoName);
  { frappe }
  For K := 1 To 5 Do EdTypeChar(D, 'abcde'[K]);
  EdEnter(D);
  For K := 1 To 3 Do EdTypeChar(D, 'xyz'[K]);
  Check('Frappe et Entree', DocText(D) = 'abcde|xyz', DocText(D));
  Check('Document modifie', Docs[D].Modified, '');
  { annuler / refaire }
  Ok := DoUndo(D);
  Check('Annuler la frappe', DocText(D) = 'abcde|', DocText(D));
  Ok := DoUndo(D);
  Check('Annuler Entree', DocText(D) = 'abcde', DocText(D));
  Ok := DoRedo(D) And DoRedo(D);
  Check('Refaire', DocText(D) = 'abcde|xyz', DocText(D));
  { retour arriere en debut de ligne : jonction }
  Docs[D].CL := 1; Docs[D].CC := 0;
  EdBackspace(D);
  Check('Retour arriere (jonction)', (DocText(D) = 'abcdexyz') And (Docs[D].CC = 5), DocText(D));
  { indentation automatique }
  SetDocText(D, '  begin');
  Docs[D].CL := 0; Docs[D].CC := 7;
  OptAutoIndent := True;
  EdEnter(D);
  Check('Indentation automatique', (DocText(D) = '  begin|') And (Docs[D].CC = 2), DocText(D) + ' col ' + IStr(Docs[D].CC));
  { blocs : Ctrl+K B / K, copie au curseur, suppression }
  SetDocText(D, 'un deux trois|quatre');
  SetBlock(D, 0, 3, 0, 7);
  Docs[D].CL := 1; Docs[D].CC := 6;
  EdCopyBlock(D);
  Check('Ctrl+K C (copier le bloc)', DocText(D) = 'un deux trois|quatredeux', DocText(D));
  SetBlock(D, 0, 0, 0, 3);
  Ok := EdDelBlock(D);
  Check('Ctrl+K Y (supprimer le bloc)', DocText(D) = 'deux trois|quatredeux', DocText(D));
  { presse-papiers }
  SetBlock(D, 0, 0, 0, 4);
  EdCopy(D);
  Docs[D].CL := 1; Docs[D].CC := 0;
  Docs[D].BHidden := True;
  EdPaste(D);
  Check('Copier / coller', DocText(D) = 'deux trois|deuxquatredeux', DocText(D));
  { deplacement du bloc }
  SetDocText(D, 'AAA BBB CCC');
  SetBlock(D, 0, 0, 0, 4);
  Docs[D].CL := 0; Docs[D].CC := 11;
  EdMoveBlock(D);
  Check('Ctrl+K V (deplacer le bloc)', DocText(D) = 'BBB CCCAAA ', DocText(D));
  { indentation de bloc }
  SetDocText(D, 'a|b|c');
  SetBlock(D, 0, 0, 2, 1);
  EdIndentBlock(D, 1);
  Check('Ctrl+K I (decaler)', DocText(D) = ' a| b| c', DocText(D));
  { touches WordStar }
  SetDocText(D, 'mot1 mot2 mot3');
  E.What := evKey; E.Shift := 0; E.Dbl := False;
  E.Key := 6;  { Ctrl+F : mot suivant }
  Dummy := Ord(EditKey(W, E));
  Check('Ctrl+F (mot suivant)', Docs[D].CC = 5, 'colonne ' + IStr(Docs[D].CC));
  E.Key := 11; Dummy := Ord(EditKey(W, E));
  E.Key := Ord('T'); Dummy := Ord(EditKey(W, E));
  Check('Ctrl+K T (marquer le mot)', HasBlock(D) And (Docs[D].BBC = 5) And (Docs[D].BEC = 9), IStr(Docs[D].BBC) + '-' + IStr(Docs[D].BEC));
  E.Key := 25; Dummy := Ord(EditKey(W, E));
  Check('Ctrl+Y (supprimer la ligne)', DocText(D) = '', DocText(D));
  Ok := DoUndo(D);
  Check('Annuler Ctrl+Y', DocText(D) = 'mot1 mot2 mot3', DocText(D));
  { recherche }
  SetDocText(D, 'Begin|  WriteLn(x);|  writeln(xy);|End.');
  FindStr := 'writeln'; FindCase := False; FindWhole := False; FindRegex := False; FindBack := False;
  FindBlock := False; FindEntire := False;
  Check('Chercher (sans la casse)', SearchDoc(D, 0, 0, False, FL, FC, Len) And (FL = 1) And (FC = 2), IStr(FL) + ':' + IStr(FC));
  FindCase := True;
  Check('Chercher (avec la casse)', SearchDoc(D, 0, 0, False, FL, FC, Len) And (FL = 2), IStr(FL));
  FindCase := False; FindStr := 'x'; FindWhole := True;
  Check('Mots entiers', SearchDoc(D, 1, 11, False, FL, FC, Len) = False, IStr(FL) + ':' + IStr(FC));
  FindWhole := False;
  Check('Chercher en arriere', SearchDoc(D, 3, 0, True, FL, FC, Len) And (FL = 2) And (FC = 10), IStr(FL) + ':' + IStr(FC));
  FindRegex := True; FindStr := '^ *[a-z]+\(x+\);$';
  Ok := RxCompile(FindStr, True);
  Check('Expression reguliere (compilation)', Ok, RxErr);
  Check('Expression reguliere (recherche)', SearchDoc(D, 0, 0, False, FL, FC, Len) And (FL = 1) And (Len = 13),
        IStr(FL) + ':' + IStr(FC) + ' long ' + IStr(Len));
  Ok := RxCompile('[0-9]+', True);
  Check('Expression reguliere [0-9]+', (RxFind('abc 1234 x', 1, Len) = 5) And (Len = 4), IStr(Len));
  Ok := RxCompile('a.c', True);
  Check('Expression reguliere a.c', RxFind('xxABCxx', 1, Len) = 3, '');
  Ok := Not RxCompile('[abc', True);
  Check('Expression reguliere incorrecte', Ok, '');
  FindRegex := False;
  { remplacer tout }
  SetDocText(D, 'a := a + 1;|b := a;');
  FindStr := 'a'; ReplStr := 'alpha'; FindWhole := True; FindPrompt := False; FindEntire := True;
  LastSearch := 2;
  Docs[D].CL := 0; Docs[D].CC := 0;
  { Tout changer : boucle de DoReplace sans la boite }
  N := 0;
  While SearchDoc(D, Docs[D].CL, Docs[D].CC, False, FL, FC, Len) Do
  Begin
    If DelText(D, FL, FC, FL, FC + Len) Then If InsStr(D, FL, FC, ReplStr, False) Then Inc(N);
    Docs[D].CL := FL; Docs[D].CC := FC + Length(ReplStr);
  End;
  Check('Remplacer tout (mots entiers)', (N = 3) And (DocText(D) = 'alpha := alpha + 1;|b := alpha;'), DocText(D));
  FindWhole := False;
  { coloration syntaxique }
  St := 0;
  ColorLine('Begin { c } x := ''s''; End;', St);
  Check('Coloration (mot reserve, commentaire, chaine)', (LAttr[1] = Pal[clSynReserved]) And (LAttr[7] = Pal[clSynComment]) And
        (LAttr[18] = Pal[clSynString]) And (St = 0), IStr(LAttr[1]) + ' ' + IStr(LAttr[7]) + ' ' + IStr(LAttr[18]));
  St := 0;
  ColorLine('x := 1; { ouvert', St);
  Check('Coloration (commentaire sur plusieurs lignes)', St = 1, IStr(St));
  { tabulations }
  Check('Tabulations developpees', ExpandTabs('a'#9'b', 8) = 'a       b', ExpandTabs('a'#9'b', 8));
  Check('Remplissage optimal', CompressLead('                x', 8) = #9#9'x', '');
  { lecture et ecriture }
  SetDocText(D, 'ligne 1||ligne 3');
  Docs[D].FileName := TempDir + 'BP$$T.PAS';
  OptUseTabs := False; OptBackup := False;
  Ok := DocSave(D);
  TxInit(T);
  K := LoadText(TempDir + 'BP$$T.PAS', T);
  Check('Enregistrer puis relire', Ok And (K = 0) And (T.N = 3) And (TxGet(T, 2) = 'ligne 3'), IStr(T.N));
  TxClear(T);
  EraseFile(TempDir + 'BP$$T.PAS');
  Docs[D].Modified := False;
  Ok := CloseWin(W);
  Check('Fermer la fenetre', Ok And Not Docs[D].Used, '');
End;

Procedure TestEvaluator;
Var Ok : Boolean; R : String; D, W : LongInt;
Begin
  R := Evaluate('($FF + 1) * 2', Ok);
  Check('Evaluer ($FF + 1) * 2', Ok And (R = '512'), R);
  R := Evaluate('Chr(65) + ''BC''', Ok);
  Check('Evaluer Chr(65) + ''BC''', Ok And (R = '''ABC'''), R);
  R := Evaluate('Sqrt(16)', Ok);
  Check('Evaluer Sqrt(16)', Ok And (R = '4.0'), R);
  R := Evaluate('17 Div 5 + 17 Mod 5', Ok);
  Check('Evaluer Div et Mod', Ok And (R = '5'), R);
  R := Evaluate('(3 > 2) And Not False', Ok);
  Check('Evaluer booleens', Ok And (R = 'True'), R);
  R := Evaluate('255,H', Ok);
  Check('Evaluer ,H', Ok And (R = '$FF'), R);
  R := Evaluate('10 Div 0', Ok);
  Check('Division par zero signalee', Not Ok, R);
  R := Evaluate('1.0E200 * 1.0E200', Ok);
  Check('Debordement reel signale', Not Ok, R);
  R := Evaluate('Compteur + 1', Ok);
  Check('Variable inconnue signalee', Not Ok, R);
  R := Evaluate('SizeOf(LongInt) + High(Byte)', Ok);
  Check('Evaluer SizeOf et High', Ok And (R = '259'), R);
  { constante du source actif }
  D := NewDoc;
  W := WinOfDoc(D);
  SetDocText(D, 'Program X;|Const|  Taille = 40;|  Double = Taille * 2;|Begin|End.');
  R := Evaluate('Double + 1', Ok);
  Check('Evaluer une constante du source', Ok And (R = '81'), R);
  Docs[D].Modified := False;
  Dummy := Ord(CloseWin(W));
End;

Procedure TestHelp;
Var T, K, Bad, N : LongInt; Miss : String;
Begin
  Bad := 0; N := 0; Miss := '';
  For T := 0 To NTopic - 1 Do
  Begin
    HelpTopic := T;
    CollectLinks;
    For K := 0 To NHLink - 1 Do
    Begin
      Inc(N);
      If FindTopic(HLinkId[K]) < 0 Then
      Begin
        Inc(Bad);
        If Length(Miss) < 150 Then Miss := Miss + HTopId[T] + '->' + HLinkId[K] + ' ';
      End;
    End;
  End;
  HelpTopic := -1;
  Check('Aide : ' + IStr(NTopic) + ' rubriques, ' + IStr(N) + ' liens valides', Bad = 0, IStr(Bad) + ' lien(s) absent(s) : ' + Miss);
  Bad := 0;
  For K := 0 To NMI - 1 Do
    If (MIHelp[K] <> '') And (FindTopic(MIHelp[K]) < 0) Then
    Begin
      Inc(Bad);
      Log('  rubrique du menu absente : ' + MIHelp[K]);
    End;
  Check('Aide : rubriques des menus', Bad = 0, '');
  Check('Ctrl+F1 sur WriteLn', FindTopic('WRITELN') >= 0, '');
  Check('Ctrl+F1 sur Until (mot-cle)', FindTopic('UNTIL') >= 0, '');
End;

Procedure WriteTestFile(N, Lines : String);
Var F : Text; P : LongInt;
Begin
  Assign(F, N);
  {$I-} Rewrite(F); {$I+}
  If IOResult <> 0 Then Exit;
  Lines := Lines + '|';
  While Lines <> '' Do
  Begin
    P := Pos('|', Lines);
    WriteLn(F, Copy(Lines, 1, P - 1));
    Delete(Lines, 1, P);
  End;
  Close(F);
End;

Function FileText(N : String) : String;
Var F : Text; S, R : String;
Begin
  R := '';
  Assign(F, N);
  {$I-} Reset(F); {$I+}
  If IOResult = 0 Then
  Begin
    While Not EOF(F) Do
    Begin
      ReadLn(F, S);
      If R <> '' Then R := R + '|';
      R := Copy(R + S, 1, 200);
    End;
    Close(F);
  End;
  FileText := R;
End;

Procedure TestCompile;
Var Src, Src2 : String; D, W, Rc, Code : LongInt; Ok : Boolean;
Begin
  Log('Compilateur : ' + CompilerPath);
  If Not FileExists(CompilerPath) Then
  Begin
    Check('Compilateur present', False, CompilerPath);
    Exit;
  End;
  { programme correct, ouvert dans l'editeur (non enregistre ensuite) }
  Src := TempDir + 'BPT1.PAS';
  WriteTestFile(Src, 'Program BpT1;|Var I, S : LongInt;|Begin|  S := 0;|  For I := 1 To 10 Do S := S + I;|' +
                     '  WriteLn(''Somme='', S);|End.');
  D := OpenFile(Src, 0);
  Check('Ouvrir le source d''essai', D > 0, Src);
  If D <= 0 Then Exit;
  W := WinOfDoc(D);
  { modification dans l'editeur seulement : c'est elle qui est compilee }
  Docs[D].CL := 4; Docs[D].CC := 32;
  EdTypeChar(D, '*');
  EdTypeChar(D, '2');
  Check('Source modifie dans l''editeur', Pos('I*2;', DLine(D, 4)) > 0, DLine(D, 4));
  ActivateWin(W);
  Ok := DoCompile;
  Check('Compiler un programme correct', Ok And LastOk And FileExists(LastExe),
        LastErrText + ' (ligne ' + IStr(LastErrLine) + ')');
  If Ok Then
  Begin
    Check('Lignes analysees (sans la ligne des directives)', MaxI(0, LastLines - DirOffset) = 7, IStr(LastLines));
    SetArgs(LastExe, '');
    Code := RunCapture(LastExe, TempDir + 'BP$$$.RUN', False, Rc);
    Check('Executer le programme (sortie)', (Code = 0) And (FileText(TempDir + 'BP$$$.RUN') = 'Somme=110'),
          'code ' + IStr(Code) + ' sortie "' + FileText(TempDir + 'BP$$$.RUN') + '"');
    EraseFile(TempDir + 'BP$$$.RUN');
    Check('Make : programme a jour', UpToDate(Src, D, False), '');
    EdTypeChar(D, ' ');
    Check('Make : modification detectee', Not UpToDate(Src, D, False), '');
    EraseFile(LastExe);
  End;
  Docs[D].Modified := False;
  Dummy := Ord(CloseWin(W));
  { Grep : lignes FICHIER:LIGNE:texte dans la fenetre Messages }
  If (GrepPath <> '') And (UpStr(NameOf(GrepPath)) = 'GREP.EXE') Then
  Begin
    SetArgs(GrepPath, '-n -H -i somme ' + Src);
    Code := RunCapture(GrepPath, TempDir + 'BP$$$.GRP', False, Rc);
    CaptureToMessages(TempDir + 'BP$$$.GRP', 'Grep');
    Check('Grep : ligne trouvee dans Messages', (MsgN >= 2) And (MsgLine[1] = 6) And (UpStr(MsgFile[1]) = UpStr(Src)),
          IStr(MsgN) + ' message(s), ' + Copy(MsgText[MsgN - 1], 1, 60));
  End;
  EraseFile(Src);
  { programme avec une erreur volontaire : identificateur inconnu ligne 4 }
  Src2 := TempDir + 'BPT2.PAS';
  WriteTestFile(Src2, 'Program BpT2;|Var I : LongInt;|Begin|  I := Inconnu + 1;|  WriteLn(I);|End.');
  D := OpenFile(Src2, 0);
  If D <= 0 Then Exit;
  W := WinOfDoc(D);
  ActivateWin(W);
  Ok := DoCompile;
  Check('Erreur detectee', (Not Ok) And (LastErrs > 0), LastErrText);
  Check('Ligne de l''erreur (4)', LastErrLine = 4, IStr(LastErrLine));
  Check('Colonne de l''erreur (8)', LastErrCol + 1 = 8, IStr(LastErrCol + 1));
  Check('Curseur sur l''erreur', (ActiveDoc = D) And (Docs[D].CL = 3) And (Docs[D].CC = 7) And (Docs[D].ErrLine = 3),
        IStr(Docs[D].CL + 1) + ':' + IStr(Docs[D].CC + 1));
  Check('Message en rouge sur la ligne d''etat', StatusErr <> '', StatusErr);
  Log('  message : ' + StatusErr);
  Docs[D].Modified := False;
  Dummy := Ord(CloseWin(W));
  EraseFile(Src2);
End;

{ ligne I d'un navigateur contient-elle T (majuscules) ? }
Function BwHas(W : LongInt; T : String) : LongInt;
Var I : LongInt;
Begin
  BwHas := -1;
  For I := 0 To BwN[W] - 1 Do
    If Pos(T, UpStr(TxGet(BwT[W], I))) > 0 Then
    Begin
      BwHas := I;
      Exit;
    End;
End;

{ fenetre du navigateur de genre K (la plus recente) }
Function BrWinOf(K : LongInt) : LongInt;
Var I, W : LongInt;
Begin
  BrWinOf := -1;
  For I := NZ - 1 DownTo 0 Do
  Begin
    W := ZOrd[I];
    If (Wins[W].Kind = wkBrowse) And (BwKind[W] = K) Then
    Begin
      BrWinOf := W;
      Exit;
    End;
  End;
End;

Function BrCountWins : LongInt;
Var W, N : LongInt;
Begin
  N := 0;
  For W := 0 To MaxWin - 1 Do
    If Wins[W].Used And (Wins[W].Kind = wkBrowse) Then Inc(N);
  BrCountWins := N;
End;

{ navigateur d'objets : un projet a une unite, des objets, l'heritage,
  les references croisees, le bureau }
Procedure TestBrowser;
Var U, P, Dk, T : String; W, W2, S, I, D, Ok, Code, Rc, OldDesk : LongInt; Okb, OldSave : Boolean;
    F : Text; NB : LongInt;
Begin
  U := TempDir + 'BPTFORM.PAS';
  P := TempDir + 'BPTDESS.PAS';
  WriteTestFile(U, 'Unit BptForm;|Interface|Type|  PForme = ^TForme;|  TForme = Object|    X, Y : LongInt;|' +
                   '    Constructor Init(AX, AY : LongInt);|    Function Aire : LongInt; Virtual;|  End;');
  { la suite de l'unite (WriteTestFile prend une seule chaine de 255 caracteres au plus) }
  Assign(F, U);
  {$I-} Append(F); {$I+}
  If IOResult = 0 Then
  Begin
    WriteLn(F, '  PCercle = ^TCercle;');
    WriteLn(F, '  TCercle = Object(TForme)');
    WriteLn(F, '    Rayon : LongInt;');
    WriteLn(F, '    Constructor Init(AX, AY, R : LongInt);');
    WriteLn(F, '    Function Aire : LongInt; Virtual;');
    WriteLn(F, '  End;');
    WriteLn(F, '  TCarre = Object(TForme)');
    WriteLn(F, '    Cote : LongInt;');
    WriteLn(F, '    Function Aire : LongInt; Virtual;');
    WriteLn(F, '  End;');
    WriteLn(F, 'Var Compteur : LongInt;');
    WriteLn(F, 'Implementation');
    WriteLn(F, 'Const Facteur = 3;');
    WriteLn(F, 'Constructor TForme.Init(AX, AY : LongInt);');
    WriteLn(F, 'Begin');
    WriteLn(F, '  X := AX; Y := AY; Inc(Compteur);');
    WriteLn(F, 'End;');
    WriteLn(F, 'Function TForme.Aire : LongInt;');
    WriteLn(F, 'Begin');
    WriteLn(F, '  Aire := 0;');
    WriteLn(F, 'End;');
    WriteLn(F, 'Constructor TCercle.Init(AX, AY, R : LongInt);');
    WriteLn(F, 'Begin');
    WriteLn(F, '  Inherited Init(AX, AY);');
    WriteLn(F, '  Rayon := R;');
    WriteLn(F, 'End;');
    WriteLn(F, 'Function TCercle.Aire : LongInt;');
    WriteLn(F, 'Begin');
    WriteLn(F, '  Aire := Facteur * Rayon * Rayon;');
    WriteLn(F, 'End;');
    WriteLn(F, 'Function TCarre.Aire : LongInt;');
    WriteLn(F, 'Begin');
    WriteLn(F, '  Aire := Cote * Cote;');
    WriteLn(F, 'End;');
    WriteLn(F, 'Begin');
    WriteLn(F, '  Compteur := 0;');
    WriteLn(F, 'End.');
    Close(F);
  End;
  { programme : Rayon ligne 8, Cote ligne 9, Compteur ligne 10 }
  WriteTestFile(P, 'Program BptDess;|Uses BptForm;|Var|  C : PCercle;|  K : TCarre;|' +
                   'Begin|  New(C, Init(1, 2, 3));|  WriteLn(''Aire='', C^.Aire, '' Rayon='', C^.Rayon);|' +
                   '  K.Init(0, 0); K.Cote := 4;|  WriteLn(''Carre='', K.Aire, '' Formes='', BptForm.Compteur);|End.');

  { compilation d'un programme a unite par OS2PC }
  If FileExists(CompilerPath) Then
  Begin
    D := OpenFile(P, 0);
    Check('Ouvrir le programme a unite', D > 0, P);
    If D > 0 Then
    Begin
      ActivateWin(WinOfDoc(D));
      Okb := DoCompile;
      Check('Compiler un programme avec une unite', Okb And LastOk And FileExists(LastExe),
            LastErrText + ' (ligne ' + IStr(LastErrLine) + ')');
      If Okb Then
      Begin
        SetArgs(LastExe, '');
        Code := RunCapture(LastExe, TempDir + 'BP$$$.RUN', False, Rc);
        T := FileText(TempDir + 'BP$$$.RUN');
        Check('Executer le programme a unite', (Code = 0) And (Pos('Aire=27 Rayon=3', T) > 0) And (Pos('Carre=16 Formes=2', T) > 0),
              'code ' + IStr(Code) + ' sortie "' + T + '"');
        EraseFile(TempDir + 'BP$$$.RUN');
        EraseFile(LastExe);
        EraseFile(ChangeExt(LastExe, '.MAP'));
      End;
      { erreur dans l'unite (texte de l'editeur) : message sur l'unite }
      Okb := False;
      I := OpenFile(U, 0);
      If I > 0 Then
      Begin
        W := 0;
        While (W < DN(I)) And (Pos('Cote * Cote', DLine(I, W)) = 0) Do Inc(W);
        If W < DN(I) Then
        Begin
          Docs[I].CL := W; Docs[I].CC := 18;
          EdTypeChar(I, 't');
          ActivateWin(WinOfDoc(D));
          Okb := DoCompile;
          Check('Erreur dans l''unite : fichier et ligne', (Not Okb) And (UpStr(NameOf(LastErrFile)) = 'BPTFORM.PAS') And
                (LastErrLine = W + 1), NameOf(LastErrFile) + '(' + IStr(LastErrLine) + ') attendu ' + IStr(W + 1) + ' : ' + LastErrText);
          Check('Erreur dans l''unite : curseur dans l''unite', (ActiveDoc = I) And (Docs[I].CL = W), IStr(ActiveDoc));
        End;
        Docs[I].Modified := False;
        Dummy := Ord(CloseWin(WinOfDoc(I)));
      End;
      Docs[D].Modified := False;
      Dummy := Ord(CloseWin(WinOfDoc(D)));
    End;
  End;

  { analyse du projet }
  PrimaryFile := P;
  Okb := BrEnsure;
  Check('Navigateur : analyse du projet', Okb And BReady, '');
  If Not (Okb And BReady) Then
  Begin
    PrimaryFile := '';
    Exit;
  End;
  Log('  ' + IStr(BNFile - 1) + ' fichiers, ' + IStr(BLines) + ' lignes, ' + IStr(BNSym) + ' symboles, ' +
      IStr(BNRef) + ' references');
  Check('Navigateur : deux fichiers sources', BNFile - 1 = 2, IStr(BNFile - 1));

  { Objets : TForme, puis TCercle et TCarre sous lui }
  BrOpenList(bkObjects);
  W := BrWinOf(bkObjects);
  Check('Objets : fenetre ouverte', W >= 0, '');
  If W >= 0 Then
  Begin
    I := BwHas(W, 'TFORME');
    Check('Objets : TForme, racine', (I >= 0) And (Copy(TxGet(BwT[W], I), 1, 1) <> #195), IStr(I));
    Check('Objets : TCercle et TCarre heritent de TForme', (BwHas(W, 'TCERCLE') > I) And (BwHas(W, 'TCARRE') > I) And
          (Pos(#196, TxGet(BwT[W], BwHas(W, 'TCERCLE'))) > 0), IStr(BwN[W]) + ' lignes');
  End;

  { Unites : le programme, BptForm, System }
  BrOpenList(bkUnits);
  W := BrWinOf(bkUnits);
  Check('Unites : BptDess, BptForm et System', (W >= 0) And (BwHas(W, 'BPTDESS') >= 0) And (BwHas(W, 'BPTFORM') >= 0) And
        (BwHas(W, 'SYSTEM') >= 0), '');
  If W >= 0 Then
  Begin
    { Entree sur BptForm : symbole de l'unite, volet Dependances }
    Wins[W].Sel := BwHas(W, 'BPTFORM');
    BrEnter(W, Wins[W].Sel);
    W2 := ActiveWin;
    Check('Unite BptForm : interface puis implementation', (W2 >= 0) And (Wins[W2].Kind = wkBrowse) And
          (BwHas(W2, 'COMPTEUR') >= 0) And (BwHas(W2, 'IMPLEMENTATION') > BwHas(W2, 'COMPTEUR')), '');
    If (W2 >= 0) And (Wins[W2].Kind = wkBrowse) Then
    Begin
      BrSetPane(W2, 1);
      Check('Unite BptForm : utilisee par BptDess', (BwPane[W2] = 1) And (BwHas(W2, 'BPTDESS') >= 0), '');
      BrBack(W2);
    End;
  End;

  { Globaux : TCercle, Compteur }
  BrOpenList(bkGlobals);
  W := BrWinOf(bkGlobals);
  Check('Globaux : TCercle et Compteur', (W >= 0) And (BwHas(W, 'TCERCLE') >= 0) And (BwHas(W, 'COMPTEUR') >= 0), '');

  { symbole TCercle : portee, heritage }
  S := BrFindKey('TCercle', 'BptForm', skObject);
  Check('Symbole TCercle trouve', S > 0, '');
  If S > 0 Then
  Begin
    BrBrowseSym(-1, S);
    W := ActiveWin;
    Check('TCercle : volet Portee (Rayon, Aire, Init)', (W >= 0) And (Wins[W].Kind = wkBrowse) And (BwPane[W] = 0) And
          (BwHas(W, 'RAYON') >= 0) And (BwHas(W, 'AIRE') >= 0) And (BwHas(W, 'INIT') >= 0), '');
    If (W >= 0) And (Wins[W].Kind = wkBrowse) Then
    Begin
      BrSetPane(W, 1);
      Check('TCercle : volet Heritage (TForme)', (BwPane[W] = 1) And (BwHas(W, 'TFORME') >= 0) And
            (BwHas(W, 'TFORME') < BwHas(W, 'TCERCLE')), '');
    End;
  End;

  { references croisees : Compteur (declaration, Inc, Compteur := 0 de l'unite, BptForm.Compteur) }
  S := BrFindKey('Compteur', 'BptForm', skVar);
  Check('Symbole Compteur trouve', S > 0, '');
  If S > 0 Then
  Begin
    Check('Compteur : 4 references', BSym(S)^.RefCnt = 4, IStr(BSym(S)^.RefCnt));
    BrBrowseSym(-1, S);
    W := ActiveWin;
    If (W >= 0) And (Wins[W].Kind = wkBrowse) Then
    Begin
      BrSetPane(W, 2);
      I := BwHas(W, 'BPTDESS.PAS(10)');
      Check('Compteur : reference BPTDESS.PAS(10)', (BwPane[W] = 2) And (I >= 0), IStr(BwN[W]) + ' lignes');
      If I >= 0 Then
      Begin
        { Ctrl+Entree : le source, a la ligne et sur le nom }
        BrGoSource(W, I, False);
        D := ActiveDoc;
        Check('Aller au source de la reference', (D > 0) And (UpStr(NameOf(Docs[D].FileName)) = 'BPTDESS.PAS') And
              (Docs[D].CL = 9) And (Copy(DLine(D, 9), Docs[D].CC + 1, 8) = 'Compteur'),
              IStr(Docs[D].CL + 1) + ':' + IStr(Docs[D].CC + 1));
      End;
    End;
  End;
  { Rayon : champ de TCercle, reference dans le programme (C^.Rayon) }
  S := BrFindKey('Rayon', 'TCercle', skField);
  If S > 0 Then I := BSym(S)^.RefCnt Else I := 0;
  Check('Rayon : champ de TCercle, 5 references', I = 5, IStr(I));

  { Parcourir le symbole sous le curseur dans l'editeur : K.Cote }
  D := DocOfFile(FullPath(P));
  If D > 0 Then
  Begin
    ActivateWin(WinOfDoc(D));
    GotoPos(D, 8, 18);
    BrowseAtCursor;
    W := ActiveWin;
    Check('Parcourir le symbole au curseur (Cote)', (W >= 0) And (Wins[W].Kind = wkBrowse) And (BwKind[W] = bkSymbol) And
          (UpStr(BSymName(BwSym[W])) = 'COTE'), '');
  End;

  { bureau : les navigateurs sont enregistres puis rouverts }
  OldDesk := PrefDeskFile;
  PrefDeskFile := 1;
  Dk := DeskName;
  NB := BrCountWins;
  SaveDesktop;
  T := FileText(Dk);
  Check('Bureau : navigateurs enregistres', (NB > 0) And (Pos('Browse=1|', T) > 0) And (Pos('Browse=4|Compteur|BptForm|', T) > 0),
        IStr(NB) + ' navigateur(s)');
  For W := 0 To MaxWin - 1 Do
    If Wins[W].Used And (Wins[W].Kind = wkBrowse) Then
    Begin
      BwFreeAll(W);
      CloseWinRaw(W);
    End;
  CloseAll;
  BReady := False;
  LoadDesktop;
  BrDeskRestore;
  Check('Bureau : navigateurs rouverts', BrCountWins = NB, IStr(BrCountWins) + ' / ' + IStr(NB));
  Check('Bureau : source rouvert', DocOfFile(FullPath(P)) > 0, '');
  EraseFile(Dk);
  PrefDeskFile := OldDesk;

  { fin : fenetres fermees, fichiers effaces }
  For W := 0 To MaxWin - 1 Do
    If Wins[W].Used And (Wins[W].Kind = wkBrowse) Then
    Begin
      BwFreeAll(W);
      CloseWinRaw(W);
    End;
  For D := 1 To MaxDoc - 1 Do
    If Docs[D].Used Then Docs[D].Modified := False;
  CloseAll;
  PrimaryFile := '';
  EraseFile(U); EraseFile(P);
  EraseFile(ChangeExt(U, '.TPU')); EraseFile(ChangeExt(U, '.OBJ'));
End;

{ cible -CD (demande 255) : OS2PC.EXE compile un programme MS-DOS 16 bits
  qui utilise une unite de son repertoire (le source temporaire est dans
  TempDir : -U recoit le repertoire du source) ; MZ en tete du fichier ;
  une erreur dans l'unite est rapportee a son fichier et a sa ligne }
Procedure TestCibleCD;
Var Old : LongInt; Okb : Boolean; P, U, E : String; F : File; Hd : Array[0..1] Of Byte;
Begin
  P := TempDir + 'BPTCD.PAS';
  U := TempDir + 'BPTCDU.PAS';
  WriteTestFile(U, 'Unit BptCdU;|Interface|Function Twice(N : Integer) : Integer;|Implementation|' +
                   'Function Twice(N : Integer) : Integer;|Begin|  Twice := N * 2;|End;|End.');
  WriteTestFile(P, 'Program BptCd;|Uses Crt, BptCdU;|Begin|  WriteLn(Twice(21));|End.');
  Old := TargetKind;
  TargetKind := 2;
  Okb := CompileFile(P, -1, False);
  E := LastExe;
  Hd[0] := 0; Hd[1] := 0;
  If Okb Then
  Begin
    Assign(F, E);
    {$I-} Reset(F, 1); {$I+}
    If IOResult = 0 Then
    Begin
      BlockRead(F, Hd, 2);
      Close(F);
    End;
  End;
  Check('Cible -CD : programme MS-DOS avec une unite', Okb And (Hd[0] = Ord('M')) And (Hd[1] = Ord('Z')), LastErrText);
  EraseFile(E);
  Check('Cible -CD : sans recouvrement, ligne Recouvrement absent', Okb And (LastOvr = ''), LastOvr);
  { unite en recouvrement : Information montre le .OVR et sa taille (demande 265) }
  WriteTestFile(U, 'Unit BptCdU;|{$O+,F+}|Interface|Function Twice(N : Integer) : Integer;|Implementation|' +
                   'Function Twice(N : Integer) : Integer;|Begin|  Twice := N * 2;|End;|End.');
  WriteTestFile(P, 'Program BptCd;|{$F+}|Uses Overlay, Crt, BptCdU;|{$O BptCdU}|Begin|' +
                   '  OvrInit(''BPTCD.OVR'');|  WriteLn(Twice(21));|End.');
  Okb := CompileFile(P, -1, False);
  E := LastExe;
  Check('Cible -CD : recouvrement BPTCD.OVR et sa taille', Okb And (UpStr(NameOf(LastOvr)) = 'BPTCD.OVR') And
        (LastOvrSize > 0) And (LastOvrSize = FileSizeOf(LastOvr)), LastErrText + ' ' + LastOvr + ' ' + IStr(LastOvrSize));
  If LastOvr <> '' Then EraseFile(LastOvr);
  EraseFile(E);
  { erreur dans l'unite : fichier et ligne de l'unite }
  WriteTestFile(U, 'Unit BptCdU;|Interface|Function Twice(N : Integer) : Integer;|Implementation|' +
                   'Function Twice(N : Integer) : Integer;|Begin|  Twice := N * Inconnu;|End;|End.');
  Okb := CompileFile(P, -1, False);
  TargetKind := Old;
  Check('Cible -CD : erreur dans l''unite (fichier et ligne)', (Not Okb) And (LastErrLine = 7) And
        (UpStr(NameOf(LastErrFile)) = 'BPTCDU.PAS'), NameOf(LastErrFile) + ' ' + IStr(LastErrLine) + ' ' + LastErrText);
  EraseFile(P); EraseFile(U);
End;

{ cibles Linux (demande 238) : -CLINUX32 et -CLINUX64 donnent un ELF
  (classe 1 ou 2 : octet 4 de l'en-tete) sans extension, que le noyau
  lance par ELFRUN ; sa sortie est celle du programme }
Procedure TestCibleLinux;
Var Old, K, Rc, Code, Got : LongInt; Okb : Boolean; P : String; F : File; Hd : Array[0..7] Of Byte;
Begin
  P := TempDir + 'BPTL.PAS';
  WriteTestFile(P, 'Program BptL;|Var I, S : LongInt;|Begin|  S := 0;|  For I := 1 To 10 Do S := S + I;|' +
                   '  {$IFDEF LINUX} WriteLn(''Linux='', S); {$ENDIF}|End.');
  Old := TargetKind;
  For K := 6 To 7 Do
  Begin
    TargetKind := K;
    Okb := CompileFile(P, -1, False);
    Check('Cible ' + TargetName(K) + ' : compilation', Okb And LastOk And FileExists(LastExe) And
          (Pos('.', NameOf(LastExe)) = 0), LastErrText + ' ' + LastExe);
    If Okb Then
    Begin
      FillChar(Hd, SizeOf(Hd), 0);
      Got := 0;
      Assign(F, LastExe);
      FileMode := 0;
      {$I-} Reset(F, 1); {$I+}
      FileMode := 2;
      If IOResult = 0 Then
      Begin
        {$I-} BlockRead(F, Hd, 8, Got); {$I+}
        Close(F);
      End;
      Check('Cible ' + TargetName(K) + ' : en-tete ELF', (Got = 8) And (Hd[0] = $7F) And (Hd[1] = Ord('E')) And
            (Hd[4] = K - 5), IStr(Hd[0]) + ' ' + IStr(Hd[4]));
      SetArgs(LastExe, '');
      Code := RunCapture(LastExe, TempDir + 'BP$$$.RUN', False, Rc);
      Check('Cible ' + TargetName(K) + ' : ex'#130'cution (ELFRUN)', (Code = 0) And
            (FileText(TempDir + 'BP$$$.RUN') = 'Linux=55'),
            'code ' + IStr(Code) + ' sortie "' + FileText(TempDir + 'BP$$$.RUN') + '"');
      EraseFile(TempDir + 'BP$$$.RUN');
      EraseFile(LastExe);
    End;
  End;
  TargetKind := Old;
  EraseFile(P);
End;

{ cible macOS (demande 242) : -CMACOS64 donne un Mach-O 64 bits (MH_MAGIC_64
  FEEDFACFh, CPU_TYPE_X86_64 01000007h, MH_EXECUTE) sans extension ;
  MACHORUN.EXE (s'il est present) l'execute ; sa sortie est celle du
  programme }
Procedure TestCibleMac;
Var Old, Rc, Code, Got : LongInt; Okb : Boolean; P, M : String; F : File; Hd : Array[0..15] Of Byte;
Begin
  P := TempDir + 'BPTM.PAS';
  WriteTestFile(P, 'Program BptM;|Var I, S : LongInt;|Begin|  S := 0;|  For I := 1 To 10 Do S := S + I;|' +
                   '  {$IFDEF DARWIN} WriteLn(''macOS='', S); {$ENDIF}|  {$IFDEF LINUX} WriteLn(''Linux''); {$ENDIF}|End.');
  Old := TargetKind;
  TargetKind := 8;
  Okb := CompileFile(P, -1, False);
  Check('Cible macOS 64 bits : compilation', Okb And LastOk And FileExists(LastExe) And
        (Pos('.', NameOf(LastExe)) = 0), LastErrText + ' ' + LastExe);
  Check('Cible macOS 64 bits : argument -CMACOS64', Pos('-CMACOS64', CompilerArgs(False)) > 0, CompilerArgs(False));
  If Okb Then
  Begin
    FillChar(Hd, SizeOf(Hd), 0);
    Got := 0;
    Assign(F, LastExe);
    FileMode := 0;
    {$I-} Reset(F, 1); {$I+}
    FileMode := 2;
    If IOResult = 0 Then
    Begin
      {$I-} BlockRead(F, Hd, 16, Got); {$I+}
      Close(F);
    End;
    Check('Cible macOS 64 bits : en-tete Mach-O', (Got = 16) And (Hd[0] = $CF) And (Hd[1] = $FA) And
          (Hd[2] = $ED) And (Hd[3] = $FE) And (Hd[4] = 7) And (Hd[7] = 1) And (Hd[12] = 2),
          IStr(Hd[0]) + ' ' + IStr(Hd[4]) + ' ' + IStr(Hd[12]));
    M := MachoRunPath;
    If M = '' Then Log('Cible macOS 64 bits : MACHORUN.EXE absent, execution non essayee')
    Else
    Begin
      SetArgs(M, LastExe);
      Code := RunCapture(M, TempDir + 'BP$$$.RUN', False, Rc);
      Check('Cible macOS 64 bits : ex'#130'cution (MACHORUN)', (Code = 0) And
            (FileText(TempDir + 'BP$$$.RUN') = 'macOS=55'),
            'code ' + IStr(Code) + ' sortie "' + FileText(TempDir + 'BP$$$.RUN') + '"');
      EraseFile(TempDir + 'BP$$$.RUN');
    End;
    EraseFile(LastExe);
  End;
  TargetKind := Old;
  EraseFile(P);
End;

{ cible macOS ARM (demande 253) : -CMACOSARM64 donne un Mach-O 64 bits
  arm64 (MH_MAGIC_64 FEEDFACFh, CPU_TYPE_ARM64 0100000Ch, MH_EXECUTE,
  MH_PIE) sans extension, signe ad hoc (LC_CODE_SIGNATURE, 1Dh) ;
  MACHORUN.EXE (s'il est present) interprete son code arm64 }
Procedure TestCibleMacArm;
Var Old, Rc, Code, Got, K, Ofs, NCmd : LongInt; Okb, Sig : Boolean; P, M : String; F : File;
    Hd : Array[0..2047] Of Byte;
Begin
  P := TempDir + 'BPTA.PAS';
  WriteTestFile(P, 'Program BptA;|Var I, S : LongInt; R : Real;|Begin|  S := 0;|  For I := 1 To 10 Do S := S + I;|' +
                   '  R := S / 4;|  {$IFDEF CPUAARCH64} WriteLn(''arm64='', S, '' '', R:0:2); {$ENDIF}|' +
                   '  {$IFDEF CPUX86_64} WriteLn(''x86-64''); {$ENDIF}|End.');
  Old := TargetKind;
  TargetKind := 9;
  Okb := CompileFile(P, -1, False);
  Check('Cible macOS ARM : compilation', Okb And LastOk And FileExists(LastExe) And
        (Pos('.', NameOf(LastExe)) = 0), LastErrText + ' ' + LastExe);
  Check('Cible macOS ARM : argument -CMACOSARM64', Pos('-CMACOSARM64', CompilerArgs(False)) > 0, CompilerArgs(False));
  Check('Cible macOS ARM : nom de la cible', TargetName(9) = 'macOS 64 bits ARM', TargetName(9));
  If Okb Then
  Begin
    FillChar(Hd, SizeOf(Hd), 0);
    Got := 0;
    Assign(F, LastExe);
    FileMode := 0;
    {$I-} Reset(F, 1); {$I+}
    FileMode := 2;
    If IOResult = 0 Then
    Begin
      {$I-} BlockRead(F, Hd, 2048, Got); {$I+}
      Close(F);
    End;
    Check('Cible macOS ARM : en-tete Mach-O arm64', (Got = 2048) And (Hd[0] = $CF) And (Hd[1] = $FA) And
          (Hd[2] = $ED) And (Hd[3] = $FE) And (Hd[4] = $0C) And (Hd[7] = 1) And (Hd[12] = 2) And
          (Hd[26] = $20),
          IStr(Hd[0]) + ' ' + IStr(Hd[4]) + ' ' + IStr(Hd[12]) + ' ' + IStr(Hd[26]));
    { commande LC_CODE_SIGNATURE parmi les commandes de chargement }
    Sig := False;
    NCmd := Hd[16] + 256 * Hd[17];
    Ofs := 32;
    K := 0;
    While (K < NCmd) And (Ofs + 8 <= Got) And Not Sig Do
    Begin
      If (Hd[Ofs] = $1D) And (Hd[Ofs + 1] = 0) And (Hd[Ofs + 2] = 0) And (Hd[Ofs + 3] = 0) Then Sig := True;
      If Hd[Ofs + 4] + 256 * Hd[Ofs + 5] = 0 Then K := NCmd;
      Ofs := Ofs + Hd[Ofs + 4] + 256 * Hd[Ofs + 5];
      Inc(K);
    End;
    Check('Cible macOS ARM : signature ad hoc (LC_CODE_SIGNATURE)', Sig, IStr(NCmd) + ' commandes');
    M := MachoRunPath;
    If M = '' Then Log('Cible macOS ARM : MACHORUN.EXE absent, execution non essayee')
    Else
    Begin
      SetArgs(M, LastExe);
      Code := RunCapture(M, TempDir + 'BP$$$.RUN', False, Rc);
      Check('Cible macOS ARM : ex'#130'cution (MACHORUN)', (Code = 0) And
            (FileText(TempDir + 'BP$$$.RUN') = 'arm64=55 13.75'),
            'code ' + IStr(Code) + ' sortie "' + FileText(TempDir + 'BP$$$.RUN') + '"');
      EraseFile(TempDir + 'BP$$$.RUN');
    End;
    EraseFile(LastExe);
  End;
  TargetKind := Old;
  EraseFile(P);
End;

{ cible Android ARM64 (demande 259) : -CANDROID64 donne un ELF 64 bits
  aarch64 (7Fh 'ELF', ELFCLASS64, ET_DYN = PIE, EM_AARCH64 = 183) sans
  extension ; MACHORUN.EXE (s'il est present) interprete son code AArch64
  et ses appels systeme de Linux }
Procedure TestCibleAndroid;
Var Old, Rc, Code, Got : LongInt; Okb : Boolean; P, M : String; F : File;
    Hd : Array[0..63] Of Byte;
Begin
  P := TempDir + 'BPTD.PAS';
  WriteTestFile(P, 'Program BptD;|Var I, S : LongInt; R : Real;|Begin|  S := 0;|  For I := 1 To 10 Do S := S + I;|' +
                   '  R := S / 4;|  {$IFDEF ANDROID} WriteLn(''android='', S, '' '', R:0:2); {$ENDIF}|' +
                   '  {$IFDEF DARWIN} WriteLn(''macos''); {$ENDIF}|End.');
  Old := TargetKind;
  TargetKind := 10;
  Okb := CompileFile(P, -1, False);
  Check('Cible Android ARM64 : compilation', Okb And LastOk And FileExists(LastExe) And
        (Pos('.', NameOf(LastExe)) = 0), LastErrText + ' ' + LastExe);
  Check('Cible Android ARM64 : argument -CANDROID64', Pos('-CANDROID64', CompilerArgs(False)) > 0, CompilerArgs(False));
  Check('Cible Android ARM64 : nom de la cible', TargetName(10) = 'Android ARM64', TargetName(10));
  If Okb Then
  Begin
    FillChar(Hd, SizeOf(Hd), 0);
    Got := 0;
    Assign(F, LastExe);
    FileMode := 0;
    {$I-} Reset(F, 1); {$I+}
    FileMode := 2;
    If IOResult = 0 Then
    Begin
      {$I-} BlockRead(F, Hd, 64, Got); {$I+}
      Close(F);
    End;
    Check('Cible Android ARM64 : en-t'#136'te ELF aarch64 PIE', (Got = 64) And (Hd[0] = $7F) And (Hd[1] = $45) And
          (Hd[2] = $4C) And (Hd[3] = $46) And (Hd[4] = 2) And (Hd[16] = 3) And (Hd[18] = 183),
          IStr(Hd[0]) + ' ' + IStr(Hd[4]) + ' ' + IStr(Hd[16]) + ' ' + IStr(Hd[18]));
    M := MachoRunPath;
    If M = '' Then Log('Cible Android ARM64 : MACHORUN.EXE absent, execution non essayee')
    Else
    Begin
      SetArgs(M, LastExe);
      Code := RunCapture(M, TempDir + 'BP$$$.RUN', False, Rc);
      Check('Cible Android ARM64 : ex'#130'cution (MACHORUN)', (Code = 0) And
            (FileText(TempDir + 'BP$$$.RUN') = 'android=55 13.75'),
            'code ' + IStr(Code) + ' sortie "' + FileText(TempDir + 'BP$$$.RUN') + '"');
      EraseFile(TempDir + 'BP$$$.RUN');
    End;
    EraseFile(LastExe);
  End;
  TargetKind := Old;
  EraseFile(P);
End;

{ Fichier, Telecharger des projets (demande 239) : noms de repertoires,
  adresses, et l'archive zip d'essai ci-dessous (repertoire Demo-main/, un
  fichier en Huffman dynamique, un fichier stocke, un en Huffman fixe ;
  commentaire = empreinte) passee dans l'automate par morceaux de 7
  octets, comme le corps d'une reponse HTTP }
Const
  TestZipN = 712;
  TestZip : Array[0..TestZipN - 1] Of Byte = (
    $50, $4B, $03, $04, $14, $00, $00, $00, $00, $00, $00, $00, $21, $00, $00, $00, $00, $00, $00, 
    $00, $00, $00, $00, $00, $00, $00, $0A, $00, $00, $00, $44, $65, $6D, $6F, $2D, $6D, $61, $69, 
    $6E, $2F, $50, $4B, $03, $04, $14, $00, $00, $00, $08, $00, $00, $00, $21, $00, $79, $FC, $EE, 
    $58, $9C, $00, $00, $00, $AC, $02, $00, $00, $12, $00, $00, $00, $44, $65, $6D, $6F, $2D, $6D, 
    $61, $69, $6E, $2F, $44, $45, $4D, $4F, $2E, $50, $41, $53, $AD, $CD, $3F, $0B, $C2, $30, $10, 
    $05, $F0, $3D, $90, $EF, $70, $5B, $75, $50, $F0, $BF, $D8, $AD, $E8, $D6, $A1, $9B, $F3, $D9, 
    $1C, $35, $A5, $BD, $C8, $A5, $11, $41, $FC, $EE, $26, $BB, $93, $64, $3A, $78, $8F, $F7, $BB, 
    $46, $5C, $27, $38, $C2, $99, $46, $57, $6A, $F5, $06, $F2, $1E, $2D, $18, $82, $CA, $09, $E1, 
    $00, $0D, $FA, $36, $9E, $13, $A0, $B4, $77, $FB, $A4, $54, $3D, $C4, $F5, $34, $C1, $47, $AB, 
    $8A, $3A, $CB, $5A, $01, $5C, $C5, $4E, $54, $F3, $AC, $A8, $6D, $C7, $04, $AB, $38, $18, $08, 
    $84, $18, $C5, $C0, $4D, $02, $83, $C7, $30, $C5, $29, $CA, $C2, $C4, $1F, $C1, $A7, $3E, $8A, 
    $C4, $29, $8B, $09, $85, $57, $31, $2F, $7F, $58, $EB, $8C, $D6, $26, $A3, $B5, $CD, $68, $ED, 
    $32, $5A, $FB, $8C, $D6, $21, $A3, $75, $FC, $DF, $BA, $B0, $59, $6A, $F5, $05, $50, $4B, $03, 
    $04, $14, $00, $00, $00, $00, $00, $00, $00, $21, $00, $38, $A6, $C0, $C1, $25, $00, $00, $00, 
    $25, $00, $00, $00, $17, $00, $00, $00, $44, $65, $6D, $6F, $2D, $6D, $61, $69, $6E, $2F, $44, 
    $4F, $43, $2F, $4C, $49, $53, $45, $5A, $2E, $54, $58, $54, $46, $69, $63, $68, $69, $65, $72, 
    $20, $72, $61, $6E, $67, $65, $20, $74, $65, $6C, $20, $71, $75, $65, $6C, $20, $28, $6D, $65, 
    $74, $68, $6F, $64, $65, $20, $30, $29, $2E, $0D, $0A, $50, $4B, $03, $04, $14, $00, $00, $00, 
    $08, $00, $00, $00, $21, $00, $29, $39, $1A, $14, $09, $00, $00, $00, $1A, $00, $00, $00, $15, 
    $00, $00, $00, $44, $65, $6D, $6F, $2D, $6D, $61, $69, $6E, $2F, $44, $4F, $43, $2F, $41, $42, 
    $43, $2E, $54, $58, $54, $4B, $4C, $4A, $4E, $C4, $86, $78, $B9, $00, $50, $4B, $01, $02, $14, 
    $03, $14, $00, $00, $00, $00, $00, $00, $00, $21, $00, $00, $00, $00, $00, $00, $00, $00, $00, 
    $00, $00, $00, $00, $0A, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $80, $01, $00, 
    $00, $00, $00, $44, $65, $6D, $6F, $2D, $6D, $61, $69, $6E, $2F, $50, $4B, $01, $02, $14, $03, 
    $14, $00, $00, $00, $08, $00, $00, $00, $21, $00, $79, $FC, $EE, $58, $9C, $00, $00, $00, $AC, 
    $02, $00, $00, $12, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $80, $01, $28, $00, 
    $00, $00, $44, $65, $6D, $6F, $2D, $6D, $61, $69, $6E, $2F, $44, $45, $4D, $4F, $2E, $50, $41, 
    $53, $50, $4B, $01, $02, $14, $03, $14, $00, $00, $00, $00, $00, $00, $00, $21, $00, $38, $A6, 
    $C0, $C1, $25, $00, $00, $00, $25, $00, $00, $00, $17, $00, $00, $00, $00, $00, $00, $00, $00, 
    $00, $00, $00, $80, $01, $F4, $00, $00, $00, $44, $65, $6D, $6F, $2D, $6D, $61, $69, $6E, $2F, 
    $44, $4F, $43, $2F, $4C, $49, $53, $45, $5A, $2E, $54, $58, $54, $50, $4B, $01, $02, $14, $03, 
    $14, $00, $00, $00, $08, $00, $00, $00, $21, $00, $29, $39, $1A, $14, $09, $00, $00, $00, $1A, 
    $00, $00, $00, $15, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $80, $01, $4E, $01, 
    $00, $00, $44, $65, $6D, $6F, $2D, $6D, $61, $69, $6E, $2F, $44, $4F, $43, $2F, $41, $42, $43, 
    $2E, $54, $58, $54, $50, $4B, $05, $06, $00, $00, $00, $00, $04, $00, $04, $00, $00, $01, $00, 
    $00, $8A, $01, $00, $00, $28, $00, $30, $31, $32, $33, $34, $35, $36, $37, $38, $39, $61, $62, 
    $63, $64, $65, $66, $30, $31, $32, $33, $34, $35, $36, $37, $38, $39, $61, $62, $63, $64, $65, 
    $66, $30, $31, $32, $33, $34, $35, $36, $37);

Procedure TestProjets;
Var K, N, I : LongInt; D : String;
Begin
  Check('Projets : nom de r'#130'pertoire', PjDirName('Mon projet: v2*') = 'Mon_projet_v2', PjDirName('Mon projet: v2*'));
  Check('Projets : nom r'#130'serv'#130, (PjDirName('con') = 'con_') And (PjDirName('LPT1.TXT') = 'LPT1.TXT_') And
        (PjDirName('..') = 'PROJET'), PjDirName('con') + ' ' + PjDirName('LPT1.TXT') + ' ' + PjDirName('..'));
  Check('Projets : nom court', PjShortName('Projet.Long-Nom') = 'PROJETLO', PjShortName('Projet.Long-Nom'));
  PjLoad;
  Check('Projets : MonsterBook pr'#130'd'#130'fini', (NProj >= 1) And (PjName[0] = 'MonsterBook') And (PjDir[0] = 'CHANTAL') And
        (PjDest(0) = PjDrive + '\SOURCE\CHANTAL\'), PjDest(0));
  Check('Projets : Corail pr'#130'd'#130'fini', (NProj >= 2) And (PjName[1] = 'Corail') And (PjDir[1] = 'CORAIL') And
        (PjDest(1) = PjDrive + '\SOURCE\CORAIL\') And (PjZipUrl(1) = 'https://github.com/gladir/corail/archive/HEAD.zip'), PjDest(1));
  Check('Projets : archive GitHub', PjZipUrl(0) = 'https://github.com/gladir/MonsterBook/archive/HEAD.zip', PjZipUrl(0));
  I := NProj;
  If I < MaxProj Then
  Begin
    PjName[I] := 'Essai'; PjUrl[I] := 'https://github.com/gladir/OS2-0.git'; PjBranch[I] := 'main'; NProj := I + 1;
    Check('Projets : archive d''une branche', PjZipUrl(I) = 'https://github.com/gladir/OS2-0/archive/refs/heads/main.zip', PjZipUrl(I));
    PjUrl[I] := 'git://exemple.org/depot.git';
    Check('Projets : autre d'#130'p'#147't (GIT.EXE)', PjZipUrl(I) = '', PjZipUrl(I));
    NProj := I;
  End;
  Check('Projets : r'#130'pertoire r'#130'serv'#130, PjDirUsed('chantal', -1) And PjDirUsed('Corail', -1) And Not PjDirUsed('Autre', -1), '');
  { archive d'essai }
  DlDest := TempDir + 'BPZTEST\';
  Dummy := DlMakeDirs(DlDest);
  DlAbort := False; DlFail := False; DlErr := ''; DlShow := False;
  DlFiles := 0; DlOutBytes := 0; DlSkip := 0; DlFirstSkip := ''; DlLastDir := ''; DlConsec := 0;
  ZsReset;
  K := 0;
  While K < TestZipN Do
  Begin
    N := MinI(7, TestZipN - K);
    ZsFeed(LongInt(@TestZip[K]), N);
    K := K + N;
  End;
  ZsFinish;
  ZsFreeBufs;
  Check('Projets : archive d'#130'compress'#130'e', (DlFiles = 3) And (DlSkip = 0) And (DlOutBytes = 684 + 37 + 26) And
        (ZsState = 3), IStr(DlFiles) + ' fichiers, ' + IStr(DlOutBytes) + ' octets, ' + IStr(DlSkip) + ' refus ' + DlFirstSkip + ' ' + DlErr);
  Check('Projets : fichiers '#130'crits', (FileSizeOf(DlDest + 'DEMO.PAS') = 684) And (FileSizeOf(DlDest + 'DOC\LISEZ.TXT') = 37) And
        (FileSizeOf(DlDest + 'DOC\ABC.TXT') = 26) And (FileText(DlDest + 'DOC\ABC.TXT') = 'abcabcabcabcabcabcabcabc'),
        IStr(FileSizeOf(DlDest + 'DEMO.PAS')) + ' "' + FileText(DlDest + 'DOC\ABC.TXT') + '"');
  Check('Projets : empreinte du commit', ZsSha = '0123456789abcdef0123456789abcdef01234567', ZsSha);
  D := ZsLocal('Demo-main/../../X.PAS');
  Check('Projets : chemin .. refus'#130, (D = '') And (ZsLocal('Demo-main/A/B.PAS') = DlDest + 'A\B.PAS'), D);
  EraseFile(DlDest + 'DEMO.PAS'); EraseFile(DlDest + 'DOC\LISEZ.TXT'); EraseFile(DlDest + 'DOC\ABC.TXT');
  {$I-} RmDir(DlDest + 'DOC'); If IOResult <> 0 Then ; RmDir(TempDir + 'BPZTEST'); If IOResult <> 0 Then ; {$I+}
End;

Procedure RunTests;
Begin
  TestOk := 0; TestBad := 0;
  Log('');
  Log('=== Boreal Pascal ' + Version + ' : essais (/TEST) ===');
  Log('Repertoire temporaire : ' + TempDir);
  TestEditor;
  TestEvaluator;
  TestHelp;
  TestCompile;
  TestBrowser;
  TestCibleCD;
  TestCibleLinux;
  TestCibleMac;
  TestCibleMacArm;
  TestCibleAndroid;
  TestProjets;
  Log('=== BP TEST : ' + IStr(TestOk) + ' reussi(s), ' + IStr(TestBad) + ' echec(s) ===');
End;

{ le banc lui-meme (empreintes, source produit) est compile sans
  optimisation : son propre cout reste le meme d'une version a l'autre }
{$OPTIMIZATION OFF}

{ ==================================================================== }
{ Partie 21b - Banc d'essai (/BENCH, demande 351)                      }
{ ==================================================================== }
{ BP /BENCH[:fichier] : mesures de l'editeur sans ecran, resultats sur
  COM1, puis fin du programme. Sans fichier, un source Pascal de plus de
  20 000 lignes est produit (BenchGen : routines, commentaires, chaines,
  nombres, blocs asm) et ecrit dans le repertoire temporaire. Chaque
  etape donne sa duree (temps de GetTickCount) et une empreinte de ses
  resultats (FNV-1a) : texte du document, ecrans dessines par DrawAll
  (cellules et curseur), positions trouvees. Les touches passent par
  HandleKey puis DrawAll, comme dans la boucle principale (seul Flush,
  l'ecriture des cellules changees par VioWrtCellStr, est saute en mode
  d'essai). Deux versions du programme qui donnent les memes empreintes
  ont le meme comportement sur ces etapes. }

Var
  BnT0, BnTotal : LongInt;
  BnSrcFile : String;

Function BnMix(H, V : LongInt) : LongInt;
Begin
  BnMix := (H Xor V) * 16777619;
End;

Function BnScr(H : LongInt) : LongInt;
Var K : LongInt;
Begin
  For K := 0 To ScrW * ScrH - 1 Do H := (H Xor Scr[K]) * 16777619;
  H := BnMix(H, CurX * 65536 + CurY * 2 + Ord(CurOn));
  BnScr := H;
End;

Function BnText(H : LongInt; Var T : TText) : LongInt;
Var I, K, A : LongInt; P : PStr;
Begin
  For I := 0 To T.N - 1 Do
  Begin
    P := Pointer(RdL(T.A + I * 4));
    A := Length(P^);
    H := BnMix(H, A);
    For K := 1 To A Do H := (H Xor Ord(P^[K])) * 16777619;
  End;
  BnText := H;
End;

Procedure BnStart;
Begin
  BnT0 := KTicks;
End;

Procedure BnEnd(Name : String; H : LongInt; Info : String);
Var T : LongInt;
Begin
  T := KTicks - BnT0;
  BnTotal := BnTotal + T;
  If Info <> '' Then Info := ' ' + Info;
  Log(PadR(Name, 36) + ' ms=' + IStrW(T, 6) + ' empreinte=' + HexStr(H, 8) + Info);
End;

{ touche : HandleKey puis DrawAll (comme la boucle principale) }
Function BnKey(H, K : LongInt) : LongInt;
Var E : TEvent;
Begin
  E.What := evKey; E.Key := K; E.Shift := 0; E.MX := 0; E.MY := 0; E.Btn := 0; E.Dbl := False;
  HandleKey(E);
  DrawAll;
  BnKey := BnScr(H);
End;

{ source Pascal du banc (NProc routines) }
Procedure BenchGen(Var T : TText; NProc : LongInt);
Var K : LongInt; N : String;
Begin
  TxClear(T);
  TxAdd(T, 'Program BancBP;');
  TxAdd(T, '{ Texte produit par BP /BENCH : banc d''essai de l''editeur }');
  TxAdd(T, '{$R-,S-}');
  TxAdd(T, 'Const');
  TxAdd(T, '  Taille = 100; Masque = $FF;');
  TxAdd(T, 'Type');
  TxAdd(T, '  TPoint = Record X, Y : LongInt; End;');
  TxAdd(T, '  TForme = Object');
  TxAdd(T, '    P : TPoint;');
  TxAdd(T, '    Procedure Dessine; Virtual;');
  TxAdd(T, '  End;');
  TxAdd(T, 'Var');
  TxAdd(T, '  Total : LongInt;');
  TxAdd(T, '  Nom : String;');
  TxAdd(T, '  Forme : TForme;');
  TxAdd(T, '');
  TxAdd(T, 'Procedure TForme.Dessine;');
  TxAdd(T, 'Begin');
  TxAdd(T, '  Total := Total + P.X * Taille;');
  TxAdd(T, 'End;');
  For K := 1 To NProc Do
  Begin
    N := IStr(K);
    TxAdd(T, '');
    TxAdd(T, '{ Calcul' + N + ' : boucle, chaine, nombres et assembleur }');
    TxAdd(T, 'Function Calcul' + N + '(A, B : LongInt) : LongInt;');
    TxAdd(T, 'Var I, J : LongInt; S : String;');
    TxAdd(T, 'Begin');
    TxAdd(T, '  J := 0;');
    TxAdd(T, '  For I := 1 To A Do');
    TxAdd(T, '  Begin');
    TxAdd(T, '    J := (I * ' + IStr(K Mod 9 + 2) + ' + B) Mod 7; (* reste de la division *)');
    TxAdd(T, '    If J > $' + HexStr(K And 255, 2) + ' Then S := ''texte ' + N + ''' Else S := #39''autre''#39;');
    TxAdd(T, '    Total := Total + J + Length(S) And Masque; // somme');
    TxAdd(T, '  End;');
    If K Mod 4 = 0 Then
    Begin
      TxAdd(T, '  asm');
      TxAdd(T, '    mov eax,' + N);
      TxAdd(T, '    add eax,ebx');
      TxAdd(T, '  end;');
    End;
    If K Mod 3 = 0 Then TxAdd(T, '  Forme.P.X := J; Forme.Dessine;');
    TxAdd(T, '  Calcul' + N + ' := J + Total Div ' + IStr(K Mod 5 + 1) + ';');
    TxAdd(T, 'End;');
  End;
  TxAdd(T, '');
  TxAdd(T, 'Begin');
  TxAdd(T, '  Total := 0; Nom := ''banc'';');
  For K := 1 To NProc Do
    TxAdd(T, '  Total := Total + Calcul' + IStr(K) + '(' + IStr(K Mod 13) + ', ' + IStr(K Mod 7) + ');');
  TxAdd(T, '  WriteLn(Nom, '' '', Total);');
  TxAdd(T, 'End.');
End;

Procedure RunBench;
Var T : TText; D, W, K, H, N, L, C, FL, FC, Len, Top0, H0 : LongInt; Ok : Boolean; S, Gen : String;
Begin
  BnTotal := 0;
  Log('');
  Log('=== Boreal Pascal ' + Version + ' : banc d''essai (/BENCH) ===');
  TxInit(T);
  Gen := '';
  If BnSrcFile = '' Then
  Begin
    BnStart;
    BenchGen(T, 1200);
    BnSrcFile := TempDir + 'BPBENCH.PAS';
    Ok := SaveText(BnSrcFile, T);
    BnEnd('source produit (1200 routines)', BnText(0, T), IStr(T.N) + ' lignes');
    If Not Ok Then
    Begin
      Log('impossible d''ecrire ' + BnSrcFile);
      Exit;
    End;
    Gen := BnSrcFile;
  End;
  BnSrcFile := FullPath(BnSrcFile);
  { lecture du fichier (x 3) }
  BnStart;
  For K := 1 To 3 Do N := LoadText(BnSrcFile, T);
  BnEnd('lecture du fichier (x 3)', BnText(0, T), IStr(T.N) + ' lignes');
  H0 := BnText(0, T);
  TxClear(T);
  { ouverture dans une fenetre agrandie }
  BnStart;
  D := OpenFile(BnSrcFile, 0);
  If D <= 0 Then
  Begin
    Log('impossible d''ouvrir ' + BnSrcFile);
    Exit;
  End;
  W := WinOfDoc(D);
  If Not Wins[W].Zoomed Then ZoomWin(W);
  DrawAll;
  BnEnd('ouverture et premier dessin', BnScr(BnText(0, Docs[D].T)), IStr(DN(D)) + ' lignes');
  { navigateur d'objets : analyse du fichier }
  BnStart;
  Ok := BrBuild(BnSrcFile);
  H := BnMix(BnMix(BnMix(BnMix(0, Ord(Ok)), BNSym), BNRef), BLines);
  BnEnd('analyse du navigateur', H, 'symboles=' + IStr(BNSym) + ' references=' + IStr(BNRef) + ' lignes=' + IStr(BLines));
  { affichage : tout le texte page par page }
  BnStart;
  H := BnKey(0, kbCtPgUp);
  N := 0;
  Repeat
    Top0 := Docs[D].TopL;
    H := BnKey(H, kbPgDn);
    Inc(N);
  Until (Docs[D].TopL = Top0) Or (N >= 2000);
  BnEnd('affichage page par page', H, IStr(N) + ' pages');
  { affichage avec un bloc et un point d'arret }
  BnStart;
  SetBlock(D, 10, 3, DN(D) - 10, 5);
  NBrk := 1; BrkFile[0] := Docs[D].FileName; BrkLine[0] := 40; BrkCond[0] := ''; BrkPass[0] := 0;
  H := BnKey(0, kbCtPgUp);
  For K := 1 To 300 Do H := BnKey(H, kbPgDn);
  Docs[D].BHidden := True;
  NBrk := 0;
  BnEnd('affichage avec bloc (300 pages)', H, '');
  { deplacements du curseur }
  BnStart;
  H := BnKey(0, kbCtPgUp);
  For K := 1 To 1500 Do H := BnKey(H, kbDown);
  For K := 1 To 400 Do H := BnKey(H, kbCtRight);
  For K := 1 To 300 Do H := BnKey(H, kbRight);
  For K := 1 To 100 Do
  Begin
    H := BnKey(H, kbEnd);
    H := BnKey(H, kbHome);
  End;
  For K := 1 To 800 Do H := BnKey(H, kbUp);
  BnEnd('curseur (3 200 touches)', H, 'ligne ' + IStr(Docs[D].CL + 1) + ' colonne ' + IStr(Docs[D].CC + 1));
  { frappe }
  BnStart;
  GotoPos(D, 3000, 0);
  H := BnKey(0, kbHome);
  S := 'Total := Total + Calcul(1, 2); { frappe } ';
  For K := 1 To 1500 Do
    If K Mod 60 = 0 Then H := BnKey(H, kbEnter)
    Else H := BnKey(H, Ord(S[(K Mod Length(S)) + 1]));
  For K := 1 To 300 Do H := BnKey(H, kbBack);
  For K := 1 To 100 Do H := BnKey(H, 25);   { Ctrl+Y }
  BnEnd('frappe (1 900 touches)', BnText(H, Docs[D].T), IStr(DN(D)) + ' lignes');
  { annuler tout }
  BnStart;
  N := 0;
  While DoUndo(D) Do Inc(N);
  DrawAll;
  H := BnText(0, Docs[D].T);
  BnEnd('annuler tout', BnScr(H), IStr(N) + ' groupes, texte d''origine : ' + IStr(Ord(H = H0)));
  { recherche }
  FindCase := False; FindWhole := False; FindRegex := False; FindBack := False;
  FindBlock := False; FindEntire := True; FindPrompt := False;
  FindStr := 'QZXJW';
  BnStart;
  H := 0;
  For K := 1 To 5 Do H := BnMix(H, 1 + Ord(SearchDoc(D, 0, 0, False, FL, FC, Len)));
  BnEnd('chercher absent, sans la casse (x 5)', H, '');
  FindCase := True;
  BnStart;
  H := 0;
  For K := 1 To 5 Do H := BnMix(H, 1 + Ord(SearchDoc(D, 0, 0, False, FL, FC, Len)));
  BnEnd('chercher absent, avec la casse (x 5)', H, '');
  FindCase := False;
  BnStart;
  H := 0;
  For K := 1 To 2 Do H := BnMix(H, 1 + Ord(SearchDoc(D, DN(D) - 1, 255, True, FL, FC, Len)));
  BnEnd('chercher absent, en arriere (x 2)', H, '');
  { toutes les occurrences : sans la casse, mots entiers, expression }
  For K := 0 To 2 Do
  Begin
    FindWhole := K = 1;
    FindRegex := K = 2;
    If K = 0 Then FindStr := 'total' Else If K = 1 Then FindStr := 'j' Else FindStr := '[0-9]+ *[;)]';
    If FindRegex Then Ok := RxCompile(FindStr, True);
    BnStart;
    H := 0; N := 0; L := 0; C := 0;
    While SearchDoc(D, L, C, False, FL, FC, Len) Do
    Begin
      Inc(N);
      H := BnMix(BnMix(BnMix(H, FL), FC), Len);
      L := FL; C := FC + MaxI(1, Len);
    End;
    If K = 0 Then S := 'occurrences de "total"' Else If K = 1 Then S := 'mots entiers "j"' Else S := 'expression [0-9]+ *[;)]';
    BnEnd(S, H, IStr(N) + ' trouvees');
  End;
  FindWhole := False; FindRegex := False;
  { remplacer tout (mots entiers), puis annuler }
  FindStr := 'Masque'; ReplStr := 'Filtre'; FindWhole := True;
  BnStart;
  { comme Tout changer de DoReplace (sans la boite) }
  BeginCmd;
  N := 0; L := 0; C := 0;
  While SearchDoc(D, L, C, False, FL, FC, Len) Do
  Begin
    GotoPos(D, FL, FC);
    TrackCursor(W);
    If DelText(D, FL, FC, FL, FC + Len) Then
      If InsStr(D, FL, FC, ReplStr, False) Then Inc(N);
    Docs[D].BHidden := True;
    L := FL; C := FC + Length(ReplStr);
    Docs[D].CC := C;
  End;
  UpdModified(D);
  DrawAll;
  BnEnd('remplacer tout (mots entiers)', BnScr(BnText(0, Docs[D].T)), IStr(N) + ' remplacements');
  BnStart;
  N := 0;
  While DoUndo(D) Do Inc(N);
  H := BnText(0, Docs[D].T);
  BnEnd('annuler le remplacement', H, IStr(N) + ' groupes, texte d''origine : ' + IStr(Ord(H = H0)));
  FindWhole := False;
  { bloc : copier, decaler de 2 000 lignes, coller }
  BnStart;
  SetBlock(D, 100, 0, 2100, 0);
  EdCopy(D);
  EdIndentBlock(D, 1);
  GotoPos(D, 5000, 0);
  Docs[D].BHidden := True;
  EdPaste(D);
  DrawAll;
  BnEnd('bloc : copier, decaler, coller', BnScr(BnText(0, Docs[D].T)), IStr(DN(D)) + ' lignes');
  { enregistrer (x 3) }
  OptBackup := False; OptUseTabs := False;
  Docs[D].FileName := TempDir + 'BPBENCH.OUT';
  BnStart;
  Ok := True;
  For K := 1 To 3 Do Ok := Ok And DocSave(D);
  N := LoadText(Docs[D].FileName, T);
  BnEnd('enregistrer (x 3)', BnText(0, T), IStr(FileSizeOf(Docs[D].FileName)) + ' octets');
  TxClear(T);
  EraseFile(Docs[D].FileName);
  If Gen <> '' Then EraseFile(Gen);
  Log('=== BP BENCH : total ms=' + IStr(BnTotal) + ' ===');
End;

{$OPTIMIZATION REGVAR,PEEPHOLE}

{ ==================================================================== }
{ Programme principal                                                  }
{ ==================================================================== }

Procedure InitDefaults;
Var K : LongInt;
Begin
  For K := 0 To NCol - 1 Do Pal[K] := DefPal[K];
  OptInsert := True; OptAutoIndent := True; OptUseTabs := False; OptOptimalFill := True;
  OptBackUnindent := True; OptCursorTabs := False; OptGroupUndo := True; OptPersistent := True;
  OptSyntax := True; OptBackup := True; OptTabSize := 8;
  OptHiExt := '*.PAS;*.INC;*.DPR;*.PP';
  FindCase := False; FindWhole := False; FindRegex := False; FindBack := False; FindBlock := False;
  FindEntire := False; FindPrompt := True;
  SwR := False; SwS := True; SwI := True; SwQ := False; SwB := False; SwX := True; SwV := True;
  SwT := False; SwP := False; SwA := True; SwN := False; SwG := False; SwE := True; SwL := True;
  SwD := True; SwH := False;
  TPVer := 0; TargetKind := 0; CondDefs := '';
  OptDebugInfo := False;
  StackSize := 262144; HeapMin := 0; HeapMax := 655360;
  MapKind := 0; LinkDisk := False; DbgIntegrated := False; DbgSwap := 1;
  DirExe := ''; DirInc := ''; DirUnit := ''; DirObj := '';
  RunParams := ''; PrimaryFile := ''; DestMemory := False;
  GrepArgs := '-n -H -i $WORD *.PAS';
  { outils d'OS2-Zero : assembleur et debogueur (Maj+F3, Maj+F4) }
  NTool := 2;
  ToolTitle[0] := 'Assembleur ~M~ASM'; ToolPath[0] := 'MASM.EXE'; ToolArgs[0] := '$EDNAME $CAP'; ToolKey[0] := 1;
  ToolTitle[1] := 'Zero ~T~urbo Debugger'; ToolPath[1] := 'TD.EXE'; ToolArgs[1] := '$EXENAME'; ToolKey[1] := 2;
  BrFilter := bfConsts Or bfTypes Or bfVars Or bfProcs Or bfInherit;
  BrView := bvSort; BrSub := 1; BrPane := 0; BrPrefs := 0;
  TxInit(DeskBrowse);
  PrefSaveEditor := True; PrefSaveEnv := False; PrefSaveDesk := False; PrefDeskFile := 1; PrefAbout := False;
  MouseCtrlRight := 1; MouseReverse := False; DblSpeed := 500;
  PrnDest := 0; PrnFile := '';
  NRecent := 0; NFindHist := 0;
  HelpWin := -1; HelpTopic := -1; HelpHistN := 0;
  DragW := -1; DragKind := 0;
  LineSaveD := -1;
  RunKind := 0; RunPid := 0; DbgSym := 'Main';
  NoNameCnt := 0;
  OpenMask := '*.PAS';
End;

{ BP /? : aide de la ligne de commande en texte, sans ouvrir l'EDI
  (demande 211) ; une option inconnue est refusee de la meme facon }
Procedure CliHelp;
Begin
  WriteLn('BP - Bor'#130'al Pascal : EDI texte fa'#135'on Borland Pascal 7 et navigateur d''objets');
  WriteLn;
  WriteLn('Syntaxe : BP [fichier...] [/TEST] [/NAVTEST:fichier [/TRACE[:NOM]]] [/BENCH[:fichier]] [/?]');
  WriteLn;
  WriteLn('  fichier   source ouvert dans une fen'#136'tre d'''#130'dition ; .PAS est ajout'#130' si le');
  WriteLn('            nom n''a pas d''extension et n''existe pas tel quel');
  WriteLn('  /TEST     essais automatiques (r'#130'sultats sur le port s'#130'rie COM1), puis fin');
  WriteLn('  /NAVTEST:fichier  analyse le projet comme le navigateur d''objets et '#130'crit sur');
  WriteLn('            COM1 les fichiers, lignes, symboles, r'#130'f'#130'rences et la dur'#130'e');
  WriteLn('  /TRACE[:NOM]  avec /NAVTEST : modules et inclusions lus (et chaque ligne des');
  WriteLn('            fichiers dont le nom commence par NOM)');
  WriteLn('  /BENCH[:fichier]  banc d''essai de l'''#130'diteur (sans fichier : source de 20 000');
  WriteLn('            lignes produit) : dur'#130'e et empreinte de chaque '#130'tape sur COM1, puis fin');
  WriteLn('  /?        cette aide (aussi /H, /AIDE) sans ouvrir l''EDI');
  WriteLn;
  WriteLn('Sans fichier : bureau pr'#130'c'#130'dent rouvert, navigateurs compris (case Bureau de');
  WriteLn('Options, Environnement, Pr'#130'f'#130'rences), sinon une fen'#136'tre vide.');
  WriteLn('Configuration : BP.TP du r'#130'pertoire courant, sinon celui de BP.EXE.');
  WriteLn('Compilateur   : OS2PC.EXE du r'#130'pertoire de BP.EXE, sinon C:\OS2PC.EXE.');
  WriteLn('Dans l''EDI : F1 aide, F10 menus, Ctrl+F9 ex'#130'cuter, Alt+X quitter ; navigateur');
  WriteLn('d''objets : menu Chercher, Objets / Unit'#130's / Globaux / Symbole.');
  WriteLn('Exemples : BP   BP HELLO   BP /NAVTEST:C:\PROJET\MB.PAS');
End;

Procedure CliArgs;
Var K : LongInt; S : String;
Begin
  For K := 1 To ParamCount Do
  Begin
    S := UpStr(ParamStr(K));
    If (S = '/?') Or (S = '-?') Or (S = '/H') Or (S = '-H') Or (S = '/AIDE') Or (S = '/HELP') Or (S = '--HELP') Then
    Begin
      CliHelp;
      Halt(0);
    End;
  End;
  For K := 1 To ParamCount Do
  Begin
    S := UpStr(ParamStr(K));
    If (S <> '') And (S[1] = '/') And (S <> '/TEST') And (Copy(S, 1, 9) <> '/NAVTEST:') And
       (S <> '/TRACE') And (Copy(S, 1, 7) <> '/TRACE:') And (S <> '/BENCH') And (Copy(S, 1, 7) <> '/BENCH:') Then
    Begin
      WriteLn('BP : option inconnue : ' + ParamStr(K) + ' (BP /? pour l''aide).');
      Halt(1);
    End;
  End;
End;

Var
  Mi : Array[0..17] Of Word;
  Ev0 : TEvent;
  ArgI, NArgs, D0 : LongInt;
  A0 : String;
  HasFile, BenchMode : Boolean;

BEGIN
  InitCharTabs;
  InitResWords;
  CliArgs;
  FileMode := 2;
  TestMode := False;
  BenchMode := False;
  BnSrcFile := '';
  For ArgI := 1 To ParamCount Do
  Begin
    If UpStr(ParamStr(ArgI)) = '/TEST' Then TestMode := True;
    If Copy(UpStr(ParamStr(ArgI)), 1, 9) = '/NAVTEST:' Then
    Begin
      TestMode := True;
      NavTestFile := Copy(ParamStr(ArgI), 10, 255);
    End;
    If Copy(UpStr(ParamStr(ArgI)), 1, 6) = '/BENCH' Then
    Begin
      TestMode := True;
      BenchMode := True;
      BnSrcFile := Copy(ParamStr(ArgI), 8, 255);
    End;
    If Copy(UpStr(ParamStr(ArgI)), 1, 6) = '/TRACE' Then
    Begin
      BDbg := True;
      BDbgFile := Copy(UpStr(ParamStr(ArgI)), 8, 255);
    End;
  End;
  InitDefaults;
  { repertoires }
  ExeDir := DirOf(FullPath(ParamStr(0)));
  StartDir := AddSlash(CurDir);
  WorkDir := StartDir;
  If Not CanWrite(WorkDir) Then
    If CanWrite('D:\') Then WorkDir := 'D:\'
    Else If CanWrite('C:\') Then WorkDir := 'C:\';
  TempDir := GetEnv('TMP');
  If TempDir = '' Then TempDir := GetEnv('TEMP');
  If (TempDir = '') Or Not DirExists(TempDir) Or Not CanWrite(TempDir) Then TempDir := WorkDir;
  TempDir := AddSlash(TempDir);
  DlgDir := StartDir;
  CompilerPath := ExeDir + 'OS2PC.EXE';
  If Not FileExists(CompilerPath) Then CompilerPath := 'C:\OS2PC.EXE';
  { ecran : VioGetMode (80 x 25 ; dans une session SSH, la taille de la
    fenetre du client, demande 258) }
  ScrW := 80; ScrH := 25;
  FillChar(Mi, SizeOf(Mi), 0);
  Mi[0] := 12;
  If VioGetMode(LongInt(@Mi), 0) = 0 Then
  Begin
    If (Mi[2] >= 80) And (Mi[2] <= MaxCols) Then ScrW := Mi[2];
    If (Mi[3] >= 25) And (Mi[3] <= MaxRows) Then ScrH := Mi[3];
  End;
  MySes := KSes(1, 0, 0);
  Hcon := 0; HconT := 0; MouH := 0; ConMouAtt := 0; ConKbd := 0;
  BuildMenus;
  BuildHelp;
  { presse-papiers : document 0 }
  DocInit(0);
  StValid[0] := 0;
  { configuration : repertoire courant, puis celui de BP.EXE }
  CfgFile := '';
  If Not TestMode Then
  Begin
    If LoadConfig(StartDir + 'BP.TP') Then CfgFile := StartDir + 'BP.TP'
    Else If LoadConfig(ExeDir + 'BP.TP') Then CfgFile := ExeDir + 'BP.TP';
  End;
  { progression d'OS2PC (-PRG) }
  PrgMem := 0;
  If DosAllocSharedMem(LongInt(@PrgMem), Z('\SHAREMEM\OS2PC.PRG'), 4096, $13) <> 0 Then
    If DosGetNamedSharedMem(LongInt(@PrgMem), Z('\SHAREMEM\OS2PC.PRG'), 3) <> 0 Then PrgMem := 0;
  If NavTestFile <> '' Then
  Begin
    { /NAVTEST:fichier : analyse du navigateur, resultat sur COM1 }
    Log('=== Boreal Pascal : analyse de ' + NavTestFile + ' ===');
    If BrBuild(FullPath(NavTestFile)) Then
      Log('fichiers=' + IStr(BNFile - 1) + ' lignes=' + IStr(BLines) + ' symboles=' + IStr(BNSym) + ' references=' +
          IStr(BNRef) + ' dependances=' + IStr(BNDep) + ' non resolus=' + IStr(BUnres) + ' ms=' + IStr(BTime))
    Else Log('echec de l''analyse');
    Halt(0);
  End;
  If BenchMode Then
  Begin
    { /BENCH[:fichier] : banc d'essai de l'editeur, resultat sur COM1 }
    RunBench;
    Halt(0);
  End;
  If TestMode Then
  Begin
    RunTests;
    Halt(TestBad);
  End;
  { ecran d'avant (Alt+F5 avant toute execution) }
  SaveUserScreen;
  Invalidate;
  HasFile := False;
  NArgs := 0;
  For ArgI := 1 To ParamCount Do
  Begin
    A0 := ParamStr(ArgI);
    If (A0 <> '') And (A0[1] <> '/') Then
    Begin
      HasFile := True;
      If (Pos('.', NameOf(A0)) = 0) And Not FileExists(A0) Then A0 := A0 + '.PAS';
      D0 := OpenFile(A0, 0);
      Inc(NArgs);
    End;
  End;
  If (Not HasFile) And PrefSaveDesk Then
  Begin
    LoadDesktop;
    { navigateurs du bureau : apres l'analyse du projet }
    If DeskBrowse.N > 0 Then
    Begin
      DrawAll;
      Flush;
      BrDeskRestore;
    End;
  End;
  If TopEditWin < 0 Then Dummy := NewDoc;
  If PrefAbout Then
  Begin
    DrawAll;
    Flush;
    AboutBox;
  End;
  Quit := False;
  Repeat
    DrawAll;
    Flush;
    GetEvent(Ev0);
    Case Ev0.What Of
      evKey : HandleKey(Ev0);
      evDown, evMove, evUp : HandleMouse(Ev0);
    End;
  Until Quit;
  { fin : configuration, bureau, fichiers temporaires, ecran d'origine }
  If PrefSaveEnv Then
  Begin
    If CfgFile = '' Then CfgFile := StartDir + 'BP.TP';
    If SaveConfig(CfgFile) Then ;
  End;
  If PrefSaveDesk Then SaveDesktop;
  If ProgramAlive And (RunKind = 2) Then If KillTree(RunPid) Then ;
  For ArgI := 0 To NMemTmp - 1 Do
  Begin
    EraseFile(MemTmpFiles[ArgI]);
    EraseFile(ChangeExt(MemTmpFiles[ArgI], '.MAP'));
  End;
  ReleaseMouse;
  ShowUserScreen;
END.
