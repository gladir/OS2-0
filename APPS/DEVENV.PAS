{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: DEVENV - Vitrine Studio, environnement de developpement integre a la facon de Visual Studio 2022 (solutions .sln, Zero C#, CPPC, Git).
}

{ Compilation : OS2PC APPS\DEVENV.PAS   (produit DEVENV.EXE)

  Vitrine Studio est l'environnement de developpement d'OS2-Zero organise
  comme Visual Studio 2022, avec l'apparence d'OS/2 Warp (menus a
  mnemoniques, panneaux gris, boites de dialogue d'OS/2). Il ouvre de
  vraies solutions de Visual Studio et les fait generer par les outils
  d'OS2-Zero : le compilateur Zero C# (C:\CSC.EXE, CSC.PAS a la racine du
  depot) au lieu du C# de Microsoft, CPPC (C:\CPPC.EXE) pour les projets
  C++, et la commande GIT (C:\GIT.EXE) pour le controle de code source.
  Il reprend la charpente de Zero C# Developer (APPS/CSDEV.PAS) : editeur
  dessine dans la fenetre principale, lancement asynchrone des outils,
  execution dans une session OS/2 en fenetre. Un seul fichier, sans unite.

  Fenetre principale (tout est dessine par le programme dans sa zone
  client, comme dans CSDEV : une seule fenetre PM, pas de fenetres
  imbriquees) :
  - barre d'outils : nouveau projet, ouvrir, enregistrer, annuler,
    configuration (Debug, Release) et plateforme (celles de la solution
    et OS/2, Windows, DOS) dans des listes deroulantes dessinees, bouton
    Demarrer avec le nom du projet de demarrage, Generer, Annuler la
    generation, Rechercher ;
  - zone des documents : onglets (un par fichier ouvert, "*" s'il est
    modifie), editeur avec numeros de ligne et coloration ; sans document,
    une page d'accueil rappelle les commandes ;
  - panneau de droite a onglets : Explorateur de solutions, Modifications
    Git, Proprietes (F4) ; sa largeur se regle a la souris (separateur) ;
  - panneau du bas a onglets : Liste d'erreurs (Erreurs, Avertissements,
    Messages ; colonnes Code, Description, Projet, Fichier, Ligne) et
    Sortie ("Afficher la sortie a partir de : Generer, Git, Rechercher") ;
    sa hauteur se regle aussi a la souris ;
  - barre d'etat : message, progression de la generation, ligne et
    colonne, branche Git courante.
  La fenetre de demarrage (ouvrir une solution ou un dossier, cloner un
  depot, creer un projet, solutions recentes) s'ouvre quand le programme
  est lance sans fichier.

  Telecharger un projet (demande 319) : cinquieme bouton de la colonne
  Commencer de la fenetre de demarrage, et Fichier, Telecharger un
  projet... (pas dans le menu Git : il ne tiendrait plus en 640 x 480).
  La boite presente une liste de depots Git (nom, destination,
  deja telecharge ou non ; adresse, branche, taille estimee et espace
  libre du projet choisi en dessous) avec les boutons Telecharger,
  Ajouter..., Modifier..., Supprimer, Predefinis, Aide (F1) et Fermer.
  Deux projets predefinis, depots publics de l'auteur : boso
  (https://github.com/gladir/boso, branche master -> \SOURCE\boso) et
  CRM-DarkSlateBlue (https://github.com/gladir/CRM-DarkSlateBlue, branche
  main -> \SOURCE\CRM-DarkSlateBlue). Ajouter et Modifier : nom, adresse
  du depot (https://, http://, git://, file://, chemin local), branche
  facultative, dossier de destination, verifies avant d'etre gardes ;
  Supprimer retire le projet de la liste (confirmation) sans effacer ses
  fichiers ; Predefinis remet ceux qui manquent. La liste est dans
  DEVENV.INI (DlInit, Dl1=...). Telecharger reprend "Cloner un depot" :
  git clone [-b branche] par la file des travaux asynchrones (le bureau
  ne gele pas), Ko ecrits et part de la taille estimee dans la barre
  d'etat, Echap annule ; un projet deja telecharge se met a jour par git
  pull si on le veut ; a la fin, le dossier peut s'ouvrir dans Vitrine
  Studio. Un dossier sans unite va sur l'unite systeme : C: sur un disque
  dur, D: sur le CD en direct (premiere partition d'un disque dur, sinon
  le disque virtuel HPFS de 4 Mo : l'espace manque, un message le dit
  avant de commencer). Un echec est explique d'apres la sortie de git et
  l'espace libre : pas de reseau, depot ou branche introuvable, espace
  insuffisant.

  Coloration des pages Web (demande 322) : HTML (.htm, .html), ASP.NET
  Web Forms (.aspx, .ascx, .master, .asmx, .ashx, .asax), ASP classique
  (.asp, VBScript), Razor (.cshtml, .razor), CSS, JavaScript et VBScript
  (voir LexHtml) : balises, attributs, valeurs, entites, commentaires ;
  <script> en JavaScript, <style> et style= en CSS, on...= en
  JavaScript ; <% %> et directives <%@ %> (noir sur jaune) avec le code
  en C# ; constructions sur plusieurs lignes suivies par l'etat d'un
  octet de chaque ligne. Le langage du document est dans la barre
  d'etat.

  Coloration PHP (demande 324) : .php, .phtml, .php3/4/5, et un .inc qui
  commence par <?php ; HTML hors de <?php ... ?> et <?= ... ?>, code PHP
  dedans (mots-clefs sans casse, $variables, chaines '...' et "..." avec
  $var, expressions entre accolades, heredoc, nowdoc, commentaires //, # et /* */).

  Dossier sans solution (demande 323) : Generer ou Demarrer propose de
  creer NOM.sln et un projet (C# SDK ou C++) d'apres les sources du
  dossier, puis ouvre la solution et continue (voir FolderSlnOffer).

  Solutions (.sln, format 12.00 de Visual Studio 2010 a 2022) : lignes
  Project("(type)") = "Nom", "chemin", "(GUID)" ... EndProject, sections
  SolutionItems et ProjectDependencies, sections globales
  SolutionConfigurationPlatforms, ProjectConfigurationPlatforms,
  NestedProjects (dossiers de solution imbriques), SolutionProperties,
  ExtensibilityGlobals ; CR LF ou LF, marque UTF-8, "\" ou "/", projets
  dans des sous-repertoires. Le nouveau format XML .slnx est lu aussi.
  Types reconnus : C# style SDK 9A19103F-..., C# .NET Framework
  FAE04EC0-..., C++ 8BC9CEB8-..., dossier de solution 2150E333-... ;
  les autres projets sont affiches "non pris en charge".
  Projets : .csproj style SDK (inclusions implicites **\*.cs hors bin\ et
  obj\, Compile Include/Remove, Link, OutputType, TargetFramework,
  AssemblyName, RootNamespace, DefineConstants, StartupObject,
  ProjectReference, PackageReference, EnableDefaultItems), .csproj ancien
  style (Compile explicites, Reference), .vcxproj (ClCompile, ClInclude,
  ConfigurationType, PreprocessorDefinitions, AdditionalIncludeDirectories)
  et son .vcxproj.filters (dossiers virtuels). Sans OutputType, un
  projet de SDK Microsoft.NET.Sdk.Web, .Worker ou .BlazorWebAssembly est
  un executable, comme avec dotnet build (demande 332 : CRM-DarkSlateBlue,
  ASP.NET Core, se genere et demarre ; voir l'en-tete de CSC.PAS, 10).
  Serveur Kestrel (phase 1) : Demarrer (F5, Ctrl+F5) sur un projet du SDK
  Microsoft.NET.Sdk.Web genere pour OS/2 lance le programme dans le
  repertoire du projet (racine du contenu, comme dotnet run) ; son
  serveur Kestrel ecoute, et le Navigateur Web s'ouvre 4 secondes plus
  tard sur l'applicationUrl du profil de Properties\launchSettings.json
  qui a "launchBrowser": true (voir "Kestrel" plus bas et l'en-tete de
  CSC.PAS, 12).
  Enregistrement sans perte : chaque fichier est garde octet pour octet
  dans un magasin de lignes (voir "Magasin des fichiers texte") ; l'EDI ne
  reecrit que les lignes qu'il change (ajout ou exclusion d'un fichier,
  propriete, reference, projet ajoute ou retire...) et garde le reste
  (sections inconnues, lignes longues, marque UTF-8, fins de ligne).
  Noms 8.3 : sur le CD (ISO 9660 niveau 1) BONJOUR.csproj devient
  BONJOUR.CSP ; un fichier introuvable sous son nom long est cherche sous
  son nom 8.3.

  Generation (menu Generer, Ctrl+Maj+B) : les projets sont generes dans
  l'ordre de leurs dependances, un a la fois, par des processus lances en
  asynchrone (DosExecPgm EXEC_ASYNCRESULT, sortie standard et d'erreur
  dans un fichier, fin lue par DosWaitChild a la minuterie : le bureau ne
  gele jamais). Projet C# : C:\CSC.EXE /nologo /prg /fullpaths
  /errorlimit:100 /platform:os2|win32|dos /out:<projet>\bin\<config>\
  <AssemblyName>.exe /debug+ ou /optimize+ /define:DEBUG;TRACE;...
  [/main:...] puis tous les fichiers Compile du projet et des projets C#
  qu'il reference. Zero C# ne produit que des executables : une
  bibliotheque de classes est verifiee seule (/syntaxonly avec un Main de
  verification) et compilee avec chaque projet qui la reference. Projet
  C++ : C:\CPPC.EXE /NOLOGO /PRG /FULLPATHS /ERRLIMIT:100 /T:OS2|WIN|DOS
  /O:<solution>\<config>\<nom>.exe /D:... /I:... fichiers .cpp. Les
  diagnostics vont dans la Liste d'erreurs (double-clic : la ligne et la
  colonne) et dans la Sortie. L'outil est lance dans le repertoire du
  projet et les chemins sont ecrits relatifs a ce repertoire quand c'est
  plus court : le noyau limite une ligne de commande a 255 caracteres.
  Au-dela de 240, les arguments de Zero C# passent par un fichier de
  reponse (CSC @obj\<config>\<PROJET>.RSP, un argument par ligne) ;
  CPPC n'en lit pas : la generation s'arrete avec un message. Un projet a
  jour n'est pas recompile
  (dates des sources et signature de la configuration). Echap ou Generer,
  Annuler la generation tue le processus en cours. Demarrer sans
  debogage (Ctrl+F5) et Demarrer (F5, sans debogueur : Vitrine Studio n'a
  pas de debogueur) generent au besoin puis lancent le projet de
  demarrage dans une session OS/2 en fenetre, avec une pause a la fin
  (CMD.EXE et un petit fichier de commandes) ; la plateforme DOS
  s'execute dans la machine virtuelle DOS du noyau.

  Git : C:\GIT.EXE (Zero Git) lance de la meme facon, sans couleurs
  (-c color.ui=false), sa sortie dans la Sortie (source Git) : cloner,
  creer un depot (avec un .gitignore pour bin/ et obj/), etat (git status
  --porcelain -b : lettres M, A, D, ? dans l'Explorateur et la fenetre
  Modifications Git), indexer et retirer de l'index, valider (message
  dans un fichier, git commit -F), valider tout, recuperer, tirer,
  envoyer, branches (liste, nouvelle, basculer, fusionner, supprimer),
  historique (git log) et comparaison avec la version non modifiee (git
  diff, en couleurs dans un onglet en lecture seule). La branche courante
  est dans la barre d'etat. Sans GIT.EXE ou hors d'un depot : un message
  clair.

  Nouveau projet : Application console (Zero C#), Bibliotheque de classes
  (Zero C#), Application console C++ (CPPC), Solution vide ; les fichiers
  crees (.sln, .csproj style SDK, .vcxproj et .filters, Program.cs...)
  sont ceux de Visual Studio 2022 et s'ouvrent dans Visual Studio.

  Parametres : DEVENV [fichier.sln | .slnx | .csproj | .vcxproj | fichier |
  repertoire] ; DEVENV /? ; DEVENV /TEST : essais internes sans fenetre
  (lecture des solutions et des projets, enregistrement sans perte,
  modifications, modeles, lignes de commande de CSC, CPPC et GIT,
  diagnostics, git status, coloration), resultats sur la sortie standard
  et sur COM1. Reglages : DEVENV.INI a cote de l'executable (ou dans le
  repertoire de travail). Lance sans fichier, Vitrine Studio se place
  dans C:\VITRINE (exemples). }

Program DEVENV;

{$R-,S-,I-}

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
  ES_AUTOSCROLL = 4; ES_MARGIN = 8;
  EM_SETTEXTLIMIT = $0143; EM_SETSEL = $0142;
  BM_QUERYCHECK = $0124; BM_SETCHECK = $0125;
  LM_DELETEALL = $016E; LM_INSERTITEM = $0161; LM_QUERYSELECTION = $0165; LM_SELECTITEM = $0164;
  LN_SELECT = 1; LN_ENTER = 5;
  MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10;
  MIA_CHECKED = $2000; MIA_DISABLED = $4000;
  MM_INSERTITEM = $0180; MM_DELETEITEM = $0181; MM_QUERYITEM = $0182; MM_SETITEMATTR = $0192;
  MB_OK = 0; MB_YESNO = 4; MB_YESNOCANCEL = 5; MB_INFORMATION = $30; MB_WARNING = $20; MB_ERROR = $40;
  MB_QUERY = $10; MB_MOVEABLE = $4000; MBID_YES = 6; MBID_NO = 7; MBID_CANCEL = 2;
  KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_SHIFT = 8; KC_CTRL = $10; KC_ALT = $20; KC_KEYUP = $40;
  VK_BACKSPACE = $05; VK_TAB = $06; VK_BACKTAB = $07; VK_NEWLINE = $08; VK_ESC = $0F; VK_SPACE = $10;
  VK_PAGEUP = $11; VK_PAGEDOWN = $12; VK_END = $13; VK_HOME = $14; VK_LEFT = $15; VK_UP = $16;
  VK_RIGHT = $17; VK_DOWN = $18; VK_INSERT = $1A; VK_DELETE = $1B; VK_ENTER = $1E;
  VK_F1 = $20; VK_F2 = $21; VK_F3 = $22; VK_F4 = $23; VK_F5 = $24; VK_F6 = $25; VK_F7 = $26;
  VK_F8 = $27; VK_F9 = $28; VK_F10 = $29; VK_F11 = $2A; VK_F12 = $2B;
  SPTR_ARROW = 1; SPTR_TEXT = 2; SPTR_WAIT = 3; SPTR_SIZEWE = 6; SPTR_SIZENS = 7;
  SYSCLR_INACTIVETITLE = -22; SYSCLR_ACTIVETITLE = -23;
  SYSCLR_ACTIVETITLETEXT = -28; SYSCLR_INACTIVETITLETEXT = -29;
  WM_REACTIVATE = $1015;               { message propre : cadre actif et repeint }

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
Function DosQueryFSInfo(Disk, Level, PBuf, Cb : LongInt) : LongInt; External 'DOSCALLS';
Function KDisk(Op, P1, P2 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnDiskCtl';

Type
  PStr = ^String;
  PLong = ^LongInt;
  PByte = ^Byte;

Var
  Dummy : LongInt;
  NameZ, NameZ2, TxtBuf, FailBuf : Array[0..1023] Of Byte;
  TestMode : Boolean;

{ ==================================================================== }
{ Acces a la memoire                                                    }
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

Function Lo16(V : LongInt) : LongInt;
Begin
  Lo16 := V And $FFFF;
End;

Function Hi16(V : LongInt) : LongInt;
Begin
  Hi16 := (V Shr 16) And $FFFF;
End;

{ valeur signee de 16 bits }
Function S16(V : LongInt) : LongInt;
Begin
  V := V And $FFFF;
  If V >= $8000 Then V := V - $10000;
  S16 := V;
End;

Procedure MemMove(Src, Dst, N : LongInt);
Var Ps, Pd : PByte;
Begin
  If N <= 0 Then Exit;
  Ps := Pointer(Src); Pd := Pointer(Dst);
  Move(Ps^, Pd^, N);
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

{ ==================================================================== }
{ Constantes, types et variables du modele (solution, projets, Git)    }
{ ==================================================================== }

Const
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_BLUE = 1; CLR_RED = 2; CLR_PINK = 3; CLR_GREEN = 4;
  CLR_CYAN = 5; CLR_YELLOW = 6; CLR_DARKGRAY = 8; CLR_DARKBLUE = 9; CLR_DARKRED = 10;
  CLR_DARKPINK = 11; CLR_DARKGREEN = 12; CLR_DARKCYAN = 13; CLR_BROWN = 14; CLR_PALEGRAY = 15;

  PRODUCT = 'Vitrine Studio';
  VERSION = '1.0';

  { --- magasin des fichiers texte (.sln, .csproj, .vcxproj, .filters) --- }
  POOLSZ = 4194304;                    { octets des lignes }
  MAXTL = 60000;                       { lignes (toutes les fichiers) }
  MAXLI = 160000;                      { cases des index de lignes }
  MAXTF = 80;                          { fichiers texte }

  { --- solution --- }
  MAXPRJ = 48;                         { projets et dossiers de solution }
  MAXARGL = 256;                       { arguments d'une ligne de commande }
  MAXITM = 1600;                       { elements des projets }
  MAXREF = 200;                        { references (projets, paquets, assemblys) }
  MAXPN = 2600;                        { noeuds de projet (dossiers et fichiers) }
  MAXCFG = 24;                         { configurations de la solution }
  MAXPCFG = 600;                       { lignes ProjectConfigurationPlatforms }
  MAXDEP = 120;                        { ProjectDependencies }
  MAXXEV = 3000;                       { evenements XML d'un fichier }
  MAXFE = 1500;                        { entrees de la vue Dossier }
  MAXEXP = 400;                        { noeuds developpes (cles) }
  MAXVIS = 3000;                       { lignes visibles de l'arbre }
  MAXGC = 400;                         { fichiers de Modifications Git }
  MAXBR = 64;                          { branches }

  { genres de solution }
  SK_NONE = 0; SK_SLN = 1; SK_SLNX = 2; SK_FOLDER = 3; SK_TEMP = 4;
  { genres de projet }
  PK_NONE = 0; PK_CSSDK = 1; PK_CSOLD = 2; PK_CPP = 3; PK_FOLDER = 4; PK_OTHER = 5; PK_VBSDK = 6;
  { genres d'element }
  IK_COMPILE = 1; IK_INCLUDE = 2; IK_NONE = 3; IK_FOLDER = 4; IK_CONTENT = 5; IK_SOLITEM = 6;
  { genres de reference }
  RF_PROJ = 1; RF_PKG = 2; RF_ASM = 3; RF_FW = 4;

  { GUID des types de projet de Visual Studio }
  G_CSSDK = '{9A19103F-16F7-4668-BE54-9A1E7A4F7556}';
  G_CSOLD = '{FAE04EC0-301F-11D3-BF4B-00C04F79EFBC}';
  G_CPP = '{8BC9CEB8-8B4A-11D0-8D11-00A0C91BC942}';
  G_FOLDER = '{2150E333-8FDC-42A3-9474-1A3956D46DE8}';
  G_VBSDK = '{778DAE3C-4631-46EA-AA77-85C1314464D9}';
  G_VBOLD = '{F184B08F-C81C-45F6-A57F-5ABD9991F28F}';
  G_FSSDK = '{6EC3EE1D-3C4E-46DD-8F32-0CC8E7565705}';
  G_SHPROJ = '{D954291E-2A0B-460D-934E-DC6B0785DB48}';

  { evenements XML }
  XE_START = 1; XE_END = 2; XE_EMPTY = 3; XE_TEXT = 4; XE_DECL = 5;

  { plateformes de Zero C# / CPPC }
  TG_OS2 = 0; TG_WIN = 1; TG_DOS = 2;

  { genres des lignes de diagnostic }
  MK_INFO = 0; MK_ERR = 1; MK_WARN = 2; MK_OK = 3; MK_FAIL = 4;

Type
  PByteArr = ^TByteArr;
  TByteArr = Array[0..POOLSZ - 1] Of Byte;
  PLongArr = ^TLongArr;
  TLongArr = Array[0..MAXLI - 1] Of LongInt;

  { un fichier texte garde tel quel : lignes (octets dans le magasin),
    marque d'ordre UTF-8, fins de ligne CR LF ou LF, saut final }
  TTxt = Record
    Used : Boolean;
    Path : String;
    Start, N, Cap : LongInt;           { index des lignes dans LIdx }
    Bom, Crlf, FinalNL, Utf8, Dirty : Boolean;
  End;

  TProj = Record
    Name : String;                     { nom affiche (page 850) }
    Path : String;                     { chemin relatif ecrit dans la solution }
    Full : String;                     { fichier projet (chemin complet) }
    Dir : String;                      { son repertoire (avec \) }
    TypeG, Guid : String[40];
    Kind : LongInt;                    { PK_* }
    Parent : LongInt;                  { dossier de solution parent (-1) }
    Tf, TfFilt : LongInt;              { textes du projet et du .filters (-1) }
    Loaded : Boolean;
    Err : String;
    Line : LongInt;                    { ligne "Project(" dans la solution (indice) }
    OutputType, TFw, AsmName, RootNs, StartObj, Sdk, ConfType, Toolset : String[80];
    Defs, DefsDbg, DefsRel, IncDirs, OutDir : String;
    DefItems, DefCompile : Boolean;    { inclusions implicites (style SDK) }
    Lang : LongInt;
  End;
  TPrjArr = Array[0..MAXPRJ - 1] Of TProj;
  PPrjArr = ^TPrjArr;

  TItem = Record
    Proj, Kind : LongInt;
    Rel : String;                      { chemin relatif au projet (\) }
    Tree : String;                     { chemin affiche dans l'arbre (filtre\nom) }
    Implicit : Boolean;                { inclus par le style SDK (**\*.cs) }
  End;
  TItmArr = Array[0..MAXITM - 1] Of TItem;
  PItmArr = ^TItmArr;

  TRef = Record
    Proj, Kind, Target : LongInt;
    Name : String[120];
    Path : String;
  End;
  TRefArr = Array[0..MAXREF - 1] Of TRef;
  PRefArr = ^TRefArr;

  { noeud d'un projet : dossier (Item = -1) ou fichier }
  TPNode = Record
    Proj, Item, Level : LongInt;
    Name : String[100];
    Key : String;                      { chemin (dossier) }
  End;
  TPNArr = Array[0..MAXPN - 1] Of TPNode;
  PPNArr = ^TPNArr;

  TXEv = Record
    Kind, Line, EndLine, Col, EndCol : LongInt;  { ligne et colonne de "<" et de ">" }
    Depth, Parent : LongInt;           { profondeur, evenement XE_START parent (-1) }
    Name : String[60];
    Attrs : String;                    { attributs bruts (ou texte, declaration) }
    Text : String[160];                { texte de l'element (s'il n'a que du texte) }
  End;
  TXEvArr = Array[0..MAXXEV - 1] Of TXEv;
  PXEvArr = ^TXEvArr;

  TPCfg = Record
    Guid : String[40];
    SlnCfg : String[60];
    What : String[16];                 { ActiveCfg, Build.0, Deploy.0 }
    Value : String[60];
  End;
  TPCfgArr = Array[0..MAXPCFG - 1] Of TPCfg;
  PPCfgArr = ^TPCfgArr;

  { entree de la vue Dossier }
  TFEnt = Record
    Parent, Level : LongInt;
    IsDir, Expanded, Loaded : Boolean;
    Name : String[100];
    Path : String;
  End;
  TFEArr = Array[0..MAXFE - 1] Of TFEnt;
  PFEArr = ^TFEArr;

  { fichier modifie (git status --porcelain) }
  TGc = Record
    X, Y : Char;
    Path : String;                     { relatif au depot, avec / }
    Full : String;                     { chemin complet (majuscules) }
  End;
  TGcArr = Array[0..MAXGC - 1] Of TGc;
  PGcArr = ^TGcArr;

Var
  { magasin }
  Pool : PByteArr;
  PoolUsed : LongInt;
  LOfs, LLen : PLongArr;               { lignes : debut et longueur dans Pool }
  LUsed : LongInt;
  LIdx : PLongArr;                     { index des lignes des fichiers }
  LIdxUsed : LongInt;
  Tf : Array[0..MAXTF - 1] Of TTxt;
  StoreErr : String;

  { modele de la solution }
  SolKind : LongInt;
  SlnPath, SlnDir, SlnName : String;
  SlnTf : LongInt;
  SlnFmt, SlnVsVer, SlnVsMajor, SlnMinVer, SlnGuid : String[60];
  SlnCfg : Array[0..MAXCFG - 1] Of String[60];
  NSlnCfg : LongInt;
  Prj : PPrjArr;
  NPrj : LongInt;
  Itm : PItmArr;
  NItm : LongInt;
  Refs : PRefArr;
  NRef : LongInt;
  PN : PPNArr;
  NPN : LongInt;
  PNFirst, PNCount : Array[0..MAXPRJ - 1] Of LongInt;
  PCfg : PPCfgArr;
  NPCfg : LongInt;
  DepFrom, DepTo : Array[0..MAXDEP - 1] Of LongInt;
  NDep : LongInt;
  XEv : PXEvArr;
  NXEv : LongInt;
  FE : PFEArr;
  NFE : LongInt;
  ExpKeys : Array[0..MAXEXP - 1] Of String[120];
  NExp : LongInt;
  ModelErr : String;
  SlnDirty : Boolean;

  { configuration active }
  CurCfg : String[40];                 { Debug, Release }
  CurPlat : String[40];                { Any CPU, x64, OS/2, Windows, DOS... }
  DefTarget : LongInt;                 { plateforme de Zero C# pour Any CPU/x86/x64 }
  StartProj : LongInt;                 { projet de demarrage (-1 : le premier executable) }

  { Git }
  Gc : PGcArr;
  NGc : LongInt;
  GitBranch, GitUpstream, GitRoot : String;
  GitAhead, GitBehind : LongInt;
  GitIsRepo : Boolean;
  Branches : Array[0..MAXBR - 1] Of String[80];
  NBranch : LongInt;

  { arguments d'un programme lance : "programme#0arguments#0#0" }
  ArgBuf : Array[0..8191] Of Byte;
  ArgLen, ArgStart0 : LongInt;

  { generateur de GUID }
  GuidSeed : LongInt;

{ ==================================================================== }
{ Utilitaires : chaines, nombres, chemins                               }
{ ==================================================================== }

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

Function Pad2(V : LongInt) : String;
Begin
  If V < 10 Then Pad2 := '0' + IStr(V) Else Pad2 := IStr(V);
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

Function LoStr(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If (S[K] >= 'A') And (S[K] <= 'Z') Then S[K] := Chr(Ord(S[K]) + 32);
  LoStr := S;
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
  While (Length(S) > 0) And ((S[Length(S)] = ' ') Or (S[Length(S)] = #9)) Do Delete(S, Length(S), 1);
  TrimR := S;
End;

Function Trim(S : String) : String;
Begin
  While (Length(S) > 0) And ((S[1] = ' ') Or (S[1] = #9)) Do Delete(S, 1, 1);
  Trim := TrimR(S);
End;

{ chaine S completee a droite jusqu'a N caracteres }
Function PadR(S : String; N : LongInt) : String;
Begin
  While Length(S) < N Do S := S + ' ';
  PadR := S;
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

Function IsHex(C : Char) : Boolean;
Begin
  IsHex := IsDigit(C) Or ((C >= 'A') And (C <= 'F')) Or ((C >= 'a') And (C <= 'f'));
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

{ position sans distinction de casse }
Function PosI(T, S : String) : LongInt;
Begin
  PosI := Pos(UpStr(T), UpStr(S));
End;

Function StartsWith(S, P : String) : Boolean;
Begin
  StartsWith := Copy(S, 1, Length(P)) = P;
End;

Function StartsWithI(S, P : String) : Boolean;
Begin
  StartsWithI := UpStr(Copy(S, 1, Length(P))) = UpStr(P);
End;

Function EndsWithI(S, P : String) : Boolean;
Begin
  EndsWithI := (Length(S) >= Length(P)) And (UpStr(Copy(S, Length(S) - Length(P) + 1, 255)) = UpStr(P));
End;

{ remplacer toutes les occurrences de A par B }
Function Subst(S, A, B : String) : String;
Var P : LongInt; R : String;
Begin
  R := '';
  If A = '' Then
  Begin
    Subst := S;
    Exit;
  End;
  P := Pos(A, S);
  While P > 0 Do
  Begin
    R := R + Copy(S, 1, P - 1) + B;
    Delete(S, 1, P + Length(A) - 1);
    P := Pos(A, S);
  End;
  Subst := R + S;
End;

{ remplacement sans distinction de casse }
Function SubstI(S, A, B : String) : String;
Var P : LongInt; R : String;
Begin
  R := '';
  If A = '' Then
  Begin
    SubstI := S;
    Exit;
  End;
  P := PosI(A, S);
  While P > 0 Do
  Begin
    R := R + Copy(S, 1, P - 1) + B;
    Delete(S, 1, P + Length(A) - 1);
    P := PosI(A, S);
  End;
  SubstI := R + S;
End;

{ entier d'une chaine (0 si invalide) }
Function IVal(S : String) : LongInt;
Var V, E : LongInt;
Begin
  Val(Trim(S), V, E);
  If E <> 0 Then V := 0;
  IVal := V;
End;

{ --- chemins (\ ou /) --- }
Function IsSep(C : Char) : Boolean;
Begin
  IsSep := (C = '\') Or (C = '/');
End;

{ / -> \ }
Function BackSl(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do If S[K] = '/' Then S[K] := '\';
  BackSl := S;
End;

{ \ -> / }
Function FwdSl(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do If S[K] = '\' Then S[K] := '/';
  FwdSl := S;
End;

{ repertoire d'un chemin (avec \ final), nom sans repertoire, extension }
Function DirOf(S : String) : String;
Var K : LongInt;
Begin
  K := Length(S);
  While (K > 0) And Not IsSep(S[K]) And (S[K] <> ':') Do Dec(K);
  DirOf := Copy(S, 1, K);
End;

Function NameOf(S : String) : String;
Var K : LongInt;
Begin
  K := Length(S);
  While (K > 0) And Not IsSep(S[K]) And (S[K] <> ':') Do Dec(K);
  NameOf := Copy(S, K + 1, 255);
End;

Function ChangeExt(S, E : String) : String;
Var K : LongInt;
Begin
  K := Length(S);
  While (K > 0) And (S[K] <> '.') And Not IsSep(S[K]) And (S[K] <> ':') Do Dec(K);
  If (K > 0) And (S[K] = '.') Then S := Copy(S, 1, K - 1);
  ChangeExt := S + E;
End;

{ extension en majuscules avec le point (".CS") }
Function ExtOf(S : String) : String;
Var K : LongInt;
Begin
  K := Length(S);
  While (K > 0) And (S[K] <> '.') And Not IsSep(S[K]) And (S[K] <> ':') Do Dec(K);
  If (K > 0) And (S[K] = '.') Then ExtOf := UpStr(Copy(S, K, 255)) Else ExtOf := '';
End;

Function HasExt(S : String) : Boolean;
Begin
  HasExt := ExtOf(S) <> '';
End;

{ nom sans extension }
Function BaseOf(S : String) : String;
Begin
  BaseOf := ChangeExt(NameOf(S), '');
End;

Function AddSl(S : String) : String;
Begin
  If (S <> '') And Not IsSep(S[Length(S)]) Then S := S + '\';
  AddSl := S;
End;

Function DelSl(S : String) : String;
Begin
  If (Length(S) > 3) And IsSep(S[Length(S)]) Then S := Copy(S, 1, Length(S) - 1);
  DelSl := S;
End;

{ sans "\" final }
Function NoTrail(S : String) : String;
Begin
  While (S <> '') And IsSep(S[Length(S)]) Do S := Copy(S, 1, Length(S) - 1);
  NoTrail := S;
End;

{ chemin absolu ? (C:\..., \..., \\serveur) }
Function IsAbs(S : String) : Boolean;
Begin
  IsAbs := ((Length(S) >= 2) And (S[2] = ':')) Or ((S <> '') And IsSep(S[1]));
End;

{ normaliser : \ seulement, "." et ".." resolus, majuscules gardees }
Function NormPath(S : String) : String;
Var Parts : Array[0..63] Of String[100]; N, K : LongInt; Head, P, R : String;
Begin
  S := BackSl(S);
  Head := '';
  If (Length(S) >= 2) And (S[2] = ':') Then
  Begin
    Head := Copy(S, 1, 2);
    Delete(S, 1, 2);
  End;
  If (S <> '') And (S[1] = '\') Then
  Begin
    Head := Head + '\';
    While (S <> '') And (S[1] = '\') Do Delete(S, 1, 1);
  End;
  N := 0;
  While S <> '' Do
  Begin
    K := Pos('\', S);
    If K = 0 Then K := Length(S) + 1;
    P := Copy(S, 1, K - 1);
    Delete(S, 1, K);
    If (P = '') Or (P = '.') Then Continue;
    If (P = '..') And (N > 0) And (Parts[N - 1] <> '..') Then Dec(N)
    Else If N < 64 Then
    Begin
      Parts[N] := P;
      Inc(N);
    End;
  End;
  R := Head;
  For K := 0 To N - 1 Do
  Begin
    If K > 0 Then R := R + '\';
    R := R + Parts[K];
  End;
  NormPath := R;
End;

{ chemin Rel (relatif ou absolu) vu depuis le repertoire Base }
Function JoinPath(Base, Rel : String) : String;
Begin
  Rel := BackSl(Rel);
  If IsAbs(Rel) Then
  Begin
    If (Rel <> '') And (Rel[1] = '\') And (Length(Base) >= 2) And (Base[2] = ':') Then Rel := Copy(Base, 1, 2) + Rel;
    JoinPath := NormPath(Rel);
  End
  Else JoinPath := NormPath(AddSl(Base) + Rel);
End;

{ chemin relatif de Full depuis le repertoire Base (\ final ou non) ;
  autre lecteur : Full tel quel }
Function RelPath(Base, Full : String) : String;
Var B, F, R : String; K, L, N : LongInt;
Begin
  B := UpStr(AddSl(NormPath(Base)));
  F := NormPath(Full);
  If (Length(B) >= 2) And (Length(F) >= 2) And (B[2] = ':') And (UpStr(Copy(F, 1, 2)) <> Copy(B, 1, 2)) Then
  Begin
    RelPath := F;
    Exit;
  End;
  { prefixe commun (repertoires entiers) }
  L := 0;
  K := 1;
  While (K <= Length(B)) And (K <= Length(F)) And (UpCase(F[K]) = B[K]) Do
  Begin
    If B[K] = '\' Then L := K;
    Inc(K);
  End;
  If (K > Length(B)) Then L := Length(B);
  R := '';
  N := 0;
  For K := L + 1 To Length(B) Do If B[K] = '\' Then Inc(N);
  For K := 1 To N Do R := R + '..\';
  RelPath := R + Copy(F, L + 1, 255);
End;

{ nom ISO 9660 niveau 1 (8.3) d'un nom long : BONJOUR.csproj -> BONJOUR.CSP }
Function Name83(S : String) : String;
Var K : LongInt; N, E : String;
Begin
  S := UpStr(S);
  K := Pos('.', S);
  If K > 0 Then
  Begin
    N := Copy(S, 1, K - 1);
    E := Copy(S, K + 1, 255);
  End
  Else
  Begin
    N := S; E := '';
  End;
  If Length(N) > 8 Then N := Copy(N, 1, 8);
  If Length(E) > 3 Then E := Copy(E, 1, 3);
  If E <> '' Then Name83 := N + '.' + E Else Name83 := N;
End;

{ chemin pour le systeme hote (essais sous Linux : "/") }
Function HostPath(S : String) : String;
Begin
  {$IFDEF OS2PC}
  HostPath := S;
  {$ELSE}
  HostPath := FwdSl(S);
  {$ENDIF}
End;

{ guillemets autour d'un nom qui contient des blancs }
Function QuoteArg(S : String) : String;
Begin
  If (Pos(' ', S) > 0) And (Pos('"', S) = 0) Then QuoteArg := '"' + S + '"' Else QuoteArg := S;
End;

{ caracteres du CP850 pour les accents des messages ("^e" -> e aigu) }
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
        'U' : R := R + Chr(151);       { u grave }
      Else R := R + S[K];
      End;
    End
    Else R := R + S[K];
    Inc(K);
  End;
  Acc := R;
End;

{ ==================================================================== }
{ UTF-8 <-> page de code 850                                            }
{ ==================================================================== }

Const
  Cp850Uni : Array[128..255] Of LongInt = (
    $00C7, $00FC, $00E9, $00E2, $00E4, $00E0, $00E5, $00E7, $00EA, $00EB, $00E8, $00EF, $00EE, $00EC, $00C4, $00C5,
    $00C9, $00E6, $00C6, $00F4, $00F6, $00F2, $00FB, $00F9, $00FF, $00D6, $00DC, $00F8, $00A3, $00D8, $00D7, $0192,
    $00E1, $00ED, $00F3, $00FA, $00F1, $00D1, $00AA, $00BA, $00BF, $00AE, $00AC, $00BD, $00BC, $00A1, $00AB, $00BB,
    $2591, $2592, $2593, $2502, $2524, $00C1, $00C2, $00C0, $00A9, $2563, $2551, $2557, $255D, $00A2, $00A5, $2510,
    $2514, $2534, $252C, $251C, $2500, $253C, $00E3, $00C3, $255A, $2554, $2569, $2566, $2560, $2550, $256C, $00A4,
    $00F0, $00D0, $00CA, $00CB, $00C8, $0131, $00CD, $00CE, $00CF, $2518, $250C, $2588, $2584, $00A6, $00CC, $2580,
    $00D3, $00DF, $00D4, $00D2, $00F5, $00D5, $00B5, $00FE, $00DE, $00DA, $00DB, $00D9, $00FD, $00DD, $00AF, $00B4,
    $00AD, $00B1, $2017, $00BE, $00B6, $00A7, $00F7, $00B8, $00B0, $00A8, $00B7, $00B9, $00B3, $00B2, $25A0, $00A0);

Var U8Lossy : Boolean;                 { un caractere n'existe pas en page 850 }

{ caractere 850 d'un point de code (? s'il n'existe pas) }
Function UniTo850(U : LongInt) : String;
Var K : LongInt;
Begin
  If U < 128 Then
  Begin
    UniTo850 := Chr(U);
    Exit;
  End;
  For K := 128 To 255 Do
    If Cp850Uni[K] = U Then
    Begin
      UniTo850 := Chr(K);
      Exit;
    End;
  Case U Of
    $2018, $2019, $201A, $2032 : UniTo850 := '''';
    $201C, $201D, $201E : UniTo850 := '"';
    $2013, $2014, $2212 : UniTo850 := '-';
    $2026 : UniTo850 := '...';
    $20AC : UniTo850 := 'E';
    $2022 : UniTo850 := Chr(250);
  Else
    UniTo850 := '?';
  End;
  U8Lossy := True;
End;

{ la chaine contient-elle une sequence UTF-8 valide de 2 octets ou plus ? }
Function HasUtf8(Const S : String) : Boolean;
Var K, C : LongInt;
Begin
  HasUtf8 := False;
  K := 1;
  While K <= Length(S) Do
  Begin
    C := Ord(S[K]);
    If (C >= $C2) And (C <= $DF) And (K < Length(S)) And ((Ord(S[K + 1]) And $C0) = $80) Then
    Begin
      HasUtf8 := True;
      Exit;
    End;
    If (C >= $E0) And (C <= $EF) And (K + 1 < Length(S)) And ((Ord(S[K + 1]) And $C0) = $80) And
       ((Ord(S[K + 2]) And $C0) = $80) Then
    Begin
      HasUtf8 := True;
      Exit;
    End;
    Inc(K);
  End;
End;

{ UTF-8 -> 850 (un octet invalide est garde tel quel) }
Function U8To850(Const S : String) : String;
Var K, C, U : LongInt; R : String;
Begin
  R := '';
  K := 1;
  While K <= Length(S) Do
  Begin
    C := Ord(S[K]);
    If C < $80 Then
    Begin
      R := R + S[K];
      Inc(K);
    End
    Else If (C >= $C2) And (C <= $DF) And (K < Length(S)) And ((Ord(S[K + 1]) And $C0) = $80) Then
    Begin
      U := ((C And $1F) Shl 6) Or (Ord(S[K + 1]) And $3F);
      R := R + UniTo850(U);
      K := K + 2;
    End
    Else If (C >= $E0) And (C <= $EF) And (K + 1 < Length(S)) And ((Ord(S[K + 1]) And $C0) = $80) And
            ((Ord(S[K + 2]) And $C0) = $80) Then
    Begin
      U := ((C And $0F) Shl 12) Or ((Ord(S[K + 1]) And $3F) Shl 6) Or (Ord(S[K + 2]) And $3F);
      R := R + UniTo850(U);
      K := K + 3;
    End
    Else If (C >= $F0) And (C <= $F4) And (K + 2 < Length(S)) Then
    Begin
      R := R + '?';
      U8Lossy := True;
      K := K + 4;
    End
    Else
    Begin
      R := R + S[K];
      Inc(K);
    End;
  End;
  U8To850 := R;
End;

{ 850 -> UTF-8 }
Function C850ToU8(Const S : String) : String;
Var K, U : LongInt; R : String;
Begin
  R := '';
  For K := 1 To Length(S) Do
  Begin
    If Ord(S[K]) < 128 Then R := R + S[K]
    Else
    Begin
      U := Cp850Uni[Ord(S[K])];
      If U < $800 Then R := R + Chr($C0 Or (U Shr 6)) + Chr($80 Or (U And $3F))
      Else R := R + Chr($E0 Or (U Shr 12)) + Chr($80 Or ((U Shr 6) And $3F)) + Chr($80 Or (U And $3F));
    End;
  End;
  C850ToU8 := R;
End;

{ texte d'un fichier pour l'affichage : UTF-8 decode s'il y en a }
Function Disp(Const S : String) : String;
Begin
  If HasUtf8(S) Then Disp := U8To850(S) Else Disp := S;
End;

{ --- XML : entites --- }
Function XmlUnesc(S : String) : String;
Begin
  If Pos('&', S) = 0 Then
  Begin
    XmlUnesc := S;
    Exit;
  End;
  S := Subst(S, '&lt;', '<');
  S := Subst(S, '&gt;', '>');
  S := Subst(S, '&quot;', '"');
  S := Subst(S, '&apos;', '''');
  S := Subst(S, '&amp;', '&');
  XmlUnesc := S;
End;

Function XmlEsc(S : String) : String;
Begin
  S := Subst(S, '&', '&amp;');
  S := Subst(S, '<', '&lt;');
  S := Subst(S, '>', '&gt;');
  S := Subst(S, '"', '&quot;');
  XmlEsc := S;
End;

{ --- GUID --- }
Function HexN(V, N : LongInt) : String;
Const H = '0123456789ABCDEF';
Var S : String;
Begin
  S := '';
  While N > 0 Do
  Begin
    S := H[(V And 15) + 1] + S;
    V := V Shr 4;
    Dec(N);
  End;
  HexN := S;
End;

Function RndNext : LongInt;
Begin
  GuidSeed := GuidSeed * 1103515245 + 12345;
  RndNext := (GuidSeed Shr 8) And $FFFF;
End;

{ nouveau GUID (accolades, 8-4-4-4-12 chiffres hexadecimaux, version 4) en majuscules }
Function NewGuid : String;
Var S : String;
Begin
  S := '{' + HexN(RndNext, 4) + HexN(RndNext, 4) + '-' + HexN(RndNext, 4) + '-' +
       HexN($4000 Or (RndNext And $0FFF), 4) + '-' + HexN($8000 Or (RndNext And $3FFF), 4) + '-' +
       HexN(RndNext, 4) + HexN(RndNext, 4) + HexN(RndNext, 4) + '}';
  NewGuid := S;
End;

{ forme d'un GUID entre accolades ? }
Function IsGuid(S : String) : Boolean;
Var K : LongInt;
Begin
  IsGuid := False;
  If (Length(S) <> 38) Or (S[1] <> '{') Or (S[38] <> '}') Then Exit;
  For K := 2 To 37 Do
    If (K = 10) Or (K = 15) Or (K = 20) Or (K = 25) Then
    Begin
      If S[K] <> '-' Then Exit;
    End
    Else If Not IsHex(S[K]) Then Exit;
  IsGuid := True;
End;

{ --- motifs de fichiers (*, ?, et ** pour les sous-repertoires) --- }
Function WildMatch(P, S : String) : Boolean;
Var I, J, SI, SJ : LongInt;
Begin
  P := UpStr(P); S := UpStr(S);
  I := 1; J := 1; SI := 0; SJ := 0;
  While J <= Length(S) Do
  Begin
    If (I <= Length(P)) And ((P[I] = '?') Or (P[I] = S[J])) And (P[I] <> '*') Then
    Begin
      Inc(I); Inc(J);
    End
    Else If (I <= Length(P)) And (P[I] = '*') Then
    Begin
      SI := I; SJ := J;
      Inc(I);
    End
    Else If SI > 0 Then
    Begin
      I := SI + 1;
      Inc(SJ);
      J := SJ;
    End
    Else
    Begin
      WildMatch := False;
      Exit;
    End;
  End;
  While (I <= Length(P)) And (P[I] = '*') Do Inc(I);
  WildMatch := I > Length(P);
End;

{ chemin relatif R (\) correspond-il au motif d'MSBuild M (\ ou /) ?
  "**\" = zero ou plusieurs repertoires ; "*" ne passe pas un "\" }
Function GlobMatch(M, R : String) : Boolean;
Var K : LongInt; Head, Tail : String;
Begin
  M := BackSl(M); R := BackSl(R);
  K := Pos('**', M);
  If K = 0 Then
  Begin
    { * ne traverse pas les repertoires : comparer partie par partie }
    While (M <> '') Or (R <> '') Do
    Begin
      K := Pos('\', M);
      If K = 0 Then Head := M Else Head := Copy(M, 1, K - 1);
      If K = 0 Then M := '' Else M := Copy(M, K + 1, 255);
      K := Pos('\', R);
      If K = 0 Then Tail := R Else Tail := Copy(R, 1, K - 1);
      If K = 0 Then R := '' Else R := Copy(R, K + 1, 255);
      If Not WildMatch(Head, Tail) Then
      Begin
        GlobMatch := False;
        Exit;
      End;
      If (M = '') <> (R = '') Then
      Begin
        GlobMatch := False;
        Exit;
      End;
    End;
    GlobMatch := True;
    Exit;
  End;
  Head := Copy(M, 1, K - 1);
  Tail := Copy(M, K + 2, 255);
  If (Tail <> '') And (Tail[1] = '\') Then Delete(Tail, 1, 1);
  If Tail = '' Then Tail := '*';
  { le debut doit correspondre a un prefixe de R, puis le reste a la fin
    de R apres zero ou plusieurs repertoires }
  If Head <> '' Then
  Begin
    If Not StartsWithI(R, Head) Then
    Begin
      { Head peut contenir des jokers : essai repertoire par repertoire }
      K := Pos('\', R);
      If (K = 0) Or Not GlobMatch(Copy(Head, 1, Length(Head) - 1), Copy(R, 1, K - 1)) Then
      Begin
        GlobMatch := False;
        Exit;
      End;
      R := Copy(R, K + 1, 255);
    End
    Else R := Copy(R, Length(Head) + 1, 255);
  End;
  If Tail = '*' Then
  Begin
    GlobMatch := R <> '';
    Exit;
  End;
  Repeat
    If GlobMatch(Tail, R) Then
    Begin
      GlobMatch := True;
      Exit;
    End;
    K := Pos('\', R);
    If K = 0 Then Break;
    R := Copy(R, K + 1, 255);
  Until False;
  GlobMatch := False;
End;

{ ==================================================================== }
{ Magasin des fichiers texte de la solution                             }
{                                                                       }
{ Les fichiers .sln, .slnx, .csproj, .vcxproj et .filters sont gardes   }
{ ligne par ligne, octet pour octet (marque UTF-8, fins de ligne CR LF   }
{ ou LF, lignes de plus de 255 caracteres, lignes inconnues) : seules   }
{ les lignes que l'EDI change sont reecrites, tout le reste est recopie }
{ tel quel a l'enregistrement. Les octets sont dans Pool, chaque ligne  }
{ est un couple (debut, longueur) ; chaque fichier a une suite          }
{ d'indices de lignes dans LIdx, deplacee en fin de LIdx quand elle     }
{ doit grandir.                                                         }
{ ==================================================================== }

Function MemGet(N : LongInt) : Pointer;
{$IFDEF OS2PC}
Var P : LongInt;
Begin
  P := 0;
  If DosAllocMem(LongInt(@P), N, $13) <> 0 Then P := 0;
  MemGet := Pointer(P);
End;
{$ELSE}
Var P : Pointer;
Begin
  GetMem(P, N);
  MemGet := P;
End;
{$ENDIF}

Function StoreInit : Boolean;
Begin
  StoreInit := False;
  Pool := MemGet(POOLSZ);
  LOfs := MemGet(MAXTL * 4);
  LLen := MemGet(MAXTL * 4);
  LIdx := MemGet(MAXLI * 4);
  Prj := MemGet(SizeOf(TPrjArr));
  Itm := MemGet(SizeOf(TItmArr));
  Refs := MemGet(SizeOf(TRefArr));
  PN := MemGet(SizeOf(TPNArr));
  PCfg := MemGet(SizeOf(TPCfgArr));
  XEv := MemGet(SizeOf(TXEvArr));
  FE := MemGet(SizeOf(TFEArr));
  Gc := MemGet(SizeOf(TGcArr));
  If (Pool = Nil) Or (LOfs = Nil) Or (LLen = Nil) Or (LIdx = Nil) Or (Prj = Nil) Or (Itm = Nil) Or
     (Refs = Nil) Or (PN = Nil) Or (PCfg = Nil) Or (XEv = Nil) Or (FE = Nil) Or (Gc = Nil) Then Exit;
  StoreInit := True;
End;

Procedure StoreReset;
Var K : LongInt;
Begin
  PoolUsed := 0;
  LUsed := 0;
  LIdxUsed := 0;
  For K := 0 To MAXTF - 1 Do Tf[K].Used := False;
  StoreErr := '';
End;

{ nouvelle ligne (copie de S) ; -1 si le magasin est plein }
Function NewLine(Const S : String) : LongInt;
Var K : LongInt;
Begin
  NewLine := -1;
  If (LUsed >= MAXTL) Or (PoolUsed + Length(S) > POOLSZ) Then
  Begin
    StoreErr := 'magasin plein';
    Exit;
  End;
  For K := 1 To Length(S) Do Pool^[PoolUsed + K - 1] := Ord(S[K]);
  LOfs^[LUsed] := PoolUsed;
  LLen^[LUsed] := Length(S);
  PoolUsed := PoolUsed + Length(S);
  NewLine := LUsed;
  Inc(LUsed);
End;

Function TfNew(Const Path : String) : LongInt;
Var K : LongInt;
Begin
  TfNew := -1;
  For K := 0 To MAXTF - 1 Do
    If Not Tf[K].Used Then
    Begin
      Tf[K].Used := True;
      Tf[K].Path := Path;
      Tf[K].Start := LIdxUsed;
      Tf[K].N := 0;
      Tf[K].Cap := 0;
      Tf[K].Bom := False;
      Tf[K].Crlf := True;
      Tf[K].FinalNL := True;
      Tf[K].Utf8 := True;
      Tf[K].Dirty := False;
      TfNew := K;
      Exit;
    End;
  StoreErr := 'trop de fichiers';
End;

Procedure TfFree(F : LongInt);
Begin
  If (F >= 0) And (F < MAXTF) Then Tf[F].Used := False;
End;

{ faire de la place pour une ligne de plus }
Function TfRoom(F : LongInt) : Boolean;
Var NC, K : LongInt;
Begin
  TfRoom := True;
  If Tf[F].N < Tf[F].Cap Then Exit;
  { suite en fin de LIdx : agrandir sur place }
  If Tf[F].Start + Tf[F].Cap = LIdxUsed Then
  Begin
    NC := Tf[F].Cap + 64;
    If Tf[F].Start + NC > MAXLI Then
    Begin
      TfRoom := False;
      StoreErr := 'index plein';
      Exit;
    End;
    LIdxUsed := Tf[F].Start + NC;
    Tf[F].Cap := NC;
    Exit;
  End;
  NC := Tf[F].Cap * 2 + 64;
  If LIdxUsed + NC > MAXLI Then
  Begin
    TfRoom := False;
    StoreErr := 'index plein';
    Exit;
  End;
  For K := 0 To Tf[F].N - 1 Do LIdx^[LIdxUsed + K] := LIdx^[Tf[F].Start + K];
  Tf[F].Start := LIdxUsed;
  Tf[F].Cap := NC;
  LIdxUsed := LIdxUsed + NC;
End;

Function TfAddId(F, Id : LongInt) : Boolean;
Begin
  TfAddId := False;
  If Id < 0 Then Exit;
  If Not TfRoom(F) Then Exit;
  LIdx^[Tf[F].Start + Tf[F].N] := Id;
  Inc(Tf[F].N);
  TfAddId := True;
End;

Function TfAdd(F : LongInt; Const S : String) : Boolean;
Begin
  TfAdd := TfAddId(F, NewLine(S));
End;

{ inserer S avant la ligne I (I = N : a la fin) }
Function TfIns(F, I : LongInt; Const S : String) : Boolean;
Var Id, K : LongInt;
Begin
  TfIns := False;
  If (I < 0) Or (I > Tf[F].N) Then Exit;
  Id := NewLine(S);
  If Id < 0 Then Exit;
  If Not TfRoom(F) Then Exit;
  For K := Tf[F].N DownTo I + 1 Do LIdx^[Tf[F].Start + K] := LIdx^[Tf[F].Start + K - 1];
  LIdx^[Tf[F].Start + I] := Id;
  Inc(Tf[F].N);
  Tf[F].Dirty := True;
  TfIns := True;
End;

Procedure TfDel(F, I : LongInt);
Var K : LongInt;
Begin
  If (I < 0) Or (I >= Tf[F].N) Then Exit;
  For K := I To Tf[F].N - 2 Do LIdx^[Tf[F].Start + K] := LIdx^[Tf[F].Start + K + 1];
  Dec(Tf[F].N);
  Tf[F].Dirty := True;
End;

Procedure TfSet(F, I : LongInt; Const S : String);
Var Id : LongInt;
Begin
  If (I < 0) Or (I >= Tf[F].N) Then Exit;
  Id := NewLine(S);
  If Id < 0 Then Exit;
  LIdx^[Tf[F].Start + I] := Id;
  Tf[F].Dirty := True;
End;

Function TLen(F, I : LongInt) : LongInt;
Begin
  If (I < 0) Or (I >= Tf[F].N) Then TLen := 0
  Else TLen := LLen^[LIdx^[Tf[F].Start + I]];
End;

{ octet K (0..) de la ligne I }
Function TByte(F, I, K : LongInt) : Char;
Var Id : LongInt;
Begin
  Id := LIdx^[Tf[F].Start + I];
  TByte := Chr(Pool^[LOfs^[Id] + K]);
End;

{ ligne I (255 premiers caracteres) }
Function TLine(F, I : LongInt) : String;
Var S : String; Id, N, K, O : LongInt;
Begin
  S := '';
  If (F >= 0) And (I >= 0) And (I < Tf[F].N) Then
  Begin
    Id := LIdx^[Tf[F].Start + I];
    N := LLen^[Id];
    If N > 255 Then N := 255;
    O := LOfs^[Id];
    For K := 1 To N Do S[K] := Chr(Pool^[O + K - 1]);
    S[0] := Chr(N);
  End;
  TLine := S;
End;

Function TfFind(Path : String) : LongInt;
Var K : LongInt;
Begin
  TfFind := -1;
  Path := UpStr(Path);
  For K := 0 To MAXTF - 1 Do
    If Tf[K].Used And (UpStr(Tf[K].Path) = Path) Then
    Begin
      TfFind := K;
      Exit;
    End;
End;

{ lire un fichier dans le magasin ; -1 si impossible }
Function LoadTxt(Const Path : String) : LongInt;
Var Fl : File; Sz, R, F, P, E, Q, NCr, NLf : LongInt;
Begin
  LoadTxt := -1;
  Assign(Fl, HostPath(Path));
  {$I-} Reset(Fl, 1); {$I+}
  If IOResult <> 0 Then
  Begin
    StoreErr := 'fichier introuvable';
    Exit;
  End;
  Sz := FileSize(Fl);
  If (Sz < 0) Or (PoolUsed + Sz > POOLSZ) Then
  Begin
    Close(Fl);
    StoreErr := 'fichier trop gros';
    Exit;
  End;
  R := 0;
  If Sz > 0 Then BlockRead(Fl, Pool^[PoolUsed], Sz, R);
  Close(Fl);
  If R <> Sz Then
  Begin
    StoreErr := 'erreur de lecture';
    Exit;
  End;
  F := TfNew(Path);
  If F < 0 Then Exit;
  P := PoolUsed;
  E := PoolUsed + Sz;
  PoolUsed := E;
  If (Sz >= 3) And (Pool^[P] = $EF) And (Pool^[P + 1] = $BB) And (Pool^[P + 2] = $BF) Then
  Begin
    Tf[F].Bom := True;
    P := P + 3;
  End;
  NCr := 0; NLf := 0;
  Tf[F].FinalNL := False;
  While P < E Do
  Begin
    Q := P;
    While (Q < E) And (Pool^[Q] <> 10) And (Pool^[Q] <> 13) Do Inc(Q);
    If LUsed >= MAXTL Then
    Begin
      StoreErr := 'trop de lignes';
      TfFree(F);
      Exit;
    End;
    LOfs^[LUsed] := P;
    LLen^[LUsed] := Q - P;
    If Not TfAddId(F, LUsed) Then
    Begin
      TfFree(F);
      Exit;
    End;
    Inc(LUsed);
    If Q >= E Then
    Begin
      P := E;
      Break;
    End;
    If (Pool^[Q] = 13) And (Q + 1 < E) And (Pool^[Q + 1] = 10) Then
    Begin
      Inc(NCr);
      P := Q + 2;
    End
    Else
    Begin
      If Pool^[Q] = 10 Then Inc(NLf) Else Inc(NCr);
      P := Q + 1;
    End;
    If P >= E Then Tf[F].FinalNL := True;
  End;
  Tf[F].Crlf := NCr >= NLf;
  If Sz = 0 Then Tf[F].FinalNL := True;
  LoadTxt := F;
End;

{ ecrire un fichier du magasin (sous son nom ou sous Path) }
Function SaveTxtAs(F : LongInt; Const Path : String) : Boolean;
Var Fl : File; Buf : Array[0..16383] Of Byte; BN, I, K, Id, O, N, W : LongInt; Ok : Boolean;

  Procedure Flush;
  Begin
    If BN > 0 Then
    Begin
      BlockWrite(Fl, Buf, BN, W);
      If W <> BN Then Ok := False;
      BN := 0;
    End;
  End;

  Procedure PutB(B : LongInt);
  Begin
    If BN >= SizeOf(Buf) Then Flush;
    Buf[BN] := B;
    Inc(BN);
  End;

Begin
  SaveTxtAs := False;
  Assign(Fl, HostPath(Path));
  {$I-} Rewrite(Fl, 1); {$I+}
  If IOResult <> 0 Then
  Begin
    StoreErr := 'impossible de cr' + Chr(130) + 'er ' + Path;
    Exit;
  End;
  Ok := True;
  BN := 0;
  If Tf[F].Bom Then
  Begin
    PutB($EF); PutB($BB); PutB($BF);
  End;
  For I := 0 To Tf[F].N - 1 Do
  Begin
    Id := LIdx^[Tf[F].Start + I];
    O := LOfs^[Id];
    N := LLen^[Id];
    For K := 0 To N - 1 Do PutB(Pool^[O + K]);
    If (I < Tf[F].N - 1) Or Tf[F].FinalNL Then
    Begin
      If Tf[F].Crlf Then PutB(13);
      PutB(10);
    End;
  End;
  Flush;
  Close(Fl);
  If IOResult <> 0 Then Ok := False;
  If Ok Then Tf[F].Dirty := False Else StoreErr := 'erreur d''' + Chr(130) + 'criture';
  SaveTxtAs := Ok;
End;

Function SaveTxt(F : LongInt) : Boolean;
Begin
  SaveTxt := SaveTxtAs(F, Tf[F].Path);
End;

{ deux fichiers identiques octet pour octet ? (essais) }
Function SameFiles(Const A, B : String) : Boolean;
Var F1, F2 : File; B1, B2 : Array[0..4095] Of Byte; R1, R2, K : LongInt;
Begin
  SameFiles := False;
  Assign(F1, HostPath(A));
  {$I-} Reset(F1, 1); {$I+}
  If IOResult <> 0 Then Exit;
  Assign(F2, HostPath(B));
  {$I-} Reset(F2, 1); {$I+}
  If IOResult <> 0 Then
  Begin
    Close(F1);
    Exit;
  End;
  If FileSize(F1) <> FileSize(F2) Then
  Begin
    Close(F1); Close(F2);
    Exit;
  End;
  Repeat
    BlockRead(F1, B1, SizeOf(B1), R1);
    BlockRead(F2, B2, SizeOf(B2), R2);
    If R1 <> R2 Then
    Begin
      Close(F1); Close(F2);
      Exit;
    End;
    For K := 0 To R1 - 1 Do
      If B1[K] <> B2[K] Then
      Begin
        Close(F1); Close(F2);
        Exit;
      End;
  Until R1 = 0;
  Close(F1); Close(F2);
  SameFiles := True;
End;

{ ==================================================================== }
{ Fichiers et repertoires                                               }
{ ==================================================================== }

Function FileExists(N : String) : Boolean;
Var F : File; R : LongInt;
Begin
  FileExists := False;
  If N = '' Then Exit;
  Assign(F, HostPath(N));
  {$I-} Reset(F, 1); {$I+}
  R := IOResult;
  If R = 0 Then
  Begin
    Close(F);
    FileExists := True;
  End;
End;

Function DirExists(N : String) : Boolean;
Var SR : SearchRec;
Begin
  DirExists := False;
  N := DelSl(N);
  If N = '' Then Exit;
  If (Length(N) = 2) And (N[2] = ':') Then
  Begin
    DirExists := True;
    Exit;
  End;
  If (Length(N) = 3) And (N[2] = ':') Then
  Begin
    DirExists := True;
    Exit;
  End;
  FindFirst(HostPath(N), Directory, SR);
  While DosError = 0 Do
  Begin
    If (SR.Attr And Directory) <> 0 Then
    Begin
      DirExists := True;
      Break;
    End;
    FindNext(SR);
  End;
  {$IFNDEF OS2PC} FindClose(SR); {$ENDIF}
End;

{ creer un repertoire et ses parents }
Function MakeDirs(D : String) : Boolean;
Var K : LongInt; P : String;
Begin
  D := DelSl(NormPath(D));
  MakeDirs := True;
  If DirExists(D) Then Exit;
  K := 1;
  While K <= Length(D) Do
  Begin
    If (D[K] = '\') And (K > 3) Then
    Begin
      P := Copy(D, 1, K - 1);
      If Not DirExists(P) Then
      Begin
        {$I-} MkDir(HostPath(P)); {$I+}
        If IOResult <> 0 Then ;
      End;
    End;
    Inc(K);
  End;
  {$I-} MkDir(HostPath(D)); {$I+}
  If IOResult <> 0 Then ;
  MakeDirs := DirExists(D);
End;

Function EraseFile(N : String) : Boolean;
Var F : File;
Begin
  Assign(F, HostPath(N));
  {$I-} Erase(F); {$I+}
  EraseFile := IOResult = 0;
End;

{ date du fichier (format DOS compacte, 0 : absent) }
Function FileTimeOf(N : String) : LongInt;
Var SR : SearchRec;
Begin
  FileTimeOf := 0;
  FindFirst(HostPath(N), AnyFile, SR);
  If DosError = 0 Then FileTimeOf := SR.Time;
  {$IFNDEF OS2PC} FindClose(SR); {$ENDIF}
End;

Function FileSizeOf(N : String) : LongInt;
Var SR : SearchRec;
Begin
  FileSizeOf := 0;
  FindFirst(HostPath(N), AnyFile, SR);
  If DosError = 0 Then FileSizeOf := SR.Size;
  {$IFNDEF OS2PC} FindClose(SR); {$ENDIF}
End;

{ ecrire un petit fichier texte fait de lignes separees par #10 }
Function WriteTextFile(N, Lines : String; Crlf : Boolean) : Boolean;
Var F : Text; K : LongInt; L : String;
Begin
  WriteTextFile := False;
  Assign(F, HostPath(N));
  {$I-} Rewrite(F); {$I+}
  If IOResult <> 0 Then Exit;
  L := '';
  For K := 1 To Length(Lines) Do
    If Lines[K] = #10 Then
    Begin
      If Crlf Then Write(F, L, #13#10) Else Write(F, L, #10);
      L := '';
    End
    Else L := L + Lines[K];
  If L <> '' Then
  Begin
    If Crlf Then Write(F, L, #13#10) Else Write(F, L, #10);
  End;
  Close(F);
  WriteTextFile := IOResult = 0;
End;

{ fichier reel d'un chemin : tel quel, sinon son nom 8.3 (CD ISO 9660
  niveau 1 : BONJOUR.csproj y devient BONJOUR.CSP) }
Function RealFile(N : String) : String;
Var A : String;
Begin
  RealFile := N;
  If FileExists(N) Then Exit;
  A := DirOf(N) + Name83(NameOf(N));
  If FileExists(A) Then RealFile := A;
End;

{ ==================================================================== }
{ Lecteur XML (projets MSBuild, .filters, .slnx)                        }
{                                                                       }
{ XmlParse(F) decoupe le fichier F du magasin en evenements : element   }
{ ouvert (XE_START), ferme (XE_END), vide (XE_EMPTY), texte, declaration}
{ ou commentaire (XE_DECL). Chaque evenement garde la ligne de son "<"   }
{ et celle de son ">" (un element peut s'etendre sur plusieurs lignes), }
{ sa profondeur et son parent : l'EDI s'en sert pour trouver les lignes }
{ a changer (insertion d'un <Compile Include>, suppression...).         }
{ ==================================================================== }

Var
  XF, XL, XK, XLen : LongInt;          { fichier, ligne, colonne, longueur de la ligne }
  XEof : Boolean;

Function XCur : Char;
Begin
  If XEof Then XCur := #0
  Else If XK >= XLen Then XCur := #10
  Else XCur := TByte(XF, XL, XK);
End;

Procedure XNext;
Begin
  If XEof Then Exit;
  If XK >= XLen Then
  Begin
    Inc(XL);
    XK := 0;
    If XL >= Tf[XF].N Then XEof := True Else XLen := TLen(XF, XL);
  End
  Else Inc(XK);
End;

{ le texte commence-t-il par T a la position courante (meme ligne) ? }
Function XAt(T : String) : Boolean;
Var K : LongInt;
Begin
  XAt := False;
  If XEof Or (XK + Length(T) > XLen) Then Exit;
  For K := 1 To Length(T) Do
    If TByte(XF, XL, XK + K - 1) <> T[K] Then Exit;
  XAt := True;
End;

Function XmlParse(F : LongInt) : Boolean;
Var Stack : Array[0..63] Of LongInt; SP, E, StartL, StartK : LongInt; C : Char;
    Nm, At, Tx : String; Q : Char; Closing, SelfClose : Boolean;

  Function AddEv(Kind : LongInt) : LongInt;
  Begin
    AddEv := -1;
    If NXEv >= MAXXEV Then Exit;
    XEv^[NXEv].Kind := Kind;
    XEv^[NXEv].Line := StartL;
    XEv^[NXEv].Col := StartK;
    XEv^[NXEv].EndLine := XL;
    XEv^[NXEv].Depth := SP;
    If SP > 0 Then XEv^[NXEv].Parent := Stack[SP - 1] Else XEv^[NXEv].Parent := -1;
    XEv^[NXEv].Name := '';
    XEv^[NXEv].Attrs := '';
    XEv^[NXEv].Text := '';
    AddEv := NXEv;
    Inc(NXEv);
  End;

  Procedure AddCh(Var S : String; Ch : Char);
  Begin
    If Length(S) < 255 Then S := S + Ch;
  End;

Begin
  NXEv := 0;
  XmlParse := False;
  XF := F;
  XL := 0;
  XK := 0;
  XEof := Tf[F].N = 0;
  If Not XEof Then XLen := TLen(F, 0);
  SP := 0;
  Tx := '';
  While Not XEof Do
  Begin
    C := XCur;
    If C <> '<' Then
    Begin
      If (C = #10) Or (C = #9) Or (C = #13) Then C := ' ';
      If Length(Tx) < 250 Then Tx := Tx + C;
      XNext;
      Continue;
    End;
    { texte accumule avant "<" }
    If (Trim(Tx) <> '') And (SP > 0) Then
    Begin
      If XEv^[Stack[SP - 1]].Text = '' Then XEv^[Stack[SP - 1]].Text := Copy(XmlUnesc(Trim(Tx)), 1, 160);
    End;
    Tx := '';
    StartL := XL;
    StartK := XK;
    If XAt('<!--') Then
    Begin
      While Not XEof And Not XAt('-->') Do XNext;
      XNext; XNext; XNext;
      E := AddEv(XE_DECL);
      If E >= 0 Then
      Begin
        XEv^[E].Name := '!--';
        XEv^[E].EndLine := XL;
        XEv^[E].EndCol := XK - 1;
      End;
      Continue;
    End;
    If XAt('<![CDATA[') Then
    Begin
      While Not XEof And Not XAt(']]>') Do XNext;
      XNext; XNext; XNext;
      Continue;
    End;
    If XAt('<?') Or XAt('<!') Then
    Begin
      While Not XEof And (XCur <> '>') Do XNext;
      E := AddEv(XE_DECL);
      If E >= 0 Then
      Begin
        XEv^[E].Name := '?';
        XEv^[E].EndCol := XK;
      End;
      XNext;
      Continue;
    End;
    XNext;
    Closing := XCur = '/';
    If Closing Then XNext;
    Nm := '';
    While Not XEof And Not (XCur In [' ', #10, #9, '>', '/']) Do
    Begin
      AddCh(Nm, XCur);
      XNext;
    End;
    At := '';
    SelfClose := False;
    Q := #0;
    While Not XEof Do
    Begin
      C := XCur;
      If Q <> #0 Then
      Begin
        If C = Q Then Q := #0;
      End
      Else If (C = '"') Or (C = '''') Then Q := C
      Else If C = '>' Then Break;
      If C = #10 Then C := ' ';
      AddCh(At, C);
      XNext;
    End;
    At := Trim(At);
    If (At <> '') And (At[Length(At)] = '/') Then
    Begin
      SelfClose := True;
      At := Trim(Copy(At, 1, Length(At) - 1));
    End;
    If Closing Then
    Begin
      If SP > 0 Then Dec(SP);
      E := AddEv(XE_END);
    End
    Else If SelfClose Then E := AddEv(XE_EMPTY)
    Else E := AddEv(XE_START);
    If E >= 0 Then
    Begin
      XEv^[E].Name := Copy(Nm, 1, 60);
      XEv^[E].Attrs := At;
      XEv^[E].EndLine := XL;
      XEv^[E].EndCol := XK;
      If (Not Closing) And (Not SelfClose) And (SP < 64) Then
      Begin
        Stack[SP] := E;
        Inc(SP);
      End;
    End
    Else
    Begin
      StoreErr := 'fichier XML trop long';
      Exit;
    End;
    XNext;
  End;
  XmlParse := True;
End;

{ valeur d'un attribut (sans les entites) ; '' s'il manque }
Function XAttr(Const At : String; Name : String) : String;
Var K, J : LongInt; Q : Char; N : String;
Begin
  XAttr := '';
  K := 1;
  While K <= Length(At) Do
  Begin
    While (K <= Length(At)) And (At[K] In [' ', #9]) Do Inc(K);
    J := K;
    While (K <= Length(At)) And Not (At[K] In ['=', ' ', #9]) Do Inc(K);
    N := Copy(At, J, K - J);
    While (K <= Length(At)) And (At[K] In [' ', #9]) Do Inc(K);
    If (K > Length(At)) Or (At[K] <> '=') Then Exit;
    Inc(K);
    While (K <= Length(At)) And (At[K] In [' ', #9]) Do Inc(K);
    If K > Length(At) Then Exit;
    Q := At[K];
    If (Q <> '"') And (Q <> '''') Then Exit;
    Inc(K);
    J := K;
    While (K <= Length(At)) And (At[K] <> Q) Do Inc(K);
    If UpStr(N) = UpStr(Name) Then
    Begin
      XAttr := XmlUnesc(Copy(At, J, K - J));
      Exit;
    End;
    Inc(K);
  End;
End;

{ evenement de fermeture d'un element ouvert E (-1 s'il manque) }
Function XEndOf(E : LongInt) : LongInt;
Var K : LongInt;
Begin
  XEndOf := -1;
  If XEv^[E].Kind <> XE_START Then
  Begin
    XEndOf := E;
    Exit;
  End;
  For K := E + 1 To NXEv - 1 Do
    If (XEv^[K].Kind = XE_END) And (XEv^[K].Depth = XEv^[E].Depth) Then
    Begin
      XEndOf := K;
      Exit;
    End;
End;

{ texte d'un enfant Name de l'element E (ex. <Filter>) }
Function XChildText(E : LongInt; Name : String) : String;
Var K : LongInt;
Begin
  XChildText := '';
  If XEv^[E].Kind <> XE_START Then Exit;
  For K := E + 1 To NXEv - 1 Do
  Begin
    If (XEv^[K].Kind = XE_END) And (XEv^[K].Depth = XEv^[E].Depth) Then Exit;
    If (XEv^[K].Parent = E) And (UpStr(XEv^[K].Name) = UpStr(Name)) Then
    Begin
      XChildText := XEv^[K].Text;
      Exit;
    End;
  End;
End;

{ blancs du debut d'une ligne du magasin }
Function LeadWs(F, I : LongInt) : String;
Var S : String; K : LongInt;
Begin
  S := TLine(F, I);
  K := 0;
  While (K < Length(S)) And (S[K + 1] In [' ', #9]) Do Inc(K);
  LeadWs := Copy(S, 1, K);
End;

{ ==================================================================== }
{ Modele de la solution : lecture des .sln, .slnx, .csproj, .vcxproj    }
{ ==================================================================== }

Type
  PStrList = ^TStrList;
  TStrList = Array[0..1999] Of String;

Var
  TmpL : PStrList;                     { liste de chemins (enumeration) }
  NTmp : LongInt;

{ projet d'un GUID (-1) }
Function ProjByGuid(G : String) : LongInt;
Var K : LongInt;
Begin
  ProjByGuid := -1;
  G := UpStr(Trim(G));
  For K := 0 To NPrj - 1 Do
    If UpStr(Prj^[K].Guid) = G Then
    Begin
      ProjByGuid := K;
      Exit;
    End;
End;

{ projet d'un fichier (chemin complet) }
Function ProjByFile(F : String) : LongInt;
Var K : LongInt;
Begin
  ProjByFile := -1;
  F := UpStr(NormPath(F));
  For K := 0 To NPrj - 1 Do
    If (Prj^[K].Kind <> PK_FOLDER) And ((UpStr(Prj^[K].Full) = F) Or
       (UpStr(DirOf(Prj^[K].Full) + Name83(NameOf(Prj^[K].Full))) = UpStr(DirOf(F) + Name83(NameOf(F))))) Then
    Begin
      ProjByFile := K;
      Exit;
    End;
End;

Function ProjByName(N : String) : LongInt;
Var K : LongInt;
Begin
  ProjByName := -1;
  For K := 0 To NPrj - 1 Do
    If UpStr(Prj^[K].Name) = UpStr(N) Then
    Begin
      ProjByName := K;
      Exit;
    End;
End;

Function KindOfGuid(G : String) : LongInt;
Begin
  G := UpStr(G);
  If G = G_CSSDK Then KindOfGuid := PK_CSSDK
  Else If G = G_CSOLD Then KindOfGuid := PK_CSOLD
  Else If G = G_CPP Then KindOfGuid := PK_CPP
  Else If G = G_FOLDER Then KindOfGuid := PK_FOLDER
  Else KindOfGuid := PK_OTHER;
End;

{ genre d'un projet d'apres l'extension de son fichier }
Function KindOfFile(F : String) : LongInt;
Var E : String;
Begin
  E := ExtOf(F);
  If (E = '.CSPROJ') Or (E = '.CSP') Then KindOfFile := PK_CSSDK
  Else If (E = '.VCXPROJ') Or (E = '.VCX') Then KindOfFile := PK_CPP
  Else KindOfFile := PK_OTHER;
End;

Function IsCsKind(K : LongInt) : Boolean;
Begin
  IsCsKind := (K = PK_CSSDK) Or (K = PK_CSOLD);
End;

Function KindName(K : LongInt) : String;
Begin
  Case K Of
    PK_CSSDK : KindName := 'C# (style SDK)';
    PK_CSOLD : KindName := 'C# (.NET Framework)';
    PK_CPP : KindName := 'C++ (vcxproj)';
    PK_FOLDER : KindName := 'Dossier de solution';
  Else KindName := Acc('Non pris en charge');
  End;
End;

Function NewProj : LongInt;
Begin
  NewProj := -1;
  If NPrj >= MAXPRJ Then
  Begin
    ModelErr := 'trop de projets';
    Exit;
  End;
  FillChar(Prj^[NPrj], SizeOf(TProj), 0);
  Prj^[NPrj].Parent := -1;
  Prj^[NPrj].Tf := -1;
  Prj^[NPrj].TfFilt := -1;
  Prj^[NPrj].DefItems := True;
  Prj^[NPrj].DefCompile := True;
  NewProj := NPrj;
  Inc(NPrj);
End;

Function AddItem(P, Kind : LongInt; Rel : String; Implicit : Boolean) : LongInt;
Var K : LongInt;
Begin
  AddItem := -1;
  Rel := BackSl(Rel);
  If (Length(Rel) > 2) And (Copy(Rel, 1, 2) = '.\') Then Delete(Rel, 1, 2);
  For K := 0 To NItm - 1 Do
    If (Itm^[K].Proj = P) And (UpStr(Itm^[K].Rel) = UpStr(Rel)) Then
    Begin
      { deja la : un element explicite l'emporte sur un implicite }
      If Not Implicit Then
      Begin
        Itm^[K].Implicit := False;
        If Kind <> IK_FOLDER Then Itm^[K].Kind := Kind;
      End;
      AddItem := K;
      Exit;
    End;
  If NItm >= MAXITM Then
  Begin
    ModelErr := 'trop d''' + Chr(130) + 'l' + Chr(130) + 'ments';
    Exit;
  End;
  Itm^[NItm].Proj := P;
  Itm^[NItm].Kind := Kind;
  Itm^[NItm].Rel := Rel;
  Itm^[NItm].Tree := Rel;
  Itm^[NItm].Implicit := Implicit;
  AddItem := NItm;
  Inc(NItm);
End;

Procedure DelItemAt(K : LongInt);
Var J : LongInt;
Begin
  For J := K To NItm - 2 Do Itm^[J] := Itm^[J + 1];
  Dec(NItm);
End;

{ retirer les elements de P qui correspondent au motif M (Compile Remove) }
Procedure RemoveItems(P, Kind : LongInt; M : String);
Var K : LongInt;
Begin
  K := 0;
  While K < NItm Do
    If (Itm^[K].Proj = P) And ((Kind = 0) Or (Itm^[K].Kind = Kind)) And GlobMatch(M, Itm^[K].Rel) Then DelItemAt(K)
    Else Inc(K);
End;

Function AddRef(P, Kind : LongInt; Name, Path : String) : LongInt;
Begin
  AddRef := -1;
  If NRef >= MAXREF Then Exit;
  Refs^[NRef].Proj := P;
  Refs^[NRef].Kind := Kind;
  Refs^[NRef].Name := Name;
  Refs^[NRef].Path := Path;
  Refs^[NRef].Target := -1;
  AddRef := NRef;
  Inc(NRef);
End;

{ --- enumeration des fichiers d'un repertoire (et de ses sous-repertoires) --- }

{ fichiers ignores par les inclusions implicites du style SDK }
Function SdkExcluded(Rel : String; IsDir : Boolean) : Boolean;
Var N, E : String;
Begin
  N := UpStr(NameOf(Rel));
  SdkExcluded := True;
  If (N = '') Or (N[1] = '.') Then Exit;
  If IsDir Then
  Begin
    If (N = 'BIN') Or (N = 'OBJ') Or (N = 'NODE_MODULES') Then Exit;
  End
  Else
  Begin
    E := ExtOf(N);
    If (E = '.USER') Or (E = '.USE') Or (E = '.SLN') Or (E = '.SLNX') Or (E = '.VSSSCC') Or (E = '.SUO') Then Exit;
    If (Copy(E, 1, 4) = '.CSP') Or (Copy(E, 1, 4) = '.VCX') Or (Copy(E, 1, 4) = '.VBP') Or (Copy(E, 1, 4) = '.FSP') Then Exit;
    If (Length(E) > 5) And (Copy(E, Length(E) - 3, 4) = 'PROJ') Then Exit;
  End;
  SdkExcluded := False;
End;

{ ajouter a TmpL les fichiers de Base+Rel (recursif, Depth niveaux) }
Procedure EnumFiles(Base, Rel : String; Depth : LongInt; Recurse, Sdk : Boolean);
Var SR : SearchRec; Subs : Array[0..31] Of String[100]; NS, K : LongInt; R : String;
Begin
  NS := 0;
  {$IFDEF OS2PC}
  FindFirst(AddSl(Base) + Rel + '*.*', AnyFile, SR);
  {$ELSE}
  FindFirst(HostPath(AddSl(Base) + Rel + '*'), AnyFile, SR);
  {$ENDIF}
  While DosError = 0 Do
  Begin
    If (SR.Name <> '.') And (SR.Name <> '..') Then
    Begin
      R := Rel + SR.Name;
      If (SR.Attr And Directory) <> 0 Then
      Begin
        If Recurse And (Depth > 0) And (NS < 32) And Not (Sdk And SdkExcluded(R, True)) Then
        Begin
          Subs[NS] := SR.Name;
          Inc(NS);
        End;
      End
      Else If Not (Sdk And SdkExcluded(R, False)) And (NTmp < 2000) Then
      Begin
        TmpL^[NTmp] := R;
        Inc(NTmp);
      End;
    End;
    FindNext(SR);
  End;
  {$IFNDEF OS2PC} FindClose(SR); {$ENDIF}
  For K := 0 To NS - 1 Do EnumFiles(Base, Rel + Subs[K] + '\', Depth - 1, Recurse, Sdk);
End;

{ chemins d'un Include (separes par ";", avec jokers) -> TmpL }
Procedure ExpandInclude(Dir, Inc0 : String);
Var K : LongInt; One, Pfx : String; Rec : Boolean; Save, J : LongInt;
Begin
  NTmp := 0;
  Inc0 := Inc0 + ';';
  While Inc0 <> '' Do
  Begin
    K := Pos(';', Inc0);
    One := Trim(Copy(Inc0, 1, K - 1));
    Delete(Inc0, 1, K);
    If (One = '') Or (Pos('$(', One) > 0) Or (Pos('@(', One) > 0) Then Continue;
    One := BackSl(One);
    If (Pos('*', One) = 0) And (Pos('?', One) = 0) Then
    Begin
      If NTmp < 2000 Then
      Begin
        TmpL^[NTmp] := One;
        Inc(NTmp);
      End;
      Continue;
    End;
    { motif : repertoire fixe avant le premier joker }
    K := 1;
    J := 0;
    While (K <= Length(One)) And (One[K] <> '*') And (One[K] <> '?') Do
    Begin
      If One[K] = '\' Then J := K;
      Inc(K);
    End;
    Pfx := Copy(One, 1, J);
    Rec := Pos('**', One) > 0;
    Save := NTmp;
    EnumFiles(Dir, Pfx, 8, Rec, False);
    { ne garder que ce qui correspond }
    K := Save;
    While K < NTmp Do
      If GlobMatch(One, TmpL^[K]) Then Inc(K)
      Else
      Begin
        TmpL^[K] := TmpL^[NTmp - 1];
        Dec(NTmp);
      End;
  End;
End;

{ --- lecture d'un projet MSBuild (.csproj, .vcxproj) --- }

{ valeur d'une propriete MSBuild sans les references $(...) }
Function CleanDefs(S : String) : String;
Var K, J : LongInt; R, One : String;
Begin
  R := '';
  S := S + ';';
  While S <> '' Do
  Begin
    K := Pos(';', S);
    One := Trim(Copy(S, 1, K - 1));
    Delete(S, 1, K);
    J := Pos('$(', One) + Pos('%(', One);
    If J > 0 Then Continue;
    If One = '' Then Continue;
    If R <> '' Then R := R + ';';
    R := R + One;
  End;
  CleanDefs := R;
End;

{ condition d'un groupe : 0 toujours, 1 Debug, 2 Release, 3 autre }
Function CondKind(C : String) : LongInt;
Begin
  If Trim(C) = '' Then CondKind := 0
  Else If PosI('Debug', C) > 0 Then CondKind := 1
  Else If PosI('Release', C) > 0 Then CondKind := 2
  Else CondKind := 3;
End;

{ evenement parent de E dont le nom est N (-1) }
Function XParentNamed(E : LongInt; N : String) : LongInt;
Var P : LongInt;
Begin
  XParentNamed := -1;
  P := XEv^[E].Parent;
  If (P >= 0) And (UpStr(XEv^[P].Name) = UpStr(N)) Then XParentNamed := P;
End;

Procedure ParseMsbuild(P : LongInt; F : LongInt);
Var E, Par, CK, K, R : LongInt; N, V, Inc0, Cond, Rel, Full : String; IsCpp : Boolean;
    HasRoot : Boolean;
Begin
  IsCpp := Prj^[P].Kind = PK_CPP;
  If Not XmlParse(F) Then
  Begin
    Prj^[P].Err := StoreErr;
    Exit;
  End;
  HasRoot := False;
  { style du projet : <Project Sdk="..."> }
  For E := 0 To NXEv - 1 Do
    If (XEv^[E].Kind = XE_START) And (XEv^[E].Depth = 0) Then
    Begin
      HasRoot := UpStr(XEv^[E].Name) = 'PROJECT';
      Prj^[P].Sdk := Copy(XAttr(XEv^[E].Attrs, 'Sdk'), 1, 80);
      If Not IsCpp Then
      Begin
        If Prj^[P].Sdk <> '' Then Prj^[P].Kind := PK_CSSDK Else Prj^[P].Kind := PK_CSOLD;
      End;
      Break;
    End;
  If Not HasRoot Then
  Begin
    Prj^[P].Err := Acc('pas d''^el^ement <Project>');
    Exit;
  End;
  { <Sdk Name="..."/> comme enfant }
  For E := 0 To NXEv - 1 Do
    If (UpStr(XEv^[E].Name) = 'SDK') And (XEv^[E].Depth = 1) And (Not IsCpp) Then
    Begin
      Prj^[P].Sdk := Copy(XAttr(XEv^[E].Attrs, 'Name'), 1, 80);
      Prj^[P].Kind := PK_CSSDK;
    End;
  { proprietes }
  For E := 0 To NXEv - 1 Do
  Begin
    If XEv^[E].Kind <> XE_START Then Continue;
    Par := XEv^[E].Parent;
    If Par < 0 Then Continue;
    N := UpStr(XEv^[E].Name);
    V := XEv^[E].Text;
    If UpStr(XEv^[Par].Name) = 'PROPERTYGROUP' Then
    Begin
      Cond := XAttr(XEv^[Par].Attrs, 'Condition');
      If XAttr(XEv^[E].Attrs, 'Condition') <> '' Then Cond := XAttr(XEv^[E].Attrs, 'Condition');
      CK := CondKind(Cond);
      If N = 'OUTPUTTYPE' Then Prj^[P].OutputType := Copy(V, 1, 80)
      Else If (N = 'TARGETFRAMEWORK') Or (N = 'TARGETFRAMEWORKS') Then
      Begin
        K := Pos(';', V);
        If K > 0 Then V := Copy(V, 1, K - 1);
        Prj^[P].TFw := Copy(V, 1, 80);
      End
      Else If (N = 'TARGETFRAMEWORKVERSION') And (Prj^[P].TFw = '') Then Prj^[P].TFw := Copy(V, 1, 80)
      Else If N = 'ASSEMBLYNAME' Then Prj^[P].AsmName := Copy(V, 1, 80)
      Else If N = 'ROOTNAMESPACE' Then Prj^[P].RootNs := Copy(V, 1, 80)
      Else If N = 'STARTUPOBJECT' Then Prj^[P].StartObj := Copy(V, 1, 80)
      Else If N = 'CONFIGURATIONTYPE' Then
      Begin
        If (CK = 0) Or (CK = 1) Or (Prj^[P].ConfType = '') Then Prj^[P].ConfType := Copy(V, 1, 80);
      End
      Else If N = 'PLATFORMTOOLSET' Then Prj^[P].Toolset := Copy(V, 1, 80)
      Else If N = 'ENABLEDEFAULTITEMS' Then Prj^[P].DefItems := UpStr(V) <> 'FALSE'
      Else If N = 'ENABLEDEFAULTCOMPILEITEMS' Then Prj^[P].DefCompile := UpStr(V) <> 'FALSE'
      Else If N = 'DEFINECONSTANTS' Then
      Begin
        Case CK Of
          0 : Prj^[P].Defs := CleanDefs(V);
          1 : Prj^[P].DefsDbg := CleanDefs(V);
          2 : Prj^[P].DefsRel := CleanDefs(V);
        End;
      End
      Else If N = 'OUTDIR' Then Prj^[P].OutDir := V;
    End
    Else If (UpStr(XEv^[Par].Name) = 'CLCOMPILE') And (XParentNamed(Par, 'ItemDefinitionGroup') >= 0) Then
    Begin
      { definitions et repertoires d'inclusion du C++ (configuration Debug
        ou sans condition) }
      Cond := XAttr(XEv^[XEv^[Par].Parent].Attrs, 'Condition');
      CK := CondKind(Cond);
      If N = 'PREPROCESSORDEFINITIONS' Then
      Begin
        Case CK Of
          0 : Prj^[P].Defs := CleanDefs(V);
          1 : Prj^[P].DefsDbg := CleanDefs(V);
          2 : Prj^[P].DefsRel := CleanDefs(V);
        End;
      End
      Else If (N = 'ADDITIONALINCLUDEDIRECTORIES') And ((CK = 0) Or (CK = 1)) Then Prj^[P].IncDirs := CleanDefs(V);
    End;
  End;
  If Prj^[P].AsmName = '' Then Prj^[P].AsmName := Copy(BaseOf(Prj^[P].Path), 1, 80);
  If Prj^[P].RootNs = '' Then Prj^[P].RootNs := Prj^[P].AsmName;
  If IsCpp And (Prj^[P].ConfType = '') Then Prj^[P].ConfType := 'Application';
  { inclusions implicites du style SDK }
  If (Prj^[P].Kind = PK_CSSDK) And Prj^[P].DefItems Then
  Begin
    NTmp := 0;
    EnumFiles(Prj^[P].Dir, '', 8, True, True);
    For K := 0 To NTmp - 1 Do
      If ExtOf(TmpL^[K]) = '.CS' Then
      Begin
        If Prj^[P].DefCompile Then R := AddItem(P, IK_COMPILE, TmpL^[K], True)
        Else R := AddItem(P, IK_NONE, TmpL^[K], True);
      End
      Else R := AddItem(P, IK_NONE, TmpL^[K], True);
  End;
  { elements }
  For E := 0 To NXEv - 1 Do
  Begin
    If (XEv^[E].Kind <> XE_START) And (XEv^[E].Kind <> XE_EMPTY) Then Continue;
    Par := XEv^[E].Parent;
    If (Par < 0) Or (UpStr(XEv^[Par].Name) <> 'ITEMGROUP') Then Continue;
    If CondKind(XAttr(XEv^[Par].Attrs, 'Condition')) = 3 Then Continue;
    N := UpStr(XEv^[E].Name);
    Inc0 := XAttr(XEv^[E].Attrs, 'Include');
    V := XAttr(XEv^[E].Attrs, 'Remove');
    If V <> '' Then
    Begin
      If N = 'COMPILE' Then RemoveItems(P, IK_COMPILE, V)
      Else If N = 'NONE' Then RemoveItems(P, IK_NONE, V)
      Else If (N = 'CONTENT') Or (N = 'EMBEDDEDRESOURCE') Then RemoveItems(P, 0, V);
      Continue;
    End;
    If Inc0 = '' Then Continue;
    If N = 'PROJECTREFERENCE' Then
    Begin
      Rel := BackSl(Inc0);
      Full := JoinPath(Prj^[P].Dir, Rel);
      V := XChildText(E, 'Name');
      If V = '' Then V := BaseOf(Rel);
      R := AddRef(P, RF_PROJ, V, Full);
      Continue;
    End;
    If N = 'PACKAGEREFERENCE' Then
    Begin
      V := XAttr(XEv^[E].Attrs, 'Version');
      If V = '' Then V := XChildText(E, 'Version');
      If V <> '' Then R := AddRef(P, RF_PKG, Inc0, V) Else R := AddRef(P, RF_PKG, Inc0, '');
      Continue;
    End;
    If N = 'REFERENCE' Then
    Begin
      K := Pos(',', Inc0);
      If K > 0 Then Inc0 := Copy(Inc0, 1, K - 1);
      R := AddRef(P, RF_ASM, Inc0, XChildText(E, 'HintPath'));
      Continue;
    End;
    If N = 'FRAMEWORKREFERENCE' Then
    Begin
      R := AddRef(P, RF_FW, Inc0, '');
      Continue;
    End;
    If (N = 'COMPILE') Or (N = 'CLCOMPILE') Then CK := IK_COMPILE
    Else If N = 'CLINCLUDE' Then CK := IK_INCLUDE
    Else If N = 'FOLDER' Then CK := IK_FOLDER
    Else If (N = 'NONE') Or (N = 'TEXT') Or (N = 'CONTENT') Or (N = 'EMBEDDEDRESOURCE') Or
            (N = 'RESOURCECOMPILE') Or (N = 'IMAGE') Or (N = 'PAGE') Or (N = 'APPLICATIONDEFINITION') Or
            (N = 'MASM') Or (N = 'MANIFEST') Or (N = 'NATVIS') Then CK := IK_NONE
    Else Continue;
    ExpandInclude(Prj^[P].Dir, Inc0);
    For K := 0 To NTmp - 1 Do
    Begin
      Rel := TmpL^[K];
      If CK = IK_FOLDER Then Rel := NoTrail(Rel);
      R := AddItem(P, CK, Rel, False);
      { lien <Link> : chemin affiche }
      If (R >= 0) And (XEv^[E].Kind = XE_START) Then
      Begin
        V := XChildText(E, 'Link');
        If V <> '' Then Itm^[R].Tree := BackSl(V);
      End;
      If R >= 0 Then
      Begin
        V := XAttr(XEv^[E].Attrs, 'Link');
        If V <> '' Then Itm^[R].Tree := BackSl(V);
      End;
    End;
  End;
  { pas de "Dependances" vides : framework implicite des projets SDK }
  If (Prj^[P].Kind = PK_CSSDK) And (Prj^[P].TFw <> '') And (PosI('net', Prj^[P].TFw) = 1) Then
    R := AddRef(P, RF_FW, 'Microsoft.NETCore.App', '');
End;

{ .vcxproj.filters : dossiers virtuels des fichiers C++ }
Procedure ParseFilters(P, F : LongInt);
Var E, K : LongInt; Inc0, Flt : String;
Begin
  If Not XmlParse(F) Then Exit;
  For E := 0 To NXEv - 1 Do
  Begin
    If (XEv^[E].Kind <> XE_START) Then Continue;
    Inc0 := BackSl(XAttr(XEv^[E].Attrs, 'Include'));
    If Inc0 = '' Then Continue;
    If UpStr(XEv^[E].Name) = 'FILTER' Then Continue;
    Flt := XChildText(E, 'Filter');
    If Flt = '' Then Continue;
    For K := 0 To NItm - 1 Do
      If (Itm^[K].Proj = P) And (UpStr(Itm^[K].Rel) = UpStr(Inc0)) Then Itm^[K].Tree := BackSl(Flt) + '\' + NameOf(Inc0);
  End;
End;

{ charger le fichier d'un projet (P deja dans la table) }
Procedure LoadProject(P : LongInt);
Var F, K : LongInt; N, FF : String;
Begin
  Prj^[P].Loaded := False;
  Prj^[P].Err := '';
  If (Prj^[P].Kind = PK_FOLDER) Then
  Begin
    Prj^[P].Loaded := True;
    Exit;
  End;
  If Prj^[P].Kind = PK_OTHER Then
  Begin
    Prj^[P].Err := Acc('type de projet non pris en charge');
    Exit;
  End;
  N := RealFile(Prj^[P].Full);
  If Not FileExists(N) Then
  Begin
    Prj^[P].Err := Acc('fichier projet introuvable');
    Exit;
  End;
  Prj^[P].Full := N;
  Prj^[P].Dir := DirOf(N);
  F := LoadTxt(N);
  If F < 0 Then
  Begin
    Prj^[P].Err := StoreErr;
    Exit;
  End;
  Prj^[P].Tf := F;
  ParseMsbuild(P, F);
  If Prj^[P].Err <> '' Then Exit;
  Prj^[P].Loaded := True;
  { dossiers virtuels du C++ }
  If Prj^[P].Kind = PK_CPP Then
  Begin
    FF := Prj^[P].Full + '.filters';
    If Not FileExists(FF) Then FF := '';
    If FF <> '' Then
    Begin
      K := LoadTxt(FF);
      If K >= 0 Then
      Begin
        Prj^[P].TfFilt := K;
        ParseFilters(P, K);
      End;
    End;
    { sans .filters : fichiers a plat }
    If Prj^[P].TfFilt < 0 Then
      For K := 0 To NItm - 1 Do
        If (Itm^[K].Proj = P) And (Itm^[K].Kind <> IK_FOLDER) And (Copy(Itm^[K].Rel, 1, 3) = '..\') Then
          Itm^[K].Tree := NameOf(Itm^[K].Rel);
  End
  Else
    For K := 0 To NItm - 1 Do
      If (Itm^[K].Proj = P) And (Copy(Itm^[K].Tree, 1, 3) = '..\') Then Itm^[K].Tree := NameOf(Itm^[K].Rel);
End;

{ --- noeuds affiches d'un projet --- }

{ cle de tri : dossiers d'abord, puis fichiers, par ordre alphabetique }
Function TreeKey(T : String; IsFolder : Boolean) : String;
Var K : LongInt; R : String;
Begin
  T := UpStr(T);
  R := '0';
  For K := 1 To Length(T) Do
    If T[K] = '\' Then
    Begin
      If K = Length(T) Then Break;
      R := R + #1 + '0';
    End
    Else R := R + T[K];
  { la derniere partie d'un fichier : "1" au lieu de "0" }
  If Not IsFolder Then
  Begin
    K := Length(R);
    While (K > 0) And (R[K] <> #1) Do Dec(K);
    R[K + 1] := '1';
  End;
  TreeKey := R;
End;

Var OrigL : PStrList;                  { chemins d'origine (casse conservee) }

Procedure BuildNodes;
Var P, K, J, Lev, NK, Gap : LongInt; Keys : PStrList; Idx : Array[0..1999] Of LongInt;
    T, KS : String; TI : LongInt;

  Procedure AddKey(S, O : String; It : LongInt);
  Var Q : LongInt;
  Begin
    For Q := 0 To NK - 1 Do If Keys^[Q] = S Then Exit;
    If NK >= 2000 Then Exit;
    Keys^[NK] := S;
    OrigL^[NK] := O;
    Idx[NK] := It;
    Inc(NK);
  End;

Begin
  NPN := 0;
  Keys := TmpL;
  For P := 0 To NPrj - 1 Do
  Begin
    PNFirst[P] := NPN;
    PNCount[P] := 0;
    If Prj^[P].Kind = PK_FOLDER Then Continue;
    NK := 0;
    For K := 0 To NItm - 1 Do
    Begin
      If Itm^[K].Proj <> P Then Continue;
      T := Itm^[K].Tree;
      { dossiers parents }
      For J := 1 To Length(T) Do
        If (T[J] = '\') And (J > 1) Then AddKey(TreeKey(Copy(T, 1, J - 1), True), Copy(T, 1, J - 1), -1);
      If Itm^[K].Kind = IK_FOLDER Then AddKey(TreeKey(T, True), T, -1)
      Else AddKey(TreeKey(T, False), T, K);
    End;
    { tri (Shell) }
    Gap := NK Div 2;
    While Gap > 0 Do
    Begin
      For K := Gap To NK - 1 Do
      Begin
        J := K;
        While (J >= Gap) And (Keys^[J - Gap] > Keys^[J]) Do
        Begin
          KS := Keys^[J]; Keys^[J] := Keys^[J - Gap]; Keys^[J - Gap] := KS;
          KS := OrigL^[J]; OrigL^[J] := OrigL^[J - Gap]; OrigL^[J - Gap] := KS;
          TI := Idx[J]; Idx[J] := Idx[J - Gap]; Idx[J - Gap] := TI;
          J := J - Gap;
        End;
      End;
      Gap := Gap Div 2;
    End;
    For K := 0 To NK - 1 Do
    Begin
      If NPN >= MAXPN Then Break;
      KS := Keys^[K];
      Lev := 0;
      For J := 1 To Length(KS) Do If KS[J] = #1 Then Inc(Lev);
      PN^[NPN].Proj := P;
      PN^[NPN].Item := Idx[K];
      PN^[NPN].Level := Lev;
      PN^[NPN].Key := NoTrail(OrigL^[K]);
      PN^[NPN].Name := Copy(NameOf(NoTrail(OrigL^[K])), 1, 100);
      Inc(NPN);
      Inc(PNCount[P]);
    End;
  End;
End;

{ --- solution .sln --- }

{ chaines entre guillemets d'une ligne Project(...) }
Function Quoted(S : String; N : LongInt) : String;
Var K, Q : LongInt; R : String; InQ : Boolean;
Begin
  Quoted := '';
  Q := 0;
  InQ := False;
  R := '';
  For K := 1 To Length(S) Do
    If S[K] = '"' Then
    Begin
      If InQ Then
      Begin
        Inc(Q);
        If Q = N Then
        Begin
          Quoted := R;
          Exit;
        End;
      End;
      InQ := Not InQ;
      R := '';
    End
    Else If InQ Then R := R + S[K];
End;

Procedure AddSlnCfg(C : String);
Var K : LongInt;
Begin
  C := Trim(C);
  For K := 0 To NSlnCfg - 1 Do If UpStr(SlnCfg[K]) = UpStr(C) Then Exit;
  If NSlnCfg < MAXCFG Then
  Begin
    SlnCfg[NSlnCfg] := C;
    Inc(NSlnCfg);
  End;
End;

Procedure ClearModel;
Begin
  NPrj := 0; NItm := 0; NRef := 0; NPN := 0; NPCfg := 0; NDep := 0; NSlnCfg := 0;
  SolKind := SK_NONE;
  SlnPath := ''; SlnDir := ''; SlnName := '';
  SlnTf := -1;
  SlnFmt := ''; SlnVsVer := ''; SlnVsMajor := ''; SlnMinVer := ''; SlnGuid := '';
  ModelErr := '';
  SlnDirty := False;
  StoreReset;
End;

{ etats du lecteur de .sln }
Const
  SS_TOP = 0; SS_PROJ = 1; SS_PSEC = 2; SS_GLOBAL = 3; SS_GSEC = 4;
  SEC_OTHER = 0; SEC_ITEMS = 1; SEC_DEPS = 2; SEC_SCP = 3; SEC_PCP = 4; SEC_NESTED = 5; SEC_EXT = 6;
  SEC_PROPS = 7;

Function ParseSln(F : LongInt) : Boolean;
Var I, St, Sec, P, K, C, D : LongInt; S, T, A, B, G : String; NestC, NestP : Array[0..MAXPRJ * 2 - 1] Of String[40];
    NNest : LongInt; DepG : Array[0..MAXDEP - 1] Of String[40];
Begin
  ParseSln := False;
  St := SS_TOP;
  Sec := SEC_OTHER;
  P := -1;
  NNest := 0;
  For I := 0 To Tf[F].N - 1 Do
  Begin
    S := Trim(TLine(F, I));
    If (S = '') Or (S[1] = '#') And (St = SS_TOP) Then
    Begin
      If StartsWith(S, '# Visual Studio Version ') Then SlnVsMajor := Trim(Copy(S, 25, 40))
      Else If StartsWith(S, '# Visual Studio ') Then SlnVsMajor := Trim(Copy(S, 17, 40));
      Continue;
    End;
    Case St Of
      SS_TOP :
        If StartsWith(S, 'Microsoft Visual Studio Solution File, Format Version ') Then
          SlnFmt := Trim(Copy(S, 55, 20))
        Else If StartsWith(S, 'VisualStudioVersion') Then
          SlnVsVer := Trim(Copy(S, Pos('=', S) + 1, 60))
        Else If StartsWith(S, 'MinimumVisualStudioVersion') Then
          SlnMinVer := Trim(Copy(S, Pos('=', S) + 1, 60))
        Else If StartsWith(S, 'Project(') Then
        Begin
          P := NewProj;
          If P < 0 Then Exit;
          Prj^[P].TypeG := UpStr(Quoted(S, 1));
          Prj^[P].Name := Disp(Quoted(S, 2));
          Prj^[P].Path := BackSl(Disp(Quoted(S, 3)));
          Prj^[P].Guid := UpStr(Quoted(S, 4));
          Prj^[P].Kind := KindOfGuid(Prj^[P].TypeG);
          Prj^[P].Line := I;
          If Prj^[P].Kind = PK_OTHER Then
          Begin
            { type inconnu mais extension connue (ex. GUID de C# ancien) }
            If KindOfFile(Prj^[P].Path) = PK_CPP Then Prj^[P].Kind := PK_CPP;
          End;
          If Prj^[P].Kind <> PK_FOLDER Then
          Begin
            Prj^[P].Full := JoinPath(SlnDir, Prj^[P].Path);
            Prj^[P].Dir := DirOf(Prj^[P].Full);
          End;
          St := SS_PROJ;
        End
        Else If S = 'Global' Then St := SS_GLOBAL;
      SS_PROJ :
        If S = 'EndProject' Then St := SS_TOP
        Else If StartsWith(S, 'ProjectSection(') Then
        Begin
          T := Copy(S, 16, Pos(')', S) - 16);
          If T = 'SolutionItems' Then Sec := SEC_ITEMS
          Else If T = 'ProjectDependencies' Then Sec := SEC_DEPS
          Else Sec := SEC_OTHER;
          St := SS_PSEC;
        End;
      SS_PSEC :
        If S = 'EndProjectSection' Then St := SS_PROJ
        Else If (Sec = SEC_ITEMS) And (Pos('=', S) > 0) Then
        Begin
          A := Trim(Copy(S, 1, Pos('=', S) - 1));
          K := AddItem(P, IK_SOLITEM, Disp(A), False);
        End
        Else If (Sec = SEC_DEPS) And (Pos('=', S) > 0) And (NDep < MAXDEP) Then
        Begin
          DepFrom[NDep] := P;
          DepG[NDep] := UpStr(Trim(Copy(S, 1, Pos('=', S) - 1)));
          Inc(NDep);
        End;
      SS_GLOBAL :
        If S = 'EndGlobal' Then St := SS_TOP
        Else If StartsWith(S, 'GlobalSection(') Then
        Begin
          T := Copy(S, 15, Pos(')', S) - 15);
          If T = 'SolutionConfigurationPlatforms' Then Sec := SEC_SCP
          Else If T = 'ProjectConfigurationPlatforms' Then Sec := SEC_PCP
          Else If T = 'NestedProjects' Then Sec := SEC_NESTED
          Else If T = 'ExtensibilityGlobals' Then Sec := SEC_EXT
          Else If T = 'SolutionProperties' Then Sec := SEC_PROPS
          Else Sec := SEC_OTHER;
          St := SS_GSEC;
        End;
      SS_GSEC :
        If S = 'EndGlobalSection' Then St := SS_GLOBAL
        Else If Pos('=', S) > 0 Then
        Begin
          A := Trim(Copy(S, 1, Pos('=', S) - 1));
          B := Trim(Copy(S, Pos('=', S) + 1, 255));
          Case Sec Of
            SEC_SCP : AddSlnCfg(A);
            SEC_PCP :
              If (Length(A) > 39) And (NPCfg < MAXPCFG) Then
              Begin
                G := UpStr(Copy(A, 1, 38));
                T := Copy(A, 40, 255);
                PCfg^[NPCfg].Guid := G;
                PCfg^[NPCfg].Value := B;
                If EndsWithI(T, '.ActiveCfg') Then
                Begin
                  PCfg^[NPCfg].What := 'ActiveCfg';
                  T := Copy(T, 1, Length(T) - 10);
                End
                Else If EndsWithI(T, '.Build.0') Then
                Begin
                  PCfg^[NPCfg].What := 'Build.0';
                  T := Copy(T, 1, Length(T) - 8);
                End
                Else If EndsWithI(T, '.Deploy.0') Then
                Begin
                  PCfg^[NPCfg].What := 'Deploy.0';
                  T := Copy(T, 1, Length(T) - 9);
                End
                Else PCfg^[NPCfg].What := '?';
                PCfg^[NPCfg].SlnCfg := T;
                Inc(NPCfg);
              End;
            SEC_NESTED :
              If NNest < MAXPRJ * 2 Then
              Begin
                NestC[NNest] := UpStr(A);
                NestP[NNest] := UpStr(B);
                Inc(NNest);
              End;
            SEC_EXT : If A = 'SolutionGuid' Then SlnGuid := B;
          End;
        End;
    End;
  End;
  { dossiers parents }
  For K := 0 To NNest - 1 Do
  Begin
    C := ProjByGuid(NestC[K]);
    D := ProjByGuid(NestP[K]);
    If (C >= 0) And (D >= 0) And (C <> D) Then Prj^[C].Parent := D;
  End;
  { dependances explicites }
  K := 0;
  While K < NDep Do
  Begin
    DepTo[K] := ProjByGuid(DepG[K]);
    If DepTo[K] < 0 Then
    Begin
      For C := K To NDep - 2 Do
      Begin
        DepFrom[C] := DepFrom[C + 1];
        DepG[C] := DepG[C + 1];
      End;
      Dec(NDep);
    End
    Else Inc(K);
  End;
  ParseSln := (SlnFmt <> '') Or (NPrj > 0);
  If SlnFmt = '' Then ModelErr := Acc('en-t^xte "Microsoft Visual Studio Solution File" absent');
End;

{ --- solution .slnx (format XML de Visual Studio 2022 17.13) --- }
Function ParseSlnx(F : LongInt) : Boolean;
Var E, P, Par, K, Fd : LongInt; N, V : String;

  { dossier /A/B/ : creer les dossiers de solution au besoin }
  Function FolderOf(Path : String) : LongInt;
  Var Q, J, Last : LongInt; Part, Acc0 : String;
  Begin
    FolderOf := -1;
    Last := -1;
    Acc0 := '';
    Path := FwdSl(Path);
    While (Path <> '') And (Path[1] = '/') Do Delete(Path, 1, 1);
    While Path <> '' Do
    Begin
      J := Pos('/', Path);
      If J = 0 Then J := Length(Path) + 1;
      Part := Copy(Path, 1, J - 1);
      Delete(Path, 1, J);
      If Part = '' Then Continue;
      Acc0 := Acc0 + '/' + Part;
      Q := -1;
      For J := 0 To NPrj - 1 Do
        If (Prj^[J].Kind = PK_FOLDER) And (UpStr(Prj^[J].Path) = UpStr(Acc0 + '/')) Then Q := J;
      If Q < 0 Then
      Begin
        Q := NewProj;
        If Q < 0 Then Exit;
        Prj^[Q].Kind := PK_FOLDER;
        Prj^[Q].TypeG := G_FOLDER;
        Prj^[Q].Name := Disp(Part);
        Prj^[Q].Path := Acc0 + '/';
        Prj^[Q].Guid := NewGuid;
        Prj^[Q].Parent := Last;
      End;
      Last := Q;
    End;
    FolderOf := Last;
  End;

Begin
  ParseSlnx := False;
  If Not XmlParse(F) Then
  Begin
    ModelErr := StoreErr;
    Exit;
  End;
  SlnFmt := 'slnx';
  For E := 0 To NXEv - 1 Do
  Begin
    If (XEv^[E].Kind <> XE_START) And (XEv^[E].Kind <> XE_EMPTY) Then Continue;
    N := UpStr(XEv^[E].Name);
    Par := XEv^[E].Parent;
    Fd := -1;
    If (Par >= 0) And (UpStr(XEv^[Par].Name) = 'FOLDER') Then Fd := FolderOf(XAttr(XEv^[Par].Attrs, 'Name'));
    If N = 'FOLDER' Then K := FolderOf(XAttr(XEv^[E].Attrs, 'Name'))
    Else If N = 'PROJECT' Then
    Begin
      P := NewProj;
      If P < 0 Then Exit;
      V := BackSl(XAttr(XEv^[E].Attrs, 'Path'));
      Prj^[P].Path := V;
      Prj^[P].Name := Disp(BaseOf(V));
      Prj^[P].Kind := KindOfFile(V);
      Prj^[P].TypeG := '';
      If XAttr(XEv^[E].Attrs, 'Type') <> '' Then Prj^[P].TypeG := Copy(XAttr(XEv^[E].Attrs, 'Type'), 1, 40);
      Prj^[P].Guid := NewGuid;
      Prj^[P].Parent := Fd;
      Prj^[P].Line := XEv^[E].Line;
      Prj^[P].Full := JoinPath(SlnDir, V);
      Prj^[P].Dir := DirOf(Prj^[P].Full);
    End
    Else If (N = 'FILE') And (Fd >= 0) Then K := AddItem(Fd, IK_SOLITEM, Disp(XAttr(XEv^[E].Attrs, 'Path')), False)
    Else If (N = 'BUILDTYPE') Then AddSlnCfg(XAttr(XEv^[E].Attrs, 'Name') + '|Any CPU')
    Else If (N = 'PLATFORM') And (Par >= 0) And (UpStr(XEv^[Par].Name) = 'CONFIGURATIONS') Then
    Begin
      { plateformes : combinees plus loin avec Debug et Release }
    End;
  End;
  If NSlnCfg = 0 Then
  Begin
    AddSlnCfg('Debug|Any CPU');
    AddSlnCfg('Release|Any CPU');
  End;
  ParseSlnx := True;
End;

{ references de projet -> indices }
Procedure ResolveRefs;
Var K : LongInt;
Begin
  For K := 0 To NRef - 1 Do
    If Refs^[K].Kind = RF_PROJ Then Refs^[K].Target := ProjByFile(Refs^[K].Path);
End;

{ charger une solution (.sln ou .slnx) }
Function LoadSolution(Path : String) : Boolean;
Var F, P : LongInt; Ok : Boolean;
Begin
  ClearModel;
  LoadSolution := False;
  Path := NormPath(Path);
  F := LoadTxt(Path);
  If F < 0 Then
  Begin
    ModelErr := StoreErr;
    Exit;
  End;
  SlnPath := Path;
  SlnDir := DirOf(Path);
  SlnName := Disp(BaseOf(Path));
  SlnTf := F;
  If ExtOf(Path) = '.SLNX' Then
  Begin
    SolKind := SK_SLNX;
    Ok := ParseSlnx(F);
  End
  Else
  Begin
    SolKind := SK_SLN;
    Ok := ParseSln(F);
  End;
  If Not Ok Then Exit;
  For P := 0 To NPrj - 1 Do LoadProject(P);
  ResolveRefs;
  BuildNodes;
  LoadSolution := True;
End;

{ ouvrir un projet seul : solution temporaire (comme Visual Studio, qui
  propose de l'enregistrer en .sln) }
Function LoadLoneProject(Path : String) : Boolean;
Var P : LongInt;
Begin
  ClearModel;
  LoadLoneProject := False;
  Path := NormPath(Path);
  SolKind := SK_TEMP;
  SlnDir := DirOf(Path);
  SlnName := Disp(BaseOf(Path));
  SlnPath := SlnDir + BaseOf(Path) + '.sln';
  SlnFmt := '12.00';
  P := NewProj;
  If P < 0 Then Exit;
  Prj^[P].Path := NameOf(Path);
  Prj^[P].Name := Disp(BaseOf(Path));
  Prj^[P].Full := Path;
  Prj^[P].Dir := DirOf(Path);
  Prj^[P].Kind := KindOfFile(Path);
  If Prj^[P].Kind = PK_CPP Then Prj^[P].TypeG := G_CPP Else Prj^[P].TypeG := G_CSSDK;
  Prj^[P].Guid := NewGuid;
  AddSlnCfg('Debug|Any CPU');
  AddSlnCfg('Release|Any CPU');
  LoadProject(P);
  ResolveRefs;
  BuildNodes;
  LoadLoneProject := Prj^[P].Loaded;
  If Not Prj^[P].Loaded Then ModelErr := Prj^[P].Err;
End;

{ --- configurations --- }

{ configurations (Debug, Release...) et plateformes de la solution }
Function CfgPart(S : String; Second : Boolean) : String;
Var K : LongInt;
Begin
  K := Pos('|', S);
  If K = 0 Then
  Begin
    If Second Then CfgPart := '' Else CfgPart := S;
  End
  Else If Second Then CfgPart := Copy(S, K + 1, 255)
  Else CfgPart := Copy(S, 1, K - 1);
End;

{ configuration d'un projet pour la configuration active de la solution :
  "Debug|AnyCPU" ; Build vrai s'il faut le generer }
Function ProjCfg(P : LongInt; Var Build : Boolean) : String;
Var K : LongInt; Want, R : String; Found : Boolean;
Begin
  Want := UpStr(CurCfg + '|' + CurPlat);
  R := '';
  Found := False;
  Build := False;
  For K := 0 To NPCfg - 1 Do
    If (PCfg^[K].Guid = UpStr(Prj^[P].Guid)) And (UpStr(PCfg^[K].SlnCfg) = Want) Then
    Begin
      Found := True;
      If PCfg^[K].What = 'ActiveCfg' Then R := PCfg^[K].Value
      Else If PCfg^[K].What = 'Build.0' Then Build := True;
    End;
  If Not Found Then
  Begin
    { plateforme d'OS2-Zero (OS/2, Windows, DOS) ou solution sans
      configurations : tout se genere, dans la configuration demandee }
    For K := 0 To NPCfg - 1 Do
      If (PCfg^[K].Guid = UpStr(Prj^[P].Guid)) And (UpStr(CfgPart(PCfg^[K].SlnCfg, False)) = UpStr(CurCfg)) Then
      Begin
        Found := True;
        If PCfg^[K].What = 'ActiveCfg' Then R := PCfg^[K].Value
        Else If PCfg^[K].What = 'Build.0' Then Build := True;
      End;
    If Not Found Then Build := True;
  End;
  If R = '' Then R := CurCfg + '|' + CurPlat;
  ProjCfg := R;
End;

{ plateforme de Zero C# et de CPPC pour la plateforme active }
Function TargetOf(Plat : String) : LongInt;
Var U : String;
Begin
  U := UpStr(Plat);
  If (U = 'OS/2') Or (U = 'OS2') Then TargetOf := TG_OS2
  Else If U = 'WINDOWS' Then TargetOf := TG_WIN
  Else If U = 'DOS' Then TargetOf := TG_DOS
  Else TargetOf := DefTarget;
End;

{ le projet produit-il un executable ? }
Function IsExeProj(P : LongInt) : Boolean;
Var U : String;
Begin
  U := UpStr(Prj^[P].OutputType);
  { sans OutputType, les SDK Web et Worker (ASP.NET Core, service) donnent
    un executable, comme dotnet build (demande 332, CRM-DarkSlateBlue) }
  If (U = '') And ((UpStr(Prj^[P].Sdk) = 'MICROSOFT.NET.SDK.WEB') Or (UpStr(Prj^[P].Sdk) = 'MICROSOFT.NET.SDK.WORKER') Or
     (UpStr(Prj^[P].Sdk) = 'MICROSOFT.NET.SDK.BLAZORWEBASSEMBLY')) Then U := 'EXE';
  If IsCsKind(Prj^[P].Kind) Then IsExeProj := (U = 'EXE') Or (U = 'WINEXE')
  Else If Prj^[P].Kind = PK_CPP Then IsExeProj := UpStr(Prj^[P].ConfType) = 'APPLICATION'
  Else IsExeProj := False;
End;

{ projets dont P depend (references de projet et ProjectDependencies) }
Function DependsOn(P, Q : LongInt) : Boolean;
Var K : LongInt;
Begin
  DependsOn := True;
  For K := 0 To NRef - 1 Do
    If (Refs^[K].Proj = P) And (Refs^[K].Kind = RF_PROJ) And (Refs^[K].Target = Q) Then Exit;
  For K := 0 To NDep - 1 Do
    If (DepFrom[K] = P) And (DepTo[K] = Q) Then Exit;
  DependsOn := False;
End;

{ ordre de generation : chaque projet apres ses dependances ; Order[0..N-1] }
Function BuildOrder(Var Order : Array Of LongInt) : LongInt;
Var Done : Array[0..MAXPRJ - 1] Of Boolean; N, K, J, Pass : LongInt; Ready, Prog : Boolean;
Begin
  For K := 0 To NPrj - 1 Do Done[K] := (Prj^[K].Kind = PK_FOLDER) Or (Prj^[K].Kind = PK_OTHER) Or Not Prj^[K].Loaded;
  N := 0;
  For Pass := 0 To NPrj Do
  Begin
    Prog := False;
    For K := 0 To NPrj - 1 Do
    Begin
      If Done[K] Then Continue;
      Ready := True;
      For J := 0 To NPrj - 1 Do
        If (J <> K) And Not Done[J] And DependsOn(K, J) Then Ready := False;
      If Ready Then
      Begin
        Order[N] := K;
        Inc(N);
        Done[K] := True;
        Prog := True;
      End;
    End;
    If Not Prog Then Break;
  End;
  { dependances circulaires : le reste dans l'ordre de la solution }
  For K := 0 To NPrj - 1 Do
    If Not Done[K] Then
    Begin
      Order[N] := K;
      Inc(N);
    End;
  BuildOrder := N;
End;

{ fermeture transitive des references C# de P (P compris), ordre de
  dependance : la bibliotheque d'abord }
Function CsClosure(P : LongInt; Var L : Array Of LongInt) : LongInt;
Var N, K, J, Q : LongInt; Seen : Array[0..MAXPRJ - 1] Of Boolean; Changed : Boolean;
Begin
  For K := 0 To NPrj - 1 Do Seen[K] := False;
  Seen[P] := True;
  Repeat
    Changed := False;
    For K := 0 To NRef - 1 Do
      If (Refs^[K].Kind = RF_PROJ) And Seen[Refs^[K].Proj] Then
      Begin
        Q := Refs^[K].Target;
        If (Q >= 0) And Not Seen[Q] And IsCsKind(Prj^[Q].Kind) And Prj^[Q].Loaded Then
        Begin
          Seen[Q] := True;
          Changed := True;
        End;
      End;
  Until Not Changed;
  N := 0;
  { ordre de la solution, P en dernier }
  For J := 0 To NPrj - 1 Do
    If Seen[J] And (J <> P) Then
    Begin
      L[N] := J;
      Inc(N);
    End;
  L[N] := P;
  Inc(N);
  CsClosure := N;
End;

{ fichier executable produit par un projet }
Function OutFileOf(P : LongInt) : String;
Var B : String;
Begin
  If IsCsKind(Prj^[P].Kind) Then
    OutFileOf := Prj^[P].Dir + 'bin\' + CurCfg + '\' + Prj^[P].AsmName + '.exe'
  Else
  Begin
    { C++ : $(SolutionDir)$(Configuration)\ comme Visual Studio en Win32 }
    If SolKind = SK_TEMP Then B := Prj^[P].Dir Else B := SlnDir;
    If UpStr(CurPlat) = 'X64' Then B := B + 'x64\';
    OutFileOf := B + CurCfg + '\' + Prj^[P].AsmName + '.exe';
  End;
End;

{ repertoire des fichiers intermediaires (obj\Debug\) }
Function ObjDirOf(P : LongInt) : String;
Begin
  If IsCsKind(Prj^[P].Kind) Then ObjDirOf := Prj^[P].Dir + 'obj\' + CurCfg + '\'
  Else ObjDirOf := Prj^[P].Dir + CurCfg + '\';
End;

{ projet de demarrage : celui choisi, sinon le premier executable }
Function StartupProject : LongInt;
Var K : LongInt;
Begin
  If (StartProj >= 0) And (StartProj < NPrj) And Prj^[StartProj].Loaded Then
  Begin
    StartupProject := StartProj;
    Exit;
  End;
  For K := 0 To NPrj - 1 Do
    If Prj^[K].Loaded And IsExeProj(K) Then
    Begin
      StartupProject := K;
      Exit;
    End;
  StartupProject := -1;
End;

{ element d'un projet qui designe le fichier F (chemin complet) }
Function ItemOfFile(F : String) : LongInt;
Var K : LongInt; Base : String;
Begin
  ItemOfFile := -1;
  F := UpStr(NormPath(F));
  For K := 0 To NItm - 1 Do
  Begin
    If Itm^[K].Kind = IK_SOLITEM Then Base := SlnDir Else Base := Prj^[Itm^[K].Proj].Dir;
    If UpStr(JoinPath(Base, Itm^[K].Rel)) = F Then
    Begin
      ItemOfFile := K;
      Exit;
    End;
  End;
End;

{ chemin complet d'un element }
Function ItemFull(K : LongInt) : String;
Begin
  If Itm^[K].Kind = IK_SOLITEM Then ItemFull := RealFile(JoinPath(SlnDir, Itm^[K].Rel))
  Else ItemFull := RealFile(JoinPath(Prj^[Itm^[K].Proj].Dir, Itm^[K].Rel));
End;

Function ModelInit : Boolean;
Begin
  TmpL := MemGet(SizeOf(TStrList));
  OrigL := MemGet(SizeOf(TStrList));
  ModelInit := (TmpL <> Nil) And (OrigL <> Nil);
End;

{ ==================================================================== }
{ Modifications de la solution et des projets                           }
{                                                                       }
{ Chaque operation change les lignes du fichier dans le magasin (le    }
{ reste du fichier ne bouge pas), l'enregistre, puis la solution est    }
{ relue (ReloadSolution, dans l'interface) : le modele reste toujours   }
{ le reflet exact des fichiers.                                         }
{ ==================================================================== }

Var EditErr : String;

Function U8(S : String) : String;
Begin
  U8 := C850ToU8(S);
End;

{ --- fichier texte ecrit ligne par ligne (nouveaux fichiers) --- }
Var
  OutF : Text;
  OutOk, OutCrlf : Boolean;

Function OutOpen(Path : String; Bom, Crlf : Boolean) : Boolean;
Begin
  Assign(OutF, HostPath(Path));
  {$I-} Rewrite(OutF); {$I+}
  OutOk := IOResult = 0;
  OutCrlf := Crlf;
  If OutOk And Bom Then Write(OutF, Chr($EF), Chr($BB), Chr($BF));
  OutOpen := OutOk;
  If Not OutOk Then EditErr := 'impossible de cr' + Chr(130) + 'er ' + Path;
End;

Procedure OutLn(S : String);
Begin
  If Not OutOk Then Exit;
  If OutCrlf Then Write(OutF, S, #13#10) Else Write(OutF, S, #10);
End;

Function OutClose : Boolean;
Begin
  If OutOk Then Close(OutF);
  OutClose := OutOk And (IOResult = 0);
End;

{ --- .sln --- }

{ premiere ligne (indice) dont le texte sans blancs vaut S, a partir de From }
Function SlnFind(S : String; From : LongInt) : LongInt;
Var K : LongInt;
Begin
  SlnFind := -1;
  For K := From To Tf[SlnTf].N - 1 Do
    If Trim(TLine(SlnTf, K)) = S Then
    Begin
      SlnFind := K;
      Exit;
    End;
End;

{ ligne "Project(...)" d'un GUID }
Function SlnProjLine(G : String) : LongInt;
Var K : LongInt; S : String;
Begin
  SlnProjLine := -1;
  G := UpStr(G);
  For K := 0 To Tf[SlnTf].N - 1 Do
  Begin
    S := TLine(SlnTf, K);
    If StartsWith(S, 'Project(') And (UpStr(Quoted(S, 4)) = G) Then
    Begin
      SlnProjLine := K;
      Exit;
    End;
  End;
End;

{ section globale Name : ligne de debut (-1) et ligne de fin }
Function SlnGlobalSec(Name : String; Var EndL : LongInt) : LongInt;
Var K, J : LongInt;
Begin
  SlnGlobalSec := -1;
  EndL := -1;
  For K := 0 To Tf[SlnTf].N - 1 Do
    If StartsWith(Trim(TLine(SlnTf, K)), 'GlobalSection(' + Name + ')') Then
    Begin
      J := SlnFind('EndGlobalSection', K + 1);
      If J < 0 Then Exit;
      SlnGlobalSec := K;
      EndL := J;
      Exit;
    End;
End;

{ creer une section globale avant la ligne At ; rend la ligne de fin }
Function SlnNewSec(At : LongInt; Name, Phase : String) : LongInt;
Begin
  SlnNewSec := -1;
  If Not TfIns(SlnTf, At, #9'GlobalSection(' + Name + ') = ' + Phase) Then Exit;
  If Not TfIns(SlnTf, At + 1, #9'EndGlobalSection') Then Exit;
  SlnNewSec := At + 1;
End;

{ plateforme d'un projet pour une plateforme de la solution }
Function MapPlat(SlnPlat : String; IsCpp : Boolean) : String;
Var U : String;
Begin
  U := UpStr(SlnPlat);
  If IsCpp Then
  Begin
    If (U = 'ANY CPU') Or (U = 'X86') Or (U = 'WIN32') Then MapPlat := 'Win32'
    Else MapPlat := SlnPlat;
  End
  Else
  Begin
    If (U = 'WIN32') Then MapPlat := 'x86' Else MapPlat := SlnPlat;
  End;
End;

{ ligne "Global" (en creer une avec ses sections si elle manque) }
Function SlnGlobalLine : LongInt;
Var G, K : LongInt;
Begin
  G := SlnFind('Global', 0);
  If G < 0 Then
  Begin
    K := Tf[SlnTf].N;
    { pas de ligne vide finale avant Global }
    While (K > 0) And (Trim(TLine(SlnTf, K - 1)) = '') Do Dec(K);
    If TfIns(SlnTf, K, 'Global') Then ;
    If TfIns(SlnTf, K + 1, 'EndGlobal') Then ;
    G := K;
  End;
  SlnGlobalLine := G;
End;

Function SlnAddProject(Name, Rel, TypeG, Guid, ParentG : String) : Boolean;
Var G, S0, E0, K, At : LongInt; IsCpp : Boolean; C, Pl, L : String;
Begin
  SlnAddProject := False;
  If SolKind = SK_SLNX Then
  Begin
    K := SlnFind('</Solution>', 0);
    If K < 0 Then
    Begin
      EditErr := Acc('</Solution> absent');
      Exit;
    End;
    SlnAddProject := TfIns(SlnTf, K, '  <Project Path="' + XmlEsc(U8(FwdSl(Rel))) + '" />');
    Exit;
  End;
  IsCpp := UpStr(TypeG) = G_CPP;
  G := SlnGlobalLine;
  { Project / EndProject : apres le dernier EndProject, sinon avant Global }
  At := G;
  If Not TfIns(SlnTf, At, 'Project("' + TypeG + '") = "' + U8(Name) + '", "' + U8(Rel) + '", "' + Guid + '"') Then Exit;
  If Not TfIns(SlnTf, At + 1, 'EndProject') Then Exit;
  G := SlnFind('Global', 0);
  { configurations (pas pour un dossier de solution) }
  If UpStr(TypeG) <> G_FOLDER Then
  Begin
    S0 := SlnGlobalSec('ProjectConfigurationPlatforms', E0);
    If S0 < 0 Then
    Begin
      S0 := SlnGlobalSec('SolutionConfigurationPlatforms', E0);
      If S0 < 0 Then
      Begin
        { la solution n'a pas de configurations : Debug et Release }
        E0 := SlnNewSec(G + 1, 'SolutionConfigurationPlatforms', 'preSolution');
        If IsCpp Then
        Begin
          If TfIns(SlnTf, E0, #9#9'Debug|x64 = Debug|x64') Then ;
          If TfIns(SlnTf, E0 + 1, #9#9'Debug|x86 = Debug|x86') Then ;
          If TfIns(SlnTf, E0 + 2, #9#9'Release|x64 = Release|x64') Then ;
          If TfIns(SlnTf, E0 + 3, #9#9'Release|x86 = Release|x86') Then ;
          AddSlnCfg('Debug|x64'); AddSlnCfg('Debug|x86'); AddSlnCfg('Release|x64'); AddSlnCfg('Release|x86');
          E0 := E0 + 4;
        End
        Else
        Begin
          If TfIns(SlnTf, E0, #9#9'Debug|Any CPU = Debug|Any CPU') Then ;
          If TfIns(SlnTf, E0 + 1, #9#9'Release|Any CPU = Release|Any CPU') Then ;
          AddSlnCfg('Debug|Any CPU'); AddSlnCfg('Release|Any CPU');
          E0 := E0 + 2;
        End;
      End;
      E0 := SlnNewSec(E0 + 1, 'ProjectConfigurationPlatforms', 'postSolution');
      If E0 < 0 Then Exit;
    End;
    For K := 0 To NSlnCfg - 1 Do
    Begin
      C := CfgPart(SlnCfg[K], False);
      Pl := MapPlat(CfgPart(SlnCfg[K], True), IsCpp);
      L := #9#9 + Guid + '.' + SlnCfg[K] + '.ActiveCfg = ' + C + '|' + Pl;
      If TfIns(SlnTf, E0, L) Then Inc(E0);
      L := #9#9 + Guid + '.' + SlnCfg[K] + '.Build.0 = ' + C + '|' + Pl;
      If TfIns(SlnTf, E0, L) Then Inc(E0);
    End;
  End;
  If ParentG <> '' Then
  Begin
    S0 := SlnGlobalSec('NestedProjects', E0);
    If S0 < 0 Then
    Begin
      { apres SolutionProperties, sinon avant EndGlobal }
      S0 := SlnGlobalSec('SolutionProperties', E0);
      If S0 < 0 Then E0 := SlnFind('EndGlobal', 0) - 1;
      E0 := SlnNewSec(E0 + 1, 'NestedProjects', 'preSolution');
    End;
    If E0 >= 0 Then If TfIns(SlnTf, E0, #9#9 + Guid + ' = ' + ParentG) Then ;
  End;
  SlnAddProject := True;
End;

{ retirer un projet (ou un dossier) de la solution }
Function SlnRemoveProject(P : LongInt) : Boolean;
Var K, E : LongInt; G, S : String;
Begin
  SlnRemoveProject := False;
  G := UpStr(Prj^[P].Guid);
  If SolKind = SK_SLNX Then
  Begin
    For K := Tf[SlnTf].N - 1 DownTo 0 Do
    Begin
      S := TLine(SlnTf, K);
      If (PosI('<Project ', S) > 0) And (UpStr(BackSl(U8To850(XAttr(Trim(Copy(S, Pos('<Project', S) + 8, 255)), 'Path')))) =
         UpStr(Prj^[P].Path)) Then TfDel(SlnTf, K);
    End;
    SlnRemoveProject := True;
    Exit;
  End;
  K := SlnProjLine(G);
  If K < 0 Then
  Begin
    EditErr := 'projet absent de la solution';
    Exit;
  End;
  E := SlnFind('EndProject', K);
  If E < 0 Then Exit;
  While E >= K Do
  Begin
    TfDel(SlnTf, K);
    Dec(E);
  End;
  { configurations, imbrication, dependances }
  For K := Tf[SlnTf].N - 1 DownTo 0 Do
  Begin
    S := UpStr(Trim(TLine(SlnTf, K)));
    If StartsWith(S, G + '.') Or (StartsWith(S, G + ' =') And Not StartsWith(S, 'PROJECT(')) Or
       ((Pos('= ' + G, S) > 0) And (Pos('PROJECT(', S) = 0)) Then TfDel(SlnTf, K);
  End;
  SlnRemoveProject := True;
End;

{ remplacer la chaine N (1..4) d'une ligne Project("...") }
Function SetQuoted(S : String; N : LongInt; V : String) : String;
Var K, Q, A : LongInt; InQ : Boolean;
Begin
  SetQuoted := S;
  Q := 0;
  InQ := False;
  A := 0;
  For K := 1 To Length(S) Do
    If S[K] = '"' Then
    Begin
      If InQ Then
      Begin
        Inc(Q);
        If Q = N Then
        Begin
          SetQuoted := Copy(S, 1, A) + V + Copy(S, K, 255);
          Exit;
        End;
      End
      Else A := K;
      InQ := Not InQ;
    End;
End;

Function SlnRenameProject(P : LongInt; NewName, NewRel : String) : Boolean;
Var K : LongInt; S : String;
Begin
  SlnRenameProject := False;
  If SolKind = SK_SLNX Then
  Begin
    For K := 0 To Tf[SlnTf].N - 1 Do
    Begin
      S := TLine(SlnTf, K);
      If (PosI('<Project ', S) > 0) And (PosI('"' + U8(FwdSl(Prj^[P].Path)) + '"', FwdSl(S)) > 0) Then
      Begin
        TfSet(SlnTf, K, SubstI(FwdSl(S), '"' + U8(FwdSl(Prj^[P].Path)) + '"', '"' + U8(FwdSl(NewRel)) + '"'));
        SlnRenameProject := True;
      End;
    End;
    Exit;
  End;
  K := SlnProjLine(Prj^[P].Guid);
  If K < 0 Then Exit;
  S := SetQuoted(TLine(SlnTf, K), 2, U8(NewName));
  S := SetQuoted(S, 3, U8(NewRel));
  TfSet(SlnTf, K, S);
  SlnRenameProject := True;
End;

{ element de solution (dossier de solution P) }
Function SlnAddSolItem(P : LongInt; Rel : String) : Boolean;
Var K, E, J, S0 : LongInt; S : String;
Begin
  SlnAddSolItem := False;
  If SolKind = SK_SLNX Then
  Begin
    For K := 0 To Tf[SlnTf].N - 1 Do
    Begin
      S := TLine(SlnTf, K);
      If (PosI('<Folder ', S) > 0) And (PosI('"' + U8(Prj^[P].Path) + '"', S) > 0) Then
      Begin
        If PosI('/>', S) > 0 Then
        Begin
          { <Folder Name="/x/" /> -> element ouvert }
          TfSet(SlnTf, K, Subst(S, ' />', '>'));
          If TfIns(SlnTf, K + 1, LeadWs(SlnTf, K) + '  <File Path="' + XmlEsc(U8(FwdSl(Rel))) + '" />') Then ;
          If TfIns(SlnTf, K + 2, LeadWs(SlnTf, K) + '</Folder>') Then ;
        End
        Else If TfIns(SlnTf, K + 1, LeadWs(SlnTf, K) + '  <File Path="' + XmlEsc(U8(FwdSl(Rel))) + '" />') Then ;
        SlnAddSolItem := True;
        Exit;
      End;
    End;
    Exit;
  End;
  K := SlnProjLine(Prj^[P].Guid);
  If K < 0 Then Exit;
  E := SlnFind('EndProject', K);
  If E < 0 Then Exit;
  S0 := -1;
  For J := K + 1 To E - 1 Do
    If StartsWith(Trim(TLine(SlnTf, J)), 'ProjectSection(SolutionItems)') Then S0 := J;
  Rel := U8(BackSl(Rel));
  If S0 < 0 Then
  Begin
    If Not TfIns(SlnTf, E, #9'ProjectSection(SolutionItems) = preProject') Then Exit;
    If Not TfIns(SlnTf, E + 1, #9#9 + Rel + ' = ' + Rel) Then Exit;
    If Not TfIns(SlnTf, E + 2, #9'EndProjectSection') Then Exit;
  End
  Else
  Begin
    J := SlnFind('EndProjectSection', S0);
    If J < 0 Then Exit;
    If Not TfIns(SlnTf, J, #9#9 + Rel + ' = ' + Rel) Then Exit;
  End;
  SlnAddSolItem := True;
End;

Function SlnRemoveSolItem(It : LongInt) : Boolean;
Var K, E, J : LongInt; S : String;
Begin
  SlnRemoveSolItem := False;
  If SolKind = SK_SLNX Then
  Begin
    For K := Tf[SlnTf].N - 1 DownTo 0 Do
    Begin
      S := TLine(SlnTf, K);
      If (PosI('<File ', S) > 0) And (UpStr(BackSl(U8To850(XAttr(Copy(S, PosI('<File', S) + 5, 255), 'Path')))) =
         UpStr(Itm^[It].Rel)) Then
      Begin
        TfDel(SlnTf, K);
        SlnRemoveSolItem := True;
      End;
    End;
    Exit;
  End;
  K := SlnProjLine(Prj^[Itm^[It].Proj].Guid);
  If K < 0 Then Exit;
  E := SlnFind('EndProject', K);
  For J := E - 1 DownTo K + 1 Do
  Begin
    S := Trim(TLine(SlnTf, J));
    If (Pos('=', S) > 0) And (UpStr(BackSl(Disp(Trim(Copy(S, 1, Pos('=', S) - 1))))) = UpStr(Itm^[It].Rel)) Then
    Begin
      TfDel(SlnTf, J);
      SlnRemoveSolItem := True;
    End;
  End;
End;

{ dossier de solution nouveau ; rend son GUID }
Function SlnAddFolder(Name, ParentG : String) : String;
Var G : String;
Begin
  SlnAddFolder := '';
  If SolKind = SK_SLNX Then
  Begin
    If SlnFind('</Solution>', 0) < 0 Then Exit;
    If TfIns(SlnTf, SlnFind('</Solution>', 0), '  <Folder Name="/' + XmlEsc(U8(Name)) + '/" />') Then
      SlnAddFolder := 'slnx';
    Exit;
  End;
  G := NewGuid;
  If SlnAddProject(Name, Name, G_FOLDER, G, ParentG) Then SlnAddFolder := G;
End;

{ --- projets MSBuild --- }

{ evenement racine <Project> }
Function XRoot : LongInt;
Var E : LongInt;
Begin
  XRoot := -1;
  For E := 0 To NXEv - 1 Do
    If (XEv^[E].Kind = XE_START) And (XEv^[E].Depth = 0) Then
    Begin
      XRoot := E;
      Exit;
    End;
End;

{ retrait d'un niveau : blancs de la premiere ligne enfant de la racine }
Function XIndentUnit(F : LongInt) : String;
Var E : LongInt; W : String;
Begin
  XIndentUnit := '  ';
  For E := 0 To NXEv - 1 Do
    If (XEv^[E].Depth = 1) And ((XEv^[E].Kind = XE_START) Or (XEv^[E].Kind = XE_EMPTY)) Then
    Begin
      W := LeadWs(F, XEv^[E].Line);
      If W <> '' Then XIndentUnit := W;
      Exit;
    End;
End;

{ la ligne L n'a que des blancs avant la colonne C (0..) }
Function OnlyWsBefore(F, L, C : LongInt) : Boolean;
Var K : LongInt;
Begin
  OnlyWsBefore := False;
  For K := 0 To C - 1 Do
    If Not (TByte(F, L, K) In [' ', #9]) Then Exit;
  OnlyWsBefore := True;
End;

Function OnlyWsAfter(F, L, C : LongInt) : Boolean;
Var K : LongInt;
Begin
  OnlyWsAfter := False;
  For K := C + 1 To TLen(F, L) - 1 Do
    If Not (TByte(F, L, K) In [' ', #9]) Then Exit;
  OnlyWsAfter := True;
End;

{ enlever l'element E (et ses enfants) du fichier F }
Function XRemove(F, E : LongInt) : Boolean;
Var EE, L1, L2, C1, C2, K : LongInt; S : String;
Begin
  XRemove := False;
  EE := XEndOf(E);
  If EE < 0 Then Exit;
  L1 := XEv^[E].Line; C1 := XEv^[E].Col;
  L2 := XEv^[EE].EndLine; C2 := XEv^[EE].EndCol;
  If OnlyWsBefore(F, L1, C1) And OnlyWsAfter(F, L2, C2) Then
  Begin
    For K := L2 DownTo L1 Do TfDel(F, K);
    XRemove := True;
  End
  Else If (L1 = L2) And (TLen(F, L1) <= 255) Then
  Begin
    S := TLine(F, L1);
    Delete(S, C1 + 1, C2 - C1 + 1);
    TfSet(F, L1, S);
    XRemove := True;
  End
  Else EditErr := Acc('ligne trop complexe ^a modifier');
End;

{ nombre d'enfants (elements) de E }
Function XChildCount(E : LongInt) : LongInt;
Var K, N : LongInt;
Begin
  N := 0;
  For K := E + 1 To NXEv - 1 Do
  Begin
    If (XEv^[K].Kind = XE_END) And (XEv^[K].Depth = XEv^[E].Depth) Then Break;
    If (XEv^[K].Parent = E) And ((XEv^[K].Kind = XE_START) Or (XEv^[K].Kind = XE_EMPTY)) Then Inc(N);
  End;
  XChildCount := N;
End;

{ enlever un element ; son ItemGroup aussi s'il devient vide }
Function XRemoveItem(F, E : LongInt) : Boolean;
Var Par : LongInt;
Begin
  Par := XEv^[E].Parent;
  If (Par >= 0) And (UpStr(XEv^[Par].Name) = 'ITEMGROUP') And (XChildCount(Par) = 1) Then
    XRemoveItem := XRemove(F, Par)
  Else XRemoveItem := XRemove(F, E);
End;

{ ajouter une ligne d'element (<Compile Include="..." />) au groupe qui a
  deja des elements Name (ou de la meme famille), sinon dans un nouvel
  ItemGroup avant </Project> }
Function XAddItemLine(F : LongInt; Name, Line : String) : Boolean;
Var E, Best, Par, EE, R, At : LongInt; U, Ind : String;
Begin
  XAddItemLine := False;
  If Not XmlParse(F) Then Exit;
  Best := -1;
  U := UpStr(Name);
  For E := 0 To NXEv - 1 Do
    If ((XEv^[E].Kind = XE_START) Or (XEv^[E].Kind = XE_EMPTY)) And (UpStr(XEv^[E].Name) = U) Then
    Begin
      Par := XEv^[E].Parent;
      If (Par >= 0) And (UpStr(XEv^[Par].Name) = 'ITEMGROUP') And (XAttr(XEv^[Par].Attrs, 'Condition') = '') And
         (XAttr(XEv^[E].Attrs, 'Include') <> '') Then Best := E;
    End;
  If Best >= 0 Then
  Begin
    EE := XEndOf(Best);
    At := XEv^[EE].EndLine + 1;
    Ind := LeadWs(F, XEv^[Best].Line);
    XAddItemLine := TfIns(F, At, Ind + Line);
    Exit;
  End;
  R := XRoot;
  If R < 0 Then Exit;
  EE := XEndOf(R);
  If EE < 0 Then Exit;
  At := XEv^[EE].Line;
  Ind := XIndentUnit(F);
  If Not TfIns(F, At, '') Then Exit;
  If Not TfIns(F, At + 1, Ind + '<ItemGroup>') Then Exit;
  If Not TfIns(F, At + 2, Ind + Ind + Line) Then Exit;
  If Not TfIns(F, At + 3, Ind + '</ItemGroup>') Then Exit;
  XAddItemLine := True;
End;

{ nom de l'element MSBuild d'un fichier }
Function ItemTag(P : LongInt; Rel : String) : String;
Var E : String;
Begin
  E := ExtOf(Rel);
  If Prj^[P].Kind = PK_CPP Then
  Begin
    If (E = '.CPP') Or (E = '.C') Or (E = '.CC') Or (E = '.CXX') Then ItemTag := 'ClCompile'
    Else If (E = '.H') Or (E = '.HPP') Or (E = '.HXX') Or (E = '.INL') Then ItemTag := 'ClInclude'
    Else If E = '.TXT' Then ItemTag := 'Text'
    Else ItemTag := 'None';
  End
  Else
  Begin
    If E = '.CS' Then ItemTag := 'Compile' Else ItemTag := 'None';
  End;
End;

{ un fichier est-il deja inclus implicitement (style SDK) ? }
Function SdkImplicit(P : LongInt; Rel : String) : Boolean;
Begin
  SdkImplicit := (Prj^[P].Kind = PK_CSSDK) And Prj^[P].DefItems And (Copy(Rel, 1, 3) <> '..\') And
                 Not SdkExcluded(Rel, False) And ((ExtOf(Rel) <> '.CS') Or Prj^[P].DefCompile);
End;

{ chercher un element Include=Rel (ou Remove=Rel) du fichier F }
Function XFindItem(F : LongInt; Attr, Rel : String) : LongInt;
Var E : LongInt; V : String;
Begin
  XFindItem := -1;
  Rel := UpStr(BackSl(Rel));
  For E := 0 To NXEv - 1 Do
    If (XEv^[E].Kind = XE_START) Or (XEv^[E].Kind = XE_EMPTY) Then
    Begin
      V := XAttr(XEv^[E].Attrs, Attr);
      If (V <> '') And (UpStr(BackSl(Disp(V))) = Rel) Then
      Begin
        XFindItem := E;
        Exit;
      End;
    End;
End;

{ ajouter un fichier (Rel : relatif au repertoire du projet) }
Function ProjAddFile(P : LongInt; Rel : String) : Boolean;
Var F, E : LongInt; Tag : String;
Begin
  ProjAddFile := False;
  F := Prj^[P].Tf;
  If F < 0 Then Exit;
  If Not XmlParse(F) Then Exit;
  If SdkImplicit(P, Rel) Then
  Begin
    { deja inclus par **\*.cs, sauf s'il a ete retire par Remove }
    E := XFindItem(F, 'Remove', Rel);
    If E >= 0 Then ProjAddFile := XRemoveItem(F, E) Else ProjAddFile := True;
    Exit;
  End;
  If XFindItem(F, 'Include', Rel) >= 0 Then
  Begin
    ProjAddFile := True;
    Exit;
  End;
  Tag := ItemTag(P, Rel);
  If Not XAddItemLine(F, Tag, '<' + Tag + ' Include="' + XmlEsc(U8(Rel)) + '" />') Then Exit;
  { .filters du C++ : meme element, sans filtre }
  If Prj^[P].TfFilt >= 0 Then
    If XAddItemLine(Prj^[P].TfFilt, Tag, '<' + Tag + ' Include="' + XmlEsc(U8(Rel)) + '" />') Then ;
  ProjAddFile := True;
End;

{ exclure un element du projet (le fichier reste sur le disque) }
Function ProjExclude(It : LongInt) : Boolean;
Var P, F, E : LongInt; Rel, Tag : String;
Begin
  ProjExclude := False;
  P := Itm^[It].Proj;
  Rel := Itm^[It].Rel;
  F := Prj^[P].Tf;
  If F < 0 Then Exit;
  If Not XmlParse(F) Then Exit;
  E := XFindItem(F, 'Include', Rel);
  If E >= 0 Then
  Begin
    If Not XRemoveItem(F, E) Then Exit;
    If Prj^[P].TfFilt >= 0 Then
      If XmlParse(Prj^[P].TfFilt) Then
      Begin
        E := XFindItem(Prj^[P].TfFilt, 'Include', Rel);
        If E >= 0 Then If XRemoveItem(Prj^[P].TfFilt, E) Then ;
      End;
    { encore inclus implicitement ? }
    If Not (Itm^[It].Implicit Or SdkImplicit(P, Rel)) Then
    Begin
      ProjExclude := True;
      Exit;
    End;
    If Not XmlParse(F) Then Exit;
  End;
  If SdkImplicit(P, Rel) Then
  Begin
    If Itm^[It].Kind = IK_COMPILE Then Tag := 'Compile' Else Tag := 'None';
    ProjExclude := XAddItemLine(F, Tag, '<' + Tag + ' Remove="' + XmlEsc(U8(Rel)) + '" />');
    Exit;
  End;
  ProjExclude := E >= 0;
End;

{ renommer l'element (Include) ; le fichier est renomme par l'appelant }
Function ProjRenameItem(It : LongInt; NewRel : String) : Boolean;
Var P, F, E : LongInt; S, OldA, NewA : String;
Begin
  ProjRenameItem := False;
  P := Itm^[It].Proj;
  F := Prj^[P].Tf;
  If F < 0 Then Exit;
  If Not XmlParse(F) Then Exit;
  E := XFindItem(F, 'Include', Itm^[It].Rel);
  If E < 0 Then
  Begin
    { implicite : rien a changer dans le projet }
    ProjRenameItem := Itm^[It].Implicit;
    If Not Itm^[It].Implicit Then ProjRenameItem := ProjAddFile(P, NewRel);
    Exit;
  End;
  S := TLine(F, XEv^[E].Line);
  OldA := 'Include="' + XAttr(XEv^[E].Attrs, 'Include') + '"';
  NewA := 'Include="' + XmlEsc(U8(NewRel)) + '"';
  If PosI(OldA, S) = 0 Then
  Begin
    OldA := 'Include="' + XmlEsc(XAttr(XEv^[E].Attrs, 'Include')) + '"';
    If PosI(OldA, S) = 0 Then Exit;
  End;
  TfSet(F, XEv^[E].Line, SubstI(S, OldA, NewA));
  If Prj^[P].TfFilt >= 0 Then
    For E := 0 To Tf[Prj^[P].TfFilt].N - 1 Do
    Begin
      S := TLine(Prj^[P].TfFilt, E);
      If PosI(OldA, S) > 0 Then TfSet(Prj^[P].TfFilt, E, SubstI(S, OldA, NewA));
    End;
  ProjRenameItem := True;
End;

{ reference de projet P -> Q }
Function ProjAddRef(P, Q : LongInt) : Boolean;
Var Rel : String; F : LongInt;
Begin
  ProjAddRef := False;
  F := Prj^[P].Tf;
  If F < 0 Then Exit;
  Rel := RelPath(Prj^[P].Dir, Prj^[Q].Full);
  If Not XAddItemLine(F, 'ProjectReference', '<ProjectReference Include="' + XmlEsc(U8(Rel)) + '" />') Then Exit;
  ProjAddRef := True;
End;

Function ProjRemoveRef(R : LongInt) : Boolean;
Var P, F, E : LongInt; Tag : String;
Begin
  ProjRemoveRef := False;
  P := Refs^[R].Proj;
  F := Prj^[P].Tf;
  If F < 0 Then Exit;
  If Not XmlParse(F) Then Exit;
  Case Refs^[R].Kind Of
    RF_PROJ : Tag := 'PROJECTREFERENCE';
    RF_PKG : Tag := 'PACKAGEREFERENCE';
    RF_ASM : Tag := 'REFERENCE';
  Else Exit;
  End;
  For E := 0 To NXEv - 1 Do
    If ((XEv^[E].Kind = XE_START) Or (XEv^[E].Kind = XE_EMPTY)) And (UpStr(XEv^[E].Name) = Tag) Then
      If ((Refs^[R].Kind = RF_PROJ) And (UpStr(JoinPath(Prj^[P].Dir, Disp(XAttr(XEv^[E].Attrs, 'Include')))) = UpStr(Refs^[R].Path))) Or
         ((Refs^[R].Kind <> RF_PROJ) And (PosI(Refs^[R].Name, XAttr(XEv^[E].Attrs, 'Include')) = 1)) Then
      Begin
        ProjRemoveRef := XRemoveItem(F, E);
        Exit;
      End;
End;

Function ProjAddPackage(P : LongInt; Name, Ver : String) : Boolean;
Var F : LongInt;
Begin
  ProjAddPackage := False;
  F := Prj^[P].Tf;
  If F < 0 Then Exit;
  ProjAddPackage := XAddItemLine(F, 'PackageReference', '<PackageReference Include="' + XmlEsc(Name) +
    '" Version="' + XmlEsc(Ver) + '" />');
End;

{ changer une propriete (PropertyGroup sans condition) ; V = '' : l'enlever.
  All : toutes les occurrences (ConfigurationType du C++) }
Function ProjSetProp(P : LongInt; Name, V : String; All : Boolean) : Boolean;
Var F, E, Par, First, K, R : LongInt; Done : Boolean; S, Ind : String;
Begin
  ProjSetProp := False;
  F := Prj^[P].Tf;
  If F < 0 Then Exit;
  If Not XmlParse(F) Then Exit;
  Done := False;
  First := -1;
  For E := NXEv - 1 DownTo 0 Do
  Begin
    If (XEv^[E].Kind <> XE_START) And (XEv^[E].Kind <> XE_EMPTY) Then Continue;
    Par := XEv^[E].Parent;
    If (Par < 0) Or (UpStr(XEv^[Par].Name) <> 'PROPERTYGROUP') Then Continue;
    If (XAttr(XEv^[Par].Attrs, 'Condition') = '') And (XAttr(XEv^[Par].Attrs, 'Label') = '') Then First := Par;
    If UpStr(XEv^[E].Name) <> UpStr(Name) Then Continue;
    If (XAttr(XEv^[Par].Attrs, 'Condition') <> '') And Not All Then Continue;
    If V = '' Then
    Begin
      If XRemove(F, E) Then Done := True;
    End
    Else
    Begin
      K := XEndOf(E);
      If (K < 0) Or (XEv^[E].Line <> XEv^[K].EndLine) Then Continue;
      Ind := LeadWs(F, XEv^[E].Line);
      If OnlyWsBefore(F, XEv^[E].Line, XEv^[E].Col) And OnlyWsAfter(F, XEv^[E].Line, XEv^[K].EndCol) Then
      Begin
        TfSet(F, XEv^[E].Line, Ind + '<' + XEv^[E].Name + '>' + XmlEsc(U8(V)) + '</' + XEv^[E].Name + '>');
        Done := True;
      End;
    End;
    If Done And Not All Then Break;
  End;
  If (Not Done) And (V <> '') Then
  Begin
    If First < 0 Then
    Begin
      { pas de PropertyGroup sans condition : en creer un au debut }
      R := XRoot;
      If R < 0 Then Exit;
      Ind := XIndentUnit(F);
      K := XEv^[R].EndLine + 1;
      If Not TfIns(F, K, '') Then Exit;
      If Not TfIns(F, K + 1, Ind + '<PropertyGroup>') Then Exit;
      If Not TfIns(F, K + 2, Ind + Ind + '<' + Name + '>' + XmlEsc(U8(V)) + '</' + Name + '>') Then Exit;
      If Not TfIns(F, K + 3, Ind + '</PropertyGroup>') Then Exit;
      ProjSetProp := True;
      Exit;
    End;
    Ind := XIndentUnit(F);
    S := LeadWs(F, XEv^[First].Line) + Ind + '<' + Name + '>' + XmlEsc(U8(V)) + '</' + Name + '>';
    { a la fin du groupe }
    K := XEndOf(First);
    If K < 0 Then Exit;
    If Not TfIns(F, XEv^[K].Line, S) Then Exit;
    Done := True;
  End;
  ProjSetProp := Done Or (V = '');
End;

{ --- nouveaux projets et nouvelles solutions --- }

Const
  TP_CSCON = 0; TP_CSLIB = 1; TP_CPPCON = 2; TP_EMPTY = 3;
  NTPL = 4;

Function TplName(T : LongInt) : String;
Begin
  Case T Of
    TP_CSCON : TplName := 'Application console (Zero C#)';
    TP_CSLIB : TplName := Acc('Biblioth^gque de classes (Zero C#)');
    TP_CPPCON : TplName := 'Application console C++ (CPPC)';
  Else TplName := 'Solution vide';
  End;
End;

Function TplDesc(T : LongInt) : String;
Begin
  Case T Of
    TP_CSCON : TplDesc := Acc('Projet .csproj (style SDK, net8.0) et Program.cs, g^en^er^e par Zero C# (CSC).');
    TP_CSLIB : TplDesc := Acc('Projet de biblioth^gque .csproj et Class1.cs, compil^e avec les projets qui la r^ef^erencent.');
    TP_CPPCON : TplDesc := Acc('Projet .vcxproj (v143) et fichier .cpp avec main(), g^en^er^e par CPPC.');
  Else TplDesc := Acc('Fichier .sln sans projet.');
  End;
End;

{ nom propre pour un identificateur (espace de noms) }
Function IdentOf(S : String) : String;
Var K : LongInt; R : String;
Begin
  R := '';
  For K := 1 To Length(S) Do
    If IsIdCh(S[K]) Or (S[K] = '.') Then R := R + S[K]
    Else R := R + '_';
  If (R = '') Or IsDigit(R[1]) Then R := '_' + R;
  IdentOf := R;
End;

{ ecrire un projet C# (style SDK de Visual Studio 2022) et son source }
Function WriteCsProject(Dir, Name : String; Lib : Boolean) : Boolean;
Begin
  WriteCsProject := False;
  If Not MakeDirs(Dir) Then
  Begin
    EditErr := 'impossible de cr' + Chr(130) + 'er ' + Dir;
    Exit;
  End;
  If Not OutOpen(AddSl(Dir) + Name + '.csproj', False, True) Then Exit;
  OutLn('<Project Sdk="Microsoft.NET.Sdk">');
  OutLn('');
  OutLn('  <PropertyGroup>');
  If Not Lib Then OutLn('    <OutputType>Exe</OutputType>');
  OutLn('    <TargetFramework>net8.0</TargetFramework>');
  OutLn('    <ImplicitUsings>enable</ImplicitUsings>');
  OutLn('    <Nullable>enable</Nullable>');
  OutLn('  </PropertyGroup>');
  OutLn('');
  OutLn('</Project>');
  If Not OutClose Then Exit;
  If Lib Then
  Begin
    If Not OutOpen(AddSl(Dir) + 'Class1.cs', True, True) Then Exit;
    OutLn('namespace ' + U8(IdentOf(Name)));
    OutLn('{');
    OutLn('    public class Class1');
    OutLn('    {');
    OutLn('');
    OutLn('    }');
    OutLn('}');
  End
  Else
  Begin
    If Not OutOpen(AddSl(Dir) + 'Program.cs', True, True) Then Exit;
    OutLn('// See https://aka.ms/new-console-template for more information');
    OutLn('Console.WriteLine("Hello, World!");');
  End;
  WriteCsProject := OutClose;
End;

{ projet C++ d'un dossier sans solution (demande 323) : CppFromList
  vrai -> les sources sont les fichiers .c/.cpp/.h de TmpL (pas de
  NOM.cpp ecrit), type CppConfType (Application ou StaticLibrary) }
Var
  CppFromList : Boolean;
  CppConfType : String[20];

Function IsCppSrc(E : String) : Boolean;
Begin
  IsCppSrc := (E = '.C') Or (E = '.CPP') Or (E = '.CC') Or (E = '.CXX');
End;

Function IsCppHdr(E : String) : Boolean;
Begin
  IsCppHdr := (E = '.H') Or (E = '.HPP') Or (E = '.HXX') Or (E = '.HH');
End;

{ ClCompile et ClInclude de TmpL (avec Filtre : pour le .filters) }
Procedure CppListItems(Filtre : Boolean);
Var K : LongInt; E : String;
Begin
  For K := 0 To NTmp - 1 Do
  Begin
    E := UpStr(ExtOf(TmpL^[K]));
    If IsCppSrc(E) Then
    Begin
      If Filtre Then
      Begin
        OutLn('    <ClCompile Include="' + XmlEsc(U8(TmpL^[K])) + '">');
        OutLn('      <Filter>Fichiers sources</Filter>');
        OutLn('    </ClCompile>');
      End
      Else OutLn('    <ClCompile Include="' + XmlEsc(U8(TmpL^[K])) + '" />');
    End
    Else If IsCppHdr(E) Then
    Begin
      If Filtre Then
      Begin
        OutLn('    <ClInclude Include="' + XmlEsc(U8(TmpL^[K])) + '">');
        OutLn('      <Filter>Fichiers d''en-t' + U8(Chr(136)) + 'te</Filter>');
        OutLn('    </ClInclude>');
      End
      Else OutLn('    <ClInclude Include="' + XmlEsc(U8(TmpL^[K])) + '" />');
    End;
  End;
End;

{ projet C++ (Visual Studio 2022, v143) }
Function WriteCppProject(Dir, Name, Guid : String) : Boolean;
Var K : LongInt; C, Pl : String;
Begin
  WriteCppProject := False;
  If Not MakeDirs(Dir) Then
  Begin
    EditErr := 'impossible de cr' + Chr(130) + 'er ' + Dir;
    Exit;
  End;
  If Not OutOpen(AddSl(Dir) + Name + '.vcxproj', True, True) Then Exit;
  OutLn('<?xml version="1.0" encoding="utf-8"?>');
  OutLn('<Project DefaultTargets="Build" xmlns="http://schemas.microsoft.com/developer/msbuild/2003">');
  OutLn('  <ItemGroup Label="ProjectConfigurations">');
  For K := 0 To 3 Do
  Begin
    If K < 2 Then C := 'Debug' Else C := 'Release';
    If Odd(K) Then Pl := 'x64' Else Pl := 'Win32';
    OutLn('    <ProjectConfiguration Include="' + C + '|' + Pl + '">');
    OutLn('      <Configuration>' + C + '</Configuration>');
    OutLn('      <Platform>' + Pl + '</Platform>');
    OutLn('    </ProjectConfiguration>');
  End;
  OutLn('  </ItemGroup>');
  OutLn('  <PropertyGroup Label="Globals">');
  OutLn('    <VCProjectVersion>17.0</VCProjectVersion>');
  OutLn('    <Keyword>Win32Proj</Keyword>');
  OutLn('    <ProjectGuid>' + LoStr(Guid) + '</ProjectGuid>');
  OutLn('    <RootNamespace>' + U8(IdentOf(Name)) + '</RootNamespace>');
  OutLn('    <WindowsTargetPlatformVersion>10.0</WindowsTargetPlatformVersion>');
  OutLn('  </PropertyGroup>');
  OutLn('  <Import Project="$(VCTargetsPath)\Microsoft.Cpp.Default.props" />');
  For K := 0 To 3 Do
  Begin
    If K < 2 Then C := 'Debug' Else C := 'Release';
    If Odd(K) Then Pl := 'x64' Else Pl := 'Win32';
    OutLn('  <PropertyGroup Condition="''$(Configuration)|$(Platform)''==''' + C + '|' + Pl + '''" Label="Configuration">');
    If CppFromList Then OutLn('    <ConfigurationType>' + CppConfType + '</ConfigurationType>')
    Else OutLn('    <ConfigurationType>Application</ConfigurationType>');
    If K < 2 Then OutLn('    <UseDebugLibraries>true</UseDebugLibraries>')
    Else OutLn('    <UseDebugLibraries>false</UseDebugLibraries>');
    OutLn('    <PlatformToolset>v143</PlatformToolset>');
    If K >= 2 Then OutLn('    <WholeProgramOptimization>true</WholeProgramOptimization>');
    OutLn('    <CharacterSet>Unicode</CharacterSet>');
    OutLn('  </PropertyGroup>');
  End;
  OutLn('  <Import Project="$(VCTargetsPath)\Microsoft.Cpp.props" />');
  For K := 0 To 3 Do
  Begin
    If K < 2 Then C := 'Debug' Else C := 'Release';
    If Odd(K) Then Pl := 'x64' Else Pl := 'Win32';
    OutLn('  <ItemDefinitionGroup Condition="''$(Configuration)|$(Platform)''==''' + C + '|' + Pl + '''">');
    OutLn('    <ClCompile>');
    OutLn('      <WarningLevel>Level3</WarningLevel>');
    OutLn('      <SDLCheck>true</SDLCheck>');
    If K < 2 Then OutLn('      <PreprocessorDefinitions>_DEBUG;_CONSOLE;%(PreprocessorDefinitions)</PreprocessorDefinitions>')
    Else OutLn('      <PreprocessorDefinitions>NDEBUG;_CONSOLE;%(PreprocessorDefinitions)</PreprocessorDefinitions>');
    OutLn('      <ConformanceMode>true</ConformanceMode>');
    OutLn('    </ClCompile>');
    OutLn('    <Link>');
    OutLn('      <SubSystem>Console</SubSystem>');
    OutLn('      <GenerateDebugInformation>true</GenerateDebugInformation>');
    OutLn('    </Link>');
    OutLn('  </ItemDefinitionGroup>');
  End;
  OutLn('  <ItemGroup>');
  If CppFromList Then CppListItems(False)
  Else OutLn('    <ClCompile Include="' + XmlEsc(U8(Name)) + '.cpp" />');
  OutLn('  </ItemGroup>');
  OutLn('  <Import Project="$(VCTargetsPath)\Microsoft.Cpp.targets" />');
  OutLn('  <ImportGroup Label="ExtensionTargets">');
  OutLn('  </ImportGroup>');
  OutLn('</Project>');
  If Not OutClose Then Exit;
  { .filters }
  If Not OutOpen(AddSl(Dir) + Name + '.vcxproj.filters', True, True) Then Exit;
  OutLn('<?xml version="1.0" encoding="utf-8"?>');
  OutLn('<Project ToolsVersion="4.0" xmlns="http://schemas.microsoft.com/developer/msbuild/2003">');
  OutLn('  <ItemGroup>');
  OutLn('    <Filter Include="Fichiers sources">');
  OutLn('      <UniqueIdentifier>{4FC737F1-C7A5-4376-A066-2A32D752A2FF}</UniqueIdentifier>');
  OutLn('      <Extensions>cpp;c;cc;cxx;c++;cppm;ixx;def;odl;idl;hpj;bat;asm;asmx</Extensions>');
  OutLn('    </Filter>');
  OutLn('    <Filter Include="Fichiers d''en-t' + U8(Chr(136)) + 'te">');
  OutLn('      <UniqueIdentifier>{93995380-89BD-4b04-88EB-625FBE52EBFB}</UniqueIdentifier>');
  OutLn('      <Extensions>h;hh;hpp;hxx;h++;hm;inl;inc;ipp;xsd</Extensions>');
  OutLn('    </Filter>');
  OutLn('  </ItemGroup>');
  OutLn('  <ItemGroup>');
  If CppFromList Then CppListItems(True)
  Else
  Begin
    OutLn('    <ClCompile Include="' + XmlEsc(U8(Name)) + '.cpp">');
    OutLn('      <Filter>Fichiers sources</Filter>');
    OutLn('    </ClCompile>');
  End;
  OutLn('  </ItemGroup>');
  OutLn('</Project>');
  If Not OutClose Then Exit;
  If CppFromList Then
  Begin
    WriteCppProject := True;
    Exit;
  End;
  If Not OutOpen(AddSl(Dir) + Name + '.cpp', True, True) Then Exit;
  OutLn('// ' + U8(Name) + '.cpp : ce fichier contient la fonction ''main''. L''ex' + U8(Chr(130)) +
        'cution du programme commence et se termine ' + U8(Chr(133)) + ' cet endroit.');
  OutLn('//');
  OutLn('');
  OutLn('#include <iostream>');
  OutLn('');
  OutLn('int main()');
  OutLn('{');
  OutLn('    std::cout << "Hello World!\n";');
  OutLn('}');
  WriteCppProject := OutClose;
End;

{ solution vide (Visual Studio 2022) }
Function WriteEmptySln(Path : String) : Boolean;
Begin
  WriteEmptySln := False;
  If Not MakeDirs(DirOf(Path)) Then Exit;
  If Not OutOpen(Path, True, True) Then Exit;
  OutLn('');
  OutLn('Microsoft Visual Studio Solution File, Format Version 12.00');
  OutLn('# Visual Studio Version 17');
  OutLn('VisualStudioVersion = 17.8.34330.188');
  OutLn('MinimumVisualStudioVersion = 10.0.40219.1');
  OutLn('Global');
  OutLn(#9'GlobalSection(SolutionProperties) = preSolution');
  OutLn(#9#9'HideSolutionNode = FALSE');
  OutLn(#9'EndGlobalSection');
  OutLn(#9'GlobalSection(ExtensibilityGlobals) = postSolution');
  OutLn(#9#9'SolutionGuid = ' + NewGuid);
  OutLn(#9'EndGlobalSection');
  OutLn('EndGlobal');
  WriteEmptySln := OutClose;
End;

{ creer un projet d'un modele dans Dir (repertoire du projet) ;
  Guid recoit son GUID ; rend le chemin du fichier projet ('' : echec) }
Function CreateProject(T : LongInt; Dir, Name : String; Var Guid, TypeG : String) : String;
Begin
  CreateProject := '';
  Guid := NewGuid;
  Case T Of
    TP_CSCON, TP_CSLIB :
      Begin
        TypeG := G_CSSDK;
        If WriteCsProject(Dir, Name, T = TP_CSLIB) Then CreateProject := AddSl(Dir) + Name + '.csproj';
      End;
    TP_CPPCON :
      Begin
        TypeG := G_CPP;
        If WriteCppProject(Dir, Name, Guid) Then CreateProject := AddSl(Dir) + Name + '.vcxproj';
      End;
  End;
End;

{ enregistrer les fichiers modifies de la solution }
Function SaveModel : Boolean;
Var K : LongInt; Ok : Boolean;
Begin
  Ok := True;
  For K := 0 To MAXTF - 1 Do
    If Tf[K].Used And Tf[K].Dirty Then
      If Not SaveTxt(K) Then
      Begin
        Ok := False;
        EditErr := StoreErr;
      End;
  SaveModel := Ok;
End;

{ --- nouvel element (Ajouter -> Nouvel element) --- }
Const
  IT_CLASS = 0; IT_IFACE = 1; IT_CPP = 2; IT_H = 3; IT_TXT = 4; IT_XML = 5; IT_JSON = 6; IT_MD = 7;
  NITPL = 8;

Function ItplName(T : LongInt) : String;
Begin
  Case T Of
    IT_CLASS : ItplName := 'Classe (C#)';
    IT_IFACE : ItplName := 'Interface (C#)';
    IT_CPP : ItplName := 'Fichier C++ (.cpp)';
    IT_H : ItplName := Acc('Fichier d''en-t^xte (.h)');
    IT_TXT : ItplName := 'Fichier texte (.txt)';
    IT_XML : ItplName := 'Fichier XML (.xml)';
    IT_JSON : ItplName := 'Fichier JSON (.json)';
  Else ItplName := 'Fichier Markdown (.md)';
  End;
End;

Function ItplExt(T : LongInt) : String;
Begin
  Case T Of
    IT_CLASS, IT_IFACE : ItplExt := '.cs';
    IT_CPP : ItplExt := '.cpp';
    IT_H : ItplExt := '.h';
    IT_TXT : ItplExt := '.txt';
    IT_XML : ItplExt := '.xml';
    IT_JSON : ItplExt := '.json';
  Else ItplExt := '.md';
  End;
End;

{ ecrire le fichier d'un nouvel element ; Ns : espace de noms }
Function WriteNewItem(T : LongInt; Path, Ns : String) : Boolean;
Var N : String;
Begin
  WriteNewItem := False;
  N := IdentOf(BaseOf(Path));
  If Not MakeDirs(DirOf(Path)) Then Exit;
  If Not OutOpen(Path, T In [IT_CLASS, IT_IFACE, IT_CPP, IT_H], True) Then Exit;
  Case T Of
    IT_CLASS, IT_IFACE :
      Begin
        OutLn('using System;');
        OutLn('using System.Collections.Generic;');
        OutLn('using System.Linq;');
        OutLn('using System.Text;');
        OutLn('');
        OutLn('namespace ' + U8(IdentOf(Ns)));
        OutLn('{');
        If T = IT_CLASS Then OutLn('    internal class ' + U8(N)) Else OutLn('    internal interface ' + U8(N));
        OutLn('    {');
        OutLn('    }');
        OutLn('}');
      End;
    IT_CPP :
      Begin
        OutLn('#include <stdio.h>');
        OutLn('');
      End;
    IT_H :
      Begin
        OutLn('#pragma once');
        OutLn('');
      End;
    IT_XML : OutLn('<?xml version="1.0" encoding="utf-8" ?>');
    IT_JSON :
      Begin
        OutLn('{');
        OutLn('}');
      End;
    IT_MD : OutLn('# ' + U8(BaseOf(Path)));
  End;
  WriteNewItem := OutClose;
End;

{ ==================================================================== }
{ Lignes de commande de CSC, CPPC et GIT ; lecture de leurs sorties     }
{ ==================================================================== }

Var
  CscPath, CppcPath, GitPath : String; { programmes (Outils -> Options) }
  BuildExe : String;                   { executable que produira la commande }
  BuildNote : String;                  { remarque (bibliotheque verifiee...) }
  { arguments un par un (fichier de reponse de CSC) et repertoire ou
    l'outil sera lance (chemins relatifs, plus courts : le noyau limite
    une ligne de commande a 255 caracteres) }
  ArgL : Array[0..MAXARGL - 1] Of String;
  ArgNL : LongInt;
  ArgDir : String;

Procedure ArgBegin(Prog : String);
Var K : LongInt;
Begin
  ArgNL := 0;
  ArgDir := '';
  For K := 1 To Length(Prog) Do ArgBuf[K - 1] := Ord(Prog[K]);
  ArgBuf[Length(Prog)] := 0;
  ArgStart0 := Length(Prog) + 1;
  ArgLen := ArgStart0;
  ArgBuf[ArgLen] := 0;
  ArgBuf[ArgLen + 1] := 0;
End;

Procedure ArgAdd(S : String);
Var K : LongInt;
Begin
  If S = '' Then Exit;
  If ArgNL < MAXARGL Then
  Begin
    ArgL[ArgNL] := S;
    Inc(ArgNL);
  End;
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

{ argument entre guillemets s'il contient un blanc (tout l'argument :
  le runtime ne reconnait un guillemet qu'au debut d'un argument) }
Procedure ArgAddQ(S : String);
Begin
  ArgAdd(QuoteArg(S));
End;

{ chemin d'un fichier pour la ligne de commande : relatif au repertoire
  de l'outil (ArgDir) quand c'est plus court }
Function ArgPath(F : String) : String;
Var R : String;
Begin
  ArgPath := F;
  If ArgDir = '' Then Exit;
  R := RelPath(ArgDir, F);
  If (R <> '') And (Length(R) < Length(F)) And (Pos(':', R) = 0) Then ArgPath := R;
End;

{ longueur de la ligne de commande (sans le programme) }
Function ArgSize : LongInt;
Begin
  ArgSize := ArgLen - ArgStart0;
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

{ morceau K (0..) de 200 caracteres des arguments ('' a la fin) }
Function ArgPart(N : LongInt) : String;
Var S : String; K : LongInt;
Begin
  S := '';
  K := ArgStart0 + N * 200;
  While (K < ArgLen) And (Length(S) < 200) Do
  Begin
    S := S + Chr(ArgBuf[K]);
    Inc(K);
  End;
  ArgPart := S;
End;

{ les arguments contiennent-ils T ? }
Function ArgHas(T : String) : Boolean;
Var K, J : LongInt; Ok : Boolean;
Begin
  ArgHas := False;
  For K := ArgStart0 To ArgLen - Length(T) Do
  Begin
    Ok := True;
    For J := 1 To Length(T) Do
      If Chr(ArgBuf[K + J - 1]) <> T[J] Then
      Begin
        Ok := False;
        Break;
      End;
    If Ok Then
    Begin
      ArgHas := True;
      Exit;
    End;
  End;
End;

{ definitions d'un projet pour la configuration active }
Function ProjDefs(P : LongInt) : String;
Var D, X : String;
Begin
  D := Prj^[P].Defs;
  If UpStr(CurCfg) = 'RELEASE' Then X := Prj^[P].DefsRel Else X := Prj^[P].DefsDbg;
  If X <> '' Then
  Begin
    If D <> '' Then D := D + ';';
    D := D + X;
  End;
  ProjDefs := D;
End;

{ ajouter les noms de Add a la liste D (sans doublon, ";") }
Function AddDefs(D, Add : String) : String;
Var K : LongInt; One : String;
Begin
  Add := Add + ';';
  While Add <> '' Do
  Begin
    K := Pos(';', Add);
    One := Trim(Copy(Add, 1, K - 1));
    Delete(Add, 1, K);
    If One = '' Then Continue;
    If Pos(';' + UpStr(One) + ';', ';' + UpStr(D) + ';') > 0 Then Continue;
    If D <> '' Then D := D + ';';
    D := D + One;
  End;
  AddDefs := D;
End;

Function PlatArg(T : LongInt) : String;
Begin
  Case T Of
    TG_WIN : PlatArg := 'win32';
    TG_DOS : PlatArg := 'dos';
  Else PlatArg := 'os2';
  End;
End;

{ ligne de commande de Zero C# pour le projet P (dans ArgBuf) ; Syntax :
  verification seule (bibliotheque de classes : Zero C# ne produit que des
  .EXE, la bibliotheque est verifiee avec un Main de verification et
  compilee avec les projets qui la referencent) ; Stub : fichier du Main
  de verification ('' si aucun).
  Demande 325 : Zero C# produit maintenant des bibliotheques
  (/target:library, PE ou module LX) : une bibliotheque sans Stub donne
  bin\Debug\NOM.dll ; la verification par un Main (Stub) ne reste que pour
  la cible DOS, ou /target:library est refuse (CS9020). Les pages
  ASP.NET du projet (.aspx, .ascx, .master) sont passees a Zero C#, qui
  en tire les champs des controles des classes partielles (modele
  CodeFile) ; sans elles, les controles des pages seraient inconnus. }
Function CscPage(E : String) : Boolean;
Begin
  CscPage := (E = '.ASPX') Or (E = '.ASCX') Or (E = '.MASTER');
End;

Function LibFileOf(P : LongInt) : String;
Var S : String;
Begin
  S := OutFileOf(P);
  LibFileOf := Copy(S, 1, Length(S) - 4) + '.dll';
End;

Function CscArgs(P : LongInt; Stub : String) : Boolean;
Var L : Array[0..MAXPRJ - 1] Of LongInt; N, K, J, Q : LongInt; D, F : String; Lib, LibOut : Boolean;
Begin
  CscArgs := False;
  Lib := Not IsExeProj(P);
  LibOut := Lib And (Stub = '') And (TargetOf(CurPlat) <> TG_DOS);
  ArgBegin(CscPath);
  ArgDir := Prj^[P].Dir;
  ArgAdd('/nologo');
  ArgAdd('/prg');
  ArgAdd('/fullpaths');
  ArgAdd('/errorlimit:100');
  ArgAdd('/platform:' + PlatArg(TargetOf(CurPlat)));
  If LibOut Then
  Begin
    ArgAdd('/target:library');
    BuildExe := LibFileOf(P);
    ArgAddQ('/out:' + ArgPath(BuildExe));
  End
  Else If Lib Then
  Begin
    ArgAdd('/syntaxonly');
    BuildExe := '';
  End
  Else
  Begin
    BuildExe := OutFileOf(P);
    ArgAddQ('/out:' + ArgPath(BuildExe));
  End;
  If UpStr(CurCfg) = 'RELEASE' Then
  Begin
    ArgAdd('/optimize+');
    D := 'TRACE';
  End
  Else
  Begin
    ArgAdd('/debug+');
    D := 'DEBUG;TRACE';
  End;
  D := AddDefs(D, ProjDefs(P));
  ArgAddQ('/define:' + D);
  If Prj^[P].StartObj <> '' Then ArgAdd('/main:' + Prj^[P].StartObj);
  { sources : les bibliotheques referencees, puis le projet }
  N := CsClosure(P, L);
  For K := 0 To N - 1 Do
  Begin
    Q := L[K];
    For J := 0 To NItm - 1 Do
      If (Itm^[J].Proj = Q) And ((Itm^[J].Kind = IK_COMPILE) Or
         ((Itm^[J].Kind = IK_NONE) And CscPage(ExtOf(Itm^[J].Rel)))) Then
      Begin
        F := ItemFull(J);
        ArgAddQ(ArgPath(F));
      End;
  End;
  If Stub <> '' Then ArgAddQ(ArgPath(Stub));
  CscArgs := True;
End;

{ fichier de reponse de Zero C# pour le projet P }
Function RspFile(P : LongInt) : String;
Begin
  RspFile := ObjDirOf(P) + Copy(UpStr(BaseOf(Prj^[P].Full)), 1, 8) + '.RSP';
End;

{ ecrire les arguments dans le fichier de reponse et les remplacer par
  @fichier }
Function WriteRsp(P : LongInt) : Boolean;
Var F : Text; K, N : LongInt; R : String;
Begin
  WriteRsp := False;
  R := RspFile(P);
  If Not MakeDirs(DirOf(R)) Then Exit;
  Assign(F, HostPath(R));
  Rewrite(F);
  If IOResult <> 0 Then Exit;
  WriteLn(F, '# Vitrine Studio : arguments de Zero C# pour ', Prj^[P].Name);
  N := ArgNL;
  For K := 0 To N - 1 Do WriteLn(F, ArgL[K]);
  Close(F);
  If IOResult <> 0 Then Exit;
  ArgBegin(CscPath);
  ArgDir := Prj^[P].Dir;
  ArgAddQ('@' + ArgPath(R));
  WriteRsp := True;
End;

{ ligne de commande de CPPC pour le projet C++ P }
Function CppcArgs(P : LongInt) : Boolean;
Var K, T, J : LongInt; D, One, Inc0, E : String; N : LongInt;
Begin
  CppcArgs := False;
  T := TargetOf(CurPlat);
  ArgBegin(CppcPath);
  ArgDir := Prj^[P].Dir;
  ArgAdd('/NOLOGO');
  ArgAdd('/PRG');
  ArgAdd('/FULLPATHS');
  ArgAdd('/ERRLIMIT:100');
  Case T Of
    TG_WIN : ArgAdd('/T:WIN');
    TG_DOS : ArgAdd('/T:DOS');
  Else ArgAdd('/T:OS2');
  End;
  BuildExe := OutFileOf(P);
  ArgAddQ('/O:' + ArgPath(BuildExe));
  If UpStr(CurCfg) = 'RELEASE' Then D := 'NDEBUG' Else D := '_DEBUG';
  D := AddDefs(D, ProjDefs(P));
  { WIN32 et _WINDOWS seulement pour la plateforme Windows }
  D := D + ';';
  While D <> '' Do
  Begin
    K := Pos(';', D);
    One := Trim(Copy(D, 1, K - 1));
    Delete(D, 1, K);
    If One = '' Then Continue;
    If (T <> TG_WIN) And ((UpStr(One) = 'WIN32') Or (UpStr(One) = '_WINDOWS')) Then Continue;
    ArgAddQ('/D:' + One);
  End;
  { repertoires d'inclusion (relatifs au projet) }
  Inc0 := Prj^[P].IncDirs + ';';
  While Inc0 <> '' Do
  Begin
    K := Pos(';', Inc0);
    One := Trim(Copy(Inc0, 1, K - 1));
    Delete(Inc0, 1, K);
    If One = '' Then Continue;
    ArgAddQ('/I:' + ArgPath(JoinPath(Prj^[P].Dir, One)));
  End;
  N := 0;
  For J := 0 To NItm - 1 Do
    If (Itm^[J].Proj = P) And (Itm^[J].Kind = IK_COMPILE) Then
    Begin
      E := ExtOf(Itm^[J].Rel);
      If (E = '.CPP') Or (E = '.C') Or (E = '.CC') Or (E = '.CXX') Then
      Begin
        ArgAddQ(ArgPath(ItemFull(J)));
        Inc(N);
      End;
    End;
  CppcArgs := N > 0;
  If N = 0 Then BuildNote := Acc('aucun fichier .cpp ^a compiler');
End;

{ --- lignes de diagnostic ---
  CSC  : C:\X\A.CS(12,5): erreur CS1002: ; attendu
         C:\X\A.CS(3,9): avertissement CS0168: ...
         CSC: erreur CS2001: Fichier source introuvable
  CPPC : C:\X\MAIN.CPP(4,5): erreur: ...
         CPPC: erreur: ... }

Type
  TDiag = Record
    Kind : LongInt;                    { MK_ERR, MK_WARN, MK_INFO }
    FileN : String;
    Line, Col : LongInt;
    Code : String[12];
    Msg : String;
  End;

Function ParseDiag(S : String; Var D : TDiag) : Boolean;
Var K, P1, P2, C1 : LongInt; Head, Rest, W : String;
Begin
  ParseDiag := False;
  D.Kind := MK_INFO; D.FileN := ''; D.Line := 0; D.Col := 0; D.Code := ''; D.Msg := '';
  S := TrimR(S);
  K := Pos(': erreur', S);
  P1 := Pos(': avertissement', S);
  If (K = 0) Or ((P1 > 0) And (P1 < K)) Then K := P1;
  If K = 0 Then Exit;
  Head := Copy(S, 1, K - 1);
  Rest := Copy(S, K + 2, 255);
  { genre et code : "erreur CS1002:" ou "erreur:" }
  If StartsWith(Rest, 'erreur') Then
  Begin
    D.Kind := MK_ERR;
    Delete(Rest, 1, 6);
  End
  Else
  Begin
    D.Kind := MK_WARN;
    Delete(Rest, 1, 13);
  End;
  If (Rest <> '') And (Rest[1] = ' ') Then
  Begin
    C1 := Pos(':', Rest);
    If C1 = 0 Then Exit;
    W := Trim(Copy(Rest, 1, C1 - 1));
    If (Pos(' ', W) > 0) Or (Length(W) > 12) Then Exit;
    D.Code := W;
    Rest := Copy(Rest, C1 + 1, 255);
  End
  Else If (Rest <> '') And (Rest[1] = ':') Then Rest := Copy(Rest, 2, 255)
  Else Exit;
  D.Msg := Trim(Rest);
  { position : fichier(ligne,colonne) }
  If (Head <> '') And (Head[Length(Head)] = ')') Then
  Begin
    P2 := Length(Head);
    P1 := P2;
    While (P1 > 0) And (Head[P1] <> '(') Do Dec(P1);
    If P1 > 1 Then
    Begin
      W := Copy(Head, P1 + 1, P2 - P1 - 1);
      C1 := Pos(',', W);
      If C1 > 0 Then
      Begin
        D.Line := IVal(Copy(W, 1, C1 - 1));
        D.Col := IVal(Copy(W, C1 + 1, 10));
      End
      Else D.Line := IVal(W);
      D.FileN := Copy(Head, 1, P1 - 1);
    End;
  End
  Else If (UpStr(Head) <> 'CSC') And (UpStr(Head) <> 'CPPC') Then D.FileN := Head;
  ParseDiag := True;
End;

{ bilan de CSC ou de CPPC ? 1 reussi, 2 echoue, 0 autre }
Function IsSummary(S : String) : LongInt;
Begin
  IsSummary := 0;
  If StartsWith(S, 'Compilation r') Then IsSummary := 1
  Else If StartsWith(S, 'Compilation ' + Chr(130) + 'chou') Or StartsWith(S, 'Compilation echou') Then IsSummary := 2;
End;

{ --- sortie de git --- }

{ enlever les sequences ANSI (ESC [ ... lettre) }
Function StripAnsi(S : String) : String;
Var K : LongInt; R : String;
Begin
  If Pos(#27, S) = 0 Then
  Begin
    StripAnsi := S;
    Exit;
  End;
  R := '';
  K := 1;
  While K <= Length(S) Do
  Begin
    If (S[K] = #27) And (K < Length(S)) And (S[K + 1] = '[') Then
    Begin
      K := K + 2;
      While (K <= Length(S)) And Not (((S[K] >= 'A') And (S[K] <= 'Z')) Or ((S[K] >= 'a') And (S[K] <= 'z'))) Do Inc(K);
      Inc(K);
    End
    Else
    Begin
      R := R + S[K];
      Inc(K);
    End;
  End;
  StripAnsi := R;
End;

{ chemin de git (guillemets et \ooo) }
Function GitUnquote(S : String) : String;
Var K, V : LongInt; R : String;
Begin
  If (Length(S) < 2) Or (S[1] <> '"') Then
  Begin
    GitUnquote := S;
    Exit;
  End;
  R := '';
  K := 2;
  While (K <= Length(S)) And (S[K] <> '"') Do
  Begin
    If (S[K] = '\') And (K < Length(S)) Then
    Begin
      Inc(K);
      If (K + 2 <= Length(S)) And IsDigit(S[K]) Then
      Begin
        V := (Ord(S[K]) - 48) * 64 + (Ord(S[K + 1]) - 48) * 8 + (Ord(S[K + 2]) - 48);
        R := R + Chr(V And 255);
        K := K + 3;
        Continue;
      End;
      Case S[K] Of
        'n' : R := R + #10;
        't' : R := R + #9;
      Else R := R + S[K];
      End;
    End
    Else R := R + S[K];
    Inc(K);
  End;
  GitUnquote := R;
End;

{ en-tete "## main...origin/main [ahead 1, behind 2]" }
Procedure ParseBranchHead(S : String);
Var K : LongInt; T : String;
Begin
  GitBranch := ''; GitUpstream := ''; GitAhead := 0; GitBehind := 0;
  S := Trim(Copy(S, 3, 255));
  If StartsWith(S, 'No commits yet on ') Then S := Copy(S, 19, 255)
  Else If StartsWith(S, 'Initial commit on ') Then S := Copy(S, 19, 255);
  K := Pos(' [', S);
  If K > 0 Then
  Begin
    T := Copy(S, K + 2, 255);
    S := Copy(S, 1, K - 1);
    K := Pos('ahead ', T);
    If K > 0 Then GitAhead := IVal(Copy(T, K + 6, PosFrom(',', T + ',', K) - K - 6));
    K := Pos('behind ', T);
    If K > 0 Then GitBehind := IVal(Copy(T, K + 7, PosFrom(']', T + ']', K) - K - 7));
  End;
  K := Pos('...', S);
  If K > 0 Then
  Begin
    GitUpstream := Copy(S, K + 3, 255);
    S := Copy(S, 1, K - 1);
  End;
  If StartsWith(S, 'HEAD (') Then S := Acc('(HEAD d^etach^e)');
  GitBranch := Trim(S);
End;

{ une ligne de "git status --porcelain -b" ; faux si non reconnue }
Function ParseStatusLine(S : String) : Boolean;
Var P, K : LongInt;
Begin
  ParseStatusLine := False;
  If StartsWith(S, '## ') Then
  Begin
    ParseBranchHead(S);
    ParseStatusLine := True;
    Exit;
  End;
  If (Length(S) < 4) Or (S[3] <> ' ') Then Exit;
  If NGc >= MAXGC Then Exit;
  Gc^[NGc].X := S[1];
  Gc^[NGc].Y := S[2];
  P := 4;
  S := Copy(S, P, 255);
  K := Pos(' -> ', S);
  If K > 0 Then S := Copy(S, K + 4, 255);
  S := GitUnquote(S);
  Gc^[NGc].Path := S;
  Gc^[NGc].Full := UpStr(JoinPath(GitRoot, BackSl(S)));
  If (S <> '') And (S[Length(S)] = '/') Then Gc^[NGc].Full := Gc^[NGc].Full + '\';
  Inc(NGc);
  ParseStatusLine := True;
End;

{ etat Git d'un fichier (chemin complet) : ' ' non modifie, 'M', 'A', 'D',
  '?', 'R', 'U' ; un repertoire non suivi ("dir/") couvre ses fichiers }
Function GitStateOf(F : String) : Char;
Var K : LongInt; G : String; C : Char;
Begin
  GitStateOf := ' ';
  If Not GitIsRepo Then Exit;
  F := UpStr(NormPath(F));
  For K := 0 To NGc - 1 Do
  Begin
    G := Gc^[K].Full;
    If (G = F) Or ((G <> '') And (G[Length(G)] = '\') And StartsWith(F, G)) Then
    Begin
      C := Gc^[K].Y;
      If (C = ' ') Or (C = '.') Then C := Gc^[K].X;
      If C = '?' Then GitStateOf := '?'
      Else If (Gc^[K].X = 'A') Then GitStateOf := 'A'
      Else GitStateOf := C;
      Exit;
    End;
  End;
End;

{ racine du depot qui contient Dir ('' : aucun) }
Function FindGitRoot(Dir : String) : String;
Var D : String; K : LongInt;
Begin
  FindGitRoot := '';
  D := AddSl(NormPath(Dir));
  For K := 0 To 30 Do
  Begin
    If FileExists(D + '.git\HEAD') Then
    Begin
      FindGitRoot := D;
      Exit;
    End;
    If Length(D) <= 3 Then Exit;
    D := DirOf(Copy(D, 1, Length(D) - 1));
  End;
End;

{ branche courante lue dans .git\HEAD (sans lancer git) }
Function ReadHeadBranch(Root : String) : String;
Var F : Text; S : String;
Begin
  ReadHeadBranch := '';
  Assign(F, HostPath(Root + '.git\HEAD'));
  {$I-} Reset(F); {$I+}
  If IOResult <> 0 Then Exit;
  S := '';
  {$I-} ReadLn(F, S); {$I+}
  Close(F);
  If IOResult <> 0 Then ;
  S := Trim(S);
  If StartsWith(S, 'ref: refs/heads/') Then ReadHeadBranch := Copy(S, 17, 255)
  Else If Length(S) >= 7 Then ReadHeadBranch := Copy(S, 1, 7);
End;

{ le depot a-t-il une identite (user.name) dans .git\config ? }
Function RepoHasIdentity(Root : String) : Boolean;
Var F : Text; S : String; InUser : Boolean;
Begin
  RepoHasIdentity := False;
  Assign(F, HostPath(Root + '.git\config'));
  {$I-} Reset(F); {$I+}
  If IOResult <> 0 Then Exit;
  InUser := False;
  While Not Eof(F) Do
  Begin
    ReadLn(F, S);
    S := Trim(S);
    If (S <> '') And (S[1] = '[') Then InUser := UpStr(S) = '[USER]'
    Else If InUser And StartsWithI(S, 'name') Then RepoHasIdentity := True;
  End;
  Close(F);
End;

{ chemin d'un fichier pour git (relatif a la racine, avec /) }
Function GitRel(F : String) : String;
Begin
  GitRel := FwdSl(RelPath(GitRoot, F));
End;

{ debut d'une commande git : pas de couleurs, pas de pagination }
Procedure GitBegin;
Begin
  ArgBegin(GitPath);
  ArgAdd('-c');
  ArgAdd('color.ui=false');
End;

{ ==================================================================== }
{ Coloration syntaxique : C#, C/C++, XML (projets), JSON, Markdown,     }
{ sorties de git (diff, log) et texte                                   }
{                                                                       }
{ LexLine analyse la ligne S commencee dans l'etat St et rend l'etat a  }
{ la fin de la ligne ; avec Paint, la couleur de chaque caractere est   }
{ mise dans Col. Le meme code sert au calcul des etats de debut de      }
{ ligne et au dessin : ils ne peuvent pas diverger.                     }
{ ==================================================================== }

Const
  { langages }
  LG_TEXT = 0; LG_CS = 1; LG_CPP = 2; LG_XML = 3; LG_JSON = 4; LG_MD = 5; LG_DIFF = 6; LG_LOG = 7;
  LG_SLN = 8;
  { pages Web (demande 322) : HTML, CSS, JavaScript, ASP.NET (Web Forms),
    ASP classique (VBScript), Razor ; VBScript seul }
  LG_HTML = 9; LG_CSS = 10; LG_JS = 11; LG_ASPX = 12; LG_ASP = 13; LG_RAZOR = 14; LG_VBS = 15;
  { PHP (demande 324) : HTML hors de <?php ... ?>, code PHP dedans }
  LG_PHP = 16;
  { etats du lexeur au debut d'une ligne }
  ST_NORMAL = 0; ST_CMT = 1; ST_VERB = 2; ST_VERBI = 3; ST_RAW = 4;
  ST_XCMT = 5; ST_XTAG = 6; ST_FENCE = 7; ST_XCDATA = 8;
  { PHP : heredoc <<<EOT et nowdoc <<<'EOT' ouverts (memes valeurs que
    ST_XCMT et ST_XTAG : l'etat ne sert qu'au lexeur de son langage) }
  ST_HEREDOC = 5; ST_NOWDOC = 6;
  { couleurs (lisibles sur fond blanc en 16 couleurs) }
  C_TEXT = CLR_BLACK; C_KW = CLR_DARKBLUE; C_TYPE = CLR_DARKCYAN; C_STR = CLR_DARKRED;
  C_ESC = CLR_DARKPINK; C_NUM = CLR_DARKPINK; C_CMT = CLR_DARKGREEN; C_DOC = CLR_DARKGRAY;
  C_DIR = CLR_BROWN; C_HOLE = CLR_BLUE;
  C_TAG = CLR_DARKBLUE; C_ATTR = CLR_RED; C_ADD = CLR_DARKGREEN; C_DEL = CLR_RED; C_HUNK = CLR_DARKCYAN;
  C_HEAD = CLR_DARKBLUE;
  { pages Web, couleurs de Visual Studio : < > en bleu, nom de l'element
    en rouge fonce, attribut en rouge, valeur en bleu ; CSS : selecteur
    en rouge fonce, propriete en rouge, valeur en bleu ; <% %> et @ de
    Razor en noir sur fond jaune (C_ASPD n'est pas une couleur de PM :
    PaintLine le traduit) }
  C_HTMD = CLR_BLUE; C_HTAG = CLR_DARKRED; C_HVAL = CLR_BLUE; C_ENT = CLR_RED; C_SEL = CLR_DARKRED;
  C_ASPD = 100;
  C_VAR = CLR_BROWN;                   { $variable du PHP }

  { mots-clefs du C# (sensibles a la casse ; chaque chaine fait au plus
    255 caracteres) }
  KW1 = ' abstract as base break case catch checked class const continue default delegate do else ' +
        'enum event explicit extern false finally fixed for foreach goto if implicit in interface ';
  KW2 = ' internal is lock namespace new null operator out override params private protected public ' +
        'readonly ref return sealed sizeof stackalloc static struct switch this throw true try ';
  KW3 = ' typeof unchecked unsafe using virtual volatile while async await get set init value ' +
        'partial record when where yield nameof global with function ';
  { types predefinis et classes courantes de la bibliotheque }
  TY1 = ' bool byte char decimal double float int long object sbyte short string uint ulong ' +
        'ushort void var dynamic nint nuint ';
  TY2 = ' Console Math String Object Int16 Int32 Int64 Double Single Boolean Char Byte Decimal ' +
        'DateTime TimeSpan Exception List Dictionary StringBuilder Array Convert Random ';
  TY3 = ' Environment File Path Directory Stream StreamReader StreamWriter Thread Task Func ' +
        'Action IEnumerable IList ICollection IDisposable Nullable Tuple HashSet Queue Stack ';
  TY4 = ' Enum Type Guid ArgumentException InvalidOperationException NotImplementedException ' +
        'IndexOutOfRangeException NullReferenceException DivideByZeroException FormatException ';
  TY5 = ' OverflowException IOException ConsoleColor ConsoleKey ConsoleKeyInfo IComparable ' +
        'KeyValuePair Encoding Process Stopwatch ';
  { C et C++ }
  CK1 = ' alignas alignof and asm auto break case catch class const constexpr const_cast continue ' +
        'decltype default delete do dynamic_cast else enum explicit export extern false for friend goto if ';
  CK2 = ' inline mutable namespace new noexcept not nullptr operator or private protected public ' +
        'register reinterpret_cast return sizeof static static_assert static_cast struct switch template ';
  CK3 = ' this throw true try typedef typeid typename union using virtual volatile while override final ';
  CT1 = ' bool char char16_t char32_t double float int long short signed unsigned void wchar_t size_t ' +
        'int8_t int16_t int32_t int64_t uint8_t uint16_t uint32_t uint64_t FILE ';
  CT2 = ' std string vector map set list cout cin cerr endl iostream ostream istream pair ';
  { JavaScript }
  JK1 = ' break case catch class const continue debugger default delete do else export extends false ' +
        'finally for function if import in instanceof let new null return super switch this throw true try ';
  JK2 = ' typeof var void while with yield async await of static get set undefined NaN Infinity ';
  JT1 = ' Array Boolean Date Error JSON Math Number Object Promise RegExp String Symbol Map Set console ' +
        'document window navigator location alert parseInt parseFloat setTimeout setInterval clearTimeout ';
  JT2 = ' isNaN encodeURIComponent decodeURIComponent eval jQuery Sys ';
  { PHP : en minuscules, PHP ignore la casse des mots-clefs }
  PK1 = ' abstract and as break callable case catch class clone const continue declare default do echo ' +
        'else elseif empty enddeclare endfor endforeach endif endswitch endwhile enum extends final ';
  PK2 = ' finally fn for foreach function global goto if implements include include_once instanceof ' +
        'insteadof interface isset list match namespace new or print private protected public readonly ';
  PK3 = ' require require_once return static switch throw trait try unset use var while xor yield die ' +
        'exit array null true false self parent __class__ __dir__ __file__ __function__ __line__ ';
  PT1 = ' int float string bool object mixed void iterable never strlen count printf sprintf str_repeat ' +
        'implode explode htmlspecialchars round date in_array array_merge array_keys json_encode ';
  PT2 = ' json_decode file_get_contents str_replace substr strpos trim intval define header session_start ' +
        'mysqli pdo exception datetime ';
  { VBScript (ASP classique, .vbs) : en minuscules, VBScript ignore la casse }
  VK1 = ' dim set let if then else elseif end sub function call for each next to step while wend do loop ' +
        'until select case with and or not xor is nothing true false null empty new class private public ';
  VK2 = ' const redim preserve exit option explicit on error resume goto byval byref mod imp eqv rem get ' +
        'property default erase randomize stop ';
  VT1 = ' response request server session application write redirect form querystring cookies createobject ' +
        'cstr cint clng cdbl cbool len left right mid trim ucase lcase instr replace split join isnull ';
  VT2 = ' isempty isnumeric now date time year month day msgbox wscript err array ubound lbound ';

Var LexLang : LongInt;                 { langage de la ligne analysee }
    LexBase : LongInt;                 { decalage des couleurs (code inclus dans une page Web) }

{ LexLine analyse la ligne S commencee dans l'etat St (ST_NORMAL,
  commentaire /* ouvert, chaine verbatim @" ou $@" ouverte, chaine brute
  """ ouverte) et rend l'etat a la fin de la ligne ; avec Paint, la
  couleur de chaque caractere est mise dans Col. Le meme code sert au
  calcul des etats de debut de ligne (StateAt) et au dessin : ils ne
  peuvent pas diverger. }

Var
  Col : Array[0..257] Of LongInt;      { couleurs des caracteres de la ligne analysee }
  LexPaint : Boolean;

Procedure SetC(A, B, C : LongInt);
Var K : LongInt;
Begin
  If Not LexPaint Then Exit;
  A := A + LexBase;
  B := B + LexBase;
  If A < 1 Then A := 1;
  If B > 256 Then B := 256;
  For K := A To B Do Col[K] := C;
End;

Function WordColor(Const Wd : String) : LongInt;
Var T : String;
Begin
  T := ' ' + Wd + ' ';
  If LexLang = LG_PHP Then
  Begin
    T := LoStr(T);
    If (Pos(T, PK1) > 0) Or (Pos(T, PK2) > 0) Or (Pos(T, PK3) > 0) Then WordColor := C_KW
    Else If (Pos(T, PT1) > 0) Or (Pos(T, PT2) > 0) Then WordColor := C_TYPE
    Else WordColor := C_TEXT;
    Exit;
  End;
  If LexLang = LG_JS Then
  Begin
    If (Pos(T, JK1) > 0) Or (Pos(T, JK2) > 0) Then WordColor := C_KW
    Else If (Pos(T, JT1) > 0) Or (Pos(T, JT2) > 0) Then WordColor := C_TYPE
    Else WordColor := C_TEXT;
    Exit;
  End;
  If LexLang = LG_CPP Then
  Begin
    If (Pos(T, CK1) > 0) Or (Pos(T, CK2) > 0) Or (Pos(T, CK3) > 0) Then WordColor := C_KW
    Else If (Pos(T, CT1) > 0) Or (Pos(T, CT2) > 0) Then WordColor := C_TYPE
    Else WordColor := C_TEXT;
    Exit;
  End;
  If (Pos(T, KW1) > 0) Or (Pos(T, KW2) > 0) Or (Pos(T, KW3) > 0) Then WordColor := C_KW
  Else If (Pos(T, TY1) > 0) Or (Pos(T, TY2) > 0) Or (Pos(T, TY3) > 0) Or (Pos(T, TY4) > 0) Or
          (Pos(T, TY5) > 0) Then WordColor := C_TYPE
  Else WordColor := C_TEXT;
End;

{ identificateur ou mot-clef en K ; rend l'indice qui suit }
Function LexIdent(Const S : String; K : LongInt) : LongInt;
Var J, N : LongInt;
Begin
  N := Length(S);
  J := K;
  If S[J] = '@' Then
  Begin
    { identificateur verbatim : @class n'est pas un mot-clef }
    Inc(J);
    While (J <= N) And IsIdCh(S[J]) Do Inc(J);
    SetC(K, J - 1, C_TEXT);
    LexIdent := J;
    Exit;
  End;
  While (J <= N) And IsIdCh(S[J]) Do Inc(J);
  If LexPaint Then SetC(K, J - 1, WordColor(Copy(S, K, J - K)));
  LexIdent := J;
End;

{ nombre en K : 0x1F, 0b1010, 1_000, 3.14e-2, suffixes u l f d m }
Function LexNumber(Const S : String; K : LongInt) : LongInt;
Var J, N : LongInt;
Begin
  N := Length(S);
  J := K;
  If (S[J] = '0') And (J < N) And ((S[J + 1] = 'x') Or (S[J + 1] = 'X') Or (S[J + 1] = 'b') Or (S[J + 1] = 'B')) Then
  Begin
    J := J + 2;
    While (J <= N) And (IsIdCh(S[J])) Do Inc(J);
  End
  Else
  Begin
    While (J <= N) And (IsDigit(S[J]) Or (S[J] = '_')) Do Inc(J);
    If (J < N) And (S[J] = '.') And IsDigit(S[J + 1]) Then
    Begin
      Inc(J);
      While (J <= N) And (IsDigit(S[J]) Or (S[J] = '_')) Do Inc(J);
    End;
    If (J < N) And ((S[J] = 'e') Or (S[J] = 'E')) And (IsDigit(S[J + 1]) Or (S[J + 1] = '+') Or (S[J + 1] = '-')) Then
    Begin
      J := J + 2;
      While (J <= N) And IsDigit(S[J]) Do Inc(J);
    End;
    While (J <= N) And (Pos(S[J], 'uUlLfFdDmM') > 0) Do Inc(J);
  End;
  SetC(K, J - 1, C_NUM);
  LexNumber := J;
End;

Function LexString(Const S : String; K : LongInt; Interp : Boolean) : LongInt; Forward;

{ trou d'une chaine interpolee : accolade ouvrante en K ; l'expression est
  coloree comme du code ; rend l'indice qui suit l'accolade fermante }
Function LexHole(Const S : String; K : LongInt) : LongInt;
Var J, N, D : LongInt;
Begin
  N := Length(S);
  SetC(K, K, C_HOLE);
  J := K + 1;
  D := 1;
  While J <= N Do
  Begin
    If S[J] = '{' Then
    Begin
      Inc(D);
      SetC(J, J, C_TEXT);
      Inc(J);
    End
    Else If S[J] = '}' Then
    Begin
      Dec(D);
      If D = 0 Then
      Begin
        SetC(J, J, C_HOLE);
        LexHole := J + 1;
        Exit;
      End;
      SetC(J, J, C_TEXT);
      Inc(J);
    End
    Else If S[J] = '"' Then J := LexString(S, J, False)
    Else If IsLetter(S[J]) Then J := LexIdent(S, J)
    Else If IsDigit(S[J]) Then J := LexNumber(S, J)
    Else
    Begin
      SetC(J, J, C_TEXT);
      Inc(J);
    End;
  End;
  LexHole := N + 1;
End;

{ chaine ordinaire ou interpolee : '"' en K ; sequences \x en rose }
Function LexString(Const S : String; K : LongInt; Interp : Boolean) : LongInt;
Var J, N : LongInt;
Begin
  N := Length(S);
  SetC(K, K, C_STR);
  J := K + 1;
  While J <= N Do
  Begin
    If S[J] = '\' Then
    Begin
      SetC(J, J + 1, C_ESC);
      J := J + 2;
    End
    Else If S[J] = '"' Then
    Begin
      SetC(J, J, C_STR);
      LexString := J + 1;
      Exit;
    End
    Else If Interp And (S[J] = '{') Then
    Begin
      If (J < N) And (S[J + 1] = '{') Then
      Begin
        SetC(J, J + 1, C_STR);
        J := J + 2;
      End
      Else J := LexHole(S, J);
    End
    Else
    Begin
      SetC(J, J, C_STR);
      Inc(J);
    End;
  End;
  LexString := N + 1;
End;

{ corps d'une chaine verbatim a partir de K ("" : guillemet) ; rend
  l'indice qui suit le guillemet fermant, 0 si la chaine continue sur la
  ligne suivante }
Function LexVerb(Const S : String; K : LongInt; Interp : Boolean) : LongInt;
Var J, N : LongInt;
Begin
  N := Length(S);
  J := K;
  While J <= N Do
  Begin
    If S[J] = '"' Then
    Begin
      If (J < N) And (S[J + 1] = '"') Then
      Begin
        SetC(J, J + 1, C_ESC);
        J := J + 2;
      End
      Else
      Begin
        SetC(J, J, C_STR);
        LexVerb := J + 1;
        Exit;
      End;
    End
    Else If Interp And (S[J] = '{') Then
    Begin
      If (J < N) And (S[J + 1] = '{') Then
      Begin
        SetC(J, J + 1, C_STR);
        J := J + 2;
      End
      Else J := LexHole(S, J);
    End
    Else
    Begin
      SetC(J, J, C_STR);
      Inc(J);
    End;
  End;
  LexVerb := 0;
End;

{ commentaire de documentation /// en K : balises <...> en gris }
Procedure LexDoc(Const S : String; K : LongInt);
Var J, N : LongInt; InTag : Boolean;
Begin
  N := Length(S);
  SetC(K, K + 2, C_DOC);
  InTag := False;
  For J := K + 3 To N Do
  Begin
    If S[J] = '<' Then InTag := True;
    If InTag Then SetC(J, J, C_DOC) Else SetC(J, J, C_CMT);
    If S[J] = '>' Then InTag := False;
  End;
End;

{ --- PHP (demande 324) --- }

{ texte d'une chaine PHP de A a B : $variable et $(expression) en
  couleur si Interp (chaine "..." et heredoc) }
Procedure PhpStrBody(Const S : String; A, B : LongInt; Interp : Boolean);
Var J, E : LongInt;
Begin
  SetC(A, B, C_STR);
  If Not Interp Then Exit;
  J := A;
  While J <= B Do
  Begin
    If (S[J] = '\') And (J < B) Then
    Begin
      SetC(J, J + 1, C_ESC);
      J := J + 2;
    End
    Else If (S[J] = '$') And (J < B) And IsLetter(S[J + 1]) Then
    Begin
      E := J + 1;
      While (E <= B) And IsIdCh(S[E]) Do Inc(E);
      SetC(J, E - 1, C_VAR);
      J := E;
    End
    Else If (S[J] = '{') And (J < B) And (S[J + 1] = '$') Then
    Begin
      E := PosFrom('}', S, J);
      If (E = 0) Or (E > B) Then E := B;
      SetC(J, J, C_HOLE);
      SetC(J + 1, E - 1, C_VAR);
      SetC(E, E, C_HOLE);
      J := E + 1;
    End
    Else Inc(J);
  End;
End;

{ chaine "..." du PHP en K ; rend l'indice qui suit le guillemet fermant }
Function LexPhpStr(Const S : String; K : LongInt) : LongInt;
Var J, N : LongInt;
Begin
  N := Length(S);
  J := K + 1;
  While (J <= N) And (S[J] <> '"') Do
  Begin
    If S[J] = '\' Then Inc(J);
    Inc(J);
  End;
  If J > N Then J := N;
  SetC(K, J, C_STR);
  PhpStrBody(S, K + 1, J - 1, True);
  LexPhpStr := J + 1;
End;

{ fin d'un heredoc ou d'un nowdoc : ligne faite (apres des blancs) d'un
  identificateur en majuscules suivi de rien, de ";", "," ou ")" ;
  rend l'indice qui suit l'identificateur, 0 sinon (l'etiquette elle-meme
  n'est pas gardee : l'etat tient dans un octet) }
Function PhpHereEnd(Const S : String) : LongInt;
Var K, J, T, N : LongInt;
Begin
  PhpHereEnd := 0;
  N := Length(S);
  K := 1;
  While (K <= N) And (S[K] In [' ', #9]) Do Inc(K);
  If (K > N) Or Not (S[K] In ['A'..'Z', '_']) Then Exit;
  J := K;
  While (J <= N) And (S[J] In ['A'..'Z', '0'..'9', '_']) Do Inc(J);
  T := J;
  While (T <= N) And (S[T] In [' ', #9]) Do Inc(T);
  If (T > N) Or (S[T] In [';', ',', ')', ']']) Then PhpHereEnd := J;
End;

Function LexCs(Const S : String; St : LongInt) : LongInt;
Var K, N, J, D : LongInt; Ch : Char;
Begin
  N := Length(S);
  K := 1;
  If (LexLang = LG_PHP) And ((St = ST_HEREDOC) Or (St = ST_NOWDOC)) Then
  Begin
    J := PhpHereEnd(S);
    If J = 0 Then
    Begin
      PhpStrBody(S, 1, N, St = ST_HEREDOC);
      LexCs := St;
      Exit;
    End;
    SetC(1, J - 1, C_STR);
    K := J;
    St := ST_NORMAL;
  End;
  { suite d'une construction commencee sur une ligne precedente }
  If St = ST_CMT Then
  Begin
    J := Pos('*/', S);
    If J = 0 Then
    Begin
      SetC(1, N, C_CMT);
      LexCs := ST_CMT;
      Exit;
    End;
    SetC(1, J + 1, C_CMT);
    K := J + 2;
  End
  Else If (St = ST_VERB) Or (St = ST_VERBI) Then
  Begin
    K := LexVerb(S, 1, St = ST_VERBI);
    If K = 0 Then
    Begin
      LexCs := St;
      Exit;
    End;
  End
  Else If St = ST_RAW Then
  Begin
    J := Pos('"""', S);
    If J = 0 Then
    Begin
      SetC(1, N, C_STR);
      LexCs := ST_RAW;
      Exit;
    End;
    SetC(1, J + 2, C_STR);
    K := J + 3;
  End
  Else If (LexLang <> LG_JS) And (LexLang <> LG_PHP) Then
  Begin
    { directive du preprocesseur : "#" premier caractere non blanc }
    J := 1;
    While (J <= N) And (S[J] = ' ') Do Inc(J);
    If (J <= N) And (S[J] = '#') Then
    Begin
      D := PosFrom('//', S, J);
      If D = 0 Then D := N + 1;
      SetC(J, D - 1, C_DIR);
      If D <= N Then SetC(D, N, C_CMT);
      LexCs := ST_NORMAL;
      Exit;
    End;
  End;
  While K <= N Do
  Begin
    Ch := S[K];
    If (Ch = '/') And (K < N) And (S[K + 1] = '/') Then
    Begin
      If (K + 2 <= N) And (S[K + 2] = '/') And Not ((K + 3 <= N) And (S[K + 3] = '/')) Then LexDoc(S, K)
      Else SetC(K, N, C_CMT);
      LexCs := ST_NORMAL;
      Exit;
    End;
    If (Ch = '/') And (K < N) And (S[K + 1] = '*') Then
    Begin
      J := PosFrom('*/', S, K + 2);
      If J = 0 Then
      Begin
        SetC(K, N, C_CMT);
        LexCs := ST_CMT;
        Exit;
      End;
      SetC(K, J + 1, C_CMT);
      K := J + 2;
      Continue;
    End;
    If LexLang = LG_PHP Then
    Begin
      If (Ch = '#') And Not ((K < N) And (S[K + 1] = '[')) Then
      Begin
        { commentaire # (pas l'attribut #[...]) }
        SetC(K, N, C_CMT);
        LexCs := ST_NORMAL;
        Exit;
      End;
      If (Ch = '$') And (K < N) And (IsLetter(S[K + 1]) Or (S[K + 1] = '$')) Then
      Begin
        J := K + 1;
        While (J <= N) And (IsIdCh(S[J]) Or (S[J] = '$')) Do Inc(J);
        SetC(K, J - 1, C_VAR);
        K := J;
        Continue;
      End;
      If Ch = '"' Then
      Begin
        K := LexPhpStr(S, K);
        Continue;
      End;
      If (Ch = '<') And (Copy(S, K, 3) = '<<<') Then
      Begin
        { heredoc <<<EOT, nowdoc <<<'EOT' : jusqu'a la ligne de l'etiquette }
        J := K + 3;
        While (J <= N) And (S[J] = ' ') Do Inc(J);
        SetC(K, N, C_STR);
        If (J <= N) And (S[J] = '''') Then LexCs := ST_NOWDOC Else LexCs := ST_HEREDOC;
        Exit;
      End;
    End;
    If Ch = '"' Then
    Begin
      If (K + 2 <= N) And (S[K + 1] = '"') And (S[K + 2] = '"') Then
      Begin
        { chaine brute """...""" (C# 11) }
        J := PosFrom('"""', S, K + 3);
        If J = 0 Then
        Begin
          SetC(K, N, C_STR);
          LexCs := ST_RAW;
          Exit;
        End;
        SetC(K, J + 2, C_STR);
        K := J + 3;
        Continue;
      End;
      K := LexString(S, K, False);
      Continue;
    End;
    If ((Ch = '@') Or (Ch = '$')) And (K < N) And (LexLang = LG_CS) Then
    Begin
      If (Ch = '@') And (S[K + 1] = '"') Then
      Begin
        SetC(K, K + 1, C_STR);
        J := LexVerb(S, K + 2, False);
        If J = 0 Then
        Begin
          LexCs := ST_VERB;
          Exit;
        End;
        K := J;
        Continue;
      End;
      If (Ch = '$') And (S[K + 1] = '"') Then
      Begin
        SetC(K, K, C_STR);
        K := LexString(S, K + 1, True);
        Continue;
      End;
      If (K + 2 <= N) And (((Ch = '$') And (S[K + 1] = '@')) Or ((Ch = '@') And (S[K + 1] = '$'))) And
         (S[K + 2] = '"') Then
      Begin
        SetC(K, K + 2, C_STR);
        J := LexVerb(S, K + 3, True);
        If J = 0 Then
        Begin
          LexCs := ST_VERBI;
          Exit;
        End;
        K := J;
        Continue;
      End;
      If (Ch = '@') And IsLetter(S[K + 1]) Then
      Begin
        K := LexIdent(S, K);
        Continue;
      End;
    End;
    If ((LexLang = LG_JS) And ((Ch = '''') Or (Ch = '`'))) Or ((LexLang = LG_PHP) And (Ch = '''')) Then
    Begin
      { JavaScript : chaine '...' ou gabarit `...$(x)...` (sur la ligne) }
      SetC(K, K, C_STR);
      J := K + 1;
      While (J <= N) And (S[J] <> Ch) Do
      Begin
        If (S[J] = '\') And ((LexLang <> LG_PHP) Or ((J < N) And (S[J + 1] In ['''', '\']))) Then
        Begin
          SetC(J, J + 1, C_ESC);
          Inc(J);
        End
        Else If (Ch = '`') And (S[J] = '$') And (J < N) And (S[J + 1] = '{') Then
        Begin
          SetC(J, J, C_HOLE);
          J := LexHole(S, J + 1) - 1;
        End
        Else SetC(J, J, C_STR);
        Inc(J);
      End;
      SetC(J, J, C_STR);
      K := J + 1;
      Continue;
    End;
    If Ch = '''' Then
    Begin
      J := K + 1;
      While (J <= N) And (S[J] <> '''') And (J - K < 12) Do
      Begin
        If S[J] = '\' Then Inc(J);
        Inc(J);
      End;
      If J > N Then J := N;
      SetC(K, J, C_STR);
      K := J + 1;
      Continue;
    End;
    If IsDigit(Ch) Or ((Ch = '.') And (K < N) And IsDigit(S[K + 1]) And ((K = 1) Or Not IsIdCh(S[K - 1]))) Then
    Begin
      If Ch = '.' Then
      Begin
        SetC(K, K, C_NUM);
        K := LexNumber(S, K + 1);
      End
      Else K := LexNumber(S, K);
      Continue;
    End;
    If IsLetter(Ch) Then
    Begin
      K := LexIdent(S, K);
      Continue;
    End;
    Inc(K);
  End;
  LexCs := ST_NORMAL;
End;


{ --- XML (projets MSBuild, .filters, .slnx, .xml) --- }
Function LexXml(Const S : String; St : LongInt) : LongInt;
Var K, N, J : LongInt; Q : Char;

  { interieur d'une balise a partir de K : attributs et valeurs ; rend
    l'indice qui suit ">" (0 : la balise continue) }
  Function InTag(K : LongInt) : LongInt;
  Begin
    InTag := 0;
    While K <= N Do
    Begin
      If S[K] = '>' Then
      Begin
        SetC(K, K, C_TAG);
        InTag := K + 1;
        Exit;
      End;
      If (S[K] = '/') Or (S[K] = '?') Or (S[K] = '=') Then
      Begin
        SetC(K, K, C_TAG);
        Inc(K);
      End
      Else If (S[K] = '"') Or (S[K] = '''') Then
      Begin
        Q := S[K];
        J := K + 1;
        While (J <= N) And (S[J] <> Q) Do Inc(J);
        SetC(K, J, C_STR);
        K := J + 1;
      End
      Else If IsLetter(S[K]) Then
      Begin
        J := K;
        While (J <= N) And (IsIdCh(S[J]) Or (S[J] = ':') Or (S[J] = '-') Or (S[J] = '.')) Do Inc(J);
        SetC(K, J - 1, C_ATTR);
        K := J;
      End
      Else Inc(K);
    End;
  End;

Begin
  N := Length(S);
  K := 1;
  If St = ST_XCMT Then
  Begin
    J := Pos('-->', S);
    If J = 0 Then
    Begin
      SetC(1, N, C_CMT);
      LexXml := ST_XCMT;
      Exit;
    End;
    SetC(1, J + 2, C_CMT);
    K := J + 3;
  End
  Else If St = ST_XCDATA Then
  Begin
    J := Pos(']]>', S);
    If J = 0 Then
    Begin
      SetC(1, N, C_STR);
      LexXml := ST_XCDATA;
      Exit;
    End;
    SetC(1, J + 2, C_STR);
    K := J + 3;
  End
  Else If St = ST_XTAG Then
  Begin
    K := InTag(1);
    If K = 0 Then
    Begin
      LexXml := ST_XTAG;
      Exit;
    End;
  End;
  While K <= N Do
  Begin
    If S[K] = '<' Then
    Begin
      If Copy(S, K, 4) = '<!--' Then
      Begin
        J := PosFrom('-->', S, K + 4);
        If J = 0 Then
        Begin
          SetC(K, N, C_CMT);
          LexXml := ST_XCMT;
          Exit;
        End;
        SetC(K, J + 2, C_CMT);
        K := J + 3;
        Continue;
      End;
      If Copy(S, K, 9) = '<![CDATA[' Then
      Begin
        J := PosFrom(']]>', S, K + 9);
        If J = 0 Then
        Begin
          SetC(K, N, C_STR);
          LexXml := ST_XCDATA;
          Exit;
        End;
        SetC(K, J + 2, C_STR);
        K := J + 3;
        Continue;
      End;
      SetC(K, K, C_TAG);
      J := K + 1;
      If (J <= N) And ((S[J] = '/') Or (S[J] = '?') Or (S[J] = '!')) Then Inc(J);
      While (J <= N) And Not (S[J] In [' ', #9, '>', '/']) Do Inc(J);
      SetC(K + 1, J - 1, C_TAG);
      K := InTag(J);
      If K = 0 Then
      Begin
        LexXml := ST_XTAG;
        Exit;
      End;
      Continue;
    End;
    If S[K] = '&' Then
    Begin
      J := PosFrom(';', S, K);
      If (J > 0) And (J - K < 10) Then
      Begin
        SetC(K, J, C_ESC);
        K := J + 1;
        Continue;
      End;
    End;
    Inc(K);
  End;
  LexXml := ST_NORMAL;
End;

{ --- JSON : cles en bleu, chaines en rouge fonce, nombres et litteraux --- }
Function LexJson(Const S : String) : LongInt;
Var K, N, J, T : LongInt;
Begin
  N := Length(S);
  K := 1;
  While K <= N Do
  Begin
    If S[K] = '"' Then
    Begin
      J := K + 1;
      While (J <= N) And (S[J] <> '"') Do
      Begin
        If S[J] = '\' Then Inc(J);
        Inc(J);
      End;
      { cle si suivie de ":" }
      T := J + 1;
      While (T <= N) And (S[T] = ' ') Do Inc(T);
      If (T <= N) And (S[T] = ':') Then SetC(K, J, C_TAG) Else SetC(K, J, C_STR);
      K := J + 1;
      Continue;
    End;
    If IsDigit(S[K]) Or ((S[K] = '-') And (K < N) And IsDigit(S[K + 1])) Then
    Begin
      J := K + 1;
      While (J <= N) And (IsDigit(S[J]) Or (S[J] In ['.', 'e', 'E', '+', '-'])) Do Inc(J);
      SetC(K, J - 1, C_NUM);
      K := J;
      Continue;
    End;
    If IsLetter(S[K]) Then
    Begin
      J := K;
      While (J <= N) And IsIdCh(S[J]) Do Inc(J);
      SetC(K, J - 1, C_KW);
      K := J;
      Continue;
    End;
    If (S[K] = '/') And (K < N) And (S[K + 1] = '/') Then
    Begin
      SetC(K, N, C_CMT);
      Break;
    End;
    Inc(K);
  End;
  LexJson := ST_NORMAL;
End;

{ --- Markdown : titres, blocs de code, `code`, listes, liens --- }
Function LexMd(Const S : String; St : LongInt) : LongInt;
Var K, N, J : LongInt; T : String;
Begin
  N := Length(S);
  T := Trim(S);
  If Copy(T, 1, 3) = '```' Then
  Begin
    SetC(1, N, C_DIR);
    If St = ST_FENCE Then LexMd := ST_NORMAL Else LexMd := ST_FENCE;
    Exit;
  End;
  LexMd := St;
  If St = ST_FENCE Then
  Begin
    SetC(1, N, C_STR);
    Exit;
  End;
  If (T <> '') And (T[1] = '#') Then
  Begin
    SetC(1, N, C_HEAD);
    Exit;
  End;
  If (T <> '') And (T[1] = '>') Then
  Begin
    SetC(1, N, C_CMT);
    Exit;
  End;
  K := 1;
  While (K <= N) And (S[K] = ' ') Do Inc(K);
  If (K < N) And ((S[K] = '-') Or (S[K] = '*') Or (S[K] = '+')) And (S[K + 1] = ' ') Then SetC(K, K, C_KW);
  While K <= N Do
  Begin
    If S[K] = '`' Then
    Begin
      J := PosFrom('`', S, K + 1);
      If J = 0 Then J := N;
      SetC(K, J, C_STR);
      K := J + 1;
      Continue;
    End;
    If S[K] = '[' Then
    Begin
      J := PosFrom('](', S, K);
      If J > 0 Then
      Begin
        SetC(K, J, C_KW);
        K := J + 1;
        J := PosFrom(')', S, K);
        If J = 0 Then J := N;
        SetC(K, J, C_TYPE);
        K := J + 1;
        Continue;
      End;
    End;
    If (S[K] = '*') And (K < N) And (S[K + 1] = '*') Then
    Begin
      J := PosFrom('**', S, K + 2);
      If J > 0 Then
      Begin
        SetC(K, J + 1, C_HEAD);
        K := J + 2;
        Continue;
      End;
    End;
    Inc(K);
  End;
End;

{ --- sortie de git diff : ajouts en vert, retraits en rouge --- }
Procedure LexDiff(Const S : String);
Var N : LongInt;
Begin
  N := Length(S);
  If N = 0 Then Exit;
  If StartsWith(S, 'diff ') Or StartsWith(S, 'index ') Or StartsWith(S, '+++') Or StartsWith(S, '---') Or
     StartsWith(S, 'new file') Or StartsWith(S, 'deleted file') Then SetC(1, N, C_HEAD)
  Else If S[1] = '@' Then SetC(1, N, C_HUNK)
  Else If S[1] = '+' Then SetC(1, N, C_ADD)
  Else If S[1] = '-' Then SetC(1, N, C_DEL);
End;

{ --- historique (git log --format=%h|...) : empreinte, auteur, date --- }
Procedure LexLog(Const S : String);
Var K, N : LongInt;
Begin
  N := Length(S);
  If StartsWith(S, 'commit ') Then
  Begin
    SetC(1, N, C_DIR);
    Exit;
  End;
  If StartsWith(S, 'Author:') Or StartsWith(S, 'Date:') Or StartsWith(S, 'Merge:') Then
  Begin
    SetC(1, N, C_TYPE);
    Exit;
  End;
  { "1a2b3c4  2026-12-22  Nom  Message" }
  K := 1;
  While (K <= N) And IsHex(S[K]) Do Inc(K);
  If (K > 7) And (K <= N) And (S[K] = ' ') Then SetC(1, K - 1, C_DIR);
  If Pos('(HEAD', S) > 0 Then
  Begin
    K := Pos('(HEAD', S);
    SetC(K, PosFrom(')', S + ')', K), C_ADD);
  End;
End;

{ --- solution (.sln) : mots de structure, GUID, chaines --- }
Procedure LexSln(Const S : String);
Var K, N, J : LongInt; T : String;
Begin
  N := Length(S);
  T := Trim(S);
  If (T <> '') And (T[1] = '#') Then
  Begin
    SetC(1, N, C_CMT);
    Exit;
  End;
  K := 1;
  While (K <= N) And (S[K] In [' ', #9]) Do Inc(K);
  J := K;
  While (J <= N) And IsIdCh(S[J]) Do Inc(J);
  T := Copy(S, K, J - K);
  If (T = 'Project') Or (T = 'EndProject') Or (T = 'ProjectSection') Or (T = 'EndProjectSection') Or
     (T = 'Global') Or (T = 'EndGlobal') Or (T = 'GlobalSection') Or (T = 'EndGlobalSection') Then
    SetC(K, J - 1, C_KW);
  K := J;
  While K <= N Do
  Begin
    If S[K] = '"' Then
    Begin
      J := PosFrom('"', S, K + 1);
      If J = 0 Then J := N;
      SetC(K, J, C_STR);
      K := J + 1;
      Continue;
    End;
    If S[K] = '{' Then
    Begin
      J := PosFrom('}', S, K);
      If J = 0 Then J := N;
      SetC(K, J, C_TYPE);
      K := J + 1;
      Continue;
    End;
    Inc(K);
  End;
End;

{ --- pages Web (demande 322) : CSS, VBScript, HTML, ASP.NET, ASP, Razor ---

  L'etat d'une ligne de page Web tient dans un octet comme pour les
  autres langages : mode (bits 0 a 2) + etat interieur * 8 (bits 3 a 5)
  + retour * 64 (bits 6 et 7).
  Modes : HM_TEXT texte ; HM_CMT commentaire <!-- --> ouvert ; HM_TAG
  balise ouverte (attributs ; retour : contenu qui suivra ">", 1 script,
  2 style, 3 <script runat="server">) ; HM_SCRIPT contenu de <script>
  (interieur : etat du lexeur JavaScript, ou du C# si retour = 3) ;
  HM_STYLE contenu de <style> (interieur : etat du CSS) ; HM_SRV bloc
  serveur <% %> ouvert (interieur : etat du C#, 7 pour une directive
  <%@ ; retour : ou revenir apres %>, 0 texte, 1 script, 2 style,
  3 balise ; en Razor, profondeur des accolades du bloc de code) ;
  HM_SRVCMT commentaire serveur <%-- --%> ou @* *@ ouvert ; HM_ATTV
  valeur d'attribut entre guillemets qui continue (interieur : bit 0
  apostrophe, bits 1-2 genre : 0 texte, 1 CSS de style=, 2 JavaScript
  de on...=).
  CSS : bit 0 commentaire /* */ ouvert, bits 1-2 profondeur des
  accolades (0 : selecteurs ; l'attribut style= commence a 1).
  Le code inclus (C#, JavaScript, CSS, VBScript) est colore par son
  propre lexeur (SubLex) sur un morceau de la ligne : LexBase decale ses
  couleurs dans Col. }

Const
  HM_TEXT = 0; HM_CMT = 1; HM_TAG = 2; HM_SCRIPT = 3; HM_STYLE = 4; HM_SRV = 5; HM_SRVCMT = 6; HM_ATTV = 7;
  { mots de Razor apres @ suivis de code jusqu'a l'accolade ouvrante }
  RZK = ' if else foreach for while switch using model inject page try catch finally do lock section ' +
        'layout namespace inherits implements addTagHelper removeTagHelper attribute await ';

Function HState(M, Inner, Ret : LongInt) : LongInt;
Begin
  HState := (M And 7) + (Inner And 7) * 8 + (Ret And 3) * 64;
End;

{ --- CSS : selecteurs, proprietes, valeurs, @regles, commentaires --- }
Function LexCss(Const S : String; St : LongInt) : LongInt;
Var K, N, J, T, P, D : LongInt; Q : Char; Sel : Boolean;
Begin
  N := Length(S);
  D := (St Shr 1) And 3;
  K := 1;
  If (St And 1) = 1 Then
  Begin
    J := Pos('*/', S);
    If J = 0 Then
    Begin
      SetC(1, N, C_CMT);
      LexCss := St;
      Exit;
    End;
    SetC(1, J + 1, C_CMT);
    K := J + 2;
  End;
  While K <= N Do
  Begin
    If (S[K] = '/') And (K < N) And (S[K + 1] = '*') Then
    Begin
      J := PosFrom('*/', S, K + 2);
      If J = 0 Then
      Begin
        SetC(K, N, C_CMT);
        LexCss := 1 + D * 2;
        Exit;
      End;
      SetC(K, J + 1, C_CMT);
      K := J + 2;
    End
    Else If (S[K] = '"') Or (S[K] = '''') Then
    Begin
      Q := S[K];
      J := K + 1;
      While (J <= N) And (S[J] <> Q) Do
      Begin
        If S[J] = '\' Then Inc(J);
        Inc(J);
      End;
      SetC(K, J, C_STR);
      K := J + 1;
    End
    Else If S[K] = '{' Then
    Begin
      If D < 3 Then Inc(D);
      Inc(K);
    End
    Else If S[K] = '}' Then
    Begin
      If D > 0 Then Dec(D);
      Inc(K);
    End
    Else If S[K] = '@' Then
    Begin
      J := K + 1;
      While (J <= N) And (IsIdCh(S[J]) Or (S[J] = '-')) Do Inc(J);
      SetC(K, J - 1, C_KW);
      K := J;
    End
    Else If S[K] In [' ', #9, ';', ',', '>', '+', '~', '(', ')'] Then Inc(K)
    Else
    Begin
      { selecteur si une accolade ouvrante vient avant ";" ou la fermante }
      P := K;
      While (P <= N) And Not (S[P] In [';', '{', '}']) Do Inc(P);
      Sel := (D = 0) Or ((P <= N) And (S[P] = '{'));
      If Sel Then
      Begin
        J := K;
        While (J <= N) And Not (S[J] In [' ', #9, ',', '{', '}', '>', '+', '~', '"', '''']) Do
        Begin
          If (S[J] = '/') And (J < N) And (S[J + 1] = '*') Then Break;
          Inc(J);
        End;
        If J = K Then J := K + 1;
        SetC(K, J - 1, C_SEL);
        K := J;
      End
      Else
      Begin
        J := K;
        While (J <= N) And (IsIdCh(S[J]) Or (S[J] = '-') Or (S[J] = '*')) Do Inc(J);
        T := J;
        While (T <= N) And (S[T] In [' ', #9]) Do Inc(T);
        If (J > K) And (T <= N) And (S[T] = ':') Then
        Begin
          { propriete puis sa valeur jusqu'a ";" ou l'accolade fermante }
          SetC(K, J - 1, C_ATTR);
          K := T + 1;
          While (K <= N) And Not (S[K] In [';', '}']) Do
          Begin
            If (S[K] = '/') And (K < N) And (S[K + 1] = '*') Then Break;
            If (S[K] = '"') Or (S[K] = '''') Then
            Begin
              Q := S[K];
              J := K + 1;
              While (J <= N) And (S[J] <> Q) Do Inc(J);
              SetC(K, J, C_STR);
              K := J;
            End
            Else If S[K] = '!' Then
            Begin
              J := K + 1;
              While (J <= N) And IsIdCh(S[J]) Do Inc(J);
              SetC(K, J - 1, C_KW);
              K := J - 1;
            End
            Else If Not (S[K] In [' ', #9]) Then SetC(K, K, C_HVAL);
            Inc(K);
          End;
        End
        Else
        Begin
          { suite d'une valeur commencee sur la ligne precedente }
          If J = K Then J := K + 1;
          SetC(K, J - 1, C_HVAL);
          K := J;
        End;
      End;
    End;
  End;
  LexCss := D * 2;
End;

{ --- VBScript (ASP classique, .vbs) : sans etat multi-lignes --- }
Function LexVbs(Const S : String) : LongInt;
Var K, N, J : LongInt; W : String;
Begin
  N := Length(S);
  K := 1;
  While K <= N Do
  Begin
    If S[K] = '''' Then
    Begin
      SetC(K, N, C_CMT);
      K := N + 1;
    End
    Else If S[K] = '"' Then
    Begin
      J := K + 1;
      While J <= N Do
      Begin
        If S[J] = '"' Then
        Begin
          If (J < N) And (S[J + 1] = '"') Then Inc(J) Else Break;
        End;
        Inc(J);
      End;
      SetC(K, J, C_STR);
      K := J + 1;
    End
    Else If IsDigit(S[K]) And ((K = 1) Or Not IsIdCh(S[K - 1])) Then K := LexNumber(S, K)
    Else If IsLetter(S[K]) Then
    Begin
      J := K;
      While (J <= N) And IsIdCh(S[J]) Do Inc(J);
      W := ' ' + LoStr(Copy(S, K, J - K)) + ' ';
      If W = ' rem ' Then
      Begin
        SetC(K, N, C_CMT);
        J := N + 1;
      End
      Else If (Pos(W, VK1) > 0) Or (Pos(W, VK2) > 0) Then SetC(K, J - 1, C_KW)
      Else If (Pos(W, VT1) > 0) Or (Pos(W, VT2) > 0) Then SetC(K, J - 1, C_TYPE);
      K := J;
    End
    Else Inc(K);
  End;
  LexVbs := ST_NORMAL;
End;

{ colorer S[A..B] dans le langage L commence dans l'etat St ; rend
  l'etat de fin (code inclus dans une page Web) }
Function SubLex(Const S : String; A, B, L, St : LongInt) : LongInt;
Var Sv, SvB : LongInt; T : String;
Begin
  SubLex := St;
  If B > Length(S) Then B := Length(S);
  If A < 1 Then A := 1;
  If B < A Then Exit;
  T := Copy(S, A, B - A + 1);
  Sv := LexLang;
  SvB := LexBase;
  LexLang := L;
  LexBase := SvB + A - 1;
  Case L Of
    LG_CSS : SubLex := LexCss(T, St);
    LG_VBS : SubLex := LexVbs(T);
  Else SubLex := LexCs(T, St);
  End;
  LexLang := Sv;
  LexBase := SvB;
End;

{ langage du code serveur de la page }
Function SrvLang : LongInt;
Begin
  If LexLang = LG_ASP Then SrvLang := LG_VBS
  Else If LexLang = LG_PHP Then SrvLang := LG_PHP
  Else SrvLang := LG_CS;
End;

{ --- HTML et pages serveur --- }
Function LexHtml(Const S : String; St : LongInt) : LongInt;
Var N, K, J, M, Inner, Ret, Kind, E, P : LongInt; Q : Char; AttrU, NameU, U, Cl, SC : String;
    AfterEq : Boolean;

  Procedure GoRet;
  Begin
    Case Ret Of
      1 : M := HM_SCRIPT;
      2 : M := HM_STYLE;
      3 : M := HM_TAG;
    Else M := HM_TEXT;
    End;
    Inner := 0;
    Ret := 0;
    AttrU := '';
    AfterEq := False;
  End;

  { longueur de l'ouverture d'un bloc serveur en K : "<%" (ASP.NET,
    ASP), "<?php", "<?=" ou "<?" suivi d'un blanc (PHP, pas <?xml) ; 0 :
    pas de bloc }
  Function SrvLen(K : LongInt) : LongInt;
  Begin
    SrvLen := 0;
    If (K >= N) Or (S[K] <> '<') Then Exit;
    If (LexLang = LG_ASPX) Or (LexLang = LG_ASP) Then
    Begin
      If S[K + 1] = '%' Then SrvLen := 2;
    End
    Else If (LexLang = LG_PHP) And (S[K + 1] = '?') Then
    Begin
      If Copy(U, K, 5) = '<?PHP' Then SrvLen := 5
      Else If (K + 2 <= N) And (S[K + 2] = '=') Then SrvLen := 3
      Else If (K + 2 > N) Or (S[K + 2] In [' ', #9]) Then SrvLen := 2;
    End;
  End;

  Function SrvAt(K : LongInt) : Boolean;
  Begin
    SrvAt := SrvLen(K) > 0;
  End;

  Function SrvFind(K : LongInt) : LongInt;
  Begin
    SrvFind := 0;
    If (LexLang <> LG_ASPX) And (LexLang <> LG_ASP) And (LexLang <> LG_PHP) Then Exit;
    While K < N Do
    Begin
      If SrvAt(K) Then
      Begin
        SrvFind := K;
        Exit;
      End;
      Inc(K);
    End;
  End;

  { debut du code d'un bloc serveur ouvert en K (apres <%=, <?php...) }
  Function CodeStart(K : LongInt) : LongInt;
  Var C0 : LongInt;
  Begin
    C0 := K + SrvLen(K);
    If (LexLang <> LG_PHP) And (C0 <= N) And (S[C0] In ['=', ':', '#', '$']) Then Inc(C0);
    CodeStart := C0;
  End;

  Function ValKind(A : String) : LongInt;
  Begin
    If A = 'STYLE' Then ValKind := 1
    Else If (Length(A) > 2) And (Copy(A, 1, 2) = 'ON') Then ValKind := 2
    Else ValKind := 0;
  End;

  { attributs d'une directive <%@ ... %> a partir de K ; rend l'indice
    qui suit "%>", 0 si la directive continue sur la ligne suivante }
  Function DirAttrs(K : LongInt; First : Boolean) : LongInt;
  Var J, P : LongInt; Q : Char;
  Begin
    DirAttrs := 0;
    While K <= N Do
    Begin
      If (S[K] = '%') And (K < N) And (S[K + 1] = '>') Then
      Begin
        SetC(K, K + 1, C_ASPD);
        DirAttrs := K + 2;
        Exit;
      End;
      If (S[K] = '"') Or (S[K] = '''') Then
      Begin
        Q := S[K];
        J := PosFrom(Q, S, K + 1);
        If J = 0 Then J := N;
        SetC(K, J, C_HVAL);
        K := J + 1;
      End
      Else If IsLetter(S[K]) Then
      Begin
        J := K;
        While (J <= N) And (IsIdCh(S[J]) Or (S[J] In [':', '-', '.'])) Do Inc(J);
        { premier mot : nom de la directive (Page, Control...), sauf s'il
          est suivi de "=" (<%@ Language="VBScript" %> de l'ASP) }
        P := J;
        While (P <= N) And (S[P] = ' ') Do Inc(P);
        If First And Not ((P <= N) And (S[P] = '=')) Then SetC(K, J - 1, C_HTAG) Else SetC(K, J - 1, C_ATTR);
        First := False;
        K := J;
      End
      Else
      Begin
        If S[K] = '=' Then SetC(K, K, C_HTMD);
        Inc(K);
      End;
    End;
  End;

  { bloc serveur : K sur "<%" ; R : ou revenir apres "%>" }
  Procedure OpenSrv(R : LongInt);
  Var J, C0 : LongInt;
  Begin
    If (LexLang <> LG_PHP) And (Copy(S, K, 4) = '<%--') Then
    Begin
      J := PosFrom('--%>', S, K + 4);
      If J = 0 Then
      Begin
        SetC(K, N, C_CMT);
        M := HM_SRVCMT; Inner := 0; Ret := R;
        K := N + 1;
        Exit;
      End;
      SetC(K, J + 3, C_CMT);
      K := J + 4;
      Ret := R;
      GoRet;
      Exit;
    End;
    If (LexLang <> LG_PHP) And (K + 2 <= N) And (S[K + 2] = '@') Then
    Begin
      SetC(K, K + 2, C_ASPD);
      J := DirAttrs(K + 3, True);
      If J = 0 Then
      Begin
        M := HM_SRV; Inner := 7; Ret := R;
        K := N + 1;
        Exit;
      End;
      K := J;
      Ret := R;
      GoRet;
      Exit;
    End;
    C0 := CodeStart(K);
    SetC(K, C0 - 1, C_ASPD);
    J := PosFrom(SC, S, C0);
    If J = 0 Then
    Begin
      Inner := SubLex(S, C0, N, SrvLang, ST_NORMAL);
      M := HM_SRV; Ret := R;
      K := N + 1;
      Exit;
    End;
    Dummy := SubLex(S, C0, J - 1, SrvLang, ST_NORMAL);
    SetC(J, J + 1, C_ASPD);
    K := J + 2;
    Ret := R;
    GoRet;
  End;

  { fin d'une valeur d'attribut (guillemet Q) a partir de K, les blocs
    <% %> sautes ; 0 : elle continue sur la ligne suivante }
  Function ValEnd(K : LongInt; Q : Char) : LongInt;
  Var J : LongInt;
  Begin
    ValEnd := 0;
    While K <= N Do
    Begin
      If S[K] = Q Then
      Begin
        ValEnd := K;
        Exit;
      End;
      If SrvAt(K) Then
      Begin
        J := PosFrom(SC, S, K + 2);
        If J = 0 Then Exit;
        K := J + 2;
      End
      Else Inc(K);
    End;
  End;

  { valeur d'attribut A..B : Kind 0 texte (avec ses blocs <% %>),
    1 CSS (style=), 2 JavaScript (onclick=...) }
  Procedure ColorVal(A, B, Kind : LongInt);
  Var J, C0 : LongInt;
  Begin
    If B < A Then Exit;
    If Kind = 1 Then
    Begin
      Dummy := SubLex(S, A, B, LG_CSS, 2);
      Exit;
    End;
    If Kind = 2 Then
    Begin
      Dummy := SubLex(S, A, B, LG_JS, ST_NORMAL);
      Exit;
    End;
    SetC(A, B, C_HVAL);
    While A <= B Do
    Begin
      If SrvAt(A) Then
      Begin
        C0 := CodeStart(A);
        SetC(A, C0 - 1, C_ASPD);
        J := PosFrom(SC, S, C0);
        If (J = 0) Or (J > B) Then
        Begin
          Dummy := SubLex(S, C0, B, SrvLang, ST_NORMAL);
          Exit;
        End;
        Dummy := SubLex(S, C0, J - 1, SrvLang, ST_NORMAL);
        SetC(J, J + 1, C_ASPD);
        A := J + 2;
      End
      Else Inc(A);
    End;
  End;

  { accolades du C# a partir de K (profondeur D) ; rend la position de
    l'accolade qui ramene D a 0, 0 si le bloc continue }
  Function BraceEnd(K : LongInt; Var D : LongInt) : LongInt;
  Var Q : Char;
  Begin
    BraceEnd := 0;
    While K <= N Do
    Begin
      If (S[K] = '"') Or (S[K] = '''') Then
      Begin
        Q := S[K];
        Inc(K);
        While (K <= N) And (S[K] <> Q) Do
        Begin
          If S[K] = '\' Then Inc(K);
          Inc(K);
        End;
      End
      Else If (S[K] = '/') And (K < N) And (S[K + 1] = '/') Then Exit
      Else If S[K] = '{' Then Inc(D)
      Else If S[K] = '}' Then
      Begin
        Dec(D);
        If D = 0 Then
        Begin
          BraceEnd := K;
          Exit;
        End;
      End;
      Inc(K);
    End;
  End;

  { bloc de C# de Razor : accolade ouvrante deja passee, code en K }
  Procedure RazorBlock(K0 : LongInt);
  Var J, D : LongInt;
  Begin
    D := 1;
    J := BraceEnd(K0, D);
    If J = 0 Then
    Begin
      Inner := SubLex(S, K0, N, LG_CS, ST_NORMAL);
      M := HM_SRV; Ret := MinI(D, 3);
      K := N + 1;
      Exit;
    End;
    Dummy := SubLex(S, K0, J - 1, LG_CS, ST_NORMAL);
    SetC(J, J, C_ASPD);
    K := J + 1;
  End;

  { Razor : "@" en K }
  Procedure RazorAt;
  Var J, D, E : LongInt; W : String;
  Begin
    If ((K > 1) And IsIdCh(S[K - 1])) Or (K = N) Then
    Begin
      { adresse de courriel, @ en fin de ligne }
      Inc(K);
      Exit;
    End;
    If S[K + 1] = '@' Then
    Begin
      K := K + 2;
      Exit;
    End;
    If S[K + 1] = '*' Then
    Begin
      J := PosFrom('*@', S, K + 2);
      If J = 0 Then
      Begin
        SetC(K, N, C_CMT);
        M := HM_SRVCMT; Inner := 0; Ret := 0;
        K := N + 1;
        Exit;
      End;
      SetC(K, J + 1, C_CMT);
      K := J + 2;
      Exit;
    End;
    If S[K + 1] = '{' Then
    Begin
      SetC(K, K + 1, C_ASPD);
      RazorBlock(K + 2);
      Exit;
    End;
    If S[K + 1] = '(' Then
    Begin
      SetC(K, K, C_ASPD);
      D := 0;
      J := K + 1;
      While J <= N Do
      Begin
        If S[J] = '(' Then Inc(D)
        Else If S[J] = ')' Then
        Begin
          Dec(D);
          If D = 0 Then Break;
        End;
        Inc(J);
      End;
      If J > N Then J := N;
      Dummy := SubLex(S, K + 1, J, LG_CS, ST_NORMAL);
      K := J + 1;
      Exit;
    End;
    If Not IsLetter(S[K + 1]) Then
    Begin
      Inc(K);
      Exit;
    End;
    J := K + 1;
    While (J <= N) And IsIdCh(S[J]) Do Inc(J);
    W := ' ' + Copy(S, K + 1, J - K - 1) + ' ';
    SetC(K, K, C_ASPD);
    If (W = ' code ') Or (W = ' functions ') Then
    Begin
      SetC(K + 1, J - 1, C_KW);
      E := PosFrom('{', S, J);
      If E = 0 Then
      Begin
        K := J;
        Exit;
      End;
      RazorBlock(E + 1);
      Exit;
    End;
    If Pos(W, RZK) > 0 Then
    Begin
      { @if (...), @foreach, @using, @model... : C# jusqu'a l'accolade ouvrante }
      E := PosFrom('{', S, J);
      If E = 0 Then E := N;
      Dummy := SubLex(S, K + 1, E, LG_CS, ST_NORMAL);
      SetC(K + 1, J - 1, C_KW);
      K := E + 1;
      Exit;
    End;
    { expression implicite : a.b(c)[d] }
    While J <= N Do
    Begin
      If (S[J] = '.') And (J < N) And IsLetter(S[J + 1]) Then
      Begin
        Inc(J);
        While (J <= N) And IsIdCh(S[J]) Do Inc(J);
      End
      Else If (S[J] = '(') Or (S[J] = '[') Then
      Begin
        D := 0;
        While J <= N Do
        Begin
          If S[J] In ['(', '['] Then Inc(D)
          Else If S[J] In [')', ']'] Then
          Begin
            Dec(D);
            If D = 0 Then Break;
          End;
          Inc(J);
        End;
        Inc(J);
      End
      Else Break;
    End;
    If J > N + 1 Then J := N + 1;
    Dummy := SubLex(S, K + 1, J - 1, LG_CS, ST_NORMAL);
    K := J;
  End;

Begin
  N := Length(S);
  M := St And 7;
  Inner := (St Shr 3) And 7;
  Ret := (St Shr 6) And 3;
  AttrU := '';
  AfterEq := False;
  U := UpStr(S);
  If LexLang = LG_PHP Then SC := '?>' Else SC := '%>';
  K := 1;
  While K <= N Do
    Case M Of
      HM_CMT :
        Begin
          J := PosFrom('-->', S, K);
          If J = 0 Then
          Begin
            SetC(K, N, C_CMT);
            K := N + 1;
          End
          Else
          Begin
            SetC(K, J + 2, C_CMT);
            K := J + 3;
            M := HM_TEXT; Inner := 0; Ret := 0;
          End;
        End;
      HM_SRVCMT :
        Begin
          If LexLang = LG_RAZOR Then Cl := '*@' Else Cl := '--%>';
          J := PosFrom(Cl, S, K);
          If J = 0 Then
          Begin
            SetC(K, N, C_CMT);
            K := N + 1;
          End
          Else
          Begin
            SetC(K, J + Length(Cl) - 1, C_CMT);
            K := J + Length(Cl);
            GoRet;
          End;
        End;
      HM_SRV :
        Begin
          If LexLang = LG_RAZOR Then
          Begin
            P := Ret;
            If P < 1 Then P := 1;
            J := BraceEnd(K, P);
            If J = 0 Then
            Begin
              Inner := SubLex(S, K, N, LG_CS, Inner);
              Ret := MinI(P, 3);
              K := N + 1;
            End
            Else
            Begin
              Dummy := SubLex(S, K, J - 1, LG_CS, Inner);
              SetC(J, J, C_ASPD);
              K := J + 1;
              M := HM_TEXT; Inner := 0; Ret := 0;
            End;
          End
          Else If (Inner = 7) And (LexLang <> LG_PHP) Then
          Begin
            J := DirAttrs(K, False);
            If J = 0 Then K := N + 1
            Else
            Begin
              K := J;
              GoRet;
            End;
          End
          Else
          Begin
            J := PosFrom(SC, S, K);
            If J = 0 Then
            Begin
              Inner := SubLex(S, K, N, SrvLang, Inner);
              K := N + 1;
            End
            Else
            Begin
              Dummy := SubLex(S, K, J - 1, SrvLang, Inner);
              SetC(J, J + 1, C_ASPD);
              K := J + 2;
              GoRet;
            End;
          End;
        End;
      HM_SCRIPT, HM_STYLE :
        Begin
          If M = HM_SCRIPT Then
          Begin
            E := PosFrom('</SCRIPT', U, K);
            If Ret = 3 Then Kind := LG_CS Else Kind := LG_JS;
          End
          Else
          Begin
            E := PosFrom('</STYLE', U, K);
            Kind := LG_CSS;
          End;
          If Ret = 3 Then P := 0 Else P := SrvFind(K);
          If (P > 0) And ((E = 0) Or (P < E)) Then
          Begin
            Dummy := SubLex(S, K, P - 1, Kind, Inner);
            K := P;
            If M = HM_SCRIPT Then OpenSrv(1) Else OpenSrv(2);
          End
          Else If E = 0 Then
          Begin
            Inner := SubLex(S, K, N, Kind, Inner);
            K := N + 1;
          End
          Else
          Begin
            Dummy := SubLex(S, K, E - 1, Kind, Inner);
            K := E;
            M := HM_TEXT; Inner := 0; Ret := 0;
          End;
        End;
      HM_ATTV :
        Begin
          If (Inner And 1) = 1 Then Q := '''' Else Q := '"';
          Kind := (Inner Shr 1) And 3;
          J := ValEnd(K, Q);
          If J = 0 Then
          Begin
            ColorVal(K, N, Kind);
            K := N + 1;
          End
          Else
          Begin
            ColorVal(K, J - 1, Kind);
            SetC(J, J, C_HVAL);
            K := J + 1;
            M := HM_TAG; Inner := 0;
            AttrU := ''; AfterEq := False;
          End;
        End;
      HM_TAG :
        Begin
          Q := S[K];
          If SrvAt(K) Then OpenSrv(3)
          Else If Q = '>' Then
          Begin
            SetC(K, K, C_HTMD);
            Inc(K);
            Inner := 0;
            Case Ret Of
              1 : Begin M := HM_SCRIPT; Ret := 0; End;
              2 : Begin M := HM_STYLE; Ret := 0; End;
              3 : M := HM_SCRIPT;
            Else M := HM_TEXT;
            End;
          End
          Else If ((Q = '/') Or (Q = '?')) And (K < N) And (S[K + 1] = '>') Then
          Begin
            SetC(K, K + 1, C_HTMD);
            K := K + 2;
            M := HM_TEXT; Inner := 0; Ret := 0;
          End
          Else If (Q = '"') Or (Q = '''') Then
          Begin
            Kind := ValKind(AttrU);
            SetC(K, K, C_HVAL);
            J := ValEnd(K + 1, Q);
            If J = 0 Then
            Begin
              ColorVal(K + 1, N, Kind);
              M := HM_ATTV;
              Inner := Kind * 2;
              If Q = '''' Then Inc(Inner);
              K := N + 1;
            End
            Else
            Begin
              ColorVal(K + 1, J - 1, Kind);
              SetC(J, J, C_HVAL);
              If (AttrU = 'RUNAT') And (Ret = 1) And (LexLang = LG_ASPX) And
                 (UpStr(Copy(S, K + 1, J - K - 1)) = 'SERVER') Then Ret := 3;
              K := J + 1;
              AfterEq := False;
            End;
          End
          Else If (Q = '/') Or (Q = '=') Or (Q = '?') Then
          Begin
            SetC(K, K, C_HTMD);
            AfterEq := Q = '=';
            Inc(K);
          End
          Else If (Q = ' ') Or (Q = #9) Then Inc(K)
          Else If AfterEq Then
          Begin
            { valeur sans guillemets : MaxLength=5 }
            J := K;
            While (J <= N) And Not (S[J] In [' ', #9, '>']) Do Inc(J);
            SetC(K, J - 1, C_HVAL);
            K := J;
            AfterEq := False;
          End
          Else
          Begin
            J := K;
            While (J <= N) And Not (S[J] In [' ', #9, '>', '=', '/', '"', '''', '<']) Do Inc(J);
            If J = K Then J := K + 1;
            SetC(K, J - 1, C_ATTR);
            AttrU := UpStr(Copy(S, K, J - K));
            K := J;
          End;
        End;
    Else
      { HM_TEXT }
      Begin
        If (S[K] = '<') And (Copy(S, K, 4) = '<!--') Then
        Begin
          J := PosFrom('-->', S, K + 4);
          If J = 0 Then
          Begin
            SetC(K, N, C_CMT);
            M := HM_CMT;
            K := N + 1;
          End
          Else
          Begin
            SetC(K, J + 2, C_CMT);
            K := J + 3;
          End;
        End
        Else If SrvAt(K) Then OpenSrv(0)
        Else If (S[K] = '@') And (LexLang = LG_RAZOR) Then RazorAt
        Else If (S[K] = '<') And (K < N) And (IsLetter(S[K + 1]) Or (S[K + 1] In ['/', '!', '?'])) Then
        Begin
          SetC(K, K, C_HTMD);
          J := K + 1;
          If S[J] In ['/', '!', '?'] Then
          Begin
            SetC(J, J, C_HTMD);
            Inc(J);
          End;
          E := J;
          While (J <= N) And (IsIdCh(S[J]) Or (S[J] In [':', '-', '.'])) Do Inc(J);
          SetC(E, J - 1, C_HTAG);
          NameU := Copy(U, E, J - E);
          Ret := 0;
          If S[K + 1] <> '/' Then
          Begin
            If NameU = 'SCRIPT' Then Ret := 1
            Else If NameU = 'STYLE' Then Ret := 2;
          End;
          M := HM_TAG; Inner := 0;
          AttrU := ''; AfterEq := False;
          K := J;
        End
        Else If S[K] = '&' Then
        Begin
          J := PosFrom(';', S, K);
          If (J > K + 1) And (J - K < 10) Then
          Begin
            SetC(K, J, C_ENT);
            K := J + 1;
          End
          Else Inc(K);
        End
        Else Inc(K);
      End;
    End;
  LexHtml := HState(M, Inner, Ret);
End;

Function LexLine(Const S : String; St : LongInt; Paint : Boolean) : LongInt;
Var K, N : LongInt;
Begin
  LexPaint := Paint;
  LexBase := 0;
  N := Length(S);
  If Paint Then For K := 1 To N Do Col[K] := C_TEXT;
  Case LexLang Of
    LG_CS, LG_CPP, LG_JS : LexLine := LexCs(S, St);
    LG_HTML, LG_ASPX, LG_ASP, LG_RAZOR, LG_PHP : LexLine := LexHtml(S, St);
    LG_CSS : LexLine := LexCss(S, St);
    LG_VBS : LexLine := LexVbs(S);
    LG_XML : LexLine := LexXml(S, St);
    LG_JSON : LexLine := LexJson(S);
    LG_MD : LexLine := LexMd(S, St);
    LG_DIFF :
      Begin
        If Paint Then LexDiff(S);
        LexLine := ST_NORMAL;
      End;
    LG_LOG :
      Begin
        If Paint Then LexLog(S);
        LexLine := ST_NORMAL;
      End;
    LG_SLN :
      Begin
        If Paint Then LexSln(S);
        LexLine := ST_NORMAL;
      End;
  Else LexLine := ST_NORMAL;
  End;
End;

{ langage d'un fichier d'apres son extension }
Function LangOf(F : String) : LongInt;
Var E : String;
Begin
  E := ExtOf(F);
  If E = '.CS' Then LangOf := LG_CS
  Else If (E = '.CPP') Or (E = '.C') Or (E = '.CC') Or (E = '.CXX') Or (E = '.H') Or (E = '.HPP') Or
          (E = '.HXX') Or (E = '.INL') Then LangOf := LG_CPP
  Else If (E = '.XML') Or (E = '.CSPROJ') Or (E = '.CSP') Or (E = '.VCXPROJ') Or (E = '.VCX') Or
          (E = '.FILTERS') Or (E = '.PROPS') Or (E = '.TARGETS') Or (E = '.CONFIG') Or (E = '.SLNX') Or
          (E = '.XAML') Or (E = '.RESX') Or (E = '.NUSPEC') Or (E = '.MANIFEST') Then LangOf := LG_XML
  Else If E = '.JSON' Then LangOf := LG_JSON
  Else If (E = '.MD') Or (E = '.MARKDOWN') Then LangOf := LG_MD
  Else If E = '.SLN' Then LangOf := LG_SLN
  Else If (E = '.DIFF') Or (E = '.PATCH') Then LangOf := LG_DIFF
  Else If (E = '.HTM') Or (E = '.HTML') Or (E = '.XHTML') Or (E = '.XHT') Or (E = '.SHTML') Then LangOf := LG_HTML
  Else If (E = '.ASPX') Or (E = '.ASCX') Or (E = '.MASTER') Or (E = '.MAS') Or (E = '.ASMX') Or (E = '.ASHX') Or
          (E = '.ASAX') Or (E = '.ASC') Then LangOf := LG_ASPX
  Else If E = '.ASP' Then LangOf := LG_ASP
  Else If (E = '.CSHTML') Or (E = '.CSH') Or (E = '.RAZOR') Or (E = '.RAZ') Then LangOf := LG_RAZOR
  Else If E = '.CSS' Then LangOf := LG_CSS
  Else If (E = '.JS') Or (E = '.MJS') Or (E = '.CJS') Or (E = '.JSX') Then LangOf := LG_JS
  Else If E = '.VBS' Then LangOf := LG_VBS
  Else If (E = '.PHP') Or (E = '.PHTML') Or (E = '.PHT') Or (E = '.PHP3') Or (E = '.PHP4') Or (E = '.PHP5') Then
    LangOf := LG_PHP
  Else LangOf := LG_TEXT;
End;

Function LangName(L : LongInt) : String;
Begin
  Case L Of
    LG_CS : LangName := 'C#';
    LG_CPP : LangName := 'C++';
    LG_XML : LangName := 'XML';
    LG_JSON : LangName := 'JSON';
    LG_MD : LangName := 'Markdown';
    LG_DIFF : LangName := 'Diff';
    LG_LOG : LangName := 'Historique';
    LG_SLN : LangName := 'Solution';
    LG_HTML : LangName := 'HTML';
    LG_CSS : LangName := 'CSS';
    LG_JS : LangName := 'JavaScript';
    LG_ASPX : LangName := 'ASP.NET';
    LG_ASP : LangName := 'ASP';
    LG_RAZOR : LangName := 'Razor';
    LG_VBS : LangName := 'VBScript';
    LG_PHP : LangName := 'PHP';
  Else LangName := 'Texte';
  End;
End;

{ ==================================================================== }
{ DEVENV /TEST : essais internes sans fenetre (sortie standard et COM1)  }
{                                                                       }
{ Les fichiers d'essai sont ecrits dans le repertoire VSTEST\ du        }
{ repertoire de travail : solutions et projets de Visual Studio 2022    }
{ (variantes de .sln, projets C# style SDK et .NET Framework, projet    }
{ C++ et .filters), relus, modifies, reenregistres et compares octet    }
{ pour octet ; lignes de commande de CSC, CPPC et GIT ; lecture des      }
{ diagnostics et de "git status --porcelain" ; coloration.              }
{ ==================================================================== }

Var
  TestOk, TestBad : LongInt;
  TestDir : String;

Procedure TCheck(Ok : Boolean; Name : String);
Begin
  If Ok Then
  Begin
    Inc(TestOk);
    Log('  ok     ' + Name);
  End
  Else
  Begin
    Inc(TestBad);
    Log('  ECHEC  ' + Name);
  End;
End;

Procedure TEq(A, B, Name : String);
Begin
  If A = B Then TCheck(True, Name)
  Else TCheck(False, Name + ' [' + A + '] au lieu de [' + B + ']');
End;

Procedure TEqI(A, B : LongInt; Name : String);
Begin
  If A = B Then TCheck(True, Name)
  Else TCheck(False, Name + ' [' + IStr(A) + '] au lieu de [' + IStr(B) + ']');
End;

{ couleur du caractere K de S dans le langage L }
Function TCol(L : LongInt; S : String; K : LongInt) : LongInt;
Begin
  LexLang := L;
  If LexLine(S, ST_NORMAL, True) = 0 Then ;
  TCol := Col[K];
End;

{ couleur du caractere K de S commence dans l'etat St }
Function TColS(L : LongInt; S : String; St, K : LongInt) : LongInt;
Begin
  LexLang := L;
  If LexLine(S, St, True) = 0 Then ;
  TColS := Col[K];
End;

{ etat de fin de la ligne S commencee dans l'etat St }
Function TSt(L : LongInt; S : String; St : LongInt) : LongInt;
Begin
  LexLang := L;
  TSt := LexLine(S, St, False);
End;

{ indice du projet de ce nom }
Function TP(N : String) : LongInt;
Begin
  TP := ProjByName(N);
End;

{ nombre d'elements du projet P (genre K, 0 : tous) }
Function TItems(P, K : LongInt) : LongInt;
Var J, N : LongInt;
Begin
  N := 0;
  For J := 0 To NItm - 1 Do
    If (Itm^[J].Proj = P) And ((K = 0) Or (Itm^[J].Kind = K)) Then Inc(N);
  TItems := N;
End;

Function THasItem(P : LongInt; Rel : String) : Boolean;
Var J : LongInt;
Begin
  THasItem := False;
  For J := 0 To NItm - 1 Do
    If (Itm^[J].Proj = P) And (UpStr(Itm^[J].Rel) = UpStr(Rel)) Then THasItem := True;
End;

Function TItemIdx(P : LongInt; Rel : String) : LongInt;
Var J : LongInt;
Begin
  TItemIdx := -1;
  For J := 0 To NItm - 1 Do
    If (Itm^[J].Proj = P) And (UpStr(Itm^[J].Rel) = UpStr(Rel)) Then TItemIdx := J;
End;

{ lignes du fichier F qui contiennent T }
Function TCount(F : LongInt; T : String) : LongInt;
Var K, N : LongInt;
Begin
  N := 0;
  For K := 0 To Tf[F].N - 1 Do If Pos(UpStr(T), UpStr(TLine(F, K))) > 0 Then Inc(N);
  TCount := N;
End;

Procedure TFile(P : String);
Begin
  If OutOpen(P, False, True) Then
  Begin
    OutLn('// ' + NameOf(P));
    If OutClose Then ;
  End;
End;

{ ecrire les fichiers d'essai }
Procedure TWriteFiles;
Var D : String;
Begin
  D := TestDir;
  If MakeDirs(D + 'App\Sub') Then ;
  If MakeDirs(D + 'App\Old') Then ;
  If MakeDirs(D + 'App\bin\Debug') Then ;
  If MakeDirs(D + 'App\obj') Then ;
  If MakeDirs(D + 'Lib') Then ;
  If MakeDirs(D + 'Shared') Then ;
  If MakeDirs(D + 'Cpp') Then ;
  If MakeDirs(D + 'Legacy') Then ;
  If MakeDirs(D + 'Lf') Then ;
  { solution 1 : BOM, CR LF, ligne vide au debut, dossiers imbriques }
  If OutOpen(D + 'Essai.sln', True, True) Then
  Begin
    OutLn('');
    OutLn('Microsoft Visual Studio Solution File, Format Version 12.00');
    OutLn('# Visual Studio Version 17');
    OutLn('VisualStudioVersion = 17.9.34723.18');
    OutLn('MinimumVisualStudioVersion = 10.0.40219.1');
    OutLn('Project("{9A19103F-16F7-4668-BE54-9A1E7A4F7556}") = "App", "App\App.csproj", "{11111111-1111-1111-1111-111111111111}"');
    OutLn(#9'ProjectSection(ProjectDependencies) = postProject');
    OutLn(#9#9'{44444444-4444-4444-4444-444444444444} = {44444444-4444-4444-4444-444444444444}');
    OutLn(#9'EndProjectSection');
    OutLn('EndProject');
    OutLn('Project("{9A19103F-16F7-4668-BE54-9A1E7A4F7556}") = "Lib", "Lib\Lib.csproj", "{22222222-2222-2222-2222-222222222222}"');
    OutLn('EndProject');
    OutLn('Project("{2150E333-8FDC-42A3-9474-1A3956D46DE8}") = "Solution Items", "Solution Items", "{33333333-3333-3333-3333-333333333333}"');
    OutLn(#9'ProjectSection(SolutionItems) = preProject');
    OutLn(#9#9'README.md = README.md');
    OutLn(#9#9'.editorconfig = .editorconfig');
    OutLn(#9'EndProjectSection');
    OutLn('EndProject');
    OutLn('Project("{8BC9CEB8-8B4A-11D0-8D11-00A0C91BC942}") = "Cpp", "Cpp\Cpp.vcxproj", "{44444444-4444-4444-4444-444444444444}"');
    OutLn('EndProject');
    OutLn('Project("{2150E333-8FDC-42A3-9474-1A3956D46DE8}") = "' + U8('H' + Chr(130) + 'ritage') + '", "' + U8('H' + Chr(130) + 'ritage') + '", "{55555555-5555-5555-5555-555555555555}"');
    OutLn('EndProject');
    OutLn('Project("{FAE04EC0-301F-11D3-BF4B-00C04F79EFBC}") = "Legacy", "Legacy\Legacy.csproj", "{66666666-6666-6666-6666-666666666666}"');
    OutLn('EndProject');
    OutLn('Project("{54435603-DBB4-11D2-8724-00A0C9A8B90C}") = "Setup", "Setup\Setup.vdproj", "{77777777-7777-7777-7777-777777777777}"');
    OutLn('EndProject');
    OutLn('Global');
    OutLn(#9'GlobalSection(SolutionConfigurationPlatforms) = preSolution');
    OutLn(#9#9'Debug|Any CPU = Debug|Any CPU');
    OutLn(#9#9'Debug|x64 = Debug|x64');
    OutLn(#9#9'Release|Any CPU = Release|Any CPU');
    OutLn(#9#9'Release|x64 = Release|x64');
    OutLn(#9'EndGlobalSection');
    OutLn(#9'GlobalSection(ProjectConfigurationPlatforms) = postSolution');
    OutLn(#9#9'{11111111-1111-1111-1111-111111111111}.Debug|Any CPU.ActiveCfg = Debug|Any CPU');
    OutLn(#9#9'{11111111-1111-1111-1111-111111111111}.Debug|Any CPU.Build.0 = Debug|Any CPU');
    OutLn(#9#9'{44444444-4444-4444-4444-444444444444}.Debug|Any CPU.ActiveCfg = Debug|Win32');
    OutLn(#9#9'{44444444-4444-4444-4444-444444444444}.Debug|Any CPU.Build.0 = Debug|Win32');
    OutLn(#9#9'{44444444-4444-4444-4444-444444444444}.Release|Any CPU.ActiveCfg = Release|Win32');
    OutLn(#9'EndGlobalSection');
    OutLn(#9'GlobalSection(SolutionProperties) = preSolution');
    OutLn(#9#9'HideSolutionNode = FALSE');
    OutLn(#9'EndGlobalSection');
    OutLn(#9'GlobalSection(NestedProjects) = preSolution');
    OutLn(#9#9'{66666666-6666-6666-6666-666666666666} = {55555555-5555-5555-5555-555555555555}');
    OutLn(#9#9'{55555555-5555-5555-5555-555555555555} = {33333333-3333-3333-3333-333333333333}');
    OutLn(#9'EndGlobalSection');
    OutLn(#9'GlobalSection(ExtensibilityGlobals) = postSolution');
    OutLn(#9#9'SolutionGuid = {ABCDEF01-2345-6789-ABCD-EF0123456789}');
    OutLn(#9'EndGlobalSection');
    OutLn(#9'GlobalSection(Inconnue) = preSolution');
    OutLn(#9#9'Cle = Valeur gardee telle quelle');
    OutLn(#9'EndGlobalSection');
    OutLn('EndGlobal');
    If OutClose Then ;
  End;
  { projet SDK : inclusions implicites, Remove, Link, reference, paquet }
  If OutOpen(D + 'App\App.csproj', False, True) Then
  Begin
    OutLn('<Project Sdk="Microsoft.NET.Sdk">');
    OutLn('');
    OutLn('  <PropertyGroup>');
    OutLn('    <OutputType>Exe</OutputType>');
    OutLn('    <TargetFramework>net8.0</TargetFramework>');
    OutLn('    <RootNamespace>Essai.App</RootNamespace>');
    OutLn('    <ImplicitUsings>enable</ImplicitUsings>');
    OutLn('  </PropertyGroup>');
    OutLn('');
    OutLn('  <PropertyGroup Condition="''$(Configuration)|$(Platform)''==''Debug|AnyCPU''">');
    OutLn('    <DefineConstants>$(DefineConstants);ESSAI_DBG</DefineConstants>');
    OutLn('  </PropertyGroup>');
    OutLn('');
    OutLn('  <ItemGroup>');
    OutLn('    <Compile Remove="Old\**" />');
    OutLn('    <Compile Include="..\Shared\Commun.cs" Link="Partage\Commun.cs" />');
    OutLn('  </ItemGroup>');
    OutLn('');
    OutLn('  <ItemGroup>');
    OutLn('    <ProjectReference Include="..\Lib\Lib.csproj" />');
    OutLn('  </ItemGroup>');
    OutLn('');
    OutLn('  <ItemGroup>');
    OutLn('    <PackageReference Include="Newtonsoft.Json" Version="13.0.3" />');
    OutLn('  </ItemGroup>');
    OutLn('');
    OutLn('</Project>');
    If OutClose Then ;
  End;
  TFile(D + 'App\Program.cs');
  TFile(D + 'App\Sub\Outil.cs');
  TFile(D + 'App\Old\Ancien.cs');
  TFile(D + 'App\bin\Debug\Genere.cs');
  TFile(D + 'App\obj\Genere2.cs');
  TFile(D + 'App\Notes.txt');
  TFile(D + 'Shared\Commun.cs');
  If OutOpen(D + 'Lib\Lib.csproj', True, True) Then
  Begin
    OutLn('<Project Sdk="Microsoft.NET.Sdk">');
    OutLn('  <PropertyGroup>');
    OutLn('    <TargetFramework>net8.0</TargetFramework>');
    OutLn('    <AssemblyName>Essai.Lib</AssemblyName>');
    OutLn('  </PropertyGroup>');
    OutLn('</Project>');
    If OutClose Then ;
  End;
  TFile(D + 'Lib\Class1.cs');
  { C# .NET Framework (ancien style) }
  If OutOpen(D + 'Legacy\Legacy.csproj', True, True) Then
  Begin
    OutLn('<?xml version="1.0" encoding="utf-8"?>');
    OutLn('<Project ToolsVersion="15.0" xmlns="http://schemas.microsoft.com/developer/msbuild/2003">');
    OutLn('  <PropertyGroup>');
    OutLn('    <OutputType>WinExe</OutputType>');
    OutLn('    <TargetFrameworkVersion>v4.7.2</TargetFrameworkVersion>');
    OutLn('    <AssemblyName>Legacy</AssemblyName>');
    OutLn('  </PropertyGroup>');
    OutLn('  <ItemGroup>');
    OutLn('    <Reference Include="System" />');
    OutLn('    <Reference Include="System.Xml, Version=4.0.0.0, Culture=neutral" />');
    OutLn('  </ItemGroup>');
    OutLn('  <ItemGroup>');
    OutLn('    <Compile Include="Form1.cs" />');
    OutLn('    <Compile Include="Properties\AssemblyInfo.cs" />');
    OutLn('  </ItemGroup>');
    OutLn('  <Import Project="$(MSBuildToolsPath)\Microsoft.CSharp.targets" />');
    OutLn('</Project>');
    If OutClose Then ;
  End;
  TFile(D + 'Legacy\Form1.cs');
  TFile(D + 'Legacy\NonInclus.cs');
  { C++ et .filters }
  If OutOpen(D + 'Cpp\Cpp.vcxproj', True, True) Then
  Begin
    OutLn('<?xml version="1.0" encoding="utf-8"?>');
    OutLn('<Project DefaultTargets="Build" xmlns="http://schemas.microsoft.com/developer/msbuild/2003">');
    OutLn('  <PropertyGroup Condition="''$(Configuration)|$(Platform)''==''Debug|Win32''" Label="Configuration">');
    OutLn('    <ConfigurationType>Application</ConfigurationType>');
    OutLn('    <PlatformToolset>v143</PlatformToolset>');
    OutLn('  </PropertyGroup>');
    OutLn('  <ItemDefinitionGroup Condition="''$(Configuration)|$(Platform)''==''Debug|Win32''">');
    OutLn('    <ClCompile>');
    OutLn('      <PreprocessorDefinitions>WIN32;_DEBUG;_CONSOLE;%(PreprocessorDefinitions)</PreprocessorDefinitions>');
    OutLn('      <AdditionalIncludeDirectories>inc;%(AdditionalIncludeDirectories)</AdditionalIncludeDirectories>');
    OutLn('    </ClCompile>');
    OutLn('  </ItemDefinitionGroup>');
    OutLn('  <ItemGroup>');
    OutLn('    <ClCompile Include="main.cpp" />');
    OutLn('    <ClCompile Include="outil.cpp" />');
    OutLn('  </ItemGroup>');
    OutLn('  <ItemGroup>');
    OutLn('    <ClInclude Include="outil.h" />');
    OutLn('  </ItemGroup>');
    OutLn('</Project>');
    If OutClose Then ;
  End;
  If OutOpen(D + 'Cpp\Cpp.vcxproj.filters', True, True) Then
  Begin
    OutLn('<?xml version="1.0" encoding="utf-8"?>');
    OutLn('<Project ToolsVersion="4.0" xmlns="http://schemas.microsoft.com/developer/msbuild/2003">');
    OutLn('  <ItemGroup>');
    OutLn('    <Filter Include="Source Files">');
    OutLn('      <UniqueIdentifier>{4FC737F1-C7A5-4376-A066-2A32D752A2FF}</UniqueIdentifier>');
    OutLn('    </Filter>');
    OutLn('  </ItemGroup>');
    OutLn('  <ItemGroup>');
    OutLn('    <ClCompile Include="main.cpp">');
    OutLn('      <Filter>Source Files</Filter>');
    OutLn('    </ClCompile>');
    OutLn('  </ItemGroup>');
    OutLn('</Project>');
    If OutClose Then ;
  End;
  { solution 2 : LF, sans BOM, "/" , sans section Global, sans saut final }
  If OutOpen(D + 'Lf\Lf.sln', False, False) Then
  Begin
    OutLn('Microsoft Visual Studio Solution File, Format Version 12.00');
    OutLn('# Visual Studio 15');
    OutLn('Project("{9A19103F-16F7-4668-BE54-9A1E7A4F7556}") = "App", "../App/App.csproj", "{11111111-1111-1111-1111-111111111111}"');
    If OutOk Then Write(OutF, 'EndProject');
    If OutClose Then ;
  End;
End;

Procedure RunTests;
Var P, Q, K, N, F, J : LongInt; S, D, G, Ty : String; Dg : TDiag; Build : Boolean;
    L : Array[0..MAXPRJ - 1] Of LongInt;
Begin
  TestOk := 0;
  TestBad := 0;
  Log(PRODUCT + ' ' + VERSION + ' /TEST');
  If TestDir = '' Then TestDir := 'VSTEST\';
  TWriteFiles;
  D := TestDir;

  Log('Chemins et chaines');
  TEq(NormPath('C:\A\.\B\..\C'), 'C:\A\C', 'NormPath');
  TEq(JoinPath('C:\SOL\', 'Proj\P.csproj'), 'C:\SOL\Proj\P.csproj', 'JoinPath relatif');
  TEq(JoinPath('C:\SOL\A\', '../B/X.cs'), 'C:\SOL\B\X.cs', 'JoinPath ..\ et /');
  TEq(RelPath('C:\SOL\A\', 'C:\SOL\B\X.CS'), '..\B\X.CS', 'RelPath ..\');
  TEq(RelPath('C:\SOL\', 'C:\SOL\App\App.csproj'), 'App\App.csproj', 'RelPath sous-repertoire');
  TEq(Name83('Bonjour.csproj'), 'BONJOUR.CSP', 'nom 8.3 .csproj');
  TEq(Name83('Geometrie.vcxproj.filters'), 'GEOMETRI.VCX', 'nom 8.3 .filters');
  TCheck(GlobMatch('**\*.cs', 'A\B\C.cs') And GlobMatch('**\*.cs', 'C.cs'), 'motif **\*.cs');
  TCheck(Not GlobMatch('*.cs', 'A\C.cs'), 'motif *.cs sans sous-repertoire');
  TCheck(GlobMatch('Old\**', 'Old\X\Y.cs') And Not GlobMatch('Old\**', 'New\Y.cs'), 'motif Old\**');
  S := Chr(144) + 'l' + Chr(130) + 'ments ' + Chr(133) + ' voir';
  TEq(U8To850(C850ToU8(S)), S, 'UTF-8 <-> 850');
  TEq(Disp(#$C3#$A9't'#$C3#$A9), Chr(130) + 't' + Chr(130), 'texte UTF-8 affiche');
  G := NewGuid;
  TCheck(IsGuid(G) And (G <> NewGuid) And (G[16] = '4'), 'GUID nouveau ' + G);
  TEq(XmlUnesc('&lt;a&gt; &amp; &quot;'), '<a> & "', 'entites XML');
  TEq(XAttr('Include="a.cs" Link=''b\c.cs''', 'link'), 'b\c.cs', 'attribut XML');

  Log('Solution .sln (BOM, CR LF, dossiers imbriques)');
  CurCfg := 'Debug'; CurPlat := 'Any CPU'; DefTarget := TG_OS2; StartProj := -1;
  TCheck(LoadSolution(D + 'Essai.sln'), 'lecture de Essai.sln ' + ModelErr);
  TEqI(NPrj, 7, 'projets et dossiers');
  TEq(SlnFmt, '12.00', 'Format Version');
  TEq(SlnVsMajor, '17', '# Visual Studio Version');
  TEq(SlnVsVer, '17.9.34723.18', 'VisualStudioVersion');
  TEq(SlnGuid, '{ABCDEF01-2345-6789-ABCD-EF0123456789}', 'SolutionGuid');
  TCheck(Tf[SlnTf].Bom And Tf[SlnTf].Crlf, 'BOM et CR LF reconnus');
  TEqI(NSlnCfg, 4, 'configurations de la solution');
  P := TP('App');
  TCheck((P >= 0) And (Prj^[P].Kind = PK_CSSDK) And Prj^[P].Loaded, 'App : C# style SDK charge');
  Q := TP('Cpp');
  TCheck((Q >= 0) And (Prj^[Q].Kind = PK_CPP) And Prj^[Q].Loaded, 'Cpp : C++ charge');
  K := TP('Legacy');
  TCheck((K >= 0) And (Prj^[K].Kind = PK_CSOLD) And Prj^[K].Loaded, 'Legacy : C# ancien style');
  N := TP('Setup');
  TCheck((N >= 0) And (Prj^[N].Kind = PK_OTHER) And Not Prj^[N].Loaded And (Prj^[N].Err <> ''), 'type inconnu : non pris en charge');
  F := TP('H' + Chr(130) + 'ritage');
  TCheck((F >= 0) And (Prj^[F].Kind = PK_FOLDER), 'dossier de solution au nom UTF-8');
  TCheck((F >= 0) And (K >= 0) And (Prj^[K].Parent = F) And (Prj^[F].Parent = TP('Solution Items')), 'NestedProjects (deux niveaux)');
  TEqI(TItems(TP('Solution Items'), IK_SOLITEM), 2, 'elements de solution');
  TCheck((NDep = 1) And (DepFrom[0] = P) And (DepTo[0] = Q), 'ProjectDependencies');
  S := ProjCfg(Q, Build);
  TCheck((S = 'Debug|Win32') And Build, 'configuration du projet C++ (Debug|Win32)');
  CurCfg := 'Release';
  S := ProjCfg(Q, Build);
  TCheck((S = 'Release|Win32') And Not Build, 'Release : projet C++ non genere (pas de Build.0)');
  CurCfg := 'Debug';
  TEqI(StartupProject, P, 'projet de demarrage par defaut');

  Log('Projet C# style SDK');
  TCheck(THasItem(P, 'Program.cs') And THasItem(P, 'Sub\Outil.cs'), 'inclusions implicites **\*.cs');
  TCheck(Not THasItem(P, 'bin\Debug\Genere.cs') And Not THasItem(P, 'obj\Genere2.cs'), 'bin\ et obj\ exclus');
  TCheck(Not THasItem(P, 'Old\Ancien.cs'), 'Compile Remove="Old\**"');
  K := TItemIdx(P, '..\Shared\Commun.cs');
  TCheck((K >= 0) And (Itm^[K].Tree = 'Partage\Commun.cs') And Not Itm^[K].Implicit, 'Compile Include avec Link');
  TCheck(THasItem(P, 'Notes.txt') And Not THasItem(P, 'App.csproj'), 'elements None implicites');
  TEq(Prj^[P].OutputType, 'Exe', 'OutputType');
  TEq(Prj^[P].TFw, 'net8.0', 'TargetFramework');
  TEq(Prj^[P].AsmName, 'App', 'AssemblyName par defaut');
  TEq(Prj^[P].RootNs, 'Essai.App', 'RootNamespace');
  TEq(Prj^[P].DefsDbg, 'ESSAI_DBG', 'DefineConstants (Debug)');
  TEq(Prj^[TP('Lib')].AsmName, 'Essai.Lib', 'AssemblyName explicite');
  N := 0;
  For K := 0 To NRef - 1 Do
    If (Refs^[K].Proj = P) And (Refs^[K].Kind = RF_PROJ) And (Refs^[K].Target = TP('Lib')) Then Inc(N);
  TEqI(N, 1, 'ProjectReference resolue');
  N := 0;
  For K := 0 To NRef - 1 Do
    If (Refs^[K].Proj = P) And (Refs^[K].Kind = RF_PKG) And (Refs^[K].Name = 'Newtonsoft.Json') And (Refs^[K].Path = '13.0.3') Then Inc(N);
  TEqI(N, 1, 'PackageReference et version');
  TCheck(IsExeProj(P) And Not IsExeProj(TP('Lib')), 'executable et bibliotheque');
  { SDK Web sans OutputType : executable (demande 332) }
  K := TP('Lib');
  If K >= 0 Then
  Begin
    S := Prj^[K].Sdk; Prj^[K].Sdk := 'Microsoft.NET.Sdk.Web';
    TCheck((Prj^[K].OutputType <> '') Or IsExeProj(K), 'SDK Web sans OutputType : executable (demande 332)');
    Prj^[K].Sdk := S;
  End;

  Log('Projet C# ancien style et projet C++');
  K := TP('Legacy');
  TEqI(TItems(K, IK_COMPILE), 2, 'Compile explicites');
  TCheck(Not THasItem(K, 'NonInclus.cs'), 'pas d''inclusion implicite');
  TEq(Prj^[K].TFw, 'v4.7.2', 'TargetFrameworkVersion');
  N := 0;
  For F := 0 To NRef - 1 Do If (Refs^[F].Proj = K) And (Refs^[F].Kind = RF_ASM) Then Inc(N);
  TEqI(N, 2, 'references d''assemblys');
  TEqI(TItems(Q, IK_COMPILE), 2, 'ClCompile');
  TEqI(TItems(Q, IK_INCLUDE), 1, 'ClInclude');
  K := TItemIdx(Q, 'main.cpp');
  TCheck((K >= 0) And (Itm^[K].Tree = 'Source Files\main.cpp'), 'filtre du .filters');
  TEq(Prj^[Q].ConfType, 'Application', 'ConfigurationType');
  TEq(Prj^[Q].DefsDbg, 'WIN32;_DEBUG;_CONSOLE', 'PreprocessorDefinitions sans %(...)');
  TEq(Prj^[Q].IncDirs, 'inc', 'AdditionalIncludeDirectories');

  Log('Arbre de l''Explorateur de solutions');
  N := PNFirst[P];
  TCheck((PNCount[P] > 4) And (PN^[N].Item < 0) And (PN^[N].Name = 'Partage'), 'dossiers d''abord : ' + PN^[N].Name);
  TCheck((PN^[N + 1].Level = 1) And (PN^[N + 1].Name = 'Commun.cs'), 'fichier du dossier (niveau 1)');
  K := -1;
  For F := PNFirst[P] To PNFirst[P] + PNCount[P] - 1 Do If UpStr(PN^[F].Name) = 'NOTES.TXT' Then K := F;
  TCheck((K > N + 3) And (PN^[K].Level = 0), 'fichiers apres les dossiers');

  Log('Enregistrement sans perte');
  TCheck(SaveTxtAs(SlnTf, D + 'Copie.sln') And SameFiles(D + 'Essai.sln', D + 'Copie.sln'), '.sln identique octet pour octet');
  TCheck(SaveTxtAs(Prj^[P].Tf, D + 'Copie1.xml') And SameFiles(D + 'App\App.csproj', D + 'Copie1.xml'), '.csproj identique');
  TCheck(SaveTxtAs(Prj^[Q].Tf, D + 'Copie2.xml') And SameFiles(D + 'Cpp\Cpp.vcxproj', D + 'Copie2.xml'), '.vcxproj (BOM) identique');
  TCheck(LoadSolution(D + 'Lf\Lf.sln'), 'solution LF, "/" et sans Global');
  TCheck(Not Tf[SlnTf].Bom And Not Tf[SlnTf].Crlf And Not Tf[SlnTf].FinalNL, 'LF, sans BOM, sans saut final');
  TCheck((NPrj = 1) And Prj^[0].Loaded And (Prj^[0].Path = '..\App\App.csproj'), 'chemin "../" du projet');
  TCheck(SaveTxtAs(SlnTf, D + 'Copie3.sln') And SameFiles(D + 'Lf\Lf.sln', D + 'Copie3.sln'), 'solution LF identique');

  Log('Modifications');
  TCheck(LoadSolution(D + 'Essai.sln'), 'relecture');
  P := TP('App');
  TCheck(ProjAddFile(P, 'Sub\Nouveau.cs') And Not Tf[Prj^[P].Tf].Dirty, 'nouveau .cs implicite : projet inchange');
  K := TP('Legacy');
  N := Tf[Prj^[K].Tf].N;
  TCheck(ProjAddFile(K, 'Ajout.cs') And (Tf[Prj^[K].Tf].N = N + 1), 'ajout d''un Compile (ancien style)');
  TEq(TLine(Prj^[K].Tf, 14), '    <Compile Include="Ajout.cs" />', 'ligne inseree et retrait');
  F := TItemIdx(P, 'Sub\Outil.cs');
  TCheck(ProjExclude(F), 'exclure un fichier implicite');
  TCheck(TCount(Prj^[P].Tf, '<Compile Remove="Sub\Outil.cs" />') = 1, 'Compile Remove ajoute');
  F := TItemIdx(K, 'Form1.cs');
  TCheck(ProjExclude(F) And (TCount(Prj^[K].Tf, 'Form1.cs') = 0), 'exclure un Compile explicite');
  TCheck(ProjSetProp(P, 'OutputType', 'WinExe', False) And (TCount(Prj^[P].Tf, '<OutputType>WinExe</OutputType>') = 1), 'propriete changee');
  TCheck(ProjSetProp(P, 'AssemblyName', 'Essai', False) And (TCount(Prj^[P].Tf, '    <AssemblyName>Essai</AssemblyName>') = 1), 'propriete ajoutee');
  TCheck(ProjAddRef(P, K) And (TCount(Prj^[P].Tf, '<ProjectReference Include="..\Legacy\Legacy.csproj" />') = 1), 'reference de projet ajoutee');
  N := Tf[SlnTf].N;
  G := NewGuid;
  TCheck(SlnAddProject('Nouveau', 'Nouveau\Nouveau.csproj', G_CSSDK, G, ''), 'projet ajoute a la solution');
  TEqI(Tf[SlnTf].N, N + 2 + 2 * NSlnCfg, 'lignes Project et configurations');
  TCheck(SlnAddSolItem(TP('Solution Items'), 'LISEZMOI.md'), 'element de solution ajoute');
  TCheck(SlnRenameProject(TP('Lib'), 'Bibli', 'Lib\Lib.csproj'), 'projet renomme');
  TCheck(SaveModel, 'enregistrement des modifications ' + EditErr);
  TCheck(LoadSolution(D + 'Essai.sln'), 'relecture apres modifications');
  P := TP('App');
  TCheck(Not THasItem(P, 'Sub\Outil.cs') And THasItem(P, 'Program.cs'), 'exclusion relue');
  TEq(Prj^[P].OutputType, 'WinExe', 'propriete relue');
  TCheck((TP('Nouveau') >= 0) And (TP('Bibli') >= 0), 'projets ajoute et renomme relus');
  TEqI(TItems(TP('Solution Items'), IK_SOLITEM), 3, 'elements de solution relus');
  TCheck(TCount(SlnTf, 'Cle = Valeur gardee telle quelle') = 1, 'section inconnue conservee');
  TCheck(SlnRemoveProject(TP('Nouveau')) And (TCount(SlnTf, Copy(G, 1, 30)) = 0), 'projet retire (et ses configurations)');
  TCheck(SlnRemoveProject(TP('Legacy')) And (TCount(SlnTf, '{66666666') = 0), 'projet imbrique retire');

  Log('Nouveaux projets');
  S := CreateProject(TP_CSCON, D + 'Neuf\Console1', 'Console1', G, Ty);
  TCheck((S <> '') And FileExists(D + 'Neuf\Console1\Program.cs'), 'modele Application console');
  TCheck(WriteEmptySln(D + 'Neuf\Neuf.sln') And LoadSolution(D + 'Neuf\Neuf.sln'), 'solution vide');
  TEqI(NPrj, 0, 'aucun projet');
  TCheck(SlnAddProject('Console1', 'Console1\Console1.csproj', Ty, G, ''), 'projet ajoute');
  S := CreateProject(TP_CSLIB, D + 'Neuf\Biblio1', 'Biblio1', G, Ty);
  TCheck((S <> '') And SlnAddProject('Biblio1', 'Biblio1\Biblio1.csproj', Ty, G, ''), 'modele Bibliotheque de classes');
  S := CreateProject(TP_CPPCON, D + 'Neuf\Cpp1', 'Cpp1', G, Ty);
  TCheck((S <> '') And SlnAddProject('Cpp1', 'Cpp1\Cpp1.vcxproj', Ty, G, ''), 'modele Application console C++');
  TCheck(SaveModel And LoadSolution(D + 'Neuf\Neuf.sln'), 'solution creee relue');
  TEqI(NPrj, 3, 'trois projets');
  TCheck(IsExeProj(TP('Console1')) And Not IsExeProj(TP('Biblio1')) And IsExeProj(TP('Cpp1')), 'genres des projets crees');
  TCheck(THasItem(TP('Console1'), 'Program.cs') And THasItem(TP('Biblio1'), 'Class1.cs'), 'sources des modeles');
  K := TItemIdx(TP('Cpp1'), 'Cpp1.cpp');
  TCheck((K >= 0) And (Itm^[K].Tree = 'Fichiers sources\Cpp1.cpp'), 'C++ : fichier et filtre');
  TCheck(TCount(SlnTf, '.Debug|Any CPU.Build.0 = Debug|Any CPU') = 2, 'configurations C#');
  TCheck(TCount(SlnTf, '.Debug|Any CPU.ActiveCfg = Debug|Win32') = 1, 'configuration C++ (Win32)');
  TCheck(ProjAddRef(TP('Console1'), TP('Biblio1')) And SaveModel And LoadSolution(D + 'Neuf\Neuf.sln'), 'reference ajoutee et relue');

  Log('Lignes de commande');
  CscPath := 'C:\CSC.EXE'; CppcPath := 'C:\CPPC.EXE'; GitPath := 'C:\GIT.EXE';
  CurCfg := 'Debug'; CurPlat := 'Any CPU';
  P := TP('Console1');
  TCheck(CscArgs(P, ''), 'CSC : projet console');
  TCheck(ArgHas('/nologo /prg /fullpaths /errorlimit:100 /platform:os2'), 'CSC : options et plateforme OS/2');
  TCheck(ArgHas('/out:bin\Debug\Console1.exe'), 'CSC : /out: bin\Debug\ (relatif au projet)');
  TCheck(ArgHas('/debug+ /define:DEBUG;TRACE'), 'CSC : /define:DEBUG;TRACE');
  { le disque C: du CD rend les noms en majuscules : comparer sans casse }
  K := -1; N := -1;
  For J := 0 To ArgNL - 1 Do
  Begin
    If (K < 0) And (Pos('CLASS1.CS', UpStr(ArgL[J])) > 0) Then K := J;
    If (N < 0) And (Pos('PROGRAM.CS', UpStr(ArgL[J])) > 0) Then N := J;
  End;
  TCheck((K >= 0) And (N > K), 'CSC : bibliotheque referencee avant le programme');
  CurCfg := 'Release'; CurPlat := 'Windows';
  TCheck(CscArgs(P, '') And ArgHas('/platform:win32') And ArgHas('/optimize+ /define:TRACE') And ArgHas('bin\Release\'), 'CSC : Release et Windows');
  CurPlat := 'DOS';
  TCheck(CscArgs(P, '') And ArgHas('/platform:dos'), 'CSC : DOS');
  TCheck(CscArgs(P, '') And (ArgNL > 6) And (ArgL[0] = '/nologo') And (ArgSize < 240), 'CSC : arguments un par un, ligne courte');
  TCheck(WriteRsp(P) And (Copy(ArgText, 1, 1) = '@') And FileExists(RspFile(P)), 'CSC : fichier de reponse @');
  CurCfg := 'Debug'; CurPlat := 'Any CPU';
  TCheck(CscArgs(TP('Biblio1'), 'C:\OBJ\VERIFLIB.CS') And ArgHas('/syntaxonly') And ArgHas('VERIFLIB.CS') And Not ArgHas('/out:'), 'CSC : bibliotheque verifiee');
  TCheck(CscArgs(TP('Biblio1'), '') And ArgHas('/target:library') And ArgHas('/out:bin\Debug\Biblio1.dll') And
         Not ArgHas('/syntaxonly'), 'CSC : bibliotheque -> /target:library et Biblio1.dll (demande 325)');
  TCheck(CppcArgs(TP('Cpp1')) And ArgHas('/NOLOGO /PRG /FULLPATHS /ERRLIMIT:100 /T:OS2') And ArgHas('Cpp1.cpp'), 'CPPC : options et source');
  TCheck(ArgHas('/D:_DEBUG') And ArgHas('/D:_CONSOLE') And ArgHas('Debug\Cpp1.exe'), 'CPPC : definitions et /O:');
  TCheck(LoadSolution(D + 'Essai.sln') And CppcArgs(TP('Cpp')) And Not ArgHas('/D:WIN32') And ArgHas('/I:') And
         Not ArgHas('outil.h'), 'CPPC : sans WIN32, /I:, pas d''en-tete');
  ArgBegin('C:\CSC.EXE');
  ArgAddQ('/out:C:\A B\x.exe');
  TEq(ArgText, '"/out:C:\A B\x.exe"', 'argument avec blanc entre guillemets');
  GitBegin;
  ArgAdd('status --porcelain -b');
  TEq(ArgText, '-c color.ui=false status --porcelain -b', 'git : sans couleurs');

  Log('Diagnostics');
  TCheck(ParseDiag('C:\VITRINE\PROGRAM.CS(12,5): erreur CS1002: ; attendu', Dg), 'CSC : erreur');
  TCheck((Dg.Kind = MK_ERR) And (Dg.FileN = 'C:\VITRINE\PROGRAM.CS') And (Dg.Line = 12) And (Dg.Col = 5) And
         (Dg.Code = 'CS1002') And (Dg.Msg = '; attendu'), 'CSC : fichier, ligne, colonne, code, message');
  TCheck(ParseDiag('C:\X\A.CS(3,9): avertissement CS0168: La variable ''x'' est d' + Chr(130) + 'clar' + Chr(130) + 'e', Dg) And
         (Dg.Kind = MK_WARN) And (Dg.Code = 'CS0168'), 'CSC : avertissement');
  TCheck(ParseDiag('CSC: erreur CS2001: Fichier source introuvable', Dg) And (Dg.FileN = '') And (Dg.Line = 0), 'CSC : erreur sans position');
  TCheck(ParseDiag('C:\VITRINE\MAIN.CPP(7,3): erreur: identificateur inconnu', Dg) And (Dg.Code = '') And
         (Dg.Line = 7) And (Dg.Msg = 'identificateur inconnu'), 'CPPC : erreur sans code');
  TCheck(ParseDiag('CPPC: erreur: fichier introuvable : X.CPP', Dg) And (Dg.Kind = MK_ERR), 'CPPC : erreur sans position');
  TCheck(Not ParseDiag('Compilation r' + Chr(130) + 'ussie : 0 erreur(s), 0 avertissement(s)', Dg), 'bilan : pas un diagnostic');
  TCheck((IsSummary('Compilation r' + Chr(130) + 'ussie : 0 erreur(s)') = 1) And (IsSummary('Compilation ' + Chr(130) + 'chou' + Chr(130) + 'e : 1 erreur(s)') = 2) And
         (IsSummary('Compilation echouee : 1 erreur(s)') = 2), 'bilans de CSC et de CPPC');

  Log('Git');
  NGc := 0;
  GitRoot := 'C:\DEPOT\';
  GitIsRepo := True;
  TCheck(ParseStatusLine('## main...origin/main [ahead 2, behind 1]') And (GitBranch = 'main') And (GitUpstream = 'origin/main') And
         (GitAhead = 2) And (GitBehind = 1), 'en-tete de branche');
  TCheck(ParseStatusLine('## No commits yet on master') And (GitBranch = 'master'), 'depot sans validation');
  TCheck(ParseStatusLine(' M src/Program.cs') And (Gc^[0].X = ' ') And (Gc^[0].Y = 'M') And (Gc^[0].Path = 'src/Program.cs'), 'fichier modifie');
  TCheck(ParseStatusLine('A  Nouveau.cs') And ParseStatusLine('?? obj/') And ParseStatusLine('R  Ancien.cs -> Renomme.cs'), 'ajout, non suivi, renomme');
  TEq(Gc^[3].Path, 'Renomme.cs', 'nouveau nom du renomme');
  TCheck(ParseStatusLine('?? "Fichier \303\251t\303\251.txt"') And (Disp(Gc^[4].Path) = 'Fichier ' + Chr(130) + 't' + Chr(130) + '.txt'), 'chemin entre guillemets (octal UTF-8)');
  TCheck((GitStateOf('C:\DEPOT\SRC\PROGRAM.CS') = 'M') And (GitStateOf('C:\DEPOT\obj\Debug\x.obj') = '?') And
         (GitStateOf('C:\DEPOT\Nouveau.cs') = 'A') And (GitStateOf('C:\DEPOT\Autre.cs') = ' '), 'etat d''un fichier');
  TEq(StripAnsi(#27'[32m+ajout'#27'[m'), '+ajout', 'sequences ANSI retirees');
  TEq(GitUnquote('"a\tb"'), 'a'#9'b', 'echappements de git');

  Log('Coloration');
  TEqI(TCol(LG_CS, 'public class A { }', 1), C_KW, 'C# : mot-clef');
  TEqI(TCol(LG_CS, 'string s = "x";', 1), C_TYPE, 'C# : type');
  TEqI(TCol(LG_CS, 'string s = "x";', 12), C_STR, 'C# : chaine');
  TEqI(TCol(LG_CS, 'int a; // note', 10), C_CMT, 'C# : commentaire');
  TEqI(TCol(LG_CS, 'var s = $"{a}";', 11), C_HOLE, 'C# : chaine interpolee');
  TEqI(TCol(LG_CPP, '#include <iostream>', 2), C_DIR, 'C++ : directive');
  TEqI(TCol(LG_CPP, 'std::cout << 42;', 1), C_TYPE, 'C++ : std');
  TEqI(TCol(LG_CPP, 'std::cout << 42;', 14), C_NUM, 'C++ : nombre');
  TEqI(TCol(LG_XML, '<Compile Include="a.cs" />', 2), C_TAG, 'XML : balise');
  TEqI(TCol(LG_XML, '<Compile Include="a.cs" />', 10), C_ATTR, 'XML : attribut');
  TEqI(TCol(LG_XML, '<Compile Include="a.cs" />', 19), C_STR, 'XML : valeur');
  LexLang := LG_XML;
  TEqI(LexLine('<!-- debut', ST_NORMAL, False), ST_XCMT, 'XML : commentaire sur plusieurs lignes');
  TEqI(TCol(LG_JSON, '"nom": 12', 2), C_TAG, 'JSON : cle');
  TEqI(TCol(LG_JSON, '"nom": 12', 8), C_NUM, 'JSON : nombre');
  TEqI(TCol(LG_MD, '# Titre', 3), C_HEAD, 'Markdown : titre');
  TEqI(TCol(LG_DIFF, '+ligne', 2), C_ADD, 'diff : ajout');
  TEqI(TCol(LG_DIFF, '-ligne', 2), C_DEL, 'diff : retrait');
  TEqI(TCol(LG_SLN, 'Project("{X}") = "A"', 1), C_KW, 'solution : Project');
  TEqI(LangOf('BONJOUR.CSP'), LG_XML, 'langage d''un .CSP (nom 8.3)');
  { pages Web (demande 322) }
  TEqI(LangOf('admin.aspx'), LG_ASPX, 'langage d''un .aspx');
  TEqI(LangOf('INDEX.HTM'), LG_HTML, 'langage d''un .HTM');
  TEqI(LangOf('admin.css'), LG_CSS, 'langage d''un .css');
  TEqI(LangOf('site.js'), LG_JS, 'langage d''un .js');
  TEqI(LangOf('default.asp'), LG_ASP, 'langage d''un .asp');
  TEqI(LangOf('Index.cshtml'), LG_RAZOR, 'langage d''un .cshtml');
  TEq(LangName(LG_ASPX), 'ASP.NET', 'nom du langage ASP.NET (barre d''etat)');
  TEqI(TCol(LG_HTML, '<div class="a">x &amp; y</div>', 1), C_HTMD, 'HTML : <');
  TEqI(TCol(LG_HTML, '<div class="a">x &amp; y</div>', 2), C_HTAG, 'HTML : element');
  TEqI(TCol(LG_HTML, '<div class="a">x &amp; y</div>', 6), C_ATTR, 'HTML : attribut');
  TEqI(TCol(LG_HTML, '<div class="a">x &amp; y</div>', 13), C_HVAL, 'HTML : valeur');
  TEqI(TCol(LG_HTML, '<div class="a">x &amp; y</div>', 16), C_TEXT, 'HTML : texte');
  TEqI(TCol(LG_HTML, '<div class="a">x &amp; y</div>', 18), C_ENT, 'HTML : entite');
  TEqI(TCol(LG_HTML, '<!DOCTYPE html>', 3), C_HTAG, 'HTML : DOCTYPE');
  TEqI(TSt(LG_HTML, '<!-- debut', 0), HM_CMT, 'HTML : commentaire sur plusieurs lignes');
  TEqI(TColS(LG_HTML, 'fin --> <b>', HM_CMT, 1), C_CMT, 'HTML : fin du commentaire');
  TEqI(TColS(LG_HTML, 'fin --> <b>', HM_CMT, 9), C_HTMD, 'HTML : balise apres le commentaire');
  TEqI(TCol(LG_HTML, '<div style="float: left">', 13), C_ATTR, 'HTML : style=, propriete CSS');
  TEqI(TCol(LG_HTML, '<div style="float: left">', 20), C_HVAL, 'HTML : style=, valeur CSS');
  TEqI(TCol(LG_HTML, '<a onclick="return false;">', 13), C_KW, 'HTML : onclick=, JavaScript');
  TEqI(TSt(LG_HTML, '<script type="text/javascript">', 0), HM_SCRIPT, 'HTML : bloc <script>');
  TEqI(TColS(LG_HTML, 'var x = "a"; // c', HM_SCRIPT, 1), C_KW, 'HTML : <script>, mot-clef');
  TEqI(TColS(LG_HTML, 'var x = "a"; // c', HM_SCRIPT, 9), C_STR, 'HTML : <script>, chaine');
  TEqI(TColS(LG_HTML, 'var x = "a"; // c', HM_SCRIPT, 14), C_CMT, 'HTML : <script>, commentaire');
  TEqI(TSt(LG_HTML, '/* debut', HM_SCRIPT), HState(HM_SCRIPT, ST_CMT, 0), 'HTML : /* */ dans <script>');
  TEqI(TSt(LG_HTML, 'x(); </script>', HM_SCRIPT), HM_TEXT, 'HTML : fin de <script>');
  TEqI(TColS(LG_HTML, '</script>', HM_SCRIPT, 3), C_HTAG, 'HTML : </script>');
  TEqI(TSt(LG_HTML, '<style>', 0), HM_STYLE, 'HTML : bloc <style>');
  TEqI(TColS(LG_HTML, 'body { color: red; }', HM_STYLE, 1), C_SEL, 'HTML : <style>, selecteur');
  TEqI(TColS(LG_HTML, 'body { color: red; }', HM_STYLE, 8), C_ATTR, 'HTML : <style>, propriete');
  TEqI(TColS(LG_HTML, 'body { color: red; }', HM_STYLE, 15), C_HVAL, 'HTML : <style>, valeur');
  TEqI(TSt(LG_HTML, '<input type="text"', 0), HM_TAG, 'HTML : balise sur plusieurs lignes');
  TEqI(TColS(LG_HTML, '  value="a" />', HM_TAG, 3), C_ATTR, 'HTML : attribut sur la ligne suivante');
  TEqI(TCol(LG_ASPX, '<%@ Page Language="C#" %>', 1), C_ASPD, 'ASP.NET : <%@');
  TEqI(TCol(LG_ASPX, '<%@ Page Language="C#" %>', 5), C_HTAG, 'ASP.NET : directive');
  TEqI(TCol(LG_ASPX, '<%@ Page Language="C#" %>', 10), C_ATTR, 'ASP.NET : attribut de la directive');
  TEqI(TCol(LG_ASPX, '<%@ Page Language="C#" %>', 19), C_HVAL, 'ASP.NET : valeur de la directive');
  TEqI(TCol(LG_ASPX, '<%@ Page Language="C#" %>', 24), C_ASPD, 'ASP.NET : %>');
  TEqI(TCol(LG_ASPX, '<%= DateTime.Now %>', 3), C_ASPD, 'ASP.NET : <%=');
  TEqI(TCol(LG_ASPX, '<%= DateTime.Now %>', 5), C_TYPE, 'ASP.NET : C# dans <%= %>');
  TEqI(TCol(LG_ASPX, '<asp:Label Text=''<%# Eval("Nom") %>'' />', 2), C_HTAG, 'ASP.NET : <asp:Label>');
  TEqI(TCol(LG_ASPX, '<asp:Label Text=''<%# Eval("Nom") %>'' />', 18), C_ASPD, 'ASP.NET : <%# dans un attribut');
  TEqI(TCol(LG_ASPX, '<asp:Label Text=''<%# Eval("Nom") %>'' />', 27), C_STR, 'ASP.NET : chaine C# dans un attribut');
  TEqI(TCol(LG_ASPX, '<%-- note --%>', 6), C_CMT, 'ASP.NET : commentaire serveur');
  TEqI(TSt(LG_ASPX, '<% if (x) {', 0), HM_SRV, 'ASP.NET : bloc <% %> sur plusieurs lignes');
  TEqI(TColS(LG_ASPX, '} %> <p>', HM_SRV, 3), C_ASPD, 'ASP.NET : fin du bloc');
  TEqI(TColS(LG_ASPX, '} %> <p>', HM_SRV, 6), C_HTMD, 'ASP.NET : HTML apres le bloc');
  TEqI(TSt(LG_ASPX, '<script runat="server">', 0), HState(HM_SCRIPT, 0, 3), 'ASP.NET : <script runat="server">');
  TEqI(TColS(LG_ASPX, 'string s;', HState(HM_SCRIPT, 0, 3), 1), C_TYPE, 'ASP.NET : C# du script serveur');
  TEqI(TColS(LG_ASPX, 'var id = ''<%= x.ClientID %>'';', HM_SCRIPT, 11), C_ASPD, 'ASP.NET : <%= dans du JavaScript');
  TEqI(TCol(LG_ASP, '<% Response.Write "x" %>', 4), C_TYPE, 'ASP : VBScript');
  TEqI(TCol(LG_ASP, '<% Response.Write "x" %>', 19), C_STR, 'ASP : chaine VBScript');
  TEqI(TCol(LG_VBS, 'Dim a '' note', 1), C_KW, 'VBScript : mot-clef');
  TEqI(TCol(LG_VBS, 'Dim a '' note', 7), C_CMT, 'VBScript : commentaire');
  TEqI(TCol(LG_CSS, '#menu a:hover { color: #fff !important; }', 8), C_SEL, 'CSS : selecteur');
  TEqI(TCol(LG_CSS, '#menu a:hover { color: #fff !important; }', 18), C_ATTR, 'CSS : propriete');
  TEqI(TCol(LG_CSS, '#menu a:hover { color: #fff !important; }', 25), C_HVAL, 'CSS : valeur');
  TEqI(TCol(LG_CSS, '#menu a:hover { color: #fff !important; }', 30), C_KW, 'CSS : !important');
  TEqI(TCol(LG_CSS, '@media screen {', 1), C_KW, 'CSS : @media');
  TEqI(TSt(LG_CSS, '@media screen {', 0), 2, 'CSS : profondeur des accolades');
  TEqI(TColS(LG_CSS, '  p { margin: 0 }', 2, 3), C_SEL, 'CSS : selecteur dans @media');
  TEqI(TSt(LG_CSS, '/* debut', 0), 1, 'CSS : commentaire sur plusieurs lignes');
  TEqI(TCol(LG_JS, 'let s = ''a'' + `b${x}`;', 1), C_KW, 'JavaScript : mot-clef');
  TEqI(TCol(LG_JS, 'let s = ''a'' + `b${x}`;', 10), C_STR, 'JavaScript : chaine ''...''');
  TEqI(TCol(LG_JS, 'let s = ''a'' + `b${x}`;', 17), C_HOLE, 'JavaScript : ${ } d''un gabarit');
  TEqI(TCol(LG_JS, 'let s = ''a'' + `b${x}`;', 21), C_STR, 'JavaScript : fin du gabarit');
  TEqI(TCol(LG_JS, 'document.getElementById("x");', 1), C_TYPE, 'JavaScript : document');
  TEqI(TCol(LG_RAZOR, '<p>@Model.Name</p>', 4), C_ASPD, 'Razor : @');
  TEqI(TCol(LG_RAZOR, '<p>@Model.Name</p>', 15), C_HTMD, 'Razor : HTML apres l''expression');
  TEqI(TCol(LG_RAZOR, 'a@b.com', 2), C_TEXT, 'Razor : adresse de courriel');
  TEqI(TCol(LG_RAZOR, '@* note *@', 4), C_CMT, 'Razor : commentaire');
  TEqI(TSt(LG_RAZOR, '@{', 0), HState(HM_SRV, 0, 1), 'Razor : bloc @{ sur plusieurs lignes');
  TEqI(TColS(LG_RAZOR, '  var x = 1; }', HState(HM_SRV, 0, 1), 14), C_ASPD, 'Razor : fin du bloc');
  { PHP (demande 324) }
  TEqI(LangOf('index.php'), LG_PHP, 'langage d''un .php');
  TEq(LangName(LG_PHP), 'PHP', 'nom du langage PHP');
  TEqI(TCol(LG_PHP, '<?php echo $nom; ?>', 1), C_ASPD, 'PHP : <?php');
  TEqI(TCol(LG_PHP, '<?php echo $nom; ?>', 7), C_KW, 'PHP : echo');
  TEqI(TCol(LG_PHP, '<?php echo $nom; ?>', 12), C_VAR, 'PHP : $variable');
  TEqI(TCol(LG_PHP, '<?php echo $nom; ?>', 18), C_ASPD, 'PHP : ?>');
  TEqI(TCol(LG_PHP, '<p><?= $x ?></p>', 4), C_ASPD, 'PHP : <?=');
  TEqI(TCol(LG_PHP, '<p><?= $x ?></p>', 8), C_VAR, 'PHP : variable dans <?= ?>');
  TEqI(TCol(LG_PHP, '<p><?= $x ?></p>', 13), C_HTMD, 'PHP : HTML apres ?>');
  TEqI(TCol(LG_PHP, '<b>texte</b>', 2), C_HTAG, 'PHP : HTML hors du code');
  TEqI(TCol(LG_PHP, '<?xml version="1.0"?>', 3), C_HTAG, 'PHP : <?xml n''est pas du PHP');
  TEqI(TCol(LG_PHP, '<a href="<?= $url ?>">', 10), C_ASPD, 'PHP : <?= ?> dans un attribut');
  TEqI(TColS(LG_PHP, 'function f($a) { return "x $a {$b->c}"; } // fin', HM_SRV, 1), C_KW, 'PHP : function');
  TEqI(TColS(LG_PHP, 'function f($a) { return "x $a {$b->c}"; } // fin', HM_SRV, 12), C_VAR, 'PHP : parametre');
  TEqI(TColS(LG_PHP, 'function f($a) { return "x $a {$b->c}"; } // fin', HM_SRV, 25), C_STR, 'PHP : chaine "..."');
  TEqI(TColS(LG_PHP, 'function f($a) { return "x $a {$b->c}"; } // fin', HM_SRV, 28), C_VAR, 'PHP : $var dans "..."');
  TEqI(TColS(LG_PHP, 'function f($a) { return "x $a {$b->c}"; } // fin', HM_SRV, 31), C_HOLE, 'PHP : {$...} dans "..."');
  TEqI(TColS(LG_PHP, 'function f($a) { return "x $a {$b->c}"; } // fin', HM_SRV, 43), C_CMT, 'PHP : commentaire //');
  TEqI(TColS(LG_PHP, '# commentaire', HM_SRV, 3), C_CMT, 'PHP : commentaire #');
  TEqI(TColS(LG_PHP, '$s = ''a\''b'';', HM_SRV, 6), C_STR, 'PHP : chaine ''...''');
  TEqI(TColS(LG_PHP, '$s = ''a\''b'';', HM_SRV, 8), C_ESC, 'PHP : \'' dans ''...''');
  TEqI(TColS(LG_PHP, '$s = ''a\''b'';', HM_SRV, 11), C_STR, 'PHP : fin de ''...''');
  TEqI(TColS(LG_PHP, 'if (FOREACH) { }', HM_SRV, 5), C_KW, 'PHP : mot-clef sans casse');
  TEqI(TColS(LG_PHP, '$n = 42;', HM_SRV, 6), C_NUM, 'PHP : nombre');
  TEqI(TSt(LG_PHP, '/* debut', HM_SRV), HState(HM_SRV, ST_CMT, 0), 'PHP : /* */ sur plusieurs lignes');
  TEqI(TSt(LG_PHP, '$t = <<<EOT', HM_SRV), HState(HM_SRV, ST_HEREDOC, 0), 'PHP : heredoc');
  TEqI(TColS(LG_PHP, 'Bonjour $nom', HState(HM_SRV, ST_HEREDOC, 0), 9), C_VAR, 'PHP : $var dans un heredoc');
  TEqI(TSt(LG_PHP, 'EOT;', HState(HM_SRV, ST_HEREDOC, 0)), HM_SRV, 'PHP : fin du heredoc');
  TEqI(TSt(LG_PHP, '$t = <<<''EOT''', HM_SRV), HState(HM_SRV, ST_NOWDOC, 0), 'PHP : nowdoc');
  TEqI(TColS(LG_PHP, 'x $nom', HState(HM_SRV, ST_NOWDOC, 0), 3), C_STR, 'PHP : pas de $var dans un nowdoc');
  TEqI(TSt(LG_PHP, 'echo 1; ?>', HM_SRV), HM_TEXT, 'PHP : ?> termine le code');
  TEqI(TSt(LG_PHP, '<?php', 0), HM_SRV, 'PHP : <?php seul sur sa ligne');

  Log('');
  Log('DEVENV /TEST : ' + IStr(TestOk + TestBad) + ' essais, ' + IStr(TestBad) + ' echec(s)');
  If TestBad = 0 Then Log('TOUT VA BIEN');
End;

{ ==================================================================== }
{ Interface : constantes, etat de la fenetre principale                }
{ ==================================================================== }

Function WinQueryActiveWindow(HD : LongInt) : LongInt; External 'PMWIN';
Function WinQueryFocus(HD : LongInt) : LongInt; External 'PMWIN';

Const
  { --- commandes (menus, barre d'outils, touches) --- }
  { Fichier }
  CM_NEWPROJ = 101; CM_OPENSLN = 102; CM_OPENFOLDER = 103; CM_OPENFILE = 104; CM_CLONE = 105;
  CM_STARTWIN = 106; CM_ADDNEWPROJ = 107; CM_ADDEXISTPROJ = 108; CM_CLOSE = 109; CM_CLOSESLN = 110;
  CM_SAVE = 111; CM_SAVEAS = 112; CM_SAVEALL = 113; CM_NEWFILE = 114; CM_EXIT = 119;
  CM_DLOAD = 115;                      { Telecharger un projet... (demande 319) }
  CM_RECMENU = 120; CM_REC0 = 121; CM_RECNONE = 129;
  { Edition }
  CM_UNDO = 201; CM_REDO = 202; CM_CUT = 203; CM_COPY = 204; CM_PASTE = 205; CM_CLEAR = 206;
  CM_SELALL = 207; CM_FIND = 208; CM_FINDNEXT = 209; CM_REPLACE = 210; CM_GOTO = 211;
  CM_COMMENT = 212; CM_UNCOMMENT = 213; CM_INDENT = 214; CM_UNINDENT = 215; CM_MATCH = 216;
  CM_FINDSLN = 217; CM_REPLSLN = 218; CM_GODEF = 219; CM_MEMBERS = 220; CM_FINDPREV = 221;
  CM_DELLINE = 222;
  { Affichage }
  CM_VEXPL = 301; CM_VGIT = 302; CM_VPROP = 303; CM_VERR = 304; CM_VOUT = 305;
  CM_VTOOL = 306; CM_VSTATUS = 307; CM_VFULL = 308; CM_VRIGHT = 309; CM_VBOTTOM = 310;
  CM_VLINES = 311;
  { Git }
  CM_GCLONE = 351; CM_GINIT = 352; CM_GCOMMIT = 353; CM_GFETCH = 354; CM_GPULL = 355; CM_GPUSH = 356;
  CM_GSYNC = 357; CM_GNEWBR = 358; CM_GBRANCHES = 359; CM_GHIST = 360; CM_GDIFF = 361;
  CM_GSTATUS = 362; CM_GSTAGE = 363; CM_GUNSTAGE = 364; CM_GUNDO = 365; CM_GSETTINGS = 366;
  CM_GSTAGEALL = 367; CM_GHISTFILE = 368; CM_GCOMMITALL = 369;
  { Projet }
  CM_ADDNEWITEM = 401; CM_ADDEXISTITEM = 402; CM_ADDFOLDER = 403; CM_ADDREF = 404; CM_ADDPKG = 405;
  CM_SETSTARTUP = 406; CM_PROJPROPS = 407; CM_EXCLUDE = 408; CM_RENAME = 409; CM_OPENITEM = 410;
  CM_REVEAL = 411; CM_REMOVEPROJ = 412; CM_UNLOAD = 413; CM_EDITPROJ = 414; CM_REMOVEREF = 415;
  CM_ADDSLNFOLDER = 416; CM_COLLAPSE = 417; CM_REFRESH = 418; CM_PROPSEL = 419; CM_ADDSLNITEM = 420;
  CM_DELFILE = 421; CM_COPYPATH = 422;
  { Generer }
  CM_BUILDSLN = 501; CM_REBUILDSLN = 502; CM_CLEANSLN = 503; CM_BUILDPROJ = 504; CM_REBUILDPROJ = 505;
  CM_CLEANPROJ = 506; CM_CANCEL = 507; CM_CFGMGR = 508; CM_CFGDEBUG = 509; CM_CFGRELEASE = 510;
  CM_NEXTERR = 511; CM_PREVERR = 512; CM_BUILDSEL = 513;
  CM_PLAT0 = 520;                      { 520..539 : plateformes }
  CM_CFG0 = 540;                       { 540..559 : configurations }
  { Deboguer }
  CM_RUN = 601; CM_RUNNODBG = 602; CM_RUNARGS = 603;
  { Outils }
  CM_OPTIONS = 701; CM_CMDPROMPT = 702; CM_EXTCSC = 703;
  { Fenetre }
  CM_NEXTDOC = 801; CM_PREVDOC = 802; CM_CLOSEALL = 803; CM_CLOSEOTHERS = 804; CM_WINLIST = 805; CM_WIN0 = 810;
  { Aide }
  CM_HELP = 901; CM_KEYS = 902; CM_ABOUT = 903; CM_HELPCSC = 904; CM_HELPGIT = 905;
  { menus contextuels de la liste d'erreurs et de la sortie }
  CM_ERRGO = 951; CM_ERRCOPY = 952; CM_OUTCLEAR = 953; CM_OUTCOPY = 954; CM_OUTBUILD = 955; CM_OUTGIT = 956;
  CM_ERRFE = 957; CM_ERRFW = 958; CM_ERRFM = 959;
  CM_GITDIFFSEL = 960; CM_GITOPENSEL = 961; CM_GCHECKOUT0 = 970;   { 970..999 : branches }

  { --- dimensions --- }
  MAXDOC = 16;                         { documents ouverts }
  MAXLEN = 250;                        { longueur d'une ligne de l'editeur }
  SLOT = 256;
  UNDOSZ = 131072; REDOSZ = 65536;
  MAXREC = 8;                          { solutions recentes }
  MAXOUT = 700;                        { lignes de chaque source de la Sortie }
  MAXERR = 400;                        { lignes de la Liste d'erreurs }
  MAXROW = 3000;                       { lignes de l'Explorateur }
  MAXPROP = 24;                        { lignes de Proprietes }
  CHW = 8; CHH = 16;
  TBH = 30;                            { barre d'outils }
  STATH = 22;                          { barre d'etat }
  TABH = 20;                           { onglets des documents }
  PHH = 18;                            { titre d'un panneau }
  PTH = 18;                            { onglets d'un panneau }
  PBH = 20;                            { barre d'outils d'un panneau }
  SBW = 16;                            { barres de defilement }
  SPL = 4;                             { separateurs }
  RH = 18;                             { ligne de l'Explorateur }
  LH = 16;                             { ligne des listes du bas }
  WK_EDIT = 1; WK_VIEW = 2;
  FP_DOC = 0; FP_RIGHT = 1; FP_BOTTOM = 2;
  RT_EXPL = 0; RT_GIT = 1; RT_PROP = 2;
  BT_ERR = 0; BT_OUT = 1;
  OS_BUILD = 0; OS_GIT = 1; OS_FIND = 2; NOS = 3;
  DG_NONE = 0; DG_SEL = 1; DG_VSPLIT = 2; DG_HSPLIT = 3; DG_VTHUMB = 4; DG_RTHUMB = 5; DG_BTHUMB = 6;
  DG_HTHUMB = 7;

  { lignes de l'Explorateur de solutions }
  RW_SOL = 1; RW_SFOLDER = 2; RW_PROJ = 3; RW_DEPS = 4; RW_DEPGRP = 5; RW_REF = 6; RW_PFOLDER = 7;
  RW_FILE = 8; RW_SOLITEM = 9; RW_FE = 10; RW_NONE = 11;

  { genres des travaux (processus lances l'un apres l'autre) }
  JK_CSC = 1; JK_CSCLIB = 2; JK_CPPC = 3; JK_GIT = 4; JK_CLEAN = 5; JK_HEADER = 6; JK_FOOTER = 7;
  JK_WEB = 8;                          { WEBSRV /EXPRESS (demarrer un site ASP.NET) }
  { suite d'une commande git }
  GA_NONE = 0; GA_STATUS = 1; GA_BRANCHES = 2; GA_LOG = 3; GA_DIFF = 4; GA_CLONE = 5; GA_RELOAD = 6;
  GA_INIT = 7; GA_SHOWOUT = 8; GA_REVERT = 9;
  GA_DLOAD = 10; GA_DPULL = 11;        { Telecharger un projet : clonage, mise a jour }
  MAXJOB = 64;

Type
  TWin = Record
    Used : Boolean;
    Kind : LongInt;                    { WK_EDIT ou WK_VIEW (lecture seule) }
    FileName : String;                 { '' : sans nom ou vue }
    Caption : String[60];              { titre d'une vue (diff, historique...) }
    Untitled : LongInt;
    Modified, ReadOnly : Boolean;
    Lang : LongInt;                    { LG_* }
    Utf8, Bom, Crlf, FinalNL : Boolean;
    NLines, Cap : LongInt;
    Mem : LongInt;                     { lignes (SLOT octets), index, pile libre, etats }
    IdxOfs, FreeOfs, StOfs : LongInt;
    FreeCnt, StValid : LongInt;
    CX, CY, TopL, LeftC : LongInt;
    SelOn : Boolean;
    SAX, SAY : LongInt;
    UMem, ULen, RMem, RLen : LongInt;
    UCurGrp, UTypeLine : LongInt;
    UBroken : Boolean;
    SavedGrp : LongInt;
    FTime : LongInt;
  End;

  TRow = Record
    Kind, Ref, Level, Icon : LongInt;
    Kids, Open : Boolean;
    Text : String[100];
    Key : String[140];
    Git : Char;
  End;
  TRowArr = Array[0..MAXROW - 1] Of TRow;
  PRowArr = ^TRowArr;

  TErr = Record
    Kind, Line, Col : LongInt;
    Code : String[12];
    Proj : String[40];
    FileN : String[160];
    Msg : String[200];
  End;
  TErrArr = Array[0..MAXERR - 1] Of TErr;
  PErrArr = ^TErrArr;

  TOutL = String[200];
  TOutArr = Array[0..MAXOUT - 1] Of TOutL;
  POutArr = ^TOutArr;

  TJob = Record
    Kind, Proj, After : LongInt;
    Dir : String;
    Text : String;                     { arguments (git) ou nom }
    Num : LongInt;                     { numero "n>" de la sortie }
  End;

Var
  Hab, Hmq, Frame, Client, MenuHw, CtxMenu : LongInt;
  CW, CH : LongInt;
  Wins : Array[0..MAXDOC - 1] Of TWin;
  TabOrd : Array[0..MAXDOC - 1] Of LongInt;
  NTab, ActDoc, TabFirst : LongInt;
  UntitledSeq : LongInt;
  InsMode : Boolean;
  TabSz : LongInt;
  StatusMsg, ShownTitle : String;
  ShowTool, ShowStatus, ShowRight, ShowBottom, ShowLines, FullScreen : Boolean;
  StartMode : Boolean;                 { fenetre de demarrage }
  RPW, BPH : LongInt;                  { largeur du panneau de droite, hauteur du panneau du bas }
  RightTab, BottomTab, Focus : LongInt;
  OutSrc : LongInt;
  { Explorateur }
  Rows : PRowArr;
  NRows, RowTop, RowSel : LongInt;
  SelKey : String;
  { Modifications Git }
  GTop, GSel : LongInt;
  { Proprietes }
  PropN : LongInt;
  PropName, PropVal : Array[0..MAXPROP - 1] Of String[120];
  { Liste d'erreurs }
  Errs : PErrArr;
  NErr, ErrTop, ErrSel : LongInt;
  FiltErr, FiltWarn, FiltMsg : Boolean;
  { Sortie }
  Outs : Array[0..NOS - 1] Of POutArr;
  NOut, OutTop : Array[0..NOS - 1] Of LongInt;
  OutSel : LongInt;
  { glisser }
  Drag, DragOfs : LongInt;
  { repertoires et reglages }
  ExeDir, WorkDir, IniPath, StartDir, SampleDir : String;
  Recent : Array[1..MAXREC] Of String;
  GitUser, GitMail, RunArgs : String;
  WinPosX, WinPosY, WinPosW, WinPosH : LongInt;
  { boites }
  InModal : LongInt;
  EditSeq : LongInt;
  MenuT : Array[0..16383] Of Byte;
  MenuLen : LongInt;
  Qmsg : Array[0..7] Of LongInt;
  ClipBuf : Array[0..32767] Of Byte;
  TbHot : LongInt;
  ChordK : Boolean;                    { Ctrl+K tape : Ctrl+C / Ctrl+U suivent }
  ChordE : Boolean;                    { Ctrl+E tape : Ctrl+C / Ctrl+U suivent }
  { travaux }
  Jobs : Array[0..MAXJOB - 1] Of TJob;
  NJob, JobCur : LongInt;
  JobBusy, JobKilled : Boolean;
  JobPid, JobT0, JobKillT, BuildT0 : LongInt;
  JobOutN : String;
  JobOutF : File;
  BuildOk, BuildFail, BuildUpTo, BuildSkip, BuildErrs, BuildWarns : LongInt;
  BuildActive, BuildCancel, PendRun : Boolean;
  WebRunProj : LongInt;                { site ASP.NET a demarrer apres la generation (-1) }
  BuildNum : LongInt;
  PrgCsc, PrgCpp : LongInt;            { memoires partagees de progression }
  RunSes : LongInt;
  ShieldOk : Boolean;
  PendOpen : String;                   { fichier a ouvrir apres un clonage }
  DiffTitle : String;

{ ==================================================================== }
{ Boites de message                                                     }
{ ==================================================================== }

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
  If TestMode Then
  Begin
    AskYesNo := MBID_NO;
    Exit;
  End;
  Inc(InModal);
  AskYesNo := WinMessageBox(HWND_DESKTOP, Frame, Z(Text), Z2(Cap), 0, Fl Or MB_MOVEABLE);
  Dec(InModal);
End;

{ messages de plus de 255 caracteres : cumules par LAdd, puis LMsgBox }
Var
  LBuf : Array[0..4095] Of Byte;
  LBLen : LongInt;

Procedure LClr;
Begin
  LBLen := 0;
  LBuf[0] := 0;
End;

Procedure LAdd(S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If LBLen < 4094 Then
    Begin
      LBuf[LBLen] := Ord(S[K]);
      Inc(LBLen);
    End;
  LBuf[LBLen] := 0;
End;

Function LMsgBox(Cap : String; Fl : LongInt) : LongInt;
Begin
  If TestMode Then
  Begin
    LMsgBox := MBID_NO;
    Exit;
  End;
  Inc(InModal);
  LMsgBox := WinMessageBox(HWND_DESKTOP, Frame, LongInt(@LBuf), Z2(Cap), 0, Fl Or MB_MOVEABLE);
  Dec(InModal);
End;

{ ==================================================================== }
{ Documents : lignes dans un bloc DosAllocMem (repris de CSDEV)         }
{ ==================================================================== }
{ Bloc d'un document de capacite C : C lignes de SLOT octets (chaines
  Pascal), puis l'index (C LongInt : ligne -> numero de case), la pile
  des cases libres (C LongInt) et l'etat du lexeur au debut de chaque
  ligne (C octets). Inserer ou supprimer une ligne deplace seulement
  l'index. }

Function BlockSize(C : LongInt) : LongInt;
Begin
  BlockSize := C * SLOT + C * 4 + C * 4 + C;
End;

Function AllocBlock(C : LongInt) : LongInt;
Var P : LongInt;
Begin
  P := 0;
  {$IFDEF OS2PC}
  If DosAllocMem(LongInt(@P), C, $13) <> 0 Then P := 0;
  {$ELSE}
  GetMem(Pointer(P), C);
  {$ENDIF}
  AllocBlock := P;
End;

Procedure FreeBlock(P : LongInt);
Begin
  If P = 0 Then Exit;
  {$IFDEF OS2PC}
  Dummy := DosFreeMem(P);
  {$ENDIF}
End;

Procedure SetLayout(W : LongInt);
Begin
  Wins[W].IdxOfs := Wins[W].Cap * SLOT;
  Wins[W].FreeOfs := Wins[W].IdxOfs + Wins[W].Cap * 4;
  Wins[W].StOfs := Wins[W].FreeOfs + Wins[W].Cap * 4;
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

Procedure ErrShift(W, I, D : LongInt); Forward;

{ --- Annuler / Retablir (journal de CSDEV : voir UndoBegin) --- }
Const
  U_SET = 1; U_INS = 2; U_DEL = 3;
  UHDR = 18;

Var
  UTarget : LongInt;
  UndoOff : Boolean;
  UGrpSeq : LongInt;
  UBegX, UBegY : LongInt;

Procedure UndoAlloc(W : LongInt);
Begin
  Wins[W].UMem := AllocBlock(UNDOSZ);
  Wins[W].RMem := AllocBlock(REDOSZ);
  Wins[W].ULen := 0; Wins[W].RLen := 0;
  Wins[W].UCurGrp := 0; Wins[W].UTypeLine := -1; Wins[W].UBroken := False; Wins[W].SavedGrp := 0;
End;

Procedure UndoFree(W : LongInt);
Begin
  FreeBlock(Wins[W].UMem);
  FreeBlock(Wins[W].RMem);
  Wins[W].UMem := 0; Wins[W].RMem := 0; Wins[W].ULen := 0; Wins[W].RLen := 0;
End;

Function TopGrp(M, L : LongInt) : LongInt;
Begin
  If (M = 0) Or (L < UHDR + 1) Then TopGrp := 0
  Else TopGrp := RdL(M + L - UHDR + 6);
End;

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

Function UndoTrim(W, Need : LongInt) : Boolean;
Var M, P, G, L : LongInt;
Begin
  UndoTrim := False;
  M := Wins[W].UMem;
  While UNDOSZ - Wins[W].ULen < Need Do
  Begin
    If Wins[W].ULen = 0 Then Exit;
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
    If UTarget = 0 Then Wins[W].RLen := 0;
  End;
  If M = 0 Then Exit;
  If (UTarget = 0) And Wins[W].UBroken Then Exit;
  N := Length(S);
  If L + N + 1 + UHDR > Sz Then
  Begin
    If UTarget = 1 Then
    Begin
      Wins[W].RLen := 0;
      L := 0;
    End
    Else If Not UndoTrim(W, N + 1 + UHDR) Then
    Begin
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
  If Not UndoOff Then Wins[W].Modified := True;
  Inc(EditSeq);
End;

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

Function DocInit(W, C : LongInt) : Boolean;
Var K : LongInt;
Begin
  DocInit := False;
  If C < 256 Then C := 256;
  Wins[W].Mem := AllocBlock(BlockSize(C));
  If Wins[W].Mem = 0 Then Exit;
  Wins[W].Cap := C;
  SetLayout(W);
  For K := 0 To C - 1 Do WrL(Wins[W].Mem + Wins[W].FreeOfs + K * 4, C - 1 - K);
  Wins[W].FreeCnt := C;
  Wins[W].NLines := 0;
  Wins[W].StValid := 0;
  UndoAlloc(W);
  DocInit := True;
End;

Procedure DocFree(W : LongInt);
Begin
  FreeBlock(Wins[W].Mem);
  Wins[W].Mem := 0;
  Wins[W].Cap := 0;
  Wins[W].NLines := 0;
  UndoFree(W);
End;

Function DocGrow(W : LongInt) : Boolean;
Var NC, NM, K, OldCap, OldMem, OldIdx, OldSt : LongInt;
Begin
  DocGrow := False;
  OldCap := Wins[W].Cap;
  NC := OldCap * 2;
  NM := AllocBlock(BlockSize(NC));
  If NM = 0 Then Exit;
  OldMem := Wins[W].Mem;
  OldIdx := OldMem + Wins[W].IdxOfs;
  OldSt := OldMem + Wins[W].StOfs;
  MemMove(OldMem, NM, OldCap * SLOT);
  Wins[W].Mem := NM;
  Wins[W].Cap := NC;
  SetLayout(W);
  MemMove(OldIdx, NM + Wins[W].IdxOfs, OldCap * 4);
  MemMove(OldSt, NM + Wins[W].StOfs, OldCap);
  MemMove(OldMem + OldCap * SLOT + OldCap * 4, NM + Wins[W].FreeOfs + (NC - OldCap) * 4, Wins[W].FreeCnt * 4);
  For K := 0 To NC - OldCap - 1 Do WrL(NM + Wins[W].FreeOfs + K * 4, NC - 1 - K);
  Wins[W].FreeCnt := Wins[W].FreeCnt + NC - OldCap;
  FreeBlock(OldMem);
  DocGrow := True;
End;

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
  PutLine(W, I, S);
  URec(W, U_INS, I, '');
  Touch(W, I);
  If Not UndoOff Then ErrShift(W, I, 1);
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
  ErrShift(W, I, -1);
End;

Function UndoAvail(W : LongInt) : Boolean;
Begin
  UndoAvail := (W >= 0) And (Wins[W].Kind = WK_EDIT) And (Wins[W].ULen > 0);
End;

Function RedoAvail(W : LongInt) : Boolean;
Begin
  RedoAvail := (W >= 0) And (Wins[W].Kind = WK_EDIT) And (Wins[W].RLen > 0);
End;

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
  Wins[W].Modified := TopGrp(Wins[W].UMem, Wins[W].ULen) <> Wins[W].SavedGrp;
  UndoStep := True;
End;

Procedure UndoMarkSaved(W : LongInt);
Begin
  Wins[W].SavedGrp := TopGrp(Wins[W].UMem, Wins[W].ULen);
  Wins[W].UTypeLine := -1;
  Wins[W].UCurGrp := 0;
End;

{ etat du lexeur au debut de la ligne I du document W }
Function StateAt(W, I : LongInt) : LongInt;
Var K, St : LongInt;
Begin
  LexLang := Wins[W].Lang;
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

Procedure ColorLine(W, I : LongInt);
Var St : LongInt;
Begin
  St := StateAt(W, I);
  LexLang := Wins[W].Lang;
  Dummy := LexLine(GetLine(W, I), St, True);
End;

{ ==================================================================== }
{ Dessin (coordonnees depuis le coin haut gauche de la zone client)     }
{ ==================================================================== }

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

Procedure Frame1(Hps, X1, Y1, X2, Y2, C : LongInt);
Begin
  DrawLn(Hps, X1, Y1, X2 - 1, Y1, C);
  DrawLn(Hps, X1, Y1, X1, Y2 - 1, C);
  DrawLn(Hps, X1, Y2 - 1, X2 - 1, Y2 - 1, C);
  DrawLn(Hps, X2 - 1, Y1, X2 - 1, Y2 - 1, C);
End;

{ texte : cellule haut gauche (X, Y), coupe a XMax }
Procedure TextAt(Hps, X, Y, XMax : LongInt; S : String; Fg, Bg : LongInt);
Var Rc : Array[0..3] Of LongInt; N : LongInt;
Begin
  If (S = '') Or (X >= XMax) Then Exit;
  N := (XMax - X) Div CHW;
  If N < Length(S) Then
  Begin
    If N <= 0 Then Exit;
    S := Copy(S, 1, N);
  End;
  PutZ(LongInt(@TxtBuf), S);
  Rc[0] := X; Rc[1] := CH - Y - CHH; Rc[2] := MinI(XMax, X + Length(S) * CHW); Rc[3] := CH - Y;
  Dummy := WinDrawText(Hps, Length(S), LongInt(@TxtBuf), LongInt(@Rc), Fg, Bg, 0);
End;

{ texte souligne (projet de demarrage : pas de police grasse) }
Procedure BoldAt(Hps, X, Y, XMax : LongInt; S : String; Fg, Bg : LongInt);
Var N : LongInt;
Begin
  TextAt(Hps, X, Y, XMax, S, Fg, Bg);
  N := MinI(Length(S) * CHW, XMax - X);
  If N > 0 Then DrawLn(Hps, X, Y + CHH - 2, X + N - 1, Y + CHH - 2, Fg);
End;

Procedure TextCenter(Hps, X1, Y1, X2, Y2 : LongInt; S : String; Fg, Bg : LongInt);
Var X, Y : LongInt;
Begin
  If Length(S) * CHW > X2 - X1 Then S := Copy(S, 1, MaxI(0, (X2 - X1) Div CHW));
  X := X1 + (X2 - X1 - Length(S) * CHW) Div 2;
  Y := Y1 + (Y2 - Y1 - CHH) Div 2;
  TextAt(Hps, X, Y, X2, S, Fg, Bg);
End;

{ fleche dans un bouton : 0 haut, 1 bas, 2 gauche, 3 droite }
Procedure Arrow(Hps, X1, Y1, X2, Y2, Dir : LongInt);
Var Cx, Cy, K : LongInt;
Begin
  Cx := (X1 + X2) Div 2; Cy := (Y1 + Y2) Div 2;
  For K := 0 To 3 Do
    Case Dir Of
      0 : DrawLn(Hps, Cx - K, Cy - 2 + K, Cx + K, Cy - 2 + K, CLR_BLACK);
      1 : DrawLn(Hps, Cx - K, Cy + 2 - K, Cx + K, Cy + 2 - K, CLR_BLACK);
      2 : DrawLn(Hps, Cx - 2 + K, Cy - K, Cx - 2 + K, Cy + K, CLR_BLACK);
      3 : DrawLn(Hps, Cx + 2 - K, Cy - K, Cx + 2 - K, Cy + K, CLR_BLACK);
    End;
End;

Procedure PaintButton(Hps, X1, Y1, X2, Y2 : LongInt);
Begin
  FillR(Hps, X1, Y1, X2, Y2, CLR_PALEGRAY);
  Bevel(Hps, X1, Y1, X2, Y2, True);
End;

{ position et taille du curseur d'une barre de defilement }
Procedure ThumbOf(Len, Total, Vis, Pos : LongInt; Var TPos, TSize : LongInt);
Begin
  If (Total <= Vis) Or (Total <= 0) Or (Vis < 0) Then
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

{ barre verticale X1..X1+SBW, Y1..Y2 }
Procedure VScroll(Hps, X1, Y1, Y2, Total, Vis, Pos : LongInt);
Var L, TP, TS : LongInt;
Begin
  FillR(Hps, X1, Y1, X1 + SBW, Y2, CLR_PALEGRAY);
  DrawLn(Hps, X1, Y1, X1, Y2 - 1, CLR_DARKGRAY);
  If Y2 - Y1 < 2 * SBW Then Exit;
  PaintButton(Hps, X1, Y1, X1 + SBW, Y1 + SBW); Arrow(Hps, X1, Y1, X1 + SBW, Y1 + SBW, 0);
  PaintButton(Hps, X1, Y2 - SBW, X1 + SBW, Y2); Arrow(Hps, X1, Y2 - SBW, X1 + SBW, Y2, 1);
  L := Y2 - Y1 - 2 * SBW;
  If L > 4 Then
  Begin
    ThumbOf(L, Total, Vis, Pos, TP, TS);
    PaintButton(Hps, X1, Y1 + SBW + TP, X1 + SBW, Y1 + SBW + TP + TS);
  End;
End;

{ position d'un clic dans une barre verticale : -1 haut, -2 bas, -3 page
  haut, -4 page bas, 1 curseur }
Function VScrollHit(Y, Y1, Y2, Total, Vis, Pos : LongInt) : LongInt;
Var L, TP, TS : LongInt;
Begin
  If Y < Y1 + SBW Then VScrollHit := -1
  Else If Y >= Y2 - SBW Then VScrollHit := -2
  Else
  Begin
    L := Y2 - Y1 - 2 * SBW;
    ThumbOf(L, Total, Vis, Pos, TP, TS);
    If Y < Y1 + SBW + TP Then VScrollHit := -3
    Else If Y >= Y1 + SBW + TP + TS Then VScrollHit := -4
    Else VScrollHit := 1;
  End;
End;

{ position du defilement d'apres le curseur tire a Y }
Function ThumbPos(Y, Y1, Y2, Total, Vis : LongInt) : LongInt;
Var L, TP, TS, R : LongInt;
Begin
  L := Y2 - Y1 - 2 * SBW;
  ThumbOf(L, Total, Vis, 0, TP, TS);
  If L - TS <= 0 Then
  Begin
    ThumbPos := 0;
    Exit;
  End;
  R := ((Y - Y1 - SBW - TS Div 2) * (Total - Vis)) Div (L - TS);
  If R > Total - Vis Then R := Total - Vis;
  If R < 0 Then R := 0;
  ThumbPos := R;
End;

{ ==================================================================== }
{ Icones de 16 x 16 : dessinees une fois dans une image de 8 bits par   }
{ point, recopiees par GpiDrawBits ; deux palettes : fond gris (barre   }
{ d'outils) et fond blanc (Explorateur, listes)                         }
{ ==================================================================== }

Const
  NICON = 32;
  IC_NEWPROJ = 0; IC_OPEN = 1; IC_SAVE = 2; IC_SAVEALL = 3; IC_UNDO = 4; IC_REDO = 5; IC_BUILD = 6;
  IC_STOP = 7; IC_FIND = 8; IC_RUN = 9; IC_SOL = 10; IC_CSPROJ = 11; IC_CPPPROJ = 12; IC_FOLDER = 13;
  IC_FOLDERO = 14; IC_CS = 15; IC_CPP = 16; IC_H = 17; IC_TXT = 18; IC_XML = 19; IC_DEPS = 20;
  IC_PKG = 21; IC_PREF = 22; IC_FW = 23; IC_BAD = 24; IC_ERR = 25; IC_WARN = 26; IC_INFO = 27;
  IC_MD = 28; IC_GIT = 29; IC_ASM = 30; IC_DLOAD = 31;
  { couleurs : . fond, k noir, w blanc, g gris fonce, l gris clair, b bleu
    fonce, B bleu, r rouge fonce, R rouge, y jaune, Y jaune fonce, n vert
    fonce, G vert, c cyan fonce, p violet, P rose }
  IcoChars = '.kwglbBrRyYnGcpP';
  IcoPal : Array[0..15] Of LongInt = ($CCCCCC, $000000, $FFFFFF, $808080, $C0C0C0, $000080, $0000FF,
    $800000, $FF0000, $FFFF00, $808000, $008000, $00C000, $008080, $800080, $FF00FF);
  IcoRows : Array[0..NICON * 16 - 1] Of String[16] = (
    { 0 Nouveau projet }
    '...........y....', '..kkkkkk..yyy...', '..kwwwwwkyyyyy..', '..kwwwwwk.yyy...',
    '..kwwwwwkky.y...', '..kwwwwwwwwk....', '..kwwwwwwwwk....', '..kwbbbbbwwk....',
    '..kwwwwwwwwk....', '..kwbbbbwwwk....', '..kwwwwwwwwk....', '..kwbbbbbbwk....',
    '..kwwwwwwwwk....', '..kwwwwwwwwk....', '..kkkkkkkkkk....', '................',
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
    { 3 Enregistrer tout }
    'kkkkkkkkk.......', 'kbkwwwwkk.......', 'kbkwwwwkk.......', 'kbbkkkkbk.......',
    'kbbbbkkkkkkkkk..', 'kbkkkkbkwwwwkbk.', 'kbklkkbkwwwwkbk.', 'kkkkkkbkwwwwkbk.',
    '.....kbbkkkkbbk.', '.....kbbbbbbbbk.', '.....kbbkkkkkbk.', '.....kbbklllkbk.',
    '.....kbbklllkbk.', '.....kkkkkkkkkk.', '................', '................',
    { 4 Annuler }
    '................', '................', '....b...........', '...bb...........',
    '..bbbbbbbbb.....', '.bbbbbbbbbbbb...', '..bbbbbbbbbbbb..', '...bb......bbb..',
    '....b.......bb..', '............bb..', '...........bbb..', '..........bbb...',
    '.....bbbbbbbb...', '.....bbbbbbb....', '................', '................',
    { 5 Retablir }
    '................', '................', '...........b....', '...........bb...',
    '.....bbbbbbbbb..', '...bbbbbbbbbbbb.', '..bbbbbbbbbbbb..', '..bbb......bb...',
    '..bb.......b....', '..bb............', '..bbb...........', '...bbb..........',
    '...bbbbbbbb.....', '....bbbbbbb.....', '................', '................',
    { 6 Generer }
    '................', '......kkkk......', '......kGGk......', '......kGGk......',
    '......kGGk......', '...kkkkGGkkkk...', '....kGGGGGGk....', '.....kGGGGk.....',
    '......kGGk......', '.......kk.......', '.kk..........kk.', '.kgk........kgk.',
    '.kggkkkkkkkkggk.', '.kggggggggggggk.', '.kkkkkkkkkkkkkk.', '................',
    { 7 Arreter }
    '................', '................', '................', '...kkkkkkkkkk...',
    '...kRRRRRRRRk...', '...kRRRRRRRRk...', '...kRRRRRRRRk...', '...kRRRRRRRRk...',
    '...kRRRRRRRRk...', '...kRRRRRRRRk...', '...kRRRRRRRRk...', '...kRRRRRRRRk...',
    '...kkkkkkkkkk...', '................', '................', '................',
    { 8 Rechercher }
    '................', '....kkkk........', '..kk....kk......', '.k..wwww..k.....',
    '.k.wwwwwww.k....', 'k.wwwwwwwww.k...', 'k.wwwwwwwww.k...', 'k.wwwwwwwww.k...',
    '.k.wwwwwww.k....', '.k..wwww..k.....', '..kk....kkk.....', '....kkkk.kkk....',
    '..........kkk...', '...........kkk..', '............kk..', '................',
    { 9 Demarrer }
    '................', '....k...........', '....kk..........', '....kGk.........',
    '....kGGk........', '....kGGGk.......', '....kGGGGk......', '....kGGGGGk.....',
    '....kGGGGGGk....', '....kGGGGGk.....', '....kGGGGk......', '....kGGGk.......',
    '....kGGk........', '....kGk.........', '....kk..........', '....k...........',
    { 10 Solution }
    '................', '................', '.pppppppppppppp.', '.pPPPPPPPPPPPPp.',
    '.pPwwwwwwwwwwPp.', '.pPwwPPwwPPwwPp.', '.pPwPwwPPwwPwPp.', '.pPwPwwPPwwPwPp.',
    '.pPwwPPwwPPwwPp.', '.pPwwwwwwwwwwPp.', '.pPPPPPPPPPPPPp.', '.pppppppppppppp.',
    '................', '................', '................', '................',
    { 11 Projet C# }
    '................', '................', '.kkkkkkkkkkkkkk.', '.knnnnnnnnnnnnk.',
    '.knwwwnnnwnwnnk.', '.kwnnnwnwwwwwnk.', '.kwnnnnnnwnwnnk.', '.kwnnnnnwwwwwnk.',
    '.kwnnnwnnwnwnnk.', '.knwwwnnnnnnnnk.', '.knnnnnnnnnnnnk.', '.kkkkkkkkkkkkkk.',
    '................', '................', '................', '................',
    { 12 Projet C++ }
    '................', '................', '.kkkkkkkkkkkkkk.', '.kbbbbbbbbbbbbk.',
    '.kbwwwbbbbbbbbk.', '.kwbbbbbwbbbwbk.', '.kwbbbbwwwbwwwk.', '.kwbbbbbwbbbwbk.',
    '.kbwwwbbbbbbbbk.', '.kbbbbbbbbbbbbk.', '.kkkkkkkkkkkkkk.', '................',
    '................', '................', '................', '................',
    { 13 Dossier ferme }
    '................', '................', '................', '.kkkkk..........',
    'kyyyyyk.........', 'kyyyyyykkkkkkkk.', 'kyyyyyyyyyyyyyk.', 'kyyyyyyyyyyyyyk.',
    'kyyyyyyyyyyyyyk.', 'kyyyyyyyyyyyyyk.', 'kyyyyyyyyyyyyyk.', 'kyyyyyyyyyyyyyk.',
    'kYYYYYYYYYYYYYk.', 'kkkkkkkkkkkkkkk.', '................', '................',
    { 14 Dossier ouvert }
    '................', '................', '................', '.kkkk...........',
    'kyyyyk..........', 'kyyyyykkkkkk....', 'kyyyyyyyyyyk....', 'kyyykkkkkkkkkkk.',
    'kyykYYYYYYYYYYk.', 'kyykYYYYYYYYYk..', 'kykYYYYYYYYYYk..', 'kykYYYYYYYYYk...',
    'kkYYYYYYYYYYk...', 'kkkkkkkkkkkkk...', '................', '................',
    { 15 Fichier C# }
    '..kkkkkkkk......', '..kwwwwwwkk.....', '..kwwwwwwkwk....', '..kwwwwwwkkkk...',
    '..kwwwwwwwwwk...', '..kwnnnwwnwnk...', '..knwwwwnnnnk...', '..knwwwwwnwnk...',
    '..knwwwwnnnnk...', '..knwwwwwnwnk...', '..kwnnnwwwwwk...', '..kwwwwwwwwwk...',
    '..kwwwwwwwwwk...', '..kkkkkkkkkkk...', '................', '................',
    { 16 Fichier C++ }
    '..kkkkkkkk......', '..kwwwwwwkk.....', '..kwwwwwwkwk....', '..kwwwwwwkkkk...',
    '..kwwwwwwwwwk...', '..kwbbwwwwwwk...', '..kbwwwbwwbwk...', '..kbwwbbbbbbk...',
    '..kbwwwbwwbwk...', '..kwbbwwwwwwk...', '..kwwwwwwwwwk...', '..kwwwwwwwwwk...',
    '..kwwwwwwwwwk...', '..kkkkkkkkkkk...', '................', '................',
    { 17 En-tete .h }
    '..kkkkkkkk......', '..kwwwwwwkk.....', '..kwwwwwwkwk....', '..kwwwwwwkkkk...',
    '..kwpwwwwwwwk...', '..kwpwwwwwwwk...', '..kwppppwwwwk...', '..kwpwwpwwwwk...',
    '..kwpwwpwwwwk...', '..kwpwwpwwwwk...', '..kwwwwwwwwwk...', '..kwwwwwwwwwk...',
    '..kwwwwwwwwwk...', '..kkkkkkkkkkk...', '................', '................',
    { 18 Texte }
    '..kkkkkkkk......', '..kwwwwwwkk.....', '..kwwwwwwkwk....', '..kwwwwwwkkkk...',
    '..kwwwwwwwwwk...', '..kwggggggwwk...', '..kwwwwwwwwwk...', '..kwgggggwwwk...',
    '..kwwwwwwwwwk...', '..kwggggggwwk...', '..kwwwwwwwwwk...', '..kwggggwwwwk...',
    '..kwwwwwwwwwk...', '..kkkkkkkkkkk...', '................', '................',
    { 19 XML }
    '..kkkkkkkk......', '..kwwwwwwkk.....', '..kwwwwwwkwk....', '..kwwwwwwkkkk...',
    '..kwwwwwwwwwk...', '..kwwrwwwrwwk...', '..kwrwwwwwrwk...', '..krwwwwwwwrk...',
    '..kwrwwwwwrwk...', '..kwwrwwwrwwk...', '..kwwwwwwwwwk...', '..kwwwwwwwwwk...',
    '..kwwwwwwwwwk...', '..kkkkkkkkkkk...', '................', '................',
    { 20 Dependances }
    '................', '................', '.kkkkkkk........', '.kccccck........',
    '.kccccck........', '.kkkkkkk........', '....k...........', '....k...kkkkkkkk',
    '....kkkkkcccccck', '........kcccccck', '........kkkkkkkk', '................',
    '................', '................', '................', '................',
    { 21 Paquet }
    '................', '................', '.kkkkkkkkkkkkkk.', '.kYYYYYkkYYYYYk.',
    '.kYYYYYkkYYYYYk.', '.kkkkkkkkkkkkkk.', '.kyyyyykkyyyyyk.', '.kyyyyykkyyyyyk.',
    '.kyyyyykkyyyyyk.', '.kyyyyykkyyyyyk.', '.kyyyyykkyyyyyk.', '.kkkkkkkkkkkkkk.',
    '................', '................', '................', '................',
    { 22 Reference de projet }
    '................', '................', '.kkkkkkkkk......', '.knnnnnnnk......',
    '.knwwwwwnk......', '.knnnnnnnk......', '.knwwwwwnk......', '.knnnnnnnk..k...',
    '.kkkkkkkkk..kk..', '......kkkkkkkkk.', '............kk..', '............k...',
    '................', '................', '................', '................',
    { 23 Framework }
    '................', '................', '................', '.bbbbbbbbbbbbbb.',
    '.bBBBBBBBBBBBBb.', '.bbbbbbbbbbbbbb.', '................', '.bbbbbbbbbbbbbb.',
    '.bBBBBBBBBBBBBb.', '.bbbbbbbbbbbbbb.', '................', '.bbbbbbbbbbbbbb.',
    '.bBBBBBBBBBBBBb.', '.bbbbbbbbbbbbbb.', '................', '................',
    { 24 Non pris en charge }
    '................', '.kkkkkkkkkkkkkk.', '.kRllllllllllRk.', '.klRllllllllRlk.',
    '.kllRllllllRllk.', '.klllRllllRlllk.', '.kllllRllRllllk.', '.klllllRRlllllk.',
    '.klllllRRlllllk.', '.kllllRllRllllk.', '.klllRllllRlllk.', '.kllRllllllRllk.',
    '.klRllllllllRlk.', '.kRllllllllllRk.', '.kkkkkkkkkkkkkk.', '................',
    { 25 Erreur }
    '................', '.....RRRRRR.....', '...RRRRRRRRRR...', '..RRRRRRRRRRRR..',
    '.RRRwwRRRRwwRRR.', '.RRRRwwRRwwRRRR.', 'RRRRRRwwwwRRRRRR', 'RRRRRRRwwRRRRRRR',
    'RRRRRRRwwRRRRRRR', 'RRRRRRwwwwRRRRRR', '.RRRRwwRRwwRRRR.', '.RRRwwRRRRwwRRR.',
    '..RRRRRRRRRRRR..', '...RRRRRRRRRR...', '.....RRRRRR.....', '................',
    { 26 Avertissement }
    '................', '.......kk.......', '......kyyk......', '......kyyk......',
    '.....kyyyyk.....', '.....kykkyk.....', '....kyykkyyk....', '....kyykkyyk....',
    '...kyyykkyyyk...', '...kyyykkyyyk...', '..kyyyyyyyyyyk..', '..kyyyykkyyyyk..',
    '.kyyyyykkyyyyyk.', '.kyyyyyyyyyyyyk.', 'kkkkkkkkkkkkkkkk', '................',
    { 27 Message }
    '................', '.....BBBBBB.....', '...BBBBBBBBBB...', '..BBBBBwwBBBBB..',
    '.BBBBBBwwBBBBBB.', '.BBBBBBBBBBBBBB.', 'BBBBBBwwwBBBBBBB', 'BBBBBBBwwBBBBBBB',
    'BBBBBBBwwBBBBBBB', 'BBBBBBBwwBBBBBBB', '.BBBBBBwwBBBBBB.', '.BBBBBwwwwBBBBB.',
    '..BBBBBBBBBBBB..', '...BBBBBBBBBB...', '.....BBBBBB.....', '................',
    { 28 Markdown }
    '..kkkkkkkk......', '..kwwwwwwkk.....', '..kwwwwwwkwk....', '..kwwwwwwkkkk...',
    '..kwwwwwwwwwk...', '..kwbwwwbwwwk...', '..kwbbwbbwwwk...', '..kwbwbwbwwwk...',
    '..kwbwwwbwbwk...', '..kwbwwwbbbbk...', '..kwwwwwwwbwk...', '..kwwwwwwwwwk...',
    '..kwwwwwwwwwk...', '..kkkkkkkkkkk...', '................', '................',
    { 29 Git (branche) }
    '................', '...rr.......rr..', '..rRRr.....rRRr.', '..rRRr.....rRRr.',
    '...rr.......rr..', '...rr.......rr..', '...rr......rr...', '...rr.....rr....',
    '...rr...rr......', '...rr.rr........', '...rrr..........', '...rr...........',
    '..rRRr..........', '..rRRr..........', '...rr...........', '................',
    { 30 Assembly }
    '................', '................', '................', '.gggggggggggggg.',
    '.glllllllllllg.', '.gggggggggggggg.', '................', '.gggggggggggggg.',
    '.glllllllllllg.', '.gggggggggggggg.', '................', '................',
    '................', '................', '................', '................',
    { 31 Telecharger (fleche vers un plateau) }
    '................', '......kkkk......', '......kGGk......', '......kGGk......',
    '......kGGk......', '......kGGk......', '...kkkkGGkkkk...', '....kGGGGGGk....',
    '.....kGGGGk.....', '......kGGk......', '.......kk.......', '.k............k.',
    '.kbbbbbbbbbbbbk.', '.kbbbbbbbbbbbbk.', '.kkkkkkkkkkkkkk.', '................');
  TbBtnW = 24; TbBtnH = 22; TbSepW = 8;

Var
  IcoBmi, TreeBmi : Array[0..16 + 256 * 4 - 1] Of Byte;
  IcoBits : Array[0..NICON * 16 * 16 - 1] Of Byte;
  IcoReady : Boolean;

Procedure IcoInit;
Var I, R, K, C, A : LongInt; S : String[16];
Begin
  FillChar(IcoBmi, SizeOf(IcoBmi), 0);
  WrL(LongInt(@IcoBmi), 16);
  WrL(LongInt(@IcoBmi) + 4, NICON * 16);
  WrL(LongInt(@IcoBmi) + 8, 16);
  WrW(LongInt(@IcoBmi) + 12, 1);
  WrW(LongInt(@IcoBmi) + 14, 8);
  For I := 0 To 15 Do
  Begin
    A := LongInt(@IcoBmi) + 16 + I * 4;
    WrB(A, IcoPal[I] And 255);
    WrB(A + 1, (IcoPal[I] Shr 8) And 255);
    WrB(A + 2, (IcoPal[I] Shr 16) And 255);
  End;
  Move(IcoBmi, TreeBmi, SizeOf(IcoBmi));
  WrB(LongInt(@TreeBmi) + 16, 255); WrB(LongInt(@TreeBmi) + 17, 255); WrB(LongInt(@TreeBmi) + 18, 255);
  For I := 0 To NICON - 1 Do
    For R := 0 To 15 Do
    Begin
      S := IcoRows[I * 16 + R];
      For K := 1 To 16 Do
      Begin
        If K <= Length(S) Then C := Pos(S[K], IcoChars) - 1 Else C := 0;
        If C < 0 Then C := 0;
        IcoBits[(15 - R) * NICON * 16 + I * 16 + K - 1] := C;
      End;
    End;
  IcoReady := True;
End;

{ icone I en (X, Y) ; White : fond blanc (listes), sinon gris (boutons) }
Procedure DrawIco(Hps, I, X, Y : LongInt; White : Boolean);
Var P : Array[0..7] Of LongInt;
Begin
  If Not IcoReady Then IcoInit;
  If (I < 0) Or (I >= NICON) Then Exit;
  P[0] := X; P[1] := CH - Y - 16; P[2] := X + 16; P[3] := CH - Y;
  P[4] := I * 16; P[5] := 0; P[6] := I * 16 + 16; P[7] := 16;
  If White Then Dummy := GpiDrawBits(Hps, LongInt(@IcoBits), LongInt(@TreeBmi), 4, LongInt(@P), $CC, 0)
  Else Dummy := GpiDrawBits(Hps, LongInt(@IcoBits), LongInt(@IcoBmi), 4, LongInt(@P), $CC, 0);
End;

{ icone d'un fichier d'apres son extension }
Function FileIcon(N : String) : LongInt;
Var E : String;
Begin
  E := ExtOf(N);
  If E = '.CS' Then FileIcon := IC_CS
  Else If (E = '.CPP') Or (E = '.C') Or (E = '.CC') Or (E = '.CXX') Then FileIcon := IC_CPP
  Else If (E = '.H') Or (E = '.HPP') Or (E = '.HXX') Or (E = '.INL') Then FileIcon := IC_H
  Else If (E = '.MD') Or (E = '.MARKDOWN') Then FileIcon := IC_MD
  Else If (E = '.SLN') Or (E = '.SLNX') Then FileIcon := IC_SOL
  Else If (E = '.CSPROJ') Or (E = '.CSP') Then FileIcon := IC_CSPROJ
  Else If (E = '.VCXPROJ') Or (E = '.VCX') Then FileIcon := IC_CPPPROJ
  Else If LangOf(N) = LG_XML Then FileIcon := IC_XML
  Else If E = '.JSON' Then FileIcon := IC_XML
  Else If LangOf(N) In [LG_HTML, LG_ASPX, LG_ASP, LG_RAZOR, LG_CSS, LG_JS, LG_PHP] Then FileIcon := IC_XML
  Else FileIcon := IC_TXT;
End;

{ ==================================================================== }
{ Disposition de la fenetre principale                                  }
{ ==================================================================== }
{ barre d'outils (haut), barre d'etat (bas), panneau de droite
  (Explorateur de solutions, Modifications Git, Proprietes) sur toute la
  hauteur, zone des documents (onglets + editeur) et, dessous, le panneau
  du bas (Liste d'erreurs, Sortie). Coordonnees depuis le haut gauche. }

Var
  LWTop, LWBot, LDocR, LDocB, LRX1, LBY1 : LongInt;
  LRight, LBottom : Boolean;

Procedure Lay;
Begin
  If ShowTool And Not StartMode Then LWTop := TBH Else LWTop := 0;
  If ShowStatus And Not StartMode Then LWBot := MaxI(LWTop, CH - STATH) Else LWBot := CH;
  LRight := ShowRight And Not StartMode And Not FullScreen;
  LBottom := ShowBottom And Not StartMode And Not FullScreen;
  If LRight Then
  Begin
    If RPW > CW - 160 Then RPW := MaxI(120, CW - 160);
    If RPW < 120 Then RPW := 120;
    LRX1 := CW - RPW;
    LDocR := LRX1 - SPL;
  End
  Else
  Begin
    LRX1 := CW;
    LDocR := CW;
  End;
  If LBottom Then
  Begin
    If BPH > LWBot - LWTop - 100 Then BPH := MaxI(80, LWBot - LWTop - 100);
    If BPH < 80 Then BPH := 80;
    LBY1 := LWBot - BPH;
    LDocB := LBY1 - SPL;
  End
  Else
  Begin
    LBY1 := LWBot;
    LDocB := LWBot;
  End;
End;

{ zone du texte de l'editeur (avec les numeros de ligne) }
Procedure TextArea(Var X1, Y1, X2, Y2 : LongInt);
Begin
  Lay;
  X1 := 0; Y1 := LWTop + TABH;
  X2 := LDocR - SBW; Y2 := LDocB - SBW;
End;

Function GutW(W : LongInt) : LongInt;
Var N : LongInt;
Begin
  If ShowLines And (W >= 0) And (Wins[W].Kind = WK_EDIT) Then
  Begin
    N := Length(IStr(Wins[W].NLines));
    If N < 3 Then N := 3;
    GutW := (N + 2) * CHW;
  End
  Else GutW := 0;
End;

Function TextX0(W : LongInt) : LongInt;
Begin
  TextX0 := GutW(W) + 4;
End;

Function ERows(W : LongInt) : LongInt;
Var X1, Y1, X2, Y2 : LongInt;
Begin
  TextArea(X1, Y1, X2, Y2);
  ERows := MaxI(1, (Y2 - Y1) Div CHH);
End;

Function ECols(W : LongInt) : LongInt;
Var X1, Y1, X2, Y2 : LongInt;
Begin
  TextArea(X1, Y1, X2, Y2);
  ECols := MaxI(1, (X2 - X1 - GutW(W) - 4) Div CHW);
End;

{ contenu des panneaux (sans titre, barre, onglets ni defilement) }
Procedure RightArea(Var X1, Y1, X2, Y2 : LongInt);
Begin
  Lay;
  X1 := LRX1; Y1 := LWTop + PHH; X2 := CW - SBW; Y2 := LWBot - PTH;
  If RightTab = RT_GIT Then Y1 := Y1 + 3 * PBH + 4;
End;

Procedure BottomArea(Var X1, Y1, X2, Y2 : LongInt);
Begin
  Lay;
  X1 := 0; Y1 := LBY1 + PBH; X2 := LDocR - SBW; Y2 := LWBot - PTH;
  If BottomTab = BT_ERR Then Y1 := Y1 + LH;
End;

Function BRows : LongInt;
Var X1, Y1, X2, Y2 : LongInt;
Begin
  BottomArea(X1, Y1, X2, Y2);
  BRows := MaxI(1, (Y2 - Y1) Div LH);
End;

Function RRows : LongInt;
Var X1, Y1, X2, Y2 : LongInt;
Begin
  RightArea(X1, Y1, X2, Y2);
  If RightTab = RT_EXPL Then RRows := MaxI(1, (Y2 - Y1) Div RH)
  Else RRows := MaxI(1, (Y2 - Y1) Div LH);
End;

{ ==================================================================== }
{ Invalidation                                                          }
{ ==================================================================== }

Procedure InvRect(X1, Y1, X2, Y2 : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If TestMode Or (Client = 0) Then Exit;
  Rc[0] := X1; Rc[1] := CH - Y2; Rc[2] := X2; Rc[3] := CH - Y1;
  Dummy := WinInvalidateRect(Client, LongInt(@Rc), 0);
End;

Procedure Redraw;
Begin
  If TestMode Or (Client = 0) Then Exit;
  Dummy := WinInvalidateRect(Client, 0, 0);
End;

Procedure RedrawStatus;
Begin
  Lay;
  If ShowStatus And Not StartMode Then InvRect(0, LWBot, CW, CH);
End;

Procedure RedrawToolbar;
Begin
  Lay;
  If ShowTool And Not StartMode Then InvRect(0, 0, CW, LWTop);
End;

Procedure RedrawDoc;
Begin
  Lay;
  InvRect(0, LWTop, LDocR, LDocB);
  RedrawStatus;
End;

Procedure RedrawRight;
Begin
  Lay;
  If LRight Then InvRect(LRX1, LWTop, CW, LWBot);
End;

Procedure RedrawBottom;
Begin
  Lay;
  If LBottom Then InvRect(0, LBY1, LDocR, LWBot);
End;

{ ==================================================================== }
{ Liste d'erreurs et Sortie : donnees                                   }
{ ==================================================================== }

Procedure ErrClear;
Begin
  NErr := 0; ErrTop := 0; ErrSel := -1;
End;

Function ErrVisible(K : LongInt) : Boolean;
Begin
  Case Errs^[K].Kind Of
    MK_ERR : ErrVisible := FiltErr;
    MK_WARN : ErrVisible := FiltWarn;
  Else ErrVisible := FiltMsg;
  End;
End;

{ indice (dans Errs) de la ligne visible V ; -1 }
Function ErrAt(V : LongInt) : LongInt;
Var K, N : LongInt;
Begin
  ErrAt := -1;
  N := 0;
  For K := 0 To NErr - 1 Do
    If ErrVisible(K) Then
    Begin
      If N = V Then
      Begin
        ErrAt := K;
        Exit;
      End;
      Inc(N);
    End;
End;

Function ErrVisCount : LongInt;
Var K, N : LongInt;
Begin
  N := 0;
  For K := 0 To NErr - 1 Do If ErrVisible(K) Then Inc(N);
  ErrVisCount := N;
End;

Function ErrCount(Kind : LongInt) : LongInt;
Var K, N : LongInt;
Begin
  N := 0;
  For K := 0 To NErr - 1 Do
    If (Errs^[K].Kind = Kind) Or ((Kind = MK_INFO) And (Errs^[K].Kind <> MK_ERR) And (Errs^[K].Kind <> MK_WARN)) Then Inc(N);
  ErrCount := N;
End;

Procedure ErrAdd(Var D : TDiag; Proj : String);
Var K : LongInt;
Begin
  If NErr >= MAXERR Then Exit;
  { pas de doublon (une bibliotheque compilee avec deux programmes) }
  For K := 0 To NErr - 1 Do
    If (Errs^[K].Kind = D.Kind) And (Errs^[K].Line = D.Line) And (Errs^[K].Col = D.Col) And
       (Errs^[K].Code = D.Code) And (UpStr(Errs^[K].FileN) = UpStr(D.FileN)) And (Errs^[K].Msg = Copy(D.Msg, 1, 200)) Then Exit;
  Errs^[NErr].Kind := D.Kind;
  Errs^[NErr].Line := D.Line;
  Errs^[NErr].Col := D.Col;
  Errs^[NErr].Code := D.Code;
  Errs^[NErr].Proj := Copy(Proj, 1, 40);
  Errs^[NErr].FileN := Copy(D.FileN, 1, 160);
  Errs^[NErr].Msg := Copy(D.Msg, 1, 200);
  Inc(NErr);
End;

{ une ligne inseree ou supprimee dans un document decale les erreurs
  qui le concernent }
Procedure ErrShift(W, I, D : LongInt);
Var K : LongInt; F : String;
Begin
  If (NErr = 0) Or (Wins[W].FileName = '') Then Exit;
  F := UpStr(Wins[W].FileName);
  For K := 0 To NErr - 1 Do
    If (UpStr(Errs^[K].FileN) = F) And (Errs^[K].Line > I) Then
    Begin
      If (D < 0) And (Errs^[K].Line = I + 1) Then Continue;
      Errs^[K].Line := MaxI(1, Errs^[K].Line + D);
    End;
End;

Procedure OutClear(Src : LongInt);
Begin
  NOut[Src] := 0; OutTop[Src] := 0;
  If Src = OutSrc Then OutSel := -1;
End;

{ tabulations -> espaces }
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
      Until (Length(R) Mod TabSz = 0) Or (Length(R) >= MAXLEN);
    End
    Else If Length(R) < 255 Then R := R + S[K];
  ExpandTabs := R;
End;

Procedure OutAdd(Src : LongInt; S : String);
Var K, R : LongInt;
Begin
  If Pos(Chr(9), S) > 0 Then S := ExpandTabs(S);
  If TestMode Then
  Begin
    Log('  [sortie] ' + S);
    Exit;
  End;
  If Outs[Src] = Nil Then Exit;
  If NOut[Src] >= MAXOUT Then
  Begin
    For K := 100 To MAXOUT - 1 Do Outs[Src]^[K - 100] := Outs[Src]^[K];
    NOut[Src] := MAXOUT - 100;
  End;
  Outs[Src]^[NOut[Src]] := Copy(S, 1, 200);
  Inc(NOut[Src]);
  { suivre la fin }
  R := BRows;
  If NOut[Src] - OutTop[Src] > R Then OutTop[Src] := NOut[Src] - R;
  If (Src = OutSrc) And (BottomTab = BT_OUT) Then RedrawBottom;
End;

{ montrer la Sortie (source Src) }
Procedure ShowOutput(Src : LongInt);
Begin
  OutSrc := Src;
  BottomTab := BT_OUT;
  ShowBottom := True;
  FullScreen := False;
  Redraw;
End;

Procedure ShowErrors;
Begin
  BottomTab := BT_ERR;
  ShowBottom := True;
  FullScreen := False;
  Redraw;
End;

{ ==================================================================== }
{ Documents (onglets)                                                   }
{ ==================================================================== }

Function DocTitle(W : LongInt) : String;
Begin
  If W < 0 Then DocTitle := ''
  Else If Wins[W].Caption <> '' Then DocTitle := Wins[W].Caption
  Else If Wins[W].FileName <> '' Then DocTitle := NameOf(Wins[W].FileName)
  Else DocTitle := 'SansNom' + IStr(Wins[W].Untitled) + '.cs';
End;

Function TabIndex(W : LongInt) : LongInt;
Var K : LongInt;
Begin
  TabIndex := -1;
  For K := 0 To NTab - 1 Do
    If TabOrd[K] = W Then
    Begin
      TabIndex := K;
      Exit;
    End;
End;

Function TabWidth(W : LongInt) : LongInt;
Var T : String;
Begin
  T := DocTitle(W);
  If Wins[W].Modified Then T := T + '*';
  TabWidth := Length(T) * CHW + 28;
End;

{ premier onglet affiche : l'onglet actif doit etre visible }
Procedure TabScroll;
Var K, X, I : LongInt;
Begin
  Lay;
  I := TabIndex(ActDoc);
  If I < 0 Then Exit;
  If TabFirst > I Then TabFirst := I;
  If TabFirst < 0 Then TabFirst := 0;
  Repeat
    X := 2;
    For K := TabFirst To I Do X := X + TabWidth(TabOrd[K]) + 1;
    If (X <= LDocR - 20) Or (TabFirst >= I) Then Break;
    Inc(TabFirst);
  Until False;
End;

Function FreeDoc : LongInt;
Var K : LongInt;
Begin
  FreeDoc := -1;
  For K := 0 To MAXDOC - 1 Do
    If Not Wins[K].Used Then
    Begin
      FreeDoc := K;
      Exit;
    End;
End;

Procedure Activate(W : LongInt);
Begin
  If (W < 0) Or Not Wins[W].Used Then Exit;
  ActDoc := W;
  StartMode := False;
  Focus := FP_DOC;
  TabScroll;
  Redraw;
End;

{ nouveau document vide de capacite C, ajoute aux onglets }
Function NewFilledDoc(C : LongInt) : LongInt;
Var W : LongInt;
Begin
  NewFilledDoc := -1;
  W := FreeDoc;
  If W < 0 Then
  Begin
    ShowMsg(Acc('Trop de documents ouverts : fermez-en un.'), PRODUCT, MB_OK Or MB_WARNING);
    Exit;
  End;
  FillChar(Wins[W], SizeOf(TWin), 0);
  Wins[W].Used := True;
  Wins[W].Kind := WK_EDIT;
  Wins[W].FileName := '';
  Wins[W].Caption := '';
  Wins[W].UTypeLine := -1;
  Wins[W].Crlf := True;
  Wins[W].FinalNL := True;
  Wins[W].Lang := LG_TEXT;
  If Not DocInit(W, C) Then
  Begin
    Wins[W].Used := False;
    ShowMsg(Acc('M^emoire insuffisante.'), PRODUCT, MB_OK Or MB_ERROR);
    Exit;
  End;
  TabOrd[NTab] := W;
  Inc(NTab);
  NewFilledDoc := W;
End;

Function FindDoc(N : String) : LongInt;
Var K : LongInt;
Begin
  FindDoc := -1;
  N := UpStr(NormPath(N));
  For K := 0 To MAXDOC - 1 Do
    If Wins[K].Used And (Wins[K].FileName <> '') And (UpStr(Wins[K].FileName) = N) Then
    Begin
      FindDoc := K;
      Exit;
    End;
End;

Function FindCaption(C : String) : LongInt;
Var K : LongInt;
Begin
  FindCaption := -1;
  For K := 0 To MAXDOC - 1 Do
    If Wins[K].Used And (Wins[K].Caption = C) Then
    Begin
      FindCaption := K;
      Exit;
    End;
End;


{ --- lecture et ecriture par blocs de 32 Ko (voir CSDEV : le runtime
  n'a pas de tampon pour les fichiers et un programme PM n'est pas
  preempte) --- }
Var
  RdF, WrF : File;
  RdBuf, WrBuf : Array[0..32767] Of Byte;
  RdPos, RdLen, WrLen : LongInt;
  RdEnd, RdLong, RdTerm, RdCrlf, RdSeenEnd : Boolean;

Function ROpen(N : String) : Boolean;
Begin
  Assign(RdF, HostPath(N));
  {$I-} Reset(RdF, 1); {$I+}
  ROpen := IOResult = 0;
  RdPos := 0; RdLen := 0; RdEnd := False; RdLong := False; RdTerm := False; RdCrlf := False; RdSeenEnd := False;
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

{ ligne suivante ; RdTerm : la ligne finit par un saut de ligne ; RdLong :
  une ligne depassait 255 octets }
Function RLine(Var S : String) : Boolean;
Var C : LongInt; Any : Boolean;
Begin
  S := '';
  Any := False;
  RLine := False;
  RdTerm := False;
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
    If C = 10 Then
    Begin
      RdTerm := True;
      If Not RdSeenEnd Then RdCrlf := False;
      RdSeenEnd := True;
      Break;
    End;
    If C = 13 Then
    Begin
      If RdPos >= RdLen Then RFill;
      If (RdPos < RdLen) And (RdBuf[RdPos] = 10) Then
      Begin
        Inc(RdPos);
        If Not RdSeenEnd Then RdCrlf := True;
      End;
      RdSeenEnd := True;
      RdTerm := True;
      Break;
    End;
    If Length(S) < 255 Then S := S + Chr(C) Else RdLong := True;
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
  Assign(WrF, HostPath(N));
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

Function WStr(Const S : String) : Boolean;
Var K : LongInt;
Begin
  WStr := True;
  If WrLen + Length(S) + 2 > SizeOf(WrBuf) Then WStr := WFlush;
  For K := 1 To Length(S) Do WrBuf[WrLen + K - 1] := Ord(S[K]);
  WrLen := WrLen + Length(S);
End;

Function WClose : Boolean;
Var Ok : Boolean;
Begin
  Ok := WFlush;
  {$I-} Close(WrF); {$I+}
  WClose := Ok And (IOResult = 0);
End;

{ charger le fichier N dans le document W : marque UTF-8, UTF-8 sans
  marque, fins de ligne et saut final gardes pour l'enregistrement ; une
  ligne trop longue ou un caractere absent de la page 850 : lecture seule }
Function LoadFile(W : LongInt; N : String) : Boolean;
Var S : String; First, AnyU8 : Boolean; K : LongInt;
Begin
  LoadFile := False;
  If Not ROpen(N) Then Exit;
  { premier passage : UTF-8 ? }
  AnyU8 := False;
  First := True;
  Wins[W].Bom := False;
  While RLine(S) Do
  Begin
    If First And (Length(S) >= 3) And (S[1] = #$EF) And (S[2] = #$BB) And (S[3] = #$BF) Then Wins[W].Bom := True;
    First := False;
    If HasUtf8(S) Then AnyU8 := True;
  End;
  RClose;
  Wins[W].Utf8 := Wins[W].Bom Or AnyU8;
  If Not ROpen(N) Then Exit;
  UndoOff := True;
  U8Lossy := False;
  First := True;
  Wins[W].FinalNL := False;
  While RLine(S) Do
  Begin
    If First And Wins[W].Bom Then Delete(S, 1, 3);
    If First Then Wins[W].Crlf := RdCrlf Or Not RdSeenEnd;
    First := False;
    If Wins[W].Utf8 Then S := U8To850(S);
    S := ExpandTabs(S);
    If Length(S) > MAXLEN Then RdLong := True;
    If Not DocIns(W, Wins[W].NLines, S) Then Break;
    Wins[W].FinalNL := RdTerm;
  End;
  If Not RdSeenEnd Then Wins[W].Crlf := True;
  RClose;
  If Wins[W].NLines = 0 Then
    If DocIns(W, 0, '') Then ;
  UndoOff := False;
  Wins[W].Modified := False;
  If RdLong Or U8Lossy Then
  Begin
    Wins[W].ReadOnly := True;
    K := 0;
  End;
  Wins[W].FTime := FileTimeOf(N);
  LoadFile := True;
End;

Function SaveFile(W : LongInt; N : String) : Boolean;
Var K : LongInt; Ok : Boolean; S, Nl : String;
Begin
  SaveFile := False;
  If Not WOpen(N) Then
  Begin
    ShowMsg(Acc('Impossible de cr^eer le fichier ') + N + '.', PRODUCT, MB_OK Or MB_ERROR);
    Exit;
  End;
  If Wins[W].Crlf Then Nl := #13#10 Else Nl := #10;
  Ok := True;
  If Wins[W].Bom Then Ok := WStr(#$EF#$BB#$BF);
  For K := 0 To Wins[W].NLines - 1 Do
  Begin
    S := GetLine(W, K);
    If Wins[W].Utf8 Then
    Begin
      { une ligne de 250 caracteres accentues depasse 255 octets en UTF-8 :
        ecrite en deux morceaux }
      If Not WStr(C850ToU8(Copy(S, 1, 120))) Then Ok := False;
      If Length(S) > 120 Then If Not WStr(C850ToU8(Copy(S, 121, 255))) Then Ok := False;
    End
    Else If Not WStr(S) Then Ok := False;
    If (K < Wins[W].NLines - 1) Or Wins[W].FinalNL Then If Not WStr(Nl) Then Ok := False;
  End;
  If Not WClose Then Ok := False;
  If Not Ok Then
  Begin
    ShowMsg(Acc('Erreur d''^ecriture du fichier ') + N + Acc(' (disque plein ?).'), PRODUCT, MB_OK Or MB_ERROR);
    Exit;
  End;
  Wins[W].Modified := False;
  Wins[W].FTime := FileTimeOf(N);
  UndoMarkSaved(W);
  SaveFile := True;
End;

{ fermer sans question }
Procedure CloseDocNow(W : LongInt);
Var K, J : LongInt;
Begin
  If (W < 0) Or Not Wins[W].Used Then Exit;
  DocFree(W);
  Wins[W].Used := False;
  J := 0;
  For K := 0 To NTab - 1 Do
    If TabOrd[K] <> W Then
    Begin
      TabOrd[J] := TabOrd[K];
      Inc(J);
    End;
  NTab := J;
  If ActDoc = W Then
  Begin
    If NTab > 0 Then ActDoc := TabOrd[NTab - 1] Else ActDoc := -1;
  End;
  If TabFirst >= NTab Then TabFirst := MaxI(0, NTab - 1);
  TabScroll;
  Redraw;
End;

{ vue en lecture seule (historique, diff, aide) : texte des lignes du
  fichier F (sortie d'une commande) }
Function ViewFile(Cap, F : String; Lang : LongInt) : LongInt;
Var W : LongInt; S : String;
Begin
  ViewFile := -1;
  W := FindCaption(Cap);
  If W >= 0 Then CloseDocNow(W);
  W := NewFilledDoc(512);
  If W < 0 Then Exit;
  Wins[W].Kind := WK_VIEW;
  Wins[W].ReadOnly := True;
  Wins[W].Caption := Copy(Cap, 1, 60);
  Wins[W].Lang := Lang;
  UndoOff := True;
  If ROpen(F) Then
  Begin
    While RLine(S) Do
    Begin
      If HasUtf8(S) Then S := U8To850(S);
      S := StripAnsi(ExpandTabs(S));
      If Not DocIns(W, Wins[W].NLines, S) Then Break;
    End;
    RClose;
  End;
  If Wins[W].NLines = 0 Then If DocIns(W, 0, '') Then ;
  UndoOff := False;
  Wins[W].Modified := False;
  Activate(W);
  ViewFile := W;
End;

{ vue d'un texte prepare (lignes separees par #10) }
Function ViewText(Cap : String; Lang : LongInt) : LongInt;
Var W : LongInt;
Begin
  ViewText := -1;
  W := FindCaption(Cap);
  If W >= 0 Then
  Begin
    Activate(W);
    ViewText := W;
    Exit;
  End;
  W := NewFilledDoc(256);
  If W < 0 Then Exit;
  Wins[W].Kind := WK_VIEW;
  Wins[W].ReadOnly := True;
  Wins[W].Caption := Copy(Cap, 1, 60);
  Wins[W].Lang := Lang;
  ViewText := W;
End;

Procedure ViewLine(W : LongInt; S : String);
Begin
  UndoOff := True;
  If DocIns(W, Wins[W].NLines, S) Then ;
  UndoOff := False;
  Wins[W].Modified := False;
End;

{ ==================================================================== }
{ Explorateur de solutions : lignes visibles                            }
{ ==================================================================== }

Function IsExp(Key : String) : Boolean;
Var K : LongInt;
Begin
  IsExp := False;
  Key := UpStr(Key);
  For K := 0 To NExp - 1 Do
    If ExpKeys[K] = Key Then
    Begin
      IsExp := True;
      Exit;
    End;
End;

Procedure SetExp(Key : String; On : Boolean);
Var K, J : LongInt;
Begin
  Key := UpStr(Copy(Key, 1, 120));
  J := -1;
  For K := 0 To NExp - 1 Do
    If ExpKeys[K] = Key Then J := K;
  If On Then
  Begin
    If (J < 0) And (NExp < MAXEXP) Then
    Begin
      ExpKeys[NExp] := Key;
      Inc(NExp);
    End;
  End
  Else If J >= 0 Then
  Begin
    For K := J To NExp - 2 Do ExpKeys[K] := ExpKeys[K + 1];
    Dec(NExp);
  End;
End;

Procedure AddRow(Kind, Ref, Level, Icon : LongInt; Kids : Boolean; Text, Key : String; Git : Char);
Begin
  If NRows >= MAXROW Then Exit;
  Rows^[NRows].Kind := Kind;
  Rows^[NRows].Ref := Ref;
  Rows^[NRows].Level := Level;
  Rows^[NRows].Icon := Icon;
  Rows^[NRows].Kids := Kids;
  Rows^[NRows].Open := Kids And IsExp(Key);
  Rows^[NRows].Text := Copy(Text, 1, 100);
  Rows^[NRows].Key := Copy(Key, 1, 140);
  Rows^[NRows].Git := Git;
  Inc(NRows);
End;

Function ProjIcon(P : LongInt) : LongInt;
Begin
  If Not Prj^[P].Loaded Or (Prj^[P].Kind = PK_OTHER) Or (Prj^[P].Kind = PK_NONE) Then ProjIcon := IC_BAD
  Else If Prj^[P].Kind = PK_CPP Then ProjIcon := IC_CPPPROJ
  Else ProjIcon := IC_CSPROJ;
End;

Function ProjLabel(P : LongInt) : String;
Var S : String;
Begin
  S := Prj^[P].Name;
  If Prj^[P].Kind = PK_FOLDER Then
  Begin
    ProjLabel := S;
    Exit;
  End;
  If (Prj^[P].Kind = PK_OTHER) Or (Prj^[P].Kind = PK_NONE) Then S := S + ' (non pris en charge)'
  Else If Not Prj^[P].Loaded Then S := S + Acc(' (non charg^e)');
  ProjLabel := S;
End;

Function RefCount(P, Kind : LongInt) : LongInt;
Var K, N : LongInt;
Begin
  N := 0;
  For K := 0 To NRef - 1 Do
    If (Refs^[K].Proj = P) And (Refs^[K].Kind = Kind) Then Inc(N);
  RefCount := N;
End;

Function RefGroupName(Kind : LongInt) : String;
Begin
  Case Kind Of
    RF_FW : RefGroupName := 'Frameworks';
    RF_PKG : RefGroupName := 'Packages';
    RF_PROJ : RefGroupName := 'Projets';
  Else RefGroupName := 'Assemblys';
  End;
End;

Function RefIcon(Kind : LongInt) : LongInt;
Begin
  Case Kind Of
    RF_FW : RefIcon := IC_FW;
    RF_PKG : RefIcon := IC_PKG;
    RF_PROJ : RefIcon := IC_PREF;
  Else RefIcon := IC_ASM;
  End;
End;

Function RefLabel(R : LongInt) : String;
Begin
  If (Refs^[R].Kind = RF_PKG) And (Refs^[R].Path <> '') Then RefLabel := Refs^[R].Name + ' (' + Refs^[R].Path + ')'
  Else If (Refs^[R].Kind = RF_PROJ) And (Refs^[R].Target >= 0) Then RefLabel := Prj^[Refs^[R].Target].Name
  Else RefLabel := Refs^[R].Name;
End;

Procedure AddRefRows(P, Kind, Level : LongInt);
Var K : LongInt;
Begin
  For K := 0 To NRef - 1 Do
    If (Refs^[K].Proj = P) And (Refs^[K].Kind = Kind) Then
      AddRow(RW_REF, K, Level, RefIcon(Kind), False, RefLabel(K), 'R' + Prj^[P].Guid + '|' + IStr(K), ' ');
End;

{ lignes d'un projet charge : dependances puis dossiers et fichiers }
Procedure AddProjContent(P, Level : LongInt);
Var K, J, Hide, Ic, N : LongInt; G, Key, DKey : String; Grp : Array[0..3] Of LongInt; Ch : Char;
Begin
  G := Prj^[P].Guid;
  { dependances }
  N := 0;
  For K := 0 To NRef - 1 Do If Refs^[K].Proj = P Then Inc(N);
  DKey := 'D' + G;
  If (Prj^[P].Kind = PK_CSSDK) Or (Prj^[P].Kind = PK_VBSDK) Then
  Begin
    AddRow(RW_DEPS, P, Level, IC_DEPS, N > 0, Acc('D^ependances'), DKey, ' ');
    If (N > 0) And IsExp(DKey) Then
    Begin
      Grp[0] := RF_FW; Grp[1] := RF_PKG; Grp[2] := RF_PROJ; Grp[3] := RF_ASM;
      For J := 0 To 3 Do
        If RefCount(P, Grp[J]) > 0 Then
        Begin
          Key := 'G' + G + '|' + IStr(Grp[J]);
          AddRow(RW_DEPGRP, P * 8 + Grp[J], Level + 1, RefIcon(Grp[J]), True, RefGroupName(Grp[J]), Key, ' ');
          If IsExp(Key) Then AddRefRows(P, Grp[J], Level + 2);
        End;
    End;
  End
  Else If (Prj^[P].Kind = PK_CSOLD) Or (N > 0) Then
  Begin
    AddRow(RW_DEPS, P, Level, IC_DEPS, N > 0, Acc('R^ef^erences'), DKey, ' ');
    If (N > 0) And IsExp(DKey) Then
    Begin
      AddRefRows(P, RF_PROJ, Level + 1);
      AddRefRows(P, RF_ASM, Level + 1);
      AddRefRows(P, RF_PKG, Level + 1);
      AddRefRows(P, RF_FW, Level + 1);
    End;
  End;
  { dossiers et fichiers }
  Hide := 9999;
  For K := PNFirst[P] To PNFirst[P] + PNCount[P] - 1 Do
  Begin
    If PN^[K].Level > Hide Then Continue;
    Hide := 9999;
    Key := 'N' + G + '|' + PN^[K].Key;
    If PN^[K].Item < 0 Then
    Begin
      AddRow(RW_PFOLDER, K, Level + PN^[K].Level, IC_FOLDER, True, PN^[K].Name, Key, ' ');
      If IsExp(Key) Then Rows^[NRows - 1].Icon := IC_FOLDERO
      Else Hide := PN^[K].Level;
    End
    Else
    Begin
      J := PN^[K].Item;
      Ic := FileIcon(Itm^[J].Rel);
      Ch := GitStateOf(ItemFull(J));
      AddRow(RW_FILE, J, Level + PN^[K].Level, Ic, False, PN^[K].Name, Key, Ch);
    End;
  End;
End;

Procedure AddSolNode(P, Level : LongInt);
Var K, Q, Gap, N, T : LongInt; Key : String; Kids : Array[0..MAXPRJ - 1] Of LongInt; Has : Boolean;
Begin
  If Prj^[P].Kind = PK_FOLDER Then
  Begin
    Key := 'F' + Prj^[P].Guid;
    Has := False;
    For K := 0 To NPrj - 1 Do If Prj^[K].Parent = P Then Has := True;
    For K := 0 To NItm - 1 Do If (Itm^[K].Proj = P) And (Itm^[K].Kind = IK_SOLITEM) Then Has := True;
    AddRow(RW_SFOLDER, P, Level, IC_FOLDER, Has, Prj^[P].Name, Key, ' ');
    If Not (Has And IsExp(Key)) Then Exit;
    Rows^[NRows - 1].Icon := IC_FOLDERO;
    { enfants : dossiers puis projets, par nom }
    N := 0;
    For K := 0 To NPrj - 1 Do
      If Prj^[K].Parent = P Then
      Begin
        Kids[N] := K;
        Inc(N);
      End;
    Gap := N Div 2;
    While Gap > 0 Do
    Begin
      For K := Gap To N - 1 Do
      Begin
        Q := K;
        While (Q >= Gap) And (((Prj^[Kids[Q - Gap]].Kind <> PK_FOLDER) And (Prj^[Kids[Q]].Kind = PK_FOLDER)) Or
              (((Prj^[Kids[Q - Gap]].Kind = PK_FOLDER) = (Prj^[Kids[Q]].Kind = PK_FOLDER)) And
               (UpStr(Prj^[Kids[Q - Gap]].Name) > UpStr(Prj^[Kids[Q]].Name)))) Do
        Begin
          T := Kids[Q]; Kids[Q] := Kids[Q - Gap]; Kids[Q - Gap] := T;
          Q := Q - Gap;
        End;
      End;
      Gap := Gap Div 2;
    End;
    For K := 0 To N - 1 Do AddSolNode(Kids[K], Level + 1);
    For K := 0 To NItm - 1 Do
      If (Itm^[K].Proj = P) And (Itm^[K].Kind = IK_SOLITEM) Then
        AddRow(RW_SOLITEM, K, Level + 1, FileIcon(Itm^[K].Rel), False, NameOf(Itm^[K].Rel),
               'I' + Prj^[P].Guid + '|' + Itm^[K].Rel, GitStateOf(ItemFull(K)));
    Exit;
  End;
  Key := 'P' + Prj^[P].Guid;
  AddRow(RW_PROJ, P, Level, ProjIcon(P), Prj^[P].Loaded, ProjLabel(P), Key, GitStateOf(Prj^[P].Full));
  If Prj^[P].Loaded And IsExp(Key) Then AddProjContent(P, Level + 1);
End;

{ --- vue Dossier (Ouvrir un dossier) : repertoires developpes lus a la
  demande --- }
Procedure AddDirRows(Dir : String; Level : LongInt);
Var SR : SearchRec; Ds, Fs : Array[0..199] Of String[100]; ND, NF, K, J : LongInt; T, Key : String;
Begin
  ND := 0; NF := 0;
  {$IFDEF OS2PC}
  FindFirst(Dir + '*.*', AnyFile, SR);
  {$ELSE}
  FindFirst(HostPath(Dir) + '*', AnyFile, SR);
  {$ENDIF}
  While DosError = 0 Do
  Begin
    If (SR.Name <> '.') And (SR.Name <> '..') Then
    Begin
      If (SR.Attr And Directory) <> 0 Then
      Begin
        If (UpStr(SR.Name) <> '.GIT') And (UpStr(SR.Name) <> '.VS') And (ND < 200) Then
        Begin
          Ds[ND] := SR.Name;
          Inc(ND);
        End;
      End
      Else If NF < 200 Then
      Begin
        Fs[NF] := SR.Name;
        Inc(NF);
      End;
    End;
    FindNext(SR);
  End;
  {$IFNDEF OS2PC}
  FindClose(SR);
  {$ENDIF}
  { tri simple }
  For K := 1 To ND - 1 Do
    For J := K DownTo 1 Do
      If UpStr(Ds[J - 1]) > UpStr(Ds[J]) Then
      Begin
        T := Ds[J]; Ds[J] := Ds[J - 1]; Ds[J - 1] := T;
      End
      Else Break;
  For K := 1 To NF - 1 Do
    For J := K DownTo 1 Do
      If UpStr(Fs[J - 1]) > UpStr(Fs[J]) Then
      Begin
        T := Fs[J]; Fs[J] := Fs[J - 1]; Fs[J - 1] := T;
      End
      Else Break;
  For K := 0 To ND - 1 Do
  Begin
    Key := 'E' + Dir + Ds[K] + '\';
    AddRow(RW_FE, 0, Level, IC_FOLDER, True, Ds[K], Key, GitStateOf(Dir + Ds[K] + '\'));
    If IsExp(Key) And (Level < 12) Then
    Begin
      Rows^[NRows - 1].Icon := IC_FOLDERO;
      AddDirRows(Dir + Ds[K] + '\', Level + 1);
    End;
  End;
  For K := 0 To NF - 1 Do
    AddRow(RW_FE, 1, Level, FileIcon(Fs[K]), False, Fs[K], 'E' + Dir + Fs[K], GitStateOf(Dir + Fs[K]));
End;

Procedure BuildRows;
Var K, N, L, Q, Gap, T : LongInt; Kids : Array[0..MAXPRJ - 1] Of LongInt; S : String;
Begin
  If NRows > 0 Then
    If (RowSel >= 0) And (RowSel < NRows) Then SelKey := Rows^[RowSel].Key;
  NRows := 0;
  If SolKind = SK_NONE Then
  Begin
    RowSel := -1;
    Exit;
  End;
  If SolKind = SK_FOLDER Then
  Begin
    AddRow(RW_SOL, 0, 0, IC_FOLDERO, True, Acc('Dossier ') + SlnName + ' (' + SlnDir + ')', 'S', ' ');
    If IsExp('S') Then AddDirRows(SlnDir, 1);
  End
  Else
  Begin
    N := 0; L := 0;
    For K := 0 To NPrj - 1 Do
      If Prj^[K].Kind <> PK_FOLDER Then
      Begin
        Inc(N);
        If Prj^[K].Loaded Then Inc(L);
      End;
    S := 'Solution ''' + SlnName + ''' (' + IStr(L) + ' sur ' + IStr(N) + ' projet';
    If N > 1 Then S := S + 's';
    AddRow(RW_SOL, 0, 0, IC_SOL, True, S + ')', 'S', GitStateOf(SlnPath));
    If IsExp('S') Then
    Begin
      N := 0;
      For K := 0 To NPrj - 1 Do
        If Prj^[K].Parent < 0 Then
        Begin
          Kids[N] := K;
          Inc(N);
        End;
      { dossiers de solution d'abord, puis par nom (comme Visual Studio) }
      Gap := N Div 2;
      While Gap > 0 Do
      Begin
        For K := Gap To N - 1 Do
        Begin
          Q := K;
          While (Q >= Gap) And (((Prj^[Kids[Q - Gap]].Kind <> PK_FOLDER) And (Prj^[Kids[Q]].Kind = PK_FOLDER)) Or
                (((Prj^[Kids[Q - Gap]].Kind = PK_FOLDER) = (Prj^[Kids[Q]].Kind = PK_FOLDER)) And
                 (UpStr(Prj^[Kids[Q - Gap]].Name) > UpStr(Prj^[Kids[Q]].Name)))) Do
          Begin
            T := Kids[Q]; Kids[Q] := Kids[Q - Gap]; Kids[Q - Gap] := T;
            Q := Q - Gap;
          End;
        End;
        Gap := Gap Div 2;
      End;
      For K := 0 To N - 1 Do AddSolNode(Kids[K], 1);
    End;
  End;
  { selection gardee }
  RowSel := -1;
  For K := 0 To NRows - 1 Do
    If Rows^[K].Key = SelKey Then
    Begin
      RowSel := K;
      Break;
    End;
  If (RowSel < 0) And (NRows > 0) Then RowSel := 0;
  If RowTop > NRows - 1 Then RowTop := MaxI(0, NRows - 1);
End;

{ ==================================================================== }
{ Modifications Git : lignes                                            }
{ ==================================================================== }
{ en-tete "Modifications indexees (n)", fichiers indexes, en-tete
  "Modifications (n)", fichiers modifies ou non suivis. Ligne V :
  rend le genre (0 en-tete indexees, 1 en-tete modifications, 2 fichier
  indexe, 3 fichier modifie, -1 rien) et l'indice dans Gc. }

Function GcStaged(K : LongInt) : Boolean;
Begin
  GcStaged := (Gc^[K].X <> ' ') And (Gc^[K].X <> '?') And (Gc^[K].X <> '!');
End;

Function GcChanged(K : LongInt) : Boolean;
Begin
  GcChanged := (Gc^[K].Y <> ' ') Or (Gc^[K].X = '?');
End;

Function GitRowCount : LongInt;
Var K, A, B : LongInt;
Begin
  A := 0; B := 0;
  For K := 0 To NGc - 1 Do
  Begin
    If GcStaged(K) Then Inc(A);
    If GcChanged(K) Then Inc(B);
  End;
  GitRowCount := A + B + 2;
End;

Function GitRow(V : LongInt; Var Idx : LongInt) : LongInt;
Var K, N : LongInt;
Begin
  GitRow := -1; Idx := -1;
  If V = 0 Then
  Begin
    GitRow := 0;
    Exit;
  End;
  N := 1;
  For K := 0 To NGc - 1 Do
    If GcStaged(K) Then
    Begin
      If N = V Then
      Begin
        GitRow := 2; Idx := K;
        Exit;
      End;
      Inc(N);
    End;
  If N = V Then
  Begin
    GitRow := 1;
    Exit;
  End;
  Inc(N);
  For K := 0 To NGc - 1 Do
    If GcChanged(K) Then
    Begin
      If N = V Then
      Begin
        GitRow := 3; Idx := K;
        Exit;
      End;
      Inc(N);
    End;
End;

{ ==================================================================== }
{ Proprietes de l'element choisi dans l'Explorateur                     }
{ ==================================================================== }

Procedure PropAdd(N, V : String);
Begin
  If PropN >= MAXPROP Then Exit;
  PropName[PropN] := Copy(N, 1, 120);
  PropVal[PropN] := Copy(V, 1, 120);
  Inc(PropN);
End;

Function ItemKindName(K : LongInt) : String;
Var E : String; P : LongInt;
Begin
  P := Itm^[K].Proj;
  E := ExtOf(Itm^[K].Rel);
  Case Itm^[K].Kind Of
    IK_COMPILE : If Prj^[P].Kind = PK_CPP Then ItemKindName := 'Compilateur C/C++' Else ItemKindName := 'Compiler (C#)';
    IK_INCLUDE : ItemKindName := 'Fichier d''en-t'#136'te C/C++';
    IK_SOLITEM : ItemKindName := Acc('^El^ement de solution');
  Else ItemKindName := 'Aucun';
  End;
End;

Procedure BuildProps;
Var R, P, K : LongInt; S : String; B : Boolean;
Begin
  PropN := 0;
  If (RowSel < 0) Or (RowSel >= NRows) Then Exit;
  R := RowSel;
  Case Rows^[R].Kind Of
    RW_SOL :
      If SolKind = SK_FOLDER Then
      Begin
        PropAdd('(Nom)', SlnName);
        PropAdd(Acc('Chemin d''acc^es'), SlnDir);
      End
      Else
      Begin
        PropAdd('(Nom)', SlnName);
        PropAdd('Chemin du fichier', SlnPath);
        If SolKind = SK_SLNX Then PropAdd('Format', 'XML (.slnx)')
        Else If SolKind = SK_TEMP Then PropAdd('Format', 'temporaire (projet seul)')
        Else PropAdd('Format', 'Format ' + SlnFmt);
        If SlnVsVer <> '' Then PropAdd('VisualStudioVersion', SlnVsVer);
        If SlnMinVer <> '' Then PropAdd('MinimumVisualStudioVersion', SlnMinVer);
        P := StartupProject;
        If P >= 0 Then PropAdd(Acc('Projet de d^emarrage'), Prj^[P].Name);
        PropAdd('Configuration active', CurCfg + '|' + CurPlat);
        S := '';
        For K := 0 To NSlnCfg - 1 Do
        Begin
          If S <> '' Then S := S + ', ';
          S := S + SlnCfg[K];
        End;
        PropAdd('Configurations', S);
        If SlnGuid <> '' Then PropAdd('SolutionGuid', SlnGuid);
      End;
    RW_SFOLDER :
      Begin
        P := Rows^[R].Ref;
        PropAdd('(Nom)', Prj^[P].Name);
        PropAdd('Type', 'Dossier de solution');
        PropAdd('GUID', Prj^[P].Guid);
      End;
    RW_PROJ :
      Begin
        P := Rows^[R].Ref;
        PropAdd('(Nom)', Prj^[P].Name);
        PropAdd('Fichier projet', Prj^[P].Full);
        PropAdd('Type', KindName(Prj^[P].Kind));
        PropAdd('GUID', Prj^[P].Guid);
        If Not Prj^[P].Loaded Then PropAdd(Acc('^Etat'), Prj^[P].Err)
        Else
        Begin
          If IsCsKind(Prj^[P].Kind) Then
          Begin
            PropAdd('OutputType', Prj^[P].OutputType);
            If Prj^[P].TFw <> '' Then PropAdd('TargetFramework', Prj^[P].TFw);
            PropAdd('AssemblyName', Prj^[P].AsmName);
            PropAdd('RootNamespace', Prj^[P].RootNs);
            If Prj^[P].StartObj <> '' Then PropAdd('StartupObject', Prj^[P].StartObj);
            If Prj^[P].Sdk <> '' Then PropAdd('Sdk', Prj^[P].Sdk);
            PropAdd('Compilateur', 'Zero C# (' + CscPath + ')');
          End
          Else
          Begin
            PropAdd('ConfigurationType', Prj^[P].ConfType);
            If Prj^[P].Toolset <> '' Then PropAdd('PlatformToolset', Prj^[P].Toolset);
            PropAdd('Compilateur', 'CPPC (' + CppcPath + ')');
          End;
          S := ProjDefs(P);
          If S <> '' Then PropAdd(Acc('Symboles d^efinis'), S);
          PropAdd('Sortie', OutFileOf(P));
          PropAdd('Configuration du projet', ProjCfg(P, B));
        End;
      End;
    RW_FILE, RW_SOLITEM :
      Begin
        K := Rows^[R].Ref;
        S := ItemFull(K);
        PropAdd('Nom de fichier', NameOf(S));
        PropAdd('Chemin complet', S);
        PropAdd(Acc('Action de g^en^eration'), ItemKindName(K));
        If Itm^[K].Implicit Then PropAdd('Inclusion', 'implicite (style SDK)');
        If GitIsRepo Then
        Begin
          Case GitStateOf(S) Of
            'M' : PropAdd('Git', Acc('modifi^e'));
            'A' : PropAdd('Git', Acc('ajout^e'));
            'D' : PropAdd('Git', Acc('supprim^e'));
            '?' : PropAdd('Git', 'non suivi');
          Else PropAdd('Git', Acc('inchang^e'));
          End;
        End;
      End;
    RW_REF :
      Begin
        K := Rows^[R].Ref;
        PropAdd('(Nom)', Refs^[K].Name);
        Case Refs^[K].Kind Of
          RF_PROJ : PropAdd('Type', Acc('R^ef^erence de projet'));
          RF_PKG : PropAdd('Type', 'Package NuGet (non pris en charge par Zero C#)');
          RF_FW : PropAdd('Type', 'Framework');
        Else PropAdd('Type', 'Assembly');
        End;
        If Refs^[K].Path <> '' Then PropAdd('Chemin ou version', Refs^[K].Path);
      End;
    RW_FE :
      PropAdd('Chemin complet', Copy(Rows^[R].Key, 2, 255));
  End;
End;

{ ==================================================================== }
{ Dessin                                                                }
{ ==================================================================== }

Function HasSel(W : LongInt) : Boolean;
Begin
  HasSel := (W >= 0) And Wins[W].SelOn And
            ((Wins[W].SAX <> Wins[W].CX) Or (Wins[W].SAY <> Wins[W].CY));
End;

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

{ --- accolades correspondantes (au curseur) --- }
Var MatchW, MatchL1, MatchC1, MatchL2, MatchC2 : LongInt;

Function CodeCh(Const S : String; C : LongInt) : Boolean;
Begin
  CodeCh := (C >= 1) And (C <= Length(S)) And (Col[C] = C_TEXT);
End;

Procedure FindMatch(W : LongInt);
Var S, Op, Cl : String; L, C, D, Dir, N, K, Lim : LongInt; Ch, A, B : Char;
Begin
  MatchW := -1;
  If (W < 0) Or HasSel(W) Then Exit;
  If Not (Wins[W].Lang In [LG_CS, LG_CPP, LG_JSON, LG_JS, LG_CSS]) Then Exit;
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

Var PaintFile : String;                { fichier du document peint (majuscules) }

{ diagnostic le plus grave de la ligne I (1 erreur, 2 avertissement) }
Function LineMark(I : LongInt; Var C : LongInt) : LongInt;
Var K, R : LongInt;
Begin
  R := 0; C := 0;
  If PaintFile <> '' Then
    For K := 0 To NErr - 1 Do
      If (Errs^[K].Line = I + 1) And (UpStr(Errs^[K].FileN) = PaintFile) Then
      Begin
        If Errs^[K].Kind = MK_ERR Then
        Begin
          If R <> 1 Then C := Errs^[K].Col;
          R := 1;
        End
        Else If (Errs^[K].Kind = MK_WARN) And (R = 0) Then
        Begin
          R := 2;
          C := Errs^[K].Col;
        End;
      End;
  LineMark := R;
End;

Procedure PaintLine(Hps, W, I, X1, Y, X2 : LongInt; Active : Boolean);
Var S, Run : String; K, C0, Fg, Bg, Fg0, Bg0, X, NC, Lc, G, Mk, MC, E : LongInt; Sel : Boolean;
Begin
  G := GutW(W);
  FillR(Hps, X1 + G, Y, X2, Y + CHH, CLR_WHITE);
  Mk := 0; MC := 0;
  If I < Wins[W].NLines Then Mk := LineMark(I, MC);
  If G > 0 Then
  Begin
    Fg := CLR_DARKCYAN; Bg := CLR_WHITE;
    If Mk = 1 Then Begin Fg := CLR_WHITE; Bg := CLR_RED; End
    Else If Mk = 2 Then Begin Fg := CLR_BLACK; Bg := CLR_YELLOW; End;
    FillR(Hps, X1, Y, X1 + G, Y + CHH, Bg);
    DrawLn(Hps, X1 + G - 2, Y, X1 + G - 2, Y + CHH - 1, CLR_PALEGRAY);
    If I < Wins[W].NLines Then
    Begin
      S := IStr(I + 1);
      TextAt(Hps, X1 + G - CHW - Length(S) * CHW, Y, X1 + G, S, Fg, Bg);
    End;
  End
  Else If Mk > 0 Then
  Begin
    If Mk = 1 Then FillR(Hps, X1, Y, X1 + 3, Y + CHH, CLR_RED) Else FillR(Hps, X1, Y, X1 + 3, Y + CHH, CLR_YELLOW);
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
        If Fg = C_ASPD Then Begin Fg := CLR_BLACK; Bg := CLR_YELLOW; End;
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
      If Mk = 1 Then C0 := CLR_RED Else C0 := CLR_DARKGREEN;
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

Procedure PaintText(Hps : LongInt);
Var W, X1, Y1, X2, Y2, R, K : LongInt; Active : Boolean;
Begin
  W := ActDoc;
  TextArea(X1, Y1, X2, Y2);
  If W < 0 Then Exit;
  Active := Focus = FP_DOC;
  PaintFile := UpStr(Wins[W].FileName);
  If Active Then FindMatch(W) Else MatchW := -1;
  R := (Y2 - Y1 + CHH - 1) Div CHH;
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

Procedure PaintEditorBars(Hps : LongInt);
Var W, X1, Y1, X2, Y2, L, TP, TS : LongInt;
Begin
  W := ActDoc;
  TextArea(X1, Y1, X2, Y2);
  VScroll(Hps, X2, Y1, Y2, Wins[W].NLines + ERows(W) - 1, ERows(W), Wins[W].TopL);
  FillR(Hps, X1, Y2, X2, Y2 + SBW, CLR_PALEGRAY);
  DrawLn(Hps, X1, Y2, X2 - 1, Y2, CLR_DARKGRAY);
  PaintButton(Hps, X1, Y2, X1 + SBW, Y2 + SBW); Arrow(Hps, X1, Y2, X1 + SBW, Y2 + SBW, 2);
  PaintButton(Hps, X2 - SBW, Y2, X2, Y2 + SBW); Arrow(Hps, X2 - SBW, Y2, X2, Y2 + SBW, 3);
  L := X2 - X1 - 2 * SBW;
  If L > 4 Then
  Begin
    ThumbOf(L, MAXLEN + 1, ECols(W), Wins[W].LeftC, TP, TS);
    PaintButton(Hps, X1 + SBW + TP, Y2, X1 + SBW + TP + TS, Y2 + SBW);
  End;
  FillR(Hps, X2, Y2, X2 + SBW, Y2 + SBW, CLR_PALEGRAY);
End;

{ onglets des documents ; rend aussi les positions pour la souris }
Var TabX1, TabX2 : Array[0..MAXDOC - 1] Of LongInt;

Procedure TabPos;
Var K, X : LongInt;
Begin
  Lay;
  For K := 0 To MAXDOC - 1 Do
  Begin
    TabX1[K] := -1; TabX2[K] := -1;
  End;
  X := 2;
  For K := TabFirst To NTab - 1 Do
  Begin
    If X >= LDocR - 20 Then Break;
    TabX1[K] := X;
    TabX2[K] := MinI(X + TabWidth(TabOrd[K]), LDocR - 20);
    X := TabX2[K] + 1;
  End;
End;

Procedure PaintTabs(Hps : LongInt);
Var K, W, Y, Bg, Fg : LongInt; T : String;
Begin
  Y := LWTop;
  FillR(Hps, 0, Y, LDocR, Y + TABH, CLR_PALEGRAY);
  DrawLn(Hps, 0, Y + TABH - 1, LDocR - 1, Y + TABH - 1, CLR_DARKGRAY);
  TabPos;
  For K := 0 To NTab - 1 Do
  Begin
    If TabX1[K] < 0 Then Continue;
    W := TabOrd[K];
    T := DocTitle(W);
    If Wins[W].Modified Then T := T + '*';
    If W = ActDoc Then
    Begin
      If Focus = FP_DOC Then Begin Bg := SYSCLR_ACTIVETITLE; Fg := SYSCLR_ACTIVETITLETEXT; End
      Else Begin Bg := CLR_WHITE; Fg := CLR_BLACK; End;
      FillR(Hps, TabX1[K], Y + 1, TabX2[K], Y + TABH, Bg);
      Bevel(Hps, TabX1[K], Y + 1, TabX2[K], Y + TABH + 1, True);
    End
    Else
    Begin
      Bg := CLR_PALEGRAY; Fg := CLR_BLACK;
      FillR(Hps, TabX1[K], Y + 3, TabX2[K], Y + TABH - 1, Bg);
      Bevel(Hps, TabX1[K], Y + 3, TabX2[K], Y + TABH - 1, True);
    End;
    If Wins[W].Kind = WK_VIEW Then Fg := CLR_DARKBLUE;
    If (W = ActDoc) And (Focus = FP_DOC) Then Fg := SYSCLR_ACTIVETITLETEXT;
    TextAt(Hps, TabX1[K] + 6, Y + 2, TabX2[K] - 18, T, Fg, Bg);
    { case de fermeture }
    TextAt(Hps, TabX2[K] - 14, Y + 2, TabX2[K] - 4, 'x', Fg, Bg);
  End;
  { liste des documents (si des onglets sont caches) }
  If NTab > 0 Then
  Begin
    PaintButton(Hps, LDocR - 18, Y + 2, LDocR - 2, Y + TABH - 2);
    Arrow(Hps, LDocR - 18, Y + 2, LDocR - 2, Y + TABH - 2, 1);
  End;
End;

{ --- page d'accueil (sans document) --- }
Procedure PaintWelcome(Hps : LongInt);
Var X1, Y1, X2, Y2, Y : LongInt;
Begin
  X1 := 0; Y1 := LWTop; X2 := LDocR; Y2 := LDocB;
  FillR(Hps, X1, Y1, X2, Y2, CLR_DARKGRAY);
  Y := Y1 + (Y2 - Y1) Div 2 - 72;
  If Y < Y1 + 4 Then Y := Y1 + 4;
  TextCenter(Hps, X1, Y, X2, Y + CHH, PRODUCT, CLR_WHITE, CLR_DARKGRAY);
  Y := Y + 28;
  TextCenter(Hps, X1, Y, X2, Y + CHH, Acc('Double-clic dans l''Explorateur : ouvrir'), CLR_PALEGRAY, CLR_DARKGRAY);
  Y := Y + 20;
  TextCenter(Hps, X1, Y, X2, Y + CHH, Acc('G^en^erer la solution    Ctrl+Maj+B'), CLR_PALEGRAY, CLR_DARKGRAY);
  Y := Y + 20;
  TextCenter(Hps, X1, Y, X2, Y + CHH, Acc('D^emarrer sans d^ebogage   Ctrl+F5'), CLR_PALEGRAY, CLR_DARKGRAY);
  Y := Y + 20;
  TextCenter(Hps, X1, Y, X2, Y + CHH, Acc('Ouvrir un fichier          Ctrl+O'), CLR_PALEGRAY, CLR_DARKGRAY);
  Y := Y + 20;
  TextCenter(Hps, X1, Y, X2, Y + CHH, Acc('Nouveau projet         Ctrl+Maj+N'), CLR_PALEGRAY, CLR_DARKGRAY);
End;

Procedure PaintDocArea(Hps : LongInt);
Begin
  Lay;
  If ActDoc < 0 Then
  Begin
    FillR(Hps, 0, LWTop, LDocR, LWTop + TABH, CLR_PALEGRAY);
    DrawLn(Hps, 0, LWTop + TABH - 1, LDocR - 1, LWTop + TABH - 1, CLR_DARKGRAY);
    PaintWelcome(Hps);
    Exit;
  End;
  PaintTabs(Hps);
  PaintText(Hps);
  PaintEditorBars(Hps);
End;

{ ==================================================================== }
{ Fenetre de demarrage                                                  }
{ ==================================================================== }

Const
  ST_CLONE = 1; ST_OPENSLN = 2; ST_OPENDIR = 3; ST_NEWPROJ = 4; ST_NOCODE = 5; ST_DLOAD = 6; ST_REC0 = 10;
  NSTART = 5;                          { boutons de la colonne Commencer }

Procedure StartBox(Var X1, Y1, X2, Y2 : LongInt; K : LongInt);
Var Cx : LongInt;
Begin
  Cx := MaxI(CW Div 2 - 20, CW - 340);
  X1 := Cx; X2 := CW - 16;
  { cinq boutons (le cinquieme : Telecharger un projet...) : ils tiennent
    avec le lien "Continuer sans code" dans une fenetre de 640 x 480 }
  Y1 := 92 + (K - 1) * 58; Y2 := Y1 + 52;
End;

Function StartHit(X, Y : LongInt) : LongInt;
Var K, X1, Y1, X2, Y2, Cx : LongInt;
Begin
  StartHit := 0;
  For K := 1 To NSTART Do
  Begin
    StartBox(X1, Y1, X2, Y2, K);
    If (X >= X1) And (X < X2) And (Y >= Y1) And (Y < Y2) Then
    Begin
      If K = 5 Then StartHit := ST_DLOAD Else StartHit := K;
      Exit;
    End;
  End;
  StartBox(X1, Y1, X2, Y2, NSTART);
  If (X >= X1) And (Y >= Y2 + 12) And (Y < Y2 + 12 + CHH) Then StartHit := ST_NOCODE;
  Cx := MaxI(CW Div 2 - 20, CW - 340);
  If (X >= 16) And (X < Cx - 16) And (Y >= 92) Then
  Begin
    K := (Y - 92) Div 36;
    If (K >= 0) And (K < MAXREC) Then
      If Recent[K + 1] <> '' Then StartHit := ST_REC0 + K;
  End;
End;

Procedure PaintStart(Hps : LongInt);
Var K, X1, Y1, X2, Y2, Cx, Y, Ic, N : LongInt; T, D : String;
Begin
  FillR(Hps, 0, 0, CW, CH, CLR_PALEGRAY);
  { bandeau }
  FillR(Hps, 0, 0, CW, 56, SYSCLR_ACTIVETITLE);
  DrawIco(Hps, IC_SOL, 16, 12, False);
  TextAt(Hps, 40, 10, CW, PRODUCT, SYSCLR_ACTIVETITLETEXT, SYSCLR_ACTIVETITLE);
  TextAt(Hps, 40, 30, CW, Acc('Environnement de d^eveloppement d''OS2-Zero : Zero C#, CPPC et Git'),
         SYSCLR_ACTIVETITLETEXT, SYSCLR_ACTIVETITLE);
  Cx := MaxI(CW Div 2 - 20, CW - 340);
  TextAt(Hps, 16, 66, Cx - 16, Acc('Ouvrir les ^el^ements r^ecents'), CLR_DARKBLUE, CLR_PALEGRAY);
  TextAt(Hps, Cx, 66, CW, 'Commencer', CLR_DARKBLUE, CLR_PALEGRAY);
  { elements recents }
  N := 0;
  FillR(Hps, 16, 90, Cx - 16, CH - 16, CLR_WHITE);
  Bevel(Hps, 15, 89, Cx - 15, CH - 15, False);
  For K := 1 To MAXREC Do
  Begin
    If Recent[K] = '' Then Continue;
    Y := 92 + (K - 1) * 36;
    If Y + 34 > CH - 16 Then Break;
    Inc(N);
    If ExtOf(Recent[K]) = '' Then Ic := IC_FOLDER Else Ic := FileIcon(Recent[K]);
    If Copy(Recent[K], Length(Recent[K]), 1) = '\' Then Ic := IC_FOLDER;
    DrawIco(Hps, Ic, 22, Y + 2, True);
    T := NameOf(NoTrail(Recent[K]));
    TextAt(Hps, 44, Y, Cx - 20, T, CLR_BLACK, CLR_WHITE);
    TextAt(Hps, 44, Y + 17, Cx - 20, DirOf(NoTrail(Recent[K])), CLR_DARKGRAY, CLR_WHITE);
  End;
  If N = 0 Then
    TextAt(Hps, 24, 100, Cx - 20, Acc('(aucun ^el^ement r^ecent)'), CLR_DARKGRAY, CLR_WHITE);
  { cinq actions }
  For K := 1 To NSTART Do
  Begin
    StartBox(X1, Y1, X2, Y2, K);
    FillR(Hps, X1, Y1, X2, Y2, CLR_PALEGRAY);
    Bevel(Hps, X1, Y1, X2, Y2, True);
    Bevel(Hps, X1 + 1, Y1 + 1, X2 - 1, Y2 - 1, True);
    Case K Of
      1 : Begin Ic := IC_GIT; T := Acc('Cloner un d^ep^ot'); D := Acc('Obtenir du code d''un d^ep^ot Git'); End;
      2 : Begin Ic := IC_OPEN; T := 'Ouvrir un projet ou une solution'; D := Acc('Fichier .sln, .csproj ou .vcxproj'); End;
      3 : Begin Ic := IC_FOLDERO; T := 'Ouvrir un dossier local'; D := Acc('Parcourir et modifier un dossier'); End;
      5 : Begin Ic := IC_DLOAD; T := Acc('T^el^echarger un projet...'); D := Acc('Obtenir boso, CRM-DarkSlateBlue...'); End;
    Else
      Begin Ic := IC_NEWPROJ; T := Acc('Cr^eer un projet'); D := Acc('Choisir un mod^gle de projet'); End;
    End;
    DrawIco(Hps, Ic, X1 + 10, Y1 + 10, False);
    TextAt(Hps, X1 + 34, Y1 + 8, X2 - 4, T, CLR_BLACK, CLR_PALEGRAY);
    TextAt(Hps, X1 + 34, Y1 + 30, X2 - 4, D, CLR_DARKGRAY, CLR_PALEGRAY);
  End;
  StartBox(X1, Y1, X2, Y2, NSTART);
  TextAt(Hps, X1, Y2 + 12, CW, Acc('Continuer sans code ->'), CLR_BLUE, CLR_PALEGRAY);
  DrawLn(Hps, X1, Y2 + 12 + CHH - 1, X1 + 22 * CHW - 1, Y2 + 12 + CHH - 1, CLR_BLUE);
End;

{ ==================================================================== }
{ Panneau de droite                                                     }
{ ==================================================================== }

Function RightTitle : String;
Begin
  Case RightTab Of
    RT_GIT : RightTitle := 'Modifications Git';
    RT_PROP : RightTitle := Acc('Propri^et^es');
  Else RightTitle := 'Explorateur de solutions';
  End;
End;

Function RightTabName(K : LongInt) : String;
Begin
  Case K Of
    RT_GIT : RightTabName := 'Git';
    RT_PROP : RightTabName := Acc('Propri^et^es');
  Else RightTabName := 'Explorateur';
  End;
End;

Procedure PanelTitle(Hps, X1, Y1, X2 : LongInt; T : String; Active : Boolean);
Var Bg, Fg : LongInt;
Begin
  If Active Then Begin Bg := SYSCLR_ACTIVETITLE; Fg := SYSCLR_ACTIVETITLETEXT; End
  Else Begin Bg := SYSCLR_INACTIVETITLE; Fg := SYSCLR_INACTIVETITLETEXT; End;
  FillR(Hps, X1, Y1, X2, Y1 + PHH, Bg);
  TextAt(Hps, X1 + 4, Y1 + 1, X2 - 4, T, Fg, Bg);
End;

{ onglets d'un panneau (en bas, comme les fenetres d'outils) }
Procedure PanelTabs(Hps, X1, Y, X2, N, Cur : LongInt; Bottom : Boolean);
Var K, X, Wd : LongInt; T : String;
Begin
  FillR(Hps, X1, Y, X2, Y + PTH, CLR_PALEGRAY);
  DrawLn(Hps, X1, Y, X2 - 1, Y, CLR_DARKGRAY);
  X := X1 + 2;
  For K := 0 To N - 1 Do
  Begin
    If Bottom Then
    Begin
      If K = BT_ERR Then T := 'Liste d''erreurs' Else T := 'Sortie';
    End
    Else T := RightTabName(K);
    Wd := Length(T) * CHW + 12;
    If K = Cur Then
    Begin
      FillR(Hps, X, Y, X + Wd, Y + PTH - 1, CLR_WHITE);
      DrawLn(Hps, X, Y + PTH - 2, X + Wd - 1, Y + PTH - 2, CLR_DARKGRAY);
      DrawLn(Hps, X + Wd - 1, Y, X + Wd - 1, Y + PTH - 2, CLR_DARKGRAY);
      DrawLn(Hps, X, Y, X, Y + PTH - 2, CLR_DARKGRAY);
      TextAt(Hps, X + 6, Y + 1, X + Wd, T, CLR_BLACK, CLR_WHITE);
    End
    Else TextAt(Hps, X + 6, Y + 1, X + Wd, T, CLR_DARKGRAY, CLR_PALEGRAY);
    X := X + Wd + 2;
  End;
End;

{ onglet d'un panneau sous X (-1) }
Function PanelTabHit(X, X1, N : LongInt; Bottom : Boolean) : LongInt;
Var K, P, Wd : LongInt; T : String;
Begin
  PanelTabHit := -1;
  P := X1 + 2;
  For K := 0 To N - 1 Do
  Begin
    If Bottom Then
    Begin
      If K = BT_ERR Then T := 'Liste d''erreurs' Else T := 'Sortie';
    End
    Else T := RightTabName(K);
    Wd := Length(T) * CHW + 12;
    If (X >= P) And (X < P + Wd) Then
    Begin
      PanelTabHit := K;
      Exit;
    End;
    P := P + Wd + 2;
  End;
End;

Function GitMarkColor(C : Char) : LongInt;
Begin
  Case C Of
    'M', 'R' : GitMarkColor := CLR_DARKBLUE;
    'A', '?' : GitMarkColor := CLR_DARKGREEN;
    'D', 'U' : GitMarkColor := CLR_RED;
  Else GitMarkColor := CLR_BLACK;
  End;
End;

Function GitMarkText(C : Char) : String;
Begin
  Case C Of
    '?' : GitMarkText := '+';
    'A' : GitMarkText := '+';
    'M' : GitMarkText := 'M';
    'D' : GitMarkText := 'D';
    'R' : GitMarkText := 'R';
    'U' : GitMarkText := '!';
  Else GitMarkText := '';
  End;
End;

Procedure PaintExplorer(Hps : LongInt);
Var X1, Y1, X2, Y2, K, R, I, X, Y, Fg, Bg, P : LongInt; T : String; Act : Boolean;
Begin
  RightArea(X1, Y1, X2, Y2);
  FillR(Hps, X1, Y1, X2, Y2, CLR_WHITE);
  Act := Focus = FP_RIGHT;
  If SolKind = SK_NONE Then
  Begin
    TextAt(Hps, X1 + 6, Y1 + 6, X2, Acc('Aucune solution ouverte.'), CLR_DARKGRAY, CLR_WHITE);
    TextAt(Hps, X1 + 6, Y1 + 26, X2, 'Fichier, Ouvrir (Ctrl+Maj+O)', CLR_DARKGRAY, CLR_WHITE);
    VScroll(Hps, X2, Y1, Y2, 1, 1, 0);
    Exit;
  End;
  R := RRows;
  P := StartupProject;
  For K := 0 To R - 1 Do
  Begin
    I := RowTop + K;
    If I >= NRows Then Break;
    Y := Y1 + K * RH;
    If Y + RH > Y2 Then Break;
    X := X1 + 4 + Rows^[I].Level * 14;
    { triangle developper / reduire }
    If Rows^[I].Kids Then
    Begin
      If Rows^[I].Open Then
      Begin
        DrawLn(Hps, X + 1, Y + 7, X + 7, Y + 7, CLR_DARKGRAY);
        DrawLn(Hps, X + 2, Y + 8, X + 6, Y + 8, CLR_DARKGRAY);
        DrawLn(Hps, X + 3, Y + 9, X + 5, Y + 9, CLR_DARKGRAY);
        DrawLn(Hps, X + 4, Y + 10, X + 4, Y + 10, CLR_DARKGRAY);
      End
      Else
      Begin
        DrawLn(Hps, X + 2, Y + 5, X + 2, Y + 12, CLR_DARKGRAY);
        DrawLn(Hps, X + 3, Y + 6, X + 3, Y + 11, CLR_DARKGRAY);
        DrawLn(Hps, X + 4, Y + 7, X + 4, Y + 10, CLR_DARKGRAY);
        DrawLn(Hps, X + 5, Y + 8, X + 5, Y + 9, CLR_DARKGRAY);
      End;
    End;
    X := X + 10;
    DrawIco(Hps, Rows^[I].Icon, X, Y + 1, True);
    X := X + 19;
    T := Rows^[I].Text;
    Fg := CLR_BLACK; Bg := CLR_WHITE;
    If I = RowSel Then
    Begin
      If Act Then Begin Fg := CLR_WHITE; Bg := CLR_DARKBLUE; End
      Else Bg := CLR_PALEGRAY;
      FillR(Hps, X - 2, Y + 1, MinI(X2, X + Length(T) * CHW + 2), Y + RH - 1, Bg);
    End;
    If (Rows^[I].Kind = RW_PROJ) And (Rows^[I].Ref = P) Then BoldAt(Hps, X, Y + 1, X2 - 12, T, Fg, Bg)
    Else TextAt(Hps, X, Y + 1, X2 - 12, T, Fg, Bg);
    { etat Git a droite }
    If Rows^[I].Git <> ' ' Then
      TextAt(Hps, X2 - 10, Y + 1, X2, GitMarkText(Rows^[I].Git), GitMarkColor(Rows^[I].Git), CLR_WHITE);
  End;
  VScroll(Hps, X2, Y1, Y2, NRows, R, RowTop);
End;

{ boutons de la fenetre Modifications Git : rangee R (0, 1), bouton K }
Const NGB = 6;
  GbCmd : Array[0..NGB - 1] Of LongInt = (CM_GCOMMITALL, CM_GSTATUS, CM_GPULL, CM_GPUSH, CM_GFETCH, CM_GBRANCHES);

Function GbText(K : LongInt) : String;
Begin
  Case K Of
    0 : GbText := 'Valider tout';
    1 : GbText := 'Actualiser';
    2 : GbText := 'Tirer';
    3 : GbText := 'Envoyer';
    4 : GbText := Acc('R^ecup.');
  Else GbText := 'Branches';
  End;
End;

Procedure GbRect(K : LongInt; Var X1, Y1, X2, Y2 : LongInt);
Var W : LongInt;
Begin
  Lay;
  W := (CW - LRX1 - 8) Div 3;
  X1 := LRX1 + 4 + (K Mod 3) * W;
  X2 := X1 + W - 2;
  Y1 := LWTop + PHH + PBH + 2 + (K Div 3) * PBH;
  Y2 := Y1 + PBH - 2;
End;

Procedure PaintGitPanel(Hps : LongInt);
Var X1, Y1, X2, Y2, K, R, I, Y, Kind, Idx, Fg, Bg, A, B : LongInt; T : String; Act : Boolean;
  Bx1, By1, Bx2, By2 : LongInt;
Begin
  Lay;
  Act := Focus = FP_RIGHT;
  { branche et boutons }
  FillR(Hps, LRX1, LWTop + PHH, CW, LWTop + PHH + 3 * PBH + 4, CLR_PALEGRAY);
  If Not GitIsRepo Then T := Acc('(pas de d^ep^ot Git)')
  Else
  Begin
    T := 'Branche : ' + GitBranch;
    If (GitAhead > 0) Or (GitBehind > 0) Then T := T + '  +' + IStr(GitAhead) + ' -' + IStr(GitBehind);
  End;
  DrawIco(Hps, IC_GIT, LRX1 + 4, LWTop + PHH + 2, False);
  TextAt(Hps, LRX1 + 24, LWTop + PHH + 2, CW - 4, T, CLR_BLACK, CLR_PALEGRAY);
  For K := 0 To NGB - 1 Do
  Begin
    GbRect(K, Bx1, By1, Bx2, By2);
    PaintButton(Hps, Bx1, By1, Bx2, By2);
    T := GbText(K);
    { bouton etroit : libelle court }
    If Length(T) * CHW > Bx2 - Bx1 - 4 Then
      If K = 0 Then T := 'Valider' Else If K = 1 Then T := 'Actual.' Else T := Copy(T, 1, (Bx2 - Bx1 - 4) Div CHW);
    TextCenter(Hps, Bx1, By1, Bx2, By2, T, CLR_BLACK, CLR_PALEGRAY);
  End;
  RightArea(X1, Y1, X2, Y2);
  FillR(Hps, X1, Y1, X2, Y2, CLR_WHITE);
  If Not GitIsRepo Then
  Begin
    TextAt(Hps, X1 + 6, Y1 + 6, X2, Acc('Ce dossier n''est pas un d^ep^ot Git.'), CLR_DARKGRAY, CLR_WHITE);
    TextAt(Hps, X1 + 6, Y1 + 26, X2, Acc('Git, Cr^eer un d^ep^ot Git...'), CLR_DARKGRAY, CLR_WHITE);
    VScroll(Hps, X2, Y1, Y2, 1, 1, 0);
    Exit;
  End;
  R := RRows;
  A := 0; B := 0;
  For K := 0 To NGc - 1 Do
  Begin
    If GcStaged(K) Then Inc(A);
    If GcChanged(K) Then Inc(B);
  End;
  For K := 0 To R - 1 Do
  Begin
    I := GTop + K;
    Kind := GitRow(I, Idx);
    If Kind < 0 Then Break;
    Y := Y1 + K * LH;
    Fg := CLR_BLACK; Bg := CLR_WHITE;
    If I = GSel Then
    Begin
      If Act Then Begin Fg := CLR_WHITE; Bg := CLR_DARKBLUE; End Else Bg := CLR_PALEGRAY;
      FillR(Hps, X1, Y, X2, Y + LH, Bg);
    End;
    Case Kind Of
      0, 1 :
        Begin
          If (I = GSel) And Act Then Fg := CLR_WHITE Else Fg := CLR_DARKBLUE;
          If Kind = 0 Then T := Acc('Modifications index^ees (') + IStr(A) + ')' Else T := 'Modifications (' + IStr(B) + ')';
          TextAt(Hps, X1 + 4, Y, X2, T, Fg, Bg);
        End;
    Else
      Begin
        If Kind = 2 Then T := Gc^[Idx].X Else T := Gc^[Idx].Y;
        If Gc^[Idx].X = '?' Then T := '?';
        If I <> GSel Then Fg := GitMarkColor(T[1]);
        TextAt(Hps, X1 + 12, Y, X2, T + ' ' + Disp(Gc^[Idx].Path), Fg, Bg);
      End;
    End;
  End;
  VScroll(Hps, X2, Y1, Y2, GitRowCount, R, GTop);
End;

Procedure PaintProps(Hps : LongInt);
Var X1, Y1, X2, Y2, K, Y, Xm : LongInt;
Begin
  RightArea(X1, Y1, X2, Y2);
  FillR(Hps, X1, Y1, X2, Y2, CLR_WHITE);
  BuildProps;
  If PropN = 0 Then
  Begin
    TextAt(Hps, X1 + 6, Y1 + 6, X2, Acc('Aucun ^el^ement choisi.'), CLR_DARKGRAY, CLR_WHITE);
  End;
  Xm := X1 + (X2 - X1) * 2 Div 5;
  For K := 0 To PropN - 1 Do
  Begin
    Y := Y1 + K * (2 * LH + 2);
    If Y + 2 * LH > Y2 Then Break;
    FillR(Hps, X1, Y, X2, Y + LH, CLR_PALEGRAY);
    TextAt(Hps, X1 + 4, Y, X2, PropName[K], CLR_BLACK, CLR_PALEGRAY);
    TextAt(Hps, X1 + 12, Y + LH, X2, PropVal[K], CLR_DARKBLUE, CLR_WHITE);
  End;
  VScroll(Hps, X2, Y1, Y2, 1, 1, 0);
  If Xm = 0 Then ;
End;

Procedure PaintRight(Hps : LongInt);
Begin
  Lay;
  If Not LRight Then Exit;
  { separateur }
  FillR(Hps, LRX1 - SPL, LWTop, LRX1, LWBot, CLR_PALEGRAY);
  DrawLn(Hps, LRX1 - 1, LWTop, LRX1 - 1, LWBot - 1, CLR_DARKGRAY);
  PanelTitle(Hps, LRX1, LWTop, CW, RightTitle, Focus = FP_RIGHT);
  Case RightTab Of
    RT_GIT : PaintGitPanel(Hps);
    RT_PROP : PaintProps(Hps);
  Else PaintExplorer(Hps);
  End;
  PanelTabs(Hps, LRX1, LWBot - PTH, CW, 3, RightTab, False);
End;

{ ==================================================================== }
{ Panneau du bas                                                        }
{ ==================================================================== }

{ colonnes de la Liste d'erreurs }
Procedure ErrCols(Var XC, XD, XP, XF, XL, XE : LongInt);
Var X1, Y1, X2, Y2 : LongInt;
Begin
  BottomArea(X1, Y1, X2, Y2);
  XE := X2;
  XL := X2 - 6 * CHW;
  XF := XL - 13 * CHW;
  XP := XF - 11 * CHW;
  XC := X1 + 20;
  XD := XC + 8 * CHW;
  If XP < XD + 10 * CHW Then
  Begin
    XP := XF;
    If XP < XD + 10 * CHW Then XF := XL;
    XP := XF;
  End;
End;

{ boutons de filtre de la Liste d'erreurs (genre K : 0 erreurs, 1
  avertissements, 2 messages) }
Procedure FiltRect(K : LongInt; Var X1, X2 : LongInt);
Begin
  X1 := 4 + K * 132;
  X2 := X1 + 128;
End;

Procedure PaintErrList(Hps : LongInt);
Var X1, Y1, X2, Y2, K, R, I, Y, XC, XD, XP, XF, XL, XE, Fg, Bg, Bx1, Bx2, Ic, N : LongInt; T : String; On : Boolean;
Begin
  Lay;
  { barre : filtres }
  FillR(Hps, 0, LBY1, LDocR, LBY1 + PBH, CLR_PALEGRAY);
  For K := 0 To 2 Do
  Begin
    FiltRect(K, Bx1, Bx2);
    Case K Of
      0 : Begin On := FiltErr; N := ErrCount(MK_ERR); Ic := IC_ERR; T := IStr(N) + ' Erreur'; End;
      1 : Begin On := FiltWarn; N := ErrCount(MK_WARN); Ic := IC_WARN; T := IStr(N) + ' Avertissement'; End;
    Else Begin On := FiltMsg; N := ErrCount(MK_INFO); Ic := IC_INFO; T := IStr(N) + ' Message'; End;
    End;
    If N > 1 Then T := T + 's';
    If Bx2 > LDocR Then Break;
    If On Then
    Begin
      FillR(Hps, Bx1, LBY1 + 1, Bx2, LBY1 + PBH - 1, CLR_WHITE);
      Bevel(Hps, Bx1, LBY1 + 1, Bx2, LBY1 + PBH - 1, False);
      Bg := CLR_WHITE;
    End
    Else
    Begin
      Bevel(Hps, Bx1, LBY1 + 1, Bx2, LBY1 + PBH - 1, True);
      Bg := CLR_PALEGRAY;
    End;
    DrawIco(Hps, Ic, Bx1 + 3, LBY1 + 2, On);
    TextAt(Hps, Bx1 + 22, LBY1 + 2, Bx2 - 2, T, CLR_BLACK, Bg);
  End;
  { en-tetes des colonnes }
  BottomArea(X1, Y1, X2, Y2);
  ErrCols(XC, XD, XP, XF, XL, XE);
  Y := Y1 - LH;
  FillR(Hps, 0, Y, X2 + SBW, Y1, CLR_PALEGRAY);
  DrawLn(Hps, 0, Y1 - 1, X2 + SBW - 1, Y1 - 1, CLR_DARKGRAY);
  TextAt(Hps, XC, Y, XD, 'Code', CLR_BLACK, CLR_PALEGRAY);
  TextAt(Hps, XD, Y, XP, 'Description', CLR_BLACK, CLR_PALEGRAY);
  If XP < XF Then TextAt(Hps, XP, Y, XF, 'Projet', CLR_BLACK, CLR_PALEGRAY);
  If XF < XL Then TextAt(Hps, XF, Y, XL, 'Fichier', CLR_BLACK, CLR_PALEGRAY);
  TextAt(Hps, XL, Y, XE, 'Ligne', CLR_BLACK, CLR_PALEGRAY);
  FillR(Hps, X1, Y1, X2, Y2, CLR_WHITE);
  R := BRows;
  For K := 0 To R - 1 Do
  Begin
    I := ErrAt(ErrTop + K);
    If I < 0 Then Break;
    Y := Y1 + K * LH;
    Fg := CLR_BLACK; Bg := CLR_WHITE;
    If ErrTop + K = ErrSel Then
    Begin
      If Focus = FP_BOTTOM Then Begin Fg := CLR_WHITE; Bg := CLR_DARKBLUE; End Else Bg := CLR_PALEGRAY;
      FillR(Hps, X1, Y, X2, Y + LH, Bg);
    End;
    Case Errs^[I].Kind Of
      MK_ERR : Ic := IC_ERR;
      MK_WARN : Ic := IC_WARN;
    Else Ic := IC_INFO;
    End;
    DrawIco(Hps, Ic, X1 + 2, Y, True);
    TextAt(Hps, XC, Y, XD - 4, Errs^[I].Code, Fg, Bg);
    TextAt(Hps, XD, Y, XP - 4, Errs^[I].Msg, Fg, Bg);
    If XP < XF Then TextAt(Hps, XP, Y, XF - 4, Errs^[I].Proj, Fg, Bg);
    If XF < XL Then TextAt(Hps, XF, Y, XL - 4, NameOf(Errs^[I].FileN), Fg, Bg);
    If Errs^[I].Line > 0 Then TextAt(Hps, XL, Y, XE, IStr(Errs^[I].Line), Fg, Bg);
  End;
  VScroll(Hps, X2, Y1, Y2, ErrVisCount, R, ErrTop);
End;

Function OutSrcName(S : LongInt) : String;
Begin
  Case S Of
    OS_GIT : OutSrcName := 'Git';
    OS_FIND : OutSrcName := Acc('R^esultats de la recherche');
  Else OutSrcName := Acc('G^en^erer');
  End;
End;

Procedure Combo(Hps, X1, Y1, X2, Y2 : LongInt; S : String);
Begin
  FillR(Hps, X1, Y1, X2, Y2, CLR_WHITE);
  Bevel(Hps, X1, Y1, X2, Y2, False);
  TextAt(Hps, X1 + 4, Y1 + (Y2 - Y1 - CHH) Div 2, X2 - 16, S, CLR_BLACK, CLR_WHITE);
  PaintButton(Hps, X2 - 15, Y1 + 1, X2 - 1, Y2 - 1);
  Arrow(Hps, X2 - 15, Y1 + 1, X2 - 1, Y2 - 1, 1);
End;

{ liste deroulante de la Sortie : libelle S, position Bx et largeur Bw }
Procedure OutCombo(Var S : String; Var Bx, Bw : LongInt);
Begin
  Lay;
  S := Acc('Afficher la sortie ^a partir de :');
  If 4 + Length(S) * CHW + 8 + 120 > LDocR Then S := 'Sortie de :';
  Bx := 4 + Length(S) * CHW + 8;
  Bw := MinI(200, LDocR - 6 - Bx);
End;

Procedure PaintOutput(Hps : LongInt);
Var X1, Y1, X2, Y2, K, R, I, Y, Fg, Bg, Bx, Bw : LongInt; S : String;
Begin
  Lay;
  FillR(Hps, 0, LBY1, LDocR, LBY1 + PBH, CLR_PALEGRAY);
  OutCombo(S, Bx, Bw);
  TextAt(Hps, 4, LBY1 + 2, LDocR, S, CLR_BLACK, CLR_PALEGRAY);
  If Bw >= 40 Then Combo(Hps, Bx, LBY1 + 1, Bx + Bw, LBY1 + PBH - 1, OutSrcName(OutSrc));
  BottomArea(X1, Y1, X2, Y2);
  FillR(Hps, X1, Y1, X2, Y2, CLR_WHITE);
  R := BRows;
  For K := 0 To R - 1 Do
  Begin
    I := OutTop[OutSrc] + K;
    If I >= NOut[OutSrc] Then Break;
    Y := Y1 + K * LH;
    S := Outs[OutSrc]^[I];
    Fg := CLR_BLACK; Bg := CLR_WHITE;
    If Pos(': erreur', S) > 0 Then Fg := CLR_RED
    Else If Pos(': avertissement', S) > 0 Then Fg := CLR_BROWN
    Else If Copy(S, 1, 10) = '==========' Then Fg := CLR_DARKBLUE;
    If I = OutSel Then
    Begin
      If Focus = FP_BOTTOM Then Begin Fg := CLR_WHITE; Bg := CLR_DARKBLUE; End Else Bg := CLR_PALEGRAY;
      FillR(Hps, X1, Y, X2, Y + LH, Bg);
    End;
    TextAt(Hps, X1 + 4, Y, X2, S, Fg, Bg);
  End;
  VScroll(Hps, X2, Y1, Y2, NOut[OutSrc], R, OutTop[OutSrc]);
End;

Procedure PaintBottom(Hps : LongInt);
Begin
  Lay;
  If Not LBottom Then Exit;
  FillR(Hps, 0, LBY1 - SPL, LDocR, LBY1, CLR_PALEGRAY);
  DrawLn(Hps, 0, LBY1 - 1, LDocR - 1, LBY1 - 1, CLR_DARKGRAY);
  If BottomTab = BT_OUT Then PaintOutput(Hps) Else PaintErrList(Hps);
  PanelTabs(Hps, 0, LWBot - PTH, LDocR, 2, BottomTab, True);
End;

{ ==================================================================== }
{ Barre d'outils et barre d'etat                                        }
{ ==================================================================== }

Const
  TB_BTN = 0; TB_SEP = 1; TB_CFG = 2; TB_PLAT = 3; TB_START = 4;
  NTB = 18;
  TbKind : Array[0..NTB - 1] Of LongInt = (TB_BTN, TB_BTN, TB_BTN, TB_BTN, TB_SEP, TB_BTN, TB_BTN, TB_SEP,
    TB_CFG, TB_PLAT, TB_SEP, TB_START, TB_SEP, TB_BTN, TB_BTN, TB_SEP, TB_BTN, TB_BTN);
  TbCmd : Array[0..NTB - 1] Of LongInt = (CM_NEWPROJ, CM_OPENSLN, CM_SAVE, CM_SAVEALL, 0, CM_UNDO, CM_REDO, 0,
    CM_CFGMGR, CM_CFGMGR, 0, CM_RUNNODBG, 0, CM_BUILDSLN, CM_CANCEL, 0, CM_FIND, CM_VGIT);
  TbIco : Array[0..NTB - 1] Of LongInt = (IC_NEWPROJ, IC_OPEN, IC_SAVE, IC_SAVEALL, -1, IC_UNDO, IC_REDO, -1,
    -1, -1, -1, IC_RUN, -1, IC_BUILD, IC_STOP, -1, IC_FIND, IC_GIT);

Function StartName : String;
Var P : LongInt;
Begin
  P := StartupProject;
  If P >= 0 Then StartName := Copy(Prj^[P].Name, 1, 14) Else StartName := Acc('D^emarrer');
End;

Function TbW(K : LongInt) : LongInt;
Begin
  Case TbKind[K] Of
    TB_SEP : TbW := TbSepW;
    TB_CFG : TbW := 84;
    TB_PLAT : TbW := 92;
    TB_START : TbW := 30 + Length(StartName) * CHW;
  Else TbW := TbBtnW + 2;
  End;
End;

Function TbX(K : LongInt) : LongInt;
Var I, X : LongInt;
Begin
  X := 4;
  For I := 0 To K - 1 Do X := X + TbW(I);
  TbX := X;
End;

Function TbHit(X, Y : LongInt) : LongInt;
Var K, Bx : LongInt;
Begin
  TbHit := -1;
  If Not ShowTool Or StartMode Or (Y < 3) Or (Y >= 3 + TbBtnH + 2) Then Exit;
  For K := 0 To NTB - 1 Do
    If TbKind[K] <> TB_SEP Then
    Begin
      Bx := TbX(K);
      If (X >= Bx) And (X < Bx + TbW(K) - 2) Then
      Begin
        TbHit := K;
        Exit;
      End;
    End;
End;

Function TbHint(K : LongInt) : String;
Begin
  Case TbKind[K] Of
    TB_CFG : TbHint := 'Configurations de solution';
    TB_PLAT : TbHint := 'Plateformes de solution';
    TB_START : TbHint := Acc('D^emarrer sans d^ebogage (Ctrl+F5)');
  Else
    Case TbCmd[K] Of
      CM_NEWPROJ : TbHint := 'Nouveau projet (Ctrl+Maj+N)';
      CM_OPENSLN : TbHint := 'Ouvrir un projet ou une solution (Ctrl+Maj+O)';
      CM_SAVE : TbHint := 'Enregistrer (Ctrl+S)';
      CM_SAVEALL : TbHint := 'Enregistrer tout (Ctrl+Maj+S)';
      CM_UNDO : TbHint := 'Annuler (Ctrl+Z)';
      CM_REDO : TbHint := Acc('R^etablir (Ctrl+Y)');
      CM_BUILDSLN : TbHint := Acc('G^en^erer la solution (Ctrl+Maj+B)');
      CM_CANCEL : TbHint := Acc('Annuler la g^en^eration (Ctrl+Pause)');
      CM_FIND : TbHint := 'Rechercher (Ctrl+F)';
      CM_VGIT : TbHint := Acc('Fen^xtre Modifications Git');
    Else TbHint := '';
    End;
  End;
End;


Procedure PaintToolbar(Hps : LongInt);
Var K, X, Wd : LongInt; Dis : Boolean;
Begin
  Lay;
  If Not ShowTool Or StartMode Then Exit;
  FillR(Hps, 0, 0, CW, TBH, CLR_PALEGRAY);
  DrawLn(Hps, 0, TBH - 1, CW - 1, TBH - 1, CLR_DARKGRAY);
  DrawLn(Hps, 0, 0, CW - 1, 0, CLR_WHITE);
  For K := 0 To NTB - 1 Do
  Begin
    X := TbX(K);
    Wd := TbW(K) - 2;
    Case TbKind[K] Of
      TB_SEP :
        Begin
          DrawLn(Hps, X + 3, 4, X + 3, TBH - 5, CLR_DARKGRAY);
          DrawLn(Hps, X + 4, 4, X + 4, TBH - 5, CLR_WHITE);
        End;
      TB_CFG : Combo(Hps, X, 4, X + Wd, 4 + TbBtnH, CurCfg);
      TB_PLAT : Combo(Hps, X, 4, X + Wd, 4 + TbBtnH, CurPlat);
      TB_START :
        Begin
          Bevel(Hps, X, 3, X + Wd, 3 + TbBtnH + 2, True);
          DrawIco(Hps, IC_RUN, X + 4, 6, False);
          TextAt(Hps, X + 24, 6, X + Wd - 2, StartName, CLR_BLACK, CLR_PALEGRAY);
        End;
    Else
      Begin
        Dis := ((TbCmd[K] = CM_CANCEL) And Not JobBusy And Not BuildActive);
        Bevel(Hps, X, 3, X + Wd, 3 + TbBtnH + 2, True);
        If Dis Then FillR(Hps, X + 9, 10, X + 15, 3 + TbBtnH - 5, CLR_DARKGRAY)
        Else DrawIco(Hps, TbIco[K], X + 4, 7, False);
      End;
    End;
  End;
End;

{ ==================================================================== }
{ Telecharger un projet : liste des projets (demande 319)               }
{ ==================================================================== }
{ La boite "Telecharger un projet" (menu Fichier, ou le cinquieme
  bouton de la colonne Commencer de la fenetre de demarrage) presente une
  liste de depots Git a telecharger, chacun avec son nom, l'adresse du
  depot, une branche facultative, le dossier de destination et une taille
  estimee (Ko, 0 si inconnue). Deux projets predefinis, des depots publics
  de l'auteur, y sont au premier lancement :
    boso               https://github.com/gladir/boso (master)
                       -> \SOURCE\boso
    CRM-DarkSlateBlue  https://github.com/gladir/CRM-DarkSlateBlue (main)
                       -> \SOURCE\CRM-DarkSlateBlue
  La liste est enregistree dans DEVENV.INI (DlInit=1 puis une ligne
  DlN=nom|adresse|branche|dossier|taille par projet) : un projet supprime
  ne revient pas au lancement suivant ; le bouton "Predefinis" remet ceux
  qui manquent. Un dossier sans unite (\SOURCE\boso) va sur l'unite
  systeme : C: sur un disque dur ; sur le CD en direct, C: est le CD (son
  disque virtuel superpose ne garde que 128 fichiers) et le dossier va sur
  D: (premiere partition d'un disque dur, sinon le petit disque virtuel
  HPFS de /RAMDISK:4096). HPFS et FAT32 (noms longs VFAT) acceptent les
  noms longs comme CRM-DarkSlateBlue. }

Const
  MAXDL = 32;
  DLSEP = '|';

Type
  TDlProj = Record
    Name : String[40];
    Url : String[160];
    Branch : String[40];
    Dest : String[120];
    SizeKb : LongInt;                  { taille estimee une fois telecharge (Ko), 0 : inconnue }
  End;

Var
  DlList : Array[0..MAXDL - 1] Of TDlProj;
  NDl : LongInt;
  DlInit : Boolean;                    { DlInit=1 lu dans DEVENV.INI }
  DlDrv : String[2];                   { unite des dossiers sans unite }

{ projets predefinis : K = 0 boso, 1 CRM-DarkSlateBlue }
Procedure DlPreset(K : LongInt; Var P : TDlProj);
Begin
  If K = 0 Then
  Begin
    P.Name := 'boso';
    P.Url := 'https://github.com/gladir/boso';
    P.Branch := 'master';
    P.Dest := '\SOURCE\boso';
    P.SizeKb := 5800;                  { depot 0,9 Mo, dossier de travail 4,8 Mo }
  End
  Else
  Begin
    P.Name := 'CRM-DarkSlateBlue';
    P.Url := 'https://github.com/gladir/CRM-DarkSlateBlue';
    P.Branch := 'main';
    P.Dest := '\SOURCE\CRM-DarkSlateBlue';
    P.SizeKb := 125000;                { depot 30 Mo, dossier de travail 92 Mo }
  End;
End;

Function DlFind(N : String) : LongInt;
Var K : LongInt;
Begin
  DlFind := -1;
  For K := 0 To NDl - 1 Do
    If UpStr(DlList[K].Name) = UpStr(N) Then
    Begin
      DlFind := K;
      Exit;
    End;
End;

{ remettre les projets predefinis absents ; rend leur nombre }
Function DlRestore : LongInt;
Var K, N : LongInt; P : TDlProj;
Begin
  N := 0;
  For K := 0 To 1 Do
  Begin
    DlPreset(K, P);
    If (DlFind(P.Name) < 0) And (NDl < MAXDL) Then
    Begin
      DlList[NDl] := P;
      Inc(NDl);
      Inc(N);
    End;
  End;
  DlRestore := N;
End;

Function DlLine(K : LongInt) : String;
Begin
  DlLine := DlList[K].Name + DLSEP + DlList[K].Url + DLSEP + DlList[K].Branch + DLSEP +
            DlList[K].Dest + DLSEP + IStr(DlList[K].SizeKb);
End;

{ ligne nom|adresse|branche|dossier|taille de DEVENV.INI }
Function DlParse(S : String; Var P : TDlProj) : Boolean;
Var F : Array[0..4] Of String; K, I : LongInt;
Begin
  DlParse := False;
  For K := 0 To 4 Do F[K] := '';
  K := 0;
  For I := 1 To Length(S) Do
    If S[I] = DLSEP Then
    Begin
      If K < 4 Then Inc(K);
    End
    Else F[K] := F[K] + S[I];
  P.Name := Copy(Trim(F[0]), 1, 40);
  P.Url := Copy(Trim(F[1]), 1, 160);
  P.Branch := Copy(Trim(F[2]), 1, 40);
  P.Dest := Copy(Trim(F[3]), 1, 120);
  P.SizeKb := IVal(Trim(F[4]));
  If P.SizeKb < 0 Then P.SizeKb := 0;
  DlParse := (P.Name <> '') And (P.Url <> '') And (P.Dest <> '');
End;

{ espace libre de l'unite U (lettre) en Ko ; -1 si inconnu }
Function DriveFreeKb(U : Char) : LongInt;
Var Buf : Array[0..23] Of Byte; Spc, Fre, Bps, Un : LongInt;
Begin
  DriveFreeKb := -1;
  U := UpCase(U);
  If (U < 'A') Or (U > 'Z') Then Exit;
  {$IFDEF OS2PC}
  FillChar(Buf, SizeOf(Buf), 0);
  If DosQueryFSInfo(Ord(U) - 64, 1, LongInt(@Buf), 18) <> 0 Then Exit;
  Move(Buf[4], Spc, 4); Move(Buf[12], Fre, 4);
  Bps := LongInt(Buf[16]) Or (LongInt(Buf[17]) Shl 8);
  Un := Spc * Bps;
  If (Un <= 0) Or (Fre < 0) Then Exit;
  If Un >= 1024 Then DriveFreeKb := Fre * (Un Div 1024)
  Else DriveFreeKb := Fre Div (1024 Div Un);
  {$ELSE}
  Spc := 0; Fre := 0; Bps := 0; Un := 0; Buf[0] := 0;
  {$ENDIF}
End;

{ demarrage du CD en direct : C: est le CD (KrnDiskCtl 12 = 2) }
Function LiveCd : Boolean;
Begin
  {$IFDEF OS2PC}
  LiveCd := KDisk(12, 0, 0) = 2;
  {$ELSE}
  LiveCd := False;
  {$ENDIF}
End;

Var
  DlActive : Boolean;                  { un telechargement est en cours }
  DlCurName : String[40];              { projet en cours de telechargement }
  DlCurDest : String;                  { son dossier (complet) }
  DlCurSize : LongInt;                 { sa taille estimee (Ko) }
  DlFree0 : LongInt;                   { espace libre au debut (Ko) }
  DlT0 : LongInt;                      { heure du debut (ms) }
  DlAsked : LongInt;                   { index du projet a selectionner dans la boite }

{ Ko ecrits depuis le debut du telechargement (espace libre consomme) }
Function DlWritten : LongInt;
Var F : LongInt;
Begin
  DlWritten := -1;
  If (DlFree0 < 0) Or (Length(DlCurDest) < 2) Then Exit;
  F := DriveFreeKb(DlCurDest[1]);
  If F < 0 Then Exit;
  If F > DlFree0 Then DlWritten := 0 Else DlWritten := DlFree0 - F;
End;

{ texte de la barre d'etat pendant un telechargement }
Function DlStatusText : String;
Var W, T : LongInt; S : String;
Begin
  W := DlWritten;
  T := (KTicks - DlT0) Div 1000;
  If T < 0 Then T := 0;
  { court : la barre d'etat n'a qu'une quarantaine de colonnes en 640 x 480 }
  S := Acc('T^el^echargement : ');
  If W >= 0 Then S := S + IStr(W) + ' Ko, ';
  S := S + IStr(T) + Acc(' s (^Echap : annuler)');
  DlStatusText := S;
End;

{ messages de Zero Git en ISO 8859-1 (e aigu = 233...) -> page 850 }
Function Lat1To850(S : String) : String;
Const
  L1 : String[14] = #224#226#231#232#233#234#235#238#239#244#249#251#201#200;
  P8 : String[14] = #133#131#135#138#130#136#137#140#139#147#151#150#144#212;
Var K, P : LongInt;
Begin
  For K := 1 To Length(S) Do
    If Ord(S[K]) >= 128 Then
    Begin
      P := Pos(S[K], L1);
      If P > 0 Then S[K] := P8[P] Else S[K] := '?';
    End;
  Lat1To850 := S;
End;

Function ProgText : String;
Var M, P : LongInt; S : String;
Begin
  ProgText := '';
  If Not JobBusy Then Exit;
  { telechargement : part de la taille estimee deja ecrite }
  If DlActive Then
  Begin
    P := DlWritten;
    If (P < 0) Or (DlCurSize <= 0) Then Exit;
    If P >= DlCurSize Then P := 99 Else P := (P * 100) Div DlCurSize;
    ProgText := IStr(P) + ' %';
    Exit;
  End;
  M := 0;
  If (JobCur >= 0) And (JobCur < NJob) Then
    Case Jobs[JobCur].Kind Of
      JK_CSC, JK_CSCLIB : M := PrgCsc;
      JK_CPPC : M := PrgCpp;
    End;
  If (M <> 0) And (RdL(M) = $5053435A) Then
  Begin
    P := RdL(M + 16);
    If (P < 0) Or (P > 100) Then P := 0;
    S := IStr(P) + ' %';
    ProgText := S;
  End;
End;

Procedure PaintStatus(Hps : LongInt);
Var Y, W, X, R, P : LongInt; S : String;
Begin
  Lay;
  If Not ShowStatus Or StartMode Then Exit;
  Y := LWBot;
  FillR(Hps, 0, Y, CW, CH, CLR_PALEGRAY);
  DrawLn(Hps, 0, Y, CW - 1, Y, CLR_WHITE);
  W := ActDoc;
  R := CW - 4;
  { branche Git }
  If GitIsRepo Then S := GitBranch Else S := '';
  X := R - 16 * CHW - 24;
  Bevel(Hps, X, Y + 3, R, CH - 2, False);
  If S <> '' Then
  Begin
    DrawIco(Hps, IC_GIT, X + 2, Y + 4, False);
    TextAt(Hps, X + 20, Y + 4, R - 2, S, CLR_BLACK, CLR_PALEGRAY);
  End;
  R := X - 3;
  If InsMode Then S := 'INS' Else S := 'RFP';
  X := R - 3 * CHW - 8;
  Bevel(Hps, X, Y + 3, R, CH - 2, False);
  TextAt(Hps, X + 4, Y + 4, R, S, CLR_BLACK, CLR_PALEGRAY);
  R := X - 3;
  If W >= 0 Then S := 'Ln ' + IStr(Wins[W].CY + 1) + ' Col ' + IStr(Wins[W].CX + 1) Else S := '';
  X := R - 15 * CHW - 8;
  Bevel(Hps, X, Y + 3, R, CH - 2, False);
  TextAt(Hps, X + 4, Y + 4, R, S, CLR_BLACK, CLR_PALEGRAY);
  R := X - 3;
  { langage du document (demande 322) }
  If W >= 0 Then
  Begin
    S := LangName(Wins[W].Lang);
    X := R - 10 * CHW - 8;
    Bevel(Hps, X, Y + 3, R, CH - 2, False);
    TextAt(Hps, X + 4, Y + 4, R, S, CLR_BLACK, CLR_PALEGRAY);
    R := X - 3;
  End;
  { progression de la generation }
  S := ProgText;
  If S <> '' Then
  Begin
    X := R - 104;
    Bevel(Hps, X, Y + 3, R, CH - 2, False);
    P := IVal(Copy(S, 1, Pos(' ', S) - 1));
    FillR(Hps, X + 2, Y + 5, X + 2 + ((R - X - 4) * P) Div 100, CH - 4, CLR_DARKBLUE);
    R := X - 3;
  End;
  If DlActive And JobBusy Then S := DlStatusText
  Else If StatusMsg <> '' Then S := StatusMsg
  Else If BuildActive Then S := Acc('G^en^eration en cours... (^Echap : annuler)')
  Else If JobBusy Then S := Acc('Git en cours...')
  Else S := Acc('Pr^et');
  Bevel(Hps, 4, Y + 3, R, CH - 2, False);
  TextAt(Hps, 8, Y + 4, R - 2, S, CLR_BLACK, CLR_PALEGRAY);
End;

Procedure UpdateTitle;
Var T : String;
Begin
  If TestMode Or (Frame = 0) Then Exit;
  T := PRODUCT;
  If SolKind <> SK_NONE Then T := SlnName + ' - ' + PRODUCT;
  If (ActDoc >= 0) And Not StartMode Then T := DocTitle(ActDoc) + ' - ' + T;
  If T <> ShownTitle Then
  Begin
    ShownTitle := T;
    Dummy := WinSetWindowText(Frame, Z(T));
  End;
End;

Procedure PaintAll(H : LongInt);
Var Hps, X1, Y1, X2, Y2 : LongInt; Rc : Array[0..3] Of LongInt; T, B : LongInt;
Begin
  Rc[0] := 0; Rc[1] := 0; Rc[2] := 0; Rc[3] := 0;
  Hps := WinBeginPaint(H, 0, LongInt(@Rc));
  Lay;
  If StartMode Then PaintStart(Hps)
  Else
  Begin
    T := CH - Rc[3]; B := CH - Rc[1];
    TextArea(X1, Y1, X2, Y2);
    If (Rc[2] > Rc[0]) And (ActDoc >= 0) And (Rc[0] >= X1) And (Rc[2] <= X2) And (T >= Y1) And (B <= Y2) Then
      PaintText(Hps)
    Else If (Rc[2] > Rc[0]) And (T >= LWBot) Then PaintStatus(Hps)
    Else If (Rc[2] > Rc[0]) And (B <= LWTop) Then PaintToolbar(Hps)
    Else If (Rc[2] > Rc[0]) And LRight And (Rc[0] >= LRX1) Then PaintRight(Hps)
    Else If (Rc[2] > Rc[0]) And LBottom And (T >= LBY1) And (B <= LWBot) And (Rc[2] <= LDocR) Then PaintBottom(Hps)
    Else
    Begin
      PaintToolbar(Hps);
      PaintDocArea(Hps);
      PaintRight(Hps);
      PaintBottom(Hps);
      If LRight And LBottom Then FillR(Hps, LDocR, LBY1 - SPL, LRX1, LWBot, CLR_PALEGRAY);
      PaintStatus(Hps);
    End;
  End;
  Dummy := WinEndPaint(Hps);
  UpdateTitle;
End;

{ ==================================================================== }
{ Editeur : curseur, defilement, edition (repris de CSDEV)              }
{ ==================================================================== }

Var
  FindText, ReplText : String;
  FindCase, FindWord : Boolean;

Procedure ShowCursor(W : LongInt);
Var R, C : LongInt;
Begin
  If TestMode Or (W < 0) Then Exit;
  R := ERows(W); C := ECols(W);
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
  MaxT := MaxI(0, Wins[W].NLines - 1);
  Wins[W].TopL := Wins[W].TopL + DL;
  If Wins[W].TopL > MaxT Then Wins[W].TopL := MaxT;
  If Wins[W].TopL < 0 Then Wins[W].TopL := 0;
  Wins[W].LeftC := Wins[W].LeftC + DC;
  If Wins[W].LeftC > MAXLEN Then Wins[W].LeftC := MAXLEN;
  If Wins[W].LeftC < 0 Then Wins[W].LeftC := 0;
End;

Function CanEdit(W : LongInt) : Boolean;
Begin
  CanEdit := (W >= 0) And (Wins[W].Kind = WK_EDIT) And Not Wins[W].ReadOnly;
  If (W >= 0) And Wins[W].ReadOnly Then
  Begin
    StatusMsg := Acc('Document en lecture seule');
    RedrawStatus;
  End;
End;

Function PadTo(S : String; X : LongInt) : String;
Begin
  While Length(S) < X Do S := S + ' ';
  PadTo := S;
End;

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

Function OpenBraceIndent(W, L : LongInt) : LongInt;
Var D, K, J, N : LongInt; S : String;
Begin
  OpenBraceIndent := -1;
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
        If S[J] = '}' Then Inc(D)
        Else If S[J] = '{' Then
        Begin
          Dec(D);
          If D = 0 Then
          Begin
            OpenBraceIndent := IndentOf(S);
            Exit;
          End;
        End;
      End;
    Dec(K);
    Inc(N);
  End;
End;

Function BraceLang(W : LongInt) : Boolean;
Begin
  BraceLang := (Wins[W].Lang = LG_CS) Or (Wins[W].Lang = LG_CPP) Or (Wins[W].Lang = LG_JSON) Or
               (Wins[W].Lang = LG_JS) Or (Wins[W].Lang = LG_CSS);
End;

Procedure TypeChar(W : LongInt; C : Char);
Var S : String; I : LongInt;
Begin
  If DeleteSel(W) Then ;
  If Wins[W].CX >= MAXLEN Then Exit;
  S := PadTo(GetLine(W, Wins[W].CY), Wins[W].CX);
  If (C = '}') And BraceLang(W) And (Trim(Copy(S, 1, Wins[W].CX)) = '') Then
  Begin
    I := OpenBraceIndent(W, Wins[W].CY);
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

{ Entree : retrait automatique }
Procedure EnterKey(W : LongInt);
Var S, Before, After : String; K : LongInt;
Begin
  If DeleteSel(W) Then ;
  S := GetLine(W, Wins[W].CY);
  Before := TrimR(Copy(S, 1, Wins[W].CX));
  After := Trim(Copy(S, Wins[W].CX + 1, 255));
  K := IndentOf(S);
  If K > Wins[W].CX Then K := Wins[W].CX;
  If BraceLang(W) And (Before <> '') And (Before[Length(Before)] = '{') Then
  Begin
    If (After <> '') And (After[1] = '}') Then
    Begin
      If Not DocIns(W, Wins[W].CY + 1, Spaces(K) + After) Then Exit;
      If Not DocIns(W, Wins[W].CY + 1, Spaces(K + TabSz)) Then Exit;
      SetLine(W, Wins[W].CY, Before);
      Inc(Wins[W].CY);
      Wins[W].CX := K + TabSz;
      ShowCursor(W);
      Exit;
    End;
    K := K + TabSz;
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
    If (Wins[W].CX <= Length(S)) And (Trim(Copy(S, 1, Wins[W].CX)) = '') And (Wins[W].CX >= TabSz) Then
    Begin
      N := ((Wins[W].CX - 1) Mod TabSz) + 1;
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
  N := TabSz - (Wins[W].CX Mod TabSz);
  While N > 0 Do
  Begin
    TypeChar(W, ' ');
    Dec(N);
  End;
End;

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

Procedure IndentBlock(W, D : LongInt);
Var L1, L2, K, N : LongInt; S : String;
Begin
  SelLines(W, L1, L2);
  For K := L1 To L2 Do
  Begin
    S := GetLine(W, K);
    If D > 0 Then
    Begin
      If (S <> '') And (Length(S) + TabSz <= MAXLEN) Then SetLine(W, K, Spaces(TabSz) + S);
    End
    Else
    Begin
      N := MinI(TabSz, IndentOf(S));
      If N > 0 Then SetLine(W, K, Copy(S, N + 1, 255));
    End;
  End;
  If HasSel(W) Or (L2 > L1) Then SelectLines(W, L1, L2)
  Else If D > 0 Then Wins[W].CX := Wins[W].CX + TabSz
  Else Wins[W].CX := MaxI(0, Wins[W].CX - TabSz);
  ClampCursor(W);
End;

{ marques de commentaire du langage du document }
Procedure CmtMarks(W : LongInt; Var A, B : String);
Begin
  B := '';
  Case Wins[W].Lang Of
    LG_XML, LG_MD, LG_HTML : Begin A := '<!--'; B := '-->'; End;
    LG_ASPX, LG_ASP : Begin A := '<%--'; B := '--%>'; End;
    LG_RAZOR : Begin A := '@*'; B := '*@'; End;
    LG_CSS : Begin A := '/*'; B := '*/'; End;
    LG_VBS : A := '''';
    LG_PHP : A := '//';
    LG_SLN : A := '#';
  Else A := '//';
  End;
End;

{ commenter ou decommenter les lignes selectionnees (Ctrl+K, Ctrl+C /
  Ctrl+K, Ctrl+U) }
Procedure CommentBlock(W : LongInt; On : Boolean);
Var L1, L2, K, M, P : LongInt; S, T, A, B : String;
Begin
  CmtMarks(W, A, B);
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
    S := GetLine(W, K);
    If On Then
    Begin
      If (Trim(S) <> '') And (Length(S) + Length(A) + Length(B) + 2 <= MAXLEN) Then
      Begin
        T := Copy(PadTo(S, M), 1, M) + A + ' ' + Copy(S, M + 1, 255);
        If B <> '' Then T := T + ' ' + B;
        SetLine(W, K, T);
      End;
    End
    Else
    Begin
      P := IndentOf(S);
      T := Copy(S, P + 1, 255);
      If Copy(T, 1, Length(A)) = A Then
      Begin
        Delete(T, 1, Length(A));
        If (T <> '') And (T[1] = ' ') Then Delete(T, 1, 1);
        If B <> '' Then
        Begin
          T := TrimR(T);
          If Copy(T, Length(T) - Length(B) + 1, Length(B)) = B Then T := TrimR(Copy(T, 1, Length(T) - Length(B)));
        End;
        SetLine(W, K, Spaces(P) + T);
      End;
    End;
  End;
  If HasSel(W) Or (L2 > L1) Then SelectLines(W, L1, L2);
  ClampCursor(W);
End;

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

Procedure GoMatch(W : LongInt);
Begin
  FindMatch(W);
  If MatchW <> W Then
  Begin
    StatusMsg := Acc('Pas d''accolade, de parenth^gse ou de crochet au curseur');
    Exit;
  End;
  CurTo(W, MatchC2, MatchL2, False);
End;

{ --- presse-papiers (CF_TEXT, lignes separees par CR LF) --- }
Var ClipN : LongInt;

Procedure ClipPut(C : LongInt);
Begin
  If ClipN < SizeOf(ClipBuf) - 1 Then
  Begin
    ClipBuf[ClipN] := C;
    Inc(ClipN);
  End;
End;

Procedure ClipStr(S : String);
Var J : LongInt;
Begin
  For J := 1 To Length(S) Do ClipPut(Ord(S[J]));
End;

Function SelText(W : LongInt) : Boolean;
Var L1, C1, L2, C2, K : LongInt; S : String;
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
    ClipStr(S);
    If K < L2 Then
    Begin
      ClipPut(13); ClipPut(10);
    End;
  End;
  ClipBuf[ClipN] := 0;
  SelText := True;
End;

Procedure ClipSend;
Begin
  ClipBuf[ClipN] := 0;
  If TestMode Then Exit;
  If WinOpenClipbrd(Hab) <> 0 Then
  Begin
    Dummy := WinEmptyClipbrd(Hab);
    Dummy := WinSetClipbrdData(Hab, LongInt(@ClipBuf), 1, $400);
    Dummy := WinCloseClipbrd(Hab);
  End;
End;

Procedure CopySel(W : LongInt);
Begin
  If Not SelText(W) Then
  Begin
    { sans selection : la ligne entiere (comme Visual Studio) }
    ClipN := 0;
    ClipStr(GetLine(W, Wins[W].CY));
    ClipPut(13); ClipPut(10);
  End;
  ClipSend;
End;

Procedure CutSel(W : LongInt);
Begin
  If HasSel(W) Then
  Begin
    CopySel(W);
    If DeleteSel(W) Then ;
  End
  Else
  Begin
    CopySel(W);
    DeleteLine(W);
  End;
End;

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
      Until (Length(Cur) Mod TabSz = 0) Or (Length(Cur) >= MAXLEN);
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

{ --- recherche et remplacement --- }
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

{ derniere occurrence de F dans S avant l'indice K (exclu) }
Function FindBack(F, S : String; K : LongInt) : LongInt;
Var P, Q : LongInt;
Begin
  FindBack := 0;
  Q := 1;
  Repeat
    P := FindIn(F, S, Q);
    If (P = 0) Or (P >= K) Then Exit;
    FindBack := P;
    Q := P + 1;
  Until False;
End;

Function FindAgain(W : LongInt; Back : Boolean) : Boolean;
Var K, Y, X, P, L1, C1, L2, C2 : LongInt; S : String;
Begin
  FindAgain := False;
  If (W < 0) Or (FindText = '') Then Exit;
  Y := Wins[W].CY;
  X := Wins[W].CX;
  If Back And HasSel(W) Then
  Begin
    SelRange(W, L1, C1, L2, C2);
    Y := L1; X := C1;
  End;
  For K := 0 To Wins[W].NLines Do
  Begin
    S := GetLine(W, Y);
    If Back Then
    Begin
      If K = 0 Then P := FindBack(FindText, S, X + 1) Else P := FindBack(FindText, S, 256);
    End
    Else If K = 0 Then P := FindIn(FindText, S, X + 1) Else P := FindIn(FindText, S, 1);
    If P > 0 Then
    Begin
      Wins[W].SelOn := True;
      Wins[W].SAY := Y; Wins[W].SAX := P - 1;
      Wins[W].CY := Y; Wins[W].CX := P - 1 + Length(FindText);
      ShowCursor(W);
      If Not TestMode And (Wins[W].CY - Wins[W].TopL > ERows(W) - 3) Then
        Wins[W].TopL := MaxI(0, Wins[W].CY - ERows(W) Div 3);
      StatusMsg := '';
      Redraw;
      FindAgain := True;
      Exit;
    End;
    If Back Then
    Begin
      Dec(Y);
      If Y < 0 Then Y := Wins[W].NLines - 1;
    End
    Else
    Begin
      Inc(Y);
      If Y >= Wins[W].NLines Then Y := 0;
    End;
    X := 0;
  End;
  StatusMsg := Acc('Cha^ine introuvable : ') + FindText;
  Redraw;
End;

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
  If FindAgain(W, False) Then ;
End;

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
  If Not TestMode Then
    Wins[W].TopL := MaxI(0, MinI(N - 1 - ERows(W) Div 3, Wins[W].NLines - ERows(W)));
  ShowCursor(W);
  Wins[W].UTypeLine := -1;
  Redraw;
End;

{ ==================================================================== }
{ Reglages (DEVENV.INI)                                                 }
{ ==================================================================== }

Function DirWritable(D : String) : Boolean;
Var F : File;
Begin
  DirWritable := False;
  If D = '' Then Exit;
  D := AddSl(D);
  Assign(F, HostPath(D + 'DEVENV.$$$'));
  {$I-} Rewrite(F, 1); {$I+}
  If IOResult <> 0 Then Exit;
  Close(F);
  If IOResult <> 0 Then ;
  {$I-} Erase(F); {$I+}
  If IOResult <> 0 Then ;
  DirWritable := True;
End;

Function BoolStr(B : Boolean) : String;
Begin
  If B Then BoolStr := '1' Else BoolStr := '0';
End;

Var LastDir : String;                  { dernier repertoire des boites Ouvrir }

Procedure IniSave;
Var F : Text; K : LongInt; Pos0 : Array[0..8] Of LongInt;
Begin
  If TestMode Or (IniPath = '') Then Exit;
  If Frame <> 0 Then
  Begin
    FillChar(Pos0, SizeOf(Pos0), 0);
    If WinQueryWindowPos(Frame, LongInt(@Pos0)) <> 0 Then
      If (Pos0[2] >= 400) And (Pos0[1] >= 300) Then
      Begin
        WinPosW := Pos0[2]; WinPosH := Pos0[1]; WinPosY := Pos0[3]; WinPosX := Pos0[4];
      End;
  End;
  Assign(F, HostPath(IniPath));
  {$I-} Rewrite(F); {$I+}
  If IOResult <> 0 Then Exit;
  WriteLn(F, '; ' + PRODUCT + ' - reglages');
  For K := 1 To MAXREC Do
    If Recent[K] <> '' Then WriteLn(F, 'Recent', K, '=', Recent[K]);
  WriteLn(F, 'Csc=', CscPath);
  WriteLn(F, 'Cppc=', CppcPath);
  WriteLn(F, 'Git=', GitPath);
  WriteLn(F, 'TabSize=', TabSz);
  WriteLn(F, 'GitUser=', GitUser);
  WriteLn(F, 'GitMail=', GitMail);
  WriteLn(F, 'RunArgs=', RunArgs);
  WriteLn(F, 'LastDir=', LastDir);
  WriteLn(F, 'DefTarget=', DefTarget);
  WriteLn(F, 'RightW=', RPW);
  WriteLn(F, 'BottomH=', BPH);
  WriteLn(F, 'ShowRight=', BoolStr(ShowRight));
  WriteLn(F, 'ShowBottom=', BoolStr(ShowBottom));
  WriteLn(F, 'ShowTool=', BoolStr(ShowTool));
  WriteLn(F, 'ShowStatus=', BoolStr(ShowStatus));
  WriteLn(F, 'ShowLines=', BoolStr(ShowLines));
  WriteLn(F, 'Win=', WinPosX, ',', WinPosY, ',', WinPosW, ',', WinPosH);
  { Telecharger un projet : la liste (DlInit=1 : les predefinis supprimes
    ne reviennent pas) }
  WriteLn(F, 'DlInit=1');
  For K := 0 To NDl - 1 Do WriteLn(F, 'Dl', K + 1, '=', DlLine(K));
  Close(F);
  If IOResult <> 0 Then ;
End;

Procedure IniLoad;
Var F : Text; S, K, V : String; P, N : LongInt;
Begin
  Assign(F, HostPath(IniPath));
  {$I-} Reset(F); {$I+}
  If IOResult <> 0 Then Exit;
  While Not Eof(F) Do
  Begin
    ReadLn(F, S);
    If IOResult <> 0 Then Break;
    P := Pos('=', S);
    If (P = 0) Or (Copy(S, 1, 1) = ';') Then Continue;
    K := UpStr(Trim(Copy(S, 1, P - 1)));
    V := Trim(Copy(S, P + 1, 255));
    If (Copy(K, 1, 6) = 'RECENT') And (Length(K) = 7) Then
    Begin
      N := IVal(Copy(K, 7, 1));
      If (N >= 1) And (N <= MAXREC) Then Recent[N] := V;
    End
    Else If K = 'CSC' Then Begin If V <> '' Then CscPath := V; End
    Else If K = 'CPPC' Then Begin If V <> '' Then CppcPath := V; End
    Else If K = 'GIT' Then Begin If V <> '' Then GitPath := V; End
    Else If K = 'TABSIZE' Then Begin TabSz := IVal(V); If (TabSz < 1) Or (TabSz > 16) Then TabSz := 4; End
    Else If K = 'GITUSER' Then GitUser := V
    Else If K = 'GITMAIL' Then GitMail := V
    Else If K = 'RUNARGS' Then RunArgs := V
    Else If K = 'LASTDIR' Then LastDir := V
    Else If K = 'DEFTARGET' Then Begin DefTarget := IVal(V); If (DefTarget < 0) Or (DefTarget > 2) Then DefTarget := TG_OS2; End
    Else If K = 'RIGHTW' Then RPW := IVal(V)
    Else If K = 'BOTTOMH' Then BPH := IVal(V)
    Else If K = 'SHOWRIGHT' Then ShowRight := V = '1'
    Else If K = 'SHOWBOTTOM' Then ShowBottom := V = '1'
    Else If K = 'SHOWTOOL' Then ShowTool := V = '1'
    Else If K = 'SHOWSTATUS' Then ShowStatus := V = '1'
    Else If K = 'SHOWLINES' Then ShowLines := V = '1'
    Else If K = 'DLINIT' Then DlInit := V = '1'
    Else If (Copy(K, 1, 2) = 'DL') And (IVal(Copy(K, 3, 3)) > 0) Then
    Begin
      If NDl < MAXDL Then
        If DlParse(V, DlList[NDl]) Then Inc(NDl);
    End
    Else If K = 'WIN' Then
    Begin
      V := V + ',';
      P := Pos(',', V); WinPosX := IVal(Copy(V, 1, P - 1)); Delete(V, 1, P);
      P := Pos(',', V); WinPosY := IVal(Copy(V, 1, P - 1)); Delete(V, 1, P);
      P := Pos(',', V); WinPosW := IVal(Copy(V, 1, P - 1)); Delete(V, 1, P);
      P := Pos(',', V); WinPosH := IVal(Copy(V, 1, P - 1));
    End;
  End;
  Close(F);
  If IOResult <> 0 Then ;
End;

Procedure BuildRecentMenu; Forward;

Procedure AddRecent(N : String);
Var K, J : LongInt;
Begin
  If N = '' Then Exit;
  J := MAXREC;
  For K := 1 To MAXREC Do
    If UpStr(Recent[K]) = UpStr(N) Then J := K;
  For K := J DownTo 2 Do Recent[K] := Recent[K - 1];
  Recent[1] := N;
  BuildRecentMenu;
  IniSave;
End;

{ ==================================================================== }
{ Documents : ouvrir, enregistrer, fermer                               }
{ ==================================================================== }

Procedure GitRefresh; Forward;
Procedure ReloadSolution; Forward;
Procedure SaveAsDlg(W : LongInt); Forward;

{ langage d'apres le contenu quand l'extension est ambigue : .INC qui
  commence par <?php (PHP) ; sur le CD
  (noms 8.3), ADMIN.ASPX devient ADMIN.ASP ; une page ASP.NET (directive
  <%@ Page/Control/Master, Language="C#", runat="server") est alors
  coloree en ASP.NET et non en ASP classique }
Procedure SniffLang(W : LongInt);
Var K : LongInt; T : String;
Begin
  { .INC : PHP s'il commence par <?php (sinon texte : include Pascal, C...) }
  If (ExtOf(Wins[W].FileName) = '.INC') And (Wins[W].NLines > 0) Then
  Begin
    T := GetLine(W, 0);
    If Copy(T, 1, 3) = #239#187#191 Then Delete(T, 1, 3);
    If StartsWithI(Trim(T), '<?php') Then
    Begin
      Wins[W].Lang := LG_PHP;
      Wins[W].StValid := 0;
    End;
    Exit;
  End;
  If Wins[W].Lang = LG_ASP Then
    For K := 0 To MinI(Wins[W].NLines, 40) - 1 Do
    Begin
      T := UpStr(GetLine(W, K));
      If (Pos('LANGUAGE="C#"', T) > 0) Or (Pos('RUNAT="SERVER"', T) > 0) Or (Pos('<%@ PAGE', T) > 0) Or
         (Pos('<%@ CONTROL', T) > 0) Or (Pos('<%@ MASTER', T) > 0) Then
      Begin
        Wins[W].Lang := LG_ASPX;
        Wins[W].StValid := 0;
        Exit;
      End;
    End;
End;

Function OpenDoc(N : String; Quiet : Boolean) : LongInt;
Var W, C, Sz : LongInt;
Begin
  OpenDoc := -1;
  N := Trim(N);
  If N = '' Then Exit;
  N := NormPath(N);
  If Not FileExists(N) Then
    If FileExists(RealFile(N)) Then N := RealFile(N);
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
  Sz := FileSizeOf(N);
  C := MaxI(512, Sz Div 20 + 256);
  W := NewFilledDoc(C);
  If W < 0 Then Exit;
  Wins[W].Lang := LangOf(N);
  If Not LoadFile(W, N) Then
  Begin
    CloseDocNow(W);
    ShowMsg(Acc('Lecture impossible : ') + N, PRODUCT, MB_OK Or MB_ERROR);
    Exit;
  End;
  Wins[W].FileName := N;
  SniffLang(W);
  Activate(W);
  StatusMsg := NameOf(N) + ' : ' + NStr(Wins[W].NLines) + ' lignes';
  If Wins[W].ReadOnly Then
    StatusMsg := NameOf(N) + Acc(' : ouvert en lecture seule (ligne de plus de 250 caract^gres ou caract^gre hors page 850)');
  OpenDoc := W;
End;

{ le fichier enregistre fait-il partie du modele (solution, projet) ? }
Function IsModelFile(N : String) : Boolean;
Var K : LongInt;
Begin
  IsModelFile := False;
  If SolKind = SK_NONE Then Exit;
  N := UpStr(N);
  If UpStr(SlnPath) = N Then IsModelFile := True;
  For K := 0 To NPrj - 1 Do
    If Prj^[K].Kind <> PK_FOLDER Then
      If (UpStr(Prj^[K].Full) = N) Or (UpStr(Prj^[K].Full + '.filters') = N) Then IsModelFile := True;
End;

Function SaveDoc(W : LongInt) : Boolean;
Begin
  SaveDoc := False;
  If (W < 0) Or (Wins[W].Kind <> WK_EDIT) Then Exit;
  If Wins[W].FileName = '' Then
  Begin
    SaveAsDlg(W);
    Exit;
  End;
  If Not SaveFile(W, Wins[W].FileName) Then Exit;
  SaveDoc := True;
  StatusMsg := Acc('^El^ement(s) enregistr^e(s)');
  If IsModelFile(Wins[W].FileName) Then ReloadSolution;
  GitRefresh;
  Redraw;
End;

Function SaveAll : Boolean;
Var K : LongInt; Model : Boolean;
Begin
  SaveAll := True;
  Model := False;
  { un document en lecture seule (ligne de plus de 250 caracteres, comme
    celles d'un Web.config, ou caractere hors page 850) n'est jamais
    reecrit : ses lignes ont ete coupees a la lecture (demande 326) }
  For K := 0 To MAXDOC - 1 Do
    If Wins[K].Used And (Wins[K].Kind = WK_EDIT) And Wins[K].Modified And Not Wins[K].ReadOnly Then
    Begin
      If Wins[K].FileName = '' Then Continue;
      If Not SaveFile(K, Wins[K].FileName) Then
      Begin
        SaveAll := False;
        Continue;
      End;
      If IsModelFile(Wins[K].FileName) Then Model := True;
    End;
  If Model Then ReloadSolution;
  GitRefresh;
  Redraw;
End;

{ fermer en demandant d'enregistrer ; Faux : annule }
Function CloseDoc(W : LongInt) : Boolean;
Var R : LongInt;
Begin
  CloseDoc := False;
  If (W < 0) Or Not Wins[W].Used Then Exit;
  If (Wins[W].Kind = WK_EDIT) And Wins[W].Modified And Not Wins[W].ReadOnly Then
  Begin
    Activate(W);
    R := AskYesNo(Acc('Enregistrer les modifications de ') + DocTitle(W) + ' ?', PRODUCT, MB_YESNOCANCEL Or MB_QUERY);
    If R = MBID_CANCEL Then Exit;
    If R = MBID_YES Then
      If Not SaveDoc(W) Then Exit;
  End;
  CloseDocNow(W);
  CloseDoc := True;
End;

Function CloseAllDocs : Boolean;
Var K : LongInt;
Begin
  CloseAllDocs := False;
  For K := 0 To MAXDOC - 1 Do
    If Wins[K].Used Then
      If Not CloseDoc(K) Then Exit;
  CloseAllDocs := True;
End;

{ un fichier modifie par l'EDI (modele) ou par git : relire le document }
Procedure RefreshDoc(N : String);
Var W, CY, CX, Top : LongInt;
Begin
  W := FindDoc(N);
  If W < 0 Then Exit;
  If Wins[W].Modified Then Exit;
  If Not FileExists(N) Then Exit;
  If FileTimeOf(N) = Wins[W].FTime Then Exit;
  CY := Wins[W].CY; CX := Wins[W].CX; Top := Wins[W].TopL;
  UndoOff := True;
  While Wins[W].NLines > 0 Do DocDel(W, Wins[W].NLines - 1);
  UndoOff := False;
  Wins[W].ULen := 0; Wins[W].RLen := 0;
  If LoadFile(W, N) Then ;
  Wins[W].CY := CY; Wins[W].CX := CX; Wins[W].TopL := Top;
  ClampCursor(W);
End;

Procedure RefreshAllDocs;
Var K : LongInt;
Begin
  For K := 0 To MAXDOC - 1 Do
    If Wins[K].Used And (Wins[K].FileName <> '') Then RefreshDoc(Wins[K].FileName);
End;

{ ==================================================================== }
{ Solution : ouvrir, relire, fermer                                     }
{ ==================================================================== }

Procedure StartupLoad; Forward;

{ configuration et plateforme par defaut de la solution }
Procedure DefaultCfg;
Var K : LongInt;
Begin
  CurCfg := 'Debug';
  CurPlat := 'Any CPU';
  For K := NSlnCfg - 1 DownTo 0 Do
    If UpStr(CfgPart(SlnCfg[K], False)) = 'DEBUG' Then
    Begin
      CurCfg := CfgPart(SlnCfg[K], False);
      CurPlat := CfgPart(SlnCfg[K], True);
    End;
  If (NSlnCfg > 0) And (UpStr(CfgPart(SlnCfg[0], False)) <> 'DEBUG') And (UpStr(CurCfg) = 'DEBUG') Then
  Begin
    { pas de Debug : la premiere }
    CurCfg := CfgPart(SlnCfg[0], False);
    CurPlat := CfgPart(SlnCfg[0], True);
    For K := 0 To NSlnCfg - 1 Do
      If UpStr(CfgPart(SlnCfg[K], False)) = 'DEBUG' Then
      Begin
        CurCfg := CfgPart(SlnCfg[K], False);
        CurPlat := CfgPart(SlnCfg[K], True);
        Break;
      End;
  End;
  If CurPlat = '' Then CurPlat := 'Any CPU';
End;

Procedure GitDetect;
Begin
  GitRoot := '';
  If SolKind <> SK_NONE Then GitRoot := FindGitRoot(SlnDir);
  GitIsRepo := GitRoot <> '';
  NGc := 0;
  GitAhead := 0; GitBehind := 0;
  If GitIsRepo Then GitBranch := ReadHeadBranch(GitRoot) Else GitBranch := '';
End;

{ apres un chargement : arbre, Git, titre }
Procedure SolutionLoaded(First : Boolean);
Var K : LongInt;
Begin
  If First Then
  Begin
    NExp := 0;
    SetExp('S', True);
    For K := 0 To NPrj - 1 Do
      If Prj^[K].Kind = PK_FOLDER Then SetExp('F' + Prj^[K].Guid, True)
      Else SetExp('P' + Prj^[K].Guid, True);
    DefaultCfg;
    StartProj := -1;
    RowTop := 0; RowSel := 0; SelKey := 'S';
    StartupLoad;
  End;
  GitDetect;
  BuildRows;
  StartMode := False;
  If First Then
  Begin
    RightTab := RT_EXPL;
    ShowRight := True;
    FullScreen := False;
  End;
  GitRefresh;
  Redraw;
End;

Function OpenSolution(N : String) : Boolean;
Var Ok : Boolean;
Begin
  OpenSolution := False;
  N := NormPath(N);
  If Not FileExists(N) Then
    If FileExists(RealFile(N)) Then N := RealFile(N);
  If Not CloseAllDocs Then Exit;
  ErrClear;
  Ok := LoadSolution(N);
  If Not Ok Then
  Begin
    ShowMsg(Acc('Impossible d''ouvrir la solution ') + N + ' : ' + ModelErr, PRODUCT, MB_OK Or MB_ERROR);
    ClearModel;
    SolutionLoaded(True);
    Exit;
  End;
  AddRecent(N);
  LastDir := SlnDir;
  SolutionLoaded(True);
  StatusMsg := 'Solution ' + SlnName + Acc(' charg^ee : ') + IStr(NPrj) + Acc(' ^el^ement(s)');
  OpenSolution := True;
End;

Function OpenLoneProject(N : String) : Boolean;
Begin
  OpenLoneProject := False;
  If Not CloseAllDocs Then Exit;
  ErrClear;
  If Not LoadLoneProject(N) Then
  Begin
    ShowMsg(Acc('Impossible d''ouvrir le projet ') + N + ' : ' + ModelErr, PRODUCT, MB_OK Or MB_ERROR);
    ClearModel;
    SolutionLoaded(True);
    Exit;
  End;
  AddRecent(N);
  LastDir := SlnDir;
  SolutionLoaded(True);
  OpenLoneProject := True;
End;

Function OpenFolder(D : String) : Boolean;
Begin
  OpenFolder := False;
  If Not CloseAllDocs Then Exit;
  ClearModel;
  ErrClear;
  D := AddSl(NormPath(D));
  SolKind := SK_FOLDER;
  SlnDir := D;
  SlnPath := D;
  SlnName := NameOf(NoTrail(D));
  If SlnName = '' Then SlnName := D;
  AddRecent(D);
  LastDir := D;
  SolutionLoaded(True);
  OpenFolder := True;
End;

{ relire apres une modification (l'arbre garde ses noeuds developpes) }
Procedure ReloadSolution;
Var Kind : LongInt; P, D, StartName0 : String;
Begin
  Kind := SolKind;
  P := SlnPath;
  D := SlnDir;
  If (StartProj >= 0) And (StartProj < NPrj) Then StartName0 := Prj^[StartProj].Guid Else StartName0 := '';
  Case Kind Of
    SK_SLN, SK_SLNX : If Not LoadSolution(P) Then ShowMsg(Acc('Relecture de la solution : ') + ModelErr, PRODUCT, MB_OK Or MB_ERROR);
    SK_TEMP : If Not LoadLoneProject(Prj^[0].Full) Then ;
    SK_FOLDER : ;
  Else Exit;
  End;
  If StartName0 <> '' Then StartProj := ProjByGuid(StartName0) Else StartProj := -1;
  SolutionLoaded(False);
  RefreshAllDocs;
End;

Function CloseSolution : Boolean;
Begin
  CloseSolution := False;
  If Not CloseAllDocs Then Exit;
  ClearModel;
  ErrClear;
  NExp := 0;
  GitDetect;
  BuildRows;
  CloseSolution := True;
  Redraw;
End;

{ ouvrir selon le genre : solution, projet, dossier ou fichier }
Procedure OpenAny(N : String);
Var E : String;
Begin
  N := Trim(N);
  If N = '' Then Exit;
  If (N[1] = '"') And (N[Length(N)] = '"') Then N := Copy(N, 2, Length(N) - 2);
  N := FExpand(N);
  If (N[Length(N)] = '\') Or DirExists(N) Then
  Begin
    If OpenFolder(N) Then ;
    Exit;
  End;
  E := ExtOf(N);
  If (E = '.SLN') Or (E = '.SLNX') Then
  Begin
    If OpenSolution(N) Then ;
  End
  Else If (E = '.CSPROJ') Or (E = '.CSP') Or (E = '.VCXPROJ') Or (E = '.VCX') Then
  Begin
    If OpenLoneProject(N) Then ;
  End
  Else If OpenDoc(N, False) >= 0 Then ;
End;

{ ==================================================================== }
{ Projet de demarrage (garde dans DEVENV.INI par solution)              }
{ ==================================================================== }

Function HashStr(S : String) : LongInt;
Var K, H : LongInt;
Begin
  H := 5381;
  For K := 1 To Length(S) Do H := ((H Shl 5) + H + Ord(UpCase(S[K]))) And $7FFFFFFF;
  HashStr := H;
End;

Procedure StartupLoad;
Var F : Text; S, Key : String; P : LongInt;
Begin
  Key := 'START' + IStr(HashStr(SlnPath)) + '=';
  Assign(F, HostPath(IniPath));
  {$I-} Reset(F); {$I+}
  If IOResult <> 0 Then Exit;
  While Not Eof(F) Do
  Begin
    ReadLn(F, S);
    If IOResult <> 0 Then Break;
    If StartsWithI(S, Key) Then
    Begin
      P := ProjByGuid(Copy(S, Length(Key) + 1, 60));
      If P >= 0 Then StartProj := P;
    End;
  End;
  Close(F);
  If IOResult <> 0 Then ;
End;

Procedure StartupSave;
Var F, G : Text; S, Key, Tmp : String; Ok : Boolean;
Begin
  If (StartProj < 0) Or (IniPath = '') Or TestMode Then Exit;
  IniSave;
  Key := 'START' + IStr(HashStr(SlnPath)) + '=';
  Tmp := DirOf(IniPath) + 'DEVENV.TMP';
  Assign(F, HostPath(IniPath));
  Assign(G, HostPath(Tmp));
  {$I-} Reset(F); {$I+}
  Ok := IOResult = 0;
  {$I-} Rewrite(G); {$I+}
  If IOResult <> 0 Then
  Begin
    If Ok Then Close(F);
    Exit;
  End;
  If Ok Then
  Begin
    While Not Eof(F) Do
    Begin
      ReadLn(F, S);
      If IOResult <> 0 Then Break;
      If Not StartsWithI(S, Key) Then WriteLn(G, S);
    End;
    Close(F);
  End;
  WriteLn(G, Key + Prj^[StartProj].Guid);
  Close(G);
  If IOResult <> 0 Then ;
  {$I-} Erase(F); {$I+}
  If IOResult <> 0 Then ;
  {$I-} Rename(G, HostPath(IniPath)); {$I+}
  If IOResult <> 0 Then ;
End;

{ ==================================================================== }
{ Travaux : CSC, CPPC et GIT lances l'un apres l'autre, en asynchrone   }
{ ==================================================================== }
{ Les processus sont lances par DosExecPgm (EXEC_ASYNCRESULT), leur
  sortie standard redirigee dans DEVOUT.TXT ; la minuterie 7 (100 ms)
  demande DosWaitChild sans attendre : le bureau ne gele jamais. A la fin
  d'un travail, sa sortie est lue (Sortie, Liste d'erreurs) puis le
  suivant demarre. }

Var
  JobFailed : Array[0..MAXPRJ - 1] Of Boolean;   { projet dont la generation a echoue }
  JobSig : String;                     { signature du travail en cours }
  JobErrToo : Boolean;                 { la sortie d'erreur va aussi dans DEVOUT.TXT (telechargement) }
  JobExe : String;
  JobStub : String;

Procedure SetWait(On : Boolean);
Begin
  If TestMode Or (Client = 0) Then Exit;
  If On Then Dummy := WinSetPointer(HWND_DESKTOP, WinQuerySysPointer(HWND_DESKTOP, SPTR_WAIT, 0))
  Else Dummy := WinSetPointer(HWND_DESKTOP, WinQuerySysPointer(HWND_DESKTOP, SPTR_ARROW, 0));
End;

Procedure GoDir(D : String);
Begin
  {$IFDEF OS2PC}
  If (Length(D) >= 2) And (D[2] = ':') Then Dummy := DosSetDefaultDisk(Ord(UpCase(D[1])) - 64);
  If (Length(D) > 3) And (D[Length(D)] = '\') Then D := Copy(D, 1, Length(D) - 1);
  If D <> '' Then Dummy := DosSetCurrentDir(Z(D));
  {$ENDIF}
End;

Procedure JobAdd(Kind, Proj, After : LongInt; Dir, Text : String);
Begin
  If NJob >= MAXJOB Then Exit;
  Jobs[NJob].Kind := Kind;
  Jobs[NJob].Proj := Proj;
  Jobs[NJob].After := After;
  Jobs[NJob].Dir := Dir;
  Jobs[NJob].Text := Text;
  Jobs[NJob].Num := 0;
  Inc(NJob);
End;

{ empreinte des arguments (FNV) }
Function ArgHash : LongInt;
Var K, H : LongInt;
Begin
  H := LongInt($811C9DC5);
  For K := ArgStart0 To ArgLen - 1 Do
    H := (H Xor ArgBuf[K]) * 16777619;
  ArgHash := H;
End;

{ date la plus recente des fichiers du projet P (sources et projets) }
Function NewestOf(P : LongInt) : LongInt;
Var L : Array[0..MAXPRJ - 1] Of LongInt; N, K, J, Q, T, M : LongInt;
Begin
  M := 0;
  If IsCsKind(Prj^[P].Kind) Then N := CsClosure(P, L)
  Else
  Begin
    L[0] := P;
    N := 1;
  End;
  For K := 0 To N - 1 Do
  Begin
    Q := L[K];
    T := FileTimeOf(Prj^[Q].Full);
    If T > M Then M := T;
    For J := 0 To NItm - 1 Do
      If (Itm^[J].Proj = Q) And ((Itm^[J].Kind = IK_COMPILE) Or (Itm^[J].Kind = IK_INCLUDE)) Then
      Begin
        T := FileTimeOf(ItemFull(J));
        If T > M Then M := T;
      End;
  End;
  NewestOf := M;
End;

Function SigFile(P : LongInt) : String;
Begin
  { un fichier par projet : plusieurs projets peuvent partager un repertoire }
  SigFile := ObjDirOf(P) + Copy(UpStr(BaseOf(Prj^[P].Full)), 1, 8) + '.SIG';
End;

Function ReadSig(P : LongInt) : String;
Var F : Text; S : String;
Begin
  ReadSig := '';
  Assign(F, HostPath(SigFile(P)));
  {$I-} Reset(F); {$I+}
  If IOResult <> 0 Then Exit;
  S := '';
  {$I-} ReadLn(F, S); {$I+}
  Close(F);
  If IOResult <> 0 Then ;
  ReadSig := S;
End;

Procedure WriteSig(P : LongInt; S : String);
Begin
  If MakeDirs(ObjDirOf(P)) Then
    If WriteTextFile(SigFile(P), S, True) Then ;
End;

{ Main de verification d'une bibliotheque C# }
Function WriteStub(P : LongInt) : String;
Var N : String;
Begin
  N := ObjDirOf(P) + 'VERIFLIB.CS';
  WriteStub := '';
  If Not MakeDirs(ObjDirOf(P)) Then Exit;
  If WriteTextFile(N, '// Fichier genere par ' + PRODUCT + ' : point d''entree de verification d''une bibliotheque' + #10 +
     'internal static class VitrineVerification' + #10 + '{' + #10 + '    static void Main() { }' + #10 + '}', True) Then
    WriteStub := N;
End;

Function TimeStr : String;
Var H, M, S, C : Word;
Begin
  GetTime(H, M, S, C);
  TimeStr := Pad2(H) + ':' + Pad2(M) + ':' + Pad2(S);
End;

Function KindTitle(P : LongInt) : String;
Var B : Boolean;
Begin
  KindTitle := Acc('------ D^ebut de la g^en^eration : Projet : ') + Prj^[P].Name + ', Configuration : ' +
               CfgPart(ProjCfg(P, B), False) + ' ' + CurPlat + ' ------';
End;

Procedure JobsRun; Forward;
Procedure JobDone(Code : LongInt); Forward;
Procedure RunStartup; Forward;
Function StartWebJob(J : LongInt) : Boolean; Forward;
Procedure WebAfter(J, Code : LongInt); Forward;

{ lancer le travail courant (arguments deja dans ArgBuf) }
Function JobLaunch(Prog, Dir : String) : Boolean;
Var R, K, H : LongInt; Res : Array[0..1] Of LongInt; PL : PLong;
Begin
  JobLaunch := False;
  If Not FileExists(Prog) Then Exit;
  JobOutN := WorkDir + 'DEVOUT.TXT';
  Assign(JobOutF, HostPath(JobOutN));
  {$I-} Rewrite(JobOutF, 1); {$I+}
  If IOResult <> 0 Then Exit;
  For K := 0 To 31 Do
  Begin
    If PrgCsc <> 0 Then WrL(PrgCsc + K * 4, 0);
    If PrgCpp <> 0 Then WrL(PrgCpp + K * 4, 0);
  End;
  If PrgCsc <> 0 Then WrL(PrgCsc, $5053435A);
  If PrgCpp <> 0 Then WrL(PrgCpp, $5053435A);
  JobKilled := False;
  {$IFDEF OS2PC}
  GoDir(Dir);
  PL := @JobOutF;
  H := PL^;
  Dummy := SetStdHandle(-11, H);
  { Telecharger un projet : les messages de git (fatal: ...) servent a
    expliquer un echec (reseau, depot introuvable, espace) }
  If JobErrToo Then Dummy := SetStdHandle(-12, H);
  Res[0] := 0; Res[1] := 0;
  JobT0 := KTicks;
  R := DosExecPgm(LongInt(@FailBuf), 64, 2, LongInt(@ArgBuf), 0, LongInt(@Res), Z(Prog));
  Dummy := SetStdHandle(-11, 0);
  If JobErrToo Then Dummy := SetStdHandle(-12, 0);
  JobErrToo := False;
  GoDir(WorkDir);
  If R <> 0 Then
  Begin
    Close(JobOutF);
    If IOResult <> 0 Then ;
    Exit;
  End;
  JobPid := Res[0];
  {$ELSE}
  R := 0; H := 0; PL := Nil; Res[0] := 0;
  {$ENDIF}
  JobBusy := True;
  JobLaunch := True;
  SetWait(True);
  If Not TestMode Then Dummy := WinStartTimer(Hab, Client, 7, 100);
  RedrawToolbar;
  RedrawStatus;
End;

{ un travail de generation : arguments, a jour ?, lancement ; faux s'il
  n'y a rien a lancer (le suivant est pris tout de suite) }
Function StartBuildJob(J : LongInt) : Boolean;
Var P, K, N : LongInt; Prog, S, Sig, Who : String;
Begin
  StartBuildJob := False;
  P := Jobs[J].Proj;
  Inc(BuildNum);
  Jobs[J].Num := BuildNum;
  N := BuildNum;
  OutAdd(OS_BUILD, IStr(N) + '>' + KindTitle(P));
  If BuildCancel Then
  Begin
    Inc(BuildSkip);
    OutAdd(OS_BUILD, IStr(N) + Acc('>G^en^eration annul^ee.'));
    Exit;
  End;
  { une dependance a echoue : projet ignore }
  For K := 0 To NPrj - 1 Do
    If JobFailed[K] And (K <> P) And DependsOn(P, K) Then
    Begin
      Inc(BuildSkip);
      JobFailed[P] := True;
      OutAdd(OS_BUILD, IStr(N) + Acc('>Projet ignor^e : la d^ependance ') + Prj^[K].Name + Acc(' n''a pas ^et^e g^en^er^ee.'));
      Exit;
    End;
  JobStub := '';
  Case Jobs[J].Kind Of
    JK_CSC :
      Begin
        Prog := CscPath;
        If Not CscArgs(P, '') Then Exit;
      End;
    JK_CSCLIB :
      Begin
        Prog := CscPath;
        { DOS : pas de /target:library, verification par un Main }
        If TargetOf(CurPlat) = TG_DOS Then
        Begin
          JobStub := ObjDirOf(P) + 'VERIFLIB.CS';
          If Not CscArgs(P, JobStub) Then Exit;
        End
        Else If Not CscArgs(P, '') Then Exit;
      End;
  Else
    Begin
      Prog := CppcPath;
      If Not CppcArgs(P) Then
      Begin
        Inc(BuildFail);
        JobFailed[P] := True;
        OutAdd(OS_BUILD, IStr(N) + '>' + Prj^[P].Name + ' : ' + BuildNote);
        Exit;
      End;
    End;
  End;
  JobExe := BuildExe;
  Sig := HexN(ArgHash, 8) + ' ' + IStr(NewestOf(P));
  JobSig := Sig;
  { a jour : meme signature et executable present }
  If (ReadSig(P) = Sig) And ((JobExe = '') Or FileExists(JobExe)) Then
  Begin
    Inc(BuildUpTo);
    If JobExe <> '' Then OutAdd(OS_BUILD, IStr(N) + '>' + Prj^[P].Name + ' -> ' + JobExe + Acc(' (^a jour)'))
    Else OutAdd(OS_BUILD, IStr(N) + '>' + Prj^[P].Name + Acc(' : biblioth^gque ^a jour'));
    Exit;
  End;
  If Not FileExists(Prog) Then
  Begin
    Inc(BuildFail);
    JobFailed[P] := True;
    If Jobs[J].Kind = JK_CPPC Then Who := 'CPPC' Else Who := 'Zero C# (CSC)';
    S := IStr(N) + '>' + Who + ' introuvable : ' + Prog + Acc(' (Outils, Options)');
    OutAdd(OS_BUILD, S);
    Exit;
  End;
  If JobStub <> '' Then
    If WriteStub(P) = '' Then
    Begin
      Inc(BuildFail);
      JobFailed[P] := True;
      OutAdd(OS_BUILD, IStr(N) + Acc('>Impossible d''^ecrire ') + JobStub);
      Exit;
    End;
  If JobExe <> '' Then
  Begin
    If Not MakeDirs(DirOf(JobExe)) Then ;
    If FileExists(JobExe) Then If EraseFile(JobExe) Then ;
  End;
  { le noyau limite une ligne de commande a 255 caracteres : fichier de
    reponse pour Zero C# (@fichier, un argument par ligne) }
  If ArgSize > 240 Then
  Begin
    If Jobs[J].Kind = JK_CPPC Then
    Begin
      Inc(BuildFail);
      JobFailed[P] := True;
      OutAdd(OS_BUILD, IStr(N) + Acc('>Ligne de commande de CPPC trop longue (') + IStr(ArgSize) +
             Acc(' caract^gres, 255 au plus) : raccourcir les chemins'));
      Exit;
    End;
    If Not WriteRsp(P) Then
    Begin
      Inc(BuildFail);
      JobFailed[P] := True;
      OutAdd(OS_BUILD, IStr(N) + Acc('>Impossible d''^ecrire le fichier de r^eponse ') + RspFile(P));
      Exit;
    End;
  End;
  OutAdd(OS_BUILD, IStr(N) + '>' + NameOf(Prog) + ' ' + Copy(ArgText, 1, 180));
  If Not JobLaunch(Prog, Prj^[P].Dir) Then
  Begin
    Inc(BuildFail);
    JobFailed[P] := True;
    OutAdd(OS_BUILD, IStr(N) + '>Impossible de lancer ' + Prog);
    Exit;
  End;
  StartBuildJob := True;
End;

Procedure GitBegin2(Dir : String);
Begin
  GitBegin;
End;

{ un travail git : faux si rien n'a ete lance }
Function StartGitJob(J : LongInt) : Boolean;
Begin
  StartGitJob := False;
  If Not FileExists(GitPath) Then
  Begin
    OutAdd(OS_GIT, 'GIT.EXE introuvable : ' + GitPath + Acc(' (Outils, Options : chemin de Git)'));
    StatusMsg := Acc('Git introuvable : ') + GitPath;
    Exit;
  End;
  GitBegin;
  ArgAdd(Jobs[J].Text);
  If Jobs[J].After <> GA_STATUS Then OutAdd(OS_GIT, '> git ' + Jobs[J].Text);
  JobErrToo := (Jobs[J].After = GA_DLOAD) Or (Jobs[J].After = GA_DPULL);
  If JobErrToo Then
  Begin
    DlActive := True;
    DlT0 := KTicks;
    If Length(DlCurDest) >= 2 Then DlFree0 := DriveFreeKb(DlCurDest[1]) Else DlFree0 := -1;
    StatusMsg := '';
  End;
  If Not JobLaunch(GitPath, Jobs[J].Dir) Then
  Begin
    JobErrToo := False;
    If DlActive Then
    Begin
      DlActive := False;
      ShowMsg(Acc('Impossible de lancer ') + GitPath + '.', Acc('T^el^echarger un projet'), MB_OK Or MB_ERROR);
    End;
    OutAdd(OS_GIT, 'Impossible de lancer ' + GitPath);
    Exit;
  End;
  StartGitJob := True;
End;

{ nettoyer le projet P }
Procedure CleanProj(P : LongInt);
Var E : String; N : LongInt;
Begin
  Inc(BuildNum);
  N := BuildNum;
  OutAdd(OS_BUILD, IStr(N) + Acc('>------ Nettoyage d^ebut^e : Projet : ') + Prj^[P].Name + ', Configuration : ' + CurCfg + ' ' + CurPlat + ' ------');
  E := OutFileOf(P);
  If IsExeProj(P) And FileExists(E) Then
  Begin
    If EraseFile(E) Then OutAdd(OS_BUILD, IStr(N) + Acc('>Supprim^e : ') + E);
  End;
  If FileExists(ChangeExt(E, '.MAP')) Then If EraseFile(ChangeExt(E, '.MAP')) Then ;
  If FileExists(SigFile(P)) Then If EraseFile(SigFile(P)) Then ;
  If FileExists(ObjDirOf(P) + 'VERIFLIB.CS') Then If EraseFile(ObjDirOf(P) + 'VERIFLIB.CS') Then ;
  Inc(BuildOk);
End;

Procedure BuildFooter(Cleaning : Boolean);
Var T : LongInt; S : String;
Begin
  If Cleaning Then
    S := Acc('========== Nettoyage : ') + IStr(BuildOk) + Acc(' a r^eussi, ') + IStr(BuildFail) + Acc(' a ^echou^e, ') +
         IStr(BuildSkip) + Acc(' a ^et^e ignor^e ==========')
  Else
    S := Acc('========== G^en^eration : ') + IStr(BuildOk) + Acc(' a r^eussi, ') + IStr(BuildFail) + Acc(' a ^echou^e, ') +
         IStr(BuildUpTo) + Acc(' mis ^a jour, ') + IStr(BuildSkip) + Acc(' a ^et^e ignor^e ==========');
  OutAdd(OS_BUILD, S);
  T := KTicks - BuildT0;
  If T < 0 Then T := 0;
  OutAdd(OS_BUILD, Acc('========== G^en^eration a termin^e ^a ') + TimeStr + ' et a pris ' + IStr(T Div 1000) + ',' +
         Pad2((T Mod 1000) Div 10) + ' secondes ==========');
  BuildActive := False;
  If BuildFail > 0 Then
  Begin
    StatusMsg := Acc('^Echec de la g^en^eration');
    PendRun := False;
    If ErrCount(MK_ERR) > 0 Then ShowErrors;
  End
  Else If BuildCancel Then StatusMsg := Acc('G^en^eration annul^ee')
  Else If Cleaning Then StatusMsg := Acc('Nettoyage r^eussi')
  Else StatusMsg := Acc('G^en^eration r^eussie');
  BuildCancel := False;
  Redraw;
  If PendRun And (BuildFail = 0) Then
  Begin
    PendRun := False;
    RunStartup;
  End;
  PendRun := False;
  WebRunProj := -1;
End;

{ demarrer les travaux en attente }
Procedure JobsRun;
Var J : LongInt;
Begin
  If JobBusy Then Exit;
  While JobCur < NJob Do
  Begin
    J := JobCur;
    Inc(JobCur);
    Case Jobs[J].Kind Of
      JK_HEADER :
        Begin
          OutAdd(OS_BUILD, Jobs[J].Text);
        End;
      JK_FOOTER : BuildFooter(Jobs[J].Proj = 1);
      JK_CLEAN : CleanProj(Jobs[J].Proj);
      JK_CSC, JK_CSCLIB, JK_CPPC :
        If StartBuildJob(J) Then Exit;
      JK_GIT :
        If StartGitJob(J) Then Exit;
      JK_WEB :
        If StartWebJob(J) Then Exit;
    End;
    { demande 326 : la fin de la generation (BuildFooter -> RunWeb) peut
      ajouter un travail et le lancer par un JobsRun imbrique ; la liste
      ne doit pas etre videe pendant qu'il tourne (sa fin, JobDone, ne le
      retrouverait plus et le Navigateur Web ne serait jamais lance) }
    If JobBusy Then Exit;
  End;
  If JobBusy Then Exit;
  NJob := 0; JobCur := 0;
  SetWait(False);
  RedrawToolbar;
  RedrawStatus;
End;

Procedure JobPoll;
Var Res : Array[0..1] Of LongInt; Pid, R : LongInt;
Begin
  If Not JobBusy Then Exit;
  If InModal > 0 Then Exit;
  Res[0] := 0; Res[1] := 0; Pid := 0;
  R := DosWaitChild(0, 1, LongInt(@Res), LongInt(@Pid), JobPid);
  If (R = 129) And Not (JobKilled And (KTicks - JobKillT > 3000)) Then
  Begin
    If ((KTicks Div 100) Mod 5) = 0 Then RedrawStatus;
    Exit;
  End;
  Dummy := WinStopTimer(Hab, Client, 7);
  JobBusy := False;
  If R <> 0 Then
  Begin
    Res[0] := 0; Res[1] := -1;
  End;
  Close(JobOutF);
  If IOResult <> 0 Then ;
  If JobKilled Then JobDone(-2) Else JobDone(Res[1]);
  JobsRun;
End;

{ Echap, Generer -> Annuler : tuer le processus en cours ; le reste est
  ignore }
Procedure JobCancel;
Begin
  If Not JobBusy And Not BuildActive Then Exit;
  BuildCancel := True;
  If JobBusy And Not JobKilled Then
  Begin
    JobKilled := True;
    JobKillT := KTicks;
    {$IFDEF OS2PC}
    Dummy := DosKillProcess(1, JobPid);
    {$ENDIF}
  End;
  StatusMsg := Acc('Annulation...');
  RedrawStatus;
End;

{ ==================================================================== }
{ Fin d'un travail : lecture de la sortie                               }
{ ==================================================================== }

Procedure GitStatusDone; Forward;
Procedure GitAfter(J, Code : LongInt); Forward;
Procedure DlAfter(J, Code : LongInt); Forward;

Procedure BuildJobDone(J, Code : LongInt);
Var S, Pfx : String; D : TDiag; P, N : LongInt;
Begin
  P := Jobs[J].Proj;
  N := Jobs[J].Num;
  Pfx := IStr(N) + '>';
  If ROpen(JobOutN) Then
  Begin
    While RLine(S) Do
    Begin
      S := StripAnsi(S);
      If Trim(S) = '' Then Continue;
      OutAdd(OS_BUILD, Pfx + S);
      If ParseDiag(S, D) Then
      Begin
        { chemin relatif au repertoire du projet (ou l'outil a tourne) }
        If (D.FileN <> '') And (Pos(':', D.FileN) = 0) Then D.FileN := JoinPath(Prj^[P].Dir, D.FileN);
        { le Main de verification ne concerne pas l'utilisateur }
        If (JobStub <> '') And (UpStr(D.FileN) = UpStr(JobStub)) Then Continue;
        ErrAdd(D, Prj^[P].Name);
        If D.Kind = MK_ERR Then Inc(BuildErrs) Else If D.Kind = MK_WARN Then Inc(BuildWarns);
      End;
    End;
    RClose;
  End;
  If Code = -2 Then
  Begin
    OutAdd(OS_BUILD, Pfx + Acc('G^en^eration annul^ee.'));
    Inc(BuildFail);
    JobFailed[P] := True;
  End
  Else If Code = 0 Then
  Begin
    Inc(BuildOk);
    WriteSig(P, JobSig);
    If JobExe <> '' Then OutAdd(OS_BUILD, Pfx + Prj^[P].Name + ' -> ' + JobExe)
    Else OutAdd(OS_BUILD, Pfx + Prj^[P].Name + Acc(' -> v^erifi^e (biblioth^gque compil^ee avec les projets qui la r^ef^erencent)'));
  End
  Else
  Begin
    Inc(BuildFail);
    JobFailed[P] := True;
    If FileExists(SigFile(P)) Then If EraseFile(SigFile(P)) Then ;
    OutAdd(OS_BUILD, Pfx + Acc('G^en^eration du projet ') + Prj^[P].Name + Acc(' termin^ee -- ^ECHEC (code ') + IStr(Code) + ').');
  End;
End;

Procedure JobDone(Code : LongInt);
Var J : LongInt;
Begin
  J := JobCur - 1;
  If (J < 0) Or (J >= NJob) Then Exit;
  Case Jobs[J].Kind Of
    JK_CSC, JK_CSCLIB, JK_CPPC : BuildJobDone(J, Code);
    JK_GIT : GitAfter(J, Code);
    JK_WEB : WebAfter(J, Code);
  End;
  Redraw;
End;

{ ==================================================================== }
{ Generer, Regenerer, Nettoyer                                          }
{ ==================================================================== }

{ ==================================================================== }
{ Solution creee pour un dossier sans solution (demande 323)            }
{ ==================================================================== }
{ Generer ou Demarrer dans un dossier ouvert (Fichier, Ouvrir un
  dossier, ou un projet telecharge) qui n'a pas de .sln : au lieu d'un
  simple message, Vitrine Studio propose (Oui/Non) de creer NOM.sln et un
  projet a la racine du dossier, puis ouvre la solution et continue la
  generation demandee. FolderScan releve les sources du dossier (tous les
  sous-dossiers, sauf .git, bin, obj... comme un projet SDK) :
  - des .cs ou des pages ASP.NET (.aspx, .ascx, .master, .asmx, .ashx,
    .asax) -> NOM.csproj de style SDK : Exe si un .cs contient une
    methode static Main, sinon Library ; un site ASP.NET (pages ou
    App_Code) vise net48, les pages y sont des elements Content ;
  - sinon des .c/.cpp -> NOM.vcxproj (ClCompile, ClInclude) : Application
    si un main() est trouve, sinon StaticLibrary ;
  - un projet deja present a la racine (*.csproj, *.vcxproj) est repris
    tel quel ; une solution deja a la racine est simplement ouverte.
  Non : rien n'est cree.
  Demande 325 : un dossier qui contient plusieurs sites (plusieurs
  Web.config dans des sous-dossiers, comme boso : Sources\ et TesteDLL\)
  donne le projet du site principal (celui qui a le plus de pages) ; les
  autres sites sont ecartes du projet (Compile Remove et None Remove),
  car ASP.NET compile chaque site a part et leurs classes (_Default...)
  entreraient en conflit dans une seule bibliotheque. }

Const
  FS_NONE = 0; FS_CS = 1; FS_CPP = 2; MAXWROOT = 8;

Var
  FsNCs, FsNPage, FsNCpp, FsNH : LongInt;
  FsMain, FsAppCode : Boolean;
  FsKind : LongInt;
  FsMainFile, FsSubSln, FsRootSln, FsProj : String;
  FsNRoot, FsNExcl : LongInt;
  FsRoot : Array[0..MAXWROOT - 1] Of String[100];
  FsRootPg : Array[0..MAXWROOT - 1] Of LongInt;
  FsExcl : Array[0..MAXWROOT - 1] Of Boolean;

Function IsAspPage(E : String) : Boolean;
Begin
  IsAspPage := (E = '.ASPX') Or (E = '.ASCX') Or (E = '.MASTER') Or (E = '.ASMX') Or (E = '.ASHX') Or
               (E = '.ASAX') Or (E = '.MAS');
End;

{ un fichier source contient-il un point d'entree (static Main du C#,
  main ou WinMain du C) ? }
Function FileHasMain(P : String; Cpp : Boolean) : Boolean;
Var F : Text; L, U : String; N : LongInt;
Begin
  FileHasMain := False;
  Assign(F, HostPath(P));
  {$I-} Reset(F); {$I+}
  If IOResult <> 0 Then Exit;
  N := 0;
  While Not Eof(F) And (N < 5000) Do
  Begin
    ReadLn(F, L);
    Inc(N);
    U := ' ' + UpStr(L);
    If Cpp Then
    Begin
      If (Pos(' MAIN(', U) > 0) Or (Pos(' MAIN (', U) > 0) Or (Pos('WINMAIN(', U) > 0) Or (Pos(' WMAIN(', U) > 0) Then
        If (Pos('{', U) > 0) Or (Pos(');', U) = 0) Then
        Begin
          FileHasMain := True;
          Break;
        End;
    End
    Else If (Pos('STATIC ', U) > 0) And ((Pos(' MAIN(', U) > 0) Or (Pos(' MAIN (', U) > 0)) Then
    Begin
      FileHasMain := True;
      Break;
    End;
  End;
  Close(F);
  If IOResult <> 0 Then ;
End;

{ premier .sln des sous-dossiers de Base+Rel (Depth niveaux) }
Function FindSlnDeep(Base, Rel : String; Depth : LongInt) : String;
Var SR : SearchRec; Subs : Array[0..31] Of String[100]; NS, K : LongInt; R : String;
Begin
  FindSlnDeep := '';
  NS := 0;
  R := '';
  FindFirst(AddSl(Base) + Rel + '*.*', AnyFile, SR);
  While DosError = 0 Do
  Begin
    If (SR.Name <> '.') And (SR.Name <> '..') Then
    Begin
      If (SR.Attr And Directory) <> 0 Then
      Begin
        If (Depth > 0) And (NS < 32) And Not SdkExcluded(Rel + SR.Name, True) Then
        Begin
          Subs[NS] := SR.Name;
          Inc(NS);
        End;
      End
      Else If (R = '') And (Rel <> '') And (ExtOf(SR.Name) = '.SLN') Then R := Rel + SR.Name;
    End;
    FindNext(SR);
  End;
  {$IFNDEF OS2PC} FindClose(SR); {$ENDIF}
  If R <> '' Then
  Begin
    FindSlnDeep := R;
    Exit;
  End;
  For K := 0 To NS - 1 Do
  Begin
    R := FindSlnDeep(Base, Rel + Subs[K] + '\', Depth - 1);
    If R <> '' Then
    Begin
      FindSlnDeep := R;
      Exit;
    End;
  End;
End;

{ premier fichier du motif Pat (ex. '*.CSPROJ') a la racine de D }
Function FirstMatch(D, Pat : String) : String;
Var SR : SearchRec;
Begin
  FirstMatch := '';
  FindFirst(AddSl(D) + Pat, AnyFile, SR);
  If DosError = 0 Then FirstMatch := SR.Name;
  {$IFNDEF OS2PC} FindClose(SR); {$ENDIF}
End;

{ site (dossier d'un Web.config) auquel appartient le fichier Rel : le
  plus long prefixe ; -1 : aucun }
Function FsRootOf(Rel : String) : LongInt;
Var K, B : LongInt; U : String;
Begin
  U := UpStr(Rel);
  B := -1;
  For K := 0 To FsNRoot - 1 Do
    If Copy(U, 1, Length(FsRoot[K])) = FsRoot[K] Then
      If (B < 0) Or (Length(FsRoot[K]) > Length(FsRoot[B])) Then B := K;
  FsRootOf := B;
End;

{ fichier d'un site ecarte du projet ? }
Function FsSkip(Rel : String) : Boolean;
Var R : LongInt;
Begin
  R := FsRootOf(Rel);
  FsSkip := (R >= 0) And FsExcl[R];
End;

{ relever les sources du dossier D (TmpL recoit les fichiers) }
Procedure FolderScan(D : String);
Var K, B : LongInt; E, U : String;
Begin
  D := AddSl(D);
  FsNCs := 0; FsNPage := 0; FsNCpp := 0; FsNH := 0;
  FsMain := False; FsAppCode := False; FsMainFile := '';
  FsKind := FS_NONE; FsProj := '';
  FsNRoot := 0; FsNExcl := 0;
  FsRootSln := FirstMatch(D, '*.SLN');
  FsSubSln := FindSlnDeep(D, '', 4);
  NTmp := 0;
  EnumFiles(D, '', 8, True, True);
  { les sites : dossiers d'un Web.config }
  For K := 0 To NTmp - 1 Do
    If (UpStr(NameOf(TmpL^[K])) = 'WEB.CONFIG') And (FsNRoot < MAXWROOT) Then
    Begin
      FsRoot[FsNRoot] := UpStr(Copy(TmpL^[K], 1, Length(TmpL^[K]) - 10));
      FsRootPg[FsNRoot] := 0;
      FsExcl[FsNRoot] := False;
      Inc(FsNRoot);
    End;
  If FsNRoot > 1 Then
  Begin
    For K := 0 To NTmp - 1 Do
      If IsAspPage(ExtOf(TmpL^[K])) Then
      Begin
        B := FsRootOf(TmpL^[K]);
        If B >= 0 Then Inc(FsRootPg[B]);
      End;
    B := 0;
    For K := 1 To FsNRoot - 1 Do
      If FsRootPg[K] > FsRootPg[B] Then B := K;
    For K := 0 To FsNRoot - 1 Do
      If K <> B Then
      Begin
        FsExcl[K] := True;
        Inc(FsNExcl);
      End;
  End;
  For K := 0 To NTmp - 1 Do
  Begin
    If FsSkip(TmpL^[K]) Then Continue;
    E := ExtOf(TmpL^[K]);
    U := UpStr(TmpL^[K]);
    If (Copy(U, 1, 9) = 'APP_CODE\') Or (Pos('\APP_CODE\', U) > 0) Then FsAppCode := True;
    If E = '.CS' Then
    Begin
      Inc(FsNCs);
      If Not FsMain Then
        If FileHasMain(D + TmpL^[K], False) Then
        Begin
          FsMain := True;
          FsMainFile := TmpL^[K];
        End;
    End
    Else If IsAspPage(E) Then Inc(FsNPage)
    Else If IsCppSrc(E) Then
    Begin
      Inc(FsNCpp);
      If Not FsMain Then
        If FileHasMain(D + TmpL^[K], True) Then
        Begin
          FsMain := True;
          FsMainFile := TmpL^[K];
        End;
    End
    Else If IsCppHdr(E) Then Inc(FsNH);
  End;
  If (FsNCs > 0) Or (FsNPage > 0) Then
  Begin
    FsKind := FS_CS;
    FsProj := FirstMatch(D, '*.CSPROJ');
  End
  Else If FsNCpp > 0 Then
  Begin
    FsKind := FS_CPP;
    FsProj := FirstMatch(D, '*.VCXPROJ');
  End;
End;

Function FsWeb : Boolean;
Begin
  FsWeb := (FsKind = FS_CS) And ((FsNPage > 0) Or FsAppCode);
End;

{ description du projet qui sera cree (pour la question et les essais) }
Function FsDesc : String;
Var T : String;
Begin
  If FsKind = FS_CS Then
  Begin
    If FsMain Then T := Acc('C#, application console (Main dans ') + FsMainFile + ')'
    Else T := Acc('C#, biblioth^gque de classes');
    If FsWeb Then T := T + Acc(', site ASP.NET Web Forms');
  End
  Else If FsKind = FS_CPP Then
  Begin
    If FsMain Then T := Acc('C/C++, application (main dans ') + FsMainFile + ')'
    Else T := Acc('C/C++, biblioth^gque statique');
  End
  Else T := '';
  FsDesc := T;
End;

{ un site ecarte, avec la casse d'origine (FsRoot est en majuscules) }
Function FsCase(R : String) : String;
Var K : LongInt;
Begin
  FsCase := R;
  For K := 0 To NTmp - 1 Do
    If UpStr(Copy(TmpL^[K], 1, Length(R))) = R Then
    Begin
      FsCase := Copy(TmpL^[K], 1, Length(R));
      Exit;
    End;
End;

{ libelle des sites ecartes (pour la question) }
Function FsExclList : String;
Var K : LongInt; S : String;
Begin
  S := '';
  For K := 0 To FsNRoot - 1 Do
    If FsExcl[K] Then
    Begin
      If S <> '' Then S := S + ', ';
      S := S + NoTrail(FsCase(FsRoot[K]));
    End;
  FsExclList := S;
End;

{ NOM.csproj de style SDK pour le dossier D (pages en Content) }
Function WriteFolderCsProj(D, Name : String) : Boolean;
Var K : LongInt;
Begin
  WriteFolderCsProj := False;
  If Not OutOpen(AddSl(D) + Name + '.csproj', False, True) Then Exit;
  OutLn('<Project Sdk="Microsoft.NET.Sdk">');
  OutLn('');
  OutLn('  <PropertyGroup>');
  If FsMain Then OutLn('    <OutputType>Exe</OutputType>') Else OutLn('    <OutputType>Library</OutputType>');
  If FsWeb Then OutLn('    <TargetFramework>net48</TargetFramework>')
  Else
  Begin
    OutLn('    <TargetFramework>net8.0</TargetFramework>');
    OutLn('    <ImplicitUsings>enable</ImplicitUsings>');
  End;
  OutLn('    <RootNamespace>' + U8(IdentOf(Name)) + '</RootNamespace>');
  OutLn('    <AssemblyName>' + XmlEsc(U8(Name)) + '</AssemblyName>');
  OutLn('  </PropertyGroup>');
  If FsNExcl > 0 Then
  Begin
    { les autres sites du dossier (leur propre Web.config) : a part }
    OutLn('');
    OutLn('  <ItemGroup>');
    For K := 0 To FsNRoot - 1 Do
      If FsExcl[K] Then
      Begin
        OutLn('    <Compile Remove="' + XmlEsc(U8(FsCase(FsRoot[K]))) + '**" />');
        OutLn('    <None Remove="' + XmlEsc(U8(FsCase(FsRoot[K]))) + '**" />');
      End;
    OutLn('  </ItemGroup>');
  End;
  If FsNPage > 0 Then
  Begin
    OutLn('');
    OutLn('  <ItemGroup>');
    For K := 0 To NTmp - 1 Do
      If IsAspPage(ExtOf(TmpL^[K])) And Not FsSkip(TmpL^[K]) Then
        OutLn('    <Content Include="' + XmlEsc(U8(TmpL^[K])) + '" />');
    OutLn('  </ItemGroup>');
  End;
  OutLn('');
  OutLn('</Project>');
  WriteFolderCsProj := OutClose;
End;

{ NOM.sln avec le projet PRel (configurations Debug et Release) }
Function WriteFolderSln(Path, PName, PRel, Guid : String; Cpp : Boolean) : Boolean;
Var K : LongInt; C, PC : String;
Begin
  WriteFolderSln := False;
  If Not OutOpen(Path, True, True) Then Exit;
  OutLn('');
  OutLn('Microsoft Visual Studio Solution File, Format Version 12.00');
  OutLn('# Visual Studio Version 17');
  OutLn('VisualStudioVersion = 17.8.34330.188');
  OutLn('MinimumVisualStudioVersion = 10.0.40219.1');
  If Cpp Then C := G_CPP Else C := G_CSSDK;
  OutLn('Project("' + C + '") = "' + U8(PName) + '", "' + U8(PRel) + '", "' + Guid + '"');
  OutLn('EndProject');
  OutLn('Global');
  OutLn(#9'GlobalSection(SolutionConfigurationPlatforms) = preSolution');
  For K := 0 To 3 Do
  Begin
    If K < 2 Then C := 'Debug' Else C := 'Release';
    If Cpp Then
    Begin
      If Odd(K) Then C := C + '|x86' Else C := C + '|x64';
      OutLn(#9#9 + C + ' = ' + C);
    End
    Else If Not Odd(K) Then OutLn(#9#9 + C + '|Any CPU = ' + C + '|Any CPU');
  End;
  OutLn(#9'EndGlobalSection');
  OutLn(#9'GlobalSection(ProjectConfigurationPlatforms) = postSolution');
  For K := 0 To 3 Do
  Begin
    If K < 2 Then C := 'Debug' Else C := 'Release';
    If Cpp Then
    Begin
      If Odd(K) Then PC := C + '|Win32' Else PC := C + '|x64';
      If Odd(K) Then C := C + '|x86' Else C := C + '|x64';
    End
    Else
    Begin
      If Odd(K) Then Continue;
      C := C + '|Any CPU';
      PC := C;
    End;
    OutLn(#9#9 + Guid + '.' + C + '.ActiveCfg = ' + PC);
    OutLn(#9#9 + Guid + '.' + C + '.Build.0 = ' + PC);
  End;
  OutLn(#9'EndGlobalSection');
  OutLn(#9'GlobalSection(SolutionProperties) = preSolution');
  OutLn(#9#9'HideSolutionNode = FALSE');
  OutLn(#9'EndGlobalSection');
  OutLn(#9'GlobalSection(ExtensibilityGlobals) = postSolution');
  OutLn(#9#9'SolutionGuid = ' + NewGuid);
  OutLn(#9'EndGlobalSection');
  OutLn('EndGlobal');
  WriteFolderSln := OutClose;
End;

{ creer NOM.sln (et le projet s'il n'existe pas) dans D, d'apres
  FolderScan ; rend le chemin de la solution ('' : echec, EditErr) }
Function FolderSlnCreate(D : String) : String;
Var Name, Guid, PRel : String; Cpp : Boolean;
Begin
  FolderSlnCreate := '';
  D := AddSl(D);
  Name := NameOf(NoTrail(D));
  If Name = '' Then Name := 'Solution';
  If FsRootSln <> '' Then
  Begin
    FolderSlnCreate := D + FsRootSln;
    Exit;
  End;
  If FsKind = FS_NONE Then
  Begin
    EditErr := Acc('aucun fichier source C# ou C/C++ dans ce dossier');
    Exit;
  End;
  Cpp := FsKind = FS_CPP;
  Guid := NewGuid;
  If FsProj <> '' Then PRel := FsProj
  Else If Cpp Then
  Begin
    PRel := Name + '.vcxproj';
    CppFromList := True;
    If FsMain Then CppConfType := 'Application' Else CppConfType := 'StaticLibrary';
    If Not WriteCppProject(D, Name, Guid) Then
    Begin
      CppFromList := False;
      Exit;
    End;
    CppFromList := False;
  End
  Else
  Begin
    PRel := Name + '.csproj';
    If Not WriteFolderCsProj(D, Name) Then Exit;
  End;
  If Not WriteFolderSln(D + Name + '.sln', BaseOf(PRel), PRel, Guid, Cpp) Then Exit;
  FolderSlnCreate := D + Name + '.sln';
End;

{ proposer la solution du dossier ouvert ; Vrai : solution creee (ou
  trouvee) et ouverte, la generation peut continuer }
Function FolderSlnOffer : Boolean;
Var D, Name, N : String; R : LongInt;
Begin
  FolderSlnOffer := False;
  D := AddSl(SlnDir);
  Name := NameOf(NoTrail(D));
  FolderScan(D);
  LClr;
  If FsRootSln <> '' Then
  Begin
    LAdd(Acc('Le dossier ') + Name + Acc(' est ouvert comme dossier, mais il contient la solution ') + FsRootSln + '.' + #10#10);
    LAdd(Acc('Ouvrir cette solution et lancer la g^en^eration ?'));
  End
  Else If FsKind = FS_NONE Then
  Begin
    ShowMsg(Acc('Le dossier ') + Name + Acc(' n''a pas de solution (.sln) et ne contient aucun fichier source C# (.cs, ') +
            Acc('.aspx) ni C/C++ (.c, .cpp) : il n''y a rien ^a g^en^erer.'), Acc('G^en^erer'), MB_OK Or MB_INFORMATION);
    Exit;
  End
  Else
  Begin
    LAdd(Acc('Le dossier ') + Name + Acc(' n''a pas de solution (.sln) : Vitrine Studio ne sait pas quoi g^en^erer.') + #10#10);
    LAdd(Acc('Cr^eer une solution pour ce dossier ?') + #10#10);
    LAdd(Acc('Solution : ') + D + Name + '.sln' + #10);
    If FsProj <> '' Then LAdd(Acc('Projet : ') + FsProj + Acc(' (d^ej^a pr^esent, repris tel quel)') + #10)
    Else If FsKind = FS_CS Then LAdd(Acc('Projet : ') + Name + '.csproj (' + FsDesc + ')' + #10)
    Else LAdd(Acc('Projet : ') + Name + '.vcxproj (' + FsDesc + ')' + #10);
    If FsKind = FS_CS Then
    Begin
      LAdd(Acc('Fichiers : ') + IStr(FsNCs) + Acc(' fichier(s) .cs'));
      If FsNPage > 0 Then LAdd(', ' + IStr(FsNPage) + Acc(' page(s) ASP.NET (.aspx, .ascx, .master) en contenu'));
    End
    Else LAdd(Acc('Fichiers : ') + IStr(FsNCpp) + Acc(' source(s) C/C++, ') + IStr(FsNH) + Acc(' en-t^xte(s)'));
    LAdd(Acc(', dans le dossier et ses sous-dossiers (sauf .git, bin, obj).') + #10);
    If FsNExcl > 0 Then
      LAdd(#10 + Acc('Site s^epar^e ^ecart^e du projet : ') + FsExclList +
           Acc(' (son propre Web.config ; ASP.NET compile chaque site ^a part).') + #10);
    If FsSubSln <> '' Then
      LAdd(#10 + Acc('Une solution existe d^ej^a dans un sous-dossier (') + FsSubSln + Acc(') : elle n''est pas modifi^ee.') + #10);
    LAdd(#10 + Acc('Oui : cr^eer la solution, l''ouvrir et lancer la g^en^eration. Non : ne rien cr^eer.'));
  End;
  R := LMsgBox(Acc('Cr^eer une solution'), MB_YESNO Or MB_QUERY);
  If R <> MBID_YES Then
  Begin
    StatusMsg := Acc('Aucune solution cr^e^ee : le dossier reste ouvert sans solution.');
    RedrawStatus;
    Exit;
  End;
  N := FolderSlnCreate(D);
  If N = '' Then
  Begin
    ShowMsg(Acc('Impossible de cr^eer la solution : ') + EditErr, Acc('Cr^eer une solution'), MB_OK Or MB_ERROR);
    Exit;
  End;
  If Not OpenSolution(N) Then Exit;
  OutAdd(OS_BUILD, Acc('Solution cr^e^ee pour le dossier : ') + N);
  FolderSlnOffer := SolKind <> SK_FOLDER;
End;

{ la solution a-t-elle une bibliotheque (projet qui ne demarre pas) ? }
Function HasLibProj : Boolean;
Var K : LongInt;
Begin
  HasLibProj := False;
  For K := 0 To NPrj - 1 Do
    If Prj^[K].Loaded And (IsCsKind(Prj^[K].Kind) Or (Prj^[K].Kind = PK_CPP)) And Not IsExeProj(K) Then
    Begin
      HasLibProj := True;
      Exit;
    End;
End;

Function CanBuild : Boolean;
Begin
  CanBuild := False;
  If BuildActive Or (JobBusy And (NJob > 0) And (Jobs[0].Kind <> JK_GIT)) Then
  Begin
    StatusMsg := Acc('Une g^en^eration est d^ej^a en cours.');
    RedrawStatus;
    Exit;
  End;
  If SolKind = SK_FOLDER Then
  Begin
    { dossier sans solution : proposer d'en creer une (demande 323) }
    If Not FolderSlnOffer Then Exit;
  End
  Else If SolKind = SK_NONE Then
  Begin
    ShowMsg(Acc('Ouvrez d''abord une solution ou un projet (Fichier, Ouvrir).'), Acc('G^en^erer'), MB_OK Or MB_INFORMATION);
    Exit;
  End;
  CanBuild := True;
End;

{ Mode : 0 generer, 1 regenerer, 2 nettoyer ; Only : -1 toute la
  solution, sinon le projet et ses dependances }
Procedure BuildStart(Mode, Only : LongInt);
Var Order : Array[0..MAXPRJ - 1] Of LongInt; N, K, P, Q : LongInt; Want : Array[0..MAXPRJ - 1] Of Boolean;
    Changed, B : Boolean;
Begin
  If Not CanBuild Then Exit;
  If Not SaveAll Then ;
  ErrClear;
  OutClear(OS_BUILD);
  ShowOutput(OS_BUILD);
  BuildOk := 0; BuildFail := 0; BuildUpTo := 0; BuildSkip := 0; BuildErrs := 0; BuildWarns := 0; BuildNum := 0;
  BuildCancel := False;
  For K := 0 To MAXPRJ - 1 Do JobFailed[K] := False;
  BuildT0 := KTicks;
  N := BuildOrder(Order);
  { projets voulus }
  For K := 0 To NPrj - 1 Do Want[K] := Only < 0;
  If Only >= 0 Then
  Begin
    Want[Only] := True;
    Repeat
      Changed := False;
      For K := 0 To NPrj - 1 Do
        If Want[K] Then
          For Q := 0 To NPrj - 1 Do
            If Not Want[Q] And DependsOn(K, Q) Then
            Begin
              Want[Q] := True;
              Changed := True;
            End;
    Until Not Changed;
  End;
  { NJob : on ajoute derriere un eventuel git en cours }
  If Not JobBusy Then Begin NJob := 0; JobCur := 0; End;
  BuildActive := True;
  If Mode = 2 Then JobAdd(JK_HEADER, 0, 0, '', Acc('Nettoyage d^emarr^e ^a ') + TimeStr + '...')
  Else JobAdd(JK_HEADER, 0, 0, '', Acc('G^en^eration d^emarr^ee ^a ') + TimeStr + '...');
  For K := 0 To N - 1 Do
  Begin
    P := Order[K];
    If Not Want[P] Then Continue;
    If (Prj^[P].Kind = PK_FOLDER) Or (Prj^[P].Kind = PK_OTHER) Or Not Prj^[P].Loaded Then Continue;
    Dummy := 0;
    If ProjCfg(P, B) = '' Then ;
    If Not B Then
    Begin
      { decoche dans le Gestionnaire de configurations }
      JobAdd(JK_HEADER, 0, 0, '', Acc('Projet ') + Prj^[P].Name + Acc(' ignor^e (non s^electionn^e pour cette configuration)'));
      Continue;
    End;
    If Mode >= 1 Then JobAdd(JK_CLEAN, P, 0, '', '');
    If Mode = 2 Then Continue;
    If IsCsKind(Prj^[P].Kind) Then
    Begin
      If IsExeProj(P) Then JobAdd(JK_CSC, P, 0, '', '') Else JobAdd(JK_CSCLIB, P, 0, '', '');
    End
    Else If Prj^[P].Kind = PK_CPP Then JobAdd(JK_CPPC, P, 0, '', '');
  End;
  If Mode = 2 Then JobAdd(JK_FOOTER, 1, 0, '', '') Else JobAdd(JK_FOOTER, 0, 0, '', '');
  If Mode = 1 Then
  Begin
    { regenerer : nettoyage compte a part }
  End;
  StatusMsg := '';
  JobsRun;
  { le nettoyage d'une regeneration ne compte pas dans le bilan }
  Redraw;
End;

{ projet choisi dans l'Explorateur (ou le projet du document actif) }
Function SelProject : LongInt;
Var K : LongInt;
Begin
  SelProject := -1;
  If (RowSel >= 0) And (RowSel < NRows) Then
    Case Rows^[RowSel].Kind Of
      RW_PROJ : Begin SelProject := Rows^[RowSel].Ref; Exit; End;
      RW_FILE : Begin SelProject := Itm^[Rows^[RowSel].Ref].Proj; Exit; End;
      RW_PFOLDER : Begin SelProject := PN^[Rows^[RowSel].Ref].Proj; Exit; End;
      RW_DEPS : Begin SelProject := Rows^[RowSel].Ref; Exit; End;
      RW_DEPGRP : Begin SelProject := Rows^[RowSel].Ref Div 8; Exit; End;
      RW_REF : Begin SelProject := Refs^[Rows^[RowSel].Ref].Proj; Exit; End;
    End;
  If (ActDoc >= 0) And (Wins[ActDoc].FileName <> '') Then
  Begin
    K := ItemOfFile(Wins[ActDoc].FileName);
    If (K >= 0) And (Itm^[K].Kind <> IK_SOLITEM) Then SelProject := Itm^[K].Proj;
  End;
End;

{ ==================================================================== }
{ Demarrer (Ctrl+F5, F5) : session OS/2 en fenetre                      }
{ ==================================================================== }

Procedure RunPoll;
Var Info : Array[0..7] Of LongInt;
Begin
  {$IFDEF OS2PC}
  If (RunSes >= 0) And (KSes(18, RunSes, LongInt(@Info)) = 1) Then Exit;
  {$ENDIF}
  Dummy := WinStopTimer(Hab, Client, 8);
  If RunSes < 0 Then Exit;
  RunSes := -1;
  Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  Dummy := WinInvalidateRect(Frame, 0, 1);
  StatusMsg := Acc('Programme termin^e.');
  RedrawStatus;
End;

{ repertoire de travail du programme lance ('' : celui de l'executable) ;
  projet ASP.NET Core : le repertoire du projet, comme dotnet run et
  Visual Studio (racine du contenu, wwwroot, appsettings.json,
  Properties\launchSettings.json) }
Var RunDir : String;

Procedure RunExe(Exe : String);
Var Rc, S, Hc : LongInt; Res : Array[0..1] Of LongInt; Cmd, Bat, D, Line : String; BatF : Text;
Begin
  Dummy := WinUpdateWindow(Client);
  Res[0] := 0; Res[1] := 0;
  Line := Exe;
  If RunArgs <> '' Then Line := Line + ' ' + RunArgs;
  Cmd := GetEnv('COMSPEC');
  If (Cmd = '') Or Not FileExists(Cmd) Then Cmd := ExeDir + 'CMD.EXE';
  If Not FileExists(Cmd) Then Cmd := 'C:\CMD.EXE';
  D := DirOf(Exe);
  If Not DirWritable(D) Then D := WorkDir;
  Bat := D + 'DEVRUN.CMD';
  Assign(BatF, HostPath(Bat));
  {$I-} Rewrite(BatF); {$I+}
  If IOResult = 0 Then
  Begin
    WriteLn(BatF, '@ECHO OFF');
    WriteLn(BatF, Line);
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
  {$IFDEF OS2PC}
  S := KSes(4, Z(NameOf(Exe)), 0);
  If S < 0 Then
  Begin
    ShowMsg('Trop de sessions : fermez un programme.', Acc('D^emarrer'), MB_OK Or MB_WARNING);
    Exit;
  End;
  If RunDir <> '' Then GoDir(RunDir) Else GoDir(DirOf(Exe));
  RunDir := '';
  Dummy := KSes(12, S, 0);
  Rc := DosExecPgm(LongInt(@FailBuf), 64, 4, LongInt(@ArgBuf), 0, LongInt(@Res), Z(Cmd));
  GoDir(WorkDir);
  If Rc <> 0 Then
  Begin
    Dummy := KSes(12, -1, 0);
    Dummy := KSes(17, S, 0);
    ShowMsg(Acc('Impossible de lancer ') + Exe + ' (erreur ' + IStr(Rc) + ').', Acc('D^emarrer'), MB_OK Or MB_ERROR);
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
  Dummy := WinStartTimer(Hab, Client, 8, 500);
  {$ENDIF}
  StatusMsg := Acc('Ex^ecution de ') + NameOf(Exe) + ' (' + CurPlat + Acc(', session OS/2 en fen^xtre)');
  RedrawStatus;
End;

Procedure RunWeb(P : LongInt); Forward;
Procedure KestrelStart(P : LongInt); Forward;
Function FirstFile(D, N : String) : String; Forward;

Procedure RunStartup;
Var P : LongInt; E : String;
Begin
  If WebRunProj >= 0 Then
  Begin
    P := WebRunProj;
    WebRunProj := -1;
    RunWeb(P);
    Exit;
  End;
  P := StartupProject;
  If P < 0 Then
  Begin
    ShowMsg(Acc('Aucun projet ex^ecutable dans la solution : choisissez un projet de d^emarrage ') +
            Acc('(clic droit sur un projet, D^efinir comme projet de d^emarrage).'), Acc('D^emarrer'), MB_OK Or MB_INFORMATION);
    Exit;
  End;
  E := OutFileOf(P);
  If Not FileExists(E) Then
  Begin
    ShowMsg(Acc('Le programme n''a pas ^et^e g^en^er^e : ') + E, Acc('D^emarrer'), MB_OK Or MB_ERROR);
    Exit;
  End;
  RunDir := '';
  If (UpStr(Prj^[P].Sdk) = 'MICROSOFT.NET.SDK.WEB') And (TargetOf(CurPlat) = TG_OS2) Then RunDir := Prj^[P].Dir;
  RunExe(E);
  KestrelStart(P);
End;

{ ==================================================================== }
{ Kestrel : projet ASP.NET Core (Zero C#, cible OS/2)                   }
{ ==================================================================== }
{ Comme dotnet run et Visual Studio : Demarrer sur un projet du SDK
  Microsoft.NET.Sdk.Web genere pour OS/2 lance le programme (son serveur
  Kestrel, ecrit dans la bibliotheque de Zero C#, ecoute lui-meme : voir
  l'en-tete de CSC.PAS, 12), puis ouvre le Navigateur Web sur l'adresse
  applicationUrl du premier profil de Properties\launchSettings.json qui
  a "launchBrowser": true (sans ce fichier : http://localhost:5000).
  L'ouverture attend 4 secondes (minuterie 9), le temps que le serveur
  ecoute ; elle n'a pas lieu si le programme est deja termine. localhost,
  *, + et 0.0.0.0 deviennent 127.0.0.1 pour le navigateur. }
Var
  KestrelUrl : String;

Function KestrelLaunchUrl(P : LongInt) : String;
Var F : Text; S, L, U, V : String; K : LongInt; Br, Fin : Boolean;
Begin
  KestrelLaunchUrl := '';
  U := ''; Br := False; Fin := False;
  Assign(F, HostPath(Prj^[P].Dir + 'Properties\launchSettings.json'));
  {$I-} Reset(F); {$I+}
  If IOResult <> 0 Then
  Begin
    Br := True;
    U := 'http://localhost:5000';
  End
  Else
  Begin
    While Not Eof(F) And Not Fin Do
    Begin
      ReadLn(F, S);
      L := LoStr(S);
      If Pos('"launchbrowser"', L) > 0 Then Br := Pos('true', L) > 0;
      If Pos('"applicationurl"', L) > 0 Then
      Begin
        K := Pos('"applicationurl"', L);
        S := Copy(S, K + 16, 255);
        K := Pos('"', S); S := Copy(S, K + 1, 255);
        K := Pos('"', S); If K > 0 Then S := Copy(S, 1, K - 1);
        V := '';
        While S <> '' Do
        Begin
          K := Pos(';', S);
          If K = 0 Then Begin L := S; S := ''; End
          Else Begin L := Copy(S, 1, K - 1); S := Copy(S, K + 1, 255); End;
          If (V = '') And (LoStr(Copy(L, 1, 7)) = 'http://') Then V := L;
        End;
        If V <> '' Then U := V;
      End;
      { fin du premier profil qui ouvre le navigateur }
      If Br And (U <> '') Then Fin := True;
    End;
    Close(F);
  End;
  If Not Br Or (U = '') Then Exit;
  { hote : localhost, *, +, 0.0.0.0 -> 127.0.0.1 }
  K := Pos('://', U);
  S := Copy(U, K + 3, 255);
  K := Pos(':', S); If K = 0 Then K := Pos('/', S);
  If K = 0 Then K := Length(S) + 1;
  L := LoStr(Copy(S, 1, K - 1));
  If (L = 'localhost') Or (L = '*') Or (L = '+') Or (L = '0.0.0.0') Or (L = '[::]') Then
    U := 'http://127.0.0.1' + Copy(S, K, 255);
  If U[Length(U)] <> '/' Then U := U + '/';
  KestrelLaunchUrl := U;
End;

Procedure KestrelStart(P : LongInt);
Begin
  KestrelUrl := '';
  If (P < 0) Or (UpStr(Prj^[P].Sdk) <> 'MICROSOFT.NET.SDK.WEB') Or (TargetOf(CurPlat) <> TG_OS2) Or (RunSes < 0) Then Exit;
  KestrelUrl := KestrelLaunchUrl(P);
  If KestrelUrl = '' Then Exit;
  OutAdd(OS_BUILD, Acc('Serveur Kestrel : ouverture du Navigateur Web sur ') + KestrelUrl);
  Dummy := WinStartTimer(Hab, Client, 9, 4000);
End;

Procedure KestrelBrowser;
Var B : String; R : LongInt; Res : Array[0..1] Of LongInt;
Begin
  Dummy := WinStopTimer(Hab, Client, 9);
  If (KestrelUrl = '') Or (RunSes < 0) Then Exit;
  B := FirstFile(ExeDir, 'BROWSER.EXE');
  If Not FileExists(B) Then
  Begin
    StatusMsg := Acc('Navigateur Web introuvable : ') + B;
    RedrawStatus;
    Exit;
  End;
  {$IFDEF OS2PC}
  ArgBegin(B);
  ArgAdd(KestrelUrl);
  Res[0] := 0; Res[1] := 0;
  R := DosExecPgm(LongInt(@FailBuf), 64, 2, LongInt(@ArgBuf), 0, LongInt(@Res), Z(B));
  If R <> 0 Then ShowMsg(Acc('Impossible de lancer ') + B + ' (erreur ' + IStr(R) + ').', Acc('D^emarrer'), MB_OK Or MB_ERROR);
  {$ELSE}
  Res[0] := 0; R := 0;
  {$ENDIF}
  KestrelUrl := '';
End;


{ ==================================================================== }
{ Demarrer un site ASP.NET (demande 326)                                }
{ ==================================================================== }
{ Comme Visual Studio avec IIS Express : Demarrer (F5) ou Demarrer sans
  debogage (Ctrl+F5) sur un site ASP.NET Web Forms (projet C# dont les
  pages .aspx ont un Web.config) genere d'abord la solution (Zero C#
  verifie tout le site et produit bin\Debug\NOM.dll), puis :
    1. lance le Serveur Web d'OS2-Zero en mode express sur le dossier du
       site : WEBSRV /EXPRESS:<racine> /PORT:<port> (travail JK_WEB,
       asynchrone : la fenetre reste vivante ; les messages de WEBSRV vont
       dans la Sortie) ; le site sert les pages .aspx par le gestionnaire
       externe C:\ASPNET.EXE (Zero ASP.NET), charge seulement quand une
       page est demandee ;
    2. si WEBSRV rend 0, ouvre le Navigateur Web d'OS2-Zero sur
       http://127.0.0.1:<port>/<page de demarrage>.
  Racine du site : le dossier du Web.config qui contient le plus de pages
  du projet (boso : Sources\, TesteDLL etant ecarte). Page de demarrage :
  Default.aspx s'il existe, sinon la premiere page. Port : <IISUrl> ou
  <DevelopmentServerPort> du projet (proprietes Web de Visual Studio),
  sinon 8080. }

Const
  WEB_PORT = 8080;

Function WebFirstOf(D, Mask : String) : Boolean; Forward;

{ racine (dossier du Web.config, avec \) de la page F du projet P, ou '' }
Function WebRootOfFile(P : LongInt; F : String) : String;
Var D, Top : String;
Begin
  WebRootOfFile := '';
  D := DirOf(F);
  Top := UpStr(Prj^[P].Dir);
  While (D <> '') And (Length(D) >= Length(Top)) Do
  Begin
    If FileExists(D + 'Web.config') Then
    Begin
      WebRootOfFile := D;
      Exit;
    End;
    If UpStr(D) = Top Then Exit;
    D := DirOf(Copy(D, 1, Length(D) - 1));
  End;
End;

{ racine du site du projet P (le Web.config qui a le plus de pages) }
Function WebRootOf(P : LongInt) : String;
Var K, J, N, Best : LongInt; R : String;
    Roots : Array[0..7] Of String[120];
    Cnt : Array[0..7] Of LongInt;
Begin
  WebRootOf := '';
  If (P < 0) Or (P >= NPrj) Or Not Prj^[P].Loaded Or Not IsCsKind(Prj^[P].Kind) Then Exit;
  N := 0;
  For K := 0 To NItm - 1 Do
    If (Itm^[K].Proj = P) And (ExtOf(Itm^[K].Rel) = '.ASPX') Then
    Begin
      R := WebRootOfFile(P, JoinPath(Prj^[P].Dir, Itm^[K].Rel));
      If R = '' Then Continue;
      J := 0;
      While (J < N) And (UpStr(Roots[J]) <> UpStr(R)) Do Inc(J);
      If J = N Then
      Begin
        If N >= 8 Then Continue;
        Roots[N] := Copy(R, 1, 120);
        Cnt[N] := 0;
        Inc(N);
      End;
      Inc(Cnt[J]);
    End;
  If N = 0 Then
  Begin
    { site sans page dans le projet : Web.config a la racine du projet }
    If FileExists(Prj^[P].Dir + 'Web.config') And WebFirstOf(Prj^[P].Dir, '*.aspx') Then WebRootOf := Prj^[P].Dir;
    Exit;
  End;
  Best := 0;
  For J := 1 To N - 1 Do If Cnt[J] > Cnt[Best] Then Best := J;
  WebRootOf := Roots[Best];
End;

{ un fichier Mask existe-t-il dans D ? }
Function WebFirstOf(D, Mask : String) : Boolean;
Var Sr : SearchRec;
Begin
  FindFirst(HostPath(D + Mask), AnyFile - Directory, Sr);
  WebFirstOf := DosError = 0;
  {$IFNDEF OS2PC}
  FindClose(Sr);
  {$ENDIF}
End;

{ premier projet qui est un site ASP.NET (le projet de demarrage s'il en
  est un), ou -1 }
Function WebProject : LongInt;
Var K : LongInt;
Begin
  WebProject := -1;
  K := StartupProject;
  If (K >= 0) And (WebRootOf(K) <> '') Then
  Begin
    WebProject := K;
    Exit;
  End;
  For K := 0 To NPrj - 1 Do
    If Prj^[K].Loaded And IsCsKind(Prj^[K].Kind) And Not IsExeProj(K) And (WebRootOf(K) <> '') Then
    Begin
      WebProject := K;
      Exit;
    End;
End;

{ port du site : <IISUrl>http://localhost:NNNN/ ou <DevelopmentServerPort> }
Function WebPortOf(P : LongInt) : LongInt;
Var S, U : String; K, V, R : LongInt;
Begin
  WebPortOf := WEB_PORT;
  If Not ROpen(Prj^[P].Full) Then Exit;
  While RLine(S) Do
  Begin
    U := UpStr(S);
    K := Pos('<DEVELOPMENTSERVERPORT>', U);
    If K > 0 Then K := K + 23
    Else
    Begin
      K := Pos('<IISURL>', U);
      If K > 0 Then
      Begin
        K := Pos('://', U);
        If K > 0 Then
        Begin
          While (K <= Length(U)) And (U[K] <> ':') Do Inc(K);
          Inc(K, 3);
          While (K <= Length(U)) And (U[K] <> ':') And (U[K] <> '/') And (U[K] <> '<') Do Inc(K);
          If (K <= Length(U)) And (U[K] = ':') Then Inc(K) Else K := 0;
        End;
      End;
    End;
    If K > 0 Then
    Begin
      V := 0; R := 0;
      While (K <= Length(U)) And (U[K] In ['0'..'9']) And (V < 65536) Do
      Begin
        V := V * 10 + Ord(U[K]) - 48;
        Inc(K); Inc(R);
      End;
      If (R > 0) And (V > 0) And (V < 65536) Then WebPortOf := V;
      Break;
    End;
  End;
  RClose;
End;

{ page de demarrage relative a la racine (avec /) }
Function WebStartPage(P : LongInt; Root : String) : String;
Var K : LongInt; F, S : String;
Begin
  WebStartPage := '';
  If FileExists(Root + 'Default.aspx') Then
  Begin
    WebStartPage := 'Default.aspx';
    Exit;
  End;
  For K := 0 To NItm - 1 Do
    If (Itm^[K].Proj = P) And (ExtOf(Itm^[K].Rel) = '.ASPX') Then
    Begin
      F := JoinPath(Prj^[P].Dir, Itm^[K].Rel);
      If UpStr(Copy(F, 1, Length(Root))) = UpStr(Root) Then
      Begin
        S := Copy(F, Length(Root) + 1, 255);
        For K := 1 To Length(S) Do If S[K] = '\' Then S[K] := '/';
        WebStartPage := S;
        Exit;
      End;
    End;
End;

Var
  WebUrl : String;

Function WebSrvPath : String;
Begin
  WebSrvPath := FirstFile(ExeDir, 'WEBSRV.EXE');
End;

{ lancer WEBSRV /EXPRESS pour le site du projet P (apres la generation) }
Procedure RunWeb(P : LongInt);
Var Root : String; Port : LongInt;
Begin
  Root := WebRootOf(P);
  If Root = '' Then Exit;
  If Not FileExists(WebSrvPath) Then
  Begin
    ShowMsg(Acc('Serveur Web introuvable : ') + WebSrvPath, Acc('D^emarrer'), MB_OK Or MB_ERROR);
    Exit;
  End;
  Port := WebPortOf(P);
  WebUrl := 'http://127.0.0.1:' + IStr(Port) + '/' + WebStartPage(P, Root);
  OutAdd(OS_BUILD, Acc('D^emarrage du site ') + Prj^[P].Name + ' : Serveur Web (' + Root + ', port ' + IStr(Port) + ')');
  If Length(Root) > 3 Then Root := Copy(Root, 1, Length(Root) - 1);
  JobAdd(JK_WEB, P, 0, Root, '/EXPRESS:' + Root + ' /PORT:' + IStr(Port));
  JobsRun;
End;

Function StartWebJob(J : LongInt) : Boolean;
Begin
  StartWebJob := False;
  ArgBegin(WebSrvPath);
  ArgAdd(Jobs[J].Text);
  OutAdd(OS_BUILD, '> WEBSRV ' + Jobs[J].Text);
  StatusMsg := Acc('D^emarrage du Serveur Web...');
  RedrawStatus;
  If Not JobLaunch(WebSrvPath, Jobs[J].Dir) Then
  Begin
    OutAdd(OS_BUILD, 'Impossible de lancer ' + WebSrvPath);
    Exit;
  End;
  StartWebJob := True;
End;

Procedure WebAfter(J, Code : LongInt);
Var S, B : String; Res : Array[0..1] Of LongInt; R : LongInt;
Begin
  If ROpen(JobOutN) Then
  Begin
    While RLine(S) Do
    Begin
      S := StripAnsi(S);
      If Trim(S) <> '' Then OutAdd(OS_BUILD, S);
    End;
    RClose;
  End;
  If Code <> 0 Then
  Begin
    StatusMsg := Acc('Le Serveur Web n''a pas d^emarr^e le site');
    ShowMsg(Acc('Le Serveur Web n''a pas pu d^emarrer le site (code ') + IStr(Code) + Acc(') : voir la fen^xtre Sortie.'),
            Acc('D^emarrer'), MB_OK Or MB_ERROR);
    Exit;
  End;
  B := FirstFile(ExeDir, 'BROWSER.EXE');
  OutAdd(OS_BUILD, Acc('Site d^emarr^e : ') + WebUrl);
  If Not FileExists(B) Then
  Begin
    ShowMsg(Acc('Navigateur Web introuvable : ') + B + #10 + WebUrl, Acc('D^emarrer'), MB_OK Or MB_WARNING);
    Exit;
  End;
  {$IFDEF OS2PC}
  ArgBegin(B);
  ArgAdd(WebUrl);
  Res[0] := 0; Res[1] := 0;
  R := DosExecPgm(LongInt(@FailBuf), 64, 2, LongInt(@ArgBuf), 0, LongInt(@Res), Z(B));
  If R <> 0 Then ShowMsg(Acc('Impossible de lancer ') + B + ' (erreur ' + IStr(R) + ').', Acc('D^emarrer'), MB_OK Or MB_ERROR);
  {$ELSE}
  Res[0] := 0; R := 0;
  {$ENDIF}
  StatusMsg := Acc('Site d^emarr^e : ') + WebUrl;
  RedrawStatus;
End;

{ Ctrl+F5 / F5 : generer le projet de demarrage (et ses dependances) puis
  l'executer }
Procedure StartRun(Debug : Boolean);
Var P : LongInt;
Begin
  If RunSes >= 0 Then
  Begin
    StatusMsg := Acc('Le programme est d^ej^a en cours d''ex^ecution.');
    RedrawStatus;
    Exit;
  End;
  If Not CanBuild Then Exit;
  P := StartupProject;
  { site ASP.NET : generer puis Serveur Web + Navigateur (demande 326) }
  If ((P < 0) Or Not IsExeProj(P)) And (WebProject >= 0) Then
  Begin
    WebRunProj := WebProject;
    PendRun := True;
    BuildStart(0, -1);
    Exit;
  End;
  If (P < 0) And HasLibProj Then
  Begin
    { comme Visual Studio : une bibliotheque ne demarre pas ; proposer
      de generer la solution (les erreurs vont dans la Liste d'erreurs) }
    LClr;
    LAdd(Acc('Un projet dont le type de sortie est Biblioth^gque de classes ne peut pas ^xtre d^emarr^e directement.') + #10#10);
    LAdd(Acc('Pour l''ex^ecuter, ajoutez ^a la solution un projet ex^ecutable (application console) qui r^ef^erence ') +
         Acc('la biblioth^gque, et d^efinissez-le comme projet de d^emarrage.') + #10#10);
    LAdd(Acc('G^en^erer la solution maintenant ?'));
    If LMsgBox(Acc('D^emarrer'), MB_YESNO Or MB_INFORMATION) = MBID_YES Then BuildStart(0, -1);
    Exit;
  End;
  If P < 0 Then
  Begin
    RunStartup;
    Exit;
  End;
  If Debug Then OutAdd(OS_BUILD, PRODUCT + Acc(' n''a pas de d^ebogueur : D^emarrer (F5) ex^ecute le programme sans d^ebogage.'));
  PendRun := True;
  BuildStart(0, P);
End;

{ ==================================================================== }
{ Git (C:\GIT.EXE en asynchrone)                                        }
{ ==================================================================== }

Var
  CurBranchSel : String;               { branche choisie dans la boite Branches }
  CloneDest : String;                  { repertoire du dernier clonage }
  GitUntracked : Boolean;

Procedure BranchesDlg; Forward;

Function GitReady(Need : Boolean) : Boolean;
Begin
  GitReady := False;
  If Not FileExists(GitPath) Then
  Begin
    ShowMsg(Acc('GIT.EXE est introuvable : ') + GitPath + Acc('. Indiquez son chemin dans Outils, Options.'), 'Git',
            MB_OK Or MB_ERROR);
    Exit;
  End;
  If Need And Not GitIsRepo Then
  Begin
    If SolKind = SK_NONE Then
      ShowMsg(Acc('Ouvrez d''abord une solution ou un dossier.'), 'Git', MB_OK Or MB_INFORMATION)
    Else
      ShowMsg(Acc('Ce dossier n''est pas un d^ep^ot Git (') + SlnDir + Acc('). Git, Cr^eer un d^ep^ot Git... ') +
              Acc('en cr^ee un.'), 'Git', MB_OK Or MB_INFORMATION);
    Exit;
  End;
  GitReady := True;
End;

{ ajouter une commande git a la file ; Dir : repertoire de travail }
Procedure GitJobIn(Dir, Args : String; After : LongInt);
Begin
  JobAdd(JK_GIT, 0, After, Dir, Args);
  If After <> GA_STATUS Then ShowOutput(OS_GIT);
  JobsRun;
End;

Procedure GitJob(Args : String; After : LongInt);
Begin
  GitJobIn(GitRoot, Args, After);
End;

{ "chemin" relatif au depot, entre guillemets }
Function GQ(Full : String) : String;
Begin
  GQ := '"' + GitRel(Full) + '"';
End;

{ etat des fichiers (git status --porcelain -b) : marques de l'Explorateur }
Procedure GitRefresh;
Var K : LongInt;
Begin
  If Not GitIsRepo Then
  Begin
    NGc := 0;
    BuildRows;
    Exit;
  End;
  If Not FileExists(GitPath) Then
  Begin
    GitBranch := ReadHeadBranch(GitRoot);
    Exit;
  End;
  { une demande d'etat deja en attente suffit }
  For K := JobCur To NJob - 1 Do
    If (Jobs[K].Kind = JK_GIT) And (Jobs[K].After = GA_STATUS) Then Exit;
  JobAdd(JK_GIT, 0, GA_STATUS, GitRoot, 'status --porcelain -b');
  JobsRun;
End;

{ fichier de l'element choisi (Explorateur, Modifications Git) ou du
  document actif ; Staged : ligne "indexee" de Modifications Git }
Function GitSelFile(Var Staged : Boolean) : String;
Var Kind, Idx : LongInt;
Begin
  GitSelFile := '';
  Staged := False;
  If (Focus = FP_RIGHT) And (RightTab = RT_GIT) Then
  Begin
    Kind := GitRow(GSel, Idx);
    If Kind >= 2 Then
    Begin
      Staged := Kind = 2;
      GitSelFile := JoinPath(GitRoot, BackSl(Gc^[Idx].Path));
    End;
    Exit;
  End;
  If (Focus = FP_RIGHT) And (RightTab = RT_EXPL) And (RowSel >= 0) And (RowSel < NRows) Then
  Begin
    Case Rows^[RowSel].Kind Of
      RW_FILE, RW_SOLITEM : GitSelFile := ItemFull(Rows^[RowSel].Ref);
      RW_PROJ : GitSelFile := Prj^[Rows^[RowSel].Ref].Full;
      RW_FE : GitSelFile := Copy(Rows^[RowSel].Key, 2, 255);
      RW_SOL : If SolKind <> SK_FOLDER Then GitSelFile := SlnPath;
    End;
    Exit;
  End;
  If (ActDoc >= 0) And (Wins[ActDoc].FileName <> '') Then GitSelFile := Wins[ActDoc].FileName;
End;

{ ecrire le message de validation (UTF-8) }
Function WriteMsgFile(Msg : String) : String;
Var N : String;
Begin
  N := WorkDir + 'DEVMSG.TXT';
  WriteMsgFile := '';
  If WriteTextFile(N, C850ToU8(Msg), False) Then WriteMsgFile := N;
End;

{ options d'identite si le depot n'en a pas (git refuserait de valider) }
Function GitIdent : String;
Var U, M : String;
Begin
  GitIdent := '';
  If RepoHasIdentity(GitRoot) Then Exit;
  U := GitUser; M := GitMail;
  If U = '' Then U := 'Utilisateur OS2-Zero';
  If M = '' Then M := 'utilisateur@os2-zero.local';
  GitIdent := '-c "user.name=' + C850ToU8(U) + '" -c "user.email=' + M + '" ';
End;

Procedure GitCommit(Msg : String; All : Boolean);
Var F : String;
Begin
  If Not GitReady(True) Then Exit;
  If Trim(Msg) = '' Then
  Begin
    ShowMsg(Acc('Entrez un message de validation.'), 'Git', MB_OK Or MB_INFORMATION);
    Exit;
  End;
  If Not SaveAll Then ;
  F := WriteMsgFile(Msg);
  If F = '' Then
  Begin
    ShowMsg(Acc('Impossible d''^ecrire le message dans ') + WorkDir, 'Git', MB_OK Or MB_ERROR);
    Exit;
  End;
  If All Then JobAdd(JK_GIT, 0, GA_SHOWOUT, GitRoot, 'add -A');
  GitJob(GitIdent + 'commit -F "' + F + '"', GA_SHOWOUT);
  GitRefresh;
End;

Procedure GitInit;
Var D : String;
Begin
  If Not GitReady(False) Then Exit;
  If (SolKind = SK_NONE) Then
  Begin
    ShowMsg(Acc('Ouvrez d''abord une solution ou un dossier.'), 'Git', MB_OK Or MB_INFORMATION);
    Exit;
  End;
  If GitIsRepo Then
  Begin
    ShowMsg(Acc('La solution est d^ej^a dans le d^ep^ot Git ') + GitRoot, 'Git', MB_OK Or MB_INFORMATION);
    Exit;
  End;
  D := SlnDir;
  If Not FileExists(D + '.gitignore') Then
    If WriteTextFile(D + '.gitignore', '# Fichiers produits (Vitrine Studio, Visual Studio)' + #10 +
       '# (en minuscules et en majuscules : le CD d''OS2-Zero rend les noms en majuscules)' + #10 +
       'bin/' + #10 + 'BIN/' + #10 + 'obj/' + #10 + 'OBJ/' + #10 + 'Debug/' + #10 + 'DEBUG/' + #10 +
       'Release/' + #10 + 'RELEASE/' + #10 + 'x64/' + #10 + 'X64/' + #10 + '.vs/' + #10 + '.VS/' + #10 +
       '*.user' + #10 + '*.USER' + #10 + 'DEVRUN.CMD' + #10 + 'DEVMSG.TXT', False) Then ;
  GitJobIn(D, 'init', GA_INIT);
End;

{ premiere solution d'un repertoire (ou d'un de ses sous-repertoires) }
Function FindSlnIn(D : String) : String;
Var SR : SearchRec; Sub : Array[0..15] Of String[100]; N, K : LongInt; R : String;
Begin
  FindSlnIn := '';
  D := AddSl(D);
  FindFirst(D + '*.SLN', AnyFile, SR);
  If DosError = 0 Then
  Begin
    FindSlnIn := D + SR.Name;
    Exit;
  End;
  N := 0;
  FindFirst(D + '*.*', Directory, SR);
  While (DosError = 0) And (N < 16) Do
  Begin
    If ((SR.Attr And Directory) <> 0) And (SR.Name <> '.') And (SR.Name <> '..') And (UpStr(SR.Name) <> '.GIT') Then
    Begin
      Sub[N] := SR.Name;
      Inc(N);
    End;
    FindNext(SR);
  End;
  For K := 0 To N - 1 Do
  Begin
    FindFirst(D + Sub[K] + '\*.SLN', AnyFile, SR);
    If DosError = 0 Then
    Begin
      R := D + Sub[K] + '\' + SR.Name;
      FindSlnIn := R;
      Exit;
    End;
  End;
End;

Function RenameFile(A, B : String) : Boolean;
Var F : File;
Begin
  Assign(F, HostPath(A));
  {$I-} Rename(F, HostPath(B)); {$I+}
  RenameFile := IOResult = 0;
End;

{ fin d'une commande git }
Procedure GitAfter(J, Code : LongInt);
Var S, T, F : String; A, W, K : LongInt;
Begin
  A := Jobs[J].After;
  If A = GA_STATUS Then
  Begin
    NGc := 0;
    If (Code = 0) And ROpen(JobOutN) Then
    Begin
      While RLine(S) Do
        If ParseStatusLine(S) Then ;
      RClose;
    End
    Else GitBranch := ReadHeadBranch(GitRoot);
    BuildRows;
    Redraw;
    Exit;
  End;
  If A = GA_BRANCHES Then
  Begin
    NBranch := 0;
    If ROpen(JobOutN) Then
    Begin
      While RLine(S) Do
      Begin
        S := TrimR(StripAnsi(S));
        If Length(S) < 3 Then Continue;
        If Pos(' -> ', S) > 0 Then Continue;
        If NBranch < MAXBR Then
        Begin
          Branches[NBranch] := Copy(S, 1, 80);
          Inc(NBranch);
        End;
      End;
      RClose;
    End;
    If Code <> 0 Then
    Begin
      OutAdd(OS_GIT, Acc('git branch a ^echou^e (code ') + IStr(Code) + ')');
      ShowOutput(OS_GIT);
      Exit;
    End;
    BranchesDlg;
    Exit;
  End;
  If (A = GA_LOG) Or (A = GA_DIFF) Then
  Begin
    If Code <> 0 Then
    Begin
      OutAdd(OS_GIT, Acc('git a ^echou^e (code ') + IStr(Code) + ')');
      ShowOutput(OS_GIT);
      Exit;
    End;
    If FileSizeOf(JobOutN) = 0 Then
    Begin
      If A = GA_DIFF Then StatusMsg := Acc('Aucune diff^erence') Else StatusMsg := Acc('Aucune validation');
      RedrawStatus;
      Exit;
    End;
    If A = GA_LOG Then W := ViewFile(DiffTitle, JobOutN, LG_LOG) Else W := ViewFile(DiffTitle, JobOutN, LG_DIFF);
    Exit;
  End;
  { sortie dans la Sortie (Git) }
  If ROpen(JobOutN) Then
  Begin
    While RLine(S) Do
    Begin
      S := StripAnsi(S);
      If HasUtf8(S) Then S := U8To850(S) Else S := Lat1To850(S);
      OutAdd(OS_GIT, S);
    End;
    RClose;
  End;
  If Code <> 0 Then
  Begin
    T := Acc('git a ^echou^e (code ') + IStr(Code) + ')';
    If Code = 128 Then T := T + Acc(' : d^ep^ot, branche ou chemin introuvable, ou identification refus^ee');
    OutAdd(OS_GIT, T);
    StatusMsg := T;
    ShowOutput(OS_GIT);
    { les validations suivantes de la file n'ont plus de sens }
    For K := JobCur To NJob - 1 Do
      If (Jobs[K].Kind = JK_GIT) And (Jobs[K].After <> GA_STATUS) Then Jobs[K].Kind := JK_HEADER;
    For K := JobCur To NJob - 1 Do
      If Jobs[K].Kind = JK_HEADER Then Jobs[K].Text := Acc('(commande git suivante ignor^ee)');
  End
  Else If A <> GA_NONE Then StatusMsg := Acc('git : termin^e');
  Case A Of
    GA_INIT :
      If Code = 0 Then
      Begin
        GitDetect;
        StatusMsg := Acc('D^ep^ot Git cr^e^e : ') + GitRoot;
        GitRefresh;
        RightTab := RT_GIT;
      End;
    GA_CLONE :
      If Code = 0 Then
      Begin
        F := '';
        { premiere solution du depot clone (racine, puis un niveau) }
        F := FindSlnIn(CloneDest);
        If F <> '' Then
        Begin
          If OpenSolution(F) Then ;
        End
        Else If OpenFolder(CloneDest) Then ;
      End;
    GA_RELOAD, GA_REVERT :
      Begin
        If (SolKind = SK_SLN) Or (SolKind = SK_SLNX) Or (SolKind = SK_TEMP) Then ReloadSolution;
        RefreshAllDocs;
        GitDetect;
        GitRefresh;
      End;
    GA_SHOWOUT : GitRefresh;
    GA_DLOAD, GA_DPULL : DlAfter(J, Code);
  End;
  Redraw;
End;

Procedure GitStatusDone;
Begin
End;


Procedure GitStage(Un : Boolean);
Var F : String; St : Boolean;
Begin
  If Not GitReady(True) Then Exit;
  F := GitSelFile(St);
  If F = '' Then
  Begin
    StatusMsg := Acc('Choisissez un fichier (Explorateur ou Modifications Git)');
    RedrawStatus;
    Exit;
  End;
  If Un Then GitJob('restore --staged -- ' + GQ(F), GA_SHOWOUT)
  Else GitJob('add -- ' + GQ(F), GA_SHOWOUT);
End;

Procedure GitUndoFile;
Var F : String; St : Boolean; W : LongInt;
Begin
  If Not GitReady(True) Then Exit;
  F := GitSelFile(St);
  If F = '' Then Exit;
  If GitStateOf(F) = '?' Then
  Begin
    ShowMsg(NameOf(F) + Acc(' n''est pas suivi par Git : rien ^a annuler.'), 'Git', MB_OK Or MB_INFORMATION);
    Exit;
  End;
  If AskYesNo(Acc('Annuler les modifications de ') + NameOf(F) + Acc(' ? Le fichier reprend sa version valid^ee.'),
              'Git', MB_YESNO Or MB_QUERY) <> MBID_YES Then Exit;
  W := FindDoc(F);
  If W >= 0 Then Wins[W].Modified := False;
  GitJob('checkout -- ' + GQ(F), GA_REVERT);
End;

Procedure GitDiffSel;
Var F : String; St : Boolean;
Begin
  If Not GitReady(True) Then Exit;
  F := GitSelFile(St);
  If F = '' Then Exit;
  If GitStateOf(F) = '?' Then
  Begin
    ShowMsg(NameOf(F) + Acc(' n''est pas encore suivi par Git (fichier nouveau) : indexez-le pour le comparer.'),
            'Git', MB_OK Or MB_INFORMATION);
    Exit;
  End;
  If (ActDoc >= 0) And (FindDoc(F) = ActDoc) And Wins[ActDoc].Modified Then
    If SaveDoc(ActDoc) Then ;
  If St Then
  Begin
    DiffTitle := NameOf(F) + Acc(' (index^e, diff)');
    GitJob('diff --cached -- ' + GQ(F), GA_DIFF);
  End
  Else
  Begin
    DiffTitle := NameOf(F) + ' (diff)';
    GitJob('diff -- ' + GQ(F), GA_DIFF);
  End;
End;

Procedure GitHistory(OneFile : Boolean);
Var F, A : String; St : Boolean;
Begin
  If Not GitReady(True) Then Exit;
  A := 'log --date=short "--format=%h  %ad  %an  %s" -n 200';
  If OneFile Then
  Begin
    F := GitSelFile(St);
    If F = '' Then Exit;
    DiffTitle := Acc('Historique : ') + NameOf(F);
    A := A + ' -- ' + GQ(F);
  End
  Else DiffTitle := Acc('Historique : ') + GitBranch;
  GitJob(A, GA_LOG);
End;

{ ==================================================================== }
{ Explorateur de solutions : commandes sur les elements                 }
{ ==================================================================== }

Function RowKind : LongInt;
Begin
  If (RowSel >= 0) And (RowSel < NRows) Then RowKind := Rows^[RowSel].Kind Else RowKind := 0;
End;

Function RowRef : LongInt;
Begin
  If (RowSel >= 0) And (RowSel < NRows) Then RowRef := Rows^[RowSel].Ref Else RowRef := -1;
End;

{ apres une modification du modele : enregistrer puis relire }
Procedure ModelDone(Ok : Boolean; What : String);
Begin
  If Not Ok Then
  Begin
    ShowMsg(What + ' : ' + EditErr, PRODUCT, MB_OK Or MB_ERROR);
    ReloadSolution;
    Exit;
  End;
  If Not SaveModel Then ShowMsg(Acc('Enregistrement : ') + EditErr, PRODUCT, MB_OK Or MB_ERROR);
  ReloadSolution;
  StatusMsg := What;
End;

Function CanModel : Boolean;
Begin
  CanModel := False;
  If (SolKind = SK_NONE) Or (SolKind = SK_FOLDER) Then
  Begin
    ShowMsg(Acc('Ouvrez d''abord une solution (Fichier, Ouvrir, Projet/Solution).'), PRODUCT, MB_OK Or MB_INFORMATION);
    Exit;
  End;
  If BuildActive Then
  Begin
    StatusMsg := Acc('G^en^eration en cours : attendez la fin.');
    RedrawStatus;
    Exit;
  End;
  CanModel := True;
End;

{ ouvrir l'element de la ligne R (double-clic, Entree) }
Procedure OpenRow(R : LongInt);
Var N : String;
Begin
  If (R < 0) Or (R >= NRows) Then Exit;
  N := '';
  Case Rows^[R].Kind Of
    RW_FILE, RW_SOLITEM : N := ItemFull(Rows^[R].Ref);
    RW_FE : If Rows^[R].Ref = 1 Then N := Copy(Rows^[R].Key, 2, 255);
    RW_PROJ : If Not Rows^[R].Kids Then N := Prj^[Rows^[R].Ref].Full;
  End;
  If N <> '' Then
  Begin
    If OpenDoc(N, False) >= 0 Then ;
    Exit;
  End;
  If Rows^[R].Kids Then
  Begin
    SetExp(Rows^[R].Key, Not IsExp(Rows^[R].Key));
    BuildRows;
    RedrawRight;
  End;
End;

{ repertoire relatif (dans le projet) du dossier choisi : "Modeles\" }
Function SelFolderRel(P : LongInt) : String;
Var R, K : LongInt; S : String;
Begin
  SelFolderRel := '';
  R := RowSel;
  If (R < 0) Or (R >= NRows) Then Exit;
  If Rows^[R].Kind = RW_PFOLDER Then
  Begin
    K := Rows^[R].Ref;
    S := PN^[K].Key;
    If (S <> '') And (S[Length(S)] <> '\') Then S := S + '\';
    SelFolderRel := S;
  End
  Else If Rows^[R].Kind = RW_FILE Then
    SelFolderRel := DirOf(Itm^[Rows^[R].Ref].Rel);
End;

Function CopyFileTo(Src, Dst : String) : Boolean;
Var A, B : File; Buf : Array[0..4095] Of Byte; N, M : LongInt;
Begin
  CopyFileTo := False;
  Assign(A, HostPath(Src));
  {$I-} Reset(A, 1); {$I+}
  If IOResult <> 0 Then Exit;
  Assign(B, HostPath(Dst));
  {$I-} Rewrite(B, 1); {$I+}
  If IOResult <> 0 Then
  Begin
    Close(A);
    Exit;
  End;
  Repeat
    BlockRead(A, Buf, SizeOf(Buf), N);
    If N > 0 Then BlockWrite(B, Buf, N, M);
  Until N = 0;
  Close(A);
  Close(B);
  CopyFileTo := IOResult = 0;
End;

{ ajouter un fichier existant (copie dans le projet s'il est ailleurs) }
Procedure AddExistingFile(P : LongInt; F : String);
Var Rel, Dst : String;
Begin
  If Not CanModel Then Exit;
  F := NormPath(F);
  If P < 0 Then Exit;
  If Prj^[P].Kind = PK_FOLDER Then
  Begin
    ModelDone(SlnAddSolItem(P, RelPath(SlnDir, F)), Acc('^El^ement de solution ajout^e'));
    Exit;
  End;
  If Not StartsWithI(F, Prj^[P].Dir) Then
  Begin
    Dst := Prj^[P].Dir + SelFolderRel(P) + NameOf(F);
    If FileExists(Dst) Then
    Begin
      ShowMsg(Acc('Le fichier existe d^ej^a dans le projet : ') + Dst, PRODUCT, MB_OK Or MB_WARNING);
      Exit;
    End;
    If Not CopyFileTo(F, Dst) Then
    Begin
      ShowMsg(Acc('Copie impossible vers ') + Dst, PRODUCT, MB_OK Or MB_ERROR);
      Exit;
    End;
    F := Dst;
  End;
  Rel := RelPath(Prj^[P].Dir, F);
  ModelDone(ProjAddFile(P, Rel), Acc('Fichier ajout^e : ') + Rel);
  GitRefresh;
End;

{ creer un nouvel element du modele T, nomme N }
Procedure AddNewItem(P, T : LongInt; N : String);
Var Path, Rel, Ns : String; Ok : Boolean;
Begin
  If (P < 0) Or Not CanModel Then Exit;
  If ExtOf(N) = '' Then N := N + ItplExt(T);
  If Prj^[P].Kind = PK_FOLDER Then
  Begin
    Path := SlnDir + N;
    Rel := N;
  End
  Else
  Begin
    Rel := SelFolderRel(P) + N;
    Path := Prj^[P].Dir + Rel;
  End;
  If FileExists(Path) Then
  Begin
    ShowMsg(Acc('Le fichier existe d^ej^a : ') + Path, PRODUCT, MB_OK Or MB_WARNING);
    Exit;
  End;
  Ns := '';
  If Prj^[P].Kind <> PK_FOLDER Then
  Begin
    Ns := Prj^[P].RootNs;
    If Ns = '' Then Ns := Prj^[P].Name;
    If DirOf(Rel) <> '' Then Ns := Ns + '.' + Subst(NoTrail(DirOf(Rel)), '\', '.');
  End;
  If Not WriteNewItem(T, Path, Ns) Then
  Begin
    ShowMsg(Acc('Cr^eation impossible : ') + Path, PRODUCT, MB_OK Or MB_ERROR);
    Exit;
  End;
  If Prj^[P].Kind = PK_FOLDER Then Ok := SlnAddSolItem(P, Rel) Else Ok := ProjAddFile(P, Rel);
  ModelDone(Ok, Acc('^El^ement ajout^e : ') + Rel);
  If OpenDoc(Path, False) >= 0 Then ;
  GitRefresh;
End;

Procedure AddNewFolder(P : LongInt; N : String);
Var F, Rel : String;
Begin
  If (P < 0) Or Not CanModel Then Exit;
  N := Trim(N);
  If N = '' Then Exit;
  Rel := SelFolderRel(P) + N + '\';
  If Not MakeDirs(Prj^[P].Dir + Rel) Then
  Begin
    ShowMsg(Acc('Cr^eation impossible : ') + Prj^[P].Dir + Rel, PRODUCT, MB_OK Or MB_ERROR);
    Exit;
  End;
  If IsCsKind(Prj^[P].Kind) And (Prj^[P].Tf >= 0) And XmlParse(Prj^[P].Tf) Then
  Begin
    F := '<Folder Include="' + XmlEsc(U8(Rel)) + '" />';
    ModelDone(XAddItemLine(Prj^[P].Tf, 'Folder', F), Acc('Dossier cr^e^e : ') + Rel);
  End
  Else
  Begin
    StatusMsg := Acc('Dossier cr^e^e sur le disque : ') + Rel + Acc(' (ajoutez-y un ^el^ement)');
    RedrawStatus;
  End;
  SetExp('N' + Prj^[P].Guid + '|' + UpStr(NoTrail(Rel)), True);
End;

Procedure AddSlnFolder(N : String);
Var G, Par : String; R : LongInt;
Begin
  If Not CanModel Then Exit;
  If SolKind = SK_TEMP Then
  Begin
    ShowMsg(Acc('Enregistrez d''abord la solution (projet ouvert seul).'), PRODUCT, MB_OK Or MB_INFORMATION);
    Exit;
  End;
  N := Trim(N);
  If N = '' Then Exit;
  Par := '';
  R := RowSel;
  If (R >= 0) And (R < NRows) And (Rows^[R].Kind = RW_SFOLDER) Then Par := Prj^[Rows^[R].Ref].Guid;
  G := SlnAddFolder(N, Par);
  ModelDone(G <> '', Acc('Dossier de solution cr^e^e : ') + N);
  If G <> '' Then SetExp('F' + G, True);
End;

Procedure ExcludeRow(Del : Boolean);
Var R, K, W : LongInt; F : String; Ok : Boolean;
Begin
  If Not CanModel Then Exit;
  R := RowSel;
  If (R < 0) Or (R >= NRows) Then Exit;
  Case Rows^[R].Kind Of
    RW_FILE, RW_SOLITEM :
      Begin
        K := Rows^[R].Ref;
        F := ItemFull(K);
        If Del Then
        Begin
          If AskYesNo(Acc('''') + NameOf(F) + Acc(''' sera supprim^e d^efinitivement du disque. Continuer ?'),
                      PRODUCT, MB_YESNO Or MB_WARNING) <> MBID_YES Then Exit;
        End;
        W := FindDoc(F);
        If W >= 0 Then CloseDocNow(W);
        If Rows^[R].Kind = RW_SOLITEM Then Ok := SlnRemoveSolItem(K)
        Else If Del And Itm^[K].Implicit Then Ok := True
        Else Ok := ProjExclude(K);
        If Del And FileExists(F) Then If EraseFile(F) Then ;
        If Del Then ModelDone(Ok, Acc('Supprim^e : ') + NameOf(F))
        Else ModelDone(Ok, Acc('Exclu du projet : ') + NameOf(F));
        GitRefresh;
      End;
    RW_PROJ, RW_SFOLDER :
      Begin
        K := Rows^[R].Ref;
        If SolKind = SK_TEMP Then Exit;
        If AskYesNo(Acc('''') + Prj^[K].Name + Acc(''' sera retir^e de la solution (les fichiers restent sur le disque). ') +
                    'Continuer ?', PRODUCT, MB_YESNO Or MB_QUERY) <> MBID_YES Then Exit;
        ModelDone(SlnRemoveProject(K), Acc('Retir^e de la solution : ') + Prj^[K].Name);
      End;
    RW_REF :
      Begin
        K := Rows^[R].Ref;
        ModelDone(ProjRemoveRef(K), Acc('R^ef^erence retir^ee : ') + Refs^[K].Name);
      End;
  End;
End;

{ renommer l'element choisi en N }
Procedure RenameRow(N : String);
Var R, K, P, W : LongInt; F, Nf, Rel : String; Ok : Boolean;
Begin
  If Not CanModel Then Exit;
  N := Trim(N);
  R := RowSel;
  If (N = '') Or (R < 0) Or (R >= NRows) Then Exit;
  Case Rows^[R].Kind Of
    RW_FILE :
      Begin
        K := Rows^[R].Ref;
        P := Itm^[K].Proj;
        F := ItemFull(K);
        If ExtOf(N) = '' Then N := N + ExtOf(F);
        Rel := DirOf(Itm^[K].Rel) + N;
        Nf := Prj^[P].Dir + Rel;
        If FileExists(Nf) Then
        Begin
          ShowMsg(Acc('Le fichier existe d^ej^a : ') + Nf, PRODUCT, MB_OK Or MB_WARNING);
          Exit;
        End;
        W := FindDoc(F);
        If (W >= 0) And Wins[W].Modified Then If SaveDoc(W) Then ;
        If Not RenameFile(F, Nf) Then
        Begin
          ShowMsg(Acc('Impossible de renommer ') + F, PRODUCT, MB_OK Or MB_ERROR);
          Exit;
        End;
        If Itm^[K].Implicit Then Ok := True Else Ok := ProjRenameItem(K, Rel);
        If W >= 0 Then Wins[W].FileName := Nf;
        ModelDone(Ok, Acc('Renomm^e : ') + N);
        GitRefresh;
      End;
    RW_PROJ :
      Begin
        P := Rows^[R].Ref;
        If SolKind = SK_TEMP Then Exit;
        F := Prj^[P].Full;
        Nf := DirOf(F) + N + ExtOf(F);
        If UpStr(Nf) <> UpStr(F) Then
        Begin
          If FileExists(Nf) Then
          Begin
            ShowMsg(Acc('Le fichier existe d^ej^a : ') + Nf, PRODUCT, MB_OK Or MB_WARNING);
            Exit;
          End;
          If Not RenameFile(F, Nf) Then
          Begin
            ShowMsg(Acc('Impossible de renommer ') + F, PRODUCT, MB_OK Or MB_ERROR);
            Exit;
          End;
          If FileExists(F + '.filters') Then If RenameFile(F + '.filters', Nf + '.filters') Then ;
        End;
        Rel := DirOf(Prj^[P].Path) + NameOf(Nf);
        ModelDone(SlnRenameProject(P, N, Rel), Acc('Projet renomm^e : ') + N);
      End;
    RW_SFOLDER :
      Begin
        P := Rows^[R].Ref;
        ModelDone(SlnRenameProject(P, N, N), Acc('Dossier renomm^e : ') + N);
      End;
  End;
End;


Procedure SetStartup(P : LongInt);
Begin
  If (P < 0) Or (Prj^[P].Kind = PK_FOLDER) Then Exit;
  If Not IsExeProj(P) Then
  Begin
    ShowMsg(Acc('''') + Prj^[P].Name + Acc(''' ne produit pas d''ex^ecutable : il ne peut pas ^xtre d^emarr^e.'),
            PRODUCT, MB_OK Or MB_INFORMATION);
    Exit;
  End;
  StartProj := P;
  StartupSave;
  StatusMsg := Acc('Projet de d^emarrage : ') + Prj^[P].Name;
  Redraw;
End;

{ ajouter un projet existant a la solution }
Procedure AddExistingProject(F : String);
Var G, T, Par : String; R : LongInt;
Begin
  If Not CanModel Then Exit;
  If SolKind = SK_TEMP Then
  Begin
    ShowMsg(Acc('Enregistrez d''abord la solution.'), PRODUCT, MB_OK Or MB_INFORMATION);
    Exit;
  End;
  F := NormPath(F);
  If ProjByFile(F) >= 0 Then
  Begin
    ShowMsg(Acc('Ce projet est d^ej^a dans la solution.'), PRODUCT, MB_OK Or MB_INFORMATION);
    Exit;
  End;
  If KindOfFile(F) = PK_CPP Then T := G_CPP Else T := G_CSSDK;
  G := NewGuid;
  Par := '';
  R := RowSel;
  If (R >= 0) And (R < NRows) And (Rows^[R].Kind = RW_SFOLDER) Then Par := Prj^[Rows^[R].Ref].Guid;
  ModelDone(SlnAddProject(Disp(BaseOf(F)), RelPath(SlnDir, F), T, G, Par), Acc('Projet ajout^e : ') + NameOf(F));
  SetExp('P' + G, True);
End;

{ ==================================================================== }
{ Navigation : erreurs, sortie, definition                              }
{ ==================================================================== }

Procedure GoFileLine(F : String; L, C : LongInt);
Var W : LongInt;
Begin
  If F = '' Then Exit;
  W := OpenDoc(F, False);
  If W < 0 Then Exit;
  Activate(W);
  If L > 0 Then GotoLineCol(W, L, C);
  Focus := FP_DOC;
  Redraw;
End;

Procedure ErrGo(V : LongInt);
Var I : LongInt;
Begin
  I := ErrAt(V);
  If I < 0 Then Exit;
  ErrSel := V;
  StatusMsg := Errs^[I].Msg;
  If Errs^[I].FileN = '' Then
  Begin
    RedrawBottom;
    RedrawStatus;
    Exit;
  End;
  GoFileLine(Errs^[I].FileN, Errs^[I].Line, Errs^[I].Col);
  StatusMsg := Errs^[I].Code + ' ' + Errs^[I].Msg;
  RedrawStatus;
End;

{ F8 / Maj+F8 }
Procedure NextErr(D : LongInt);
Var N : LongInt;
Begin
  N := ErrVisCount;
  If N = 0 Then
  Begin
    StatusMsg := Acc('Aucune erreur dans la liste');
    RedrawStatus;
    Exit;
  End;
  If ErrSel < 0 Then
  Begin
    If D > 0 Then ErrSel := 0 Else ErrSel := N - 1;
  End
  Else ErrSel := ((ErrSel + D) Mod N + N) Mod N;
  If ErrSel < ErrTop Then ErrTop := ErrSel;
  If ErrSel >= ErrTop + BRows Then ErrTop := ErrSel - BRows + 1;
  BottomTab := BT_ERR;
  ShowBottom := True;
  ErrGo(ErrSel);
End;

{ ligne de la Sortie "n>FICHIER(l,c): ..." : aller au fichier }
Procedure OutGo(I : LongInt);
Var S : String; D : TDiag; K : LongInt;
Begin
  If (I < 0) Or (I >= NOut[OutSrc]) Then Exit;
  S := Outs[OutSrc]^[I];
  K := Pos('>', S);
  If (K > 1) And (K <= 4) And IsDigit(S[1]) Then S := Copy(S, K + 1, 255);
  If ParseDiag(S, D) And (D.FileN <> '') Then GoFileLine(D.FileN, D.Line, D.Col);
End;

{ --- recherche dans les fichiers de la solution --- }

Var SolFiles : Array[0..255] Of String[160];
  NSolFiles : LongInt;

Procedure SolFileAdd(F : String);
Var K : LongInt;
Begin
  F := NormPath(F);
  For K := 0 To NSolFiles - 1 Do If UpStr(SolFiles[K]) = UpStr(F) Then Exit;
  If NSolFiles < 256 Then
  Begin
    SolFiles[NSolFiles] := F;
    Inc(NSolFiles);
  End;
End;

Procedure CollectSolFiles(CodeOnly : Boolean);
Var K : LongInt; E : String;
Begin
  NSolFiles := 0;
  If SolKind = SK_FOLDER Then Exit;
  For K := 0 To NItm - 1 Do
  Begin
    If Itm^[K].Kind = IK_FOLDER Then Continue;
    E := ExtOf(Itm^[K].Rel);
    If CodeOnly And (E <> '.CS') And (E <> '.CPP') And (E <> '.H') And (E <> '.HPP') And (E <> '.C') Then Continue;
    SolFileAdd(ItemFull(K));
  End;
End;

{ texte d'une ligne d'un fichier : du document ouvert s'il l'est }
Var SrcW : LongInt; SrcN : LongInt;

Function SrcOpen(F : String) : Boolean;
Begin
  SrcW := FindDoc(F);
  SrcN := 0;
  If SrcW >= 0 Then SrcOpen := True Else SrcOpen := ROpen(F);
End;

Function SrcLine(Var S : String) : Boolean;
Begin
  If SrcW >= 0 Then
  Begin
    SrcLine := SrcN < Wins[SrcW].NLines;
    If SrcN < Wins[SrcW].NLines Then S := GetLine(SrcW, SrcN);
  End
  Else
  Begin
    SrcLine := RLine(S);
    If HasUtf8(S) Then S := U8To850(S);
    S := ExpandTabs(S);
  End;
  Inc(SrcN);
End;

Procedure SrcClose;
Begin
  If SrcW < 0 Then RClose;
End;

Procedure FindInSolution;
Var K, P, N, NF : LongInt; S : String;
Begin
  If FindText = '' Then Exit;
  CollectSolFiles(False);
  If SolKind = SK_FOLDER Then
    For K := 0 To NRows - 1 Do
      If (Rows^[K].Kind = RW_FE) And (Rows^[K].Ref = 1) Then SolFileAdd(Copy(Rows^[K].Key, 2, 255));
  For K := 0 To MAXDOC - 1 Do
    If Wins[K].Used And (Wins[K].FileName <> '') Then SolFileAdd(Wins[K].FileName);
  OutClear(OS_FIND);
  OutAdd(OS_FIND, Acc('Rechercher tout "') + FindText + Acc('", Toute la solution, ') + IStr(NSolFiles) + ' fichier(s)');
  N := 0; NF := 0;
  For K := 0 To NSolFiles - 1 Do
  Begin
    If Not SrcOpen(SolFiles[K]) Then Continue;
    P := 0;
    While SrcLine(S) Do
      If FindIn(FindText, S, 1) > 0 Then
      Begin
        Inc(N);
        If P = 0 Then Inc(NF);
        Inc(P);
        If N <= MAXOUT - 20 Then
          OutAdd(OS_FIND, '  ' + SolFiles[K] + '(' + IStr(SrcN) + ',' + IStr(FindIn(FindText, S, 1)) + '): ' + Trim(S));
      End;
    SrcClose;
  End;
  OutAdd(OS_FIND, Acc('Nombre total d''occurrences : ') + IStr(N) + ', fichiers correspondants : ' + IStr(NF));
  ShowOutput(OS_FIND);
  StatusMsg := IStr(N) + Acc(' occurrence(s) dans ') + IStr(NF) + ' fichier(s)';
End;

Procedure ReplaceInSolution;
Var K, W, N, T, NF : LongInt; S : String; Hit : Boolean;
Begin
  If FindText = '' Then Exit;
  CollectSolFiles(False);
  T := 0; NF := 0;
  For K := 0 To NSolFiles - 1 Do
  Begin
    { le fichier contient-il le texte ? }
    Hit := False;
    If SrcOpen(SolFiles[K]) Then
    Begin
      While SrcLine(S) Do
        If FindIn(FindText, S, 1) > 0 Then Hit := True;
      SrcClose;
    End;
    If Not Hit Then Continue;
    W := OpenDoc(SolFiles[K], True);
    If W < 0 Then Continue;
    N := ReplaceAll(W);
    If N > 0 Then
    Begin
      T := T + N;
      Inc(NF);
    End;
  End;
  StatusMsg := IStr(T) + Acc(' remplacement(s) dans ') + IStr(NF) + Acc(' fichier(s) (non enregistr^es : Ctrl+Maj+S)');
  Redraw;
End;

{ --- Atteindre la definition (F12) et liste des membres --- }

{ la ligne S declare-t-elle Nm ? 2 : type, 1 : methode ou champ, 0 : non }
Function DeclLevel(S, Nm : String) : LongInt;
Var K, P, E : LongInt; T, B, Bef : String;
Begin
  DeclLevel := 0;
  T := Trim(S);
  If (T = '') Or (Copy(T, 1, 2) = '//') Or (Copy(T, 1, 1) = '*') Or (Copy(T, 1, 2) = '/*') Then Exit;
  P := 1;
  Repeat
    K := PosFrom(Nm, T, P);
    If K = 0 Then Exit;
    E := K + Length(Nm);
    If ((K = 1) Or Not IsIdCh(T[K - 1])) And ((E > Length(T)) Or Not IsIdCh(T[E])) Then Break;
    P := K + 1;
  Until False;
  Bef := TrimR(Copy(T, 1, K - 1));
  B := Trim(Copy(T, E, 255));
  { types }
  If EndsWithI(Bef, 'class') Or EndsWithI(Bef, 'struct') Or EndsWithI(Bef, 'interface') Or EndsWithI(Bef, 'enum') Or
     EndsWithI(Bef, 'namespace') Or EndsWithI(Bef, 'record') Or EndsWithI(Bef, 'delegate void') Then
  Begin
    DeclLevel := 2;
    Exit;
  End;
  If (Bef = '') Or (Pos('=', Bef) > 0) Or (Pos('(', Bef) > 0) Or (Pos('.', Bef) > 0) Then Exit;
  If StartsWith(Bef, 'return') Or StartsWith(Bef, 'new') Or StartsWith(Bef, 'throw') Or StartsWith(Bef, 'case') Or
     StartsWith(Bef, 'using') Or StartsWith(Bef, 'goto') Or StartsWith(Bef, 'else') Then Exit;
  If Not IsIdCh(Bef[Length(Bef)]) And (Bef[Length(Bef)] <> '>') And (Bef[Length(Bef)] <> ']') And
     (Bef[Length(Bef)] <> '*') And (Bef[Length(Bef)] <> '&') Then Exit;
  { methode : "Type Nom(" sans ";" a la fin ; champ : "Type Nom;" "=" "{" }
  If (Copy(B, 1, 1) = '(') And (Copy(T, Length(T), 1) <> ';') Then DeclLevel := 1
  Else If (Copy(B, 1, 1) = ';') Or (Copy(B, 1, 1) = '=') Or (Copy(B, 1, 1) = '{') Then DeclLevel := 1
  Else If (Copy(B, 1, 1) = '(') And (Copy(T, Length(T), 1) = ';') And (Pos(' ', Bef) = 0) And (Bef <> 'void') Then
    DeclLevel := 0;
End;

Procedure GoToDefinition;
Var W, K, L, Best, BestL, N : LongInt; Nm, S, BestF : String;
Begin
  W := ActDoc;
  If W < 0 Then Exit;
  Nm := WordAt(W, False);
  If (Nm = '') Or Not IsIdCh(Nm[1]) Then
  Begin
    StatusMsg := Acc('Placez le curseur sur un nom');
    RedrawStatus;
    Exit;
  End;
  CollectSolFiles(True);
  If Wins[W].FileName <> '' Then SolFileAdd(Wins[W].FileName);
  Best := 0; BestL := 0; BestF := ''; N := 0;
  OutClear(OS_FIND);
  OutAdd(OS_FIND, Acc('D^efinitions de "') + Nm + '"');
  For K := 0 To NSolFiles - 1 Do
  Begin
    If Not SrcOpen(SolFiles[K]) Then Continue;
    While SrcLine(S) Do
    Begin
      L := DeclLevel(S, Nm);
      If L > 0 Then
      Begin
        Inc(N);
        OutAdd(OS_FIND, '  ' + SolFiles[K] + '(' + IStr(SrcN) + ',' + IStr(Pos(Nm, S)) + '): ' + Trim(S));
        If L > Best Then
        Begin
          Best := L; BestL := SrcN; BestF := SolFiles[K];
        End;
      End;
    End;
    SrcClose;
  End;
  If Best = 0 Then
  Begin
    StatusMsg := Acc('D^efinition introuvable : ') + Nm;
    RedrawStatus;
    Exit;
  End;
  If N > 1 Then StatusMsg := IStr(N) + Acc(' d^efinitions possibles (Sortie, R^esultats de la recherche)');
  GoFileLine(BestF, BestL, 1);
  S := GetLine(ActDoc, BestL - 1);
  K := Pos(Nm, S);
  If K > 0 Then GotoLineCol(ActDoc, BestL, K);
End;

{ ==================================================================== }
{ Boites de dialogue (non modales, une seule a la fois)                 }
{ ==================================================================== }
{ Une classe de fenetre unique (DVDLG) : DlgBuild cree les controles
  selon DlgMode, DlgCmd traite les boutons. Coordonnees PM (depuis le bas
  de la zone client). }

Const
  DM_INPUT = 1; DM_OPEN = 2; DM_NEWPROJ = 3; DM_NEWITEM = 4; DM_FIND = 5; DM_COMMIT = 6; DM_CLONE = 7;
  DM_BRANCH = 8; DM_OPTIONS = 9; DM_LIST = 10; DM_ABOUT = 11; DM_DLOAD = 12; DM_DLEDIT = 13;
  { boites de saisie }
  INP_RENAME = 1; INP_FOLDER = 2; INP_SLNFOLDER = 3; INP_GOTO = 4; INP_ARGS = 5; INP_NEWBR = 6; INP_PKG = 7;
  { boites Ouvrir }
  OP_SLN = 1; OP_FILE = 2; OP_DIR = 3; OP_ADDITEM = 4; OP_ADDPROJ = 5; OP_SAVEAS = 6;
  { listes }
  LS_MEMBERS = 1; LS_WINDOWS = 2; LS_REF = 3;
  { identifiants des controles }
  ID_OK = 1; ID_CANCEL = 2; ID_E1 = 11; ID_E2 = 12; ID_E3 = 13; ID_E4 = 14; ID_E5 = 15; ID_E6 = 16;
  ID_C1 = 21; ID_C2 = 22; ID_C3 = 23; ID_R1 = 31; ID_R2 = 32; ID_R3 = 33; ID_R4 = 34; ID_LB = 40;
  ID_B1 = 51; ID_B2 = 52; ID_B3 = 53; ID_B4 = 54; ID_B5 = 55; ID_B6 = 56;
  MAXDI = 400;

Var
  DlgFr, DlgCl, DlgMode, DlgSub, DlgArg, DlgLb : LongInt;
  DlgItems : Array[0..MAXDI - 1] Of String[160];
  DlgNItems : LongInt;
  DlgDir : String;
  DlgPrompt, DlgDef : String;
  NLab : LongInt;
  LabX, LabY, LabC : Array[0..23] Of LongInt;
  LabS : Array[0..23] Of String[90];
  DlgDesc : String;                    { description du modele choisi }
  FindSln : Boolean;                   { Rechercher : toute la solution }
  NewTpl : LongInt;

Procedure Lab(X, Y : LongInt; S : String; C : LongInt);
Begin
  If NLab > 23 Then Exit;
  LabX[NLab] := X; LabY[NLab] := Y; LabS[NLab] := Copy(S, 1, 90); LabC[NLab] := C;
  Inc(NLab);
End;

Procedure PText(Hps, X, Y : LongInt; S : String; Fg : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If S = '' Then Exit;
  PutZ(LongInt(@TxtBuf), S);
  Rc[0] := X; Rc[1] := Y; Rc[2] := X + Length(S) * CHW; Rc[3] := Y + CHH;
  Dummy := WinDrawText(Hps, Length(S), LongInt(@TxtBuf), LongInt(@Rc), Fg, CLR_PALEGRAY, 0);
End;

Procedure PBox(Hps, X1, Y1, X2, Y2, C : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  Rc[0] := X1; Rc[1] := Y1; Rc[2] := X2; Rc[3] := Y2;
  Dummy := WinFillRect(Hps, LongInt(@Rc), C);
End;

Procedure KillBox(Fr : LongInt);
Begin
  If Fr = 0 Then Exit;
  If Not TestMode Then Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
  Dummy := WinDestroyWindow(Fr);
  If Not TestMode Then Dummy := WinPostMsg(Client, WM_REACTIVATE, 0, 0);
End;

Procedure CloseDlg;
Begin
  If DlgFr <> 0 Then
  Begin
    KillBox(DlgFr);
    Dummy := WinSetFocus(HWND_DESKTOP, Client);
  End;
  DlgFr := 0; DlgCl := 0; DlgLb := 0;
End;

Function OpenBox(Title : String; Wd, Ht : LongInt) : LongInt;
Var Fl, Fr, Sw, Sh, Cl : LongInt;
Begin
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
  Cl := 0;
  Fr := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('DVDLG'), Z2(Title), 0, 0, 0, LongInt(@Cl));
  If Fr <> 0 Then
  Begin
    Sw := WinQuerySysValue(HWND_DESKTOP, 20); Sh := WinQuerySysValue(HWND_DESKTOP, 21);
    Dummy := WinSetWindowPos(Fr, HWND_TOP, MaxI(0, (Sw - Wd) Div 2), MaxI(0, (Sh - Ht) Div 2), Wd, Ht,
                             SWP_SIZE Or SWP_MOVE Or SWP_SHOW Or SWP_ZORDER Or SWP_ACTIVATE);
    Dummy := WinSetActiveWindow(HWND_DESKTOP, Fr);
  End;
  OpenBox := Fr;
End;

{ ouvrir la boite (les controles sont crees par WM_CREATE) }
Procedure DlgStart(Mode, Sub : LongInt; Title : String; Wd, Ht : LongInt);
Begin
  CloseDlg;
  DlgMode := Mode; DlgSub := Sub;
  NLab := 0;
  DlgNItems := 0;
  DlgFr := OpenBox(Title, Wd, Ht);
End;

Function MkButton(H, Id, X, Y, Wd : LongInt; S : String; Def : Boolean) : LongInt;
Var St : LongInt;
Begin
  St := WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON;
  If Def Then St := St Or BS_DEFAULT;
  MkButton := WinCreateWindow(H, WC_BUTTON, Z(S), St, X, Y, Wd, 26, H, HWND_TOP, Id, 0, 0);
End;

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
  Dummy := WinSendMsg(C, EM_SETTEXTLIMIT, 250, 0);
  Dummy := WinSetWindowText(C, Z(S));
  MkEntry := C;
End;

Function MkList(H, X, Y, Wd, Ht : LongInt) : LongInt;
Begin
  DlgLb := WinCreateWindow(H, WC_LISTBOX, 0, WS_VISIBLE Or WS_TABSTOP, X, Y, Wd, Ht, H, HWND_TOP, ID_LB, 0, 0);
  MkList := DlgLb;
End;

Function CtlText(Id : LongInt) : String;
Begin
  WrB(LongInt(@TxtBuf), 0);
  If DlgCl <> 0 Then Dummy := WinQueryWindowText(WinWindowFromID(DlgCl, Id), 255, LongInt(@TxtBuf));
  CtlText := Trim(GetZ(LongInt(@TxtBuf)));
End;

Procedure SetCtlText(Id : LongInt; S : String);
Begin
  If DlgCl <> 0 Then Dummy := WinSetWindowText(WinWindowFromID(DlgCl, Id), Z(S));
End;

Function CtlChecked(Id : LongInt) : Boolean;
Begin
  CtlChecked := False;
  If DlgCl <> 0 Then CtlChecked := WinSendMsg(WinWindowFromID(DlgCl, Id), BM_QUERYCHECK, 0, 0) <> 0;
End;

Procedure FocusCtl(Id : LongInt);
Begin
  If DlgCl <> 0 Then Dummy := WinSetFocus(HWND_DESKTOP, WinWindowFromID(DlgCl, Id));
End;

Procedure ListAdd(S, Data : String);
Begin
  If DlgNItems >= MAXDI Then Exit;
  DlgItems[DlgNItems] := Data;
  Inc(DlgNItems);
  Dummy := WinSendMsg(DlgLb, LM_INSERTITEM, -1, Z(Copy(S, 1, 120)));
End;

Function ListSel : LongInt;
Var I : LongInt;
Begin
  I := -1;
  If DlgLb <> 0 Then I := WinSendMsg(DlgLb, LM_QUERYSELECTION, -1, 0);
  If (I < 0) Or (I >= DlgNItems) Then I := -1;
  ListSel := I;
End;

{ ==================================================================== }
{ Ouvrir : repertoires et fichiers                                      }
{ ==================================================================== }

Function OpenMaskOk(E : String) : Boolean;
Begin
  Case DlgSub Of
    OP_SLN : OpenMaskOk := (E = '.SLN') Or (E = '.SLNX') Or (E = '.CSPROJ') Or (E = '.CSP') Or (E = '.VCXPROJ') Or (E = '.VCX');
    OP_ADDPROJ : OpenMaskOk := (E = '.CSPROJ') Or (E = '.CSP') Or (E = '.VCXPROJ') Or (E = '.VCX');
    OP_DIR : OpenMaskOk := False;
  Else OpenMaskOk := True;
  End;
End;

Function OpenTypes : String;
Begin
  Case DlgSub Of
    OP_SLN : OpenTypes := 'Solutions et projets (*.sln *.slnx *.csproj *.vcxproj)';
    OP_ADDPROJ : OpenTypes := 'Projets (*.csproj *.vcxproj)';
    OP_DIR : OpenTypes := 'Dossiers';
  Else OpenTypes := 'Tous les fichiers (*.*)';
  End;
End;

Procedure FillOpenList;
Var SR : SearchRec; Ds, Fs : Array[0..199] Of String[100]; ND, NF, K, J : LongInt; T : String;
Begin
  Dummy := WinSendMsg(DlgLb, LM_DELETEALL, 0, 0);
  DlgNItems := 0;
  If Length(DlgDir) > 3 Then ListAdd('[..]', '..');
  ND := 0; NF := 0;
  {$IFDEF OS2PC}
  FindFirst(DlgDir + '*.*', AnyFile, SR);
  {$ELSE}
  FindFirst(HostPath(DlgDir) + '*', AnyFile, SR);
  {$ENDIF}
  While DosError = 0 Do
  Begin
    If (SR.Name <> '.') And (SR.Name <> '..') Then
    Begin
      If (SR.Attr And Directory) <> 0 Then
      Begin
        If ND < 200 Then Begin Ds[ND] := SR.Name; Inc(ND); End;
      End
      Else If OpenMaskOk(ExtOf(SR.Name)) And (NF < 200) Then
      Begin
        Fs[NF] := SR.Name;
        Inc(NF);
      End;
    End;
    FindNext(SR);
  End;
  {$IFNDEF OS2PC} FindClose(SR); {$ENDIF}
  For K := 1 To ND - 1 Do
    For J := K DownTo 1 Do
      If UpStr(Ds[J - 1]) > UpStr(Ds[J]) Then
      Begin
        T := Ds[J]; Ds[J] := Ds[J - 1]; Ds[J - 1] := T;
      End
      Else Break;
  For K := 1 To NF - 1 Do
    For J := K DownTo 1 Do
      If UpStr(Fs[J - 1]) > UpStr(Fs[J]) Then
      Begin
        T := Fs[J]; Fs[J] := Fs[J - 1]; Fs[J - 1] := T;
      End
      Else Break;
  For K := 0 To ND - 1 Do ListAdd('[' + Ds[K] + ']', '\' + Ds[K]);
  For K := 0 To NF - 1 Do ListAdd(Fs[K], Fs[K]);
  NLab := 0;
  Lab(8, 318, 'Nom :', CLR_BLACK);
  Lab(8, 272, Acc('R^epertoire : ') + DlgDir, CLR_DARKBLUE);
  Lab(8, 14, OpenTypes, CLR_DARKGRAY);
  Dummy := WinInvalidateRect(DlgCl, 0, 0);
End;

Procedure OpenDlg(Sub : LongInt; Title, Def : String);
Begin
  If (DlgDir = '') Or Not DirExists(DlgDir) Then
  Begin
    If LastDir <> '' Then DlgDir := LastDir Else DlgDir := SampleDir;
    If Not DirExists(DlgDir) Then DlgDir := 'C:\';
  End;
  DlgDir := AddSl(DlgDir);
  DlgDef := Def;
  DlgStart(DM_OPEN, Sub, Title, 500, 390);
  If DlgFr = 0 Then Exit;
  FillOpenList;
  FocusCtl(ID_E1);
End;

Procedure OpenResult(P : String); Forward;

{ choix dans la boite Ouvrir : repertoire (on y entre) ou fichier }
Procedure OpenChoice(S : String);
Var P : String;
Begin
  S := Trim(S);
  If S = '' Then Exit;
  If (S = '..') Or (S = '[..]') Then
  Begin
    DlgDir := DirOf(NoTrail(DlgDir));
    If DlgDir = '' Then DlgDir := 'C:\';
    FillOpenList;
    Exit;
  End;
  If S[1] = '\' Then
  Begin
    DlgDir := DlgDir + Copy(S, 2, 255) + '\';
    FillOpenList;
    Exit;
  End;
  If (Length(S) >= 2) And ((S[2] = ':') Or (S[1] = '\')) Then P := S Else P := DlgDir + S;
  P := NormPath(P);
  If DirExists(P) And (DlgSub <> OP_SAVEAS) Then
  Begin
    DlgDir := AddSl(P);
    FillOpenList;
    If DlgSub <> OP_DIR Then Exit;
  End;
  OpenResult(P);
End;

{ ==================================================================== }
{ Boites particulieres                                                  }
{ ==================================================================== }

Var InputCtx : LongInt;                { projet ou ligne concernes }

Procedure InputDlg(Sub : LongInt; Title, Prompt, Def : String);
Begin
  DlgPrompt := Prompt; DlgDef := Def;
  DlgStart(DM_INPUT, Sub, Title, 460, 130);
  If DlgFr = 0 Then Exit;
  Dummy := WinSendMsg(WinWindowFromID(DlgCl, ID_E1), EM_SETSEL, Length(Def) Shl 16, 0);
  FocusCtl(ID_E1);
End;

Procedure TplDescSet(T : LongInt);
Begin
  NewTpl := T;
  If (T >= 0) And (T < NTPL) Then DlgDesc := TplDesc(T) Else DlgDesc := '';
  If DlgCl <> 0 Then Dummy := WinInvalidateRect(DlgCl, 0, 0);
End;

{ nom de projet libre dans Dir : Name1, Name2... }
Function FreeName(Dir, Base : String) : String;
Var K : LongInt;
Begin
  K := 1;
  While DirExists(AddSl(Dir) + Base + IStr(K)) And (K < 99) Do Inc(K);
  FreeName := Base + IStr(K);
End;

Function DefLocation : String;
Begin
  If (SolKind = SK_SLN) Or (SolKind = SK_SLNX) Then DefLocation := NoTrail(SlnDir)
  Else If DirWritable('D:\') Then DefLocation := 'D:\PROJETS'
  Else DefLocation := NoTrail(WorkDir) + '\PROJETS';
End;

Procedure NewProjDlg(AddToSln : Boolean);
Var K : LongInt;
Begin
  DlgArg := 0;
  If AddToSln Then DlgArg := 1;
  DlgStart(DM_NEWPROJ, 0, Acc('Cr^eer un projet'), 560, 410);
  If DlgFr = 0 Then Exit;
  For K := 0 To NTPL - 1 Do ListAdd(TplName(K), IStr(K));
  Dummy := WinSendMsg(DlgLb, LM_SELECTITEM, 0, 1);
  TplDescSet(0);
  FocusCtl(ID_LB);
End;

Procedure NewItemDlg(P : LongInt);
Var K, Def : LongInt;
Begin
  DlgArg := P;
  DlgStart(DM_NEWITEM, 0, Acc('Ajouter un nouvel ^el^ement - ') + Prj^[P].Name, 470, 330);
  If DlgFr = 0 Then Exit;
  Def := 0;
  For K := 0 To NITPL - 1 Do
  Begin
    If (Prj^[P].Kind = PK_CPP) And ((K = IT_CLASS) Or (K = IT_IFACE)) Then Continue;
    If IsCsKind(Prj^[P].Kind) And ((K = IT_CPP) Or (K = IT_H)) Then Continue;
    ListAdd(ItplName(K), IStr(K));
    If (Prj^[P].Kind = PK_CPP) And (K = IT_CPP) Then Def := DlgNItems - 1;
  End;
  Dummy := WinSendMsg(DlgLb, LM_SELECTITEM, Def, 1);
  FocusCtl(ID_E1);
End;

Procedure FindDlg(Repl : Boolean);
Var W : LongInt; S : String;
Begin
  W := ActDoc;
  S := FindText;
  If (W >= 0) And HasSel(W) And SelText(W) Then
    If (ClipN > 0) And (ClipN < 80) And (Pos(#13, GetZ(LongInt(@ClipBuf))) = 0) Then S := GetZ(LongInt(@ClipBuf));
  If (S = '') And (W >= 0) Then S := WordAt(W, False);
  DlgDef := S;
  If Repl Then DlgArg := 1 Else DlgArg := 0;
  DlgStart(DM_FIND, 0, Acc('Rechercher et remplacer'), 490, 220);
  If DlgFr = 0 Then Exit;
  Dummy := WinSendMsg(WinWindowFromID(DlgCl, ID_E1), EM_SETSEL, Length(S) Shl 16, 0);
  If Repl And (S <> '') Then FocusCtl(ID_E2) Else FocusCtl(ID_E1);
End;

Procedure CommitDlg(All : Boolean);
Begin
  If Not GitReady(True) Then Exit;
  If All Then DlgArg := 1 Else DlgArg := 0;
  DlgStart(DM_COMMIT, 0, Acc('Valider - ') + GitBranch, 500, 230);
  If DlgFr = 0 Then Exit;
  FocusCtl(ID_E1);
End;

Procedure CloneDlg;
Begin
  If Not GitReady(False) Then Exit;
  DlgStart(DM_CLONE, 0, Acc('Cloner un d^ep^ot'), 520, 210);
  If DlgFr = 0 Then Exit;
  FocusCtl(ID_E1);
End;

{ ==================================================================== }
{ Telecharger un projet (demande 319)                                   }
{ ==================================================================== }
{ Boite "Telecharger un projet" (DM_DLOAD) : la liste DlList (colonnes
  Nom, Destination, Telecharge), le detail du projet choisi en dessous,
  et les boutons Telecharger (ou double-clic, Entree), Ajouter...,
  Modifier..., Supprimer, Predefinis, Aide (F1), Fermer. Ajouter et
  Modifier ouvrent la petite boite DM_DLEDIT (Nom, Adresse du depot Git,
  Branche facultative, Dossier de destination) ; a sa fermeture, la liste
  revient (une seule boite a la fois dans Vitrine Studio).
  Telecharger reprend le mecanisme de "Cloner un depot" : GIT.EXE lance
  en asynchrone par la file des travaux (GitJobIn), le bureau ne gele
  pas ; la barre d'etat montre les Ko ecrits (espace libre consomme sur
  l'unite) et la part de la taille estimee ; Echap annule. La sortie
  d'erreur de git va aussi dans DEVOUT.TXT pour expliquer un echec. Un
  dossier qui est deja un depot Git est mis a jour (git pull) si on le
  veut ; a la fin, Vitrine Studio propose d'ouvrir le dossier (comme
  "Ouvrir un dossier local"). }

Var
  DlInfo : Array[0..3] Of String[80];  { detail du projet choisi (dessine sous la liste) }

{ unite des dossiers sans unite : C: (disque dur), D: sur le CD en direct }
Function DlDrive : String;
Var S : String;
Begin
  If DlDrv = '' Then
  Begin
    If LiveCd Then
    Begin
      If DirWritable('D:\') Then DlDrv := 'D:' Else DlDrv := Copy(WorkDir, 1, 2);
    End
    Else
    Begin
      S := GetEnv('OS2_BOOTDRIVE');
      If (Length(S) >= 2) And (S[2] = ':') Then DlDrv := UpCase(S[1]) + ':' Else DlDrv := 'C:';
    End;
  End;
  DlDrive := DlDrv;
End;

{ dossier complet : "X:\..." tel quel, "\..." sur l'unite systeme, un nom
  seul dans \SOURCE de l'unite systeme }
Function DlFull(Dest : String) : String;
Var K : LongInt; D : String;
Begin
  D := Trim(Dest);
  For K := 1 To Length(D) Do If D[K] = '/' Then D[K] := '\';
  If (Length(D) >= 2) And (D[2] = ':') Then D := UpCase(D[1]) + Copy(D, 2, 255)
  Else If (D <> '') And (D[1] = '\') Then D := DlDrive + D
  Else D := DlDrive + '\SOURCE\' + D;
  DlFull := NoTrail(D);
End;

Function DirEmpty(D : String) : Boolean;
Var SR : SearchRec;
Begin
  DirEmpty := True;
  {$IFDEF OS2PC}
  FindFirst(AddSl(D) + '*.*', AnyFile, SR);
  {$ELSE}
  FindFirst(HostPath(AddSl(D)) + '*', AnyFile, SR);
  {$ENDIF}
  While DosError = 0 Do
  Begin
    If (SR.Name <> '.') And (SR.Name <> '..') Then
    Begin
      DirEmpty := False;
      Break;
    End;
    FindNext(SR);
  End;
  {$IFNDEF OS2PC} FindClose(SR); {$ENDIF}
End;

{ 0 absent, 1 dossier present (pas un depot Git), 2 telecharge }
Function DlState(Full : String) : LongInt;
Begin
  If FileExists(Full + '\.git\HEAD') Then DlState := 2
  Else If DirExists(Full) Then DlState := 1
  Else DlState := 0;
End;

Function DlStateStr(St : LongInt) : String;
Begin
  Case St Of
    2 : DlStateStr := 'Oui';
    1 : DlStateStr := 'Dossier';
  Else DlStateStr := 'Non';
  End;
End;

{ commande git du clonage }
Function DlCloneArgs(Var P : TDlProj; Full : String) : String;
Var S : String;
Begin
  S := 'clone ';
  If P.Branch <> '' Then S := S + '-b "' + P.Branch + '" ';
  DlCloneArgs := S + '"' + P.Url + '" "' + Full + '"';
End;

{ identite pour git pull (une fusion peut creer une validation) }
Function DlIdent(Full : String) : String;
Var U, M : String;
Begin
  DlIdent := '';
  If RepoHasIdentity(AddSl(Full)) Then Exit;
  U := GitUser; M := GitMail;
  If U = '' Then U := 'Utilisateur OS2-Zero';
  If M = '' Then M := 'utilisateur@os2-zero.local';
  DlIdent := '-c "user.name=' + C850ToU8(U) + '" -c "user.email=' + M + '" ';
End;

Function HasBad(S, Bad : String) : Boolean;
Var K : LongInt;
Begin
  HasBad := False;
  For K := 1 To Length(S) Do
    If Pos(S[K], Bad) > 0 Then
    Begin
      HasBad := True;
      Exit;
    End;
End;

{ verification d'un projet de la liste ; '' s'il est correct. Self :
  son index (-1 : nouveau) pour l'unicite du nom }
Function DlCheck(Var P : TDlProj; Self : LongInt) : String;
Var U, F : String; K : LongInt;
Begin
  DlCheck := '';
  K := DlFind(P.Name);
  U := LoStr(P.Url);
  If P.Name = '' Then DlCheck := Acc('Indiquez le nom du projet.')
  Else If HasBad(P.Name, '|\/:*?"<>') Then DlCheck := Acc('Le nom ne peut pas contenir | \ / : * ? " < >.')
  Else If (K >= 0) And (K <> Self) Then DlCheck := Acc('Un projet de ce nom est d^ej^a dans la liste.')
  Else If P.Url = '' Then DlCheck := Acc('Indiquez l''adresse du d^ep^ot Git (https://...).')
  Else If HasBad(P.Url, '| "<>') Then DlCheck := Acc('L''adresse du d^ep^ot ne peut pas contenir d''espace ni | " < >.')
  Else If Not (StartsWith(U, 'https://') Or StartsWith(U, 'http://') Or StartsWith(U, 'git://') Or
               StartsWith(U, 'file://') Or ((Length(U) >= 3) And (U[2] = ':') And (U[3] = '\')) Or
               StartsWith(U, '\\')) Then
    DlCheck := Acc('Adresse non reconnue : https://, http://, git://, file:// ou chemin d''un d^ep^ot local (C:\...).')
  Else If (Length(U) < 12) And (Pos('://', U) > 0) Then DlCheck := Acc('Adresse incompl^gte : https://serveur/chemin du d^ep^ot.')
  Else If HasBad(P.Branch, '| "<>*?:\~^') Then DlCheck := Acc('Nom de branche non valable (pas d''espace ni | " < > * ? : \ ~ ^).')
  Else If P.Dest = '' Then DlCheck := Acc('Indiquez le dossier de destination (ex. \SOURCE\boso).')
  Else If HasBad(P.Dest, '|"*?<>') Then DlCheck := Acc('Le dossier ne peut pas contenir | " * ? < >.')
  Else If (Pos(':', P.Dest) > 0) And ((Pos(':', P.Dest) <> 2) Or (Copy(P.Dest, 3, 1) <> '\')) Then
    DlCheck := Acc('Dossier non valable : X:\dossier, \dossier ou un nom (plac^e dans \SOURCE).')
  Else
  Begin
    F := DlFull(P.Dest);
    If Length(F) <= 3 Then DlCheck := Acc('Choisissez un dossier, pas la racine d''une unit^e.')
    Else If Length(F) > 110 Then DlCheck := Acc('Chemin du dossier trop long (110 caract^gres au plus).')
    Else If Length(DlCloneArgs(P, F)) > 220 Then
      DlCheck := Acc('Adresse et dossier trop longs pour la ligne de commande de git (255 caract^gres).');
  End;
End;

{ texte d'une taille en Ko : "820 Ko", "5,6 Mo", "122 Mo" }
Function KbStr(K : LongInt) : String;
Begin
  If K < 1024 Then KbStr := IStr(K) + ' Ko'
  Else If K < 10240 Then KbStr := IStr(K Div 1024) + ',' + IStr(((K Mod 1024) * 10) Div 1024) + ' Mo'
  Else KbStr := IStr(K Div 1024) + ' Mo';
End;

{ S cadre a gauche sur N colonnes ; un chemin trop long garde sa fin }
Function ColL(S : String; N : LongInt; KeepEnd : Boolean) : String;
Begin
  If Length(S) > N Then
  Begin
    If KeepEnd Then S := '...' + Copy(S, Length(S) - N + 4, 255) Else S := Copy(S, 1, N);
  End;
  While Length(S) < N Do S := S + ' ';
  ColL := S;
End;

Procedure DlInfoSet(I : LongInt);
Var F : String; St, Fr : LongInt;
Begin
  DlInfo[0] := ''; DlInfo[1] := ''; DlInfo[2] := ''; DlInfo[3] := '';
  If (I < 0) Or (I >= NDl) Then
  Begin
    DlInfo[0] := Acc('Ajouter... : un d^ep^ot Git ^a t^el^echarger ;');
    DlInfo[1] := Acc('Pr^ed^efinis : remettre boso et CRM-DarkSlateBlue.');
    Exit;
  End;
  F := DlFull(DlList[I].Dest);
  St := DlState(F);
  DlInfo[0] := Copy('Adresse : ' + DlList[I].Url, 1, 60);
  If DlList[I].Branch <> '' Then DlInfo[1] := 'Branche : ' + DlList[I].Branch
  Else DlInfo[1] := Acc('Branche : (celle par d^efaut du d^ep^ot)');
  Case St Of
    2 : DlInfo[2] := Copy(Acc('D^ej^a t^el^echarg^e : ') + F, 1, 60);
    1 : DlInfo[2] := Copy(Acc('Dossier existant (pas un d^ep^ot Git) : ') + F, 1, 60);
  Else DlInfo[2] := Copy('Dossier : ' + F, 1, 60);
  End;
  Fr := DriveFreeKb(F[1]);
  If DlList[I].SizeKb > 0 Then DlInfo[3] := Acc('Taille estim^ee : ') + KbStr(DlList[I].SizeKb)
  Else DlInfo[3] := Acc('Taille estim^ee : inconnue');
  If Fr >= 0 Then DlInfo[3] := DlInfo[3] + ' ; libre sur ' + Copy(F, 1, 2) + ' : ' + KbStr(Fr);
End;

Procedure DlInfoRedraw;
Var Rc : Array[0..3] Of LongInt;
Begin
  If DlgCl = 0 Then Exit;
  Rc[0] := 0; Rc[1] := 26; Rc[2] := 492; Rc[3] := 122;
  Dummy := WinInvalidateRect(DlgCl, LongInt(@Rc), 0);
End;

{ remplir la liste ; Sel : ligne a choisir }
Procedure DlFill(Sel : LongInt);
Var K : LongInt; F : String;
Begin
  If DlgLb = 0 Then Exit;
  Dummy := WinSendMsg(DlgLb, LM_DELETEALL, 0, 0);
  DlgNItems := 0;
  For K := 0 To NDl - 1 Do
  Begin
    F := DlFull(DlList[K].Dest);
    ListAdd(ColL(DlList[K].Name, 18, False) + ' ' + ColL(F, 28, True) + ' ' + DlStateStr(DlState(F)), IStr(K));
  End;
  If NDl = 0 Then
  Begin
    ListAdd(Acc('(liste vide : Ajouter... ou Pr^ed^efinis)'), '');
    DlInfoSet(-1);
  End
  Else
  Begin
    If (Sel < 0) Or (Sel >= NDl) Then Sel := 0;
    Dummy := WinSendMsg(DlgLb, LM_SELECTITEM, Sel, 1);
    DlInfoSet(Sel);
  End;
  DlInfoRedraw;
End;

{ index du projet choisi dans la liste (-1 : aucun) }
Function DlSel : LongInt;
Var I : LongInt;
Begin
  DlSel := -1;
  I := ListSel;
  If I < 0 Then Exit;
  If DlgItems[I] = '' Then Exit;
  I := IVal(DlgItems[I]);
  If (I >= 0) And (I < NDl) Then DlSel := I;
End;

{ ouvrir la boite ; Sel : projet a choisir (-1 : le premier) }
Procedure DlProjDlg(Sel : LongInt);
Begin
  DlDrv := '';                         { l'unite d'ecriture peut avoir change }
  DlgArg := 0;
  DlgStart(DM_DLOAD, 0, Acc('T^el^echarger un projet'), 630, 380);
  If DlgFr = 0 Then Exit;
  DlFill(Sel);
  FocusCtl(ID_LB);
End;

{ Ajouter (I = -1) ou Modifier (I = index) }
Procedure DlEditDlg(I : LongInt);
Begin
  If I >= NDl Then Exit;
  DlAsked := I;
  If I < 0 Then DlgStart(DM_DLEDIT, 0, Acc('Ajouter un projet ^a t^el^echarger'), 560, 260)
  Else DlgStart(DM_DLEDIT, 0, Acc('Modifier un projet ^a t^el^echarger'), 560, 260);
  If DlgFr = 0 Then Exit;
  FocusCtl(ID_E1);
End;

Procedure DlHelp(Edit : Boolean);
Begin
  LClr;
  If Edit Then
  Begin
    LAdd(Acc('Nom : le nom du projet dans la liste (unique).') + #10);
    LAdd(Acc('Adresse du d^ep^ot Git : https://, http://, git://, file:// ou le chemin d''un d^ep^ot local ; ') +
         Acc('ex. https://github.com/gladir/boso.') + #10);
    LAdd(Acc('Branche : facultative (git clone -b) ; vide : la branche par d^efaut du d^ep^ot.') + #10);
    LAdd(Acc('Dossier de destination : X:\dossier, ou \dossier sur l''unit^e syst^xme (C: ; D: sur le CD ') +
         Acc('en direct), ou un simple nom, plac^e dans \SOURCE. Les noms longs demandent HPFS ou FAT32.'));
  End
  Else
  Begin
    LAdd(Acc('T^el^echarger (ou double-clic) : clone le d^ep^ot Git du projet dans son dossier avec Zero Git ') +
         Acc('(C:\GIT.EXE), sans bloquer le bureau ; la barre d''^etat montre la progression, ^Echap annule. ') + #10);
    LAdd(Acc('D^ej^a t^el^echarg^e : mise ^a jour par git pull. Le dossier peut ensuite s''ouvrir dans ') +
         'Vitrine Studio.' + #10);
    LAdd(Acc('Ajouter, Modifier : nom, adresse, branche, dossier. Supprimer retire le projet de la liste sans ') +
         Acc('effacer ses fichiers. Pr^ed^efinis : remet boso et CRM-DarkSlateBlue.') + #10);
    LAdd(Acc('Sur le CD en direct, \SOURCE va sur D: (premi^gre partition d''un disque dur, sinon un disque ') +
         Acc('virtuel de 4 Mo). ') +
         Acc('Il faut un r^eseau (TCP/IP) pour les adresses https://.'));
  End;
  Dummy := LMsgBox(Acc('Aide - T^el^echarger un projet'), MB_OK Or MB_INFORMATION);
End;

{ Telecharger le projet I }
Procedure DlDownload(I : LongInt);
Var Full, E, Args, Dir : String; Fr, Kind : LongInt;
Begin
  If (I < 0) Or (I >= NDl) Then Exit;
  If Not GitReady(False) Then Exit;
  If DlActive Or JobBusy Or BuildActive Then
  Begin
    ShowMsg(Acc('Une commande Git ou une g^en^eration est en cours : attendez la fin (ou ^Echap pour l''annuler).'),
            Acc('T^el^echarger un projet'), MB_OK Or MB_INFORMATION);
    Exit;
  End;
  E := DlCheck(DlList[I], I);
  If E <> '' Then
  Begin
    ShowMsg(E + Acc(' (Modifier...)'), Acc('T^el^echarger un projet'), MB_OK Or MB_ERROR);
    Exit;
  End;
  Full := DlFull(DlList[I].Dest);
  Kind := GA_DLOAD;
  If DlState(Full) = 2 Then
  Begin
    LClr;
    LAdd(Acc('Le projet ') + DlList[I].Name + Acc(' est d^ej^a t^el^echarg^e dans ') + Full + '.' + #10#10);
    LAdd(Acc('Oui : le mettre ^a jour (git pull).') + #10 + Acc('Non : annuler.'));
    If LMsgBox(Acc('T^el^echarger un projet'), MB_YESNO Or MB_QUERY) <> MBID_YES Then Exit;
    Kind := GA_DPULL;
    Dir := Full;
    Args := DlIdent(Full) + 'pull';
  End
  Else
  Begin
    If DirExists(Full) And Not DirEmpty(Full) Then
    Begin
      ShowMsg(Acc('Le dossier ') + Full + Acc(' existe d^ej^a et n''est pas un d^ep^ot Git : choisissez un autre ') +
              Acc('dossier (Modifier...) ou videz-le.'), Acc('T^el^echarger un projet'), MB_OK Or MB_ERROR);
      Exit;
    End;
    Fr := DriveFreeKb(Full[1]);
    If (Fr >= 0) And (((DlList[I].SizeKb > 0) And (Fr < DlList[I].SizeKb)) Or (Fr < 512)) Then
    Begin
      LClr;
      LAdd(Acc('Espace insuffisant sur ') + Copy(Full, 1, 2) + ' : ' + KbStr(Fr) + ' libres');
      If DlList[I].SizeKb > 0 Then LAdd(Acc(', il faut environ ') + KbStr(DlList[I].SizeKb));
      LAdd('.' + #10#10);
      If LiveCd And (UpCase(Full[1]) = 'D') Then
        LAdd(Acc('Sur le CD en direct, D: est la premi^gre partition d''un disque dur, sinon un petit disque ') +
             Acc('virtuel en m^emoire (4 Mo, perdu ^a l''arr^xt). Installez OS2-Zero sur un disque dur, ou ') +
             Acc('donnez un dossier sur une autre unit^e (Modifier...).') + #10#10);
      LAdd(Acc('T^el^echarger quand m^xme ?'));
      If LMsgBox(Acc('T^el^echarger un projet'), MB_YESNO Or MB_WARNING) <> MBID_YES Then Exit;
    End;
    If Not MakeDirs(DirOf(Full)) Then
    Begin
      ShowMsg(Acc('Impossible de cr^eer le dossier ') + NoTrail(DirOf(Full)) + Acc(' (unit^e absente ou en lecture seule).'),
              Acc('T^el^echarger un projet'), MB_OK Or MB_ERROR);
      Exit;
    End;
    Dir := DirOf(Full);
    Args := DlCloneArgs(DlList[I], Full);
  End;
  DlCurName := DlList[I].Name;
  DlCurDest := Full;
  If Kind = GA_DLOAD Then DlCurSize := DlList[I].SizeKb Else DlCurSize := 0;
  DlAsked := I;
  CloseDlg;
  StartMode := False;
  If Kind = GA_DLOAD Then
    OutAdd(OS_GIT, Acc('T^el^echargement de ') + DlCurName + ' (' + DlList[I].Url + ') dans ' + Full + '...')
  Else OutAdd(OS_GIT, Acc('Mise ^a jour de ') + DlCurName + ' dans ' + Full + ' (git pull)...');
  GitJobIn(Dir, Args, Kind);
End;

{ cause probable d'un echec, d'apres la sortie de git et l'espace libre }
Function DlReason(Full : String) : String;
Var S, L, Fat : String; Sp, Net, Nf : Boolean; Fr : LongInt;
Begin
  Sp := False; Net := False; Nf := False; Fat := '';
  If ROpen(JobOutN) Then
  Begin
    While RLine(S) Do
    Begin
      S := StripAnsi(S);
      If HasUtf8(S) Then S := U8To850(S) Else S := Lat1To850(S);
      L := LoStr(S);
      If (Pos('fatal:', L) > 0) Or (Pos('error:', L) > 0) Then Fat := Trim(S);
      If (Pos('criture impossible', L) > 0) Or (Pos('unable to write', L) > 0) Or (Pos('could not write', L) > 0) Or
         (Pos('no space', L) > 0) Or (Pos('disk full', L) > 0) Or (Pos('disque plein', L) > 0) Then Sp := True;
      If (Pos('connexion', L) > 0) Or (Pos('ordinateur introuvable', L) > 0) Or (Pos('proxy', L) > 0) Or
         (Pos('could not resolve', L) > 0) Or (Pos('unable to access', L) > 0) Or (Pos('timed out', L) > 0) Or
         (Pos('ferm', L) > 0) Or (Pos('tls', L) > 0) Or (Pos('tcp', L) > 0) Then Net := True;
      { depot absent : 404 (ou 401 de GitHub, qui ne dit pas si un depot
        prive existe), git-daemon "access denied or repository not
        exported", branche absente }
      If (Pos('404', L) > 0) Or (Pos('401', L) > 0) Or (Pos('403', L) > 0) Or (Pos('not found', L) > 0) Or
         (Pos('does not exist', L) > 0) Or (Pos('not exported', L) > 0) Or (Pos('access denied', L) > 0) Or
         ((Pos('introuvable', L) > 0) And (Pos('ordinateur introuvable', L) = 0)) Or
         (Pos('not a git repository', L) > 0) Or (Pos('remote branch', L) > 0) Then Nf := True;
    End;
    RClose;
  End;
  Fr := -1;
  If Length(Full) >= 2 Then Fr := DriveFreeKb(Full[1]);
  If (Fr >= 0) And (Fr < 256) Then Sp := True;
  If Sp Then
  Begin
    S := Acc('Espace insuffisant sur ') + Copy(Full, 1, 2);
    If Fr >= 0 Then S := S + ' (' + KbStr(Fr) + ' libres)';
    S := S + Acc(', ou unit^e en lecture seule. Lib^erez de la place ou choisissez un autre dossier (Modifier...).');
  End
  Else If Nf Then
    S := Acc('D^ep^ot ou branche introuvable, ou acc^gs refus^e : v^erifiez l''adresse et la branche (Modifier...).')
  Else If Net Then
    S := Acc('Pas de r^eseau, ou le serveur ne r^epond pas : v^erifiez la connexion (TCP/IP) et le proxy.')
  Else S := Acc('Cause inconnue : voir la fen^xtre Sortie (Git).');
  If Fat <> '' Then S := S + #10#10 + 'Git : ' + Copy(Fat, 1, 240);
  DlReason := S;
End;

{ fin du telechargement (GA_DLOAD) ou de la mise a jour (GA_DPULL) }
Procedure DlAfter(J, Code : LongInt);
Var A : LongInt; T, Full : String;
Begin
  A := Jobs[J].After;
  DlActive := False;
  Full := DlCurDest;
  If Code = 0 Then
  Begin
    If A = GA_DLOAD Then T := Acc('Le projet ') + DlCurName + Acc(' est t^el^echarg^e dans ') + Full + '.'
    Else T := Acc('Le projet ') + DlCurName + Acc(' est ^a jour (git pull) : ') + Full + '.';
    OutAdd(OS_GIT, T);
    StatusMsg := T;
    RedrawStatus;
    If AskYesNo(T + #10#10 + Acc('Ouvrir ce dossier dans Vitrine Studio ?'), Acc('T^el^echarger un projet'),
                MB_YESNO Or MB_QUERY) = MBID_YES Then
      If OpenFolder(Full) Then ;
  End
  Else If Code = -2 Then
  Begin
    T := Acc('T^el^echargement annul^e.');
    If A = GA_DLOAD Then
      T := T + Acc(' Le dossier ') + Full + Acc(' peut contenir un clone incomplet : supprimez-le avant de recommencer.');
    StatusMsg := Acc('T^el^echargement annul^e');
    ShowMsg(T, Acc('T^el^echarger un projet'), MB_OK Or MB_WARNING);
  End
  Else
  Begin
    LClr;
    If A = GA_DLOAD Then LAdd(Acc('Le t^el^echargement de ') + DlCurName + Acc(' a ^echou^e (code ') + IStr(Code) + ').')
    Else LAdd(Acc('La mise ^a jour de ') + DlCurName + Acc(' a ^echou^e (code ') + IStr(Code) + ').');
    LAdd(#10#10 + DlReason(Full));
    StatusMsg := Acc('T^el^echargement de ') + DlCurName + Acc(' : ^echec');
    Dummy := LMsgBox(Acc('T^el^echarger un projet'), MB_OK Or MB_ERROR);
  End;
End;

{ apres une boite de message (proprietaire : la fenetre principale, qui
  repasse au premier plan) : la boite revient devant }
Procedure DlBack;
Begin
  If (DlgFr = 0) Or TestMode Then Exit;
  Dummy := WinSetActiveWindow(HWND_DESKTOP, DlgFr);
  If DlgMode = DM_DLOAD Then FocusCtl(ID_LB);
End;

{ boite Ajouter / Modifier : OK }
Procedure DlEditOk;
Var P : TDlProj; E : String; I, K : LongInt;
Begin
  P.Name := Copy(CtlText(ID_E1), 1, 40);
  P.Url := Copy(CtlText(ID_E2), 1, 160);
  P.Branch := Copy(CtlText(ID_E3), 1, 40);
  P.Dest := Copy(CtlText(ID_E4), 1, 120);
  P.SizeKb := 0;
  I := DlAsked;
  If (I >= 0) And (I < NDl) Then
    If DlList[I].Url = P.Url Then P.SizeKb := DlList[I].SizeKb;
  { nom tire de l'adresse, dossier tire du nom }
  If (P.Name = '') And (P.Url <> '') Then
  Begin
    K := Length(P.Url);
    While (K > 0) And (P.Url[K] = '/') Do Dec(K);
    E := Copy(P.Url, 1, K);
    K := Length(E);
    While (K > 0) And (E[K] <> '/') And (E[K] <> '\') And (E[K] <> ':') Do Dec(K);
    E := Copy(E, K + 1, 40);
    If EndsWithI(E, '.git') Then E := Copy(E, 1, Length(E) - 4);
    P.Name := E;
    SetCtlText(ID_E1, E);
  End;
  If (P.Dest = '') And (P.Name <> '') Then
  Begin
    P.Dest := '\SOURCE\' + P.Name;
    SetCtlText(ID_E4, P.Dest);
  End;
  E := DlCheck(P, I);
  If E <> '' Then
  Begin
    ShowMsg(E, Acc('T^el^echarger un projet'), MB_OK Or MB_ERROR);
    DlBack;
    If (P.Name = '') Or (Pos('nom', LoStr(E)) > 0) Then FocusCtl(ID_E1)
    Else If Pos('adresse', LoStr(E)) > 0 Then FocusCtl(ID_E2)
    Else If Pos('branche', LoStr(E)) > 0 Then FocusCtl(ID_E3)
    Else FocusCtl(ID_E4);
    Exit;
  End;
  If (I >= 0) And (I < NDl) Then DlList[I] := P
  Else
  Begin
    If NDl >= MAXDL Then
    Begin
      ShowMsg(Acc('La liste est pleine (') + IStr(MAXDL) + Acc(' projets).'), Acc('T^el^echarger un projet'), MB_OK Or MB_ERROR);
      Exit;
    End;
    DlList[NDl] := P;
    I := NDl;
    Inc(NDl);
  End;
  IniSave;
  CloseDlg;
  DlProjDlg(I);
End;

{ boite "Telecharger un projet" : boutons }
Procedure DlCmd(Id : LongInt);
Var I, N : LongInt;
Begin
  I := DlSel;
  Case Id Of
    ID_OK : If I >= 0 Then DlDownload(I);
    ID_B1 : DlEditDlg(-1);
    ID_B2 : If I >= 0 Then DlEditDlg(I);
    ID_B3 :
      If I >= 0 Then
      Begin
        LClr;
        LAdd(Acc('Retirer "') + DlList[I].Name + Acc('" de la liste ?') + #10#10);
        LAdd(Acc('Les fichiers d^ej^a t^el^echarg^es (') + DlFull(DlList[I].Dest) + Acc(') ne sont pas supprim^es.'));
        If LMsgBox(Acc('Supprimer un projet'), MB_YESNO Or MB_QUERY) = MBID_YES Then
        Begin
          For N := I To NDl - 2 Do DlList[N] := DlList[N + 1];
          Dec(NDl);
          IniSave;
          If I >= NDl Then I := NDl - 1;
          DlFill(I);
        End;
      End;
    ID_B4 :
      Begin
        N := DlRestore;
        If N = 0 Then
          ShowMsg(Acc('boso et CRM-DarkSlateBlue sont d^ej^a dans la liste.'), Acc('T^el^echarger un projet'),
                  MB_OK Or MB_INFORMATION)
        Else
        Begin
          IniSave;
          DlFill(NDl - 1);
        End;
      End;
    ID_B5 : DlHelp(False);
  Else CloseDlg;
  End;
  DlBack;
End;

Procedure BranchesDlg;
Var K, Cur : LongInt; S, Nm : String;
Begin
  DlgStart(DM_BRANCH, 0, Acc('Branches Git - ') + GitBranch, 470, 330);
  If DlgFr = 0 Then Exit;
  Cur := 0;
  For K := 0 To NBranch - 1 Do
  Begin
    S := Branches[K];
    Nm := Trim(Copy(S, 3, 255));
    { le CD d'OS2-Zero (C:) rend les noms des references en majuscules :
      la branche de HEAD est reconnue sans tenir compte de la casse }
    If (GitBranch <> '') And (UpStr(Nm) = UpStr(GitBranch)) Then
    Begin
      Nm := GitBranch;
      S := '* ' + Nm;
    End;
    If S[1] = '*' Then Cur := K;
    ListAdd(S, Nm);
  End;
  If NBranch = 0 Then ListAdd(Acc('(aucune branche : aucune validation)'), '');
  Dummy := WinSendMsg(DlgLb, LM_SELECTITEM, Cur, 1);
  FocusCtl(ID_LB);
End;

Procedure OptionsDlg;
Begin
  DlgStart(DM_OPTIONS, 0, 'Options - ' + PRODUCT, 530, 340);
  If DlgFr = 0 Then Exit;
  FocusCtl(ID_E1);
End;

Procedure AboutDlg;
Begin
  DlgStart(DM_ABOUT, 0, 'A propos de ' + PRODUCT, 440, 330);
End;

Procedure ListDlg(Sub : LongInt; Title : String);
Begin
  DlgStart(DM_LIST, Sub, Title, 490, 330);
End;

{ liste des membres du document actif }
Procedure MembersDlg;
Var W, K, L : LongInt; S, T, Nm : String;
Begin
  W := ActDoc;
  If (W < 0) Or ((Wins[W].Lang <> LG_CS) And (Wins[W].Lang <> LG_CPP)) Then
  Begin
    StatusMsg := Acc('Liste des membres : document C# ou C++ seulement');
    RedrawStatus;
    Exit;
  End;
  ListDlg(LS_MEMBERS, Acc('Membres - ') + DocTitle(W));
  If DlgFr = 0 Then Exit;
  For K := 0 To Wins[W].NLines - 1 Do
  Begin
    S := GetLine(W, K);
    T := Trim(S);
    If (T = '') Or (Copy(T, 1, 2) = '//') Then Continue;
    { nom devant "(" ou apres class/struct/... }
    Nm := '';
    L := Pos('(', T);
    If L > 1 Then
    Begin
      Nm := TrimR(Copy(T, 1, L - 1));
      While (Nm <> '') And Not ((Nm[Length(Nm)] = ' ') Or (Nm[Length(Nm)] = '*') Or (Nm[Length(Nm)] = '&')) And
            (Length(Nm) > 0) Do
      Begin
        If Not IsIdCh(Nm[Length(Nm)]) And (Nm[Length(Nm)] <> ':') And (Nm[Length(Nm)] <> '~') Then Break;
        Delete(Nm, Length(Nm), 1);
      End;
      Nm := Copy(TrimR(Copy(T, 1, L - 1)), Length(Nm) + 1, 255);
    End;
    If ((Nm <> '') And (DeclLevel(S, Nm) > 0) And (Copy(T, Length(T), 1) <> ';')) Or
       StartsWith(T, 'class ') Or (Pos(' class ', ' ' + T) > 0) Or (Pos(' struct ', ' ' + T) > 0) Or
       (Pos(' interface ', ' ' + T) > 0) Or (Pos(' enum ', ' ' + T) > 0) Or StartsWith(T, 'namespace ') Then
      ListAdd(Copy(IStr(K + 1) + '      ', 1, 6) + Copy(T, 1, 100), IStr(K + 1));
  End;
  If DlgNItems = 0 Then ListAdd(Acc('(aucun membre trouv^e)'), '');
  Dummy := WinSendMsg(DlgLb, LM_SELECTITEM, 0, 1);
  FocusCtl(ID_LB);
End;

Procedure WindowsDlg;
Var K, W, Sel : LongInt;
Begin
  ListDlg(LS_WINDOWS, Acc('Fen^xtres'));
  If DlgFr = 0 Then Exit;
  Sel := 0;
  For K := 0 To NTab - 1 Do
  Begin
    W := TabOrd[K];
    If W = ActDoc Then Sel := K;
    If Wins[W].FileName <> '' Then ListAdd(DocTitle(W) + '   ' + Wins[W].FileName, IStr(W))
    Else ListAdd(DocTitle(W), IStr(W));
  End;
  Dummy := WinSendMsg(DlgLb, LM_SELECTITEM, Sel, 1);
  FocusCtl(ID_LB);
End;

{ Ajouter une reference de projet a P }
Procedure RefDlg(P : LongInt);
Var K : LongInt;
Begin
  DlgArg := P;
  ListDlg(LS_REF, Acc('Gestionnaire de r^ef^erences - ') + Prj^[P].Name);
  If DlgFr = 0 Then Exit;
  For K := 0 To NPrj - 1 Do
    If (K <> P) And (Prj^[K].Kind <> PK_FOLDER) And Prj^[K].Loaded And Not DependsOn(P, K) Then
      If (IsCsKind(Prj^[P].Kind) = IsCsKind(Prj^[K].Kind)) Then ListAdd(Prj^[K].Name + '   (' + Prj^[K].Path + ')', IStr(K));
  If DlgNItems = 0 Then ListAdd(Acc('(aucun autre projet du m^xme langage)'), '');
  Dummy := WinSendMsg(DlgLb, LM_SELECTITEM, 0, 1);
  FocusCtl(ID_LB);
End;

{ ==================================================================== }
{ Creation des controles                                                }
{ ==================================================================== }

Procedure DlgBuild(H : LongInt);
Var S : String;
Begin
  DlgCl := H;
  DlgLb := 0;
  NLab := 0;
  Case DlgMode Of
    DM_INPUT :
      Begin
        Lab(8, 70, DlgPrompt, CLR_BLACK);
        Dummy := MkEntry(H, ID_E1, 8, 44, 432, DlgDef);
        Dummy := MkButton(H, ID_OK, 264, 8, 84, 'OK', True);
        Dummy := MkButton(H, ID_CANCEL, 356, 8, 84, 'Annuler', False);
      End;
    DM_OPEN :
      Begin
        Dummy := MkEntry(H, ID_E1, 8, 296, 474, DlgDef);
        Dummy := MkList(H, 8, 44, 474, 222);
        Case DlgSub Of
          OP_DIR : S := 'Choisir';
          OP_ADDITEM, OP_ADDPROJ : S := 'Ajouter';
          OP_SAVEAS : S := 'Enregistrer';
        Else S := 'Ouvrir';
        End;
        Dummy := MkButton(H, ID_OK, 298, 8, 90, S, True);
        Dummy := MkButton(H, ID_CANCEL, 394, 8, 88, 'Annuler', False);
      End;
    DM_NEWPROJ :
      Begin
        Lab(8, 344, Acc('Mod^gles de projet :'), CLR_BLACK);
        Lab(284, 344, 'Description :', CLR_BLACK);
        Dummy := MkList(H, 8, 150, 264, 190);
        Lab(8, 120, 'Nom du projet :', CLR_BLACK);
        Lab(8, 94, 'Emplacement :', CLR_BLACK);
        Lab(8, 68, 'Nom de la solution :', CLR_BLACK);
        S := FreeName(DefLocation, 'ConsoleApp');
        Dummy := MkEntry(H, ID_E1, 170, 118, 370, S);
        Dummy := MkEntry(H, ID_E2, 170, 92, 370, DefLocation);
        Dummy := MkEntry(H, ID_E3, 170, 66, 370, S);
        Dummy := MkCheck(H, ID_C1, 8, 40, 520, Acc('Placer la solution et le projet dans le m^xme r^epertoire'), False);
        If (SolKind = SK_SLN) Or (SolKind = SK_SLNX) Then
          Dummy := MkCheck(H, ID_C2, 8, 12, 330, Acc('Ajouter ^a la solution ouverte'), DlgArg = 1);
        Dummy := MkButton(H, ID_OK, 360, 8, 88, Acc('Cr^eer'), True);
        Dummy := MkButton(H, ID_CANCEL, 452, 8, 88, 'Annuler', False);
      End;
    DM_NEWITEM :
      Begin
        Lab(8, 270, Acc('Mod^gles :'), CLR_BLACK);
        Dummy := MkList(H, 8, 80, 446, 186);
        Lab(8, 50, 'Nom :', CLR_BLACK);
        Dummy := MkEntry(H, ID_E1, 70, 48, 384, '');
        Dummy := MkButton(H, ID_OK, 274, 8, 88, 'Ajouter', True);
        Dummy := MkButton(H, ID_CANCEL, 366, 8, 88, 'Annuler', False);
      End;
    DM_FIND :
      Begin
        Lab(8, 160, 'Rechercher :', CLR_BLACK);
        Lab(8, 134, 'Remplacer par :', CLR_BLACK);
        Dummy := MkEntry(H, ID_E1, 130, 158, 340, DlgDef);
        Dummy := MkEntry(H, ID_E2, 130, 132, 340, ReplText);
        Dummy := MkCheck(H, ID_C1, 8, 104, 200, 'Respecter la casse', FindCase);
        Dummy := MkCheck(H, ID_C2, 230, 104, 220, 'Mot entier', FindWord);
        Dummy := MkRadio(H, ID_R1, 8, 78, 200, 'Document actif', Not FindSln, True);
        Dummy := MkRadio(H, ID_R2, 230, 78, 220, 'Toute la solution', FindSln, False);
        Dummy := MkButton(H, ID_OK, 8, 40, 150, 'Suivant', True);
        Dummy := MkButton(H, ID_B1, 164, 40, 150, Acc('Pr^ec^edent'), False);
        Dummy := MkButton(H, ID_B2, 320, 40, 150, 'Rechercher tout', False);
        Dummy := MkButton(H, ID_B3, 8, 8, 150, 'Remplacer', False);
        Dummy := MkButton(H, ID_B4, 164, 8, 150, 'Remplacer tout', False);
        Dummy := MkButton(H, ID_CANCEL, 320, 8, 150, 'Fermer', False);
      End;
    DM_COMMIT :
      Begin
        Lab(8, 170, 'Branche : ' + GitBranch + '    ' + IStr(NGc) + ' fichier(s) modifi' + #130 + '(s)', CLR_DARKBLUE);
        Lab(8, 144, 'Message de validation :', CLR_BLACK);
        Dummy := MkEntry(H, ID_E1, 8, 120, 472, '');
        Dummy := MkCheck(H, ID_C1, 8, 92, 470, Acc('Indexer toutes les modifications (Valider tout)'), DlgArg = 1);
        If RepoHasIdentity(GitRoot) Then S := Acc('Auteur : celui du d^ep^ot (.git\config)')
        Else If GitUser <> '' Then S := Copy('Auteur : ' + GitUser + ' <' + GitMail + '>', 1, 58)
        Else S := Acc('Auteur : Utilisateur OS2-Zero (Outils, Options)');
        Lab(8, 64, S, CLR_DARKGRAY);
        Dummy := MkButton(H, ID_OK, 296, 8, 88, 'Valider', True);
        Dummy := MkButton(H, ID_CANCEL, 392, 8, 88, 'Annuler', False);
      End;
    DM_CLONE :
      Begin
        Lab(8, 150, Acc('Adresse du d^ep^ot (https://..., chemin d''un d^ep^ot local) :'), CLR_BLACK);
        Dummy := MkEntry(H, ID_E1, 8, 126, 492, '');
        Lab(8, 98, 'Chemin local :', CLR_BLACK);
        Dummy := MkEntry(H, ID_E2, 8, 74, 492, DefLocation + '\');
        Lab(8, 44, Acc('La premi^gre solution (.sln) du d^ep^ot clon^e est ouverte.'), CLR_DARKGRAY);
        Dummy := MkButton(H, ID_OK, 316, 8, 88, 'Cloner', True);
        Dummy := MkButton(H, ID_CANCEL, 412, 8, 88, 'Annuler', False);
      End;
    DM_BRANCH :
      Begin
        Lab(8, 270, Acc('Branches locales (* : branche actuelle) :'), CLR_BLACK);
        Dummy := MkList(H, 8, 44, 320, 222);
        Dummy := MkButton(H, ID_OK, 340, 240, 112, 'Basculer', True);
        Dummy := MkButton(H, ID_B1, 340, 206, 112, 'Nouvelle...', False);
        Dummy := MkButton(H, ID_B2, 340, 172, 112, 'Fusionner', False);
        Dummy := MkButton(H, ID_B3, 340, 138, 112, 'Supprimer', False);
        Dummy := MkButton(H, ID_B4, 340, 104, 112, 'Historique', False);
        Dummy := MkButton(H, ID_CANCEL, 340, 8, 112, 'Fermer', False);
        Lab(8, 14, Acc('Fusionner : dans la branche actuelle'), CLR_DARKGRAY);
      End;
    DM_OPTIONS :
      Begin
        Lab(8, 272, 'Compilateur Zero C# :', CLR_BLACK);
        Dummy := MkEntry(H, ID_E1, 200, 270, 300, CscPath);
        Lab(8, 244, 'Compilateur C++ (CPPC) :', CLR_BLACK);
        Dummy := MkEntry(H, ID_E2, 200, 242, 300, CppcPath);
        Lab(8, 216, 'Git :', CLR_BLACK);
        Dummy := MkEntry(H, ID_E3, 200, 214, 300, GitPath);
        Lab(8, 188, 'Taille des tabulations :', CLR_BLACK);
        Dummy := MkEntry(H, ID_E4, 200, 186, 60, IStr(TabSz));
        Lab(8, 160, 'Nom (Git) :', CLR_BLACK);
        Dummy := MkEntry(H, ID_E5, 200, 158, 300, GitUser);
        Lab(8, 132, 'Courriel (Git) :', CLR_BLACK);
        Dummy := MkEntry(H, ID_E6, 200, 130, 300, GitMail);
        Lab(8, 102, Acc('Plateforme de Zero C# et CPPC pour Any CPU, x86, x64 :'), CLR_BLACK);
        Dummy := MkRadio(H, ID_R1, 8, 78, 120, 'OS/2', DefTarget = TG_OS2, True);
        Dummy := MkRadio(H, ID_R2, 136, 78, 120, 'Windows', DefTarget = TG_WIN, False);
        Dummy := MkRadio(H, ID_R3, 264, 78, 120, 'DOS', DefTarget = TG_DOS, False);
        Dummy := MkCheck(H, ID_C1, 8, 48, 300, Acc('Num^eros de ligne'), ShowLines);
        Dummy := MkButton(H, ID_OK, 316, 8, 88, 'OK', True);
        Dummy := MkButton(H, ID_CANCEL, 412, 8, 88, 'Annuler', False);
      End;
    DM_LIST :
      Begin
        Dummy := MkList(H, 8, 44, 466, 250);
        Case DlgSub Of
          LS_REF : S := 'Ajouter';
          LS_WINDOWS : S := 'Activer';
        Else S := 'Aller';
        End;
        Dummy := MkButton(H, ID_OK, 290, 8, 88, S, True);
        Dummy := MkButton(H, ID_CANCEL, 386, 8, 88, 'Annuler', False);
      End;
    DM_ABOUT :
      Dummy := MkButton(H, ID_OK, 172, 8, 88, 'OK', True);
    DM_DLOAD :
      Begin
        Lab(8, 322, Acc('Projets ^a t^el^echarger (d^ep^ots Git) :'), CLR_BLACK);
        Lab(18, 302, ColL('Nom', 18, False) + ' ' + ColL('Destination', 28, False) + ' ' + Acc('T^el^echarg^e'), CLR_DARKBLUE);
        Dummy := MkList(H, 8, 128, 480, 172);
        Dummy := MkButton(H, ID_OK, 496, 274, 118, Acc('T^el^echarger'), True);
        Dummy := MkButton(H, ID_B1, 496, 240, 118, 'Ajouter...', False);
        Dummy := MkButton(H, ID_B2, 496, 206, 118, 'Modifier...', False);
        Dummy := MkButton(H, ID_B3, 496, 172, 118, 'Supprimer', False);
        Dummy := MkButton(H, ID_B4, 496, 128, 118, Acc('Pr^ed^efinis'), False);
        Dummy := MkButton(H, ID_B5, 496, 42, 118, 'Aide', False);
        Dummy := MkButton(H, ID_CANCEL, 496, 8, 118, 'Fermer', False);
        Lab(8, 8, Acc('Double-clic ou Entr^ee : t^el^echarger.'), CLR_DARKGRAY);
      End;
    DM_DLEDIT :
      Begin
        If (DlAsked >= 0) And (DlAsked < NDl) Then
        Begin
          S := DlList[DlAsked].Name;
          DlgPrompt := DlList[DlAsked].Url;
          DlgDef := DlList[DlAsked].Branch;
          DlgDesc := DlList[DlAsked].Dest;
        End
        Else
        Begin
          S := ''; DlgPrompt := 'https://'; DlgDef := ''; DlgDesc := '';
        End;
        Lab(8, 196, 'Nom :', CLR_BLACK);
        Dummy := MkEntry(H, ID_E1, 208, 194, 336, S);
        Lab(8, 168, Acc('Adresse du d^ep^ot Git :'), CLR_BLACK);
        Dummy := MkEntry(H, ID_E2, 208, 166, 336, DlgPrompt);
        Lab(8, 140, 'Branche (facultatif) :', CLR_BLACK);
        Dummy := MkEntry(H, ID_E3, 208, 138, 160, DlgDef);
        Lab(8, 112, 'Dossier de destination :', CLR_BLACK);
        Dummy := MkEntry(H, ID_E4, 208, 110, 336, DlgDesc);
        DlgDesc := '';
        Lab(8, 82, Acc('Ex. : https://github.com/gladir/boso   \SOURCE\boso'), CLR_DARKGRAY);
        Lab(8, 62, Acc('Sans unit^e : unit^e syst^xme (') + DlDrive + Acc(') ; un nom seul va dans \SOURCE.'), CLR_DARKGRAY);
        Dummy := MkButton(H, ID_OK, 264, 8, 88, 'OK', True);
        Dummy := MkButton(H, ID_CANCEL, 360, 8, 88, 'Annuler', False);
        Dummy := MkButton(H, ID_B5, 456, 8, 88, 'Aide', False);
      End;
  End;
End;

{ logo de la boite A propos : une vitrine (fenetre a quatre carreaux) et
  des lignes de code, dessinee ici (pas de marque d'un autre editeur) }
Procedure PaintAbout(Hps, Hh : LongInt);
Var K, X, Y : LongInt;
Begin
  X := 24; Y := Hh - 132;
  PBox(Hps, X, Y, X + 104, Y + 104, CLR_DARKBLUE);
  PBox(Hps, X + 6, Y + 6, X + 98, Y + 98, CLR_PALEGRAY);
  PBox(Hps, X + 12, Y + 56, X + 49, Y + 92, CLR_CYAN);
  PBox(Hps, X + 55, Y + 56, X + 92, Y + 92, CLR_CYAN);
  PBox(Hps, X + 12, Y + 12, X + 49, Y + 50, CLR_CYAN);
  PBox(Hps, X + 55, Y + 12, X + 92, Y + 50, CLR_CYAN);
  For K := 0 To 3 Do
  Begin
    PBox(Hps, X + 16, Y + 84 - K * 8, X + 30 + (K Mod 3) * 6, Y + 86 - K * 8, CLR_DARKBLUE);
    PBox(Hps, X + 59, Y + 84 - K * 8, X + 70 + (K * 5) Mod 18, Y + 86 - K * 8, CLR_DARKRED);
    PBox(Hps, X + 16 + (K Mod 2) * 6, Y + 42 - K * 8, X + 40, Y + 44 - K * 8, CLR_DARKGREEN);
    PBox(Hps, X + 59, Y + 42 - K * 8, X + 84 - K * 3, Y + 44 - K * 8, CLR_BLACK);
  End;
  PText(Hps, 148, Hh - 44, PRODUCT, CLR_DARKBLUE);
  PText(Hps, 148, Hh - 64, 'Version ' + VERSION + ' pour OS2-Zero', CLR_BLACK);
  PText(Hps, 148, Hh - 92, Acc('Environnement de'), CLR_BLACK);
  PText(Hps, 148, Hh - 110, Acc('d^eveloppement int^egr^e'), CLR_BLACK);
  PText(Hps, 16, Hh - 160, Acc('Solutions .sln/.slnx, projets .csproj et .vcxproj'), CLR_BLACK);
  PText(Hps, 16, Hh - 180, Acc('Compilateurs : Zero C# (CSC) et CPPC'), CLR_BLACK);
  PText(Hps, 16, Hh - 200, Acc('Contr^ole de version : Zero Git (GIT)'), CLR_BLACK);
  PText(Hps, 16, Hh - 228, '(c) 2026 Sylvain Maltais - www.gladir.com', CLR_DARKGRAY);
  PText(Hps, 16, Hh - 248, Acc('^Ecrit en Pascal (OS2PC), un seul fichier.'), CLR_DARKGRAY);
End;

Procedure PaintDescr(Hps : LongInt);
Var S, L : String; Y, K : LongInt;
Begin
  S := DlgDesc + ' ';
  Y := 318;
  L := '';
  While S <> '' Do
  Begin
    K := Pos(' ', S);
    If Length(L) + K > 30 Then
    Begin
      PText(Hps, 284, Y, L, CLR_DARKBLUE);
      Y := Y - 18;
      L := '';
    End;
    L := L + Copy(S, 1, K);
    Delete(S, 1, K);
  End;
  If L <> '' Then PText(Hps, 284, Y, L, CLR_DARKBLUE);
End;

{ ==================================================================== }
{ Actions des boites                                                    }
{ ==================================================================== }

Procedure InputDone(S : String); Forward;
Procedure NewProjDone; Forward;
Procedure ListDone(I : LongInt); Forward;

Procedure DlgCmd(Id : LongInt);
Var S, T : String; I, W, N : LongInt;
Begin
  Case DlgMode Of
    DM_INPUT :
      If Id = ID_OK Then
      Begin
        S := CtlText(ID_E1);
        CloseDlg;
        InputDone(S);
      End
      Else CloseDlg;
    DM_OPEN :
      If Id = ID_OK Then
      Begin
        S := CtlText(ID_E1);
        I := ListSel;
        If (S = '') And (I >= 0) Then S := DlgItems[I];
        If (S = '') And (DlgSub = OP_DIR) Then S := NoTrail(DlgDir);
        OpenChoice(S);
      End
      Else CloseDlg;
    DM_NEWPROJ :
      If Id = ID_OK Then NewProjDone Else CloseDlg;
    DM_NEWITEM :
      If Id = ID_OK Then
      Begin
        I := ListSel;
        S := CtlText(ID_E1);
        If I < 0 Then Exit;
        N := IVal(DlgItems[I]);
        If S = '' Then
        Begin
          If (N = IT_CLASS) Then S := 'Class1' Else If N = IT_IFACE Then S := 'Interface1' Else S := 'Fichier1';
        End;
        W := DlgArg;
        CloseDlg;
        AddNewItem(W, N, S);
      End
      Else CloseDlg;
    DM_FIND :
      Begin
        If Id = ID_CANCEL Then
        Begin
          CloseDlg;
          Exit;
        End;
        FindText := CtlText(ID_E1);
        WrB(LongInt(@TxtBuf), 0);
        Dummy := WinQueryWindowText(WinWindowFromID(DlgCl, ID_E2), 255, LongInt(@TxtBuf));
        ReplText := GetZ(LongInt(@TxtBuf));
        FindCase := CtlChecked(ID_C1);
        FindWord := CtlChecked(ID_C2);
        FindSln := CtlChecked(ID_R2);
        If FindText = '' Then Exit;
        W := ActDoc;
        Case Id Of
          ID_OK :
            If FindSln Then FindInSolution
            Else If W >= 0 Then If FindAgain(W, False) Then ;
          ID_B1 : If W >= 0 Then If FindAgain(W, True) Then ;
          ID_B2 : FindInSolution;
          ID_B3 : If FindSln Then ReplaceInSolution Else If W >= 0 Then ReplaceOne(W);
          ID_B4 :
            If FindSln Then ReplaceInSolution
            Else If W >= 0 Then
            Begin
              N := ReplaceAll(W);
              StatusMsg := IStr(N) + Acc(' remplacement(s)');
            End;
        End;
        Redraw;
      End;
    DM_COMMIT :
      If Id = ID_OK Then
      Begin
        WrB(LongInt(@TxtBuf), 0);
        Dummy := WinQueryWindowText(WinWindowFromID(DlgCl, ID_E1), 255, LongInt(@TxtBuf));
        S := Trim(GetZ(LongInt(@TxtBuf)));
        If S = '' Then Exit;
        I := Ord(CtlChecked(ID_C1));
        CloseDlg;
        GitCommit(S, I = 1);
      End
      Else CloseDlg;
    DM_CLONE :
      If Id = ID_OK Then
      Begin
        S := CtlText(ID_E1);
        T := NoTrail(CtlText(ID_E2));
        If (S = '') Or (T = '') Then Exit;
        { chemin local : le nom du depot si on donne un repertoire existant }
        If DirExists(T) Then
        Begin
          I := Length(S);
          While (I > 0) And (S[I] <> '/') And (S[I] <> '\') And (S[I] <> ':') Do Dec(I);
          T := AddSl(T) + Copy(S, I + 1, 255);
          If EndsWithI(T, '.git') Then T := Copy(T, 1, Length(T) - 4);
        End;
        CloseDlg;
        If Not MakeDirs(DirOf(T)) Then ;
        CloneDest := T;
        OutAdd(OS_GIT, Acc('Clonage de ') + S + ' dans ' + T + '...');
        GitJobIn(DirOf(T), 'clone "' + S + '" "' + T + '"', GA_CLONE);
      End
      Else CloseDlg;
    DM_BRANCH :
      Begin
        I := ListSel;
        If (I >= 0) Then S := DlgItems[I] Else S := '';
        Case Id Of
          ID_OK :
            If S <> '' Then
            Begin
              CloseDlg;
              If Not SaveAll Then ;
              GitJob('checkout "' + S + '"', GA_RELOAD);
            End;
          ID_B1 :
            Begin
              CloseDlg;
              InputDlg(INP_NEWBR, Acc('Nouvelle branche'), Acc('Nom de la branche (cr^e^ee ^a partir de ') + GitBranch + ') :', '');
            End;
          ID_B2 :
            If (S <> '') And (S <> GitBranch) Then
            Begin
              CloseDlg;
              GitJob(GitIdent + 'merge "' + S + '"', GA_RELOAD);
            End;
          ID_B3 :
            If (S <> '') And (S <> GitBranch) Then
              If AskYesNo('Supprimer la branche ' + S + ' ?', 'Git', MB_YESNO Or MB_QUERY) = MBID_YES Then
              Begin
                CloseDlg;
                GitJob('branch -d "' + S + '"', GA_SHOWOUT);
              End;
          ID_B4 :
            If S <> '' Then
            Begin
              CloseDlg;
              DiffTitle := Acc('Historique : ') + S;
              GitJob('log --date=short "--format=%h  %ad  %an  %s" -n 200 "' + S + '"', GA_LOG);
            End;
        Else CloseDlg;
        End;
      End;
    DM_OPTIONS :
      If Id = ID_OK Then
      Begin
        S := CtlText(ID_E1); If S <> '' Then CscPath := S;
        S := CtlText(ID_E2); If S <> '' Then CppcPath := S;
        S := CtlText(ID_E3); If S <> '' Then GitPath := S;
        I := IVal(CtlText(ID_E4));
        If (I >= 1) And (I <= 16) Then TabSz := I;
        GitUser := CtlText(ID_E5);
        GitMail := CtlText(ID_E6);
        If CtlChecked(ID_R2) Then DefTarget := TG_WIN Else If CtlChecked(ID_R3) Then DefTarget := TG_DOS Else DefTarget := TG_OS2;
        ShowLines := CtlChecked(ID_C1);
        CloseDlg;
        IniSave;
        StatusMsg := Acc('Options enregistr^ees');
        Redraw;
      End
      Else CloseDlg;
    DM_LIST :
      If Id = ID_OK Then ListDone(ListSel) Else CloseDlg;
    DM_DLOAD : DlCmd(Id);
    DM_DLEDIT :
      If Id = ID_OK Then DlEditOk
      Else If Id = ID_B5 Then
      Begin
        DlHelp(True);
        DlBack;
        FocusCtl(ID_E1);
      End
      Else
      Begin
        I := DlAsked;
        CloseDlg;
        DlProjDlg(I);
      End;
  Else CloseDlg;
  End;
End;

{ selection dans une liste }
Procedure DlgListSel;
Var I : LongInt;
Begin
  I := ListSel;
  If I < 0 Then Exit;
  Case DlgMode Of
    DM_NEWPROJ :
      Begin
        TplDescSet(IVal(DlgItems[I]));
        If NewTpl = TP_CSLIB Then SetCtlText(ID_E1, FreeName(CtlText(ID_E2), 'ClassLibrary'))
        Else If NewTpl = TP_EMPTY Then SetCtlText(ID_E1, '')
        Else If NewTpl = TP_CPPCON Then SetCtlText(ID_E1, FreeName(CtlText(ID_E2), 'ConsoleCpp'))
        Else SetCtlText(ID_E1, FreeName(CtlText(ID_E2), 'ConsoleApp'));
        If NewTpl = TP_EMPTY Then SetCtlText(ID_E3, FreeName(CtlText(ID_E2), 'Solution'))
        Else SetCtlText(ID_E3, CtlText(ID_E1));
      End;
    DM_OPEN :
      If DlgItems[I][1] <> '\' Then If DlgItems[I] <> '..' Then SetCtlText(ID_E1, DlgItems[I]);
    DM_DLOAD :
      Begin
        DlInfoSet(DlSel);
        DlInfoRedraw;
      End;
  End;
End;

Procedure DlgListEnter;
Var I : LongInt;
Begin
  I := ListSel;
  If I < 0 Then Exit;
  Case DlgMode Of
    DM_OPEN :
      Begin
        SetCtlText(ID_E1, '');
        If (DlgItems[I][1] = '\') Or (DlgItems[I] = '..') Then OpenChoice(DlgItems[I])
        Else OpenChoice(DlgItems[I]);
      End;
    DM_NEWPROJ : FocusCtl(ID_E1);
  Else DlgCmd(ID_OK);
  End;
End;

Function DlgProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, Vk, K : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  DlgProc := 0;
  Case Msg Of
    WM_CREATE : DlgBuild(H);
    WM_PAINT :
      Begin
        Hps := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
        For K := 0 To NLab - 1 Do PText(Hps, LabX[K], LabY[K], LabS[K], LabC[K]);
        If DlgMode = DM_ABOUT Then PaintAbout(Hps, Rc[3]);
        If DlgMode = DM_NEWPROJ Then PaintDescr(Hps);
        If DlgMode = DM_DLOAD Then
          For K := 0 To 3 Do PText(Hps, 8, 104 - K * 20, DlInfo[K], CLR_DARKBLUE);
        Dummy := WinEndPaint(Hps);
      End;
    WM_CONTROL :
      If Lo16(Mp1) = ID_LB Then
      Begin
        If Hi16(Mp1) = LN_ENTER Then DlgListEnter
        Else If Hi16(Mp1) = LN_SELECT Then DlgListSel;
      End;
    WM_COMMAND : DlgCmd(Lo16(Mp1));
    WM_CHAR :
      Begin
        Vk := Hi16(Mp2);
        If ((Lo16(Mp1) And KC_KEYUP) = 0) And ((Lo16(Mp1) And KC_VIRTUALKEY) <> 0) And
           ((Vk = VK_ENTER) Or (Vk = VK_NEWLINE)) Then
        Begin
          If (DlgMode = DM_OPEN) And (WinQueryFocus(HWND_DESKTOP) = DlgLb) Then DlgListEnter
          Else DlgCmd(ID_OK);
          DlgProc := 1;
        End
        Else If ((Lo16(Mp1) And KC_KEYUP) = 0) And ((Lo16(Mp1) And KC_VIRTUALKEY) <> 0) And (Vk = VK_ESC) Then
        Begin
          If DlgMode = DM_DLEDIT Then DlgCmd(ID_CANCEL) Else CloseDlg;
          DlgProc := 1;
        End
        Else If ((Lo16(Mp1) And KC_KEYUP) = 0) And ((Lo16(Mp1) And KC_VIRTUALKEY) <> 0) And (Vk = VK_F1) And
                ((DlgMode = DM_DLOAD) Or (DlgMode = DM_DLEDIT)) Then
        Begin
          DlHelp(DlgMode = DM_DLEDIT);
          DlBack;
          DlgProc := 1;
        End
        Else DlgProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_CLOSE : If DlgMode = DM_DLEDIT Then DlgCmd(ID_CANCEL) Else CloseDlg;
  Else
    DlgProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ ==================================================================== }
{ Suites des boites                                                     }
{ ==================================================================== }

Procedure InputDone(S : String);
Var P, L, C, K : LongInt; Nm, V : String;
Begin
  Case DlgSub Of
    INP_RENAME : RenameRow(S);
    INP_FOLDER : AddNewFolder(InputCtx, S);
    INP_SLNFOLDER : AddSlnFolder(S);
    INP_GOTO :
      If ActDoc >= 0 Then
      Begin
        C := 1;
        K := Pos(',', S);
        If K > 0 Then
        Begin
          C := IVal(Copy(S, K + 1, 255));
          S := Copy(S, 1, K - 1);
        End;
        L := IVal(Trim(S));
        If L > 0 Then GotoLineCol(ActDoc, L, C);
      End;
    INP_ARGS :
      Begin
        RunArgs := S;
        IniSave;
        StatusMsg := Acc('Arguments de la ligne de commande : ') + S;
      End;
    INP_NEWBR :
      If S <> '' Then
      Begin
        For K := 1 To Length(S) Do If S[K] = ' ' Then S[K] := '-';
        GitJob('checkout -b "' + S + '"', GA_RELOAD);
      End;
    INP_PKG :
      If (S <> '') And (InputCtx >= 0) Then
      Begin
        K := Pos(' ', S);
        If K > 0 Then
        Begin
          Nm := Copy(S, 1, K - 1);
          V := Trim(Copy(S, K + 1, 255));
        End
        Else
        Begin
          Nm := S;
          V := '1.0.0';
        End;
        P := InputCtx;
        If CanModel Then ModelDone(ProjAddPackage(P, Nm, V), Acc('Package ajout^e : ') + Nm + ' ' + V);
      End;
  End;
  Redraw;
End;

Procedure ListDone(I : LongInt);
Var Sub, P, Q : LongInt; S : String;
Begin
  Sub := DlgSub;
  P := DlgArg;
  If (I >= 0) And (I < DlgNItems) Then S := DlgItems[I] Else S := '';
  CloseDlg;
  If S = '' Then Exit;
  Case Sub Of
    LS_MEMBERS : If ActDoc >= 0 Then GotoLineCol(ActDoc, IVal(S), 1);
    LS_WINDOWS : Activate(IVal(S));
    LS_REF :
      Begin
        Q := IVal(S);
        If CanModel Then ModelDone(ProjAddRef(P, Q), Acc('R^ef^erence ajout^ee : ') + Prj^[Q].Name);
      End;
  End;
End;

{ resultat d'une boite Ouvrir }
Procedure OpenResult(P : String);
Var Sub, W : LongInt;
Begin
  Sub := DlgSub;
  W := DlgArg;
  If (Sub <> OP_SAVEAS) And (Sub <> OP_DIR) And Not FileExists(P) Then
  Begin
    ShowMsg(Acc('Fichier introuvable : ') + P, PRODUCT, MB_OK Or MB_WARNING);
    Exit;
  End;
  LastDir := DirOf(P);
  CloseDlg;
  Case Sub Of
    OP_SLN : OpenAny(P);
    OP_FILE : If OpenDoc(P, False) >= 0 Then ;
    OP_DIR :
      Begin
        LastDir := AddSl(P);
        If OpenFolder(P) Then ;
      End;
    OP_ADDITEM : AddExistingFile(InputCtx, P);
    OP_ADDPROJ : AddExistingProject(P);
    OP_SAVEAS :
      If (W >= 0) And Wins[W].Used Then
      Begin
        If FileExists(P) And (UpStr(P) <> UpStr(Wins[W].FileName)) Then
          If AskYesNo(Acc('Le fichier ') + P + Acc(' existe d^ej^a. Le remplacer ?'), 'Enregistrer sous',
                      MB_YESNO Or MB_QUERY) <> MBID_YES Then Exit;
        If SaveFile(W, P) Then
        Begin
          Wins[W].FileName := P;
          Wins[W].Caption := '';
          Wins[W].Kind := WK_EDIT;
          Wins[W].ReadOnly := False;
          Wins[W].Lang := LangOf(P);
          Wins[W].StValid := 0;
          StatusMsg := Acc('Enregistr^e : ') + P;
          GitRefresh;
        End;
      End;
  End;
  Redraw;
End;

Procedure SaveAsDlg(W : LongInt);
Var D : String;
Begin
  If W < 0 Then Exit;
  If Wins[W].FileName <> '' Then
  Begin
    DlgDir := DirOf(Wins[W].FileName);
    D := NameOf(Wins[W].FileName);
  End
  Else D := DocTitle(W);
  OpenDlg(OP_SAVEAS, 'Enregistrer sous', D);
  DlgArg := W;
End;

{ premier fichier source d'un projet }
Function FirstItemOf(P : LongInt) : LongInt;
Var K : LongInt;
Begin
  FirstItemOf := -1;
  For K := 0 To NItm - 1 Do
    If (Itm^[K].Proj = P) And (Itm^[K].Kind = IK_COMPILE) Then
    Begin
      FirstItemOf := K;
      Exit;
    End;
End;

{ Creer : projet (et solution) a partir du modele choisi }
Procedure NewProjDone;
Var I, T, P : LongInt; Nm, Loc, SlnN, PDir, SDir, Pf, G, TG, Sln : String; Same, Add, Ok : Boolean;
Begin
  I := ListSel;
  If I < 0 Then Exit;
  T := IVal(DlgItems[I]);
  Nm := CtlText(ID_E1);
  Loc := NoTrail(CtlText(ID_E2));
  SlnN := CtlText(ID_E3);
  Same := CtlChecked(ID_C1);
  Add := ((SolKind = SK_SLN) Or (SolKind = SK_SLNX)) And CtlChecked(ID_C2);
  If (T <> TP_EMPTY) And ((Nm = '') Or (IdentOf(Nm) = '')) Then
  Begin
    ShowMsg('Entrez le nom du projet.', Acc('Cr^eer un projet'), MB_OK Or MB_WARNING);
    Exit;
  End;
  If Loc = '' Then Exit;
  If SlnN = '' Then SlnN := Nm;
  If T = TP_EMPTY Then
  Begin
    { solution vide }
    SDir := AddSl(Loc) + SlnN + '\';
    Sln := SDir + SlnN + '.sln';
    If FileExists(Sln) Then
    Begin
      ShowMsg(Acc('La solution existe d^ej^a : ') + Sln, Acc('Cr^eer un projet'), MB_OK Or MB_WARNING);
      Exit;
    End;
    CloseDlg;
    If Not MakeDirs(SDir) Or Not WriteEmptySln(Sln) Then
    Begin
      ShowMsg(Acc('Cr^eation impossible : ') + Sln + ' ' + EditErr, PRODUCT, MB_OK Or MB_ERROR);
      Exit;
    End;
    If OpenSolution(Sln) Then StatusMsg := Acc('Solution cr^e^ee : ') + Sln;
    Exit;
  End;
  If Add Then
  Begin
    PDir := AddSl(Loc) + Nm + '\';
    If UpStr(AddSl(Loc)) = UpStr(SlnDir) Then PDir := SlnDir + Nm + '\';
  End
  Else If Same Then
  Begin
    SDir := AddSl(Loc) + Nm + '\';
    PDir := SDir;
  End
  Else
  Begin
    SDir := AddSl(Loc) + SlnN + '\';
    PDir := SDir + Nm + '\';
  End;
  If DirExists(PDir) And (FileExists(PDir + Nm + '.csproj') Or FileExists(PDir + Nm + '.vcxproj')) Then
  Begin
    ShowMsg(Acc('Le projet existe d^ej^a : ') + PDir, Acc('Cr^eer un projet'), MB_OK Or MB_WARNING);
    Exit;
  End;
  CloseDlg;
  Pf := CreateProject(T, PDir, Nm, G, TG);
  If Pf = '' Then
  Begin
    ShowMsg(Acc('Cr^eation du projet impossible : ') + EditErr, PRODUCT, MB_OK Or MB_ERROR);
    Exit;
  End;
  If Add Then
  Begin
    Ok := SlnAddProject(Nm, RelPath(SlnDir, Pf), TG, G, '');
    ModelDone(Ok, Acc('Projet ajout^e : ') + Nm);
    SetExp('P' + G, True);
    BuildRows;
    P := ProjByGuid(G);
    If P >= 0 Then
      If FirstItemOf(P) >= 0 Then If OpenDoc(ItemFull(FirstItemOf(P)), True) >= 0 Then ;
    Redraw;
    Exit;
  End;
  Sln := SDir + SlnN + '.sln';
  If Not WriteEmptySln(Sln) Then
  Begin
    ShowMsg(Acc('Cr^eation de la solution impossible : ') + EditErr, PRODUCT, MB_OK Or MB_ERROR);
    Exit;
  End;
  { la solution vide est relue, le projet y est ajoute puis tout est relu }
  If Not OpenSolution(Sln) Then Exit;
  Ok := SlnAddProject(Nm, RelPath(SlnDir, Pf), TG, G, '');
  ModelDone(Ok, Acc('Projet cr^e^e : ') + Pf);
  SetExp('P' + G, True);
  BuildRows;
  P := ProjByGuid(G);
  If P >= 0 Then
  Begin
    StartProj := -1;
    If FirstItemOf(P) >= 0 Then If OpenDoc(ItemFull(FirstItemOf(P)), True) >= 0 Then ;
  End;
  Redraw;
End;


{ ==================================================================== }
{ Menus (gabarit en memoire, WinCreateMenu)                             }
{ ==================================================================== }

Var
  MStkH, MStkN : Array[0..7] Of LongInt;
  MDepth : LongInt;
  CfgNames, PlatNames : Array[0..19] Of String[40];
  NCfgN, NPlatN : LongInt;
  PopKind : LongInt;                   { 1 configurations, 2 plateformes, 3 source de la Sortie }

Procedure MB(V : LongInt);
Begin
  MenuT[MenuLen] := V And 255;
  Inc(MenuLen);
End;

Procedure MW(V : LongInt);
Begin
  MB(V And 255); MB((V Shr 8) And 255);
End;

Procedure MOpen;
Begin
  Inc(MDepth);
  MStkH[MDepth] := MenuLen;
  MStkN[MDepth] := 0;
  MW(0); MW(0); MW(0);
End;

Procedure MClose;
Var H : LongInt;
Begin
  H := MStkH[MDepth];
  WrW(LongInt(@MenuT) + H, MenuLen - H);
  WrW(LongInt(@MenuT) + H + 4, MStkN[MDepth]);
  Dec(MDepth);
End;

Procedure MItem(Style, Attr, Id : LongInt; S : String);
Var K : LongInt;
Begin
  Inc(MStkN[MDepth]);
  MW(Style); MW(Attr); MW(Id);
  If (Style And MIS_SEPARATOR) = 0 Then
  Begin
    For K := 1 To Length(S) Do MB(Ord(S[K]));
    MB(0);
  End;
End;

Procedure MI(Id : LongInt; S, Key : String);
Begin
  If Key <> '' Then S := S + Chr(9) + Key;
  MItem(MIS_TEXT, 0, Id, S);
End;

Procedure MSep;
Begin
  MItem(MIS_SEPARATOR, 0, 0, '');
End;

Procedure MSub(Id : LongInt; S : String);
Begin
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, Id, S);
  MOpen;
End;

Procedure MStart;
Begin
  MenuLen := 0;
  MDepth := -1;
  MOpen;
End;

Function ChkA(B : Boolean) : LongInt;
Begin
  If B Then ChkA := MIA_CHECKED Else ChkA := 0;
End;

Procedure MenuAttr(Id, Mask : LongInt; On : Boolean);
Begin
  If (MenuHw = 0) Or TestMode Then Exit;
  If On Then Dummy := WinSendMsg(MenuHw, MM_SETITEMATTR, Id Or $10000, Mask Or (Mask Shl 16))
  Else Dummy := WinSendMsg(MenuHw, MM_SETITEMATTR, Id Or $10000, Mask);
End;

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

{ configurations et plateformes proposees }
Procedure CfgLists;
Procedure AddC(S : String);
Var K : LongInt;
Begin
  If S = '' Then Exit;
  For K := 0 To NCfgN - 1 Do If UpStr(CfgNames[K]) = UpStr(S) Then Exit;
  If NCfgN < 20 Then Begin CfgNames[NCfgN] := S; Inc(NCfgN); End;
End;
Procedure AddP(S : String);
Var K : LongInt;
Begin
  If S = '' Then Exit;
  For K := 0 To NPlatN - 1 Do If UpStr(PlatNames[K]) = UpStr(S) Then Exit;
  If NPlatN < 20 Then Begin PlatNames[NPlatN] := S; Inc(NPlatN); End;
End;
Var K : LongInt;
Begin
  NCfgN := 0; NPlatN := 0;
  For K := 0 To NSlnCfg - 1 Do
  Begin
    AddC(CfgPart(SlnCfg[K], False));
    AddP(CfgPart(SlnCfg[K], True));
  End;
  AddC('Debug'); AddC('Release');
  If NPlatN = 0 Then AddP('Any CPU');
  AddP('OS/2'); AddP('Windows'); AddP('DOS');
End;

Procedure BuildCfgMenus;
Var Sub, K : LongInt;
Begin
  CfgLists;
  Sub := SubMenu(CM_CFGMGR);
  If Sub <> 0 Then
  Begin
    For K := 0 To 19 Do Dummy := WinSendMsg(Sub, MM_DELETEITEM, CM_CFG0 + K, 0);
    For K := 0 To NCfgN - 1 Do MenuInsert(Sub, MIS_TEXT, ChkA(UpStr(CfgNames[K]) = UpStr(CurCfg)), CM_CFG0 + K, CfgNames[K]);
  End;
  Sub := SubMenu(CM_PLAT0 - 1);
  If Sub <> 0 Then
  Begin
    For K := 0 To 19 Do Dummy := WinSendMsg(Sub, MM_DELETEITEM, CM_PLAT0 + K, 0);
    For K := 0 To NPlatN - 1 Do MenuInsert(Sub, MIS_TEXT, ChkA(UpStr(PlatNames[K]) = UpStr(CurPlat)), CM_PLAT0 + K, PlatNames[K]);
  End;
End;

{ Fenetre : liste des documents }
Procedure UpdateWinMenu;
Var Sub, K, W : LongInt; S : String;
Begin
  Sub := SubMenu(CM_WIN0 - 2);
  If Sub = 0 Then Exit;
  For K := CM_WIN0 - 1 To CM_WIN0 + MAXDOC - 1 Do Dummy := WinSendMsg(Sub, MM_DELETEITEM, K, 0);
  If NTab = 0 Then Exit;
  MenuInsert(Sub, MIS_SEPARATOR, 0, CM_WIN0 - 1, '');
  For K := 0 To NTab - 1 Do
  Begin
    W := TabOrd[K];
    S := DocTitle(W);
    If K < 9 Then S := '~' + IStr(K + 1) + ' ' + S;
    MenuInsert(Sub, MIS_TEXT, ChkA(W = ActDoc), CM_WIN0 + W, Copy(S, 1, 60));
  End;
End;

Procedure MenuStates;
Var Sol, Busy : Boolean;
Begin
  If (MenuHw = 0) Or TestMode Then Exit;
  Sol := (SolKind <> SK_NONE) And (SolKind <> SK_FOLDER);
  Busy := JobBusy Or BuildActive;
  MenuAttr(CM_CANCEL, MIA_DISABLED, Not Busy);
  MenuAttr(CM_VTOOL, MIA_CHECKED, ShowTool);
  MenuAttr(CM_VSTATUS, MIA_CHECKED, ShowStatus);
  MenuAttr(CM_VLINES, MIA_CHECKED, ShowLines);
  MenuAttr(CM_VFULL, MIA_CHECKED, FullScreen);
  MenuAttr(CM_BUILDSLN, MIA_DISABLED, Not Sol);
  MenuAttr(CM_REBUILDSLN, MIA_DISABLED, Not Sol);
  MenuAttr(CM_CLEANSLN, MIA_DISABLED, Not Sol);
  MenuAttr(CM_BUILDPROJ, MIA_DISABLED, Not Sol);
  MenuAttr(CM_REBUILDPROJ, MIA_DISABLED, Not Sol);
  MenuAttr(CM_CLEANPROJ, MIA_DISABLED, Not Sol);
  MenuAttr(CM_RUN, MIA_DISABLED, Not Sol);
  MenuAttr(CM_RUNNODBG, MIA_DISABLED, Not Sol);
  MenuAttr(CM_CLOSESLN, MIA_DISABLED, SolKind = SK_NONE);
  MenuAttr(CM_GINIT, MIA_DISABLED, GitIsRepo Or (SolKind = SK_NONE));
  BuildCfgMenus;
  UpdateWinMenu;
End;

Procedure BuildMenu;
Begin
  MStart;
  { Fichier }
  MSub(100, '~Fichier');
  MI(CM_NEWPROJ, Acc('~Nouveau projet...'), 'Ctrl+Maj+N');
  MI(CM_OPENSLN, '~Ouvrir un projet ou une solution...', 'Ctrl+Maj+O');
  MI(CM_OPENFOLDER, 'Ouvrir un ~dossier...', '');
  MI(CM_OPENFILE, 'Ouvrir un f~ichier...', 'Ctrl+O');
  MI(CM_CLONE, Acc('~Cloner un d^ep^ot...'), '');
  MI(CM_DLOAD, Acc('T^el^ec~harger un projet...'), '');
  MI(CM_STARTWIN, Acc('Fen^xtre de d^e~marrage'), '');
  MSep;
  MSub(130, '~Ajouter');
  MI(CM_ADDNEWPROJ, '~Nouveau projet...', '');
  MI(CM_ADDEXISTPROJ, '~Projet existant...', '');
  MClose;
  MSep;
  MI(CM_NEWFILE, 'Nouveau fichier ~texte', '');
  MI(CM_CLOSE, '~Fermer', 'Ctrl+F4');
  MI(CM_CLOSESLN, 'Fermer la ~solution', '');
  MSep;
  MI(CM_SAVE, '~Enregistrer', 'Ctrl+S');
  MI(CM_SAVEAS, 'Enregistrer so~us...', '');
  MI(CM_SAVEALL, 'Enregistrer ~tout', 'Ctrl+Maj+S');
  MSep;
  MSub(CM_RECMENU, Acc('Solutions et projets ~r^ecents'));
  MItem(MIS_TEXT, MIA_DISABLED, CM_RECNONE, '(aucun)');
  MClose;
  MSep;
  MI(CM_EXIT, '~Quitter', 'Alt+F4');
  MClose;
  { Edition }
  MSub(200, '~Edition');
  MI(CM_UNDO, '~Annuler', 'Ctrl+Z');
  MI(CM_REDO, Acc('~R^etablir'), 'Ctrl+Y');
  MSep;
  MI(CM_CUT, '~Couper', 'Ctrl+X');
  MI(CM_COPY, 'C~opier', 'Ctrl+C');
  MI(CM_PASTE, 'Co~ller', 'Ctrl+V');
  MI(CM_CLEAR, '~Supprimer', 'Suppr');
  MI(CM_SELALL, Acc('~Tout s^electionner'), 'Ctrl+A');
  MSep;
  MI(CM_FIND, 'Rec~hercher...', 'Ctrl+F');
  MI(CM_FINDNEXT, 'Rechercher le ~suivant', 'F3');
  MI(CM_FINDPREV, Acc('Rechercher le ~pr^ec^edent'), 'Maj+F3');
  MI(CM_REPLACE, 'Re~mplacer...', 'Ctrl+H');
  MI(CM_FINDSLN, 'Rechercher dans les fic~hiers...', 'Ctrl+Maj+F');
  MI(CM_GOTO, Acc('~Atteindre la ligne...'), 'Ctrl+G');
  MSep;
  MSub(250, Acc('A~vanc^e'));
  MI(CM_COMMENT, Acc('~Commenter la s^election'), 'Ctrl+K, Ctrl+C');
  MI(CM_UNCOMMENT, Acc('~D^ecommenter la s^election'), 'Ctrl+K, Ctrl+U');
  MI(CM_INDENT, '~Augmenter le retrait', 'Tab');
  MI(CM_UNINDENT, Acc('D~iminuer le retrait'), 'Maj+Tab');
  MI(CM_DELLINE, '~Supprimer la ligne', 'Ctrl+Maj+L');
  MI(CM_MATCH, 'Accolade co~rrespondante', 'Ctrl+]');
  MClose;
  MSep;
  MI(CM_GODEF, Acc('Atteindre la ~d^efinition'), 'F12');
  MI(CM_MEMBERS, '~Liste des membres...', 'Ctrl+J');
  MClose;
  { Affichage }
  MSub(300, '~Affichage');
  MI(CM_VEXPL, '~Explorateur de solutions', 'Ctrl+Alt+L');
  MI(CM_VGIT, 'Modifications ~Git', 'Ctrl+Alt+G');
  MI(CM_VPROP, Acc('Fen^xtre ~Propri^et^es'), 'F4');
  MSep;
  MI(CM_VERR, '~Liste d''erreurs', 'Ctrl+Alt+E');
  MI(CM_VOUT, '~Sortie', 'Ctrl+Alt+O');
  MSep;
  MItem(MIS_TEXT, ChkA(ShowTool), CM_VTOOL, '~Barre d''outils');
  MItem(MIS_TEXT, ChkA(ShowStatus), CM_VSTATUS, Acc('Barre d''^e~tat'));
  MItem(MIS_TEXT, ChkA(ShowLines), CM_VLINES, Acc('~Num^eros de ligne'));
  MSep;
  MItem(MIS_TEXT, 0, CM_VFULL, Acc('Plei~n ^ecran') + Chr(9) + 'Maj+Alt+Entr' + #130 + 'e');
  MClose;
  { Git }
  MSub(350, '~Git');
  MI(CM_GCLONE, Acc('~Cloner un d^ep^ot...'), '');
  MI(CM_GINIT, Acc('Cr^eer un ~d^ep^ot Git...'), '');
  MSep;
  MI(CM_GCOMMIT, '~Valider...', 'Ctrl+Alt+V');
  MI(CM_GCOMMITALL, 'Valider ~tout...', '');
  MI(CM_GSTAGE, '~Indexer', '');
  MI(CM_GUNSTAGE, Acc('~Retirer de l''index'), '');
  MI(CM_GSTAGEALL, 'Indexer t~out', '');
  MI(CM_GUNDO, 'Annuler les ~modifications...', '');
  MSep;
  MI(CM_GFETCH, Acc('R^ec~up^erer (fetch)'), '');
  MI(CM_GPULL, 'Ti~rer (pull)', '');
  MI(CM_GPUSH, 'Envo~yer (push)', '');
  MI(CM_GSYNC, 'Sy~nchroniser (pull puis push)', '');
  MSep;
  MI(CM_GNEWBR, '~Nouvelle branche...', '');
  MI(CM_GBRANCHES, Acc('~G^erer les branches...'), '');
  MSep;
  MI(CM_GHIST, '~Afficher l''historique', '');
  MI(CM_GHISTFILE, 'Historique du ~fichier', '');
  MI(CM_GDIFF, Acc('~Comparer avec la version non modifi^ee'), '');
  MSep;
  MI(CM_GSTATUS, 'Act~ualiser', '');
  MI(CM_GSETTINGS, Acc('~Param^gtres Git...'), '');
  MClose;
  { Projet }
  MSub(400, '~Projet');
  MI(CM_ADDNEWITEM, Acc('Ajouter un ~nouvel ^el^ement...'), 'Ctrl+Maj+A');
  MI(CM_ADDEXISTITEM, Acc('Ajouter un ^el^ement e~xistant...'), 'Maj+Alt+A');
  MI(CM_ADDFOLDER, 'Nouveau ~dossier...', '');
  MI(CM_ADDREF, Acc('Ajouter une ~r^ef^erence de projet...'), '');
  MI(CM_ADDPKG, 'Ajouter un ~package...', '');
  MI(CM_ADDSLNFOLDER, 'Nouveau dossier de ~solution...', '');
  MSep;
  MI(CM_SETSTARTUP, Acc('~D^efinir comme projet de d^emarrage'), '');
  MSep;
  MI(CM_EXCLUDE, '~Exclure du projet', '');
  MI(CM_RENAME, 'Re~nommer...', 'F2');
  MSep;
  MI(CM_EDITPROJ, 'Modifier le ~fichier projet', '');
  MI(CM_PROJPROPS, Acc('~Propri^et^es'), 'Alt+Entr' + #130 + 'e');
  MClose;
  { Generer }
  MSub(500, Acc('G^e~n^erer'));
  MI(CM_BUILDSLN, Acc('~G^en^erer la solution'), 'Ctrl+Maj+B');
  MI(CM_REBUILDSLN, Acc('~R^eg^en^erer la solution'), '');
  MI(CM_CLEANSLN, '~Nettoyer la solution', '');
  MSep;
  MI(CM_BUILDPROJ, Acc('G^en^erer le ~projet'), 'Ctrl+B');
  MI(CM_REBUILDPROJ, Acc('R^eg^en^erer le pro~jet'), '');
  MI(CM_CLEANPROJ, 'Nettoyer le proj~et', '');
  MSep;
  MItem(MIS_TEXT, MIA_DISABLED, CM_CANCEL, Acc('~Annuler la g^en^eration') + Chr(9) + Acc('^Echap'));
  MSep;
  MSub(CM_CFGMGR, '~Configuration');
  MI(CM_CFG0, 'Debug', '');
  MClose;
  MSub(CM_PLAT0 - 1, 'P~lateforme');
  MI(CM_PLAT0, 'Any CPU', '');
  MClose;
  MSep;
  MI(CM_NEXTERR, 'Erreur ~suivante', 'F8');
  MI(CM_PREVERR, Acc('Erreur pr^ec^e~dente'), 'Maj+F8');
  MClose;
  { Deboguer }
  MSub(600, Acc('~D^eboguer'));
  MI(CM_RUN, Acc('~D^emarrer'), 'F5');
  MI(CM_RUNNODBG, Acc('D^emarrer ~sans d^ebogage'), 'Ctrl+F5');
  MSep;
  MI(CM_RUNARGS, '~Arguments de la ligne de commande...', '');
  MClose;
  { Outils }
  MSub(700, '~Outils');
  MI(CM_OPTIONS, '~Options...', '');
  MI(CM_CMDPROMPT, '~Invite de commandes', '');
  MClose;
  { Fenetre }
  MSub(CM_WIN0 - 2, Acc('Fe~n^xtre'));
  MI(CM_NEXTDOC, '~Document suivant', 'Ctrl+F6');
  MI(CM_PREVDOC, Acc('Document ~pr^ec^edent'), 'Ctrl+Maj+F6');
  MI(CM_CLOSEALL, '~Fermer tous les documents', '');
  MI(CM_CLOSEOTHERS, 'Fermer tous ~sauf celui-ci', '');
  MI(CM_WINLIST, Acc('Fen^~xtres...'), '');
  MClose;
  { Aide }
  MSub(900, 'A~ide');
  MI(CM_HELP, '~Aide de ' + PRODUCT, 'F1');
  MI(CM_KEYS, '~Raccourcis clavier', '');
  MSep;
  MI(CM_ABOUT, 'A ~propos de ' + PRODUCT + '...', '');
  MClose;
  MClose;
  MenuHw := WinCreateMenu(Frame, LongInt(@MenuT));
  BuildRecentMenu;
  MenuStates;
End;

{ ==================================================================== }
{ Menus contextuels                                                     }
{ ==================================================================== }

Procedure PopupAt(X, Y : LongInt);
Begin
  MClose;
  If CtxMenu <> 0 Then Dummy := WinDestroyWindow(CtxMenu);
  CtxMenu := WinCreateMenu(HWND_DESKTOP, LongInt(@MenuT));
  { X, Y : haut gauche de la zone client -> coordonnees PM }
  If CtxMenu <> 0 Then Dummy := WinPopupMenu(Client, Client, CtxMenu, X, CH - 1 - Y, 0, 0);
End;

Procedure CtxExplorer(X, Y : LongInt);
Var K : LongInt;
Begin
  K := RowKind;
  MStart;
  Case K Of
    RW_SOL :
      If SolKind = SK_FOLDER Then
      Begin
        MI(CM_REVEAL, 'Ouvrir le dossier dans l''~Explorateur', '');
        MI(CM_REFRESH, 'Act~ualiser', '');
        MI(CM_CLOSESLN, '~Fermer le dossier', '');
      End
      Else
      Begin
        MI(CM_BUILDSLN, Acc('~G^en^erer la solution'), 'Ctrl+Maj+B');
        MI(CM_REBUILDSLN, Acc('~R^eg^en^erer la solution'), '');
        MI(CM_CLEANSLN, '~Nettoyer la solution', '');
        MSep;
        MSub(940, '~Ajouter');
        MI(CM_ADDNEWPROJ, '~Nouveau projet...', '');
        MI(CM_ADDEXISTPROJ, '~Projet existant...', '');
        MI(CM_ADDSLNFOLDER, 'Nouveau ~dossier de solution...', '');
        MClose;
        MSep;
        MI(CM_GINIT, Acc('Cr^eer un d^ep^ot ~Git...'), '');
        MI(CM_REVEAL, 'Ouvrir le dossier dans l''~Explorateur', '');
        MI(CM_COLLAPSE, Acc('~R^eduire tout'), '');
        MSep;
        MI(CM_PROPSEL, Acc('~Propri^et^es'), 'F4');
      End;
    RW_SFOLDER :
      Begin
        MSub(940, '~Ajouter');
        MI(CM_ADDNEWITEM, Acc('Nouvel ^~el^ement...'), '');
        MI(CM_ADDEXISTITEM, Acc('^El^ement e~xistant...'), '');
        MI(CM_ADDNEWPROJ, '~Nouveau projet...', '');
        MI(CM_ADDEXISTPROJ, '~Projet existant...', '');
        MI(CM_ADDSLNFOLDER, 'Nouveau ~dossier de solution...', '');
        MClose;
        MSep;
        MI(CM_RENAME, 'Re~nommer', 'F2');
        MI(CM_REMOVEPROJ, '~Supprimer', 'Suppr');
        MSep;
        MI(CM_PROPSEL, Acc('~Propri^et^es'), 'F4');
      End;
    RW_PROJ :
      Begin
        MI(CM_BUILDSEL, Acc('~G^en^erer'), '');
        MI(CM_REBUILDPROJ, Acc('~R^eg^en^erer'), '');
        MI(CM_CLEANPROJ, '~Nettoyer', '');
        MSep;
        MSub(940, '~Ajouter');
        MI(CM_ADDNEWITEM, Acc('Nouvel ^~el^ement...'), 'Ctrl+Maj+A');
        MI(CM_ADDEXISTITEM, Acc('^El^ement e~xistant...'), 'Maj+Alt+A');
        MI(CM_ADDFOLDER, 'Nouveau ~dossier', '');
        MI(CM_ADDREF, Acc('~R^ef^erence de projet...'), '');
        MI(CM_ADDPKG, '~Package...', '');
        MClose;
        MSep;
        MI(CM_SETSTARTUP, Acc('~D^efinir comme projet de d^emarrage'), '');
        MI(CM_EDITPROJ, 'Modifier le ~fichier projet', '');
        MSep;
        MI(CM_RENAME, 'Re~nommer', 'F2');
        MI(CM_REMOVEPROJ, 'Supprimer de la ~solution', 'Suppr');
        MI(CM_REVEAL, 'Ouvrir le dossier dans l''~Explorateur', '');
        MSep;
        MI(CM_PROPSEL, Acc('~Propri^et^es'), 'Alt+Entr' + #130 + 'e');
      End;
    RW_PFOLDER :
      Begin
        MSub(940, '~Ajouter');
        MI(CM_ADDNEWITEM, Acc('Nouvel ^~el^ement...'), '');
        MI(CM_ADDEXISTITEM, Acc('^El^ement e~xistant...'), '');
        MI(CM_ADDFOLDER, 'Nouveau ~dossier', '');
        MClose;
        MSep;
        MI(CM_REVEAL, 'Ouvrir le dossier dans l''~Explorateur', '');
        MI(CM_PROPSEL, Acc('~Propri^et^es'), 'F4');
      End;
    RW_FILE, RW_SOLITEM, RW_FE :
      Begin
        MI(CM_OPENITEM, '~Ouvrir', Acc('Entr^ee'));
        MSep;
        If K = RW_FILE Then MI(CM_EXCLUDE, '~Exclure du projet', '');
        If K = RW_SOLITEM Then MI(CM_EXCLUDE, '~Retirer de la solution', '');
        If K <> RW_FE Then MI(CM_RENAME, 'Re~nommer', 'F2');
        If K = RW_FILE Then MI(CM_DELFILE, '~Supprimer', 'Suppr');
        MSep;
        MI(CM_COPYPATH, 'Copier le ~chemin complet', '');
        MI(CM_REVEAL, 'Ouvrir le dossier dans l''~Explorateur', '');
        If GitIsRepo Then
        Begin
          MSep;
          MI(CM_GSTAGE, '~Indexer (Git)', '');
          MI(CM_GDIFF, Acc('Co~mparer avec la version non modifi^ee'), '');
          MI(CM_GHISTFILE, '~Historique Git', '');
          MI(CM_GUNDO, 'Annuler les modifications...', '');
        End;
        MSep;
        MI(CM_PROPSEL, Acc('~Propri^et^es'), 'F4');
      End;
    RW_REF :
      Begin
        MI(CM_REMOVEREF, '~Supprimer', 'Suppr');
        MI(CM_PROPSEL, Acc('~Propri^et^es'), 'F4');
      End;
    RW_DEPS, RW_DEPGRP :
      Begin
        MI(CM_ADDREF, Acc('Ajouter une ~r^ef^erence de projet...'), '');
        MI(CM_ADDPKG, 'Ajouter un ~package...', '');
      End;
  Else
    Begin
      MI(CM_OPENSLN, '~Ouvrir un projet ou une solution...', '');
      MI(CM_NEWPROJ, '~Nouveau projet...', '');
    End;
  End;
  PopupAt(X, Y);
End;

Procedure CtxEditor(X, Y : LongInt);
Var A : LongInt;
Begin
  MStart;
  MI(CM_GODEF, Acc('Atteindre la ~d^efinition'), 'F12');
  MI(CM_MEMBERS, '~Liste des membres...', 'Ctrl+J');
  MSep;
  If (ActDoc >= 0) And HasSel(ActDoc) Then A := 0 Else A := MIA_DISABLED;
  MItem(MIS_TEXT, 0, CM_CUT, '~Couper' + Chr(9) + 'Ctrl+X');
  MItem(MIS_TEXT, 0, CM_COPY, 'C~opier' + Chr(9) + 'Ctrl+C');
  MItem(MIS_TEXT, 0, CM_PASTE, 'Co~ller' + Chr(9) + 'Ctrl+V');
  MSep;
  MI(CM_COMMENT, Acc('Co~mmenter la s^election'), 'Ctrl+K, Ctrl+C');
  MI(CM_UNCOMMENT, Acc('~D^ecommenter la s^election'), 'Ctrl+K, Ctrl+U');
  MSep;
  MI(CM_FIND, 'Rec~hercher...', 'Ctrl+F');
  MI(CM_GOTO, Acc('~Atteindre la ligne...'), 'Ctrl+G');
  If GitIsRepo Then
  Begin
    MSep;
    MI(CM_GDIFF, Acc('Comparer avec la version non modifi^ee (Git)'), '');
  End;
  If A = 0 Then ;
  PopupAt(X, Y);
End;

Procedure CtxBottom(X, Y : LongInt);
Begin
  MStart;
  If BottomTab = BT_ERR Then
  Begin
    MI(CM_ERRGO, Acc('~Aller ^a l''emplacement'), Acc('Entr^ee'));
    MI(CM_ERRCOPY, '~Copier', 'Ctrl+C');
    MSep;
    MI(CM_NEXTERR, 'Erreur ~suivante', 'F8');
    MI(CM_PREVERR, Acc('Erreur ~pr^ec^edente'), 'Maj+F8');
    MSep;
    MItem(MIS_TEXT, ChkA(FiltErr), CM_ERRFE, '~Erreurs');
    MItem(MIS_TEXT, ChkA(FiltWarn), CM_ERRFW, '~Avertissements');
    MItem(MIS_TEXT, ChkA(FiltMsg), CM_ERRFM, '~Messages');
  End
  Else
  Begin
    MI(CM_ERRGO, Acc('~Aller ^a l''emplacement'), Acc('Entr^ee'));
    MI(CM_OUTCOPY, '~Copier la ligne', 'Ctrl+C');
    MI(CM_OUTCLEAR, '~Effacer tout', '');
    MSep;
    MItem(MIS_TEXT, ChkA(OutSrc = OS_BUILD), CM_OUTBUILD, Acc('Sortie : ~G^en^erer'));
    MItem(MIS_TEXT, ChkA(OutSrc = OS_GIT), CM_OUTGIT, 'Sortie : G~it');
    MItem(MIS_TEXT, ChkA(OutSrc = OS_FIND), CM_OUTGIT + 10, Acc('Sortie : ~R^esultats de la recherche'));
  End;
  PopupAt(X, Y);
End;

Procedure CtxGit(X, Y : LongInt);
Var Kind, Idx : LongInt;
Begin
  Kind := GitRow(GSel, Idx);
  MStart;
  If Kind >= 2 Then
  Begin
    MI(CM_GITOPENSEL, '~Ouvrir', '');
    MI(CM_GDIFF, Acc('~Comparer avec la version non modifi^ee'), '');
    MSep;
    If Kind = 2 Then MI(CM_GUNSTAGE, Acc('~Retirer de l''index'), '') Else MI(CM_GSTAGE, '~Indexer', '');
    MI(CM_GUNDO, 'Annuler les ~modifications...', '');
    MI(CM_GHISTFILE, '~Historique du fichier', '');
    MSep;
  End;
  MI(CM_GCOMMIT, '~Valider...', '');
  MI(CM_GCOMMITALL, 'Valider ~tout...', '');
  MI(CM_GSTAGEALL, 'Indexer t~out', '');
  MI(CM_GSTATUS, 'Act~ualiser', '');
  PopupAt(X, Y);
End;

{ listes deroulantes de la barre d'outils et de la Sortie }
Procedure PopList(Kind, X, Y : LongInt);
Var K : LongInt;
Begin
  PopKind := Kind;
  CfgLists;
  MStart;
  Case Kind Of
    1 : For K := 0 To NCfgN - 1 Do MItem(MIS_TEXT, ChkA(UpStr(CfgNames[K]) = UpStr(CurCfg)), CM_CFG0 + K, CfgNames[K]);
    2 : For K := 0 To NPlatN - 1 Do MItem(MIS_TEXT, ChkA(UpStr(PlatNames[K]) = UpStr(CurPlat)), CM_PLAT0 + K, PlatNames[K]);
  Else
    Begin
      MItem(MIS_TEXT, ChkA(OutSrc = OS_BUILD), CM_OUTBUILD, Acc('G^en^erer'));
      MItem(MIS_TEXT, ChkA(OutSrc = OS_GIT), CM_OUTGIT, 'Git');
      MItem(MIS_TEXT, ChkA(OutSrc = OS_FIND), CM_OUTGIT + 10, Acc('R^esultats de la recherche'));
    End;
  End;
  PopupAt(X, Y);
End;

{ ==================================================================== }
{ Aide                                                                  }
{ ==================================================================== }

Procedure HelpLines(W : LongInt; Keys : Boolean);
Procedure L(S : String);
Begin
  ViewLine(W, Acc(S));
End;
Begin
  If Keys Then
  Begin
    L('# Raccourcis clavier de Vitrine Studio');
    L('');
    L('Fichier      Ctrl+Maj+N nouveau projet   Ctrl+Maj+O ouvrir une solution   Ctrl+O ouvrir un fichier');
    L('             Ctrl+S enregistrer   Ctrl+Maj+S enregistrer tout   Ctrl+F4 fermer   Alt+F4 quitter');
    L('Edition      Ctrl+Z annuler   Ctrl+Y r^etablir   Ctrl+X/C/V couper, copier, coller   Ctrl+A tout');
    L('             Ctrl+F rechercher   F3 / Maj+F3 suivant, pr^ec^edent   Ctrl+H remplacer');
    L('             Ctrl+Maj+F rechercher dans les fichiers   Ctrl+G atteindre la ligne');
    L('             Ctrl+K, Ctrl+C commenter   Ctrl+K, Ctrl+U d^ecommenter   Tab / Maj+Tab retrait');
    L('             Ctrl+Maj+L supprimer la ligne   Ctrl+] accolade correspondante   Ins insertion/refrappe');
    L('             F12 atteindre la d^efinition   Ctrl+J liste des membres');
    L('Affichage    Ctrl+Alt+L Explorateur de solutions   Ctrl+Alt+G Modifications Git   F4 Propri^et^es');
    L('             Ctrl+Alt+E Liste d''erreurs   Ctrl+Alt+O Sortie   Maj+Alt+Entr^ee plein ^ecran');
    L('G^en^erer     Ctrl+Maj+B g^en^erer la solution   Ctrl+B g^en^erer le projet   ^Echap annuler');
    L('             F8 / Maj+F8 erreur suivante, pr^ec^edente');
    L('D^eboguer     F5 d^emarrer   Ctrl+F5 d^emarrer sans d^ebogage');
    L('Git          Ctrl+Alt+V valider');
    L('Explorateur  fl^eches, Entr^ee ouvrir, Suppr exclure ou retirer, F2 renommer, + / - d^evelopper');
    L('Fen^xtre      Ctrl+F6 / Ctrl+Maj+F6 document suivant, pr^ec^edent   F6 panneau suivant');
    L('             Maj+F10 menu contextuel');
    Exit;
  End;
  L('# Aide de Vitrine Studio');
  L('');
  L('Vitrine Studio est l''environnement de d^eveloppement d''OS2-Zero : il ouvre les');
  L('solutions de Visual Studio (.sln, .slnx) et leurs projets C# (.csproj) et C++ (.vcxproj),');
  L('les g^en^ere avec Zero C# (C:\CSC.EXE) et CPPC (C:\CPPC.EXE) et g^ere le contr^ole de version');
  L('avec Zero Git (C:\GIT.EXE).');
  L('');
  L('## Fen^xtre de d^emarrage');
  L('Cloner un d^ep^ot, ouvrir un projet ou une solution, ouvrir un dossier local, cr^eer un');
  L('projet, t^el^echarger un projet, ou reprendre une solution r^ecente.');
  L('');
  L('## T^el^echarger un projet');
  L('Fen^xtre de d^emarrage (T^el^echarger un projet...) ou Fichier, T^el^echarger un projet...');
  L('La liste contient deux projets pr^ed^efinis : boso (https://github.com/gladir/boso, dossier');
  L('\SOURCE\boso) et CRM-DarkSlateBlue (https://github.com/gladir/CRM-DarkSlateBlue, dossier');
  L('\SOURCE\CRM-DarkSlateBlue). T^el^echarger (ou double-clic) clone le d^ep^ot avec Zero Git sans');
  L('bloquer le bureau (barre d''^etat : Ko ^ecrits, ^Echap : annuler) ; d^ej^a t^el^echarg^e : git pull.');
  L('Ajouter, Modifier : nom, adresse du d^ep^ot, branche (facultative), dossier. Supprimer retire');
  L('le projet de la liste sans effacer ses fichiers. Pr^ed^efinis remet boso et CRM-DarkSlateBlue.');
  L('Un dossier sans unit^e va sur l''unit^e syst^xme : C: sur un disque dur, D: sur le CD en direct');
  L('(sans disque dur, D: est un disque virtuel de 4 Mo : trop petit pour ces projets).');
  L('');
  L('## Explorateur de solutions');
  L('Solution, dossiers de solution, projets, D^ependances (r^ef^erences de projet, packages,');
  L('frameworks), dossiers et fichiers. Double-clic : ouvrir. Clic droit : G^en^erer, Ajouter,');
  L('D^efinir comme projet de d^emarrage, Renommer, Exclure, Supprimer, Propri^et^es...');
  L('Le projet de d^emarrage est soulign^e. Les lettres ^a droite donnent l''^etat Git : M modifi^e,');
  L('+ nouveau ou ajout^e, D supprim^e.');
  L('');
  L('## G^en^eration');
  L('Les projets sont g^en^er^es dans l''ordre de leurs d^ependances. Projet C# :');
  L('  CSC /nologo /prg /fullpaths /platform:os2 /out:bin\Debug\Nom.exe /define:DEBUG;TRACE');
  L('  /debug+ fichiers... (Release : /optimize+). Zero C# ne produit que des ex^ecutables :');
  L('  une biblioth^gque de classes est v^erifi^ee seule (/syntaxonly) et compil^ee avec les');
  L('  projets qui la r^ef^erencent (ses fichiers sont ajout^es ^a leur ligne de commande).');
  L('Projet C++ : CPPC /NOLOGO /PRG /T:OS2 /O:Debug\Nom.exe /D:_DEBUG /I:... fichiers .cpp.');
  L('Plateformes : Any CPU, x86, x64 -> plateforme par d^efaut (Outils, Options) ; OS/2, Windows');
  L('et DOS choisissent la cible de Zero C# et de CPPC.');
  L('Les erreurs vont dans la Liste d''erreurs : double-clic ou F8 pour y aller.');
  L('');
  L('## D^emarrer');
  L('Ctrl+F5 g^en^ere au besoin puis lance le projet de d^emarrage dans une session OS/2 en');
  L('fen^xtre, avec une pause ^a la fin. F5 fait de m^xme : Vitrine Studio n''a pas de');
  L('d^ebogueur (pas de points d''arr^xt).');
  L('');
  L('## Git');
  L('Menu Git et fen^xtre Modifications Git : indexer, retirer de l''index, valider, valider');
  L('tout, tirer, envoyer, r^ecup^erer, branches, historique, comparaison (diff).');
  L('Les messages d''erreur de git (sortie d''erreur) restent dans la console : la Sortie');
  L('affiche le code de retour.');
  L('');
  L('## Limites');
  L('Lignes de 250 caract^gres au plus (au-del^a, le fichier s''ouvre en lecture seule).');
  L('Les tabulations sont remplac^ees par des espaces ^a l''ouverture.');
  L('Pas de d^ebogueur, pas de packages NuGet (affich^es, non utilis^es par Zero C#).');
End;

Procedure ShowHelp(Keys : Boolean);
Var W : LongInt; T : String;
Begin
  If Keys Then T := 'Raccourcis clavier' Else T := 'Aide de ' + PRODUCT;
  W := FindCaption(T);
  If W >= 0 Then
  Begin
    Activate(W);
    Exit;
  End;
  W := ViewText(T, LG_MD);
  If W < 0 Then Exit;
  HelpLines(W, Keys);
  Activate(W);
End;

{ ==================================================================== }
{ Invite de commandes (session OS/2 en fenetre dans le repertoire)      }
{ ==================================================================== }

Procedure CmdPrompt;
Var Rc, S, Hc : LongInt; Res : Array[0..1] Of LongInt; Cmd, D : String;
Begin
  Cmd := GetEnv('COMSPEC');
  If (Cmd = '') Or Not FileExists(Cmd) Then Cmd := 'C:\CMD.EXE';
  If SolKind <> SK_NONE Then D := SlnDir Else D := WorkDir;
  ArgBegin(Cmd);
  {$IFDEF OS2PC}
  S := KSes(4, Z('Invite de commandes'), 0);
  If S < 0 Then Exit;
  GoDir(D);
  Dummy := KSes(12, S, 0);
  Res[0] := 0; Res[1] := 0;
  Rc := DosExecPgm(LongInt(@FailBuf), 64, 4, LongInt(@ArgBuf), 0, LongInt(@Res), Z(Cmd));
  GoDir(WorkDir);
  If Rc <> 0 Then
  Begin
    Dummy := KSes(12, -1, 0);
    Dummy := KSes(17, S, 0);
    Exit;
  End;
  If Not ShieldOk Then
  Begin
    Dummy := WinInitShield(Hab, Hmq);
    ShieldOk := True;
  End;
  Hc := 0;
  If WinCreateConsole(HWND_DESKTOP, Z('Invite de commandes - ' + D), 1 Or 2 Or (S Shl 8), LongInt(@Hc)) <> 0 Then
    Dummy := KSes(3, S, 0);
  {$ENDIF}
End;

{ ==================================================================== }
{ Commandes                                                             }
{ ==================================================================== }

Procedure Quit;
Var K : LongInt;
Begin
  For K := 0 To MAXDOC - 1 Do
    If Wins[K].Used Then
      If Not CloseDoc(K) Then Exit;
  If JobBusy Then
  Begin
    JobKilled := True;
    {$IFDEF OS2PC}
    Dummy := DosKillProcess(1, JobPid);
    {$ENDIF}
  End;
  IniSave;
  Dummy := WinPostMsg(Client, WM_QUIT, 0, 0);
End;

Procedure ShowRightTab(T : LongInt);
Begin
  RightTab := T;
  ShowRight := True;
  FullScreen := False;
  StartMode := False;
  Focus := FP_RIGHT;
  If T = RT_GIT Then GitRefresh;
  Redraw;
End;

Procedure EditCmd(Id : LongInt);
Var W : LongInt;
Begin
  W := ActDoc;
  If W < 0 Then Exit;
  Case Id Of
    CM_COPY : CopySel(W);
    CM_SELALL : SelectAll(W);
    CM_MATCH : GoMatch(W);
  Else
    Begin
      If Not CanEdit(W) Then Exit;
      UndoBegin(W, False);
      Case Id Of
        CM_CUT : CutSel(W);
        CM_PASTE : Paste(W);
        CM_CLEAR : If Not DeleteSel(W) Then DeleteChar(W);
        CM_COMMENT : CommentBlock(W, True);
        CM_UNCOMMENT : CommentBlock(W, False);
        CM_INDENT : IndentBlock(W, 1);
        CM_UNINDENT : IndentBlock(W, -1);
        CM_DELLINE : DeleteLine(W);
      End;
    End;
  End;
  Redraw;
End;

Procedure Command(Id : LongInt);
Var W, P, K : LongInt; S : String; St : Boolean;
Begin
  W := ActDoc;
  If (Id >= CM_REC0) And (Id < CM_REC0 + MAXREC) Then
  Begin
    S := Recent[Id - CM_REC0 + 1];
    If S <> '' Then OpenAny(S);
    MenuStates;
    Exit;
  End;
  If (Id >= CM_CFG0) And (Id < CM_CFG0 + 20) Then
  Begin
    CfgLists;
    If Id - CM_CFG0 < NCfgN Then CurCfg := CfgNames[Id - CM_CFG0];
    StatusMsg := 'Configuration : ' + CurCfg;
    MenuStates;
    Redraw;
    Exit;
  End;
  If (Id >= CM_PLAT0) And (Id < CM_PLAT0 + 20) Then
  Begin
    CfgLists;
    If Id - CM_PLAT0 < NPlatN Then CurPlat := PlatNames[Id - CM_PLAT0];
    StatusMsg := 'Plateforme : ' + CurPlat;
    MenuStates;
    Redraw;
    Exit;
  End;
  If (Id >= CM_WIN0) And (Id < CM_WIN0 + MAXDOC) Then
  Begin
    Activate(Id - CM_WIN0);
    MenuStates;
    Exit;
  End;
  Case Id Of
    { Fichier }
    CM_NEWPROJ : NewProjDlg(False);
    CM_ADDNEWPROJ : If CanModel Then NewProjDlg(True);
    CM_OPENSLN : OpenDlg(OP_SLN, 'Ouvrir un projet ou une solution', '');
    CM_OPENFOLDER : OpenDlg(OP_DIR, 'Ouvrir un dossier', '');
    CM_OPENFILE : OpenDlg(OP_FILE, 'Ouvrir un fichier', '');
    CM_ADDEXISTPROJ : If CanModel Then OpenDlg(OP_ADDPROJ, 'Ajouter un projet existant', '');
    CM_CLONE, CM_GCLONE : CloneDlg;
    CM_DLOAD : DlProjDlg(-1);
    CM_STARTWIN :
      Begin
        StartMode := True;
        Redraw;
      End;
    CM_NEWFILE :
      Begin
        P := NewFilledDoc(64);
        If P >= 0 Then
        Begin
          Inc(UntitledSeq);
          Wins[P].Untitled := UntitledSeq;
          Wins[P].Caption := 'SansNom' + IStr(UntitledSeq) + '.txt';
          UndoOff := True;
          If DocIns(P, 0, '') Then ;
          UndoOff := False;
          Wins[P].Modified := False;
          Activate(P);
        End;
      End;
    CM_CLOSE : If W >= 0 Then If CloseDoc(W) Then ;
    CM_CLOSESLN : If CloseSolution Then StatusMsg := Acc('Solution ferm^ee');
    CM_SAVE : If W >= 0 Then If SaveDoc(W) Then ;
    CM_SAVEAS : If W >= 0 Then SaveAsDlg(W);
    CM_SAVEALL : If SaveAll Then StatusMsg := Acc('Tout est enregistr^e');
    CM_EXIT : Quit;
    { Edition }
    CM_UNDO, CM_REDO :
      If (W >= 0) And (Wins[W].Kind = WK_EDIT) Then
      Begin
        If Not UndoStep(W, Id = CM_REDO) Then
        Begin
          If Id = CM_UNDO Then StatusMsg := Acc('Rien ^a annuler') Else StatusMsg := Acc('Rien ^a r^etablir');
        End;
        ClampCursor(W);
        ShowCursor(W);
        Redraw;
      End;
    CM_CUT, CM_COPY, CM_PASTE, CM_CLEAR, CM_SELALL, CM_COMMENT, CM_UNCOMMENT, CM_INDENT, CM_UNINDENT,
    CM_MATCH, CM_DELLINE : EditCmd(Id);
    CM_FIND : FindDlg(False);
    CM_REPLACE : FindDlg(True);
    CM_FINDSLN :
      Begin
        FindSln := True;
        FindDlg(False);
      End;
    CM_FINDNEXT, CM_FINDPREV :
      If FindText = '' Then FindDlg(False)
      Else If W >= 0 Then If FindAgain(W, Id = CM_FINDPREV) Then ;
    CM_GOTO :
      If W >= 0 Then InputDlg(INP_GOTO, Acc('Atteindre la ligne'),
                              'Ligne (1 - ' + IStr(Wins[W].NLines) + ') ou ligne,colonne :', IStr(Wins[W].CY + 1));
    CM_GODEF : GoToDefinition;
    CM_MEMBERS : MembersDlg;
    { Affichage }
    CM_VEXPL : ShowRightTab(RT_EXPL);
    CM_VGIT : ShowRightTab(RT_GIT);
    CM_VPROP, CM_PROPSEL, CM_PROJPROPS : ShowRightTab(RT_PROP);
    CM_VERR :
      Begin
        Focus := FP_BOTTOM;
        ShowErrors;
      End;
    CM_VOUT :
      Begin
        Focus := FP_BOTTOM;
        ShowOutput(OutSrc);
      End;
    CM_VTOOL : Begin ShowTool := Not ShowTool; Redraw; End;
    CM_VSTATUS : Begin ShowStatus := Not ShowStatus; Redraw; End;
    CM_VLINES : Begin ShowLines := Not ShowLines; Redraw; End;
    CM_VFULL : Begin FullScreen := Not FullScreen; Focus := FP_DOC; Redraw; End;
    { Git }
    CM_GINIT : GitInit;
    CM_GCOMMIT : CommitDlg(False);
    CM_GCOMMITALL : CommitDlg(True);
    CM_GSTAGE : GitStage(False);
    CM_GUNSTAGE : GitStage(True);
    CM_GSTAGEALL : If GitReady(True) Then GitJob('add -A', GA_SHOWOUT);
    CM_GUNDO : GitUndoFile;
    CM_GFETCH : If GitReady(True) Then GitJob('fetch', GA_SHOWOUT);
    CM_GPULL : If GitReady(True) Then Begin If SaveAll Then ; GitJob(GitIdent + 'pull', GA_RELOAD); End;
    CM_GPUSH : If GitReady(True) Then GitJob('push', GA_SHOWOUT);
    CM_GSYNC :
      If GitReady(True) Then
      Begin
        JobAdd(JK_GIT, 0, GA_SHOWOUT, GitRoot, GitIdent + 'pull');
        GitJob('push', GA_RELOAD);
      End;
    CM_GNEWBR :
      If GitReady(True) Then
        InputDlg(INP_NEWBR, Acc('Nouvelle branche'), Acc('Nom de la branche (cr^e^ee ^a partir de ') + GitBranch + ') :', '');
    CM_GBRANCHES : If GitReady(True) Then GitJob('branch --list', GA_BRANCHES);
    CM_GHIST : GitHistory(False);
    CM_GHISTFILE : GitHistory(True);
    CM_GDIFF, CM_GITDIFFSEL : GitDiffSel;
    CM_GITOPENSEL :
      Begin
        S := GitSelFile(St);
        If (S <> '') And FileExists(S) Then If OpenDoc(S, False) >= 0 Then ;
      End;
    CM_GSTATUS :
      If GitReady(True) Then
      Begin
        GitDetect;
        GitJob('status', GA_SHOWOUT);
      End;
    CM_GSETTINGS : OptionsDlg;
    { Projet }
    CM_ADDNEWITEM :
      If CanModel Then
      Begin
        P := SelProject;
        If (RowKind = RW_SFOLDER) Then P := RowRef;
        If P < 0 Then ShowMsg(Acc('Choisissez un projet dans l''Explorateur de solutions.'), PRODUCT, MB_OK Or MB_INFORMATION)
        Else NewItemDlg(P);
      End;
    CM_ADDEXISTITEM :
      If CanModel Then
      Begin
        P := SelProject;
        If (RowKind = RW_SFOLDER) Then P := RowRef;
        If P < 0 Then Exit;
        InputCtx := P;
        If Prj^[P].Kind <> PK_FOLDER Then DlgDir := Prj^[P].Dir;
        OpenDlg(OP_ADDITEM, Acc('Ajouter un ^el^ement existant - ') + Prj^[P].Name, '');
      End;
    CM_ADDFOLDER :
      If CanModel Then
      Begin
        P := SelProject;
        If P < 0 Then Exit;
        InputCtx := P;
        InputDlg(INP_FOLDER, 'Nouveau dossier', 'Nom du dossier :', 'NouveauDossier');
      End;
    CM_ADDSLNFOLDER : If CanModel Then InputDlg(INP_SLNFOLDER, 'Nouveau dossier de solution', 'Nom :', 'Dossier de solution1');
    CM_ADDREF :
      If CanModel Then
      Begin
        P := SelProject;
        If P >= 0 Then RefDlg(P);
      End;
    CM_ADDPKG :
      If CanModel Then
      Begin
        P := SelProject;
        If (P < 0) Or Not IsCsKind(Prj^[P].Kind) Then Exit;
        InputCtx := P;
        InputDlg(INP_PKG, 'Ajouter un package', 'Nom et version du package (ex. Newtonsoft.Json 13.0.3) :', '');
      End;
    CM_SETSTARTUP : SetStartup(SelProject);
    CM_EXCLUDE, CM_REMOVEPROJ, CM_REMOVEREF : ExcludeRow(False);
    CM_DELFILE : ExcludeRow(True);
    CM_RENAME :
      If (RowKind = RW_FILE) Or (RowKind = RW_PROJ) Or (RowKind = RW_SFOLDER) Then
      Begin
        If RowKind = RW_FILE Then S := NameOf(Itm^[RowRef].Rel) Else S := Prj^[RowRef].Name;
        InputDlg(INP_RENAME, 'Renommer', 'Nouveau nom :', S);
      End;
    CM_OPENITEM : OpenRow(RowSel);
    CM_EDITPROJ :
      Begin
        P := SelProject;
        If (RowKind = RW_PROJ) Then P := RowRef;
        If (P >= 0) And (Prj^[P].Full <> '') Then If OpenDoc(Prj^[P].Full, False) >= 0 Then ;
      End;
    CM_REVEAL :
      Begin
        S := GitSelFile(St);
        If S = '' Then S := SlnDir;
        If RowKind = RW_PFOLDER Then S := Prj^[PN^[RowRef].Proj].Dir + PN^[RowRef].Key + '\'
        Else If (RowKind = RW_PROJ) Or (RowKind = RW_FILE) Or (RowKind = RW_SOLITEM) Then S := DirOf(S);
        OpenDlg(OP_FILE, 'Dossier', '');
        DlgDir := AddSl(S);
        If DlgFr <> 0 Then FillOpenList;
      End;
    CM_COPYPATH :
      Begin
        S := GitSelFile(St);
        If S <> '' Then
        Begin
          ClipN := 0;
          ClipStr(S);
          ClipSend;
          StatusMsg := Acc('Chemin copi^e : ') + S;
        End;
      End;
    CM_COLLAPSE :
      Begin
        NExp := 0;
        SetExp('S', True);
        BuildRows;
        Redraw;
      End;
    CM_REFRESH :
      Begin
        ReloadSolution;
        GitRefresh;
      End;
    { Generer }
    CM_BUILDSLN : BuildStart(0, -1);
    CM_REBUILDSLN : BuildStart(1, -1);
    CM_CLEANSLN : BuildStart(2, -1);
    CM_BUILDPROJ, CM_BUILDSEL, CM_REBUILDPROJ, CM_CLEANPROJ :
      Begin
        P := SelProject;
        If P < 0 Then P := StartupProject;
        If P < 0 Then
        Begin
          ShowMsg(Acc('Choisissez un projet dans l''Explorateur de solutions.'), PRODUCT, MB_OK Or MB_INFORMATION);
          Exit;
        End;
        If Id = CM_REBUILDPROJ Then BuildStart(1, P)
        Else If Id = CM_CLEANPROJ Then BuildStart(2, P)
        Else BuildStart(0, P);
      End;
    CM_CANCEL : JobCancel;
    CM_CFGMGR : ;
    CM_NEXTERR : NextErr(1);
    CM_PREVERR : NextErr(-1);
    { Deboguer }
    CM_RUN : StartRun(True);
    CM_RUNNODBG : StartRun(False);
    CM_RUNARGS : InputDlg(INP_ARGS, 'Arguments de la ligne de commande', 'Arguments du programme :', RunArgs);
    { Outils }
    CM_OPTIONS : OptionsDlg;
    CM_CMDPROMPT : CmdPrompt;
    { Fenetre }
    CM_NEXTDOC, CM_PREVDOC :
      If NTab > 1 Then
      Begin
        K := TabIndex(ActDoc);
        If Id = CM_NEXTDOC Then K := (K + 1) Mod NTab Else K := (K + NTab - 1) Mod NTab;
        Activate(TabOrd[K]);
      End;
    CM_CLOSEALL : If CloseAllDocs Then ;
    CM_CLOSEOTHERS :
      For K := 0 To MAXDOC - 1 Do
        If Wins[K].Used And (K <> ActDoc) Then If Not CloseDoc(K) Then Break;
    CM_WINLIST : WindowsDlg;
    { Aide }
    CM_HELP : ShowHelp(False);
    CM_KEYS : ShowHelp(True);
    CM_ABOUT : AboutDlg;
    { Liste d'erreurs et Sortie }
    CM_ERRGO : If BottomTab = BT_ERR Then ErrGo(ErrSel) Else OutGo(OutSel);
    CM_ERRCOPY :
      Begin
        K := ErrAt(ErrSel);
        If K >= 0 Then
        Begin
          ClipN := 0;
          ClipStr(Errs^[K].Code + #9 + Errs^[K].Msg + #9 + Errs^[K].Proj + #9 + Errs^[K].FileN + #9 + IStr(Errs^[K].Line));
          ClipSend;
        End;
      End;
    CM_OUTCOPY :
      If (OutSel >= 0) And (OutSel < NOut[OutSrc]) Then
      Begin
        ClipN := 0;
        ClipStr(Outs[OutSrc]^[OutSel]);
        ClipSend;
      End;
    CM_OUTCLEAR : Begin OutClear(OutSrc); Redraw; End;
    CM_OUTBUILD : ShowOutput(OS_BUILD);
    CM_OUTGIT : ShowOutput(OS_GIT);
    CM_OUTGIT + 10 : ShowOutput(OS_FIND);
    CM_ERRFE : Begin FiltErr := Not FiltErr; ErrTop := 0; ErrSel := -1; Redraw; End;
    CM_ERRFW : Begin FiltWarn := Not FiltWarn; ErrTop := 0; ErrSel := -1; Redraw; End;
    CM_ERRFM : Begin FiltMsg := Not FiltMsg; ErrTop := 0; ErrSel := -1; Redraw; End;
  End;
  MenuStates;
  RedrawStatus;
End;

{ ==================================================================== }
{ Souris                                                                }
{ ==================================================================== }

Var ClickFl : LongInt;                 { touches Maj, Ctrl du dernier clic }

Procedure SetPtr(Id : LongInt);
Begin
  If Not TestMode Then Dummy := WinSetPointer(HWND_DESKTOP, WinQuerySysPointer(HWND_DESKTOP, Id, 0));
End;

Procedure Capture(On : Boolean);
Begin
  If On Then Dummy := WinSetCapture(HWND_DESKTOP, Client) Else Dummy := WinSetCapture(HWND_DESKTOP, 0);
End;

{ position du texte sous la souris }
Procedure TextPos(W, X, Y : LongInt; Var Cx, Cy : LongInt);
Var X1, Y1, X2, Y2 : LongInt;
Begin
  TextArea(X1, Y1, X2, Y2);
  Cy := Wins[W].TopL + (Y - Y1) Div CHH;
  Cx := Wins[W].LeftC + (X - X1 - GutW(W) - 4 + CHW Div 2) Div CHW;
  If Cx < 0 Then Cx := 0;
  If Cy < 0 Then Cy := 0;
  If Cy >= Wins[W].NLines Then Cy := Wins[W].NLines - 1;
End;

Procedure StartClick(K : LongInt);
Begin
  Case K Of
    ST_CLONE : Command(CM_CLONE);
    ST_OPENSLN : Command(CM_OPENSLN);
    ST_OPENDIR : Command(CM_OPENFOLDER);
    ST_NEWPROJ : Command(CM_NEWPROJ);
    ST_DLOAD : Command(CM_DLOAD);
    ST_NOCODE :
      Begin
        StartMode := False;
        Redraw;
      End;
  Else
    If (K >= ST_REC0) And (K < ST_REC0 + MAXREC) Then OpenAny(Recent[K - ST_REC0 + 1]);
  End;
End;

{ clic dans l'Explorateur : ligne, triangle }
Procedure ExplClick(X, Y : LongInt; Dbl : Boolean);
Var X1, Y1, X2, Y2, R, Tx : LongInt;
Begin
  RightArea(X1, Y1, X2, Y2);
  R := RowTop + (Y - Y1) Div RH;
  If (R < 0) Or (R >= NRows) Then Exit;
  RowSel := R;
  SelKey := Rows^[R].Key;
  Tx := X1 + 4 + Rows^[R].Level * 14;
  If Rows^[R].Kids And (X >= Tx - 2) And (X < Tx + 10) Then
  Begin
    SetExp(Rows^[R].Key, Not IsExp(Rows^[R].Key));
    BuildRows;
  End
  Else If Dbl Then OpenRow(R);
  RedrawRight;
End;

Procedure GitClick(X, Y : LongInt; Dbl : Boolean);
Var X1, Y1, X2, Y2, K, Bx1, By1, Bx2, By2, Idx : LongInt;
Begin
  For K := 0 To NGB - 1 Do
  Begin
    GbRect(K, Bx1, By1, Bx2, By2);
    If (X >= Bx1) And (X < Bx2) And (Y >= By1) And (Y < By2) Then
    Begin
      Command(GbCmd[K]);
      Exit;
    End;
  End;
  RightArea(X1, Y1, X2, Y2);
  If Y < Y1 Then Exit;
  K := GTop + (Y - Y1) Div LH;
  If GitRow(K, Idx) < 0 Then Exit;
  GSel := K;
  If Dbl And (GitRow(K, Idx) >= 2) Then GitDiffSel;
  RedrawRight;
End;

Procedure BottomClick(X, Y : LongInt; Dbl : Boolean);
Var X1, Y1, X2, Y2, K, Bx1, Bx2, Bw : LongInt; S : String;
Begin
  Lay;
  { barre du panneau }
  If (Y >= LBY1) And (Y < LBY1 + PBH) Then
  Begin
    If BottomTab = BT_ERR Then
    Begin
      For K := 0 To 2 Do
      Begin
        FiltRect(K, Bx1, Bx2);
        If (X >= Bx1) And (X < Bx2) Then
        Begin
          Case K Of
            0 : FiltErr := Not FiltErr;
            1 : FiltWarn := Not FiltWarn;
          Else FiltMsg := Not FiltMsg;
          End;
          ErrTop := 0; ErrSel := -1;
          RedrawBottom;
        End;
      End;
    End
    Else
    Begin
      OutCombo(S, Bx1, Bw);
      If (X >= Bx1) And (X < Bx1 + Bw) Then PopList(3, Bx1, LBY1 + PBH);
    End;
    Exit;
  End;
  BottomArea(X1, Y1, X2, Y2);
  If (Y < Y1) Or (Y >= Y2) Then Exit;
  K := (Y - Y1) Div LH;
  If BottomTab = BT_ERR Then
  Begin
    If ErrAt(ErrTop + K) < 0 Then Exit;
    ErrSel := ErrTop + K;
    If Dbl Then ErrGo(ErrSel);
  End
  Else
  Begin
    If OutTop[OutSrc] + K >= NOut[OutSrc] Then Exit;
    OutSel := OutTop[OutSrc] + K;
    If Dbl Then OutGo(OutSel);
  End;
  RedrawBottom;
End;

{ barre de defilement verticale : rend vrai si le clic y etait }
Function ScrollClick(X, Y, Bx, Y1, Y2, Total, Vis : LongInt; Var Top : LongInt; Thumb : LongInt) : Boolean;
Var H : LongInt;
Begin
  ScrollClick := False;
  If (X < Bx) Or (X >= Bx + SBW) Or (Y < Y1) Or (Y >= Y2) Then Exit;
  ScrollClick := True;
  H := VScrollHit(Y, Y1, Y2, Total, Vis, Top);
  Case H Of
    -1 : Dec(Top);
    -2 : Inc(Top);
    -3 : Top := Top - Vis + 1;
    -4 : Top := Top + Vis - 1;
    1 :
      Begin
        Drag := Thumb;
        Capture(True);
      End;
  End;
  If Top > Total - Vis Then Top := Total - Vis;
  If Top < 0 Then Top := 0;
End;

Procedure ButtonDown(X, Y : LongInt; Dbl : Boolean);
Var K, W, X1, Y1, X2, Y2, Cx, Cy, Top : LongInt;
Begin
  Lay;
  If StartMode Then
  Begin
    If Not Dbl Then StartClick(StartHit(X, Y));
    Exit;
  End;
  { barre d'outils }
  If ShowTool And (Y < LWTop) Then
  Begin
    K := TbHit(X, Y);
    If K < 0 Then Exit;
    Case TbKind[K] Of
      TB_CFG : PopList(1, TbX(K), TBH);
      TB_PLAT : PopList(2, TbX(K), TBH);
    Else Command(TbCmd[K]);
    End;
    Exit;
  End;
  { barre d'etat : la branche Git }
  If ShowStatus And (Y >= LWBot) Then
  Begin
    If GitIsRepo And (X > CW - 16 * CHW - 28) Then Command(CM_GBRANCHES);
    Exit;
  End;
  { separateurs }
  If LRight And (X >= LRX1 - SPL) And (X < LRX1) Then
  Begin
    Drag := DG_VSPLIT;
    DragOfs := X - LRX1;
    Capture(True);
    Exit;
  End;
  If LBottom And (X < LDocR) And (Y >= LBY1 - SPL) And (Y < LBY1) Then
  Begin
    Drag := DG_HSPLIT;
    DragOfs := Y - LBY1;
    Capture(True);
    Exit;
  End;
  { panneau de droite }
  If LRight And (X >= LRX1) Then
  Begin
    Focus := FP_RIGHT;
    If Y >= LWBot - PTH Then
    Begin
      K := PanelTabHit(X, LRX1, 3, False);
      If K >= 0 Then
      Begin
        RightTab := K;
        If K = RT_GIT Then GitRefresh;
      End;
      Redraw;
      Exit;
    End;
    RightArea(X1, Y1, X2, Y2);
    If RightTab = RT_EXPL Then
    Begin
      Top := RowTop;
      If ScrollClick(X, Y, X2, Y1, Y2, NRows, RRows, Top, DG_RTHUMB) Then
      Begin
        RowTop := Top;
        RedrawRight;
        Exit;
      End;
      ExplClick(X, Y, Dbl);
    End
    Else If RightTab = RT_GIT Then
    Begin
      Top := GTop;
      If ScrollClick(X, Y, X2, Y1, Y2, GitRowCount, RRows, Top, DG_RTHUMB) Then
      Begin
        GTop := Top;
        RedrawRight;
        Exit;
      End;
      GitClick(X, Y, Dbl);
    End;
    Redraw;
    Exit;
  End;
  { panneau du bas }
  If LBottom And (Y >= LBY1) And (X < LDocR) Then
  Begin
    Focus := FP_BOTTOM;
    If Y >= LWBot - PTH Then
    Begin
      K := PanelTabHit(X, 0, 2, True);
      If K >= 0 Then BottomTab := K;
      Redraw;
      Exit;
    End;
    BottomArea(X1, Y1, X2, Y2);
    If BottomTab = BT_ERR Then
    Begin
      Top := ErrTop;
      If ScrollClick(X, Y, X2, Y1, Y2, ErrVisCount, BRows, Top, DG_BTHUMB) Then
      Begin
        ErrTop := Top;
        RedrawBottom;
        Exit;
      End;
    End
    Else
    Begin
      Top := OutTop[OutSrc];
      If ScrollClick(X, Y, X2, Y1, Y2, NOut[OutSrc], BRows, Top, DG_BTHUMB) Then
      Begin
        OutTop[OutSrc] := Top;
        RedrawBottom;
        Exit;
      End;
    End;
    BottomClick(X, Y, Dbl);
    Redraw;
    Exit;
  End;
  { onglets des documents }
  If (Y >= LWTop) And (Y < LWTop + TABH) Then
  Begin
    Focus := FP_DOC;
    If (NTab > 0) And (X >= LDocR - 18) Then
    Begin
      WindowsDlg;
      Exit;
    End;
    TabPos;
    For K := 0 To NTab - 1 Do
      If (TabX1[K] >= 0) And (X >= TabX1[K]) And (X < TabX2[K]) Then
      Begin
        If X >= TabX2[K] - 16 Then
        Begin
          If CloseDoc(TabOrd[K]) Then ;
        End
        Else Activate(TabOrd[K]);
        MenuStates;
        Exit;
      End;
    Redraw;
    Exit;
  End;
  { editeur }
  W := ActDoc;
  Focus := FP_DOC;
  If W < 0 Then
  Begin
    Redraw;
    Exit;
  End;
  TextArea(X1, Y1, X2, Y2);
  If (X >= X2) And (Y < Y2) Then
  Begin
    Top := Wins[W].TopL;
    If ScrollClick(X, Y, X2, Y1, Y2, Wins[W].NLines + ERows(W) - 1, ERows(W), Top, DG_VTHUMB) Then
    Begin
      Wins[W].TopL := Top;
      RedrawDoc;
    End;
    Exit;
  End;
  If (Y >= Y2) And (Y < Y2 + SBW) Then
  Begin
    If X < X1 + SBW Then ScrollBy(W, 0, -4)
    Else If X >= X2 - SBW Then ScrollBy(W, 0, 4)
    Else
    Begin
      Drag := DG_HTHUMB;
      Capture(True);
    End;
    RedrawDoc;
    Exit;
  End;
  If (Y < Y1) Or (Y >= Y2) Then Exit;
  TextPos(W, X, Y, Cx, Cy);
  If Dbl Then
  Begin
    CurTo(W, Cx, Cy, False);
    SelectWord(W);
  End
  Else
  Begin
    CurTo(W, Cx, Cy, (ClickFl And KC_SHIFT) <> 0);
    If Not Wins[W].SelOn Then
    Begin
      Wins[W].SelOn := True;
      Wins[W].SAX := Cx; Wins[W].SAY := Cy;
    End;
    Drag := DG_SEL;
    Capture(True);
  End;
  Redraw;
End;

Procedure MouseMove(X, Y : LongInt);
Var W, Cx, Cy, X1, Y1, X2, Y2, L : LongInt;
Begin
  Lay;
  Case Drag Of
    DG_SEL :
      Begin
        W := ActDoc;
        If W < 0 Then Exit;
        TextArea(X1, Y1, X2, Y2);
        If Y < Y1 Then ScrollBy(W, -1, 0) Else If Y >= Y2 Then ScrollBy(W, 1, 0);
        TextPos(W, X, Y, Cx, Cy);
        Wins[W].CX := Cx; Wins[W].CY := Cy;
        ClampCursor(W);
        RedrawDoc;
      End;
    DG_VSPLIT :
      Begin
        RPW := CW - (X - DragOfs);
        Redraw;
      End;
    DG_HSPLIT :
      Begin
        BPH := LWBot - (Y - DragOfs);
        Redraw;
      End;
    DG_VTHUMB :
      Begin
        W := ActDoc;
        If W < 0 Then Exit;
        TextArea(X1, Y1, X2, Y2);
        Wins[W].TopL := ThumbPos(Y, Y1, Y2, Wins[W].NLines + ERows(W) - 1, ERows(W));
        RedrawDoc;
      End;
    DG_HTHUMB :
      Begin
        W := ActDoc;
        If W < 0 Then Exit;
        TextArea(X1, Y1, X2, Y2);
        L := X2 - X1 - 2 * SBW;
        If L > 0 Then Wins[W].LeftC := MaxI(0, MinI(MAXLEN, ((X - X1 - SBW) * (MAXLEN + 1)) Div L));
        RedrawDoc;
      End;
    DG_RTHUMB :
      Begin
        RightArea(X1, Y1, X2, Y2);
        If RightTab = RT_GIT Then GTop := ThumbPos(Y, Y1, Y2, GitRowCount, RRows)
        Else RowTop := ThumbPos(Y, Y1, Y2, NRows, RRows);
        RedrawRight;
      End;
    DG_BTHUMB :
      Begin
        BottomArea(X1, Y1, X2, Y2);
        If BottomTab = BT_ERR Then ErrTop := ThumbPos(Y, Y1, Y2, ErrVisCount, BRows)
        Else OutTop[OutSrc] := ThumbPos(Y, Y1, Y2, NOut[OutSrc], BRows);
        RedrawBottom;
      End;
  End;
  { forme du pointeur }
  If StartMode Then SetPtr(SPTR_ARROW)
  Else If (Drag = DG_VSPLIT) Or (LRight And (X >= LRX1 - SPL) And (X < LRX1) And (Y >= LWTop) And (Y < LWBot)) Then
    SetPtr(SPTR_SIZEWE)
  Else If (Drag = DG_HSPLIT) Or (LBottom And (X < LDocR) And (Y >= LBY1 - SPL) And (Y < LBY1)) Then SetPtr(SPTR_SIZENS)
  Else
  Begin
    TextArea(X1, Y1, X2, Y2);
    If (ActDoc >= 0) And (X >= X1 + GutW(ActDoc)) And (X < X2) And (Y >= Y1) And (Y < Y2) Then SetPtr(SPTR_TEXT)
    Else SetPtr(SPTR_ARROW);
  End;
  { bulle de la barre d'outils : dans la barre d'etat }
  If ShowTool And Not StartMode And (Y < LWTop) And (Drag = DG_NONE) Then
  Begin
    L := TbHit(X, Y);
    If L <> TbHot Then
    Begin
      TbHot := L;
      If L >= 0 Then StatusMsg := TbHint(L) Else StatusMsg := '';
      RedrawStatus;
    End;
  End
  Else If TbHot >= 0 Then
  Begin
    TbHot := -1;
    StatusMsg := '';
    RedrawStatus;
  End;
End;

Procedure ButtonUp;
Var W : LongInt;
Begin
  If Drag = DG_SEL Then
  Begin
    W := ActDoc;
    If (W >= 0) And Not HasSel(W) Then Wins[W].SelOn := False;
  End;
  If Drag <> DG_NONE Then
  Begin
    Capture(False);
    If (Drag = DG_VSPLIT) Or (Drag = DG_HSPLIT) Then IniSave;
    Drag := DG_NONE;
    Redraw;
  End;
End;

Procedure Button2(X, Y : LongInt);
Var Cx, Cy, X1, Y1, X2, Y2, R, K, Idx : LongInt;
Begin
  Lay;
  If StartMode Then Exit;
  If LRight And (X >= LRX1) Then
  Begin
    Focus := FP_RIGHT;
    RightArea(X1, Y1, X2, Y2);
    If (Y < Y1) Or (Y >= Y2) Then Exit;
    If RightTab = RT_EXPL Then
    Begin
      R := RowTop + (Y - Y1) Div RH;
      If (R >= 0) And (R < NRows) Then
      Begin
        RowSel := R;
        SelKey := Rows^[R].Key;
      End;
      Redraw;
      Dummy := WinUpdateWindow(Client);
      CtxExplorer(X, Y);
    End
    Else If RightTab = RT_GIT Then
    Begin
      K := GTop + (Y - Y1) Div LH;
      If GitRow(K, Idx) >= 0 Then GSel := K;
      Redraw;
      Dummy := WinUpdateWindow(Client);
      CtxGit(X, Y);
    End;
    Exit;
  End;
  If LBottom And (Y >= LBY1 + PBH) And (X < LDocR) And (Y < LWBot - PTH) Then
  Begin
    Focus := FP_BOTTOM;
    BottomArea(X1, Y1, X2, Y2);
    If Y >= Y1 Then
    Begin
      K := (Y - Y1) Div LH;
      If BottomTab = BT_ERR Then
      Begin
        If ErrAt(ErrTop + K) >= 0 Then ErrSel := ErrTop + K;
      End
      Else If OutTop[OutSrc] + K < NOut[OutSrc] Then OutSel := OutTop[OutSrc] + K;
    End;
    Redraw;
    Dummy := WinUpdateWindow(Client);
    CtxBottom(X, Y);
    Exit;
  End;
  If ActDoc >= 0 Then
  Begin
    TextArea(X1, Y1, X2, Y2);
    If (X < X2) And (Y >= Y1) And (Y < Y2) Then
    Begin
      Focus := FP_DOC;
      TextPos(ActDoc, X, Y, Cx, Cy);
      If Not InSel(ActDoc, Cy, Cx) Then CurTo(ActDoc, Cx, Cy, False);
      Redraw;
      Dummy := WinUpdateWindow(Client);
      CtxEditor(X, Y);
    End;
  End;
End;

{ Maj+F10 : menu contextuel du panneau actif }
Procedure ContextKey;
Var X1, Y1, X2, Y2 : LongInt;
Begin
  Lay;
  Case Focus Of
    FP_RIGHT :
      Begin
        RightArea(X1, Y1, X2, Y2);
        If RightTab = RT_EXPL Then CtxExplorer(X1 + 40, Y1 + (RowSel - RowTop + 1) * RH)
        Else If RightTab = RT_GIT Then CtxGit(X1 + 40, Y1 + (GSel - GTop + 1) * LH);
      End;
    FP_BOTTOM :
      Begin
        BottomArea(X1, Y1, X2, Y2);
        CtxBottom(X1 + 40, Y1 + LH);
      End;
  Else
    If ActDoc >= 0 Then
    Begin
      TextArea(X1, Y1, X2, Y2);
      CtxEditor(MinI(X2 - 1, X1 + GutW(ActDoc) + 4 + (Wins[ActDoc].CX - Wins[ActDoc].LeftC) * CHW),
                MinI(Y2 - 1, Y1 + (Wins[ActDoc].CY - Wins[ActDoc].TopL + 1) * CHH));
    End;
  End;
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
          RedrawDoc;
          Exit;
        End;
      VK_RIGHT :
        Begin
          If Ct Then WordRight(W, Sh) Else CurTo(W, Wins[W].CX + 1, Wins[W].CY, Sh);
          RedrawDoc;
          Exit;
        End;
      VK_UP :
        Begin
          If Ct Then
          Begin
            ScrollBy(W, -1, 0);
            If Wins[W].CY >= Wins[W].TopL + ERows(W) Then Wins[W].CY := Wins[W].TopL + ERows(W) - 1;
          End
          Else CurTo(W, Wins[W].CX, Wins[W].CY - 1, Sh);
          RedrawDoc;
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
          RedrawDoc;
          Exit;
        End;
      VK_HOME :
        Begin
          If Ct Then CurTo(W, 0, 0, Sh)
          Else
          Begin
            L := 0;
            S := GetLine(W, Wins[W].CY);
            While (L < Length(S)) And (S[L + 1] = ' ') Do Inc(L);
            If Wins[W].CX = L Then L := 0;
            CurTo(W, L, Wins[W].CY, Sh);
          End;
          RedrawDoc;
          Exit;
        End;
      VK_END :
        Begin
          If Ct Then CurTo(W, LineLen(W, Wins[W].NLines - 1), Wins[W].NLines - 1, Sh)
          Else CurTo(W, LineLen(W, Wins[W].CY), Wins[W].CY, Sh);
          RedrawDoc;
          Exit;
        End;
      VK_PAGEUP :
        Begin
          If Ct Then CurTo(W, 0, 0, Sh)
          Else
          Begin
            ScrollBy(W, -ERows(W) + 1, 0);
            CurTo(W, Wins[W].CX, Wins[W].CY - ERows(W) + 1, Sh);
          End;
          RedrawDoc;
          Exit;
        End;
      VK_PAGEDOWN :
        Begin
          If Ct Then CurTo(W, LineLen(W, Wins[W].NLines - 1), Wins[W].NLines - 1, Sh)
          Else
          Begin
            ScrollBy(W, ERows(W) - 1, 0);
            CurTo(W, Wins[W].CX, Wins[W].CY + ERows(W) - 1, Sh);
          End;
          RedrawDoc;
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
            RedrawDoc;
          End;
          Exit;
        End;
      VK_BACKSPACE :
        Begin
          If CanEdit(W) Then
          Begin
            UndoBegin(W, False);
            BackSpace(W);
            RedrawDoc;
          End;
          Exit;
        End;
      VK_ENTER, VK_NEWLINE :
        Begin
          If CanEdit(W) Then
          Begin
            UndoBegin(W, False);
            EnterKey(W);
            Redraw;
          End;
          Exit;
        End;
      VK_TAB :
        If Not Ct And ((Fl And KC_ALT) = 0) Then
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
  If ((Fl And KC_CHAR) <> 0) And (KCh >= 32) And (KCh < 256) And ((Fl And (KC_CTRL Or KC_ALT)) = 0) Then
  Begin
    If CanEdit(W) Then
    Begin
      UndoBegin(W, True);
      TypeChar(W, Chr(KCh));
      Wins[W].UTypeLine := Wins[W].CY;
      RedrawDoc;
    End;
    Exit;
  End;
  KeyEdit := False;
End;

{ Explorateur, Modifications Git }
Function KeyRight(Fl, Vk, KCh : LongInt) : Boolean;
Var N, Idx, R : LongInt;
Begin
  KeyRight := True;
  If RightTab = RT_GIT Then
  Begin
    N := GitRowCount;
    If (Fl And KC_VIRTUALKEY) <> 0 Then
      Case Vk Of
        VK_UP : If GSel > 0 Then Dec(GSel);
        VK_DOWN : If GSel < N - 1 Then Inc(GSel);
        VK_HOME : GSel := 0;
        VK_END : GSel := N - 1;
        VK_ENTER, VK_NEWLINE : If GitRow(GSel, Idx) >= 2 Then GitDiffSel;
        VK_SPACE :
          Begin
            R := GitRow(GSel, Idx);
            If R = 2 Then GitStage(True) Else If R = 3 Then GitStage(False);
          End;
      Else
        Begin
          KeyRight := False;
          Exit;
        End;
      End
    Else
    Begin
      KeyRight := False;
      Exit;
    End;
    If GSel < GTop Then GTop := GSel;
    If GSel >= GTop + RRows Then GTop := GSel - RRows + 1;
    RedrawRight;
    Exit;
  End;
  If RightTab <> RT_EXPL Then
  Begin
    KeyRight := False;
    Exit;
  End;
  If (Fl And KC_VIRTUALKEY) <> 0 Then
    Case Vk Of
      VK_UP : If RowSel > 0 Then Dec(RowSel);
      VK_DOWN : If RowSel < NRows - 1 Then Inc(RowSel);
      VK_HOME : RowSel := 0;
      VK_END : RowSel := NRows - 1;
      VK_PAGEUP : RowSel := MaxI(0, RowSel - RRows + 1);
      VK_PAGEDOWN : RowSel := MinI(NRows - 1, RowSel + RRows - 1);
      VK_RIGHT :
        If (RowSel >= 0) And Rows^[RowSel].Kids And Not IsExp(Rows^[RowSel].Key) Then
        Begin
          SetExp(Rows^[RowSel].Key, True);
          BuildRows;
        End
        Else If RowSel < NRows - 1 Then Inc(RowSel);
      VK_LEFT :
        If (RowSel >= 0) And Rows^[RowSel].Kids And IsExp(Rows^[RowSel].Key) Then
        Begin
          SetExp(Rows^[RowSel].Key, False);
          BuildRows;
        End
        Else If RowSel > 0 Then
        Begin
          { vers le parent }
          R := RowSel - 1;
          While (R > 0) And (Rows^[R].Level >= Rows^[RowSel].Level) Do Dec(R);
          RowSel := R;
        End;
      VK_ENTER, VK_NEWLINE : OpenRow(RowSel);
      VK_DELETE : If RowKind <> RW_FE Then ExcludeRow(False);
      VK_F2 : Command(CM_RENAME);
    Else
      Begin
        KeyRight := False;
        Exit;
      End;
    End
  Else If (KCh = Ord('+')) Or (KCh = Ord('-')) Then
  Begin
    If (RowSel >= 0) And Rows^[RowSel].Kids Then
    Begin
      SetExp(Rows^[RowSel].Key, KCh = Ord('+'));
      BuildRows;
    End;
  End
  Else
  Begin
    KeyRight := False;
    Exit;
  End;
  If (RowSel >= 0) And (RowSel < NRows) Then SelKey := Rows^[RowSel].Key;
  If RowSel < RowTop Then RowTop := RowSel;
  If RowSel >= RowTop + RRows Then RowTop := RowSel - RRows + 1;
  RedrawRight;
End;

Function KeyBottom(Fl, Vk : LongInt) : Boolean;
Var N, Sel, Top : LongInt;
Begin
  KeyBottom := False;
  If (Fl And KC_VIRTUALKEY) = 0 Then Exit;
  If BottomTab = BT_ERR Then Begin N := ErrVisCount; Sel := ErrSel; Top := ErrTop; End
  Else Begin N := NOut[OutSrc]; Sel := OutSel; Top := OutTop[OutSrc]; End;
  KeyBottom := True;
  Case Vk Of
    VK_UP : If Sel > 0 Then Dec(Sel);
    VK_DOWN : If Sel < N - 1 Then Inc(Sel);
    VK_HOME : Sel := 0;
    VK_END : Sel := N - 1;
    VK_PAGEUP : Sel := MaxI(0, Sel - BRows + 1);
    VK_PAGEDOWN : Sel := MinI(N - 1, Sel + BRows - 1);
    VK_ENTER, VK_NEWLINE :
      Begin
        If BottomTab = BT_ERR Then ErrGo(ErrSel) Else OutGo(OutSel);
        Exit;
      End;
  Else
    Begin
      KeyBottom := False;
      Exit;
    End;
  End;
  If Sel < Top Then Top := Sel;
  If Sel >= Top + BRows Then Top := Sel - BRows + 1;
  If Top < 0 Then Top := 0;
  If BottomTab = BT_ERR Then Begin ErrSel := Sel; ErrTop := Top; End
  Else Begin OutSel := Sel; OutTop[OutSrc] := Top; End;
  RedrawBottom;
End;

{ touches de l'EDI ; faux : a traiter par le panneau actif }
Function KeyGlobal(Fl, Vk, KCh : LongInt) : Boolean;
Var C : LongInt; Ct, Al, Sh : Boolean;
Begin
  KeyGlobal := True;
  Ct := (Fl And KC_CTRL) <> 0;
  Al := (Fl And KC_ALT) <> 0;
  Sh := (Fl And KC_SHIFT) <> 0;
  If (Fl And KC_VIRTUALKEY) <> 0 Then
  Begin
    If Vk = VK_F1 Then Begin Command(CM_HELP); Exit; End;
    If (Vk = VK_F2) And (Focus = FP_RIGHT) Then Begin Command(CM_RENAME); Exit; End;
    If (Vk = VK_F3) And Sh Then Begin Command(CM_FINDPREV); Exit; End;
    If Vk = VK_F3 Then Begin Command(CM_FINDNEXT); Exit; End;
    If (Vk = VK_F4) And Ct Then Begin Command(CM_CLOSE); Exit; End;
    If (Vk = VK_F4) And Not Al Then Begin Command(CM_VPROP); Exit; End;
    If (Vk = VK_F5) And Ct Then Begin Command(CM_RUNNODBG); Exit; End;
    If Vk = VK_F5 Then Begin Command(CM_RUN); Exit; End;
    If (Vk = VK_F6) And Ct And Sh Then Begin Command(CM_PREVDOC); Exit; End;
    If (Vk = VK_F6) And Ct Then Begin Command(CM_NEXTDOC); Exit; End;
    If Vk = VK_F6 Then
    Begin
      { panneau suivant }
      Focus := (Focus + 1) Mod 3;
      Redraw;
      Exit;
    End;
    If (Vk = VK_F8) And Sh Then Begin Command(CM_PREVERR); Exit; End;
    If Vk = VK_F8 Then Begin Command(CM_NEXTERR); Exit; End;
    If (Vk = VK_F10) And Sh Then Begin ContextKey; Exit; End;
    If Vk = VK_F12 Then Begin Command(CM_GODEF); Exit; End;
    If ((Vk = VK_ENTER) Or (Vk = VK_NEWLINE)) And Al And Sh Then Begin Command(CM_VFULL); Exit; End;
    If ((Vk = VK_ENTER) Or (Vk = VK_NEWLINE)) And Al Then Begin Command(CM_PROJPROPS); Exit; End;
    If (Vk = VK_TAB) And Ct Then
    Begin
      If Sh Then Command(CM_PREVDOC) Else Command(CM_NEXTDOC);
      Exit;
    End;
    If Vk = VK_ESC Then
    Begin
      If BuildActive Or JobBusy Then JobCancel
      Else If (ActDoc >= 0) And Wins[ActDoc].SelOn Then
      Begin
        Wins[ActDoc].SelOn := False;
        Redraw;
      End
      Else If Focus <> FP_DOC Then
      Begin
        Focus := FP_DOC;
        Redraw;
      End;
      Exit;
    End;
  End;
  If ((Fl And KC_CHAR) <> 0) Or ((Fl And KC_VIRTUALKEY) = 0) Or Ct Or Al Then
  Begin
    C := KCh;
    If (C >= 1) And (C <= 26) Then C := C + 64;
    If (C >= Ord('a')) And (C <= Ord('z')) Then C := C - 32;
    { accords Ctrl+K, Ctrl+C / Ctrl+K, Ctrl+U }
    If ChordK And Ct And Not Al Then
    Begin
      ChordK := False;
      If C = Ord('C') Then Begin Command(CM_COMMENT); Exit; End;
      If C = Ord('U') Then Begin Command(CM_UNCOMMENT); Exit; End;
      If C = Ord('D') Then Exit;
    End;
    If Ct And Al Then
    Begin
      Case Chr(C) Of
        'L' : Begin Command(CM_VEXPL); Exit; End;
        'G' : Begin Command(CM_VGIT); Exit; End;
        'E' : Begin Command(CM_VERR); Exit; End;
        'O' : Begin Command(CM_VOUT); Exit; End;
        'V' : Begin Command(CM_GCOMMIT); Exit; End;
      End;
    End;
    If Al And Sh And Not Ct And (C = Ord('A')) Then Begin Command(CM_ADDEXISTITEM); Exit; End;
    If Ct And Sh And Not Al Then
    Begin
      Case Chr(C) Of
        'N' : Begin Command(CM_NEWPROJ); Exit; End;
        'O' : Begin Command(CM_OPENSLN); Exit; End;
        'S' : Begin Command(CM_SAVEALL); Exit; End;
        'B' : Begin Command(CM_BUILDSLN); Exit; End;
        'A' : Begin Command(CM_ADDNEWITEM); Exit; End;
        'F' : Begin Command(CM_FINDSLN); Exit; End;
        'H' : Begin FindSln := True; Command(CM_REPLACE); Exit; End;
        'L' : Begin Command(CM_DELLINE); Exit; End;
      End;
    End;
    If Ct And Not Al Then
    Begin
      Case Chr(C) Of
        'N' : Begin Command(CM_NEWFILE); Exit; End;
        'O' : Begin Command(CM_OPENFILE); Exit; End;
        'S' : Begin Command(CM_SAVE); Exit; End;
        'F' : Begin FindSln := False; Command(CM_FIND); Exit; End;
        'H' : Begin FindSln := False; Command(CM_REPLACE); Exit; End;
        'G' : Begin Command(CM_GOTO); Exit; End;
        'A' : If Focus = FP_DOC Then Begin Command(CM_SELALL); Exit; End;
        'C' :
          Begin
            If Focus = FP_BOTTOM Then
            Begin
              If BottomTab = BT_ERR Then Command(CM_ERRCOPY) Else Command(CM_OUTCOPY);
            End
            Else If Focus = FP_RIGHT Then Command(CM_COPYPATH)
            Else Command(CM_COPY);
            Exit;
          End;
        'X' : If Focus = FP_DOC Then Begin Command(CM_CUT); Exit; End;
        'V' : If Focus = FP_DOC Then Begin Command(CM_PASTE); Exit; End;
        'Z' : Begin Command(CM_UNDO); Exit; End;
        'Y' : Begin Command(CM_REDO); Exit; End;
        'B' : Begin Command(CM_BUILDPROJ); Exit; End;
        'J' : Begin Command(CM_MEMBERS); Exit; End;
        'K' :
          Begin
            ChordK := True;
            StatusMsg := Acc('(Ctrl+K) : Ctrl+C commenter, Ctrl+U d^ecommenter');
            RedrawStatus;
            Exit;
          End;
        ']' : Begin Command(CM_MATCH); Exit; End;
      End;
      If KCh = 29 Then Begin Command(CM_MATCH); Exit; End;
    End;
  End;
  KeyGlobal := False;
End;

{ ==================================================================== }
{ Fenetre principale                                                    }
{ ==================================================================== }

Function MainProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Rc : Array[0..3] Of LongInt; Fl, Vk, KCh : LongInt; Busy : Boolean;
Begin
  MainProc := 0;
  Case Msg Of
    WM_SIZE :
      Begin
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        CW := Rc[2]; CH := Rc[3];
        TabScroll;
      End;
    WM_PAINT : PaintAll(H);
    WM_TIMER :
      If (Mp1 And $FFFF) = 7 Then
      Begin
        Busy := JobBusy Or BuildActive;
        JobPoll;
        If Busy <> (JobBusy Or BuildActive) Then MenuStates;
      End
      Else If (Mp1 And $FFFF) = 8 Then RunPoll
      Else If (Mp1 And $FFFF) = 9 Then KestrelBrowser
      Else MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
    WM_BUTTON1DOWN :
      Begin
        If WinQueryActiveWindow(HWND_DESKTOP) <> Frame Then Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
        Dummy := WinSetFocus(HWND_DESKTOP, H);
        ClickFl := Hi16(Mp2);
        ButtonDown(S16(Mp1), CH - 1 - S16(Mp1 Shr 16), False);
        MainProc := 1;
      End;
    WM_REACTIVATE :
      Begin
        If (DlgFr = 0) And (InModal = 0) And (RunSes < 0) Then
        Begin
          If WinQueryActiveWindow(HWND_DESKTOP) <> Frame Then Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
          Dummy := WinInvalidateRect(Frame, 0, 0);
        End;
        MainProc := 1;
      End;
    WM_BUTTON1DBLCLK :
      Begin
        ButtonDown(S16(Mp1), CH - 1 - S16(Mp1 Shr 16), True);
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
        Dummy := WinSetFocus(HWND_DESKTOP, H);
        Button2(S16(Mp1), CH - 1 - S16(Mp1 Shr 16));
        MainProc := 1;
      End;
    WM_MOUSEMOVE :
      Begin
        MouseMove(S16(Mp1), CH - 1 - S16(Mp1 Shr 16));
        MainProc := 1;
      End;
    WM_COMMAND : Command(Lo16(Mp1));
    WM_INITMENU :
      Begin
        { etat des menus (coches, articles grises, listes) a l'ouverture
          d'un menu de la barre }
        Fl := Lo16(Mp1);
        If (Fl = 100) Or (Fl = 200) Or (Fl = 300) Or (Fl = 350) Or (Fl = 400) Or (Fl = 500) Or
           (Fl = 600) Or (Fl = 700) Or (Fl = CM_WIN0 - 2) Or (Fl = 900) Then MenuStates;
        MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_CHAR :
      Begin
        Fl := Lo16(Mp1); Vk := Hi16(Mp2); KCh := Lo16(Mp2);
        If (Fl And KC_KEYUP) <> 0 Then
        Begin
          MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
          Exit;
        End;
        { Alt+F4, F10 : a PM (fermeture, menu) }
        If ((Fl And KC_VIRTUALKEY) <> 0) And ((Vk = VK_F10) And ((Fl And KC_SHIFT) = 0)) Then
        Begin
          MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
          Exit;
        End;
        If ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = VK_F4) And ((Fl And KC_ALT) <> 0) Then
        Begin
          Quit;
          MainProc := 1;
          Exit;
        End;
        If StartMode Then
        Begin
          If ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = VK_ESC) Then
          Begin
            StartMode := False;
            Redraw;
            MainProc := 1;
            Exit;
          End;
        End;
        If KeyGlobal(Fl, Vk, KCh) Then
        Begin
          MainProc := 1;
          Exit;
        End;
        ChordK := False;
        If (Focus = FP_RIGHT) And LRight Then
        Begin
          If KeyRight(Fl, Vk, KCh) Then
          Begin
            MainProc := 1;
            Exit;
          End;
        End
        Else If (Focus = FP_BOTTOM) And LBottom Then
        Begin
          If KeyBottom(Fl, Vk) Then
          Begin
            MainProc := 1;
            Exit;
          End;
        End
        Else If (ActDoc >= 0) And Not StartMode Then
          If KeyEdit(ActDoc, Fl, Vk, KCh) Then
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
{ /TEST : essais de l'editeur (en plus des essais du modele)            }
{ ==================================================================== }

Function DocText(W : LongInt) : String;
Var K : LongInt; S : String;
Begin
  S := '';
  For K := 0 To Wins[W].NLines - 1 Do S := S + GetLine(W, K) + '|';
  DocText := Copy(S, 1, 255);
End;

{ fichier d'essai de deux lignes (demande 323) }
Procedure TWrite2(P, A, B : String);
Begin
  If OutOpen(P, False, True) Then
  Begin
    OutLn(A);
    If B <> '' Then OutLn(B);
    If OutClose Then ;
  End;
End;

{ Solution creee pour un dossier sans solution (demande 323) }
Procedure FolderTests;
Var F, S : String; K, N : LongInt;
Begin
  Log('Solution creee pour un dossier sans solution');
  { site ASP.NET Web Forms (comme boso) : bibliotheque, pages en Content }
  F := TestDir + 'SITEWEB\';
  If EraseFile(F + 'SITEWEB.sln') Then ;
  If EraseFile(F + 'SITEWEB.csproj') Then ;
  If MakeDirs(F + 'App_Code') And MakeDirs(F + 'bin') And MakeDirs(F + '.git') And MakeDirs(F + 'Ancien\Vieux') Then ;
  TWrite2(F + 'Default.aspx', '<%@ Page Language="C#" CodeFile="Default.aspx.cs" Inherits="_Default" %>', '');
  TWrite2(F + 'Site.master', '<%@ Master Language="C#" %>', '');
  TWrite2(F + 'Default.aspx.cs', 'public partial class _Default : System.Web.UI.Page', '{ protected void Page_Load() { } }');
  TWrite2(F + 'App_Code\Util.cs', 'public static class Util', '{ public static int Main2() { return 0; } }');
  TWrite2(F + 'bin\Vieux.cs', 'class Vieux { static void Main() { } }', '');
  TWrite2(F + '.git\X.cs', 'class X { static void Main() { } }', '');
  TWrite2(F + 'Ancien\Vieux\Vieux.sln', '', '');
  FolderScan(F);
  TEqI(FsKind, FS_CS, 'site ASP.NET : projet C#');
  TEqI(FsNCs, 2, 'site : .cs releves (sans bin ni .git)');
  TEqI(FsNPage, 2, 'site : pages .aspx et .master');
  TCheck(Not FsMain And FsWeb And FsAppCode, 'site : bibliotheque, ASP.NET, App_Code');
  TEq(FsSubSln, 'Ancien\Vieux\Vieux.sln', 'solution d''un sous-dossier signalee');
  TEq(FsRootSln, '', 'pas de solution a la racine');
  S := FolderSlnCreate(F);
  TEq(S, F + 'SITEWEB.sln', 'solution creee a la racine');
  TCheck(LoadSolution(S), 'solution creee relue ' + ModelErr);
  TEqI(NPrj, 1, 'un projet');
  TCheck((NPrj = 1) And (Prj^[0].Kind = PK_CSSDK) And Prj^[0].Loaded, 'projet C# style SDK');
  TEq(Prj^[0].OutputType, 'Library', 'OutputType Library');
  TEq(Prj^[0].TFw, 'net48', 'site ASP.NET : net48');
  TEqI(TItems(0, IK_COMPILE), 2, 'les .cs a compiler');
  N := 0;
  For K := 0 To NItm - 1 Do
    If (Itm^[K].Proj = 0) And Not Itm^[K].Implicit And IsAspPage(ExtOf(Itm^[K].Rel)) Then Inc(N);
  TEqI(N, 2, 'les pages en Content (elements explicites)');
  TCheck(HasLibProj And (StartupProject < 0), 'bibliotheque : pas de projet de demarrage');
  CscPath := 'C:\CSC.EXE'; CurCfg := 'Debug'; CurPlat := 'Any CPU';
  TCheck(CscArgs(0, '') And ArgHas('/target:library') And ArgHas('/out:bin\Debug\SITEWEB.dll'), 'site : /target:library et SITEWEB.dll');
  N := 0;
  For K := 0 To ArgNL - 1 Do
    If (ExtOf(ArgL[K]) = '.ASPX') Or (ExtOf(ArgL[K]) = '.MASTER') Then Inc(N);
  TEqI(N, 2, 'site : pages .aspx et .master passees a Zero C# (une fois chacune)');
  TEqI(NSlnCfg, 2, 'Debug et Release');
  FolderScan(F);
  TEq(FsRootSln, 'SITEWEB.sln', 'solution deja a la racine : reprise');
  TEq(FolderSlnCreate(F), F + 'SITEWEB.sln', 'solution existante ouverte');
  ClearModel;
  { deux sites (deux Web.config, comme boso : Sources et TesteDLL) : le
    site qui a le plus de pages, l'autre ecarte }
  F := TestDir + 'DEUXSITE\';
  If EraseFile(F + 'DEUXSITE.sln') Then ;
  If EraseFile(F + 'DEUXSITE.csproj') Then ;
  If MakeDirs(F + 'Sources') And MakeDirs(F + 'TesteDLL') Then ;
  TWrite2(F + 'Sources\Web.config', '<configuration />', '');
  TWrite2(F + 'Sources\Default.aspx', '<%@ Page Language="C#" CodeFile="Default.aspx.cs" Inherits="_Default" %>', '');
  TWrite2(F + 'Sources\Default.aspx.cs', 'public partial class _Default : System.Web.UI.Page', '{ }');
  TWrite2(F + 'Sources\Admin.aspx', '<%@ Page Language="C#" CodeFile="Admin.aspx.cs" Inherits="Admin" %>', '');
  TWrite2(F + 'Sources\Admin.aspx.cs', 'public partial class Admin : System.Web.UI.Page', '{ }');
  TWrite2(F + 'TesteDLL\Web.config', '<configuration />', '');
  TWrite2(F + 'TesteDLL\Default.aspx', '<%@ Page Language="C#" CodeFile="Default.aspx.cs" Inherits="_Default" %>', '');
  TWrite2(F + 'TesteDLL\Default.aspx.cs', 'public partial class _Default : System.Web.UI.Page', '{ }');
  FolderScan(F);
  TCheck((FsNRoot = 2) And (FsNExcl = 1) And (UpStr(FsExclList) = 'TESTEDLL'), 'deux sites : TesteDLL ecarte');
  TCheck((FsNCs = 2) And (FsNPage = 2), 'deux sites : seulement les fichiers de Sources');
  S := FolderSlnCreate(F);
  TCheck((S <> '') And LoadSolution(S), 'deux sites : solution creee et relue ' + ModelErr);
  TEqI(TItems(0, IK_COMPILE), 2, 'deux sites : TesteDLL\*.cs retires (Compile Remove)');
  TCheck(CscArgs(0, '') And Not ArgHas('TesteDLL'), 'deux sites : rien de TesteDLL pour Zero C#');
  { demande 326 : Demarrer un site -> WEBSRV /EXPRESS sur Sources\ }
  TEqI(WebProject, 0, 'site : projet a demarrer par le Serveur Web');
  TEq(UpStr(WebRootOf(0)), UpStr(F + 'Sources\'), 'site : racine = dossier du Web.config de Sources');
  TEq(WebStartPage(0, WebRootOf(0)), 'Default.aspx', 'site : page de demarrage Default.aspx');
  TEqI(WebPortOf(0), 8080, 'site : port par defaut 8080');
  ClearModel;
  { application console C# : Exe }
  F := TestDir + 'CONSOLE\';
  If EraseFile(F + 'CONSOLE.sln') Then ;
  If EraseFile(F + 'CONSOLE.csproj') Then ;
  If MakeDirs(F + 'Outils') Then ;
  TWrite2(F + 'Program.cs', 'class Program {', '  static void Main(string[] args) { Outils.Dire(); } }');
  TWrite2(F + 'Outils\Outils.cs', 'static class Outils {', '  public static void Dire() { System.Console.WriteLine("Bonjour"); } }');
  FolderScan(F);
  TCheck((FsKind = FS_CS) And FsMain And (FsMainFile = 'Program.cs') And Not FsWeb, 'console : Main dans Program.cs');
  S := FolderSlnCreate(F);
  TCheck((S <> '') And LoadSolution(S), 'console : solution creee et relue');
  TEq(Prj^[0].OutputType, 'Exe', 'console : OutputType Exe');
  TEqI(StartupProject, 0, 'console : projet de demarrage');
  TEqI(WebProject, -1, 'console : pas un site Web');
  ClearModel;
  { programme C : vcxproj avec ClCompile et ClInclude }
  F := TestDir + 'PROGC\';
  If EraseFile(F + 'PROGC.sln') Then ;
  If EraseFile(F + 'PROGC.vcxproj') Then ;
  If EraseFile(F + 'PROGC.vcxproj.filters') Then ;
  If MakeDirs(F) Then ;
  TWrite2(F + 'main.c', '#include "util.h"', 'int main(void) { return carre(3) - 9; }');
  TWrite2(F + 'util.c', '#include "util.h"', 'int carre(int x) { return x * x; }');
  TWrite2(F + 'util.h', 'int carre(int x);', '');
  FolderScan(F);
  TCheck((FsKind = FS_CPP) And (FsNCpp = 2) And (FsNH = 1) And FsMain, 'C : sources, en-tete et main');
  S := FolderSlnCreate(F);
  TCheck((S <> '') And LoadSolution(S), 'C : solution creee et relue ' + ModelErr);
  TCheck((NPrj = 1) And (Prj^[0].Kind = PK_CPP) And IsExeProj(0), 'C : projet C++ Application');
  TEqI(TItems(0, IK_COMPILE), 2, 'C : ClCompile');
  TEqI(TItems(0, IK_INCLUDE), 1, 'C : ClInclude');
  TCheck(Not FileExists(F + 'PROGC.cpp'), 'C : pas de PROGC.cpp ajoute');
  ClearModel;
  { dossier sans source : rien a creer }
  F := TestDir + 'NOTES\';
  If MakeDirs(F) Then ;
  TWrite2(F + 'lisezmoi.txt', 'notes', '');
  FolderScan(F);
  TEqI(FsKind, FS_NONE, 'dossier sans source');
  TEq(FolderSlnCreate(F), '', 'dossier sans source : pas de solution');
  { Non (reponse des essais) : rien n'est cree }
  F := TestDir + 'NONCREE\';
  If EraseFile(F + 'NONCREE.sln') Then ;
  If MakeDirs(F) Then ;
  TWrite2(F + 'A.cs', 'class A { }', '');
  If OpenFolder(F) Then ;
  TCheck((SolKind = SK_FOLDER) And Not CanBuild, 'Non : la generation ne part pas');
  TCheck(Not FileExists(F + 'NONCREE.sln') And Not FileExists(F + 'NONCREE.csproj'), 'Non : rien n''est cree');
  ClearModel;
End;

Procedure RunUiTests;
Var W, K, N : LongInt; S, F : String; P0 : TDlProj;
Begin
  Log('Editeur');
  W := NewFilledDoc(16);
  TCheck(W >= 0, 'document en memoire');
  If W < 0 Then Exit;
  Wins[W].Lang := LG_CS;
  UndoOff := True;
  If DocIns(W, 0, 'class A') Then ;
  If DocIns(W, 1, '{') Then ;
  If DocIns(W, 2, '}') Then ;
  UndoOff := False;
  Wins[W].CY := 1; Wins[W].CX := 1;
  UndoBegin(W, False);
  EnterKey(W);
  TEq(DocText(W), 'class A|{|    |}|', 'Entree entre accolades : retrait');
  UndoBegin(W, True);
  For K := 1 To 4 Do TypeChar(W, 'x');
  TEq(GetLine(W, 2), '    xxxx', 'frappe');
  TCheck(UndoStep(W, False), 'annuler la frappe');
  TEq(GetLine(W, 2), '    ', 'texte apres annulation');
  TCheck(UndoStep(W, True), 'retablir');
  TEq(GetLine(W, 2), '    xxxx', 'texte apres retablissement');
  Wins[W].CY := 0; Wins[W].SelOn := False;
  CommentBlock(W, True);
  TEq(GetLine(W, 0), '// class A', 'commenter (C#)');
  CommentBlock(W, False);
  TEq(GetLine(W, 0), 'class A', 'decommenter (C#)');
  FindText := 'XXXX'; FindCase := False; FindWord := False;
  Wins[W].CY := 0; Wins[W].CX := 0;
  TCheck(FindAgain(W, False) And (Wins[W].CY = 2) And (Wins[W].SAX = 4), 'rechercher sans casse');
  ReplText := 'y';
  N := ReplaceAll(W);
  TCheck((N = 1) And (GetLine(W, 2) = '    y'), 'remplacer tout');
  Wins[W].CY := 1; Wins[W].CX := 0;
  FindMatch(W);
  TCheck((MatchW = W) And (MatchL2 = 3), 'accolade correspondante');
  TEqI(DeclLevel('    public static int Somme(int a, int b)', 'Somme'), 1, 'definition : methode');
  TEqI(DeclLevel('internal class Calcul', 'Calcul'), 2, 'definition : classe');
  TEqI(DeclLevel('        int s = Somme(1, 2);', 'Somme'), 0, 'definition : appel ignore');
  { enregistrement et relecture (UTF-8, CR LF) }
  F := TestDir + 'EDIT.CS';
  SetLine(W, 0, 'class ' + Chr(130) + 't' + Chr(130));
  TCheck(SaveFile(W, F), 'enregistrer un document');
  CloseDocNow(W);
  W := OpenDoc(F, True);
  TCheck((W >= 0) And (Wins[W].NLines = 4) And (GetLine(W, 0) = 'class ' + Chr(130) + 't' + Chr(130)) And Wins[W].Crlf,
         'relire le document (UTF-8, CR LF)');
  If W >= 0 Then CloseDocNow(W);
  S := ExpandTabs('a' + Chr(9) + 'b');
  TEq(S, 'a   b', 'tabulations -> espaces');
  { lignes de l'Explorateur sur DEMO }
  If (SolKind <> SK_NONE) Then ;
  { Telecharger un projet (demande 319) }
  Log('Telecharger un projet');
  NDl := 0;
  TEqI(DlRestore, 2, 'projets predefinis');
  TEq(DlLine(0), 'boso|https://github.com/gladir/boso|master|\SOURCE\boso|5800', 'ligne de DEVENV.INI (boso)');
  TCheck(DlParse(DlLine(1), P0) And (P0.Name = 'CRM-DarkSlateBlue') And (P0.Branch = 'main') And
         (P0.Dest = '\SOURCE\CRM-DarkSlateBlue') And (P0.SizeKb = 125000), 'relire une ligne (CRM-DarkSlateBlue)');
  TEqI(DlRestore, 0, 'predefinis deja presents');
  DlDrv := 'C:';
  TEq(DlFull('\SOURCE\boso'), 'C:\SOURCE\boso', 'dossier sur l''unite systeme');
  TEq(DlFull('Essai'), 'C:\SOURCE\Essai', 'nom seul dans \SOURCE');
  TEq(DlFull('e:/projets/x/'), 'E:\projets\x', 'dossier avec unite');
  TEq(DlCloneArgs(DlList[0], DlFull(DlList[0].Dest)),
      'clone -b "master" "https://github.com/gladir/boso" "C:\SOURCE\boso"', 'commande git clone');
  TEq(DlCheck(DlList[1], 1), '', 'projet predefini valable');
  P0 := DlList[0];
  TCheck(DlCheck(P0, -1) <> '', 'nom deja dans la liste refuse');
  P0.Name := 'X'; P0.Url := 'ftp://a/b';
  TCheck(DlCheck(P0, -1) <> '', 'adresse ftp:// refusee');
  P0.Url := 'git://10.0.2.2/boso'; P0.Branch := 'mau vaise';
  TCheck(DlCheck(P0, -1) <> '', 'branche avec un blanc refusee');
  P0.Branch := ''; P0.Dest := 'C:';
  TCheck(DlCheck(P0, -1) <> '', 'racine refusee');
  P0.Dest := 'X';
  TEq(DlCheck(P0, -1), '', 'projet ajoute valable');
  TEq(KbStr(5800), '5,6 Mo', 'taille en Mo');
  NDl := 0; DlDrv := '';
  FolderTests;
End;

{ ==================================================================== }
{ Programme principal                                                   }
{ ==================================================================== }

Var
  MFl, Sw, Sh, MK, MX, MY, Wd, Ht : LongInt;
  MS : String;

Procedure Usage;
Begin
  WriteLn(PRODUCT + ' ' + VERSION + ' - environnement de developpement d''OS2-Zero');
  WriteLn('DEVENV [fichier.sln | fichier.slnx | projet.csproj | projet.vcxproj | fichier | repertoire]');
  WriteLn('DEVENV /TEST   essais internes (sortie standard et COM1)');
  WriteLn('DEVENV /?      cette aide');
  WriteLn('Compilateurs : C:\CSC.EXE (Zero C#), C:\CPPC.EXE ; Git : C:\GIT.EXE (Outils, Options)');
End;

Function FirstFile(D, N : String) : String;
Begin
  If FileExists(D + N) Then FirstFile := D + N Else FirstFile := 'C:\' + N;
End;

BEGIN
  FileMode := 0;
  InsMode := True;
  TabSz := 4;
  GuidSeed := KTicks;
  Frame := 0; Client := 0; MenuHw := 0; CtxMenu := 0; DlgFr := 0;
  ShowTool := True; ShowStatus := True; ShowRight := True; ShowBottom := True; ShowLines := True;
  FullScreen := False; StartMode := False;
  RPW := 240; BPH := 140;
  RightTab := RT_EXPL; BottomTab := BT_OUT; Focus := FP_DOC; OutSrc := OS_BUILD;
  FiltErr := True; FiltWarn := True; FiltMsg := True;
  ActDoc := -1; NTab := 0; TabFirst := 0;
  RowSel := -1; RowTop := 0; NRows := 0; GSel := 0; GTop := 0;
  Drag := DG_NONE; TbHot := -1; RunSes := -1; RunDir := ''; NJob := 0; JobCur := 0;
  WinPosX := -1; WinPosY := -1; WinPosW := -1; WinPosH := -1;
  DefTarget := TG_OS2; CurCfg := 'Debug'; CurPlat := 'Any CPU'; StartProj := -1;
  For MK := 1 To MAXREC Do Recent[MK] := '';
  NDl := 0; DlInit := False; DlDrv := '';
  ExeDir := UpStr(DirOf(FExpand(ParamStr(0))));
  GetDir(0, WorkDir);
  WorkDir := AddSl(UpStr(WorkDir));
  StartDir := WorkDir;
  If Not DirWritable(WorkDir) Then
    If DirWritable('D:\') Then WorkDir := 'D:\'
    Else If DirWritable('C:\') Then WorkDir := 'C:\';
  If DirWritable(ExeDir) Then IniPath := ExeDir + 'DEVENV.INI' Else IniPath := WorkDir + 'DEVENV.INI';
  SampleDir := 'C:\VITRINE\';
  If DirExists(ExeDir + 'VITRINE') Then SampleDir := ExeDir + 'VITRINE\';
  WebRunProj := -1;
  CscPath := FirstFile(ExeDir, 'CSC.EXE');
  CppcPath := FirstFile(ExeDir, 'CPPC.EXE');
  GitPath := FirstFile(ExeDir, 'GIT.EXE');
  If (ParamCount >= 1) And ((ParamStr(1) = '/?') Or (ParamStr(1) = '-?') Or (UpStr(ParamStr(1)) = '/H')) Then
  Begin
    Usage;
    Halt(0);
  End;
  TestMode := (ParamCount >= 1) And (UpStr(ParamStr(1)) = '/TEST');
  If Not StoreInit Or Not ModelInit Then
  Begin
    WriteLn(PRODUCT + ' : memoire insuffisante');
    Halt(2);
  End;
  Rows := MemGet(SizeOf(TRowArr));
  Errs := MemGet(SizeOf(TErrArr));
  For MK := 0 To NOS - 1 Do
  Begin
    Outs[MK] := MemGet(SizeOf(TOutArr));
    NOut[MK] := 0; OutTop[MK] := 0;
  End;
  If (Rows = Nil) Or (Errs = Nil) Or (Outs[NOS - 1] = Nil) Then
  Begin
    WriteLn(PRODUCT + ' : memoire insuffisante');
    Halt(2);
  End;
  ClearModel;
  If TestMode Then
  Begin
    GuidSeed := 12345;
    TestDir := WorkDir + 'VSTEST\';
    RunTests;
    RunUiTests;
    Log('');
    Log('DEVENV /TEST (avec l''editeur) : ' + IStr(TestOk + TestBad) + ' essais, ' + IStr(TestBad) + ' echec(s)');
    If TestBad = 0 Then Log('DEVENV /TEST : TOUT VA BIEN') Else Log('DEVENV /TEST : ECHECS');
    If TestBad = 0 Then Halt(0) Else Halt(1);
  End;
  IniLoad;
  { Telecharger un projet : les deux projets predefinis au premier lancement }
  If Not DlInit Then If DlRestore > 0 Then ;
  If GitUser = '' Then GitUser := '';
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 64);
  Dummy := WinRegisterClass(Hab, Z('DEVENV'), LongInt(@MainProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('DVDLG'), LongInt(@DlgProc), 0, 0);
  IcoInit;
  { progression de CSC et CPPC (/prg) }
  PrgCsc := 0; PrgCpp := 0;
  {$IFDEF OS2PC}
  If DosAllocSharedMem(LongInt(@PrgCsc), Z('\SHAREMEM\ZCSC.PRG'), 4096, $13) <> 0 Then
    If DosGetNamedSharedMem(LongInt(@PrgCsc), Z('\SHAREMEM\ZCSC.PRG'), 3) <> 0 Then PrgCsc := 0;
  If DosAllocSharedMem(LongInt(@PrgCpp), Z('\SHAREMEM\ZCPPC.PRG'), 4096, $13) <> 0 Then
    If DosGetNamedSharedMem(LongInt(@PrgCpp), Z('\SHAREMEM\ZCPPC.PRG'), 3) <> 0 Then PrgCpp := 0;
  {$ENDIF}
  MFl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_SIZEBORDER Or FCF_MINBUTTON Or FCF_MAXBUTTON Or FCF_TASKLIST;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@MFl), Z('DEVENV'), Z2(PRODUCT), 0, 0, 0, LongInt(@Client));
  BuildMenu;
  Sw := WinQuerySysValue(HWND_DESKTOP, 20); Sh := WinQuerySysValue(HWND_DESKTOP, 21);
  If (WinPosW >= 400) And (WinPosH >= 300) Then
  Begin
    Wd := MinI(WinPosW, Sw); Ht := MinI(WinPosH, Sh);
    MX := MaxI(0, MinI(WinPosX, Sw - Wd)); MY := MaxI(0, MinI(WinPosY, Sh - Ht));
  End
  Else If Sw <= 800 Then
  Begin
    MX := 0; MY := 0; Wd := Sw; Ht := Sh;
  End
  Else
  Begin
    Wd := 800; Ht := MinI(600, Sh);
    MX := (Sw - Wd) Div 2; MY := (Sh - Ht) Div 2;
  End;
  WinPosX := MX; WinPosY := MY; WinPosW := Wd; WinPosH := Ht;
  Dummy := WinSetWindowPos(Frame, HWND_TOP, MX, MY, Wd, Ht, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  Dummy := WinQueryWindowRect(Client, LongInt(@Qmsg));
  CW := Qmsg[2]; CH := Qmsg[3];
  { fichier de la ligne de commande, sinon la fenetre de demarrage dans
    C:\VITRINE }
  MS := '';
  For MK := 1 To ParamCount Do
    If (ParamStr(MK) <> '') And (ParamStr(MK)[1] <> '/') Then MS := ParamStr(MK);
  If MS <> '' Then OpenAny(MS)
  Else
  Begin
    StartMode := True;
    If DirExists(SampleDir) Then
    Begin
      LastDir := SampleDir;
      GoDir(SampleDir);
      If (Recent[1] = '') And FileExists(SampleDir + 'DEMO.SLN') Then Recent[1] := SampleDir + 'DEMO.SLN';
    End;
  End;
  If Not FileExists(CscPath) Then StatusMsg := Acc('Attention : Zero C# introuvable (') + CscPath + ')';
  MenuStates;
  Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  Redraw;
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  Dummy := WinDestroyWindow(Frame);
END.
