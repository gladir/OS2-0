{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: RUSTDEV - Rust Developer, environnement de developpement Rust (compilateur RUSTC).
}

Program RUSTDEV;

{$R-,S-,I-}

{ Compilation : OS2PC APPS\RUSTDEV.PAS   (produit RUSTDEV.EXE)

  Rust Developer est l'environnement de developpement (EDI) du langage
  Rust pour le Presentation Manager d'OS2-Zero (dossier Developer Kit).
  Il reprend la charpente de C++ Developer (APPS/CPPDEV.PAS), elle-meme
  tiree de Modula-2 Developer (APPS/M2DEV.PAS) et de Zero C# Developer
  (APPS/CSDEV.PAS) : editeur a fenetres multiples (MDI) dessinees dans la
  fenetre principale, fenetre Messages, boite de progression, lancement
  asynchrone du compilateur et execution du programme produit dans une
  session OS/2 en fenetre. Tout le code de l'EDI est dans ce fichier ;
  seul le compilateur Rust est un programme a part.

  Le compilateur : C:\RUSTC.EXE (RUSTC.PAS a la racine du depot,
  compilateur Rust tire des compilateurs Rust du depot DEV-COOLS, avec
  les bibliotheques de base du Rust integrees), ou RUSTC.EXE dans le
  repertoire de l'EDI, dans un repertoire du PATH, ou le chemin choisi
  dans les Options. L'EDI ne lance AUCUN autre programme pour compiler
  (ni cargo, ni l'editeur de liens). L'interface avec RUSTC est fixee par
  un contrat :
    RUSTC [options] fichier.rs
      un seul fichier racine (la "crate") : "mod nom;" est lu dans
      nom.rs ou nom\mod.rs a cote du fichier, par RUSTC lui-meme ;
      /T:OS2 (defaut, executable LX), /T:WIN (PE Win32), /T:DOS (MZ)
      /O:sortie.exe   /I:rep1;rep2   /D:NOM (cfg)   /SYNTAX   /ERRLIMIT:n
      /FULLPATHS   /NOLOGO   /NOWARN   /NOCHECKS   /STACK:n   /PRG   /V
      /TIME   /? ou /H ; et les options de rustc : -o fichier,
      --edition 2015|2018|2021, -O, -C opt-level=N,
      -C overflow-checks=on|off, --cfg NOM, -A warnings, --version ;
  - code de sortie : 0 reussi, 1 erreurs de compilation, 2 erreur de la
    ligne de commande ou fichier introuvable ;
  - sortie standard (redirigee par l'EDI vers RUSTDVOU.TXT) : une ligne
    par diagnostic, "C:\RUST\BONJOUR.RS(12,5): erreur: ; attendu" (ou
    "avertissement:"), suivie eventuellement de lignes "  = aide: ..."
    qui completent le diagnostic qui precede ; "RUSTC: erreur: ..." sans
    position ; "RUSTLIB(l,c): erreur: ..." pour les bibliotheques
    integrees ; puis le bilan "Compilation reussie : n erreur(s), m
    avertissement(s), NOM.EXE (taille octets), t s" ou "Compilation
    echouee : n erreur(s), m avertissement(s), t s" ;
  - progression (/PRG) : memoire partagee \SHAREMEM\ZRUSTC.PRG (4096
    octets), meme disposition que ZCPPC.PRG de CPPC : signature (+0),
    etape 0..8 (+4), ligne (+8), total (+12), pourcentage (+16), erreurs
    (+20), avertissements (+24), fichier n (+28) sur m (+32), compteur de
    mises a jour (+36), nom du fichier en cours (+40, ASCIIZ) ;
  - un programme produit qui "panique" affiche "thread 'main' panicked
    at fichier.rs:ligne:colonne:" puis le message, et se termine avec le
    code 101.
  Si RUSTC.EXE est introuvable, la fenetre Messages le dit (sans boite
  bloquante ni plantage) et indique ou le placer.

  Pas de gel (exigence premiere) : les programmes PM ne sont pas preemptes
  et le bureau entier attend un programme PM qui boucle. L'EDI ne fait donc
  jamais d'attente : RUSTC est lance par DosExecPgm en mode asynchrone
  (EXEC_ASYNCRESULT), puis une minuterie de 100 ms (CompilePoll) demande
  DosWaitChild(DCWA_PROCESS, DCWW_NOWAIT) et lit la progression. La boite
  Compilation est une fenetre ordinaire (non modale) ; Annuler (ou
  Echap) tue RUSTC par DosKillProcess et la minuterie recolte sa fin.
  Compiler tout enchaine plusieurs appels de RUSTC (un par programme :
  les [[bin]] d'un projet Cargo, ou les sources ouverts qui ont un
  "fn main"), toujours par la minuterie.

  Fenetres : les fenetres d'edition sont dessinees par l'EDI dans sa zone
  client (MDI a la facon d'OS/2 : barre de titre aux couleurs du systeme,
  case de fermeture et d'agrandissement, bords et coin de
  redimensionnement, barres de defilement). Cascade, Mosaique, Suivante
  (F6), Liste (Alt+0) et Fermer tout (menu Fenetre).

  Editeur : lignes de 250 caracteres au plus rangees dans un bloc
  DosAllocMem qui double quand il est plein, defilement horizontal et
  vertical, selection a la souris et au clavier, presse-papiers de PM,
  annuler et retablir sur plusieurs niveaux, tabulations converties en 4
  espaces, numeros de ligne, "*" dans le titre d'un fichier modifie.

  Coloration du Rust (LexLine ; le Rust distingue la casse) :
  - mots-clefs stricts (fn, let, mut, impl, trait, match, loop, pub, use,
    mod, where, async, await, dyn...) et reserves (abstract, become, box,
    do, final, macro, override, priv, typeof, unsized, virtual, yield,
    try) en bleu fonce ; types primitifs (i8..i128, isize, u8..u128,
    usize, f32, f64, bool, char, str) en bleu ; types, traits et valeurs
    du prelude et de std (Vec, String, Option, Some, None, Result, Ok,
    Err, Box, Rc, HashMap, Iterator, Display, Clone...) en cyan fonce ;
  - macros "nom!" (println!, vec!, format!, macro_rules!...) en rouge ;
  - attributs #[...] et #![...] en brun ; durees de vie et etiquettes
    'a, 'static, 'externe: en gris fonce ;
  - chaines "..." (sur plusieurs lignes), chaines d'octets b"...", chaines
    C c"...", caracteres 'x' et b'x' en rouge fonce, avec leurs
    echappements (\n, \t, \\, \0, \', \", \x41, \u(1F600), \ en fin de
    ligne) en rose ; chaines brutes r"...", r#"..."#, br#"..."# sur
    plusieurs lignes ;
  - nombres 10u8, 1_000, 0xFF, 0o17, 0b1010, 3.14, 1e-3f64 en rose fonce ;
  - commentaires //, /// et //! (documentation), /* */ imbriques (sur
    plusieurs lignes, profondeur gardee) en vert fonce.
  L'etat du lexeur au debut de chaque ligne (profondeur du commentaire,
  chaine, chaine brute et son nombre de #) est garde dans le bloc du
  document (StateAt).

  Retrait automatique (NewLine, TypeChar) : Entree apres une accolade,
  une parenthese ou un crochet ouvrant, ou apres "=>" (bras de match sans
  bloc) donne un niveau de plus ; entre deux accolades la fermante
  descend d'une ligne de plus ; la virgule qui termine un bras "=>" ecrit
  sur la ligne suivante fait revenir au retrait du bras ; une accolade
  (ou une parenthese, un crochet) fermante tapee en debut de ligne
  s'aligne sur la ligne de son ouvrante. Ctrl+K / Ctrl+U commentent et
  decommentent par "//". L'accolade, la parenthese ou le crochet sous le
  curseur et son correspondant sont surlignes ; Ctrl+B y va.

  Navigation (menu Recherche) :
  - Structure du fichier (Ctrl+L) : SymScan liste les mod, use, struct,
    enum, union, trait, impl (impl Type et impl Trait for Type), fn
    (fonctions, et methodes Type::nom dans les impl et les trait), const,
    static, type et macro_rules! ; on choisit une ligne pour y aller ;
  - Aller a la definition (F12, Ctrl+D) : l'identificateur sous le
    curseur est cherche dans tous les fichiers ouverts, puis dans les
    modules du projet et les fichiers des "mod nom;" (lus sur le disque
    sans etre ouverts) ; plusieurs reponses : une liste. Sur une ligne
    "mod nom;", F12 (ou Ctrl+E) ouvre nom.rs ou nom\mod.rs (propose de
    le creer s'il manque) ;
  - Aide sur l'element sous le curseur (F1) : un nom de std (Vec,
    HashMap, Option...), une macro (println!...) ou un mot-clef ouvre
    l'aide a sa ligne ; ailleurs, l'aide de Rust Developer.

  Projets :
  - les vrais projets Cargo : Projet, Ouvrir (ou la ligne de commande)
    lit Cargo.toml : [package] name, version, edition ; [[bin]] name et
    path ; [lib] path ; les [dependencies] sont montrees comme non prises
    en charge (RUSTC n'a pas de gestionnaire de paquets) ; sans [[bin]],
    src\main.rs est le programme du paquet et chaque src\bin\*.rs un
    programme de plus. Les sources (et leurs modules) sont ouverts ; le
    programme a compiler se choisit dans Projet, Programme ; l'edition
    du paquet est passee par --edition ; l'executable va dans
    target\debug (target\release avec -O) ;
  - un format propre, texte, .RSP (comme le .CPJ de C++ Developer) :
    Nom=, Cible=, Edition=, Racine=, Sortie=, Definir= (cfg), Inclure=,
    Fichier=... ;
  - Nouveau projet Cargo : un repertoire avec Cargo.toml et src\main.rs,
    lisibles par le vrai cargo.

  Explorateur (demande 378, comme C++ Developer, demande 371) : Fichier,
  Ouvrir un dossier... montre l'arbre du dossier dans la fenetre
  Explorateur, rangee a gauche de la zone de travail (sans .git ;
  dossiers d'abord ; icone RS pour les .rs, Cargo.toml et .RSP ;
  double-clic ou Entree : ouvrir le fichier, Cargo.toml ou .RSP comme
  projet, ou deplier / replier le dossier ; fleches droite et gauche
  aussi) ; le dossier devient le repertoire de travail (celui des boites
  Ouvrir) et va dans Fichier, Dossiers recents. Fermer le dossier (grise
  tant qu'aucun dossier n'est ouvert : MenuStates apres ExpOpen et
  ExpClose), ou la case de fermeture de la fenetre Explorateur, le
  referme. Les sources, la fenetre Messages et l'aide se placent a sa
  droite (Mosaique et Cascade aussi). "RUSTDEV dossier" ouvre le dossier
  dans l'explorateur (et son Cargo.toml, ou son premier .RSP, s'il en a
  un).

  Telecharger un projet (demande 378) : Fichier, Telecharger un projet...
  (apres une barre, entre Fermer le dossier et Enregistrer) ouvre la
  boite (non modale) "Telecharger des projets" : des depots Git, avec
  leur adresse et leur dossier de destination. Le projet predefini
  corail-Brown (https://github.com/gladir/corail-Brown, branche main,
  depot de l'auteur : gwbasic.rs, un interprete GW-BASIC ecrit en Rust)
  va dans C:\SOURCE\corail-Brown. Boutons : Telecharger, Ajouter...,
  Modifier..., Supprimer, Fermer, Aide (meme boite que C++ Developer).
  Telecharger lance GIT.EXE (le client git d'OS2-Zero, GIT.PAS) comme
  RUSTC : DosExecPgm asynchrone, sortie standard dans RUSTGIT.TXT (avec
  --stderr-to-stdout : les messages d'erreur aussi, et aucune question
  posee a la console), une minuterie de 250 ms (GitPoll) demande
  DosWaitChild sans attente ; le bureau n'est pas gele. La ligne est
      GIT.EXE --stderr-to-stdout -c color.ui=false clone adresse dossier
  lancee dans le repertoire parent (C:\SOURCE, cree s'il manque) ; un
  dossier qui contient deja un depot (.git) est mis a jour, apres une
  question, par "GIT.EXE ... -C dossier pull". A la fin, la sortie de git
  (ecrite par Zero Git en page 850, lue telle quelle) va dans la fenetre
  Messages ; code de sortie 0 et sous-dossier .git present : le dossier
  est ouvert dans l'explorateur, sinon une boite explique l'echec
  (premier message "fatal:" de git, adresse, reseau, proxy). La liste
  est gardee dans RUSTDEV.INI (GitProjets=n, puis GitnNom=,
  GitnAdresse=, GitnDossier=) ; sans GitProjets= (liste jamais
  enregistree), le projet predefini. Supprimer retire un projet de la
  liste sans effacer de fichier. Ajouter... et Modifier... ouvrent une
  petite boite (nom, adresse, dossier) : le nom est deduit de l'adresse
  et le dossier de C:\SOURCE\nom tant qu'on ne les a pas tapes.

  Compilation : Compiler (F9) compile la crate du fichier actif pour la
  cible choisie (Projet, Cible : OS/2, Windows (PE), DOS (MZ),
  rappelee dans la barre d'outils) : le programme du projet, sinon le
  fichier actif s'il a un "fn main", sinon le fichier ouvert qui declare
  ce module ("mod nom;"), sinon main.rs du meme repertoire. Verifier
  (Maj+F9) passe /SYNTAX. Les messages vont dans la fenetre Messages :
  les lignes "= aide:" sont rattachees au diagnostic qui precede (Entree
  ou double-clic : ligne et colonne), la ligne fautive est marquee en
  rouge (avertissement : jaune fonce), F8 / Maj+F8 passent d'une erreur a
  l'autre. Compiler, Information donne la ligne de commande exacte et le
  code de sortie.

  Execution (Ctrl+F9) : recompile si un fichier ou une option a change,
  puis lance le programme dans une nouvelle session OS/2 en fenetre ; pour
  la pause de fin, CMD.EXE lance RUSTRUN.CMD (programme, code de sortie
  s'il n'est pas nul, PAUSE ; CMD ne remplace pas %ERRORLEVEL% dans un
  fichier de commandes : une ligne IF ERRORLEVEL n IF NOT ERRORLEVEL n+1
  par code, de 1 a 255). Les cibles Windows (PE) et DOS (MZ, machine
  virtuelle DOS) se lancent aussi. Pendant l'execution, la minuterie lit
  l'ecran de la session (KrnSesCtl 18 et son historique, 22 et 23) : un
  "thread 'main' panicked at fichier.rs:l:c:" est signale dans la
  fenetre Messages avec son message, et Entree va a sa ligne.

  Exemples : Fichier, Exemples... liste les programmes de C:\RUST (ou
  \RUST de l'unite de l'EDI, ou D:\RUST) et ses projets Cargo, avec la
  description tiree de leur premier commentaire ; lance sans fichier,
  Rust Developer se place dans ce repertoire. Nouveau a partir d'un
  modele : programme, struct et impl, trait et generiques, enum et match,
  erreurs avec Result et ?, iterateurs et fermetures, collections
  (HashMap), projet Cargo a plusieurs modules.

  Reglages : RUSTDEV.INI a cote de l'executable (ou dans le repertoire de
  travail si ce repertoire est en lecture seule).

  Menus (a la facon d'OS/2) : Fichier, Edition, Recherche, Projet,
  Compiler, Executer, Outils, Fenetre, Aide. L'aide comprend le langage
  Rust, la bibliotheque std integree a RUSTC, les macros, Cargo et les
  projets, les options de RUSTC et les touches, en fenetres de lecture ou
  l'on cherche avec Ctrl+F ; A propos montre un engrenage dessine. Menu
  Fichier (demande 378) : Nouveau, Nouveau a partir d'un modele,
  Ouvrir..., Exemples..., Ouvrir un dossier..., Fermer le dossier,
  Telecharger un projet..., Enregistrer, Enregistrer sous...,
  Enregistrer tout, Encodage (UTF-8, UTF-8 avec BOM, page 850, Rouvrir
  en UTF-8, Rouvrir en page 850), Fermer, Fichiers recents, Dossiers
  recents, Quitter.

  Sources UTF-8 (comme C++ Developer, demande 381 ; le code est recopie,
  sans unite partagee) : voir RawUnits, LoadFile et SaveFile. Les
  exemples de C:\RUST sont en UTF-8 ; l'editeur montre un source UTF-8
  en page 850 (accents, cadres ; ? ou un signe proche pour ce que la
  page 850 n'a pas) et l'enregistre sans perte (lignes non modifiees
  recopiees octet par octet, debut et fin communs d'une ligne modifiee
  gardes tels quels, perte annoncee avant d'enregistrer). L'encodage
  est dans la ligne d'etat (UTF-8, UTF-8 BOM ou Page 850).

  Touches : F1 aide (sur le mot sous le curseur), F2/Ctrl+S enregistrer,
  Ctrl+O ouvrir, Ctrl+N nouveau, Alt+F3 fermer, F6 fenetre suivante,
  Alt+0 liste des fenetres, F3 rechercher le suivant, Ctrl+F rechercher,
  Ctrl+H remplacer, Ctrl+G aller a la ligne, Ctrl+Z annuler, Ctrl+Y
  retablir, Ctrl+K commenter (//), Ctrl+U decommenter, Tab/Maj+Tab
  indenter/desindenter, Ctrl+B accolade correspondante, Ctrl+L structure
  du fichier, F12/Ctrl+D aller a la definition, Ctrl+E ouvrir le module,
  F9 compiler, Maj+F9 verifier, Ctrl+F9 executer, Echap arreter la
  compilation, F8/Maj+F8 erreur suivante/precedente, Maj+F10 menu
  contextuel, Alt+X quitter. Dans l'explorateur : fleches, Debut, Fin,
  Page precedente/suivante, Entree ouvrir (fichier) ou deplier/replier
  (dossier), fleche droite deplier, fleche gauche replier ou remonter au
  dossier parent.

  Parametres : RUSTDEV [fichier.rs | Cargo.toml | repertoire du projet |
  projet.rsp | dossier] ; RUSTDEV /TEST : essais internes sans fenetre (coloration,
  retrait, accolades, structure du fichier, aller a la definition,
  modules, Cargo.toml et .RSP lus et ecrits, ligne de commande de RUSTC,
  messages avec "= aide:" et panic, modeles, arbre de l'explorateur,
  liste des projets a telecharger lue et ecrite dans RUSTDEV.INI, lignes
  de commande de git clone et pull ; sources UTF-8 : detection,
  conversion aller-retour, fichiers UTF-8, UTF-8 avec BOM, page 850 et
  emoji ouverts puis enregistres a l'identique, lignes modifiees, perte
  annoncee, exemples de C:\RUST, gwbasic.rs s'il est dans C:\U8 ou
  C:\SOURCE\corail-Brown), resultats sur la sortie standard et
  sur COM1. }

Uses Dos;


Const
  WM_CREATE = $0001; WM_SIZE = $0007; WM_SETFOCUS = $000F;
  WM_COMMAND = $0020; WM_PAINT = $0023; WM_TIMER = $0024;
  WM_CLOSE = $0029; WM_QUIT = $002A; WM_CONTROL = $0030; WM_INITMENU = $0033;
  WM_MOUSEMOVE = $0070; WM_BUTTON1DOWN = $0071; WM_BUTTON1UP = $0072; WM_BUTTON1DBLCLK = $0073;
  WM_BUTTON2DOWN = $0074; WM_BUTTON2UP = $0075; WM_CHAR = $007A;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_SIZEBORDER = 8; FCF_MINBUTTON = $10; FCF_MAXBUTTON = $20;
  FCF_DLGBORDER = $200; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80; SWP_MAXIMIZE = $800;
  WS_VISIBLE = $80000000; WS_TABSTOP = $00020000; WS_GROUP = $00010000;
  WC_BUTTON = $FFFF0003; WC_STATIC = $FFFF0005; WC_ENTRYFIELD = $FFFF0006; WC_LISTBOX = $FFFF0007;
  BS_PUSHBUTTON = 0; BS_AUTOCHECKBOX = 2; BS_AUTORADIOBUTTON = 4; BS_DEFAULT = $0400;
  SS_TEXT = 1; SS_GROUPBOX = 2;
  ES_AUTOSCROLL = 4; ES_MARGIN = 8;
  EM_SETTEXTLIMIT = $0143; EM_SETSEL = $0142;
  BM_QUERYCHECK = $0124; BM_SETCHECK = $0125;
  LM_DELETEALL = $016E; LM_INSERTITEM = $0161; LM_QUERYSELECTION = $0165; LM_SELECTITEM = $0164; LM_SETTOPINDEX = $0162;
  LN_SELECT = 1; LN_ENTER = 5;
  MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10;
  MIA_CHECKED = $2000; MIA_DISABLED = $4000;
  MM_INSERTITEM = $0180; MM_DELETEITEM = $0181; MM_QUERYITEM = $0182; MM_SETITEMTEXT = $018E;
  MM_SETITEMATTR = $0192;
  MB_OK = 0; MB_YESNO = 4; MB_YESNOCANCEL = 5; MB_INFORMATION = $30; MB_WARNING = $20; MB_ERROR = $40;
  MB_QUERY = $10; MB_MOVEABLE = $4000; MBID_YES = 6; MBID_NO = 7; MBID_CANCEL = 2;
  KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_SHIFT = 8; KC_CTRL = $10; KC_ALT = $20; KC_KEYUP = $40;
  VK_BACKSPACE = $05; VK_TAB = $06; VK_BACKTAB = $07; VK_NEWLINE = $08; VK_ESC = $0F;
  VK_PAGEUP = $11; VK_PAGEDOWN = $12; VK_END = $13; VK_HOME = $14; VK_LEFT = $15; VK_UP = $16;
  VK_RIGHT = $17; VK_DOWN = $18; VK_INSERT = $1A; VK_DELETE = $1B; VK_ENTER = $1E;
  VK_F1 = $20;
  SPTR_ARROW = 1; SPTR_TEXT = 2; SPTR_WAIT = 3; SPTR_SIZENWSE = 5;
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_BLUE = 1; CLR_RED = 2; CLR_PINK = 3; CLR_GREEN = 4;
  CLR_CYAN = 5; CLR_YELLOW = 6; CLR_DARKGRAY = 8; CLR_DARKBLUE = 9; CLR_DARKRED = 10;
  CLR_DARKPINK = 11; CLR_DARKGREEN = 12; CLR_DARKCYAN = 13; CLR_BROWN = 14; CLR_PALEGRAY = 15;
  SYSCLR_INACTIVETITLE = -22; SYSCLR_ACTIVETITLE = -23;
  SYSCLR_ACTIVETITLETEXT = -28; SYSCLR_INACTIVETITLETEXT = -29;
  PRODUCT = 'Rust Developer';
  VERSION = '1.0';

  { --- commandes (menus, barre d'outils, touches) --- }
  CM_NEW = 101; CM_OPEN = 102; CM_SAVE = 103; CM_SAVEAS = 104; CM_SAVEALL = 105;
  CM_CLOSE = 106; CM_EXIT = 107; CM_EXAMPLES = 108;
  CM_TPLMENU = 110; CM_TPL0 = 111;     { 111..119 : modeles }
  CM_RECMENU = 120; CM_REC0 = 121;     { 121..128 : fichiers recents ; 129 : (aucun) }
  CM_RECNONE = 129;
  { demande 378 : explorateur de dossier et Telecharger un projet }
  CM_OPENDIR = 131; CM_DIRCLOSE = 132; CM_GITDL = 133;
  CM_PRECMENU = 134; CM_PREC0 = 135;   { 135..138 : dossiers recents ; 139 : (aucun) }
  CM_PRECNONE = 139; CM_TREEREF = 140; CM_TREEOPEN = 141;
  { Fichier, Encodage (sources UTF-8 dans l'editeur, comme CPPDEV) }
  CM_ENCMENU = 142; CM_ENCUTF8 = 143; CM_ENCBOM = 144; CM_ENC850 = 145;
  CM_REOPENU8 = 146; CM_REOPEN850 = 147;
  CM_UNDO = 201; CM_REDO = 202; CM_CUT = 203; CM_COPY = 204; CM_PASTE = 205; CM_CLEAR = 206;
  CM_SELALL = 207; CM_FIND = 208; CM_FINDNEXT = 209; CM_REPLACE = 210; CM_GOTO = 211;
  CM_COMMENT = 212; CM_UNCOMMENT = 213; CM_INDENT = 214; CM_UNINDENT = 215; CM_MATCH = 216;
  CM_VMSG = 301; CM_VTOOL = 302; CM_VSTATUS = 303; CM_VLINES = 304;
  CM_TOS2 = 401; CM_TWIN = 402; CM_TDOS = 403; CM_OPTIONS = 404; CM_PARAMS = 405;
  CM_PNEW = 406; CM_POPEN = 407; CM_PADD = 408; CM_PREMOVE = 409; CM_PFILES = 410; CM_PCLOSE = 411;
  CM_PCARGO = 413; CM_PINFO = 414; CM_PBIN = 415;
  CM_COMPILE = 501; CM_SYNTAX = 502; CM_RUN = 503; CM_COMPALL = 504; CM_STOP = 505;
  CM_NEXTERR = 506; CM_PREVERR = 507; CM_INFO = 508;
  CM_CASCADE = 601; CM_TILE = 602; CM_NEXT = 603; CM_WINLIST = 604; CM_CLOSEALL = 605;
  CM_WIN0 = 610;                       { 610..625 : fenetres ouvertes (menu Fenetre) }
  CM_HELP = 701; CM_HELPOPT = 702; CM_LIBS = 703; CM_LANG = 704; CM_KEYS = 705; CM_ABOUT = 706;
  CM_MACROS = 707; CM_CARGOHLP = 708; CM_HELPWORD = 709;
  { propres a Rust Developer }
  CM_SYMBOLS = 217; CM_GODEF = 218; CM_OPENMOD = 219;
  CM_PAUSE = 230;

  { dialogues }
  DM_SAVEAS = 1; DM_GOTO = 3; DM_PARAMS = 4; DM_OPEN = 5; DM_POPEN = 6; DM_PNEW = 7;
  DM_WINLIST = 8; DM_PFILES = 9; DM_SYMS = 11; DM_EXAMPLES = 12; DM_DECLS = 13; DM_PCARGO = 14;
  DM_PBIN = 15;
  DM_DIR = 16;                         { Ouvrir un dossier (explorateur) }
  ID_DOK = 1; ID_DCANCEL = 2; ID_DEF = 20; ID_DLIST = 21;

  { --- limites et dimensions --- }
  MAXWIN = 16;                         { fenetres (sources, Messages, aide) }
  MAXLEN = 250;                        { longueur d'une ligne de source }
  SLOT = 256;                          { octets par ligne dans le bloc d'un document }
  { encodage d'un source (sources UTF-8) : page 850 (defaut d'un nouveau
    document), UTF-8, UTF-8 avec BOM (EF BB BF) }
  EN_850 = 0; EN_UTF8 = 1; EN_BOM = 2;
  { fin d'une ligne d'origine : aucune (derniere ligne), LF, CR LF, CR }
  OE_NONE = 0; OE_LF = 1; OE_CRLF = 2; OE_CR = 3;
  ORGSZ = 12;                          { origine d'une case : decalage, longueur+fin, pertes }
  MAXUN = 600;                         { unites (caracteres) d'une ligne d'origine analysees }
  MAXMSG = 400;                        { lignes de la fenetre Messages }
  MAXMF = 32;                          { fichiers cites par les messages }
  MAXPF = 32;                          { fichiers d'un projet }
  MAXBIN = 12;                         { programmes d'un projet (Cargo : [[bin]]) }
  MAXREC = 8;                          { fichiers recents }
  MAXPREC = 4;                         { dossiers recents (explorateur) }
  MAXTR = 400;                         { lignes de l'arbre de l'explorateur }
  MAXOPEN = 32;                        { dossiers deplies de l'explorateur }
  MAXGP = 16;                          { projets de la boite Telecharger des projets }
  UNDOSZ = 131072;                     { journal Annuler d'une fenetre }
  REDOSZ = 65536;                      { journal Retablir d'une fenetre }
  CHW = 8; CHH = 16;                   { cellule de la police du systeme }
  BRD = 3;                             { bordure des fenetres d'edition }
  TTLH = 20;                           { barre de titre }
  SBW = 16;                            { barres de defilement }
  STATH = 22;                          { barre d'etat }
  TBH = 28;                            { barre d'outils }
  GUTC = 6;                            { colonnes des numeros de ligne }
  TABSZ = 4;                           { tabulation : espaces }
  WK_EDIT = 1; WK_MSG = 2; WK_TREE = 3;
  DG_NONE = 0; DG_MOVE = 1; DG_SIZE = 2; DG_VTHUMB = 3; DG_HTHUMB = 4; DG_SEL = 5;

  { etat du lexeur au debut d'une ligne : hors de toute construction (0),
    dans un commentaire /* */ de profondeur 1 a 31 (les commentaires du
    Rust s'imbriquent), dans une chaine "..." (ou b"...", c"...") ouverte
    plus haut, dans une chaine brute r#"..."# dont le nombre de # est
    l'etat moins ST_RAW (0 a 15) }
  ST_NORMAL = 0; ST_CMT = 1; ST_CMTMAX = 31; ST_STR = 32; ST_RAW = 40; ST_RAWMAX = 55;
  { couleurs de la coloration (lisibles sur fond blanc en 16 couleurs) }
  C_TEXT = CLR_BLACK; C_KW = CLR_DARKBLUE; C_TYPE = CLR_DARKCYAN; C_STR = CLR_DARKRED;
  C_ESC = CLR_PINK; C_NUM = CLR_DARKPINK; C_CMT = CLR_DARKGREEN; C_ATTR = CLR_BROWN;
  C_BTYPE = CLR_BLUE; C_MACRO = CLR_RED; C_LIFE = CLR_DARKGRAY;
  { genres des messages }
  MK_INFO = 0; MK_ERR = 1; MK_WARN = 2; MK_OK = 3; MK_FAIL = 4; MK_HELP = 5; MK_PANIC = 6;
  { travaux de RUSTC }
  RK_NONE = 0; RK_COMPILE = 1; RK_SYNTAX = 2;
  { cibles }
  TG_OS2 = 0; TG_WIN = 1; TG_DOS = 2;
  { genres de projet }
  PK_NONE = 0; PK_RSP = 1; PK_CARGO = 2;
  PRG_SIG = $5453525A;                 { signature 'ZRST' ecrite par l'EDI dans ZRUSTC.PRG }

  { mots-clefs du Rust (le Rust distingue la casse ; chaque chaine fait
    au plus 255 caracteres) : stricts, puis reserves pour l'avenir }
  KW1 = ' as async await break const continue crate dyn else enum extern false fn for if impl in let loop ' +
        'match mod move mut pub ref return self Self static struct super trait true type unsafe use where ';
  KW2 = ' while union abstract become box do final macro override priv typeof unsized virtual yield try gen ';
  { types primitifs }
  BT1 = ' i8 i16 i32 i64 i128 isize u8 u16 u32 u64 u128 usize f32 f64 bool char str ';
  { types, traits et valeurs du prelude et de la bibliotheque std }
  LB1 = ' Vec String Option Some None Result Ok Err Box Rc Arc Weak Cell RefCell Mutex RwLock HashMap HashSet ' +
        'BTreeMap BTreeSet VecDeque BinaryHeap LinkedList Cow Ordering Range Duration Instant ';
  LB2 = ' Copy Clone Debug Default Display Drop Eq PartialEq Ord PartialOrd Hash Hasher Iterator ' +
        'IntoIterator DoubleEndedIterator ExactSizeIterator Extend FromIterator Fn FnMut FnOnce From Into ';
  LB3 = ' TryFrom TryInto AsRef AsMut ToString ToOwned Borrow Send Sync Sized Unpin Add Sub Mul Div Rem Neg ' +
        'Not Index IndexMut Deref DerefMut AddAssign SubAssign FromStr Error Formatter Chars Lines Entry ';
  LB4 = ' std core alloc io fmt collections fs env process mem cmp ops iter vec thread time sync rc cell ' +
        'num path prelude File Path PathBuf OpenOptions BufReader BufWriter BufRead Read Write Stdin ';
Type
  PStr = ^String;
  PLong = ^LongInt;
  PByte = ^Byte;
  TWin = Record
    Used : Boolean;
    Kind : LongInt;                    { WK_EDIT, WK_MSG ou WK_TREE (explorateur) }
    X, Y, W, H : LongInt;              { position dans la zone de travail (haut gauche) }
    Max : Boolean;
    FileName : String;                 { '' : sans nom }
    Untitled : LongInt;                { numero de SANSNOMn.RS }
    Modified : Boolean;
    ReadOnly : Boolean;                { aide, bibliotheques : lecture seule }
    NLines, Cap : LongInt;             { lignes, capacite du bloc }
    Mem : LongInt;                     { bloc : lignes (SLOT octets), index, pile libre, etats }
    IdxOfs, FreeOfs, StOfs : LongInt;
    FreeCnt : LongInt;
    StValid : LongInt;                 { etats de coloration valides pour les lignes 0..StValid-1 }
    CX, CY : LongInt;                  { curseur : colonne et ligne (0 = premiere) }
    TopL, LeftC : LongInt;             { defilement }
    SelOn : Boolean;
    SAX, SAY : LongInt;                { ancre de la selection }
    Num : LongInt;                     { numero affiche dans le titre }
    ShownMod : Boolean;                { etat Modifie dessine dans le titre }
    Caption : String[60];              { titre d'une fenetre sans fichier (aide...) }
    LexOn : Boolean;                   { fenetre de lecture coloree comme du Rust }
    { annuler / retablir : journaux (voir UndoBegin) }
    UMem, ULen, RMem, RLen : LongInt;
    UCurGrp : LongInt;                 { groupe en cours (action de l'utilisateur) }
    UTypeLine : LongInt;               { frappe en cours sur cette ligne (-1 : aucune) }
    UBroken : Boolean;                 { groupe trop gros : non enregistre }
    SavedGrp : LongInt;                { groupe au sommet du journal a l'enregistrement }
    { sources UTF-8 : encodage et fichier d'origine (voir LoadFile) }
    Enc : LongInt;                     { EN_850, EN_UTF8, EN_BOM : encodage a l'enregistrement }
    OrgUtf : Boolean;                  { les lignes d'origine sont lues comme de l'UTF-8 }
    Eol : LongInt;                     { fin de ligne des nouvelles lignes (0 : CR LF) }
    NoFinalEol : Boolean;              { pas de fin de ligne apres la derniere ligne }
    RawMem, RawLen : LongInt;          { octets du fichier tels quels (0 : aucun) }
    OrgOfs : LongInt;                  { origines des cases dans le bloc }
    LosMem, LosN, LosTot : LongInt;    { lignes d'origine a perte (voir LosBuild) }
  End;

Var
  Hab, Hmq, Frame, Client, MenuHw, CtxMenu, Dummy : LongInt;
  CW, CH : LongInt;                    { zone client }
  Wins : Array[0..MAXWIN - 1] Of TWin;
  ZOrd : Array[0..MAXWIN - 1] Of LongInt;  { ordre d'empilement : ZOrd[NZ-1] = active }
  NZ : LongInt;
  MsgWin : LongInt;                    { fenetre Messages (-1) }
  TreeWin : LongInt;                   { fenetre Explorateur (-1) }
  { explorateur (demande 378) : dossier ouvert (avec \ final, '' : aucun)
    et son arbre ; TrSel : ligne choisie }
  ExpDir : String;
  TrName : Array[0..MAXTR - 1] Of String[60];
  TrPath : Array[0..MAXTR - 1] Of String;
  TrLevel : Array[0..MAXTR - 1] Of LongInt;
  TrDir, TrOpen : Array[0..MAXTR - 1] Of Boolean;
  TrN, TrSel : LongInt;
  OpenDirs : Array[0..MAXOPEN - 1] Of String;
  OpenN : LongInt;
  PRecent : Array[1..MAXPREC] Of String;   { dossiers recents }
  { Telecharger un projet (demande 378) : depots Git, gardes dans
    RUSTDEV.INI ; GpSeen : GitProjets= lu (ou liste modifiee) : sinon le
    projet predefini }
  GpN : LongInt;
  GpName : Array[1..MAXGP] Of String[60];
  GpUrl, GpDir : Array[1..MAXGP] Of String;
  GpSeen : Boolean;
  IniTest : Boolean;                   { /TEST : IniSave ecrit le fichier d'essai }
  IniDir0 : String;                    { repertoire de travail au lancement (RUSTDEV.INI de repli) }
  MsgText : Array[0..MAXMSG - 1] Of String;
  MsgLine, MsgCol, MsgFile : Array[0..MAXMSG - 1] Of LongInt;
  MsgKind : Array[0..MAXMSG - 1] Of Byte;
  MsgCount, MsgSel : LongInt;
  MsgFiles : Array[0..MAXMF - 1] Of String;   { chemins complets cites par RUSTC }
  NMsgFiles : LongInt;
  InsMode : Boolean;
  Target : LongInt;                    { TG_OS2, TG_WIN, TG_DOS }
  RunParams : String;
  FindText, ReplText : String;
  FindCase, FindWord : Boolean;
  UntitledSeq, WinSeq : LongInt;
  StatusMsg, ShownTitle : String;
  ShowTool, ShowStatus, ShowLines : Boolean;
  { glisser de la souris }
  Drag, DragWin, DragDX, DragDY : LongInt;
  { repertoires }
  ExeDir, WorkDir, IniPath, StartDir : String;
  { options du compilateur }
  OptPause : Boolean;                  { pause a la fin de l'execution }
  OptErrLim : LongInt;                 { /ERRLIMIT:n }
  OptInc, OptOut, OptExtra : String;   { /I: (separes par ;), /O:, autres options }
  OptDefs : String;                    { /D: : symboles separes par ; (NOM ou NOM=valeur) }
  SmpDir : String;                     { repertoire des exemples (C:\RUST\) }
  { fichiers recents }
  Recent : Array[1..MAXREC] Of String;
  { projet (.RSP ou Cargo.toml) }
  ProjKind : LongInt;                  { PK_NONE, PK_RSP, PK_CARGO }
  ProjName, ProjOut : String;          { fichier du projet, Sortie= }
  ProjInc, ProjDefs : String;          { Inclure= et Definir= (cfg) du projet }
  ProjEd : String;                     { edition du projet (2015, 2018, 2021 ; '' : Options) }
  ProjPkg, ProjVer : String;           { nom et version du paquet (Nom= d'un .RSP) }
  ProjF : Array[1..MAXPF] Of String;
  ProjN : LongInt;
  ProjBinName, ProjBinRoot : Array[1..MAXBIN] Of String;   { programmes : nom, fichier racine }
  ProjBinN, ProjSel : LongInt;         { nombre de programmes, programme choisi }
  ProjLib : String;                    { [lib] path (src\lib.rs) }
  ProjDeps : String;                   { [dependencies] : noms (non pris en charge) }
  { dialogue courant (non modal) }
  DlgFr, DlgCl, DlgEf, DlgLb, DlgMode : LongInt;
  PendCmd : LongInt;                   { commande a reprendre apres Enregistrer sous }
  CloseCmd : LongInt;                  { fermeture en cours : CM_CLOSE, CM_CLOSEALL ou CM_EXIT }
  DlgPrompt, DlgDir : String;
  { boites Information, A propos, Compilation, Options, Rechercher }
  InfoFr, AboutFr, CompFr, CompCl, CompPrevAct, OptFr, OptCl, FindFr, FindCl : LongInt;
  FindRepl : Boolean;
  PrgMem : LongInt;                    { \SHAREMEM\ZRUSTC.PRG }
  CompLastCnt, CompLastPaint : LongInt;
  InModal : LongInt;                   { boite de message ouverte : minuterie suspendue }
  EditSeq : LongInt;                   { incremente a chaque modification d'un texte }
  NameZ, NameZ2, TxtBuf, FailBuf : Array[0..1023] Of Byte;
  ArgBuf : Array[0..4095] Of Byte;
  ArgLen, ArgStart0 : LongInt;
  MenuT : Array[0..8191] Of Byte;
  MenuLen : LongInt;
  Qmsg : Array[0..7] Of LongInt;
  ClipBuf : Array[0..32767] Of Byte;
  TestMode : Boolean;

{ --- PMWIN.DLL, PMGPI.DLL, PMVIOP.DLL, DOSCALLS.DLL --- }
Function WinInitialize(Fl : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMsgQueue(Hab, N : LongInt) : LongInt; External 'PMWIN';
Function WinGetMsg(Hab, P, HF, First, Last : LongInt) : LongInt; External 'PMWIN';
Function WinDispatchMsg(Hab, P : LongInt) : LongInt; External 'PMWIN';
Function WinRegisterClass(Hab, PName, Proc, Style, Cb : LongInt) : LongInt; External 'PMWIN';
Function WinCreateStdWindow(HPar, Style, PFl, PCls, PTitle, CStyle, Hmod, Id, PClient : LongInt) : LongInt; External 'PMWIN';
Function WinCreateWindow(HPar, PCls, PName, Style, X, Y, Cx, Cy, HOwn, HBehind, Id, PCtl, PPres : LongInt) : LongInt; External 'PMWIN';
Function WinDestroyWindow(H : LongInt) : LongInt; External 'PMWIN';
Function WinDefWindowProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinBeginPaint(H, Hps, P : LongInt) : LongInt; External 'PMWIN';
Function WinEndPaint(Hps : LongInt) : LongInt; External 'PMWIN';
Function WinFillRect(Hps, P, C : LongInt) : LongInt; External 'PMWIN';
Function WinDrawText(Hps, Cch, P, PR, Fg, Bg, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinInvalidateRect(H, P, Inc : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowRect(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowPos(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowPos(H, HB, X, Y, Cx, Cy, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinMessageBox(HPar, HOwn, PText, PCap, Id, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinPopupMenu(HPar, HOwn, HMenu, X, Y, Id, Fs : LongInt) : LongInt; External 'PMWIN';
Function WinOpenClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinEmptyClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinSetClipbrdData(Hab, Data, Fmt, Info : LongInt) : LongInt; External 'PMWIN';
Function WinQueryClipbrdData(Hab, Fmt : LongInt) : LongInt; External 'PMWIN';
Function WinCloseClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinPostMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinSendMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMenu(HPar, P : LongInt) : LongInt; External 'PMWIN';
Function WinQuerySysValue(HD, Ix : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowText(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowText(H, Cch, P : LongInt) : LongInt; External 'PMWIN';
Function WinSetFocus(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinSetActiveWindow(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinQueryActiveWindow(HD : LongInt) : LongInt; External 'PMWIN';
Function WinSetPointer(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinQuerySysPointer(HD, Id, Ld : LongInt) : LongInt; External 'PMWIN';
Function WinSetCapture(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinWindowFromID(H, Id : LongInt) : LongInt; External 'PMWIN';
Function WinUpdateWindow(H : LongInt) : LongInt; External 'PMWIN';
Function WinStartTimer(Hab, H, Id, Dt : LongInt) : LongInt; External 'PMWIN';
Function WinStopTimer(Hab, H, Id : LongInt) : LongInt; External 'PMWIN';
Function WinAlarm(HD, Fl : LongInt) : LongInt; External 'PMWIN';
Function GpiSetColor(Hps, C : LongInt) : LongInt; External 'PMGPI';
Function GpiMove(Hps, P : LongInt) : LongInt; External 'PMGPI';
Function GpiLine(Hps, P : LongInt) : LongInt; External 'PMGPI';
Function GpiDrawBits(Hps, PBits, Pbmi, N, P, Rop, Fl : LongInt) : LongInt; External 'PMGPI';
Function WinInitShield(Hab, Hmq : LongInt) : LongInt; External 'PMVIOP' Name 'WININITSHIELD';
Function WinCreateConsole(Own, PTitle, Fl, PH : LongInt) : LongInt; External 'PMVIOP' Name 'WINCREATECONSOLE';
Function DosAllocMem(PPb, Cb, Flag : LongInt) : LongInt; External 'DOSCALLS';
Function DosFreeMem(P : LongInt) : LongInt; External 'DOSCALLS';
Function DosExecPgm(PObj, CbObj, Flags, PArg, PEnv, PRes, PName : LongInt) : LongInt; External 'DOSCALLS';
Function DosSetDefaultDisk(Disk : LongInt) : LongInt; External 'DOSCALLS';
Function DosSetCurrentDir(PName : LongInt) : LongInt; External 'DOSCALLS';
Function SetStdHandle(N, H : LongInt) : LongInt; External 'DOSCALLS';
Function KSes(Op, P1, P2 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnSesCtl';
Function KTicks : LongInt; External 'DOSCALLS' Name 'GetTickCount';
Function DosWaitChild(Action, Option, PRes, PPid, Pid : LongInt) : LongInt; External 'DOSCALLS';
Function DosKillProcess(Action, Pid : LongInt) : LongInt; External 'DOSCALLS';
Function DosAllocSharedMem(PPb, PName, Cb, Flag : LongInt) : LongInt; External 'DOSCALLS';
Function DosGetNamedSharedMem(PPb, PName, Flag : LongInt) : LongInt; External 'DOSCALLS';

{ ==================================================================== }
{ Utilitaires                                                           }
{ ==================================================================== }

Procedure WrB(A, V : LongInt);
Var Q : PByte;
Begin
  Q := Pointer(A);
  Q^ := V;
End;

Function RdB(A : LongInt) : LongInt;
Var Q : PByte;
Begin
  Q := Pointer(A);
  RdB := Q^;
End;

Procedure WrL(A, V : LongInt);
Var Q : PLong;
Begin
  Q := Pointer(A);
  Q^ := V;
End;

Function RdL(A : LongInt) : LongInt;
Var Q : PLong;
Begin
  Q := Pointer(A);
  RdL := Q^;
End;

Procedure WrW(A, V : LongInt);
Begin
  WrB(A, V And 255);
  WrB(A + 1, (V Shr 8) And 255);
End;

Procedure PutZ(A : LongInt; S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do WrB(A + K - 1, Ord(S[K]));
  WrB(A + Length(S), 0);
End;

Function GetZ(A : LongInt) : String;
Var S : String; C : LongInt;
Begin
  S := '';
  If A <> 0 Then
  Begin
    C := RdB(A);
    While (C <> 0) And (Length(S) < 255) Do
    Begin
      S := S + Chr(C);
      Inc(A);
      C := RdB(A);
    End;
  End;
  GetZ := S;
End;

Function Z(S : String) : LongInt;
Begin
  PutZ(LongInt(@NameZ), S);
  Z := LongInt(@NameZ);
End;

Function Z2(S : String) : LongInt;
Begin
  PutZ(LongInt(@NameZ2), S);
  Z2 := LongInt(@NameZ2);
End;

Function IStr(V : LongInt) : String;
Var S : String;
Begin
  Str(V, S);
  IStr := S;
End;

{ nombre avec separateur des milliers (espace) }
Function NStr(V : LongInt) : String;
Var S, R : String; K, N : LongInt;
Begin
  S := IStr(V);
  R := '';
  N := 0;
  For K := Length(S) DownTo 1 Do
  Begin
    If (N > 0) And (N Mod 3 = 0) And (S[K] <> '-') Then R := ' ' + R;
    R := S[K] + R;
    Inc(N);
  End;
  NStr := R;
End;

{ duree en millisecondes -> "3,2 s" }
Function SecStr(Ms : LongInt) : String;
Begin
  If Ms < 0 Then Ms := 0;
  SecStr := IStr(Ms Div 1000) + ',' + IStr((Ms Mod 1000) Div 100) + ' s';
End;

Function Lo16(V : LongInt) : LongInt;
Begin
  Lo16 := V And $FFFF;
End;

Function Hi16(V : LongInt) : LongInt;
Begin
  Hi16 := (V Shr 16) And $FFFF;
End;

Function S16(V : LongInt) : LongInt;
Begin
  V := V And $FFFF;
  If V >= $8000 Then V := V - $10000;
  S16 := V;
End;

Function MinI(A, B : LongInt) : LongInt;
Begin
  If A < B Then MinI := A Else MinI := B;
End;

Function MaxI(A, B : LongInt) : LongInt;
Begin
  If A > B Then MaxI := A Else MaxI := B;
End;

Function UpStr(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do S[K] := UpCase(S[K]);
  UpStr := S;
End;

Function Spaces(N : LongInt) : String;
Var S : String;
Begin
  S := '';
  While (N > 0) And (Length(S) < 255) Do
  Begin
    S := S + ' ';
    Dec(N);
  End;
  Spaces := S;
End;

Function TrimR(S : String) : String;
Begin
  While (Length(S) > 0) And (S[Length(S)] = ' ') Do Delete(S, Length(S), 1);
  TrimR := S;
End;

Function Trim(S : String) : String;
Begin
  While (Length(S) > 0) And (S[1] = ' ') Do Delete(S, 1, 1);
  Trim := TrimR(S);
End;

{ nombre d'espaces au debut de S }
Function IndentOf(S : String) : LongInt;
Var K : LongInt;
Begin
  K := 0;
  While (K < Length(S)) And (S[K + 1] = ' ') Do Inc(K);
  IndentOf := K;
End;

Function IsIdCh(C : Char) : Boolean;
Begin
  IsIdCh := ((C >= 'A') And (C <= 'Z')) Or ((C >= 'a') And (C <= 'z')) Or
            ((C >= '0') And (C <= '9')) Or (C = '_');
End;

Function IsLetter(C : Char) : Boolean;
Begin
  IsLetter := ((C >= 'A') And (C <= 'Z')) Or ((C >= 'a') And (C <= 'z')) Or (C = '_');
End;

Function IsDigit(C : Char) : Boolean;
Begin
  IsDigit := (C >= '0') And (C <= '9');
End;

{ position de T dans S a partir de l'indice K (0 : absent) }
Function PosFrom(T, S : String; K : LongInt) : LongInt;
Var P : LongInt;
Begin
  PosFrom := 0;
  If K < 1 Then K := 1;
  If K > Length(S) Then Exit;
  P := Pos(T, Copy(S, K, 255));
  If P > 0 Then PosFrom := P + K - 1;
End;

{ copie memoire avec recouvrement }
Procedure MemMove(Src, Dst, N : LongInt);
Var Ps, Pd : PByte;
Begin
  If N <= 0 Then Exit;
  Ps := Pointer(Src); Pd := Pointer(Dst);
  Move(Ps^, Pd^, N);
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

Function FileSizeOf(N : String) : LongInt;
Var F : File; R : LongInt;
Begin
  FileSizeOf := -1;
  Assign(F, N);
  {$I-} Reset(F, 1); {$I+}
  R := IOResult;
  If R = 0 Then
  Begin
    FileSizeOf := FileSize(F);
    Close(F);
  End;
End;

{ repertoire d'un chemin (avec \ final), nom sans repertoire, extension }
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

Function ChangeExt(S, E : String) : String;
Var K : LongInt;
Begin
  K := Length(S);
  While (K > 0) And (S[K] <> '.') And (S[K] <> '\') And (S[K] <> ':') Do Dec(K);
  If (K > 0) And (S[K] = '.') Then S := Copy(S, 1, K - 1);
  ChangeExt := S + E;
End;

Function ExtOf(S : String) : String;
Var K : LongInt;
Begin
  K := Length(S);
  While (K > 0) And (S[K] <> '.') And (S[K] <> '\') And (S[K] <> ':') Do Dec(K);
  If (K > 0) And (S[K] = '.') Then ExtOf := UpStr(Copy(S, K, 255)) Else ExtOf := '';
End;

Function HasExt(S : String) : Boolean;
Begin
  HasExt := ExtOf(S) <> '';
End;

{ chemin complet (lecteur et repertoire courants) }
Function FullPath(S : String) : String;
Begin
  If S = '' Then FullPath := ''
  Else FullPath := UpStr(FExpand(S));
End;

{ chemin relatif au repertoire D si le fichier y est, sinon complet }
Function RelTo(S, D : String) : String;
Begin
  If (D <> '') And (UpStr(DirOf(S)) = UpStr(D)) Then RelTo := NameOf(S) Else RelTo := S;
End;

{ le repertoire D (avec \ final) accepte-t-il un nouveau fichier ? }
Function DirWritable(D : String) : Boolean;
Var F : Text; R : LongInt;
Begin
  Assign(F, D + 'RUSTDEV.$$$');
  {$I-} Rewrite(F); {$I+}
  R := IOResult;
  DirWritable := R = 0;
  If R = 0 Then
  Begin
    Close(F);
    {$I-} Erase(F); {$I+}
    R := IOResult;
  End;
End;

{ caracteres du CP850 pour les accents des messages }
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
        'e' : R := R + Chr(130);       { e aigu }
        'E' : R := R + Chr(144);       { E aigu }
        'g' : R := R + Chr(138);       { e grave }
        'a' : R := R + Chr(133);       { a grave }
        'c' : R := R + Chr(135);       { c cedille }
        'o' : R := R + Chr(147);       { o circonflexe }
        'i' : R := R + Chr(140);       { i circonflexe }
        'u' : R := R + Chr(150);       { u circonflexe }
        'x' : R := R + Chr(136);       { e circonflexe }
        't' : R := R + Chr(139);       { i trema }
        'A' : R := R + Chr(131);       { a circonflexe }
      Else R := R + S[K];
      End;
    End
    Else R := R + S[K];
    Inc(K);
  End;
  Acc := R;
End;

{ journal du mode /TEST : sortie standard et port serie COM1 }
Procedure Log(S : String);
Var I, C : LongInt;
Begin
  WriteLn(S);
  S := S + Chr(13) + Chr(10);
  For I := 1 To Length(S) Do
  Begin
    C := Ord(S[I]);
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
End;

{ boites de message : la minuterie de compilation est suspendue tant
  qu'une boite modale est ouverte (InModal) }
Procedure ShowMsg(Text, Cap : String; Fl : LongInt);
Begin
  If TestMode Then
  Begin
    Log('[' + Cap + '] ' + Text);
    Exit;
  End;
  Inc(InModal);
  Dummy := WinMessageBox(HWND_DESKTOP, Frame, Z(Text), Z2(Cap), 0, Fl Or MB_MOVEABLE);
  Dec(InModal);
End;

Function AskYesNo(Text, Cap : String; Fl : LongInt) : LongInt;
Begin
  Inc(InModal);
  AskYesNo := WinMessageBox(HWND_DESKTOP, Frame, Z(Text), Z2(Cap), 0, Fl Or MB_MOVEABLE);
  Dec(InModal);
End;

{ messages de plus de 255 caracteres (limite des chaines) : texte cumule
  dans LBuf par LAdd, puis affiche par LMsgBox }
Var
  LBuf : Array[0..4095] Of Byte;
  LLen : LongInt;

Procedure LClr;
Begin
  LLen := 0;
  LBuf[0] := 0;
End;

Procedure LAdd(S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If LLen < 4094 Then
    Begin
      LBuf[LLen] := Ord(S[K]);
      Inc(LLen);
    End;
  LBuf[LLen] := 0;
End;

Function LMsgBox(Cap : String; Fl : LongInt) : LongInt;
Begin
  Inc(InModal);
  LMsgBox := WinMessageBox(HWND_DESKTOP, Frame, LongInt(@LBuf), Z2(Cap), 0, Fl Or MB_MOVEABLE);
  Dec(InModal);
End;

{ ==================================================================== }
{ Documents : lignes dans un bloc DosAllocMem                           }
{ ==================================================================== }
{ Bloc d'un document de capacite C : C lignes de SLOT octets (chaines
  Pascal), puis l'index (C LongInt : ligne -> numero de case), la pile
  des cases libres (C LongInt) et l'etat du lexeur au debut de chaque
  ligne (C octets). Inserer ou supprimer une ligne deplace seulement
  l'index. Sources UTF-8 : puis l'origine de chaque case (ORGSZ octets :
  decalage de la ligne dans le fichier d'origine RawMem ou -1, longueur
  plus fin de ligne OE_* dans les 4 bits du haut, nombre de caracteres
  a perte), voir LoadFile et SaveFile. }

Function BlockSize(C : LongInt) : LongInt;
Begin
  BlockSize := C * SLOT + C * 4 + C * 4 + C + C * ORGSZ;
End;

Function AllocBlock(C : LongInt) : LongInt;
Var P : LongInt;
Begin
  P := 0;
  If DosAllocMem(LongInt(@P), C, $13) <> 0 Then P := 0;
  AllocBlock := P;
End;

Procedure SetLayout(W : LongInt);
Begin
  Wins[W].IdxOfs := Wins[W].Cap * SLOT;
  Wins[W].FreeOfs := Wins[W].IdxOfs + Wins[W].Cap * 4;
  Wins[W].StOfs := Wins[W].FreeOfs + Wins[W].Cap * 4;
  Wins[W].OrgOfs := Wins[W].StOfs + Wins[W].Cap;
End;

Function SlotOf(W, I : LongInt) : LongInt;
Begin
  SlotOf := RdL(Wins[W].Mem + Wins[W].IdxOfs + I * 4);
End;

Function LineAddr(W, I : LongInt) : LongInt;
Begin
  LineAddr := Wins[W].Mem + SlotOf(W, I) * SLOT;
End;

Function GetLine(W, I : LongInt) : String;
Var P : PStr;
Begin
  If (W < 0) Or (I < 0) Or (I >= Wins[W].NLines) Then GetLine := ''
  Else
  Begin
    P := Pointer(LineAddr(W, I));
    GetLine := P^;
  End;
End;

Function LineLen(W, I : LongInt) : LongInt;
Begin
  If (I < 0) Or (I >= Wins[W].NLines) Then LineLen := 0
  Else LineLen := RdB(LineAddr(W, I));
End;

{ --- marques des messages : une ligne inseree ou supprimee dans un
  fichier decale les lignes des messages qui le concernent --- }
Function FileIdx(N : String) : LongInt;
Var K : LongInt;
Begin
  FileIdx := -1;
  If N = '' Then Exit;
  For K := 0 To NMsgFiles - 1 Do
    If MsgFiles[K] = N Then
    Begin
      FileIdx := K;
      Exit;
    End;
End;

Procedure MsgShift(W, I, D : LongInt);
Var F, K : LongInt;
Begin
  If (MsgCount = 0) Or (Wins[W].FileName = '') Then Exit;
  F := FileIdx(Wins[W].FileName);
  If F < 0 Then Exit;
  For K := 0 To MsgCount - 1 Do
    If (MsgFile[K] = F) And (MsgLine[K] > I) Then
    Begin
      If (D < 0) And (MsgLine[K] = I + 1) Then Continue;
      MsgLine[K] := MaxI(1, MsgLine[K] + D);
    End;
End;

{ ==================================================================== }
{ Annuler / Retablir                                                    }
{ ==================================================================== }
{ Chaque fenetre d'edition a deux journaux (blocs DosAllocMem) : Annuler
  (UMem, ULen) et Retablir (RMem, RLen). Les trois operations de base sur
  les lignes y ecrivent leur inverse : SetLine (U_SET : ancien texte),
  DocIns (U_INS : la ligne inseree) et DocDel (U_DEL : texte de la ligne
  supprimee). Un enregistrement : longueur (1 octet), texte, puis un
  en-tete de 18 octets (genre, longueur, ligne, groupe, colonne et ligne
  du curseur) : on peut le lire depuis la fin (Annuler) ou depuis le debut
  (oubli des plus anciens quand le journal est plein). Une action de
  l'utilisateur (frappe sur une ligne, Entree, Coller, Remplacer tout...)
  forme un groupe (UndoBegin) ; Annuler defait tout le dernier groupe et
  ecrit les inverses dans Retablir, et reciproquement. }

Const
  U_SET = 1; U_INS = 2; U_DEL = 3;
  UHDR = 18;

Var
  UTarget : LongInt;                   { 0 : action (Annuler, efface Retablir), 1 : Retablir, 2 : Annuler }
  UndoOff : Boolean;                   { chargement d'un fichier : pas de journal }
  UGrpSeq : LongInt;
  UBegX, UBegY : LongInt;              { curseur au debut du groupe }

Procedure UndoAlloc(W : LongInt);
Begin
  Wins[W].UMem := 0; Wins[W].RMem := 0;
  Wins[W].ULen := 0; Wins[W].RLen := 0;
  If DosAllocMem(LongInt(@Wins[W].UMem), UNDOSZ, $13) <> 0 Then Wins[W].UMem := 0;
  If DosAllocMem(LongInt(@Wins[W].RMem), REDOSZ, $13) <> 0 Then Wins[W].RMem := 0;
  Wins[W].UCurGrp := 0; Wins[W].UTypeLine := -1; Wins[W].UBroken := False; Wins[W].SavedGrp := 0;
End;

Procedure UndoFree(W : LongInt);
Begin
  If Wins[W].UMem <> 0 Then Dummy := DosFreeMem(Wins[W].UMem);
  If Wins[W].RMem <> 0 Then Dummy := DosFreeMem(Wins[W].RMem);
  Wins[W].UMem := 0; Wins[W].RMem := 0; Wins[W].ULen := 0; Wins[W].RLen := 0;
End;

{ groupe de l'enregistrement au sommet d'un journal (0 : vide) }
Function TopGrp(M, L : LongInt) : LongInt;
Begin
  If (M = 0) Or (L < UHDR + 1) Then TopGrp := 0
  Else TopGrp := RdL(M + L - UHDR + 6);
End;

{ debut d'une action : nouveau groupe, sauf frappe continue sur la meme
  ligne (Typing) }
Procedure UndoBegin(W : LongInt; Typing : Boolean);
Begin
  If (W < 0) Or (Wins[W].Kind <> WK_EDIT) Then Exit;
  If Typing And (Wins[W].UTypeLine = Wins[W].CY) And (Wins[W].UCurGrp <> 0) And
     (TopGrp(Wins[W].UMem, Wins[W].ULen) = Wins[W].UCurGrp) Then Exit;
  Inc(UGrpSeq);
  Wins[W].UCurGrp := UGrpSeq;
  Wins[W].UBroken := False;
  UBegX := Wins[W].CX; UBegY := Wins[W].CY;
  If Typing Then Wins[W].UTypeLine := Wins[W].CY Else Wins[W].UTypeLine := -1;
End;

{ oublier les groupes les plus anciens jusqu'a liberer Need octets ; faux
  si le groupe en cours lui-meme ne tient pas }
Function UndoTrim(W, Need : LongInt) : Boolean;
Var M, P, G, L : LongInt;
Begin
  UndoTrim := False;
  M := Wins[W].UMem;
  While UNDOSZ - Wins[W].ULen < Need Do
  Begin
    If Wins[W].ULen = 0 Then Exit;
    { groupe du premier enregistrement }
    L := RdB(M);
    G := RdL(M + 1 + L + 6);
    If G = Wins[W].UCurGrp Then Exit;
    P := 0;
    While P < Wins[W].ULen Do
    Begin
      L := RdB(M + P);
      If RdL(M + P + 1 + L + 6) <> G Then Break;
      P := P + L + 1 + UHDR;
    End;
    MemMove(M + P, M, Wins[W].ULen - P);
    Wins[W].ULen := Wins[W].ULen - P;
  End;
  UndoTrim := True;
End;

Procedure URec(W, Kind, Line : LongInt; Const S : String);
Var M, L, N, Sz, P, K : LongInt;
Begin
  If UndoOff Or (Wins[W].Kind <> WK_EDIT) Or Wins[W].ReadOnly Then Exit;
  If UTarget = 1 Then Begin M := Wins[W].RMem; L := Wins[W].RLen; Sz := REDOSZ; End
  Else
  Begin
    M := Wins[W].UMem; L := Wins[W].ULen; Sz := UNDOSZ;
    { une nouvelle modification rend Retablir caduc }
    If UTarget = 0 Then Wins[W].RLen := 0;
  End;
  If M = 0 Then Exit;
  If (UTarget = 0) And Wins[W].UBroken Then Exit;
  N := Length(S);
  If L + N + 1 + UHDR > Sz Then
  Begin
    If UTarget = 1 Then
    Begin
      { Retablir plein : on le vide (rare) }
      Wins[W].RLen := 0;
      L := 0;
    End
    Else If Not UndoTrim(W, N + 1 + UHDR) Then
    Begin
      { action plus grosse que le journal : on ne peut plus l'annuler }
      Wins[W].ULen := 0;
      Wins[W].UBroken := True;
      Exit;
    End
    Else L := Wins[W].ULen;
  End;
  P := M + L;
  WrB(P, N);
  For K := 1 To N Do WrB(P + K, Ord(S[K]));
  P := P + N + 1;
  WrB(P, Kind); WrB(P + 1, N);
  WrL(P + 2, Line); WrL(P + 6, Wins[W].UCurGrp);
  WrL(P + 10, UBegX); WrL(P + 14, UBegY);
  If UTarget = 1 Then Wins[W].RLen := L + N + 1 + UHDR Else Wins[W].ULen := L + N + 1 + UHDR;
End;

Procedure Touch(W, I : LongInt);
Begin
  If I < Wins[W].StValid Then Wins[W].StValid := MaxI(0, I);
  Wins[W].Modified := True;
  Inc(EditSeq);
End;

{ ecrire la ligne I sans journal (DocIns, chargement) }
Procedure PutLine(W, I : LongInt; S : String);
Var P : PStr;
Begin
  If Length(S) > MAXLEN Then S := Copy(S, 1, MAXLEN);
  P := Pointer(LineAddr(W, I));
  P^ := S;
End;

Procedure SetLine(W, I : LongInt; S : String);
Var P : PStr;
Begin
  If (I < 0) Or (I >= Wins[W].NLines) Then Exit;
  If Length(S) > MAXLEN Then S := Copy(S, 1, MAXLEN);
  P := Pointer(LineAddr(W, I));
  If P^ = S Then Exit;
  URec(W, U_SET, I, P^);
  P^ := S;
  Touch(W, I + 1);
End;

{ nouveau document vide de capacite C (aucune ligne) }
Function DocInit(W, C : LongInt) : Boolean;
Var K : LongInt;
Begin
  DocInit := False;
  If C < 256 Then C := 256;
  Wins[W].Mem := AllocBlock(BlockSize(C));
  If Wins[W].Mem = 0 Then Exit;
  Wins[W].Cap := C;
  SetLayout(W);
  { cases libres : C-1 ... 0 (la case 0 sort en premier) }
  For K := 0 To C - 1 Do WrL(Wins[W].Mem + Wins[W].FreeOfs + K * 4, C - 1 - K);
  Wins[W].FreeCnt := C;
  Wins[W].NLines := 0;
  Wins[W].StValid := 0;
  UndoAlloc(W);
  DocInit := True;
End;

Procedure DocFree(W : LongInt);
Begin
  If Wins[W].Mem <> 0 Then Dummy := DosFreeMem(Wins[W].Mem);
  If Wins[W].RawMem <> 0 Then Dummy := DosFreeMem(Wins[W].RawMem);
  If Wins[W].LosMem <> 0 Then Dummy := DosFreeMem(Wins[W].LosMem);
  Wins[W].RawMem := 0; Wins[W].RawLen := 0;
  Wins[W].LosMem := 0; Wins[W].LosN := 0; Wins[W].LosTot := 0;
  Wins[W].Mem := 0;
  Wins[W].Cap := 0;
  Wins[W].NLines := 0;
  UndoFree(W);
End;

{ doubler la capacite }
Function DocGrow(W : LongInt) : Boolean;
Var NC, NM, K, OldCap, OldMem, OldIdx, OldSt, OldOrg : LongInt;
Begin
  DocGrow := False;
  OldCap := Wins[W].Cap;
  NC := OldCap * 2;
  NM := AllocBlock(BlockSize(NC));
  If NM = 0 Then Exit;
  OldMem := Wins[W].Mem;
  OldIdx := OldMem + Wins[W].IdxOfs;
  OldSt := OldMem + Wins[W].StOfs;
  OldOrg := OldMem + Wins[W].OrgOfs;
  MemMove(OldMem, NM, OldCap * SLOT);
  Wins[W].Mem := NM;
  Wins[W].Cap := NC;
  SetLayout(W);
  MemMove(OldIdx, NM + Wins[W].IdxOfs, OldCap * 4);
  MemMove(OldSt, NM + Wins[W].StOfs, OldCap);
  MemMove(OldOrg, NM + Wins[W].OrgOfs, OldCap * ORGSZ);
  { nouvelles cases libres OldCap..NC-1, au-dessous des anciennes libres }
  MemMove(OldMem + OldCap * SLOT + OldCap * 4, NM + Wins[W].FreeOfs + (NC - OldCap) * 4, Wins[W].FreeCnt * 4);
  For K := 0 To NC - OldCap - 1 Do WrL(NM + Wins[W].FreeOfs + K * 4, NC - 1 - K);
  Wins[W].FreeCnt := Wins[W].FreeCnt + NC - OldCap;
  Dummy := DosFreeMem(OldMem);
  DocGrow := True;
End;

{ inserer la ligne S avant la ligne I (I = NLines : a la fin) }
Function DocIns(W, I : LongInt; S : String) : Boolean;
Var Sl, A : LongInt;
Begin
  DocIns := False;
  If Wins[W].FreeCnt = 0 Then
    If Not DocGrow(W) Then
    Begin
      ShowMsg(Acc('M^emoire insuffisante : le fichier est trop grand.'), PRODUCT, MB_OK Or MB_ERROR);
      Exit;
    End;
  Dec(Wins[W].FreeCnt);
  Sl := RdL(Wins[W].Mem + Wins[W].FreeOfs + Wins[W].FreeCnt * 4);
  A := Wins[W].Mem + Wins[W].IdxOfs;
  MemMove(A + I * 4, A + (I + 1) * 4, (Wins[W].NLines - I) * 4);
  WrL(A + I * 4, Sl);
  Inc(Wins[W].NLines);
  WrB(Wins[W].Mem + Sl * SLOT, 0);
  { ligne nouvelle : sans origine dans le fichier (sources UTF-8) }
  WrL(Wins[W].Mem + Wins[W].OrgOfs + Sl * ORGSZ, -1);
  PutLine(W, I, S);
  URec(W, U_INS, I, '');
  Touch(W, I);
  If Not UndoOff Then MsgShift(W, I, 1);
  DocIns := True;
End;

Procedure DocDel(W, I : LongInt);
Var A : LongInt;
Begin
  If (I < 0) Or (I >= Wins[W].NLines) Then Exit;
  URec(W, U_DEL, I, GetLine(W, I));
  A := Wins[W].Mem + Wins[W].IdxOfs;
  WrL(Wins[W].Mem + Wins[W].FreeOfs + Wins[W].FreeCnt * 4, SlotOf(W, I));
  Inc(Wins[W].FreeCnt);
  MemMove(A + (I + 1) * 4, A + I * 4, (Wins[W].NLines - I - 1) * 4);
  Dec(Wins[W].NLines);
  Touch(W, I);
  MsgShift(W, I, -1);
End;

Function UndoAvail(W : LongInt) : Boolean;
Begin
  UndoAvail := (W >= 0) And (Wins[W].Kind = WK_EDIT) And (Wins[W].ULen > 0);
End;

Function RedoAvail(W : LongInt) : Boolean;
Begin
  RedoAvail := (W >= 0) And (Wins[W].Kind = WK_EDIT) And (Wins[W].RLen > 0);
End;

{ defaire le dernier groupe du journal Annuler (Redo faux) ou Retablir
  (Redo vrai) ; rend faux si le journal est vide }
Function UndoStep(W : LongInt; Redo : Boolean) : Boolean;
Var M, G, H, N, Kind, Line, K, X, Y : LongInt; S : String;
Begin
  UndoStep := False;
  If (W < 0) Or (Wins[W].Kind <> WK_EDIT) Then Exit;
  If Redo Then Begin M := Wins[W].RMem; N := Wins[W].RLen; End
  Else Begin M := Wins[W].UMem; N := Wins[W].ULen; End;
  If (M = 0) Or (N <= 0) Then Exit;
  G := TopGrp(M, N);
  Inc(UGrpSeq);
  Wins[W].UCurGrp := UGrpSeq;
  Wins[W].UBroken := False;
  UBegX := Wins[W].CX; UBegY := Wins[W].CY;
  If Redo Then UTarget := 2 Else UTarget := 1;
  X := Wins[W].CX; Y := Wins[W].CY;
  While (N > 0) And (TopGrp(M, N) = G) Do
  Begin
    H := M + N - UHDR;
    Kind := RdB(H);
    K := RdB(H + 1);
    Line := RdL(H + 2);
    X := RdL(H + 10); Y := RdL(H + 14);
    S := '';
    For N := 1 To K Do S := S + Chr(RdB(H - K + N - 1));
    N := H - K - 1 - M;
    If Redo Then Wins[W].RLen := N Else Wins[W].ULen := N;
    Case Kind Of
      U_SET : SetLine(W, Line, S);
      U_INS : DocDel(W, Line);
      U_DEL : If DocIns(W, Line, S) Then ;
    End;
    If Redo Then N := Wins[W].RLen Else N := Wins[W].ULen;
  End;
  UTarget := 0;
  Wins[W].UTypeLine := -1;
  Wins[W].SelOn := False;
  If Wins[W].NLines = 0 Then
  Begin
    UndoOff := True;
    If DocIns(W, 0, '') Then ;
    UndoOff := False;
  End;
  Wins[W].CX := X; Wins[W].CY := Y;
  { le texte est-il revenu a l'etat enregistre ? }
  Wins[W].Modified := TopGrp(Wins[W].UMem, Wins[W].ULen) <> Wins[W].SavedGrp;
  UndoStep := True;
End;

{ a l'enregistrement : l'etat courant devient l'etat "non modifie" }
Procedure UndoMarkSaved(W : LongInt);
Begin
  Wins[W].SavedGrp := TopGrp(Wins[W].UMem, Wins[W].ULen);
  Wins[W].UTypeLine := -1;
  Wins[W].UCurGrp := 0;
End;

{ ==================================================================== }
{ Coloration syntaxique du Rust                                         }
{ ==================================================================== }
{ LexLine analyse la ligne S qui commence dans l'etat St (ST_NORMAL ;
  ST_CMT..ST_CMTMAX : dans un commentaire /* */ de cette profondeur,
  les commentaires du Rust s'imbriquent ; ST_STR : dans une chaine
  "..." ouverte plus haut, une chaine du Rust peut tenir sur plusieurs
  lignes ; ST_RAW + n : dans une chaine brute r#"..."# a n "#") et rend
  l'etat a la fin de la ligne ; avec Paint, la couleur de chaque
  caractere est mise dans Col. Le meme code sert au calcul des etats de
  debut de ligne (StateAt) et au dessin. Le Rust distingue la casse :
  "Self" est un mot-clef, "SELF" un identificateur.
  Cas particuliers : 'a' est un caractere, 'a (sans apostrophe fermante
  juste apres) une duree de vie ou une etiquette de boucle ; "nom!" (pas
  "nom!=") est l'appel d'une macro ; r#type est un identificateur brut ;
  b"...", b'x', c"..." et br#"..."# sont des chaines d'octets, des
  octets et des chaines C ; #[...] et #![...] des attributs. }

Var
  Col : Array[0..257] Of LongInt;      { couleurs des caracteres de la ligne analysee }
  LexPaint : Boolean;

Procedure SetC(A, B, C : LongInt);
Var K : LongInt;
Begin
  If Not LexPaint Then Exit;
  If A < 1 Then A := 1;
  If B > 256 Then B := 256;
  For K := A To B Do Col[K] := C;
End;

Function LowStr(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If (S[K] >= 'A') And (S[K] <= 'Z') Then S[K] := Chr(Ord(S[K]) + 32);
  LowStr := S;
End;

{ mot-clef du Rust, strict ou reserve (casse exacte) ? }
Function IsRustKw(Const Wd : String) : Boolean;
Var T : String;
Begin
  T := ' ' + Wd + ' ';
  IsRustKw := (Pos(T, KW1) > 0) Or (Pos(T, KW2) > 0);
End;

{ type primitif (i32, u8, f64, bool, char, str...) ? }
Function IsRustPrim(Const Wd : String) : Boolean;
Begin
  IsRustPrim := Pos(' ' + Wd + ' ', BT1) > 0;
End;

{ nom du prelude ou de std (Vec, Option, HashMap, Display...) ? }
Function IsStdName(Const Wd : String) : Boolean;
Var T : String;
Begin
  T := ' ' + Wd + ' ';
  IsStdName := (Pos(T, LB1) > 0) Or (Pos(T, LB2) > 0) Or (Pos(T, LB3) > 0) Or (Pos(T, LB4) > 0);
End;

Function WordColor(Const Wd : String) : LongInt;
Begin
  If IsRustKw(Wd) Then WordColor := C_KW
  Else If IsRustPrim(Wd) Then WordColor := C_BTYPE
  Else If IsStdName(Wd) Then WordColor := C_TYPE
  Else WordColor := C_TEXT;
End;

Function IsHex(C : Char) : Boolean;
Begin
  IsHex := IsDigit(C) Or ((C >= 'a') And (C <= 'f')) Or ((C >= 'A') And (C <= 'F'));
End;

{ identificateur ou mot-clef en K ; suivi de "!" (et pas de "!=") :
  appel de macro ; rend l'indice qui suit }
Function LexIdent(Const S : String; K : LongInt) : LongInt;
Var J, N : LongInt;
Begin
  N := Length(S);
  J := K;
  While (J <= N) And IsIdCh(S[J]) Do Inc(J);
  If (J <= N) And (S[J] = '!') And Not ((J < N) And (S[J + 1] = '=')) And
     Not ((J - K = 4) And (Copy(S, K, 4) = 'self')) Then
  Begin
    SetC(K, J, C_MACRO);
    LexIdent := J + 1;
    Exit;
  End;
  If LexPaint Then SetC(K, J - 1, WordColor(Copy(S, K, J - K)));
  LexIdent := J;
End;

{ nombre en K : 1000, 1_000_000, 0xFF, 0o17, 0b1010, 3.14, 1e-3, 2.5E+10,
  suffixes de type (10u8, 1_000i64, 1e-3f64, 7usize) ; "1..10" est un
  intervalle (pas un reel) et "x.0" un champ de tuple }
Function LexNumber(Const S : String; K : LongInt) : LongInt;
Var J, N : LongInt;
Begin
  N := Length(S);
  J := K;
  If (S[J] = '0') And (J < N) And ((S[J + 1] = 'x') Or (S[J + 1] = 'X')) Then
  Begin
    J := J + 2;
    While (J <= N) And (IsHex(S[J]) Or (S[J] = '_')) Do Inc(J);
  End
  Else If (S[J] = '0') And (J < N) And ((S[J + 1] = 'o') Or (S[J + 1] = 'O')) Then
  Begin
    J := J + 2;
    While (J <= N) And (((S[J] >= '0') And (S[J] <= '7')) Or (S[J] = '_')) Do Inc(J);
  End
  Else If (S[J] = '0') And (J < N) And ((S[J + 1] = 'b') Or (S[J + 1] = 'B')) Then
  Begin
    J := J + 2;
    While (J <= N) And ((S[J] = '0') Or (S[J] = '1') Or (S[J] = '_')) Do Inc(J);
  End
  Else
  Begin
    While (J <= N) And (IsDigit(S[J]) Or (S[J] = '_')) Do Inc(J);
    { partie decimale : pas apres un "." (champ de tuple x.0.1), pas ".."
      (intervalle), pas ".nom" (methode : 1.max(2)) }
    If (J <= N) And (S[J] = '.') And Not ((K > 1) And (S[K - 1] = '.')) And
       ((J = N) Or ((S[J + 1] <> '.') And Not IsLetter(S[J + 1]))) Then
    Begin
      Inc(J);
      While (J <= N) And (IsDigit(S[J]) Or (S[J] = '_')) Do Inc(J);
    End;
    If (J < N) And ((S[J] = 'e') Or (S[J] = 'E')) And (IsDigit(S[J + 1]) Or
       (((S[J + 1] = '+') Or (S[J + 1] = '-')) And (J + 1 < N) And IsDigit(S[J + 2]))) Then
    Begin
      J := J + 2;
      While (J <= N) And (IsDigit(S[J]) Or (S[J] = '_')) Do Inc(J);
    End;
  End;
  { suffixe : u8, i32, f64, usize... }
  If (J <= N) And IsLetter(S[J]) Then
    While (J <= N) And IsIdCh(S[J]) Do Inc(J);
  SetC(K, J - 1, C_NUM);
  LexNumber := J;
End;

{ sequence d'echappement qui commence en J (la barre oblique) : \n, \t,
  \r, \0, \\, \', \", \x41, \u(1F600) ; rend l'indice qui suit }
Function LexEscape(Const S : String; J : LongInt) : LongInt;
Var E, N : LongInt;
Begin
  N := Length(S);
  E := J + 1;
  If E > N Then
  Begin
    LexEscape := E;
    Exit;
  End;
  If S[E] = 'x' Then
  Begin
    Inc(E);
    While (E <= N) And IsHex(S[E]) And (E - J < 4) Do Inc(E);
  End
  Else If (S[E] = 'u') And (E < N) And (S[E + 1] = '{') Then
  Begin
    E := E + 2;
    While (E <= N) And (S[E] <> '}') And (E - J < 12) Do Inc(E);
    If (E <= N) And (S[E] = '}') Then Inc(E);
  End
  Else Inc(E);
  SetC(J, E - 1, C_ESC);
  LexEscape := E;
End;

{ corps d'une chaine "..." a partir de K (apres le guillemet ouvrant) ;
  rend l'indice qui suit le guillemet fermant, 0 si la chaine continue
  sur la ligne suivante ; une barre oblique en fin de ligne continue la
  chaine sans le saut de ligne }
Function LexStrBody(Const S : String; K : LongInt) : LongInt;
Var J, N : LongInt;
Begin
  N := Length(S);
  J := K;
  While J <= N Do
  Begin
    If S[J] = '\' Then
    Begin
      If J = N Then
      Begin
        SetC(J, J, C_ESC);
        LexStrBody := 0;
        Exit;
      End;
      J := LexEscape(S, J);
    End
    Else If S[J] = '"' Then
    Begin
      SetC(J, J, C_STR);
      LexStrBody := J + 1;
      Exit;
    End
    Else
    Begin
      SetC(J, J, C_STR);
      Inc(J);
    End;
  End;
  LexStrBody := 0;
End;

{ fin d'une chaine brute a H "#" cherchee a partir de K : indice du
  dernier caractere du delimiteur fermant ("###), 0 si elle continue }
Function RawClose(Const S : String; K, H : LongInt) : LongInt;
Var J, E, N : LongInt;
Begin
  RawClose := 0;
  N := Length(S);
  J := K;
  While J <= N Do
  Begin
    If S[J] = '"' Then
    Begin
      E := 0;
      While (E < H) And (J + 1 + E <= N) And (S[J + 1 + E] = '#') Do Inc(E);
      If E = H Then
      Begin
        RawClose := J + H;
        Exit;
      End;
    End;
    Inc(J);
  End;
End;

{ commentaire /* */ de profondeur D (deja ouvert) a partir de K : les
  /* imbriques augmentent la profondeur ; rend l'indice qui suit le */
  qui le ferme, ou 0 (D : profondeur restante a la fin de la ligne) }
Function CmtScan(Const S : String; K : LongInt; Var D : LongInt) : LongInt;
Var J, N : LongInt;
Begin
  N := Length(S);
  J := K;
  CmtScan := 0;
  While J <= N Do
  Begin
    If (S[J] = '/') And (J < N) And (S[J + 1] = '*') Then
    Begin
      Inc(D);
      SetC(J, J + 1, C_CMT);
      J := J + 2;
      Continue;
    End;
    If (S[J] = '*') And (J < N) And (S[J + 1] = '/') Then
    Begin
      Dec(D);
      SetC(J, J + 1, C_CMT);
      J := J + 2;
      If D = 0 Then
      Begin
        CmtScan := J;
        Exit;
      End;
      Continue;
    End;
    SetC(J, J, C_CMT);
    Inc(J);
  End;
End;

{ caractere ou octet entre apostrophes qui commence en K (apostrophe) ;
  rend l'indice qui suit l'apostrophe fermante, ou 0 si ce n'est pas un
  caractere (duree de vie 'a, etiquette 'boucle) }
Function LexChar(Const S : String; K : LongInt) : LongInt;
Var J, N : LongInt;
Begin
  LexChar := 0;
  N := Length(S);
  If K >= N Then Exit;
  If S[K + 1] = '\' Then
  Begin
    { '\n', '\x41', '\u(E9)', '\'' }
    J := K + 2;
    If (J <= N) And (S[J] = 'u') And (J < N) And (S[J + 1] = '{') Then
    Begin
      While (J <= N) And (S[J] <> '}') Do Inc(J);
      Inc(J);
    End
    Else If (J <= N) And (S[J] = 'x') Then J := J + 3
    Else Inc(J);
    If (J <= N) And (S[J] = '''') Then
    Begin
      SetC(K, K, C_STR);
      Dummy := LexEscape(S, K + 1);
      SetC(J, J, C_STR);
      LexChar := J + 1;
    End;
    Exit;
  End;
  If (K + 2 <= N) And (S[K + 2] = '''') And (S[K + 1] <> '''') Then
  Begin
    SetC(K, K + 2, C_STR);
    LexChar := K + 3;
  End;
End;

{ attribut #[...] ou #![...] qui commence en K ("#") : jusqu'au crochet
  fermant correspondant (les chaines a l'interieur gardent leur couleur) ;
  rend l'indice qui suit (fin de la ligne si l'attribut continue) }
Function LexAttr(Const S : String; K : LongInt) : LongInt;
Var J, N, D, E : LongInt;
Begin
  N := Length(S);
  J := K + 1;
  If (J <= N) And (S[J] = '!') Then Inc(J);
  D := 0;
  SetC(K, J - 1, C_ATTR);
  While J <= N Do
  Begin
    If S[J] = '"' Then
    Begin
      SetC(J, J, C_STR);
      E := LexStrBody(S, J + 1);
      If E = 0 Then
      Begin
        LexAttr := N + 1;
        Exit;
      End;
      J := E;
      Continue;
    End;
    SetC(J, J, C_ATTR);
    If S[J] = '[' Then Inc(D)
    Else If S[J] = ']' Then
    Begin
      Dec(D);
      If D = 0 Then
      Begin
        LexAttr := J + 1;
        Exit;
      End;
    End;
    Inc(J);
  End;
  LexAttr := N + 1;
End;

{ prefixe de chaine en K : b", c", r", r#", br", br#", cr#" ; rend la
  longueur du prefixe jusqu'au guillemet (0 : pas une chaine) ; H :
  nombre de "#" d'une chaine brute (-1 : chaine non brute) }
Function StrPrefix(Const S : String; K : LongInt; Var H : LongInt) : LongInt;
Var J, N : LongInt;
Begin
  StrPrefix := 0;
  H := -1;
  N := Length(S);
  J := K;
  If (S[J] = 'b') Or (S[J] = 'c') Then Inc(J);
  If (J <= N) And (S[J] = 'r') Then
  Begin
    Inc(J);
    H := 0;
    While (J <= N) And (S[J] = '#') And (H < 15) Do
    Begin
      Inc(H);
      Inc(J);
    End;
  End;
  If (J > K) And (J <= N) And (S[J] = '"') Then StrPrefix := J - K
  Else H := -1;
End;

{ code a partir de K jusqu'a la fin de la ligne ; rend l'etat de fin }
Function LexCode(Const S : String; K : LongInt) : LongInt;
Var N, J, P, H, D : LongInt; Ch : Char;
Begin
  N := Length(S);
  LexCode := ST_NORMAL;
  While K <= N Do
  Begin
    Ch := S[K];
    If (Ch = '/') And (K < N) And (S[K + 1] = '/') Then
    Begin
      SetC(K, N, C_CMT);
      Exit;
    End;
    If (Ch = '/') And (K < N) And (S[K + 1] = '*') Then
    Begin
      SetC(K, K + 1, C_CMT);
      D := 1;
      J := CmtScan(S, K + 2, D);
      If J = 0 Then
      Begin
        If D > ST_CMTMAX Then D := ST_CMTMAX;
        LexCode := D;
        Exit;
      End;
      K := J;
      Continue;
    End;
    If Ch = '"' Then
    Begin
      SetC(K, K, C_STR);
      J := LexStrBody(S, K + 1);
      If J = 0 Then
      Begin
        LexCode := ST_STR;
        Exit;
      End;
      K := J;
      Continue;
    End;
    If Ch = '''' Then
    Begin
      J := LexChar(S, K);
      If J > 0 Then
      Begin
        K := J;
        Continue;
      End;
      { duree de vie ou etiquette : 'a, 'static, 'externe }
      J := K + 1;
      While (J <= N) And IsIdCh(S[J]) Do Inc(J);
      SetC(K, J - 1, C_LIFE);
      K := J;
      Continue;
    End;
    If (Ch = '#') And (K < N) And ((S[K + 1] = '[') Or ((S[K + 1] = '!') And (K + 1 < N) And (S[K + 2] = '['))) Then
    Begin
      K := LexAttr(S, K);
      Continue;
    End;
    If IsLetter(Ch) Then
    Begin
      If (Ch = 'b') Or (Ch = 'c') Or (Ch = 'r') Then
      Begin
        P := StrPrefix(S, K, H);
        If P > 0 Then
        Begin
          SetC(K, K + P, C_STR);
          If H >= 0 Then
          Begin
            J := RawClose(S, K + P + 1, H);
            If J = 0 Then
            Begin
              SetC(K, N, C_STR);
              LexCode := ST_RAW + H;
              Exit;
            End;
            SetC(K, J, C_STR);
            K := J + 1;
          End
          Else
          Begin
            J := LexStrBody(S, K + P + 1);
            If J = 0 Then
            Begin
              LexCode := ST_STR;
              Exit;
            End;
            K := J;
          End;
          Continue;
        End;
        { octet b'x' }
        If (Ch = 'b') And (K < N) And (S[K + 1] = '''') Then
        Begin
          J := LexChar(S, K + 1);
          If J > 0 Then
          Begin
            SetC(K, K, C_STR);
            K := J;
            Continue;
          End;
        End;
        { identificateur brut r#type }
        If (Ch = 'r') And (K + 1 < N) And (S[K + 1] = '#') And IsLetter(S[K + 2]) Then
        Begin
          J := K + 2;
          While (J <= N) And IsIdCh(S[J]) Do Inc(J);
          K := J;
          Continue;
        End;
      End;
      K := LexIdent(S, K);
      Continue;
    End;
    If IsDigit(Ch) Then
    Begin
      K := LexNumber(S, K);
      Continue;
    End;
    Inc(K);
  End;
End;

Function LexLine(Const S : String; St : LongInt; Paint : Boolean) : LongInt;
Var K, N, J, D : LongInt;
Begin
  LexPaint := Paint;
  N := Length(S);
  If Paint Then For K := 1 To N Do Col[K] := C_TEXT;
  K := 1;
  { suite d'une construction commencee sur une ligne precedente }
  If (St >= ST_CMT) And (St <= ST_CMTMAX) Then
  Begin
    D := St;
    J := CmtScan(S, 1, D);
    If J = 0 Then
    Begin
      If D > ST_CMTMAX Then D := ST_CMTMAX;
      If D < ST_CMT Then D := ST_CMT;
      LexLine := D;
      Exit;
    End;
    K := J;
  End
  Else If St = ST_STR Then
  Begin
    J := LexStrBody(S, 1);
    If J = 0 Then
    Begin
      LexLine := ST_STR;
      Exit;
    End;
    K := J;
  End
  Else If (St >= ST_RAW) And (St <= ST_RAWMAX) Then
  Begin
    J := RawClose(S, 1, St - ST_RAW);
    If J = 0 Then
    Begin
      SetC(1, N, C_STR);
      LexLine := St;
      Exit;
    End;
    SetC(1, J, C_STR);
    K := J + 1;
  End;
  LexLine := LexCode(S, K);
End;

{ la ligne S (etat St au debut) sans ses commentaires, chaines,
  caracteres et attributs (remplaces par des blancs), sans blancs aux
  extremites : le code que lisent le retrait et la structure du fichier }
Function CodeOfSt(S : String; St : LongInt) : String;
Var K : LongInt;
Begin
  Dummy := LexLine(S, St, True);
  For K := 1 To Length(S) Do
    If (Col[K] = C_CMT) Or (Col[K] = C_STR) Or (Col[K] = C_ESC) Or (Col[K] = C_ATTR) Then S[K] := ' ';
  CodeOfSt := Trim(S);
End;

{ etat du lexeur au debut de la ligne I de la fenetre W (cache dans le
  bloc du document, valide jusqu'a StValid) }
Function StateAt(W, I : LongInt) : LongInt;
Var K, St : LongInt;
Begin
  If I <= 0 Then
  Begin
    StateAt := ST_NORMAL;
    Exit;
  End;
  If I > Wins[W].NLines Then I := Wins[W].NLines;
  If Wins[W].StValid < 1 Then
  Begin
    WrB(Wins[W].Mem + Wins[W].StOfs, ST_NORMAL);
    Wins[W].StValid := 1;
  End;
  K := Wins[W].StValid - 1;
  St := RdB(Wins[W].Mem + Wins[W].StOfs + K);
  While K < I Do
  Begin
    St := LexLine(GetLine(W, K), St, False);
    Inc(K);
    If K < Wins[W].Cap Then WrB(Wins[W].Mem + Wins[W].StOfs + K, St);
    Wins[W].StValid := K + 1;
  End;
  StateAt := RdB(Wins[W].Mem + Wins[W].StOfs + I);
End;

{ couleurs de la ligne I de W dans Col }
{ coloration d'une ligne de Cargo.toml (TOML) : [section] et [[bin]] en
  brun, cle en bleu, chaines en rouge fonce, nombres, true/false,
  commentaires # en vert }
Procedure TomlLine(Const S : String);
Var K, J, N : LongInt; Q : Char; InVal : Boolean;
Begin
  LexPaint := True;
  N := Length(S);
  SetC(1, N, C_TEXT);
  K := 1;
  While (K <= N) And (S[K] = ' ') Do Inc(K);
  If (K <= N) And (S[K] = '[') Then
  Begin
    J := K;
    While (J <= N) And (S[J] <> '#') Do Inc(J);
    SetC(K, J - 1, C_ATTR);
    If J <= N Then SetC(J, N, C_CMT);
    Exit;
  End;
  InVal := False;
  While K <= N Do
  Begin
    If S[K] = '#' Then
    Begin
      SetC(K, N, C_CMT);
      Exit;
    End
    Else If (S[K] = '"') Or (S[K] = '''') Then
    Begin
      Q := S[K];
      J := K + 1;
      While (J <= N) And (S[J] <> Q) Do
      Begin
        If (S[J] = '\') And (Q = '"') Then Inc(J);
        Inc(J);
      End;
      SetC(K, J, C_STR);
      K := J + 1;
    End
    Else If S[K] = '=' Then
    Begin
      InVal := True;
      Inc(K);
    End
    Else If Not InVal And (S[K] <> ' ') Then
    Begin
      J := K;
      While (J <= N) And (S[J] <> '=') And (S[J] <> ' ') And (S[J] <> '#') Do Inc(J);
      SetC(K, J - 1, C_KW);
      K := J;
    End
    Else If InVal And (S[K] In ['0'..'9']) Then
    Begin
      J := K;
      While (J <= N) And (S[J] In ['0'..'9', '.', '_', '-', ':']) Do Inc(J);
      SetC(K, J - 1, C_NUM);
      K := J;
    End
    Else If InVal And ((Copy(S, K, 4) = 'true') Or (Copy(S, K, 5) = 'false')) Then
    Begin
      If S[K] = 't' Then J := K + 4 Else J := K + 5;
      SetC(K, J - 1, C_KW);
      K := J;
    End
    Else Inc(K);
  End;
End;

Procedure ColorLine(W, I : LongInt);
Begin
  If (Wins[W].Caption <> '') And Not Wins[W].LexOn Then
  Begin
    { aide, reference : texte sans coloration du Rust }
    LexPaint := True;
    SetC(1, LineLen(W, I), C_TEXT);
    Exit;
  End;
  If (Length(Wins[W].FileName) > 5) And (UpStr(Copy(Wins[W].FileName, Length(Wins[W].FileName) - 4, 5)) = '.TOML') Then
  Begin
    TomlLine(GetLine(W, I));
    Exit;
  End;
  Dummy := LexLine(GetLine(W, I), StateAt(W, I), True);
End;

{ ==================================================================== }
{ Dessin (coordonnees depuis le coin haut gauche de la zone client)     }
{ ==================================================================== }

{ haut et bas de la zone de travail (sous la barre d'outils, au-dessus
  de la barre d'etat) }
Function WorkTop : LongInt;
Begin
  If ShowTool Then WorkTop := TBH Else WorkTop := 0;
End;

Function WorkH : LongInt;
Begin
  If ShowStatus Then WorkH := MaxI(WorkTop, CH - STATH) Else WorkH := CH;
End;

Function AreaH : LongInt;
Begin
  AreaH := WorkH - WorkTop;
End;

{ explorateur (demande 378) : la fenetre Explorateur, rangee contre le
  bord gauche de la zone de travail, laisse les autres fenetres a sa
  droite ; EdLeft : abscisse de la zone des sources (0 sans explorateur
  range a gauche) }
Function EdLeft : LongInt;
Begin
  EdLeft := 0;
  If (TreeWin >= 0) And Wins[TreeWin].Used And Not Wins[TreeWin].Max And (Wins[TreeWin].X = 0) And
     (Wins[TreeWin].W < CW - 160) Then EdLeft := Wins[TreeWin].W;
End;

{ largeur de la fenetre Explorateur rangee a gauche }
Function TreeWidth : LongInt;
Begin
  TreeWidth := MaxI(150, MinI(216, CW Div 3));
End;

{ repertoire courant entre deux lancements : le dossier de l'explorateur,
  sinon le repertoire de travail }
Function HomeDir : String;
Begin
  If ExpDir <> '' Then HomeDir := ExpDir Else HomeDir := WorkDir;
End;

{ rectangle plein (X1, Y1) - (X2, Y2) exclus }
Procedure FillR(Hps, X1, Y1, X2, Y2, C : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If (X2 <= X1) Or (Y2 <= Y1) Then Exit;
  Rc[0] := X1; Rc[1] := CH - Y2; Rc[2] := X2; Rc[3] := CH - Y1;
  Dummy := WinFillRect(Hps, LongInt(@Rc), C);
End;

Procedure DrawLn(Hps, X1, Y1, X2, Y2, C : LongInt);
Var P : Array[0..1] Of LongInt;
Begin
  Dummy := GpiSetColor(Hps, C);
  P[0] := X1; P[1] := CH - 1 - Y1;
  Dummy := GpiMove(Hps, LongInt(@P));
  P[0] := X2; P[1] := CH - 1 - Y2;
  Dummy := GpiLine(Hps, LongInt(@P));
End;

{ relief : clair en haut a gauche, sombre en bas a droite (Up) ou l'inverse }
Procedure Bevel(Hps, X1, Y1, X2, Y2 : LongInt; Up : Boolean);
Var A, B : LongInt;
Begin
  If Up Then Begin A := CLR_WHITE; B := CLR_DARKGRAY; End
  Else Begin A := CLR_DARKGRAY; B := CLR_WHITE; End;
  DrawLn(Hps, X1, Y1, X2 - 1, Y1, A);
  DrawLn(Hps, X1, Y1, X1, Y2 - 1, A);
  DrawLn(Hps, X1, Y2 - 1, X2 - 1, Y2 - 1, B);
  DrawLn(Hps, X2 - 1, Y1, X2 - 1, Y2 - 1, B);
End;

{ texte : cellule haut gauche (X, Y), coupe a XMax }
Procedure TextAt(Hps, X, Y, XMax : LongInt; S : String; Fg, Bg : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If (S = '') Or (X >= XMax) Then Exit;
  PutZ(LongInt(@TxtBuf), S);
  Rc[0] := X; Rc[1] := CH - Y - CHH; Rc[2] := MinI(XMax, X + Length(S) * CHW); Rc[3] := CH - Y;
  Dummy := WinDrawText(Hps, Length(S), LongInt(@TxtBuf), LongInt(@Rc), Fg, Bg, 0);
End;

{ texte centre dans (X1, Y1) - (X2, Y2) }
Procedure TextCenter(Hps, X1, Y1, X2, Y2 : LongInt; S : String; Fg, Bg : LongInt);
Var X, Y : LongInt;
Begin
  If Length(S) * CHW > X2 - X1 Then S := Copy(S, 1, MaxI(0, (X2 - X1) Div CHW));
  X := X1 + ((X2 - X1) - Length(S) * CHW) Div 2;
  Y := Y1 + ((Y2 - Y1) - CHH) Div 2;
  TextAt(Hps, X, Y, X2, S, Fg, Bg);
End;

{ petits triangles des boutons de defilement : Dir 0 haut, 1 bas, 2 gauche, 3 droite }
Procedure Arrow(Hps, X1, Y1, X2, Y2, Dir : LongInt);
Var Cx, Cy, K : LongInt;
Begin
  Cx := (X1 + X2) Div 2; Cy := (Y1 + Y2) Div 2;
  For K := 0 To 3 Do
    Case Dir Of
      0 : DrawLn(Hps, Cx - K, Cy - 2 + K, Cx + K, Cy - 2 + K, CLR_BLACK);
      1 : DrawLn(Hps, Cx - K, Cy + 1 - K, Cx + K, Cy + 1 - K, CLR_BLACK);
      2 : DrawLn(Hps, Cx - 2 + K, Cy - K, Cx - 2 + K, Cy + K, CLR_BLACK);
      3 : DrawLn(Hps, Cx + 1 - K, Cy - K, Cx + 1 - K, Cy + K, CLR_BLACK);
    End;
End;

{ ==================================================================== }
{ Fenetres : geometrie                                                  }
{ ==================================================================== }

Function TopWin : LongInt;
Begin
  If NZ > 0 Then TopWin := ZOrd[NZ - 1] Else TopWin := -1;
End;

{ fenetre d'edition active (-1 : aucune, ou la fenetre Messages est devant) }
Function ActEdit : LongInt;
Var W : LongInt;
Begin
  W := TopWin;
  If (W >= 0) And (Wins[W].Kind = WK_EDIT) Then ActEdit := W Else ActEdit := -1;
End;

{ fenetre d'edition la plus haute (meme si Messages est devant) }
Function SrcWin : LongInt;
Var K : LongInt;
Begin
  SrcWin := -1;
  For K := NZ - 1 DownTo 0 Do
    If Wins[ZOrd[K]].Kind = WK_EDIT Then
    Begin
      SrcWin := ZOrd[K];
      Exit;
    End;
End;

Procedure Geo(W : LongInt; Var X, Y, Wd, Ht : LongInt);
Begin
  If Wins[W].Max Then
  Begin
    X := 0; Y := WorkTop; Wd := CW; Ht := AreaH;
  End
  Else
  Begin
    X := Wins[W].X; Y := Wins[W].Y + WorkTop; Wd := Wins[W].W; Ht := Wins[W].H;
  End;
End;

{ zone du texte (X1, Y1) - (X2, Y2) exclus (avec les numeros de ligne) }
Procedure TextArea(W : LongInt; Var X1, Y1, X2, Y2 : LongInt);
Var X, Y, Wd, Ht : LongInt;
Begin
  Geo(W, X, Y, Wd, Ht);
  X1 := X + BRD; Y1 := Y + BRD + TTLH;
  X2 := X + Wd - BRD - SBW; Y2 := Y + Ht - BRD - SBW;
End;

{ largeur des numeros de ligne }
Function GutW(W : LongInt) : LongInt;
Begin
  If ShowLines And (Wins[W].Kind = WK_EDIT) And (Wins[W].Caption = '') Then GutW := GUTC * CHW Else GutW := 0;
End;

{ abscisse du premier caractere affiche }
Function TextX0(W : LongInt) : LongInt;
Var X1, Y1, X2, Y2 : LongInt;
Begin
  TextArea(W, X1, Y1, X2, Y2);
  TextX0 := X1 + GutW(W) + 4;
End;

Function Rows(W : LongInt) : LongInt;
Var X1, Y1, X2, Y2 : LongInt;
Begin
  TextArea(W, X1, Y1, X2, Y2);
  Rows := MaxI(1, (Y2 - Y1) Div CHH);
End;

Function Cols(W : LongInt) : LongInt;
Var X1, Y1, X2, Y2 : LongInt;
Begin
  TextArea(W, X1, Y1, X2, Y2);
  Cols := MaxI(1, (X2 - X1 - GutW(W) - 4) Div CHW);
End;

Function ContentLines(W : LongInt) : LongInt;
Begin
  If Wins[W].Kind = WK_MSG Then ContentLines := MsgCount
  Else If Wins[W].Kind = WK_TREE Then ContentLines := TrN
  Else ContentLines := Wins[W].NLines;
End;

Function TargetName(T : LongInt) : String;
Begin
  Case T Of
    TG_WIN : TargetName := 'Windows (PE)';
    TG_DOS : TargetName := 'DOS (MZ)';
  Else
    TargetName := 'OS/2';
  End;
End;

Function TargetOpt(T : LongInt) : String;
Begin
  Case T Of
    TG_WIN : TargetOpt := 'WIN';
    TG_DOS : TargetOpt := 'DOS';
  Else
    TargetOpt := 'OS2';
  End;
End;

Function MsgCounts(Var E, Wn : LongInt) : LongInt;
Var K : LongInt;
Begin
  E := 0; Wn := 0;
  For K := 0 To MsgCount - 1 Do
    If MsgKind[K] = MK_ERR Then Inc(E) Else If MsgKind[K] = MK_WARN Then Inc(Wn);
  MsgCounts := E + Wn;
End;

{ nom affiche d'une fenetre, sans la marque de modification }
Function DocTitle(W : LongInt) : String;
Var T : String; E, Wn : LongInt;
Begin
  If Wins[W].Kind = WK_MSG Then
  Begin
    T := 'Messages';
    If MsgCounts(E, Wn) > 0 Then T := T + ' - ' + IStr(E) + ' erreur(s), ' + IStr(Wn) + ' avertissement(s)';
  End
  Else If Wins[W].Kind = WK_TREE Then
  Begin
    T := 'Explorateur';
    If TrN > 0 Then T := T + ' - ' + TrName[0];
  End
  Else If Wins[W].Caption <> '' Then T := Wins[W].Caption
  Else If Wins[W].FileName = '' Then T := 'SANSNOM' + IStr(Wins[W].Untitled) + '.RS'
  Else T := Wins[W].FileName;
  DocTitle := T;
End;

{ titre de la fenetre : " *" quand le source est modifie }
Function WinTitle(W : LongInt) : String;
Var T : String;
Begin
  T := DocTitle(W);
  If (Wins[W].Kind = WK_EDIT) And Wins[W].Modified Then T := T + ' *';
  WinTitle := T;
End;

{ ==================================================================== }
{ Selection                                                             }
{ ==================================================================== }

{ debut (L1, C1) et fin (L2, C2) exclue de la selection, dans l'ordre }
Procedure SelRange(W : LongInt; Var L1, C1, L2, C2 : LongInt);
Begin
  If (Wins[W].SAY < Wins[W].CY) Or ((Wins[W].SAY = Wins[W].CY) And (Wins[W].SAX <= Wins[W].CX)) Then
  Begin
    L1 := Wins[W].SAY; C1 := Wins[W].SAX; L2 := Wins[W].CY; C2 := Wins[W].CX;
  End
  Else
  Begin
    L1 := Wins[W].CY; C1 := Wins[W].CX; L2 := Wins[W].SAY; C2 := Wins[W].SAX;
  End;
End;

Function HasSel(W : LongInt) : Boolean;
Begin
  HasSel := (W >= 0) And Wins[W].SelOn And
            ((Wins[W].SAX <> Wins[W].CX) Or (Wins[W].SAY <> Wins[W].CY));
End;

{ le caractere (L, C) est-il selectionne ? }
Function InSel(W, L, C : LongInt) : Boolean;
Var L1, C1, L2, C2 : LongInt;
Begin
  InSel := False;
  If Not HasSel(W) Then Exit;
  SelRange(W, L1, C1, L2, C2);
  If (L < L1) Or (L > L2) Then Exit;
  If (L = L1) And (C < C1) Then Exit;
  If (L = L2) And (C >= C2) Then Exit;
  InSel := True;
End;

{ ==================================================================== }
{ Parentheses correspondantes (au curseur)                             }
{ ==================================================================== }

Var MatchW, MatchL1, MatchC1, MatchL2, MatchC2 : LongInt;

{ caractere de code (hors chaine et commentaire) en (L, C) ? Col doit
  contenir les couleurs de la ligne L }
Function CodeCh(Const S : String; C : LongInt) : Boolean;
Begin
  CodeCh := (C >= 1) And (C <= Length(S)) And (Col[C] = C_TEXT);
End;

{ chercher la parenthese, le crochet ou l'accolade qui correspond a celui qui est au curseur (ou
  juste avant) ; au plus 2000 lignes }
Procedure FindMatch(W : LongInt);
Var S, Op, Cl : String; L, C, D, Dir, N, K, Lim : LongInt; Ch, A, B : Char;
Begin
  MatchW := -1;
  If (W < 0) Or (Wins[W].Kind <> WK_EDIT) Or (Wins[W].Caption <> '') Or HasSel(W) Then Exit;
  Op := '([{'; Cl := ')]}';
  L := Wins[W].CY;
  S := GetLine(W, L);
  ColorLine(W, L);
  C := Wins[W].CX + 1;
  If Not ((C <= Length(S)) And (Pos(S[C], Op + Cl) > 0) And CodeCh(S, C)) Then
  Begin
    C := Wins[W].CX;
    If Not ((C >= 1) And (C <= Length(S)) And (Pos(S[C], Op + Cl) > 0) And CodeCh(S, C)) Then Exit;
  End;
  Ch := S[C];
  If Pos(Ch, Op) > 0 Then
  Begin
    Dir := 1; A := Ch; B := Cl[Pos(Ch, Op)];
  End
  Else
  Begin
    Dir := -1; A := Ch; B := Op[Pos(Ch, Cl)];
  End;
  MatchL1 := L; MatchC1 := C - 1;
  D := 0;
  K := C;
  Lim := 0;
  Repeat
    While (K >= 1) And (K <= Length(S)) Do
    Begin
      If CodeCh(S, K) Then
      Begin
        If S[K] = A Then Inc(D)
        Else If S[K] = B Then
        Begin
          Dec(D);
          If D = 0 Then
          Begin
            MatchW := W; MatchL2 := L; MatchC2 := K - 1;
            ColorLine(W, Wins[W].CY);
            Exit;
          End;
        End;
      End;
      K := K + Dir;
    End;
    L := L + Dir;
    Inc(Lim);
    If (L < 0) Or (L >= Wins[W].NLines) Or (Lim > 2000) Then Break;
    S := GetLine(W, L);
    ColorLine(W, L);
    N := Length(S);
    If Dir > 0 Then K := 1 Else K := N;
  Until False;
  MatchW := -1;
End;

{ ==================================================================== }
{ Dessin des fenetres                                                   }
{ ==================================================================== }

Var PaintFIdx : LongInt;               { fichier de la fenetre peinte dans MsgFiles }

{ genre du message le plus grave qui vise la ligne I (1 = erreur, 2 =
  avertissement, 0 = aucun) et sa colonne }
Function LineMark(I : LongInt; Var C : LongInt) : LongInt;
Var K, R : LongInt;
Begin
  R := 0; C := 0;
  If PaintFIdx >= 0 Then
    For K := 0 To MsgCount - 1 Do
      If (MsgFile[K] = PaintFIdx) And (MsgLine[K] = I + 1) Then
      Begin
        If (MsgKind[K] = MK_ERR) Or (MsgKind[K] = MK_PANIC) Then
        Begin
          If R <> 1 Then C := MsgCol[K];
          R := 1;
        End
        Else If (MsgKind[K] = MK_WARN) And (R = 0) Then
        Begin
          R := 2;
          C := MsgCol[K];
        End;
      End;
  LineMark := R;
End;

{ une ligne de texte de la fenetre d'edition W }
Procedure PaintLine(Hps, W, I, X1, Y, X2 : LongInt; Active : Boolean);
Var S, Run : String; K, C0, Fg, Bg, Fg0, Bg0, X, NC, Lc, G, Mk, MC, E : LongInt;
  Sel : Boolean;
Begin
  G := GutW(W);
  FillR(Hps, X1 + G, Y, X2, Y + CHH, CLR_WHITE);
  Mk := 0; MC := 0;
  If I < Wins[W].NLines Then Mk := LineMark(I, MC);
  { numeros de ligne (erreur : fond rouge, avertissement : jaune fonce) }
  If G > 0 Then
  Begin
    Fg := CLR_DARKGRAY; Bg := CLR_PALEGRAY;
    If Mk = 1 Then Begin Fg := CLR_WHITE; Bg := CLR_RED; End
    Else If Mk = 2 Then Begin Fg := CLR_BLACK; Bg := CLR_BROWN; End;
    FillR(Hps, X1, Y, X1 + G, Y + CHH, Bg);
    If I < Wins[W].NLines Then
    Begin
      S := IStr(I + 1);
      TextAt(Hps, X1 + G - CHW - Length(S) * CHW, Y, X1 + G, S, Fg, Bg);
    End;
  End
  Else If Mk > 0 Then
  Begin
    If Mk = 1 Then FillR(Hps, X1, Y, X1 + 3, Y + CHH, CLR_RED) Else FillR(Hps, X1, Y, X1 + 3, Y + CHH, CLR_BROWN);
  End;
  If I >= Wins[W].NLines Then Exit;
  S := GetLine(W, I);
  ColorLine(W, I);
  NC := (X2 - X1 - G - 4) Div CHW;
  Lc := Wins[W].LeftC;
  X := X1 + G + 4;
  Run := '';
  Fg0 := 0; Bg0 := 0;
  For K := Lc + 1 To MinI(Length(S) + 1, Lc + NC) Do
  Begin
    Sel := InSel(W, I, K - 1);
    If K > Length(S) Then
    Begin
      { fin de ligne selectionnee : une case }
      If Not Sel Then Break;
      C0 := 32; Fg := CLR_WHITE; Bg := CLR_DARKBLUE;
    End
    Else
    Begin
      C0 := Ord(S[K]);
      If Sel Then Begin Fg := CLR_WHITE; Bg := CLR_DARKBLUE; End
      Else
      Begin
        Fg := Col[K]; Bg := CLR_WHITE;
        If (MatchW = W) And (((I = MatchL1) And (K - 1 = MatchC1)) Or ((I = MatchL2) And (K - 1 = MatchC2))) Then
          Bg := CLR_PALEGRAY;
      End;
    End;
    If (Run <> '') And ((Fg <> Fg0) Or (Bg <> Bg0)) Then
    Begin
      TextAt(Hps, X, Y, X2, Run, Fg0, Bg0);
      X := X + Length(Run) * CHW;
      Run := '';
    End;
    Run := Run + Chr(C0);
    Fg0 := Fg; Bg0 := Bg;
  End;
  If Run <> '' Then TextAt(Hps, X, Y, X2, Run, Fg0, Bg0);
  { colonne du diagnostic soulignee (jusqu'a la fin du mot) }
  If (Mk > 0) And (MC >= 1) Then
  Begin
    E := MC;
    While (E < Length(S)) And IsIdCh(S[E + 1]) Do Inc(E);
    If E < MC Then E := MC;
    K := X1 + G + 4 + (MC - 1 - Lc) * CHW;
    X := X1 + G + 4 + (E - Lc) * CHW;
    If K < X1 + G + 4 Then K := X1 + G + 4;
    If X > X2 Then X := X2;
    If X > K Then
    Begin
      If Mk = 1 Then C0 := CLR_RED Else C0 := CLR_BROWN;
      DrawLn(Hps, K, Y + CHH - 2, X - 1, Y + CHH - 2, C0);
      DrawLn(Hps, K, Y + CHH - 1, X - 1, Y + CHH - 1, C0);
    End;
  End;
  { curseur }
  If Active And (I = Wins[W].CY) And (Wins[W].CX >= Lc) And (Wins[W].CX < Lc + NC) Then
  Begin
    X := X1 + G + 4 + (Wins[W].CX - Lc) * CHW;
    If InsMode Then FillR(Hps, X, Y, X + 2, Y + CHH, CLR_BLACK)
    Else
    Begin
      If Wins[W].CX < Length(S) Then C0 := Ord(S[Wins[W].CX + 1]) Else C0 := 32;
      TextAt(Hps, X, Y, X2, Chr(C0), CLR_WHITE, CLR_BLACK);
    End;
  End;
End;

Function MsgColor(K : LongInt) : LongInt;
Begin
  Case MsgKind[K] Of
    MK_ERR, MK_FAIL, MK_PANIC : MsgColor := CLR_RED;
    MK_WARN : MsgColor := CLR_BROWN;
    MK_HELP : MsgColor := CLR_DARKCYAN;
    MK_OK : MsgColor := CLR_DARKGREEN;
  Else
    MsgColor := CLR_BLACK;
  End;
End;

Procedure DrawIcon(Hps, I, X, Y : LongInt); Forward;

{ icone d'une ligne de l'explorateur : dossier ferme / ouvert, source
  Rust (.rs) ou projet (Cargo.toml, .RSP), autre fichier }
Function TreeIcon(I : LongInt) : LongInt;
Var E, N : String;
Begin
  If TrDir[I] Then
  Begin
    If TrOpen[I] Then TreeIcon := 16 Else TreeIcon := 15;
    Exit;
  End;
  N := UpStr(TrName[I]);
  E := UpStr(ExtOf(N));
  If (E = '.RS') Or (E = '.RSP') Or (N = 'CARGO.TOML') Then TreeIcon := 18
  Else TreeIcon := 17;
End;

{ une ligne de l'explorateur : retrait, icone, + / - d'un dossier, nom }
Procedure PaintTreeRow(Hps, I, X1, Y, X2, Fg, Bg : LongInt);
Var X : LongInt; S : String;
Begin
  FillR(Hps, X1, Y, X2, Y + CHH, CLR_WHITE);
  If I >= TrN Then Exit;
  X := X1 + 2 + TrLevel[I] * 12 - Wins[TreeWin].LeftC * CHW;
  If (X >= X1) And (X + 16 <= X2) Then DrawIcon(Hps, TreeIcon(I), X, Y);
  X := X + 19;
  S := TrName[I];
  If TrDir[I] And (TrLevel[I] > 0) Then
  Begin
    If TrOpen[I] Then S := '- ' + S Else S := '+ ' + S;
  End;
  If Bg <> CLR_WHITE Then FillR(Hps, MaxI(X1, X - 2), Y, MinI(X2, X + Length(S) * CHW + 2), Y + CHH, Bg);
  If X >= X1 Then TextAt(Hps, X, Y, X2, S, Fg, Bg)
  Else If X + Length(S) * CHW > X1 Then
    TextAt(Hps, X1, Y, X2, Copy(S, (X1 - X + CHW - 1) Div CHW + 1, 255), Fg, Bg);
End;

Procedure PaintText(Hps, W : LongInt; Active : Boolean);
Var X1, Y1, X2, Y2, R, K, I, Fg, Bg : LongInt; S : String;
Begin
  TextArea(W, X1, Y1, X2, Y2);
  If (X2 <= X1) Or (Y2 <= Y1) Then Exit;
  R := (Y2 - Y1 + CHH - 1) Div CHH;
  If Wins[W].Kind = WK_TREE Then
  Begin
    For K := 0 To R - 1 Do
    Begin
      I := Wins[W].TopL + K;
      Fg := CLR_BLACK; Bg := CLR_WHITE;
      If (I < TrN) And (I = TrSel) Then
      Begin
        If Active Then Begin Fg := CLR_WHITE; Bg := CLR_DARKBLUE; End
        Else Bg := CLR_PALEGRAY;
      End;
      If Y1 + (K + 1) * CHH > Y2 Then
      Begin
        FillR(Hps, X1, Y1 + K * CHH, X2, Y2, CLR_WHITE);
        Break;
      End;
      PaintTreeRow(Hps, I, X1, Y1 + K * CHH, X2, Fg, Bg);
    End;
    Exit;
  End;
  If Wins[W].Kind = WK_MSG Then
  Begin
    For K := 0 To R - 1 Do
    Begin
      I := Wins[W].TopL + K;
      Bg := CLR_WHITE;
      If I < MsgCount Then Fg := MsgColor(I) Else Fg := CLR_BLACK;
      If (I < MsgCount) And (I = MsgSel) Then
      Begin
        If Active Then Begin Fg := CLR_WHITE; Bg := CLR_DARKBLUE; End
        Else Bg := CLR_PALEGRAY;
      End;
      FillR(Hps, X1, Y1 + K * CHH, X2, MinI(Y2, Y1 + (K + 1) * CHH), Bg);
      If I < MsgCount Then
      Begin
        S := Copy(MsgText[I], Wins[W].LeftC + 1, 255);
        TextAt(Hps, X1 + 4, Y1 + K * CHH, X2, S, Fg, Bg);
      End;
    End;
    Exit;
  End;
  PaintFIdx := FileIdx(Wins[W].FileName);
  If Active Then FindMatch(W) Else MatchW := -1;
  For K := 0 To R - 1 Do
  Begin
    If Y1 + (K + 1) * CHH > Y2 Then
    Begin
      FillR(Hps, X1, Y1 + K * CHH, X2, Y2, CLR_WHITE);
      Break;
    End;
    PaintLine(Hps, W, Wins[W].TopL + K, X1, Y1 + K * CHH, X2, Active);
  End;
End;

{ position (0..Len) et taille du curseur d'une barre de defilement }
Procedure ThumbOf(Len, Total, Vis, Pos : LongInt; Var TPos, TSize : LongInt);
Begin
  If Total <= Vis Then
  Begin
    TPos := 0; TSize := Len;
    Exit;
  End;
  TSize := MaxI(12, (Len * Vis) Div Total);
  If TSize > Len Then TSize := Len;
  TPos := ((Len - TSize) * Pos) Div MaxI(1, Total - Vis);
  If TPos > Len - TSize Then TPos := Len - TSize;
  If TPos < 0 Then TPos := 0;
End;

Procedure PaintButton(Hps, X1, Y1, X2, Y2 : LongInt);
Begin
  FillR(Hps, X1, Y1, X2, Y2, CLR_PALEGRAY);
  Bevel(Hps, X1, Y1, X2, Y2, True);
End;

Procedure PaintScrollBars(Hps, W : LongInt);
Var X1, Y1, X2, Y2, L, TP, TS : LongInt;
Begin
  TextArea(W, X1, Y1, X2, Y2);
  { verticale }
  FillR(Hps, X2, Y1, X2 + SBW, Y2, CLR_PALEGRAY);
  DrawLn(Hps, X2, Y1, X2, Y2 - 1, CLR_DARKGRAY);
  PaintButton(Hps, X2, Y1, X2 + SBW, Y1 + SBW); Arrow(Hps, X2, Y1, X2 + SBW, Y1 + SBW, 0);
  PaintButton(Hps, X2, Y2 - SBW, X2 + SBW, Y2); Arrow(Hps, X2, Y2 - SBW, X2 + SBW, Y2, 1);
  L := Y2 - Y1 - 2 * SBW;
  If L > 4 Then
  Begin
    ThumbOf(L, ContentLines(W), Rows(W), Wins[W].TopL, TP, TS);
    PaintButton(Hps, X2, Y1 + SBW + TP, X2 + SBW, Y1 + SBW + TP + TS);
  End;
  { horizontale }
  FillR(Hps, X1, Y2, X2, Y2 + SBW, CLR_PALEGRAY);
  DrawLn(Hps, X1, Y2, X2 - 1, Y2, CLR_DARKGRAY);
  PaintButton(Hps, X1, Y2, X1 + SBW, Y2 + SBW); Arrow(Hps, X1, Y2, X1 + SBW, Y2 + SBW, 2);
  PaintButton(Hps, X2 - SBW, Y2, X2, Y2 + SBW); Arrow(Hps, X2 - SBW, Y2, X2, Y2 + SBW, 3);
  L := X2 - X1 - 2 * SBW;
  If L > 4 Then
  Begin
    ThumbOf(L, MAXLEN + 1, Cols(W), Wins[W].LeftC, TP, TS);
    PaintButton(Hps, X1 + SBW + TP, Y2, X1 + SBW + TP + TS, Y2 + SBW);
  End;
  { coin de redimensionnement }
  FillR(Hps, X2, Y2, X2 + SBW, Y2 + SBW, CLR_PALEGRAY);
  DrawLn(Hps, X2 + 4, Y2 + SBW - 2, X2 + SBW - 2, Y2 + 4, CLR_DARKGRAY);
  DrawLn(Hps, X2 + 8, Y2 + SBW - 2, X2 + SBW - 2, Y2 + 8, CLR_DARKGRAY);
  DrawLn(Hps, X2 + 12, Y2 + SBW - 2, X2 + SBW - 2, Y2 + 12, CLR_DARKGRAY);
End;

Procedure PaintFrame(Hps, W : LongInt; Active : Boolean);
Var X, Y, Wd, Ht, Tb, Tf, B, K : LongInt; T : String;
Begin
  Geo(W, X, Y, Wd, Ht);
  { bordure en relief }
  FillR(Hps, X, Y, X + Wd, Y + BRD, CLR_PALEGRAY);
  FillR(Hps, X, Y + Ht - BRD, X + Wd, Y + Ht, CLR_PALEGRAY);
  FillR(Hps, X, Y, X + BRD, Y + Ht, CLR_PALEGRAY);
  FillR(Hps, X + Wd - BRD, Y, X + Wd, Y + Ht, CLR_PALEGRAY);
  Bevel(Hps, X, Y, X + Wd, Y + Ht, True);
  DrawLn(Hps, X + BRD - 1, Y + BRD - 1, X + Wd - BRD, Y + BRD - 1, CLR_DARKGRAY);
  { barre de titre aux couleurs du systeme }
  If Active Then Begin Tb := SYSCLR_ACTIVETITLE; Tf := SYSCLR_ACTIVETITLETEXT; End
  Else Begin Tb := SYSCLR_INACTIVETITLE; Tf := SYSCLR_INACTIVETITLETEXT; End;
  FillR(Hps, X + BRD, Y + BRD, X + Wd - BRD, Y + BRD + TTLH, Tb);
  B := TTLH - 4;
  { case de fermeture (menu systeme) a gauche }
  PaintButton(Hps, X + BRD + 2, Y + BRD + 2, X + BRD + 2 + B, Y + BRD + 2 + B);
  FillR(Hps, X + BRD + 5, Y + BRD + 1 + B Div 2, X + BRD + B - 1, Y + BRD + 3 + B Div 2, CLR_BLACK);
  { case d'agrandissement a droite }
  PaintButton(Hps, X + Wd - BRD - 2 - B, Y + BRD + 2, X + Wd - BRD - 2, Y + BRD + 2 + B);
  K := X + Wd - BRD - 2 - B;
  If Wins[W].Max Then
  Begin
    { restaurer : deux petites fenetres }
    DrawLn(Hps, K + 6, Y + BRD + 5, K + B - 4, Y + BRD + 5, CLR_BLACK);
    DrawLn(Hps, K + B - 4, Y + BRD + 5, K + B - 4, Y + BRD + B - 7, CLR_BLACK);
    FillR(Hps, K + 4, Y + BRD + 8, K + B - 6, Y + BRD + 10, CLR_BLACK);
    DrawLn(Hps, K + 4, Y + BRD + 8, K + 4, Y + BRD + B - 2, CLR_BLACK);
    DrawLn(Hps, K + B - 7, Y + BRD + 8, K + B - 7, Y + BRD + B - 2, CLR_BLACK);
    DrawLn(Hps, K + 4, Y + BRD + B - 2, K + B - 7, Y + BRD + B - 2, CLR_BLACK);
  End
  Else
  Begin
    FillR(Hps, K + 4, Y + BRD + 6, K + B - 4, Y + BRD + 8, CLR_BLACK);
    DrawLn(Hps, K + 4, Y + BRD + 6, K + 4, Y + BRD + B - 2, CLR_BLACK);
    DrawLn(Hps, K + B - 5, Y + BRD + 6, K + B - 5, Y + BRD + B - 2, CLR_BLACK);
    DrawLn(Hps, K + 4, Y + BRD + B - 2, K + B - 5, Y + BRD + B - 2, CLR_BLACK);
  End;
  { titre : numero et nom }
  Wins[W].ShownMod := Wins[W].Modified;
  T := IStr(Wins[W].Num) + ' - ' + WinTitle(W);
  If Wins[W].ReadOnly Then T := T + ' (lecture seule)';
  TextCenter(Hps, X + BRD + B + 6, Y + BRD, X + Wd - BRD - B - 6, Y + BRD + TTLH, T, Tf, Tb);
End;

Procedure PaintWin(Hps, W : LongInt; Active : Boolean);
Begin
  PaintFrame(Hps, W, Active);
  PaintText(Hps, W, Active);
  PaintScrollBars(Hps, W);
End;

{ ==================================================================== }
{ Barre d'outils : icones de 16 x 16 dessinees une fois dans une image  }
{ de 8 bits par point, recopiees par GpiDrawBits                        }
{ ==================================================================== }

Const
  NICON = 19;
  { boutons : commande (0 : separateur) et icone }
  NTB = 18;
  TbCmd : Array[0..NTB - 1] Of LongInt = (CM_NEW, CM_OPEN, CM_SAVE, 0, CM_CUT, CM_COPY, CM_PASTE, 0,
    CM_UNDO, CM_REDO, CM_FIND, CM_GODEF, CM_SYMBOLS, 0, CM_COMPILE, CM_RUN, CM_STOP, CM_VMSG);
  TbIco : Array[0..NTB - 1] Of LongInt = (0, 1, 2, -1, 3, 4, 5, -1, 6, 7, 8, 13, 14, -1, 9, 10, 11, 12);
  { couleurs des icones : . fond du bouton, k noir, w blanc, g gris fonce,
    l gris clair, b bleu fonce, B bleu, r rouge fonce, R rouge, y jaune,
    Y jaune fonce, n vert fonce, G vert, c cyan fonce }
  IcoChars = '.kwglbBrRyYnGc';
  IcoPal : Array[0..13] Of LongInt = ($CCCCCC, $000000, $FFFFFF, $808080, $AAAAAA, $000080, $0000FF,
    $800000, $FF0000, $FFFF00, $808000, $008000, $00C000, $008080);
  IcoRows : Array[0..NICON * 16 - 1] Of String[16] = (
    { 0 Nouveau }
    '................', '...kkkkkkk......', '...kwwwwwkk.....', '...kwwwwwkwk....',
    '...kwwwwwkkkk...', '...kwwwwwwwwk...', '...kwwwwwwwwk...', '...kwwwwwwwwk...',
    '...kwwwwwwwwk...', '...kwwwwwwwwk...', '...kwwwwwwwwk...', '...kwwwwwwwwk...',
    '...kwwwwwwwwk...', '...kwwwwwwwwk...', '...kkkkkkkkkk...', '................',
    { 1 Ouvrir }
    '................', '................', '..........kkk...', '.........k...k.k',
    '..............kk', '.kkkk........kkk', 'kyyyykkkkkk.....', 'kyyyyyyyyyk.....',
    'kyyykkkkkkkkkkk.', 'kyykYYYYYYYYYYk.', 'kyykYYYYYYYYYk..', 'kykYYYYYYYYYYk..',
    'kykYYYYYYYYYk...', 'kkYYYYYYYYYYk...', 'kkkkkkkkkkkkk...', '................',
    { 2 Enregistrer }
    '................', '.kkkkkkkkkkkkk..', '.kbbkwwwwwwkbk..', '.kbbkwwwwwwkbk..',
    '.kbbkwwwwwwkbk..', '.kbbkwwwwwwkbk..', '.kbbbkkkkkkbbk..', '.kbbbbbbbbbbbk..',
    '.kbbkkkkkkkkbk..', '.kbbklllkbbkbk..', '.kbbklllkbbkbk..', '.kbbklllkbbkbk..',
    '.kbbklllkbbkbk..', '.kkkkkkkkkkkkk..', '................', '................',
    { 3 Couper }
    '................', '...k.....k......', '...k.....k......', '...kk...kk......',
    '....k...k.......', '....kk.kk.......', '.....kkk........', '......k.........',
    '.....RkR........', '....R...RR......', '..RRR...R.R.....', '.R..R...R..R....',
    '.R..R...R..R....', '..RR.....RR.....', '................', '................',
    { 4 Copier }
    '................', 'kkkkkkk.........', 'kwwwwwk.........', 'kwkkkwk.........',
    'kwwwwwkkkkkkk...', 'kwkkkwkwwwwwkk..', 'kwwwwwkwkkkwkwk.', 'kwkkkwkwwwwwkkkk',
    'kwwwwwkwkkkkkwwk', 'kkkkkkkwwwwwwwwk', '......kwkkkkkkwk', '......kwwwwwwwwk',
    '......kwkkkkkkwk', '......kwwwwwwwwk', '......kkkkkkkkkk', '................',
    { 5 Coller }
    '................', '.....kkkkk......', '..kkkklllkkkk...', '.kYYkkkkkkkYYk..',
    '.kYYYYYYYYYYYk..', '.kYYYkkkkkkkkkk.', '.kYYYkwwwwwwwkk.', '.kYYYkwkkkkkwkwk',
    '.kYYYkwwwwwwwkkk', '.kYYYkwkkkkkkwwk', '.kYYYkwwwwwwwwwk', '.kYYYkwkkkkkkkwk',
    '.kYYYkwwwwwwwwwk', '.kkkkkkkkkkkkkkk', '................', '................',
    { 6 Annuler }
    '................', '................', '....b...........', '...bb...........',
    '..bbbbbbbbb.....', '.bbbbbbbbbbbb...', '..bbbbbbbbbbbb..', '...bb......bbb..',
    '....b.......bb..', '............bb..', '...........bbb..', '..........bbb...',
    '.....bbbbbbbb...', '.....bbbbbbb....', '................', '................',
    { 7 Retablir }
    '................', '................', '...........b....', '...........bb...',
    '.....bbbbbbbbb..', '...bbbbbbbbbbbb.', '..bbbbbbbbbbbb..', '..bbb......bb...',
    '..bb.......b....', '..bb............', '..bbb...........', '...bbb..........',
    '...bbbbbbbb.....', '....bbbbbbb.....', '................', '................',
    { 8 Rechercher }
    '................', '....kkkk........', '..kk....kk......', '.k..wwww..k.....',
    '.k.wwwwwww.k....', 'k.wwwwwwwww.k...', 'k.wwwwwwwww.k...', 'k.wwwwwwwww.k...',
    '.k.wwwwwww.k....', '.k..wwww..k.....', '..kk....kkk.....', '....kkkk.kkk....',
    '..........kkk...', '...........kkk..', '............kk..', '................',
    { 9 Compiler : un engrenage }
    '................', '.......rr.......', '...rr.rRRr.rr...', '...rRrRRRRrRr...',
    '....rRRRRRRr....', '..rrRRRrrRRRrr..', '.rRRRRr..rRRRRr.', '.rRRRr....rRRRr.',
    '.rRRRr....rRRRr.', '.rRRRRr..rRRRRr.', '..rrRRRrrRRRrr..', '....rRRRRRRr....',
    '...rRrRRRRrRr...', '...rr.rRRr.rr...', '.......rr.......', '................',
    { 10 Executer }
    '................', '....k...........', '....kk..........', '....kGk.........',
    '....kGGk........', '....kGGGk.......', '....kGGGGk......', '....kGGGGGk.....',
    '....kGGGGGGk....', '....kGGGGGk.....', '....kGGGGk......', '....kGGGk.......',
    '....kGGk........', '....kGk.........', '....kk..........', '....k...........',
    { 11 Arreter }
    '................', '................', '................', '...kkkkkkkkkk...',
    '...kRRRRRRRRk...', '...kRRRRRRRRk...', '...kRRRRRRRRk...', '...kRRRRRRRRk...',
    '...kRRRRRRRRk...', '...kRRRRRRRRk...', '...kRRRRRRRRk...', '...kRRRRRRRRk...',
    '...kkkkkkkkkk...', '................', '................', '................',
    { 12 Messages }
    '................', '.kkkkkkkkkkkkkk.', '.kbbbbbbbbbbbbk.', '.kwwwwwwwwwwwwk.',
    '.kwRwkkkkkkkkwk.', '.kwwwwwwwwwwwwk.', '.kwYwkkkkkkwwwk.', '.kwwwwwwwwwwwwk.',
    '.kwRwkkkkkkkkwk.', '.kwwwwwwwwwwwwk.', '.kwkwkkkkkwwwwk.', '.kwwwwwwwwwwwwk.',
    '.kkkkkkkkkkkkkk.', '................', '................', '................',
    { 13 Aller a la definition }
    '................', '.........kkkkkk.', '.........kwwwwk.', '.........kwbbwk.',
    '....b....kwwwwk.', '....bb...kwbbwk.', 'bbbbbbb..kwwwwk.', 'bbbbbbbb.kwRRwk.',
    'bbbbbbb..kwwwwk.', '....bb...kwbbwk.', '....b....kwwwwk.', '.........kkkkkk.',
    '................', '................', '................', '................',
    { 14 Structure du fichier }
    '................', '.kkkkk..........', '.kccck.kkkkkkk..', '.kkkkk..........',
    '...k............', '...k.kkk........', '...kkkbk.kkkkk..', '...k.kkk........',
    '...k............', '...k.kkk........', '...kkkRk.kkkkkkk', '...k.kkk........',
    '...k............', '...k.kkk........', '...kkkRk.kkkk...', '.....kkk........',
    { 15 dossier ferme, 16 dossier ouvert, 17 fichier, 18 source Rust (RS) :
      lignes de l'explorateur (demande 378), sur fond blanc }
    'wwwwwwwwwwwwwwww', 'wwwwwwwwwwwwwwww', 'wwkkkkwwwwwwwwww', 'wkyyyykwwwwwwwww',
    'kyyyyyykkkkkkkww', 'kyyyyyyyyyyyyykw', 'kyyyyyyyyyyyyykw', 'kyyyyyyyyyyyyykw',
    'kyyyyyyyyyyyyykw', 'kyyyyyyyyyyyyykw', 'kyyyyyyyyyyyyykw', 'kYYYYYYYYYYYYYkw',
    'kkkkkkkkkkkkkkkw', 'wwwwwwwwwwwwwwww', 'wwwwwwwwwwwwwwww', 'wwwwwwwwwwwwwwww',
    'wwwwwwwwwwwwwwww', 'wwwwwwwwwwwwwwww', 'wwkkkkwwwwwwwwww', 'wkyyyykwwwwwwwww',
    'kyyyyyykkkkkkwww', 'kyyyyyyyyyyyykww', 'kyykkkkkkkkkkkkk', 'kyykYYYYYYYYYYYk',
    'kykYYYYYYYYYYYkw', 'kykYYYYYYYYYYYkw', 'kkYYYYYYYYYYYkww', 'kkYYYYYYYYYYYkww',
    'kkkkkkkkkkkkkwww', 'wwwwwwwwwwwwwwww', 'wwwwwwwwwwwwwwww', 'wwwwwwwwwwwwwwww',
    'wwwwwwwwwwwwwwww', 'wwwgggggggggwwww', 'wwwgwwwwwwwggwww', 'wwwgwwwwwwwgwgww',
    'wwwgwwwwwwwggggw', 'wwwgwkkkkkwwwwgw', 'wwwgwwwwwwwwwwgw', 'wwwgwkkkkkkkwwgw',
    'wwwgwwwwwwwwwwgw', 'wwwgwkkkkkkwwwgw', 'wwwgwwwwwwwwwwgw', 'wwwgwkkkkkkkwwgw',
    'wwwgwwwwwwwwwwgw', 'wwwgwwwwwwwwwwgw', 'wwwggggggggggggw', 'wwwwwwwwwwwwwwww',
    'wwwwwwwwwwwwwwww', 'wwwgggggggggwwww', 'wwwgwwwwwwwggwww', 'wwwgwwwwwwwgwgww',
    'wwwgwwwwwwwggggw', 'wwwgwwwwwwwwwwgw', 'wwwgwwwwwwwwwwgw', 'wwwgwrrwwwrrwwgw',
    'wwwgwrwrwrwwwwgw', 'wwwgwrrwwwrwwwgw', 'wwwgwrwrwwwrwwgw', 'wwwgwrwrwrrwwwgw',
    'wwwgwwwwwwwwwwgw', 'wwwgwwwwwwwwwwgw', 'wwwggggggggggggw', 'wwwwwwwwwwwwwwww');
  TbBtnW = 24; TbBtnH = 22; TbSepW = 8;

Var
  IcoBmi : Array[0..16 + 256 * 4 - 1] Of Byte;
  IcoBits : Array[0..NICON * 16 * 16 - 1] Of Byte;
  IcoReady : Boolean;
  TbHot : LongInt;                     { bouton survole (aide dans la barre d'etat) }
  TbSaved : String;                    { message d'etat remplace par cette aide }

Procedure IcoInit;
Var I, R, K, C, A : LongInt; S : String[16];
Begin
  FillChar(IcoBmi, SizeOf(IcoBmi), 0);
  WrL(LongInt(@IcoBmi), 16);
  WrL(LongInt(@IcoBmi) + 4, NICON * 16);
  WrL(LongInt(@IcoBmi) + 8, 16);
  WrW(LongInt(@IcoBmi) + 12, 1);
  WrW(LongInt(@IcoBmi) + 14, 8);
  For I := 0 To 13 Do
  Begin
    A := LongInt(@IcoBmi) + 16 + I * 4;
    WrB(A, IcoPal[I] And 255);
    WrB(A + 1, (IcoPal[I] Shr 8) And 255);
    WrB(A + 2, (IcoPal[I] Shr 16) And 255);
  End;
  For I := 0 To NICON - 1 Do
    For R := 0 To 15 Do
    Begin
      S := IcoRows[I * 16 + R];
      For K := 1 To 16 Do
      Begin
        If K <= Length(S) Then C := Pos(S[K], IcoChars) - 1 Else C := 0;
        If C < 0 Then C := 0;
        { rangees de bas en haut }
        IcoBits[(15 - R) * NICON * 16 + I * 16 + K - 1] := C;
      End;
    End;
  IcoReady := True;
End;

Procedure DrawIcon(Hps, I, X, Y : LongInt);
Var P : Array[0..7] Of LongInt;
Begin
  If Not IcoReady Then IcoInit;
  P[0] := X; P[1] := CH - Y - 16; P[2] := X + 16; P[3] := CH - Y;
  P[4] := I * 16; P[5] := 0; P[6] := I * 16 + 16; P[7] := 16;
  Dummy := GpiDrawBits(Hps, LongInt(@IcoBits), LongInt(@IcoBmi), 4, LongInt(@P), $CC, 0);
End;

Var CompBusy : Boolean;                { compilation en cours (voir CompileStart) }
    GitBusy : Boolean;                 { GIT.EXE en cours (Telecharger un projet, demande 378) }

{ position du bouton K de la barre d'outils (X), -1 pour un separateur }
Function TbX(K : LongInt) : LongInt;
Var I, X : LongInt;
Begin
  X := 4;
  For I := 0 To K - 1 Do
    If TbCmd[I] = 0 Then X := X + TbSepW Else X := X + TbBtnW + 2;
  TbX := X;
End;

Function TbHit(X, Y : LongInt) : LongInt;
Var K, Bx : LongInt;
Begin
  TbHit := -1;
  If Not ShowTool Or (Y < 3) Or (Y >= 3 + TbBtnH) Then Exit;
  For K := 0 To NTB - 1 Do
    If TbCmd[K] <> 0 Then
    Begin
      Bx := TbX(K);
      If (X >= Bx) And (X < Bx + TbBtnW) Then
      Begin
        TbHit := K;
        Exit;
      End;
    End;
End;

Function TbHint(K : LongInt) : String;
Begin
  Case TbCmd[K] Of
    CM_NEW : TbHint := 'Nouveau source Rust (Ctrl+N)';
    CM_OPEN : TbHint := 'Ouvrir un fichier (Ctrl+O)';
    CM_SAVE : TbHint := 'Enregistrer (F2)';
    CM_CUT : TbHint := Acc('Couper la s^election (Ctrl+X)');
    CM_COPY : TbHint := Acc('Copier la s^election (Ctrl+C)');
    CM_PASTE : TbHint := 'Coller (Ctrl+V)';
    CM_UNDO : TbHint := 'Annuler (Ctrl+Z)';
    CM_REDO : TbHint := Acc('R^etablir (Ctrl+Y)');
    CM_FIND : TbHint := 'Rechercher (Ctrl+F)';
    CM_GODEF : TbHint := Acc('Aller ^a la d^efinition (F12)');
    CM_SYMBOLS : TbHint := 'Structure du fichier (Ctrl+L)';
    CM_COMPILE : TbHint := 'Compiler avec RUSTC (F9)';
    CM_RUN : TbHint := Acc('Ex^ecuter (Ctrl+F9)');
    CM_STOP : TbHint := Acc('Arr^xter la compilation (^Echap)');
    CM_VMSG : TbHint := Acc('Fen^xtre Messages');
  Else
    TbHint := '';
  End;
End;

Procedure PaintToolbar(Hps : LongInt);
Var K, X, I : LongInt;
Begin
  If Not ShowTool Then Exit;
  FillR(Hps, 0, 0, CW, TBH, CLR_PALEGRAY);
  DrawLn(Hps, 0, TBH - 1, CW - 1, TBH - 1, CLR_DARKGRAY);
  DrawLn(Hps, 0, 0, CW - 1, 0, CLR_WHITE);
  For K := 0 To NTB - 1 Do
  Begin
    X := TbX(K);
    If TbCmd[K] = 0 Then
    Begin
      DrawLn(Hps, X + 3, 4, X + 3, TBH - 5, CLR_DARKGRAY);
      DrawLn(Hps, X + 4, 4, X + 4, TBH - 5, CLR_WHITE);
      Continue;
    End;
    Bevel(Hps, X, 3, X + TbBtnW, 3 + TbBtnH, True);
    I := TbIco[K];
    If (TbCmd[K] = CM_STOP) And Not CompBusy Then
      FillR(Hps, X + 9, 10, X + 15, 3 + TbBtnH - 7, CLR_DARKGRAY)
    Else DrawIcon(Hps, I, X + 4, 6);
  End;
  { cible a droite de la barre }
  If CW > TbX(NTB) + 24 * CHW Then
    TextAt(Hps, CW - 4 - 22 * CHW, 6, CW - 4, 'Cible : ' + TargetName(Target), CLR_DARKBLUE, CLR_PALEGRAY);
End;

{ nom de l'encodage d'un source (sources UTF-8) }
Function EncName(E : LongInt) : String;
Begin
  Case E Of
    EN_UTF8 : EncName := 'UTF-8';
    EN_BOM : EncName := 'UTF-8 BOM';
  Else EncName := 'Page 850';
  End;
End;

Procedure PaintStatus(Hps : LongInt);
Var Y, W, X, R : LongInt; S : String;
Begin
  If Not ShowStatus Then Exit;
  Y := WorkH;
  FillR(Hps, 0, Y, CW, CH, CLR_PALEGRAY);
  DrawLn(Hps, 0, Y, CW - 1, Y, CLR_WHITE);
  W := ActEdit;
  R := CW - 4;
  { champs de droite : cible, insertion, modifie, ligne:colonne }
  S := TargetName(Target);
  X := R - 12 * CHW - 8;
  Bevel(Hps, X, Y + 3, R, CH - 2, False);
  TextAt(Hps, X + 4, Y + 4, R, S, CLR_BLACK, CLR_PALEGRAY);
  R := X - 4;
  If InsMode Then S := 'Ins' Else S := 'Refr';
  X := R - 4 * CHW - 8;
  Bevel(Hps, X, Y + 3, R, CH - 2, False);
  TextAt(Hps, X + 4, Y + 4, R, S, CLR_BLACK, CLR_PALEGRAY);
  R := X - 4;
  If (W >= 0) And Wins[W].Modified Then S := Acc('Modifi^e') Else S := '';
  X := R - 7 * CHW - 8;
  Bevel(Hps, X, Y + 3, R, CH - 2, False);
  TextAt(Hps, X + 4, Y + 4, R, S, CLR_DARKRED, CLR_PALEGRAY);
  R := X - 4;
  { encodage du source (sources UTF-8) : UTF-8, UTF-8 BOM ou Page 850 }
  If W >= 0 Then S := EncName(Wins[W].Enc) Else S := '';
  X := R - 9 * CHW - 8;
  Bevel(Hps, X, Y + 3, R, CH - 2, False);
  TextAt(Hps, X + 4, Y + 4, R, S, CLR_BLACK, CLR_PALEGRAY);
  R := X - 4;
  If W >= 0 Then S := IStr(Wins[W].CY + 1) + ':' + IStr(Wins[W].CX + 1) Else S := '';
  X := R - 9 * CHW - 8;
  Bevel(Hps, X, Y + 3, R, CH - 2, False);
  TextAt(Hps, X + 4, Y + 4, R, S, CLR_BLACK, CLR_PALEGRAY);
  { message ou rappel des touches }
  If StatusMsg <> '' Then S := StatusMsg
  Else If CompBusy Then S := Acc('Compilation en cours (^Echap : arr^xter)...')
  Else If GitBusy Then S := Acc('T^el^echargement en cours (GIT.EXE)...')
  Else S := Acc('F9 Compiler  Ctrl+F9 Ex^ecuter  F8 Erreur suivante  F1 Aide');
  If (StatusMsg = '') And Not CompBusy And Not GitBusy And ((X - 14) Div CHW < Length(S)) Then
    S := Acc('F9 Compiler  Ctrl+F9 Ex^ecuter  F1 Aide');
  Bevel(Hps, 4, Y + 3, X - 4, CH - 2, False);
  TextAt(Hps, 8, Y + 4, X - 6, S, CLR_BLACK, CLR_PALEGRAY);
End;

Procedure UpdateTitle; Forward;

Procedure PaintAll(H : LongInt);
Var Hps, K, W, X1, Y1, X2, Y2 : LongInt; Rc : Array[0..3] Of LongInt; Only : Boolean;
Begin
  Rc[0] := 0; Rc[1] := 0; Rc[2] := 0; Rc[3] := 0;
  Hps := WinBeginPaint(H, 0, LongInt(@Rc));
  { seulement la zone de texte de la fenetre active a mettre a jour ? }
  W := TopWin;
  Only := False;
  If W >= 0 Then
  Begin
    TextArea(W, X1, Y1, X2, Y2);
    Only := (Rc[2] > Rc[0]) And (Rc[0] >= X1) And (Rc[2] <= X2) And (CH - Rc[3] >= Y1) And (CH - Rc[1] <= Y2);
  End;
  If Only Then PaintText(Hps, W, True)
  Else If (Rc[2] > Rc[0]) And (CH - Rc[3] >= WorkH) Then PaintStatus(Hps)
  Else If (Rc[2] > Rc[0]) And ShowTool And (CH - Rc[1] <= TBH) Then PaintToolbar(Hps)
  Else
  Begin
    PaintToolbar(Hps);
    FillR(Hps, 0, WorkTop, CW, WorkH, CLR_DARKGRAY);
    For K := 0 To NZ - 1 Do PaintWin(Hps, ZOrd[K], K = NZ - 1);
    If NZ = 0 Then
      TextCenter(Hps, 0, WorkTop, CW, WorkH, Acc('Fichier, Nouveau (Ctrl+N), Ouvrir (Ctrl+O) ou Exemples : un source Rust'),
                 CLR_PALEGRAY, CLR_DARKGRAY);
    PaintStatus(Hps);
  End;
  Dummy := WinEndPaint(Hps);
  UpdateTitle;
End;

{ ==================================================================== }
{ Invalidation                                                          }
{ ==================================================================== }

Procedure InvRect(X1, Y1, X2, Y2 : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If TestMode Then Exit;
  Rc[0] := X1; Rc[1] := CH - Y2; Rc[2] := X2; Rc[3] := CH - Y1;
  Dummy := WinInvalidateRect(Client, LongInt(@Rc), 0);
End;

Procedure Redraw;
Begin
  If TestMode Then Exit;
  Dummy := WinInvalidateRect(Client, 0, 0);
End;

Procedure RedrawStatus;
Begin
  If ShowStatus Then InvRect(0, WorkH, CW, CH);
End;

Procedure RedrawToolbar;
Begin
  If ShowTool Then InvRect(0, 0, CW, TBH);
End;

{ texte de la fenetre active seulement (frappe) ; barre d'etat a part }
Procedure RedrawText(W : LongInt);
Var X1, Y1, X2, Y2 : LongInt;
Begin
  If (W <> TopWin) Or (Wins[W].ShownMod <> Wins[W].Modified) Then
  Begin
    Redraw;
    Exit;
  End;
  TextArea(W, X1, Y1, X2, Y2);
  InvRect(X1, Y1, X2, Y2);
  RedrawStatus;
End;

{ titre de la fenetre principale : "Rust Developer - MAIN.RS" }
Procedure UpdateTitle;
Var W : LongInt; T : String;
Begin
  If TestMode Or (Frame = 0) Then Exit;
  W := SrcWin;
  T := PRODUCT;
  If W >= 0 Then
  Begin
    If Wins[W].Caption <> '' Then T := T + ' - ' + Wins[W].Caption
    Else If Wins[W].FileName <> '' Then T := T + ' - ' + NameOf(Wins[W].FileName)
    Else T := T + ' - SANSNOM' + IStr(Wins[W].Untitled) + '.RS';
  End;
  If (ProjName <> '') And (ProjKind = PK_CARGO) Then T := T + ' [cargo : ' + ProjPkg + ']'
  Else If ProjName <> '' Then T := T + ' [' + NameOf(ProjName) + ']'
  Else If (ExpDir <> '') And (TrN > 0) Then T := T + ' [' + TrName[0] + ']';
  If T <> ShownTitle Then
  Begin
    ShownTitle := T;
    Dummy := WinSetWindowText(Frame, Z(T));
  End;
End;

{ ==================================================================== }
{ Fenetres : creation, activation, disposition                          }
{ ==================================================================== }

Procedure ZRemove(W : LongInt);
Var K, J : LongInt;
Begin
  J := 0;
  For K := 0 To NZ - 1 Do
    If ZOrd[K] <> W Then
    Begin
      ZOrd[J] := ZOrd[K];
      Inc(J);
    End;
  NZ := J;
End;

Procedure Activate(W : LongInt);
Begin
  If (W < 0) Or Not Wins[W].Used Then Exit;
  ZRemove(W);
  ZOrd[NZ] := W;
  Inc(NZ);
  Redraw;
End;

Function FreeWin : LongInt;
Var K : LongInt;
Begin
  FreeWin := -1;
  For K := 0 To MAXWIN - 1 Do
    If Not Wins[K].Used Then
    Begin
      FreeWin := K;
      Exit;
    End;
End;

{ position par defaut d'une nouvelle fenetre (en cascade) }
Procedure PlaceNew(W : LongInt);
Var N, K, J, L : LongInt;
Begin
  { la place de la cascade qui suit celle de la fenetre de source la plus
    haute (un document vide remplace ne decale pas la cascade) ; a droite
    de l'explorateur (EdLeft) }
  L := EdLeft;
  N := NZ Mod 6;
  For K := NZ - 1 DownTo 0 Do
  Begin
    J := ZOrd[K];
    If (J <> W) And Wins[J].Used And (Wins[J].Kind = WK_EDIT) Then
    Begin
      If (Wins[J].X >= L + 6) And ((Wins[J].X - L - 6) Mod 22 = 0) And ((Wins[J].X - L - 6) Div 22 < 6) Then
        N := ((Wins[J].X - L - 6) Div 22 + 1) Mod 6;
      Break;
    End;
  End;
  Wins[W].X := L + 6 + N * 22;
  Wins[W].Y := 4 + N * 22;
  Wins[W].W := MaxI(220, CW - L - 40 - N * 22);
  Wins[W].H := MaxI(140, AreaH - 30 - N * 22);
  { la fenetre Messages ouverte en bas : les sources au-dessus }
  If (MsgWin >= 0) And Wins[MsgWin].Used And Not Wins[MsgWin].Max Then
    If Wins[MsgWin].Y > 160 Then Wins[W].H := MaxI(140, Wins[MsgWin].Y - Wins[W].Y - 2);
  If Wins[W].X + Wins[W].W > CW Then Wins[W].W := MaxI(120, CW - Wins[W].X);
  If Wins[W].Y + Wins[W].H > AreaH Then Wins[W].H := MaxI(100, AreaH - Wins[W].Y);
  Wins[W].Max := False;
End;

Procedure UpdateWinMenu; Forward;

Function NewWin(Kind : LongInt) : LongInt;
Var W : LongInt;
Begin
  NewWin := -1;
  W := FreeWin;
  If W < 0 Then
  Begin
    ShowMsg(Acc('Trop de fen^xtres ouvertes : fermez-en une.'), PRODUCT, MB_OK Or MB_WARNING);
    Exit;
  End;
  FillChar(Wins[W], SizeOf(TWin), 0);
  Wins[W].Used := True;
  Wins[W].Kind := Kind;
  Wins[W].FileName := '';
  Wins[W].Caption := '';
  Wins[W].UTypeLine := -1;
  Inc(WinSeq);
  Wins[W].Num := WinSeq;
  PlaceNew(W);
  NewWin := W;
End;

{ fenetre d'edition vide (sans ligne) de capacite C }
Function NewFilledDoc(C : LongInt) : LongInt;
Var W : LongInt;
Begin
  NewFilledDoc := -1;
  W := NewWin(WK_EDIT);
  If W < 0 Then Exit;
  If Not DocInit(W, C) Then
  Begin
    Wins[W].Used := False;
    ShowMsg(Acc('M^emoire insuffisante.'), PRODUCT, MB_OK Or MB_ERROR);
    Exit;
  End;
  NewFilledDoc := W;
End;

{ document vide sans nom }
Function NewDoc : LongInt;
Var W : LongInt;
Begin
  NewDoc := -1;
  W := NewFilledDoc(512);
  If W < 0 Then Exit;
  UndoOff := True;
  If DocIns(W, 0, '') Then ;
  UndoOff := False;
  Wins[W].Modified := False;
  Inc(UntitledSeq);
  Wins[W].Untitled := UntitledSeq;
  Activate(W);
  UpdateWinMenu;
  NewDoc := W;
End;

Function FindDoc(N : String) : LongInt;
Var K : LongInt;
Begin
  FindDoc := -1;
  N := FullPath(N);
  For K := 0 To MAXWIN - 1 Do
    If Wins[K].Used And (Wins[K].Kind = WK_EDIT) And (Wins[K].FileName = N) Then
    Begin
      FindDoc := K;
      Exit;
    End;
End;

{ ==================================================================== }
{ Page 850 et UTF-8 : sources UTF-8 dans l'editeur (comme C++         }
{ Developer, demande 381)                                              }
{ ==================================================================== }
{ point de code Unicode des octets 128..255 de la page 850 }
Const
  Cp850Uni : Array[0..127] Of Word = (
    $00C7, $00FC, $00E9, $00E2, $00E4, $00E0, $00E5, $00E7, $00EA, $00EB, $00E8, $00EF,
    $00EE, $00EC, $00C4, $00C5, $00C9, $00E6, $00C6, $00F4, $00F6, $00F2, $00FB, $00F9,
    $00FF, $00D6, $00DC, $00F8, $00A3, $00D8, $00D7, $0192, $00E1, $00ED, $00F3, $00FA,
    $00F1, $00D1, $00AA, $00BA, $00BF, $00AE, $00AC, $00BD, $00BC, $00A1, $00AB, $00BB,
    $2591, $2592, $2593, $2502, $2524, $00C1, $00C2, $00C0, $00A9, $2563, $2551, $2557,
    $255D, $00A2, $00A5, $2510, $2514, $2534, $252C, $251C, $2500, $253C, $00E3, $00C3,
    $255A, $2554, $2569, $2566, $2560, $2550, $256C, $00A4, $00F0, $00D0, $00CA, $00CB,
    $00C8, $0131, $00CD, $00CE, $00CF, $2518, $250C, $2588, $2584, $00A6, $00CC, $2580,
    $00D3, $00DF, $00D4, $00D2, $00F5, $00D5, $00B5, $00FE, $00DE, $00DA, $00DB, $00D9,
    $00FD, $00DD, $00AF, $00B4, $00AD, $00B1, $2017, $00BE, $00B6, $00A7, $00F7, $00B8,
    $00B0, $00A8, $00B7, $00B9, $00B3, $00B2, $25A0, $00A0
  );

{ octet de la page 850 d'un point de code ('?' s'il n'y est pas ;
  guillemets et tirets typographiques rapproches) }
Function UniTo850(U : LongInt) : LongInt;
Var K : LongInt;
Begin
  If U < 128 Then
  Begin
    UniTo850 := U;
    Exit;
  End;
  For K := 0 To 127 Do
    If Cp850Uni[K] = U Then
    Begin
      UniTo850 := K + 128;
      Exit;
    End;
  Case U Of
    $2018, $2019 : UniTo850 := 39;
    $201C, $201D : UniTo850 := 34;
    $2013, $2014 : UniTo850 := 45;
    $2026 : UniTo850 := 46;
    { euro : E (l'octet D5h de la page 858 est un cadre dans la police de
      PM) }
    $20AC : UniTo850 := 69;
  Else UniTo850 := 63;
  End;
End;

{ ligne UTF-8 -> page 850 (un octet qui n'est pas de l'UTF-8 valide est
  garde tel quel) }
Function Utf8To850(Const S : String) : String;
Var K, N, C, U : LongInt; R : String;
Begin
  R := '';
  N := Length(S);
  K := 1;
  While K <= N Do
  Begin
    C := Ord(S[K]);
    If (C >= $C2) And (C <= $DF) And (K < N) And ((Ord(S[K + 1]) And $C0) = $80) Then
    Begin
      U := ((C And $1F) Shl 6) Or (Ord(S[K + 1]) And $3F);
      R := R + Chr(UniTo850(U));
      K := K + 2;
    End
    Else If (C >= $E0) And (C <= $EF) And (K + 1 < N) And ((Ord(S[K + 1]) And $C0) = $80) And
            ((Ord(S[K + 2]) And $C0) = $80) Then
    Begin
      U := ((C And $0F) Shl 12) Or ((Ord(S[K + 1]) And $3F) Shl 6) Or (Ord(S[K + 2]) And $3F);
      If U <> $FEFF Then R := R + Chr(UniTo850(U));
      K := K + 3;
    End
    Else If (C >= $F0) And (C <= $F4) And (K + 2 < N) And ((Ord(S[K + 1]) And $C0) = $80) Then
    Begin
      R := R + '?';
      K := K + 4;
    End
    Else
    Begin
      R := R + S[K];
      Inc(K);
    End;
  End;
  Utf8To850 := R;
End;

{ --- sources UTF-8 dans l'editeur (meme methode que C++
  Developer, demande 381 ; code recopie, sans unite partagee) ---

  L'editeur garde le texte d'un document en page 850 (la police de PM) :
  une ligne de MAXLEN caracteres au plus par case. A l'ouverture
  (LoadFile), le fichier entier est lu tel quel dans un bloc (RawMem).
  Il est de l'UTF-8 s'il commence par la marque EF BB BF (BOM), ou si
  toutes ses suites d'octets de 80h et plus sont de l'UTF-8 valide (sans
  forme trop longue ni substitut, U8Valid) et qu'il y en a au moins une ;
  sinon il est lu en page 850, octets tels quels, comme avant. Chaque
  ligne est decodee (RawUnits : UTF-8 -> page 850 par UniTo850,
  tabulations developpees) et sa case retient son origine : decalage et
  longueur dans RawMem, fin de ligne (LF, CR LF, CR ou aucune) et nombre
  de caracteres "a perte" : ceux qui ne se reecrivent pas a l'identique
  depuis la page 850 (cadres Unicode, symboles, emoji, lettres d'autres
  alphabets, montres par ? ou par un signe proche ; un ^Z, une marque
  FEFF au milieu du fichier ou un octet invalide d'un fichier force en
  UTF-8).

  A l'enregistrement (SaveFile), sans perte :
  - une ligne dont le texte est encore celui de son origine (meme apres
    une modification annulee) est recopiee octet par octet : accents,
    caracteres hors de la page 850, tabulations, espaces de fin, fin de
    ligne ;
  - une ligne modifiee garde les octets d'origine de son debut et de sa
    fin communs avec le nouveau texte (unites de RawUnits) : seul le
    milieu est converti de la page 850 en UTF-8 (ou laisse en 850) ; un
    caractere hors de la page 850 qu'on n'a pas touche survit ;
  - une ligne sans origine (inseree, collee, retablie par Annuler apres
    un effacement, deplacee) dont le texte est celui d'une ligne
    d'origine a perte reprend les octets de celle-ci (table LosMem, avec
    une cle de hachage du texte) ;
  - avant d'ecrire, SaveFile compte les caracteres a perte des lignes
    d'origine qui ne seraient pas reecrits (ligne effacee, modifiee a
    l'endroit du caractere, ou encodage change) : s'il y en a, une boite
    le dit et demande de confirmer.
  Le fichier est produit en memoire en deux passes (EmitLine : la taille
  et les pertes, puis les octets), ecrit par blocs de 32 Ko, puis devient
  le nouveau fichier d'origine (origines des lignes mises a jour).
  L'encodage (UTF-8, UTF-8 BOM, Page 850) est montre dans la ligne
  d'etat ; Fichier, Encodage choisit celui de l'enregistrement ou rouvre
  le fichier en forcant l'UTF-8 ou la page 850. Un nouveau document est
  en page 850 avec des fins de ligne CR LF, comme avant. RUSTC lit les
  octets du source tels quels (un source Rust est de l'UTF-8) : Compiler
  enregistre les fichiers modifies dans leur encodage, sans fichier
  intermediaire. }

{ octets UTF-8 d'un caractere de la page 850 }
Function Cp850ToU8(C : Char) : String;
Var U : LongInt;
Begin
  If Ord(C) < 128 Then
  Begin
    Cp850ToU8 := C;
    Exit;
  End;
  U := Cp850Uni[Ord(C) - 128];
  If U < $800 Then Cp850ToU8 := Chr($C0 Or (U Shr 6)) + Chr($80 Or (U And 63))
  Else Cp850ToU8 := Chr($E0 Or (U Shr 12)) + Chr($80 Or ((U Shr 6) And 63)) + Chr($80 Or (U And 63));
End;

{ suite UTF-8 a l'adresse A (Rem octets disponibles) : sa longueur (2 a
  4) et son point de code U ; 0 : pas une suite valide (octet isole,
  forme trop longue, substitut, au-dela de 10FFFFh) }
Function U8Seq(A, Rem : LongInt; Var U : LongInt) : LongInt;
Var C, N, Lo, Hi, K, B : LongInt;
Begin
  U8Seq := 0;
  U := 0;
  C := RdB(A);
  Lo := $80; Hi := $BF;
  If (C >= $C2) And (C <= $DF) Then
  Begin
    N := 2;
    U := C And $1F;
  End
  Else If (C >= $E0) And (C <= $EF) Then
  Begin
    N := 3;
    U := C And $0F;
    If C = $E0 Then Lo := $A0;
    If C = $ED Then Hi := $9F;
  End
  Else If (C >= $F0) And (C <= $F4) Then
  Begin
    N := 4;
    U := C And $07;
    If C = $F0 Then Lo := $90;
    If C = $F4 Then Hi := $8F;
  End
  Else Exit;
  If Rem < N Then Exit;
  For K := 1 To N - 1 Do
  Begin
    B := RdB(A + K);
    If K > 1 Then
    Begin
      Lo := $80;
      Hi := $BF;
    End;
    If (B < Lo) Or (B > Hi) Then Exit;
    U := (U Shl 6) Or (B And $3F);
  End;
  U8Seq := N;
End;

{ le bloc (A, L) est-il de l'UTF-8 valide ? Hi : il contient au moins
  une suite de plusieurs octets }
Function U8Valid(A, L : LongInt; Var Hi : Boolean) : Boolean;
Var K, N, U : LongInt;
Begin
  U8Valid := False;
  Hi := False;
  K := 0;
  While K < L Do
  Begin
    If RdB(A + K) < $80 Then Inc(K)
    Else
    Begin
      N := U8Seq(A + K, L - K, U);
      If N = 0 Then Exit;
      Hi := True;
      K := K + N;
    End;
  End;
  U8Valid := True;
End;

{ ligne lue hors de l'editeur (premier commentaire d'un exemple, sortie
  du preprocesseur) : en page 850 si c'est de l'UTF-8 valide avec au
  moins une suite de plusieurs octets, sinon telle quelle }
Function U8Line(S : String) : String;
Var Hi : Boolean;
Begin
  U8Line := S;
  If Length(S) = 0 Then Exit;
  If U8Valid(LongInt(@S[1]), Length(S), Hi) Then
    If Hi Then U8Line := Utf8To850(S);
End;

{ unite (caractere) de la ligne d'origine a l'adresse A (Rem octets) :
  rend sa longueur en octets ; Ch : caractere de la page 850 montre (-1 :
  rien, -2 : tabulation) ; Lo : 1 si l'unite ne se reecrit pas a
  l'identique a partir de Ch (hors de la page 850, ^Z, FEFF, octet
  invalide d'un fichier force en UTF-8) }
Function RawUnit(A, Rem : LongInt; Utf : Boolean; Var Ch, Lo : LongInt) : LongInt;
Var C, N, U : LongInt;
Begin
  RawUnit := 1;
  Lo := 0;
  C := RdB(A);
  Ch := C;
  If C = 9 Then Ch := -2
  Else If C = 26 Then
  Begin
    Ch := -1;
    Lo := 1;
  End
  Else If Utf And (C >= $80) Then
  Begin
    N := U8Seq(A, Rem, U);
    If N = 0 Then Lo := 1
    Else
    Begin
      RawUnit := N;
      If U = $FEFF Then
      Begin
        Ch := -1;
        Lo := 1;
      End
      Else
      Begin
        Ch := UniTo850(U);
        If (Ch < 128) Or (Cp850Uni[Ch - 128] <> U) Then Lo := 1;
      End;
    End;
  End;
End;

{ unites de la derniere ligne analysee par RawUnits : decalage et
  longueur dans la ligne d'origine, colonne et largeur dans le texte
  montre, caracteres a perte }
Var
  UnOfs, UnLen, UnCol, UnW, UnLoss : Array[0..MAXUN] Of LongInt;

{ analyser la ligne d'origine (A, L) : S, le texte montre (page 850,
  tabulations developpees, MAXLEN caracteres au plus) ; rend le nombre
  d'unites ; la derniere peut etre la "queue" (de largeur nulle) : ce qui
  depasse la colonne MAXLEN ou MAXUN unites, garde tel quel par
  EmitLine ; Loss : caracteres a perte de la ligne }
Function RawUnits(A, L : LongInt; Utf : Boolean; Var S : String; Var Loss : LongInt) : LongInt;
Var K, N, Ch, Lo, Len, Wd, J : LongInt;
Begin
  S := '';
  Loss := 0;
  N := 0;
  K := 0;
  While K < L Do
  Begin
    If (Length(S) >= MAXLEN) Or (N >= MAXUN - 1) Then
    Begin
      UnOfs[N] := K; UnLen[N] := L - K; UnCol[N] := Length(S); UnW[N] := 0; UnLoss[N] := 0;
      While K < L Do
      Begin
        K := K + RawUnit(A + K, L - K, Utf, Ch, Lo);
        UnLoss[N] := UnLoss[N] + Lo;
      End;
      Loss := Loss + UnLoss[N];
      Inc(N);
      Break;
    End;
    Len := RawUnit(A + K, L - K, Utf, Ch, Lo);
    UnOfs[N] := K; UnLen[N] := Len; UnCol[N] := Length(S); UnLoss[N] := Lo;
    If Ch = -2 Then
    Begin
      Wd := TABSZ - Length(S) Mod TABSZ;
      If Length(S) + Wd > MAXLEN Then Wd := MAXLEN - Length(S);
      For J := 1 To Wd Do S := S + ' ';
    End
    Else If Ch = -1 Then Wd := 0
    Else
    Begin
      S := S + Chr(Ch);
      Wd := 1;
    End;
    UnW[N] := Wd;
    Loss := Loss + Lo;
    Inc(N);
    K := K + Len;
  End;
  RawUnits := N;
End;

{ cle de hachage d'un texte (positive) }
Function LineHash(Const S : String) : LongInt;
Var K, H : LongInt;
Begin
  H := Length(S);
  For K := 1 To Length(S) Do H := (((H And $03FFFFFF) Shl 5) Or (H Shr 26)) Xor Ord(S[K]);
  LineHash := H;
End;

{ --- origine de la ligne I (voir BlockSize) --- }
Function OrgAddr(W, I : LongInt) : LongInt;
Begin
  OrgAddr := Wins[W].Mem + Wins[W].OrgOfs + SlotOf(W, I) * ORGSZ;
End;

Procedure SetOrg(W, I, Ofs, Len, Eol, Loss : LongInt);
Var A : LongInt;
Begin
  A := OrgAddr(W, I);
  WrL(A, Ofs);
  WrL(A + 4, Len Or (Eol Shl 28));
  WrL(A + 8, Loss);
End;

{ fin de ligne des lignes sans origine }
Function DocEol(W : LongInt) : LongInt;
Begin
  If Wins[W].Eol = OE_NONE Then DocEol := OE_CRLF Else DocEol := Wins[W].Eol;
End;

{ --- table des lignes d'origine a perte, par decalage croissant (une
  entree de LOSSZ octets : decalage, longueur et fin, pertes, cle du
  texte montre, pertes gardees par l'enregistrement en cours) --- }
Const
  LOSSZ = 20;

Procedure LosBuild(W : LongInt);
Var K, N, A, Ofs, LE, Lo, P, Lo2 : LongInt; S : String;
Begin
  If Wins[W].LosMem <> 0 Then Dummy := DosFreeMem(Wins[W].LosMem);
  Wins[W].LosMem := 0; Wins[W].LosN := 0; Wins[W].LosTot := 0;
  If Wins[W].RawMem = 0 Then Exit;
  N := 0;
  For K := 0 To Wins[W].NLines - 1 Do
  Begin
    A := OrgAddr(W, K);
    If (RdL(A) >= 0) And (RdL(A + 8) > 0) Then Inc(N);
  End;
  If N = 0 Then Exit;
  P := AllocBlock(N * LOSSZ);
  If P = 0 Then Exit;
  N := 0;
  For K := 0 To Wins[W].NLines - 1 Do
  Begin
    A := OrgAddr(W, K);
    Ofs := RdL(A);
    Lo := RdL(A + 8);
    If (Ofs >= 0) And (Lo > 0) Then
    Begin
      LE := RdL(A + 4);
      If RawUnits(Wins[W].RawMem + Ofs, LE And $0FFFFFFF, Wins[W].OrgUtf, S, Lo2) > 0 Then ;
      WrL(P + N * LOSSZ, Ofs);
      WrL(P + N * LOSSZ + 4, LE);
      WrL(P + N * LOSSZ + 8, Lo);
      WrL(P + N * LOSSZ + 12, LineHash(S));
      WrL(P + N * LOSSZ + 16, 0);
      Wins[W].LosTot := Wins[W].LosTot + Lo;
      Inc(N);
    End;
  End;
  Wins[W].LosMem := P;
  Wins[W].LosN := N;
End;

{ l'enregistrement garde Kept caracteres a perte de l'origine Ofs }
Procedure LosKeep(W, Ofs, Kept : LongInt);
Var L, H, M, V, A : LongInt;
Begin
  If (Kept <= 0) Or (Wins[W].LosN = 0) Then Exit;
  L := 0; H := Wins[W].LosN - 1;
  While L <= H Do
  Begin
    M := (L + H) Div 2;
    A := Wins[W].LosMem + M * LOSSZ;
    V := RdL(A);
    If V = Ofs Then
    Begin
      If RdL(A + 16) < Kept Then WrL(A + 16, Kept);
      Exit;
    End;
    If V < Ofs Then L := M + 1 Else H := M - 1;
  End;
End;

{ --- sortie de SaveFile : EmA = 0 : compter seulement (EmPos) --- }
Var
  EmA, EmCap, EmPos : LongInt;

Procedure EmB(B : LongInt);
Begin
  If (EmA <> 0) And (EmPos < EmCap) Then WrB(EmA + EmPos, B);
  Inc(EmPos);
End;

Procedure EmRaw(A, L : LongInt);
Begin
  If L <= 0 Then Exit;
  If (EmA <> 0) And (EmPos + L <= EmCap) Then MemMove(A, EmA + EmPos, L);
  EmPos := EmPos + L;
End;

{ texte en page 850, ecrit en UTF-8 (Utf) ou tel quel }
Procedure EmText(Const S : String; Utf : Boolean);
Var K, J : LongInt; T : String;
Begin
  For K := 1 To Length(S) Do
    If Not Utf Or (Ord(S[K]) < 128) Then EmB(Ord(S[K]))
    Else
    Begin
      T := Cp850ToU8(S[K]);
      For J := 1 To Length(T) Do EmB(Ord(T[J]));
    End;
End;

Procedure EmEol(E : LongInt);
Begin
  If (E = OE_CRLF) Or (E = OE_CR) Then EmB(13);
  If (E = OE_CRLF) Or (E = OE_LF) Then EmB(10);
End;

{ ecrire la ligne K de W (Last : la derniere ecrite) ; Same : les octets
  d'origine sont dans l'encodage de l'enregistrement ; Rec (deuxieme
  passe) : la ligne ecrite devient l'origine de sa case }
Procedure EmitLine(W, K : LongInt; Last, Utf, Same, Rec : Boolean);
Var T, D : String; A, R, Ofs, LE, Ln, OwnEol, NLoss, Lo, N, I, J, P, Q, E, Start, H : LongInt;
    Done : Boolean;
Begin
  T := GetLine(W, K);
  Start := EmPos;
  OwnEol := OE_NONE; NLoss := 0; Done := False;
  A := OrgAddr(W, K);
  Ofs := RdL(A);
  If Same And (Ofs >= 0) Then
  Begin
    LE := RdL(A + 4);
    Ln := LE And $0FFFFFFF;
    OwnEol := (LE Shr 28) And 3;
    R := Wins[W].RawMem + Ofs;
    N := RawUnits(R, Ln, Utf, D, Lo);
    If D = T Then
    Begin
      { ligne inchangee : ses octets d'origine }
      EmRaw(R, Ln);
      NLoss := Lo;
    End
    Else
    Begin
      { ligne modifiee : le debut et la fin communs avec le texte gardent
        leurs octets d'origine, le milieu est converti }
      P := 0; I := 0;
      While (I < N) And (UnW[I] <= Length(T) - P) And
            (Copy(T, P + 1, UnW[I]) = Copy(D, UnCol[I] + 1, UnW[I])) Do
      Begin
        P := P + UnW[I];
        Inc(I);
      End;
      Q := Length(T); J := N - 1;
      While (J >= I) And (UnW[J] <= Q - P) And
            (Copy(T, Q - UnW[J] + 1, UnW[J]) = Copy(D, UnCol[J] + 1, UnW[J])) Do
      Begin
        Q := Q - UnW[J];
        Dec(J);
      End;
      D := Copy(T, P + 1, Q - P);
      If J = N - 1 Then
      Begin
        { rien de garde a la fin : espaces de fin retires, comme avant }
        D := TrimR(D);
        If D = '' Then
          While (I > 0) And (UnW[I - 1] > 0) And (UnLen[I - 1] = 1) And
                ((RdB(R + UnOfs[I - 1]) = 32) Or (RdB(R + UnOfs[I - 1]) = 9)) Do Dec(I);
      End;
      For E := 0 To I - 1 Do NLoss := NLoss + UnLoss[E];
      For E := J + 1 To N - 1 Do NLoss := NLoss + UnLoss[E];
      If I < N Then EmRaw(R, UnOfs[I]) Else EmRaw(R, Ln);
      EmText(D, Utf);
      If J + 1 < N Then EmRaw(R + UnOfs[J + 1], Ln - UnOfs[J + 1]);
    End;
    LosKeep(W, Ofs, NLoss);
    Done := True;
  End
  Else If Same And (Ofs < 0) And (Wins[W].LosN > 0) Then
  Begin
    { ligne sans origine : le texte d'une ligne d'origine a perte ? }
    H := LineHash(T);
    E := 0;
    While Not Done And (E < Wins[W].LosN) Do
    Begin
      A := Wins[W].LosMem + E * LOSSZ;
      If RdL(A + 12) = H Then
      Begin
        LE := RdL(A + 4);
        Ln := LE And $0FFFFFFF;
        R := Wins[W].RawMem + RdL(A);
        N := RawUnits(R, Ln, Utf, D, Lo);
        If D = T Then
        Begin
          EmRaw(R, Ln);
          OwnEol := (LE Shr 28) And 3;
          NLoss := Lo;
          If RdL(A + 16) < Lo Then WrL(A + 16, Lo);
          Done := True;
        End;
      End;
      Inc(E);
    End;
  End;
  If Not Done Then EmText(TrimR(T), Utf);
  Ln := EmPos - Start;
  { fin de ligne : celle de l'origine, sinon celle du document ; apres la
    derniere ligne, seulement si le fichier en avait une }
  E := OE_NONE;
  If Not Last Then
  Begin
    If OwnEol <> OE_NONE Then E := OwnEol Else E := DocEol(W);
  End
  Else If OwnEol <> OE_NONE Then E := OwnEol
  Else If Not Wins[W].NoFinalEol Then E := DocEol(W);
  EmEol(E);
  If Rec Then SetOrg(W, K, Start, Ln, E, NLoss);
End;


{ ==================================================================== }
{ Fichiers                                                              }
{ ==================================================================== }

{ tabulations -> espaces (taquets toutes les 4 colonnes) }
Function ExpandTabs(S : String) : String;
Var R : String; K : LongInt;
Begin
  If Pos(#9, S) = 0 Then
  Begin
    ExpandTabs := S;
    Exit;
  End;
  R := '';
  For K := 1 To Length(S) Do
    If S[K] = #9 Then
    Begin
      Repeat
        R := R + ' ';
      Until (Length(R) Mod TABSZ = 0) Or (Length(R) >= MAXLEN);
    End
    Else If Length(R) < 255 Then R := R + S[K];
  ExpandTabs := R;
End;

{ --- lecture et ecriture par blocs de 32 Ko : le runtime d'OS2PC
  n'a pas de tampon pour les fichiers texte (SetTextBuf est sans effet) et
  un programme PM n'est pas preempte : des milliers de petites entrees/
  sorties figeraient le bureau (voir le gel de Pascal/4, commit 45b289f) --- }
Var
  RdF, WrF : File;
  RdBuf, WrBuf : Array[0..32767] Of Byte;
  RdPos, RdLen, WrLen : LongInt;
  RdEnd : Boolean;

Function ROpen(N : String) : Boolean;
Begin
  Assign(RdF, N);
  {$I-} Reset(RdF, 1); {$I+}
  ROpen := IOResult = 0;
  RdPos := 0; RdLen := 0; RdEnd := False;
End;

Procedure RFill;
Var Got : LongInt;
Begin
  RdPos := 0; RdLen := 0;
  If RdEnd Then Exit;
  Got := 0;
  {$I-} BlockRead(RdF, RdBuf, SizeOf(RdBuf), Got); {$I+}
  If (IOResult <> 0) Or (Got <= 0) Then
  Begin
    RdEnd := True;
    Got := 0;
  End;
  RdLen := Got;
End;

{ ligne suivante (CR LF, LF ou CR) ; faux a la fin du fichier }
Function RLine(Var S : String) : Boolean;
Var C : LongInt; Any : Boolean;
Begin
  S := '';
  Any := False;
  RLine := False;
  Repeat
    If RdPos >= RdLen Then
    Begin
      RFill;
      If RdLen = 0 Then
      Begin
        RLine := Any;
        Exit;
      End;
    End;
    C := RdBuf[RdPos];
    Inc(RdPos);
    Any := True;
    If C = 10 Then Break;
    If C = 13 Then
    Begin
      If RdPos >= RdLen Then RFill;
      If (RdPos < RdLen) And (RdBuf[RdPos] = 10) Then Inc(RdPos);
      Break;
    End;
    If (C <> 26) And (Length(S) < 255) Then S := S + Chr(C);
  Until False;
  RLine := True;
End;

Procedure RClose;
Begin
  Close(RdF);
  If IOResult <> 0 Then ;
End;

Function WOpen(N : String) : Boolean;
Begin
  Assign(WrF, N);
  {$I-} Rewrite(WrF, 1); {$I+}
  WOpen := IOResult = 0;
  WrLen := 0;
End;

Function WFlush : Boolean;
Var Put : LongInt;
Begin
  WFlush := True;
  If WrLen = 0 Then Exit;
  Put := 0;
  {$I-} BlockWrite(WrF, WrBuf, WrLen, Put); {$I+}
  If (IOResult <> 0) Or (Put <> WrLen) Then WFlush := False;
  WrLen := 0;
End;

Function WLine(Const S : String) : Boolean;
Var K : LongInt;
Begin
  WLine := True;
  If WrLen + Length(S) + 2 > SizeOf(WrBuf) Then WLine := WFlush;
  For K := 1 To Length(S) Do WrBuf[WrLen + K - 1] := Ord(S[K]);
  WrLen := WrLen + Length(S);
  WrBuf[WrLen] := 13; WrBuf[WrLen + 1] := 10;
  WrLen := WrLen + 2;
End;

Function WClose : Boolean;
Var Ok : Boolean;
Begin
  Ok := WFlush;
  {$I-} Close(WrF); {$I+}
  WClose := Ok And (IOResult = 0);
End;

{ charger le fichier N dans le document W (deja initialise) ; Faux si
  le fichier ne peut etre lu. Sources UTF-8 : le fichier entier est garde
  tel quel (RawMem), son encodage detecte (ForceEnc : Rouvrir en...) et
  chaque ligne retient son origine (voir RawUnits et SaveFile) }
Var
  ForceEnc : LongInt;                  { -1 : detecter ; EN_UTF8 ou EN_850 : force }
  SaveLost : LongInt;                  { caracteres perdus au dernier SaveFile (essais) }

Function LoadFile(W : LongInt; N : String) : Boolean;
Var Sz, Cap, A, L, C, St, P, E, Nx, Kind, Loss, NLf, NCrLf, NCr : LongInt;
    Utf, Hi, Bom : Boolean; S : String;
Begin
  LoadFile := False;
  Sz := FileSizeOf(N);
  If Sz < 0 Then Exit;
  If Not ROpen(N) Then Exit;
  Cap := Sz + 16;
  A := AllocBlock(Cap);
  If A = 0 Then
  Begin
    RClose;
    Exit;
  End;
  Wins[W].RawMem := A;
  L := 0;
  Repeat
    RFill;
    If RdLen = 0 Then Break;
    C := MinI(RdLen, Cap - L);
    MemMove(LongInt(@RdBuf), A + L, C);
    L := L + C;
  Until L >= Cap;
  RClose;
  Wins[W].RawLen := L;
  { encodage : marque EF BB BF, ou UTF-8 valide avec au moins une suite
    de plusieurs octets ; sinon la page 850, octets tels quels }
  Bom := (L >= 3) And (RdB(A) = $EF) And (RdB(A + 1) = $BB) And (RdB(A + 2) = $BF);
  If ForceEnc = EN_850 Then Utf := False
  Else If ForceEnc = EN_UTF8 Then Utf := True
  Else
  Begin
    Utf := Bom;
    If Not Utf Then
      If U8Valid(A, L, Hi) Then Utf := Hi;
  End;
  St := 0;
  If Utf And Bom Then St := 3;
  If Not Utf Then Wins[W].Enc := EN_850
  Else If Bom Then Wins[W].Enc := EN_BOM
  Else Wins[W].Enc := EN_UTF8;
  Wins[W].OrgUtf := Utf;
  { lignes (CR LF, LF ou CR) }
  NLf := 0; NCrLf := 0; NCr := 0;
  Wins[W].NoFinalEol := False;
  UndoOff := True;
  P := St;
  While P < L Do
  Begin
    E := P;
    While (E < L) And (RdB(A + E) <> 10) And (RdB(A + E) <> 13) Do Inc(E);
    Kind := OE_NONE;
    Nx := E;
    If E < L Then
    Begin
      If RdB(A + E) = 10 Then
      Begin
        Kind := OE_LF; Nx := E + 1; Inc(NLf);
      End
      Else If (E + 1 < L) And (RdB(A + E + 1) = 10) Then
      Begin
        Kind := OE_CRLF; Nx := E + 2; Inc(NCrLf);
      End
      Else
      Begin
        Kind := OE_CR; Nx := E + 1; Inc(NCr);
      End;
    End;
    If RawUnits(A + P, E - P, Utf, S, Loss) >= 0 Then ;
    If Not DocIns(W, Wins[W].NLines, S) Then Break;
    SetOrg(W, Wins[W].NLines - 1, P, E - P, Kind, Loss);
    Wins[W].NoFinalEol := Kind = OE_NONE;
    P := Nx;
  End;
  { fin de ligne des lignes ajoutees : celle du fichier (la plus
    frequente), CR LF pour un fichier d'une seule ligne }
  If (NLf > 0) And (NLf >= NCrLf) And (NLf >= NCr) Then Wins[W].Eol := OE_LF
  Else If (NCr > 0) And (NCr > NCrLf) Then Wins[W].Eol := OE_CR
  Else Wins[W].Eol := OE_CRLF;
  If Wins[W].NLines = 0 Then
  Begin
    If DocIns(W, 0, '') Then ;
    Wins[W].NoFinalEol := False;
  End;
  UndoOff := False;
  LosBuild(W);
  Wins[W].Modified := False;
  LoadFile := True;
End;

{ enregistrer W dans N (voir RawUnits : sans perte) }
Function SaveFile(W : LongInt; N : String) : Boolean;
Var K, Last, Lost, Total, NewMem, E, P, C : LongInt; Ok, Utf, Same : Boolean;
Begin
  SaveFile := False;
  SaveLost := 0;
  Utf := Wins[W].Enc <> EN_850;
  Same := (Wins[W].RawMem <> 0) And (Wins[W].OrgUtf = Utf);
  { sans les lignes vides ajoutees a la fin (celles du fichier restent) ;
    un document vide donne un fichier vide }
  Last := Wins[W].NLines - 1;
  While (Last >= 0) And (TrimR(GetLine(W, Last)) = '') And (RdL(OrgAddr(W, Last)) < 0) Do Dec(Last);
  { passe 1 : taille et caracteres perdus }
  For E := 0 To Wins[W].LosN - 1 Do WrL(Wins[W].LosMem + E * LOSSZ + 16, 0);
  EmA := 0; EmCap := 0; EmPos := 0;
  If Wins[W].Enc = EN_BOM Then EmPos := 3;
  For K := 0 To Last Do EmitLine(W, K, K = Last, Utf, Same, False);
  Total := EmPos;
  Lost := 0;
  For E := 0 To Wins[W].LosN - 1 Do
    Lost := Lost + RdL(Wins[W].LosMem + E * LOSSZ + 8) - RdL(Wins[W].LosMem + E * LOSSZ + 16);
  SaveLost := Lost;
  If (Lost > 0) And Not TestMode Then
  Begin
    LClr;
    LAdd(NameOf(N) + Acc(' contenait ') + IStr(Lost) + Acc(' caract^gre(s) absent(s) de la page de codes 850 '));
    LAdd(Acc('(cadres, symboles, emoji, autres alphabets...), que l''^editeur montre par ? ou par un signe proche. '));
    If Same Then LAdd(Acc('Des lignes qui les contenaient ont ^et^e effac^ees ou modifi^ees ^a leur place'))
    Else LAdd(Acc('L''encodage a chang^e (') + EncName(Wins[W].Enc) + ')');
    LAdd(Acc(' : ces caract^gres seront perdus (le fichier gardera ce que montre l''^editeur).'#10#10 +
             'Enregistrer quand m^xme ?'));
    If LMsgBox('Enregistrer', MB_YESNO Or MB_WARNING) <> MBID_YES Then Exit;
  End;
  NewMem := AllocBlock(Total + 16);
  If NewMem = 0 Then
  Begin
    ShowMsg(Acc('M^emoire insuffisante pour enregistrer ') + N + '.', PRODUCT, MB_OK Or MB_ERROR);
    Exit;
  End;
  { passe 2 : les octets ; chaque ligne ecrite devient son origine }
  EmA := NewMem; EmCap := Total + 16; EmPos := 0;
  If Wins[W].Enc = EN_BOM Then
  Begin
    EmB($EF); EmB($BB); EmB($BF);
  End;
  For K := 0 To Last Do EmitLine(W, K, K = Last, Utf, Same, True);
  EmA := 0;
  For K := Last + 1 To Wins[W].NLines - 1 Do WrL(OrgAddr(W, K), -1);
  If Wins[W].RawMem <> 0 Then Dummy := DosFreeMem(Wins[W].RawMem);
  Wins[W].RawMem := NewMem;
  Wins[W].RawLen := Total;
  Wins[W].OrgUtf := Utf;
  LosBuild(W);
  { ecriture par blocs de 32 Ko }
  If Not WOpen(N) Then
  Begin
    ShowMsg(Acc('Impossible de cr^eer le fichier ') + N + '.', PRODUCT, MB_OK Or MB_ERROR);
    Exit;
  End;
  Ok := True;
  P := 0;
  While Ok And (P < Total) Do
  Begin
    C := MinI(Total - P, SizeOf(WrBuf));
    MemMove(NewMem + P, LongInt(@WrBuf), C);
    WrLen := C;
    If Not WFlush Then Ok := False;
    P := P + C;
  End;
  If Not WClose Then Ok := False;
  If Not Ok Then
  Begin
    ShowMsg(Acc('Erreur d''^ecriture du fichier ') + N + Acc(' (disque plein ?).'), PRODUCT, MB_OK Or MB_ERROR);
    Exit;
  End;
  Wins[W].Modified := False;
  UndoMarkSaved(W);
  SaveFile := True;
End;

Procedure AddRecent(N : String); Forward;
Procedure IniSave; Forward;

{ ouvrir N (deja ouvert : l'activer) ; Quiet : sans message d'erreur }
Function OpenDoc(N : String; Quiet : Boolean) : LongInt;
Var W, C, Sz : LongInt;
Begin
  OpenDoc := -1;
  N := Trim(N);
  If N = '' Then Exit;
  If Not HasExt(N) And Not FileExists(N) Then N := N + '.RS';
  N := FullPath(N);
  W := FindDoc(N);
  If W >= 0 Then
  Begin
    Activate(W);
    OpenDoc := W;
    Exit;
  End;
  If Not FileExists(N) Then
  Begin
    If Not Quiet Then ShowMsg(Acc('Fichier introuvable : ') + N, PRODUCT, MB_OK Or MB_ERROR);
    Exit;
  End;
  { capacite : environ une ligne par 20 octets du fichier }
  Sz := FileSizeOf(N);
  C := MaxI(512, Sz Div 20 + 256);
  W := NewFilledDoc(C);
  If W < 0 Then Exit;
  If Not LoadFile(W, N) Then
  Begin
    DocFree(W);
    Wins[W].Used := False;
    ShowMsg(Acc('Lecture impossible : ') + N, PRODUCT, MB_OK Or MB_ERROR);
    Exit;
  End;
  Wins[W].FileName := N;
  Activate(W);
  StatusMsg := NameOf(N) + ' : ' + NStr(Wins[W].NLines) + ' lignes';
  AddRecent(N);
  UpdateWinMenu;
  OpenDoc := W;
End;

Procedure CloseWinNow(W : LongInt);
Var L, K : LongInt;
Begin
  If W = MsgWin Then MsgWin := -1;
  { la fenetre Explorateur fermee : le dossier aussi ; les fenetres
    rangees contre elle reprennent la place }
  If W = TreeWin Then
  Begin
    L := EdLeft;
    TreeWin := -1;
    ExpDir := '';
    TrN := 0; TrSel := 0; OpenN := 0;
    StatusMsg := Acc('Dossier ferm^e.');
    If L > 0 Then
      For K := 0 To MAXWIN - 1 Do
        If Wins[K].Used And (K <> W) And Not Wins[K].Max And (Wins[K].X >= L) Then
        Begin
          { la place de l'explorateur est rendue }
          Wins[K].X := Wins[K].X - L;
          Wins[K].W := Wins[K].W + L;
        End;
  End;
  If Wins[W].Kind = WK_EDIT Then DocFree(W);
  Wins[W].Used := False;
  ZRemove(W);
  If MatchW = W Then MatchW := -1;
  UpdateWinMenu;
  Redraw;
End;

Function SaveDoc(W : LongInt) : Boolean; Forward;
Procedure OpenInput(Mode : LongInt; Title, Prompt, Def : String); Forward;

{ fermer W en demandant d'enregistrer ; Faux : annule }
Function CloseWin(W : LongInt) : Boolean;
Var R : LongInt;
Begin
  CloseWin := False;
  If (W < 0) Or Not Wins[W].Used Then Exit;
  If (Wins[W].Kind = WK_EDIT) And Wins[W].Modified And Not Wins[W].ReadOnly Then
  Begin
    Activate(W);
    R := AskYesNo(DocTitle(W) + Acc(' a ^et^e modifi^e. Enregistrer les modifications ?'),
                  PRODUCT, MB_YESNOCANCEL Or MB_QUERY);
    If R = MBID_CANCEL Then Exit;
    If R = MBID_YES Then
      If Not SaveDoc(W) Then
      Begin
        { source sans nom : la boite Enregistrer sous est ouverte (non
          modale) ; la fermeture reprend quand elle a enregistre }
        If (DlgFr <> 0) And (DlgMode = DM_SAVEAS) Then PendCmd := CloseCmd;
        Exit;
      End;
  End;
  CloseWinNow(W);
  CloseWin := True;
End;

Function CloseAll : Boolean;
Var K : LongInt;
Begin
  CloseAll := False;
  For K := 0 To MAXWIN - 1 Do
    If Wins[K].Used Then
      If Not CloseWin(K) Then Exit;
  CloseAll := True;
End;

Procedure Tile;
Var K, N, C, R, I, Wd, Ht, W, AH, L : LongInt;
Begin
  If NZ = 0 Then Exit;
  { l'explorateur a gauche sur toute la hauteur ; Messages en bas sur le
    reste de la largeur, les sources en grille au-dessus }
  AH := AreaH;
  { l'explorateur reste range a gauche, sur toute la hauteur }
  L := 0;
  If (TreeWin >= 0) And Wins[TreeWin].Used Then
  Begin
    Wins[TreeWin].Max := False;
    Wins[TreeWin].X := 0; Wins[TreeWin].Y := 0;
    Wins[TreeWin].W := TreeWidth; Wins[TreeWin].H := AreaH;
    L := EdLeft;
  End;
  If (MsgWin >= 0) And Wins[MsgWin].Used Then
  Begin
    Wins[MsgWin].Max := False;
    Wins[MsgWin].H := MaxI(80, AreaH Div 4);
    Wins[MsgWin].X := L; Wins[MsgWin].W := CW - L;
    Wins[MsgWin].Y := AreaH - Wins[MsgWin].H;
    AH := Wins[MsgWin].Y;
  End;
  N := 0;
  For K := 0 To NZ - 1 Do
    If Wins[ZOrd[K]].Kind = WK_EDIT Then Inc(N);
  If N = 0 Then
  Begin
    Redraw;
    Exit;
  End;
  C := 1;
  While C * C < N Do Inc(C);
  R := (N + C - 1) Div C;
  Wd := (CW - L) Div C; Ht := AH Div R;
  I := 0;
  For K := 0 To NZ - 1 Do
  Begin
    W := ZOrd[K];
    If Wins[W].Kind = WK_EDIT Then
    Begin
      Wins[W].Max := False;
      Wins[W].X := L + (I Mod C) * Wd; Wins[W].Y := (I Div C) * Ht;
      Wins[W].W := Wd; Wins[W].H := Ht;
      { derniere rangee incomplete : les fenetres s'elargissent }
      If (I Div C = R - 1) And (N Mod C <> 0) Then
      Begin
        Wins[W].W := (CW - L) Div (N Mod C);
        Wins[W].X := L + (I Mod C) * Wins[W].W;
      End;
      Inc(I);
    End;
  End;
  Redraw;
End;

Procedure Cascade;
Var K, W, L, N, I : LongInt;
Begin
  { l'explorateur reste range a gauche ; les autres en cascade a sa droite }
  L := 0; N := NZ; I := 0;
  If (TreeWin >= 0) And Wins[TreeWin].Used Then
  Begin
    Wins[TreeWin].Max := False;
    Wins[TreeWin].X := 0; Wins[TreeWin].Y := 0;
    Wins[TreeWin].W := TreeWidth; Wins[TreeWin].H := AreaH;
    L := EdLeft;
    Dec(N);
  End;
  For K := 0 To NZ - 1 Do
  Begin
    W := ZOrd[K];
    If W = TreeWin Then Continue;
    Wins[W].Max := False;
    Wins[W].X := L + I * 22; Wins[W].Y := I * 22;
    Wins[W].W := MaxI(200, CW - L - (N - 1) * 22);
    Wins[W].H := MaxI(120, AreaH - (N - 1) * 22);
    Inc(I);
  End;
  Redraw;
End;

Procedure NextWin;
Var T : LongInt;
Begin
  If NZ < 2 Then Exit;
  { la fenetre active passe dessous }
  T := ZOrd[NZ - 1];
  MemMove(LongInt(@ZOrd[0]), LongInt(@ZOrd[1]), (NZ - 1) * 4);
  ZOrd[0] := T;
  Redraw;
End;

Procedure ToggleMax(W : LongInt);
Begin
  Wins[W].Max := Not Wins[W].Max;
  Redraw;
End;

{ ==================================================================== }
{ Curseur et defilement                                                 }
{ ==================================================================== }

{ rendre le curseur visible }
Procedure ShowCursor(W : LongInt);
Var R, C : LongInt;
Begin
  If TestMode Then Exit;
  R := Rows(W); C := Cols(W);
  If Wins[W].CY < Wins[W].TopL Then Wins[W].TopL := Wins[W].CY;
  If Wins[W].CY >= Wins[W].TopL + R Then Wins[W].TopL := Wins[W].CY - R + 1;
  If Wins[W].CX < Wins[W].LeftC Then Wins[W].LeftC := Wins[W].CX;
  If Wins[W].CX >= Wins[W].LeftC + C Then Wins[W].LeftC := Wins[W].CX - C + 1;
  If Wins[W].TopL < 0 Then Wins[W].TopL := 0;
  If Wins[W].LeftC < 0 Then Wins[W].LeftC := 0;
End;

Procedure ClampCursor(W : LongInt);
Begin
  If Wins[W].CY >= Wins[W].NLines Then Wins[W].CY := Wins[W].NLines - 1;
  If Wins[W].CY < 0 Then Wins[W].CY := 0;
  If Wins[W].CX < 0 Then Wins[W].CX := 0;
  If Wins[W].CX > MAXLEN Then Wins[W].CX := MAXLEN;
End;

{ deplacement : Ext etend la selection (Maj) }
Procedure CurTo(W, X, Y : LongInt; Ext : Boolean);
Begin
  If Ext Then
  Begin
    If Not Wins[W].SelOn Then
    Begin
      Wins[W].SelOn := True;
      Wins[W].SAX := Wins[W].CX; Wins[W].SAY := Wins[W].CY;
    End;
  End
  Else Wins[W].SelOn := False;
  Wins[W].CX := X; Wins[W].CY := Y;
  ClampCursor(W);
  ShowCursor(W);
  Wins[W].UTypeLine := -1;
End;

Procedure ScrollBy(W, DL, DC : LongInt);
Var MaxT : LongInt;
Begin
  MaxT := MaxI(0, ContentLines(W) - 1);
  Wins[W].TopL := Wins[W].TopL + DL;
  If Wins[W].TopL > MaxT Then Wins[W].TopL := MaxT;
  If Wins[W].TopL < 0 Then Wins[W].TopL := 0;
  Wins[W].LeftC := Wins[W].LeftC + DC;
  If Wins[W].LeftC > MAXLEN Then Wins[W].LeftC := MAXLEN;
  If Wins[W].LeftC < 0 Then Wins[W].LeftC := 0;
End;

{ ==================================================================== }
{ Edition                                                               }
{ ==================================================================== }

{ la fenetre W peut-elle etre modifiee ? (sinon : message dans la
  barre d'etat) }
Function CanEdit(W : LongInt) : Boolean;
Begin
  CanEdit := (W >= 0) And (Wins[W].Kind = WK_EDIT) And Not Wins[W].ReadOnly;
  If (W >= 0) And Wins[W].ReadOnly Then
  Begin
    StatusMsg := Acc('Fen^xtre en lecture seule (aide de Rust Developer)');
    RedrawStatus;
  End;
End;

{ ligne completee d'espaces jusqu'a la colonne X }
Function PadTo(S : String; X : LongInt) : String;
Begin
  While Length(S) < X Do S := S + ' ';
  PadTo := S;
End;

{ supprimer la selection ; Vrai si quelque chose a ete supprime }
Function DeleteSel(W : LongInt) : Boolean;
Var L1, C1, L2, C2, K : LongInt; S, T : String;
Begin
  DeleteSel := False;
  If Not HasSel(W) Then
  Begin
    Wins[W].SelOn := False;
    Exit;
  End;
  SelRange(W, L1, C1, L2, C2);
  S := PadTo(GetLine(W, L1), C1);
  T := GetLine(W, L2);
  S := Copy(S, 1, C1) + Copy(T, C2 + 1, 255);
  For K := L2 DownTo L1 + 1 Do DocDel(W, K);
  SetLine(W, L1, S);
  Wins[W].CX := C1; Wins[W].CY := L1;
  Wins[W].SelOn := False;
  ShowCursor(W);
  DeleteSel := True;
End;

{ --- retrait automatique du Rust ---
  CodeOf : le code de la ligne L de W (sans commentaires, chaines ni
  attributs ; voir CodeOfSt) }
Function CodeOfStr(S : String) : String;
Begin
  CodeOfStr := CodeOfSt(S, ST_NORMAL);
End;

Function CodeOf(W, L : LongInt) : String;
Begin
  CodeOf := CodeOfSt(GetLine(W, L), StateAt(W, L));
End;

{ le texte T se termine-t-il par le mot Wd (precede d'un blanc, d'une
  parenthese ou du debut) ? }
Function EndsWord(Const T, Wd : String) : Boolean;
Var N, M : LongInt;
Begin
  EndsWord := False;
  N := Length(T); M := Length(Wd);
  If N < M Then Exit;
  If Copy(T, N - M + 1, M) <> Wd Then Exit;
  If N = M Then EndsWord := True
  Else EndsWord := Not IsIdCh(T[N - M]);
End;

{ le texte T commence-t-il par le mot Wd ? }
Function StartsWord(Const T, Wd : String) : Boolean;
Var M : LongInt;
Begin
  M := Length(Wd);
  StartsWord := (Copy(T, 1, M) = Wd) And ((Length(T) = M) Or Not IsIdCh(T[M + 1]));
End;

{ le code T finit-il par la fleche d'un bras de match ("=>") ? }
Function EndsArm(Const T : String) : Boolean;
Begin
  EndsArm := (Length(T) >= 2) And (Copy(T, Length(T) - 1, 2) = '=>');
End;

{ retrait de la ligne de l'accolade (Op = accolade ouvrante), de la parenthese ('(')
  ou du crochet ('[') ouvrant qui correspond a un fermant tape en debut
  de ligne L ; -1 : introuvable (2000 lignes au plus) }
Function OpenIndentOf(W, L : LongInt; Op : Char) : LongInt;
Var D, K, J, N : LongInt; S : String; Cl : Char;
Begin
  OpenIndentOf := -1;
  If Op = '(' Then Cl := ')' Else If Op = '[' Then Cl := ']' Else Cl := '}';
  D := 1;
  K := L - 1;
  N := 0;
  While (K >= 0) And (N < 2000) Do
  Begin
    S := GetLine(W, K);
    ColorLine(W, K);
    For J := Length(S) DownTo 1 Do
      If Col[J] = C_TEXT Then
      Begin
        If S[J] = Cl Then Inc(D)
        Else If S[J] = Op Then
        Begin
          Dec(D);
          If D = 0 Then
          Begin
            OpenIndentOf := IndentOf(S);
            Exit;
          End;
        End;
      End;
    Dec(K);
    Inc(N);
  End;
End;

Function OpenBraceIndent(W, L : LongInt) : LongInt;
Begin
  OpenBraceIndent := OpenIndentOf(W, L, '{');
End;

{ frappe d'un caractere ; une accolade, une parenthese ou un crochet
  fermant tape en debut de ligne s'aligne sur la ligne de son ouvrant }
Procedure TypeChar(W : LongInt; C : Char);
Var S : String; I : LongInt;
Begin
  If DeleteSel(W) Then ;
  If Wins[W].CX >= MAXLEN Then Exit;
  S := PadTo(GetLine(W, Wins[W].CY), Wins[W].CX);
  If ((C = '}') Or (C = ')') Or (C = ']')) And (Trim(Copy(S, 1, Wins[W].CX)) = '') Then
  Begin
    If C = '}' Then I := OpenIndentOf(W, Wins[W].CY, '{')
    Else If C = ')' Then I := OpenIndentOf(W, Wins[W].CY, '(')
    Else I := OpenIndentOf(W, Wins[W].CY, '[');
    If (I >= 0) And (I <> Wins[W].CX) Then
    Begin
      S := Spaces(I) + Copy(S, Wins[W].CX + 1, 255);
      Wins[W].CX := I;
    End;
  End;
  If InsMode Or (Wins[W].CX >= Length(S)) Then
  Begin
    If Length(TrimR(S)) >= MAXLEN Then Exit;
    Insert(C, S, Wins[W].CX + 1);
  End
  Else S[Wins[W].CX + 1] := C;
  SetLine(W, Wins[W].CY, S);
  Inc(Wins[W].CX);
  ShowCursor(W);
End;

{ Entree : couper la ligne avec le retrait de la ligne courante ; apres
  une accolade, une parenthese ou un crochet ouvrant, ou apres "=>" (bras
  de match dont l'expression est sur la ligne suivante), un niveau de
  plus ; entre deux accolades (ou parentheses, crochets), la fermante
  descend d'une ligne de plus ; apres la virgule qui finit l'expression
  d'un bras "=>" ecrit sur la ligne precedente, retour au retrait du bras }
Procedure NewLine(W : LongInt);
Var S, Before, After, T, P : String; K, L : LongInt; Lc : Char;
Begin
  If DeleteSel(W) Then ;
  S := GetLine(W, Wins[W].CY);
  Before := TrimR(Copy(S, 1, Wins[W].CX));
  After := Trim(Copy(S, Wins[W].CX + 1, 255));
  K := IndentOf(S);
  If K > Wins[W].CX Then K := Wins[W].CX;
  { le code avant le curseur (sans commentaire ni chaine) }
  T := CodeOfSt(Before, StateAt(W, Wins[W].CY));
  If T <> '' Then Lc := T[Length(T)] Else Lc := ' ';
  If (Lc = '{') Or (Lc = '(') Or (Lc = '[') Then
  Begin
    If (After <> '') And (((Lc = '{') And (After[1] = '}')) Or ((Lc = '(') And (After[1] = ')')) Or
       ((Lc = '[') And (After[1] = ']'))) Then
    Begin
      If Not DocIns(W, Wins[W].CY + 1, Spaces(K) + After) Then Exit;
      If Not DocIns(W, Wins[W].CY + 1, Spaces(K + TABSZ)) Then Exit;
      SetLine(W, Wins[W].CY, Before);
      Inc(Wins[W].CY);
      Wins[W].CX := K + TABSZ;
      ShowCursor(W);
      Exit;
    End;
    K := K + TABSZ;
  End
  Else If EndsArm(T) Then K := K + TABSZ
  Else If (Lc = ',') And (Wins[W].CY > 0) Then
  Begin
    { expression d'un bras "=>" finie : retour au retrait du bras (la
      premiere ligne de code non vide au-dessus) }
    L := Wins[W].CY - 1;
    P := '';
    While (L >= 0) And (Wins[W].CY - L < 20) Do
    Begin
      P := CodeOf(W, L);
      If P <> '' Then Break;
      Dec(L);
    End;
    If (L >= 0) And EndsArm(P) And (IndentOf(GetLine(W, L)) < K) Then K := IndentOf(GetLine(W, L));
  End;
  If Not DocIns(W, Wins[W].CY + 1, Spaces(K) + After) Then Exit;
  SetLine(W, Wins[W].CY, Before);
  Inc(Wins[W].CY);
  Wins[W].CX := K;
  ShowCursor(W);
End;
Procedure BackSpace(W : LongInt);
Var S, P : String; N : LongInt;
Begin
  If DeleteSel(W) Then Exit;
  If Wins[W].CX > 0 Then
  Begin
    S := GetLine(W, Wins[W].CY);
    { dans le retrait : revenir au taquet precedent }
    If (Wins[W].CX <= Length(S)) And (Trim(Copy(S, 1, Wins[W].CX)) = '') And (Wins[W].CX >= TABSZ) Then
    Begin
      N := ((Wins[W].CX - 1) Mod TABSZ) + 1;
      Delete(S, Wins[W].CX - N + 1, N);
      SetLine(W, Wins[W].CY, S);
      Wins[W].CX := Wins[W].CX - N;
    End
    Else
    Begin
      If Wins[W].CX <= Length(S) Then Delete(S, Wins[W].CX, 1);
      SetLine(W, Wins[W].CY, S);
      Dec(Wins[W].CX);
    End;
  End
  Else If Wins[W].CY > 0 Then
  Begin
    P := GetLine(W, Wins[W].CY - 1);
    S := GetLine(W, Wins[W].CY);
    If Length(P) + Length(S) > MAXLEN Then Exit;
    SetLine(W, Wins[W].CY - 1, P + S);
    DocDel(W, Wins[W].CY);
    Dec(Wins[W].CY);
    Wins[W].CX := Length(P);
  End;
  ShowCursor(W);
End;

Procedure DeleteChar(W : LongInt);
Var S, N : String;
Begin
  If DeleteSel(W) Then Exit;
  S := GetLine(W, Wins[W].CY);
  If Wins[W].CX < Length(S) Then
  Begin
    Delete(S, Wins[W].CX + 1, 1);
    SetLine(W, Wins[W].CY, S);
  End
  Else If Wins[W].CY < Wins[W].NLines - 1 Then
  Begin
    N := GetLine(W, Wins[W].CY + 1);
    S := PadTo(S, Wins[W].CX);
    If Length(S) + Length(N) > MAXLEN Then Exit;
    SetLine(W, Wins[W].CY, S + N);
    DocDel(W, Wins[W].CY + 1);
  End;
End;

Procedure DeleteLine(W : LongInt);
Begin
  Wins[W].SelOn := False;
  If Wins[W].NLines <= 1 Then SetLine(W, 0, '')
  Else DocDel(W, Wins[W].CY);
  ClampCursor(W);
  Wins[W].CX := 0;
  ShowCursor(W);
End;

Procedure TabKey(W : LongInt);
Var N : LongInt;
Begin
  N := TABSZ - (Wins[W].CX Mod TABSZ);
  While N > 0 Do
  Begin
    TypeChar(W, ' ');
    Dec(N);
  End;
End;

{ lignes touchees par la selection (L2 exclue si la selection s'arrete
  en colonne 0) ; sans selection : la ligne du curseur }
Procedure SelLines(W : LongInt; Var L1, L2 : LongInt);
Var C1, C2 : LongInt;
Begin
  If HasSel(W) Then
  Begin
    SelRange(W, L1, C1, L2, C2);
    If (L2 > L1) And (C2 = 0) Then Dec(L2);
  End
  Else
  Begin
    L1 := Wins[W].CY; L2 := L1;
  End;
End;

{ reselectionner les lignes L1..L2 entieres apres une operation de bloc }
Procedure SelectLines(W, L1, L2 : LongInt);
Begin
  Wins[W].SelOn := True;
  Wins[W].SAY := L1; Wins[W].SAX := 0;
  If L2 + 1 < Wins[W].NLines Then
  Begin
    Wins[W].CY := L2 + 1; Wins[W].CX := 0;
  End
  Else
  Begin
    Wins[W].CY := L2; Wins[W].CX := LineLen(W, L2);
  End;
  ShowCursor(W);
End;

{ indenter (D > 0) ou desindenter (D < 0) les lignes selectionnees }
Procedure IndentBlock(W, D : LongInt);
Var L1, L2, K, N : LongInt; S : String;
Begin
  SelLines(W, L1, L2);
  For K := L1 To L2 Do
  Begin
    S := GetLine(W, K);
    If D > 0 Then
    Begin
      If (S <> '') And (Length(S) + TABSZ <= MAXLEN) Then SetLine(W, K, Spaces(TABSZ) + S);
    End
    Else
    Begin
      N := MinI(TABSZ, IndentOf(S));
      If N > 0 Then SetLine(W, K, Copy(S, N + 1, 255));
    End;
  End;
  If HasSel(W) Or (L2 > L1) Then SelectLines(W, L1, L2)
  Else If D > 0 Then Wins[W].CX := Wins[W].CX + TABSZ
  Else Wins[W].CX := MaxI(0, Wins[W].CX - TABSZ);
  ClampCursor(W);
End;

{ commenter (//) ou decommenter les lignes selectionnees ; les "//" sont
  places au retrait le plus petit des lignes non vides ; decommenter
  retire le "//" (et un blanc) en tete de chaque ligne }
Procedure CommentBlock(W : LongInt; On : Boolean);
Var L1, L2, K, M, P : LongInt; S, T : String;
Begin
  SelLines(W, L1, L2);
  M := MAXLEN;
  For K := L1 To L2 Do
  Begin
    S := GetLine(W, K);
    If Trim(S) <> '' Then M := MinI(M, IndentOf(S));
  End;
  If M = MAXLEN Then M := 0;
  For K := L1 To L2 Do
  Begin
    S := TrimR(GetLine(W, K));
    If On Then
    Begin
      If (Trim(S) <> '') And (Length(S) + 3 <= MAXLEN) Then
        SetLine(W, K, Copy(PadTo(S, M), 1, M) + '// ' + Copy(S, M + 1, 255));
    End
    Else
    Begin
      P := IndentOf(S);
      T := Copy(S, P + 1, 255);
      If Copy(T, 1, 2) = '//' Then
      Begin
        Delete(T, 1, 2);
        If (T <> '') And (T[1] = ' ') Then Delete(T, 1, 1);
        SetLine(W, K, Spaces(P) + T);
      End;
    End;
  End;
  If HasSel(W) Or (L2 > L1) Then SelectLines(W, L1, L2);
  ClampCursor(W);
End;
{ mot sous le curseur ; Path : caracteres d'un nom de fichier admis }
Function OkCh(C : Char; Path : Boolean) : Boolean;
Begin
  OkCh := IsIdCh(C) Or (Path And ((C = '.') Or (C = '\') Or (C = ':') Or (C = '-')));
End;

Function WordAt(W : LongInt; Path : Boolean) : String;
Var S : String; A, B : LongInt;
Begin
  S := GetLine(W, Wins[W].CY);
  A := Wins[W].CX + 1;
  If (A > Length(S)) Or Not OkCh(S[A], Path) Then
    If (A > 1) And (A - 1 <= Length(S)) And OkCh(S[A - 1], Path) Then Dec(A);
  If (A > Length(S)) Or Not OkCh(S[A], Path) Then
  Begin
    WordAt := '';
    Exit;
  End;
  B := A;
  While (A > 1) And OkCh(S[A - 1], Path) Do Dec(A);
  While (B < Length(S)) And OkCh(S[B + 1], Path) Do Inc(B);
  WordAt := Copy(S, A, B - A + 1);
End;

{ selectionner le mot sous le curseur (double clic) }
Procedure SelectWord(W : LongInt);
Var S : String; A, B : LongInt;
Begin
  S := GetLine(W, Wins[W].CY);
  A := Wins[W].CX + 1;
  If (A > Length(S)) Or Not IsIdCh(S[A]) Then Exit;
  B := A;
  While (A > 1) And IsIdCh(S[A - 1]) Do Dec(A);
  While (B < Length(S)) And IsIdCh(S[B + 1]) Do Inc(B);
  Wins[W].SelOn := True;
  Wins[W].SAX := A - 1; Wins[W].SAY := Wins[W].CY;
  Wins[W].CX := B;
End;

Procedure SelectAll(W : LongInt);
Begin
  Wins[W].SelOn := True;
  Wins[W].SAX := 0; Wins[W].SAY := 0;
  Wins[W].CY := Wins[W].NLines - 1;
  Wins[W].CX := LineLen(W, Wins[W].CY);
  ShowCursor(W);
End;

{ mot suivant / precedent }
Procedure WordRight(W : LongInt; Ext : Boolean);
Var S : String; X, Y : LongInt;
Begin
  X := Wins[W].CX; Y := Wins[W].CY;
  S := GetLine(W, Y);
  If X >= Length(S) Then
  Begin
    If Y < Wins[W].NLines - 1 Then
    Begin
      Inc(Y);
      S := GetLine(W, Y);
      X := IndentOf(S);
    End;
  End
  Else
  Begin
    While (X < Length(S)) And IsIdCh(S[X + 1]) Do Inc(X);
    While (X < Length(S)) And Not IsIdCh(S[X + 1]) Do Inc(X);
  End;
  CurTo(W, X, Y, Ext);
End;

Procedure WordLeft(W : LongInt; Ext : Boolean);
Var S : String; X, Y : LongInt;
Begin
  X := Wins[W].CX; Y := Wins[W].CY;
  S := GetLine(W, Y);
  If X > Length(S) Then X := Length(S);
  If X = 0 Then
  Begin
    If Y > 0 Then
    Begin
      Dec(Y);
      X := LineLen(W, Y);
    End;
  End
  Else
  Begin
    While (X > 0) And Not IsIdCh(S[X]) Do Dec(X);
    While (X > 0) And IsIdCh(S[X]) Do Dec(X);
  End;
  CurTo(W, X, Y, Ext);
End;

{ aller a la parenthese correspondante }
Procedure GoMatch(W : LongInt);
Begin
  FindMatch(W);
  If MatchW <> W Then
  Begin
    StatusMsg := Acc('Pas de parenth^gse au curseur');
    Exit;
  End;
  CurTo(W, MatchC2, MatchL2, False);
End;

{ ==================================================================== }
{ Presse-papiers (CF_TEXT, lignes separees par CR LF)                   }
{ ==================================================================== }

Var ClipN : LongInt;

Procedure ClipPut(C : LongInt);
Begin
  If ClipN < SizeOf(ClipBuf) - 1 Then
  Begin
    ClipBuf[ClipN] := C;
    Inc(ClipN);
  End;
End;

Function SelText(W : LongInt) : Boolean;
Var L1, C1, L2, C2, K, J : LongInt; S : String;
Begin
  SelText := False;
  ClipN := 0;
  If Not HasSel(W) Then Exit;
  SelRange(W, L1, C1, L2, C2);
  For K := L1 To L2 Do
  Begin
    S := GetLine(W, K);
    If K = L2 Then S := Copy(PadTo(S, C2), 1, C2);
    If K = L1 Then S := Copy(S, C1 + 1, 255);
    For J := 1 To Length(S) Do ClipPut(Ord(S[J]));
    If K < L2 Then
    Begin
      ClipPut(13); ClipPut(10);
    End;
  End;
  ClipBuf[ClipN] := 0;
  SelText := True;
End;

Procedure CopySel(W : LongInt);
Begin
  If Not SelText(W) Then Exit;
  If WinOpenClipbrd(Hab) <> 0 Then
  Begin
    Dummy := WinEmptyClipbrd(Hab);
    Dummy := WinSetClipbrdData(Hab, LongInt(@ClipBuf), 1, $400);
    Dummy := WinCloseClipbrd(Hab);
  End;
  If ClipN >= SizeOf(ClipBuf) - 1 Then StatusMsg := Acc('S^election trop grande : 32 Ko copi^es');
End;

Procedure CutSel(W : LongInt);
Begin
  CopySel(W);
  If DeleteSel(W) Then ;
End;

{ inserer le texte ASCIIZ en A (CR LF, LF, tabulations) au curseur }
Procedure InsertText(W, A : LongInt);
Var S, Tail, Cur : String; C : LongInt;
Begin
  If DeleteSel(W) Then ;
  S := PadTo(GetLine(W, Wins[W].CY), Wins[W].CX);
  Tail := Copy(S, Wins[W].CX + 1, 255);
  Cur := Copy(S, 1, Wins[W].CX);
  C := RdB(A);
  While C <> 0 Do
  Begin
    If C = 10 Then
    Begin
      SetLine(W, Wins[W].CY, Cur);
      If Not DocIns(W, Wins[W].CY + 1, '') Then Exit;
      Inc(Wins[W].CY);
      Cur := '';
    End
    Else If C = 9 Then
    Begin
      Repeat
        Cur := Cur + ' ';
      Until (Length(Cur) Mod TABSZ = 0) Or (Length(Cur) >= MAXLEN);
    End
    Else If (C <> 13) And (Length(Cur) < MAXLEN) Then Cur := Cur + Chr(C);
    Inc(A);
    C := RdB(A);
  End;
  Wins[W].CX := Length(Cur);
  SetLine(W, Wins[W].CY, Cur + Tail);
  ShowCursor(W);
End;

Procedure Paste(W : LongInt);
Var A : LongInt;
Begin
  If WinOpenClipbrd(Hab) = 0 Then Exit;
  A := WinQueryClipbrdData(Hab, 1);
  If A <> 0 Then InsertText(W, A);
  Dummy := WinCloseClipbrd(Hab);
End;

{ ==================================================================== }
{ Recherche et remplacement                                             }
{ ==================================================================== }

{ position de F dans S a partir de l'indice K selon les options (casse,
  mot entier) ; 0 : absente }
Function FindIn(F, S : String; K : LongInt) : LongInt;
Var P, Q : LongInt; T : String;
Begin
  FindIn := 0;
  If F = '' Then Exit;
  If Not FindCase Then
  Begin
    F := UpStr(F);
    S := UpStr(S);
  End;
  Q := K;
  While Q <= Length(S) - Length(F) + 1 Do
  Begin
    T := Copy(S, Q, 255);
    P := Pos(F, T);
    If P = 0 Then Exit;
    P := P + Q - 1;
    If Not FindWord Or (((P = 1) Or Not IsIdCh(S[P - 1])) And
       ((P + Length(F) > Length(S)) Or Not IsIdCh(S[P + Length(F)]))) Then
    Begin
      FindIn := P;
      Exit;
    End;
    Q := P + 1;
  End;
End;

{ occurrence suivante de FindText a partir du curseur ; vrai si trouvee }
Function FindAgain(W : LongInt) : Boolean;
Var K, Y, X, P : LongInt; S : String;
Begin
  FindAgain := False;
  If (W < 0) Or (FindText = '') Then Exit;
  Y := Wins[W].CY;
  X := Wins[W].CX;
  For K := 0 To Wins[W].NLines Do
  Begin
    S := GetLine(W, Y);
    If K = 0 Then P := FindIn(FindText, S, X + 1) Else P := FindIn(FindText, S, 1);
    If P > 0 Then
    Begin
      Wins[W].SelOn := True;
      Wins[W].SAY := Y; Wins[W].SAX := P - 1;
      Wins[W].CY := Y; Wins[W].CX := P - 1 + Length(FindText);
      ShowCursor(W);
      { la ligne trouvee pas tout en bas de la fenetre }
      If Not TestMode And (Wins[W].CY - Wins[W].TopL > Rows(W) - 3) Then
        Wins[W].TopL := MaxI(0, Wins[W].CY - Rows(W) Div 3);
      StatusMsg := '';
      Redraw;
      FindAgain := True;
      Exit;
    End;
    Inc(Y);
    X := 0;
    If Y >= Wins[W].NLines Then Y := 0;
  End;
  StatusMsg := Acc('Cha^ine introuvable : ') + FindText;
  Redraw;
End;

{ la selection est-elle exactement le texte cherche ? }
Function SelIsFind(W : LongInt) : Boolean;
Var L1, C1, L2, C2 : LongInt; S : String;
Begin
  SelIsFind := False;
  If Not HasSel(W) Then Exit;
  SelRange(W, L1, C1, L2, C2);
  If (L1 <> L2) Or (C2 - C1 <> Length(FindText)) Then Exit;
  S := GetLine(W, L1);
  SelIsFind := FindIn(FindText, Copy(S, C1 + 1, C2 - C1), 1) = 1;
End;

{ Remplacer : la selection (si c'est le texte cherche), puis suivant }
Procedure ReplaceOne(W : LongInt);
Var L1, C1, L2, C2 : LongInt; S : String;
Begin
  If Not CanEdit(W) Then Exit;
  If SelIsFind(W) Then
  Begin
    UndoBegin(W, False);
    SelRange(W, L1, C1, L2, C2);
    S := GetLine(W, L1);
    S := Copy(S, 1, C1) + ReplText + Copy(S, C2 + 1, 255);
    If Length(S) <= MAXLEN Then
    Begin
      SetLine(W, L1, S);
      Wins[W].SelOn := False;
      Wins[W].CY := L1; Wins[W].CX := C1 + Length(ReplText);
    End;
  End;
  If FindAgain(W) Then ;
End;

{ Remplacer tout (une seule action pour Annuler) ; rend le nombre }
Function ReplaceAll(W : LongInt) : LongInt;
Var K, P, N : LongInt; S : String;
Begin
  ReplaceAll := 0;
  If Not CanEdit(W) Or (FindText = '') Then Exit;
  UndoBegin(W, False);
  N := 0;
  For K := 0 To Wins[W].NLines - 1 Do
  Begin
    S := GetLine(W, K);
    P := FindIn(FindText, S, 1);
    If P = 0 Then Continue;
    While P > 0 Do
    Begin
      If Length(S) - Length(FindText) + Length(ReplText) > MAXLEN Then Break;
      S := Copy(S, 1, P - 1) + ReplText + Copy(S, P + Length(FindText), 255);
      Inc(N);
      P := FindIn(FindText, S, P + Length(ReplText));
    End;
    SetLine(W, K, S);
  End;
  Wins[W].SelOn := False;
  ClampCursor(W);
  ShowCursor(W);
  ReplaceAll := N;
End;

Procedure GotoLineCol(W, N, C : LongInt);
Begin
  If W < 0 Then Exit;
  If N < 1 Then N := 1;
  If N > Wins[W].NLines Then N := Wins[W].NLines;
  Wins[W].SelOn := False;
  Wins[W].CY := N - 1;
  If C < 1 Then C := 1;
  Wins[W].CX := C - 1;
  ClampCursor(W);
  { la ligne au premier tiers de la fenetre }
  If Not TestMode Then
    Wins[W].TopL := MaxI(0, MinI(N - 1 - Rows(W) Div 3, Wins[W].NLines - Rows(W)));
  ShowCursor(W);
  Wins[W].UTypeLine := -1;
  Redraw;
End;

{ ==================================================================== }
{ Fenetre Messages et diagnostics de RUSTC                              }
{ ==================================================================== }

Var DiagDir : String;                  { repertoire courant de RUSTC (chemins relatifs) }
    LastDiag : LongInt;                { dernier diagnostic (pour les lignes "= aide:") }

Procedure MsgClear;
Begin
  LastDiag := -1;
  MsgCount := 0;
  MsgSel := -1;
  NMsgFiles := 0;
End;

Function AddMsgFile(N : String) : LongInt;
Var K : LongInt;
Begin
  K := FileIdx(N);
  If (K < 0) And (NMsgFiles < MAXMF) Then
  Begin
    MsgFiles[NMsgFiles] := N;
    K := NMsgFiles;
    Inc(NMsgFiles);
  End;
  AddMsgFile := K;
End;

Procedure MsgAdd(S : String; Kind, F, L, C : LongInt);
Begin
  If MsgCount >= MAXMSG Then Exit;
  MsgText[MsgCount] := S;
  MsgKind[MsgCount] := Kind;
  MsgFile[MsgCount] := F;
  MsgLine[MsgCount] := L;
  MsgCol[MsgCount] := C;
  Inc(MsgCount);
End;

{ Analyse d'une ligne de la sortie de RUSTC (contrat) :
    CHEMIN(ligne,col): erreur: message
    CHEMIN(ligne,col): avertissement: message
      = aide: complement du diagnostic qui precede
    RUSTC: erreur: message             (sans position)
    RUSTLIB(ligne,col): erreur: message     (bibliotheques integrees)
    Compilation reussie : 0 erreur(s), 1 avertissement(s) ...   (bilan)
  Rend le genre (MK_*) ; Fi, Ln, Cl : chemin, ligne, colonne (0 : aucune) ;
  Cd : code eventuel ("erreur E0382: ..." ou "erreur[E0382]: ...") ; Tx :
  message. Accepte aussi "error"/"warning", "CHEMIN(ligne)" et
  "CHEMIN:ligne:col: erreur: ...". Une ligne "= aide:" (ou "= help:",
  "= note:") rend MK_HELP avec son texte dans Tx. }
Function ParseDiag(S : String; Var Fi : String; Var Ln, Cl : LongInt; Var Cd, Tx : String) : LongInt;
Const
  NKW = 5;
  KwTxt : Array[1..NKW] Of String[20] = (': erreur fatale', ': erreur', ': avertissement', ': error', ': warning');
  KwKind : Array[1..NKW] Of LongInt = (MK_ERR, MK_ERR, MK_WARN, MK_ERR, MK_WARN);
Var P, K, Q, E, V, I, N : LongInt; U, Head, Pos2 : String; Kind : LongInt;
Begin
  ParseDiag := MK_INFO;
  Fi := ''; Ln := 0; Cl := 0; Cd := ''; Tx := Trim(S);
  U := LowStr(Tx);
  If (Copy(U, 1, 1) = '=') And ((Pos('aide', U) > 0) Or (Pos('help', U) > 0) Or (Pos('note', U) > 0)) Then
  Begin
    { "  = aide: ..." : complement du diagnostic precedent }
    ParseDiag := MK_HELP;
    Exit;
  End;
  U := LowStr(S);
  Kind := MK_INFO; P := 0; Q := 0;
  For I := 1 To NKW Do
    If Kind = MK_INFO Then
    Begin
      K := Pos(KwTxt[I], U);
      If K > 0 Then
      Begin
        Q := K + Length(KwTxt[I]);
        { le mot doit finir la (pas "erreurs") ; "erreur[E0382]:" }
        If (Q > Length(U)) Or (U[Q] = ':') Or (U[Q] = ' ') Or (U[Q] = '[') Then
        Begin
          Kind := KwKind[I];
          P := K;
        End;
      End;
    End;
  If Kind = MK_INFO Then
  Begin
    { bilan : "n erreur(s), m avertissement(s)" (ou "Compilation reussie/echouee") }
    K := Pos('erreur(s)', U);
    If (K > 0) And (Pos('avertissement(s)', U) > 0) Then
    Begin
      Q := K - 1;
      While (Q > 0) And (U[Q] = ' ') Do Dec(Q);
      N := 0; V := 1; E := 0;
      While (Q > 0) And IsDigit(U[Q]) Do
      Begin
        N := N + (Ord(U[Q]) - 48) * V;
        V := V * 10;
        Inc(E);
        Dec(Q);
      End;
      If E > 0 Then
      Begin
        If N = 0 Then ParseDiag := MK_OK Else ParseDiag := MK_FAIL;
        Exit;
      End;
    End;
    If Pos('compilation ', U) = 1 Then
    Begin
      If (Pos('compilation r', U) = 1) And (Pos('ussi', U) > 0) Then ParseDiag := MK_OK
      Else If Pos('chou', U) > 0 Then ParseDiag := MK_FAIL;
    End;
    Exit;
  End;
  Head := Copy(S, 1, P - 1);
  { code eventuel entre le mot et les deux-points }
  K := Q;
  If (K <= Length(S)) And (S[K] = ' ') Then
  Begin
    While (K <= Length(S)) And (S[K] = ' ') Do Inc(K);
    E := K;
    While (E <= Length(S)) And (S[E] <> ':') And (S[E] <> ' ') Do Inc(E);
    If (E <= Length(S)) And (S[E] = ':') And (E > K) Then
    Begin
      Cd := UpStr(Copy(S, K, E - K));
      K := E + 1;
    End
    Else K := Q;
  End
  Else If (K <= Length(S)) And (S[K] = '[') Then
  Begin
    E := K;
    While (E <= Length(S)) And (S[E] <> ']') Do Inc(E);
    Cd := UpStr(Copy(S, K + 1, E - K - 1));
    K := E + 1;
    If (K <= Length(S)) And (S[K] = ':') Then Inc(K);
  End
  Else If (K <= Length(S)) And (S[K] = ':') Then Inc(K);
  Tx := Trim(Copy(S, K, 255));
  { position : CHEMIN(ligne,col), CHEMIN(ligne) ou CHEMIN:ligne:col }
  Head := TrimR(Head);
  If (Head <> '') And (Head[Length(Head)] = ')') Then
  Begin
    K := Length(Head);
    While (K > 0) And (Head[K] <> '(') Do Dec(K);
    If K > 0 Then
    Begin
      Pos2 := Copy(Head, K + 1, Length(Head) - K - 1);
      Fi := Trim(Copy(Head, 1, K - 1));
      Q := Pos(',', Pos2);
      If Q > 0 Then
      Begin
        Val(Trim(Copy(Pos2, 1, Q - 1)), V, E);
        If E = 0 Then Ln := V;
        Val(Trim(Copy(Pos2, Q + 1, 255)), V, E);
        If E = 0 Then Cl := V;
      End
      Else
      Begin
        Val(Trim(Pos2), V, E);
        If E = 0 Then Ln := V;
      End;
    End;
  End
  Else If (Length(Head) > 3) And IsDigit(Head[Length(Head)]) Then
  Begin
    { style GNAT : FICHIER:12:5 }
    K := Length(Head);
    While (K > 2) And (Head[K] <> ':') Do Dec(K);
    Val(Copy(Head, K + 1, 255), V, E);
    If (K > 2) And (E = 0) Then
    Begin
      Q := K - 1;
      While (Q > 2) And (Head[Q] <> ':') Do Dec(Q);
      If (Q > 2) And (Q < K - 1) Then
      Begin
        Val(Copy(Head, Q + 1, K - Q - 1), N, E);
        If E = 0 Then
        Begin
          Ln := N; Cl := V; Fi := Trim(Copy(Head, 1, Q - 1));
        End
        Else
        Begin
          Ln := V; Fi := Trim(Copy(Head, 1, K - 1));
        End;
      End
      Else
      Begin
        Ln := V; Fi := Trim(Copy(Head, 1, K - 1));
      End;
    End
    Else Fi := Head;
  End
  Else If (UpStr(Head) <> 'RUSTC') And (UpStr(Head) <> 'RUSTC.EXE') Then Fi := Head;
  ParseDiag := Kind;
End;

{ "thread 'main' panicked at C:\RUST\X.RS:12:5:" (Rust 1.73 et suivants)
  ou "thread 'main' panicked at 'message', X.RS:12:5" : Vrai, avec le
  chemin, la ligne, la colonne et le message s'il est sur la ligne }
Function ParsePanic(S : String; Var Fi : String; Var Ln, Cl : LongInt; Var Tx : String) : Boolean;
Var K, Q, V, E, A, B : LongInt; T : String;
Begin
  ParsePanic := False;
  Fi := ''; Ln := 0; Cl := 0; Tx := '';
  K := Pos('panicked at ', S);
  If (K = 0) Or (Pos('thread ', S) = 0) Then Exit;
  T := Trim(Copy(S, K + 12, 255));
  If (T <> '') And (T[1] = '''') Then
  Begin
    { ancien format : 'message', fichier:l:c }
    Q := Length(T);
    While (Q > 1) And (T[Q] <> '''') Do Dec(Q);
    Tx := Copy(T, 2, Q - 2);
    T := Trim(Copy(T, Q + 1, 255));
    If (T <> '') And (T[1] = ',') Then T := Trim(Copy(T, 2, 255));
  End;
  If (T <> '') And (T[Length(T)] = ':') Then Delete(T, Length(T), 1);
  { fichier:ligne:colonne (le fichier peut contenir "C:") }
  B := Length(T);
  While (B > 0) And (T[B] <> ':') Do Dec(B);
  If B <= 1 Then Exit;
  A := B - 1;
  While (A > 0) And (T[A] <> ':') Do Dec(A);
  If A <= 1 Then Exit;
  Val(Copy(T, A + 1, B - A - 1), V, E);
  If E <> 0 Then Exit;
  Ln := V;
  Val(Copy(T, B + 1, 255), V, E);
  If E = 0 Then Cl := V;
  Fi := Trim(Copy(T, 1, A - 1));
  ParsePanic := Fi <> '';
End;


{ ajouter une ligne de RUSTC a la fenetre Messages (chemins abreges en
  NOM.RS) ; rend le genre ; une ligne "= aide:" prend la position du
  diagnostic qui la precede (Entree y va aussi) }
Function AddCompilerLine(S : String) : LongInt;
Var Kind, Ln, Cl, F : LongInt; Fi, Cd, Tx, T : String;
Begin
  Kind := ParseDiag(S, Fi, Ln, Cl, Cd, Tx);
  AddCompilerLine := Kind;
  If Kind = MK_HELP Then
  Begin
    If (LastDiag >= 0) And (LastDiag < MsgCount) Then
      MsgAdd('    ' + Tx, MK_HELP, MsgFile[LastDiag], MsgLine[LastDiag], MsgCol[LastDiag])
    Else MsgAdd('    ' + Tx, MK_HELP, -1, -1, 0);
    Exit;
  End;
  If (Kind = MK_ERR) Or (Kind = MK_WARN) Then
  Begin
    F := -1;
    If Kind = MK_ERR Then T := 'erreur' Else T := 'avertissement';
    If Cd <> '' Then T := T + '[' + Cd + ']';
    If UpStr(Fi) = 'RUSTLIB' Then
    Begin
      { bibliotheques integrees a RUSTC : pas de fichier a ouvrir }
      If Ln > 0 Then T := 'RUSTLIB(' + IStr(Ln) + ',' + IStr(Cl) + '): ' + T + ': ' + Tx
      Else T := 'RUSTLIB: ' + T + ': ' + Tx;
      LastDiag := MsgCount;
      MsgAdd(T, Kind, -1, -1, 0);
      Exit;
    End;
    { chemin relatif (RUSTC sans /FULLPATHS) : relatif au repertoire de RUSTC }
    If (Fi <> '') And (Pos(':', Fi) = 0) And (Fi[1] <> '\') Then Fi := DiagDir + Fi;
    If Fi <> '' Then
    Begin
      Fi := FullPath(Fi);
      F := AddMsgFile(Fi);
    End;
    If Fi = '' Then T := 'RUSTC: ' + T + ': ' + Tx
    Else If Ln > 0 Then T := NameOf(Fi) + '(' + IStr(Ln) + ',' + IStr(Cl) + '): ' + T + ': ' + Tx
    Else T := NameOf(Fi) + ': ' + T + ': ' + Tx;
    If Ln <= 0 Then Ln := -1;
    LastDiag := MsgCount;
    MsgAdd(T, Kind, F, Ln, Cl);
  End
  Else If Trim(S) <> '' Then
  Begin
    LastDiag := -1;
    MsgAdd(TrimR(S), Kind, -1, -1, 0);
  End;
End;

{ un panic lu sur l'ecran du programme : dans la fenetre Messages, avec
  sa position et son message }
Procedure AddPanic(Fi : String; Ln, Cl : LongInt; Tx : String);
Var F : LongInt;
Begin
  F := -1;
  If (Fi <> '') And (Pos(':', Fi) = 0) And (Fi[1] <> '\') Then Fi := DiagDir + Fi;
  If Fi <> '' Then F := AddMsgFile(FullPath(Fi));
  If Ln <= 0 Then Ln := -1;
  LastDiag := MsgCount;
  MsgAdd(NameOf(Fi) + '(' + IStr(Ln) + ',' + IStr(Cl) + Acc('): panic : le programme a paniqu^e'), MK_PANIC, F, Ln, Cl);
  If Tx <> '' Then MsgAdd('    ' + Tx, MK_HELP, F, Ln, Cl);
End;

Procedure ShowMessages;
Var W : LongInt;
Begin
  If TestMode Then Exit;
  If MsgWin < 0 Then
  Begin
    W := NewWin(WK_MSG);
    If W < 0 Then Exit;
    MsgWin := W;
    Wins[W].X := 0; Wins[W].W := CW;
    Wins[W].H := MaxI(100, (AreaH * 2) Div 5);
    Wins[W].Y := MaxI(0, AreaH - Wins[W].H);
    UpdateWinMenu;
  End;
  Wins[MsgWin].TopL := 0;
  Activate(MsgWin);
End;

{ faire voir la ligne selectionnee de la fenetre Messages }
Procedure MsgScroll;
Begin
  If (MsgWin >= 0) And (MsgSel >= 0) Then
  Begin
    If MsgSel < Wins[MsgWin].TopL Then Wins[MsgWin].TopL := MsgSel;
    If MsgSel >= Wins[MsgWin].TopL + Rows(MsgWin) Then Wins[MsgWin].TopL := MsgSel - Rows(MsgWin) + 1;
  End;
End;

{ aller au fichier, a la ligne et a la colonne du message I }
Procedure MsgGo(I : LongInt);
Var W : LongInt; N : String;
Begin
  If (I < 0) Or (I >= MsgCount) Then Exit;
  StatusMsg := MsgText[I];
  If (MsgFile[I] < 0) Or (MsgLine[I] < 1) Then
  Begin
    RedrawStatus;
    Exit;
  End;
  N := MsgFiles[MsgFile[I]];
  W := FindDoc(N);
  If W < 0 Then W := OpenDoc(N, False);
  If W < 0 Then Exit;
  { la fenetre du source s'arrete au-dessus de la fenetre Messages, qui
    reste visible (erreur suivante : F8 ou double-clic) }
  If (MsgWin >= 0) And Wins[MsgWin].Used And Not Wins[W].Max And Not Wins[MsgWin].Max Then
    If (Wins[W].Y < Wins[MsgWin].Y + Wins[MsgWin].H) And (Wins[W].Y + Wins[W].H > Wins[MsgWin].Y) And
       (Wins[MsgWin].Y >= 120) Then
    Begin
      { trop bas (mosaique) : la fenetre remonte pour garder au moins 150
        points de haut au-dessus des messages }
      If Wins[MsgWin].Y - Wins[W].Y < 150 Then Wins[W].Y := MaxI(0, Wins[MsgWin].Y - 150);
      Wins[W].H := Wins[MsgWin].Y - Wins[W].Y;
    End;
  Activate(W);
  GotoLineCol(W, MsgLine[I], MsgCol[I]);
  StatusMsg := MsgText[I];
End;

{ F8 / Maj+F8 : diagnostic suivant ou precedent qui a une position }
Procedure NextDiag(Dir : LongInt);
Var K, I : LongInt;
Begin
  If MsgCount = 0 Then
  Begin
    StatusMsg := Acc('Aucun message : compilez d''abord (F9)');
    RedrawStatus;
    Exit;
  End;
  I := MsgSel;
  For K := 1 To MsgCount Do
  Begin
    I := I + Dir;
    If I >= MsgCount Then I := 0;
    If I < 0 Then I := MsgCount - 1;
    If (MsgLine[I] >= 1) And ((MsgKind[I] = MK_ERR) Or (MsgKind[I] = MK_WARN) Or (MsgKind[I] = MK_PANIC)) Then
    Begin
      MsgSel := I;
      MsgScroll;
      MsgGo(I);
      Exit;
    End;
  End;
  StatusMsg := Acc('Aucune erreur ni aucun avertissement ^a atteindre');
  RedrawStatus;
End;

{ ==================================================================== }
{ Reglages (RUSTDEV.INI) et fichiers recents                             }
{ ==================================================================== }

Var
  WinPosX, WinPosY, WinPosW, WinPosH : LongInt;   { position enregistree de la fenetre }
  RustcFixed : String;                             { chemin de RUSTC choisi dans les Options }
  OptNoWarn, OptNoChecks : Boolean;                { /NOWARN, /NOCHECKS }
  OptStack : LongInt;                              { /STACK:octets (0 : valeur de RUSTC) }
  OptEd : String;                                  { --edition (2015, 2018, 2021) }
  OptOverflow : Boolean;                           { -C overflow-checks=on|off }
  OptOpt : Boolean;                                { -O (optimiser ; target\release) }

Procedure BuildRecentMenu; Forward;

Procedure AddRecent(N : String);
Var K, J : LongInt;
Begin
  If N = '' Then Exit;
  J := MAXREC;
  For K := 1 To MAXREC Do
    If Recent[K] = N Then J := K;
  For K := J DownTo 2 Do Recent[K] := Recent[K - 1];
  Recent[1] := N;
  BuildRecentMenu;
End;

Function BoolStr(B : Boolean) : String;
Begin
  If B Then BoolStr := '1' Else BoolStr := '0';
End;

Procedure IniSave;
Var F : Text; K : LongInt; Swp : Array[0..8] Of LongInt;
Begin
  If (TestMode And Not IniTest) Or (IniPath = '') Then Exit;
  If (Frame <> 0) And (WinQueryWindowPos(Frame, LongInt(@Swp)) <> 0) Then
    If (Swp[0] And $400) = 0 Then
    Begin
      { pas pendant la reduction en icone }
      WinPosX := Swp[4]; WinPosY := Swp[3]; WinPosW := Swp[2]; WinPosH := Swp[1];
    End;
  Assign(F, IniPath);
  {$I-} Rewrite(F); {$I+}
  If IOResult <> 0 Then
  Begin
    { repertoire du programme en lecture seule : repertoire de travail du
      lancement (pas le dossier de l'explorateur) }
    If IniDir0 <> '' Then IniPath := IniDir0 + 'RUSTDEV.INI' Else IniPath := WorkDir + 'RUSTDEV.INI';
    Assign(F, IniPath);
    {$I-} Rewrite(F); {$I+}
    If IOResult <> 0 Then Exit;
  End;
  WriteLn(F, '; Rust Developer - reglages');
  WriteLn(F, 'Cible=', TargetOpt(Target));
  WriteLn(F, 'Inclure=', OptInc);
  WriteLn(F, 'LimiteErreurs=', OptErrLim);
  WriteLn(F, 'Sortie=', OptOut);
  WriteLn(F, 'Autres=', OptExtra);
  WriteLn(F, 'Pause=', BoolStr(OptPause));
  WriteLn(F, 'Parametres=', RunParams);
  WriteLn(F, 'Rustc=', RustcFixed);
  WriteLn(F, 'Edition=', OptEd);
  WriteLn(F, 'Debordement=', BoolStr(OptOverflow));
  WriteLn(F, 'Optimiser=', BoolStr(OptOpt));
  WriteLn(F, 'Symboles=', OptDefs);
  WriteLn(F, 'SansAvertissements=', BoolStr(OptNoWarn));
  WriteLn(F, 'SansControles=', BoolStr(OptNoChecks));
  WriteLn(F, 'Pile=', OptStack);
  WriteLn(F, 'Outils=', BoolStr(ShowTool));
  WriteLn(F, 'Etat=', BoolStr(ShowStatus));
  WriteLn(F, 'Numeros=', BoolStr(ShowLines));
  WriteLn(F, 'Fenetre=', WinPosX, ',', WinPosY, ',', WinPosW, ',', WinPosH);
  WriteLn(F, 'Dossier=', DlgDir);
  For K := 1 To MAXREC Do
    If Recent[K] <> '' Then WriteLn(F, 'Recent', K, '=', Recent[K]);
  { demande 378 : dossiers recents de l'explorateur, projets a telecharger }
  For K := 1 To MAXPREC Do
    If PRecent[K] <> '' Then WriteLn(F, 'DossierRecent', K, '=', PRecent[K]);
  If GpSeen Then
  Begin
    WriteLn(F, 'GitProjets=', GpN);
    For K := 1 To GpN Do
    Begin
      WriteLn(F, 'Git', K, 'Nom=', GpName[K]);
      WriteLn(F, 'Git', K, 'Adresse=', GpUrl[K]);
      WriteLn(F, 'Git', K, 'Dossier=', GpDir[K]);
    End;
  End;
  Close(F);
End;

{ GitnNom=, GitnAdresse=, GitnDossier= (n de 1 a MAXGP) ; Faux : autre clef }
Function GpIniKey(Key, V : String) : Boolean;
Var K, N : LongInt; T : String;
Begin
  GpIniKey := False;
  If (Copy(Key, 1, 3) <> 'GIT') Or (Length(Key) < 5) Then Exit;
  K := 4; N := 0;
  While (K <= Length(Key)) And (Key[K] >= '0') And (Key[K] <= '9') And (N <= MAXGP) Do
  Begin
    N := N * 10 + Ord(Key[K]) - 48;
    Inc(K);
  End;
  If (K = 4) Or (N < 1) Or (N > MAXGP) Then Exit;
  T := Copy(Key, K, 255);
  If T = 'NOM' Then GpName[N] := Copy(V, 1, 60)
  Else If T = 'ADRESSE' Then GpUrl[N] := V
  Else If T = 'DOSSIER' Then GpDir[N] := V
  Else Exit;
  GpIniKey := True;
End;

{ lire les reglages du fichier IniPath }
Procedure IniRead;
Var F : Text; S, Key, V : String; P, N, E, K : LongInt; A : Array[0..3] Of LongInt;
Begin
  For K := 1 To MAXGP Do
  Begin
    GpName[K] := ''; GpUrl[K] := ''; GpDir[K] := '';
  End;
  GpN := 0; GpSeen := False;
  Assign(F, IniPath);
  {$I-} Reset(F); {$I+}
  If IOResult <> 0 Then Exit;
  While Not EOF(F) Do
  Begin
    ReadLn(F, S);
    P := Pos('=', S);
    If (P = 0) Or (S[1] = ';') Then Continue;
    Key := UpStr(Trim(Copy(S, 1, P - 1)));
    V := Trim(Copy(S, P + 1, 255));
    Val(V, N, E);
    If E <> 0 Then N := 0;
    If Key = 'CIBLE' Then
    Begin
      V := UpStr(V);
      If (V = 'WIN') Or (V = 'WIN32') Then Target := TG_WIN Else If V = 'DOS' Then Target := TG_DOS Else Target := TG_OS2;
    End
    Else If Key = 'INCLURE' Then OptInc := V
    Else If Key = 'LIMITEERREURS' Then
    Begin
      If (N >= 1) And (N <= 1000) Then OptErrLim := N;
    End
    Else If Key = 'SORTIE' Then OptOut := V
    Else If Key = 'AUTRES' Then OptExtra := V
    Else If Key = 'PAUSE' Then OptPause := N <> 0
    Else If Key = 'PARAMETRES' Then RunParams := V
    Else If Key = 'RUSTC' Then RustcFixed := V
    Else If Key = 'EDITION' Then
    Begin
      If (V = '2015') Or (V = '2018') Or (V = '2021') Or (V = '2024') Then OptEd := V;
    End
    Else If Key = 'DEBORDEMENT' Then OptOverflow := N <> 0
    Else If Key = 'OPTIMISER' Then OptOpt := N <> 0
    Else If Key = 'SYMBOLES' Then OptDefs := V
    Else If Key = 'SANSAVERTISSEMENTS' Then OptNoWarn := N <> 0
    Else If Key = 'SANSCONTROLES' Then OptNoChecks := N <> 0
    Else If Key = 'PILE' Then
    Begin
      If (N = 0) Or ((N >= 4096) And (N <= 16777216)) Then OptStack := N;
    End
    Else If Key = 'OUTILS' Then ShowTool := N <> 0
    Else If Key = 'ETAT' Then ShowStatus := N <> 0
    Else If Key = 'NUMEROS' Then ShowLines := N <> 0
    Else If Key = 'DOSSIER' Then DlgDir := V
    Else If Key = 'FENETRE' Then
    Begin
      For K := 0 To 3 Do
      Begin
        P := Pos(',', V);
        If P = 0 Then P := Length(V) + 1;
        Val(Trim(Copy(V, 1, P - 1)), A[K], E);
        If E <> 0 Then A[K] := -1;
        V := Copy(V, P + 1, 255);
      End;
      WinPosX := A[0]; WinPosY := A[1]; WinPosW := A[2]; WinPosH := A[3];
    End
    Else If (Copy(Key, 1, 6) = 'RECENT') And (Length(Key) = 7) Then
    Begin
      K := Ord(Key[7]) - 48;
      If (K >= 1) And (K <= MAXREC) Then Recent[K] := UpStr(V);
    End
    Else If (Copy(Key, 1, 13) = 'DOSSIERRECENT') And (Length(Key) = 14) Then
    Begin
      K := Ord(Key[14]) - 48;
      If (K >= 1) And (K <= MAXPREC) Then PRecent[K] := UpStr(V);
    End
    Else If Key = 'GITPROJETS' Then
    Begin
      GpSeen := True;
      If (N >= 0) And (N <= MAXGP) Then GpN := N Else GpN := MAXGP;
    End
    Else If GpIniKey(Key, V) Then ;
  End;
  Close(F);
End;

Procedure IniLoad;
Begin
  IniPath := ExeDir + 'RUSTDEV.INI';
  If Not FileExists(IniPath) And FileExists(WorkDir + 'RUSTDEV.INI') Then IniPath := WorkDir + 'RUSTDEV.INI';
  IniRead;
End;

{ ==================================================================== }
{ Projets : Cargo.toml (Cargo) et .RSP (Rust Developer)                 }
{ ==================================================================== }
{ Un projet Cargo est lu dans son Cargo.toml (TOML : sections [package],
  [[bin]], [lib], [dependencies] ; cles name, version, edition, path) :
    [package]
    name = "formes"
    version = "0.1.0"
    edition = "2021"
    [[bin]]
    name = "outil"
    path = "src/outil.rs"
    [dependencies]
    rand = "0.8"
  Sans [[bin]], src\main.rs est le programme du paquet (nomme comme lui)
  et chaque src\bin\X.rs un programme X (comme le fait cargo). [lib]
  (ou src\lib.rs) est ouvert avec les sources. Les dependances sont
  montrees comme non prises en charge : RUSTC n'a que ses bibliotheques
  integrees. L'EDI n'ecrit jamais dans un Cargo.toml existant.

  Le projet propre de Rust Developer est un fichier texte .RSP :
    ; Rust Developer - projet
    Nom=formes
    Cible=OS2
    Edition=2021
    Racine=MAIN.RS
    Sortie=FORMES.EXE
    Inclure=
    Definir=debug;avec_log
    Fichier=MAIN.RS
    Fichier=GEOM.RS
  Les chemins sont relatifs au repertoire du projet ; Racine= est le
  fichier passe a RUSTC (les "mod nom;" y sont lus par RUSTC) ; Definir=
  donne les cfg (/D:) et Inclure= les repertoires (/I:) ; sans Racine=,
  le premier fichier ; sans Sortie=, le nom de la racine.

  Dans les deux cas, les fichiers des modules ("mod nom;" -> nom.rs ou
  nom\mod.rs) sont trouves en lisant les sources et ajoutes a la liste
  des fichiers du projet. }

Function IsDir(P : String) : Boolean;
Var SR : SearchRec;
Begin
  IsDir := False;
  If P = '' Then Exit;
  If (P[Length(P)] = '\') Or (P[Length(P)] = ':') Then
  Begin
    IsDir := True;
    Exit;
  End;
  FindFirst(P, Directory, SR);
  IsDir := (DosError = 0) And ((SR.Attr And Directory) <> 0);
End;

{ source Rust ? }
Function IsRustSrc(N : String) : Boolean;
Begin
  IsRustSrc := ExtOf(N) = '.RS';
End;

{ fichier de projet : .RSP ou Cargo.toml }
Function IsCargoToml(N : String) : Boolean;
Begin
  IsCargoToml := UpStr(NameOf(N)) = 'CARGO.TOML';
End;

Function IsProjFile(N : String) : Boolean;
Begin
  IsProjFile := (ExtOf(N) = '.RSP') Or IsCargoToml(N);
End;

{ fichier qu'on edite (source, Cargo.toml, .RSP, texte) }
Function IsRustFile(N : String) : Boolean;
Begin
  IsRustFile := IsRustSrc(N) Or IsProjFile(N);
End;

{ ==================================================================== }
{ Explorateur de dossier (demande 378, comme C++ Developer)              }
{ ==================================================================== }
{ Fichier, Ouvrir un dossier : l'arbre du dossier (ExpDir) est dans la
  fenetre Explorateur (WK_TREE), rangee a gauche de la zone de travail.
  TrName / TrPath / TrLevel / TrDir / TrOpen : une ligne par element,
  dans l'ordre affiche (ligne 0 : le dossier lui-meme) ; OpenDirs : les
  dossiers deplies (gardes quand l'arbre est relu). }

Procedure GoDir(D : String); Forward;
Function NoSlash(T : String) : String; Forward;

Function DirIsOpen(P : String) : Boolean;
Var K : LongInt;
Begin
  DirIsOpen := False;
  P := UpStr(P);
  For K := 0 To OpenN - 1 Do
    If UpStr(OpenDirs[K]) = P Then
    Begin
      DirIsOpen := True;
      Exit;
    End;
End;

Procedure SetDirOpen(P : String; On : Boolean);
Var K : LongInt;
Begin
  For K := 0 To OpenN - 1 Do
    If UpStr(OpenDirs[K]) = UpStr(P) Then
    Begin
      If Not On Then
      Begin
        OpenDirs[K] := OpenDirs[OpenN - 1];
        Dec(OpenN);
      End;
      Exit;
    End;
  If On And (OpenN < MAXOPEN) Then
  Begin
    OpenDirs[OpenN] := P;
    Inc(OpenN);
  End;
End;

{ contenu du dossier D (avec \ final) au niveau Lv : dossiers d'abord,
  puis fichiers, par ordre alphabetique (sans .git ; les noms de plus de
  80 caracteres sont laisses de cote) }
Procedure TreeScan(D : String; Lv : LongInt);
Var SR : SearchRec; Nm : Array[0..149] Of String[80]; Dr : Array[0..149] Of Boolean;
  N, K, J : LongInt; T : String[80]; B : Boolean;
Begin
  If Lv > 8 Then Exit;
  N := 0;
  FindFirst(D + '*.*', AnyFile, SR);
  While (DosError = 0) And (N < 150) Do
  Begin
    If (SR.Name <> '.') And (SR.Name <> '..') And ((SR.Attr And VolumeID) = 0) And (Length(SR.Name) <= 80) Then
      If Not (((SR.Attr And Directory) <> 0) And (UpStr(SR.Name) = '.GIT')) Then
      Begin
        Nm[N] := SR.Name;
        Dr[N] := (SR.Attr And Directory) <> 0;
        Inc(N);
      End;
    FindNext(SR);
  End;
  { tri : dossiers d'abord, puis nom sans tenir compte de la casse }
  For K := 1 To N - 1 Do
  Begin
    T := Nm[K]; B := Dr[K];
    J := K - 1;
    While (J >= 0) And ((Ord(B) > Ord(Dr[J])) Or ((B = Dr[J]) And (UpStr(Nm[J]) > UpStr(T)))) Do
    Begin
      Nm[J + 1] := Nm[J]; Dr[J + 1] := Dr[J];
      Dec(J);
    End;
    Nm[J + 1] := T; Dr[J + 1] := B;
  End;
  For K := 0 To N - 1 Do
  Begin
    If TrN >= MAXTR Then Exit;
    TrName[TrN] := Copy(Nm[K], 1, 60);
    TrPath[TrN] := D + Nm[K];
    TrLevel[TrN] := Lv;
    TrDir[TrN] := Dr[K];
    TrOpen[TrN] := Dr[K] And DirIsOpen(D + Nm[K]);
    Inc(TrN);
    If TrOpen[TrN - 1] Then TreeScan(D + Nm[K] + '\', Lv + 1);
  End;
End;

{ nom du dossier D tel qu'il est ecrit sur le disque (FullPath met les
  chemins en majuscules ; HPFS garde la casse : corail-Brown) }
Function RealName(D : String) : String;
Var SR : SearchRec;
Begin
  D := NoSlash(D);
  RealName := NameOf(D);
  If Length(D) <= 3 Then
  Begin
    RealName := D;
    Exit;
  End;
  FindFirst(D, Directory, SR);
  If (DosError = 0) And (SR.Name <> '') Then RealName := SR.Name;
End;

{ relire l'arbre (la ligne choisie reste sur le meme element) }
Procedure TreeBuild;
Var Sel : String; K : LongInt;
Begin
  Sel := '';
  If (TrSel >= 0) And (TrSel < TrN) Then Sel := UpStr(TrPath[TrSel]);
  TrN := 0;
  If ExpDir = '' Then Exit;
  TrName[0] := Copy(RealName(ExpDir), 1, 60);
  TrPath[0] := NoSlash(ExpDir);
  TrLevel[0] := 0; TrDir[0] := True; TrOpen[0] := True;
  TrN := 1;
  TreeScan(ExpDir, 1);
  TrSel := 0;
  If Sel <> '' Then
    For K := 0 To TrN - 1 Do
      If UpStr(TrPath[K]) = Sel Then TrSel := K;
End;

{ faire voir la ligne choisie de l'explorateur }
Procedure TreeScroll;
Begin
  If (TreeWin < 0) Or Not Wins[TreeWin].Used Then Exit;
  If TrSel < Wins[TreeWin].TopL Then Wins[TreeWin].TopL := TrSel;
  If TrSel >= Wins[TreeWin].TopL + Rows(TreeWin) Then Wins[TreeWin].TopL := TrSel - Rows(TreeWin) + 1;
  If Wins[TreeWin].TopL < 0 Then Wins[TreeWin].TopL := 0;
End;

{ ranger l'explorateur a gauche ; les fenetres qui le chevauchent passent
  a sa droite (Messages : toute la largeur qui reste) }
Procedure DockTree;
Var K, L : LongInt;
Begin
  If (TreeWin < 0) Or Not Wins[TreeWin].Used Then Exit;
  Wins[TreeWin].Max := False;
  Wins[TreeWin].X := 0; Wins[TreeWin].Y := 0;
  Wins[TreeWin].W := TreeWidth; Wins[TreeWin].H := AreaH;
  L := EdLeft;
  If L = 0 Then Exit;
  For K := 0 To MAXWIN - 1 Do
    If Wins[K].Used And (K <> TreeWin) And Not Wins[K].Max And (Wins[K].X < L) Then
    Begin
      If K = MsgWin Then
      Begin
        Wins[K].X := L; Wins[K].W := CW - L;
      End
      Else
      Begin
        { decalee de la largeur de l'explorateur : la cascade (PlaceNew)
          reste alignee }
        Wins[K].X := Wins[K].X + L;
        Wins[K].W := MaxI(160, Wins[K].W - L);
        If Wins[K].X + Wins[K].W > CW Then Wins[K].W := MaxI(160, CW - Wins[K].X);
      End;
    End;
End;

Procedure BuildPRecentMenu; Forward;
Procedure MenuStates; Forward;

{ Fichier, Dossiers recents : le dossier D (avec \ final) en tete }
Procedure AddPRecent(D : String);
Var K, J : LongInt;
Begin
  If D = '' Then Exit;
  J := MAXPREC;
  For K := 1 To MAXPREC Do
    If UpStr(PRecent[K]) = UpStr(D) Then J := K;
  For K := J DownTo 2 Do PRecent[K] := PRecent[K - 1];
  PRecent[1] := D;
  BuildPRecentMenu;
End;

{ ouvrir le dossier D dans l'explorateur ; il devient le repertoire de
  travail (repertoire courant et celui des boites Ouvrir) }
Function ExpOpen(D : String) : Boolean;
Var K, N : LongInt; Fresh : Boolean;
Begin
  ExpOpen := False;
  D := Trim(D);
  If D = '' Then Exit;
  D := FullPath(D);
  If D[Length(D)] <> '\' Then D := D + '\';
  If (Length(D) > 3) And Not IsDir(Copy(D, 1, Length(D) - 1)) Then
  Begin
    ShowMsg(Acc('Dossier introuvable : ') + D, PRODUCT, MB_OK Or MB_ERROR);
    Exit;
  End;
  If UpStr(D) <> UpStr(ExpDir) Then OpenN := 0;
  ExpDir := D;
  DlgDir := D;
  GoDir(D);
  TrSel := 0;
  TreeBuild;
  ExpOpen := True;
  If TestMode Then Exit;
  Fresh := (TreeWin < 0) Or Not Wins[TreeWin].Used;
  If Fresh Then
  Begin
    TreeWin := NewWin(WK_TREE);
    If TreeWin < 0 Then Exit;
  End;
  Wins[TreeWin].TopL := 0; Wins[TreeWin].LeftC := 0;
  DockTree;
  Activate(TreeWin);
  UpdateWinMenu;
  AddPRecent(D);
  N := 0;
  For K := 0 To TrN - 1 Do
    If Not TrDir[K] And IsRustFile(TrPath[K]) Then Inc(N);
  StatusMsg := TrName[0] + ' : ' + IStr(N) + ' source(s) Rust';
  { Fichier, Fermer le dossier devient permis }
  MenuStates;
  Redraw;
End;

{ Fichier, Fermer le dossier (explorateur) }
Procedure ExpClose;
Begin
  If (TreeWin >= 0) And Wins[TreeWin].Used Then CloseWinNow(TreeWin)
  Else
  Begin
    ExpDir := '';
    TrN := 0; TrSel := 0; OpenN := 0;
  End;
  GoDir(WorkDir);
  StatusMsg := Acc('Dossier ferm^e.');
  If Not TestMode Then MenuStates;
  Redraw;
End;

Procedure OpenAny(N : String); Forward;

{ ouvrir l'element I de l'explorateur : fichier -> editeur (Cargo.toml
  ou .RSP : le projet), dossier -> le deplier ou le replier }
Procedure TreeOpenItem(I : LongInt);
Begin
  If (I < 0) Or (I >= TrN) Then Exit;
  TrSel := I;
  If TrDir[I] Then
  Begin
    If I = 0 Then Exit;
    SetDirOpen(TrPath[I], Not TrOpen[I]);
    TreeBuild;
    TreeScroll;
    Redraw;
  End
  Else OpenAny(TrPath[I]);
End;

{ touches de la fenetre Explorateur }
Function KeyTreeWin(Fl, Vk : LongInt) : Boolean;
Var K : LongInt;
Begin
  KeyTreeWin := True;
  If (Fl And KC_VIRTUALKEY) = 0 Then
  Begin
    KeyTreeWin := False;
    Exit;
  End;
  Case Vk Of
    VK_UP : If TrSel > 0 Then Dec(TrSel);
    VK_DOWN : If TrSel < TrN - 1 Then Inc(TrSel);
    VK_HOME : TrSel := 0;
    VK_END : TrSel := MaxI(0, TrN - 1);
    VK_PAGEUP : TrSel := MaxI(0, TrSel - Rows(TreeWin) + 1);
    VK_PAGEDOWN : TrSel := MaxI(0, MinI(TrN - 1, TrSel + Rows(TreeWin) - 1));
    VK_ENTER, VK_NEWLINE :
      Begin
        TreeOpenItem(TrSel);
        Exit;
      End;
    VK_RIGHT :
      If (TrSel > 0) And (TrSel < TrN) And TrDir[TrSel] And Not TrOpen[TrSel] Then
      Begin
        TreeOpenItem(TrSel);
        Exit;
      End;
    VK_LEFT :
      If (TrSel > 0) And (TrSel < TrN) Then
      Begin
        If TrDir[TrSel] And TrOpen[TrSel] Then
        Begin
          TreeOpenItem(TrSel);
          Exit;
        End;
        { sinon : le dossier parent }
        K := TrSel - 1;
        While (K > 0) And (TrLevel[K] >= TrLevel[TrSel]) Do Dec(K);
        TrSel := K;
      End;
  Else
    Begin
      KeyTreeWin := False;
      Exit;
    End;
  End;
  If (TrSel >= 0) And (TrSel < TrN) Then StatusMsg := TrPath[TrSel];
  TreeScroll;
  Redraw;
End;

Function ProjHas(N : String) : Boolean;
Var K : LongInt;
Begin
  ProjHas := False;
  For K := 1 To ProjN Do
    If ProjF[K] = N Then ProjHas := True;
End;

Procedure ProjAddF(N : String);
Begin
  If (N = '') Or ProjHas(N) Or (ProjN >= MAXPF) Then Exit;
  Inc(ProjN);
  ProjF[ProjN] := N;
End;

Procedure ProjClear;
Begin
  ProjKind := PK_NONE;
  ProjName := ''; ProjN := 0; ProjOut := ''; ProjInc := ''; ProjDefs := ''; ProjEd := '';
  ProjPkg := ''; ProjVer := ''; ProjBinN := 0; ProjSel := 1; ProjLib := ''; ProjDeps := '';
End;

{ document ouvert ou fichier existant ? }
Function FindDocOrFile(N : String) : Boolean;
Begin
  FindDocOrFile := (N <> '') And ((FindDoc(N) >= 0) Or FileExists(N));
End;

{ "pub", "pub(crate)", "pub(in a::b)" en tete du code T : retires }
Function StripVis(T : String) : String;
Var K, D : LongInt;
Begin
  T := Trim(T);
  If StartsWord(T, 'pub') Then
  Begin
    T := Trim(Copy(T, 4, 255));
    If (T <> '') And (T[1] = '(') Then
    Begin
      K := 1; D := 0;
      While K <= Length(T) Do
      Begin
        If T[K] = '(' Then Inc(D)
        Else If T[K] = ')' Then
        Begin
          Dec(D);
          If D = 0 Then Break;
        End;
        Inc(K);
      End;
      T := Trim(Copy(T, K + 1, 255));
    End;
  End;
  StripVis := T;
End;

{ nom du module de la declaration "mod nom;" (ou "pub mod nom;") du code
  T ; '' si T n'en est pas une ("mod nom" suivi d'un bloc est un module en ligne) }
Function ModDecl(T : String) : String;
Var K, J : LongInt;
Begin
  ModDecl := '';
  T := StripVis(T);
  If Not StartsWord(T, 'mod') Then Exit;
  T := Trim(Copy(T, 4, 255));
  K := 1;
  While (K <= Length(T)) And IsIdCh(T[K]) Do Inc(K);
  If K = 1 Then Exit;
  J := K;
  While (J <= Length(T)) And (T[J] = ' ') Do Inc(J);
  If (J <= Length(T)) And (T[J] = ';') Then ModDecl := Copy(T, 1, K - 1);
End;

{ fichier du module Nm declare dans le fichier F : a cote de F, NOM.RS
  puis NOM\MOD.RS (racine de la crate, mod.rs) ; puis, pour un module
  qui n'est pas un mod.rs (Rust 2018), STEM\NOM.RS et STEM\NOM\MOD.RS ;
  Found : document ouvert ou fichier existant ; sinon le premier nom }
Function ModPath(F, Nm : String; Var Found : Boolean) : String;
Var D, Stem, P : String; K : LongInt;
Begin
  Found := False;
  D := DirOf(F);
  Stem := NameOf(ChangeExt(F, ''));
  Nm := UpStr(Nm);
  For K := 1 To 4 Do
  Begin
    Case K Of
      1 : P := D + Nm + '.RS';
      2 : P := D + Nm + '\MOD.RS';
      3 : P := D + UpStr(Stem) + '\' + Nm + '.RS';
    Else
      P := D + UpStr(Stem) + '\' + Nm + '\MOD.RS';
    End;
    If FindDocOrFile(FullPath(P)) Then
    Begin
      Found := True;
      ModPath := FullPath(P);
      Exit;
    End;
  End;
  ModPath := FullPath(D + Nm + '.RS');
End;

{ modules declares ("mod nom;") dans le fichier N (document ouvert, sinon
  lu sur le disque) : noms dans ModNames }
Var
  ModNames : Array[1..32] Of String[40];
  ModN : LongInt;

Procedure ModsOf(N : String);
Var W, K, St : LongInt; S, M : String;
Begin
  ModN := 0;
  W := FindDoc(N);
  If W >= 0 Then
  Begin
    For K := 0 To Wins[W].NLines - 1 Do
    Begin
      M := ModDecl(CodeOf(W, K));
      If (M <> '') And (ModN < 32) Then
      Begin
        Inc(ModN);
        ModNames[ModN] := M;
      End;
    End;
    Exit;
  End;
  If Not ROpen(N) Then Exit;
  St := ST_NORMAL;
  K := 0;
  While (K < 20000) And RLine(S) Do
  Begin
    S := ExpandTabs(S);
    M := ModDecl(CodeOfSt(S, St));
    If (M <> '') And (ModN < 32) Then
    Begin
      Inc(ModN);
      ModNames[ModN] := M;
    End;
    St := LexLine(S, St, False);
    Inc(K);
  End;
  RClose;
End;

{ ajouter aux fichiers du projet les modules des fichiers deja listes
  (en largeur : un module peut declarer des sous-modules) }
Procedure ProjAddModules;
Var I, K : LongInt; P : String; Fd : Boolean;
Begin
  I := 1;
  While (I <= ProjN) And (I <= MAXPF) Do
  Begin
    If IsRustSrc(ProjF[I]) Then
    Begin
      ModsOf(ProjF[I]);
      For K := 1 To ModN Do
      Begin
        P := ModPath(ProjF[I], ModNames[K], Fd);
        If Fd Then ProjAddF(P);
      End;
    End;
    Inc(I);
  End;
End;

{ fichier racine et nom du programme choisi }
Function ProjRoot : String;
Begin
  If (ProjBinN > 0) And (ProjSel >= 1) And (ProjSel <= ProjBinN) Then ProjRoot := ProjBinRoot[ProjSel]
  Else If ProjN > 0 Then ProjRoot := ProjF[1]
  Else ProjRoot := '';
End;

Function ProjBin : String;
Begin
  If (ProjBinN > 0) And (ProjSel >= 1) And (ProjSel <= ProjBinN) Then ProjBin := ProjBinName[ProjSel]
  Else ProjBin := ProjPkg;
End;

Procedure ProjAddBin(Nm, Root : String);
Var K : LongInt;
Begin
  If (Root = '') Or (ProjBinN >= MAXBIN) Then Exit;
  For K := 1 To ProjBinN Do
    If ProjBinRoot[K] = Root Then Exit;
  Inc(ProjBinN);
  ProjBinName[ProjBinN] := Nm;
  ProjBinRoot[ProjBinN] := Root;
End;

{ nom d'executable en 8.3 tire d'un nom de programme Cargo ("mon-outil"
  -> MON_OUTI) }
Function ExeName8(Nm : String) : String;
Var K : LongInt; R : String;
Begin
  R := '';
  For K := 1 To Length(Nm) Do
    If Length(R) < 8 Then
    Begin
      If IsIdCh(Nm[K]) Then R := R + UpCase(Nm[K])
      Else If Nm[K] = '-' Then R := R + '_';
    End;
  If R = '' Then R := 'PROGRAM';
  ExeName8 := R;
End;

{ --- .RSP --- }
Function ProjSave : Boolean;
Var F : Text; K : LongInt; D : String;
Begin
  ProjSave := False;
  If ProjName = '' Then Exit;
  If ProjKind = PK_CARGO Then
  Begin
    { Cargo.toml n'est jamais reecrit (dependances, commentaires...) }
    ProjSave := True;
    Exit;
  End;
  D := DirOf(ProjName);
  Assign(F, ProjName);
  {$I-} Rewrite(F); {$I+}
  If IOResult <> 0 Then
  Begin
    ShowMsg(Acc('Impossible d''^ecrire le projet ') + ProjName + '.', 'Projet', MB_OK Or MB_ERROR);
    Exit;
  End;
  WriteLn(F, '; Rust Developer - projet');
  WriteLn(F, 'Nom=', ProjPkg);
  WriteLn(F, 'Cible=', TargetOpt(Target));
  WriteLn(F, 'Edition=', ProjEd);
  WriteLn(F, 'Racine=', RelTo(ProjRoot, D));
  WriteLn(F, 'Sortie=', ProjOut);
  WriteLn(F, 'Inclure=', ProjInc);
  WriteLn(F, 'Definir=', ProjDefs);
  For K := 1 To ProjN Do WriteLn(F, 'Fichier=', RelTo(ProjF[K], D));
  Close(F);
  ProjSave := IOResult = 0;
End;

Procedure SetTarget(T : LongInt); Forward;

Function RspLoad(N : String) : Boolean;
Var F : Text; S, Key, V, D, Root : String; P : LongInt;
Begin
  RspLoad := False;
  N := FullPath(N);
  Assign(F, N);
  {$I-} Reset(F); {$I+}
  If IOResult <> 0 Then
  Begin
    ShowMsg(Acc('Projet introuvable : ') + N, 'Projet', MB_OK Or MB_ERROR);
    Exit;
  End;
  ProjClear;
  ProjKind := PK_RSP;
  ProjName := N;
  D := DirOf(N);
  Root := '';
  While Not EOF(F) Do
  Begin
    ReadLn(F, S);
    P := Pos('=', S);
    If (P = 0) Or (S[1] = ';') Then Continue;
    Key := UpStr(Trim(Copy(S, 1, P - 1)));
    V := Trim(Copy(S, P + 1, 255));
    If Key = 'CIBLE' Then
    Begin
      V := UpStr(V);
      If (V = 'WIN') Or (V = 'WIN32') Then SetTarget(TG_WIN) Else If V = 'DOS' Then SetTarget(TG_DOS)
      Else SetTarget(TG_OS2);
    End
    Else If Key = 'NOM' Then ProjPkg := V
    Else If Key = 'EDITION' Then ProjEd := V
    Else If Key = 'SORTIE' Then ProjOut := V
    Else If Key = 'INCLURE' Then ProjInc := V
    Else If Key = 'DEFINIR' Then ProjDefs := V
    Else If (Key = 'RACINE') And (V <> '') Then
    Begin
      If (Pos(':', V) = 0) And (V[1] <> '\') Then V := D + V;
      Root := FullPath(V);
    End
    Else If (Key = 'FICHIER') And (V <> '') Then
    Begin
      If (Pos(':', V) = 0) And (V[1] <> '\') Then V := D + V;
      ProjAddF(FullPath(V));
    End;
  End;
  Close(F);
  If (Root = '') And (ProjN > 0) Then Root := ProjF[1];
  If ProjPkg = '' Then ProjPkg := LowStr(NameOf(ChangeExt(N, '')));
  If Root <> '' Then
  Begin
    ProjAddBin(ProjPkg, Root);
    If Not ProjHas(Root) Then
    Begin
      { la racine en tete de la liste des fichiers }
      If ProjN < MAXPF Then
      Begin
        For P := ProjN DownTo 1 Do ProjF[P + 1] := ProjF[P];
        ProjF[1] := Root;
        Inc(ProjN);
      End;
    End;
  End;
  ProjAddModules;
  RspLoad := True;
End;

{ --- Cargo.toml --- }

{ valeur TOML : "texte" (echappements \" \\), 'texte', ou mot nu ; '' pour
  une table en ligne ou un tableau }
Function TomlVal(V : String) : String;
Var K : LongInt; R : String; Q : Char;
Begin
  V := Trim(V);
  TomlVal := '';
  If V = '' Then Exit;
  If (V[1] = '"') Or (V[1] = '''') Then
  Begin
    Q := V[1];
    R := '';
    K := 2;
    While (K <= Length(V)) And (V[K] <> Q) Do
    Begin
      If (Q = '"') And (V[K] = '\') And (K < Length(V)) Then Inc(K);
      R := R + V[K];
      Inc(K);
    End;
    TomlVal := R;
  End
  Else If (V[1] <> '{') And (V[1] <> '[') Then TomlVal := V;
End;

{ commentaire TOML (#) hors des chaines retire }
Function TomlStrip(S : String) : String;
Var K : LongInt; Q : Char;
Begin
  Q := ' ';
  For K := 1 To Length(S) Do
  Begin
    If (Q = ' ') And ((S[K] = '"') Or (S[K] = '''')) Then Q := S[K]
    Else If (Q <> ' ') And (S[K] = Q) Then Q := ' '
    Else If (Q = ' ') And (S[K] = '#') Then
    Begin
      TomlStrip := Trim(Copy(S, 1, K - 1));
      Exit;
    End;
  End;
  TomlStrip := Trim(S);
End;

{ chemin d'un Cargo.toml ("src/bin/x.rs") -> chemin complet }
Function CargoPath(D, P : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(P) Do
    If P[K] = '/' Then P[K] := '\';
  If (Pos(':', P) = 0) And ((P = '') Or (P[1] <> '\')) Then P := D + P;
  CargoPath := FullPath(P);
End;

Var CargoWarn : String;                { remarque sur le Cargo.toml lu (workspace...) }

Function CargoLoad(N : String) : Boolean;
Var F : Text; S, Sec, Key, V, D, BName, BPath, LPath : String; P, K : LongInt; SR : SearchRec;
  InBin : Boolean;

  Procedure EndBin;
  Begin
    If InBin And (BName <> '') Then
    Begin
      If BPath = '' Then
      Begin
        If (BName = ProjPkg) And FileExists(D + 'SRC\MAIN.RS') Then BPath := 'src/main.rs'
        Else BPath := 'src/bin/' + BName + '.rs';
      End;
      ProjAddBin(BName, CargoPath(D, BPath));
    End;
    InBin := False; BName := ''; BPath := '';
  End;

Begin
  CargoLoad := False;
  N := FullPath(N);
  If IsDir(N) Then N := FullPath(N + '\CARGO.TOML');
  Assign(F, N);
  {$I-} Reset(F); {$I+}
  If IOResult <> 0 Then
  Begin
    ShowMsg(Acc('Cargo.toml introuvable : ') + N, 'Projet Cargo', MB_OK Or MB_ERROR);
    Exit;
  End;
  ProjClear;
  ProjKind := PK_CARGO;
  ProjName := N;
  D := DirOf(N);
  Sec := ''; InBin := False; BName := ''; BPath := ''; LPath := '';
  CargoWarn := '';
  While Not EOF(F) Do
  Begin
    ReadLn(F, S);
    S := TomlStrip(S);
    If S = '' Then Continue;
    If S[1] = '[' Then
    Begin
      EndBin;
      Sec := LowStr(S);
      If Sec = '[[bin]]' Then InBin := True
      Else If Copy(Sec, 1, 14) = '[dependencies.' Then
      Begin
        V := Copy(S, 15, Length(S) - 15);
        If Length(ProjDeps) + Length(V) < 200 Then
        Begin
          If ProjDeps <> '' Then ProjDeps := ProjDeps + ', ';
          ProjDeps := ProjDeps + V;
        End;
      End
      Else If Sec = '[workspace]' Then CargoWarn := Acc('espace de travail Cargo ([workspace]) : seul ce paquet est lu');
      Continue;
    End;
    P := Pos('=', S);
    If P = 0 Then Continue;
    Key := LowStr(Trim(Copy(S, 1, P - 1)));
    If (Key <> '') And (Key[1] = '"') Then Key := TomlVal(Key);
    V := TomlVal(Copy(S, P + 1, 255));
    If Sec = '[package]' Then
    Begin
      If Key = 'name' Then ProjPkg := V
      Else If Key = 'version' Then ProjVer := V
      Else If Key = 'edition' Then ProjEd := V;
    End
    Else If Sec = '[[bin]]' Then
    Begin
      If Key = 'name' Then BName := V
      Else If Key = 'path' Then BPath := V;
    End
    Else If Sec = '[lib]' Then
    Begin
      If Key = 'path' Then LPath := V;
    End
    Else If (Sec = '[dependencies]') Or (Sec = '[dev-dependencies]') Or (Sec = '[build-dependencies]') Then
    Begin
      If (Sec = '[dependencies]') And (Length(ProjDeps) + Length(Key) < 200) Then
      Begin
        If ProjDeps <> '' Then ProjDeps := ProjDeps + ', ';
        ProjDeps := ProjDeps + Key;
      End;
    End;
  End;
  EndBin;
  Close(F);
  If ProjPkg = '' Then ProjPkg := LowStr(NameOf(Copy(D, 1, Length(D) - 1)));
  { programmes trouves comme le fait cargo : src\main.rs, src\bin\*.rs }
  If FileExists(D + 'SRC\MAIN.RS') Then ProjAddBin(ProjPkg, FullPath(D + 'SRC\MAIN.RS'));
  FindFirst(D + 'SRC\BIN\*.RS', AnyFile, SR);
  While DosError = 0 Do
  Begin
    If (SR.Attr And Directory) = 0 Then
      ProjAddBin(LowStr(NameOf(ChangeExt(SR.Name, ''))), FullPath(D + 'SRC\BIN\' + SR.Name));
    FindNext(SR);
  End;
  { bibliotheque }
  If LPath <> '' Then ProjLib := CargoPath(D, LPath)
  Else If FileExists(D + 'SRC\LIB.RS') Then ProjLib := FullPath(D + 'SRC\LIB.RS');
  { fichiers : les racines, la bibliotheque, puis leurs modules }
  For K := 1 To ProjBinN Do
    If FileExists(ProjBinRoot[K]) Then ProjAddF(ProjBinRoot[K]);
  If (ProjLib <> '') And FileExists(ProjLib) Then ProjAddF(ProjLib);
  ProjAddModules;
  { programme choisi : celui qui porte le nom du paquet }
  ProjSel := 1;
  For K := 1 To ProjBinN Do
    If ProjBinName[K] = ProjPkg Then
    Begin
      ProjSel := K;
      Break;
    End;
  CargoLoad := True;
End;

{ creer un projet Cargo dans le repertoire D (cree au besoin) : Cargo.toml
  et src\main.rs, comme "cargo new" ; Faux si impossible }
Function CargoCreate(D, Nm : String) : Boolean;
Var F : Text;
Begin
  CargoCreate := False;
  If D[Length(D)] <> '\' Then D := D + '\';
  {$I-} MkDir(Copy(D, 1, Length(D) - 1)); {$I+}
  If IOResult <> 0 Then ;
  {$I-} MkDir(D + 'SRC'); {$I+}
  If IOResult <> 0 Then ;
  If FileExists(D + 'CARGO.TOML') Then Exit;
  Assign(F, D + 'Cargo.toml');
  {$I-} Rewrite(F); {$I+}
  If IOResult <> 0 Then Exit;
  WriteLn(F, '[package]');
  WriteLn(F, 'name = "', Nm, '"');
  WriteLn(F, 'version = "0.1.0"');
  WriteLn(F, 'edition = "2021"');
  WriteLn(F);
  WriteLn(F, '[dependencies]');
  Close(F);
  If IOResult <> 0 Then Exit;
  If Not FileExists(D + 'SRC\MAIN.RS') Then
  Begin
    Assign(F, D + 'src\main.rs');
    {$I-} Rewrite(F); {$I+}
    If IOResult <> 0 Then Exit;
    WriteLn(F, 'fn main() {');
    WriteLn(F, '    println!("Hello, world!");');
    WriteLn(F, '}');
    Close(F);
    If IOResult <> 0 Then Exit;
  End;
  CargoCreate := True;
End;

{ ouvrir un projet (.RSP ou Cargo.toml) }
Function ProjLoad(N : String) : Boolean;
Begin
  If IsCargoToml(N) Or IsDir(N) Then ProjLoad := CargoLoad(N)
  Else ProjLoad := RspLoad(N);
End;

{ ==================================================================== }
{ Compilation (RUSTC.EXE en asynchrone) et execution                    }
{ ==================================================================== }
{ RUSTC compile une crate a partir de son fichier racine (celui qui
  contient fn main) : les "mod nom;" y sont lus par RUSTC lui-meme (nom.rs
  ou nom\mod.rs). L'EDI passe donc un seul fichier par appel ; "Compiler
  tout" enchaine les appels (chaque programme d'un projet Cargo, ou chaque
  racine ouverte sans projet) et n'efface la fenetre Messages qu'au
  premier. }

Var
  RunKind : LongInt;                   { travail de RUSTC en cours (RK_*) }
  CompPid, CompT0, CompKillT : LongInt;
  CompCancel, CompKilled, PendRun : Boolean;
  CompOutN : String;                   { sortie standard de RUSTC (RUSTDVOU.TXT) }
  CompOutF : File;
  CompFiles : Array[1..MAXPF] Of String;   { [1] : la racine ; puis les modules (enregistrement) }
  CompN : LongInt;
  CompDir : String;                    { repertoire courant de RUSTC (projet ou racine) }
  CompProj : Boolean;                  { compilation du projet (Edition=, Definir=, Sortie=...) }
  CompBin : String;                    { programme Cargo compile (nom de l'executable) }
  CompExe : String;
  CompNote : String;                   { remarque de l'EDI sur la compilation (racine choisie...) }
  { Compiler tout : file des racines }
  BatchRoot, BatchBin : Array[1..MAXPF] Of String;
  BatchN, BatchI, BatchKind, BatchErrs, BatchOk : LongInt;
  { derniere compilation }
  LastOk, LastDone : Boolean;
  LastKind, LastCode, LastErrs, LastWarns, LastTime, LastSeq, LastTarget, LastLines, LastSize : LongInt;
  LastExe, LastSig, LastCmd, LastBilan : String;
  CompSig : String;

{ --- ligne de commande de RUSTC : ArgBuf = "programme#0arguments#0#0" ;
  les arguments peuvent depasser 255 caracteres --- }
Procedure ArgBegin(Prog : String);
Begin
  PutZ(LongInt(@ArgBuf), Prog);
  ArgStart0 := Length(Prog) + 1;
  ArgLen := ArgStart0;
  ArgBuf[ArgLen] := 0;
  ArgBuf[ArgLen + 1] := 0;
End;

Procedure ArgAdd(S : String);
Var K : LongInt;
Begin
  If S = '' Then Exit;
  If ArgLen > ArgStart0 Then S := ' ' + S;
  For K := 1 To Length(S) Do
    If ArgLen < SizeOf(ArgBuf) - 3 Then
    Begin
      ArgBuf[ArgLen] := Ord(S[K]);
      Inc(ArgLen);
    End;
  ArgBuf[ArgLen] := 0;
  ArgBuf[ArgLen + 1] := 0;
End;

{ les arguments (255 premiers caracteres) }
Function ArgText : String;
Var S : String; K : LongInt;
Begin
  S := '';
  K := ArgStart0;
  While (K < ArgLen) And (Length(S) < 255) Do
  Begin
    S := S + Chr(ArgBuf[K]);
    Inc(K);
  End;
  ArgText := S;
End;

{ un nom qui contient des blancs est mis entre guillemets }
Function QuoteArg(S : String) : String;
Begin
  If Pos(' ', S) > 0 Then QuoteArg := '"' + S + '"' Else QuoteArg := S;
End;

{ repertoire sans "\" final (sauf la racine "C:\") : RUSTC recoit
  /I:"C:\LIB;D:\MES EN-TETES" ; un "\" devant le guillemet fermant
  serait lu comme un guillemet echappe par les programmes C }
Function NoSlash(T : String) : String;
Begin
  If (Length(T) > 3) And (T[Length(T)] = '\') Then Delete(T, Length(T), 1);
  NoSlash := T;
End;

{ ajouter a la liste R (separee par ;) les elements de D (separes par ;
  ou ,), sans doublon ; Dirs : repertoires (sans "\" final) }
Function ListMerge(R, D : String; Dirs : Boolean) : String;
Var K : LongInt; T : String;
Begin
  D := Trim(D);
  While D <> '' Do
  Begin
    K := 1;
    While (K <= Length(D)) And (D[K] <> ';') And (D[K] <> ',') Do Inc(K);
    T := Trim(Copy(D, 1, K - 1));
    If Dirs Then T := NoSlash(T);
    If (T <> '') And (Pos(UpStr(';' + T + ';'), UpStr(';' + R + ';')) = 0) And (Length(R) + Length(T) < 240) Then
    Begin
      If R <> '' Then R := R + ';';
      R := R + T;
    End;
    D := Trim(Copy(D, K + 1, 255));
  End;
  ListMerge := R;
End;

{ edition du Rust de la compilation : celle du projet (Cargo.toml,
  Edition= d'un .RSP), sinon celle des Options }
Function CompEdition : String;
Begin
  If CompProj And (ProjEd <> '') Then CompEdition := ProjEd
  Else CompEdition := OptEd;
End;

{ repertoires des modules (/I:) : ceux des Options et du projet }
Function IncList : String;
Var R : String;
Begin
  R := ListMerge('', OptInc, True);
  If CompProj Then R := ListMerge(R, ProjInc, True);
  IncList := R;
End;

{ options de RUSTC tirees des reglages (contrat) ; Mode : RK_COMPILE
  (/O:) ou RK_SYNTAX (/SYNTAX) ; le fichier racine est ajoute ensuite }
Procedure BuildRustcArgs(Mode : LongInt; OutN : String);
Var T, D : String; K : LongInt;
Begin
  ArgAdd('/NOLOGO');
  ArgAdd('/PRG');
  ArgAdd('/FULLPATHS');
  ArgAdd('/ERRLIMIT:' + IStr(OptErrLim));
  ArgAdd('/T:' + TargetOpt(Target));
  If Mode = RK_SYNTAX Then ArgAdd('/SYNTAX')
  Else ArgAdd('/O:' + QuoteArg(OutN));
  T := CompEdition;
  If T <> '' Then ArgAdd('--edition ' + T);
  If OptOverflow Then ArgAdd('-C overflow-checks=on') Else ArgAdd('-C overflow-checks=off');
  If OptOpt And (Mode = RK_COMPILE) Then ArgAdd('-O');
  If OptNoWarn Then ArgAdd('/NOWARN');
  If OptNoChecks Then ArgAdd('/NOCHECKS');
  If (OptStack > 0) And (Mode = RK_COMPILE) Then ArgAdd('/STACK:' + IStr(OptStack));
  { repertoires de recherche des modules (/I:), separes par des points-virgules }
  T := IncList;
  If T <> '' Then ArgAdd('/I:' + QuoteArg(T));
  { cfg (/D:NOM, lu par #[cfg(NOM)] et cfg!(NOM)), un par option }
  D := ListMerge('', OptDefs, False);
  If CompProj Then D := ListMerge(D, ProjDefs, False);
  While D <> '' Do
  Begin
    K := Pos(';', D);
    If K = 0 Then K := Length(D) + 1;
    T := Trim(Copy(D, 1, K - 1));
    Delete(D, 1, K);
    If T <> '' Then ArgAdd(QuoteArg('/D:' + T));
  End;
  { hors contrat : seulement si l'utilisateur les demande }
  If Trim(OptExtra) <> '' Then ArgAdd(Trim(OptExtra));
End;

Function KindName(K : LongInt) : String;
Begin
  If K = RK_SYNTAX Then KindName := Acc('V^erification de la syntaxe')
  Else KindName := 'Compilation';
End;

Procedure CompBoxOpen; Forward;
Procedure CompBoxClose; Forward;
Procedure CompileDone(Code, Term : LongInt); Forward;

{ le fichier N peut-il etre (re)cree ? absent, ou efface avec succes
  (un fichier du CD-ROM ou un programme en cours d'execution ne peut pas
  etre remplace) }
Function CanReplace(N : String) : Boolean;
Var F : File;
Begin
  CanReplace := True;
  If Not FileExists(N) Then Exit;
  Assign(F, N);
  {$I-} Erase(F); {$I+}
  CanReplace := IOResult = 0;
End;

Procedure SetWait(On : Boolean);
Begin
  If TestMode Then Exit;
  If On Then Dummy := WinSetPointer(HWND_DESKTOP, WinQuerySysPointer(HWND_DESKTOP, SPTR_WAIT, 0))
  Else Dummy := WinSetPointer(HWND_DESKTOP, WinQuerySysPointer(HWND_DESKTOP, SPTR_ARROW, 0));
End;

{ se placer dans le repertoire D (lecteur compris) }
Procedure GoDir(D : String);
Begin
  If (Length(D) >= 2) And (D[2] = ':') Then Dummy := DosSetDefaultDisk(Ord(UpCase(D[1])) - 64);
  If (Length(D) > 3) And (D[Length(D)] = '\') Then D := Copy(D, 1, Length(D) - 1);
  If D <> '' Then Dummy := DosSetCurrentDir(Z(D));
End;

Procedure CompAddFile(N : String);
Var K : LongInt;
Begin
  If (N = '') Or (CompN >= MAXPF) Then Exit;
  For K := 1 To CompN Do
    If CompFiles[K] = N Then Exit;
  Inc(CompN);
  CompFiles[CompN] := N;
End;

Var CollectQuiet : Boolean;           { NeedCompile : pas de message }

Procedure CMsg(T, Cap : String);
Begin
  If Not CollectQuiet Then ShowMsg(T, Cap, MB_OK Or MB_INFORMATION);
End;

{ chemin de RUSTC.EXE : choisi dans les Options, sinon a cote de l'EDI,
  sinon C:\RUSTC.EXE, sinon dans un repertoire du PATH }
Function FindRustc : String;
Var P, D : String; K : LongInt;
Begin
  FindRustc := '';
  If (RustcFixed <> '') And FileExists(RustcFixed) Then FindRustc := RustcFixed
  Else If FileExists(ExeDir + 'RUSTC.EXE') Then FindRustc := ExeDir + 'RUSTC.EXE'
  Else If FileExists('C:\RUSTC.EXE') Then FindRustc := 'C:\RUSTC.EXE'
  Else
  Begin
    P := GetEnv('PATH');
    While P <> '' Do
    Begin
      K := Pos(';', P);
      If K = 0 Then K := Length(P) + 1;
      D := Trim(Copy(P, 1, K - 1));
      Delete(P, 1, K);
      If D = '' Then Continue;
      If D[Length(D)] <> '\' Then D := D + '\';
      If FileExists(D + 'RUSTC.EXE') Then
      Begin
        FindRustc := UpStr(D) + 'RUSTC.EXE';
        Exit;
      End;
    End;
  End;
End;

{ lancer RUSTC (arguments deja dans ArgBuf) en asynchrone, sortie
  standard dans CompOutN ; faux si impossible }
Function LaunchRustc(Kind : LongInt; Rustc : String) : Boolean;
Var R, K, H : LongInt; Res : Array[0..1] Of LongInt; PL : PLong;
Begin
  LaunchRustc := False;
  CompOutN := WorkDir + 'RUSTDVOU.TXT';
  Assign(CompOutF, CompOutN);
  {$I-} Rewrite(CompOutF, 1); {$I+}
  If IOResult <> 0 Then
  Begin
    ShowMsg(Acc('Impossible de cr^eer ') + CompOutN + '.', KindName(Kind), MB_OK Or MB_ERROR);
    Exit;
  End;
  { progression : signature de l'EDI et zeros (RUSTC ecrit la sienne) }
  If PrgMem <> 0 Then
  Begin
    For K := 0 To 31 Do WrL(PrgMem + K * 4, 0);
    WrL(PrgMem, PRG_SIG);
  End;
  CompLastCnt := -1; CompLastPaint := 0;
  RunKind := Kind;
  CompCancel := False; CompKilled := False;
  If CompDir <> '' Then GoDir(CompDir);
  { sortie standard de RUSTC -> fichier (heritee par le processus fils) }
  PL := @CompOutF;
  H := PL^;
  Dummy := SetStdHandle(-11, H);
  Res[0] := 0; Res[1] := 0;
  CompT0 := KTicks;
  { EXEC_ASYNCRESULT : la fin est lue par DosWaitChild (minuterie 7) }
  R := DosExecPgm(LongInt(@FailBuf), 64, 2, LongInt(@ArgBuf), 0, LongInt(@Res), Z(Rustc));
  Dummy := SetStdHandle(-11, 0);
  GoDir(HomeDir);
  If R <> 0 Then
  Begin
    Close(CompOutF);
    If IOResult <> 0 Then ;
    RunKind := RK_NONE;
    BatchN := 0;
    ShowMsg(Acc('Impossible de lancer ') + Rustc + ' (erreur ' + IStr(R) + ').', KindName(Kind), MB_OK Or MB_ERROR);
    Exit;
  End;
  CompPid := Res[0];
  CompBusy := True;
  LaunchRustc := True;
  SetWait(True);
  CompBoxOpen;
  Dummy := WinStartTimer(Hab, Client, 7, 100);
  RedrawToolbar;
  RedrawStatus;
End;

{ la ligne de code T definit-elle la fonction main ? ("fn main()",
  "pub fn main()", "async fn main", "fn main() -> Result<(), String>") }
Function CodeHasMain(T : String) : Boolean;
Var K, J : LongInt;
Begin
  CodeHasMain := False;
  T := StripVis(T);
  If StartsWord(T, 'async') Then T := Trim(Copy(T, 6, 255));
  If StartsWord(T, 'unsafe') Then T := Trim(Copy(T, 7, 255));
  If Not StartsWord(T, 'fn') Then Exit;
  T := Trim(Copy(T, 3, 255));
  If Not StartsWord(T, 'main') Then Exit;
  K := 5;
  J := K;
  While (J <= Length(T)) And (T[J] = ' ') Do Inc(J);
  CodeHasMain := (J <= Length(T)) And (T[J] = '(');
End;

{ le source N (document ouvert, sinon fichier) contient-il fn main ? }
Function HasMain(N : String) : Boolean;
Var W, K, St : LongInt; S : String;
Begin
  HasMain := False;
  W := FindDoc(N);
  If W >= 0 Then
  Begin
    For K := 0 To Wins[W].NLines - 1 Do
      If CodeHasMain(CodeOf(W, K)) Then
      Begin
        HasMain := True;
        Exit;
      End;
    Exit;
  End;
  If Not ROpen(N) Then Exit;
  St := ST_NORMAL;
  K := 0;
  While (K < 20000) And RLine(S) Do
  Begin
    S := ExpandTabs(S);
    If CodeHasMain(CodeOfSt(S, St)) Then
    Begin
      HasMain := True;
      Break;
    End;
    St := LexLine(S, St, False);
    Inc(K);
  End;
  RClose;
End;

{ fichier qui declare le module N ("mod nom;" dont le fichier est N)
  parmi les documents ouverts et les fichiers du projet ; '' : aucun }
Function ModParent(N : String) : String;
Var K, J : LongInt; P : String; Fd : Boolean;
Begin
  ModParent := '';
  For K := 0 To MAXWIN - 1 + ProjN Do
  Begin
    If K < MAXWIN Then
    Begin
      If Not (Wins[K].Used And (Wins[K].Kind = WK_EDIT) And (Wins[K].Caption = '') And (Wins[K].FileName <> '')) Then
        Continue;
      P := Wins[K].FileName;
    End
    Else P := ProjF[K - MAXWIN + 1];
    If (P = N) Or Not IsRustSrc(P) Then Continue;
    ModsOf(P);
    For J := 1 To ModN Do
      If ModPath(P, ModNames[J], Fd) = N Then
      Begin
        ModParent := P;
        Exit;
      End;
  End;
End;

{ racine de la crate du source N : N s'il contient fn main ; sinon le
  fichier qui le declare comme module (en remontant) ; sinon MAIN.RS de
  son repertoire ou du repertoire parent (src\main.rs d'un module de
  src\geom\) ; sinon N lui-meme }
Function RootFor(N : String) : String;
Var K : LongInt; P, D : String;
Begin
  RootFor := N;
  P := N;
  For K := 1 To 8 Do
  Begin
    If HasMain(P) Then
    Begin
      RootFor := P;
      Exit;
    End;
    D := ModParent(P);
    If D = '' Then Break;
    P := D;
  End;
  If P <> N Then
  Begin
    RootFor := P;
    Exit;
  End;
  D := DirOf(N);
  If (FullPath(D + 'MAIN.RS') <> N) And FindDocOrFile(FullPath(D + 'MAIN.RS')) Then
  Begin
    RootFor := FullPath(D + 'MAIN.RS');
    Exit;
  End;
  If Length(D) > 3 Then
  Begin
    D := DirOf(Copy(D, 1, Length(D) - 1));
    If FindDocOrFile(FullPath(D + 'MAIN.RS')) Then RootFor := FullPath(D + 'MAIN.RS');
  End;
End;

{ fenetre d'un source (fichier ou sans nom, pas une fenetre de lecture)
  la plus haute ; -1 : aucune }
Function CodeWin : LongInt;
Var K : LongInt;
Begin
  CodeWin := -1;
  For K := NZ - 1 DownTo 0 Do
    If (Wins[ZOrd[K]].Kind = WK_EDIT) And (Wins[ZOrd[K]].Caption = '') Then
    Begin
      CodeWin := ZOrd[K];
      Exit;
    End;
End;

{ le source Rust le plus recemment actif parmi les documents ouverts ('' :
  aucun) }
Function LastOpenSource : String;
Var K, W : LongInt;
Begin
  LastOpenSource := '';
  For K := NZ - 1 DownTo 0 Do
  Begin
    W := ZOrd[K];
    If (Wins[W].Kind = WK_EDIT) And (Wins[W].Caption = '') And (Wins[W].FileName <> '') And
       IsRustSrc(Wins[W].FileName) Then
    Begin
      LastOpenSource := Wins[W].FileName;
      Exit;
    End;
  End;
End;

{ racine a compiler pour le document actif ; rend '' si rien (message
  deja affiche) ; '*' : document sans nom a enregistrer d'abord }
Function ActiveSource : String;
Var W : LongInt; N, O : String;
Begin
  ActiveSource := '';
  W := CodeWin;
  If W < 0 Then
  Begin
    CMsg(Acc('Aucun source Rust ^a compiler : ouvrez ou cr^eez un fichier .RS.'), 'Compiler');
    Exit;
  End;
  If Wins[W].FileName = '' Then
  Begin
    If CollectQuiet Then Exit;
    Activate(W);
    ActiveSource := '*';
    Exit;
  End;
  N := Wins[W].FileName;
  If IsProjFile(N) Then
  Begin
    { Cargo.toml ou .RSP actif hors projet : le dernier source }
    O := LastOpenSource;
    If O = '' Then
    Begin
      CMsg(NameOf(N) + Acc(' : ouvrez-le comme projet (Projet, Ouvrir) pour le compiler.'), 'Compiler');
      Exit;
    End;
    N := O;
  End;
  If Not IsRustSrc(N) Then
    CompNote := NameOf(N) + Acc(' n''a pas l''extension .RS : RUSTC le lit tel quel.');
  O := RootFor(N);
  If O <> N Then CompNote := NameOf(N) + Acc(' est un module : compilation de la racine ') + NameOf(O) + '.';
  ActiveSource := O;
End;

{ les fichiers des modules de la racine (pour les enregistrer et pour la
  signature) : CompFiles[2..] }
Procedure AddModFiles;
Var I, K : LongInt; P : String; Fd : Boolean;
Begin
  I := 1;
  While (I <= CompN) And (CompN < MAXPF) Do
  Begin
    ModsOf(CompFiles[I]);
    For K := 1 To ModN Do
    Begin
      P := ModPath(CompFiles[I], ModNames[K], Fd);
      If Fd Then CompAddFile(P);
    End;
    Inc(I);
  End;
End;

{ la racine I de la file (Compiler tout) dans CompFiles }
Procedure TakeBatch(I : LongInt);
Begin
  CompN := 0;
  CompAddFile(BatchRoot[I]);
  CompBin := BatchBin[I];
  AddModFiles;
  If CompProj Then CompDir := DirOf(ProjName) Else CompDir := DirOf(CompFiles[1]);
End;

{ file des racines a compiler : Scope 0 le programme choisi du projet (si
  le document actif en fait partie ou n'est pas un fichier) sinon la
  racine du source actif ; Scope 1 (Compiler tout) tous les programmes du
  projet, sinon toutes les racines des sources ouverts. Rend le nombre de
  racines, 0 si rien (message deja affiche), -1 si un document sans nom
  doit d'abord etre enregistre. }
Function CollectFiles(Scope : LongInt) : LongInt;
Var W, K, J : LongInt; N, R : String; Dup : Boolean;
Begin
  CollectFiles := 0;
  CompN := 0; BatchN := 0; BatchI := 1;
  CompNote := '';
  CompProj := False;
  CompBin := '';
  W := CodeWin;
  If (ProjName <> '') And (ProjBinN > 0) And ((Scope = 1) Or
     (W < 0) Or (Wins[W].FileName = '') Or ProjHas(Wins[W].FileName) Or IsProjFile(Wins[W].FileName)) Then
  Begin
    CompProj := True;
    If Scope = 1 Then
    Begin
      For K := 1 To ProjBinN Do
        If BatchN < MAXPF Then
        Begin
          Inc(BatchN);
          BatchRoot[BatchN] := ProjBinRoot[K];
          BatchBin[BatchN] := ProjBinName[K];
        End;
    End
    Else
    Begin
      BatchN := 1;
      BatchRoot[1] := ProjRoot;
      BatchBin[1] := ProjBin;
    End;
    If Not FindDocOrFile(BatchRoot[1]) Then
    Begin
      CMsg(Acc('Le fichier racine du projet est introuvable : ') + BatchRoot[1], 'Compiler');
      BatchN := 0;
      Exit;
    End;
    TakeBatch(1);
    CollectFiles := BatchN;
    Exit;
  End;
  If (ProjName <> '') And (ProjBinN = 0) And (Scope = 1) Then
  Begin
    CMsg(Acc('Le projet ') + NameOf(ProjName) + Acc(' n''a aucun programme (src\main.rs, [[bin]] ou Racine=).'), 'Compiler');
    Exit;
  End;
  If Scope = 0 Then
  Begin
    N := ActiveSource;
    If N = '*' Then CollectFiles := -1;
    If (N = '') Or (N = '*') Then Exit;
    BatchN := 1;
    BatchRoot[1] := N;
    BatchBin[1] := '';
    TakeBatch(1);
    CollectFiles := 1;
    Exit;
  End;
  { Compiler tout sans projet : la racine de chaque source ouvert }
  For K := 0 To MAXWIN - 1 Do
    If Wins[K].Used And (Wins[K].Kind = WK_EDIT) And (Wins[K].Caption = '') And (Wins[K].FileName <> '') And
       IsRustSrc(Wins[K].FileName) Then
    Begin
      R := RootFor(Wins[K].FileName);
      Dup := False;
      For J := 1 To BatchN Do
        If BatchRoot[J] = R Then Dup := True;
      If Not Dup And (BatchN < MAXPF) Then
      Begin
        Inc(BatchN);
        BatchRoot[BatchN] := R;
        BatchBin[BatchN] := '';
      End;
    End;
  If BatchN = 0 Then
  Begin
    W := CodeWin;
    If (W >= 0) And (Wins[W].FileName = '') And Not CollectQuiet Then
    Begin
      Activate(W);
      CollectFiles := -1;
      Exit;
    End;
    CMsg(Acc('Aucun source Rust (.RS) enregistr^e n''est ouvert.'), 'Compiler tout');
    Exit;
  End;
  TakeBatch(1);
  CollectFiles := BatchN;
End;

{ enregistrer les sources Rust modifies (RUSTC lit sur le disque la racine
  ET ses modules) ; un repertoire en lecture seule (CD-ROM) : le fichier
  va dans le repertoire de travail ; faux si un enregistrement echoue }
Function SaveForCompile : Boolean;
Var K, J, W : LongInt; Old : String;
Begin
  SaveForCompile := False;
  For W := 0 To MAXWIN - 1 Do
    If Wins[W].Used And (Wins[W].Kind = WK_EDIT) And (Wins[W].Caption = '') And Wins[W].Modified And
       (Wins[W].FileName <> '') And IsRustSrc(Wins[W].FileName) Then
    Begin
      Old := Wins[W].FileName;
      If Not DirWritable(DirOf(Old)) And (DirOf(Old) <> WorkDir) Then
      Begin
        Wins[W].FileName := WorkDir + NameOf(Old);
        For J := 1 To ProjN Do
          If ProjF[J] = Old Then ProjF[J] := Wins[W].FileName;
        For K := 1 To CompN Do
          If CompFiles[K] = Old Then CompFiles[K] := Wins[W].FileName;
        For K := 1 To BatchN Do
          If BatchRoot[K] = Old Then BatchRoot[K] := Wins[W].FileName;
        StatusMsg := Acc('R^epertoire en lecture seule : enregistr^e sous ') + Wins[W].FileName;
      End;
      If Not SaveFile(W, Wins[W].FileName) Then Exit;
    End;
  If Not CompProj And (CompN > 0) Then CompDir := DirOf(CompFiles[1]);
  SaveForCompile := True;
End;

{ creer le repertoire D (et ses parents) s'il n'existe pas }
Procedure MakeDirs(D : String);
Var K : LongInt;
Begin
  If (D <> '') And (D[Length(D)] <> '\') Then D := D + '\';
  For K := 4 To Length(D) Do
    If D[K] = '\' Then
    Begin
      {$I-} MkDir(Copy(D, 1, K - 1)); {$I+}
      If IOResult <> 0 Then ;
    End;
End;

{ executable produit : projet Cargo : TARGET\DEBUG\PROGRAMME.EXE (RELEASE
  avec -O) ; .RSP : Sortie= (sinon Nom=) ; Options (Sortie), sinon le nom
  de la racine ; repertoire en lecture seule ou .EXE en cours
  d'execution : le repertoire de travail }
Function OutPath : String;
Var N, D : String;
Begin
  N := '';
  If CompProj And (ProjKind = PK_CARGO) Then
  Begin
    If OptOpt Then D := DirOf(ProjName) + 'TARGET\RELEASE\' Else D := DirOf(ProjName) + 'TARGET\DEBUG\';
    If DirWritable(DirOf(ProjName)) Then MakeDirs(D);
    N := D + ExeName8(CompBin) + '.EXE';
  End
  Else If CompProj And (ProjOut <> '') Then N := ProjOut
  Else If CompProj And (ProjPkg <> '') Then N := ExeName8(ProjPkg) + '.EXE'
  Else If Not CompProj And (Trim(OptOut) <> '') Then N := Trim(OptOut);
  If N = '' Then N := NameOf(ChangeExt(CompFiles[1], '.EXE'))
  Else If Not HasExt(N) Then N := N + '.EXE';
  If (Pos(':', N) = 0) And (Pos('\', N) <> 1) Then
  Begin
    If CompProj Then D := DirOf(ProjName) Else D := DirOf(CompFiles[1]);
    N := D + N;
  End;
  N := FullPath(N);
  D := DirOf(N);
  If Not DirWritable(D) Then N := WorkDir + NameOf(N)
  Else If Not CanReplace(N) Then
  Begin
    If D <> WorkDir Then N := WorkDir + NameOf(N);
  End;
  OutPath := N;
End;

{ lignes des sources compiles (pour la boite Compilation) }
Function SrcLines : LongInt;
Var K, W, N : LongInt;
Begin
  N := 0;
  For K := 1 To CompN Do
  Begin
    W := FindDoc(CompFiles[K]);
    If W >= 0 Then N := N + Wins[W].NLines;
  End;
  SrcLines := N;
End;

{ signature d'une compilation (racine, modules, cible, options) :
  Executer recompile si elle change }
Function MakeSig : String;
Var K : LongInt; S : String;
Begin
  S := ArgText;
  For K := 1 To CompN Do S := Copy(S + '|' + CompFiles[K], 1, 255);
  MakeSig := S;
End;

{ RUSTC.EXE introuvable : la fenetre Messages le dit (pas de boite
  bloquante) }
Procedure NoCompiler;
Begin
  MsgClear;
  BatchN := 0;
  MsgAdd(Acc('Le compilateur Rust (RUSTC.EXE) est introuvable.'), MK_FAIL, -1, -1, 0);
  If UpStr(ExeDir) = 'C:\' Then
    MsgAdd(Acc('Cherch^e : C:\RUSTC.EXE, puis les r^epertoires du PATH.'), MK_INFO, -1, -1, 0)
  Else
    MsgAdd(Acc('Cherch^e : ') + ExeDir + Acc('RUSTC.EXE, C:\RUSTC.EXE, puis les r^epertoires du PATH.'),
           MK_INFO, -1, -1, 0);
  If RustcFixed <> '' Then MsgAdd(Acc('Chemin des Options (absent) : ') + RustcFixed, MK_INFO, -1, -1, 0);
  MsgAdd(Acc('Installez RUSTC.EXE dans C:\ ou indiquez son chemin dans'), MK_INFO, -1, -1, 0);
  MsgAdd(Acc('Projet, Options du compilateur (champ RUSTC.EXE).'), MK_INFO, -1, -1, 0);
  StatusMsg := Acc('RUSTC.EXE introuvable : voir la fen^xtre Messages');
  PendRun := False;
  ShowMessages;
  Redraw;
End;

{ ligne de commande complete de RUSTC pour CompFiles[1] dans ArgBuf }
Procedure BuildJob(Kind : LongInt; Rustc : String);
Begin
  If Kind = RK_COMPILE Then CompExe := OutPath Else CompExe := '';
  ArgBegin(Rustc);
  BuildRustcArgs(Kind, RelTo(CompExe, CompDir));
  ArgAdd(QuoteArg(RelTo(CompFiles[1], CompDir)));
End;

{ lancer RUSTC sur la racine CompFiles[1] (Kind : RK_COMPILE ou
  RK_SYNTAX) ; les fichiers sont deja enregistres }
Function LaunchJob(Kind : LongInt) : Boolean;
Var Rustc : String;
Begin
  LaunchJob := False;
  Rustc := FindRustc;
  If Rustc = '' Then
  Begin
    NoCompiler;
    Exit;
  End;
  DiagDir := CompDir;
  BuildJob(Kind, Rustc);
  CompSig := MakeSig;
  LastCmd := 'RUSTC ' + ArgText;
  LastKind := Kind; LastTarget := Target; LastExe := CompExe;
  LastLines := SrcLines; LastSize := 0; LastErrs := 0; LastWarns := 0; LastOk := False; LastDone := True;
  LastSeq := EditSeq; LastBilan := '';
  StatusMsg := KindName(Kind) + ' de ' + NameOf(CompFiles[1]);
  If CompN > 1 Then StatusMsg := StatusMsg + ' + ' + IStr(CompN - 1) + ' module(s)';
  If BatchN > 1 Then StatusMsg := StatusMsg + ' (' + IStr(BatchI) + '/' + IStr(BatchN) + ')';
  StatusMsg := StatusMsg + '...';
  Redraw;
  If Not LaunchRustc(Kind, Rustc) Then Exit;
  LaunchJob := True;
End;

{ compiler (Kind = RK_COMPILE) ou verifier la syntaxe (RK_SYNTAX) ;
  Scope : 0 racine active ou programme du projet, 1 Compiler tout }
{ projet Cargo : Cargo.toml relu avant chaque compilation (enregistre
  d'abord s'il est ouvert et modifie) ; le programme choisi est garde }
Procedure CargoRefresh;
Var W, K : LongInt; B, N : String;
Begin
  If ProjKind <> PK_CARGO Then Exit;
  N := ProjName;
  W := FindDoc(N);
  If (W >= 0) And Wins[W].Modified Then
    If Not SaveFile(W, N) Then Exit;
  B := ProjBin;
  If Not CargoLoad(N) Then Exit;
  For K := 1 To ProjBinN Do
    If ProjBinName[K] = B Then ProjSel := K;
End;

Function CompileStart(Kind, Scope : LongInt) : Boolean;
Var R : LongInt;
Begin
  CompileStart := False;
  If GitBusy Then
  Begin
    StatusMsg := Acc('T^el^echargement en cours (GIT.EXE) : attendez sa fin pour compiler.');
    RedrawStatus;
    Exit;
  End;
  If CompBusy Then
  Begin
    StatusMsg := Acc('RUSTC travaille d^ej^a (^Echap ou Annuler pour l''arr^xter)...');
    RedrawStatus;
    If CompFr <> 0 Then Dummy := WinSetActiveWindow(HWND_DESKTOP, CompFr);
    Exit;
  End;
  CargoRefresh;
  R := CollectFiles(Scope);
  If R < 0 Then
  Begin
    { document sans nom : Enregistrer sous, puis la commande reprend }
    If Scope = 1 Then PendCmd := CM_COMPALL
    Else If Kind = RK_SYNTAX Then PendCmd := CM_SYNTAX
    Else PendCmd := CM_COMPILE;
    If SaveDoc(CodeWin) Then ;
    Exit;
  End;
  If R = 0 Then Exit;
  BatchKind := Kind; BatchErrs := 0; BatchOk := 0;
  If Not SaveForCompile Then Exit;
  MsgClear;
  If Not LaunchJob(Kind) Then Exit;
  CompileStart := True;
End;

{ fenetre de texte en lecture seule deja ouverte sous ce titre ? }
Function FindCaption(C : String) : LongInt;
Var K : LongInt;
Begin
  FindCaption := -1;
  For K := 0 To MAXWIN - 1 Do
    If Wins[K].Used And (Wins[K].Kind = WK_EDIT) And (Wins[K].Caption = C) Then FindCaption := K;
End;

{ minuterie 7 : RUSTC a-t-il fini ? (DosWaitChild sans attente) ; sinon
  la boite Compilation est redessinee si la progression a change }
Procedure CompilePoll;
Var Res : Array[0..1] Of LongInt; Pid, R, Cnt, A : LongInt;
Begin
  If Not CompBusy Then Exit;
  { boite de message ouverte : rien (pas de dialogue par-dessus) }
  If InModal > 0 Then Exit;
  Res[0] := 0; Res[1] := 0; Pid := 0;
  { DCWA_PROCESS, DCWW_NOWAIT }
  R := DosWaitChild(0, 1, LongInt(@Res), LongInt(@Pid), CompPid);
  If (R = 129) And Not (CompKilled And (KTicks - CompKillT > 3000)) Then
  Begin
    { ERROR_CHILD_NOT_COMPLETE : RUSTC travaille encore }
    { un clic dans la fenetre principale la fait passer devant la boite
      de progression : celle-ci revient au premier plan (sans prendre le
      clavier), comme une fenetre possedee d'OS/2 }
    A := WinQueryActiveWindow(HWND_DESKTOP);
    If (CompFr <> 0) And (A = Frame) And (CompPrevAct <> Frame) Then
      Dummy := WinSetWindowPos(CompFr, HWND_TOP, 0, 0, 0, 0, SWP_ZORDER);
    CompPrevAct := A;
    If (PrgMem <> 0) And (CompCl <> 0) Then
    Begin
      Cnt := RdL(PrgMem + 36);
      If (Cnt <> CompLastCnt) Or (KTicks - CompLastPaint >= 500) Then
      Begin
        CompLastCnt := Cnt;
        CompLastPaint := KTicks;
        Dummy := WinInvalidateRect(CompCl, 0, 0);
      End;
    End;
    Exit;
  End;
  Dummy := WinStopTimer(Hab, Client, 7);
  CompBusy := False;
  If R <> 0 Then
  Begin
    Res[0] := 0; Res[1] := -1;
  End;
  CompileDone(Res[1], Res[0]);
End;

{ bouton Annuler, Echap ou fermeture de la boite : tuer RUSTC ; la
  minuterie recoltera sa fin (pas d'attente ici) }
Procedure CompileAbort;
Begin
  If Not CompBusy Or CompKilled Then Exit;
  CompCancel := True;
  CompKilled := True;
  CompKillT := KTicks;
  Dummy := DosKillProcess(1, CompPid);
  StatusMsg := Acc('Arr^xt de la compilation...');
  RedrawStatus;
  If CompCl <> 0 Then Dummy := WinInvalidateRect(CompCl, 0, 0);
End;

Procedure RunProgram; Forward;

{ fin d'un appel de RUSTC : sa sortie va dans la fenetre Messages, puis
  le bilan de l'EDI ; Compiler tout : la racine suivante de la file }
Procedure CompileDone(Code, Term : LongInt);
Var K, Kind, E, Wn, E0, W0 : LongInt; S : String; Ok : Boolean;
Begin
  LastTime := KTicks - CompT0;
  LastCode := Code;
  Kind := RunKind;
  RunKind := RK_NONE;
  Close(CompOutF);
  If IOResult <> 0 Then ;
  CompBoxClose;
  SetWait(False);
  RedrawToolbar;
  If BatchI > 1 Then MsgAdd('', MK_INFO, -1, -1, 0);
  S := KindName(Kind) + ' : ' + NameOf(CompFiles[1]);
  If CompN > 1 Then S := S + ' + ' + IStr(CompN - 1) + ' module(s)';
  If CompProj And (ProjKind = PK_CARGO) Then S := S + ' (paquet ' + ProjPkg + ', programme ' + CompBin + ')'
  Else If CompProj Then S := S + ' (projet ' + NameOf(ProjName) + ')';
  If Kind = RK_COMPILE Then S := S + ' -> ' + LastExe;
  S := S + ' (' + TargetName(LastTarget) + ')';
  MsgAdd(S, MK_INFO, -1, -1, 0);
  If CompNote <> '' Then MsgAdd(CompNote, MK_INFO, -1, -1, 0);
  If CompCancel Then
  Begin
    MsgAdd(Acc('Compilation interrompue : RUSTC a ^et^e arr^xt^e (Annuler).'), MK_FAIL, -1, -1, 0);
    StatusMsg := 'Compilation interrompue.';
    PendRun := False;
    LastOk := False;
    LastSig := '';
    BatchN := 0;
    ShowMessages;
    Redraw;
    Exit;
  End;
  { sortie de RUSTC }
  Dummy := MsgCounts(E0, W0);
  LastDiag := -1;
  If ROpen(CompOutN) Then
  Begin
    While RLine(S) Do
    Begin
      K := AddCompilerLine(S);
      If (K = MK_OK) Or (K = MK_FAIL) Then LastBilan := Trim(S);
    End;
    RClose;
  End;
  Dummy := MsgCounts(E, Wn);
  LastErrs := E - E0; LastWarns := Wn - W0;
  If Term <> 0 Then
  Begin
    MsgAdd(Acc('RUSTC s''est arr^xt^e anormalement (exception, code ') + IStr(Code) + ').', MK_FAIL, -1, -1, 0);
    Inc(LastErrs);
  End
  Else If Code = 2 Then
  Begin
    MsgAdd(Acc('Erreur de la ligne de commande de RUSTC (code 2, usage) : ') + LastCmd, MK_FAIL, -1, -1, 0);
    Inc(LastErrs);
  End
  Else If (Code <> 0) And (LastErrs = 0) Then
  Begin
    MsgAdd(Acc('RUSTC s''est termin^e avec le code ') + IStr(Code) + '.', MK_FAIL, -1, -1, 0);
    Inc(LastErrs);
  End;
  If Kind = RK_COMPILE Then Ok := (Code = 0) And (Term = 0) And (LastErrs = 0) And FileExists(LastExe)
  Else Ok := (Code = 0) And (Term = 0) And (LastErrs = 0);
  If (Kind = RK_COMPILE) And (Code = 0) And (Term = 0) And (LastErrs = 0) And Not FileExists(LastExe) Then
  Begin
    MsgAdd(Acc('RUSTC a r^eussi mais ') + LastExe + Acc(' est introuvable.'), MK_FAIL, -1, -1, 0);
    Inc(LastErrs);
  End;
  LastOk := Ok;
  If Ok And (Kind = RK_COMPILE) Then LastSize := FileSizeOf(LastExe);
  If Ok And (Kind = RK_COMPILE) Then LastSig := CompSig
  Else If Kind = RK_COMPILE Then LastSig := '';
  If Ok Then
  Begin
    Inc(BatchOk);
    { bilan de l'EDI (apres celui de RUSTC) }
    If Kind = RK_SYNTAX Then S := Acc('Syntaxe correcte : ')
    Else S := Acc('Compilation r^eussie : ');
    S := S + NStr(LastLines) + ' lignes, ';
    S := S + IStr(LastWarns) + ' avertissement(s), ' + SecStr(LastTime);
    If Kind = RK_COMPILE Then S := S + ' -> ' + NameOf(LastExe) + ' (' + NStr(LastSize) + ' octets)';
    MsgAdd(S, MK_OK, -1, -1, 0);
    StatusMsg := S;
  End
  Else
  Begin
    Inc(BatchErrs);
    MsgAdd(KindName(Kind) + Acc(' ^echou^ee : ') + IStr(LastErrs) + ' erreur(s), ' + IStr(LastWarns) +
           ' avertissement(s).', MK_FAIL, -1, -1, 0);
    StatusMsg := KindName(Kind) + Acc(' ^echou^ee : ') + IStr(LastErrs) + Acc(' erreur(s) (F8 : erreur suivante)');
    PendRun := False;
  End;
  { Compiler tout : la racine suivante }
  If (BatchN > 1) And (BatchI < BatchN) Then
  Begin
    Inc(BatchI);
    TakeBatch(BatchI);
    If LaunchJob(BatchKind) Then Exit;
  End;
  If BatchN > 1 Then
  Begin
    S := 'Compiler tout : ' + IStr(BatchOk) + Acc(' r^eussi(s), ') + IStr(BatchErrs) + Acc(' ^echou^e(s) sur ') +
         IStr(BatchN) + '.';
    If BatchErrs = 0 Then MsgAdd(S, MK_OK, -1, -1, 0) Else MsgAdd(S, MK_FAIL, -1, -1, 0);
    StatusMsg := S;
    If BatchErrs > 0 Then Ok := False;
  End;
  BatchN := 0;
  If (Not Ok) Or (LastWarns > 0) Or (BatchErrs > 0) Then
  Begin
    ShowMessages;
    { premiere erreur avec une position : y aller }
    For K := 0 To MsgCount - 1 Do
      If (MsgKind[K] = MK_ERR) And (MsgLine[K] >= 1) Then
      Begin
        MsgSel := K;
        MsgScroll;
        MsgGo(K);
        Break;
      End;
  End
  Else If MsgWin >= 0 Then
  Begin
    Wins[MsgWin].TopL := 0;
    MsgSel := -1;
  End;
  Redraw;
  { Executer apres la compilation }
  If PendRun Then
  Begin
    PendRun := False;
    If Ok And (Kind = RK_COMPILE) Then RunProgram;
  End;
End;

{ faut-il compiler avant d'executer ? (meme racine, memes options et
  aucun texte modifie depuis la derniere compilation reussie : non) }
Function NeedCompile : Boolean;
Var R : LongInt;
Begin
  NeedCompile := True;
  If Not LastOk Or (LastKind <> RK_COMPILE) Or (LastSeq <> EditSeq) Or (LastTarget <> Target) Then Exit;
  If Not FileExists(LastExe) Then Exit;
  CollectQuiet := True;
  R := CollectFiles(0);
  CollectQuiet := False;
  BatchN := 0;
  If R <= 0 Then Exit;
  ArgBegin('RUSTC');
  BuildRustcArgs(RK_COMPILE, RelTo(LastExe, CompDir));
  ArgAdd(QuoteArg(RelTo(CompFiles[1], CompDir)));
  NeedCompile := MakeSig <> LastSig;
End;

Var ShieldOk : Boolean;
    RunSes : LongInt;                  { session du programme lance (-1 : aucune) }
    RunExe : String;                   { programme lance }
    RunDir : String;                   { son repertoire (chemins relatifs d'un panic) }
    RunPanic : Boolean;                { panic deja releve }
    RunCode : LongInt;                 { code de sortie lu sur l'ecran (-1 : inconnu) }
    RunPFi, RunPTx : String;           { panic : fichier, message }
    RunPLn, RunPCl : LongInt;          { panic : ligne, colonne }
    RunHist : Array[0..40 * 160 - 1] Of Byte;  { lignes lues de l'historique }

{ texte de la ligne d'ecran a l'adresse A (Cols caracteres + attributs) }
Function ScrLine(A, Cols : LongInt) : String;
Var K, C : LongInt; S : String;
Begin
  S := '';
  If Cols > 160 Then Cols := 160;
  For K := 0 To Cols - 1 Do
  Begin
    C := RdB(A + K * 2);
    If C < 32 Then C := 32;
    S := S + Chr(C);
  End;
  ScrLine := TrimR(S);
End;

{ une ligne de l'ecran du programme : panic ("thread 'main' panicked at
  F:L:C:", message sur la ligne suivante) ou code de sortie (ligne ecrite
  par RUSTRUN.CMD) ; Nx : la ligne suivante }
Procedure RunScanLine(Const S, Nx : String);
Var K, V, E : LongInt; Fi, Tx : String; Ln, Cl : LongInt;
Begin
  If Not RunPanic And ParsePanic(S, Fi, Ln, Cl, Tx) Then
  Begin
    RunPanic := True;
    RunPFi := Fi; RunPLn := Ln; RunPCl := Cl;
    If Tx = '' Then Tx := Trim(Nx);
    If Pos('note:', Tx) = 1 Then Tx := '';
    RunPTx := Tx;
  End;
  K := Pos('[RUSTDEV] code de sortie ', S);
  If K > 0 Then
  Begin
    Val(Trim(Copy(S, K + 25, 10)), V, E);
    If E = 0 Then RunCode := V;
  End;
End;

{ lire l'ecran (et l'historique : lignes sorties par le haut) de la
  session du programme }
Var RunInfo : Array[0..7] Of LongInt;   { ecran de la session (KrnSesCtl 18) }

Procedure RunScan;
Var R, Rows, Cols, A, Cnt : LongInt; S, Nx : String; Req : Array[0..4] Of LongInt;
Begin
  { historique : les 40 dernieres lignes gardees }
  Req[0] := 0; Req[1] := 0; Req[2] := LongInt(@RunHist); Req[3] := 0; Req[4] := 0;
  Cnt := KSes(23, RunSes, LongInt(@Req));
  If Cnt > 0 Then
  Begin
    If Cnt > 40 Then Req[0] := Cnt - 40 Else Req[0] := 0;
    Req[1] := Cnt - Req[0];
    Req[2] := LongInt(@RunHist);
    Dummy := KSes(23, RunSes, LongInt(@Req));
    For R := 0 To Req[1] - 1 Do
    Begin
      S := ScrLine(LongInt(@RunHist) + R * 160, 80);
      If R < Req[1] - 1 Then Nx := ScrLine(LongInt(@RunHist) + (R + 1) * 160, 80) Else Nx := '';
      RunScanLine(S, Nx);
    End;
  End;
  { ecran }
  A := RunInfo[0]; Rows := RunInfo[3]; Cols := RunInfo[4];
  If (A = 0) Or (Rows <= 0) Or (Rows > 60) Or (Cols <= 0) Or (Cols > 132) Then Exit;
  For R := 0 To Rows - 1 Do
  Begin
    S := ScrLine(A + R * Cols * 2, Cols);
    If R < Rows - 1 Then Nx := ScrLine(A + (R + 1) * Cols * 2, Cols) Else Nx := '';
    RunScanLine(S, Nx);
  End;
End;

{ fin de l'execution : panic et code de sortie dans la fenetre Messages }
Procedure RunReport;
Var D : String;
Begin
  If RunPanic Then
  Begin
    MsgAdd('', MK_INFO, -1, -1, 0);
    MsgAdd(Acc('Ex^ecution de ') + NameOf(RunExe) + ' :', MK_INFO, -1, -1, 0);
    D := DiagDir;
    If (RunPFi <> '') And (Pos(':', RunPFi) = 0) And (RunPFi[1] <> '\') And (LastExe = RunExe) Then DiagDir := CompDir
    Else DiagDir := RunDir;
    AddPanic(RunPFi, RunPLn, RunPCl, RunPTx);
    DiagDir := D;
    If RunCode >= 0 Then MsgAdd(Acc('Programme termin^e avec le code ') + IStr(RunCode) + '.', MK_FAIL, -1, -1, 0);
    StatusMsg := Acc('Le programme a paniqu^e : ') + NameOf(RunPFi) + '(' + IStr(RunPLn) + ')';
    ShowMessages;
    { la fin de la liste visible (panic, message, code de sortie) }
    If MsgWin >= 0 Then Wins[MsgWin].TopL := MaxI(0, MsgCount - Rows(MsgWin));
    MsgSel := MsgCount - 2;
    If RunCode >= 0 Then MsgSel := MsgCount - 3;
    If MsgSel < 0 Then MsgSel := 0;
    If MsgKind[MsgSel] <> MK_PANIC Then MsgSel := MsgCount - 1;
    MsgScroll;
    MsgGo(MsgSel);
  End
  Else If RunCode > 0 Then
  Begin
    MsgAdd(Acc('Ex^ecution de ') + NameOf(RunExe) + Acc(' : termin^ee avec le code ') + IStr(RunCode) + '.',
           MK_WARN, -1, -1, 0);
    StatusMsg := Acc('Programme termin^e avec le code ') + IStr(RunCode) + '.';
  End
  Else If RunCode = 0 Then StatusMsg := Acc('Programme termin^e (code 0).')
  Else StatusMsg := Acc('Programme termin^e.');
  Redraw;
End;

{ minuterie 8 : lire l'ecran du programme (panic, code de sortie) ; la
  session est-elle finie (fenetre fermee) ? Alors l'EDI redevient la
  fenetre active, reprend le clavier et montre ce qui a ete releve }
Procedure RunPoll;
Begin
  If (RunSes >= 0) And (KSes(18, RunSes, LongInt(@RunInfo)) = 1) Then
  Begin
    RunScan;
    Exit;
  End;
  Dummy := WinStopTimer(Hab, Client, 8);
  If RunSes < 0 Then Exit;
  RunSes := -1;
  Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  { la console detruite rend l'activation sans repeindre le cadre : le
    titre est redessine (actif) }
  Dummy := WinInvalidateRect(Frame, 0, 1);
  RunReport;
  RedrawStatus;
End;

{ Executer : compiler d'abord si besoin (asynchrone : l'execution suit la
  fin de la compilation), puis lancer le programme dans une nouvelle
  session OS/2 en fenetre ; avec la pause de fin, CMD.EXE execute
  RUSTRUN.CMD (le programme, son code de sortie s'il n'est pas nul, puis
  PAUSE) ; l'ecran de la session est lu pendant l'execution (panic) }
Procedure RunProgram;
Var Rc, S, Hc, K : LongInt; Res : Array[0..1] Of LongInt; Exe, Cmd, Bat, D, Line : String; BatF : Text;
Begin
  If CompBusy Then
  Begin
    PendRun := True;
    Exit;
  End;
  If RunSes >= 0 Then
  Begin
    StatusMsg := Acc('Le programme est encore en cours d''ex^ecution (fermez sa fen^xtre).');
    RedrawStatus;
    Exit;
  End;
  If NeedCompile Then
  Begin
    PendRun := True;
    If Not CompileStart(RK_COMPILE, 0) Then
      If Not CompBusy And (PendCmd = 0) Then PendRun := False
      { Enregistrer sous d'abord (source sans nom) : c'est Executer qui
        reprend ensuite, pas Compiler seul (qui oublierait l'execution) }
      Else If Not CompBusy And (PendCmd = CM_COMPILE) Then PendCmd := CM_RUN;
    Exit;
  End;
  Exe := LastExe;
  { repeindre l'EDI maintenant : sinon le dessin en attente passerait
    par-dessus la fenetre du programme }
  Dummy := WinUpdateWindow(Client);
  Res[0] := 0; Res[1] := 0;
  Line := Exe;
  If RunParams <> '' Then Line := Line + ' ' + RunParams;
  If OptPause Then
  Begin
    Cmd := GetEnv('COMSPEC');
    If (Cmd = '') Or Not FileExists(Cmd) Then Cmd := ExeDir + 'CMD.EXE';
    If Not FileExists(Cmd) Then Cmd := 'C:\CMD.EXE';
    { CMD.EXE n'enchaine pas deux commandes sur /C : RUSTRUN.CMD lance le
      programme, ecrit son code de sortie s'il n'est pas nul (101 : panic)
      puis fait PAUSE }
    D := DirOf(Exe);
    If Not DirWritable(D) Then D := WorkDir;
    Bat := D + 'RUSTRUN.CMD';
    Assign(BatF, Bat);
    {$I-} Rewrite(BatF); {$I+}
    If IOResult = 0 Then
    Begin
      WriteLn(BatF, '@ECHO OFF');
      WriteLn(BatF, Line);
      { %ERRORLEVEL% n'est pas remplace dans un fichier de commandes :
        une ligne IF par code (1 a 255) ecrit le code exact }
      For K := 1 To 255 Do
        WriteLn(BatF, 'IF ERRORLEVEL ', K, ' IF NOT ERRORLEVEL ', K + 1, ' ECHO [RUSTDEV] code de sortie ', K);
      WriteLn(BatF, 'ECHO.');
      WriteLn(BatF, 'PAUSE');
      Close(BatF);
      ArgBegin(Cmd);
      ArgAdd('/C ' + Bat);
    End
    Else
    Begin
      ArgBegin(Cmd);
      ArgAdd('/C ' + Line);
    End;
  End
  Else
  Begin
    { sans pause : le programme lui-meme dans la session }
    Cmd := Exe;
    ArgBegin(Exe);
    ArgAdd(RunParams);
  End;
  S := KSes(4, Z(NameOf(Exe)), 0);
  If S < 0 Then
  Begin
    ShowMsg('Trop de sessions : fermez un programme.', Acc('Ex^ecuter'), MB_OK Or MB_WARNING);
    Exit;
  End;
  { historique de l'ecran : un panic qui sort par le haut reste lisible }
  Dummy := KSes(22, S, 200);
  { repertoire courant : celui du programme (ses fichiers) }
  GoDir(DirOf(Exe));
  Dummy := KSes(12, S, 0);
  Rc := DosExecPgm(LongInt(@FailBuf), 64, 4, LongInt(@ArgBuf), 0, LongInt(@Res), Z(Cmd));
  GoDir(HomeDir);
  If Rc <> 0 Then
  Begin
    Dummy := KSes(12, -1, 0);
    Dummy := KSes(17, S, 0);
    ShowMsg(Acc('Impossible de lancer ') + Exe + ' (erreur ' + IStr(Rc) + ').', Acc('Ex^ecuter'), MB_OK Or MB_ERROR);
    Exit;
  End;
  If Not ShieldOk Then
  Begin
    Dummy := WinInitShield(Hab, Hmq);
    ShieldOk := True;
  End;
  Hc := 0;
  If WinCreateConsole(HWND_DESKTOP, Z(NameOf(Exe)), 1 Or 2 Or (S Shl 8), LongInt(@Hc)) <> 0 Then
    Dummy := KSes(3, S, 0);
  RunSes := S;
  RunExe := Exe;
  RunDir := DirOf(Exe);
  RunPanic := False;
  RunCode := -1;
  Dummy := WinStartTimer(Hab, Client, 8, 500);
  StatusMsg := Acc('Ex^ecution de ') + NameOf(Exe) + ' (' + TargetName(LastTarget) + Acc(', session OS/2 en fen^xtre)');
  RedrawStatus;
End;
{ ==================================================================== }
{ Boites : dessin commun                                                }
{ ==================================================================== }

Const
  PIC_W = 144; PIC_H = 176;
  LogoL : Array[0..6] Of String[5] = ('  ###', ' #   ', ' #   ', '#    ', ' #   ', ' #   ', '  ###');
  LogoR : Array[0..6] Of String[5] = ('###  ', '   # ', '   # ', '    #', '   # ', '   # ', '###  ');
  { dents de l'engrenage (centre des dents, rayon 46) }
  ToothX : Array[0..7] Of LongInt = (0, 33, 46, 33, 0, -33, -46, -33);
  ToothY : Array[0..7] Of LongInt = (-46, -33, 0, 33, 46, 33, 0, -33);
  { identificateurs des controles des boites }
  ID_DREM = 3;
  ID_OOS2 = 30; ID_OWIN = 31; ID_ODOS = 32; ID_ONOWARN = 34; ID_ONOCHK = 35; ID_OSTACK = 36; ID_OPAUSE = 40; ID_OINC = 41; ID_OERR = 42;
  ID_OOUT = 43; ID_OEXTRA = 45; ID_ORUSTC = 46; ID_ODEFS = 50; ID_ODEF = 47; ID_OHELP = 48; ID_OGRP = 49;
  ID_FTEXT = 50; ID_FREPL = 51; ID_FCASE = 52; ID_FWORD = 53; ID_FREP = 54; ID_FALL = 55;
  DM_PADD = 10;
  CM_PADDF = 412;
  CM_TGTMENU = 420;
  CM_MSGGO = 801; CM_MSGCLR = 802; CM_MSGCOPY = 803;

Procedure ABox(Hps, Hh, X1, Y1, X2, Y2, C : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  Rc[0] := X1; Rc[1] := Hh - Y2; Rc[2] := X2; Rc[3] := Hh - Y1;
  Dummy := WinFillRect(Hps, LongInt(@Rc), C);
End;

Procedure DlgText(Hps, Hh, X, Y : LongInt; S : String; Fg : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If S = '' Then Exit;
  PutZ(LongInt(@TxtBuf), S);
  Rc[0] := X; Rc[1] := Hh - Y - CHH; Rc[2] := X + Length(S) * CHW; Rc[3] := Hh - Y;
  Dummy := WinDrawText(Hps, Length(S), LongInt(@TxtBuf), LongInt(@Rc), Fg, CLR_PALEGRAY, 0);
End;

Procedure InfoLine(Hps, Hh, Y : LongInt; L, V : String);
Begin
  DlgText(Hps, Hh, 16, Y, L, CLR_BLACK);
  DlgText(Hps, Hh, 176, Y, V, CLR_DARKBLUE);
End;

{ accolade du logo (5 x 7 carres) }
Procedure LogoChar(Hps, Hh, X, Y, Px, C : LongInt; Ch : Char);
Var R, K : LongInt; S : String;
Begin
  For R := 0 To 6 Do
  Begin
    If Ch = '{' Then S := LogoL[R] Else S := LogoR[R];
    For K := 1 To 5 Do
      If S[K] = '#' Then ABox(Hps, Hh, X + (K - 1) * Px, Y + R * Px, X + K * Px, Y + (R + 1) * Px, C);
  End;
End;

Function ISqrt(N : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := 0;
  While (R + 1) * (R + 1) <= N Do Inc(R);
  ISqrt := R;
End;

{ disque plein de rayon R centre en (Cx, Cy), par bandes horizontales }
Procedure Disc(Hps, Hh, Cx, Cy, R, C : LongInt);
Var Dy, W : LongInt;
Begin
  Dy := -R;
  While Dy < R Do
  Begin
    W := ISqrt(R * R - (Dy + 1) * (Dy + 1));
    If Dy < 0 Then W := ISqrt(R * R - Dy * Dy);
    ABox(Hps, Hh, Cx - W, Cy + Dy, Cx + W, Cy + Dy + 2, C);
    Dy := Dy + 2;
  End;
End;

{ image de la boite A propos : un engrenage (le compilateur) qui entoure
  des accolades (le code), sur un panneau bleu, et une feuille de source
  coloree comme dans l'editeur ; dessin propre a OS2-Zero }
Procedure DrawPic(Hps, X, Y, Hh : LongInt);
Var K, Yy, C, Cx, Cy : LongInt;
Begin
  ABox(Hps, Hh, X, Y, X + PIC_W, Y + PIC_H, CLR_DARKBLUE);
  ABox(Hps, Hh, X, Y, X + PIC_W, Y + 2, CLR_BLUE);
  ABox(Hps, Hh, X, Y, X + 2, Y + PIC_H, CLR_BLUE);
  Cx := X + 72; Cy := Y + 58;
  { ombre, dents, couronne, moyeu }
  Disc(Hps, Hh, Cx + 3, Cy + 3, 40, CLR_BLACK);
  For K := 0 To 7 Do
    ABox(Hps, Hh, Cx + ToothX[K] - 7, Cy + ToothY[K] - 7, Cx + ToothX[K] + 7, Cy + ToothY[K] + 7, CLR_BROWN);
  Disc(Hps, Hh, Cx, Cy, 40, CLR_BROWN);
  Disc(Hps, Hh, Cx, Cy, 31, CLR_YELLOW);
  Disc(Hps, Hh, Cx, Cy, 27, CLR_PALEGRAY);
  LogoChar(Hps, Hh, Cx - 22, Cy - 14, 4, CLR_DARKBLUE, '{');
  LogoChar(Hps, Hh, Cx + 2, Cy - 14, 4, CLR_DARKBLUE, '}');
  { feuille de source : lignes colorees comme dans l'editeur }
  ABox(Hps, Hh, X + 20, Y + 116, X + 132, Y + 172, CLR_DARKGRAY);
  ABox(Hps, Hh, X + 16, Y + 112, X + 128, Y + 168, CLR_WHITE);
  For K := 0 To 4 Do
  Begin
    Yy := Y + 118 + K * 10;
    Case K Mod 4 Of
      0 : C := CLR_DARKBLUE;
      1 : C := CLR_RED;
      2 : C := CLR_DARKRED;
    Else
      C := CLR_DARKGREEN;
    End;
    ABox(Hps, Hh, X + 22 + (K Mod 3) * 8, Yy, X + 46 + (K Mod 3) * 8, Yy + 4, C);
    ABox(Hps, Hh, X + 52 + (K Mod 3) * 8, Yy, X + 84 + (K * 7) Mod 30, Yy + 4, CLR_BLACK);
  End;
End;

{ fermer une boite : la fenetre principale est activee AVANT la destruction ;
  si l'activation lui revenait par la destruction seule, PMWIN la donnerait
  sans WM_ACTIVATE et son titre resterait gris }
Const WM_REACTIVATE = $1015;            { message propre : cadre actif et repeint }

Procedure KillBox(Fr : LongInt);
Begin
  If Fr = 0 Then Exit;
  If Not TestMode Then Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
  Dummy := WinDestroyWindow(Fr);
  { la boite peut etre fermee depuis sa propre procedure (double-clic dans
    une liste) : PMWIN finit alors de traiter la souris apres nous ;
    l'activation est verifiee une fois ce traitement fini }
  If Not TestMode Then Dummy := WinPostMsg(Client, WM_REACTIVATE, 0, 0);
End;

{ boite centree (cadre a bordure de dialogue) ; Cl : zone client }
Function OpenBox(Cls, Title : String; Wd, Ht : LongInt; Var Cl : LongInt) : LongInt;
Var Fl, Fr, Sw, Sh : LongInt;
Begin
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
  Cl := 0;
  Fr := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z(Cls), Z2(Title), 0, 0, 0, LongInt(@Cl));
  If Fr <> 0 Then
  Begin
    Sw := WinQuerySysValue(HWND_DESKTOP, 20); Sh := WinQuerySysValue(HWND_DESKTOP, 21);
    Dummy := WinSetWindowPos(Fr, HWND_TOP, MaxI(0, (Sw - Wd) Div 2), MaxI(0, (Sh - Ht) Div 2), Wd, Ht,
                             SWP_SIZE Or SWP_MOVE Or SWP_SHOW Or SWP_ZORDER Or SWP_ACTIVATE);
    Dummy := WinSetActiveWindow(HWND_DESKTOP, Fr);
  End;
  OpenBox := Fr;
End;

Function MkButton(H, Id, X, Y, Wd : LongInt; S : String; Def : Boolean) : LongInt;
Var St : LongInt;
Begin
  St := WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON;
  If Def Then St := St Or BS_DEFAULT;
  MkButton := WinCreateWindow(H, WC_BUTTON, Z(S), St, X, Y, Wd, 26, H, HWND_TOP, Id, 0, 0);
End;

Function KeyDown(Mp1 : LongInt) : Boolean;
Begin
  KeyDown := ((Lo16(Mp1) And KC_KEYUP) = 0) And ((Lo16(Mp1) And KC_VIRTUALKEY) <> 0);
End;

{ ==================================================================== }
{ Boite Compilation (non modale) : progression lue dans ZRUSTC.PRG     }
{ ==================================================================== }

Function StepName(St : LongInt) : String;
Begin
  Case St Of
    0 : StepName := Acc('D^emarrage de RUSTC');
    1 : StepName := 'Lecture de la crate (modules)';
    2 : StepName := 'Analyse syntaxique';
    3 : StepName := Acc('Analyse s^emantique (types, emprunts)');
    4 : StepName := Acc('G^en^eration du code');
    5 : StepName := Acc('Biblioth^gques int^egr^ees');
    6 : StepName := Acc('^Ecriture de l''ex^ecutable');
    7 : StepName := Acc('Termin^e (r^eussi)');
    8 : StepName := Acc('Termin^e (erreurs)');
  Else
    StepName := Acc('^Etape ') + IStr(St);
  End;
End;

Function CompProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, Hh, Bw, Y, St, Ln, Tot, Pc, T, Fn, Nf, Er, Wr : LongInt; Rc : Array[0..3] Of LongInt; S : String;
Begin
  CompProc := 0;
  Case Msg Of
    WM_CREATE :
      Dummy := MkButton(H, ID_DCANCEL, 330, 8, 92, 'Annuler', True);
    WM_PAINT :
      Begin
        Hps := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
        Hh := Rc[3]; Bw := Rc[2];
        St := 0; Ln := 0; Tot := 0; Pc := 0; Fn := 0; Nf := 0; Er := 0; Wr := 0; S := '';
        If (PrgMem <> 0) And (RdL(PrgMem) <> 0) Then
        Begin
          St := RdL(PrgMem + 4); Ln := RdL(PrgMem + 8); Tot := RdL(PrgMem + 12);
          Pc := RdL(PrgMem + 16); Er := RdL(PrgMem + 20); Wr := RdL(PrgMem + 24);
          Fn := RdL(PrgMem + 28); Nf := RdL(PrgMem + 32);
          If RdB(PrgMem + 103) = 0 Then S := GetZ(PrgMem + 40);
        End;
        If S = '' Then S := CompFiles[1];
        If Nf <= 0 Then Nf := CompN;
        If Fn <= 0 Then Fn := 1;
        Y := 10;
        InfoLine(Hps, Hh, Y, 'Fichier :', NameOf(S) + ' (' + IStr(Fn) + '/' + IStr(Nf) + ')'); Y := Y + 20;
        InfoLine(Hps, Hh, Y, 'Cible :', TargetName(LastTarget)); Y := Y + 20;
        If CompKilled Then InfoLine(Hps, Hh, Y, Acc('^Etape :'), Acc('Arr^xt de RUSTC...'))
        Else InfoLine(Hps, Hh, Y, Acc('^Etape :'), StepName(St));
        Y := Y + 20;
        If Tot > 0 Then InfoLine(Hps, Hh, Y, 'Ligne :', NStr(Ln) + ' / ' + NStr(Tot))
        Else InfoLine(Hps, Hh, Y, 'Ligne :', NStr(Ln));
        Y := Y + 20;
        InfoLine(Hps, Hh, Y, 'Erreurs :', IStr(Er) + '    Avertissements : ' + IStr(Wr)); Y := Y + 20;
        T := KTicks - CompT0;
        InfoLine(Hps, Hh, Y, Acc('Dur^ee :'), SecStr(T)); Y := Y + 26;
        { barre de progression (pourcentage global de RUSTC) }
        If Pc < 0 Then Pc := 0;
        If Pc > 100 Then Pc := 100;
        Rc[0] := 16; Rc[2] := Bw - 16; Rc[3] := Hh - Y; Rc[1] := Rc[3] - 18;
        Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_DARKGRAY);
        Rc[0] := 17; Rc[1] := Rc[1] + 1; Rc[3] := Rc[3] - 1; Rc[2] := Bw - 17;
        Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_WHITE);
        Rc[2] := 17 + ((Bw - 34) * Pc) Div 100;
        If Rc[2] > Rc[0] Then Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_DARKBLUE);
        Y := Y + 22;
        DlgText(Hps, Hh, 16, Y, IStr(Pc) + ' %', CLR_BLACK);
        Y := Y + 22;
        DlgText(Hps, Hh, 16, Y, Acc('La souris et le bureau restent disponibles.'), CLR_DARKGRAY);
        Dummy := WinEndPaint(Hps);
      End;
    { Annuler, Echap ou fermeture : arreter RUSTC ; sinon la boite se ferme
      d'elle-meme a la fin }
    WM_COMMAND, WM_CLOSE : CompileAbort;
    WM_CHAR :
      If KeyDown(Mp1) And (Hi16(Mp2) = VK_ESC) Then CompileAbort
      Else CompProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  Else
    CompProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Procedure CompBoxOpen;
Begin
  If TestMode Then Exit;
  If CompFr <> 0 Then Dummy := WinDestroyWindow(CompFr);
  CompFr := OpenBox('RDCOMP', KindName(RunKind) + ' (RUSTC)', 440, 262, CompCl);
  CompPrevAct := CompFr;
End;

Procedure CompBoxClose;
Begin
  KillBox(CompFr);
  CompFr := 0; CompCl := 0;
  If Not TestMode Then
  Begin
    Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
    Dummy := WinSetFocus(HWND_DESKTOP, Client);
  End;
End;

{ ==================================================================== }
{ Information et A propos                                               }
{ ==================================================================== }

Function InfoProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, Hh, Y, W, K, N : LongInt; Rc : Array[0..3] Of LongInt; S, T : String;
Begin
  InfoProc := 0;
  Case Msg Of
    WM_CREATE : Dummy := MkButton(H, ID_DOK, 210, 8, 84, 'OK', True);
    WM_PAINT :
      Begin
        Hps := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
        Hh := Rc[3];
        Y := 12;
        W := SrcWin;
        If Not LastDone Then
        Begin
          DlgText(Hps, Hh, 16, Y, Acc('Aucune compilation depuis le d^emarrage.'), CLR_BLACK);
          Y := Y + 26;
          If W >= 0 Then
          Begin
            InfoLine(Hps, Hh, Y, 'Source :', DocTitle(W)); Y := Y + 20;
            InfoLine(Hps, Hh, Y, 'Lignes :', NStr(Wins[W].NLines)); Y := Y + 20;
          End;
          InfoLine(Hps, Hh, Y, 'Cible :', TargetName(Target)); Y := Y + 20;
          S := FindRustc;
          If S = '' Then S := Acc('RUSTC.EXE introuvable');
          InfoLine(Hps, Hh, Y, 'Compilateur :', S); Y := Y + 28;
          DlgText(Hps, Hh, 16, Y, Acc('F9 compile, Maj+F9 v^erifie la syntaxe, Ctrl+F9 ex^ecute.'), CLR_DARKGRAY);
        End
        Else
        Begin
          If LastOk Then S := Acc('r^eussie') Else S := Acc('^echou^ee');
          InfoLine(Hps, Hh, Y, KindName(LastKind) + ' :', S); Y := Y + 20;
          S := NameOf(CompFiles[1]);
          If CompN > 1 Then S := S + ' + ' + IStr(CompN - 1) + ' module(s)';
          InfoLine(Hps, Hh, Y, 'Racine :', S); Y := Y + 20;
          InfoLine(Hps, Hh, Y, 'Lignes :', NStr(LastLines)); Y := Y + 20;
          InfoLine(Hps, Hh, Y, 'Cible :', TargetName(LastTarget)); Y := Y + 20;
          If LastKind = RK_COMPILE Then
          Begin
            If Length(LastExe) > 40 Then InfoLine(Hps, Hh, Y, 'Programme :', '...' + Copy(LastExe, Length(LastExe) - 36, 37))
            Else InfoLine(Hps, Hh, Y, 'Programme :', LastExe); Y := Y + 20;
            If LastOk Then S := NStr(LastSize) + ' octets' Else S := '-';
            InfoLine(Hps, Hh, Y, 'Taille :', S); Y := Y + 20;
          End;
          InfoLine(Hps, Hh, Y, 'Erreurs :', IStr(LastErrs) + '    Avertissements : ' + IStr(LastWarns)); Y := Y + 20;
          InfoLine(Hps, Hh, Y, Acc('Dur^ee :'), SecStr(LastTime)); Y := Y + 20;
          InfoLine(Hps, Hh, Y, 'Code de sortie :', IStr(LastCode)); Y := Y + 26;
          DlgText(Hps, Hh, 16, Y, Acc('Ligne de commande :'), CLR_BLACK); Y := Y + 18;
          { coupee aux espaces, 58 caracteres par ligne, 4 lignes au plus }
          T := LastCmd;
          For K := 1 To 4 Do
            If T <> '' Then
            Begin
              N := Length(T);
              If N > 58 Then
              Begin
                N := 58;
                While (N > 20) And (T[N + 1] <> ' ') Do Dec(N);
                If N = 20 Then N := 58;
              End;
              DlgText(Hps, Hh, 16, Y, Copy(T, 1, N), CLR_DARKBLUE); Y := Y + 16;
              Delete(T, 1, N);
              While (T <> '') And (T[1] = ' ') Do Delete(T, 1, 1);
            End;
        End;
        Dummy := WinEndPaint(Hps);
      End;
    WM_COMMAND, WM_CLOSE :
      If InfoFr <> 0 Then
      Begin
        KillBox(InfoFr);
        InfoFr := 0;
        Dummy := WinSetFocus(HWND_DESKTOP, Client);
      End;
    WM_CHAR :
      If KeyDown(Mp1) And ((Hi16(Mp2) = VK_ESC) Or (Hi16(Mp2) = VK_ENTER) Or (Hi16(Mp2) = VK_NEWLINE)) Then
        InfoProc := WinSendMsg(H, WM_COMMAND, ID_DOK, 0)
      Else InfoProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  Else
    InfoProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Function AboutProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, Hh, X : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  AboutProc := 0;
  Case Msg Of
    WM_CREATE : Dummy := MkButton(H, ID_DOK, 350, 10, 90, 'OK', True);
    WM_PAINT :
      Begin
        Hps := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
        Hh := Rc[3];
        ABox(Hps, Hh, 10, 10, 14 + PIC_W + 2, 14 + PIC_H + 2, CLR_DARKGRAY);
        DrawPic(Hps, 12, 12, Hh);
        X := 176;
        DlgText(Hps, Hh, X, 14, PRODUCT, CLR_DARKBLUE);
        DlgText(Hps, Hh, X, 32, 'Version ' + VERSION, CLR_BLACK);
        DlgText(Hps, Hh, X, 54, Acc('Environnement de d^eveloppement'), CLR_BLACK);
        DlgText(Hps, Hh, X, 72, 'Rust pour OS2-Zero (RUSTC).', CLR_BLACK);
        DlgText(Hps, Hh, X, 96, Acc('Rust : programmes OS/2,'), CLR_DARKRED);
        DlgText(Hps, Hh, X, 114, 'Windows (PE) et DOS (MZ).', CLR_DARKRED);
        DlgText(Hps, Hh, X, 132, Acc('Projets Cargo, modules, MDI.'), CLR_DARKRED);
        DlgText(Hps, Hh, X, 156, 'Auteur : Sylvain Maltais', CLR_BLACK);
        DlgText(Hps, Hh, X, 174, 'Date : 2026        Licence : MIT', CLR_BLACK);
        Dummy := WinEndPaint(Hps);
      End;
    WM_COMMAND, WM_CLOSE :
      If AboutFr <> 0 Then
      Begin
        KillBox(AboutFr);
        AboutFr := 0;
        Dummy := WinSetFocus(HWND_DESKTOP, Client);
      End;
    WM_CHAR :
      If KeyDown(Mp1) And ((Hi16(Mp2) = VK_ESC) Or (Hi16(Mp2) = VK_ENTER) Or (Hi16(Mp2) = VK_NEWLINE)) Then
        AboutProc := WinSendMsg(H, WM_COMMAND, ID_DOK, 0)
      Else AboutProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  Else
    AboutProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Procedure ShowInfo;
Var Cl : LongInt;
Begin
  If InfoFr <> 0 Then Dummy := WinDestroyWindow(InfoFr);
  InfoFr := OpenBox('RDINFO', 'Information', 500, 360, Cl);
  If Cl <> 0 Then Dummy := WinSetFocus(HWND_DESKTOP, WinWindowFromID(Cl, ID_DOK));
End;

Procedure ShowAbout;
Var Cl : LongInt;
Begin
  If AboutFr <> 0 Then Dummy := WinDestroyWindow(AboutFr);
  AboutFr := OpenBox('RDABOUT', Acc('A propos de ') + PRODUCT, 470, 254, Cl);
  If Cl <> 0 Then Dummy := WinSetFocus(HWND_DESKTOP, WinWindowFromID(Cl, ID_DOK));
End;

{ ==================================================================== }
{ Modeles, aide et reference du langage                                 }
{ ==================================================================== }
{ TplText : une ligne '@' + nom commence un modele ; dans un modele, une
  ligne '%' + CHEMIN commence un fichier (modele a plusieurs fichiers :
  un projet Cargo, ecrit sur le disque dans le repertoire courant, avec
  ses sous-repertoires) et '%=' + CHEMIN nomme le projet (Cargo.toml) qui
  les reunit et qui est ensuite ouvert. HlpText : une ligne '@' + nom
  commence une section de l'aide (accents : notation de Acc ; "^^" donne
  "^") ; une ligne qui commence par "<nom>" est la cible de F1 sur nom. }

Const
  TPL_LINES = 328;
  TplText : Array[1..TPL_LINES] Of String[120] = (
    '@~Programme console',
    '// Programme console Rust : variables, boucles, vecteurs et fonctions',
    '',
    'fn carre(x: i32) -> i32 {',
    '    x * x',
    '}',
    '',
    'fn main() {',
    '    let nom = "OS2-Zero";',
    '    println!("Bonjour, {} !", nom);',
    '',
    '    let mut total = 0;',
    '    for i in 1..=5 {',
    '        println!("{} x {} = {}", i, i, carre(i));',
    '        total += carre(i);',
    '    }',
    '    println!("Somme des carres : {}", total);',
    '',
    '    let mots = vec!["un", "deux", "trois"];',
    '    for (n, m) in mots.iter().enumerate() {',
    '        println!("{} : {}", n + 1, m);',
    '    }',
    '}',
    '@~Structure et impl (m^ethodes, Display)',
    '// Structure Compte : champs, methodes, constructeur et affichage',
    'use std::fmt;',
    '',
    'struct Compte {',
    '    titulaire: String,',
    '    solde: f64,',
    '}',
    '',
    'impl Compte {',
    '    fn new(titulaire: &str, solde: f64) -> Compte {',
    '        Compte { titulaire: titulaire.to_string(), solde }',
    '    }',
    '',
    '    fn deposer(&mut self, montant: f64) {',
    '        self.solde += montant;',
    '    }',
    '',
    '    fn retirer(&mut self, montant: f64) -> bool {',
    '        if montant > self.solde {',
    '            return false;',
    '        }',
    '        self.solde -= montant;',
    '        true',
    '    }',
    '}',
    '',
    'impl fmt::Display for Compte {',
    '    fn fmt(&self, f: &mut fmt::Formatter) -> fmt::Result {',
    '        write!(f, "{} : {:.2} $", self.titulaire, self.solde)',
    '    }',
    '}',
    '',
    'fn main() {',
    '    let mut c = Compte::new("Sylvain", 100.0);',
    '    c.deposer(50.0);',
    '    if !c.retirer(500.0) {',
    '        println!("Retrait refuse : solde insuffisant");',
    '    }',
    '    println!("{}", c);',
    '}',
    '@~Trait et g^en^eriques',
    '// Trait Forme, deux implementations, fonction generique et objets dyn',
    'trait Forme {',
    '    fn aire(&self) -> f64;',
    '    fn nom(&self) -> String {',
    '        String::from("forme")',
    '    }',
    '}',
    '',
    'struct Cercle {',
    '    rayon: f64,',
    '}',
    '',
    'struct Rectangle {',
    '    largeur: f64,',
    '    hauteur: f64,',
    '}',
    '',
    'impl Forme for Cercle {',
    '    fn aire(&self) -> f64 {',
    '        3.14159 * self.rayon * self.rayon',
    '    }',
    '    fn nom(&self) -> String {',
    '        String::from("cercle")',
    '    }',
    '}',
    '',
    'impl Forme for Rectangle {',
    '    fn aire(&self) -> f64 {',
    '        self.largeur * self.hauteur',
    '    }',
    '}',
    '',
    'fn decrire<T: Forme>(f: &T) {',
    '    println!("{} : aire {:.2}", f.nom(), f.aire());',
    '}',
    '',
    'fn plus_grand<T: PartialOrd + Copy>(a: T, b: T) -> T {',
    '    if a > b { a } else { b }',
    '}',
    '',
    'fn main() {',
    '    decrire(&Cercle { rayon: 2.0 });',
    '    let formes: Vec<Box<dyn Forme>> = vec![',
    '        Box::new(Cercle { rayon: 1.0 }),',
    '        Box::new(Rectangle { largeur: 3.0, hauteur: 4.0 }),',
    '    ];',
    '    let total: f64 = formes.iter().map(|f| f.aire()).sum();',
    '    println!("Aire totale : {:.2}", total);',
    '    println!("Plus grand : {}", plus_grand(7, 12));',
    '}',
    '@E~num et match (Option, if let)',
    '// Enum avec donnees, match exhaustif, Option et if let',
    '#[derive(Debug, Clone, PartialEq)]',
    'enum Commande {',
    '    Avancer(u32),',
    '    Tourner { degres: i32 },',
    '    Arreter,',
    '}',
    '',
    'fn executer(c: &Commande) -> String {',
    '    match c {',
    '        Commande::Avancer(0) => String::from("rien a faire"),',
    '        Commande::Avancer(n) => format!("avancer de {} pas", n),',
    '        Commande::Tourner { degres } if *degres < 0 => format!("tourner a gauche de {}", -degres),',
    '        Commande::Tourner { degres } => format!("tourner a droite de {}", degres),',
    '        Commande::Arreter => String::from("arret"),',
    '    }',
    '}',
    '',
    'fn premiere_rotation(liste: &[Commande]) -> Option<i32> {',
    '    for c in liste {',
    '        if let Commande::Tourner { degres } = c {',
    '            return Some(*degres);',
    '        }',
    '    }',
    '    None',
    '}',
    '',
    'fn main() {',
    '    let programme = vec![Commande::Avancer(3), Commande::Tourner { degres: -90 }, Commande::Arreter];',
    '    for c in &programme {',
    '        println!("{:?} -> {}", c, executer(c));',
    '    }',
    '    match premiere_rotation(&programme) {',
    '        Some(d) => println!("Premiere rotation : {} degres", d),',
    '        None => println!("Aucune rotation"),',
    '    }',
    '}',
    '@~Gestion des erreurs (Result et ?)',
    '// Result, operateur ?, type d''erreur propre et conversion',
    'use std::fmt;',
    '',
    '#[derive(Debug)]',
    'enum ErreurCalcul {',
    '    Lecture(String),',
    '    DivisionParZero,',
    '}',
    '',
    'impl fmt::Display for ErreurCalcul {',
    '    fn fmt(&self, f: &mut fmt::Formatter) -> fmt::Result {',
    '        match self {',
    '            ErreurCalcul::Lecture(t) => write!(f, "nombre invalide : ''{}''", t),',
    '            ErreurCalcul::DivisionParZero => write!(f, "division par zero"),',
    '        }',
    '    }',
    '}',
    '',
    'fn lire(t: &str) -> Result<i64, ErreurCalcul> {',
    '    t.trim().parse::<i64>().map_err(|_| ErreurCalcul::Lecture(t.to_string()))',
    '}',
    '',
    'fn diviser(a: &str, b: &str) -> Result<i64, ErreurCalcul> {',
    '    let x = lire(a)?;',
    '    let y = lire(b)?;',
    '    if y == 0 {',
    '        return Err(ErreurCalcul::DivisionParZero);',
    '    }',
    '    Ok(x / y)',
    '}',
    '',
    'fn main() {',
    '    let essais = [("84", "2"), ("10", "0"), ("abc", "3")];',
    '    for (a, b) in essais.iter() {',
    '        match diviser(a, b) {',
    '            Ok(r) => println!("{} / {} = {}", a, b, r),',
    '            Err(e) => println!("{} / {} : erreur, {}", a, b, e),',
    '        }',
    '    }',
    '}',
    '@~It^erateurs, closures et HashMap',
    '// Iterateurs (map, filter, fold), closures et HashMap',
    'use std::collections::HashMap;',
    '',
    'fn main() {',
    '    let nombres: Vec<i32> = (1..=10).collect();',
    '    let pairs: Vec<i32> = nombres.iter().filter(|n| *n % 2 == 0).cloned().collect();',
    '    let somme = nombres.iter().fold(0, |acc, n| acc + n);',
    '    println!("Pairs : {:?}", pairs);',
    '    println!("Somme : {}", somme);',
    '',
    '    let facteur = 3;',
    '    let fois = |x: i32| x * facteur;',
    '    println!("7 x {} = {}", facteur, fois(7));',
    '',
    '    let texte = "le chat et le chien et le loup";',
    '    let mut compte: HashMap<&str, u32> = HashMap::new();',
    '    for mot in texte.split_whitespace() {',
    '        *compte.entry(mot).or_insert(0) += 1;',
    '    }',
    '    let mut cles: Vec<_> = compte.keys().collect();',
    '    cles.sort();',
    '    for k in cles {',
    '        println!("{:8} {}", k, compte[k]);',
    '    }',
    '}',
    '@Tests ~unitaires (#[cfg(test)])',
    '// Fonctions et leurs tests unitaires (#[test]) dans un module de tests',
    'pub fn pgcd(a: u64, b: u64) -> u64 {',
    '    if b == 0 { a } else { pgcd(b, a % b) }',
    '}',
    '',
    'pub fn est_premier(n: u32) -> bool {',
    '    if n < 2 {',
    '        return false;',
    '    }',
    '    let mut d = 2;',
    '    while d * d <= n {',
    '        if n % d == 0 {',
    '            return false;',
    '        }',
    '        d += 1;',
    '    }',
    '    true',
    '}',
    '',
    'fn main() {',
    '    println!("pgcd(84, 36) = {}", pgcd(84, 36));',
    '    let premiers: Vec<u32> = (1..30).filter(|n| est_premier(*n)).collect();',
    '    println!("Premiers : {:?}", premiers);',
    '}',
    '',
    '#[cfg(test)]',
    'mod tests {',
    '    use super::*;',
    '',
    '    #[test]',
    '    fn test_pgcd() {',
    '        assert_eq!(pgcd(84, 36), 12);',
    '        assert_eq!(pgcd(7, 0), 7);',
    '    }',
    '',
    '    #[test]',
    '    fn test_premier() {',
    '        assert!(est_premier(13));',
    '        assert!(!est_premier(15));',
    '    }',
    '}',
    '@Projet ~Cargo ^a plusieurs modules',
    '%FORMES\CARGO.TOML',
    '[package]',
    'name = "formes"',
    'version = "0.1.0"',
    'edition = "2021"',
    '',
    '[dependencies]',
    '%FORMES\SRC\MAIN.RS',
    '// Projet Cargo "formes" : la racine declare les modules geom et rapport',
    'mod geom;',
    'mod rapport;',
    '',
    'use geom::{Point, Triangle};',
    '',
    'fn main() {',
    '    let t = Triangle::new(Point::new(0.0, 0.0), Point::new(4.0, 0.0), Point::new(0.0, 3.0));',
    '    rapport::afficher(&t);',
    '}',
    '%FORMES\SRC\GEOM.RS',
    '// Module geom : points et triangles',
    '#[derive(Debug, Clone, Copy)]',
    'pub struct Point {',
    '    pub x: f64,',
    '    pub y: f64,',
    '}',
    '',
    'impl Point {',
    '    pub fn new(x: f64, y: f64) -> Point {',
    '        Point { x, y }',
    '    }',
    '',
    '    pub fn distance(&self, autre: &Point) -> f64 {',
    '        ((self.x - autre.x).powi(2) + (self.y - autre.y).powi(2)).sqrt()',
    '    }',
    '}',
    '',
    'pub struct Triangle {',
    '    pub a: Point,',
    '    pub b: Point,',
    '    pub c: Point,',
    '}',
    '',
    'impl Triangle {',
    '    pub fn new(a: Point, b: Point, c: Point) -> Triangle {',
    '        Triangle { a, b, c }',
    '    }',
    '',
    '    pub fn perimetre(&self) -> f64 {',
    '        self.a.distance(&self.b) + self.b.distance(&self.c) + self.c.distance(&self.a)',
    '    }',
    '',
    '    pub fn aire(&self) -> f64 {',
    '        ((self.b.x - self.a.x) * (self.c.y - self.a.y) - (self.c.x - self.a.x) * (self.b.y - self.a.y)).abs() / 2.0',
    '    }',
    '}',
    '%FORMES\SRC\RAPPORT.RS',
    '// Module rapport : affichage des resultats',
    'use crate::geom::Triangle;',
    '',
    'pub fn afficher(t: &Triangle) {',
    '    println!("Triangle {:?} {:?} {:?}", t.a, t.b, t.c);',
    '    println!("  perimetre : {:.2}", t.perimetre());',
    '    println!("  aire      : {:.2}", t.aire());',
    '}',
    '%=FORMES\CARGO.TOML');

  HLP_LINES = 340;
  HlpText : Array[1..HLP_LINES] Of String[90] = (
    '@AIDE',
    'Rust Developer - aide',
    '=====================',
    '',
    'L''environnement compile vos programmes Rust avec le compilateur RUSTC',
    '(RUSTC.EXE, cherch^e dans le chemin des Options, ^a c^ot^e de RUSTDEV.EXE,',
    'dans C:\ puis dans le PATH) et ex^ecute le programme produit. Tout le reste',
    '(^editeur, projets, navigation, aide) est dans RUSTDEV.EXE.',
    '',
    'Fen^xtres (MDI)',
    '  Plusieurs sources ouverts ^a la fois, chacun dans sa fen^xtre (barre de',
    '  titre : fermer ^a gauche, agrandir ^a droite ; coin bas droit : taille).',
    '  Fen^xtre : Cascade, Mosa^tque, Suivante (F6), Liste (Alt+0), Fermer tout.',
    '  La fen^xtre Messages re^coit les diagnostics de RUSTC : double clic ou',
    '  Entr^ee sur une ligne -> le fichier s''ouvre ^a la ligne et ^a la colonne ;',
    '  les lignes "= aide:" suivent leur erreur. Erreurs en rouge,',
    '  avertissements en brun, aides en cyan ; F8 / Maj+F8 : diagnostic',
    '  suivant / pr^ec^edent.',
    '',
    'Fichiers Rust',
    '  .RS : sources. Un programme (une crate) part de son fichier racine,',
    '  celui qui contient fn main ; chaque "mod nom;" y d^esigne nom.rs ou',
    '  nom\mod.rs, lus par RUSTC. F9 sur un module compile sa racine (le',
    '  fichier qui le d^eclare, sinon main.rs du r^epertoire ou du r^epertoire',
    '  parent).',
    '',
    'Compilation (menu Compiler)',
    '  F9 compile la racine du fichier actif, ou le programme choisi du projet.',
    '  Compiler tout : chaque programme du projet (src\main.rs, src\bin\*.rs,',
    '  [[bin]]), sinon chaque racine ouverte, l''un apr^gs l''autre. Maj+F9',
    '  v^erifie la syntaxe et les types (/SYNTAX). Les sources modifi^es sont',
    '  enregistr^es avant. RUSTC travaille en arri^gre-plan : la bo^ite',
    '  Compilation montre l''^etape, la ligne et la progression ; Annuler (ou',
    '  ^Echap) arr^xte RUSTC. Compiler, Information : r^esultat, code de sortie et',
    '  ligne de commande exacte.',
    '',
    'Ex^ecution (menu Ex^ecuter)',
    '  Ctrl+F9 ex^ecute le programme (compil^e d''abord si un source a chang^e)',
    '  dans une session OS/2 en fen^xtre, avec une pause ^a la fin ; Param^gtres',
    '  d''ex^ecution. Un panic ("thread ''main'' panicked at fichier.rs:l:c") est',
    '  relev^e sur l''^ecran du programme et report^e dans la fen^xtre Messages,',
    '  avec sa position et son message ; le code de sortie (101 pour un panic)',
    '  aussi. Cible (Projet, Cible) OS/2, Windows (PE) ou DOS (MZ) : les',
    '  trois s''ex^ecutent sous OS2-Zero (DOS : machine virtuelle DOS).',
    '',
    'Projets',
    '  Cargo.toml : un vrai projet Cargo ([package] name, version, edition ;',
    '  [[bin]] name, path ; [lib] ; [dependencies] list^ees mais non prises en',
    '  charge). Projet, Programme choisit le programme compil^e par F9.',
    '  L''ex^ecutable va dans target\debug (target\release avec -O). Projet,',
    '  Nouveau projet Cargo cr^ee Cargo.toml et src\main.rs (comme cargo new).',
    '  .RSP : projet propre ^a Rust Developer (fichier texte : Nom=, Cible=,',
    '  Edition=, Racine=, Sortie=, Inclure=, Definir=, Fichier=).',
    '  Voir Aide, Projets Cargo et .RSP.',
    '',
    '^Edition',
    '  Ctrl+Z annuler, Ctrl+Y r^etablir, Ctrl+X/C/V presse-papiers, Ctrl+A tout',
    '  s^electionner, Ctrl+K commenter (//), Ctrl+U d^ecommenter, Tab / Maj+Tab',
    '  indenter / d^esindenter la s^election, Ins : insertion / refrappe.',
    '  Retrait automatique : Entr^ee apr^gs {, ( ou [ ajoute un niveau (entre',
    '  { et }, la fermante descend d''une ligne) ; apr^gs "=>" d''un bras de',
    '  match, un niveau ; la virgule qui finit ce bras revient au retrait du',
    '  bras. }, ) ou ] tap^e en d^ebut de ligne s''aligne sur son ouvrant.',
    '  L''accolade, la parenth^gse ou le crochet sous le curseur et son',
    '  correspondant sont surlign^es ; Ctrl+B y va.',
    '',
    'Coloration',
    '  Mots-clefs en bleu fonc^e, types primitifs (i32, f64, bool, str...) en',
    '  bleu, types et traits de std (Vec, String, Option, Result...) en cyan,',
    '  macros (println!, vec!...) en rouge, attributs #[...] en brun, dur^ees de',
    '  vie (''a) en gris, cha^ines (aussi r#"..."#, b"...") en rouge fonc^e et',
    '  leurs ^echappements (\n, \u{E9}) en rose, nombres (1_000, 0xFF, 10u8,',
    '  1e-3f64) en violet ; commentaires (//, ///, //!, /* */) en vert.',
    '',
    'Navigation (menu Recherche)',
    '  Ctrl+L structure du fichier : mod, use, struct, enum, trait, impl (aussi',
    '  impl Trait for Type), fn et m^ethodes, const, static, type, macro_rules ;',
    '  Entr^ee va ^a la ligne. F12 aller ^a la d^efinition de l''identificateur',
    '  sous le curseur (dans les fichiers ouverts et les modules du projet) ;',
    '  sur "mod nom;", F12 ouvre nom.rs (ou nom\mod.rs). F1 : aide de l''^el^ement',
    '  de std ou de la macro sous le curseur. Ctrl+F rechercher, F3 suivant,',
    '  Ctrl+H remplacer, Ctrl+G aller ^a la ligne.',
    '',
    'Fichiers',
    '  Ctrl+N nouveau, Fichier, Nouveau ^a partir d''un mod^gle (programme,',
    '  structure et impl, trait et g^en^eriques, enum et match, Result et ?,',
    '  it^erateurs, tests, projet Cargo ^a plusieurs modules), Exemples... (les',
    '  programmes de C:\RUST), Ctrl+O ouvrir, F2 enregistrer, Alt+F3 fermer,',
    '  fichiers r^ecents dans le menu Fichier, Alt+X quitter. Les r^eglages sont',
    '  gard^es dans RUSTDEV.INI.',
    '',
    'Encodage (Fichier, Encodage)',
    '  Un source en UTF-8 (marque EF BB BF, ou suites UTF-8 valides) est montr^e',
    '  en page 850 : accents et cadres. La ligne d''^etat dit UTF-8, UTF-8 BOM',
    '  ou Page 850. A l''enregistrement, une ligne non modifi^ee est recopi^ee',
    '  telle quelle, et dans une ligne modifi^ee seul l''endroit chang^e est',
    '  r^e^ecrit : un caract^gre absent de la page 850 (montr^e par ? ou un',
    '  signe proche) qu''on n''a pas touch^e reste dans le fichier. S''il devait',
    '  se perdre (ligne effac^ee...), une bo^ite le demande avant. Fichier,',
    '  Encodage : UTF-8, UTF-8 avec BOM ou page 850 pour l''enregistrement ;',
    '  Rouvrir en UTF-8 ou en page 850 relit le fichier dans cet encodage.',
    '',
    'Explorateur (Fichier, Ouvrir un dossier)',
    '  L''arbre du dossier est dans la fen^xtre Explorateur, ^a gauche (sans .git ;',
    '  dossiers d''abord ; ic^one RS : sources .rs, Cargo.toml et .RSP). Double-clic',
    '  ou Entr^ee : ouvrir le fichier (Cargo.toml ou .RSP : le projet), ou d^eplier',
    '  ou replier le dossier (fl^gches droite et gauche aussi). Le dossier devient',
    '  le r^epertoire de travail et va dans Fichier, Dossiers r^ecents. Fermer le',
    '  dossier, ou la case de fermeture de la fen^xtre Explorateur, le referme.',
    '',
    'T^el^echarger un projet',
    '  Fichier, T^el^echarger un projet ouvre la bo^ite T^el^echarger des projets :',
    '  les d^ep^ots Git ^a t^el^echarger, avec leur adresse et leur dossier de',
    '  destination. corail-Brown (gwbasic.rs, un interpr^gte GW-BASIC ^ecrit en',
    '  Rust, en un seul fichier) y est d^ej^a : C:\SOURCE\corail-Brown.',
    '  - T^el^echarger : GIT.EXE clone adresse dossier, sans bloquer le bureau ;',
    '  un d^ep^ot d^ej^a t^el^echarg^e est mis ^a jour (git pull). La sortie de git',
    '  va dans la fen^xtre Messages, puis le dossier s''ouvre dans l''explorateur.',
    '  - Ajouter..., Modifier... : nom, adresse du d^ep^ot Git et dossier de',
    '  destination (par d^efaut C:\SOURCE\nom).',
    '  - Supprimer : retire le projet de la liste, sans effacer de fichier.',
    '  La liste est gard^ee dans RUSTDEV.INI. Derri^gre un proxy : SET',
    '  HTTPS_PROXY=http://h^ote:port dans CONFIG.SYS.',
    '',
    'Ligne de commande',
    '  RUSTDEV [fichier.rs | Cargo.toml | r^epertoire | projet.rsp]',
    '  RUSTDEV /TEST : essais internes (sans fen^xtre, sur COM1).',
    '@LANG',
    'Le langage Rust - r^esum^e',
    '=========================',
    '',
    'Variables et types',
    '  let x = 5;                    immuable (par d^efaut)',
    '  let mut n: u32 = 0;           modifiable, type explicite',
    '  const MAX: usize = 100;       constante     static NOM: &str = "x";',
    '  Entiers i8 i16 i32 i64 i128 isize, u8 ... u128 usize ; f32 f64 ; bool ;',
    '  char (Unicode) ; &str (tranche de cha^ine) ; String (cha^ine poss^ed^ee).',
    '  Tuples (i32, f64), tableaux [i32; 4], tranches &[T].',
    '  Litt^eraux : 1_000_000  0xFF  0o17  0b1010  10u8  2.5e3f64  b''A''  ''x''',
    '  "texte\n"  r"brut"  r#"avec "guillemets""#  b"octets"',
    '',
    'Fonctions',
    '  fn somme(a: i32, b: i32) -> i32 { a + b }   (la derni^gre expression,',
    '  sans point-virgule, est la valeur rendue ; return pour sortir avant)',
    '',
    'Contr^ole',
    '  if x > 0 { ... } else if x < 0 { ... } else { ... }   (une expression)',
    '  loop { ... break valeur; }   while n > 0 { ... }   for i in 0..10 { }',
    '  for (i, v) in v.iter().enumerate() { }',
    '  ''externe: loop { break ''externe; }',
    '  match valeur {',
    '      0 => "z^ero",',
    '      1 | 2 => "petit",',
    '      3..=9 => "moyen",',
    '      n if n < 0 => "n^egatif",',
    '      _ => "grand",',
    '  }',
    '  if let Some(v) = option { ... }     while let Some(x) = pile.pop() { }',
    '',
    'Propri^et^e et emprunts',
    '  Chaque valeur a un seul propri^etaire ; l''affectation d^eplace (move) les',
    '  types non Copy. &x emprunte en lecture (plusieurs ^a la fois), &mut x en',
    '  ^ecriture (un seul). Dur^ees de vie : fn plus_long<''a>(a: &''a str,',
    '  b: &''a str) -> &''a str. .clone() copie explicitement.',
    '',
    'Structures, enums, impl',
    '  struct Point { x: f64, y: f64 }        struct Metres(f64);',
    '  enum Forme { Cercle(f64), Carre { cote: f64 }, Vide }',
    '  impl Point { fn new(x: f64, y: f64) -> Self { Point { x, y } }',
    '               fn norme(&self) -> f64 { ... } }',
    '  #[derive(Debug, Clone, Copy, PartialEq)] devant struct ou enum.',
    '',
    'Traits et g^en^eriques',
    '  trait Aire { fn aire(&self) -> f64; }',
    '  impl Aire for Point { fn aire(&self) -> f64 { 0.0 } }',
    '  fn plus_grand<T: PartialOrd>(a: T, b: T) -> T   where T: Display',
    '  Box<dyn Aire> : objet de trait ; impl Trait en argument ou en retour.',
    '',
    'Erreurs',
    '  Result<T, E> : Ok(v) ou Err(e) ; Option<T> : Some(v) ou None.',
    '  fichier()?  rend l''erreur ^a l''appelant ; .unwrap(), .expect("msg") :',
    '  panic si erreur ; panic!("message") arr^xte le programme (code 101).',
    '',
    'Modules',
    '  mod geom;            le module est dans geom.rs (ou geom\mod.rs)',
    '  mod outils { pub fn f() {} }        module en ligne',
    '  use std::collections::HashMap;  use crate::geom::Point;  pub, pub(crate)',
    '',
    'Closures et it^erateurs',
    '  let double = |x| x * 2;    move || { ... }',
    '  v.iter().map(|x| x * 2).filter(|x| *x > 4).collect::<Vec<_>>()',
    '',
    'Attributs',
    '  #[derive(...)] #[test] #[cfg(test)] #[allow(dead_code)] #![allow(...)]',
    '@STD',
    'Biblioth^gque standard (std) int^egr^ee ^a RUSTC',
    '============================================',
    '',
    'F1 sur un nom ouvre cette page ^a sa ligne. Les biblioth^gques de base sont',
    'int^egr^ees ^a RUSTC (pas de crates externes).',
    '',
    '<Option>  Option<T> : Some(v) ou None ; is_some, is_none, unwrap, expect,',
    '  unwrap_or, unwrap_or_else, map, and_then, ok_or, take, as_ref.',
    '<Result>  Result<T, E> : Ok(v) ou Err(e) ; is_ok, is_err, unwrap, expect,',
    '  unwrap_or, map, map_err, and_then, ok, err ; l''op^erateur ? propage Err.',
    '<String>  String : cha^ine UTF-8 poss^ed^ee ; new, from, with_capacity, push,',
    '  push_str, len, is_empty, as_str, to_uppercase, to_lowercase, trim,',
    '  split, split_whitespace, lines, chars, bytes, contains, starts_with,',
    '  ends_with, find, replace, parse::<T>(), format!.',
    '<str>  &str : tranche de cha^ine ; m^xmes m^ethodes en lecture, to_string.',
    '<Vec>  Vec<T> : tableau dynamique ; new, with_capacity, vec![...], push,',
    '  pop, len, is_empty, insert, remove, clear, get, first, last, contains,',
    '  sort, sort_by, dedup, reverse, iter, iter_mut, into_iter, extend, join.',
    '<VecDeque>  std::collections::VecDeque<T> : file ^a deux bouts ; push_back,',
    '  push_front, pop_back, pop_front, front, back, len.',
    '<HashMap>  std::collections::HashMap<K, V> : table de hachage ; new,',
    '  insert, get, get_mut, remove, contains_key, entry(k).or_insert(v), keys,',
    '  values, iter, len.',
    '<HashSet>  std::collections::HashSet<T> : ensemble ; insert, contains,',
    '  remove, union, intersection, difference, len.',
    '<BTreeMap>  std::collections::BTreeMap<K, V> : table tri^ee (cl^es en',
    '  ordre).',
    '<Box>  Box<T> : valeur sur le tas ; Box::new(v) ; Box<dyn Trait>.',
    '<Rc>  std::rc::Rc<T> : compteur de r^ef^erences ; Rc::new, Rc::clone,',
    '  Rc::strong_count ; avec RefCell<T> (borrow, borrow_mut) pour modifier.',
    '<RefCell>  std::cell::RefCell<T> : emprunts v^erifi^es ^a l''ex^ecution.',
    '<Iterator>  trait Iterator : next ; map, filter, filter_map, enumerate,',
    '  zip, chain, rev, skip, take, step_by, sum, product, count, min, max,',
    '  fold, any, all, find, position, collect, for_each.',
    '<Display>  std::fmt::Display : fn fmt(&self, f: &mut fmt::Formatter) ->',
    '  fmt::Result { write!(f, "...") } ; rend {} utilisable avec println!.',
    '<Debug>  std::fmt::Debug : {:?} et {:#?} ; #[derive(Debug)].',
    '<Clone>  Clone : .clone() ; #[derive(Clone)]. <Copy> Copy : copie',
    '  implicite.',
    '<PartialEq>  PartialEq, Eq : == et != ; PartialOrd, Ord : < > <= >=, cmp.',
    '<Default>  Default : T::default() ; #[derive(Default)].',
    '<From>  From / Into : conversions (String::from("x"), "x".into()).',
    '<io>  std::io : stdin().read_line(&mut s), stdout().flush(), Write, Read.',
    '<fs>  std::fs : read_to_string, write, File::open, File::create,',
    '  OpenOptions ; lignes avec BufReader::new(f).lines().',
    '<env>  std::env : args() (param^gtres), var("PATH").',
    '<process>  std::process : exit(code).',
    '<math>  M^ethodes des nombres : abs, pow, powi, powf, sqrt, sin, cos, tan,',
    '  floor, ceil, round, min, max, checked_add, wrapping_add, saturating_sub.',
    '@MACROS',
    'Macros',
    '======',
    '',
    '<println!>  println!("texte {} {:?}", a, b) : ^ecrit une ligne sur la',
    '  sortie. {} Display, {:?} Debug, {:#?} Debug indent^e, {:5} largeur, {:<8}',
    '  ^a gauche, {:>8} ^a droite, {:^^8} centr^e, {:.2} d^ecimales, {:08.3}, {:x}',
    '  hexad^ecimal, {:b} binaire, {nom} variable nomm^ee, {{ et }} accolades.',
    '<print!>  print!(...) : comme println! sans fin de ligne.',
    '<eprintln!>  eprintln!(...) : sur la sortie d''erreur.',
    '<format!>  format!(...) : rend une String format^ee.',
    '<write!>  write!(f, ...) / writeln!(f, ...) : dans un Formatter ou un',
    '  fichier.',
    '<vec!>  vec![1, 2, 3] ou vec![0; 10] : cr^ee un Vec.',
    '<panic!>  panic!("message {}", x) : arr^xte le programme (code de sortie',
    '  101) ; le message "thread ''main'' panicked at fichier.rs:ligne:colonne"',
    '  est report^e dans la fen^xtre Messages de Rust Developer.',
    '<assert!>  assert!(condition) ; assert!(cond, "message") : panic si faux.',
    '<assert_eq!>  assert_eq!(a, b) / assert_ne!(a, b) : panic si diff^erents.',
    '<unreachable!>  unreachable!() : code qui ne doit jamais s''ex^ecuter.',
    '<todo!>  todo!() / unimplemented!() : panic "pas encore fait".',
    '<matches!>  matches!(valeur, motif) : bool^een.',
    '<dbg!>  dbg!(expr) : ^ecrit l''expression et sa valeur, la rend.',
    '<macro_rules!>  macro_rules! nom { ($x:expr) => { ... }; } : macro propre.',
    '<cfg!>  cfg!(nom) : vrai si --cfg nom (/D:nom) est donn^e ^a RUSTC.',
    '@CARGO',
    'Projets Cargo et .RSP',
    '=====================',
    '',
    'Cargo.toml (lu, jamais r^e^ecrit par l''EDI)',
    '  [package]',
    '  name = "formes"',
    '  version = "0.1.0"',
    '  edition = "2021"',
    '  [[bin]]                  (facultatif : programmes en plus)',
    '  name = "outil"',
    '  path = "src/outil.rs"',
    '  [dependencies]           (list^ees : RUSTC n''a que ses biblioth^gques)',
    '  Sans [[bin]], src\main.rs est le programme du paquet et chaque',
    '  src\bin\X.rs un programme X. L''ex^ecutable va dans target\debug\NOM.EXE',
    '  (target\release avec -O), nom en 8.3 tir^e du programme.',
    '  Projet, Ouvrir accepte Cargo.toml ou le r^epertoire du paquet ; la ligne',
    '  de commande aussi (RUSTDEV . dans le r^epertoire du paquet).',
    '',
    'Projet .RSP (Rust Developer)',
    '  ; Rust Developer - projet',
    '  Nom=formes',
    '  Cible=OS2               (OS2, WIN ou DOS)',
    '  Edition=2021',
    '  Racine=MAIN.RS          (fichier pass^e ^a RUSTC)',
    '  Sortie=FORMES.EXE',
    '  Inclure=                (r^epertoires de modules, /I:)',
    '  Definir=debug           (cfg, /D:, s^epar^es par ;)',
    '  Fichier=MAIN.RS',
    '  Fichier=GEOM.RS',
    '  Les chemins sont relatifs au r^epertoire du projet.',
    '@OPT',
    'Le compilateur RUSTC',
    '====================',
    '',
    'RUSTC.EXE compile une crate Rust ^a partir de son fichier racine en un',
    'ex^ecutable natif ; les modules (mod nom;) sont lus dans nom.rs ou',
    'nom\mod.rs. Les biblioth^gques de base du Rust sont int^egr^ees.',
    '',
    '  RUSTC [options] fichier.rs',
    '',
    'Options de RUSTC (OS2-Zero)',
    '  /T:OS2       ex^ecutable OS/2, par d^efaut',
    '  /T:WIN       ex^ecutable Windows (PE Win32)',
    '  /T:DOS       ex^ecutable MS-DOS (MZ)',
    '  /O:nom.exe   nom de l''ex^ecutable produit',
    '  /I:r^ep1;r^ep2  r^epertoires de recherche des modules',
    '  /D:NOM       cfg (#[cfg(NOM)], cfg!(NOM))',
    '  /SYNTAX      v^erification seule, rien n''est produit',
    '  /ERRLIMIT:n  arr^xt apr^gs n erreurs',
    '  /FULLPATHS   chemins complets dans les messages',
    '  /NOLOGO      sans la banni^gre',
    '  /NOWARN      sans les avertissements',
    '  /NOCHECKS    sans contr^oles ^a l''ex^ecution (bornes)',
    '  /STACK:n     taille de la pile (octets)',
    '  /V           messages d^etaill^es        /TIME   dur^ee des ^etapes',
    '  /PRG         progression dans \SHAREMEM\ZRUSTC.PRG (pour l''EDI)',
    'Options ^a la rustc',
    '  -o nom.exe   --edition 2015|2018|2021   -O   -C opt-level=N',
    '  -C overflow-checks=on|off   --cfg nom   -A warnings   --version',
    '',
    'Messages',
    '  fichier.rs(ligne,colonne): erreur: message',
    '  fichier.rs(ligne,colonne): avertissement: message',
    '    = aide: compl^ement (suit son erreur dans la fen^xtre Messages)',
    '  RUSTC: erreur: message        (sans position)',
    '  RUSTLIB(ligne,colonne): erreur: message   (biblioth^gques int^egr^ees)',
    '  puis : Compilation r^eussie|^echou^ee : n erreur(s), m avertissement(s).',
    'Code de sortie : 0 succ^gs, 1 erreurs, 2 usage.',
    '',
    'Ligne de commande utilis^ee par l''EDI : menu Compiler, Information.');

Function TplCount : LongInt;
Var K, N : LongInt;
Begin
  N := 0;
  For K := 1 To TPL_LINES Do
    If (Length(TplText[K]) > 0) And (TplText[K][1] = '@') Then Inc(N);
  TplCount := N;
End;

Function TplName(I : LongInt) : String;
Var K, N : LongInt;
Begin
  TplName := '';
  N := 0;
  For K := 1 To TPL_LINES Do
    If (Length(TplText[K]) > 0) And (TplText[K][1] = '@') Then
    Begin
      Inc(N);
      If N = I Then
      Begin
        TplName := Acc(Copy(TplText[K], 2, 255));
        Exit;
      End;
    End;
End;

Procedure MenuStates; Forward;

{ fichiers d'un modele a plusieurs fichiers ('%' + NOM) et projet ('%=') }
Var
  TplFiles : Array[1..8] Of String[40];
  TplNF : LongInt;
  TplProj : String;

{ lignes K1..K2 de TplText du modele I (sans la ligne '@') ; Faux si I
  n'existe pas ; TplFiles / TplProj : fichiers et projet du modele }
Function TplRange(I : LongInt; Var K1, K2 : LongInt) : Boolean;
Var K, N : LongInt; S : String;
Begin
  TplRange := False;
  N := 0; K1 := 0; K2 := 0;
  TplNF := 0; TplProj := '';
  For K := 1 To TPL_LINES Do
  Begin
    S := TplText[K];
    If (S <> '') And (S[1] = '@') Then
    Begin
      Inc(N);
      If N = I Then K1 := K + 1
      Else If N = I + 1 Then Break;
    End
    Else If (N = I) And (K1 > 0) Then
    Begin
      K2 := K;
      If (S <> '') And (S[1] = '%') Then
      Begin
        If (Length(S) > 1) And (S[2] = '=') Then TplProj := Copy(S, 3, 40)
        Else If TplNF < 8 Then
        Begin
          Inc(TplNF);
          TplFiles[TplNF] := Copy(S, 2, 40);
        End;
      End;
    End;
  End;
  TplRange := (K1 > 0) And (K2 >= K1);
End;

{ nouveau document a partir du modele I (1..TplCount) ; un modele a
  plusieurs fichiers (projet Cargo) les ecrit sur le disque et ouvre le
  projet (comme "cargo new") }
Procedure OpenAny(N : String); Forward;

Procedure NewFromTpl(I : LongInt);
Var K, K1, K2, W, L, F, E0 : LongInt; S, D, Ex : String; TF : Text; IsOpen : Boolean;
Begin
  If Not TplRange(I, K1, K2) Then Exit;
  { le document vide du demarrage (seul, sans nom, non modifie) laisse sa
    place au modele }
  E0 := TopWin;
  If Not ((NZ = 1) And (E0 >= 0) And (Wins[E0].Kind = WK_EDIT) And (Wins[E0].FileName = '') And
     (Wins[E0].Caption = '') And Not Wins[E0].Modified And (Wins[E0].NLines <= 1) And (LineLen(E0, 0) = 0)) Then E0 := -1;
  S := TplName(I);
  While Pos('~', S) > 0 Do Delete(S, Pos('~', S), 1);
  If TplNF = 0 Then
  Begin
    W := NewFilledDoc(256);
    If W < 0 Then Exit;
    L := 0;
    UndoOff := True;
    For K := K1 To K2 Do
    Begin
      If Not DocIns(W, L, TplText[K]) Then Break;
      Inc(L);
    End;
    If L = 0 Then If DocIns(W, 0, '') Then ;
    UndoOff := False;
    Inc(UntitledSeq);
    Wins[W].Untitled := UntitledSeq;
    Wins[W].Modified := True;
    If E0 >= 0 Then
    Begin
      Wins[W].X := Wins[E0].X; Wins[W].Y := Wins[E0].Y; Wins[W].W := Wins[E0].W; Wins[W].H := Wins[E0].H;
      CloseWinNow(E0);
    End;
    Activate(W);
    UpdateWinMenu;
    StatusMsg := Acc('Nouveau source d''apr^gs le mod^gle : ') + S;
    Redraw;
    Exit;
  End;
  { plusieurs fichiers (projet Cargo) : ecrits tout de suite dans le
    repertoire des boites Ouvrir (sinon le repertoire de travail), sans
    ecraser un fichier existant, puis le projet est ouvert }
  If (DlgDir <> '') And DirWritable(DlgDir) Then D := DlgDir Else D := WorkDir;
  Ex := '';
  For F := 1 To TplNF Do
    If FindDocOrFile(D + TplFiles[F]) Then Ex := Ex + ' ' + TplFiles[F];
  If Ex <> '' Then
  Begin
    ShowMsg(Acc('Le mod^gle cr^ee ses fichiers dans ') + D + Acc(', mais ceux-ci existent d^ej^a :') + Ex +
            Acc('. Choisissez un autre r^epertoire (Fichier, Ouvrir) puis recommencez.'), PRODUCT,
            MB_OK Or MB_INFORMATION);
    Exit;
  End;
  F := 0;
  IsOpen := False;
  For K := K1 To K2 Do
  Begin
    If (TplText[K] <> '') And (TplText[K][1] = '%') Then
    Begin
      If (Length(TplText[K]) > 1) And (TplText[K][2] = '=') Then Continue;
      If IsOpen Then Close(TF);
      Inc(F);
      MakeDirs(DirOf(D + TplFiles[F]));
      Assign(TF, D + TplFiles[F]);
      {$I-} Rewrite(TF); {$I+}
      IsOpen := IOResult = 0;
      If Not IsOpen Then
      Begin
        ShowMsg(Acc('Impossible d''^ecrire ') + D + TplFiles[F] + '.', PRODUCT, MB_OK Or MB_ERROR);
        Exit;
      End;
      Continue;
    End;
    If IsOpen Then WriteLn(TF, TplText[K]);
  End;
  If IsOpen Then Close(TF);
  If IOResult <> 0 Then ;
  If E0 >= 0 Then CloseWinNow(E0);
  If TplProj <> '' Then OpenAny(FullPath(D + TplProj));
  StatusMsg := Acc('Mod^gle ') + S + ' : ' + IStr(F) + Acc(' fichier(s) ^ecrits dans ') + D;
  If TplProj <> '' Then StatusMsg := StatusMsg + ', projet ' + TplProj;
  Redraw;
End;
{ aide ouverte a une ligne : la premiere qui commence par < et contient
  HelpJump ("<Vec>", "<println!>" : F1 sur un nom, voir HelpWord) }
Var HelpJump : String;

Procedure HelpGo(W : LongInt);
Var K : LongInt;
Begin
  If HelpJump = '' Then Exit;
  For K := 0 To Wins[W].NLines - 1 Do
    If (Copy(GetLine(W, K), 1, 1) = '<') And (Pos(HelpJump, GetLine(W, K)) > 0) Then
    Begin
      Wins[W].CY := K; Wins[W].CX := 0;
      Wins[W].TopL := K;
      Wins[W].SelOn := False;
      StatusMsg := 'Aide : ' + HelpJump;
      Break;
    End;
  HelpJump := '';
End;

{ fenetre de texte en lecture seule (aide, reference) : la section Sec
  ('@' + Sec) de HlpText ; une seule fenetre par titre }
Procedure ShowTextWin(Cap, Sec : String);
Var W, K, L, Lim, P, Ind : LongInt; S, T : String; Ok, On : Boolean;
Begin
  W := FindCaption(Cap);
  If W >= 0 Then
  Begin
    Activate(W);
    HelpGo(W);
    Exit;
  End;
  W := NewFilledDoc(160);
  If W < 0 Then Exit;
  UndoOff := True;
  { lignes coupees aux espaces a la largeur de la fenetre (pas de
    defilement horizontal pour lire) ; la suite garde le retrait, plus deux
    colonnes apres un tiret de liste }
  Wins[W].Caption := Cap;
  { toute la largeur de la zone de travail : 76 colonnes a 640 points }
  If Not Wins[W].Max Then
  Begin
    Wins[W].X := EdLeft;
    Wins[W].W := CW - EdLeft;
  End;
  Lim := MaxI(40, Cols(W) - 1);
  L := 0; Ok := True; On := False;
  For K := 1 To HLP_LINES Do
  Begin
    If Not Ok Then Break;
    If (Length(HlpText[K]) > 0) And (HlpText[K][1] = '@') Then
    Begin
      If On Then Break;
      On := Copy(HlpText[K], 2, 255) = Sec;
      Continue;
    End;
    If Not On Then Continue;
    S := Acc(HlpText[K]);
    Ind := 0;
    While (Ind < Length(S)) And (S[Ind + 1] = ' ') Do Inc(Ind);
    If (Ind < Length(S) - 1) And (S[Ind + 1] = '-') And (S[Ind + 2] = ' ') Then Ind := Ind + 2;
    If Ind > 20 Then Ind := 0;
    Repeat
      If Length(S) <= Lim Then
      Begin
        T := S; S := '';
      End
      Else
      Begin
        P := Lim + 1;
        While (P > Ind + 10) And (S[P] <> ' ') Do Dec(P);
        If P <= Ind + 10 Then P := Lim + 1;
        T := Copy(S, 1, P - 1);
        S := Copy(S, P, 255);
        While (S <> '') And (S[1] = ' ') Do Delete(S, 1, 1);
        If S <> '' Then S := Copy('                    ', 1, Ind) + S;
      End;
      Ok := DocIns(W, L, T);
      Inc(L);
    Until (S = '') Or Not Ok;
  End;
  If L = 0 Then If DocIns(W, 0, '') Then ;
  UndoOff := False;
  Wins[W].Caption := Cap;
  Wins[W].ReadOnly := True;
  Wins[W].Modified := False;
  Activate(W);
  UpdateWinMenu;
  StatusMsg := Acc('Fen^xtre de lecture : Ctrl+F pour chercher');
  HelpGo(W);
End;

{ ==================================================================== }
{ Dialogues : saisie, ouverture, listes                                 }
{ ==================================================================== }

Var
  DlgWin : LongInt;                    { fenetre concernee (Enregistrer sous) }
  DlgItems : Array[0..511] Of String;  { elements de la liste }
  DlgNItems : LongInt;
  FirstOpen : Boolean;                 { premier Ouvrir : repertoire des exemples }
  ListW, ListH : LongInt;              { taille de la liste de la boite RDLIST }

Procedure CloseDlg;
Begin
  If DlgFr <> 0 Then
  Begin
    KillBox(DlgFr);
    Dummy := WinSetFocus(HWND_DESKTOP, Client);
  End;
  DlgFr := 0; DlgCl := 0; DlgEf := 0; DlgLb := 0;
End;

Procedure OpenInput(Mode : LongInt; Title, Prompt, Def : String);
Var Cl : LongInt;
Begin
  CloseDlg;
  DlgMode := Mode; DlgPrompt := Prompt;
  If Mode = DM_SAVEAS Then DlgWin := SrcWin;
  DlgFr := OpenBox('RDINPUT', Title, 460, 130, Cl);
  If DlgFr = 0 Then Exit;
  Dummy := WinSetWindowText(DlgEf, Z(Def));
  Dummy := WinSendMsg(DlgEf, EM_SETSEL, Length(Def) Shl 16, 0);
  Dummy := WinSetFocus(HWND_DESKTOP, DlgEf);
End;

Procedure ListAdd(S : String);
Begin
  If DlgNItems > 511 Then Exit;
  DlgItems[DlgNItems] := S;
  Inc(DlgNItems);
  Dummy := WinSendMsg(DlgLb, LM_INSERTITEM, -1, Z(S));
End;

Function OpenMask : String;
Begin
  If DlgMode = DM_DIR Then OpenMask := ''
  Else If DlgMode = DM_POPEN Then OpenMask := 'CARGO.TOML;*.RSP'
  Else If DlgMode = DM_PADD Then OpenMask := '*.RS'
  Else OpenMask := '*.RS;CARGO.TOML;*.RSP';
End;

{ repertoires puis fichiers de DlgDir (.RS, Cargo.toml, .RSP, .TXT... ;
  projet : Cargo.toml et .RSP ; ajouter au projet : .RS) }
Procedure FillOpenList;
Var SR : SearchRec; N, E : String; K : LongInt;
Begin
  Dummy := WinSendMsg(DlgLb, LM_DELETEALL, 0, 0);
  DlgNItems := 0;
  If Length(DlgDir) > 3 Then ListAdd('[..]');
  FindFirst(DlgDir + '*.*', Directory, SR);
  While DosError = 0 Do
  Begin
    If ((SR.Attr And Directory) <> 0) And (SR.Name <> '.') And (SR.Name <> '..') Then ListAdd('[' + SR.Name + ']');
    FindNext(SR);
  End;
  { Ouvrir un dossier : les dossiers seulement }
  If DlgMode = DM_DIR Then
  Begin
    Dummy := WinInvalidateRect(DlgCl, 0, 0);
    Exit;
  End;
  FindFirst(DlgDir + '*.*', AnyFile, SR);
  While DosError = 0 Do
  Begin
    If (SR.Attr And Directory) = 0 Then
    Begin
      N := UpStr(SR.Name);
      K := Length(N);
      While (K > 0) And (N[K] <> '.') Do Dec(K);
      If K > 0 Then E := Copy(N, K, 255) Else E := '';
      If DlgMode = DM_POPEN Then
      Begin
        If IsProjFile(N) Then ListAdd(SR.Name);
      End
      Else If DlgMode = DM_PADD Then
      Begin
        If IsRustSrc(N) Then ListAdd(SR.Name);
      End
      Else If IsRustFile(N) Or (E = '.TXT') Or (E = '.INI') Or (E = '.CMD') Or (E = '.MD') Or (E = '.TOML') Then
        ListAdd(SR.Name);
    End;
    FindNext(SR);
  End;
  Dummy := WinInvalidateRect(DlgCl, 0, 0);
End;

Procedure OpenFileDlg(Mode : LongInt);
Var Cl : LongInt;
Begin
  CloseDlg;
  DlgMode := Mode;
  { premiere ouverture : le repertoire des exemples (C:\RUST) s'il existe,
    sinon C:\ }
  If (FirstOpen And (ExpDir = '')) Or (DlgDir = '') Or Not IsDir(DlgDir) Then
  Begin
    If ExpDir <> '' Then DlgDir := ExpDir
    Else If SmpDir <> '' Then DlgDir := SmpDir Else DlgDir := 'C:\';
    FirstOpen := False;
  End;
  { Ouvrir un dossier : on part du parent du dossier deja ouvert }
  If (Mode = DM_DIR) And (ExpDir <> '') And (Length(ExpDir) > 3) Then
    DlgDir := DirOf(Copy(ExpDir, 1, Length(ExpDir) - 1));
  Case Mode Of
    DM_DIR : DlgFr := OpenBox('RDOPEN', 'Ouvrir un dossier', 470, 360, Cl);
    DM_POPEN : DlgFr := OpenBox('RDOPEN', 'Ouvrir un projet (Cargo.toml ou .RSP)', 470, 360, Cl);
    DM_PADD : DlgFr := OpenBox('RDOPEN', 'Ajouter un fichier au projet', 470, 360, Cl);
  Else
    DlgFr := OpenBox('RDOPEN', 'Ouvrir un fichier', 470, 360, Cl);
  End;
  If DlgFr = 0 Then Exit;
  FillOpenList;
  If Mode = DM_DIR Then Dummy := WinSetWindowText(DlgEf, Z(DlgDir))
  Else Dummy := WinSetWindowText(DlgEf, Z(OpenMask));
  Dummy := WinSetFocus(HWND_DESKTOP, DlgEf);
End;

Procedure WinListDlg;
Var Cl, K, W : LongInt;
Begin
  CloseDlg;
  DlgMode := DM_WINLIST;
  DlgFr := OpenBox('RDLIST', Acc('Fen^xtres'), 470, 300, Cl);
  If DlgFr = 0 Then Exit;
  DlgNItems := 0;
  For K := NZ - 1 DownTo 0 Do
  Begin
    W := ZOrd[K];
    ListAdd(IStr(Wins[W].Num) + ' - ' + WinTitle(W));
    DlgItems[DlgNItems - 1] := IStr(W);
  End;
  Dummy := WinSendMsg(DlgLb, LM_SELECTITEM, 0, 1);
  Dummy := WinSetFocus(HWND_DESKTOP, DlgLb);
End;

{ fichiers du projet : Ouvrir, Retirer }
Procedure ProjFilesDlg;
Var Cl, K : LongInt;
Begin
  CloseDlg;
  If ProjName = '' Then
  Begin
    ShowMsg(Acc('Aucun projet ouvert (Projet, Nouveau projet ou Ouvrir un projet).'), 'Projet', MB_OK Or MB_INFORMATION);
    Exit;
  End;
  DlgMode := DM_PFILES;
  DlgFr := OpenBox('RDLIST', 'Fichiers du projet ' + NameOf(ProjName), 470, 300, Cl);
  If DlgFr = 0 Then Exit;
  DlgNItems := 0;
  For K := 1 To ProjN Do ListAdd(RelTo(ProjF[K], DirOf(ProjName)));
  Dummy := WinSetWindowText(WinWindowFromID(Cl, ID_DOK), Z('Ouvrir'));
  Dummy := MkButton(Cl, ID_DREM, 184, 8, 84, 'Retirer', False);
  Dummy := WinSendMsg(DlgLb, LM_SELECTITEM, 0, 1);
  Dummy := WinSetFocus(HWND_DESKTOP, DlgLb);
End;

{ programmes du projet (Cargo : src\main.rs, src\bin\*.rs, [[bin]]) : le
  programme choisi est celui que compilent F9 et Ctrl+F9 }
Procedure ProjBinsDlg;
Var Cl, K : LongInt;
Begin
  CloseDlg;
  If (ProjName = '') Or (ProjBinN = 0) Then
  Begin
    ShowMsg(Acc('Aucun projet avec un programme n''est ouvert.'), 'Projet', MB_OK Or MB_INFORMATION);
    Exit;
  End;
  DlgMode := DM_PBIN;
  DlgFr := OpenBox('RDLIST', 'Programme du projet ' + NameOf(ProjName), 470, 300, Cl);
  If DlgFr = 0 Then Exit;
  DlgNItems := 0;
  For K := 1 To ProjBinN Do
  Begin
    If K = ProjSel Then ListAdd('* ' + ProjBinName[K] + '  (' + RelTo(ProjBinRoot[K], DirOf(ProjName)) + ')')
    Else ListAdd('  ' + ProjBinName[K] + '  (' + RelTo(ProjBinRoot[K], DirOf(ProjName)) + ')');
  End;
  Dummy := WinSetWindowText(WinWindowFromID(Cl, ID_DOK), Z('Choisir'));
  Dummy := WinSendMsg(DlgLb, LM_SELECTITEM, ProjSel - 1, 1);
  Dummy := WinSetFocus(HWND_DESKTOP, DlgLb);
End;

Procedure Command(Id : LongInt); Forward;
Procedure ProjAddFile(N : String); Forward;

Procedure OpenChoice(S : String);
Var P, M : String; K : LongInt;
Begin
  S := Trim(S);
  { chemin complet tape a la suite du masque (*.RS C:\X\Y.RS) : la
    derniere unite donnee l'emporte }
  K := Length(S);
  While (K > 2) And (S[K] <> ':') Do Dec(K);
  If K > 2 Then S := Copy(S, K - 1, 255);
  { nom tape devant le masque laisse dans la zone (BONJOUR.RS*.RS;...) }
  M := OpenMask;
  If (M <> '') And (Length(S) > Length(M)) And (UpStr(Copy(S, Length(S) - Length(M) + 1, 255)) = M) Then
  Begin
    K := Length(S) - Length(M);
    If (S[K] <> '\') And (S[K] <> ':') And (Pos('*', Copy(S, 1, K)) = 0) And
       (Pos('?', Copy(S, 1, K)) = 0) Then S := Copy(S, 1, K);
  End;
  If S = '' Then Exit;
  If S = '[..]' Then
  Begin
    P := Copy(DlgDir, 1, Length(DlgDir) - 1);
    DlgDir := DirOf(P);
    FillOpenList;
    If DlgMode = DM_DIR Then Dummy := WinSetWindowText(DlgEf, Z(DlgDir));
    Exit;
  End;
  If (S[1] = '[') And (S[Length(S)] = ']') Then
  Begin
    DlgDir := DlgDir + Copy(S, 2, Length(S) - 2) + '\';
    FillOpenList;
    If DlgMode = DM_DIR Then Dummy := WinSetWindowText(DlgEf, Z(DlgDir));
    Exit;
  End;
  If (Length(S) < 2) Or ((S[2] <> ':') And (S[1] <> '\')) Then P := DlgDir + S Else P := S;
  If (Pos('*', P) > 0) Or (Pos('?', P) > 0) Then
  Begin
    DlgDir := DirOf(FullPath(P));
    FillOpenList;
    Exit;
  End;
  If DlgMode = DM_DIR Then
  Begin
    { Ouvrir un dossier : le dossier tape ou choisi }
    If Not IsDir(P) Then
    Begin
      ShowMsg(Acc('Dossier introuvable : ') + P, 'Ouvrir un dossier', MB_OK Or MB_WARNING);
      Exit;
    End;
    CloseDlg;
    If ExpOpen(P) Then ;
    Exit;
  End;
  If IsDir(P) And Not ((DlgMode = DM_POPEN) And FileExists(FullPath(P) + '\CARGO.TOML') And (P[Length(P)] <> '\')) Then
  Begin
    P := FullPath(P);
    If P[Length(P)] <> '\' Then P := P + '\';
    DlgDir := P;
    FillOpenList;
    Exit;
  End;
  K := DlgMode;
  CloseDlg;
  If K = DM_PADD Then
  Begin
    If Not HasExt(P) Then P := P + '.RS';
    ProjAddFile(FullPath(P));
  End
  Else If K = DM_POPEN Then
  Begin
    { un repertoire de paquet Cargo : son Cargo.toml }
    If IsDir(P) Then P := FullPath(P) + '\CARGO.TOML'
    Else If Not HasExt(P) Then P := P + '.RSP';
    OpenAny(P);
  End
  Else
  Begin
    If Not HasExt(P) And Not FileExists(P) And FileExists(P + '.RS') Then P := P + '.RS';
    OpenAny(P);
  End;
End;

Procedure ProjNewNamed(N : String); Forward;
Procedure CargoNewNamed(N : String); Forward;

{ aller a l'element "fenetre,ligne,colonne" d'une liste (symboles,
  declarations) ; la fenetre doit etre encore ouverte ; "@ligne,colonne,
  chemin" : un fichier qui n'est pas ouvert (module du projet) est ouvert }
Procedure JumpItem(S : String);
Var W, L, C, E, K : LongInt;
Begin
  If (S <> '') And (S[1] = '@') Then
  Begin
    Delete(S, 1, 1);
    K := Pos(',', S);
    If K = 0 Then Exit;
    Val(Copy(S, 1, K - 1), L, E);
    Delete(S, 1, K);
    K := Pos(',', S);
    If K = 0 Then Exit;
    Val(Copy(S, 1, K - 1), C, E);
    If E <> 0 Then C := 1;
    Delete(S, 1, K);
    W := OpenDoc(S, False);
    If W < 0 Then Exit;
    Activate(W);
    StatusMsg := WinTitle(W) + ', ligne ' + IStr(L);
    GotoLineCol(W, L, C);
    Exit;
  End;
  K := Pos(',', S);
  If K = 0 Then Exit;
  Val(Copy(S, 1, K - 1), W, E);
  If E <> 0 Then Exit;
  Delete(S, 1, K);
  C := 1;
  K := Pos(',', S);
  If K > 0 Then
  Begin
    Val(Copy(S, K + 1, 255), C, E);
    If E <> 0 Then C := 1;
    S := Copy(S, 1, K - 1);
  End;
  Val(S, L, E);
  If (E <> 0) Or (W < 0) Or (W >= MAXWIN) Or Not Wins[W].Used Then Exit;
  Activate(W);
  StatusMsg := WinTitle(W) + ', ligne ' + IStr(L);
  GotoLineCol(W, L, C);
End;

Procedure DlgDone;
Var S : String; I, V, E, W, C : LongInt;
Begin
  WrB(LongInt(@TxtBuf), 0);
  If DlgEf <> 0 Then Dummy := WinQueryWindowText(DlgEf, 255, LongInt(@TxtBuf));
  S := Trim(GetZ(LongInt(@TxtBuf)));
  Case DlgMode Of
    DM_SAVEAS :
      Begin
        W := DlgWin;
        If (W < 0) Or Not Wins[W].Used Or (S = '') Then
        Begin
          CloseDlg;
          PendCmd := 0;
          Exit;
        End;
        If Not HasExt(S) Then S := S + '.RS';
        If (Length(S) < 2) Or ((S[2] <> ':') And (S[1] <> '\')) Then S := DlgDir + S;
        S := FullPath(S);
        If FileExists(S) And (S <> Wins[W].FileName) Then
          If AskYesNo(Acc('Le fichier ') + S + Acc(' existe d^ej^a. Le remplacer ?'), 'Enregistrer sous',
                      MB_YESNO Or MB_QUERY) <> MBID_YES Then Exit;
        CloseDlg;
        If SaveFile(W, S) Then
        Begin
          Wins[W].FileName := S;
          Wins[W].Caption := '';
          Wins[W].ReadOnly := False;
          Wins[W].StValid := 0;
          DlgDir := DirOf(S);
          AddRecent(S);
          UpdateWinMenu;
          StatusMsg := Acc('Enregistr^e : ') + S;
          Redraw;
          If PendCmd <> 0 Then
          Begin
            I := PendCmd;
            PendCmd := 0;
            Command(I);
          End;
        End
        Else PendCmd := 0;
      End;
    DM_GOTO :
      Begin
        CloseDlg;
        { "ligne" ou "ligne,colonne" ou "ligne:colonne" }
        C := 1;
        I := Pos(',', S);
        If I = 0 Then I := Pos(':', S);
        If I > 0 Then
        Begin
          Val(Trim(Copy(S, I + 1, 255)), C, E);
          If E <> 0 Then C := 1;
          S := Trim(Copy(S, 1, I - 1));
        End;
        Val(S, V, E);
        If (E = 0) And (SrcWin >= 0) Then
        Begin
          Activate(SrcWin);
          GotoLineCol(SrcWin, V, C);
        End;
      End;
    DM_PARAMS :
      Begin
        CloseDlg;
        RunParams := S;
        IniSave;
        StatusMsg := Acc('Param^gtres du programme : ') + S;
        RedrawStatus;
      End;
    DM_PNEW :
      Begin
        CloseDlg;
        If S <> '' Then ProjNewNamed(S);
      End;
    DM_PCARGO :
      Begin
        CloseDlg;
        If S <> '' Then CargoNewNamed(S);
      End;
    DM_PBIN :
      Begin
        I := WinSendMsg(DlgLb, LM_QUERYSELECTION, -1, 0);
        CloseDlg;
        If (I >= 0) And (I < ProjBinN) Then
        Begin
          ProjSel := I + 1;
          LastSig := '';
          StatusMsg := Acc('Programme compil^e par F9 : ') + ProjBinName[ProjSel] + ' (' +
                       RelTo(ProjBinRoot[ProjSel], DirOf(ProjName)) + ')';
          MenuStates;
          Redraw;
        End;
      End;
    DM_DIR :
      Begin
        { le dossier choisi dans la liste, sinon celui de la zone }
        I := WinSendMsg(DlgLb, LM_QUERYSELECTION, -1, 0);
        If (I >= 0) And (I < DlgNItems) And (DlgItems[I] <> '[..]') And (UpStr(S) = UpStr(DlgDir)) Then
          S := DlgDir + Copy(DlgItems[I], 2, Length(DlgItems[I]) - 2);
        If S = '' Then S := DlgDir;
        OpenChoice(S);
      End;
    DM_OPEN, DM_POPEN, DM_PADD :
      Begin
        I := WinSendMsg(DlgLb, LM_QUERYSELECTION, -1, 0);
        If ((S = '') Or (Pos('*', S) > 0)) And (I >= 0) And (I < DlgNItems) Then
        Begin
          { la ligne choisie dans la liste, si la zone n'a que le masque }
          If (S = '') Or (UpStr(S) = OpenMask) Then S := DlgItems[I];
        End;
        OpenChoice(S);
      End;
    DM_PFILES :
      Begin
        I := WinSendMsg(DlgLb, LM_QUERYSELECTION, -1, 0);
        CloseDlg;
        If (I >= 0) And (I < ProjN) Then If OpenDoc(ProjF[I + 1], False) >= 0 Then ;
      End;
    DM_SYMS, DM_DECLS :
      Begin
        { "fenetre,ligne,colonne" de l'element choisi }
        I := WinSendMsg(DlgLb, LM_QUERYSELECTION, -1, 0);
        CloseDlg;
        If (I >= 0) And (I < DlgNItems) Then JumpItem(DlgItems[I]);
      End;
    DM_EXAMPLES :
      Begin
        I := WinSendMsg(DlgLb, LM_QUERYSELECTION, -1, 0);
        CloseDlg;
        If (I >= 0) And (I < DlgNItems) And (DlgItems[I] <> '') Then OpenAny(DlgItems[I]);
      End;
  Else
    Begin
      { liste des fenetres }
      I := WinSendMsg(DlgLb, LM_QUERYSELECTION, -1, 0);
      CloseDlg;
      If (I >= 0) And (I < DlgNItems) Then
      Begin
        Val(DlgItems[I], W, E);
        If (E = 0) And (W >= 0) And (W < MAXWIN) And Wins[W].Used Then Activate(W);
      End;
    End;
  End;
End;

Function DlgCharKey(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Vk : LongInt;
Begin
  Vk := Hi16(Mp2);
  DlgCharKey := 1;
  If KeyDown(Mp1) And ((Vk = VK_ENTER) Or (Vk = VK_NEWLINE)) Then DlgDone
  Else If KeyDown(Mp1) And (Vk = VK_ESC) Then
  Begin
    If DlgMode = DM_SAVEAS Then PendCmd := 0;
    CloseDlg;
  End
  Else DlgCharKey := WinDefWindowProc(H, Msg, Mp1, Mp2);
End;

Function InputProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  InputProc := 0;
  Case Msg Of
    WM_CREATE :
      Begin
        DlgCl := H;
        DlgEf := WinCreateWindow(H, WC_ENTRYFIELD, 0, WS_VISIBLE Or WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN,
                                 8, 44, 432, 18, H, HWND_TOP, ID_DEF, 0, 0);
        Dummy := WinSendMsg(DlgEf, EM_SETTEXTLIMIT, 250, 0);
        Dummy := MkButton(H, ID_DOK, 264, 8, 84, 'OK', True);
        Dummy := MkButton(H, ID_DCANCEL, 356, 8, 84, 'Annuler', False);
      End;
    WM_PAINT :
      Begin
        Hps := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
        DlgText(Hps, Rc[3], 8, 10, DlgPrompt, CLR_BLACK);
        Dummy := WinEndPaint(Hps);
      End;
    WM_COMMAND :
      If Lo16(Mp1) = ID_DOK Then DlgDone
      Else If Lo16(Mp1) = ID_DCANCEL Then
      Begin
        If DlgMode = DM_SAVEAS Then PendCmd := 0;
        CloseDlg;
      End;
    WM_CHAR : InputProc := DlgCharKey(H, Msg, Mp1, Mp2);
    WM_CLOSE :
      Begin
        PendCmd := 0;
        CloseDlg;
      End;
  Else
    InputProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Function OpenProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, I : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  OpenProc := 0;
  Case Msg Of
    WM_CREATE :
      Begin
        DlgCl := H;
        DlgEf := WinCreateWindow(H, WC_ENTRYFIELD, 0, WS_VISIBLE Or WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN,
                                 8, 266, 444, 18, H, HWND_TOP, ID_DEF, 0, 0);
        Dummy := WinSendMsg(DlgEf, EM_SETTEXTLIMIT, 250, 0);
        DlgLb := WinCreateWindow(H, WC_LISTBOX, 0, WS_VISIBLE Or WS_TABSTOP, 8, 40, 444, 196, H, HWND_TOP, ID_DLIST, 0, 0);
        If DlgMode = DM_DIR Then Dummy := MkButton(H, ID_DOK, 276, 8, 84, 'Choisir', True)
        Else Dummy := MkButton(H, ID_DOK, 276, 8, 84, 'Ouvrir', True);
        Dummy := MkButton(H, ID_DCANCEL, 368, 8, 84, 'Annuler', False);
      End;
    WM_PAINT :
      Begin
        Hps := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
        If DlgMode = DM_DIR Then DlgText(Hps, Rc[3], 8, Rc[3] - 284 - 20, Acc('Dossier ^a ouvrir dans l''explorateur :'), CLR_BLACK)
        Else DlgText(Hps, Rc[3], 8, Rc[3] - 284 - 20, 'Nom du fichier :', CLR_BLACK);
        DlgText(Hps, Rc[3], 8, Rc[3] - 236 - 20, Acc('R^epertoire : ') + DlgDir, CLR_DARKBLUE);
        If DlgMode = DM_DIR Then
          DlgText(Hps, Rc[3], 8, Rc[3] - 30, 'Double-clic : y entrer', CLR_DARKGRAY);
        Dummy := WinEndPaint(Hps);
      End;
    WM_CONTROL :
      If Lo16(Mp1) = ID_DLIST Then
      Begin
        I := WinSendMsg(DlgLb, LM_QUERYSELECTION, -1, 0);
        If (I >= 0) And (I < DlgNItems) Then
        Begin
          If Hi16(Mp1) = LN_ENTER Then
          Begin
            If DlgMode <> DM_DIR Then Dummy := WinSetWindowText(DlgEf, Z(''));
            OpenChoice(DlgItems[I]);
          End
          Else If Hi16(Mp1) = LN_SELECT Then
          Begin
            If DlgItems[I][1] <> '[' Then Dummy := WinSetWindowText(DlgEf, Z(DlgItems[I]))
            Else If (DlgMode = DM_DIR) And (DlgItems[I] <> '[..]') Then
              Dummy := WinSetWindowText(DlgEf, Z(DlgDir + Copy(DlgItems[I], 2, Length(DlgItems[I]) - 2)));
          End;
        End;
      End;
    WM_COMMAND :
      If Lo16(Mp1) = ID_DOK Then DlgDone Else If Lo16(Mp1) = ID_DCANCEL Then CloseDlg;
    WM_CHAR : OpenProc := DlgCharKey(H, Msg, Mp1, Mp2);
    WM_CLOSE : CloseDlg;
  Else
    OpenProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Procedure ProjRemoveAt(I : LongInt); Forward;

Function ListProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, I : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  ListProc := 0;
  Case Msg Of
    WM_CREATE :
      Begin
        DlgCl := H;
        DlgEf := 0;
        If ListW <= 0 Then
        Begin
          ListW := 444; ListH := 210;
        End;
        DlgLb := WinCreateWindow(H, WC_LISTBOX, 0, WS_VISIBLE Or WS_TABSTOP, 8, 40, ListW, ListH, H, HWND_TOP, ID_DLIST, 0, 0);
        Dummy := MkButton(H, ID_DOK, ListW - 168, 8, 84, 'Activer', True);
        Dummy := MkButton(H, ID_DCANCEL, ListW - 76, 8, 84, 'Annuler', False);
        ListW := 444; ListH := 210;
      End;
    WM_PAINT :
      Begin
        Hps := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
        Dummy := WinEndPaint(Hps);
      End;
    WM_CONTROL :
      If (Lo16(Mp1) = ID_DLIST) And (Hi16(Mp1) = LN_ENTER) Then DlgDone;
    WM_COMMAND :
      If Lo16(Mp1) = ID_DOK Then DlgDone
      Else If Lo16(Mp1) = ID_DREM Then
      Begin
        I := WinSendMsg(DlgLb, LM_QUERYSELECTION, -1, 0);
        If (I >= 0) And (I < ProjN) Then
        Begin
          ProjRemoveAt(I + 1);
          ProjFilesDlg;
        End;
      End
      Else If Lo16(Mp1) = ID_DCANCEL Then CloseDlg;
    WM_CHAR : ListProc := DlgCharKey(H, Msg, Mp1, Mp2);
    WM_CLOSE : CloseDlg;
  Else
    ListProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ ==================================================================== }
{ Rechercher / Remplacer (boite non modale)                             }
{ ==================================================================== }

Function MkCheck(H, Id, X, Y, Wd : LongInt; S : String; On : Boolean) : LongInt;
Var C : LongInt;
Begin
  C := WinCreateWindow(H, WC_BUTTON, Z(S), WS_VISIBLE Or WS_TABSTOP Or BS_AUTOCHECKBOX, X, Y, Wd, 20, H, HWND_TOP, Id, 0, 0);
  If On Then Dummy := WinSendMsg(C, BM_SETCHECK, 1, 0);
  MkCheck := C;
End;

Function MkRadio(H, Id, X, Y, Wd : LongInt; S : String; On, First : Boolean) : LongInt;
Var C, St : LongInt;
Begin
  St := WS_VISIBLE Or WS_TABSTOP Or BS_AUTORADIOBUTTON;
  If First Then St := St Or WS_GROUP;
  C := WinCreateWindow(H, WC_BUTTON, Z(S), St, X, Y, Wd, 20, H, HWND_TOP, Id, 0, 0);
  If On Then Dummy := WinSendMsg(C, BM_SETCHECK, 1, 0);
  MkRadio := C;
End;

Function MkEntry(H, Id, X, Y, Wd : LongInt; S : String) : LongInt;
Var C : LongInt;
Begin
  C := WinCreateWindow(H, WC_ENTRYFIELD, 0, WS_VISIBLE Or WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN, X, Y, Wd, 18,
                       H, HWND_TOP, Id, 0, 0);
  Dummy := WinSendMsg(C, EM_SETTEXTLIMIT, 200, 0);
  Dummy := WinSetWindowText(C, Z(S));
  MkEntry := C;
End;

Function CtlText(H, Id : LongInt) : String;
Begin
  WrB(LongInt(@TxtBuf), 0);
  Dummy := WinQueryWindowText(WinWindowFromID(H, Id), 255, LongInt(@TxtBuf));
  CtlText := Trim(GetZ(LongInt(@TxtBuf)));
End;

Function CtlChecked(H, Id : LongInt) : Boolean;
Begin
  CtlChecked := WinSendMsg(WinWindowFromID(H, Id), BM_QUERYCHECK, 0, 0) <> 0;
End;

Procedure SetCheck(H, Id : LongInt; On : Boolean);
Begin
  If On Then Dummy := WinSendMsg(WinWindowFromID(H, Id), BM_SETCHECK, 1, 0)
  Else Dummy := WinSendMsg(WinWindowFromID(H, Id), BM_SETCHECK, 0, 0);
End;

Procedure FindClose;
Begin
  KillBox(FindFr);
  FindFr := 0; FindCl := 0;
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
End;

{ lire la boite : texte, remplacement, options }
Procedure FindRead;
Begin
  If FindCl = 0 Then Exit;
  FindText := CtlText(FindCl, ID_FTEXT);
  If FindRepl Then ReplText := CtlText(FindCl, ID_FREPL);
  FindCase := CtlChecked(FindCl, ID_FCASE);
  FindWord := CtlChecked(FindCl, ID_FWORD);
End;

Procedure FindAction(Id : LongInt);
Var W, N : LongInt;
Begin
  FindRead;
  W := SrcWin;
  If (W < 0) Or (FindText = '') Then Exit;
  Case Id Of
    ID_DOK : If FindAgain(W) Then ;
    ID_FREP : If CanEdit(W) Then ReplaceOne(W);
    ID_FALL :
      If CanEdit(W) Then
      Begin
        N := ReplaceAll(W);
        StatusMsg := IStr(N) + Acc(' remplacement(s) de ') + FindText;
        Redraw;
      End;
  End;
  RedrawStatus;
End;

Function FindProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, Hh : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  FindProc := 0;
  Case Msg Of
    WM_CREATE :
      Begin
        FindCl := H;
        Dummy := MkEntry(H, ID_FTEXT, 140, 128, 312, FindText);
        If FindRepl Then Dummy := MkEntry(H, ID_FREPL, 140, 100, 312, ReplText);
        Dummy := MkCheck(H, ID_FCASE, 10, 68, 210, 'Respecter la casse', FindCase);
        Dummy := MkCheck(H, ID_FWORD, 236, 68, 210, 'Mot entier', FindWord);
        Dummy := MkButton(H, ID_DOK, 10, 10, 90, 'Suivant', True);
        If FindRepl Then
        Begin
          Dummy := MkButton(H, ID_FREP, 106, 10, 100, 'Remplacer', False);
          Dummy := MkButton(H, ID_FALL, 212, 10, 136, 'Tout remplacer', False);
        End;
        Dummy := MkButton(H, ID_DCANCEL, 362, 10, 90, 'Fermer', False);
      End;
    WM_PAINT :
      Begin
        Hps := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
        Hh := Rc[3];
        DlgText(Hps, Hh, 10, Hh - 146, 'Rechercher :', CLR_BLACK);
        If FindRepl Then DlgText(Hps, Hh, 10, Hh - 118, 'Remplacer par :', CLR_BLACK);
        Dummy := WinEndPaint(Hps);
      End;
    WM_COMMAND :
      If Lo16(Mp1) = ID_DCANCEL Then FindClose Else FindAction(Lo16(Mp1));
    WM_CHAR :
      If KeyDown(Mp1) And (Hi16(Mp2) = VK_ESC) Then FindClose
      Else If KeyDown(Mp1) And ((Hi16(Mp2) = VK_ENTER) Or (Hi16(Mp2) = VK_NEWLINE)) Then FindAction(ID_DOK)
      Else FindProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
    WM_CLOSE : FindClose;
  Else
    FindProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Procedure ShowFind(Repl : Boolean);
Var Cl, W, L1, C1, L2, C2 : LongInt; S : String;
Begin
  W := SrcWin;
  If W < 0 Then Exit;
  { mot sous le curseur (ou selection d'une ligne) comme texte cherche }
  If HasSel(W) Then
  Begin
    SelRange(W, L1, C1, L2, C2);
    If (L1 = L2) And (C2 > C1) And (C2 - C1 < 80) Then FindText := Copy(GetLine(W, L1), C1 + 1, C2 - C1);
  End
  Else
  Begin
    S := WordAt(W, False);
    If S <> '' Then FindText := S;
  End;
  If FindFr <> 0 Then Dummy := WinDestroyWindow(FindFr);
  FindRepl := Repl;
  If Repl Then FindFr := OpenBox('RDFIND', 'Remplacer', 470, 196, Cl)
  Else FindFr := OpenBox('RDFIND', 'Rechercher', 470, 196, Cl);
  If FindCl <> 0 Then
  Begin
    Dummy := WinSendMsg(WinWindowFromID(FindCl, ID_FTEXT), EM_SETSEL, Length(FindText) Shl 16, 0);
    Dummy := WinSetFocus(HWND_DESKTOP, WinWindowFromID(FindCl, ID_FTEXT));
  End;
End;

{ ==================================================================== }
{ Fichier, Telecharger un projet : depots Git (GIT.EXE clone / pull)    }
{ ==================================================================== }
{ La boite "Telecharger des projets" (non modale, comme les autres) liste
  des depots Git : nom, adresse du depot, dossier de destination. Le
  projet predefini corail-Brown (depot de l'auteur : gwbasic.rs, un
  interprete GW-BASIC ecrit en Rust, en un seul fichier) va dans
  C:\SOURCE\corail-Brown. (Demande 378 ; meme boite que C++ Developer,
  demande 371, Ruby Developer, demande 370, et Python Developer, demande
  356.)
  Telecharger lance GIT.EXE en asynchrone (DosExecPgm, EXEC_ASYNCRESULT),
  sa sortie standard dans RUSTGIT.TXT ; --stderr-to-stdout (option de
  Zero Git) y met aussi les messages d'erreur et interdit toute question
  a la console. La minuterie 9 (GitPoll, 250 ms) demande DosWaitChild
  sans attente : le bureau n'est pas gele. A la fin (GitDone) la sortie
  de git va dans la fenetre Messages ; code 0 et sous-dossier .git cree :
  le dossier est ouvert dans l'explorateur, sinon une boite explique
  l'echec. La liste est gardee dans RUSTDEV.INI (GitProjets=, GitnNom=,
  GitnAdresse=, GitnDossier=). }

Const
  GP_ROOT = 'C:\SOURCE\';              { dossier des projets telecharges }
  GP_DEFNAME = 'corail-Brown';
  GP_DEFURL = 'https://github.com/gladir/corail-Brown';
  GIT_OPTS = '--stderr-to-stdout -c color.ui=false';
  ID_GLIST = 70; ID_GDL = 71; ID_GADD = 72; ID_GMOD = 73; ID_GDEL = 74; ID_GCLOSE = 75; ID_GHELP = 76;
  ID_GENAME = 80; ID_GEURL = 81; ID_GEDIR = 82;
  EN_CHANGE = 4;

Var
  GpFr, GpCl, GpLb, GpSel : LongInt;   { boite Telecharger des projets ; GpSel : 1..GpN (0 : aucun) }
  GpState : String;                    { etat du projet choisi (dossier, depot) }
  GeFr, GeCl, GeIdx : LongInt;         { boite Ajouter / Modifier ; GeIdx : 0 = ajouter }
  GeNameAuto, GeDirAuto, GeSetting : Boolean;
  GitDest, GitName, GitUrl, GitOutN, GitMsg : String;   { telechargement en cours }
  GitPull : Boolean;
  GitPid, GitT0, GitLastSec : LongInt;
  GitOutF : File;

Procedure GpDefaults;
Begin
  GpN := 1;
  GpName[1] := GP_DEFNAME;
  GpUrl[1] := GP_DEFURL;
  GpDir[1] := GP_ROOT + GP_DEFNAME;
End;

{ apres la lecture de RUSTDEV.INI : sans GitProjets= (liste jamais
  enregistree), le projet predefini ; sinon les projets complets }
Procedure GpFix;
Var K, N : LongInt;
Begin
  If Not GpSeen Then
  Begin
    GpDefaults;
    Exit;
  End;
  N := 0;
  For K := 1 To GpN Do
    If (GpName[K] <> '') And (GpUrl[K] <> '') Then
    Begin
      Inc(N);
      GpName[N] := GpName[K];
      GpUrl[N] := GpUrl[K];
      If GpDir[K] = '' Then GpDir[N] := GP_ROOT + GpName[K] Else GpDir[N] := GpDir[K];
    End;
  GpN := N;
End;

{ la liste a change : elle est enregistree (meme vide : le projet
  predefini ne revient pas) }
Procedure GpSave;
Begin
  GpSeen := True;
  IniSave;
End;

{ nom d'un depot d'apres son adresse : dernier element, sans .git }
Function GpRepoName(U : String) : String;
Var K : LongInt;
Begin
  U := Trim(U);
  While (Length(U) > 0) And ((U[Length(U)] = '/') Or (U[Length(U)] = '\')) Do U := Copy(U, 1, Length(U) - 1);
  K := Length(U);
  While (K > 0) And (U[K] <> '/') And (U[K] <> '\') And (U[K] <> ':') Do Dec(K);
  U := Copy(U, K + 1, 255);
  If (Length(U) > 4) And (UpStr(Copy(U, Length(U) - 3, 4)) = '.GIT') Then U := Copy(U, 1, Length(U) - 4);
  GpRepoName := Copy(U, 1, 60);
End;

Function GpDefDir(N : String) : String;
Begin
  GpDefDir := GP_ROOT + N;
End;

{ chemin sans \ final, sans tenir compte de la casse }
Function GpSame(A, B : String) : Boolean;
Begin
  While (Length(A) > 3) And (A[Length(A)] = '\') Do Delete(A, Length(A), 1);
  While (Length(B) > 3) And (B[Length(B)] = '\') Do Delete(B, Length(B), 1);
  GpSame := UpStr(A) = UpStr(B);
End;

{ nom de projet : non vide, sans signe interdit dans un nom de fichier }
Function GpValidName(N : String) : Boolean;
Var K : LongInt;
Begin
  GpValidName := False;
  If (N = '') Or (N = '.') Or (N = '..') Then Exit;
  For K := 1 To Length(N) Do
    If Pos(N[K], '\/:*?"<>|') > 0 Then Exit;
  GpValidName := True;
End;

{ dossier de destination : chemin complet d'un sous-dossier (X:\...),
  sans \ final ; la casse est gardee (git cree le dossier tel quel) }
Function GpDest(D : String) : String;
Begin
  D := Trim(D);
  While (Length(D) > 3) And ((D[Length(D)] = '\') Or (D[Length(D)] = '/')) Do Delete(D, Length(D), 1);
  If (Length(D) <= 3) Or (D[2] <> ':') Or (D[3] <> '\') Or (Pos('"', D) > 0) Or (Pos('*', D) > 0) Or
     (Pos('?', D) > 0) Then D := '';
  GpDest := D;
End;

{ arguments de GIT.EXE : clone adresse dossier, ou -C dossier pull }
Function GitArgs(U, D : String; Pull : Boolean) : String;
Begin
  If Pull Then GitArgs := GIT_OPTS + ' -C ' + QuoteArg(D) + ' pull'
  Else GitArgs := GIT_OPTS + ' clone ' + QuoteArg(U) + ' ' + QuoteArg(D);
End;

{ retirer le projet K de la liste (aucun fichier n'est efface) }
Procedure GpRemove(K : LongInt);
Var J : LongInt;
Begin
  If (K < 1) Or (K > GpN) Then Exit;
  For J := K To GpN - 1 Do
  Begin
    GpName[J] := GpName[J + 1];
    GpUrl[J] := GpUrl[J + 1];
    GpDir[J] := GpDir[J + 1];
  End;
  Dec(GpN);
End;

{ projet de ce nom (sans la casse) ; 0 : aucun }
Function GpFind(N : String) : LongInt;
Var K : LongInt;
Begin
  GpFind := 0;
  For K := 1 To GpN Do
    If UpStr(GpName[K]) = UpStr(N) Then GpFind := K;
End;

{ le dossier D contient-il quelque chose ? }
Function DirHasFiles(D : String) : Boolean;
Var SR : SearchRec;
Begin
  DirHasFiles := False;
  FindFirst(NoSlash(D) + '\*.*', AnyFile, SR);
  While DosError = 0 Do
  Begin
    If (SR.Name <> '.') And (SR.Name <> '..') Then
    Begin
      DirHasFiles := True;
      Exit;
    End;
    FindNext(SR);
  End;
End;

{ GIT.EXE : a cote de l'EDI, dans C:\, puis dans le PATH ; '' : absent }
Function FindGit : String;
Var P, D : String; K : LongInt;
Begin
  FindGit := '';
  If FileExists(ExeDir + 'GIT.EXE') Then FindGit := ExeDir + 'GIT.EXE'
  Else If FileExists('C:\GIT.EXE') Then FindGit := 'C:\GIT.EXE'
  Else
  Begin
    P := GetEnv('PATH');
    While P <> '' Do
    Begin
      K := Pos(';', P);
      If K = 0 Then K := Length(P) + 1;
      D := Trim(Copy(P, 1, K - 1));
      Delete(P, 1, K);
      If D = '' Then Continue;
      If D[Length(D)] <> '\' Then D := D + '\';
      If FileExists(D + 'GIT.EXE') Then
      Begin
        FindGit := UpStr(D) + 'GIT.EXE';
        Exit;
      End;
    End;
  End;
End;

{ boite de message au-dessus de la boite Fr (qui reste active ensuite) }
Function GBox(Fr : LongInt; Text, Cap : String; Fl : LongInt) : LongInt;
Begin
  If TestMode Then
  Begin
    Log('[' + Cap + '] ' + Text);
    GBox := MBID_NO;
    Exit;
  End;
  If Fr = 0 Then Fr := Frame;
  Inc(InModal);
  GBox := WinMessageBox(HWND_DESKTOP, Fr, Z(Text), Z2(Cap), 0, Fl Or MB_MOVEABLE);
  Dec(InModal);
End;

{ ligne de la liste : nom, puis dossier de destination }
Function GpItem(K : LongInt) : String;
Var S : String;
Begin
  S := Copy(GpName[K], 1, 24);
  GpItem := S + Spaces(26 - Length(S)) + Copy(GpDir[K], 1, 60);
End;

{ etat du projet K : dossier deja telecharge (depot git) ou non }
Function GpStateOf(K : LongInt) : String;
Var D : String;
Begin
  If (K < 1) Or (K > GpN) Then
  Begin
    GpStateOf := '';
    Exit;
  End;
  D := GpDest(GpDir[K]);
  If D = '' Then GpStateOf := Acc('dossier de destination incorrect (Modifier...)')
  Else If IsDir(D + '\.git') Then GpStateOf := Acc('d^ej^a t^el^echarg^e (d^ep^ot git) : T^el^echarger le met ^a jour')
  Else If IsDir(D) And DirHasFiles(D) Then GpStateOf := Acc('le dossier existe et n''est pas un d^ep^ot git')
  Else GpStateOf := Acc('pas encore t^el^echarg^e');
End;

Procedure GpShowSel;
Begin
  GpState := GpStateOf(GpSel);
  If GpCl <> 0 Then Dummy := WinInvalidateRect(GpCl, 0, 0);
End;

Procedure GpFill;
Var K : LongInt;
Begin
  If GpLb = 0 Then Exit;
  Dummy := WinSendMsg(GpLb, LM_DELETEALL, 0, 0);
  For K := 1 To GpN Do Dummy := WinSendMsg(GpLb, LM_INSERTITEM, -1, Z(GpItem(K)));
  If GpSel > GpN Then GpSel := GpN;
  If (GpSel < 1) And (GpN > 0) Then GpSel := 1;
  If GpSel > 0 Then Dummy := WinSendMsg(GpLb, LM_SELECTITEM, GpSel - 1, 1);
  GpShowSel;
End;

{ projet choisi dans la liste (1..GpN, 0 : aucun) }
Function GpCur : LongInt;
Var I : LongInt;
Begin
  GpCur := 0;
  If GpLb = 0 Then Exit;
  I := WinSendMsg(GpLb, LM_QUERYSELECTION, -1, 0);
  If (I >= 0) And (I < GpN) Then GpCur := I + 1;
End;

Procedure GpClose;
Begin
  If GeFr <> 0 Then
  Begin
    Dummy := WinDestroyWindow(GeFr);
    GeFr := 0; GeCl := 0;
  End;
  If GpFr <> 0 Then KillBox(GpFr);
  GpFr := 0; GpCl := 0; GpLb := 0;
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
End;

{ Ajouter / Modifier : fermer la petite boite, la liste reprend la main }
Procedure GeClose;
Begin
  If GeFr = 0 Then Exit;
  If GpFr <> 0 Then
  Begin
    Dummy := WinSetActiveWindow(HWND_DESKTOP, GpFr);
    Dummy := WinDestroyWindow(GeFr);
    If GpLb <> 0 Then Dummy := WinSetFocus(HWND_DESKTOP, GpLb);
  End
  Else KillBox(GeFr);
  GeFr := 0; GeCl := 0;
End;

{ OK de la boite Ajouter / Modifier : verifier, ranger, enregistrer }
Procedure GeDone;
Var Nm, U, D : String; K, J : LongInt;
Begin
  If GeCl = 0 Then Exit;
  Nm := CtlText(GeCl, ID_GENAME);
  U := CtlText(GeCl, ID_GEURL);
  D := CtlText(GeCl, ID_GEDIR);
  If (U = '') Or (Pos(' ', U) > 0) Or (Pos('"', U) > 0) Then
  Begin
    Dummy := GBox(GeFr, Acc('Indiquez l''adresse du d^ep^ot Git, sans espace (ex. : ') + GP_DEFURL + ').',
                  Acc('T^el^echarger des projets'), MB_OK Or MB_WARNING);
    Exit;
  End;
  If Nm = '' Then Nm := GpRepoName(U);
  If Not GpValidName(Nm) Then
  Begin
    Dummy := GBox(GeFr, Acc('Nom de projet incorrect : il ne peut ^xtre vide ni contenir \ / : * ? " < > |'),
                  Acc('T^el^echarger des projets'), MB_OK Or MB_WARNING);
    Exit;
  End;
  If (D = '') Or GpSame(D, GP_ROOT) Then D := GpDefDir(Nm);
  D := GpDest(D);
  If D = '' Then
  Begin
    Dummy := GBox(GeFr, Acc('Dossier de destination incorrect : un sous-dossier complet, ex. : ') + GpDefDir(Nm),
                  Acc('T^el^echarger des projets'), MB_OK Or MB_WARNING);
    Exit;
  End;
  J := GpFind(Nm);
  If (J > 0) And (J <> GeIdx) Then
  Begin
    Dummy := GBox(GeFr, Acc('Un projet porte d^ej^a ce nom : ') + Nm, Acc('T^el^echarger des projets'),
                  MB_OK Or MB_WARNING);
    Exit;
  End;
  If GeIdx = 0 Then
  Begin
    If GpN >= MAXGP Then
    Begin
      Dummy := GBox(GeFr, Acc('La liste est pleine (') + IStr(MAXGP) + ' projets).', Acc('T^el^echarger des projets'),
                    MB_OK Or MB_WARNING);
      Exit;
    End;
    Inc(GpN);
    K := GpN;
  End
  Else K := GeIdx;
  GpName[K] := Copy(Nm, 1, 60);
  GpUrl[K] := U;
  GpDir[K] := D;
  GpSave;
  GpSel := K;
  GeClose;
  GpFill;
  StatusMsg := Acc('Projet enregistr^e : ') + GpName[K];
  RedrawStatus;
End;

{ un champ de la boite Ajouter / Modifier a change : le nom suit
  l'adresse et le dossier suit le nom, tant qu'on ne les a pas tapes }
Procedure GeChanged(Id : LongInt);
Var Nm : String;
Begin
  If GeSetting Or (GeCl = 0) Then Exit;
  GeSetting := True;
  Case Id Of
    ID_GEURL :
      If GeNameAuto Then
        Dummy := WinSetWindowText(WinWindowFromID(GeCl, ID_GENAME), Z(GpRepoName(CtlText(GeCl, ID_GEURL))));
    ID_GENAME : GeNameAuto := False;
    ID_GEDIR : GeDirAuto := False;
  End;
  If GeDirAuto And (Id <> ID_GEDIR) Then
  Begin
    Nm := CtlText(GeCl, ID_GENAME);
    If Nm = '' Then Dummy := WinSetWindowText(WinWindowFromID(GeCl, ID_GEDIR), Z(GP_ROOT))
    Else Dummy := WinSetWindowText(WinWindowFromID(GeCl, ID_GEDIR), Z(GpDefDir(Nm)));
  End;
  GeSetting := False;
End;

Function GeProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, Hh : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  GeProc := 0;
  Case Msg Of
    WM_CREATE :
      Begin
        GeCl := H;
        If GeIdx > 0 Then
        Begin
          Dummy := MkEntry(H, ID_GENAME, 206, 112, 300, GpName[GeIdx]);
          Dummy := MkEntry(H, ID_GEURL, 206, 84, 300, GpUrl[GeIdx]);
          Dummy := MkEntry(H, ID_GEDIR, 206, 56, 300, GpDir[GeIdx]);
        End
        Else
        Begin
          Dummy := MkEntry(H, ID_GENAME, 206, 112, 300, '');
          Dummy := MkEntry(H, ID_GEURL, 206, 84, 300, '');
          Dummy := MkEntry(H, ID_GEDIR, 206, 56, 300, GP_ROOT);
        End;
        Dummy := MkButton(H, ID_DOK, 330, 10, 84, 'OK', True);
        Dummy := MkButton(H, ID_DCANCEL, 422, 10, 84, 'Annuler', False);
      End;
    WM_PAINT :
      Begin
        Hps := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
        Hh := Rc[3];
        DlgText(Hps, Hh, 10, Hh - 156, Acc('Ex. : ') + GP_DEFURL, CLR_DARKBLUE);
        DlgText(Hps, Hh, 10, Hh - 130, 'Nom du projet :', CLR_BLACK);
        DlgText(Hps, Hh, 10, Hh - 102, Acc('Adresse du d^ep^ot Git :'), CLR_BLACK);
        DlgText(Hps, Hh, 10, Hh - 74, 'Dossier de destination :', CLR_BLACK);
        DlgText(Hps, Hh, 10, Hh - 32, Acc('Par d^efaut : ') + GP_ROOT + 'nom', CLR_DARKGRAY);
        Dummy := WinEndPaint(Hps);
      End;
    WM_CONTROL :
      If Hi16(Mp1) = EN_CHANGE Then GeChanged(Lo16(Mp1));
    WM_COMMAND :
      If Lo16(Mp1) = ID_DOK Then GeDone Else GeClose;
    WM_CHAR :
      If KeyDown(Mp1) And (Hi16(Mp2) = VK_ESC) Then GeClose
      Else If KeyDown(Mp1) And ((Hi16(Mp2) = VK_ENTER) Or (Hi16(Mp2) = VK_NEWLINE)) Then GeDone
      Else GeProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
    WM_CLOSE : GeClose;
  Else
    GeProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ Ajouter... (K = 0) ou Modifier... le projet K }
Procedure GpEdit(K : LongInt);
Var Cl : LongInt;
Begin
  If GeFr <> 0 Then
  Begin
    Dummy := WinSetActiveWindow(HWND_DESKTOP, GeFr);
    Exit;
  End;
  If (K > GpN) Then Exit;
  If (K = 0) And (GpN >= MAXGP) Then
  Begin
    Dummy := GBox(GpFr, Acc('La liste est pleine (') + IStr(MAXGP) + ' projets).', Acc('T^el^echarger des projets'),
                  MB_OK Or MB_WARNING);
    Exit;
  End;
  GeIdx := K;
  GeNameAuto := K = 0;
  If K = 0 Then GeDirAuto := True
  Else GeDirAuto := GpSame(GpDir[K], GpDefDir(GpName[K]));
  GeSetting := True;
  If K = 0 Then GeFr := OpenBox('RDGITED', 'Ajouter un projet', 524, 206, Cl)
  Else GeFr := OpenBox('RDGITED', 'Modifier le projet', 524, 206, Cl);
  GeSetting := False;
  If GeCl <> 0 Then
  Begin
    If K = 0 Then Dummy := WinSetFocus(HWND_DESKTOP, WinWindowFromID(GeCl, ID_GEURL))
    Else Dummy := WinSetFocus(HWND_DESKTOP, WinWindowFromID(GeCl, ID_GENAME));
  End;
End;

Procedure GpDelete(K : LongInt);
Begin
  If (K < 1) Or (K > GpN) Then Exit;
  If GBox(GpFr, Acc('Retirer le projet ') + GpName[K] + Acc(' de la liste ? Les fichiers d^ej^a t^el^echarg^es (') +
          GpDir[K] + Acc(') ne sont pas effac^es.'), Acc('T^el^echarger des projets'),
          MB_YESNO Or MB_QUERY) <> MBID_YES Then Exit;
  GpRemove(K);
  GpSave;
  GpFill;
  StatusMsg := Acc('Projet retir^e de la liste.');
  RedrawStatus;
End;

{ texte de la rubrique "Telecharger un projet" de l'aide de l'EDI (dans
  @AIDE : son titre, puis les lignes en retrait) ; un tiret commence une
  nouvelle ligne }
Procedure GpHelpText;
Var K : LongInt; S : String; InSec, Para, Dot : Boolean;
Begin
  LClr;
  InSec := False; Para := False; Dot := False;
  For K := 1 To HLP_LINES Do
  Begin
    S := HlpText[K];
    If Not InSec Then
    Begin
      InSec := S = 'T^el^echarger un projet';
      Continue;
    End;
    If (S = '') Or (S[1] <> ' ') Then Break;
    S := Trim(Acc(S));
    If Copy(S, 1, 2) = '- ' Then
    Begin
      If Para Then LAdd(#10);
    End
    { une phrase qui commence une ligne apres un point : nouveau paragraphe }
    Else If Para And Dot And (S[1] >= 'A') And (S[1] <= 'Z') Then LAdd(#10#10)
    Else If Para Then LAdd(' ');
    LAdd(S);
    Dot := S[Length(S)] = '.';
    Para := True;
  End;
End;

{ Aide : la rubrique dans une boite de message }
Procedure GpHelp;
Var J : LongInt;
Begin
  GpHelpText;
  If TestMode Then Exit;
  J := GpFr;
  If J = 0 Then J := Frame;
  Inc(InModal);
  Dummy := WinMessageBox(HWND_DESKTOP, J, LongInt(@LBuf), Z2(Acc('Aide - T^el^echarger des projets')), 0,
                         MB_OK Or MB_INFORMATION Or MB_MOVEABLE);
  Dec(InModal);
End;

{ lancer GIT.EXE (arguments deja dans ArgBuf) dans le repertoire Dir,
  sortie standard dans RUSTGIT.TXT ; faux si impossible }
Function GitLaunch(P, Dir : String) : Boolean;
Var R, H : LongInt; Res : Array[0..1] Of LongInt; PL : PLong;
Begin
  GitLaunch := False;
  GitOutN := WorkDir + 'RUSTGIT.TXT';
  Assign(GitOutF, GitOutN);
  {$I-} Rewrite(GitOutF, 1); {$I+}
  If IOResult <> 0 Then
  Begin
    Dummy := GBox(GpFr, Acc('Impossible de cr^eer ') + GitOutN + '.', Acc('T^el^echarger des projets'), MB_OK Or MB_ERROR);
    Exit;
  End;
  GoDir(Dir);
  PL := @GitOutF;
  H := PL^;
  Dummy := SetStdHandle(-11, H);
  Res[0] := 0; Res[1] := 0;
  GitT0 := KTicks;
  { EXEC_ASYNCRESULT : la fin est lue par DosWaitChild (minuterie 9) }
  R := DosExecPgm(LongInt(@FailBuf), 64, 2, LongInt(@ArgBuf), 0, LongInt(@Res), Z(P));
  Dummy := SetStdHandle(-11, 0);
  GoDir(HomeDir);
  If R <> 0 Then
  Begin
    Close(GitOutF);
    If IOResult <> 0 Then ;
    Dummy := GBox(GpFr, Acc('Impossible de lancer ') + P + ' (erreur ' + IStr(R) + ').', Acc('T^el^echarger des projets'),
                  MB_OK Or MB_ERROR);
    Exit;
  End;
  GitPid := Res[0];
  GitBusy := True;
  GitLastSec := -1;
  GitLaunch := True;
  SetWait(True);
  Dummy := WinStartTimer(Hab, Client, 9, 250);
End;

{ Telecharger le projet K : GIT.EXE clone (ou pull) }
Procedure GpDownload(K : LongInt);
Var P, D, A : String; R : LongInt; Pull : Boolean;
Begin
  If (K < 1) Or (K > GpN) Then Exit;
  If GitBusy Then
  Begin
    Dummy := GBox(GpFr, Acc('Un t^el^echargement est d^ej^a en cours : attendez sa fin.'), Acc('T^el^echarger des projets'),
                  MB_OK Or MB_INFORMATION);
    Exit;
  End;
  If CompBusy Then
  Begin
    Dummy := GBox(GpFr, Acc('RUSTC compile : attendez la fin de la compilation.'), Acc('T^el^echarger des projets'),
                  MB_OK Or MB_INFORMATION);
    Exit;
  End;
  P := FindGit;
  If P = '' Then
  Begin
    Dummy := GBox(GpFr, Acc('GIT.EXE (le client git d''OS2-Zero) est introuvable : ni ^a c^ot^e de RUSTDEV.EXE, ni dans ') +
                  Acc('C:\, ni dans le PATH. Le t^el^echargement est impossible.'), Acc('T^el^echarger des projets'),
                  MB_OK Or MB_ERROR);
    Exit;
  End;
  D := GpDest(GpDir[K]);
  If D = '' Then
  Begin
    Dummy := GBox(GpFr, Acc('Dossier de destination incorrect : ') + GpDir[K] + ' (Modifier...).',
                  Acc('T^el^echarger des projets'), MB_OK Or MB_ERROR);
    Exit;
  End;
  Pull := False;
  If IsDir(D + '\.git') Then
  Begin
    R := GBox(GpFr, Acc('Le dossier ') + D + Acc(' contient d^ej^a le d^ep^ot. Le mettre ^a jour (git pull) ?') +
              #10#10 + Acc('Non : ouvrir le dossier sans le mettre ^a jour.'), Acc('T^el^echarger des projets'),
              MB_YESNOCANCEL Or MB_QUERY);
    If R = MBID_NO Then
    Begin
      GpClose;
      If ExpOpen(D) Then ;
      Exit;
    End;
    If R <> MBID_YES Then Exit;
    Pull := True;
  End
  Else If IsDir(D) And DirHasFiles(D) Then
  Begin
    Dummy := GBox(GpFr, Acc('Le dossier ') + D + Acc(' existe d^ej^a et n''est pas vide : git ne peut pas y ') +
                  Acc('t^el^echarger le d^ep^ot. Choisissez un autre dossier (Modifier...).'),
                  Acc('T^el^echarger des projets'), MB_OK Or MB_WARNING);
    Exit;
  End;
  { le repertoire parent (C:\SOURCE) est cree s'il manque }
  MakeDirs(DirOf(D));
  If Not IsDir(NoSlash(DirOf(D))) Then
  Begin
    Dummy := GBox(GpFr, Acc('Impossible de cr^eer le dossier ') + NoSlash(DirOf(D)) + Acc(' (unit^e absente ou en lecture seule).'),
                  Acc('T^el^echarger des projets'), MB_OK Or MB_ERROR);
    Exit;
  End;
  A := GitArgs(GpUrl[K], D, Pull);
  GitDest := D; GitName := GpName[K]; GitUrl := GpUrl[K]; GitPull := Pull; GitMsg := '';
  GpSel := K;
  ArgBegin(P);
  ArgAdd(A);
  If Pull Then R := Ord(GitLaunch(P, D + '\')) Else R := Ord(GitLaunch(P, DirOf(D)));
  If R = 0 Then Exit;
  GpClose;
  { la fenetre Messages suit le telechargement }
  MsgClear;
  MsgAdd('git ' + Copy(A, Length(GIT_OPTS) + 2, 255), MK_INFO, -1, 0, 0);
  If Pull Then MsgAdd(Acc('Mise ^a jour de ') + GitName + ' dans ' + D + '...', MK_INFO, -1, 0, 0)
  Else MsgAdd(Acc('T^el^echargement de ') + GitName + ' (' + GitUrl + ') dans ' + D + '...', MK_INFO, -1, 0, 0);
  ShowMessages;
  If Pull Then StatusMsg := Acc('Mise ^a jour de ') + GitName + ' (git pull)...'
  Else StatusMsg := Acc('T^el^echargement de ') + GitName + ' (git clone)...';
  MenuStates;
  Redraw;
End;

{ fin de GIT.EXE : sa sortie dans la fenetre Messages, puis le dossier
  ouvert dans l'explorateur, ou l'echec explique }
Procedure GitDone(Code : LongInt);
Var Ok : Boolean; S, L : String; T, Kd : LongInt;
Begin
  T := KTicks - GitT0;
  If ROpen(GitOutN) Then
  Begin
    While RLine(S) Do
    Begin
      { GIT.EXE ecrit ses messages en page 850 : lus tels quels }
      S := TrimR(S);
      If S = '' Then Continue;
      L := LowStr(S);
      Kd := MK_INFO;
      If (Copy(L, 1, 6) = 'fatal:') Or (Copy(L, 1, 6) = 'error:') Then
      Begin
        Kd := MK_FAIL;
        If GitMsg = '' Then GitMsg := Copy(S, 1, 200);
      End;
      MsgAdd('  ' + Copy(S, 1, 250), Kd, -1, 0, 0);
    End;
    RClose;
  End;
  Ok := (Code = 0) And IsDir(GitDest + '\.git');
  S := IStr(T Div 1000) + ',' + IStr((T Mod 1000) Div 100) + ' s';
  If Ok Then
  Begin
    If GitPull Then S := Acc('Projet ') + GitName + Acc(' mis ^a jour : ') + GitDest + ' (' + S + ')'
    Else S := Acc('Projet ') + GitName + Acc(' t^el^echarg^e dans ') + GitDest + ' (' + S + ')';
    MsgAdd(S, MK_OK, -1, 0, 0);
    If MsgWin >= 0 Then Wins[MsgWin].TopL := MaxI(0, MsgCount - Rows(MsgWin));
    If ExpOpen(GitDest) Then ;
    StatusMsg := S;
    MenuStates;
    Redraw;
  End
  Else
  Begin
    If GitPull Then S := Acc('La mise ^a jour de ') + GitName + Acc(' a ^echou^e')
    Else S := Acc('Le t^el^echargement de ') + GitName + Acc(' a ^echou^e');
    If Code <> 0 Then S := S + ' (code ' + IStr(Code) + ')';
    MsgAdd(S + '.', MK_FAIL, -1, 0, 0);
    If MsgWin >= 0 Then Wins[MsgWin].TopL := MaxI(0, MsgCount - Rows(MsgWin));
    Redraw;
    LClr;
    LAdd(S + '.');
    If GitMsg <> '' Then
    Begin
      LAdd(#10#10);
      LAdd(GitMsg);
    End;
    LAdd(#10#10);
    LAdd(Acc('V^erifiez l''adresse du d^ep^ot (') + Copy(GitUrl, 1, 120) + Acc(') et l''acc^gs au r^eseau (Outils r^eseau ; ') +
         Acc('derri^gre un proxy : SET HTTPS_PROXY=http://h^ote:port dans CONFIG.SYS).'));
    LAdd(Acc(' Les messages de git sont dans la fen^xtre Messages.'));
    StatusMsg := Acc('T^el^echargement de ') + GitName + Acc(' : ^echec');
    MenuStates;
    If TestMode Then Exit;
    Dummy := LMsgBox(Acc('T^el^echarger des projets'), MB_OK Or MB_ERROR);
  End;
End;

{ minuterie 9 : GIT.EXE a-t-il fini ? (DosWaitChild sans attente) }
Procedure GitPoll;
Var Res : Array[0..1] Of LongInt; Pid, R, Sec : LongInt;
Begin
  If Not GitBusy Then Exit;
  If InModal > 0 Then Exit;
  Res[0] := 0; Res[1] := 0; Pid := 0;
  R := DosWaitChild(0, 1, LongInt(@Res), LongInt(@Pid), GitPid);
  If R = 129 Then
  Begin
    { encore en cours : les secondes dans la barre d'etat }
    Sec := (KTicks - GitT0) Div 1000;
    If Sec <> GitLastSec Then
    Begin
      GitLastSec := Sec;
      If GitPull Then StatusMsg := Acc('Mise ^a jour de ') + GitName + ' (git pull)... ' + IStr(Sec) + ' s'
      Else StatusMsg := Acc('T^el^echargement de ') + GitName + ' (git clone)... ' + IStr(Sec) + ' s';
      RedrawStatus;
    End;
    Exit;
  End;
  Dummy := WinStopTimer(Hab, Client, 9);
  GitBusy := False;
  SetWait(False);
  Close(GitOutF);
  If IOResult <> 0 Then ;
  If R <> 0 Then Res[1] := -1;
  GitDone(Res[1]);
End;

Function GpProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, Hh, K : LongInt; Rc : Array[0..3] Of LongInt; S : String;
Begin
  GpProc := 0;
  Case Msg Of
    WM_CREATE :
      Begin
        GpCl := H;
        GpLb := WinCreateWindow(H, WC_LISTBOX, 0, WS_VISIBLE Or WS_TABSTOP, 8, 122, 566, 190, H, HWND_TOP, ID_GLIST, 0, 0);
        Dummy := MkButton(H, ID_GDL, 8, 8, 104, Acc('~T^el^echarger'), True);
        Dummy := MkButton(H, ID_GADD, 118, 8, 92, '~Ajouter...', False);
        Dummy := MkButton(H, ID_GMOD, 216, 8, 100, '~Modifier...', False);
        Dummy := MkButton(H, ID_GDEL, 322, 8, 90, '~Supprimer', False);
        Dummy := MkButton(H, ID_GCLOSE, 418, 8, 76, 'Fermer', False);
        Dummy := MkButton(H, ID_GHELP, 500, 8, 74, 'Aide', False);
      End;
    WM_PAINT :
      Begin
        Hps := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
        Hh := Rc[3];
        { titres des colonnes, au-dessus du texte de la liste (marge de 8 points) }
        DlgText(Hps, Hh, 18, Hh - 334, 'Projet', CLR_BLACK);
        DlgText(Hps, Hh, 18 + 26 * CHW, Hh - 334, 'Dossier de destination', CLR_BLACK);
        K := GpSel;
        If (K >= 1) And (K <= GpN) Then
        Begin
          DlgText(Hps, Hh, 10, Hh - 112, 'Adresse : ' + Copy(GpUrl[K], 1, 60), CLR_DARKBLUE);
          DlgText(Hps, Hh, 10, Hh - 94, 'Dossier : ' + Copy(GpDir[K], 1, 60), CLR_DARKBLUE);
          DlgText(Hps, Hh, 10, Hh - 76, Acc('^Etat   : ') + GpState, CLR_BLACK);
        End
        Else DlgText(Hps, Hh, 10, Hh - 112, Acc('Aucun projet : Ajouter... pour en d^efinir un.'), CLR_DARKGRAY);
        S := Acc('T^el^echarger : GIT.EXE clone (ou pull), sortie dans la fen^xtre Messages');
        DlgText(Hps, Hh, 10, Hh - 54, S, CLR_DARKGRAY);
        Dummy := WinEndPaint(Hps);
      End;
    WM_CONTROL :
      If Lo16(Mp1) = ID_GLIST Then
      Begin
        If Hi16(Mp1) = LN_SELECT Then
        Begin
          GpSel := GpCur;
          GpShowSel;
        End
        Else If Hi16(Mp1) = LN_ENTER Then
        Begin
          If GeFr = 0 Then GpDownload(GpCur);
        End;
      End;
    WM_COMMAND :
      Begin
        K := Lo16(Mp1);
        If (GeFr <> 0) And (K <> ID_GHELP) And (K <> ID_GCLOSE) And (K <> ID_DCANCEL) Then
        Begin
          { la boite Ajouter / Modifier est ouverte : elle d'abord }
          Dummy := WinSetActiveWindow(HWND_DESKTOP, GeFr);
          Exit;
        End;
        Case K Of
          ID_GDL : If GpCur > 0 Then GpDownload(GpCur)
                   Else Dummy := GBox(GpFr, Acc('Choisissez un projet dans la liste.'), Acc('T^el^echarger des projets'),
                                      MB_OK Or MB_INFORMATION);
          ID_GADD : GpEdit(0);
          ID_GMOD : If GpCur > 0 Then GpEdit(GpCur);
          ID_GDEL : If GpCur > 0 Then GpDelete(GpCur);
          ID_GHELP : GpHelp;
        Else
          GpClose;
        End;
      End;
    WM_CHAR :
      If KeyDown(Mp1) And (Hi16(Mp2) = VK_ESC) Then GpClose
      Else If KeyDown(Mp1) And (Hi16(Mp2) = VK_F1) Then GpHelp
      Else If KeyDown(Mp1) And ((Hi16(Mp2) = VK_ENTER) Or (Hi16(Mp2) = VK_NEWLINE)) Then
      Begin
        If GpCur > 0 Then GpDownload(GpCur);
      End
      Else GpProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
    WM_CLOSE : GpClose;
  Else
    GpProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ Fichier, Telecharger un projet... }
Procedure ShowGitDlg;
Var Cl : LongInt;
Begin
  If GpFr <> 0 Then
  Begin
    If GeFr <> 0 Then Dummy := WinSetActiveWindow(HWND_DESKTOP, GeFr)
    Else Dummy := WinSetActiveWindow(HWND_DESKTOP, GpFr);
    Exit;
  End;
  If (GpSel < 1) Or (GpSel > GpN) Then GpSel := 1;
  If GpN = 0 Then GpSel := 0;
  GpFr := OpenBox('RDGIT', Acc('T^el^echarger des projets'), 592, 376, Cl);
  If GpFr = 0 Then Exit;
  GpFill;
  If GpLb <> 0 Then Dummy := WinSetFocus(HWND_DESKTOP, GpLb);
End;

{ ==================================================================== }
{ Options du compilateur                                                }
{ ==================================================================== }
{ Cible (/T:), edition (--edition), pause apres l'execution, -O,
  -C overflow-checks, /NOWARN, /NOCHECKS, /STACK:, repertoires de modules
  (/I:), cfg (/D:), executable (/O:), limite d'erreurs (/ERRLIMIT:),
  autres options et chemin de RUSTC.EXE ; RUSTDEV.INI les garde. }

Const
  ID_OE15 = 60; ID_OE18 = 61; ID_OE21 = 62; ID_OOPT = 63; ID_OOVF = 64; ID_OGRP2 = 59;

Procedure OptFill(H : LongInt; Def : Boolean);
Var T : LongInt; E : String;
Begin
  If Def Then
  Begin
    T := TG_OS2;
    E := '2021';
    SetCheck(H, ID_OPAUSE, True);
    SetCheck(H, ID_OOPT, False);
    SetCheck(H, ID_OOVF, True);
    Dummy := WinSetWindowText(WinWindowFromID(H, ID_OINC), Z(''));
    Dummy := WinSetWindowText(WinWindowFromID(H, ID_ODEFS), Z(''));
    Dummy := WinSetWindowText(WinWindowFromID(H, ID_OOUT), Z(''));
    Dummy := WinSetWindowText(WinWindowFromID(H, ID_OERR), Z('100'));
    Dummy := WinSetWindowText(WinWindowFromID(H, ID_OEXTRA), Z(''));
    Dummy := WinSetWindowText(WinWindowFromID(H, ID_ORUSTC), Z(''));
    Dummy := WinSetWindowText(WinWindowFromID(H, ID_OSTACK), Z(''));
    SetCheck(H, ID_ONOWARN, False);
    SetCheck(H, ID_ONOCHK, False);
  End
  Else
  Begin
    T := Target;
    E := OptEd;
  End;
  SetCheck(H, ID_OOS2, T = TG_OS2);
  SetCheck(H, ID_OWIN, T = TG_WIN);
  SetCheck(H, ID_ODOS, T = TG_DOS);
  SetCheck(H, ID_OE15, E = '2015');
  SetCheck(H, ID_OE18, E = '2018');
  SetCheck(H, ID_OE21, (E <> '2015') And (E <> '2018'));
End;

Procedure OptClose(Ok : Boolean);
Var S : String; V, E : LongInt;
Begin
  If OptFr = 0 Then Exit;
  If Ok Then
  Begin
    OptPause := CtlChecked(OptCl, ID_OPAUSE);
    OptOpt := CtlChecked(OptCl, ID_OOPT);
    OptOverflow := CtlChecked(OptCl, ID_OOVF);
    If CtlChecked(OptCl, ID_OE15) Then OptEd := '2015'
    Else If CtlChecked(OptCl, ID_OE18) Then OptEd := '2018'
    Else OptEd := '2021';
    OptInc := CtlText(OptCl, ID_OINC);
    OptDefs := CtlText(OptCl, ID_ODEFS);
    OptOut := CtlText(OptCl, ID_OOUT);
    Val(CtlText(OptCl, ID_OERR), V, E);
    If (E = 0) And (V >= 1) And (V <= 1000) Then OptErrLim := V;
    OptExtra := CtlText(OptCl, ID_OEXTRA);
    S := CtlText(OptCl, ID_ORUSTC);
    If S <> '' Then RustcFixed := UpStr(FullPath(S)) Else RustcFixed := '';
    OptNoWarn := CtlChecked(OptCl, ID_ONOWARN);
    OptNoChecks := CtlChecked(OptCl, ID_ONOCHK);
    S := CtlText(OptCl, ID_OSTACK);
    Val(S, V, E);
    If S = '' Then OptStack := 0
    Else If (E = 0) And (V >= 4096) And (V <= 16777216) Then OptStack := V;
    If CtlChecked(OptCl, ID_OWIN) Then SetTarget(TG_WIN)
    Else If CtlChecked(OptCl, ID_ODOS) Then SetTarget(TG_DOS)
    Else SetTarget(TG_OS2);
    { la prochaine execution recompile }
    LastSig := '';
    IniSave;
    StatusMsg := 'Options de RUSTC : /T:' + TargetOpt(Target) + ' --edition ' + OptEd;
    If OptOpt Then StatusMsg := StatusMsg + ' -O';
    If Not OptOverflow Then StatusMsg := StatusMsg + ' -C overflow-checks=off';
    If OptNoWarn Then StatusMsg := StatusMsg + ' /NOWARN';
    If OptNoChecks Then StatusMsg := StatusMsg + ' /NOCHECKS';
    If OptStack > 0 Then StatusMsg := StatusMsg + ' /STACK:' + IStr(OptStack);
    If Trim(OptInc) <> '' Then StatusMsg := StatusMsg + ' /I:' + Trim(OptInc);
    If Trim(OptDefs) <> '' Then StatusMsg := StatusMsg + ' /D:' + Trim(OptDefs);
  End;
  KillBox(OptFr);
  OptFr := 0; OptCl := 0;
  MenuStates;
  Redraw;
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
End;


Function OptProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, Hh : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  OptProc := 0;
  Case Msg Of
    WM_CREATE :
      Begin
        OptCl := H;
        Dummy := WinCreateWindow(H, WC_STATIC, Z('Cible'), WS_VISIBLE Or SS_GROUPBOX, 8, 364, 458, 48, H, HWND_TOP,
                                 ID_OGRP, 0, 0);
        Dummy := MkRadio(H, ID_OOS2, 20, 372, 140, 'OS/2', Target = TG_OS2, True);
        Dummy := MkRadio(H, ID_OWIN, 170, 372, 140, 'Windows (PE)', Target = TG_WIN, False);
        Dummy := MkRadio(H, ID_ODOS, 320, 372, 130, 'DOS (MZ)', Target = TG_DOS, False);
        Dummy := WinCreateWindow(H, WC_STATIC, Z(Acc('^Edition du Rust (--edition)')), WS_VISIBLE Or SS_GROUPBOX,
                                 8, 312, 458, 48, H, HWND_TOP, ID_OGRP2, 0, 0);
        Dummy := MkRadio(H, ID_OE15, 20, 320, 140, '2015', OptEd = '2015', True);
        Dummy := MkRadio(H, ID_OE18, 170, 320, 140, '2018', OptEd = '2018', False);
        Dummy := MkRadio(H, ID_OE21, 320, 320, 130, '2021', (OptEd <> '2015') And (OptEd <> '2018'), False);
        Dummy := MkCheck(H, ID_OPAUSE, 12, 286, 232, Acc('Pause apr^gs l''ex^ecution'), OptPause);
        Dummy := MkCheck(H, ID_OOPT, 246, 286, 220, 'Optimiser (-O, release)', OptOpt);
        Dummy := MkCheck(H, ID_OOVF, 12, 262, 232, Acc('D^ebordements v^erifi^es'), OptOverflow);
        Dummy := MkCheck(H, ID_ONOWARN, 246, 262, 220, 'Sans avertissements', OptNoWarn);
        Dummy := MkCheck(H, ID_ONOCHK, 12, 238, 232, Acc('Sans contr^oles (/NOCHECKS)'), OptNoChecks);
        If OptStack > 0 Then Dummy := MkEntry(H, ID_OSTACK, 382, 239, 82, IStr(OptStack))
        Else Dummy := MkEntry(H, ID_OSTACK, 382, 239, 82, '');
        Dummy := MkEntry(H, ID_OINC, 214, 210, 250, OptInc);
        Dummy := MkEntry(H, ID_ODEFS, 214, 184, 250, OptDefs);
        Dummy := MkEntry(H, ID_OOUT, 214, 158, 250, OptOut);
        Dummy := MkEntry(H, ID_OERR, 214, 132, 60, IStr(OptErrLim));
        Dummy := MkEntry(H, ID_OEXTRA, 214, 106, 250, OptExtra);
        Dummy := MkEntry(H, ID_ORUSTC, 214, 80, 250, RustcFixed);
        Dummy := MkButton(H, ID_DOK, 12, 10, 84, 'OK', True);
        Dummy := MkButton(H, ID_DCANCEL, 102, 10, 84, 'Annuler', False);
        Dummy := MkButton(H, ID_ODEF, 192, 10, 100, Acc('Par d^efaut'), False);
        Dummy := MkButton(H, ID_OHELP, 330, 10, 134, 'Aide de RUSTC', False);
      End;
    WM_PAINT :
      Begin
        Hps := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
        Hh := Rc[3];
        DlgText(Hps, Hh, 250, Hh - 256, 'Pile (/STACK:) :', CLR_BLACK);
        DlgText(Hps, Hh, 12, Hh - 228, Acc('Modules (/I:) :'), CLR_BLACK);
        DlgText(Hps, Hh, 12, Hh - 202, 'cfg (/D:) :', CLR_BLACK);
        DlgText(Hps, Hh, 12, Hh - 176, Acc('Ex^ecutable (/O:) :'), CLR_BLACK);
        DlgText(Hps, Hh, 12, Hh - 150, Acc('Limite d''erreurs :'), CLR_BLACK);
        DlgText(Hps, Hh, 12, Hh - 124, 'Autres options :', CLR_BLACK);
        DlgText(Hps, Hh, 12, Hh - 98, 'RUSTC.EXE :', CLR_BLACK);
        DlgText(Hps, Hh, 12, Hh - 72, Acc('Listes s^epar^ees par ; (projet : Cargo.toml ou .RSP).'),
                CLR_DARKGRAY);
        DlgText(Hps, Hh, 12, Hh - 56, Acc('Champs vides : par d^efaut (RUSTC : EDI, C:\, PATH).'),
                CLR_DARKGRAY);
        Dummy := WinEndPaint(Hps);
      End;
    WM_COMMAND :
      Case Lo16(Mp1) Of
        ID_DOK : OptClose(True);
        ID_ODEF : OptFill(H, True);
        ID_OHELP : ShowTextWin('Le compilateur RUSTC', 'OPT');
      Else
        OptClose(False);
      End;
    WM_CHAR :
      If KeyDown(Mp1) And (Hi16(Mp2) = VK_ESC) Then OptClose(False)
      Else If KeyDown(Mp1) And ((Hi16(Mp2) = VK_ENTER) Or (Hi16(Mp2) = VK_NEWLINE)) Then OptClose(True)
      Else OptProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
    WM_CLOSE : OptClose(False);
  Else
    OptProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Procedure ShowOptions;
Var Cl : LongInt;
Begin
  If OptFr <> 0 Then
  Begin
    Dummy := WinSetActiveWindow(HWND_DESKTOP, OptFr);
    Exit;
  End;
  OptFr := OpenBox('RDOPTS', 'Options du compilateur Rust (RUSTC)', 480, 452, Cl);
  If OptCl <> 0 Then Dummy := WinSetFocus(HWND_DESKTOP, WinWindowFromID(OptCl, ID_OINC));
End;
{ ==================================================================== }
{ Menus                                                                 }
{ ==================================================================== }

Procedure MB(V : LongInt);
Begin
  MenuT[MenuLen] := V And 255;
  Inc(MenuLen);
End;

Procedure MW(V : LongInt);
Begin
  MB(V And 255); MB((V Shr 8) And 255);
End;

Function MenuOpen : LongInt;
Begin
  MenuOpen := MenuLen;
  MW(0); MW(0); MW(0);
End;

Procedure MenuClose(H, Count : LongInt);
Begin
  WrW(LongInt(@MenuT) + H, MenuLen - H);
  WrW(LongInt(@MenuT) + H + 4, Count);
End;

Procedure MItem(Style, Attr, Id : LongInt; S : String);
Var K : LongInt;
Begin
  MW(Style); MW(Attr); MW(Id);
  If (Style And MIS_SEPARATOR) = 0 Then
  Begin
    For K := 1 To Length(S) Do MB(Ord(S[K]));
    MB(0);
  End;
End;

Procedure MSep;
Begin
  MItem(MIS_SEPARATOR, 0, 0, '');
End;

Function ChkA(B : Boolean) : LongInt;
Begin
  If B Then ChkA := MIA_CHECKED Else ChkA := 0;
End;

{ attribut d'un element (recherche dans les sous-menus) }
Procedure MenuAttr(Id, Mask : LongInt; On : Boolean);
Begin
  If (MenuHw = 0) Or TestMode Then Exit;
  If On Then Dummy := WinSendMsg(MenuHw, MM_SETITEMATTR, Id Or $10000, Mask Or (Mask Shl 16))
  Else Dummy := WinSendMsg(MenuHw, MM_SETITEMATTR, Id Or $10000, Mask);
End;

{ sous-menu de l'element Id }
Function SubMenu(Id : LongInt) : LongInt;
Var It : Array[0..3] Of LongInt;
Begin
  SubMenu := 0;
  If (MenuHw = 0) Or TestMode Then Exit;
  FillChar(It, SizeOf(It), 0);
  If WinSendMsg(MenuHw, MM_QUERYITEM, Id Or $10000, LongInt(@It)) <> 0 Then SubMenu := It[2];
End;

Procedure MenuInsert(Sub, Style, Attr, Id : LongInt; S : String);
Var It : Array[0..3] Of LongInt;
Begin
  It[0] := $FFFF Or (Style Shl 16);
  It[1] := Attr Or (Id Shl 16);
  It[2] := 0; It[3] := 0;
  PutZ(LongInt(@TxtBuf), S);
  Dummy := WinSendMsg(Sub, MM_INSERTITEM, LongInt(@It), LongInt(@TxtBuf));
End;

{ menu Fenetre : la liste des fenetres ouvertes (a jour a chaque
  ouverture ou fermeture, le menu est pret avant d'etre deroule) }
Procedure UpdateWinMenu;
Var Sub, K, A, T : LongInt; S : String;
Begin
  Sub := SubMenu(600);
  If Sub = 0 Then Exit;
  For K := CM_WIN0 - 1 To CM_WIN0 + MAXWIN - 1 Do Dummy := WinSendMsg(Sub, MM_DELETEITEM, K, 0);
  If NZ = 0 Then Exit;
  MenuInsert(Sub, MIS_SEPARATOR, 0, CM_WIN0 - 1, '');
  T := TopWin;
  For K := 0 To MAXWIN - 1 Do
    If Wins[K].Used Then
    Begin
      If K = T Then A := MIA_CHECKED Else A := 0;
      S := WinTitle(K);
      If Wins[K].Num < 10 Then S := '~' + IStr(Wins[K].Num) + ' ' + S Else S := IStr(Wins[K].Num) + ' ' + S;
      MenuInsert(Sub, MIS_TEXT, A, CM_WIN0 + K, Copy(S, 1, 60));
    End;
End;

{ Fichier, Fichiers recents }
Procedure BuildRecentMenu;
Var Sub, K, N : LongInt;
Begin
  Sub := SubMenu(CM_RECMENU);
  If Sub = 0 Then Exit;
  For K := CM_REC0 To CM_RECNONE Do Dummy := WinSendMsg(Sub, MM_DELETEITEM, K, 0);
  N := 0;
  For K := 1 To MAXREC Do
    If Recent[K] <> '' Then
    Begin
      MenuInsert(Sub, MIS_TEXT, 0, CM_REC0 + K - 1, '~' + IStr(K) + ' ' + Copy(Recent[K], 1, 56));
      Inc(N);
    End;
  If N = 0 Then MenuInsert(Sub, MIS_TEXT, MIA_DISABLED, CM_RECNONE, '(aucun)');
End;

{ Fichier, Dossiers recents (explorateur) }
Procedure BuildPRecentMenu;
Var Sub, K, N : LongInt;
Begin
  Sub := SubMenu(CM_PRECMENU);
  If Sub = 0 Then Exit;
  For K := CM_PREC0 To CM_PRECNONE Do Dummy := WinSendMsg(Sub, MM_DELETEITEM, K, 0);
  N := 0;
  For K := 1 To MAXPREC Do
    If PRecent[K] <> '' Then
    Begin
      MenuInsert(Sub, MIS_TEXT, 0, CM_PREC0 + K - 1, '~' + IStr(K) + ' ' + Copy(PRecent[K], 1, 56));
      Inc(N);
    End;
  If N = 0 Then MenuInsert(Sub, MIS_TEXT, MIA_DISABLED, CM_PRECNONE, '(aucun)');
End;

Procedure MenuStates;
Var W : LongInt;
Begin
  { Fichier, Encodage (sources UTF-8) : le source actif }
  W := SrcWin;
  MenuAttr(CM_ENCUTF8, MIA_CHECKED, (W >= 0) And (Wins[W].Enc = EN_UTF8));
  MenuAttr(CM_ENCBOM, MIA_CHECKED, (W >= 0) And (Wins[W].Enc = EN_BOM));
  MenuAttr(CM_ENC850, MIA_CHECKED, (W >= 0) And (Wins[W].Enc = EN_850));
  MenuAttr(CM_REOPENU8, MIA_DISABLED, (W < 0) Or (Wins[W].FileName = '') Or (Wins[W].Caption <> ''));
  MenuAttr(CM_REOPEN850, MIA_DISABLED, (W < 0) Or (Wins[W].FileName = '') Or (Wins[W].Caption <> ''));
  MenuAttr(CM_STOP, MIA_DISABLED, Not CompBusy);
  MenuAttr(CM_DIRCLOSE, MIA_DISABLED, ExpDir = '');
  MenuAttr(CM_VTOOL, MIA_CHECKED, ShowTool);
  MenuAttr(CM_VSTATUS, MIA_CHECKED, ShowStatus);
  MenuAttr(CM_VLINES, MIA_CHECKED, ShowLines);
  MenuAttr(CM_TOS2, MIA_CHECKED, Target = TG_OS2);
  MenuAttr(CM_TWIN, MIA_CHECKED, Target = TG_WIN);
  MenuAttr(CM_TDOS, MIA_CHECKED, Target = TG_DOS);
  MenuAttr(CM_PAUSE, MIA_CHECKED, OptPause);
  { Cargo.toml n'est jamais reecrit : ses fichiers viennent des modules }
  MenuAttr(CM_PADD, MIA_DISABLED, ProjKind <> PK_RSP);
  MenuAttr(CM_PADDF, MIA_DISABLED, ProjKind <> PK_RSP);
  MenuAttr(CM_PREMOVE, MIA_DISABLED, ProjKind <> PK_RSP);
  MenuAttr(CM_PFILES, MIA_DISABLED, ProjName = '');
  MenuAttr(CM_PCLOSE, MIA_DISABLED, ProjName = '');
  MenuAttr(CM_PBIN, MIA_DISABLED, ProjBinN = 0);
  MenuAttr(CM_PINFO, MIA_DISABLED, ProjName = '');
End;

{ barre de menus a la facon d'OS/2 : Fichier, Edition, Recherche, Projet,
  Compiler, Executer, Outils, Fenetre, Aide (neuf menus : la barre tient
  sur une ligne a 640 points) }
Procedure BuildMenu;
Var H0, H1, H2, K, N : LongInt;
Begin
  MenuLen := 0;
  H0 := MenuOpen;
  { Fichier }
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 100, '~Fichier');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_NEW, '~Nouveau' + Chr(9) + 'Ctrl+N');
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, CM_TPLMENU, Acc('Nouveau ^a partir d''un ~mod^gle'));
  H2 := MenuOpen;
  N := TplCount;
  If N > 8 Then N := 8;
  For K := 1 To N Do MItem(MIS_TEXT, 0, CM_TPL0 + K - 1, TplName(K));
  MenuClose(H2, N);
  MItem(MIS_TEXT, 0, CM_OPEN, '~Ouvrir...' + Chr(9) + 'Ctrl+O');
  MItem(MIS_TEXT, 0, CM_EXAMPLES, 'E~xemples...');
  { demande 378 : explorateur de dossier, puis les depots Git a telecharger }
  MItem(MIS_TEXT, 0, CM_OPENDIR, 'Ouvrir un ~dossier...');
  MItem(MIS_TEXT, MIA_DISABLED, CM_DIRCLOSE, 'Fermer ~le dossier');
  MSep;
  MItem(MIS_TEXT, 0, CM_GITDL, Acc('T^el^echarger un ~projet...'));
  MSep;
  MItem(MIS_TEXT, 0, CM_SAVE, '~Enregistrer' + Chr(9) + 'F2');
  MItem(MIS_TEXT, 0, CM_SAVEAS, 'Enregistrer ~sous...');
  MItem(MIS_TEXT, 0, CM_SAVEALL, 'Enregistrer ~tout');
  { sources UTF-8 : encodage du source (coche : celui de l'enregistrement) }
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, CM_ENCMENU, 'Encod~age');
  H2 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_ENCUTF8, '~UTF-8');
  MItem(MIS_TEXT, 0, CM_ENCBOM, 'UTF-8 avec ~BOM');
  MItem(MIS_TEXT, 0, CM_ENC850, 'Page de codes ~850');
  MSep;
  MItem(MIS_TEXT, 0, CM_REOPENU8, 'Rouvrir en U~TF-8');
  MItem(MIS_TEXT, 0, CM_REOPEN850, 'Rouvrir en ~page 850');
  MenuClose(H2, 6);
  MItem(MIS_TEXT, 0, CM_CLOSE, '~Fermer' + Chr(9) + 'Alt+F3');
  MSep;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, CM_RECMENU, Acc('Fichiers ~r^ecents'));
  H2 := MenuOpen;
  MItem(MIS_TEXT, MIA_DISABLED, CM_RECNONE, '(aucun)');
  MenuClose(H2, 1);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, CM_PRECMENU, Acc('Dossiers r^e~cents'));
  H2 := MenuOpen;
  MItem(MIS_TEXT, MIA_DISABLED, CM_PRECNONE, '(aucun)');
  MenuClose(H2, 1);
  MSep;
  MItem(MIS_TEXT, 0, CM_EXIT, '~Quitter' + Chr(9) + 'Alt+X');
  MenuClose(H1, 19);
  { Edition }
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 200, '~Edition');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_UNDO, '~Annuler' + Chr(9) + 'Ctrl+Z');
  MItem(MIS_TEXT, 0, CM_REDO, Acc('~R^etablir') + Chr(9) + 'Ctrl+Y');
  MSep;
  MItem(MIS_TEXT, 0, CM_CUT, '~Couper' + Chr(9) + 'Ctrl+X');
  MItem(MIS_TEXT, 0, CM_COPY, 'C~opier' + Chr(9) + 'Ctrl+C');
  MItem(MIS_TEXT, 0, CM_PASTE, 'Co~ller' + Chr(9) + 'Ctrl+V');
  MItem(MIS_TEXT, 0, CM_CLEAR, '~Supprimer' + Chr(9) + 'Suppr');
  MItem(MIS_TEXT, 0, CM_SELALL, Acc('~Tout s^electionner') + Chr(9) + 'Ctrl+A');
  MSep;
  MItem(MIS_TEXT, 0, CM_COMMENT, 'Co~mmenter //' + Chr(9) + 'Ctrl+K');
  MItem(MIS_TEXT, 0, CM_UNCOMMENT, Acc('~D^ecommenter') + Chr(9) + 'Ctrl+U');
  MItem(MIS_TEXT, 0, CM_INDENT, '~Indenter' + Chr(9) + 'Tab');
  MItem(MIS_TEXT, 0, CM_UNINDENT, Acc('D^esi~ndenter') + Chr(9) + 'Maj+Tab');
  MenuClose(H1, 13);
  { Recherche }
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 250, '~Recherche');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_FIND, '~Rechercher...' + Chr(9) + 'Ctrl+F');
  MItem(MIS_TEXT, 0, CM_FINDNEXT, 'Rechercher le ~suivant' + Chr(9) + 'F3');
  MItem(MIS_TEXT, 0, CM_REPLACE, 'Re~mplacer...' + Chr(9) + 'Ctrl+H');
  MSep;
  MItem(MIS_TEXT, 0, CM_GOTO, Acc('~Aller ^a la ligne...') + Chr(9) + 'Ctrl+G');
  MItem(MIS_TEXT, 0, CM_MATCH, Acc('~Accolade, parenth^gse correspondante') + Chr(9) + 'Ctrl+B');
  MSep;
  MItem(MIS_TEXT, 0, CM_SYMBOLS, 'S~tructure du fichier...' + Chr(9) + 'Ctrl+L');
  MItem(MIS_TEXT, 0, CM_GODEF, Acc('Aller ^a la ~d^efinition') + Chr(9) + 'F12');
  MItem(MIS_TEXT, 0, CM_OPENMOD, Acc('Ouvrir le ~module (mod nom;)') + Chr(9) + 'Ctrl+E');
  MenuClose(H1, 10);
  { Projet }
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 400, '~Projet');
  H1 := MenuOpen;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, CM_TGTMENU, '~Cible');
  H2 := MenuOpen;
  MItem(MIS_TEXT, ChkA(Target = TG_OS2), CM_TOS2, '~OS/2');
  MItem(MIS_TEXT, ChkA(Target = TG_WIN), CM_TWIN, '~Windows (PE)');
  MItem(MIS_TEXT, ChkA(Target = TG_DOS), CM_TDOS, '~DOS (MZ)');
  MenuClose(H2, 3);
  MItem(MIS_TEXT, 0, CM_OPTIONS, '~Options du compilateur...');
  MSep;
  MItem(MIS_TEXT, 0, CM_PCARGO, 'Nouveau projet Car~go...');
  MItem(MIS_TEXT, 0, CM_PNEW, '~Nouveau projet .RSP...');
  MItem(MIS_TEXT, 0, CM_POPEN, 'Ou~vrir un projet (Cargo.toml, .RSP)...');
  MItem(MIS_TEXT, 0, CM_PBIN, '~Programme...');
  MItem(MIS_TEXT, 0, CM_PINFO, '~Informations du projet...');
  MSep;
  MItem(MIS_TEXT, 0, CM_PADD, '~Ajouter le fichier actif');
  MItem(MIS_TEXT, 0, CM_PADDF, 'Ajouter des ~fichiers...');
  MItem(MIS_TEXT, 0, CM_PREMOVE, '~Retirer le fichier actif');
  MItem(MIS_TEXT, 0, CM_PFILES, 'Fichiers du pro~jet...');
  MItem(MIS_TEXT, 0, CM_PCLOSE, 'F~ermer le projet');
  MenuClose(H1, 14);
  { Compiler }
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 500, '~Compiler');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_COMPILE, '~Compiler' + Chr(9) + 'F9');
  MItem(MIS_TEXT, 0, CM_SYNTAX, Acc('~V^erifier la syntaxe') + Chr(9) + 'Maj+F9');
  MItem(MIS_TEXT, 0, CM_COMPALL, 'Compiler ~tout');
  MSep;
  MItem(MIS_TEXT, MIA_DISABLED, CM_STOP, Acc('~Arr^xter') + Chr(9) + Acc('^Echap'));
  MSep;
  MItem(MIS_TEXT, 0, CM_NEXTERR, 'Erreur ~suivante' + Chr(9) + 'F8');
  MItem(MIS_TEXT, 0, CM_PREVERR, Acc('Erreur ~pr^ec^edente') + Chr(9) + 'Maj+F8');
  MSep;
  MItem(MIS_TEXT, 0, CM_INFO, '~Information...');
  MenuClose(H1, 10);
  { Executer }
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 550, Acc('E~x^ecuter'));
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_RUN, Acc('~Ex^ecuter') + Chr(9) + 'Ctrl+F9');
  MItem(MIS_TEXT, 0, CM_PARAMS, Acc('~Param^gtres d''ex^ecution...'));
  MSep;
  MItem(MIS_TEXT, ChkA(OptPause), CM_PAUSE, Acc('P~ause apr^gs l''ex^ecution'));
  MenuClose(H1, 4);
  { Outils }
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 300, '~Outils');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_VMSG, Acc('Fen^xtre ~Messages'));
  MItem(MIS_TEXT, ChkA(ShowTool), CM_VTOOL, '~Barre d''outils');
  MItem(MIS_TEXT, ChkA(ShowStatus), CM_VSTATUS, Acc('Barre d''^e~tat'));
  MItem(MIS_TEXT, ChkA(ShowLines), CM_VLINES, Acc('~Num^eros de ligne'));
  MSep;
  MItem(MIS_TEXT, 0, CM_OPTIONS, Acc('~Options (cible, r^epertoires)...'));
  MenuClose(H1, 6);
  { Fenetre }
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 600, Acc('Fe~n^xtre'));
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_CASCADE, '~Cascade');
  MItem(MIS_TEXT, 0, CM_TILE, Acc('~Mosa^tque'));
  MItem(MIS_TEXT, 0, CM_NEXT, '~Suivante' + Chr(9) + 'F6');
  MItem(MIS_TEXT, 0, CM_WINLIST, '~Liste...' + Chr(9) + 'Alt+0');
  MSep;
  MItem(MIS_TEXT, 0, CM_CLOSEALL, '~Fermer tout');
  MenuClose(H1, 6);
  { Aide }
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 700, 'A~ide');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_HELP, '~Aide de Rust Developer');
  MItem(MIS_TEXT, 0, CM_HELPWORD, 'Aide sur l''~identificateur' + Chr(9) + 'F1');
  MItem(MIS_TEXT, 0, CM_KEYS, '~Touches');
  MSep;
  MItem(MIS_TEXT, 0, CM_LANG, '~Langage Rust');
  MItem(MIS_TEXT, 0, CM_LIBS, Acc('~Biblioth^gque standard (std)'));
  MItem(MIS_TEXT, 0, CM_MACROS, '~Macros (println!, vec!...)');
  MItem(MIS_TEXT, 0, CM_CARGOHLP, 'Projets ~Cargo et .RSP');
  MItem(MIS_TEXT, 0, CM_HELPOPT, 'Compilateur ~RUSTC (options)');
  MSep;
  MItem(MIS_TEXT, 0, CM_ABOUT, 'A ~propos de Rust Developer...');
  MenuClose(H1, 11);
  MenuClose(H0, 9);
  MenuHw := WinCreateMenu(Frame, LongInt(@MenuT));
  BuildRecentMenu;
  BuildPRecentMenu;
  UpdateWinMenu;
End;

Procedure SetTarget(T : LongInt);
Begin
  Target := T;
  MenuAttr(CM_TOS2, MIA_CHECKED, T = TG_OS2);
  MenuAttr(CM_TWIN, MIA_CHECKED, T = TG_WIN);
  MenuAttr(CM_TDOS, MIA_CHECKED, T = TG_DOS);
  StatusMsg := 'Cible : ' + TargetName(T);
  Redraw;
End;

{ menu contextuel au point (X, Y) de PM }
Procedure ShowContext(X, Y : LongInt);
Var H0, W, A, N : LongInt;
Begin
  W := TopWin;
  If W < 0 Then Exit;
  MenuLen := 0;
  H0 := MenuOpen;
  If Wins[W].Kind = WK_TREE Then
  Begin
    If (TrSel >= 0) And (TrSel < TrN) Then A := 0 Else A := MIA_DISABLED;
    MItem(MIS_TEXT, A, CM_TREEOPEN, '~Ouvrir' + Chr(9) + Acc('Entr^ee'));
    MItem(MIS_TEXT, 0, CM_TREEREF, '~Actualiser');
    MSep;
    MItem(MIS_TEXT, 0, CM_OPENDIR, 'Ouvrir un ~dossier...');
    MItem(MIS_TEXT, 0, CM_DIRCLOSE, '~Fermer le dossier');
    N := 5;
  End
  Else If Wins[W].Kind = WK_MSG Then
  Begin
    If (MsgSel >= 0) And (MsgSel < MsgCount) Then A := 0 Else A := MIA_DISABLED;
    MItem(MIS_TEXT, A, CM_MSGGO, Acc('~Aller ^a ce message') + Chr(9) + Acc('Entr^ee'));
    MItem(MIS_TEXT, A, CM_MSGCOPY, '~Copier ce message');
    MSep;
    MItem(MIS_TEXT, 0, CM_NEXTERR, 'Erreur ~suivante' + Chr(9) + 'F8');
    MItem(MIS_TEXT, 0, CM_PREVERR, Acc('Erreur ~pr^ec^edente') + Chr(9) + 'Maj+F8');
    MSep;
    MItem(MIS_TEXT, 0, CM_MSGCLR, '~Effacer les messages');
    N := 7;
  End
  Else
  Begin
    If HasSel(W) Then A := 0 Else A := MIA_DISABLED;
    MItem(MIS_TEXT, A, CM_CUT, '~Couper' + Chr(9) + 'Ctrl+X');
    MItem(MIS_TEXT, A, CM_COPY, 'C~opier' + Chr(9) + 'Ctrl+C');
    MItem(MIS_TEXT, 0, CM_PASTE, 'Co~ller' + Chr(9) + 'Ctrl+V');
    MItem(MIS_TEXT, A, CM_CLEAR, '~Supprimer' + Chr(9) + 'Suppr');
    MItem(MIS_TEXT, 0, CM_SELALL, Acc('~Tout s^electionner') + Chr(9) + 'Ctrl+A');
    MSep;
    MItem(MIS_TEXT, 0, CM_COMMENT, 'Co~mmenter' + Chr(9) + 'Ctrl+K');
    MItem(MIS_TEXT, 0, CM_UNCOMMENT, Acc('~D^ecommenter') + Chr(9) + 'Ctrl+U');
    MItem(MIS_TEXT, 0, CM_MATCH, Acc('Accolade co~rrespondante') + Chr(9) + 'Ctrl+B');
    MItem(MIS_TEXT, 0, CM_GODEF, Acc('Aller ^a la ~d^efinition') + Chr(9) + 'F12');
    MItem(MIS_TEXT, 0, CM_OPENMOD, 'Ouvrir le mod~ule' + Chr(9) + 'Ctrl+E');
    MItem(MIS_TEXT, 0, CM_SYMBOLS, 'Structure du ~fichier' + Chr(9) + 'Ctrl+L');
    MSep;
    MItem(MIS_TEXT, 0, CM_FIND, 'Rec~hercher...' + Chr(9) + 'Ctrl+F');
    MItem(MIS_TEXT, 0, CM_GOTO, Acc('~Aller ^a la ligne...') + Chr(9) + 'Ctrl+G');
    MSep;
    MItem(MIS_TEXT, 0, CM_COMPILE, 'Compil~er' + Chr(9) + 'F9');
    MItem(MIS_TEXT, 0, CM_SYNTAX, Acc('~V^erifier la syntaxe') + Chr(9) + 'Maj+F9');
    MItem(MIS_TEXT, 0, CM_RUN, Acc('Ex^ecute~r') + Chr(9) + 'Ctrl+F9');
    N := 19;
  End;
  MenuClose(H0, N);
  If CtxMenu <> 0 Then Dummy := WinDestroyWindow(CtxMenu);
  CtxMenu := WinCreateMenu(HWND_DESKTOP, LongInt(@MenuT));
  If CtxMenu <> 0 Then Dummy := WinPopupMenu(Client, Client, CtxMenu, X, Y, 0, 0);
End;

{ Maj+F10 : menu contextuel au curseur du texte }
Procedure ContextAtCursor;
Var W, X1, Y1, X2, Y2, X, Y : LongInt;
Begin
  W := TopWin;
  If W < 0 Then Exit;
  TextArea(W, X1, Y1, X2, Y2);
  If Wins[W].Kind = WK_TREE Then
  Begin
    X := X1 + 40;
    Y := MinI(Y2 - 1, MaxI(Y1, Y1 + (TrSel - Wins[W].TopL + 1) * CHH));
  End
  Else If Wins[W].Kind = WK_MSG Then
  Begin
    X := X1 + 40;
    Y := MinI(Y2 - 1, MaxI(Y1, Y1 + (MsgSel - Wins[W].TopL + 1) * CHH));
  End
  Else
  Begin
    X := MinI(X2 - 1, MaxI(X1, TextX0(W) + (Wins[W].CX - Wins[W].LeftC) * CHW));
    Y := MinI(Y2 - 1, MaxI(Y1, Y1 + (Wins[W].CY - Wins[W].TopL + 1) * CHH));
  End;
  ShowContext(X, CH - 1 - Y);
End;

Procedure ShowKeys;
Begin
  LClr;
  LAdd(Acc('F1 aide sur l''identificateur, F2/Ctrl+S enregistrer, Ctrl+O ouvrir, Ctrl+N nouveau, Alt+F3 fermer, ') +
       Acc('F6 fen^xtre suivante, Alt+0 liste des fen^xtres, Alt+X quitter. '));
  LAdd(Acc('F9 compiler, Maj+F9 v^erifier la syntaxe, Ctrl+F9 ex^ecuter, ^Echap arr^xter RUSTC, ') +
       Acc('F8 / Maj+F8 erreur suivante / pr^ec^edente. '));
  LAdd(Acc('Ctrl+Z annuler, Ctrl+Y r^etablir, Ctrl+X/C/V presse-papiers, Ctrl+A tout s^electionner, ') +
       Acc('Ctrl+F rechercher, F3 suivant, Ctrl+H remplacer, Ctrl+G aller ^a la ligne. '));
  LAdd(Acc('Ctrl+K commenter (//), Ctrl+U d^ecommenter, Tab/Maj+Tab indenter, Ctrl+B accolade ou ') +
       Acc('parenth^gse correspondante, Ins insertion/refrappe. '));
  LAdd(Acc('Ctrl+L structure du fichier, F12 (ou Ctrl+D) aller ^a la d^efinition (sur "mod nom;" : ') +
       Acc('ouvrir nom.rs), Ctrl+E ouvrir le module de la ligne. '));
  LAdd(Acc('Bouton 2 ou Maj+F10 : menu contextuel.'));
  Dummy := LMsgBox('Touches', MB_OK Or MB_INFORMATION);
End;

{ ==================================================================== }
{ Navigation dans le Rust : structure du fichier, aller a la definition, }
{ ouvrir un module, aide sur l'identificateur, exemples                 }
{ ==================================================================== }

{ --- SymScan : analyse legere d'un document (pas un compilateur) ---
  Le code de chaque ligne (sans commentaires, chaines ni attributs, voir
  CodeOfSt) est lu caractere par caractere ; le texte depuis le dernier
  point-virgule ou accolade forme une "declaration en attente". A une
  accolade ouvrante, elle dit ce qui commence : module en ligne (mod X),
  struct, enum, union, trait, impl (impl Type, impl Trait for Type), fn
  (dans un impl ou un trait : une methode Type::nom), macro_rules! ou un
  autre bloc (corps, expression). A un point-virgule au niveau d'un module,
  d'un impl ou d'un trait, c'est un element sans corps : use, mod X;
  (module dans un autre fichier), const, static, type, struct X; ou une
  methode declaree dans un trait. Le corps des fonctions n'est pas analyse
  (seules ses accolades comptent). }

Const
  MAXSYM = 400;
  MAXSC = 32;
  { genres de symboles }
  SK_MOD = 1; SK_USE = 2; SK_STRUCT = 3; SK_ENUM = 4; SK_UNION = 5; SK_TRAIT = 6; SK_IMPL = 7;
  SK_FN = 8; SK_METH = 9; SK_CONST = 10; SK_STATIC = 11; SK_TYPE = 12; SK_MACRO = 13; SK_MODF = 14;
  { genres de blocs }
  SC_OTHER = 0; SC_MOD = 1; SC_IMPL = 2; SC_TRAIT = 3; SC_FN = 4; SC_ITEM = 5;

Var
  SymN : LongInt;
  SymName : Array[0..MAXSYM - 1] Of String[60];
  SymKind, SymLine, SymCol, SymLevel : Array[0..MAXSYM - 1] Of LongInt;
  ScKind : Array[0..MAXSC] Of LongInt;
  ScName : Array[0..MAXSC] Of String[40];

Function SymKindName(K : LongInt) : String;
Begin
  Case K Of
    SK_MOD : SymKindName := 'module';
    SK_MODF : SymKindName := 'mod (fichier)';
    SK_USE : SymKindName := 'use';
    SK_STRUCT : SymKindName := 'struct';
    SK_ENUM : SymKindName := 'enum';
    SK_UNION : SymKindName := 'union';
    SK_TRAIT : SymKindName := 'trait';
    SK_IMPL : SymKindName := 'impl';
    SK_FN : SymKindName := 'fn';
    SK_METH : SymKindName := Acc('m^ethode');
    SK_CONST : SymKindName := 'const';
    SK_STATIC : SymKindName := 'static';
    SK_TYPE : SymKindName := 'type';
    SK_MACRO : SymKindName := 'macro_rules!';
  Else
    SymKindName := '?';
  End;
End;

{ espaces multiples -> un seul, sans blancs aux bouts }
Function OneSpace(S : String) : String;
Var K : LongInt;
Begin
  S := Trim(S);
  K := Pos('  ', S);
  While K > 0 Do
  Begin
    Delete(S, K, 1);
    K := Pos('  ', S);
  End;
  OneSpace := S;
End;

{ premier identificateur de S (apres les blancs) }
Function FirstIdent(S : String) : String;
Var K, J : LongInt;
Begin
  S := Trim(S);
  If (Copy(S, 1, 2) = 'r#') Then Delete(S, 1, 2);
  K := 1;
  While (K <= Length(S)) And IsIdCh(S[K]) Do Inc(K);
  J := K;
  FirstIdent := Copy(S, 1, J - 1);
End;

{ "<...>" equilibre en tete de S retire (generiques d'un impl) }
Function DropGenerics(S : String) : String;
Var K, D : LongInt;
Begin
  S := Trim(S);
  If (S = '') Or (S[1] <> '<') Then
  Begin
    DropGenerics := S;
    Exit;
  End;
  D := 0;
  For K := 1 To Length(S) Do
  Begin
    If S[K] = '<' Then Inc(D)
    Else If (S[K] = '>') And Not ((K > 1) And (S[K - 1] = '-')) Then
    Begin
      Dec(D);
      If D = 0 Then
      Begin
        DropGenerics := Trim(Copy(S, K + 1, 255));
        Exit;
      End;
    End;
  End;
  DropGenerics := '';
End;

{ nom d'un type sans ses generiques ni chemin : "Vec<T>" -> "Vec",
  "fmt::Display" -> "Display", "&'a mut Foo" -> "Foo" }
Function TypeName(S : String) : String;
Var K : LongInt;
Begin
  S := Trim(S);
  While (S <> '') And ((S[1] = '&') Or (S[1] = '*')) Do
  Begin
    Delete(S, 1, 1);
    S := Trim(S);
    If (S <> '') And (S[1] = '''') Then
    Begin
      K := 2;
      While (K <= Length(S)) And IsIdCh(S[K]) Do Inc(K);
      S := Trim(Copy(S, K, 255));
    End;
    If StartsWord(S, 'mut') Then S := Trim(Copy(S, 4, 255));
    If StartsWord(S, 'dyn') Then S := Trim(Copy(S, 4, 255));
  End;
  If StartsWord(S, 'dyn') Then S := Trim(Copy(S, 4, 255));
  K := Pos('<', S);
  If K > 0 Then S := Copy(S, 1, K - 1);
  K := Pos(' where', S);
  If K > 0 Then S := Copy(S, 1, K - 1);
  S := Trim(S);
  K := Length(S);
  While (K > 0) And (S[K] <> ':') Do Dec(K);
  TypeName := Trim(Copy(S, K + 1, 255));
End;

{ qualificatifs en tete d'un element retires : pub, pub(crate), async,
  unsafe, extern "C" (la chaine est deja effacee), default, const devant
  fn }
Function StripQual(T : String) : String;
Var Again : Boolean; U : String;
Begin
  T := StripVis(T);
  Repeat
    Again := False;
    If StartsWord(T, 'async') Or StartsWord(T, 'unsafe') Or StartsWord(T, 'extern') Or
       StartsWord(T, 'default') Then
    Begin
      T := Trim(Copy(T, Pos(' ', T + ' ') + 1, 255));
      Again := True;
    End
    Else If StartsWord(T, 'const') Then
    Begin
      U := Trim(Copy(T, 6, 255));
      If StartsWord(U, 'fn') Or StartsWord(U, 'unsafe') Or StartsWord(U, 'async') Or StartsWord(U, 'extern') Then
      Begin
        T := U;
        Again := True;
      End;
    End;
  Until Not Again;
  StripQual := T;
End;

Procedure SymAdd(Nm : String; K, L, Lv : LongInt);
Begin
  If (Nm = '') Or (SymN >= MAXSYM) Then Exit;
  SymName[SymN] := Copy(Nm, 1, 60);
  SymKind[SymN] := K;
  SymLine[SymN] := L;
  SymCol[SymN] := 1;
  SymLevel[SymN] := Lv;
  Inc(SymN);
End;

{ "impl<T> Trait for Type<T> where ..." -> Nom ("Trait for Type") et Ty
  (le type, pour les methodes "Type::nom") }
Procedure ImplNames(T : String; Var Nm, Ty : String);
Var K, D : LongInt; A, B : String;
Begin
  T := DropGenerics(Trim(Copy(T, 5, 255)));
  K := Pos(' where ', T + ' ');
  If K > 0 Then T := Copy(T, 1, K - 1);
  { " for " hors des generiques }
  D := 0;
  For K := 1 To Length(T) - 4 Do
  Begin
    If T[K] = '<' Then Inc(D)
    Else If (T[K] = '>') And (D > 0) Then Dec(D)
    Else If (D = 0) And (Copy(T, K, 5) = ' for ') Then
    Begin
      A := OneSpace(Copy(T, 1, K - 1));
      B := OneSpace(Copy(T, K + 5, 255));
      Nm := A + ' for ' + B;
      Ty := TypeName(B);
      Exit;
    End;
  End;
  Nm := OneSpace(T);
  Ty := TypeName(T);
End;

{ englobant de niveau D pour les methodes : impl ou trait ('' : aucun) }
Function OwnerAt(D : LongInt) : String;
Begin
  If (D >= 1) And (D <= MAXSC) And ((ScKind[D] = SC_IMPL) Or (ScKind[D] = SC_TRAIT)) Then OwnerAt := ScName[D]
  Else OwnerAt := '';
End;

{ niveau D : les elements y sont-ils lus (module, impl, trait) ? }
Function ItemLevel(D : LongInt) : Boolean;
Begin
  ItemLevel := (D = 0) Or ((D <= MAXSC) And ((ScKind[D] = SC_MOD) Or (ScKind[D] = SC_IMPL) Or (ScKind[D] = SC_TRAIT)));
End;

{ la declaration en attente P (ligne L) avant une accolade ouvrante au
  niveau D : genre du bloc, symbole et nom du bloc (Nm) }
Function SymOpen(P : String; L, D : LongInt; Var Nm : String) : LongInt;
Var T, Ty, O : String;
Begin
  SymOpen := SC_OTHER;
  Nm := '';
  If Not ItemLevel(D) Then Exit;
  T := StripQual(OneSpace(P));
  If StartsWord(T, 'mod') Then
  Begin
    Nm := FirstIdent(Copy(T, 4, 255));
    SymAdd(Nm, SK_MOD, L, D);
    SymOpen := SC_MOD;
  End
  Else If StartsWord(T, 'struct') Then
  Begin
    Nm := FirstIdent(Copy(T, 7, 255));
    SymAdd(Nm, SK_STRUCT, L, D);
    SymOpen := SC_ITEM;
  End
  Else If StartsWord(T, 'enum') Then
  Begin
    Nm := FirstIdent(Copy(T, 5, 255));
    SymAdd(Nm, SK_ENUM, L, D);
    SymOpen := SC_ITEM;
  End
  Else If StartsWord(T, 'union') Then
  Begin
    Nm := FirstIdent(Copy(T, 6, 255));
    SymAdd(Nm, SK_UNION, L, D);
    SymOpen := SC_ITEM;
  End
  Else If StartsWord(T, 'trait') Then
  Begin
    Nm := FirstIdent(Copy(T, 6, 255));
    SymAdd(Nm, SK_TRAIT, L, D);
    SymOpen := SC_TRAIT;
  End
  Else If StartsWord(T, 'impl') Then
  Begin
    ImplNames(T, O, Ty);
    SymAdd('impl ' + O, SK_IMPL, L, D);
    Nm := Ty;
    SymOpen := SC_IMPL;
  End
  Else If StartsWord(T, 'fn') Then
  Begin
    Nm := FirstIdent(Copy(T, 3, 255));
    O := OwnerAt(D);
    If O <> '' Then SymAdd(O + '::' + Nm, SK_METH, L, D)
    Else SymAdd(Nm, SK_FN, L, D);
    SymOpen := SC_FN;
  End
  Else If StartsWord(T, 'macro_rules') Then
  Begin
    T := Trim(Copy(T, 12, 255));
    If (T <> '') And (T[1] = '!') Then Delete(T, 1, 1);
    Nm := FirstIdent(T);
    SymAdd(Nm, SK_MACRO, L, D);
    SymOpen := SC_ITEM;
  End;
End;

{ element termine par un point-virgule au niveau D }
Procedure SymDecl(P : String; L, D : LongInt);
Var T, Nm, O : String;
Begin
  If Not ItemLevel(D) Then Exit;
  T := StripQual(OneSpace(P));
  If T = '' Then Exit;
  If StartsWord(T, 'use') Then SymAdd(OneSpace(Copy(T, 4, 255)), SK_USE, L, D)
  Else If StartsWord(T, 'mod') Then SymAdd(FirstIdent(Copy(T, 4, 255)), SK_MODF, L, D)
  Else If StartsWord(T, 'const') Then SymAdd(FirstIdent(Copy(T, 6, 255)), SK_CONST, L, D)
  Else If StartsWord(T, 'static') Then
  Begin
    T := Trim(Copy(T, 7, 255));
    If StartsWord(T, 'mut') Then T := Copy(T, 4, 255);
    SymAdd(FirstIdent(T), SK_STATIC, L, D);
  End
  Else If StartsWord(T, 'type') Then
  Begin
    Nm := FirstIdent(Copy(T, 5, 255));
    O := OwnerAt(D);
    If O <> '' Then Nm := O + '::' + Nm;
    SymAdd(Nm, SK_TYPE, L, D);
  End
  Else If StartsWord(T, 'struct') Then SymAdd(FirstIdent(Copy(T, 7, 255)), SK_STRUCT, L, D)
  Else If StartsWord(T, 'fn') Then
  Begin
    Nm := FirstIdent(Copy(T, 3, 255));
    O := OwnerAt(D);
    If O <> '' Then SymAdd(O + '::' + Nm, SK_METH, L, D) Else SymAdd(Nm, SK_FN, L, D);
  End;
End;

{ symboles du document W dans SymName... (SymLine : numero de ligne a
  partir de 1) }
Procedure SymScan(W : LongInt);
Var K, J, St, D, PL, Kd : LongInt; S, T, P, Nm : String; Done : Boolean;
Begin
  SymN := 0;
  D := 0;
  ScKind[0] := SC_MOD; ScName[0] := '';
  P := ''; PL := 0; Done := False;
  St := ST_NORMAL;
  For K := 0 To Wins[W].NLines - 1 Do
  Begin
    S := GetLine(W, K);
    T := CodeOfSt(S, St);
    St := LexLine(S, St, False);
    If T = '' Then Continue;
    If Trim(P) = '' Then
    Begin
      P := '';
      PL := K + 1;
    End;
    J := 1;
    While J <= Length(T) Do
    Begin
      Case T[J] Of
        '{' :
          Begin
            If D < MAXSC Then
            Begin
              If Done Then Kd := SC_OTHER Else Kd := SymOpen(P, PL, D, Nm);
              ScKind[D + 1] := Kd;
              ScName[D + 1] := Copy(Nm, 1, 40);
              { const X: T = T (bloc);  : l'element est releve ici, le ; ne
                le relevera pas une seconde fois }
              If (Kd = SC_OTHER) And Not Done And ItemLevel(D) Then
              Begin
                Nm := StripQual(OneSpace(P));
                If StartsWord(Nm, 'const') Or StartsWord(Nm, 'static') Or StartsWord(Nm, 'type') Then
                Begin
                  SymDecl(P, PL, D);
                  Done := True;
                End;
              End;
            End;
            Inc(D);
            If Not Done Then
            Begin
              P := ''; PL := K + 1;
            End;
          End;
        '}' :
          Begin
            If D > 0 Then Dec(D);
            If Not Done Then
            Begin
              P := ''; PL := K + 1;
            End;
          End;
        ';' :
          Begin
            If Done Then Done := False
            Else If D <= MAXSC Then SymDecl(P, PL, D);
            P := ''; PL := K + 1;
          End;
      Else
        Begin
          If (Trim(P) = '') And (T[J] <> ' ') Then
          Begin
            P := '';
            PL := K + 1;
          End;
          P := P + T[J];
        End;
      End;
      Inc(J);
    End;
    If Length(P) > 200 Then P := Copy(P, Length(P) - 199, 200);
    If P <> '' Then P := P + ' ';
  End;
  { colonne du nom dans sa ligne }
  For K := 0 To SymN - 1 Do
  Begin
    Nm := SymName[K];
    If SymKind[K] = SK_IMPL Then Nm := 'impl'
    Else If SymKind[K] = SK_USE Then Nm := 'use'
    Else
    Begin
      J := Length(Nm);
      While (J > 0) And (Nm[J] <> ':') Do Dec(J);
      Nm := Copy(Nm, J + 1, 60);
    End;
    J := Pos(Nm, GetLine(W, SymLine[K] - 1));
    If J > 0 Then SymCol[K] := J;
  End;
End;

{ Recherche, Structure du fichier (Ctrl+L) : liste des elements du
  fichier actif ; Entree va a la ligne }
Procedure SymbolsDlg;
Var W, K, Cl, J0 : LongInt; S : String;
Begin
  W := SrcWin;
  If W < 0 Then
  Begin
    StatusMsg := Acc('Aucun source Rust actif.');
    RedrawStatus;
    Exit;
  End;
  SymScan(W);
  If SymN = 0 Then
  Begin
    StatusMsg := Acc('Aucun ^el^ement (fn, struct, impl...) dans ') + WinTitle(W);
    RedrawStatus;
    Exit;
  End;
  CloseDlg;
  DlgMode := DM_SYMS;
  ListW := 560; ListH := 290;
  DlgFr := OpenBox('RDLIST', 'Structure du fichier - ' + Copy(WinTitle(W), 1, 40), 586, 380, Cl);
  ListW := 444; ListH := 210;
  If DlgFr = 0 Then Exit;
  DlgNItems := 0;
  For K := 0 To SymN - 1 Do
  Begin
    S := PadTo(IStr(SymLine[K]), 5) + PadTo(SymKindName(SymKind[K]), 14) + Spaces(MinI(SymLevel[K], 6) * 2) + SymName[K];
    ListAdd(Copy(S, 1, 90));
    DlgItems[DlgNItems - 1] := IStr(W) + ',' + IStr(SymLine[K]) + ',' + IStr(SymCol[K]);
  End;
  Dummy := WinSetWindowText(WinWindowFromID(Cl, ID_DOK), Z('Aller'));
  { l'element le plus proche au-dessus du curseur }
  J0 := 0;
  For K := 0 To SymN - 1 Do
    If SymLine[K] <= Wins[W].CY + 1 Then J0 := K;
  Dummy := WinSendMsg(DlgLb, LM_SELECTITEM, J0, 1);
  Dummy := WinSendMsg(DlgLb, LM_SETTOPINDEX, MaxI(0, J0 - 8), 0);
  Dummy := WinSetFocus(HWND_DESKTOP, DlgLb);
  StatusMsg := IStr(SymN) + Acc(' ^el^ement(s) : Entr^ee pour y aller');
  RedrawStatus;
End;

{ definitions du nom Nm dans les documents ouverts, puis dans les
  fichiers du projet et les modules des documents ouverts qui ne sont pas
  ouverts (lus dans une fenetre cachee) : DeclItem et DeclText }
Var DeclN : LongInt;
  DeclItem, DeclText : Array[0..63] Of String;
  ScanFiles : Array[1..MAXPF] Of String;
  ScanN : LongInt;

Procedure DeclsOf(W : LongInt; Nm, Path : String);
Var K, J : LongInt; S, T : String;
Begin
  SymScan(W);
  For K := 0 To SymN - 1 Do
  Begin
    If (SymKind[K] = SK_USE) Or (SymKind[K] = SK_IMPL) Then Continue;
    S := SymName[K];
    J := Length(S);
    While (J > 0) And (S[J] <> ':') Do Dec(J);
    If ((Copy(S, J + 1, 60) = Nm) Or (S = Nm)) And (DeclN < 64) Then
    Begin
      If Path = '' Then
      Begin
        DeclItem[DeclN] := IStr(W) + ',' + IStr(SymLine[K]) + ',' + IStr(SymCol[K]);
        If Wins[W].FileName <> '' Then T := NameOf(Wins[W].FileName) Else T := WinTitle(W);
      End
      Else
      Begin
        DeclItem[DeclN] := '@' + IStr(SymLine[K]) + ',' + IStr(SymCol[K]) + ',' + Path;
        T := NameOf(Path);
      End;
      DeclText[DeclN] := PadTo(T, 13) + PadTo(IStr(SymLine[K]), 6) + PadTo(SymKindName(SymKind[K]), 14) + S;
      Inc(DeclN);
    End;
  End;
End;

Procedure ScanAdd(N : String);
Var K : LongInt;
Begin
  If (N = '') Or (ScanN >= MAXPF) Or (FindDoc(N) >= 0) Or Not FileExists(N) Then Exit;
  For K := 1 To ScanN Do
    If ScanFiles[K] = N Then Exit;
  Inc(ScanN);
  ScanFiles[ScanN] := N;
End;

Procedure FindDecls(Nm : String);
Var W, K, J, T : LongInt; P : String; Fd : Boolean;
Begin
  DeclN := 0;
  If Nm = '' Then Exit;
  ScanN := 0;
  For W := 0 To MAXWIN - 1 Do
    If Wins[W].Used And (Wins[W].Kind = WK_EDIT) And ((Wins[W].Caption = '') Or Wins[W].LexOn) Then
    Begin
      DeclsOf(W, Nm, '');
      { modules de ce document qui ne sont pas ouverts }
      If (Wins[W].FileName <> '') And IsRustSrc(Wins[W].FileName) Then
      Begin
        ModsOf(Wins[W].FileName);
        For K := 1 To ModN Do
        Begin
          P := ModPath(Wins[W].FileName, ModNames[K], Fd);
          If Fd Then ScanAdd(P);
        End;
      End;
    End;
  For K := 1 To ProjN Do
    If IsRustSrc(ProjF[K]) Then ScanAdd(ProjF[K]);
  { fichiers non ouverts : lus dans une fenetre cachee (hors de la pile
    des fenetres), analyses puis liberes }
  For J := 1 To ScanN Do
  Begin
    If DeclN >= 64 Then Break;
    T := NewFilledDoc(MaxI(512, FileSizeOf(ScanFiles[J]) Div 20 + 256));
    If T < 0 Then Break;
    If LoadFile(T, ScanFiles[J]) Then DeclsOf(T, Nm, ScanFiles[J]);
    DocFree(T);
    Wins[T].Used := False;
    Dec(WinSeq);
  End;
End;

Procedure OpenModule; Forward;

{ Recherche, Aller a la definition (F12, Ctrl+D) : l'identificateur sous
  le curseur, cherche parmi les fn, methodes, struct, enum, trait, type,
  const, static, mod et macro_rules! des fichiers ouverts et des modules ;
  sur une ligne "mod nom;", ouvre le fichier du module }
Procedure GoDef;
Var W, K, Cl : LongInt; Nm : String;
Begin
  W := SrcWin;
  If W < 0 Then Exit;
  If ModDecl(CodeOf(W, Wins[W].CY)) <> '' Then
  Begin
    OpenModule;
    Exit;
  End;
  Nm := WordAt(W, False);
  If (Nm = '') Or IsRustKw(Nm) Or IsRustPrim(Nm) Then
  Begin
    StatusMsg := Acc('Placez le curseur sur un nom (fonction, structure, trait, variable...).');
    If (Nm <> '') Then StatusMsg := Nm + Acc(' est un mot-clef ou un type primitif (F1 : aide)');
    RedrawStatus;
    Exit;
  End;
  FindDecls(Nm);
  If DeclN = 0 Then
  Begin
    StatusMsg := Acc('D^efinition de ') + Nm + Acc(' introuvable dans les fichiers ouverts et les modules');
    If IsStdName(Nm) Then StatusMsg := Nm + Acc(' : biblioth^gque standard int^egr^ee ^a RUSTC (F1 : aide)');
    RedrawStatus;
    Exit;
  End;
  If DeclN = 1 Then
  Begin
    JumpItem(DeclItem[0]);
    StatusMsg := Acc('D^efinition : ') + DeclText[0];
    RedrawStatus;
    Exit;
  End;
  CloseDlg;
  DlgMode := DM_DECLS;
  ListW := 560; ListH := 210;
  DlgFr := OpenBox('RDLIST', Acc('D^efinitions de ') + Nm, 586, 300, Cl);
  ListW := 444; ListH := 210;
  If DlgFr = 0 Then Exit;
  DlgNItems := 0;
  For K := 0 To DeclN - 1 Do
  Begin
    ListAdd(Copy(DeclText[K], 1, 90));
    DlgItems[DlgNItems - 1] := DeclItem[K];
  End;
  Dummy := WinSetWindowText(WinWindowFromID(Cl, ID_DOK), Z('Aller'));
  Dummy := WinSendMsg(DlgLb, LM_SELECTITEM, 0, 1);
  Dummy := WinSetFocus(HWND_DESKTOP, DlgLb);
End;

{ Recherche, Ouvrir le module (Ctrl+E) : "mod nom;" de la ligne courante
  -> nom.rs ou nom\mod.rs (a cote du fichier, ou dans son repertoire de
  module) ; absent : le creer (document a enregistrer) }
Procedure OpenModule;
Var W, N : LongInt; M, P, F : String; Fd : Boolean;
Begin
  W := SrcWin;
  If W < 0 Then Exit;
  M := ModDecl(CodeOf(W, Wins[W].CY));
  If M = '' Then
  Begin
    StatusMsg := Acc('Placez le curseur sur une ligne "mod nom;" (module dans un autre fichier).');
    RedrawStatus;
    Exit;
  End;
  F := Wins[W].FileName;
  If F = '' Then F := WorkDir + 'MAIN.RS';
  P := ModPath(F, M, Fd);
  If Fd Then
  Begin
    If OpenDoc(P, False) >= 0 Then
    Begin
      StatusMsg := 'Module ' + M + ' : ' + P;
      Redraw;
    End;
    Exit;
  End;
  If AskYesNo(Acc('Le module ') + M + Acc(' n''a pas de fichier (') + NameOf(P) + ' ou ' + UpStr(M) +
              Acc('\MOD.RS). Cr^eer ') + P + ' ?', 'Module', MB_YESNO Or MB_QUERY) <> MBID_YES Then Exit;
  N := NewFilledDoc(256);
  If N < 0 Then Exit;
  UndoOff := True;
  If DocIns(N, 0, '// Module ' + M) Then ;
  If DocIns(N, 1, '') Then ;
  UndoOff := False;
  Wins[N].FileName := P;
  Wins[N].Modified := True;
  Activate(N);
  UpdateWinMenu;
  StatusMsg := Acc('Nouveau module ') + M + ' : ' + P + Acc(' (F2 pour l''enregistrer)');
  Redraw;
End;

{ Aide sur l'identificateur (F1) : la ligne "<nom>" (ou "<nom!>" pour une
  macro) de l'aide std ou macros ; un mot-clef : Langage Rust ; sinon le
  sommaire de l'aide }
Function HelpSecOf(Key : String; Var Sec : String) : Boolean;
Var K : LongInt; Cur : String;
Begin
  HelpSecOf := False;
  Cur := '';
  For K := 1 To HLP_LINES Do
  Begin
    If (Length(HlpText[K]) > 0) And (HlpText[K][1] = '@') Then Cur := Copy(HlpText[K], 2, 20)
    Else If Copy(HlpText[K], 1, Length(Key)) = Key Then
    Begin
      Sec := Cur;
      HelpSecOf := True;
      Exit;
    End;
  End;
End;

Function SecTitle(Sec : String) : String;
Begin
  If Sec = 'STD' Then SecTitle := Acc('Biblioth^gque standard (std)')
  Else If Sec = 'MACROS' Then SecTitle := 'Macros'
  Else If Sec = 'LANG' Then SecTitle := 'Le langage Rust'
  Else If Sec = 'CARGO' Then SecTitle := 'Projets Cargo et .RSP'
  Else If Sec = 'OPT' Then SecTitle := 'Le compilateur RUSTC'
  Else SecTitle := 'Aide de Rust Developer';
End;

Procedure HelpWord;
Var W, B : LongInt; Nm, Key, Sec, S : String;
Begin
  W := SrcWin;
  Nm := '';
  If W >= 0 Then Nm := WordAt(W, False);
  If Nm <> '' Then
  Begin
    { macro : le nom suivi de "!" }
    S := GetLine(W, Wins[W].CY);
    B := Wins[W].CX + 1;
    While (B <= Length(S)) And IsIdCh(S[B]) Do Inc(B);
    Key := '<' + Nm;
    If (B <= Length(S)) And (S[B] = '!') Then Key := Key + '!';
    Key := Key + '>';
    If HelpSecOf(Key, Sec) Then
    Begin
      HelpJump := Key;
      ShowTextWin(SecTitle(Sec), Sec);
      Exit;
    End;
    If IsRustKw(Nm) Or IsRustPrim(Nm) Then
    Begin
      ShowTextWin(SecTitle('LANG'), 'LANG');
      StatusMsg := Nm + Acc(' : voir Le langage Rust (Ctrl+F pour chercher)');
      RedrawStatus;
      Exit;
    End;
  End;
  ShowTextWin(SecTitle('AIDE'), 'AIDE');
End;

{ nom de fichier propose pour un document sans nom : la premiere struct,
  enum ou trait donne NOM.RS (8.3) ; sinon SANSNOMn.RS }
Function UnitFileName(W : LongInt) : String;
Var K : LongInt; T : String;
Begin
  UnitFileName := 'SANSNOM' + IStr(Wins[W].Untitled) + '.RS';
  SymScan(W);
  For K := 0 To SymN - 1 Do
    If ((SymKind[K] = SK_STRUCT) Or (SymKind[K] = SK_ENUM) Or (SymKind[K] = SK_TRAIT)) And (SymLevel[K] = 0) Then
    Begin
      T := UpStr(Copy(SymName[K], 1, 8));
      UnitFileName := T + '.RS';
      Exit;
    End;
End;

{ Fichier, Exemples : les programmes du repertoire des exemples (C:\RUST),
  avec la premiere ligne de commentaire de chacun ; les projets (.RSP et
  sous-repertoires qui contiennent un Cargo.toml) d'abord }
Function FirstComment(N : String) : String;
Var S : String; K : LongInt;
Begin
  FirstComment := '';
  If Not ROpen(N) Then Exit;
  K := 0;
  While (K < 12) And RLine(S) Do
  Begin
    { un exemple en UTF-8 : accents en page 850 (sources UTF-8) }
    S := Trim(U8Line(S));
    Inc(K);
    If Copy(S, 1, 3) = '//!' Then S := Trim(Copy(S, 4, 255))
    Else If Copy(S, 1, 3) = '///' Then S := Trim(Copy(S, 4, 255))
    Else If Copy(S, 1, 2) = '//' Then S := Trim(Copy(S, 3, 255))
    Else If Copy(S, 1, 2) = '/*' Then
    Begin
      S := Trim(Copy(S, 3, 255));
      If Pos('*/', S) > 0 Then S := Trim(Copy(S, 1, Pos('*/', S) - 1));
    End
    Else If (S <> '') And ((S[1] = ';') Or ((S[1] = '#') And (Copy(S, 1, 2) <> '#['))) Then S := Trim(Copy(S, 2, 255))
    Else Continue;
    If S <> '' Then
    Begin
      FirstComment := S;
      Break;
    End;
  End;
  RClose;
End;

{ ordre de la liste : projets Cargo, projets .RSP, puis sources }
Function SmpKey(Const N : String) : String;
Begin
  If (N <> '') And (N[Length(N)] = '\') Then SmpKey := '0' + N
  Else If ExtOf(N) = '.RSP' Then SmpKey := '1' + N
  Else SmpKey := '2' + N;
End;

{ description d'un projet Cargo : "Projet Cargo nom" (+ description = du
  Cargo.toml) }
Function CargoDesc(N : String) : String;
Var S, T, Nm, De : String; K : LongInt;
Begin
  Nm := ''; De := '';
  If ROpen(N) Then
  Begin
    K := 0;
    While (K < 40) And RLine(S) Do
    Begin
      Inc(K);
      { Cargo.toml est en UTF-8 : description en page 850 }
      T := TomlStrip(U8Line(S));
      If LowStr(Copy(T, 1, 4)) = 'name' Then
      Begin
        If (Nm = '') And (Pos('=', T) > 0) Then Nm := TomlVal(Copy(T, Pos('=', T) + 1, 255));
      End
      Else If LowStr(Copy(T, 1, 11)) = 'description' Then
        If Pos('=', T) > 0 Then De := TomlVal(Copy(T, Pos('=', T) + 1, 255));
    End;
    RClose;
  End;
  S := 'Projet Cargo ' + Nm;
  If De <> '' Then S := S + ' : ' + De;
  CargoDesc := S;
End;

Procedure ExamplesDlg;
Var SR : SearchRec; Cl, K, J, N : LongInt; E, Nm, T : String;
  Names : Array[0..199] Of String[13];
Begin
  If (SmpDir = '') Or Not IsDir(SmpDir) Then
  Begin
    ShowMsg(Acc('Le r^epertoire des exemples (C:\RUST) est introuvable.'), 'Exemples', MB_OK Or MB_INFORMATION);
    Exit;
  End;
  N := 0;
  FindFirst(SmpDir + '*.*', AnyFile, SR);
  While (DosError = 0) And (N < 200) Do
  Begin
    Nm := UpStr(SR.Name);
    If (SR.Attr And Directory) <> 0 Then
    Begin
      If (Nm <> '.') And (Nm <> '..') And FileExists(SmpDir + Nm + '\CARGO.TOML') Then
      Begin
        Names[N] := Nm + '\';
        Inc(N);
      End;
    End
    Else
    Begin
      E := ExtOf(Nm);
      If (E = '.RSP') Or IsRustSrc(Nm) Then
      Begin
        Names[N] := Nm;
        Inc(N);
      End;
    End;
    FindNext(SR);
  End;
  For K := 1 To N - 1 Do
  Begin
    J := K;
    While (J > 0) And (SmpKey(Names[J]) < SmpKey(Names[J - 1])) Do
    Begin
      T := Names[J]; Names[J] := Names[J - 1]; Names[J - 1] := T;
      Dec(J);
    End;
  End;
  CloseDlg;
  DlgMode := DM_EXAMPLES;
  ListW := 560; ListH := 290;
  DlgFr := OpenBox('RDLIST', Acc('Exemples Rust - ') + SmpDir, 586, 380, Cl);
  ListW := 444; ListH := 210;
  If DlgFr = 0 Then Exit;
  DlgNItems := 0;
  For K := 0 To N - 1 Do
  Begin
    If Names[K][Length(Names[K])] = '\' Then
    Begin
      T := CargoDesc(SmpDir + Names[K] + 'CARGO.TOML');
      ListAdd(Copy(PadTo(Names[K], 14) + T, 1, 90));
      DlgItems[DlgNItems - 1] := SmpDir + Names[K] + 'CARGO.TOML';
    End
    Else
    Begin
      If ExtOf(Names[K]) = '.RSP' Then T := 'Projet ' + Copy(Names[K], 1, Length(Names[K]) - 4)
      Else T := FirstComment(SmpDir + Names[K]);
      ListAdd(Copy(PadTo(Names[K], 14) + T, 1, 90));
      DlgItems[DlgNItems - 1] := SmpDir + Names[K];
    End;
  End;
  If N = 0 Then
  Begin
    ListAdd(Acc('(aucun exemple dans ') + SmpDir + ')');
    DlgItems[0] := '';
  End;
  Dummy := WinSetWindowText(WinWindowFromID(Cl, ID_DOK), Z('Ouvrir'));
  Dummy := WinSendMsg(DlgLb, LM_SELECTITEM, 0, 1);
  Dummy := WinSetFocus(HWND_DESKTOP, DlgLb);
  StatusMsg := IStr(N) + Acc(' exemple(s) dans ') + SmpDir + Acc(' : Entr^ee pour ouvrir');
  RedrawStatus;
End;
{ ==================================================================== }
{ Fichiers et projets : commandes                                       }
{ ==================================================================== }

{ enregistrer W ; sans nom (ou aide) : Enregistrer sous (rend Faux, la
  commande en attente reprend apres) }
Function SaveDoc(W : LongInt) : Boolean;
Var D : String;
Begin
  SaveDoc := False;
  If (W < 0) Or Not Wins[W].Used Or (Wins[W].Kind <> WK_EDIT) Then Exit;
  If (Wins[W].FileName = '') Or (Wins[W].Caption <> '') Then
  Begin
    Activate(W);
    If DirWritable(DlgDir) Then D := DlgDir Else D := WorkDir;
    If Wins[W].Caption <> '' Then D := D + 'TEXTE.TXT'
    Else D := D + UnitFileName(W);
    OpenInput(DM_SAVEAS, 'Enregistrer sous', 'Nom du fichier :', D);
    Exit;
  End;
  If Not DirWritable(DirOf(Wins[W].FileName)) Then
  Begin
    Activate(W);
    ShowMsg(Acc('Le r^epertoire ') + DirOf(Wins[W].FileName) + Acc(' est en lecture seule (CD-ROM ?) : ') +
            Acc('choisissez un autre emplacement.'), 'Enregistrer', MB_OK Or MB_WARNING);
    OpenInput(DM_SAVEAS, 'Enregistrer sous', 'Nom du fichier :', WorkDir + NameOf(Wins[W].FileName));
    Exit;
  End;
  If SaveFile(W, Wins[W].FileName) Then
  Begin
    StatusMsg := Acc('Enregistr^e : ') + Wins[W].FileName;
    Redraw;
    SaveDoc := True;
  End;
End;

{ Fichier, Encodage (sources UTF-8) : l'encodage de l'enregistrement de W
  (le texte ne change pas ; le fichier est marque modifie) }
Procedure SetEnc(W, E : LongInt);
Begin
  If (W < 0) Or Not Wins[W].Used Or (Wins[W].Kind <> WK_EDIT) Then Exit;
  If Wins[W].ReadOnly Then
  Begin
    StatusMsg := Acc('Fen^xtre en lecture seule : encodage inchang^e.');
    RedrawStatus;
    Exit;
  End;
  If Wins[W].Enc = E Then Exit;
  Wins[W].Enc := E;
  Wins[W].Modified := True;
  Inc(EditSeq);
  StatusMsg := Acc('Encodage ^a l''enregistrement : ') + EncName(E) + ' (F2 : enregistrer)';
  Redraw;
End;

{ Fichier, Encodage, Rouvrir en UTF-8 / en page 850 : relire le fichier
  de W en forcant l'encodage F (EN_UTF8 ou EN_850) }
Procedure ReloadDoc(W, F : LongInt);
Var N : String; C, X, Y, T : LongInt;
Begin
  If (W < 0) Or Not Wins[W].Used Or (Wins[W].Kind <> WK_EDIT) Then Exit;
  N := Wins[W].FileName;
  If (N = '') Or (Wins[W].Caption <> '') Or Not FileExists(N) Then
  Begin
    ShowMsg(Acc('Ce document n''a pas de fichier ^a relire.'), 'Encodage', MB_OK Or MB_INFORMATION);
    Exit;
  End;
  If Wins[W].Modified Then
    If AskYesNo(DocTitle(W) + Acc(' a ^et^e modifi^e : les modifications seront perdues. Rouvrir quand m^xme ?'),
                'Encodage', MB_YESNO Or MB_WARNING) <> MBID_YES Then Exit;
  X := Wins[W].CX; Y := Wins[W].CY; T := Wins[W].TopL;
  DocFree(W);
  C := MaxI(512, FileSizeOf(N) Div 20 + 256);
  ForceEnc := F;
  If Not DocInit(W, C) Then
  Begin
    ForceEnc := -1;
    ShowMsg(Acc('M^emoire insuffisante.'), PRODUCT, MB_OK Or MB_ERROR);
    CloseWinNow(W);
    Exit;
  End;
  If Not LoadFile(W, N) Then
  Begin
    UndoOff := True;
    If Wins[W].NLines = 0 Then If DocIns(W, 0, '') Then ;
    UndoOff := False;
    ShowMsg(Acc('Lecture impossible : ') + N, PRODUCT, MB_OK Or MB_ERROR);
  End;
  ForceEnc := -1;
  Wins[W].CX := X; Wins[W].CY := Y; Wins[W].TopL := MinI(T, MaxI(0, Wins[W].NLines - 1));
  ClampCursor(W);
  Wins[W].SelOn := False;
  Wins[W].StValid := 0;
  Wins[W].Modified := False;
  If MatchW = W Then MatchW := -1;
  Inc(EditSeq);
  StatusMsg := NameOf(N) + Acc(' relu en ') + EncName(Wins[W].Enc);
  Redraw;
End;

{ ouvrir un source ou un projet (Cargo.toml, repertoire d'un paquet
  Cargo, .RSP) ; un document vide sans nom et non modifie laisse sa place ;
  un dossier : l'explorateur (demande 378) }
Procedure OpenAny(N : String);
Var W, K, R : LongInt; S : String; SR : SearchRec;
Begin
  N := Trim(N);
  If N = '' Then Exit;
  If IsDir(N) Then
  Begin
    { un dossier : l'explorateur, et son paquet Cargo (Cargo.toml) ou son
      premier projet .RSP s'il en a un }
    S := FullPath(N);
    If S[Length(S)] <> '\' Then S := S + '\';
    If Not ExpOpen(S) Then Exit;
    If FileExists(S + 'CARGO.TOML') Then N := S + 'CARGO.TOML'
    Else
    Begin
      FindFirst(S + '*.RSP', AnyFile, SR);
      If DosError = 0 Then N := S + SR.Name
      Else Exit;
    End;
  End;
  If IsProjFile(N) Then
  Begin
    If Not ProjLoad(N) Then Exit;
    LastSig := '';
    AddRecent(ProjName);
    { la racine du programme choisi en premier, puis les autres fichiers }
    R := 0;
    For K := 1 To ProjN Do
      If K <= 8 Then If OpenDoc(ProjF[K], True) >= 0 Then Inc(R);
    { Cargo.toml lui-meme, a modifier comme un source (relu a chaque
      compilation) }
    If ProjKind = PK_CARGO Then If OpenDoc(ProjName, True) >= 0 Then ;
    W := FindDoc(ProjRoot);
    If W >= 0 Then Activate(W)
    Else If (ProjN > 0) And (FindDoc(ProjF[1]) >= 0) Then Activate(FindDoc(ProjF[1]));
    MenuStates;
    If ProjKind = PK_CARGO Then
    Begin
      S := 'Paquet Cargo ' + ProjPkg;
      If ProjVer <> '' Then S := S + ' ' + ProjVer;
      If ProjEd <> '' Then S := S + ', ' + Acc('^edition ') + ProjEd;
      S := S + ' : ' + IStr(ProjBinN) + ' programme(s), ' + IStr(ProjN) + ' fichier(s)';
      If ProjDeps <> '' Then S := S + Acc(' ; d^ependances non prises en charge : ') + ProjDeps;
      If CargoWarn <> '' Then S := S + ' ; ' + CargoWarn;
    End
    Else S := 'Projet ' + NameOf(ProjName) + ' : ' + IStr(ProjN) + ' fichier(s), cible ' + TargetName(Target);
    StatusMsg := Copy(S, 1, 200);
    If (ProjKind = PK_CARGO) And (ProjBinN = 0) Then
      StatusMsg := Acc('Paquet ') + ProjPkg + Acc(' : aucun programme (src\main.rs, src\bin\*.rs ou [[bin]]).');
    Redraw;
    Exit;
  End;
  { la seule fenetre de source (l'explorateur et les Messages a cote ne
    comptent pas) }
  W := -1; R := 0;
  For K := 0 To NZ - 1 Do
    If Wins[ZOrd[K]].Used And (Wins[ZOrd[K]].Kind = WK_EDIT) Then
    Begin
      W := ZOrd[K];
      Inc(R);
    End;
  If (R = 1) And (W >= 0) And (Wins[W].FileName = '') And (Wins[W].Caption = '') And
     Not Wins[W].Modified And (Wins[W].NLines <= 1) And (LineLen(W, 0) = 0) Then
  Begin
    K := OpenDoc(N, False);
    If K >= 0 Then
    Begin
      { le source prend la place du document vide }
      If (K <> W) And Not Wins[K].Max And Not Wins[W].Max Then
      Begin
        Wins[K].X := Wins[W].X; Wins[K].Y := Wins[W].Y;
        Wins[K].W := Wins[W].W; Wins[K].H := Wins[W].H;
        { au-dessus de la fenetre Messages ouverte en bas }
        If (MsgWin >= 0) And Wins[MsgWin].Used And Not Wins[MsgWin].Max And (Wins[MsgWin].Y > Wins[K].Y + 140) And
           (Wins[K].Y + Wins[K].H > Wins[MsgWin].Y) Then Wins[K].H := Wins[MsgWin].Y - Wins[K].Y - 2;
      End;
      CloseWinNow(W);
    End;
  End
  Else If OpenDoc(N, False) >= 0 Then ;
End;

{ nouveau projet .RSP : le source actif (sa racine) et ses modules }
Procedure ProjNewNamed(N : String);
Var W, K : LongInt; D, R : String;
Begin
  If Not HasExt(N) Then N := N + '.RSP';
  W := SrcWin;
  If (W >= 0) And (Wins[W].FileName <> '') Then D := DirOf(Wins[W].FileName) Else D := DlgDir;
  If (Length(N) < 2) Or ((N[2] <> ':') And (N[1] <> '\')) Then N := D + N;
  N := FullPath(N);
  ProjClear;
  ProjKind := PK_RSP;
  ProjName := N;
  ProjPkg := LowStr(NameOf(ChangeExt(N, '')));
  If (W >= 0) And (Wins[W].FileName <> '') And (Wins[W].Caption = '') And IsRustSrc(Wins[W].FileName) Then
  Begin
    R := RootFor(Wins[W].FileName);
    ProjAddF(R);
    ProjAddBin(ProjPkg, R);
    ProjAddModules;
  End;
  If ProjSave Then
  Begin
    AddRecent(ProjName);
    StatusMsg := Acc('Projet cr^e^e : ') + ProjName + ' (' + IStr(ProjN) + ' fichier(s))';
  End;
  K := 0;
  MenuStates;
  Redraw;
End;

{ Projet, Nouveau projet Cargo : N = repertoire du paquet (cree au besoin,
  relatif au repertoire des boites Ouvrir) ; Cargo.toml et src\main.rs
  ecrits comme par "cargo new", puis le projet est ouvert }
Procedure CargoNewNamed(N : String);
Var D, Nm : String; K : LongInt;
Begin
  N := Trim(N);
  If N = '' Then Exit;
  While (Length(N) > 3) And (N[Length(N)] = '\') Do Delete(N, Length(N), 1);
  If DirWritable(DlgDir) Then D := DlgDir Else D := WorkDir;
  If (Length(N) < 2) Or ((N[2] <> ':') And (N[1] <> '\')) Then N := D + N;
  N := FullPath(N);
  { nom du paquet : le dernier element, en minuscules, '-' pour ' ' }
  Nm := LowStr(NameOf(N));
  For K := 1 To Length(Nm) Do
    If Not IsIdCh(Nm[K]) And (Nm[K] <> '-') Then Nm[K] := '_';
  If FileExists(N + '\CARGO.TOML') Then
  Begin
    ShowMsg(Acc('Un projet Cargo existe d^ej^a dans ') + N + Acc(' : il est ouvert.'), 'Projet Cargo',
            MB_OK Or MB_INFORMATION);
    OpenAny(N + '\CARGO.TOML');
    Exit;
  End;
  If Not CargoCreate(N, Nm) Then
  Begin
    ShowMsg(Acc('Impossible de cr^eer le projet Cargo dans ') + N + '.', 'Projet Cargo', MB_OK Or MB_ERROR);
    Exit;
  End;
  OpenAny(N + '\CARGO.TOML');
  StatusMsg := Acc('Projet Cargo cr^e^e : ') + N + Acc('\Cargo.toml et src\main.rs');
  Redraw;
End;

{ Projet, Informations du projet }
Procedure ProjInfo;
Var K : LongInt;
Begin
  If ProjName = '' Then
  Begin
    ShowMsg(Acc('Aucun projet ouvert.'), 'Projet', MB_OK Or MB_INFORMATION);
    Exit;
  End;
  LClr;
  If ProjKind = PK_CARGO Then LAdd('Paquet Cargo : ' + ProjPkg + ' ' + ProjVer + '. ')
  Else LAdd('Projet .RSP : ' + ProjPkg + '. ');
  LAdd('Fichier : ' + ProjName + '. ');
  If ProjEd <> '' Then LAdd(Acc('^Edition : ') + ProjEd + '. ') Else LAdd(Acc('^Edition : celle des Options (') + OptEd + '). ');
  LAdd('Cible : ' + TargetName(Target) + '. ');
  For K := 1 To ProjBinN Do
    If K <= 6 Then
    Begin
      If K = ProjSel Then LAdd('Programme (choisi) : ') Else LAdd('Programme : ');
      LAdd(ProjBinName[K] + ' = ' + RelTo(ProjBinRoot[K], DirOf(ProjName)) + '. ');
    End;
  If ProjLib <> '' Then LAdd(Acc('Biblioth^gque : ') + RelTo(ProjLib, DirOf(ProjName)) + '. ');
  LAdd(IStr(ProjN) + ' fichier(s) source. ');
  If ProjDeps <> '' Then LAdd(Acc('D^ependances (non prises en charge par RUSTC) : ') + Copy(ProjDeps, 1, 120) + '. ');
  If ProjDefs <> '' Then LAdd('cfg : ' + ProjDefs + '. ');
  Dummy := LMsgBox('Informations du projet', MB_OK Or MB_INFORMATION);
End;

Procedure ProjAddFile(N : String);
Begin
  If ProjName = '' Then
  Begin
    ShowMsg(Acc('Aucun projet ouvert : Projet, Nouveau projet d''abord.'), 'Projet', MB_OK Or MB_INFORMATION);
    Exit;
  End;
  If N = '' Then Exit;
  If ProjHas(N) Then
  Begin
    StatusMsg := NameOf(N) + Acc(' est d^ej^a dans le projet');
    RedrawStatus;
    Exit;
  End;
  If ProjN >= MAXPF Then
  Begin
    ShowMsg(Acc('Le projet a d^ej^a ') + IStr(MAXPF) + ' fichiers.', 'Projet', MB_OK Or MB_WARNING);
    Exit;
  End;
  Inc(ProjN);
  ProjF[ProjN] := N;
  If ProjBinN = 0 Then ProjAddBin(ProjPkg, RootFor(N));
  If ProjSave Then ;
  LastSig := '';
  StatusMsg := NameOf(N) + Acc(' ajout^e au projet ') + NameOf(ProjName) + ' (' + IStr(ProjN) + ' fichier(s))';
  RedrawStatus;
End;

Procedure ProjRemoveAt(I : LongInt);
Var K : LongInt;
Begin
  If (I < 1) Or (I > ProjN) Then Exit;
  StatusMsg := NameOf(ProjF[I]) + Acc(' retir^e du projet');
  For K := I To ProjN - 1 Do ProjF[K] := ProjF[K + 1];
  Dec(ProjN);
  If ProjSave Then ;
  LastSig := '';
  RedrawStatus;
End;

Procedure Quit;
Begin
  If GitBusy Then
    If AskYesNo(Acc('GIT.EXE t^el^echarge encore un projet. Quitter quand m^xme (le t^el^echargement continue sans ') +
                Acc('l''EDI) ?'), PRODUCT, MB_YESNO Or MB_QUERY) <> MBID_YES Then Exit;
  If CompBusy Then
  Begin
    If AskYesNo(Acc('RUSTC compile encore. L''arr^xter et quitter ?'), PRODUCT, MB_YESNO Or MB_QUERY) <> MBID_YES Then Exit;
    CompileAbort;
  End;
  IniSave;
  CloseCmd := CM_EXIT;
  If CloseAll Then Dummy := WinPostMsg(Client, WM_QUIT, 0, 0);
  CloseCmd := CM_CLOSE;
End;

{ ==================================================================== }
{ Commandes (menus, barre d'outils, touches)                            }
{ ==================================================================== }

Procedure EditCmd(Id : LongInt);
Var W : LongInt;
Begin
  W := ActEdit;
  If W < 0 Then Exit;
  Case Id Of
    CM_COPY :
      Begin
        CopySel(W);
        RedrawStatus;
        Exit;
      End;
    CM_SELALL :
      Begin
        SelectAll(W);
        Redraw;
        Exit;
      End;
    CM_MATCH :
      Begin
        GoMatch(W);
        Redraw;
        Exit;
      End;
  End;
  If Not CanEdit(W) Then Exit;
  UndoBegin(W, False);
  Case Id Of
    CM_UNDO :
      If Not UndoStep(W, False) Then StatusMsg := Acc('Rien ^a annuler')
      Else
      Begin
        ClampCursor(W);
        ShowCursor(W);
      End;
    CM_REDO :
      If Not UndoStep(W, True) Then StatusMsg := Acc('Rien ^a r^etablir')
      Else
      Begin
        ClampCursor(W);
        ShowCursor(W);
      End;
    CM_CUT : CutSel(W);
    CM_PASTE : Paste(W);
    CM_CLEAR : If Not DeleteSel(W) Then DeleteChar(W);
    CM_COMMENT : CommentBlock(W, True);
    CM_UNCOMMENT : CommentBlock(W, False);
    CM_INDENT : IndentBlock(W, 1);
    CM_UNINDENT : IndentBlock(W, -1);
  End;
  Redraw;
End;

Procedure Command(Id : LongInt);
Var W, K : LongInt;
Begin
  W := ActEdit;
  Case Id Of
    CM_NEW : If NewDoc >= 0 Then ;
    CM_OPEN : OpenFileDlg(DM_OPEN);
    CM_OPENDIR : OpenFileDlg(DM_DIR);
    CM_DIRCLOSE : ExpClose;
    CM_GITDL : ShowGitDlg;
    CM_TREEOPEN : TreeOpenItem(TrSel);
    CM_TREEREF :
      If ExpDir <> '' Then
      Begin
        TreeBuild;
        TreeScroll;
        StatusMsg := 'Explorateur : ' + IStr(TrN) + Acc(' ^el^ements');
        Redraw;
      End;
    CM_SAVE : If SrcWin >= 0 Then If SaveDoc(SrcWin) Then ;
    CM_ENCUTF8 : SetEnc(SrcWin, EN_UTF8);
    CM_ENCBOM : SetEnc(SrcWin, EN_BOM);
    CM_ENC850 : SetEnc(SrcWin, EN_850);
    CM_REOPENU8 : ReloadDoc(SrcWin, EN_UTF8);
    CM_REOPEN850 : ReloadDoc(SrcWin, EN_850);
    CM_SAVEAS :
      If SrcWin >= 0 Then
      Begin
        K := SrcWin;
        If (Wins[K].FileName <> '') And (Wins[K].Caption = '') Then
          OpenInput(DM_SAVEAS, 'Enregistrer sous', 'Nom du fichier :', Wins[K].FileName)
        Else
        Begin
          Wins[K].FileName := '';
          If SaveDoc(K) Then ;
        End;
      End;
    CM_SAVEALL :
      For K := 0 To MAXWIN - 1 Do
        If Wins[K].Used And (Wins[K].Kind = WK_EDIT) And Wins[K].Modified And (Wins[K].Caption = '') Then
          If Wins[K].FileName <> '' Then
          Begin
            If SaveFile(K, Wins[K].FileName) Then Redraw;
          End;
    CM_CLOSE : If TopWin >= 0 Then If CloseWin(TopWin) Then ;
    CM_EXIT : Quit;
    CM_UNDO, CM_REDO, CM_CUT, CM_COPY, CM_PASTE, CM_CLEAR, CM_SELALL, CM_COMMENT, CM_UNCOMMENT,
    CM_INDENT, CM_UNINDENT, CM_MATCH : EditCmd(Id);
    CM_FIND : ShowFind(False);
    CM_REPLACE : ShowFind(True);
    CM_FINDNEXT :
      If FindText = '' Then ShowFind(False)
      Else If SrcWin >= 0 Then
      Begin
        Activate(SrcWin);
        If FindAgain(SrcWin) Then ;
      End;
    CM_GOTO :
      If SrcWin >= 0 Then
        OpenInput(DM_GOTO, Acc('Aller ^a la ligne'), Acc('Ligne (1 ^a ') + IStr(Wins[SrcWin].NLines) +
                  Acc(') ou ligne,colonne :'), IStr(Wins[SrcWin].CY + 1));
    CM_VMSG : ShowMessages;
    CM_VTOOL, CM_VSTATUS, CM_VLINES :
      Begin
        If Id = CM_VTOOL Then ShowTool := Not ShowTool
        Else If Id = CM_VSTATUS Then ShowStatus := Not ShowStatus
        Else ShowLines := Not ShowLines;
        For K := 0 To MAXWIN - 1 Do
          If Wins[K].Used Then
          Begin
            If Wins[K].Y + Wins[K].H > AreaH Then Wins[K].H := MaxI(80, AreaH - Wins[K].Y);
            If Wins[K].Kind = WK_EDIT Then ShowCursor(K);
          End;
        IniSave;
        Redraw;
      End;
    CM_TOS2 : Begin SetTarget(TG_OS2); IniSave; End;
    CM_TWIN : Begin SetTarget(TG_WIN); IniSave; End;
    CM_TDOS : Begin SetTarget(TG_DOS); IniSave; End;
    CM_OPTIONS : ShowOptions;
    CM_PARAMS : OpenInput(DM_PARAMS, Acc('Param^gtres d''ex^ecution'), Acc('Param^gtres du programme :'), RunParams);
    CM_PNEW : OpenInput(DM_PNEW, 'Nouveau projet .RSP', Acc('Nom du projet (.RSP) :'), 'PROJET.RSP');
    CM_PCARGO :
      Begin
        If DlgDir = '' Then DlgDir := WorkDir;
        OpenInput(DM_PCARGO, 'Nouveau projet Cargo', Acc('R^epertoire du paquet (cr^e^e dans ') + DlgDir + ') :',
                  'bonjour');
      End;
    CM_PBIN : ProjBinsDlg;
    CM_PINFO : ProjInfo;
    CM_POPEN : OpenFileDlg(DM_POPEN);
    CM_PADD :
      If (SrcWin >= 0) And (Wins[SrcWin].FileName <> '') And (Wins[SrcWin].Caption = '') Then
        ProjAddFile(Wins[SrcWin].FileName)
      Else ShowMsg(Acc('Enregistrez d''abord le source actif.'), 'Projet', MB_OK Or MB_INFORMATION);
    CM_PADDF : OpenFileDlg(DM_PADD);
    CM_PREMOVE :
      If SrcWin >= 0 Then
        For K := 1 To ProjN Do
          If ProjF[K] = Wins[SrcWin].FileName Then
          Begin
            ProjRemoveAt(K);
            Break;
          End;
    CM_PFILES : ProjFilesDlg;
    CM_PCLOSE :
      Begin
        ProjClear;
        LastSig := '';
        StatusMsg := Acc('Projet ferm^e : F9 compile le source actif');
        Redraw;
      End;
    CM_COMPILE :
      Begin
        PendRun := False;
        If CompileStart(RK_COMPILE, 0) Then ;
      End;
    CM_COMPALL :
      Begin
        PendRun := False;
        If CompileStart(RK_COMPILE, 1) Then ;
      End;
    CM_SYNTAX :
      Begin
        PendRun := False;
        If CompileStart(RK_SYNTAX, 0) Then ;
      End;
    CM_RUN : RunProgram;
    CM_STOP : CompileAbort;
    CM_NEXTERR : NextDiag(1);
    CM_PREVERR : NextDiag(-1);
    CM_INFO : ShowInfo;
    CM_CASCADE : Cascade;
    CM_TILE : Tile;
    CM_NEXT : NextWin;
    CM_WINLIST : WinListDlg;
    CM_CLOSEALL :
      Begin
        CloseCmd := CM_CLOSEALL;
        If CloseAll Then ;
        CloseCmd := CM_CLOSE;
      End;
    CM_HELP : ShowTextWin(SecTitle('AIDE'), 'AIDE');
    CM_HELPWORD : HelpWord;
    CM_KEYS : ShowKeys;
    CM_HELPOPT : ShowTextWin(SecTitle('OPT'), 'OPT');
    CM_LIBS : ShowTextWin(SecTitle('STD'), 'STD');
    CM_LANG : ShowTextWin(SecTitle('LANG'), 'LANG');
    CM_MACROS : ShowTextWin(SecTitle('MACROS'), 'MACROS');
    CM_CARGOHLP : ShowTextWin(SecTitle('CARGO'), 'CARGO');
    CM_SYMBOLS : SymbolsDlg;
    CM_GODEF : GoDef;
    CM_OPENMOD : OpenModule;
    CM_EXAMPLES : ExamplesDlg;
    CM_PAUSE :
      Begin
        OptPause := Not OptPause;
        IniSave;
        If OptPause Then StatusMsg := Acc('Pause apr^gs l''ex^ecution : oui')
        Else StatusMsg := Acc('Pause apr^gs l''ex^ecution : non');
        RedrawStatus;
      End;
    CM_ABOUT : ShowAbout;
    CM_MSGGO : MsgGo(MsgSel);
    CM_MSGCLR :
      Begin
        MsgClear;
        Redraw;
      End;
    CM_MSGCOPY :
      If (MsgSel >= 0) And (MsgSel < MsgCount) Then
      Begin
        ClipN := 0;
        For K := 1 To Length(MsgText[MsgSel]) Do ClipPut(Ord(MsgText[MsgSel][K]));
        ClipBuf[ClipN] := 0;
        If WinOpenClipbrd(Hab) <> 0 Then
        Begin
          Dummy := WinEmptyClipbrd(Hab);
          Dummy := WinSetClipbrdData(Hab, LongInt(@ClipBuf), 1, $400);
          Dummy := WinCloseClipbrd(Hab);
        End;
      End;
  Else
    If (Id >= CM_TPL0) And (Id < CM_TPL0 + 8) Then NewFromTpl(Id - CM_TPL0 + 1)
    Else If (Id >= CM_REC0) And (Id < CM_REC0 + MAXREC) Then
    Begin
      K := Id - CM_REC0 + 1;
      If (Recent[K] <> '') And FileExists(Recent[K]) Then OpenAny(Recent[K])
      Else If Recent[K] <> '' Then
      Begin
        ShowMsg(Acc('Fichier introuvable : ') + Recent[K], PRODUCT, MB_OK Or MB_WARNING);
        For W := K To MAXREC - 1 Do Recent[W] := Recent[W + 1];
        Recent[MAXREC] := '';
        BuildRecentMenu;
      End;
    End
    Else If (Id >= CM_PREC0) And (Id < CM_PREC0 + MAXPREC) Then
    Begin
      K := Id - CM_PREC0 + 1;
      If (PRecent[K] <> '') And IsDir(NoSlash(PRecent[K])) Then
      Begin
        If ExpOpen(PRecent[K]) Then ;
      End
      Else If PRecent[K] <> '' Then
      Begin
        ShowMsg(Acc('Dossier introuvable : ') + PRecent[K], PRODUCT, MB_OK Or MB_WARNING);
        For W := K To MAXPREC - 1 Do PRecent[W] := PRecent[W + 1];
        PRecent[MAXPREC] := '';
        BuildPRecentMenu;
        IniSave;
      End;
    End
    Else If (Id >= CM_WIN0) And (Id < CM_WIN0 + MAXWIN) Then
    Begin
      If Wins[Id - CM_WIN0].Used Then Activate(Id - CM_WIN0);
    End;
  End;
  MenuStates;
  UpdateWinMenu;
  { apres un menu, le clavier revient a l'editeur (sauf boite ouverte) }
  If (DlgFr = 0) And (InfoFr = 0) And (AboutFr = 0) And (OptFr = 0) And (FindFr = 0) And (CompFr = 0) And
     (GpFr = 0) And (GeFr = 0) And (WinQueryActiveWindow(HWND_DESKTOP) = Frame) Then
    Dummy := WinSetFocus(HWND_DESKTOP, Client);
End;

{ ==================================================================== }
{ Souris                                                                }
{ ==================================================================== }

Function HitWin(X, Y : LongInt) : LongInt;
Var K, W, Wx, Wy, Wd, Ht : LongInt;
Begin
  HitWin := -1;
  For K := NZ - 1 DownTo 0 Do
  Begin
    W := ZOrd[K];
    Geo(W, Wx, Wy, Wd, Ht);
    If (X >= Wx) And (X < Wx + Wd) And (Y >= Wy) And (Y < Wy + Ht) Then
    Begin
      HitWin := W;
      Exit;
    End;
  End;
End;

{ position du texte (colonne, ligne) sous le point (X, Y) }
Procedure TextPos(W, X, Y : LongInt; Var C, L : LongInt);
Var X1, Y1, X2, Y2, X0 : LongInt;
Begin
  TextArea(W, X1, Y1, X2, Y2);
  X0 := TextX0(W);
  If X < X0 Then C := Wins[W].LeftC
  Else C := Wins[W].LeftC + (X - X0 + CHW Div 2) Div CHW;
  If Y < Y1 Then L := Wins[W].TopL - 1
  Else L := Wins[W].TopL + (Y - Y1) Div CHH;
  If C < 0 Then C := 0;
  If C > MAXLEN Then C := MAXLEN;
  If L >= ContentLines(W) Then L := ContentLines(W) - 1;
  If L < 0 Then L := 0;
End;

Procedure ThumbDrag(W, Pos : LongInt; Vert : Boolean);
Var X1, Y1, X2, Y2, L, TP, TS, Total, Vis, NewP : LongInt;
Begin
  TextArea(W, X1, Y1, X2, Y2);
  If Vert Then
  Begin
    L := Y2 - Y1 - 2 * SBW; Total := ContentLines(W); Vis := Rows(W);
    ThumbOf(L, Total, Vis, Wins[W].TopL, TP, TS);
    NewP := Pos - Y1 - SBW - DragDY;
  End
  Else
  Begin
    L := X2 - X1 - 2 * SBW; Total := MAXLEN + 1; Vis := Cols(W);
    ThumbOf(L, Total, Vis, Wins[W].LeftC, TP, TS);
    NewP := Pos - X1 - SBW - DragDX;
  End;
  If L - TS <= 0 Then Exit;
  NewP := (NewP * (Total - Vis) + (L - TS) Div 2) Div (L - TS);
  If NewP > Total - Vis Then NewP := Total - Vis;
  If NewP < 0 Then NewP := 0;
  If Vert Then Wins[W].TopL := NewP Else Wins[W].LeftC := NewP;
  RedrawText(W);
End;

Procedure ButtonDown(X, Y, Kc : LongInt; Dbl : Boolean);
Var W, Wx, Wy, Wd, Ht, B, X1, Y1, X2, Y2, L, TP, TS, C, Ln0 : LongInt;
Begin
  { barre d'outils }
  If ShowTool And (Y < WorkTop) Then
  Begin
    L := TbHit(X, Y);
    If L >= 0 Then Command(TbCmd[L]);
    Exit;
  End;
  If Y >= WorkH Then Exit;
  W := HitWin(X, Y);
  If W < 0 Then Exit;
  If W <> TopWin Then
  Begin
    Activate(W);
    UpdateWinMenu;
  End;
  Geo(W, Wx, Wy, Wd, Ht);
  TextArea(W, X1, Y1, X2, Y2);
  B := TTLH - 4;
  { barre de titre : fermer (gauche), agrandir (droite), deplacer }
  If (Y >= Wy + BRD) And (Y < Wy + BRD + TTLH) Then
  Begin
    If (X >= Wx + BRD + 2) And (X < Wx + BRD + 2 + B) Then
    Begin
      If CloseWin(W) Then MenuStates;
      Exit;
    End;
    If ((X >= Wx + Wd - BRD - 2 - B) And (X < Wx + Wd - BRD - 2)) Or Dbl Then
    Begin
      ToggleMax(W);
      Exit;
    End;
    If Not Wins[W].Max Then
    Begin
      Drag := DG_MOVE; DragWin := W; DragDX := X - Wx; DragDY := Y - Wy;
      Dummy := WinSetCapture(HWND_DESKTOP, Client);
    End;
    Exit;
  End;
  { coin bas droit ou bords : taille }
  If Not Wins[W].Max And (((X >= X2) And (Y >= Y2)) Or
     (((X >= Wx + Wd - BRD) Or (X >= X2)) And ((Y >= Wy + Ht - BRD) Or (Y >= Y2)))) Then
  Begin
    Drag := DG_SIZE; DragWin := W; DragDX := Wx + Wd - X; DragDY := Wy + Ht - Y;
    Dummy := WinSetCapture(HWND_DESKTOP, Client);
    Exit;
  End;
  { barre de defilement verticale }
  If (X >= X2) And (X < X2 + SBW) And (Y >= Y1) And (Y < Y2) Then
  Begin
    If Y < Y1 + SBW Then ScrollBy(W, -1, 0)
    Else If Y >= Y2 - SBW Then ScrollBy(W, 1, 0)
    Else
    Begin
      L := Y2 - Y1 - 2 * SBW;
      ThumbOf(L, ContentLines(W), Rows(W), Wins[W].TopL, TP, TS);
      If Y < Y1 + SBW + TP Then ScrollBy(W, -Rows(W), 0)
      Else If Y >= Y1 + SBW + TP + TS Then ScrollBy(W, Rows(W), 0)
      Else
      Begin
        Drag := DG_VTHUMB; DragWin := W; DragDY := Y - (Y1 + SBW + TP);
        Dummy := WinSetCapture(HWND_DESKTOP, Client);
      End;
    End;
    Redraw;
    Exit;
  End;
  { barre horizontale }
  If (Y >= Y2) And (Y < Y2 + SBW) And (X >= X1) And (X < X2) Then
  Begin
    If X < X1 + SBW Then ScrollBy(W, 0, -1)
    Else If X >= X2 - SBW Then ScrollBy(W, 0, 1)
    Else
    Begin
      L := X2 - X1 - 2 * SBW;
      ThumbOf(L, MAXLEN + 1, Cols(W), Wins[W].LeftC, TP, TS);
      If X < X1 + SBW + TP Then ScrollBy(W, 0, -Cols(W))
      Else If X >= X1 + SBW + TP + TS Then ScrollBy(W, 0, Cols(W))
      Else
      Begin
        Drag := DG_HTHUMB; DragWin := W; DragDX := X - (X1 + SBW + TP);
        Dummy := WinSetCapture(HWND_DESKTOP, Client);
      End;
    End;
    Redraw;
    Exit;
  End;
  { texte }
  If (X >= X1) And (X < X2) And (Y >= Y1) And (Y < Y2) Then
  Begin
    TextPos(W, X, Y, C, Ln0);
    If Wins[W].Kind = WK_TREE Then
    Begin
      If (Y - Y1) Div CHH + Wins[W].TopL < TrN Then
      Begin
        TrSel := Ln0;
        StatusMsg := TrPath[TrSel];
        If Dbl Then TreeOpenItem(TrSel) Else Redraw;
      End;
      Exit;
    End;
    If Wins[W].Kind = WK_MSG Then
    Begin
      If (Y - Y1) Div CHH + Wins[W].TopL < MsgCount Then MsgSel := Ln0;
      If Dbl Then MsgGo(MsgSel) Else Redraw;
      Exit;
    End;
    If Dbl Then
    Begin
      Wins[W].CX := C; Wins[W].CY := Ln0;
      SelectWord(W);
      Redraw;
      Exit;
    End;
    CurTo(W, C, Ln0, (Kc And KC_SHIFT) <> 0);
    If Not Wins[W].SelOn Then
    Begin
      Wins[W].SelOn := True;
      Wins[W].SAX := C; Wins[W].SAY := Ln0;
    End;
    Drag := DG_SEL; DragWin := W;
    Dummy := WinSetCapture(HWND_DESKTOP, Client);
    Redraw;
  End;
End;

Procedure MouseMove(X, Y : LongInt);
Var W, NX, NY, C, L, X1, Y1, X2, Y2, P, K : LongInt;
Begin
  W := DragWin;
  If (Drag = DG_NONE) Or (W < 0) Or Not Wins[W].Used Then
  Begin
    { aide des boutons de la barre d'outils dans la barre d'etat }
    If ShowTool And (Y < WorkTop) Then K := TbHit(X, Y) Else K := -1;
    If K <> TbHot Then
    Begin
      { le message en place (bilan de compilation...) revient quand le
        pointeur quitte la barre d'outils }
      If TbHot < 0 Then TbSaved := StatusMsg
      Else If StatusMsg <> TbHint(TbHot) Then TbSaved := StatusMsg;
      TbHot := K;
      If K >= 0 Then StatusMsg := TbHint(K) Else StatusMsg := TbSaved;
      RedrawStatus;
    End;
    { forme du pointeur ; pendant la compilation : sablier sur l'EDI seulement }
    W := HitWin(X, Y);
    P := SPTR_ARROW;
    If (W >= 0) And (Y >= WorkTop) And (Y < WorkH) Then
    Begin
      TextArea(W, X1, Y1, X2, Y2);
      If (X >= X1) And (X < X2) And (Y >= Y1) And (Y < Y2) And (Wins[W].Kind = WK_EDIT) Then P := SPTR_TEXT
      Else If (X >= X2) And (Y >= Y2) And Not Wins[W].Max Then P := SPTR_SIZENWSE;
    End;
    If (CompBusy Or GitBusy) And (P = SPTR_ARROW) Then P := SPTR_WAIT;
    Dummy := WinSetPointer(HWND_DESKTOP, WinQuerySysPointer(HWND_DESKTOP, P, 0));
    Exit;
  End;
  Case Drag Of
    DG_MOVE :
      Begin
        NX := X - DragDX; NY := Y - DragDY - WorkTop;
        If NY < 0 Then NY := 0;
        If NY > AreaH - TTLH Then NY := AreaH - TTLH;
        If NX > CW - 40 Then NX := CW - 40;
        If NX < 40 - Wins[W].W Then NX := 40 - Wins[W].W;
        If (NX <> Wins[W].X) Or (NY <> Wins[W].Y) Then
        Begin
          Wins[W].X := NX; Wins[W].Y := NY;
          Redraw;
        End;
      End;
    DG_SIZE :
      Begin
        NX := MaxI(160, X + DragDX - Wins[W].X);
        NY := MaxI(TTLH + 2 * BRD + 3 * SBW + CHH, Y + DragDY - Wins[W].Y - WorkTop);
        If (NX <> Wins[W].W) Or (NY <> Wins[W].H) Then
        Begin
          Wins[W].W := NX; Wins[W].H := NY;
          Redraw;
        End;
      End;
    DG_VTHUMB : ThumbDrag(W, Y, True);
    DG_HTHUMB : ThumbDrag(W, X, False);
    DG_SEL :
      Begin
        TextArea(W, X1, Y1, X2, Y2);
        If Y >= Y2 Then ScrollBy(W, 1, 0);
        If (Y < Y1) And (Wins[W].TopL > 0) Then ScrollBy(W, -1, 0);
        TextPos(W, X, MinI(Y, Y2 - 1), C, L);
        If (C <> Wins[W].CX) Or (L <> Wins[W].CY) Then
        Begin
          Wins[W].CX := C; Wins[W].CY := L;
          ShowCursor(W);
          RedrawText(W);
        End;
      End;
  End;
End;

Procedure ButtonUp;
Begin
  If Drag <> DG_NONE Then Dummy := WinSetCapture(HWND_DESKTOP, 0);
  If (Drag = DG_SEL) And (DragWin >= 0) Then
    If Not HasSel(DragWin) Then Wins[DragWin].SelOn := False;
  Drag := DG_NONE;
  DragWin := -1;
End;

{ bouton 2 : menu contextuel (le curseur va au point s'il est hors de la
  selection) }
Procedure Button2(X, Y, PmX, PmY : LongInt);
Var W, C, L, X1, Y1, X2, Y2 : LongInt;
Begin
  If Y < WorkTop Then Exit;
  W := HitWin(X, Y);
  If W < 0 Then Exit;
  If W <> TopWin Then
  Begin
    Activate(W);
    UpdateWinMenu;
  End;
  TextArea(W, X1, Y1, X2, Y2);
  If (X >= X1) And (X < X2) And (Y >= Y1) And (Y < Y2) Then
  Begin
    TextPos(W, X, Y, C, L);
    If Wins[W].Kind = WK_TREE Then
    Begin
      If L < TrN Then TrSel := L;
    End
    Else If Wins[W].Kind = WK_MSG Then
    Begin
      If L < MsgCount Then MsgSel := L;
    End
    Else If Not InSel(W, L, C) Then CurTo(W, C, L, False);
    Redraw;
  End;
  ShowContext(PmX, PmY);
End;

{ ==================================================================== }
{ Clavier                                                               }
{ ==================================================================== }

Function KeyEdit(W, Fl, Vk, KCh : LongInt) : Boolean;
Var Sh, Ct : Boolean; L, L1, C1, L2, C2 : LongInt; S : String;
Begin
  KeyEdit := True;
  Sh := (Fl And KC_SHIFT) <> 0;
  Ct := (Fl And KC_CTRL) <> 0;
  If (Fl And KC_VIRTUALKEY) <> 0 Then
    Case Vk Of
      VK_LEFT :
        Begin
          If Ct Then WordLeft(W, Sh)
          Else If Wins[W].CX > 0 Then CurTo(W, Wins[W].CX - 1, Wins[W].CY, Sh)
          Else If Wins[W].CY > 0 Then CurTo(W, LineLen(W, Wins[W].CY - 1), Wins[W].CY - 1, Sh)
          Else CurTo(W, 0, 0, Sh);
          RedrawText(W);
          Exit;
        End;
      VK_RIGHT :
        Begin
          If Ct Then WordRight(W, Sh) Else CurTo(W, Wins[W].CX + 1, Wins[W].CY, Sh);
          RedrawText(W);
          Exit;
        End;
      VK_UP :
        Begin
          If Ct Then
          Begin
            ScrollBy(W, -1, 0);
            If Wins[W].CY >= Wins[W].TopL + Rows(W) Then Wins[W].CY := Wins[W].TopL + Rows(W) - 1;
          End
          Else CurTo(W, Wins[W].CX, Wins[W].CY - 1, Sh);
          RedrawText(W);
          Exit;
        End;
      VK_DOWN :
        Begin
          If Ct Then
          Begin
            ScrollBy(W, 1, 0);
            If Wins[W].CY < Wins[W].TopL Then Wins[W].CY := Wins[W].TopL;
          End
          Else CurTo(W, Wins[W].CX, Wins[W].CY + 1, Sh);
          RedrawText(W);
          Exit;
        End;
      VK_HOME :
        Begin
          If Ct Then CurTo(W, 0, 0, Sh)
          Else
          Begin
            { premier caractere non blanc, puis colonne 1 }
            L := 0;
            S := GetLine(W, Wins[W].CY);
            While (L < Length(S)) And (S[L + 1] = ' ') Do Inc(L);
            If Wins[W].CX = L Then L := 0;
            CurTo(W, L, Wins[W].CY, Sh);
          End;
          RedrawText(W);
          Exit;
        End;
      VK_END :
        Begin
          If Ct Then CurTo(W, LineLen(W, Wins[W].NLines - 1), Wins[W].NLines - 1, Sh)
          Else CurTo(W, LineLen(W, Wins[W].CY), Wins[W].CY, Sh);
          RedrawText(W);
          Exit;
        End;
      VK_PAGEUP :
        Begin
          If Ct Then CurTo(W, 0, 0, Sh)
          Else
          Begin
            ScrollBy(W, -Rows(W) + 1, 0);
            CurTo(W, Wins[W].CX, Wins[W].CY - Rows(W) + 1, Sh);
          End;
          RedrawText(W);
          Exit;
        End;
      VK_PAGEDOWN :
        Begin
          If Ct Then CurTo(W, LineLen(W, Wins[W].NLines - 1), Wins[W].NLines - 1, Sh)
          Else
          Begin
            ScrollBy(W, Rows(W) - 1, 0);
            CurTo(W, Wins[W].CX, Wins[W].CY + Rows(W) - 1, Sh);
          End;
          RedrawText(W);
          Exit;
        End;
      VK_INSERT :
        Begin
          If Sh Then EditCmd(CM_PASTE)
          Else If Ct Then EditCmd(CM_COPY)
          Else
          Begin
            InsMode := Not InsMode;
            RedrawStatus;
          End;
          Exit;
        End;
      VK_DELETE :
        Begin
          If Sh Then EditCmd(CM_CUT)
          Else If CanEdit(W) Then
          Begin
            UndoBegin(W, False);
            DeleteChar(W);
            RedrawText(W);
          End;
          Exit;
        End;
      VK_BACKSPACE :
        Begin
          If CanEdit(W) Then
          Begin
            UndoBegin(W, False);
            BackSpace(W);
            RedrawText(W);
          End;
          Exit;
        End;
      VK_ENTER, VK_NEWLINE :
        Begin
          If CanEdit(W) Then
          Begin
            UndoBegin(W, False);
            NewLine(W);
            RedrawText(W);
          End;
          Exit;
        End;
      VK_TAB :
        If Not Ct And Not ((Fl And KC_ALT) <> 0) Then
        Begin
          If CanEdit(W) Then
          Begin
            UndoBegin(W, False);
            SelRange(W, L1, C1, L2, C2);
            If HasSel(W) And (L2 > L1) Then IndentBlock(W, 1) Else TabKey(W);
            Redraw;
          End;
          Exit;
        End;
      VK_BACKTAB :
        Begin
          If CanEdit(W) Then
          Begin
            UndoBegin(W, False);
            IndentBlock(W, -1);
            Redraw;
          End;
          Exit;
        End;
    End;
  { caracteres }
  If ((Fl And KC_CHAR) <> 0) And (KCh >= 32) And (KCh < 256) And ((Fl And (KC_CTRL Or KC_ALT)) = 0) Then
  Begin
    If CanEdit(W) Then
    Begin
      UndoBegin(W, True);
      TypeChar(W, Chr(KCh));
      Wins[W].UTypeLine := Wins[W].CY;
      RedrawText(W);
    End;
    Exit;
  End;
  KeyEdit := False;
End;

Function KeyMsgWin(Fl, Vk : LongInt) : Boolean;
Begin
  KeyMsgWin := True;
  If (Fl And KC_VIRTUALKEY) <> 0 Then
    Case Vk Of
      VK_UP : If MsgSel > 0 Then Dec(MsgSel);
      VK_DOWN : If MsgSel < MsgCount - 1 Then Inc(MsgSel);
      VK_HOME : If MsgCount > 0 Then MsgSel := 0;
      VK_END : MsgSel := MsgCount - 1;
      VK_PAGEUP : If MsgCount > 0 Then MsgSel := MaxI(0, MsgSel - Rows(MsgWin) + 1);
      VK_PAGEDOWN : MsgSel := MinI(MsgCount - 1, MsgSel + Rows(MsgWin) - 1);
      VK_ENTER, VK_NEWLINE :
        Begin
          MsgGo(MsgSel);
          Exit;
        End;
    Else
      Begin
        KeyMsgWin := False;
        Exit;
      End;
    End
  Else
  Begin
    KeyMsgWin := False;
    Exit;
  End;
  MsgScroll;
  Redraw;
End;

{ touches de l'EDI ; Faux : a traiter par l'editeur ou par PM }
Function KeyGlobal(Fl, Vk, KCh : LongInt) : Boolean;
Var C, W : LongInt; Ct, Al, Sh : Boolean;
Begin
  KeyGlobal := True;
  Ct := (Fl And KC_CTRL) <> 0;
  Al := (Fl And KC_ALT) <> 0;
  Sh := (Fl And KC_SHIFT) <> 0;
  If (Fl And KC_VIRTUALKEY) <> 0 Then
  Begin
    If (Vk = VK_F1) And Sh Then Begin Command(CM_HELP); Exit; End;
    If Vk = VK_F1 Then Begin Command(CM_HELPWORD); Exit; End;
    If (Vk = VK_F1 + 1) And Not Al Then Begin Command(CM_SAVE); Exit; End;
    If (Vk = VK_F1 + 2) And Al Then Begin Command(CM_CLOSE); Exit; End;
    If Vk = VK_F1 + 2 Then Begin Command(CM_FINDNEXT); Exit; End;
    If Vk = VK_F1 + 5 Then Begin Command(CM_NEXT); Exit; End;
    If (Vk = VK_F1 + 7) And Sh Then Begin Command(CM_PREVERR); Exit; End;
    If Vk = VK_F1 + 7 Then Begin Command(CM_NEXTERR); Exit; End;
    If (Vk = VK_F1 + 8) And Ct Then Begin Command(CM_RUN); Exit; End;
    If (Vk = VK_F1 + 8) And Sh Then Begin Command(CM_SYNTAX); Exit; End;
    If Vk = VK_F1 + 8 Then Begin Command(CM_COMPILE); Exit; End;
    If (Vk = VK_F1 + 9) And Sh Then Begin ContextAtCursor; Exit; End;
    If Vk = VK_F1 + 11 Then Begin Command(CM_GODEF); Exit; End;
    If Vk = VK_ESC Then
    Begin
      If CompBusy Then CompileAbort
      Else
      Begin
        W := ActEdit;
        If (W >= 0) And Wins[W].SelOn Then
        Begin
          Wins[W].SelOn := False;
          Redraw;
        End;
      End;
      Exit;
    End;
  End;
  If ((Fl And KC_CHAR) <> 0) Or ((Fl And KC_VIRTUALKEY) = 0) Then
  Begin
    C := KCh;
    If (C >= 1) And (C <= 26) Then C := C + 64;
    C := C And $DF;
    If Al And Not Ct Then
    Begin
      If C = Ord('X') Then Begin Command(CM_EXIT); Exit; End;
      If KCh = Ord('0') Then Begin Command(CM_WINLIST); Exit; End;
    End;
    If Ct And Not Al Then
    Begin
      Case Chr(C) Of
        'N' : Begin Command(CM_NEW); Exit; End;
        'O' : Begin Command(CM_OPEN); Exit; End;
        'S' : Begin Command(CM_SAVE); Exit; End;
        'F' : Begin Command(CM_FIND); Exit; End;
        'H' : Begin Command(CM_REPLACE); Exit; End;
        'G' : Begin Command(CM_GOTO); Exit; End;
        'A' : Begin Command(CM_SELALL); Exit; End;
        'C' : Begin Command(CM_COPY); Exit; End;
        'X' : Begin Command(CM_CUT); Exit; End;
        'V' : Begin Command(CM_PASTE); Exit; End;
        'Z' : Begin Command(CM_UNDO); Exit; End;
        'Y' : Begin Command(CM_REDO); Exit; End;
        'K' : Begin Command(CM_COMMENT); Exit; End;
        'U' : Begin Command(CM_UNCOMMENT); Exit; End;
        'B' : Begin Command(CM_MATCH); Exit; End;
        'L' : Begin Command(CM_SYMBOLS); Exit; End;
        'D' : Begin Command(CM_GODEF); Exit; End;
        'E' : Begin Command(CM_OPENMOD); Exit; End;
      End;
    End;
  End;
  KeyGlobal := False;
End;

{ ==================================================================== }
{ Fenetre principale                                                    }
{ ==================================================================== }

Function MainProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Rc : Array[0..3] Of LongInt; Fl, Vk, KCh, W : LongInt; Busy : Boolean;
Begin
  MainProc := 0;
  Case Msg Of
    WM_SIZE :
      Begin
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        CW := Rc[2]; CH := Rc[3];
        { l'explorateur range a gauche garde toute la hauteur }
        If (TreeWin >= 0) And Wins[TreeWin].Used And (EdLeft > 0) Then Wins[TreeWin].H := AreaH;
      End;
    WM_PAINT : PaintAll(H);
    WM_INITMENU :
      Begin
        { coches a jour avant d'ouvrir un menu (Encodage : le source actif) }
        MenuStates;
        MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_TIMER :
      If (Mp1 And $FFFF) = 7 Then
      Begin
        Busy := CompBusy;
        CompilePoll;
        If Busy And Not CompBusy Then MenuStates;
      End
      Else If (Mp1 And $FFFF) = 8 Then RunPoll
      Else If (Mp1 And $FFFF) = 9 Then GitPoll
      Else MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
    WM_BUTTON1DOWN :
      Begin
        { un clic dans la zone client rend aussi la fenetre principale active
          (titre bleu, clavier) : apres STARTUP.CMD ou un menu ferme par Echap }
        If WinQueryActiveWindow(HWND_DESKTOP) <> Frame Then Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
        Dummy := WinSetFocus(HWND_DESKTOP, H);
        ButtonDown(S16(Mp1), CH - 1 - S16(Mp1 Shr 16), Hi16(Mp2), False);
        MainProc := 1;
      End;
    WM_REACTIVATE :
      Begin
        { aucune boite de RUSTDEV ouverte : la fenetre principale est active
          et son titre est redessine ; pas pendant l'execution d'un
          programme (Ctrl+F9 apres une compilation : la boite de progression
          fermee posterait ce message apres l'ouverture de la fenetre du
          programme, qui passerait derriere l'EDI) }
        If (DlgFr = 0) And (OptFr = 0) And (FindFr = 0) And (InfoFr = 0) And (AboutFr = 0) And
           (CompFr = 0) And (GpFr = 0) And (GeFr = 0) And (InModal = 0) And (RunSes < 0) Then
        Begin
          If WinQueryActiveWindow(HWND_DESKTOP) <> Frame Then Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
          Dummy := WinInvalidateRect(Frame, 0, 0);
        End;
        MainProc := 1;
      End;
    WM_BUTTON1DBLCLK :
      Begin
        ButtonDown(S16(Mp1), CH - 1 - S16(Mp1 Shr 16), Hi16(Mp2), True);
        MainProc := 1;
      End;
    WM_BUTTON1UP :
      Begin
        ButtonUp;
        MainProc := 1;
      End;
    WM_BUTTON2DOWN :
      Begin
        If WinQueryActiveWindow(HWND_DESKTOP) <> Frame Then Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
        Button2(S16(Mp1), CH - 1 - S16(Mp1 Shr 16), S16(Mp1), S16(Mp1 Shr 16));
        MainProc := 1;
      End;
    WM_MOUSEMOVE :
      Begin
        MouseMove(S16(Mp1), CH - 1 - S16(Mp1 Shr 16));
        MainProc := 1;
      End;
    WM_COMMAND : Command(Lo16(Mp1));
    WM_CHAR :
      Begin
        Fl := Lo16(Mp1); Vk := Hi16(Mp2); KCh := Lo16(Mp2);
        If (Fl And KC_KEYUP) <> 0 Then
        Begin
          MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
          Exit;
        End;
        If KeyGlobal(Fl, Vk, KCh) Then
        Begin
          MainProc := 1;
          Exit;
        End;
        W := TopWin;
        If (W >= 0) And (Wins[W].Kind = WK_TREE) Then
        Begin
          If KeyTreeWin(Fl, Vk) Then
          Begin
            MainProc := 1;
            Exit;
          End;
        End
        Else If (W >= 0) And (Wins[W].Kind = WK_MSG) Then
        Begin
          If KeyMsgWin(Fl, Vk) Then
          Begin
            MainProc := 1;
            Exit;
          End;
        End
        Else If W >= 0 Then
          If KeyEdit(W, Fl, Vk, KCh) Then
          Begin
            If (StatusMsg <> '') And (TbHot < 0) Then
            Begin
              StatusMsg := '';
              RedrawStatus;
            End;
            MainProc := 1;
            Exit;
          End;
        MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_CLOSE : Quit;
  Else
    MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ ==================================================================== }
{ /TEST : essais internes sans fenetre (resultats sur COM1)             }
{ ==================================================================== }

Var TNb, TBad : LongInt;

Procedure TCheck(Name : String; Ok : Boolean; Detail : String);
Begin
  Inc(TNb);
  If Ok Then Log('OK    ' + Name)
  Else
  Begin
    Inc(TBad);
    Log('ECHEC ' + Name + ' : ' + Detail);
  End;
End;

{ classes des caracteres d'une ligne coloree : . texte, k mot-clef, b
  type primitif, t nom de std, s chaine ou caractere, e sequence
  d'echappement, n nombre, c commentaire, m macro, a attribut, l duree de
  vie ; St : etat du lexeur au debut de la ligne }
Function ColClassSt(S : String; St : LongInt) : String;
Var K : LongInt; R : String;
Begin
  Dummy := LexLine(S, St, True);
  R := '';
  For K := 1 To Length(S) Do
    If Col[K] = C_KW Then R := R + 'k'
    Else If Col[K] = C_BTYPE Then R := R + 'b'
    Else If Col[K] = C_TYPE Then R := R + 't'
    Else If Col[K] = C_STR Then R := R + 's'
    Else If Col[K] = C_ESC Then R := R + 'e'
    Else If Col[K] = C_NUM Then R := R + 'n'
    Else If Col[K] = C_CMT Then R := R + 'c'
    Else If Col[K] = C_MACRO Then R := R + 'm'
    Else If Col[K] = C_ATTR Then R := R + 'a'
    Else If Col[K] = C_LIFE Then R := R + 'l'
    Else R := R + '.';
  ColClassSt := R;
End;

Procedure TColSt(S : String; St : LongInt; Exp : String);
Var R : String;
Begin
  R := ColClassSt(S, St);
  TCheck('couleur [' + S + ']', R = Exp, 'obtenu ' + R + ', attendu ' + Exp);
End;

Procedure TCol(S : String; Exp : String);
Begin
  TColSt(S, ST_NORMAL, Exp);
End;

Function Rep(C : Char; N : LongInt) : String;
Var S : String; K : LongInt;
Begin
  S := '';
  For K := 1 To N Do S := S + C;
  Rep := S;
End;

Procedure TDiag(S : String; EKind : LongInt; EFile : String; ELn, ECl : LongInt; ECode : String);
Var Fi, Cd, Tx : String; Ln, Cl, K : LongInt;
Begin
  K := ParseDiag(S, Fi, Ln, Cl, Cd, Tx);
  TCheck('diagnostic [' + Copy(S, 1, 50) + ']', (K = EKind) And (Fi = EFile) And (Ln = ELn) And (Cl = ECl) And (Cd = ECode),
         'genre ' + IStr(K) + ' fichier ' + Fi + ' (' + IStr(Ln) + ',' + IStr(Cl) + ') code ' + Cd);
End;

Function DocText(W : LongInt) : String;
Var K : LongInt; S : String;
Begin
  S := '';
  For K := 0 To Wins[W].NLines - 1 Do
  Begin
    If K > 0 Then S := S + '|';
    S := S + GetLine(W, K);
  End;
  DocText := S;
End;

{ ajouter des lignes (separees par "|") a la fin du document W }
Procedure TAppend(W : LongInt; S : String);
Var P : LongInt; Line : String; Done : Boolean;
Begin
  UndoOff := True;
  Done := False;
  Repeat
    P := Pos('|', S);
    If P = 0 Then
    Begin
      Line := S; S := ''; Done := True;
    End
    Else
    Begin
      Line := Copy(S, 1, P - 1);
      S := Copy(S, P + 1, 255);
    End;
    If DocIns(W, Wins[W].NLines, Line) Then ;
  Until Done;
  UndoOff := False;
  Wins[W].Modified := False;
  UndoMarkSaved(W);
End;

{ document de test : lignes separees par "|" }
Function TDoc(S : String) : LongInt;
Var W : LongInt;
Begin
  W := NewFilledDoc(64);
  TDoc := W;
  If W >= 0 Then TAppend(W, S);
End;

{ taper un texte au curseur (une action par caractere, comme au clavier) }
Procedure TType(W : LongInt; S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
  Begin
    UndoBegin(W, True);
    TypeChar(W, S[K]);
    Wins[W].UTypeLine := Wins[W].CY;
  End;
End;

Procedure TEnter(W : LongInt);
Begin
  UndoBegin(W, False);
  NewLine(W);
End;

{ symboles trouves : "genre:nom@ligne" separes par des blancs }
Function SymList : String;
Var K : LongInt; T : String;
Begin
  T := '';
  For K := 0 To SymN - 1 Do T := Copy(T + IStr(SymKind[K]) + ':' + SymName[K] + '@' + IStr(SymLine[K]) + ' ', 1, 255);
  SymList := TrimR(T);
End;

{ ecrire un fichier de test (lignes separees par "|") }
Procedure TFile(N, S : String);
Var F : Text; P : LongInt;
Begin
  MakeDirs(DirOf(N));
  Assign(F, N);
  {$I-} Rewrite(F); {$I+}
  If IOResult <> 0 Then Exit;
  Repeat
    P := Pos('|', S);
    If P = 0 Then
    Begin
      WriteLn(F, S);
      S := '';
    End
    Else
    Begin
      WriteLn(F, Copy(S, 1, P - 1));
      S := Copy(S, P + 1, 255);
    End;
  Until S = '';
  Close(F);
  If IOResult <> 0 Then ;
End;

Procedure TErase(N : String);
Var F : File;
Begin
  Assign(F, N);
  {$I-} Erase(F); {$I+}
  If IOResult <> 0 Then ;
End;

Procedure TRmDir(N : String);
Begin
  {$I-} RmDir(N); {$I+}
  If IOResult <> 0 Then ;
End;

{ fermer toutes les fenetres (essais) }
Procedure TCloseAll;
Var K : LongInt;
Begin
  For K := 0 To MAXWIN - 1 Do
    If Wins[K].Used Then
    Begin
      Wins[K].Modified := False;
      CloseWinNow(K);
    End;
End;

{ accolades equilibrees dans les lignes K1..K2 de TplText (code du Rust,
  hors commentaires et chaines) }
Function TplBalanced(K1, K2 : LongInt) : Boolean;
Var K, J, D, St : LongInt; T : String;
Begin
  D := 0; St := ST_NORMAL;
  TplBalanced := False;
  For K := K1 To K2 Do
  Begin
    If (TplText[K] <> '') And (TplText[K][1] = '%') Then
    Begin
      If D <> 0 Then Exit;
      St := ST_NORMAL;
      Continue;
    End;
    T := CodeOfSt(TplText[K], St);
    St := LexLine(TplText[K], St, False);
    For J := 1 To Length(T) Do
      If (T[J] = '{') Or (T[J] = '(') Or (T[J] = '[') Then Inc(D)
      Else If (T[J] = '}') Or (T[J] = ')') Or (T[J] = ']') Then Dec(D);
    If D < 0 Then Exit;
  End;
  TplBalanced := (D = 0) And (St = ST_NORMAL);
End;

{ --- essais des sources UTF-8 --- }
{ ecrire le fichier N, octets tels quels }
Procedure TWriteRaw(N, S : String);
Var F : File; Put : LongInt;
Begin
  Assign(F, N);
  {$I-} Rewrite(F, 1); {$I+}
  If IOResult <> 0 Then Exit;
  Put := 0;
  If Length(S) > 0 Then BlockWrite(F, S[1], Length(S), Put);
  Close(F);
  If IOResult <> 0 Then ;
End;

{ contenu d'un petit fichier (255 octets au plus ; '?NUL?' : illisible) }
Function TReadRaw(N : String) : String;
Var F : File; S : String; Got : LongInt;
Begin
  TReadRaw := '?NUL?';
  Assign(F, N);
  {$I-} Reset(F, 1); {$I+}
  If IOResult <> 0 Then Exit;
  S := '';
  Got := 0;
  If FileSize(F) <= 255 Then
  Begin
    BlockRead(F, S[1], FileSize(F), Got);
    S[0] := Chr(Got);
    TReadRaw := S;
  End;
  Close(F);
  If IOResult <> 0 Then ;
End;

{ les fichiers A et B sont-ils identiques, octet par octet ? }
Function TSameFile(A, B : String) : Boolean;
Var FA, FB : File; BA, BB : Array[0..4095] Of Byte; GA, GB, K : LongInt; Ok : Boolean;
Begin
  TSameFile := False;
  If (FileSizeOf(A) < 0) Or (FileSizeOf(A) <> FileSizeOf(B)) Then Exit;
  Assign(FA, A); Assign(FB, B);
  {$I-} Reset(FA, 1); {$I+}
  If IOResult <> 0 Then Exit;
  {$I-} Reset(FB, 1); {$I+}
  If IOResult <> 0 Then
  Begin
    Close(FA);
    Exit;
  End;
  Ok := True;
  Repeat
    GA := 0; GB := 0;
    BlockRead(FA, BA, SizeOf(BA), GA);
    BlockRead(FB, BB, SizeOf(BB), GB);
    If GA <> GB Then Ok := False
    Else
      For K := 0 To GA - 1 Do
        If BA[K] <> BB[K] Then Ok := False;
  Until Not Ok Or (GA <= 0);
  Close(FA); Close(FB);
  If IOResult <> 0 Then ;
  TSameFile := Ok;
End;

{ ouvrir N dans un document (sans fichiers recents ni fenetre active) }
Function TLoad(N : String) : LongInt;
Var W : LongInt;
Begin
  W := NewFilledDoc(512);
  TLoad := W;
  If W < 0 Then Exit;
  If Not LoadFile(W, N) Then
  Begin
    CloseWinNow(W);
    TLoad := -1;
    Exit;
  End;
  Wins[W].FileName := N;
End;

{ ouvrir puis enregistrer sans modification chaque source Pat du dossier
  Dir : NF fichiers, NU en UTF-8, NS enregistres a l'identique }
Procedure TRoundTrip(Dir, Pat, Tmp : String; Var NF, NU, NS : LongInt);
Var SR : SearchRec; W : LongInt;
Begin
  NF := 0; NU := 0; NS := 0;
  FindFirst(Dir + Pat, AnyFile, SR);
  While DosError = 0 Do
  Begin
    If (SR.Attr And Directory) = 0 Then
    Begin
      W := TLoad(Dir + SR.Name);
      If W >= 0 Then
      Begin
        Inc(NF);
        If Wins[W].Enc <> EN_850 Then Inc(NU);
        If SaveFile(W, Tmp) And TSameFile(Dir + SR.Name, Tmp) And (SaveLost = 0) Then Inc(NS)
        Else Log('  (diff'#130'rent : ' + SR.Name + ')');
        CloseWinNow(W);
      End;
    End;
    FindNext(SR);
  End;
  TErase(Tmp);
End;

Procedure RunTests;
Var W, W2, K, Ok, Ln, Cl : LongInt; S, T, D, Fi, Tx : String; Fd : Boolean; F : Text;
Begin
  TNb := 0; TBad := 0;
  Log('RUSTDEV /TEST - ' + PRODUCT + ' ' + VERSION);
  { 1. coloration syntaxique du Rust }
  TCol('fn main() {', 'kk' + Rep('.', 9));
  TCol('let x: i32 = 10u8;', 'kkk....bbb...nnnn.');
  TCol('println!("a\n{}", x);', 'mmmmmmmm.sseesss.....');
  TCol('// commentaire', Rep('c', 14));
  TCol('/// doc', 'ccccccc');
  TCol('//! module', Rep('c', 10));
  TCol('let s = r#"a"b"#;', 'kkk.....ssssssss.');
  TCol('let c = ''x''; let e = ''\n'';', 'kkk.....sss..kkk.....sees.');
  TCol('fn f<''a>(x: &''a str) -> &''a str {', 'kk...ll......ll.bbb......ll.bbb..');
  TCol('#[derive(Debug, Clone)]', Rep('a', 23));
  TCol('#![allow(dead_code)]', Rep('a', 20));
  TCol('let n = 1_000_000i64 + 0xFF + 0b1010 + 2.5e-3f64;', 'kkk.....' + Rep('n', 12) + '...nnnn...nnnnnn...' + Rep('n', 9) + '.');
  TCol('for i in 0..10 {', 'kkk...kk.n..nn..');
  TCol('x.0.1 + t.0', '..n.n.....n');
  TCol('let v: Vec<String> = Vec::new();', 'kkk....ttt.tttttt....ttt........');
  TCol('self.x; Self::new()', 'kkkk....kkkk.......');
  TCol('b"octets" b''A''', 'sssssssss.ssss');
  TCol('r#type', '......');
  TCol('if a!=b {}', 'kk........');
  TCol('vec![1, 2]', 'mmmm.n..n.');
  TCol('"\u{E9}t\u{e9}"', 's' + Rep('e', 6) + 's' + Rep('e', 6) + 's');
  TCol('impl Display for Option<u8> {', 'kkkk.ttttttt.kkk.tttttt.bb...');
  TCol('async fn f() -> Result<(), Box<dyn Error>>', 'kkkkk.kk........tttttt.....ttt.kkk.ttttt..');
  TCheck('commentaires imbriques', (LexLine('x /* a /* b */ c', ST_NORMAL, False) = ST_CMT) And
         (LexLine('/* /*', ST_NORMAL, False) = ST_CMT + 1) And (LexLine('fin */ y', ST_CMT, False) = ST_NORMAL) And
         (LexLine('*/ */ z', ST_CMT + 1, False) = ST_NORMAL), '');
  TColSt('fin */ let', ST_CMT, 'cccccc.kkk');
  TCheck('chaine sur plusieurs lignes', (LexLine('let s = "debut', ST_NORMAL, False) = ST_STR) And
         (LexLine('suite \', ST_STR, False) = ST_STR) And (LexLine('fin"; x', ST_STR, False) = ST_NORMAL), '');
  TColSt('fin"; let', ST_STR, 'ssss..kkk');
  TCheck('chaine brute sur plusieurs lignes', (LexLine('let s = r##"a', ST_NORMAL, False) = ST_RAW + 2) And
         (LexLine('b"#', ST_RAW + 2, False) = ST_RAW + 2) And (LexLine('c"## ;', ST_RAW + 2, False) = ST_NORMAL), '');
  TCheck('code sans commentaires ni chaines', CodeOfStr('let s = "{"; // }') = 'let s =    ;', CodeOfStr('let s = "{"; // }'));
  TCheck('code sans attribut', CodeOfStr('#[cfg(test)] mod tests {') = 'mod tests {', CodeOfStr('#[cfg(test)] mod tests {'));
  TCheck('mots-clefs et types', IsRustKw('fn') And IsRustKw('impl') And IsRustKw('async') And IsRustKw('dyn') And
         Not IsRustKw('Fn') And IsRustPrim('usize') And IsRustPrim('str') And IsStdName('HashMap') And
         IsStdName('Result') And Not IsStdName('Compte'), '');
  { 2. lignes de diagnostic de RUSTC }
  TDiag('C:\RUST\BONJOUR.RS(12,5): erreur: ";" attendu', MK_ERR, 'C:\RUST\BONJOUR.RS', 12, 5, '');
  TDiag('C:\RUST\GEOM.RS(20,9): avertissement: variable inutilis'#130'e : `x`', MK_WARN, 'C:\RUST\GEOM.RS', 20, 9, '');
  TDiag('C:\RUST\A.RS(3,17): erreur[E0382]: emprunt d''une valeur d'#130'plac'#130'e', MK_ERR, 'C:\RUST\A.RS', 3, 17, 'E0382');
  TDiag('C:\RUST\A.RS(4,2): erreur E0308: types incompatibles', MK_ERR, 'C:\RUST\A.RS', 4, 2, 'E0308');
  TDiag('  = aide: utilisez .clone()', MK_HELP, '', 0, 0, '');
  TDiag('RUSTC: erreur: fichier introuvable : X.RS', MK_ERR, '', 0, 0, '');
  TDiag('RUSTLIB(120,7): erreur: type incompatible', MK_ERR, 'RUSTLIB', 120, 7, '');
  TDiag('src\main.rs:7:4: error: expected `;`', MK_ERR, 'src\main.rs', 7, 4, '');
  TDiag('Compilation r'#130'ussie : 0 erreur(s), 2 avertissement(s), BONJOUR.EXE (1234 octets), 0.4 s', MK_OK, '', 0, 0, '');
  TDiag('Compilation '#130'chou'#130'e : 3 erreur(s), 0 avertissement(s)', MK_FAIL, '', 0, 0, '');
  MsgClear;
  DiagDir := 'C:\RUST\';
  K := AddCompilerLine('C:\RUST\BONJOUR.RS(12,5): erreur: ";" attendu');
  TCheck('message affiche', (MsgCount = 1) And (MsgText[0] = 'BONJOUR.RS(12,5): erreur: ";" attendu') And
         (MsgLine[0] = 12) And (MsgCol[0] = 5) And (MsgFile[0] >= 0) And (MsgFiles[MsgFile[0]] = 'C:\RUST\BONJOUR.RS'),
         MsgText[0]);
  K := AddCompilerLine('  = aide: ajoutez ";" en fin de ligne');
  TCheck('ligne "= aide:" rattachee a son erreur', (K = MK_HELP) And (MsgCount = 2) And (MsgKind[1] = MK_HELP) And
         (MsgLine[1] = 12) And (MsgCol[1] = 5) And (MsgFile[1] = MsgFile[0]) And
         (MsgText[1] = '    = aide: ajoutez ";" en fin de ligne'), MsgText[1]);
  K := AddCompilerLine('geom.rs(3,1): erreur[E0425]: nom introuvable');
  TCheck('chemin relatif au repertoire de RUSTC, code', (MsgCount = 3) And (MsgFile[2] >= 0) And
         (MsgFiles[MsgFile[2]] = 'C:\RUST\GEOM.RS') And (MsgText[2] = 'GEOM.RS(3,1): erreur[E0425]: nom introuvable'),
         MsgText[2]);
  TCheck('comptes erreurs / avertissements', (MsgCounts(K, Ok) = 2) Or ((K = 2) And (Ok = 0)), IStr(K) + ' ' + IStr(Ok));
  { 3. panic du programme }
  TCheck('panic (Rust 1.73 et suivants)', ParsePanic('thread ''main'' panicked at C:\RUST\ERREURS.RS:12:5:', Fi, Ln, Cl, Tx) And
         (Fi = 'C:\RUST\ERREURS.RS') And (Ln = 12) And (Cl = 5) And (Tx = ''), Fi + ' ' + IStr(Ln) + ',' + IStr(Cl));
  TCheck('panic (ancien format, message)', ParsePanic('thread ''main'' panicked at ''division par zero'', src\main.rs:7:13', Fi, Ln, Cl, Tx) And
         (Fi = 'src\main.rs') And (Ln = 7) And (Cl = 13) And (Tx = 'division par zero'), Fi + ' ' + Tx);
  TCheck('panic (chemin a barres obliques)', ParsePanic('thread ''main'' panicked at src/main.rs:3:9:', Fi, Ln, Cl, Tx) And
         (Fi = 'src/main.rs') And (Ln = 3) And (Cl = 9), Fi);
  TCheck('pas un panic', Not ParsePanic('Bonjour, OS2-Zero !', Fi, Ln, Cl, Tx) And
         Not ParsePanic('panicked at nulle part', Fi, Ln, Cl, Tx), '');
  RunPanic := False; RunCode := -1;
  RunScanLine('thread ''main'' panicked at C:\RUST\X.RS:4:9:', 'index hors limites : 10');
  RunScanLine('[RUSTDEV] code de sortie 101', '');
  TCheck('ecran du programme : panic et code de sortie', RunPanic And (RunPFi = 'C:\RUST\X.RS') And (RunPLn = 4) And
         (RunPCl = 9) And (RunPTx = 'index hors limites : 10') And (RunCode = 101), RunPTx + ' ' + IStr(RunCode));
  MsgClear;
  DiagDir := 'C:\RUST\';
  AddPanic('X.RS', 4, 9, 'boum');
  TCheck('panic dans la fenetre Messages', (MsgCount = 2) And (MsgKind[0] = MK_PANIC) And (MsgLine[0] = 4) And
         (MsgCol[0] = 9) And (MsgFile[0] >= 0) And (MsgFiles[MsgFile[0]] = 'C:\RUST\X.RS') And (MsgKind[1] = MK_HELP),
         IStr(MsgCount) + ' ' + MsgText[0]);
  MsgClear;
  { 4. ligne de commande de RUSTC }
  Target := TG_WIN; OptErrLim := 50; OptInc := ''; OptDefs := 'debug; avec_log'; OptEd := '2021';
  OptExtra := ''; OptNoWarn := False; OptNoChecks := False; OptStack := 0; OptOverflow := True; OptOpt := False;
  CompDir := 'C:\RUST\'; CompProj := False;
  ArgBegin('C:\RUSTC.EXE');
  BuildRustcArgs(RK_COMPILE, RelTo('C:\RUST\BONJOUR.EXE', CompDir));
  ArgAdd(QuoteArg(RelTo('C:\RUST\BONJOUR.RS', CompDir)));
  S := ArgText;
  T := '/NOLOGO /PRG /FULLPATHS /ERRLIMIT:50 /T:WIN /O:BONJOUR.EXE --edition 2021 -C overflow-checks=on ' +
       '/D:debug /D:avec_log BONJOUR.RS';
  TCheck('ligne de commande (Windows, cfg)', S = T, S);
  TCheck('bloc des arguments (programme#0arguments#0#0)', (GetZ(LongInt(@ArgBuf)) = 'C:\RUSTC.EXE') And
         (ArgBuf[ArgStart0 - 1] = 0) And (ArgBuf[ArgLen] = 0) And (ArgBuf[ArgLen + 1] = 0), '');
  Target := TG_DOS; OptDefs := ''; OptNoWarn := True; OptNoChecks := True; OptStack := 65536;
  OptOverflow := False; OptOpt := True; OptEd := '2015';
  ArgBegin('C:\RUSTC.EXE');
  BuildRustcArgs(RK_SYNTAX, 'D:\SORTIE\X.EXE');
  ArgAdd(QuoteArg('C:\MES SOURCES\Y.RS'));
  S := ArgText;
  T := '/NOLOGO /PRG /FULLPATHS /ERRLIMIT:50 /T:DOS /SYNTAX --edition 2015 -C overflow-checks=off /NOWARN /NOCHECKS ' +
       '"C:\MES SOURCES\Y.RS"';
  TCheck('ligne de commande (syntaxe, DOS)', S = T, S);
  Target := TG_OS2;
  ArgBegin('C:\RUSTC.EXE');
  BuildRustcArgs(RK_COMPILE, 'Y.EXE');
  S := ArgText;
  T := '/NOLOGO /PRG /FULLPATHS /ERRLIMIT:50 /T:OS2 /O:Y.EXE --edition 2015 -C overflow-checks=off -O /NOWARN ' +
       '/NOCHECKS /STACK:65536';
  TCheck('ligne de commande (OS/2, -O, pile)', S = T, S);
  OptErrLim := 100; OptNoWarn := False; OptNoChecks := False; OptStack := 0; OptOverflow := True; OptOpt := False;
  OptEd := '2021';
  ProjEd := '2018'; ProjInc := 'C:\PROJ\MODS'; ProjDefs := 'feature_x'; CompProj := True;
  ArgBegin('C:\RUSTC.EXE');
  BuildRustcArgs(RK_SYNTAX, '');
  S := ArgText;
  T := '/NOLOGO /PRG /FULLPATHS /ERRLIMIT:100 /T:OS2 /SYNTAX --edition 2018 -C overflow-checks=on /I:C:\PROJ\MODS ' +
       '/D:feature_x';
  TCheck('ligne de commande (reglages du projet)', S = T, S);
  ProjClear; CompProj := False;
  { 5. fichiers, fn main, modules }
  TCheck('fichiers Rust et projets', IsRustSrc('A.RS') And IsRustSrc('b.rs') And Not IsRustSrc('C.RSP') And
         IsCargoToml('C:\X\Cargo.toml') And IsProjFile('P.RSP') And IsProjFile('CARGO.TOML') And
         Not IsProjFile('A.TOML') And IsRustFile('Cargo.toml'), '');
  TCheck('fn main', CodeHasMain('fn main() {') And CodeHasMain('pub fn main()') And
         CodeHasMain('fn main () -> Result<(), String> {') And CodeHasMain('async fn main()') And
         Not CodeHasMain('fn mainly()') And Not CodeHasMain('let main = 1;') And Not CodeHasMain('fn domain()'), '');
  TCheck('mod nom;', (ModDecl('mod geom;') = 'geom') And (ModDecl('pub mod geom ;') = 'geom') And
         (ModDecl('pub(crate) mod a;') = 'a') And (ModDecl('mod tests {') = '') And (ModDecl('let model;') = ''), '');
  TCheck('visibilite et qualificatifs', (StripVis('pub(crate) fn f()') = 'fn f()') And
         (StripQual('pub const unsafe fn g()') = 'fn g()') And (StripQual('const N: u8 = 1') = 'const N: u8 = 1'), '');
  D := WorkDir + 'RDTEST\';
  TFile(D + 'MAIN.RS', 'mod geom;|mod outils;|fn main() {|    geom::f();|}');
  TFile(D + 'GEOM.RS', '// geom|mod forme;|pub fn f() {}');
  TFile(D + 'OUTILS\MOD.RS', 'pub fn aide() {}');
  TFile(D + 'GEOM\FORME.RS', 'pub struct Carre;');
  S := ModPath(D + 'MAIN.RS', 'geom', Fd);
  TCheck('module : nom.rs', Fd And (S = D + 'GEOM.RS'), S);
  S := ModPath(D + 'MAIN.RS', 'outils', Fd);
  TCheck('module : nom\mod.rs', Fd And (S = D + 'OUTILS\MOD.RS'), S);
  S := ModPath(D + 'GEOM.RS', 'forme', Fd);
  TCheck('sous-module (geom\forme.rs)', Fd And (S = D + 'GEOM\FORME.RS'), S);
  S := ModPath(D + 'MAIN.RS', 'absent', Fd);
  TCheck('module absent : nom propose', Not Fd And (S = D + 'ABSENT.RS'), S);
  ModsOf(D + 'MAIN.RS');
  TCheck('modules declares dans un fichier', (ModN = 2) And (ModNames[1] = 'geom') And (ModNames[2] = 'outils'), IStr(ModN));
  S := RootFor(D + 'GEOM.RS');
  TCheck('racine d''un module (main.rs voisin)', S = D + 'MAIN.RS', S);
  S := RootFor(D + 'GEOM\FORME.RS');
  TCheck('racine d''un sous-module (main.rs parent)', S = D + 'MAIN.RS', S);
  TCheck('racine d''un programme', RootFor(D + 'MAIN.RS') = D + 'MAIN.RS', RootFor(D + 'MAIN.RS'));
  TCheck('fn main lu dans un fichier', HasMain(D + 'MAIN.RS') And Not HasMain(D + 'GEOM.RS'), '');
  { projet .RSP qui reunit la racine et ses modules (lus dans les sources) }
  ProjClear;
  TFile(D + 'ESSAI.RSP', '; Rust Developer - projet|Nom=essai|Cible=DOS|Racine=MAIN.RS');
  Ok := 0;
  If RspLoad(D + 'ESSAI.RSP') Then Ok := 1;
  TCheck('projet .RSP : modules trouves', (Ok = 1) And (ProjN = 4) And (ProjF[1] = D + 'MAIN.RS') And
         ProjHas(D + 'GEOM.RS') And ProjHas(D + 'OUTILS\MOD.RS') And ProjHas(D + 'GEOM\FORME.RS') And
         (ProjRoot = D + 'MAIN.RS') And (ProjBin = 'essai') And (Target = TG_DOS), IStr(ProjN));
  Target := TG_OS2;
  ProjClear;
  TErase(D + 'ESSAI.RSP'); TErase(D + 'MAIN.RS'); TErase(D + 'GEOM.RS'); TErase(D + 'OUTILS\MOD.RS');
  TErase(D + 'GEOM\FORME.RS');
  TRmDir(D + 'OUTILS'); TRmDir(D + 'GEOM'); TRmDir(Copy(D, 1, Length(D) - 1));
  { 6. retrait automatique, accolades, annuler / retablir }
  W := TDoc('fn main() {');
  If W >= 0 Then
  Begin
    Wins[W].CY := 0; Wins[W].CX := 11;
    TEnter(W);
    TCheck('Entree apres {', (Wins[W].CY = 1) And (Wins[W].CX = 4), IStr(Wins[W].CX));
    TType(W, 'let x = 1;');
    TEnter(W); TType(W, '}');
    S := DocText(W);
    TCheck('retrait apres { et } aligne', S = 'fn main() {|    let x = 1;|}', S);
    TCheck('annuler la frappe de }', UndoStep(W, False) And (DocText(W) = 'fn main() {|    let x = 1;|    '), DocText(W));
    TCheck('retablir', UndoStep(W, True) And (DocText(W) = 'fn main() {|    let x = 1;|}'), DocText(W));
    CloseWinNow(W);
  End;
  W := TDoc('if a {}');
  If W >= 0 Then
  Begin
    Wins[W].CY := 0; Wins[W].CX := 6;
    TEnter(W);
    S := DocText(W);
    TCheck('Entree entre { et }', (S = 'if a {|    |}') And (Wins[W].CY = 1) And (Wins[W].CX = 4),
           S + ' CX=' + IStr(Wins[W].CX));
    CloseWinNow(W);
  End;
  W := TDoc('match n {');
  If W >= 0 Then
  Begin
    Wins[W].CY := 0; Wins[W].CX := 9;
    TEnter(W); TType(W, '1 =>');
    TEnter(W); TType(W, 'f(),');
    TEnter(W); TType(W, '_ => {}');
    S := DocText(W);
    TCheck('retrait d''un bras de match (=>)', S = 'match n {|    1 =>|        f(),|    _ => {}', S);
    CloseWinNow(W);
  End;
  W := TDoc('let v = vec![');
  If W >= 0 Then
  Begin
    Wins[W].CY := 0; Wins[W].CX := 13;
    TEnter(W); TType(W, '1,');
    TEnter(W); TType(W, ']');
    S := DocText(W);
    TCheck('retrait apres [ et ] aligne', S = 'let v = vec![|    1,|]', S);
    CloseWinNow(W);
  End;
  W := TDoc('fn f(a: &[i32]) -> i32 {|    a[0] + (a[1])|}');
  If W >= 0 Then
  Begin
    Wins[W].CY := 0; Wins[W].CX := 23;
    FindMatch(W);
    TCheck('accolade correspondante', (MatchW = W) And (MatchL2 = 2) And (MatchC2 = 0), IStr(MatchL2) + ',' + IStr(MatchC2));
    Wins[W].CY := 1; Wins[W].CX := 11;
    FindMatch(W);
    TCheck('parenthese correspondante', (MatchW = W) And (MatchL2 = 1) And (MatchC2 = 16), IStr(MatchL2) + ',' + IStr(MatchC2));
    Wins[W].SelOn := True; Wins[W].SAY := 1; Wins[W].SAX := 0; Wins[W].CY := 2; Wins[W].CX := 0;
    UndoBegin(W, False);
    CommentBlock(W, True);
    S := DocText(W);
    TCheck('commenter // (au retrait de la ligne)', S = 'fn f(a: &[i32]) -> i32 {|    // a[0] + (a[1])|}', S);
    UndoBegin(W, False);
    CommentBlock(W, False);
    S := DocText(W);
    TCheck('decommenter', S = 'fn f(a: &[i32]) -> i32 {|    a[0] + (a[1])|}', S);
    CloseWinNow(W);
  End;
  { 7. structure du fichier (Ctrl+L), aller a la definition (F12) }
  W := TDoc('use std::fmt;|mod geom;|pub mod outils {|    pub fn aide() {}|}|#[derive(Debug)]|pub struct Point {|' +
            '    x: f64,|}|enum Forme { Cercle(f64), Vide }|trait Aire {|    fn aire(&self) -> f64;|}');
  If W >= 0 Then
  Begin
    TAppend(W, 'impl Aire for Point {|    fn aire(&self) -> f64 { 0.0 }|}|impl<T: Clone> Pile<T> {|' +
            '    pub const fn new() -> Self { Pile { v: Vec::new() } }|}|const MAX: usize = 10;|static mut COMPTE: u32 = 0;');
    TAppend(W, 'type Res<T> = Result<T, String>;|macro_rules! carre { ($x:expr) => { $x * $x }; }|fn main() {|' +
            '    let p = Point { x: 1.0 };|}');
    Wins[W].FileName := 'Z:\FORMES.RS';
    SymScan(W);
    S := SymList;
    T := '2:std::fmt@1 14:geom@2 1:outils@3 8:aide@4 3:Point@7 4:Forme@10 6:Aire@11 9:Aire::aire@12 ' +
         '7:impl Aire for Point@14 9:Point::aire@15 7:impl Pile<T>@17 9:Pile::new@18 10:MAX@20 11:COMPTE@21 ' +
         '12:Res@22 13:carre@23 8:main@24';
    TCheck('structure du fichier', S = T, S);
    TCheck('niveau et colonne', (SymLevel[3] = 1) And (SymCol[3] = 12) And (SymCol[9] = 8) And (SymLevel[9] = 1) And
           (SymCol[8] = 1), IStr(SymLevel[3]) + ' ' + IStr(SymCol[3]) + ' ' + IStr(SymCol[9]));
    W2 := TDoc('mod formes;|fn main() {|    let p = Point { x: 2.0 };|    println!("{}", p.aire());|}');
    If W2 >= 0 Then
    Begin
      Wins[W2].FileName := 'Z:\ESSAI.RS';
      FindDecls('aire');
      TCheck('definitions multiples (trait et impl)', DeclN = 2, IStr(DeclN));
      FindDecls('Point');
      TCheck('definition parmi les fichiers ouverts', (DeclN = 1) And (DeclItem[0] = IStr(W) + ',7,12'),
             IStr(DeclN) + ' ' + DeclItem[0]);
      FindDecls('carre');
      TCheck('definition d''une macro', (DeclN = 1) And (DeclItem[0] = IStr(W) + ',23,14'), IStr(DeclN) + ' ' + DeclItem[0]);
      TCheck('fn main du document', HasMain('Z:\ESSAI.RS') And HasMain('Z:\FORMES.RS'), '');
      Wins[W2].Modified := False;
      CloseWinNow(W2);
    End;
    TCheck('nom du fichier d''un document sans nom', UnitFileName(W) = 'POINT.RS', UnitFileName(W));
    CloseWinNow(W);
  End;
  ImplNames('impl<T: Display> fmt::Display for Pile<T> where T: Clone', S, T);
  TCheck('impl Trait for Type (generiques, where)', (S = 'fmt::Display for Pile<T>') And (T = 'Pile'), S + ' / ' + T);
  TCheck('nom de type', (TypeName('&''a mut Vec<u8>') = 'Vec') And (TypeName('dyn fmt::Debug') = 'Debug'), '');
  { 8. projet Cargo }
  TCheck('valeurs TOML', (TomlVal(' "a\"b" ') = 'a"b') And (TomlVal('''lit''') = 'lit') And
         (TomlVal('{ version = "1" }') = '') And (TomlVal('2021') = '2021') And
         (TomlStrip('name = "a#b" # nom') = 'name = "a#b"'), '');
  TCheck('nom d''executable 8.3', (ExeName8('mon-outil') = 'MON_OUTI') And (ExeName8('a') = 'A') And
         (ExeName8('') = 'PROGRAM'), ExeName8('mon-outil'));
  D := WorkDir + 'RDCARGO\';
  TFile(D + 'Cargo.toml', '[package]|name = "mon-outil"   # commentaire|version = "0.2.1"|edition = "2018"||' +
        '[[bin]]|name = "extra"|path = "src/extra.rs"||[dependencies]|rand = "0.8"|' +
        'serde = { version = "1.0", features = ["derive"] }');
  TFile(D + 'SRC\MAIN.RS', 'mod util;|fn main() {|    util::f();|}');
  TFile(D + 'SRC\UTIL.RS', 'pub fn f() {}');
  TFile(D + 'SRC\EXTRA.RS', 'fn main() {}');
  TFile(D + 'SRC\BIN\OUTIL2.RS', 'fn main() {}');
  Ok := 0;
  If CargoLoad(D + 'Cargo.toml') Then Ok := 1;
  TCheck('Cargo.toml : [package]', (Ok = 1) And (ProjKind = PK_CARGO) And (ProjPkg = 'mon-outil') And
         (ProjVer = '0.2.1') And (ProjEd = '2018'), ProjPkg + ' ' + ProjVer + ' ' + ProjEd);
  TCheck('Cargo.toml : programmes ([[bin]], src\main.rs, src\bin)', (ProjBinN = 3) And (ProjBinName[1] = 'extra') And
         (ProjBinRoot[1] = D + 'SRC\EXTRA.RS') And (ProjBinName[2] = 'mon-outil') And (ProjBinRoot[2] = D + 'SRC\MAIN.RS') And
         (ProjBinName[3] = 'outil2') And (ProjBinRoot[3] = D + 'SRC\BIN\OUTIL2.RS'), IStr(ProjBinN) + ' ' + ProjBinName[1]);
  TCheck('Cargo.toml : programme choisi, racine', (ProjSel = 2) And (ProjRoot = D + 'SRC\MAIN.RS') And
         (ProjBin = 'mon-outil'), IStr(ProjSel));
  TCheck('Cargo.toml : sources et modules', (ProjN = 4) And ProjHas(D + 'SRC\UTIL.RS'), IStr(ProjN));
  TCheck('Cargo.toml : dependances listees', ProjDeps = 'rand, serde', ProjDeps);
  CompProj := True; CompBin := ProjBin; OptOpt := False;
  CompN := 0; CompAddFile(ProjRoot);
  S := OutPath;
  TCheck('executable dans target\debug', S = D + 'TARGET\DEBUG\MON_OUTI.EXE', S);
  ArgBegin('RUSTC');
  CompDir := DirOf(ProjName);
  BuildRustcArgs(RK_COMPILE, RelTo(S, CompDir));
  ArgAdd(QuoteArg(RelTo(CompFiles[1], CompDir)));
  T := '/NOLOGO /PRG /FULLPATHS /ERRLIMIT:100 /T:OS2 /O:' + S + ' --edition 2018 -C overflow-checks=on ' + CompFiles[1];
  TCheck('ligne de commande du projet Cargo', ArgText = Copy(T, 1, 255), ArgText);
  CompProj := False; CompN := 0;
  TErase(D + 'Cargo.toml'); TErase(D + 'SRC\MAIN.RS'); TErase(D + 'SRC\UTIL.RS'); TErase(D + 'SRC\EXTRA.RS');
  TErase(D + 'SRC\BIN\OUTIL2.RS');
  TRmDir(D + 'SRC\BIN'); TRmDir(D + 'SRC'); TRmDir(D + 'TARGET\DEBUG'); TRmDir(D + 'TARGET');
  TRmDir(Copy(D, 1, Length(D) - 1));
  ProjClear;
  { nouveau projet Cargo (comme cargo new) }
  D := WorkDir + 'RDNEW';
  Ok := 0;
  If CargoCreate(D, 'rdnew') Then Ok := 1;
  If (Ok = 1) And CargoLoad(D + '\CARGO.TOML') Then Ok := 2;
  TCheck('nouveau projet Cargo', (Ok = 2) And (ProjPkg = 'rdnew') And (ProjEd = '2021') And (ProjBinN = 1) And
         (ProjBinName[1] = 'rdnew') And HasMain(ProjRoot) And FileExists(D + '\SRC\MAIN.RS'), IStr(Ok));
  TErase(D + '\Cargo.toml'); TErase(D + '\SRC\MAIN.RS'); TRmDir(D + '\SRC'); TRmDir(D);
  ProjClear;
  { 9. projet .RSP : enregistrer, relire }
  ProjKind := PK_RSP; ProjName := WorkDir + 'RDTEST.RSP'; ProjPkg := 'formes'; ProjEd := '2018';
  ProjN := 2; ProjF[1] := WorkDir + 'MAIN.RS'; ProjF[2] := 'C:\AILLEURS\GEOM.RS';
  ProjBinN := 1; ProjBinName[1] := 'formes'; ProjBinRoot[1] := WorkDir + 'MAIN.RS'; ProjSel := 1;
  ProjOut := 'FORMES.EXE'; ProjInc := 'C:\INC'; ProjDefs := 'debug';
  Target := TG_WIN;
  Ok := 0;
  If ProjSave Then Ok := 1;
  S := '';
  If (Ok = 1) And ROpen(WorkDir + 'RDTEST.RSP') Then
  Begin
    If RLine(T) Then S := T;
    RClose;
  End;
  ProjClear; Target := TG_OS2;
  If (Ok = 1) And ProjLoad(WorkDir + 'RDTEST.RSP') Then Ok := 2;
  TCheck('projet .RSP enregistre puis relu', (Ok = 2) And (S = '; Rust Developer - projet') And (ProjKind = PK_RSP) And
         (ProjN = 2) And (ProjF[1] = WorkDir + 'MAIN.RS') And (ProjF[2] = 'C:\AILLEURS\GEOM.RS') And
         (ProjOut = 'FORMES.EXE') And (ProjInc = 'C:\INC') And (ProjDefs = 'debug') And (ProjEd = '2018') And
         (ProjPkg = 'formes') And (Target = TG_WIN) And (ProjRoot = WorkDir + 'MAIN.RS'),
         IStr(Ok) + ' ' + IStr(ProjN) + ' ' + ProjF[1] + ' ' + ProjOut + ' ' + S);
  TErase(WorkDir + 'RDTEST.RSP');
  ProjClear; Target := TG_OS2;
  { 10. modeles et aide }
  TCheck('modeles', (TplCount = 8) And TplRange(1, K, Ok) And (TplNF = 0) And (TplProj = ''), IStr(TplCount));
  TCheck('modele de projet Cargo', TplRange(8, K, Ok) And (TplNF = 4) And (TplProj = 'FORMES\CARGO.TOML') And
         (TplFiles[2] = 'FORMES\SRC\MAIN.RS') And (TplFiles[4] = 'FORMES\SRC\RAPPORT.RS'), IStr(TplNF) + ' ' + TplProj);
  Ok := 0;
  For W := 1 To TplCount Do
    If TplRange(W, K, Ln) And TplBalanced(K, Ln) Then Inc(Ok);
  TCheck('modeles : accolades, parentheses et crochets equilibres', Ok = TplCount, IStr(Ok));
  D := WorkDir + 'RDTPL\';
  MakeDirs(D);
  DlgDir := D;
  NewFromTpl(8);
  TCheck('modele Cargo ecrit et ouvert', FileExists(D + 'FORMES\CARGO.TOML') And FileExists(D + 'FORMES\SRC\GEOM.RS') And
         (ProjKind = PK_CARGO) And (ProjPkg = 'formes') And (ProjN = 3) And (ProjBinN = 1) And
         (FindDoc(D + 'FORMES\SRC\MAIN.RS') >= 0), IStr(ProjN) + ' ' + ProjPkg);
  TCloseAll;
  ProjClear;
  TErase(D + 'FORMES\CARGO.TOML'); TErase(D + 'FORMES\SRC\MAIN.RS'); TErase(D + 'FORMES\SRC\GEOM.RS');
  TErase(D + 'FORMES\SRC\RAPPORT.RS'); TRmDir(D + 'FORMES\SRC'); TRmDir(D + 'FORMES'); TRmDir(Copy(D, 1, Length(D) - 1));
  DlgDir := '';
  T := '';
  For K := 1 To HLP_LINES Do
    If (HlpText[K] <> '') And (HlpText[K][1] = '@') Then T := T + HlpText[K];
  TCheck('sections de l''aide', T = '@AIDE@LANG@STD@MACROS@CARGO@OPT', T);
  TCheck('F1 : aide de std et des macros', HelpSecOf('<Vec>', S) And (S = 'STD') And HelpSecOf('<println!>', T) And
         (T = 'MACROS') And Not HelpSecOf('<inexistant>', S), S + ' ' + T);
  { 11. tabulations, recherche }
  S := ExpandTabs('a' + Chr(9) + 'b' + Chr(9) + Chr(9) + 'c');
  TCheck('tabulations -> 4 espaces', S = 'a   b       c', S);
  FindCase := True; FindWord := True;
  TCheck('recherche mot entier', (FindIn('fn', 'fnord(); fn', 1) = 10), IStr(FindIn('fn', 'fnord(); fn', 1)));
  FindWord := False; FindCase := False;
  { 12. explorateur (demande 378) : arbre d'un dossier d'essai }
  D := WorkDir + 'RDTREE';
  MakeDirs(D + '\LIB\');
  MakeDirs(D + '\.GIT\');
  TFile(D + '\b.rs', '// essai'); TFile(D + '\A.TXT', 'essai'); TFile(D + '\LIB\x.rs', '// essai'); TFile(D + '\.GIT\HEAD', 'ref');
  TCheck('explorateur : dossier ouvert', ExpOpen(D) And (ExpDir = UpStr(D) + '\'), ExpDir);
  S := '';
  For K := 0 To TrN - 1 Do S := S + IStr(TrLevel[K]) + ':' + TrName[K] + ' ';
  TCheck('explorateur : arbre (dossiers d''abord, sans .git)', (TrN = 4) And (UpStr(TrName[1]) = 'LIB') And
         (UpStr(TrName[2]) = 'A.TXT') And (UpStr(TrName[3]) = 'B.RS') And TrDir[1] And Not TrDir[3], S);
  TCheck('explorateur : icones', (TreeIcon(1) = 15) And (TreeIcon(2) = 17) And (TreeIcon(3) = 18), '');
  TreeOpenItem(1);
  S := '';
  For K := 0 To TrN - 1 Do S := S + IStr(TrLevel[K]) + ':' + TrName[K] + ' ';
  TCheck('explorateur : deplier un dossier', (TrN = 5) And (UpStr(TrName[2]) = 'X.RS') And (TrLevel[2] = 2) And
         TrOpen[1] And (TreeIcon(1) = 16) And (TrSel = 1), S);
  TreeOpenItem(1);
  TCheck('explorateur : replier', (TrN = 4) And Not TrOpen[1], IStr(TrN));
  TCheck('explorateur : dossier non vide', DirHasFiles(D) And Not DirHasFiles(D + '\LIB\RIEN'), '');
  ExpClose;
  TCheck('explorateur : dossier ferme', (ExpDir = '') And (TrN = 0), ExpDir);
  TErase(D + '\b.rs'); TErase(D + '\A.TXT'); TErase(D + '\LIB\x.rs'); TErase(D + '\.GIT\HEAD');
  {$I-} RmDir(D + '\LIB'); RmDir(D + '\.GIT'); RmDir(D); {$I+}
  If IOResult <> 0 Then ;
  { 13. Telecharger un projet : liste dans RUSTDEV.INI, lignes de GIT.EXE }
  T := IniPath;
  IniPath := WorkDir + 'RDGTEST.INI';
  IniTest := True;
  TErase(IniPath);
  GpSeen := False; GpN := 0;
  GpFix;
  TCheck('projets : liste par defaut', (GpN = 1) And (GpName[1] = 'corail-Brown') And
         (GpUrl[1] = 'https://github.com/gladir/corail-Brown') And (GpDir[1] = 'C:\SOURCE\corail-Brown'),
         IStr(GpN) + ' ' + GpName[1] + ' ' + GpDir[1]);
  Inc(GpN);
  GpName[GpN] := 'Essai'; GpUrl[GpN] := 'http://10.0.2.2:8000/essai.git'; GpDir[GpN] := 'D:\DEPOTS\Essai';
  PRecent[1] := 'C:\SOURCE\CORAIL-BROWN\';
  GpSave;
  GpN := 0; PRecent[1] := '';
  IniRead;
  GpFix;
  TCheck('projets : ecrits puis relus (RUSTDEV.INI)', (GpN = 2) And (GpName[2] = 'Essai') And
         (GpUrl[2] = 'http://10.0.2.2:8000/essai.git') And (GpDir[2] = 'D:\DEPOTS\Essai') And
         (GpName[1] = 'corail-Brown') And (GpDir[1] = 'C:\SOURCE\corail-Brown'), IStr(GpN) + ' ' + GpName[1]);
  TCheck('dossiers recents : ecrits puis relus', PRecent[1] = 'C:\SOURCE\CORAIL-BROWN\', PRecent[1]);
  GpRemove(1);
  GpSave;
  GpN := 0;
  IniRead;
  GpFix;
  TCheck('projets : supprimer', (GpN = 1) And (GpName[1] = 'Essai'), IStr(GpN) + ' ' + GpName[1]);
  GpRemove(1);
  GpSave;
  GpN := 5;
  IniRead;
  GpFix;
  TCheck('projets : liste videe (pas de projet predefini)', GpN = 0, IStr(GpN));
  TErase(IniPath);
  IniRead;
  GpFix;
  TCheck('projets : sans RUSTDEV.INI, le projet predefini', (GpN = 1) And (GpName[1] = 'corail-Brown'), IStr(GpN));
  IniTest := False;
  IniPath := T;
  PRecent[1] := '';
  TCheck('projets : nom d''apres l''adresse', (GpRepoName('https://github.com/gladir/corail-Brown') =
         'corail-Brown') And (GpRepoName('http://h/x/depot.git/') = 'depot'), GpRepoName('http://h/x/depot.git/'));
  TCheck('projets : dossier par defaut', GpDefDir('Abc') = 'C:\SOURCE\Abc', GpDefDir('Abc'));
  TCheck('projets : noms permis', GpValidName('corail-Brown') And Not GpValidName('a/b') And
         Not GpValidName('') And Not GpValidName('x:y'), '');
  TCheck('projets : dossier de destination', (GpDest('C:\SOURCE\corail-Brown\') = 'C:\SOURCE\corail-Brown') And
         (GpDest('SOURCE\x') = '') And (GpDest('C:\') = '') And GpSame('c:\source\', 'C:\SOURCE'),
         GpDest('C:\SOURCE\corail-Brown\'));
  S := GitArgs(GP_DEFURL, 'C:\SOURCE\corail-Brown', False);
  TCheck('git clone : ligne de commande', S = '--stderr-to-stdout -c color.ui=false clone ' +
         'https://github.com/gladir/corail-Brown C:\SOURCE\corail-Brown', S);
  S := GitArgs(GP_DEFURL, 'C:\MES PROJETS\Corail', True);
  TCheck('git pull : ligne de commande', S = '--stderr-to-stdout -c color.ui=false -C "C:\MES PROJETS\Corail" pull', S);
  GpHelpText;
  S := '';
  For K := 0 To MinI(LLen, 255) - 1 Do S := S + Chr(LBuf[K]);
  TCheck('projets : rubrique d''aide', (LLen > 300) And (Pos('corail-Brown', S) > 0) And (Pos('Fichier, T', S) = 1),
         Copy(S, 1, 60));
  { 14. sources UTF-8 dans l'editeur (comme C++ Developer, demande 381) }
  S := 'd'#$C3#$A9'p';
  TCheck('UTF-8 : detection', U8Valid(LongInt(@S[1]), Length(S), Fd) And Fd, '');
  S := 'd'#130'p'#138;
  TCheck('UTF-8 : page 850 refusee', Not U8Valid(LongInt(@S[1]), Length(S), Fd), '');
  S := 'x := 1;';
  TCheck('UTF-8 : ASCII seul (pas de suite)', U8Valid(LongInt(@S[1]), Length(S), Fd) And Not Fd, '');
  S := #$C0#$80'.'#$ED#$A0#$80'.'#$F4#$90#$80#$80;
  TCheck('UTF-8 : forme trop longue, substitut, au-dela de 10FFFFh',
         (U8Seq(LongInt(@S[1]), 2, K) = 0) And (U8Seq(LongInt(@S[4]), 3, K) = 0) And
         (U8Seq(LongInt(@S[8]), 4, K) = 0) And (U8Seq(LongInt(@S[1]) + 2, 1, K) = 0), '');
  Ok := 0;
  For K := 128 To 255 Do
    If Utf8To850(Cp850ToU8(Chr(K))) <> Chr(K) Then Inc(Ok);
  TCheck('page 850 -> UTF-8 -> page 850 (128 caracteres)', Ok = 0, IStr(Ok));
  S := '// '#$E2#$95#$94#$E2#$95#$90#$E2#$95#$97' 5 '#$E2#$82#$AC' '#$E2#$86#$92#9'x';
  K := RawUnits(LongInt(@S[1]), Length(S), True, T, Ok);
  TCheck('UTF-8 -> page 850 : cadre, euro, fleche, tabulation', (T = '// '#201#205#187' 5 E ?    x') And (Ok = 2) And
         (K = 14), T + ' ' + IStr(Ok) + ' ' + IStr(K));
  D := WorkDir + 'U8TEST.RS';
  S := '// d'#$C3#$A9'pendance '#$C3#$A8' '#$C3#$A0' '#$C3#$A7' '#$C3#$B4#10 +
       '// '#$E2#$95#$94#$E2#$95#$90#$E2#$95#$97' cadre'#10 +
       'int prix = 5; // 5 '#$E2#$82#$AC' '#$E2#$86#$92' total'#10 +
       #9'int x;  '#10 + '}'#10;
  TWriteRaw(D, S);
  W := TLoad(D);
  If W >= 0 Then
  Begin
    TCheck('ouverture : UTF-8 detecte', (Wins[W].Enc = EN_UTF8) And (Wins[W].NLines = 5) And (Wins[W].LosTot = 2) And
           (Wins[W].Eol = OE_LF) And Not Wins[W].NoFinalEol, EncName(Wins[W].Enc) + ' ' + IStr(Wins[W].NLines));
    TCheck('ouverture : accents en page 850', GetLine(W, 0) = '// d'#130'pendance '#138' '#133' '#135' '#147, GetLine(W, 0));
    TCheck('ouverture : cadre et caracteres hors 850', (GetLine(W, 1) = '// '#201#205#187' cadre') And
           (GetLine(W, 2) = 'int prix = 5; // 5 E ? total') And (GetLine(W, 3) = '    int x;  '), GetLine(W, 2));
    T := WorkDir + 'U8TEST2.RS';
    TCheck('enregistrer sans modification : fichier identique', SaveFile(W, T) And (TReadRaw(T) = S) And
           (SaveLost = 0), IStr(SaveLost));
    { une autre ligne modifiee : euro et fleche survivent }
    SetLine(W, 4, '} // fin');
    S := Copy(S, 1, Length(S) - 2) + '} // fin'#10;
    TCheck('autre ligne modifiee : euro et fleche gardes', SaveFile(W, T) And (TReadRaw(T) = S) And (SaveLost = 0), '');
    { la ligne de l'euro modifiee ailleurs (debut) : gardes aussi }
    SetLine(W, 2, 'long prix = 5; // 5 E ? total');
    K := Pos('int prix = 5;', S);
    S := Copy(S, 1, K - 1) + 'long prix = 5;' + Copy(S, K + 13, 255);
    TCheck('meme ligne modifiee ailleurs : euro et fleche gardes', SaveFile(W, T) And (TReadRaw(T) = S) And
           (SaveLost = 0), TReadRaw(T));
    { ligne a tabulation modifiee : la tabulation et les espaces de fin restent }
    SetLine(W, 3, '    int y;  ');
    K := Pos(#9'int x;', S);
    S := Copy(S, 1, K) + 'int y;' + Copy(S, K + 1 + 6, 255);
    TCheck('tabulation gardee dans une ligne modifiee', SaveFile(W, T) And (TReadRaw(T) = S), TReadRaw(T));
    { ligne effacee puis remise (Annuler) : reprise du fichier d'origine }
    D := GetLine(W, 2);
    DocDel(W, 2);
    If DocIns(W, 2, D) Then ;
    TCheck('ligne effacee puis remise : euro et fleche gardes', SaveFile(W, T) And (TReadRaw(T) = S) And
           (SaveLost = 0), IStr(SaveLost));
    { ligne effacee : perte annoncee (2 caracteres) }
    DocDel(W, 2);
    TCheck('ligne effacee : perte annoncee', SaveFile(W, T) And (SaveLost = 2) And (Pos('total', TReadRaw(T)) = 0),
           IStr(SaveLost));
    CloseWinNow(W);
  End;
  { forcer la page 850 : octets montres et reecrits tels quels }
  D := WorkDir + 'U8TEST.RS';
  S := TReadRaw(D);
  W := NewFilledDoc(512);
  If W >= 0 Then
  Begin
    ForceEnc := EN_850;
    Fd := LoadFile(W, D);
    ForceEnc := -1;
    T := WorkDir + 'U8TEST2.RS';
    TCheck('Rouvrir en page 850 : octets tels quels', Fd And (Wins[W].Enc = EN_850) And
           (GetLine(W, 0) = '// d'#$C3#$A9'pendance '#$C3#$A8' '#$C3#$A0' '#$C3#$A7' '#$C3#$B4) And SaveFile(W, T) And
           (TReadRaw(T) = S), GetLine(W, 0));
    CloseWinNow(W);
  End;
  { UTF-8 -> page 850 : pertes annoncees }
  W := TLoad(D);
  If W >= 0 Then
  Begin
    Wins[W].Enc := EN_850;
    TCheck('UTF-8 -> page 850 : accents convertis, pertes annoncees', SaveFile(W, T) And (SaveLost = 2) And
           (Copy(TReadRaw(T), 1, 17) = '// d'#130'pendance '#138' '#133), Copy(TReadRaw(T), 1, 17));
    CloseWinNow(W);
  End;
  { fichier en page 850 (CR LF, ^Z, sans fin de ligne finale) }
  S := 'd'#130'p'#13#10'x'#26'y';
  TWriteRaw(D, S);
  W := TLoad(D);
  If W >= 0 Then
  Begin
    TCheck('page 850 : pas pris pour de l''UTF-8', (Wins[W].Enc = EN_850) And (GetLine(W, 0) = 'd'#130'p') And
           (GetLine(W, 1) = 'xy') And Wins[W].NoFinalEol And (Wins[W].Eol = OE_CRLF), GetLine(W, 0));
    TCheck('page 850 : enregistre a l''identique', SaveFile(W, T) And (TReadRaw(T) = S), TReadRaw(T));
    { page 850 -> UTF-8 (le ^Z, qui ne s'affiche pas, est annonce perdu) }
    Wins[W].Enc := EN_UTF8;
    TCheck('page 850 -> UTF-8', SaveFile(W, T) And (TReadRaw(T) = 'd'#$C3#$A9'p'#13#10'xy') And (SaveLost = 1), TReadRaw(T));
    CloseWinNow(W);
  End;
  { marque d'ordre des octets (BOM) gardee }
  S := #$EF#$BB#$BF'a'#$C3#$A9#13#10;
  TWriteRaw(D, S);
  W := TLoad(D);
  If W >= 0 Then
  Begin
    TCheck('UTF-8 avec BOM', (Wins[W].Enc = EN_BOM) And (GetLine(W, 0) = 'a'#130) And SaveFile(W, T) And
           (TReadRaw(T) = S), GetLine(W, 0));
    CloseWinNow(W);
  End;
  { emoji (4 octets) en CR LF : montre par ?, garde a l'enregistrement }
  S := '// '#$F0#$9F#$98#$80' '#$C3#$A9't'#$C3#$A9#13#10'// x'#13#10;
  TWriteRaw(D, S);
  W := TLoad(D);
  If W >= 0 Then
  Begin
    TCheck('emoji et CR LF', (Wins[W].Enc = EN_UTF8) And (GetLine(W, 0) = '// ? '#130't'#130) And (Wins[W].Eol = OE_CRLF) And
           SaveFile(W, T) And (TReadRaw(T) = S), GetLine(W, 0));
    SetLine(W, 1, '// y');
    TCheck('emoji : autre ligne modifiee (CR LF garde)', SaveFile(W, T) And
           (TReadRaw(T) = Copy(S, 1, Length(S) - 6) + '// y'#13#10) And (SaveLost = 0), TReadRaw(T));
    CloseWinNow(W);
  End;
  { document vide : fichier vide }
  TWriteRaw(D, '');
  W := TLoad(D);
  If W >= 0 Then
  Begin
    TCheck('fichier vide', (Wins[W].NLines = 1) And SaveFile(W, T) And (FileSizeOf(T) = 0), IStr(FileSizeOf(T)));
    CloseWinNow(W);
  End;
  TErase(D); TErase(T);
  { les exemples de C:\RUST (la plupart en UTF-8) : ouverts puis
    enregistres a l'identique ; BONJOUR.RS montre "compile" accentue }
  If SmpDir <> '' Then
  Begin
    TRoundTrip(SmpDir, '*.RS', WorkDir + 'U8RT.RS', K, Ok, W2);
    TCheck('exemples de ' + SmpDir + ' : ' + IStr(K) + ' fichiers, ' + IStr(Ok) + ' en UTF-8, enregistr'#130's '#133' l''identique',
           (K > 0) And (Ok > 0) And (W2 = K), IStr(W2));
    W := TLoad(SmpDir + 'BONJOUR.RS');
    If W >= 0 Then
    Begin
      K := 0;
      While (K < Wins[W].NLines) And (Pos('compil'#130, GetLine(W, K)) = 0) Do Inc(K);
      TCheck('BONJOUR.RS : "compil'#130'" en page 850', (Wins[W].Enc = EN_UTF8) And (K < Wins[W].NLines), EncName(Wins[W].Enc));
      CloseWinNow(W);
    End;
  End
  Else Log('(exemples de C:\RUST absents : essai de l''aller-retour saute)');
  { gwbasic.rs (corail-Brown) s'il est la : ouvrir puis enregistrer sans
    modification redonne le meme fichier }
  D := '';
  If FileExists('C:\U8\GWBASIC.RS') Then D := 'C:\U8\GWBASIC.RS'
  Else If FileExists('C:\SOURCE\corail-Brown\gwbasic.rs') Then D := 'C:\SOURCE\corail-Brown\gwbasic.rs';
  If D <> '' Then
  Begin
    W := TLoad(D);
    If W >= 0 Then
    Begin
      T := WorkDir + 'U8GW.RS';
      TCheck('gwbasic.rs : ' + EncName(Wins[W].Enc) + ', ' + IStr(Wins[W].NLines) + ' lignes', Wins[W].NLines > 1000, '');
      TCheck('gwbasic.rs : enregistr'#130' '#133' l''identique (' + IStr(Wins[W].LosTot) + ' caract'#138'res hors 850)',
             SaveFile(W, T) And TSameFile(D, T) And (SaveLost = 0), IStr(SaveLost));
      CloseWinNow(W);
      TErase(T);
    End;
  End
  Else Log('(gwbasic.rs absent : essai de l''aller-retour saute)');
  Log('');
  Log('RUSTDEV /TEST : ' + IStr(TNb) + ' essais, ' + IStr(TNb - TBad) + ' reussis, ' + IStr(TBad) + ' echec(s)');
  If TBad = 0 Then Log('RUSTDEV /TEST : TOUT VA BIEN') Else Log('RUSTDEV /TEST : ECHECS');
End;

{ ==================================================================== }
{ Programme principal                                                   }
{ ==================================================================== }

Var
  Fl, Sw, Sh, K, X, Y, Wd, Ht : LongInt;
  S : String;
  HasFile : Boolean;

BEGIN
  FileMode := 0;
  ForceEnc := -1;
  InsMode := True;
  Target := TG_OS2;
  MsgWin := -1; MsgSel := -1; MsgCount := 0;
  TreeWin := -1; ExpDir := ''; TrN := 0; TrSel := 0; OpenN := 0;
  For K := 1 To MAXPREC Do PRecent[K] := '';
  GpN := 0; GpSeen := False; IniTest := False; IniDir0 := '';
  GpFr := 0; GpCl := 0; GpLb := 0; GpSel := 0; GeFr := 0; GeCl := 0; GitBusy := False;
  NZ := 0;
  Drag := DG_NONE; DragWin := -1;
  PendCmd := 0; CloseCmd := CM_CLOSE; PendRun := False; CompBusy := False; RunKind := RK_NONE; RunSes := -1;
  ShowTool := True; ShowStatus := True; ShowLines := True;
  OptPause := True; OptErrLim := 100;
  OptInc := ''; OptOut := ''; OptExtra := ''; RunParams := ''; RustcFixed := ''; OptDefs := '';
  OptNoWarn := False; OptNoChecks := False; OptStack := 0;
  OptEd := '2021'; OptOverflow := True; OptOpt := False;
  For K := 1 To MAXREC Do Recent[K] := '';
  ProjClear;
  LastDiag := -1; BatchN := 0; BatchI := 0; CompBin := '';
  ListW := 444; ListH := 210; HelpJump := ''; CollectQuiet := False;
  LastDone := False; LastOk := False; LastSig := ''; LastExe := ''; LastCmd := '';
  WinPosX := -1; WinPosY := -1; WinPosW := -1; WinPosH := -1;
  TbHot := -1; TbSaved := ''; FirstOpen := True;
  Frame := 0; Client := 0; MenuHw := 0;
  DiagDir := '';
  ExeDir := UpStr(DirOf(FullPath(ParamStr(0))));
  { lance par son nom seul (RUSTDEV), ParamStr(0) n'a pas de chemin : le
    programme est alors dans C:\ (ou un repertoire du PATH) }
  If Not FileExists(ExeDir + 'RUSTDEV.EXE') And FileExists('C:\RUSTDEV.EXE') Then ExeDir := 'C:\';
  TestMode := (ParamCount >= 1) And (UpStr(ParamStr(1)) = '/TEST');
  { repertoire des exemples : \RUST du lecteur de RUSTDEV.EXE, sinon
    C:\RUST, sinon D:\RUST ; lance sans fichier, l'EDI s'y place }
  SmpDir := '';
  If (Length(ExeDir) >= 2) And (ExeDir[2] = ':') And IsDir(Copy(ExeDir, 1, 2) + '\RUST') Then
    SmpDir := Copy(ExeDir, 1, 2) + '\RUST\'
  Else If IsDir('C:\RUST') Then SmpDir := 'C:\RUST\'
  Else If IsDir('D:\RUST') Then SmpDir := 'D:\RUST\';
  HasFile := False;
  For K := 1 To ParamCount Do
  Begin
    S := ParamStr(K);
    If (S <> '') And (S[1] <> '/') Then HasFile := True;
  End;
  If Not HasFile And Not TestMode And (SmpDir <> '') Then
  Begin
    ChDir(Copy(SmpDir, 1, Length(SmpDir) - 1));
    If IOResult <> 0 Then ;
    DlgDir := SmpDir;
  End;
  GetDir(0, WorkDir);
  If (WorkDir <> '') And (WorkDir[Length(WorkDir)] <> '\') Then WorkDir := WorkDir + '\';
  WorkDir := UpStr(WorkDir);
  StartDir := WorkDir;
  { CD-ROM (lecture seule) : le disque virtuel D: pour les fichiers de travail }
  If Not DirWritable(WorkDir) Then
    If DirWritable('D:\') Then WorkDir := 'D:\'
    Else If DirWritable('C:\') Then WorkDir := 'C:\';
  IniDir0 := WorkDir;
  If TestMode Then
  Begin
    RunTests;
    If TBad = 0 Then Halt(0) Else Halt(1);
  End;
  S := DlgDir;
  IniLoad;
  GpFix;
  { les exemples l'emportent sur le dossier memorise au lancement sans fichier }
  If S <> '' Then DlgDir := S;
  If DlgDir <> '' Then FirstOpen := False;
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 64);
  Dummy := WinRegisterClass(Hab, Z('RUSTDEV'), LongInt(@MainProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('RDOPTS'), LongInt(@OptProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('RDINPUT'), LongInt(@InputProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('RDOPEN'), LongInt(@OpenProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('RDLIST'), LongInt(@ListProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('RDINFO'), LongInt(@InfoProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('RDCOMP'), LongInt(@CompProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('RDABOUT'), LongInt(@AboutProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('RDFIND'), LongInt(@FindProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('RDGIT'), LongInt(@GpProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('RDGITED'), LongInt(@GeProc), 0, 0);
  { memoire partagee de la progression de RUSTC (/PRG) }
  PrgMem := 0;
  If DosAllocSharedMem(LongInt(@PrgMem), Z('\SHAREMEM\ZRUSTC.PRG'), 4096, $13) <> 0 Then
    If DosGetNamedSharedMem(LongInt(@PrgMem), Z('\SHAREMEM\ZRUSTC.PRG'), 3) <> 0 Then PrgMem := 0;
  CompFr := 0; CompCl := 0; InfoFr := 0; AboutFr := 0; OptFr := 0; FindFr := 0; DlgFr := 0;
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_SIZEBORDER Or FCF_MINBUTTON Or FCF_MAXBUTTON Or FCF_TASKLIST;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('RUSTDEV'), Z2(PRODUCT), 0, 0, 0, LongInt(@Client));
  BuildMenu;
  MenuStates;
  { position : celle de RUSTDEV.INI (ramenee dans l'ecran), sinon tout
    l'ecran jusqu'a 800 x 600 }
  Sw := WinQuerySysValue(HWND_DESKTOP, 20); Sh := WinQuerySysValue(HWND_DESKTOP, 21);
  If (WinPosW >= 400) And (WinPosH >= 300) Then
  Begin
    Wd := MinI(WinPosW, Sw); Ht := MinI(WinPosH, Sh);
    X := MaxI(0, MinI(WinPosX, Sw - Wd)); Y := MaxI(0, MinI(WinPosY, Sh - Ht));
  End
  Else If Sw <= 800 Then
  Begin
    X := 0; Y := 0; Wd := Sw; Ht := Sh;
  End
  Else
  Begin
    Wd := 800; Ht := MinI(600, Sh);
    X := (Sw - Wd) Div 2; Y := (Sh - Ht) Div 2;
  End;
  WinPosX := X; WinPosY := Y; WinPosW := Wd; WinPosH := Ht;
  Dummy := WinSetWindowPos(Frame, HWND_TOP, X, Y, Wd, Ht, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  Dummy := WinQueryWindowRect(Client, LongInt(@Qmsg));
  CW := Qmsg[2]; CH := Qmsg[3];
  { fichiers et projets de la ligne de commande ("RUSTDEV ." : le dossier
    courant et son Cargo.toml s'il en a un), sinon un document vide }
  For K := 1 To ParamCount Do
  Begin
    S := ParamStr(K);
    If (S <> '') And (S[1] <> '/') Then OpenAny(S);
  End;
  If NZ = 0 Then If NewDoc >= 0 Then ;
  If FindRustc = '' Then
  Begin
    NoCompiler;
    StatusMsg := Acc('Attention : RUSTC.EXE introuvable (ni dans C:\, ni ^a c^ot^e de RUSTDEV.EXE, ni dans le PATH)');
  End;
  MenuStates;
  UpdateWinMenu;
  Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  Dummy := WinDestroyWindow(Frame);
END.
