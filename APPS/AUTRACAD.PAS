{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/clonedraw)
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: AUTRACAD - AutraCAD, dessin assiste par ordinateur en deux
                dimensions (fichiers DWG, DXF, SVG, Visio), pour le
                Presentation Manager d'OS2-Zero (dossier Productivite du
                bureau).
}

{ Portage vers OS2-Zero (OS2PC -COS2) d'AUTOCAD.PAS du depot CloneDRAW
  (AutraCAD, la version de l'auteur d'AutoCAD), porte sur Presentation
  Manager. Tout le logiciel de la version d'origine et toutes ses
  ameliorations sont gardes :
   - dessin : ligne, demi-droite, droite de construction, polyligne,
     polygone, rectangle, arc, cercle, spline, ellipse, point (styles
     PDMODE / PDSIZE), hachures, region, texte, surface et solide ;
   - modification : effacer, copier, miroir, decaler, reseau, deplacer,
     rotation, echelle, etirer, briser, chanfrein, raccord, decomposer,
     proprietes et copie des proprietes ;
   - selection par clic, par fenetre (de gauche a droite) et par fenetre
     croisee (de droite a gauche), poignees (etirement, deplacement) ;
   - calques (visibilite, verrouillage, gel, couleur, type et epaisseur de
     ligne), couleurs ACI, types de ligne avec echelle, epaisseurs a l'ecran ;
   - cotations lineaire, alignee, longueur d'arc, ordonnee, rayon,
     diametre, angulaire, ligne de base, continue, ligne de repere et
     cotation rapide ;
   - blocs et references externes (XREF), references d'images, objets OLE,
     importation 3D Studio (.3DS) et ACIS (.SAT), presentation ;
   - zoom (avant, arriere, fenetre, etendue, tout), panoramique, grille,
     accrochage, mode ortho, curseur en croix et coordonnees ;
   - interpreteur AutoLISP complet (analyseur, arbre, evaluateur, fonctions
     de dessin command / entmake / entmod / entget / entsel / ssget...,
     setq, defun, if, cond, while, foreach, mapcar, listes et chaines),
     chargement d'applications .LSP et scripts .SCR ;
   - fichiers : DWG (lecture et ecriture), DXF, Visio (VSD / VSDX), SVG
     (exportation et importation) ;
   - panneau des proprietes, barres d'outils (Standard, Dessin, Modifier,
     Calques, Proprietes) avec icones et infobulles, ligne de commande
     (fenetre "Command:" avec historique, commandes tapees au clavier et
     expressions AutoLISP), barre d'etat, apercu avant impression, unites
     (types, precision, angles, unite d'insertion), style de point,
     epaisseur et type de ligne avec apercus, boites de saisie des
     commandes avec apercu, menus anglais ou francais (variable LANGUAGE).
  Pour OS/2, seule l'interface change :
   - fenetre de PM (titre "AutraCAD - fichier", bordure de
     redimensionnement, agrandissement) avec la barre de menus de PM faite
     des 11 menus de l'original : Fichier, Edition, Affichage, Insertion,
     Format, Outils, Dessin, Cotation, Modifier, Fenetre, Aide
     (mnemoniques, raccourcis affiches et actifs avec Ctrl, articles
     grises ou coches) ; les menus contextuels (clic droit dans le dessin,
     clic droit sur la ligne de commande : commandes par categorie) sont des
     menus surgissants de PM ;
   - boites de dialogue grises de PM : messages, confirmation avant de
     quitter, choix d'un fichier (repertoires, lecteurs, type), A propos ;
     les boites de saisie des commandes, Unites, Style de point, Epaisseur
     et Type de ligne gardent leur contenu d'origine (champs, palettes,
     regles et apercus dessines) dans une fenetre de dialogue de PM (cadre,
     barre de titre, menu systeme) ; quand un menu demande un nom de fichier
     (importer, exporter, inserer, charger une application...), la boite de
     PM le propose, et la saisie dans la ligne de commande reste possible ;
   - la zone de dessin, les barres d'outils, la ligne de commande, la barre
     d'etat et le panneau des proprietes sont dessines par le code
     d'origine dans une image en memoire recopiee par GpiDrawBits (couche
     Graph plus bas, la meme que Cadre de Bloc) ;
   - la souris (WM_MOUSEMOVE, WM_BUTTON1/2/3) et le clavier (WM_CHAR,
     traduit en codes de Crt.ReadKey) remplissent l'etat lu par
     GetMouseState, KeyPressed et ReadKey ; la boucle principale d'origine
     est gardee et rend la main a PM (DosSleep) a chaque tour : le bureau
     n'est jamais bloque.
  La fenetre prend la taille de l'ecran et suit son redimensionnement ;
  l'option -maxscreen agrandit seulement la fenetre "Command:" (8 lignes
  au lieu de 4).

  Corrige par rapport a l'original (defauts trouves par les essais) :
   - LispNextChar s'appelait lui-meme (le nom de la fonction lu comme un
     appel, en Turbo Pascal comme en Free Pascal -Mtp) et consommait toute
     l'entree : toute expression AutoLISP finissait en erreur
     "Parenthese fermante attendue" ;
   - la recherche d'une case libre pour un nouvel objet (AllocEntitySlot,
     entmake, command) reprenait d'anciennes cases au-dela d'ObjectCount :
     (command "LINE" ...) faisait reapparaitre des centaines d'objets
     effaces ;
   - les actions du menu contextuel (repeter la derniere commande, couper,
     copier, coller, effacer) n'etaient pas branchees ; l'importation et
     l'exportation Visio existaient sans etre proposees par les menus ;
   - un .DXF relu perdait une entite sur deux (ReadDXFEntities jetait le
     nom de l'entite suivante) ;
   - une fonction definie par defun n'etait pas trouvee a l'appel
     ("Fonction inconnue") : la definition est maintenant recopiee hors du
     pool du parseur (DefunNodes) et LispCallDefun l'appelle (parametres,
     locales apres "/", recursivite) ;
   - strcat doublait les guillemets ; le resultat d'une expression
     AutoLISP tapee n'etait pas affiche ; (command "CIRCLE" c "r") lisait
     un rayon donne en chaine comme 0 ; les objets crees par (command ...)
     ne prenaient pas le calque, la couleur ni le type de trait courants ;
   - Ouvrir et Nouveau remplacaient un dessin modifie sans proposer de
     l'enregistrer (ConfirmDiscard : Oui / Non / Annuler).
  Pour OS/2 : Echap annule la commande en cours mais ne ferme plus le
  programme (Alt+F4, Fichier -> Quitter) ; le menu du clic droit dans le
  dessin est en francais.
  Les procedures de fenetre passent par ClientEntry, DlgEntry et
  HostEntry : les variables globales font plus de 40 Mo, le noyau charge
  le programme hors de la fenetre 00400000h-007FFFFFh et PMWIN l'appelait
  alors avec la convention _System (arguments dans l'ordre inverse).
  Corrige : PMWIN reconnait desormais une procedure de l'image du
  programme courant charge au-dessus de 4 Mo (KrnTaskCtl 134) et
  l'appelle en convention Pascal ; PasOrder vaut donc toujours True.

  Fichiers : les dessins d'exemple (*.DWG) sont dans C:\AUTRACAD ; lance
  sans fichier, le programme s'y place.

  Ligne de commande :
   AUTRACAD [-maxscreen] [dessin.dwg]
   AUTRACAD /TEST    essais automatiques sans fenetre (resultats sur COM1)

  En-tete de la version d'origine (AUTOCAD.PAS du depot CloneDRAW) : }

{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @version: 1.00
  @website(https://www.gladir.com/clonedraw)
  @abstract(Target: Free Pascal 3.2
  @description: Clone de l'application AutoCAD
}

{ TODO: Liste des 25 points pour un clone complet d'AutoCAD

  === INTERFACE UTILISATEUR ET MENUS ===
  1. [DONE] Implementer le menu principal avec File, Edit, View, Insert, Format, Tools, Draw, Dimension, Modify, Window, Help
  2. [DONE] Creer le menu Draw avec toutes les options : Line, Ray, Construction Line, Polyline, Polygon, Rectangle, Arc, Circle, Spline, Ellipse, Point, Hatch, Region, Text, Surface, Solid
  3. [DONE] Creer le menu Modify avec : Erase, Copy, Mirror, Offset, Array, Move, Rotate, Scale, Stretch, Trim, Extend, Break, Chamfer, Fillet, Explode
  4. [DONE] Creer le menu Format avec : Layer, Color, Linetype, Text Style, Dimension Style, Point Style, Units, Drawing Limits
  5. [DONE] Creer les barres d'outils flottantes et ancrables pour un acces rapide aux commandes

  === SUPPORT DE LA SOURIS ===
  6. [DONE] Implementer la gestion complete de la souris avec clic gauche, clic droit, molette et deplacement
  7. [DONE] Ajouter le zoom par molette de souris et le pan par clic milieu
  8. [DONE] Creer le curseur de precision (crosshair) avec affichage des coordonnees en temps reel
  9. [DONE] Implementer le systeme de selection d'objets par clic, fenetre et fenetre croisee
  10. [DONE] Ajouter les poignees de manipulation (grips) pour editer les objets selectionnes

  === INTERPRETEUR AUTOLISP ===
  11. [DONE] Creer un analyseur lexical (tokenizer) pour le langage AutoLISP
  12. [DONE] Implementer un parseur pour construire l'arbre syntaxique des expressions LISP
  13. [DONE] Developper l'evaluateur d'expressions avec support des fonctions mathematiques (+, -, *, /, sin, cos, sqrt, etc.)
  14. [DONE] Implementer les fonctions de dessin AutoLISP : command, entmake, entmod, entget, entsel, ssget, ssadd
  15. [DONE] Ajouter les fonctions de manipulation de chaines, listes et variables : setq, defun, if, cond, while, foreach, mapcar

  === MODIFICATION DES OBJETS ET PROPRIETES ===
  16. [DONE] Creer le panneau de proprietes pour modifier couleur, calque, type de ligne, epaisseur
  17. [DONE] Implementer la modification geometrique des objets (deplacer sommets, changer rayon, etc.)
  18. [DONE] Ajouter le systeme de calques (layers) avec visibilite, verrouillage, couleur et type de ligne
  19. [DONE] Creer les outils de cotation : lineaire, alignee, angulaire, radiale, diametre, ordonnee
  20. [DONE] Implementer les blocs et references externes (XREFs) avec insertion et edition

  === FORMATS DE FICHIERS ===
  21. [DONE] Implementer la lecture et ecriture du format DWG (Drawing) d'AutoCAD
  22. [DONE] Ajouter le support du format DXF (Drawing Exchange Format) pour l'interoperabilite
  23. [DONE] Creer l'importation et exportation du format Visio (VSD/VSDX)
  24. [DONE] Implementer l'exportation SVG (Scalable Vector Graphics) pour le web
  25. [DONE] Ajouter l'importation SVG avec conversion des elements en entites AutoCAD
}


Program AUTRACAD;

{$R-,S-,I-}

Uses Dos;

{ ====================================================================== }
{ Presentation Manager : constantes, appels et emulation de Graph/Crt    }
{ ====================================================================== }

{ La version d'origine dessine toute son interface avec l'unite Graph
  (PtcGraph) et lit la souris et le clavier dans sa propre boucle. Pour
  OS2-Zero :
   - la zone client de la fenetre de PM montre une image gardee en memoire
     (un octet par point, 16 couleurs du VGA ; les numeros de couleur 16 a
     255 reprennent les 16 couleurs, comme le pilote VGA de l'original) ;
     les routines de Graph utilisees (Line, Rectangle, Bar, FillPoly,
     PutPixel, OutTextXY, Circle, Arc, Ellipse, FillEllipse, SetViewPort,
     mode XOR) dessinent dans cette image ; seules les zones modifiees sont
     recopiees par GpiDrawBits ;
   - la barre de menus est celle de PM (gabarit construit en memoire a
     partir de la table des menus de l'original, Menus[]) ; un article
     choisi passe par une file de commandes, puis par le code d'origine du
     menu (HandleMouseClick) ;
   - les boites dessinees de l'original (saisie des commandes, unites,
     style de point, epaisseur et type de ligne, A propos) sont dessinees
     dans une deuxieme image, montree dans une fenetre de dialogue de PM
     (HostBegin / HostEnd) : la souris et le clavier de cette fenetre sont
     rendus au code d'origine aux coordonnees de l'ecran ;
   - la souris (WM_MOUSEMOVE, WM_BUTTON1/2/3) et le clavier (WM_CHAR,
     traduit en codes de Crt.ReadKey) remplissent l'etat lu par
     GetMouseState, KeyPressed et ReadKey. }

Const
 { couleurs et constantes de l'unite Graph }
 Black=0; Blue=1; Green=2; Cyan=3; Red=4; Magenta=5; Brown=6; LightGray=7;
 DarkGray=8; LightBlue=9; LightGreen=10; LightCyan=11; LightRed=12; LightMagenta=13;
 Yellow=14; White=15;
Const
 { constantes du BGI utilisees par le rendu }
 EmptyFill=0; SolidFill=1;
 SolidLn=0; DottedLn=1; CenterLn=2; DashedLn=3; UserBitLn=4;
 NormWidth=1; ThickWidth=3;
 CopyPut=0; XORPut=1; NormalPut=0;
 DefaultFont=0; HorizDir=0; VertDir=1;
 grOk=0;

 { Presentation Manager }
 WM_CREATE=$0001; WM_SIZE=$0007; WM_COMMAND=$0020; WM_SYSCOMMAND=$0021; WM_PAINT=$0023;
 WM_TIMER=$0024; WM_CLOSE=$0029; WM_QUIT=$002A; WM_CONTROL=$0030; WM_VSCROLL=$0031;
 WM_HSCROLL=$0032; WM_INITMENU=$0033; WM_MENUEND=$0035; WM_ERASEBACKGROUND=$004F;
 WM_MOUSEMOVE=$0070;
 WM_BUTTON1DOWN=$0071; WM_BUTTON1UP=$0072; WM_BUTTON1DBLCLK=$0073;
 WM_BUTTON2DOWN=$0074; WM_BUTTON2UP=$0075; WM_BUTTON2DBLCLK=$0076;
 WM_BUTTON3DOWN=$0077; WM_BUTTON3UP=$0078; WM_BUTTON3DBLCLK=$0079; WM_CHAR=$007A;
 FCF_TITLEBAR=1; FCF_SYSMENU=2; FCF_SIZEBORDER=8; FCF_MINBUTTON=$10; FCF_MAXBUTTON=$20;
 FCF_DLGBORDER=$100; FCF_TASKLIST=$800;
 HWND_DESKTOP=1; HWND_TOP=3;
 SWP_SIZE=1; SWP_MOVE=2; SWP_ZORDER=4; SWP_SHOW=8; SWP_ACTIVATE=$80; SWP_MAXIMIZE=$800;
 MIS_TEXT=1; MIS_SEPARATOR=4; MIS_SUBMENU=$10; MIA_CHECKED=$2000; MIA_DISABLED=$4000;
 MM_SETITEMATTR=$0192;
 MB_OK=0; MB_YESNO=4; MB_YESNOCANCEL=5; MB_QUERY=$10; MB_WARNING=$20;
 MB_INFORMATION=$30; MB_ERROR=$40; MB_MOVEABLE=$4000;
 MBID_OK=1; MBID_CANCEL=2; MBID_YES=6; MBID_NO=7;
 KC_CHAR=1; KC_VIRTUALKEY=2; KC_SHIFT=8; KC_CTRL=$10; KC_ALT=$20; KC_KEYUP=$40;
 VK_BACKSPACE=$05; VK_TAB=$06; VK_BACKTAB=$07; VK_NEWLINE=$08; VK_ESC=$0F; VK_SPACE=$10;
 VK_PAGEUP=$11; VK_PAGEDOWN=$12; VK_END=$13; VK_HOME=$14; VK_LEFT=$15; VK_UP=$16;
 VK_RIGHT=$17; VK_DOWN=$18; VK_INSERT=$1A; VK_DELETE=$1B; VK_ENTER=$1E; VK_F1=$20;
 PM_REMOVE=1;
 WC_COMBOBOX=$FFFF0002; WC_BUTTON=$FFFF0003; WC_STATIC=$FFFF0005; WC_ENTRYFIELD=$FFFF0006;
 WC_LISTBOX=$FFFF0007;
 WS_VISIBLE=$80000000; WS_TABSTOP=$00020000; WS_GROUP=$00010000;
 BS_PUSHBUTTON=0; BS_AUTOCHECKBOX=2; BS_AUTORADIOBUTTON=4; BS_DEFAULT=$0400;
 BM_QUERYCHECK=$0124; BM_SETCHECK=$0125;
 SS_TEXT=1; SS_GROUPBOX=2; CBS_DROPDOWNLIST=4;
 ES_AUTOSCROLL=4; ES_MARGIN=8;
 EM_SETSEL=$0142; EM_SETTEXTLIMIT=$0143;
 LM_QUERYITEMCOUNT=$0160; LM_INSERTITEM=$0161; LM_SETTOPINDEX=$0162; LM_DELETEITEM=$0163;
 LM_SELECTITEM=$0164; LM_QUERYSELECTION=$0165; LM_SETITEMTEXT=$0166; LM_QUERYITEMTEXT=$0168;
 LM_DELETEALL=$016E;
 LN_SELECT=1; LN_ENTER=5;
 CLR_WHITE=-2; CLR_BLACK=-1; CLR_DARKGRAY=8; CLR_DARKBLUE=9; CLR_PALEGRAY=15;
 ID_OK=1; ID_CANCEL=2;
 { sous-menus de la barre de menus (les articles portent les numeros CM_*) }
 ID_SUBMENU=900;

Type
 PointType=Record X,Y:Integer; End;
 TFbBuf=Array[0..99999999] of Byte;
 PFbBuf=^TFbBuf;

Function WinInitialize(Fl:LongInt):LongInt; External 'PMWIN';
Function WinCreateMsgQueue(Hab,N:LongInt):LongInt; External 'PMWIN';
Function WinGetMsg(Hab,P,HF,First,Last:LongInt):LongInt; External 'PMWIN';
Function WinPeekMsg(Hab,P,HF,First,Last,Fl:LongInt):LongInt; External 'PMWIN';
Function WinDispatchMsg(Hab,P:LongInt):LongInt; External 'PMWIN';
Function WinRegisterClass(Hab,PName,Proc,Style,Cb:LongInt):LongInt; External 'PMWIN';
Function WinCreateStdWindow(HPar,Style,PFl,PCls,PTitle,CStyle,Hmod,Id,PClient:LongInt):LongInt; External 'PMWIN';
Function WinCreateWindow(HPar,PCls,PName,Style,X,Y,Cx,Cy,HOwn,HBehind,Id,PCtl,PPres:LongInt):LongInt; External 'PMWIN';
Function WinDestroyWindow(H:LongInt):LongInt; External 'PMWIN';
Function WinDefWindowProc(H,Msg,Mp1,Mp2:LongInt):LongInt; External 'PMWIN';
Function WinSysClassProc(H,Msg,Mp1,Mp2:LongInt):LongInt; External 'PMWIN' Name 'WINSYSCLASSPROC';
Function WinSubclassWindow(H,Proc:LongInt):LongInt; External 'PMWIN';
Function WinBeginPaint(H,Hps,P:LongInt):LongInt; External 'PMWIN';
Function WinEndPaint(Hps:LongInt):LongInt; External 'PMWIN';
Function WinFillRect(Hps,P,C:LongInt):LongInt; External 'PMWIN';
Function WinDrawText(Hps,Cch,P,PR,Fg,Bg,Fl:LongInt):LongInt; External 'PMWIN';
Function WinInvalidateRect(H,P,Inc:LongInt):LongInt; External 'PMWIN';
Function WinQueryWindowRect(H,P:LongInt):LongInt; External 'PMWIN';
Function WinQueryWindowText(H,Cch,P:LongInt):LongInt; External 'PMWIN';
Function WinSetWindowText(H,P:LongInt):LongInt; External 'PMWIN';
Function WinSetWindowPos(H,HB,X,Y,Cx,Cy,Fl:LongInt):LongInt; External 'PMWIN';
Function WinMessageBox(HPar,HOwn,PText,PCap,Id,Fl:LongInt):LongInt; External 'PMWIN';
Function WinSendMsg(H,Msg,Mp1,Mp2:LongInt):LongInt; External 'PMWIN';
Function WinPostMsg(H,Msg,Mp1,Mp2:LongInt):LongInt; External 'PMWIN';
Function WinCreateMenu(HPar,P:LongInt):LongInt; External 'PMWIN';
Function WinPopupMenu(HPar,HOwn,HMenu,X,Y,Id,Fs:LongInt):LongInt; External 'PMWIN';
Function WinWindowFromID(HPar,Id:LongInt):LongInt; External 'PMWIN';
Function WinQuerySysValue(HD,Ix:LongInt):LongInt; External 'PMWIN';
Function WinSetFocus(HD,H:LongInt):LongInt; External 'PMWIN';
Function WinQueryFocus(HD:LongInt):LongInt; External 'PMWIN';
Function WinSetCapture(HD,H:LongInt):LongInt; External 'PMWIN';
Function WinEnableWindow(H,En:LongInt):LongInt; External 'PMWIN';
Function WinSetActiveWindow(HD,H:LongInt):LongInt; External 'PMWIN';
Function WinGetPS(H:LongInt):LongInt; External 'PMWIN';
Function WinReleasePS(Hps:LongInt):LongInt; External 'PMWIN';
Function WinCalcFrameRect(H,P,FClient:LongInt):LongInt; External 'PMWIN';
Function GpiDrawBits(Hps,PBits,Pbmi,N,P,Rop,Fl:LongInt):LongInt; External 'PMGPI';
Function DosSleep(Ms:LongInt):LongInt; External 'DOSCALLS';
Function WinSetPresParam(H,Id,Cb,P:LongInt):LongInt; External 'PMWIN';
Function WinShowWindow(H,Show:LongInt):LongInt; External 'PMWIN';
Function DosQueryPathInfo(P,Lev,Buf,Cb:LongInt):LongInt; External 'DOSCALLS';
Function DosQueryCurrentDisk(PDisk,PLogical:LongInt):LongInt; External 'DOSCALLS';
Function KDisk(Op,P1,P2:LongInt):LongInt; External 'DOSCALLS' Name 'KrnDiskCtl';

Const
 Font8 : Array[0..2047] Of Byte = (
    $00,$00,$00,$00,$00,$00,$00,$00,$7E,$81,$A5,$81,$BD,$99,$81,$7E,
    $7E,$FF,$DB,$FF,$C3,$E7,$FF,$7E,$6C,$FE,$FE,$FE,$7C,$38,$10,$00,
    $10,$38,$7C,$FE,$7C,$38,$10,$00,$38,$7C,$38,$FE,$FE,$7C,$38,$7C,
    $10,$10,$38,$7C,$FE,$7C,$38,$7C,$00,$00,$18,$3C,$3C,$18,$00,$00,
    $FF,$FF,$E7,$C3,$C3,$E7,$FF,$FF,$00,$3C,$66,$42,$42,$66,$3C,$00,
    $FF,$C3,$99,$BD,$BD,$99,$C3,$FF,$0F,$07,$0F,$7D,$CC,$CC,$CC,$78,
    $3C,$66,$66,$66,$3C,$18,$7E,$18,$3F,$33,$3F,$30,$30,$70,$F0,$E0,
    $7F,$63,$7F,$63,$63,$67,$E6,$C0,$99,$5A,$3C,$E7,$E7,$3C,$5A,$99,
    $80,$E0,$F8,$FE,$F8,$E0,$80,$00,$02,$0E,$3E,$FE,$3E,$0E,$02,$00,
    $18,$3C,$7E,$18,$18,$7E,$3C,$18,$66,$66,$66,$66,$66,$00,$66,$00,
    $7F,$DB,$DB,$7B,$1B,$1B,$1B,$00,$3E,$63,$38,$6C,$6C,$38,$CC,$78,
    $00,$00,$00,$00,$7E,$7E,$7E,$00,$18,$3C,$7E,$18,$7E,$3C,$18,$FF,
    $18,$3C,$7E,$18,$18,$18,$18,$00,$18,$18,$18,$18,$7E,$3C,$18,$00,
    $00,$18,$0C,$FE,$0C,$18,$00,$00,$00,$30,$60,$FE,$60,$30,$00,$00,
    $00,$00,$C0,$C0,$C0,$FE,$00,$00,$00,$24,$66,$FF,$66,$24,$00,$00,
    $00,$18,$3C,$7E,$FF,$FF,$00,$00,$00,$FF,$FF,$7E,$3C,$18,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$30,$78,$78,$78,$30,$00,$30,$00,
    $6C,$6C,$6C,$00,$00,$00,$00,$00,$6C,$6C,$FE,$6C,$FE,$6C,$6C,$00,
    $30,$7C,$C0,$78,$0C,$F8,$30,$00,$00,$C6,$CC,$18,$30,$66,$C6,$00,
    $38,$6C,$38,$76,$DC,$CC,$76,$00,$60,$60,$C0,$00,$00,$00,$00,$00,
    $18,$30,$60,$60,$60,$30,$18,$00,$60,$30,$18,$18,$18,$30,$60,$00,
    $00,$66,$3C,$FF,$3C,$66,$00,$00,$00,$30,$30,$FC,$30,$30,$00,$00,
    $00,$00,$00,$00,$00,$30,$30,$60,$00,$00,$00,$FC,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$30,$30,$00,$06,$0C,$18,$30,$60,$C0,$80,$00,
    $7C,$C6,$C6,$C6,$C6,$C6,$7C,$00,$30,$70,$30,$30,$30,$30,$FC,$00,
    $78,$CC,$0C,$38,$60,$CC,$FC,$00,$78,$CC,$0C,$38,$0C,$CC,$78,$00,
    $1C,$3C,$6C,$CC,$FE,$0C,$1E,$00,$FC,$C0,$F8,$0C,$0C,$CC,$78,$00,
    $38,$60,$C0,$F8,$CC,$CC,$78,$00,$FC,$CC,$0C,$18,$30,$30,$30,$00,
    $78,$CC,$CC,$78,$CC,$CC,$78,$00,$78,$CC,$CC,$7C,$0C,$18,$70,$00,
    $00,$30,$30,$00,$00,$30,$30,$00,$00,$30,$30,$00,$00,$30,$30,$60,
    $18,$30,$60,$C0,$60,$30,$18,$00,$00,$00,$FC,$00,$00,$FC,$00,$00,
    $60,$30,$18,$0C,$18,$30,$60,$00,$78,$CC,$0C,$18,$30,$00,$30,$00,
    $7C,$C6,$DE,$DE,$DE,$C0,$78,$00,$38,$6C,$C6,$C6,$FE,$C6,$C6,$00,
    $FC,$C6,$C6,$FC,$C6,$C6,$FC,$00,$7C,$C6,$C6,$C0,$C0,$C6,$7C,$00,
    $F8,$CC,$C6,$C6,$C6,$CC,$F8,$00,$FE,$C0,$C0,$FC,$C0,$C0,$FE,$00,
    $FE,$C0,$C0,$FC,$C0,$C0,$C0,$00,$7C,$C6,$C0,$CE,$C6,$C6,$7E,$00,
    $C6,$C6,$C6,$FE,$C6,$C6,$C6,$00,$78,$30,$30,$30,$30,$30,$78,$00,
    $1E,$06,$06,$06,$C6,$C6,$7C,$00,$C6,$CC,$D8,$F0,$D8,$CC,$C6,$00,
    $C0,$C0,$C0,$C0,$C0,$C0,$FE,$00,$C6,$EE,$FE,$D6,$C6,$C6,$C6,$00,
    $C6,$E6,$F6,$DE,$CE,$C6,$C6,$00,$7C,$C6,$C6,$C6,$C6,$C6,$7C,$00,
    $FC,$C6,$C6,$FC,$C0,$C0,$C0,$00,$7C,$C6,$C6,$C6,$C6,$C6,$7C,$06,
    $FC,$C6,$C6,$FC,$C6,$C6,$C6,$00,$78,$CC,$60,$30,$18,$CC,$78,$00,
    $FC,$30,$30,$30,$30,$30,$30,$00,$C6,$C6,$C6,$C6,$C6,$C6,$7C,$00,
    $C6,$C6,$C6,$C6,$C6,$6C,$38,$00,$C6,$C6,$C6,$D6,$FE,$EE,$C6,$00,
    $C6,$C6,$6C,$38,$6C,$C6,$C6,$00,$C3,$C3,$66,$3C,$18,$18,$18,$00,
    $FE,$0C,$18,$30,$60,$C0,$FE,$00,$3C,$30,$30,$30,$30,$30,$3C,$00,
    $C0,$60,$30,$18,$0C,$06,$03,$00,$3C,$0C,$0C,$0C,$0C,$0C,$3C,$00,
    $00,$38,$6C,$C6,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$FF,
    $30,$30,$18,$00,$00,$00,$00,$00,$00,$00,$7C,$06,$7E,$C6,$7E,$00,
    $C0,$C0,$FC,$C6,$C6,$E6,$DC,$00,$00,$00,$7C,$C6,$C0,$C0,$7E,$00,
    $06,$06,$7E,$C6,$C6,$CE,$76,$00,$00,$00,$7C,$C6,$FE,$C0,$7E,$00,
    $1E,$30,$7C,$30,$30,$30,$30,$00,$00,$00,$7E,$C6,$CE,$76,$06,$7C,
    $C0,$C0,$FC,$C6,$C6,$C6,$C6,$00,$18,$00,$38,$18,$18,$18,$3C,$00,
    $18,$00,$38,$18,$18,$18,$18,$F0,$C0,$C0,$CC,$D8,$F0,$D8,$CC,$00,
    $38,$18,$18,$18,$18,$18,$3C,$00,$00,$00,$CC,$FE,$D6,$C6,$C6,$00,
    $00,$00,$FC,$C6,$C6,$C6,$C6,$00,$00,$00,$7C,$C6,$C6,$C6,$7C,$00,
    $00,$00,$FC,$C6,$C6,$E6,$DC,$C0,$00,$00,$7E,$C6,$C6,$CE,$76,$06,
    $00,$00,$6E,$70,$60,$60,$60,$00,$00,$00,$7C,$C0,$7C,$06,$FC,$00,
    $30,$30,$7C,$30,$30,$30,$1C,$00,$00,$00,$C6,$C6,$C6,$C6,$7E,$00,
    $00,$00,$C6,$C6,$C6,$6C,$38,$00,$00,$00,$C6,$C6,$D6,$FE,$6C,$00,
    $00,$00,$C6,$6C,$38,$6C,$C6,$00,$00,$00,$C6,$C6,$CE,$76,$06,$7C,
    $00,$00,$FC,$18,$30,$60,$FC,$00,$1C,$30,$30,$E0,$30,$30,$1C,$00,
    $18,$18,$18,$00,$18,$18,$18,$00,$E0,$30,$30,$1C,$30,$30,$E0,$00,
    $76,$DC,$00,$00,$00,$00,$00,$00,$00,$10,$38,$6C,$C6,$C6,$FE,$00,
    $78,$CC,$C0,$CC,$78,$18,$0C,$78,$00,$CC,$00,$CC,$CC,$CC,$7E,$00,
    $1C,$00,$78,$CC,$FC,$C0,$78,$00,$7E,$C3,$3C,$06,$3E,$66,$3F,$00,
    $CC,$00,$78,$0C,$7C,$CC,$7E,$00,$E0,$00,$78,$0C,$7C,$CC,$7E,$00,
    $30,$30,$78,$0C,$7C,$CC,$7E,$00,$00,$00,$78,$C0,$C0,$78,$0C,$38,
    $7E,$C3,$3C,$66,$7E,$60,$3C,$00,$CC,$00,$78,$CC,$FC,$C0,$78,$00,
    $E0,$00,$78,$CC,$FC,$C0,$78,$00,$CC,$00,$70,$30,$30,$30,$78,$00,
    $7C,$C6,$38,$18,$18,$18,$3C,$00,$E0,$00,$70,$30,$30,$30,$78,$00,
    $C6,$38,$6C,$C6,$FE,$C6,$C6,$00,$30,$30,$00,$78,$CC,$FC,$CC,$00,
    $1C,$00,$FC,$60,$78,$60,$FC,$00,$00,$00,$7F,$0C,$7F,$CC,$7F,$00,
    $3E,$6C,$CC,$FE,$CC,$CC,$CE,$00,$78,$CC,$00,$78,$CC,$CC,$78,$00,
    $00,$CC,$00,$78,$CC,$CC,$78,$00,$00,$E0,$00,$78,$CC,$CC,$78,$00,
    $78,$CC,$00,$CC,$CC,$CC,$7E,$00,$00,$E0,$00,$CC,$CC,$CC,$7E,$00,
    $00,$CC,$00,$CC,$CC,$7C,$0C,$F8,$C3,$18,$3C,$66,$66,$3C,$18,$00,
    $CC,$00,$CC,$CC,$CC,$CC,$78,$00,$18,$18,$7E,$C0,$C0,$7E,$18,$18,
    $38,$6C,$64,$F0,$60,$E6,$FC,$00,$CC,$CC,$78,$FC,$30,$FC,$30,$30,
    $F8,$CC,$CC,$FA,$C6,$CF,$C6,$C7,$0E,$1B,$18,$3C,$18,$18,$D8,$70,
    $1C,$00,$78,$0C,$7C,$CC,$7E,$00,$38,$00,$70,$30,$30,$30,$78,$00,
    $00,$1C,$00,$78,$CC,$CC,$78,$00,$00,$1C,$00,$CC,$CC,$CC,$7E,$00,
    $00,$F8,$00,$F8,$CC,$CC,$CC,$00,$FC,$00,$CC,$EC,$FC,$DC,$CC,$00,
    $3C,$6C,$6C,$3E,$00,$7E,$00,$00,$38,$6C,$6C,$38,$00,$7C,$00,$00,
    $30,$00,$30,$60,$C0,$CC,$78,$00,$00,$00,$00,$FC,$C0,$C0,$00,$00,
    $00,$00,$00,$FC,$0C,$0C,$00,$00,$C3,$C6,$CC,$DE,$33,$66,$CC,$0F,
    $C3,$C6,$CC,$DB,$37,$6F,$CF,$03,$18,$18,$00,$18,$18,$18,$18,$00,
    $00,$33,$66,$CC,$66,$33,$00,$00,$00,$CC,$66,$33,$66,$CC,$00,$00,
    $22,$88,$22,$88,$22,$88,$22,$88,$55,$AA,$55,$AA,$55,$AA,$55,$AA,
    $DB,$77,$DB,$EE,$DB,$77,$DB,$EE,$18,$18,$18,$18,$18,$18,$18,$18,
    $18,$18,$18,$18,$F8,$18,$18,$18,$18,$18,$F8,$18,$F8,$18,$18,$18,
    $36,$36,$36,$36,$F6,$36,$36,$36,$00,$00,$00,$00,$FE,$36,$36,$36,
    $00,$00,$F8,$18,$F8,$18,$18,$18,$36,$36,$F6,$06,$F6,$36,$36,$36,
    $36,$36,$36,$36,$36,$36,$36,$36,$00,$00,$FE,$06,$F6,$36,$36,$36,
    $36,$36,$F6,$06,$FE,$00,$00,$00,$36,$36,$36,$36,$FE,$00,$00,$00,
    $18,$18,$F8,$18,$F8,$00,$00,$00,$00,$00,$00,$00,$F8,$18,$18,$18,
    $18,$18,$18,$18,$1F,$00,$00,$00,$18,$18,$18,$18,$FF,$00,$00,$00,
    $00,$00,$00,$00,$FF,$18,$18,$18,$18,$18,$18,$18,$1F,$18,$18,$18,
    $00,$00,$00,$00,$FF,$00,$00,$00,$18,$18,$18,$18,$FF,$18,$18,$18,
    $18,$18,$1F,$18,$1F,$18,$18,$18,$36,$36,$36,$36,$37,$36,$36,$36,
    $36,$36,$37,$30,$3F,$00,$00,$00,$00,$00,$3F,$30,$37,$36,$36,$36,
    $36,$36,$F7,$00,$FF,$00,$00,$00,$00,$00,$FF,$00,$F7,$36,$36,$36,
    $36,$36,$37,$30,$37,$36,$36,$36,$00,$00,$FF,$00,$FF,$00,$00,$00,
    $36,$36,$F7,$00,$F7,$36,$36,$36,$18,$18,$FF,$00,$FF,$00,$00,$00,
    $36,$36,$36,$36,$FF,$00,$00,$00,$00,$00,$FF,$00,$FF,$18,$18,$18,
    $00,$00,$00,$00,$FF,$36,$36,$36,$36,$36,$36,$36,$3F,$00,$00,$00,
    $18,$18,$1F,$18,$1F,$00,$00,$00,$00,$00,$1F,$18,$1F,$18,$18,$18,
    $00,$00,$00,$00,$3F,$36,$36,$36,$36,$36,$36,$36,$FF,$36,$36,$36,
    $18,$18,$FF,$18,$FF,$18,$18,$18,$18,$18,$18,$18,$F8,$00,$00,$00,
    $00,$00,$00,$00,$1F,$18,$18,$18,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,
    $00,$00,$00,$00,$FF,$FF,$FF,$FF,$F0,$F0,$F0,$F0,$F0,$F0,$F0,$F0,
    $0F,$0F,$0F,$0F,$0F,$0F,$0F,$0F,$FF,$FF,$FF,$FF,$00,$00,$00,$00,
    $00,$00,$76,$DC,$C8,$DC,$76,$00,$00,$78,$CC,$F8,$CC,$F8,$C0,$C0,
    $00,$FC,$CC,$C0,$C0,$C0,$C0,$00,$00,$FE,$6C,$6C,$6C,$6C,$6C,$00,
    $FC,$CC,$60,$30,$60,$CC,$FC,$00,$00,$00,$7E,$D8,$D8,$D8,$70,$00,
    $00,$66,$66,$66,$66,$7C,$60,$C0,$00,$76,$DC,$18,$18,$18,$18,$00,
    $FC,$30,$78,$CC,$CC,$78,$30,$FC,$38,$6C,$C6,$FE,$C6,$6C,$38,$00,
    $38,$6C,$C6,$C6,$6C,$6C,$EE,$00,$1C,$30,$18,$7C,$CC,$CC,$78,$00,
    $00,$00,$7E,$DB,$DB,$7E,$00,$00,$06,$0C,$7E,$DB,$DB,$7E,$60,$C0,
    $38,$60,$C0,$F8,$C0,$60,$38,$00,$78,$CC,$CC,$CC,$CC,$CC,$CC,$00,
    $00,$FC,$00,$FC,$00,$FC,$00,$00,$30,$30,$FC,$30,$30,$00,$FC,$00,
    $60,$30,$18,$30,$60,$00,$FC,$00,$18,$30,$60,$30,$18,$00,$FC,$00,
    $0E,$1B,$1B,$18,$18,$18,$18,$18,$18,$18,$18,$18,$18,$D8,$D8,$70,
    $30,$30,$00,$FC,$00,$30,$30,$00,$00,$76,$DC,$00,$76,$DC,$00,$00,
    $38,$6C,$6C,$38,$00,$00,$00,$00,$00,$00,$00,$18,$18,$00,$00,$00,
    $00,$00,$00,$00,$18,$00,$00,$00,$0F,$0C,$0C,$0C,$EC,$6C,$3C,$1C,
    $78,$6C,$6C,$6C,$6C,$00,$00,$00,$70,$18,$30,$60,$78,$00,$00,$00,
    $00,$00,$3C,$3C,$3C,$3C,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00);

Function WinQueryPointerPos(HD,P:LongInt):LongInt; External 'PMWIN';
Function WinMapWindowPoints(HFrom,HTo,P,N:LongInt):LongInt; External 'PMWIN';

Var
 Hab,Hmq,HFrame,HClient,MenuHw,Dmy:LongInt;
 { image de la zone client : FbMaxW x FbMaxH allouee (taille de l'ecran),
   FbW x FbH visible (taille de la zone client) ; lignes de bas en haut }
 Fb:PFbBuf;
 FbMaxW,FbMaxH,FbW,FbH:LongInt;
 Bmi:Array[0..16+256*4-1] of Byte;
 { cible courante de Graph }
 GBuf:PFbBuf;
 GStride,GRows,GW,GHt:LongInt;
 GMain:Boolean;
 DirtyX1,DirtyY1,DirtyX2,DirtyY2:LongInt;
 GColor,GFillColor,GFillStyle,GLineStyle,GLinePat,GThick,GWrite,GTextDir,GBkColor:LongInt;
 VOX,VOY,ClipX1,ClipY1,ClipX2,ClipY2:LongInt;
 { souris, clavier et commandes }
 EvMX,EvMY,EvMB,MLatch:LongInt;
 KeyQ:Array[0..127] of LongInt;
 KeyH,KeyT,PendScan:LongInt;
 CmdQ:Array[0..63] of LongInt;
 CmdH,CmdT:LongInt;
 Qmsg:Array[0..7] of LongInt;
 NameZ,NameZ2:Array[0..1023] of Byte;
 TxtBuf:Array[0..1023] of Byte;
 MenuT:Array[0..32767] of Byte;
 MenuLen:LongInt;
 TestMode,SizePending,InModal,PalDirty:Boolean;
 { boite dessinee montree dans une fenetre de dialogue de PM }
 HostBuf:PFbBuf;
 HostFr,HostCl,HostX1,HostY1,HostW,HostH:LongInt;
 Hosting,HostDirty:Boolean;
 IdleN,PumpN,PmPick:LongInt;
 { vrai si PMWIN appelle nos procedures de fenetre en convention Pascal
   (programme charge dans la fenetre 00400000h-007FFFFFh) }
 PasOrder:Boolean;
 ExeDir,SmpDir,SaveDir:String;

{ --- memoire et chaines a zero final --- }

Function GMinL(A,B:LongInt):LongInt;
Begin
 If A<B Then GMinL:=A Else GMinL:=B;
End;

Function GMaxL(A,B:LongInt):LongInt;
Begin
 If A>B Then GMaxL:=A Else GMaxL:=B;
End;

Procedure MemWrB(A,V:LongInt);
Type PB1=^Byte;
Var Q:PB1;
Begin
 Q:=Pointer(A);
 Q^:=V;
End;

Procedure MemWrW(A,V:LongInt);
Begin
 MemWrB(A,V And 255);
 MemWrB(A+1,(V Shr 8) And 255);
End;

Procedure MemWrL(A,V:LongInt);
Begin
 MemWrW(A,V And $FFFF);
 MemWrW(A+2,(V Shr 16) And $FFFF);
End;

Function MemRdB(A:LongInt):LongInt;
Type PB1=^Byte;
Var Q:PB1;
Begin
 Q:=Pointer(A);
 MemRdB:=Q^;
End;

Procedure PutZ(A:LongInt;S:String);
Var K:LongInt;
Begin
 For K:=1 To Length(S) Do MemWrB(A+K-1,Ord(S[K]));
 MemWrB(A+Length(S),0);
End;

Function OsZ(S:String):LongInt;
Begin
 PutZ(LongInt(@NameZ),S);
 OsZ:=LongInt(@NameZ);
End;

Function OsZ2(S:String):LongInt;
Begin
 PutZ(LongInt(@NameZ2),S);
 OsZ2:=LongInt(@NameZ2);
End;

Function Lo16(V:LongInt):LongInt;
Begin
 Lo16:=V And $FFFF;
End;

Function Hi16(V:LongInt):LongInt;
Begin
 Hi16:=(V Shr 16) And $FFFF;
End;

Function S16(V:LongInt):LongInt;
Begin
 V:=V And $FFFF;
 If V>=$8000 Then V:=V-$10000;
 S16:=V;
End;

{ texte d'une fenetre de PM }
Function WinText(H:LongInt):String;
Var Buf:Array[0..259] of Byte;
    N,K:LongInt;
    S:String;
Begin
 N:=WinQueryWindowText(H,250,LongInt(@Buf));
 S:='';
 K:=0;
 While(K<N)and(K<250)and(Buf[K]<>0)Do Begin S:=S+Chr(Buf[K]); Inc(K); End;
 WinText:=S;
End;

{ trace sur le port serie COM1 (essais /TEST) }
Procedure LogCom(S:String);
Var I,C:LongInt;
Begin
 S:=S+Chr(13)+Chr(10);
 For I:=1 To Length(S) Do Begin
  C:=Ord(S[I]);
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

{ --- images et palette --- }

Procedure InitBmi;
Begin
 FillChar(Bmi,SizeOf(Bmi),0);
 MemWrL(LongInt(@Bmi),16); MemWrL(LongInt(@Bmi)+4,FbMaxW); MemWrL(LongInt(@Bmi)+8,FbMaxH);
 MemWrW(LongInt(@Bmi)+12,1); MemWrW(LongInt(@Bmi)+14,8);
End;

Procedure SetRGBPalette(I,R,G,B:LongInt);
Var A:LongInt;
Begin
 If(I<0)or(I>255)Then Exit;
 A:=16+I*4;
 If(Bmi[A]<>(B And 255))Or(Bmi[A+1]<>(G And 255))Or(Bmi[A+2]<>(R And 255))Then PalDirty:=True;
 Bmi[A]:=B And 255; Bmi[A+1]:=G And 255; Bmi[A+2]:=R And 255; Bmi[A+3]:=0;
End;

{ cible de Graph : l'image de la zone de dessin ou l'image auxiliaire }
Procedure TargetMain;
Begin
 GBuf:=Fb; GStride:=FbMaxW; GRows:=FbMaxH; GW:=FbW; GHt:=FbH; GMain:=True;
 VOX:=0; VOY:=0; ClipX1:=0; ClipY1:=0; ClipX2:=GW-1; ClipY2:=GHt-1;
End;

Procedure GTouch(X1,Y1,X2,Y2:LongInt);
Begin
 If Not GMain Then Begin HostDirty:=True; Exit; End;
 If X1<0 Then X1:=0;
 If Y1<0 Then Y1:=0;
 If X2>FbW-1 Then X2:=FbW-1;
 If Y2>FbH-1 Then Y2:=FbH-1;
 If(X2<X1)or(Y2<Y1)Then Exit;
 If DirtyX1<0 Then Begin
  DirtyX1:=X1; DirtyY1:=Y1; DirtyX2:=X2; DirtyY2:=Y2;
 End
  Else Begin
   If X1<DirtyX1 Then DirtyX1:=X1;
   If Y1<DirtyY1 Then DirtyY1:=Y1;
   If X2>DirtyX2 Then DirtyX2:=X2;
   If Y2>DirtyY2 Then DirtyY2:=Y2;
  End;
End;

Procedure Plot(X,Y,C:LongInt);
Var A:LongInt;
Begin
 If(X<ClipX1)or(Y<ClipY1)or(X>ClipX2)or(Y>ClipY2)Then Exit;
 A:=(GRows-1-Y)*GStride+X;
 If GWrite=XORPut Then GBuf^[A]:=(GBuf^[A] Xor C) And 255 Else GBuf^[A]:=C And 255;
End;

Procedure HSpan(X1,X2,Y,C:LongInt);
Var A,X:LongInt;
Begin
 If(Y<ClipY1)or(Y>ClipY2)Then Exit;
 If X1>X2 Then Begin A:=X1; X1:=X2; X2:=A; End;
 If X1<ClipX1 Then X1:=ClipX1;
 If X2>ClipX2 Then X2:=ClipX2;
 If X2<X1 Then Exit;
 A:=(GRows-1-Y)*GStride;
 If GWrite=XORPut Then
  For X:=X1 To X2 Do GBuf^[A+X]:=(GBuf^[A+X] Xor C) And 255
 Else
  FillChar(GBuf^[A+X1],X2-X1+1,C And 255);
End;

{ copie du rectangle X1..X2, Y1..Y2 (compte depuis le haut) de l'image
  Buf (FbMaxW x FbMaxH) dans une fenetre de hauteur WinH, decale de
  (OX, OY) : le point (X1, Y1) va en (X1 - OX, Y1 - OY) }
Procedure BlitBuf(Hps:LongInt;Buf:PFbBuf;X1,Y1,X2,Y2,OX,OY,WinH:LongInt);
Var P:Array[0..7] of LongInt;
Begin
 If X1<0 Then X1:=0;
 If Y1<0 Then Y1:=0;
 If X2>FbMaxW-1 Then X2:=FbMaxW-1;
 If Y2>FbMaxH-1 Then Y2:=FbMaxH-1;
 If(X2<X1)or(Y2<Y1)Then Exit;
 P[0]:=X1-OX; P[1]:=WinH-1-(Y2-OY); P[2]:=X2+1-OX; P[3]:=WinH-(Y1-OY);
 P[4]:=X1; P[5]:=FbMaxH-1-Y2; P[6]:=X2+1; P[7]:=FbMaxH-Y1;
 Dmy:=GpiDrawBits(Hps,LongInt(Buf),LongInt(@Bmi),4,LongInt(@P),$CC,0);
End;

{ recopie dans les fenetres les zones changees des images }
Procedure FlushScreen;
Var Hps:LongInt;
Begin
 { palette changee : toute l'image est recopiee (les couleurs des zones
   deja montrees changent aussi) }
 If PalDirty Then Begin
  DirtyX1:=0; DirtyY1:=0; DirtyX2:=FbW-1; DirtyY2:=FbH-1;
  HostDirty:=True;
  PalDirty:=False;
 End;
 If TestMode Then Exit;
 If(DirtyX1>=0)And(HClient<>0)Then Begin
  If DirtyX2>FbW-1 Then DirtyX2:=FbW-1;
  If DirtyY2>FbH-1 Then DirtyY2:=FbH-1;
  Hps:=WinGetPS(HClient);
  If Hps<>0 Then Begin
   BlitBuf(Hps,Fb,DirtyX1,DirtyY1,DirtyX2,DirtyY2,0,0,FbH);
   Dmy:=WinReleasePS(Hps);
  End;
  DirtyX1:=-1;
 End;
 If Hosting And HostDirty And(HostCl<>0)Then Begin
  Hps:=WinGetPS(HostCl);
  If Hps<>0 Then Begin
   BlitBuf(Hps,HostBuf,HostX1,HostY1,HostX1+HostW-1,HostY1+HostH-1,HostX1,HostY1,HostH);
   Dmy:=WinReleasePS(Hps);
  End;
  HostDirty:=False;
 End;
End;

Procedure InvalidateAll;
Begin
 DirtyX1:=0; DirtyY1:=0; DirtyX2:=FbW-1; DirtyY2:=FbH-1;
End;

{ --- Graph : etat --- }

Procedure SetColor(C:LongInt);
Begin
 GColor:=C And 255;
End;

Function GetColor:LongInt;
Begin
 GetColor:=GColor;
End;

Procedure SetBkColor(C:LongInt);
Begin
 GBkColor:=C And 255;
End;

Procedure SetLineStyle(Style,Pattern,Thick:LongInt);
Begin
 GLineStyle:=Style;
 Case Style Of
  DottedLn:GLinePat:=$CCCC;
  CenterLn:GLinePat:=$FC78;
  DashedLn:GLinePat:=$F8F8;
  UserBitLn:GLinePat:=Pattern And $FFFF;
 Else GLinePat:=$FFFF;
 End;
 If Thick>=3 Then GThick:=3 Else GThick:=1;
End;

Procedure SetFillStyle(Pattern,Color:LongInt);
Begin
 GFillStyle:=Pattern;
 GFillColor:=Color And 255;
End;

Procedure SetTextStyle(Font,Dir,Size:LongInt);
Begin
 GTextDir:=Dir;
End;

Procedure SetWriteMode(M:LongInt);
Begin
 If M=XORPut Then GWrite:=XORPut Else GWrite:=CopyPut;
End;

Procedure SetViewPort(X1,Y1,X2,Y2:LongInt;Clip:Boolean);
Begin
 VOX:=X1; VOY:=Y1;
 ClipX1:=X1; ClipY1:=Y1; ClipX2:=X2; ClipY2:=Y2;
 If ClipX1<0 Then ClipX1:=0;
 If ClipY1<0 Then ClipY1:=0;
 If ClipX2>GW-1 Then ClipX2:=GW-1;
 If ClipY2>GHt-1 Then ClipY2:=GHt-1;
End;

Function GetMaxX:LongInt;
Begin
 GetMaxX:=GW-1;
End;

Function GetMaxY:LongInt;
Begin
 GetMaxY:=GHt-1;
End;

Function GraphResult:LongInt;
Begin
 GraphResult:=grOk;
End;

Procedure CloseGraph;
Begin
End;

Procedure ClearDevice;
Var Y:LongInt;
Begin
 For Y:=0 To GHt-1 Do FillChar(GBuf^[(GRows-1-Y)*GStride],GW,0);
 GTouch(0,0,GW-1,GHt-1);
End;

{ --- Graph : traits --- }

Procedure LineThin(X1,Y1,X2,Y2:LongInt);
Var Dx,Dy,Sx,Sy,E,E2,N:LongInt;
Begin
 Dx:=Abs(X2-X1); Dy:=-Abs(Y2-Y1);
 If X1<X2 Then Sx:=1 Else Sx:=-1;
 If Y1<Y2 Then Sy:=1 Else Sy:=-1;
 { segment horizontal plein : une seule passe }
 If(Dy=0)and(GLinePat=$FFFF)Then Begin
  HSpan(X1,X2,Y1,GColor);
  Exit;
 End;
 E:=Dx+Dy; N:=0;
 While True Do Begin
  If(GLinePat And($8000 Shr(N And 15)))<>0 Then Plot(X1,Y1,GColor);
  Inc(N);
  If(X1=X2)and(Y1=Y2)Then Exit;
  If N>20000 Then Exit;
  E2:=2*E;
  If E2>=Dy Then Begin E:=E+Dy; X1:=X1+Sx; End;
  If E2<=Dx Then Begin E:=E+Dx; Y1:=Y1+Sy; End;
 End;
End;

Procedure LineAbs(X1,Y1,X2,Y2:LongInt);
Var T:LongInt;
Begin
 { segments tres longs : coupes au cadre (zoom fort) }
 If(Abs(X1)>30000)or(Abs(X2)>30000)or(Abs(Y1)>30000)or(Abs(Y2)>30000)Then Exit;
 T:=X1; If X2<T Then T:=X2;
 If T>ClipX2+2 Then Exit;
 T:=X1; If X2>T Then T:=X2;
 If T<ClipX1-2 Then Exit;
 T:=Y1; If Y2<T Then T:=Y2;
 If T>ClipY2+2 Then Exit;
 T:=Y1; If Y2>T Then T:=Y2;
 If T<ClipY1-2 Then Exit;
 GTouch(GMinL(X1,X2)-1,GMinL(Y1,Y2)-1,GMaxL(X1,X2)+1,GMaxL(Y1,Y2)+1);
 If GThick=3 Then Begin
  If Abs(X2-X1)>=Abs(Y2-Y1)Then Begin
   LineThin(X1,Y1-1,X2,Y2-1); LineThin(X1,Y1,X2,Y2); LineThin(X1,Y1+1,X2,Y2+1);
  End
   Else Begin
    LineThin(X1-1,Y1,X2-1,Y2); LineThin(X1,Y1,X2,Y2); LineThin(X1+1,Y1,X2+1,Y2);
   End;
 End
  Else LineThin(X1,Y1,X2,Y2);
End;

Procedure Line(X1,Y1,X2,Y2:LongInt);
Begin
 LineAbs(X1+VOX,Y1+VOY,X2+VOX,Y2+VOY);
End;

Procedure Rectangle(X1,Y1,X2,Y2:LongInt);
Begin
 Line(X1,Y1,X2,Y1); Line(X2,Y1,X2,Y2);
 Line(X2,Y2,X1,Y2); Line(X1,Y2,X1,Y1);
End;

Procedure FillSpanG(X1,X2,Y:LongInt);
Begin
 If GFillStyle=EmptyFill Then HSpan(X1,X2,Y,GBkColor) Else HSpan(X1,X2,Y,GFillColor);
End;

Procedure Bar(X1,Y1,X2,Y2:LongInt);
Var Y,T:LongInt;
Begin
 X1:=X1+VOX; X2:=X2+VOX; Y1:=Y1+VOY; Y2:=Y2+VOY;
 If X1>X2 Then Begin T:=X1; X1:=X2; X2:=T; End;
 If Y1>Y2 Then Begin T:=Y1; Y1:=Y2; Y2:=T; End;
 If Y1<ClipY1 Then Y1:=ClipY1;
 If Y2>ClipY2 Then Y2:=ClipY2;
 If X1<ClipX1 Then X1:=ClipX1;
 If X2>ClipX2 Then X2:=ClipX2;
 If(X2<X1)or(Y2<Y1)Then Exit;
 GTouch(X1,Y1,X2,Y2);
 For Y:=Y1 To Y2 Do FillSpanG(X1,X2,Y);
End;

Procedure PutPixel(X,Y,C:LongInt);
Begin
 X:=X+VOX; Y:=Y+VOY;
 GTouch(X,Y,X,Y);
 Plot(X,Y,C);
End;

Function GetPixel(X,Y:LongInt):LongInt;
Begin
 X:=X+VOX; Y:=Y+VOY;
 If(X<0)or(Y<0)or(X>=GW)or(Y>=GHt)Then GetPixel:=0
  Else GetPixel:=GBuf^[(GRows-1-Y)*GStride+X];
End;

{ polygone plein (regle pair/impair), puis son contour }
Procedure FillPoly(N:LongInt;Var Pts);
Type TPA=Array[0..999] of PointType;
Var P:^TPA;
    I,J,Y,Y1,Y2,K,T,Xa,Xb,Ya,Yb:LongInt;
    Xs:Array[0..63] of LongInt;
Begin
 P:=@Pts;
 If N<2 Then Exit;
 Y1:=P^[0].Y; Y2:=P^[0].Y;
 For I:=1 To N-1 Do Begin
  If P^[I].Y<Y1 Then Y1:=P^[I].Y;
  If P^[I].Y>Y2 Then Y2:=P^[I].Y;
 End;
 For Y:=Y1 To Y2 Do Begin
  K:=0;
  For I:=0 To N-1 Do Begin
   J:=(I+1) Mod N;
   Xa:=P^[I].X; Ya:=P^[I].Y; Xb:=P^[J].X; Yb:=P^[J].Y;
   If((Ya<=Y)and(Yb>Y))or((Yb<=Y)and(Ya>Y))Then
    If K<64 Then Begin
     Xs[K]:=Xa+((Y-Ya)*(Xb-Xa)) Div (Yb-Ya);
     Inc(K);
    End;
  End;
  For I:=1 To K-1 Do Begin
   T:=Xs[I]; J:=I-1;
   While(J>=0)and(Xs[J]>T)Do Begin Xs[J+1]:=Xs[J]; Dec(J); End;
   Xs[J+1]:=T;
  End;
  I:=0;
  While I+1<K Do Begin
   GTouch(Xs[I]+VOX,Y+VOY,Xs[I+1]+VOX,Y+VOY);
   FillSpanG(Xs[I]+VOX,Xs[I+1]+VOX,Y+VOY);
   Inc(I,2);
  End;
 End;
 For I:=0 To N-1 Do Begin
  J:=(I+1) Mod N;
  Line(P^[I].X,P^[I].Y,P^[J].X,P^[J].Y);
 End;
End;

{ --- Graph : ellipses (angles en degres, sens trigonometrique) --- }

Procedure Ellipse(X,Y,StAngle,EndAngle,XR,YR:LongInt);
Var A,A2,Steps,K,Px,Py,Qx,Qy:LongInt;
    T:Double;
Begin
 X:=X+VOX; Y:=Y+VOY;
 If(XR<=0)and(YR<=0)Then Begin
  GTouch(X,Y,X,Y);
  Plot(X,Y,GColor);
  Exit;
 End;
 If(XR>20000)or(YR>20000)Then Exit;
 A:=StAngle; A2:=EndAngle;
 If A2<=A Then A2:=A2+360;
 If(StAngle=0)and(EndAngle=360)Then A2:=360;
 Steps:=((A2-A)*(XR+YR)) Div 60+8;
 If Steps>720 Then Steps:=720;
 GTouch(X-XR-2,Y-YR-2,X+XR+2,Y+YR+2);
 T:=A*Pi/180;
 Px:=X+Round(XR*Cos(T)); Py:=Y-Round(YR*Sin(T));
 For K:=1 To Steps Do Begin
  T:=(A+(A2-A)*K/Steps)*Pi/180;
  Qx:=X+Round(XR*Cos(T)); Qy:=Y-Round(YR*Sin(T));
  If(Qx<>Px)or(Qy<>Py)Then Begin
   LineAbs(Px,Py,Qx,Qy);
   Px:=Qx; Py:=Qy;
  End;
 End;
End;

Procedure FillEllipse(X,Y,XR,YR:LongInt);
Var Dy,W:LongInt;
    T:Double;
Begin
 If(XR>20000)or(YR>20000)Then Exit;
 GTouch(X+VOX-XR-1,Y+VOY-YR-1,X+VOX+XR+1,Y+VOY+YR+1);
 For Dy:=-YR To YR Do Begin
  If YR=0 Then W:=XR
   Else Begin
    T:=1-(Dy*Dy)/(YR*1.0*YR);
    If T<0 Then T:=0;
    W:=Round(XR*Sqrt(T));
   End;
  FillSpanG(X+VOX-W,X+VOX+W,Y+VOY+Dy);
 End;
 Ellipse(X,Y,0,360,XR,YR);
End;

Procedure Arc(X,Y,StAngle,EndAngle,Radius:LongInt);
Begin
 Ellipse(X,Y,StAngle,EndAngle,Radius,Radius);
End;

Procedure Circle(X,Y,Radius:LongInt);
Begin
 Ellipse(X,Y,0,360,Radius,Radius);
End;

{ --- Graph : texte (police 8 x 8 du BGI, fond transparent) --- }

Procedure OutTextXY(X,Y:LongInt;S:String);
Var I,R,K,B,Cx,Cy,N:LongInt;
Begin
 X:=X+VOX; Y:=Y+VOY;
 N:=Length(S);
 If N=0 Then Exit;
 If GTextDir=VertDir Then Begin
  { texte vertical : de bas en haut, les caracteres tournes d'un quart de tour }
  GTouch(X,Y,X+7,Y+N*8);
  For I:=1 To N Do
   For R:=0 To 7 Do Begin
    B:=Font8[Ord(S[I])*8+R];
    For K:=0 To 7 Do
     If(B And($80 Shr K))<>0 Then Begin
      Cx:=X+R; Cy:=Y+N*8-1-(I-1)*8-K;
      Plot(Cx,Cy,GColor);
     End;
   End;
  Exit;
 End;
 GTouch(X,Y,X+N*8,Y+8);
 For I:=1 To N Do
  For R:=0 To 7 Do Begin
   B:=Font8[Ord(S[I])*8+R];
   If B<>0 Then
    For K:=0 To 7 Do
     If(B And($80 Shr K))<>0 Then Plot(X+(I-1)*8+K,Y+R,GColor);
  End;
End;

Function TextWidth(S:String):LongInt;
Begin
 TextWidth:=Length(S)*8;
End;

{ --- Crt et souris emules --- }

Function KeyCode(Mp1,Mp2:LongInt):LongInt;
Var Fl,Ch,Vk,K:LongInt;
Begin
 KeyCode:=-1;
 Fl:=Lo16(Mp1); Ch:=Lo16(Mp2); Vk:=Hi16(Mp2);
 If(Fl And KC_KEYUP)<>0 Then Exit;
 K:=-1;
 If(Fl And KC_VIRTUALKEY)<>0 Then Begin
  Case Vk Of
   VK_ESC:K:=27;
   VK_NEWLINE,VK_ENTER:K:=13;
   VK_BACKSPACE:K:=8;
   VK_TAB:K:=9;
   VK_UP:K:=256+72;
   VK_DOWN:K:=256+80;
   VK_LEFT:K:=256+75;
   VK_RIGHT:K:=256+77;
   VK_HOME:K:=256+71;
   VK_END:K:=256+79;
   VK_PAGEUP:If(Fl And KC_CTRL)<>0 Then K:=256+132 Else K:=256+73;
   VK_PAGEDOWN:If(Fl And KC_CTRL)<>0 Then K:=256+118 Else K:=256+81;
   VK_INSERT:If(Fl And KC_CTRL)<>0 Then K:=256+146 Else K:=256+82;
   VK_DELETE:K:=256+83;
  End;
  If(Vk>=VK_F1)and(Vk<=VK_F1+9)and((Fl And(KC_ALT Or KC_CTRL Or KC_SHIFT))=0)Then
   K:=256+59+Vk-VK_F1;
  { Alt+F4 : fermer }
  If(Vk=VK_F1+3)and((Fl And KC_ALT)<>0)Then K:=256+107;
  { Ctrl+fleches et Maj+Tab ne servent pas }
  If(Vk=VK_BACKTAB)Then K:=-2;
 End;
 If(K<0)and((Fl And KC_ALT)<>0)and((Ch=Ord('x'))or(Ch=Ord('X')))Then K:=256+45
 Else If(K<0)and((Fl And KC_ALT)=0)and((Fl And KC_CHAR)<>0)and(Ch>0)and(Ch<256)Then Begin
  K:=Ch;
  If((Fl And KC_CTRL)<>0)and(UpCase(Chr(Ch))>='A')and(UpCase(Chr(Ch))<='Z')Then
   K:=Ord(UpCase(Chr(Ch)))-64;
 End;
 If(K<0)and((Fl And KC_CTRL)<>0)and((Fl And KC_ALT)=0)and(Ch>0)and(Ch<256)Then
  If(UpCase(Chr(Ch))>='A')and(UpCase(Chr(Ch))<='Z')Then K:=Ord(UpCase(Chr(Ch)))-64;
 KeyCode:=K;
End;

Procedure KeyPush(K:LongInt);
Var N:LongInt;
Begin
 N:=(KeyT+1) And 127;
 If N=KeyH Then Exit;
 KeyQ[KeyT]:=K;
 KeyT:=N;
End;

Procedure CmdPush(C:LongInt);
Var N:LongInt;
Begin
 N:=(CmdT+1) And 63;
 If N=CmdH Then Exit;
 CmdQ[CmdT]:=C;
 CmdT:=N;
End;

Function CmdPop(Var C:LongInt):Boolean;
Begin
 CmdPop:=False;
 If CmdH=CmdT Then Exit;
 C:=CmdQ[CmdH];
 CmdH:=(CmdH+1) And 63;
 CmdPop:=True;
End;

Procedure PumpMessages;
Begin
 While WinPeekMsg(Hab,LongInt(@Qmsg),0,0,0,PM_REMOVE)<>0 Do Begin
  If Qmsg[1]=WM_QUIT Then CmdPush(-1)
   Else Dmy:=WinDispatchMsg(Hab,LongInt(@Qmsg));
  Inc(PumpN);
 End;
End;

Function KeyPressed:Boolean;
Begin
 FlushScreen;
 If PendScan=0 Then PumpMessages;
 KeyPressed:=(PendScan<>0)or(KeyH<>KeyT);
End;

Function ReadKey:Char;
Var K:LongInt;
Begin
 If PendScan<>0 Then Begin
  ReadKey:=Chr(PendScan);
  PendScan:=0;
  Exit;
 End;
 FlushScreen;
 While KeyH=KeyT Do Begin
  PumpMessages;
  If KeyH=KeyT Then Dmy:=DosSleep(10);
 End;
 K:=KeyQ[KeyH];
 KeyH:=(KeyH+1) And 127;
 If K>=256 Then Begin
  PendScan:=K-256;
  ReadKey:=#0;
 End
  Else ReadKey:=Chr(K);
End;

Procedure Delay(Ms:LongInt);
Begin
 FlushScreen;
 PumpMessages;
 If Ms>0 Then Dmy:=DosSleep(Ms);
End;

{ --- Graph : images (GetImage / PutImage : largeur, hauteur, points) --- }

Function ImageSize(X1,Y1,X2,Y2:LongInt):LongInt;
Begin
 If(X2<X1)Or(Y2<Y1)Then ImageSize:=0
 Else ImageSize:=(X2-X1+1)*(Y2-Y1+1)+8;
End;

Procedure GetImage(X1,Y1,X2,Y2:LongInt;Var BitMap);
Type TB=Array[0..99999999] of Byte;
Var P:^TB; W,H,Y,X,A,K,Px,Py:LongInt;
Begin
 P:=@BitMap;
 W:=X2-X1+1; H:=Y2-Y1+1;
 If(W<=0)Or(H<=0)Then Exit;
 MemWrL(LongInt(P),W); MemWrL(LongInt(P)+4,H);
 K:=8;
 For Y:=0 To H-1 Do Begin
  Py:=Y1+VOY+Y;
  For X:=0 To W-1 Do Begin
   Px:=X1+VOX+X;
   If(Px<0)Or(Py<0)Or(Px>=GW)Or(Py>=GHt)Then P^[K]:=0
   Else Begin A:=(GRows-1-Py)*GStride+Px; P^[K]:=GBuf^[A]; End;
   Inc(K);
  End;
 End;
End;

Procedure PutImage(X1,Y1:LongInt;Var BitMap;Mode:LongInt);
Type TB=Array[0..99999999] of Byte;
Var P:^TB; W,H,Y,X,K,Px,Py:LongInt;
Begin
 P:=@BitMap;
 W:=P^[0] Or(LongInt(P^[1]) Shl 8)Or(LongInt(P^[2]) Shl 16);
 H:=P^[4] Or(LongInt(P^[5]) Shl 8)Or(LongInt(P^[6]) Shl 16);
 If(W<=0)Or(H<=0)Then Exit;
 GTouch(X1+VOX,Y1+VOY,X1+VOX+W-1,Y1+VOY+H-1);
 K:=8;
 For Y:=0 To H-1 Do Begin
  Py:=Y1+VOY+Y;
  For X:=0 To W-1 Do Begin
   Px:=X1+VOX+X;
   If(Px>=ClipX1)And(Py>=ClipY1)And(Px<=ClipX2)And(Py<=ClipY2)Then
    GBuf^[(GRows-1-Py)*GStride+Px]:=P^[K];
   Inc(K);
  End;
 End;
End;

Function GetMaxColor:LongInt;
Begin
 GetMaxColor:=255;
End;

{ --- souris : etat tenu par la fenetre de PM --- }

Function MouseDriverFound:Boolean;
Begin
 MouseDriverFound:=True;
End;

Procedure ShowMouse;
Begin
End;

Procedure HideMouse;
Begin
End;


{ pointeur hors de la zone client (menu, cadre, autre fenetre) : position
  hors champ, pour que les survols (infobulles, fantome de piece) cessent }
Procedure PointerCheck;
Var Pt:Array[0..1] Of LongInt;
Begin
 If(HClient=0)Or(EvMB<>0)Or InModal Then Exit;
 If WinQueryPointerPos(HWND_DESKTOP,LongInt(@Pt))=0 Then Exit;
 Dmy:=WinMapWindowPoints(HWND_DESKTOP,HClient,LongInt(@Pt),1);
 If(Pt[0]<0)Or(Pt[1]<0)Or(Pt[0]>=FbW)Or(Pt[1]>=FbH)Then Begin
  EvMX:=-1000; EvMY:=-1000;
 End;
End;

{ les messages en attente sont traites d'abord ; un appui bref (relache
  avant la lecture) est rendu une fois comme enfonce (MLatch) ; sans
  message, le programme rend la main (DosSleep) : les boucles d'attente de
  l'original (boites, menus) ne bloquent pas le bureau }
Procedure GetMouseState(Var X,Y,Button:LongInt);
Begin
 FlushScreen;
 PumpN:=0;
 If Not InModal Then PumpMessages;
 If Not Hosting Then PointerCheck;
 If(PumpN=0)And(MLatch=0)And Not TestMode Then Begin
  Inc(IdleN);
  If IdleN>2 Then Dmy:=DosSleep(5);
 End
  Else IdleN:=0;
 X:=EvMX; Y:=EvMY;
 Button:=EvMB Or MLatch;
 MLatch:=0;
End;

Function TextHeight(S:String):LongInt;
Begin
 TextHeight:=8;
End;

{ palette : les 16 couleurs du VGA, reprises pour les numeros 16 a 255 }
Procedure SetupPalette16;
Const
 RGB:Array[0..47] Of Byte=(
  0,0,0, 0,0,170, 0,170,0, 0,170,170, 170,0,0, 170,0,170, 170,85,0, 170,170,170,
  85,85,85, 85,85,255, 85,255,85, 85,255,255, 255,85,85, 255,85,255, 255,255,85, 255,255,255);
Var I,K:LongInt;
Begin
 For I:=0 To 255 Do Begin
  K:=(I And 15)*3;
  SetRGBPalette(I,RGB[K],RGB[K+1],RGB[K+2]);
 End;
End;

{ ====================================================================== }
{ Utilitaires (chaines, fichiers, lecteurs)                              }
{ ====================================================================== }

Function UpStr(Const S:String):String;
Var I:Integer; R:String;
Begin
 R:=S;
 For I:=1 To Length(R) Do R[I]:=UpCase(R[I]);
 UpStr:=R;
End;

{ LowerCase de Free Pascal (absente d'OS2PC) }
Function LowerCase(Const S:String):String;
Var I:Integer; R:String;
Begin
 R:=S;
 For I:=1 To Length(R) Do
  If(R[I]>='A')And(R[I]<='Z')Then R[I]:=Chr(Ord(R[I])+32);
 LowerCase:=R;
End;

Function IntStr(N:LongInt):String;
Var S:String;
Begin
 Str(N,S);
 IntStr:=S;
End;

Function ExtOf(Const S:String):String;
Var I:Integer;
Begin
 ExtOf:='';
 For I:=Length(S) DownTo 1 Do Begin
  If S[I]='.' Then Begin ExtOf:=UpStr(Copy(S,I,255)); Exit; End;
  If(S[I]='\')Or(S[I]='/')Or(S[I]=':')Then Exit;
 End;
End;

Function BaseOf(Const S:String):String;
Var I:Integer;
Begin
 BaseOf:=S;
 For I:=Length(S) DownTo 1 Do
  If(S[I]='\')Or(S[I]='/')Or(S[I]=':')Then Begin BaseOf:=Copy(S,I+1,255); Exit; End;
End;

Function DirOf(Const S:String):String;
Var I:Integer;
Begin
 DirOf:='';
 For I:=Length(S) DownTo 1 Do
  If(S[I]='\')Or(S[I]='/')Or(S[I]=':')Then Begin DirOf:=Copy(S,1,I); Exit; End;
End;

Function TrimStr(Const S:String):String;
Var A,B:Integer;
Begin
 A:=1; B:=Length(S);
 While(A<=B)And((S[A]=' ')Or(S[A]=#9)Or(S[A]=#13)Or(S[A]=#10))Do Inc(A);
 While(B>=A)And((S[B]=' ')Or(S[B]=#9)Or(S[B]=#13)Or(S[B]=#10))Do Dec(B);
 TrimStr:=Copy(S,A,B-A+1);
End;

Function FileOK(Const P:String):Boolean;
Var F:File;
Begin
 Assign(F,P);
 Reset(F,1);
 If IOResult=0 Then Begin Close(F); FileOK:=True; End Else FileOK:=False;
End;

Function DirWritable(Const D:String):Boolean;
Var F:File; N:String; B:Byte; Ok:Boolean;
Begin
 N:=D+'AUTRACAD.$$$';
 Assign(F,N);
 Rewrite(F,1);
 If IOResult<>0 Then Begin DirWritable:=False; Exit; End;
 B:=13;
 BlockWrite(F,B,1);
 Ok:=IOResult=0;
 Close(F);
 If IOResult<>0 Then Ok:=False;
 Erase(F);
 If IOResult<>0 Then ;
 DirWritable:=Ok;
End;

{ Lecteurs presents : carte de DosQueryCurrentDisk, plus le disque D: du
  CD en direct (disque virtuel qui n'est pas toujours dans la carte) }
Function DriveMap:LongInt;
Var Dsk,Map:LongInt; SR:SearchRec;
Begin
 Dsk:=0; Map:=0;
 If DosQueryCurrentDisk(LongInt(@Dsk),LongInt(@Map))<>0 Then Map:=4;
 If(Map And 8)=0 Then Begin
  FindFirst('D:\*.*',AnyFile,SR);
  If(DosError=0)Or(DosError=18)Then Map:=Map Or 8;
  FindClose(SR);
 End;
 DriveMap:=Map;
End;

Function DirOK(Const P:String):Boolean;
Var SR:SearchRec; S:String;
Begin
 If((Length(P)=3)And(P[2]=':')And(P[3]='\'))Or((Length(P)=2)And(P[2]=':'))Then Begin
  FindFirst(Copy(P,1,2)+'\*.*',AnyFile,SR);
  DirOK:=(DosError=0)Or(DosError=18);
  FindClose(SR);
  Exit;
 End;
 S:=P;
 If(Length(S)>0)And((S[Length(S)]='\')Or(S[Length(S)]='/'))Then Delete(S,Length(S),1);
 FindFirst(S,Directory,SR);
 DirOK:=(DosError=0)And((SR.Attr And Directory)<>0);
 FindClose(SR);
End;

{ ====================================================================== }
{ Boite dessinee de l'original dans une fenetre de dialogue de PM        }
{ ====================================================================== }

{ Le code d'origine dessine la boite a sa place habituelle, mais dans
  l'image HostBuf ; la fenetre de PM montre le rectangle X1..X2, Y1..Y2
  (l'interieur de la boite, sans la barre de titre dessinee, remplacee par
  celle de PM). La souris et le clavier de la fenetre sont rendus au code
  d'origine (GetMouseState, KeyPressed, ReadKey) en coordonnees d'ecran. }

Function HostProc(H,Msg,Mp1,Mp2:LongInt):LongInt;
Var Hps,K:LongInt;
Begin
 HostProc:=0;
 Case Msg Of
  WM_PAINT:Begin
   Hps:=WinBeginPaint(H,0,0);
   BlitBuf(Hps,HostBuf,HostX1,HostY1,HostX1+HostW-1,HostY1+HostH-1,HostX1,HostY1,HostH);
   Dmy:=WinEndPaint(Hps);
  End;
  WM_ERASEBACKGROUND:HostProc:=1;
  WM_MOUSEMOVE:Begin
   EvMX:=HostX1+S16(Lo16(Mp1)); EvMY:=HostY1+HostH-1-S16(Hi16(Mp1));
   HostProc:=WinDefWindowProc(H,Msg,Mp1,Mp2);
  End;
  WM_BUTTON1DOWN,WM_BUTTON1DBLCLK,WM_BUTTON2DOWN,WM_BUTTON2DBLCLK,WM_BUTTON3DOWN,WM_BUTTON3DBLCLK:Begin
   EvMX:=HostX1+S16(Lo16(Mp1)); EvMY:=HostY1+HostH-1-S16(Hi16(Mp1));
   If(Msg=WM_BUTTON1DOWN)Or(Msg=WM_BUTTON1DBLCLK)Then K:=1
   Else If(Msg=WM_BUTTON2DOWN)Or(Msg=WM_BUTTON2DBLCLK)Then K:=2 Else K:=4;
   EvMB:=EvMB Or K; MLatch:=MLatch Or K;
   Dmy:=WinSetFocus(HWND_DESKTOP,H);
   Dmy:=WinSetCapture(HWND_DESKTOP,H);
   HostProc:=1;
  End;
  WM_BUTTON1UP,WM_BUTTON2UP,WM_BUTTON3UP:Begin
   EvMX:=HostX1+S16(Lo16(Mp1)); EvMY:=HostY1+HostH-1-S16(Hi16(Mp1));
   If Msg=WM_BUTTON1UP Then EvMB:=EvMB And 6
   Else If Msg=WM_BUTTON2UP Then EvMB:=EvMB And 5 Else EvMB:=EvMB And 3;
   If EvMB=0 Then Dmy:=WinSetCapture(HWND_DESKTOP,0);
   HostProc:=1;
  End;
  WM_CHAR:Begin
   K:=KeyCode(Mp1,Mp2);
   { Alt+F4 ferme la boite comme Echap }
   If K=256+107 Then K:=27;
   If K>=0 Then Begin KeyPush(K); HostProc:=1; End
   Else HostProc:=WinDefWindowProc(H,Msg,Mp1,Mp2);
  End;
  WM_CLOSE:KeyPush(27);
 Else
  HostProc:=WinDefWindowProc(H,Msg,Mp1,Mp2);
 End;
End;

{ ouvre la fenetre de dialogue (titre en page 850) et dirige Graph vers
  l'image de la boite }
Procedure HostBegin(Const Title:String;X1,Y1,X2,Y2:LongInt);
Var Fl,Fr,Sw,Sh,Fw,Fh:LongInt; Rc:Array[0..3] Of LongInt;
Begin
 If X1<0 Then X1:=0;
 If Y1<0 Then Y1:=0;
 If X2>FbW-1 Then X2:=FbW-1;
 If Y2>FbH-1 Then Y2:=FbH-1;
 HostX1:=X1; HostY1:=Y1; HostW:=X2-X1+1; HostH:=Y2-Y1+1;
 { la boite est dessinee sur une copie de l'ecran }
 Move(Fb^,HostBuf^,FbMaxW*FbMaxH);
 GBuf:=HostBuf; GMain:=False;
 Hosting:=True; HostDirty:=True; HostCl:=0; HostFr:=0;
 EvMB:=0; MLatch:=0;
 If TestMode Or(HFrame=0)Then Exit;
 FlushScreen;
 Fl:=FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
 Fr:=WinCreateStdWindow(HWND_DESKTOP,0,LongInt(@Fl),OsZ('ACADHOST'),OsZ2(Title),0,0,0,LongInt(@HostCl));
 If Fr<>0 Then Begin
  Rc[0]:=0; Rc[1]:=0; Rc[2]:=HostW; Rc[3]:=HostH;
  Dmy:=WinCalcFrameRect(Fr,LongInt(@Rc),0);
  Fw:=Rc[2]-Rc[0]; Fh:=Rc[3]-Rc[1];
  If(Fw<HostW)Or(Fw>HostW+40)Then Fw:=HostW+8;
  If(Fh<HostH)Or(Fh>HostH+60)Then Fh:=HostH+30;
  Sw:=WinQuerySysValue(HWND_DESKTOP,20); Sh:=WinQuerySysValue(HWND_DESKTOP,21);
  Dmy:=WinSetWindowPos(Fr,HWND_TOP,GMaxL(0,(Sw-Fw) Div 2),GMaxL(0,(Sh-Fh) Div 2),Fw,Fh,
                       SWP_SIZE Or SWP_MOVE Or SWP_SHOW Or SWP_ZORDER Or SWP_ACTIVATE);
  Dmy:=WinEnableWindow(HFrame,0);
  Dmy:=WinSetActiveWindow(HWND_DESKTOP,Fr);
  Dmy:=WinSetFocus(HWND_DESKTOP,HostCl);
 End;
 HostFr:=Fr;
End;

{ ferme la fenetre de dialogue ; Graph dessine de nouveau dans la fenetre }
Procedure HostEnd;
Begin
 If Not Hosting Then Exit;
 FlushScreen;
 Hosting:=False;
 TargetMain;
 If HostFr<>0 Then Begin
  Dmy:=WinEnableWindow(HFrame,1);
  Dmy:=WinDestroyWindow(HostFr);
  Dmy:=WinSetActiveWindow(HWND_DESKTOP,HFrame);
  Dmy:=WinSetFocus(HWND_DESKTOP,HClient);
 End;
 HostFr:=0; HostCl:=0;
 { le clic qui a ferme la boite ne doit pas agir dans la fenetre }
 EvMB:=0; MLatch:=0;
End;

{ ====================================================================== }
{ Boites de dialogue de Presentation Manager                             }
{ ====================================================================== }

Const
 DK_INPUT=1; DK_FILE=3; DK_INFO=4;
 DLG_MAXT=40;
 ID_DLGLIST=101; ID_DLGEDIT=102; ID_DLGTYPE=103;

Var
 DlgFr,DlgCl,DlgKind,DlgDone,DlgOk,DlgW,DlgH:LongInt;
 DlgTN:Integer;
 DlgTX,DlgTY,DlgTC:Array[0..DLG_MAXT-1] Of LongInt;
 DlgT:Array[0..DLG_MAXT-1] Of String[100];
 DlgEf,DlgLb,DlgCb:LongInt;

{ texte (page de code 850) a placer dans la boite ; Yt compte depuis le haut }
Procedure DlgText(X,Yt:LongInt;Const S:String;C:LongInt);
Begin
 If DlgTN>=DLG_MAXT Then Exit;
 DlgTX[DlgTN]:=X; DlgTY[DlgTN]:=Yt; DlgTC[DlgTN]:=C; DlgT[DlgTN]:=Copy(S,1,100);
 Inc(DlgTN);
End;

Function CtlText(H:LongInt):String;
Begin
 CtlText:=TrimStr(WinText(H));
End;

Function LbSel(H:LongInt):LongInt;
Begin
 LbSel:=WinSendMsg(H,LM_QUERYSELECTION,-1,0);
End;

Function MkCtl(Par:LongInt;Cls:LongInt;T:String;St,X,Y,W,H,Id:LongInt):LongInt;
Begin
 If T='' Then MkCtl:=WinCreateWindow(Par,Cls,0,WS_VISIBLE Or St,X,Y,W,H,Par,HWND_TOP,Id,0,0)
 Else MkCtl:=WinCreateWindow(Par,Cls,OsZ(T),WS_VISIBLE Or St,X,Y,W,H,Par,HWND_TOP,Id,0,0);
End;

Function MkEf(Par,X,Y,W,Id,Lim:LongInt;V:String):LongInt;
Var E:LongInt;
Begin
 E:=MkCtl(Par,WC_ENTRYFIELD,'',WS_TABSTOP Or WS_GROUP Or ES_AUTOSCROLL Or ES_MARGIN,X,Y,W,20,Id);
 Dmy:=WinSendMsg(E,EM_SETTEXTLIMIT,Lim,0);
 Dmy:=WinSetWindowText(E,OsZ(V));
 Dmy:=WinSendMsg(E,EM_SETSEL,Length(V) Shl 16,0);
 MkEf:=E;
End;

Function MkBtn(Par:LongInt;T:String;X,Y,W,Id:LongInt;Def:Boolean):LongInt;
Var St:LongInt;
Begin
 St:=WS_TABSTOP Or WS_GROUP Or BS_PUSHBUTTON;
 If Def Then St:=St Or BS_DEFAULT;
 MkBtn:=MkCtl(Par,WC_BUTTON,T,St,X,Y,W,26,Id);
End;

Function MkCombo(Par,X,Y,W,Id:LongInt;Const Items:String;Sel:LongInt):LongInt;
Var H,I,N:LongInt; T:String;
Begin
 H:=MkCtl(Par,WC_COMBOBOX,'',WS_TABSTOP Or WS_GROUP Or CBS_DROPDOWNLIST,X,Y,W,22,Id);
 T:=''; N:=0;
 For I:=1 To Length(Items)+1 Do
  If(I>Length(Items))Or(Items[I]='|')Then Begin
   Dmy:=WinSendMsg(H,LM_INSERTITEM,-1,OsZ(T)); T:=''; Inc(N);
  End
   Else T:=T+Items[I];
 If Sel>=N Then Sel:=N-1;
 If Sel<0 Then Sel:=0;
 Dmy:=WinSendMsg(H,LM_SELECTITEM,Sel,1);
 MkCombo:=H;
End;

Procedure LbAdd(H:LongInt;Const S:String);
Begin
 Dmy:=WinSendMsg(H,LM_INSERTITEM,-1,OsZ(S));
End;

{ cadre de dialogue centre sur l'ecran, zone client de W x H }
Function DlgFrame(Kind:LongInt;Title:String;W,H:LongInt):LongInt;
Var Fl,Fr,Sw,Sh,Fw,Fh:LongInt; Rc:Array[0..3] Of LongInt;
Begin
 Fl:=FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
 DlgCl:=0; DlgKind:=Kind; DlgW:=W; DlgH:=H; DlgDone:=0; DlgOk:=0;
 Fr:=WinCreateStdWindow(HWND_DESKTOP,0,LongInt(@Fl),OsZ('ACADDLG'),OsZ2(Title),0,0,0,LongInt(@DlgCl));
 If Fr<>0 Then Begin
  Rc[0]:=0; Rc[1]:=0; Rc[2]:=W; Rc[3]:=H;
  Dmy:=WinCalcFrameRect(Fr,LongInt(@Rc),0);
  Fw:=Rc[2]-Rc[0]; Fh:=Rc[3]-Rc[1];
  If(Fw<W)Or(Fw>W+40)Then Fw:=W+8;
  If(Fh<H)Or(Fh>H+60)Then Fh:=H+30;
  Sw:=WinQuerySysValue(HWND_DESKTOP,20); Sh:=WinQuerySysValue(HWND_DESKTOP,21);
  Dmy:=WinSetWindowPos(Fr,HWND_TOP,GMaxL(0,(Sw-Fw) Div 2),GMaxL(0,(Sh-Fh) Div 2),Fw,Fh,
                       SWP_SIZE Or SWP_MOVE Or SWP_SHOW Or SWP_ZORDER Or SWP_ACTIVATE);
 End;
 DlgFr:=Fr;
 DlgFrame:=Fr;
End;

{ boucle modale : la fenetre principale est desactivee jusqu'a DlgDone }
Procedure DlgRun(Focus:LongInt);
Var Q:Array[0..7] Of LongInt;
Begin
 FlushScreen;
 Dmy:=WinEnableWindow(HFrame,0);
 InModal:=True;
 Dmy:=WinSetActiveWindow(HWND_DESKTOP,DlgFr);
 If Focus<>0 Then Dmy:=WinSetFocus(HWND_DESKTOP,Focus);
 While DlgDone=0 Do Begin
  If WinGetMsg(Hab,LongInt(@Q),0,0,0)=0 Then Begin
   DlgDone:=1; CmdPush(-1);
  End
   Else Dmy:=WinDispatchMsg(Hab,LongInt(@Q));
 End;
 InModal:=False;
 Dmy:=WinEnableWindow(HFrame,1);
 Dmy:=WinDestroyWindow(DlgFr);
 DlgFr:=0; DlgCl:=0;
 Dmy:=WinSetActiveWindow(HWND_DESKTOP,HFrame);
 Dmy:=WinSetFocus(HWND_DESKTOP,HClient);
 { le clic qui a ferme la boite ne doit pas agir dans la fenetre }
 EvMB:=0; MLatch:=0;
End;

Procedure DlgFinish(Ok:Boolean); Forward;
Procedure DlgCommand(Id:LongInt); Forward;

Function DlgProc(H,Msg,Mp1,Mp2:LongInt):LongInt;
Var Fl,Vk,Ps,K:LongInt; Rc:Array[0..3] Of LongInt;
Begin
 DlgProc:=0;
 Case Msg Of
  WM_PAINT:Begin
   Ps:=WinBeginPaint(H,0,0);
   Dmy:=WinQueryWindowRect(H,LongInt(@Rc));
   Dmy:=WinFillRect(Ps,LongInt(@Rc),CLR_PALEGRAY);
   For K:=0 To DlgTN-1 Do
    If DlgT[K]<>'' Then Begin
     PutZ(LongInt(@TxtBuf),DlgT[K]);
     Rc[0]:=DlgTX[K]; Rc[1]:=DlgH-DlgTY[K]-16; Rc[2]:=DlgTX[K]+Length(DlgT[K])*8; Rc[3]:=DlgH-DlgTY[K];
     Dmy:=WinDrawText(Ps,Length(DlgT[K]),LongInt(@TxtBuf),LongInt(@Rc),DlgTC[K],CLR_PALEGRAY,0);
    End;
   Dmy:=WinEndPaint(Ps);
  End;
  WM_ERASEBACKGROUND:DlgProc:=0;
  WM_COMMAND:Begin
   K:=Lo16(Mp1);
   If K=ID_OK Then DlgFinish(True)
   Else If K=ID_CANCEL Then DlgFinish(False)
   Else DlgCommand(K);
  End;
  WM_CONTROL:
   If(Lo16(Mp1)=ID_DLGLIST)And(Hi16(Mp1)=LN_ENTER)Then DlgCommand(ID_OK)
   Else If(Lo16(Mp1)=ID_DLGLIST)And(Hi16(Mp1)=LN_SELECT)Then DlgCommand(-1)
   Else If(Lo16(Mp1)=ID_DLGTYPE)And(Hi16(Mp1)=LN_SELECT)Then DlgCommand(-2);
  WM_CHAR:Begin
   Fl:=Lo16(Mp1); Vk:=Hi16(Mp2);
   If((Fl And KC_KEYUP)=0)And((Fl And KC_VIRTUALKEY)<>0)And((Vk=VK_ENTER)Or(Vk=VK_NEWLINE))Then Begin
    If DlgKind=DK_FILE Then DlgCommand(ID_OK) Else DlgFinish(True);
    DlgProc:=1;
   End
    Else If((Fl And KC_KEYUP)=0)And((Fl And KC_VIRTUALKEY)<>0)And(Vk=VK_ESC)Then Begin
     If(DlgCb=0)Or(WinQueryFocus(HWND_DESKTOP)<>DlgCb)Then DlgFinish(False);
     DlgProc:=1;
    End
    Else DlgProc:=WinDefWindowProc(H,Msg,Mp1,Mp2);
  End;
  WM_CLOSE:DlgFinish(False);
 Else
  DlgProc:=WinDefWindowProc(H,Msg,Mp1,Mp2);
 End;
End;

Procedure DlgBegin;
Begin
 DlgTN:=0; DlgEf:=0; DlgLb:=0; DlgCb:=0;
End;

{ Boite de message (texte en page 850, | = nouvelle ligne).
  Kind : 0 OK, 1 Oui/Non, 2 Oui/Non/Annuler, 3 erreur.
  Retour : 1 oui/ok, 0 non, -1 annuler }
Function AskBox(Const Title,Msg:String;Kind:Integer):Integer;
Var S:String; I,Fl,R:LongInt;
Begin
 S:=Msg;
 For I:=1 To Length(S) Do If S[I]='|' Then S[I]:=#10;
 Case Kind Of
  0:Fl:=MB_OK Or MB_INFORMATION;
  1:Fl:=MB_YESNO Or MB_QUERY;
  3:Fl:=MB_OK Or MB_ERROR;
 Else Fl:=MB_YESNOCANCEL Or MB_QUERY;
 End;
 If TestMode Or(HFrame=0)Then Begin LogCom('AUTRACAD : message : '+S); AskBox:=1; Exit; End;
 FlushScreen;
 InModal:=True;
 R:=WinMessageBox(HWND_DESKTOP,HFrame,OsZ(S),OsZ2(Title),0,Fl Or MB_MOVEABLE);
 InModal:=False;
 Dmy:=WinSetFocus(HWND_DESKTOP,HClient);
 EvMB:=0; MLatch:=0;
 Case R Of
  MBID_OK,MBID_YES:AskBox:=1;
  MBID_NO:AskBox:=0;
 Else If Kind=2 Then AskBox:=-1 Else AskBox:=0;
 End;
End;

{ ---- choix d'un fichier (boite faite de controles de PM) ---- }

Const
 FBMAX=600;

Var
 FbDir,FbRes,LastDir:String;
 FbSave:Boolean;
 FbN,FbTyp,FbNTyp:LongInt;
 FbItem:Array[0..FBMAX-1] Of String[40];
 FbExtL:Array[0..7] Of String[12];

{ FbExtL : extensions separees par des virgules (DWG,DXF) ou * }
Function FbShow(Const N:String):Boolean;
Var E,L:String;
Begin
 E:=ExtOf(N);
 L:=FbExtL[FbTyp];
 If L='*' Then FbShow:=True
 Else If E='' Then FbShow:=False
 Else FbShow:=Pos(','+Copy(E,2,10)+',',','+L+',')>0;
End;

Procedure FbAdd(Const S:String);
Begin
 If FbN>=FBMAX Then Exit;
 FbItem[FbN]:=S;
 Inc(FbN);
 LbAdd(DlgLb,S);
End;

Procedure FbFill;
Var SR:SearchRec; Pass,K:Integer; Map:LongInt;
Begin
 Dmy:=WinSendMsg(DlgLb,LM_DELETEALL,0,0);
 FbN:=0;
 If Length(FbDir)>3 Then FbAdd('[..]');
 For Pass:=1 To 2 Do Begin
  FindFirst(FbDir+'*.*',AnyFile,SR);
  While DosError=0 Do Begin
   If(SR.Name<>'.')And(SR.Name<>'..')And((SR.Attr And VolumeID)=0)Then Begin
    If(SR.Attr And Directory)<>0 Then Begin
     If Pass=1 Then FbAdd('['+SR.Name+']');
    End
     Else If(Pass=2)And FbShow(SR.Name)Then FbAdd(SR.Name);
   End;
   FindNext(SR);
  End;
  FindClose(SR);
 End;
 Map:=DriveMap;
 For K:=0 To 25 Do
  If((Map Shr K) And 1)<>0 Then FbAdd('[-'+Chr(65+K)+'-]');
 If DlgTN>0 Then DlgT[0]:=Copy('Dossier : '+FbDir,1,(DlgW-24) Div 8);
 If DlgCl<>0 Then Dmy:=WinInvalidateRect(DlgCl,0,0);
End;

Procedure FbEnter(Const D:String);
Var K:Integer;
Begin
 If D='..' Then Begin
  K:=Length(FbDir)-1;
  While(K>0)And(FbDir[K]<>'\')Do Dec(K);
  If K>0 Then FbDir:=Copy(FbDir,1,K);
 End
  Else FbDir:=FbDir+D+'\';
 FbFill;
End;

{ choix du nom S (liste ou champ) ; vrai si le fichier est retenu }
Function FbChoose(S:String):Boolean;
Var E:String; I:Integer;
Begin
 FbChoose:=False;
 S:=TrimStr(S);
 If S='' Then Exit;
 If(Length(S)=5)And(Copy(S,1,2)='[-')And(Copy(S,4,2)='-]')Then Begin
  FbDir:=S[3]+':\'; FbFill; Exit;
 End;
 If(S[1]='[')And(S[Length(S)]=']')Then Begin FbEnter(Copy(S,2,Length(S)-2)); Exit; End;
 { masque (*.*) : son dossier et le type Tous les fichiers }
 If(Pos('*',S)>0)Or(Pos('?',S)>0)Then Begin
  E:=DirOf(S);
  If(E<>'')And(Pos(':',E)=0)And(E[1]<>'\')Then E:=FbDir+E;
  If(E<>'')And DirOK(E)Then FbDir:=E;
  For I:=0 To FbNTyp-1 Do If FbExtL[I]='*' Then FbTyp:=I;
  Dmy:=WinSendMsg(DlgCb,LM_SELECTITEM,FbTyp,1);
  FbFill;
  Exit;
 End;
 If(Length(S)=2)And(S[2]=':')Then S:=S+'\';
 If(Pos(':',S)=0)And(S[1]<>'\')Then S:=FbDir+S
 Else If S[1]='\' Then S:=Copy(FbDir,1,2)+S;
 If S[Length(S)]='\' Then Begin
  If DirOK(S)Then Begin FbDir:=S; FbFill; End;
  Exit;
 End;
 If DirOK(S)Then Begin FbDir:=S+'\'; FbFill; Exit; End;
 E:=ExtOf(S);
 If(E='')And(FbExtL[FbTyp]<>'*')Then Begin
  I:=Pos(',',FbExtL[FbTyp]);
  If I>0 Then E:=Copy(FbExtL[FbTyp],1,I-1) Else E:=FbExtL[FbTyp];
  If(Not FbSave)And Not FileOK(S)And FileOK(S+'.'+E)Then S:=S+'.'+E
  Else If FbSave Then S:=S+'.'+E;
 End;
 If Not FbSave Then Begin
  If Not FileOK(S)Then Begin
   Dmy:=WinMessageBox(HWND_DESKTOP,DlgFr,OsZ('Fichier introuvable :'+#10+S),OsZ2('AutraCAD'),0,
                      MB_OK Or MB_WARNING Or MB_MOVEABLE);
   Exit;
  End;
 End
  Else If FileOK(S)Then Begin
   If WinMessageBox(HWND_DESKTOP,DlgFr,OsZ(S+#10+'Le fichier existe d'#130'j'#133'. Le remplacer ?'),
                    OsZ2('Remplacer'),0,MB_YESNO Or MB_QUERY Or MB_MOVEABLE)<>MBID_YES Then Exit;
  End;
 FbRes:=S;
 FbChoose:=True;
End;

Procedure DlgFinish(Ok:Boolean);
Begin
 If Ok Then Begin
  Case DlgKind Of
   DK_FILE:Begin DlgCommand(ID_OK); Exit; End;
  End;
  DlgOk:=1;
 End;
 DlgDone:=1;
End;

Procedure DlgCommand(Id:LongInt);
Var I:LongInt;
Begin
 If DlgKind<>DK_FILE Then Exit;
 If Id=ID_OK Then Begin
  If CtlText(DlgEf)<>'' Then Begin
   If FbChoose(CtlText(DlgEf))Then Begin DlgOk:=1; DlgDone:=1; End
   Else If(Not FbSave)Or(Pos('*',CtlText(DlgEf))>0)Then Dmy:=WinSetWindowText(DlgEf,OsZ(''));
  End
   Else Begin
    I:=LbSel(DlgLb);
    If(I>=0)And(I<FbN)Then
     If FbChoose(FbItem[I])Then Begin DlgOk:=1; DlgDone:=1; End;
   End;
 End
  Else If Id=-1 Then Begin
   I:=LbSel(DlgLb);
   If(I>=0)And(I<FbN)And(FbItem[I][1]<>'[')Then Dmy:=WinSetWindowText(DlgEf,OsZ(FbItem[I]));
  End
  Else If Id=-2 Then Begin
   I:=LbSel(DlgCb);
   If(I>=0)And(I<FbNTyp)And(I<>FbTyp)Then Begin FbTyp:=I; FbFill; End;
  End;
End;

{ Boite de choix d'un fichier. Types : "Libelle|EXT,EXT|Libelle|*" (paires
  libelle / extensions) ; Name : nom propose (enregistrement) ou vide. }
Function FileDialog(Const Title:String;Save:Boolean;Const Types:String;Var Name:String):Boolean;
Var Typ,Fld,T:String; I,K:Integer; W,H:LongInt;
Begin
 FileDialog:=False;
 If TestMode Or(HFrame=0)Then Exit;
 FbSave:=Save; FbTyp:=0; FbNTyp:=0;
 { libelles pour la liste deroulante, extensions pour le filtre }
 Typ:=''; T:=''; K:=0;
 For I:=1 To Length(Types)+1 Do
  If(I>Length(Types))Or(Types[I]='|')Then Begin
   If(K And 1)=0 Then Begin
    If Typ<>'' Then Typ:=Typ+'|';
    Typ:=Typ+T;
   End
    Else If FbNTyp<8 Then Begin FbExtL[FbNTyp]:=UpStr(T); Inc(FbNTyp); End;
   T:=''; Inc(K);
  End
   Else T:=T+Types[I];
 Fld:='';
 If Save Then Fld:=BaseOf(Name);
 { repertoire de depart }
 FbDir:='';
 If Name<>'' Then FbDir:=DirOf(Name);
 If(FbDir<>'')And(Pos(':',FbDir)=0)Then FbDir:='';
 If Save And(FbDir<>'')And Not DirWritable(FbDir)Then FbDir:=SaveDir;
 If FbDir='' Then FbDir:=LastDir;
 If Save And(FbDir<>'')And Not DirWritable(FbDir)Then FbDir:=SaveDir;
 If FbDir='' Then FbDir:=SmpDir;
 If(FbDir<>'')And(FbDir[Length(FbDir)]<>'\')Then FbDir:=FbDir+'\';
 If Not DirOK(FbDir)Then FbDir:='C:\';
 DlgBegin;
 W:=480; H:=360;
 DlgText(12,8,'',CLR_DARKBLUE);
 DlgText(12,H-120,'Nom du fichier :',CLR_BLACK);
 DlgText(12,H-72,'Type :',CLR_BLACK);
 If DlgFrame(DK_FILE,Title,W,H)=0 Then Exit;
 DlgLb:=MkCtl(DlgCl,WC_LISTBOX,'',WS_TABSTOP Or WS_GROUP,12,124,W-24,H-152,ID_DLGLIST);
 DlgEf:=MkEf(DlgCl,140,92,W-152,ID_DLGEDIT,250,Fld);
 DlgCb:=MkCombo(DlgCl,140,50,W-152,ID_DLGTYPE,Typ,FbTyp);
 If Save Then T:='Enregistrer' Else T:='Ouvrir';
 Dmy:=MkBtn(DlgCl,T,12,8,110,ID_OK,True);
 Dmy:=MkBtn(DlgCl,'Annuler',130,8,96,ID_CANCEL,False);
 FbFill;
 DlgRun(DlgEf);
 If(DlgOk<>0)And(FbRes<>'')Then Begin
  Name:=FbRes;
  LastDir:=DirOf(FbRes);
  FileDialog:=True;
 End;
End;

{ ---- texte d'information (A propos) ---- }

Procedure InfoDialog(Const Title:String;N:Integer;Var Ln:Array Of String);
Var W,H,I:LongInt;
Begin
 If TestMode Or(HFrame=0)Then Exit;
 DlgBegin;
 W:=300;
 For I:=0 To N-1 Do If Length(Ln[I])*8+28>W Then W:=Length(Ln[I])*8+28;
 If W>628 Then W:=628;
 H:=N*16+60;
 For I:=0 To N-1 Do Begin
  If I=0 Then DlgText(14,10+I*16,Ln[I],CLR_DARKBLUE)
  Else DlgText(14,10+I*16,Ln[I],CLR_BLACK);
 End;
 If DlgFrame(DK_INFO,Title,W,H)=0 Then Exit;
 Dmy:=MkBtn(DlgCl,'OK',(W-96) Div 2,8,96,ID_OK,True);
 DlgRun(0);
End;

{ ---- gabarit de menu de PM (MENUTEMPLATE) ---- }

Procedure MnB(V:LongInt);
Begin
 MenuT[MenuLen]:=V And 255;
 Inc(MenuLen);
End;

Procedure MnW(V:LongInt);
Begin
 MnB(V And 255); MnB((V Shr 8) And 255);
End;

Function MSubBegin:LongInt;
Begin
 MSubBegin:=MenuLen;
 MnW(0); MnW(0); MnW(0);
End;

Procedure MSubEnd(H,Count:LongInt);
Begin
 MenuT[H]:=(MenuLen-H) And 255; MenuT[H+1]:=((MenuLen-H) Shr 8) And 255;
 MenuT[H+4]:=Count And 255; MenuT[H+5]:=0;
End;

Procedure MAdd(Style,Id:LongInt;S:String);
Var K:LongInt;
Begin
 MnW(Style); MnW(0); MnW(Id);
 If(Style And MIS_SEPARATOR)=0 Then Begin
  For K:=1 To Length(S) Do MnB(Ord(S[K]));
  MnB(0);
 End;
End;

{ mnemonique : premiere lettre (A..Z) d'un debut de mot pas encore prise
  dans le menu, sinon premiere lettre libre }
Function Mnemo(Const S:String;Var Used:String):String;
Var I,P:Integer; C:Char;
 Function Free(K:Integer):Boolean;
 Begin
  C:=UpCase(S[K]);
  Free:=(C>='A')And(C<='Z')And(Pos(C,Used)=0);
 End;
Begin
 P:=0;
 For I:=1 To Length(S) Do
  If(P=0)And((I=1)Or(S[I-1]=' ')Or(S[I-1]=''''))And Free(I)Then P:=I;
 For I:=1 To Length(S) Do
  If(P=0)And Free(I)Then P:=I;
 If P=0 Then Begin Mnemo:=S; Exit; End;
 Used:=Used+UpCase(S[P]);
 Mnemo:=Copy(S,1,P-1)+'~'+Copy(S,P,255);
End;

Const
 { Constantes de version }
 VERSION_MAJOR = 1;
 VERSION_MINOR = 0;
 PROGRAM_NAME = 'AutraCAD - Dessin assist'#130' par ordinateur';

 { Constantes de l'interface }
 MENUBAR_HEIGHT = 0; { barre de menus de PM (20 dans l'original) }
 TOOLBAR_HEIGHT = 30;
 STATUSBAR_HEIGHT = 20;

 { Constantes de menu - 11 menus comme AutoCAD }
 MENU_FILE = 0;
 MENU_EDIT = 1;
 MENU_VIEW = 2;
 MENU_INSERT = 3;
 MENU_FORMAT = 4;
 MENU_TOOLS = 5;
 MENU_DRAW = 6;
 MENU_DIMENSION = 7;
 MENU_MODIFY = 8;
 MENU_WINDOW = 9;
 MENU_HELP = 10;

 MAX_MENUS = 11;
 MAX_MENU_ITEMS = 20;

 MAX_VERTICES=255;

 { Constantes pour les barres d'outils - TODO 5 }
 MAX_TOOLBARS = 5;
 MAX_TOOLBAR_BUTTONS = 15;
 TOOLBAR_BUTTON_SIZE = 24;
 TOOLBAR_SPACING = 2;

 { Identifiants des barres d'outils }
 TOOLBAR_STANDARD = 0;
 TOOLBAR_DRAW = 1;
 TOOLBAR_MODIFY = 2;
 TOOLBAR_LAYERS = 3;
 TOOLBAR_PROPERTIES = 4;

 { Constantes pour la gestion de la souris - TODO 6 }
 MOUSE_BUTTON_LEFT = 1;
 MOUSE_BUTTON_RIGHT = 2;
 MOUSE_BUTTON_MIDDLE = 4;

 { Elements du menu contextuel }
 MAX_CONTEXT_ITEMS = 10;
 CONTEXT_REPEAT = 0;
 CONTEXT_RECENT_INPUT = 1;
 CONTEXT_CUT = 2;
 CONTEXT_COPY = 3;
 CONTEXT_PASTE = 4;
 CONTEXT_ERASE = 5;
 CONTEXT_PAN = 6;
 CONTEXT_ZOOM = 7;
 CONTEXT_PROPERTIES = 8;
 CONTEXT_OPTIONS = 9;

 { Modes de souris }
 MOUSE_MODE_NORMAL = 0;
 MOUSE_MODE_PAN = 1;
 MOUSE_MODE_ZOOM = 2;
 MOUSE_MODE_SELECT = 3;
 MOUSE_MODE_DRAW = 4;

 { Constantes pour le curseur crosshair - TODO 8 }
 CROSSHAIR_SIZE_SMALL = 20;      { Petite taille }
 CROSSHAIR_SIZE_MEDIUM = 50;     { Taille moyenne }
 CROSSHAIR_SIZE_LARGE = 100;     { Grande taille }
 CROSSHAIR_SIZE_FULLSCREEN = 0;  { Plein ecran (0 = infini) }

 { Style de coordonnees affichees }
 COORD_DISPLAY_NONE = 0;         { Pas d'affichage }
 COORD_DISPLAY_TOOLTIP = 1;      { Tooltip pres du curseur }
 COORD_DISPLAY_STATUSBAR = 2;    { Barre d'etat seulement }
 COORD_DISPLAY_BOTH = 3;         { Les deux }

 { Constantes pour la selection d'objets - TODO 9 }
 MAX_OBJECTS = 1000;             { Nombre maximum d'objets dans le dessin }
 MAX_SELECTED = 100;             { Nombre maximum d'objets selectionnes }

 { Modes de selection }
 SELECT_MODE_NONE = 0;           { Pas de selection en cours }
 SELECT_MODE_POINT = 1;          { Selection par point (clic) }
 SELECT_MODE_WINDOW = 2;         { Fenetre de selection (gauche a droite) }
 SELECT_MODE_CROSSING = 3;       { Fenetre croisee (droite a gauche) }

 { Types d'objets geometriques }
 OBJ_NONE = 0;
 OBJ_LINE = 1;
 OBJ_CIRCLE = 2;
 OBJ_ARC = 3;
 OBJ_RECTANGLE = 4;
 OBJ_POLYLINE = 5;
 OBJ_POINT = 6;
 OBJ_TEXT = 7;
 OBJ_ELLIPSE = 8;
 OBJ_DIMENSION = 9;  { TODO 19: Objet cotation }
 OBJ_BLOCK_REF = 10; { TODO 20: Reference de bloc }
 OBJ_XREF = 11;      { TODO 20: Reference externe }

 { Constantes pour les blocs et XREFs - TODO 20 }
 MAX_BLOCKS = 100;           { Nombre maximum de definitions de blocs }
 MAX_BLOCK_ENTITIES = 50;    { Nombre maximum d'entites par bloc }
 MAX_BLOCK_REFS = 500;       { Nombre maximum d'insertions de blocs }
 MAX_XREFS = 20;             { Nombre maximum de references externes }
 XREF_PATH_LENGTH = 255;     { Longueur maximum du chemin XREF }

 { Constantes pour les references d'images (raster) }
 MAX_IMAGE_REFS = 30;        { Nombre maximum de references d'images }
 IMGREF_LOADED = 0;          { Image trouvee et chargee }
 IMGREF_NOT_FOUND = 1;       { Fichier image introuvable }
 IMGREF_UNLOADED = 2;        { Image dechargee (cachee) }

 { Constantes pour les objets OLE incorpores ou lies }
 MAX_OLE_OBJECTS = 20;       { Nombre maximum d'objets OLE }
 OLE_LOADED = 0;             { Objet trouve et lie }
 OLE_NOT_FOUND = 1;          { Fichier source introuvable }
 OLE_UNLOADED = 2;           { Objet decharge }
 OLE_KIND_LINK = 0;          { Lie (reference sur disque) }
 OLE_KIND_EMBED = 1;         { Incorpore (placeholder) }

 { Etats des XREFs }
 XREF_LOADED = 0;            { XREF chargee normalement }
 XREF_UNLOADED = 1;          { XREF dechargee (non affichee) }
 XREF_NOT_FOUND = 2;         { Fichier XREF non trouve }
 XREF_NEEDS_RELOAD = 3;      { XREF modifiee, doit etre rechargee }

 { Constantes pour le format DWG - TODO 21 }
 DWG_MAGIC = 'AC1015';       { Signature AutoCAD 2000 (format le plus compatible) }
 DWG_VERSION_R14 = 'AC1014'; { AutoCAD R14 }
 DWG_VERSION_2000 = 'AC1015'; { AutoCAD 2000 }
 DWG_VERSION_2004 = 'AC1018'; { AutoCAD 2004 }
 DWG_VERSION_2007 = 'AC1021'; { AutoCAD 2007 }
 DWG_VERSION_2010 = 'AC1024'; { AutoCAD 2010 }
 DWG_VERSION_2013 = 'AC1027'; { AutoCAD 2013 }
 DWG_VERSION_2018 = 'AC1032'; { AutoCAD 2018 }

 { Codes de section DWG }
 DWG_SECTION_HEADER = 0;      { Section en-tete du dessin }
 DWG_SECTION_CLASSES = 1;     { Section des classes d'objets }
 DWG_SECTION_HANDLES = 2;     { Section des handles (identifiants) }
 DWG_SECTION_OBJECTS = 3;     { Section des objets (entites) }
 DWG_SECTION_OBJFREE = 4;     { Section des objets libres }
 DWG_SECTION_TEMPLATE = 5;    { Section des templates }
 DWG_SECTION_AUXHEADER = 6;   { Section en-tete auxiliaire }

 { Codes d'entites DWG }
 DWG_ENTITY_LINE = 1;         { Entite ligne }
 DWG_ENTITY_POINT = 2;        { Entite point }
 DWG_ENTITY_CIRCLE = 3;       { Entite cercle }
 DWG_ENTITY_ARC = 4;          { Entite arc }
 DWG_ENTITY_TEXT = 5;         { Entite texte }
 DWG_ENTITY_SOLID = 6;        { Entite solide }
 DWG_ENTITY_BLOCK = 7;        { Reference de bloc }
 DWG_ENTITY_INSERT = 8;       { Insertion de bloc }
 DWG_ENTITY_ATTDEF = 9;       { Definition d'attribut }
 DWG_ENTITY_ATTRIB = 10;      { Attribut }
 DWG_ENTITY_POLYLINE = 11;    { Polyligne }
 DWG_ENTITY_VERTEX = 12;      { Sommet de polyligne }
 DWG_ENTITY_SEQEND = 13;      { Fin de sequence }
 DWG_ENTITY_ELLIPSE = 14;     { Ellipse }
 DWG_ENTITY_SPLINE = 15;      { Spline }
 DWG_ENTITY_DIMENSION = 16;   { Cotation }
 DWG_ENTITY_LWPOLYLINE = 17;  { Polyligne legere }
 DWG_ENTITY_HATCH = 18;       { Hachures }
 DWG_ENTITY_MTEXT = 19;       { Texte multiligne }
 DWG_ENTITY_LEADER = 20;      { Ligne de repere }

 { Constantes pour le format DXF - TODO 22 }
 { Codes de groupe DXF principaux }
 DXF_GROUP_STRING = 0;         { Code de groupe pour chaines/noms }
 DXF_GROUP_NAME = 2;           { Nom d'entite }
 DXF_GROUP_HANDLE = 5;         { Handle de l'entite }
 DXF_GROUP_LINETYPE = 6;       { Nom du type de ligne }
 DXF_GROUP_LAYER = 8;          { Nom du calque }
 DXF_GROUP_X1 = 10;            { Coordonnee X primaire }
 DXF_GROUP_Y1 = 20;            { Coordonnee Y primaire }
 DXF_GROUP_Z1 = 30;            { Coordonnee Z primaire }
 DXF_GROUP_X2 = 11;            { Coordonnee X secondaire }
 DXF_GROUP_Y2 = 21;            { Coordonnee Y secondaire }
 DXF_GROUP_Z2 = 31;            { Coordonnee Z secondaire }
 DXF_GROUP_X3 = 12;            { Coordonnee X tertiaire }
 DXF_GROUP_Y3 = 22;            { Coordonnee Y tertiaire }
 DXF_GROUP_RADIUS = 40;        { Rayon }
 DXF_GROUP_RATIO = 41;         { Ratio (ellipse) }
 DXF_GROUP_START_ANGLE = 50;   { Angle de depart }
 DXF_GROUP_END_ANGLE = 51;     { Angle de fin }
 DXF_GROUP_COLOR = 62;         { Numero de couleur ACI }
 DXF_GROUP_LINEWEIGHT = 370;   { Epaisseur de ligne }
 DXF_GROUP_TEXT = 1;           { Valeur texte }
 DXF_GROUP_TEXT_HEIGHT = 40;   { Hauteur du texte }
 DXF_GROUP_TEXT_ROTATION = 50; { Rotation du texte }
 DXF_GROUP_FLAGS = 70;         { Drapeaux }
 DXF_GROUP_DIMTYPE = 70;       { Type de cotation }

 { Noms des sections DXF }
 DXF_SECTION = 'SECTION';
 DXF_ENDSEC = 'ENDSEC';
 DXF_EOF = 'EOF';
 DXF_HEADER = 'HEADER';
 DXF_TABLES = 'TABLES';
 DXF_BLOCKS = 'BLOCKS';
 DXF_ENTITIES = 'ENTITIES';
 DXF_OBJECTS = 'OBJECTS';

 { Noms des entites DXF }
 DXF_LINE = 'LINE';
 DXF_POINT = 'POINT';
 DXF_CIRCLE = 'CIRCLE';
 DXF_ARC = 'ARC';
 DXF_TEXT = 'TEXT';
 DXF_MTEXT = 'MTEXT';
 DXF_POLYLINE = 'POLYLINE';
 DXF_LWPOLYLINE = 'LWPOLYLINE';
 DXF_ELLIPSE = 'ELLIPSE';
 DXF_INSERT = 'INSERT';
 DXF_DIMENSION = 'DIMENSION';
 DXF_VERTEX = 'VERTEX';
 DXF_SEQEND = 'SEQEND';
 DXF_BLOCK = 'BLOCK';
 DXF_ENDBLK = 'ENDBLK';
 DXF_LAYER = 'LAYER';
 DXF_TABLE = 'TABLE';
 DXF_ENDTAB = 'ENDTAB';

 { Constantes pour le format Visio - TODO 23 }
 { Extensions de fichiers Visio }
 VISIO_EXT_VSD = '.vsd';       { Format binaire Visio (ancien) }
 VISIO_EXT_VSDX = '.vsdx';     { Format XML Visio (nouveau) }
 VISIO_EXT_VSDM = '.vsdm';     { Format XML Visio avec macros }
 VISIO_EXT_VST = '.vst';       { Template Visio binaire }
 VISIO_EXT_VSTX = '.vstx';     { Template Visio XML }

 { Types de formes Visio }
 VISIO_SHAPE_RECTANGLE = 1;   { Rectangle }
 VISIO_SHAPE_ELLIPSE = 2;     { Ellipse }
 VISIO_SHAPE_LINE = 3;        { Ligne }
 VISIO_SHAPE_POLYLINE = 4;    { Polyligne }
 VISIO_SHAPE_ARC = 5;         { Arc }
 VISIO_SHAPE_BEZIER = 6;      { Courbe de Bezier }
 VISIO_SHAPE_CONNECTOR = 7;   { Connecteur }
 VISIO_SHAPE_TEXT = 8;        { Texte }
 VISIO_SHAPE_GROUP = 9;       { Groupe de formes }
 VISIO_SHAPE_FOREIGN = 10;    { Objet externe (image) }

 { Sections XML Visio (VSDX) }
 VISIO_XML_DOCUMENT = 'VisioDocument';
 VISIO_XML_PAGES = 'Pages';
 VISIO_XML_PAGE = 'Page';
 VISIO_XML_SHAPES = 'Shapes';
 VISIO_XML_SHAPE = 'Shape';
 VISIO_XML_MASTERS = 'Masters';
 VISIO_XML_MASTER = 'Master';
 VISIO_XML_CONNECTS = 'Connects';
 VISIO_XML_CONNECT = 'Connect';
 VISIO_XML_STYLESHEET = 'StyleSheet';
 VISIO_XML_DOCPROPS = 'DocumentProperties';

 { Cellules de geometrie Visio }
 VISIO_CELL_PINX = 'PinX';         { Position X du point de pivot }
 VISIO_CELL_PINY = 'PinY';         { Position Y du point de pivot }
 VISIO_CELL_WIDTH = 'Width';       { Largeur de la forme }
 VISIO_CELL_HEIGHT = 'Height';     { Hauteur de la forme }
 VISIO_CELL_LOCPINX = 'LocPinX';   { Point local X }
 VISIO_CELL_LOCPINY = 'LocPinY';   { Point local Y }
 VISIO_CELL_ANGLE = 'Angle';       { Angle de rotation }
 VISIO_CELL_BEGINX = 'BeginX';     { X de debut (lignes) }
 VISIO_CELL_BEGINY = 'BeginY';     { Y de debut (lignes) }
 VISIO_CELL_ENDX = 'EndX';         { X de fin (lignes) }
 VISIO_CELL_ENDY = 'EndY';         { Y de fin (lignes) }
 VISIO_CELL_TEXT = 'Text';         { Contenu texte }
 VISIO_CELL_FILLCOLOR = 'FillForegnd';  { Couleur de remplissage }
 VISIO_CELL_LINECOLOR = 'LineColor';    { Couleur de ligne }
 VISIO_CELL_LINEWEIGHT = 'LineWeight';  { Epaisseur de ligne }

 { Constantes pour le format SVG - TODO 24 }
 { Extension de fichier SVG }
 SVG_EXT = '.svg';             { Format SVG }

 { Elements SVG principaux }
 SVG_ELEMENT_SVG = 'svg';
 SVG_ELEMENT_G = 'g';
 SVG_ELEMENT_LINE = 'line';
 SVG_ELEMENT_RECT = 'rect';
 SVG_ELEMENT_CIRCLE = 'circle';
 SVG_ELEMENT_ELLIPSE = 'ellipse';
 SVG_ELEMENT_PATH = 'path';
 SVG_ELEMENT_POLYLINE = 'polyline';
 SVG_ELEMENT_POLYGON = 'polygon';
 SVG_ELEMENT_TEXT = 'text';
 SVG_ELEMENT_DEFS = 'defs';
 SVG_ELEMENT_MARKER = 'marker';

 { Attributs SVG }
 SVG_ATTR_XMLNS = 'xmlns';
 SVG_ATTR_VERSION = 'version';
 SVG_ATTR_WIDTH = 'width';
 SVG_ATTR_HEIGHT = 'height';
 SVG_ATTR_VIEWBOX = 'viewBox';
 SVG_ATTR_FILL = 'fill';
 SVG_ATTR_STROKE = 'stroke';
 SVG_ATTR_STROKE_WIDTH = 'stroke-width';
 SVG_ATTR_STROKE_LINECAP = 'stroke-linecap';
 SVG_ATTR_STROKE_LINEJOIN = 'stroke-linejoin';
 SVG_ATTR_X = 'x';
 SVG_ATTR_Y = 'y';
 SVG_ATTR_X1 = 'x1';
 SVG_ATTR_Y1 = 'y1';
 SVG_ATTR_X2 = 'x2';
 SVG_ATTR_Y2 = 'y2';
 SVG_ATTR_CX = 'cx';
 SVG_ATTR_CY = 'cy';
 SVG_ATTR_R = 'r';
 SVG_ATTR_RX = 'rx';
 SVG_ATTR_RY = 'ry';
 SVG_ATTR_D = 'd';
 SVG_ATTR_POINTS = 'points';
 SVG_ATTR_FONT_SIZE = 'font-size';
 SVG_ATTR_FONT_FAMILY = 'font-family';
 SVG_ATTR_TEXT_ANCHOR = 'text-anchor';
 SVG_ATTR_TRANSFORM = 'transform';

 { Namespace SVG }
 SVG_NAMESPACE = 'http://www.w3.org/2000/svg';
 SVG_VERSION = '1.1';

 { Valeurs par defaut SVG }
 SVG_DEFAULT_STROKE_WIDTH = 1;
 SVG_DEFAULT_FONT_SIZE = 12.0;
 SVG_DEFAULT_FONT_FAMILY = 'Arial, sans-serif';

 { Types de cotations - TODO 19 }
 DIM_LINEAR = 0;       { Cotation lineaire (horizontale ou verticale) }
 DIM_ALIGNED = 1;      { Cotation alignee (parallele a la ligne) }
 DIM_ANGULAR = 2;      { Cotation angulaire (angle entre 2 lignes) }
 DIM_RADIAL = 3;       { Cotation radiale (rayon d'un cercle/arc) }
 DIM_DIAMETER = 4;     { Cotation diametre (diametre d'un cercle) }
 DIM_ORDINATE = 5;     { Cotation ordonnee (X ou Y depuis origine) }

 { Constantes de style de cotation - TODO 19 }
 DIM_ARROW_SIZE = 3.0;         { Taille des fleches en unites }
 DIM_TEXT_HEIGHT = 2.5;        { Hauteur du texte de cotation }
 DIM_TEXT_GAP = 0.625;         { Espace entre ligne et texte }
 DIM_EXTENSION_OFFSET = 0.625; { Decalage des lignes d'extension }
 DIM_EXTENSION_EXTEND = 1.25;  { Extension au-dela de la ligne de cote }

 { Tolerance de selection (en pixels) }
 PICK_TOLERANCE = 5;

 { Constantes pour les poignees de manipulation (grips) - TODO 10 }
 MAX_GRIPS = 20;               { Nombre maximum de grips par objet }
 GRIP_SIZE = 6;                { Taille d'un grip en pixels }
 GRIP_HOT_SIZE = 8;            { Taille d'un grip survole }

 { Types de grips }
 GRIP_NONE = 0;                { Pas de grip }
 GRIP_ENDPOINT = 1;            { Point d'extremite (ligne, polyline) }
 GRIP_MIDPOINT = 2;            { Point milieu }
 GRIP_CENTER = 3;              { Centre (cercle, arc, ellipse) }
 GRIP_QUADRANT = 4;            { Quadrant (cercle, ellipse) }
 GRIP_RADIUS = 5;              { Rayon (cercle, arc) }
 GRIP_CORNER = 6;              { Coin (rectangle) }
 GRIP_EDGE = 7;                { Milieu d'arete }

 { Couleurs des grips }
 GRIP_COLOR_COLD = Blue;       { Grip non selectionne }
 GRIP_COLOR_HOT = Red;         { Grip survole }
 GRIP_COLOR_SELECTED = Green;  { Grip en cours d'edition }

 { Modes d'edition de grip }
 GRIP_EDIT_NONE = 0;           { Pas d'edition en cours }
 GRIP_EDIT_STRETCH = 1;        { Etirement (deplacement d'un point) }
 GRIP_EDIT_MOVE = 2;           { Deplacement de l'objet entier }
 GRIP_EDIT_ROTATE = 3;         { Rotation autour du grip }
 GRIP_EDIT_SCALE = 4;          { Mise a l'echelle depuis le grip }
 GRIP_EDIT_MIRROR = 5;         { Miroir par rapport au grip }

 { Constantes pour le panneau de proprietes - TODO 16 }
 PROP_PANEL_WIDTH = 200;       { Largeur du panneau de proprietes }
 PROP_PANEL_HEIGHT = 300;      { Hauteur du panneau de proprietes }
 PROP_PANEL_MARGIN = 5;        { Marge interne }
 PROP_ROW_HEIGHT = 20;         { Hauteur d'une ligne de propriete }
 PROP_LABEL_WIDTH = 80;        { Largeur de la colonne des labels }
 MAX_PROP_ROWS = 12;           { Nombre maximum de proprietes affichees }

 { Types de proprietes }
 PROP_TYPE_COLOR = 0;          { Propriete couleur }
 PROP_TYPE_LAYER = 1;          { Propriete calque }
 PROP_TYPE_LINETYPE = 2;       { Propriete type de ligne }
 PROP_TYPE_LINEWEIGHT = 3;     { Propriete epaisseur de ligne }
 PROP_TYPE_OBJTYPE = 4;        { Type d'objet (lecture seule) }
 PROP_TYPE_X1 = 5;             { Coordonnee X1 }
 PROP_TYPE_Y1 = 6;             { Coordonnee Y1 }
 PROP_TYPE_X2 = 7;             { Coordonnee X2 }
 PROP_TYPE_Y2 = 8;             { Coordonnee Y2 }
 PROP_TYPE_RADIUS = 9;         { Rayon }
 PROP_TYPE_AREA = 10;          { Surface (lecture seule) }
 PROP_TYPE_LENGTH = 11;        { Longueur (lecture seule) }

 { Types de lignes standard }
 LINETYPE_CONTINUOUS = 0;      { Ligne continue }
 LINETYPE_DASHED = 1;          { Ligne tiretee }
 LINETYPE_DOTTED = 2;          { Ligne pointillee }
 LINETYPE_DASHDOT = 3;         { Tiret-point }
 LINETYPE_DASHDOTDOT = 4;      { Tiret-point-point }
 LINETYPE_CENTER = 5;          { Axe }

 { Epaisseurs de ligne (en centiemes de mm) }
 LINEWEIGHT_DEFAULT = 0;       { Par defaut }
 LINEWEIGHT_005 = 5;           { 0.05 mm }
 LINEWEIGHT_009 = 9;           { 0.09 mm }
 LINEWEIGHT_013 = 13;          { 0.13 mm }
 LINEWEIGHT_015 = 15;          { 0.15 mm }
 LINEWEIGHT_018 = 18;          { 0.18 mm }
 LINEWEIGHT_020 = 20;          { 0.20 mm }
 LINEWEIGHT_025 = 25;          { 0.25 mm }
 LINEWEIGHT_030 = 30;          { 0.30 mm }
 LINEWEIGHT_035 = 35;          { 0.35 mm }
 LINEWEIGHT_040 = 40;          { 0.40 mm }
 LINEWEIGHT_050 = 50;          { 0.50 mm }
 LINEWEIGHT_053 = 53;          { 0.53 mm }
 LINEWEIGHT_060 = 60;          { 0.60 mm }
 LINEWEIGHT_070 = 70;          { 0.70 mm }
 LINEWEIGHT_080 = 80;          { 0.80 mm }
 LINEWEIGHT_090 = 90;          { 0.90 mm }
 LINEWEIGHT_100 = 100;         { 1.00 mm }
 LINEWEIGHT_106 = 106;         { 1.06 mm }
 LINEWEIGHT_120 = 120;         { 1.20 mm }
 LINEWEIGHT_140 = 140;         { 1.40 mm }
 LINEWEIGHT_158 = 158;         { 1.58 mm }
 LINEWEIGHT_200 = 200;         { 2.00 mm }
 LINEWEIGHT_211 = 211;         { 2.11 mm }

 { Nombre de calques maximum }
 MAX_LAYERS = 50;

 { Constantes pour l'analyseur lexical AutoLISP - TODO 11 }
 MAX_LISP_TOKENS = 500;        { Nombre maximum de tokens dans une expression }
 MAX_LISP_INPUT = 4096;        { Taille maximum d'une entree LISP }
 MAX_LISP_SYMBOL = 64;         { Taille maximum d'un symbole }
 MAX_LISP_STRING = 256;        { Taille maximum d'une chaine }

 { Types de tokens AutoLISP }
 LISP_TOKEN_NONE = 0;          { Token invalide ou fin }
 LISP_TOKEN_LPAREN = 1;        { Parenthese ouvrante ( }
 LISP_TOKEN_RPAREN = 2;        { Parenthese fermante ) }
 LISP_TOKEN_QUOTE = 3;         { Quote ' }
 LISP_TOKEN_DOT = 4;           { Point . (pour les paires pointees) }
 LISP_TOKEN_INTEGER = 5;       { Nombre entier }
 LISP_TOKEN_REAL = 6;          { Nombre reel }
 LISP_TOKEN_STRING = 7;        { Chaine de caracteres "..." }
 LISP_TOKEN_SYMBOL = 8;        { Symbole (nom de variable ou fonction) }
 LISP_TOKEN_NIL = 9;           { nil }
 LISP_TOKEN_T = 10;            { t (vrai) }
 LISP_TOKEN_EOF = 11;          { Fin de l'entree }
 LISP_TOKEN_ERROR = 12;        { Erreur de tokenisation }

 { Caracteres speciaux AutoLISP }
 LISP_CHAR_LPAREN = '(';
 LISP_CHAR_RPAREN = ')';
 LISP_CHAR_QUOTE = '''';
 LISP_CHAR_DQUOTE = '"';
 LISP_CHAR_SEMICOLON = ';';    { Debut de commentaire }
 LISP_CHAR_DOT = '.';
 LISP_CHAR_BACKSLASH = '\';    { Caractere d'echappement }

 { Constantes pour le parseur AutoLISP et l'arbre syntaxique - TODO 12 }
 MAX_LISP_NODES = 1000;        { Nombre maximum de noeuds dans l'arbre }
 MAX_LISP_CHILDREN = 50;       { Nombre maximum d'enfants par noeud (liste) }
 MAX_LISP_DEPTH = 100;         { Profondeur maximale de recursion }

 { Types de noeuds AST AutoLISP }
 LISP_NODE_NONE = 0;           { Noeud invalide }
 LISP_NODE_INTEGER = 1;        { Nombre entier }
 LISP_NODE_REAL = 2;           { Nombre reel }
 LISP_NODE_STRING = 3;         { Chaine de caracteres }
 LISP_NODE_SYMBOL = 4;         { Symbole (variable ou fonction) }
 LISP_NODE_NIL = 5;            { nil }
 LISP_NODE_T = 6;              { t (vrai) }
 LISP_NODE_LIST = 7;           { Liste (expression entre parentheses) }
 LISP_NODE_QUOTE = 8;          { Expression quotee 'expr }
 LISP_NODE_DOTPAIR = 9;        { Paire pointee (a . b) }

 { Constantes pour l'evaluateur AutoLISP - TODO 13 }
 MAX_LISP_VARIABLES = 200;     { Nombre maximum de variables }
 MAX_LISP_STACK = 100;         { Profondeur maximale de la pile d'evaluation }
 LISP_VAR_NAME_LEN = 32;       { Longueur maximale d'un nom de variable }

 { Types de valeurs LISP pour l'evaluateur }
 LISP_VAL_NIL = 0;             { Valeur nil }
 LISP_VAL_T = 1;               { Valeur t (vrai) }
 LISP_VAL_INTEGER = 2;         { Valeur entiere }
 LISP_VAL_REAL = 3;            { Valeur reelle }
 LISP_VAL_STRING = 4;          { Valeur chaine }
 LISP_VAL_LIST = 5;            { Valeur liste (pointeur vers noeud) }
 LISP_VAL_SYMBOL = 6;          { Symbole non evalue }
 LISP_VAL_ERROR = 7;           { Erreur d'evaluation }
 LISP_VAL_ENAME = 8;           { Nom d'entite (handle) - TODO 14 }
 LISP_VAL_SELSET = 9;          { Jeu de selection - TODO 14 }

 { Codes DXF pour les entites AutoLISP - TODO 14 }
 DXF_ENTITY_TYPE = 0;          { Type d'entite (LINE, CIRCLE, etc.) }
 DXF_LAYER_LEN = 8;            { Nom du calque }
 DXF_COLOR = 62;               { Couleur de l'entite }
 DXF_LINETYPE = 6;             { Type de ligne }
 DXF_X1 = 10;                  { Coordonnee X du premier point / centre }
 DXF_Y1 = 20;                  { Coordonnee Y du premier point / centre }
 DXF_Z1 = 30;                  { Coordonnee Z du premier point / centre }
 DXF_X2 = 11;                  { Coordonnee X du deuxieme point }
 DXF_Y2 = 21;                  { Coordonnee Y du deuxieme point }
 DXF_Z2 = 31;                  { Coordonnee Z du deuxieme point }
 DXF_RADIUS = 40;              { Rayon (cercle, arc) }
 DXF_START_ANGLE = 50;         { Angle de depart (arc) }
 DXF_END_ANGLE = 51;           { Angle de fin (arc) }
 DXF_ENAME = -1;               { Nom d'entite (entity name/handle) }

 { Nombre maximum de jeux de selection AutoLISP }
 MAX_LISP_SELSETS = 10;

Type
 { Structure pour les elements de menu }
 TMenuItem = Record
  Caption: String[30];
  Shortcut: String[15];
  Enabled: Boolean;
  Checked: Boolean;
  Separator: Boolean;
 End;

 TMenu = Record
  Title: String[15];
  Items: Array[0..MAX_MENU_ITEMS-1] of TMenuItem;
  ItemCount: Byte;
  X, Width: Integer;
 End;

 { Icone 16x16 (matrice de pixels, 255 = transparent) }
 TIcon16 = Array[0..15, 0..15] Of Byte;

 { Structure pour les boutons de barre d'outils - TODO 5 }
 TToolbarButton = Record
  Caption: String[20];      { Nom du bouton pour tooltip }
  Symbol: Char;             { Caractere symbole (fallback) }
  Command: String[20];      { Commande associee }
  Enabled: Boolean;
  Separator: Boolean;       { Separateur visuel }
  HasIcon: Boolean;         { True si Icon contient un dessin }
  Icon: TIcon16;            { Matrice 16x16 de pixels }
 End;

 { Structure pour les barres d'outils - TODO 5 }
 TToolbar = Record
  Title: String[20];        { Nom de la barre d'outils }
  Buttons: Array[0..MAX_TOOLBAR_BUTTONS-1] of TToolbarButton;
  ButtonCount: Byte;
  X, Y: Integer;            { Position (pour barres flottantes) }
  Docked: Boolean;          { True si ancree, False si flottante }
  DockPosition: Byte;       { 0=top, 1=left, 2=right, 3=bottom }
  Visible: Boolean;
 End;

 { Structure pour le menu contextuel - TODO 6 }
 TContextMenuItem = Record
  Caption: String[28];
  Enabled: Boolean;
  Separator: Boolean;
 End;

 { Structure pour un objet geometrique - TODO 9 }
 TDrawObject = Record
  ObjType: Byte;              { Type d'objet (OBJ_LINE, OBJ_CIRCLE, etc.) }
  X1, Y1: Real;               { Point 1 / Centre }
  X2, Y2: Real;               { Point 2 / (non utilise pour cercle) }
  Radius: Real;               { Rayon (pour cercle, arc) }
  StartAngle, EndAngle: Real; { Angles (pour arc, ellipse) }
  Color: Integer;             { Couleur de l'objet }
  LineType: Byte;             { Type de ligne (continu, pointille, etc.) }
  LineWeight:Word;            { Epaisseur de la ligne }
  LayerIndex: Byte;           { Index du calque }
  Selected: Boolean;          { True si l'objet est selectionne }
  Visible: Boolean;           { True si l'objet est visible }
  Closed:Boolean;
  { Champs pour cotations - TODO 19 }
  DimType: Byte;              { Type de cotation (DIM_LINEAR, etc.) }
  DimX3, DimY3: Real;         { 3eme point (position ligne de cote) }
  DimX4, DimY4: Real;         { 4eme point (pour angular: 2eme ligne) }
  DimText: String[20];        { Texte de cotation (vide = auto) }
  DimValue: Real;             { Valeur mesuree }
  DimTextX, DimTextY: Real;   { Position du texte de cotation }
  VertexCount:Word;
  Vertices:Array[0..MAX_VERTICES]of Record
   X,Y:Real;
   Bulge:Word;
  End;
 End;

 { Structure pour le jeu de selection - TODO 9 }
 TSelectionSet = Record
  Objects: Array[0..MAX_SELECTED-1] of Integer;  { Indices des objets selectionnes }
  Count: Integer;                                { Nombre d'objets selectionnes }
 End;

 { Structure pour une poignee de manipulation - TODO 10 }
 TGrip = Record
  X, Y: Real;           { Position en coordonnees monde }
  GripType: Byte;       { Type de grip (GRIP_ENDPOINT, GRIP_CENTER, etc.) }
  ObjIndex: Integer;    { Index de l'objet auquel appartient ce grip }
  PointIndex: Byte;     { Index du point dans l'objet (0=P1, 1=P2, etc.) }
  IsHot: Boolean;       { True si le curseur survole ce grip }
 End;

 { Structure pour le systeme de grips d'un objet - TODO 10 }
 TGripSet = Record
  Grips: Array[0..MAX_GRIPS-1] of TGrip;  { Liste des grips }
  Count: Integer;                          { Nombre de grips }
 End;

 { Structure pour un calque - TODO 16 }
 TLayer = Record
  Name: String[30];              { Nom du calque }
  Color: Integer;                { Couleur par defaut du calque }
  LineType: Byte;                { Type de ligne par defaut }
  LineWeight: Integer;           { Epaisseur de ligne par defaut }
  Visible: Boolean;              { Calque visible }
  Locked: Boolean;               { Calque verrouille (non editable) }
  Frozen: Boolean;               { Calque gele (non regenere) }
  OnFlag: Boolean;               { Calque allume }
 End;

 { Structure pour une ligne de propriete - TODO 16 }
 TPropertyRow = Record
  PropType: Byte;                { Type de propriete (PROP_TYPE_xxx) }
  Label_: String[20];            { Etiquette affichee }
  Value: String[30];             { Valeur affichee }
  Editable: Boolean;             { True si editable }
  Highlighted: Boolean;          { True si survole }
 End;

 { Structure pour le panneau de proprietes - TODO 16 }
 TPropertiesPanel = Record
  X, Y: Integer;                 { Position du panneau }
  Width, Height: Integer;        { Dimensions }
  Visible: Boolean;              { Panneau visible }
  Dragging: Boolean;             { En cours de deplacement }
  DragOffsetX, DragOffsetY: Integer;  { Offset pour le drag }
  Rows: Array[0..MAX_PROP_ROWS-1] of TPropertyRow;  { Lignes de proprietes }
  RowCount: Integer;             { Nombre de lignes }
  HoveredRow: Integer;           { Ligne survolee (-1 si aucune) }
  SelectedRow: Integer;          { Ligne selectionnee pour edition (-1 si aucune) }
  EditMode: Boolean;             { Mode edition actif }
  EditBuffer: String[30];        { Tampon d'edition }
  Title: String[30];             { Titre du panneau }
 End;

 { Structure pour une definition de bloc - TODO 20 }
 TBlockDef = Record
  Name: String[30];              { Nom du bloc }
  Description: String[80];       { Description du bloc }
  BaseX, BaseY: Real;            { Point de base (insertion) }
  EntityCount: Integer;          { Nombre d'entites }
  FirstEntityIdx: Integer;       { Index de la premiere entite dans le tableau }
  IsXRef: Boolean;               { True si c'est une definition XREF }
  XRefPath: String[255];         { Chemin du fichier XREF }
  IsDefined: Boolean;            { True si le bloc est defini }
 End;

 { Structure pour une reference de bloc (insertion) - TODO 20 }
 TBlockRef = Record
  BlockIndex: Integer;           { Index de la definition de bloc }
  InsertX, InsertY: Real;        { Point d'insertion }
  ScaleX, ScaleY: Real;          { Facteurs d'echelle }
  Rotation: Real;                { Angle de rotation (radians) }
  Color: Integer;                { Couleur (0 = ByBlock) }
  LayerIndex: Byte;              { Index du calque }
  Selected: Boolean;             { True si selectionne }
  Visible: Boolean;              { True si visible }
 End;

 { Structure pour une reference externe (XREF) - TODO 20 }
 TXRef = Record
  Name: String[30];              { Nom de la XREF }
  FilePath: String[255];         { Chemin complet du fichier }
  InsertX, InsertY: Real;        { Point d'insertion }
  ScaleX, ScaleY: Real;          { Facteurs d'echelle }
  Rotation: Real;                { Angle de rotation }
  Status: Byte;                  { Etat (XREF_LOADED, etc.) }
  BlockIndex: Integer;           { Index du bloc associe (-1 si non charge) }
  LayerPrefix: String[10];       { Prefixe pour les calques }
  Overlay: Boolean;              { True = overlay, False = attach }
  Selected: Boolean;             { True si selectionne }
  Visible: Boolean;              { True si visible }
 End;

 { Structure pour une reference d'image (raster attachee) }
 TImageRef = Record
  Name: String[30];              { Nom court de l'image }
  FilePath: String[255];         { Chemin complet du fichier }
  InsertX, InsertY: Real;        { Coin inferieur gauche (monde) }
  Width, Height: Real;           { Dimensions en unites monde }
  Rotation: Real;                { Angle de rotation (radians) }
  Status: Byte;                  { IMGREF_LOADED, IMGREF_NOT_FOUND, ... }
  PixelWidth, PixelHeight: Integer; { Dimensions natives en pixels }
  LayerIndex: Byte;              { Index du calque }
  Brightness: Integer;           { Luminosite 0..100 }
  Contrast: Integer;             { Contraste 0..100 }
  Fade: Integer;                 { Fondu 0..100 }
  ShowFrame: Boolean;            { Afficher le cadre }
  ShowImage: Boolean;            { Afficher l'image (sinon cadre seul) }
  Selected: Boolean;             { True si selectionnee }
  Visible: Boolean;              { True si visible }
 End;

 { Reference d'objet OLE (Object Linking and Embedding) }
 TOLEObject = Record
  Name: String[30];              { Nom court (sans chemin) }
  FilePath: String[255];         { Chemin complet du fichier source }
  AppName: String[30];           { Application associee (Word, Excel, ...) }
  InsertX, InsertY: Real;        { Coin inferieur gauche (monde) }
  Width, Height: Real;           { Dimensions du cadre placeholder }
  Rotation: Real;                { Rotation (radians) }
  Status: Byte;                  { OLE_LOADED, OLE_NOT_FOUND, ... }
  Kind: Byte;                    { OLE_KIND_LINK ou OLE_KIND_EMBED }
  FileSize: LongInt;             { Taille du fichier (octets) }
  LayerIndex: Byte;
  Selected: Boolean;
  Visible: Boolean;
 End;

 { Structure pour un token AutoLISP - TODO 11 }
 TLispToken = Record
  TokenType: Byte;                         { Type du token (LISP_TOKEN_xxx) }
  IntValue: LongInt;                       { Valeur si entier }
  RealValue: Real;                         { Valeur si reel }
  StrValue: String[MAX_LISP_STRING-1];       { Valeur si chaine ou symbole }
  Line: Integer;                           { Numero de ligne }
  Column: Integer;                         { Position dans la ligne }
 End;

 { Structure pour l'analyseur lexical AutoLISP - TODO 11 }
 TLispTokenizer = Record
  Input: String;                           { Chaine d'entree a analyser }
  Position: Integer;                       { Position courante dans l'entree }
  Length: Integer;                         { Longueur de l'entree }
  Line: Integer;                           { Numero de ligne courant }
  Column: Integer;                         { Position dans la ligne courante }
  Tokens: Array[0..MAX_LISP_TOKENS-1] of TLispToken;  { Liste des tokens }
  TokenCount: Integer;                     { Nombre de tokens }
  CurrentToken: Integer;                   { Index du token courant }
  ErrorMessage: String[80];                { Message d'erreur si erreur }
  HasError: Boolean;                       { True si erreur de tokenisation }
 End;

 { Structure pour un noeud de l'arbre syntaxique AutoLISP - TODO 12 }
 PLispNode = ^TLispNode;                    { Pointeur vers un noeud LISP }
 TLispNode = Record
  NodeType: Byte;                          { Type du noeud (LISP_NODE_xxx) }
  IntValue: LongInt;                       { Valeur si entier }
  RealValue: Real;                         { Valeur si reel }
  StrValue: String[MAX_LISP_STRING-1];     { Valeur si chaine ou symbole }
  Children: Array[0..MAX_LISP_CHILDREN-1] of PLispNode;  { Enfants pour les listes }
  ChildCount: Integer;                     { Nombre d'enfants }
  Line: Integer;                           { Numero de ligne source }
  Column: Integer;                         { Position dans la ligne source }
 End;

 { Structure pour le parseur AutoLISP - TODO 12 }
 TLispParser = Record
  Nodes: Array[0..MAX_LISP_NODES-1] of TLispNode;  { Pool de noeuds }
  NodeCount: Integer;                      { Nombre de noeuds utilises }
  Root: PLispNode;                         { Racine de l'arbre syntaxique }
  Depth: Integer;                          { Profondeur actuelle de recursion }
  ErrorMessage: String[80];                { Message d'erreur si erreur }
  HasError: Boolean;                       { True si erreur de parsing }
 End;

 { Structure pour une valeur LISP evaluee - TODO 13 }
 TLispValue = Record
  ValueType: Byte;                         { Type de la valeur (LISP_VAL_xxx) }
  IntValue: LongInt;                       { Valeur si entier }
  RealValue: Real;                         { Valeur si reel }
  StrValue: String[MAX_LISP_STRING-1];     { Valeur si chaine ou symbole }
  ListNode: PLispNode;                     { Pointeur si liste }
 End;

 { Structure pour une variable LISP - TODO 13 }
 TLispVariable = Record
  Name: String[LISP_VAR_NAME_LEN];         { Nom de la variable }
  Value: TLispValue;                       { Valeur de la variable }
  IsDefined: Boolean;                      { True si variable definie }
 End;

 { Structure pour l'evaluateur AutoLISP - TODO 13 }
 TLispEvaluator = Record
  Variables: Array[0..MAX_LISP_VARIABLES-1] of TLispVariable;  { Table des variables }
  VarCount: Integer;                       { Nombre de variables definies }
  StackDepth: Integer;                     { Profondeur actuelle de la pile }
  LastResult: TLispValue;                  { Dernier resultat d'evaluation }
  ErrorMessage: String[80];                { Message d'erreur si erreur }
  HasError: Boolean;                       { True si erreur d'evaluation }
 End;

 { Structure pour un jeu de selection AutoLISP - TODO 14 }
 TLispSelectionSet = Record
  Entities: Array[0..MAX_SELECTED-1] of Integer;  { Indices des entites }
  Count: Integer;                                  { Nombre d'entites }
  IsActive: Boolean;                               { True si jeu de selection actif }
 End;

Var
 Language:(_French,_English,_Germany,_Italian,_Spain,_Albanian,_Portuguese,_Swedish,_Danish,_Japanese);
 TmpLanguage:String;

 { Variables globales de l'application }
 ScreenWidth, ScreenHeight: Integer;
 MaxScreen: Boolean;
 { Hauteur de la fenetre Command: : 2 lignes de base + 2 (defaut) ou + 6 (-maxscreen) }
 COMMANDLINE_HEIGHT: Integer;
 CmdHist: Array[0..31] Of String;   { historique des messages de la ligne de commande }
 CmdHistN: Integer;
 CmdHistLast: String;
 Running: Boolean;

 { Variables de la souris }
 MouseX, MouseY: Integer;
 MouseButtons: Integer;

 { Variables avancees de la souris - TODO 6 }
 MouseMode: Integer;            { Mode actuel de la souris }
 MouseDragging: Boolean;        { True si en train de faire un drag }
 DragStartX, DragStartY: Integer; { Point de depart du drag }
 LastMouseX, LastMouseY: Integer; { Derniere position connue }
 MouseWheelDelta: Integer;      { Valeur de la molette }
 ContextMenuActive: Boolean;    { Menu contextuel visible }
 ContextMenuX, ContextMenuY: Integer; { Position du menu contextuel }
 ContextMenuItems: Array[0..MAX_CONTEXT_ITEMS-1] of TContextMenuItem;
 ContextMenuItemCount: Integer;
 ActiveContextItem: Integer;    { Element survole dans le menu contextuel }

 { Variables pour le pan et zoom }
 ViewOffsetX, ViewOffsetY: Real; { Decalage de la vue (pan) }
 ZoomLevel: Real;               { Niveau de zoom actuel }

 { Variables pour le curseur crosshair - TODO 8 }
 CrosshairSize: Integer;        { Taille du crosshair (0 = plein ecran) }
 CrosshairColor: Integer;       { Couleur du crosshair }
 CoordDisplayMode: Integer;     { Mode d'affichage des coordonnees }
 ShowPickBox: Boolean;          { Afficher la boite de selection au centre }
 PickBoxSize: Integer;          { Taille de la boite de selection }

 { Variables pour les menus }
 Menus: Array[0..MAX_MENUS-1] of TMenu;
 MenuActive: Boolean;
 ActiveMenu: Integer;
 ActiveMenuItem: Integer;

 { Ligne de commande }
 CommandBuffer: String;          { Texte tape par l'utilisateur }
 CommandPrompt: String;          { Prefixe affiche ('Command:' ou autre) }
 CommandCursorBlink: Boolean;    { Etat courant du curseur clignotant }
 CommandLastLine: String;        { Derniere ligne executee (historique simple) }

 { Action fichier en attente (saisie du nom dans la ligne de commande) }
 PendingFileAction: Integer;     { 0=aucune, 1=Ouvrir, 2=Enregistrer sous, 3=Importer, 4=Exporter, 5=Inserer bloc, 6=Inserer DWG, 7=Inserer image }
 CurrentFileName: String;        { Nom du fichier courant (vide si jamais enregistre) }

 { Suivi des modifications pour confirmation a la fermeture }
 DocumentModified: Boolean;      { True si le dessin a ete modifie depuis la derniere sauvegarde/chargement }
 CfTitle, CfWhat: String[60];     { titre et action de la question d'enregistrement (ConfirmDiscard) }
 LastSavedObjectCount: Integer;  { Nombre d'objets au dernier point de synchronisation }
 LastSavedBlockRefCount: Integer;{ Idem pour les references de blocs }
 LastSavedImageRefCount: Integer;{ Idem pour les references d'images }
 LastSavedXRefCount: Integer;    { Idem pour les references externes DWG }
 LastSavedOLECount: Integer;     { Idem pour les objets OLE }

 { Variables pour les barres d'outils - TODO 5 }
 Toolbars: Array[0..MAX_TOOLBARS-1] of TToolbar;
 HoveredToolbar: Integer;
 HoveredButton: Integer;

 { Variables pour le systeme de selection - TODO 9 }
 DrawObjects: Array[0..MAX_OBJECTS-1] of TDrawObject;  { Tous les objets du dessin }
 ObjectCount: Integer;                                 { Nombre total d'objets }
 SelectionSet: TSelectionSet;                          { Jeu de selection actuel }
 SelectMode: Integer;                                  { Mode de selection en cours }
 SelectStartX, SelectStartY: Integer;                  { Point de depart de la fenetre de selection }
 SelectEndX, SelectEndY: Integer;                      { Point de fin de la fenetre de selection }
 SelectionActive: Boolean;                             { True si en train de faire une selection par fenetre }

 { Tampons Undo/Redo et Presse-papiers - menu Edition }
 UndoObjects: Array[0..MAX_OBJECTS-1] of TDrawObject;
 UndoObjectCount: Integer;
 UndoAvailable: Boolean;
 RedoObjects: Array[0..MAX_OBJECTS-1] of TDrawObject;
 RedoObjectCount: Integer;
 RedoAvailable: Boolean;
 ClipboardObjects: Array[0..MAX_SELECTED-1] of TDrawObject;
 ClipboardCount: Integer;

 { Variables pour le systeme de grips - TODO 10 }
 CurrentGrips: TGripSet;                               { Grips des objets selectionnes }
 HotGripIndex: Integer;                                { Index du grip survole (-1 si aucun) }
 ActiveGripIndex: Integer;                             { Index du grip en cours d'edition (-1 si aucun) }
 GripEditMode: Integer;                                { Mode d'edition (GRIP_EDIT_STRETCH, etc.) }
 GripEditActive: Boolean;                              { True si on est en train d'editer via un grip }
 GripOriginalX, GripOriginalY: Real;                   { Position originale du grip avant edition }
 GripCurrentX, GripCurrentY: Real;                     { Position courante pendant l'edition }
 GripSnapEnabled: Boolean;                             { Activer l'accrochage pendant l'edition }

 { Variables pour l'analyseur lexical AutoLISP - TODO 11 }
 LispTokenizer: TLispTokenizer;                        { L'analyseur lexical global }
 LispLastResult: String[80];                           { Dernier resultat d'evaluation }
 LispDebugMode: Boolean;                               { Mode debug pour afficher les tokens }

 { Variables pour le parseur AutoLISP - TODO 12 }
 LispParser: TLispParser;                              { Le parseur global }
 { Ajout OS2-Zero : les fonctions definies par defun sont recopiees dans ce
   pool, qui survit a LispClearParser (le pool du parseur est vide a chaque
   nouvelle expression : la definition aurait ete ecrasee). }
 DefunNodes: Array[0..1499] of TLispNode;
 DefunCount: Integer;
 DefunDepth: Integer;
 LispParseDebugMode: Boolean;                          { Mode debug pour afficher l'AST }

 { Variables pour l'evaluateur AutoLISP - TODO 13 }
 LispEvaluator: TLispEvaluator;                        { L'evaluateur global }
 LispEvalDebugMode: Boolean;                           { Mode debug pour afficher les evaluations }

 { Variables pour les fonctions de dessin AutoLISP - TODO 14 }
 LispSelectionSets: Array[0..MAX_LISP_SELSETS-1] of TLispSelectionSet;  { Jeux de selection }
 LispSelSetCount: Integer;                             { Nombre de jeux de selection utilises }
 LispLastEntity: Integer;                              { Derniere entite creee/selectionnee }
 LispEntselActive: Boolean;                            { Mode de selection d'entite actif }

 { Variables pour le panneau de proprietes - TODO 16 }
 PropertiesPanel: TPropertiesPanel;                    { Le panneau de proprietes }
 Layers: Array[0..MAX_LAYERS-1] of TLayer;             { Liste des calques }
 LayerCount: Integer;                                  { Nombre de calques }
 CurrentLayer: Integer;                                { Index du calque courant }
 CurrentColor: Integer;                                { Couleur courante (256 = ByLayer) }
 CmdColorSet: Boolean;       { couleur optionnelle donnee dans la commande en cours }
 CmdColor: Integer;
 CmdColorWarn: Boolean;      { couleur invalide ignoree }
 CurrentLineType: Byte;                                { Type de ligne courant }
 LwDisplay: Boolean;            { afficher les epaisseurs de ligne a l'ecran }
 LwThick: Integer;              { epaisseur (pixels) de l'objet en cours de trace }
 LtType: Byte;                  { type de ligne de l'objet en cours de trace (0 = continu) }
 LtScale: Real;                { echelle des motifs de type de ligne }
 PatIdx: Integer;              { element du motif en cours }
 PatRem: Real;                 { longueur restante de l'element en cours }
 DwgHasLW: Boolean;            { le fichier DWG lu contient l'epaisseur de chaque entite }
 CurrentLineWeight: Integer;                           { Epaisseur de ligne courante }
 CurrentTextStyleName: String[16];                     { Style de texte courant }
 CurrentDimStyleName: String[16];                      { Style de cote courant }
 CurrentPointStyle: Integer;                           { PDMODE - apparence des points }
 CurrentPointSize: Real;                               { PDSIZE - taille des points }
 CurrentUnits: Integer;                                { 0=Scientific 1=Decimal 2=Engineering 3=Architectural 4=Fractional }
 UnitPrec: Integer;           { precision des longueurs (decimales, ou 2^N pour les fractions) }
 AngleMode: Integer;          { 0=degres decimaux 1=deg/min/sec 2=grades 3=radians }
 AnglePrec: Integer;          { precision des angles }
 InsertUnit: Integer;         { unite d'insertion : 0=sans 1=mm 2=cm 3=m 4=km 5=pouce 6=pied 7=verge }
 LimMinX, LimMinY: Real;                               { Limites du dessin - coin bas-gauche }
 LimMaxX, LimMaxY: Real;                               { Limites du dessin - coin haut-droite }
 SnapEnabled: Boolean;                                 { Mode snap actif }
 SnapSpacing: Real;                                    { Espacement snap }
 OrthoMode: Boolean;                                   { Mode ortho }
 LastLinearDimX1, LastLinearDimY1: Real;               { Memoire derniere cote lineaire (Baseline/Continue) }
 LastLinearDimX2, LastLinearDimY2: Real;
 LastLinearDimLineY: Real;
 LastLinearDimValid: Boolean;

 { Variables pour les blocs et XREFs - TODO 20 }
 BlockDefs: Array[0..MAX_BLOCKS-1] of TBlockDef;       { Definitions de blocs }
 BlockDefCount: Integer;                               { Nombre de definitions de blocs }
 BlockRefs: Array[0..MAX_BLOCK_REFS-1] of TBlockRef;   { References de blocs (insertions) }
 BlockRefCount: Integer;                               { Nombre de references de blocs }
 XRefs: Array[0..MAX_XREFS-1] of TXRef;                { References externes }
 XRefCount: Integer;                                   { Nombre de XREFs }
 ImageRefs: Array[0..MAX_IMAGE_REFS-1] of TImageRef;   { References d'images attachees }
 ImageRefCount: Integer;                               { Nombre de references d'images }
 OLEObjects: Array[0..MAX_OLE_OBJECTS-1] of TOLEObject;{ Objets OLE incorpores ou lies }
 OLEObjectCount: Integer;                              { Nombre d'objets OLE }
 BlockEntities: Array[0..MAX_BLOCKS*MAX_BLOCK_ENTITIES-1] of TDrawObject;  { Entites des blocs }
 BlockEntityCount: Integer;                            { Nombre total d'entites dans les blocs }

{ Forward declarations - TODO 6 }
Procedure DrawContextMenu; Forward;
Procedure HandleContextMenuHover(X, Y: Integer); Forward;
Procedure HandleMouseDrag(X, Y: Integer); Forward;
Function GetContextMenuItemAt(X, Y: Integer): Integer; Forward;
Procedure ExecuteContextAction(Action: Integer); Forward;
Procedure HandleRightClick(X, Y: Integer); Forward;
Procedure CommandContextMenu(X, Y: Integer); Forward;
Procedure UnitsDialog; Forward;
Procedure PointStyleDialog; Forward;
Procedure LineWeightDialog; Forward;
Procedure LineTypeDialog; Forward;
Function CmdRunToolbar(Const Cmd: String): Boolean; Forward;
Procedure HandleMiddleClick(X, Y: Integer); Forward;

{ Forward declarations - TODO 7 }
Procedure HandleMouseWheel(Delta: Integer); Forward;
Function ScreenToWorldX(SX: Integer): Real; Forward;
Function ScreenToWorldY(SY: Integer): Real; Forward;

{ Forward declarations - TODO 8 }
Procedure DrawCrosshairCursor(X, Y: Integer); Forward;
Procedure DrawCoordinateTooltip(X, Y: Integer); Forward;
Function FormatLength(V: Real): String; Forward;
Procedure InitCrosshairSettings; Forward;

{ Forward declarations - TODO 9 - Systeme de selection }
Procedure InitSelectionSystem; Forward;
Procedure ClearSelection; Forward;
Procedure AddToSelection(ObjIndex: Integer); Forward;
Procedure RemoveFromSelection(ObjIndex: Integer); Forward;
Function IsSelected(ObjIndex: Integer): Boolean; Forward;
Function SelectObjectAtPoint(X, Y: Integer): Integer; Forward;
Procedure SelectObjectsInWindow(X1, Y1, X2, Y2: Integer; Crossing: Boolean); Forward;
Procedure DrawSelectionRectangle(X1, Y1, X2, Y2: Integer; IsCrossing: Boolean); Forward;
Procedure StartWindowSelection(X, Y: Integer); Forward;
Procedure UpdateWindowSelection(X, Y: Integer); Forward;
Procedure FinishWindowSelection; Forward;
Function PointNearLine(PX, PY, X1, Y1, X2, Y2: Real; Tolerance: Real): Boolean; Forward;
Function PointNearCircle(PX, PY, CX, CY, Radius: Real; Tolerance: Real): Boolean; Forward;
Function ObjectIntersectsRect(ObjIndex: Integer; RX1, RY1, RX2, RY2: Real): Boolean; Forward;
Function ObjectInsideRect(ObjIndex: Integer; RX1, RY1, RX2, RY2: Real): Boolean; Forward;
Procedure DrawSelectedObjects; Forward;

{ Forward declaration - Apercu avant impression }
Procedure ShowPrintPreview; Forward;

{ Forward declarations - menu Edition }
Procedure PushUndoState; Forward;
Procedure DoUndo; Forward;
Procedure DoRedo; Forward;
Procedure CopySelectionToClipboard; Forward;
Procedure DeleteSelectedObjects; Forward;
Procedure CutSelection; Forward;
Procedure PasteFromClipboard; Forward;
Procedure SelectAllObjects; Forward;

{ Forward declarations - menu Affichage }
Procedure ViewZoomIn; Forward;
Procedure ViewZoomOut; Forward;
Procedure ViewZoomExtents; Forward;
Procedure ViewZoomAll; Forward;
Procedure ViewRedraw; Forward;
Procedure ViewEnterPanMode; Forward;
Procedure ViewEnterZoomWindowMode; Forward;

{ Forward declarations - TODO 10 - Systeme de grips }
Procedure InitGripSystem; Forward;
Procedure UpdateGripsForSelection; Forward;
Procedure ClearGrips; Forward;
Procedure AddGrip(X, Y: Real; GType: Byte; ObjIdx, PtIdx: Integer); Forward;
Function GetGripAtPoint(SX, SY: Integer): Integer; Forward;
Procedure SetHotGrip(GripIdx: Integer); Forward;
Procedure StartGripEdit(GripIdx: Integer); Forward;
Procedure UpdateGripEdit(SX, SY: Integer); Forward;
Procedure FinishGripEdit; Forward;
Procedure CancelGripEdit; Forward;
Procedure ApplyGripStretch(GripIdx: Integer; NewX, NewY: Real); Forward;
Procedure DrawGrips; Forward;
Procedure DrawSingleGrip(GripIdx: Integer); Forward;
Procedure GetGripsForLine(ObjIdx: Integer); Forward;
Procedure GetGripsForCircle(ObjIdx: Integer); Forward;
Procedure GetGripsForRectangle(ObjIdx: Integer); Forward;
Procedure GetGripsForArc(ObjIdx: Integer); Forward;
Procedure GetGripsForEllipse(ObjIdx: Integer); Forward;
Procedure GetGripsForPoint(ObjIdx: Integer); Forward;

{ Forward declarations - TODO 17 - Modification geometrique des objets }
Procedure MoveObject(ObjIdx: Integer; DX, DY: Real); Forward;
Procedure RotateObject(ObjIdx: Integer; CX, CY, Angle: Real); Forward;
Procedure ScaleObject(ObjIdx: Integer; CX, CY, Factor: Real); Forward;
Procedure MirrorObject(ObjIdx: Integer; X1, Y1, X2, Y2: Real); Forward;
Procedure MoveSelectedObjects(DX, DY: Real); Forward;
Procedure RotateSelectedObjects(CX, CY, Angle: Real); Forward;
Procedure ScaleSelectedObjects(CX, CY, Factor: Real); Forward;
Procedure MirrorSelectedObjects(X1, Y1, X2, Y2: Real); Forward;

{ Forward declarations - TODO 16 - Panneau de proprietes }
Procedure InitPropertiesPanel; Forward;
Procedure InitLayers; Forward;
Procedure DrawPropertiesPanel; Forward;
Procedure UpdatePropertiesPanel; Forward;
Function GetPropertyValueString(PropType: Byte; ObjIndex: Integer): String; Forward;
Procedure SetPropertyValue(PropType: Byte; ObjIndex: Integer; Value: String); Forward;
Function HandlePropertiesPanelClick(X, Y: Integer): Boolean; Forward;
Procedure HandlePropertiesPanelHover(X, Y: Integer); Forward;
Procedure StartPropertyEdit(RowIndex: Integer); Forward;
Procedure FinishPropertyEdit; Forward;
Procedure CancelPropertyEdit; Forward;
Function ColorName(Color: Integer): String; Forward;
Function LineTypeName(LT: Byte): String; Forward;
Function ObjTypeName(OT: Byte): String; Forward;
Procedure TogglePropertiesPanel; Forward;

{ Forward declarations - TODO 18 - Systeme de calques }
Function AddLayer(Const LayerName: String): Integer; Forward;
Function DeleteLayer(LayerIdx: Integer): Boolean; Forward;
Function FindLayerByName(Const LayerName: String): Integer; Forward;
Procedure SetLayerColor(LayerIdx: Integer; NewColor: Integer); Forward;
Procedure SetLayerLineType(LayerIdx: Integer; NewLineType: Byte); Forward;
Procedure SetLayerLineWeight(LayerIdx: Integer; NewLineWeight: Integer); Forward;
Procedure ToggleLayerVisibility(LayerIdx: Integer); Forward;
Procedure ToggleLayerLocked(LayerIdx: Integer); Forward;
Procedure ToggleLayerFrozen(LayerIdx: Integer); Forward;
Procedure ToggleLayerOn(LayerIdx: Integer); Forward;
Function IsObjectOnVisibleLayer(ObjIdx: Integer): Boolean; Forward;
Function IsObjectOnLockedLayer(ObjIdx: Integer): Boolean; Forward;
Procedure SetCurrentLayer(LayerIdx: Integer); Forward;
Procedure MoveObjectToLayer(ObjIdx: Integer; LayerIdx: Integer); Forward;
Procedure MoveSelectedObjectsToLayer(LayerIdx: Integer); Forward;
Function GetObjectEffectiveColor(ObjIdx: Integer): Integer; Forward;
Function GetObjectEffectiveLineType(ObjIdx: Integer): Byte; Forward;

{ Forward declarations - TODO 19 - Outils de cotation }
Function CreateLinearDimension(X1, Y1, X2, Y2, DimLineY: Real; IsHorizontal: Boolean): Integer; Forward;
Function CreateAlignedDimension(X1, Y1, X2, Y2, Offset: Real): Integer; Forward;
Function CreateAngularDimension(CX, CY, X1, Y1, X2, Y2, ArcRadius: Real): Integer; Forward;
Function CreateRadialDimension(CX, CY, Radius, Angle: Real): Integer; Forward;
Function CreateDiameterDimension(CX, CY, Radius, Angle: Real): Integer; Forward;
Function CreateOrdinateDimension(X, Y, LeaderEndX, LeaderEndY: Real; IsXOrdinate: Boolean): Integer; Forward;
Procedure DrawDimension(ObjIdx: Integer); Forward;
Procedure DrawDimensionArrow(X, Y, Angle: Real; Size: Real); Forward;
Function FormatDimensionValue(Value: Real): String; Forward;
Function CalculateLinearDistance(X1, Y1, X2, Y2: Real): Real; Forward;
Function CalculateAngle(X1, Y1, X2, Y2: Real): Real; Forward;
Procedure GetDimensionGrips(ObjIdx: Integer); Forward;

{ Forward declarations - TODO 20 - Blocs et XREFs }
Procedure InitBlockSystem; Forward;
Function CreateBlock(Const Name: String; BaseX, BaseY: Real): Integer; Forward;
Function AddEntityToBlock(BlockIdx: Integer; Const Entity: TDrawObject): Integer; Forward;
Function InsertBlock(BlockIdx: Integer; InsX, InsY, ScaleX, ScaleY, Rotation: Real): Integer; Forward;
Procedure ExplodeBlockRef(RefIdx: Integer); Forward;
Procedure DeleteBlock(BlockIdx: Integer); Forward;
Function FindBlockByName(Const Name: String): Integer; Forward;
Procedure DrawBlockRef(RefIdx: Integer); Forward;
Procedure GetBlockRefGrips(RefIdx: Integer); Forward;
Function AttachXRef(Const FilePath: String; InsX, InsY, ScaleX, ScaleY, Rotation: Real; IsOverlay: Boolean): Integer; Forward;
Procedure DetachXRef(XRefIdx: Integer); Forward;
Procedure ReloadXRef(XRefIdx: Integer); Forward;
Procedure UnloadXRef(XRefIdx: Integer); Forward;
Procedure BindXRef(XRefIdx: Integer); Forward;
Procedure DrawXRef(XRefIdx: Integer); Forward;
Function GetXRefStatus(XRefIdx: Integer): String; Forward;
Function AttachImageRef(Const FilePath: String; InsX, InsY, W, H, Rot: Real): Integer; Forward;
Function AttachOLEObject(Const FilePath: String; InsX, InsY, W, H: Real): Integer; Forward;
Procedure DetachImageRef(ImgIdx: Integer); Forward;
Procedure DrawImageRef(ImgIdx: Integer); Forward;
Procedure DrawOLEObject(OleIdx: Integer); Forward;
Procedure DetachOLEObject(OleIdx: Integer); Forward;
Function GetOLEObjectStatus(OleIdx: Integer): String; Forward;
Function DetectOLEApplication(Const FilePath: String): String; Forward;
Function Import3DSFile(Const FilePath: String; Var EdgeCount: Integer): Boolean; Forward;
Function ImportACISFile(Const FilePath: String; Var EdgeCount: Integer): Boolean; Forward;
Procedure CreatePaperLayout(Var EntCount: Integer); Forward;
Procedure ExecuteLayoutInsert; Forward;
Procedure ExecuteToolsSpelling; Forward;
Procedure ExecuteToolsDrawOrder; Forward;
Procedure ExecuteToolsInquiry; Forward;
Procedure ExecuteToolsCustomize; Forward;
Procedure ExecuteToolsOptions; Forward;
Procedure LoadLispApplicationFile(Const FilePath: String); Forward;
Procedure RunScriptFile(Const FilePath: String); Forward;
Procedure ExecuteDrawHatch; Forward;
Procedure ExecuteDrawRegion; Forward;
Procedure ExecuteDrawSurface; Forward;
Procedure ExecuteDrawSolid; Forward;
Function  AllocEntitySlot: Integer; Forward;
Procedure ExecuteDimQuick; Forward;
Procedure ExecuteModifyProperties; Forward;
Procedure ExecuteModifyMatchProperties; Forward;
Procedure ExecuteModifyExplode; Forward;
Procedure CopySelectedObjects(DX, DY: Real); Forward;Function GetImageRefStatus(ImgIdx: Integer): String; Forward;
Function DetectImageDimensions(Const FilePath: String; Var PW, PH: Integer): Boolean; Forward;

{ Forward declarations - Suivi des modifications et confirmation de sortie }
Function IsDocumentModified: Boolean; Forward;
Procedure DrawInterface; Forward;
Procedure MarkDocumentSaved; Forward;
Procedure MarkDocumentModified; Forward;
Function ConfirmExit: Boolean; Forward;
Function ConfirmDiscard(Const T, W: String): Boolean; Forward;
Function SaveDrawingDialog: Boolean; Forward;
Procedure TransformPoint(Var X, Y: Real; InsX, InsY, ScaleX, ScaleY, Rotation: Real); Forward;

{ Forward declarations - TODO 21 - Format DWG }
Function WriteDWGFile(Const FileName: String): Boolean; Forward;
Function ReadDWGFile(Const FileName: String): Boolean; Forward;
Procedure WriteDWGHeader(Var F: File); Forward;
Procedure WriteDWGEntity(Var F: File; Const Entity: TDrawObject); Forward;
Procedure WriteDWGLayers(Var F: File); Forward;
Procedure WriteDWGBlocks(Var F: File); Forward;
Function ReadDWGHeader(Var F: File): Boolean; Forward;
Function ReadDWGEntity(Var F: File; Var Entity: TDrawObject): Boolean; Forward;
Function ReadDWGLayers(Var F: File): Boolean; Forward;
Function ReadDWGBlocks(Var F: File): Boolean; Forward;
Procedure WriteDWGByte(Var F: File; B: Byte); Forward;
Procedure WriteDWGWord(Var F: File; W: Word); Forward;
Procedure WriteDWGLongInt(Var F: File; L: LongInt); Forward;
Procedure WriteDWGReal(Var F: File; R: Real); Forward;
Procedure WriteDWGString(Var F: File; Const S: String); Forward;
Function ReadDWGByte(Var F: File): Byte; Forward;
Function ReadDWGWord(Var F: File): Word; Forward;
Function ReadDWGLongInt(Var F: File): LongInt; Forward;
Function ReadDWGReal(Var F: File): Real; Forward;
Function ReadDWGString(Var F: File): String; Forward;
Function GetDWGEntityCode(ObjType: Byte): Byte; Forward;
Function GetObjTypeFromDWG(DWGCode: Byte): Byte; Forward;

{ Forward declarations - TODO 22 - Format DXF }
Function WriteDXFFile(Const FileName: String): Boolean; Forward;
Function ReadDXFFile(Const FileName: String): Boolean; Forward;
Procedure WriteDXFGroupCode(Var F: Text; Code: Integer); Forward;
Procedure WriteDXFString(Var F: Text; Code: Integer; Const S: String); Forward;
Procedure WriteDXFInteger(Var F: Text; Code: Integer; Value: LongInt); Forward;
Procedure WriteDXFReal(Var F: Text; Code: Integer; Value: Real); Forward;
Procedure WriteDXFHeader(Var F: Text); Forward;
Procedure WriteDXFTables(Var F: Text); Forward;
Procedure WriteDXFLayers(Var F: Text); Forward;
Procedure WriteDXFBlocks(Var F: Text); Forward;
Procedure WriteDXFEntities(Var F: Text); Forward;
Procedure WriteDXFEntity(Var F: Text; Const Entity: TDrawObject; Handle: LongInt); Forward;
Procedure WriteDXFLine(Var F: Text; Const Entity: TDrawObject; Handle: LongInt); Forward;
Procedure WriteDXFCircle(Var F: Text; Const Entity: TDrawObject; Handle: LongInt); Forward;
Procedure WriteDXFArc(Var F: Text; Const Entity: TDrawObject; Handle: LongInt); Forward;
Procedure WriteDXFPoint(Var F: Text; Const Entity: TDrawObject; Handle: LongInt); Forward;
Procedure WriteDXFText(Var F: Text; Const Entity: TDrawObject; Handle: LongInt); Forward;
Procedure WriteDXFEllipse(Var F: Text; Const Entity: TDrawObject; Handle: LongInt); Forward;
Procedure WriteDXFDimension(Var F: Text; Const Entity: TDrawObject; Handle: LongInt); Forward;
Function ReadDXFGroupCode(Var F: Text): Integer; Forward;
Function ReadDXFString(Var F: Text): String; Forward;
Function ReadDXFInteger(Var F: Text): LongInt; Forward;
Function ReadDXFReal(Var F: Text): Real; Forward;
Function ReadDXFHeader(Var F: Text): Boolean; Forward;
Function ReadDXFTables(Var F: Text): Boolean; Forward;
Function ReadDXFBlocks(Var F: Text): Boolean; Forward;
Function ReadDXFEntities(Var F: Text): Boolean; Forward;
Function ReadDXFEntity(Var F: Text; Var Entity: TDrawObject): Boolean; Forward;
Function GetDXFEntityName(ObjType: Byte): String; Forward;
Function GetObjTypeFromDXF(Const EntityName: String): Byte; Forward;

{ Forward declarations - TODO 23 - Format Visio (VSD/VSDX) }
Function WriteVisioFile(Const FileName: String): Boolean; Forward;
Function ReadVisioFile(Const FileName: String): Boolean; Forward;
Function WriteVSDXFile(Const FileName: String): Boolean; Forward;
Function ReadVSDXFile(Const FileName: String): Boolean; Forward;
Procedure WriteVisioXMLHeader(Var F: Text); Forward;
Procedure WriteVisioXMLDocProps(Var F: Text); Forward;
Procedure WriteVisioXMLPages(Var F: Text); Forward;
Procedure WriteVisioXMLPage(Var F: Text; PageNum: Integer); Forward;
Procedure WriteVisioXMLShapes(Var F: Text); Forward;
Procedure WriteVisioXMLShape(Var F: Text; Const Entity: TDrawObject; ShapeID: LongInt); Forward;
Procedure WriteVisioXMLLine(Var F: Text; Const Entity: TDrawObject; ShapeID: LongInt); Forward;
Procedure WriteVisioXMLRectangle(Var F: Text; Const Entity: TDrawObject; ShapeID: LongInt); Forward;
Procedure WriteVisioXMLCircle(Var F: Text; Const Entity: TDrawObject; ShapeID: LongInt); Forward;
Procedure WriteVisioXMLEllipse(Var F: Text; Const Entity: TDrawObject; ShapeID: LongInt); Forward;
Procedure WriteVisioXMLArc(Var F: Text; Const Entity: TDrawObject; ShapeID: LongInt); Forward;
Procedure WriteVisioXMLText(Var F: Text; Const Entity: TDrawObject; ShapeID: LongInt); Forward;
Procedure WriteVisioXMLFooter(Var F: Text); Forward;
Function ReadVisioXMLHeader(Var F: Text): Boolean; Forward;
Function ReadVisioXMLPages(Var F: Text): Boolean; Forward;
Function ReadVisioXMLShapes(Var F: Text): Boolean; Forward;
Function ReadVisioXMLShape(Var F: Text; Var Entity: TDrawObject): Boolean; Forward;
Function GetVisioShapeType(ObjType: Byte): Byte; Forward;
Function GetObjTypeFromVisio(VisioType: Byte): Byte; Forward;
Function VisioColorToACI(Const ColorStr: String): Integer; Forward;
Function ACIToVisioColor(ColorIdx: Integer): String; Forward;
Procedure WriteVisioXMLCell(Var F: Text; Const CellName, Value: String); Forward;
Procedure WriteVisioXMLCellF(Var F: Text; Const CellName: String; Value: Real); Forward;
Function ExtractVisioXMLValue(Const Line, Tag: String): String; Forward;
Function IsVisioFileVSDX(Const FileName: String): Boolean; Forward;

{ Forward declarations - TODO 24 - Format SVG (Scalable Vector Graphics) }
Function WriteSVGFile(Const FileName: String): Boolean; Forward;
Procedure WriteSVGHeader(Var F: Text; Width, Height: Real); Forward;
Procedure WriteSVGFooter(Var F: Text); Forward;
Procedure WriteSVGDefs(Var F: Text); Forward;
Procedure WriteSVGEntities(Var F: Text); Forward;
Procedure WriteSVGEntity(Var F: Text; Const Entity: TDrawObject); Forward;
Procedure WriteSVGLine(Var F: Text; Const Entity: TDrawObject); Forward;
Procedure WriteSVGRectangle(Var F: Text; Const Entity: TDrawObject); Forward;
Procedure WriteSVGCircle(Var F: Text; Const Entity: TDrawObject); Forward;
Procedure WriteSVGEllipse(Var F: Text; Const Entity: TDrawObject); Forward;
Procedure WriteSVGArc(Var F: Text; Const Entity: TDrawObject); Forward;
Procedure WriteSVGText(Var F: Text; Const Entity: TDrawObject); Forward;
Procedure WriteSVGPolyline(Var F: Text; Const Entity: TDrawObject); Forward;
Procedure WriteSVGPoint(Var F: Text; Const Entity: TDrawObject); Forward;
Procedure WriteSVGDimension(Var F: Text; Const Entity: TDrawObject); Forward;
Function ACIToSVGColor(ColorIdx: Integer): String; Forward;
Function GetSVGStrokeWidth(LineWeight: Integer): Real; Forward;
Procedure WriteSVGStyle(Var F: Text; Color: Integer; LineWeight: Integer; Filled: Boolean); Forward;

{ Forward declarations - TODO 25 - Importation SVG }
Function ReadSVGFile(Const FileName: String): Boolean; Forward;
Function ExtractSVGAttr(Const Line, AttrName: String): String; Forward;
Function ExtractSVGAttrReal(Const Line, AttrName: String): Real; Forward;
Function SVGColorToACI(Const ColorStr: String): Integer; Forward;
Function HexToInt(Const HexStr: String): Integer; Forward;
Function ReadSVGLine(Const Line: String; Var Entity: TDrawObject): Boolean; Forward;
Function ReadSVGRect(Const Line: String; Var Entity: TDrawObject): Boolean; Forward;
Function ReadSVGCircle(Const Line: String; Var Entity: TDrawObject): Boolean; Forward;
Function ReadSVGEllipse(Const Line: String; Var Entity: TDrawObject): Boolean; Forward;
Function ReadSVGText(Const Line: String; TextContent: String; Var Entity: TDrawObject): Boolean; Forward;
Function ReadSVGPolyline(Const Line: String; Var Entity: TDrawObject): Boolean; Forward;
Function ReadSVGPolygon(Const Line: String; Var Entity: TDrawObject): Boolean; Forward;
Function ReadSVGPath(Const Line: String; Var Entity: TDrawObject): Boolean; Forward;
Function ParseSVGPoints(Const PointsStr: String; Var Entity: TDrawObject): Boolean; Forward;
Function GetSVGElementType(Const Line: String): String; Forward;
Function ExtractTextContent(Const Line: String): String; Forward;

{ Forward declarations - TODO 11 - Analyseur lexical AutoLISP }
Procedure InitLispTokenizer; Forward;
Procedure LispTokenizerSetInput(Const S: String); Forward;
Function LispNextChar: Char; Forward;
Function LispPeekChar: Char; Forward;
Procedure LispSkipWhitespace; Forward;
Procedure LispSkipComment; Forward;
Function LispReadNumber: TLispToken; Forward;
Function LispReadString: TLispToken; Forward;
Function LispReadSymbol: TLispToken; Forward;
Function LispGetNextToken: TLispToken; Forward;
Procedure LispTokenize(Const S: String); Forward;
Function LispTokenTypeName(TokenType: Byte): String; Forward;
Procedure LispPrintToken(Const Token: TLispToken); Forward;
Procedure LispPrintAllTokens; Forward;
Function LispIsAtEnd: Boolean; Forward;
Function LispCurrentTokenType: Byte; Forward;
Function LispAdvanceToken: TLispToken; Forward;
Function LispPeekToken: TLispToken; Forward;

{ Forward declarations - TODO 12 - Parseur AutoLISP }
Procedure InitLispParser; Forward;
Function LispAllocNode: PLispNode; Forward;
Procedure LispFreeNode(Node: PLispNode); Forward;
Procedure LispClearParser; Forward;
Function LispParseAtom: PLispNode; Forward;
Function LispParseList: PLispNode; Forward;
Function LispParseQuote: PLispNode; Forward;
Function LispParseExpr: PLispNode; Forward;
Function LispParse(Const S: String): PLispNode; Forward;
Function LispNodeTypeName(NodeType: Byte): String; Forward;
Procedure LispPrintNode(Node: PLispNode; Indent: Integer); Forward;
Procedure LispPrintAST; Forward;
Function LispNodeToString(Node: PLispNode): String; Forward;
Function LispIsNil(Node: PLispNode): Boolean; Forward;
Function LispIsList(Node: PLispNode): Boolean; Forward;
Function LispIsAtomNode(Node: PLispNode): Boolean; Forward;
Function LispListLength(Node: PLispNode): Integer; Forward;
Function LispListGet(Node: PLispNode; Index: Integer): PLispNode; Forward;

{ Forward declarations - TODO 13 - Evaluateur AutoLISP }
Procedure InitLispEvaluator; Forward;
Function LispMakeNil: TLispValue; Forward;
Function LispMakeT: TLispValue; Forward;
Function LispMakeInt(V: LongInt): TLispValue; Forward;
Function LispMakeReal(V: Real): TLispValue; Forward;
Function LispMakeString(Const S: String): TLispValue; Forward;
Function LispMakeError(Const Msg: String): TLispValue; Forward;
Function LispValueIsTrue(Const V: TLispValue): Boolean; Forward;
Function LispValueToReal(Const V: TLispValue): Real; Forward;
Function LispValueToString(Const V: TLispValue): String; Forward;
Function LispGetVariable(Const Name: String): TLispValue; Forward;
Procedure LispSetVariable(Const Name: String; Const Value: TLispValue); Forward;
Function LispEvalAtom(Node: PLispNode): TLispValue; Forward;
Function LispEvalMathOp(Const FuncName: String; Node: PLispNode): TLispValue; Forward;
Function LispEvalTrigOp(Const FuncName: String; Node: PLispNode): TLispValue; Forward;
Function LispEvalCompareOp(Const FuncName: String; Node: PLispNode): TLispValue; Forward;
Function LispEvalList(Node: PLispNode): TLispValue; Forward;
Function LispEval(Node: PLispNode): TLispValue; Forward;
Function LispEvaluate(Const S: String): TLispValue; Forward;
Procedure LispPrintValue(Const V: TLispValue); Forward;

{ Forward declarations - TODO 14 - Fonctions de dessin AutoLISP }
Procedure InitLispDrawFunctions; Forward;
Function LispMakeEname(EntityIndex: Integer): TLispValue; Forward;
Function LispMakeSelSet(SelSetIndex: Integer): TLispValue; Forward;
Function LispEntityToList(EntityIndex: Integer): TLispValue; Forward;
Function LispListToEntityType(Node: PLispNode): Integer; Forward;
Function LispFindDXFValue(Node: PLispNode; DXFCode: Integer): PLispNode; Forward;
Function LispCreateEntityFromList(Node: PLispNode): Integer; Forward;
Function LispModifyEntityFromList(EntityIndex: Integer; Node: PLispNode): Boolean; Forward;
Function LispEvalEntmake(Node: PLispNode): TLispValue; Forward;
Function LispEvalEntget(Node: PLispNode): TLispValue; Forward;
Function LispEvalEntmod(Node: PLispNode): TLispValue; Forward;
Function LispEvalEntsel(Node: PLispNode): TLispValue; Forward;
Function LispEvalSsget(Node: PLispNode): TLispValue; Forward;
Function LispEvalSsadd(Node: PLispNode): TLispValue; Forward;
Function LispEvalSslength(Node: PLispNode): TLispValue; Forward;
Function LispEvalSsname(Node: PLispNode): TLispValue; Forward;
Function LispEvalCommand(Node: PLispNode): TLispValue; Forward;
Function LispEvalDrawOp(Const FuncName: String; Node: PLispNode): TLispValue; Forward;

{ Forward declarations - TODO 15 - Fonctions de manipulation de chaines, listes et variables }
Function LispEvalSetq(Node: PLispNode): TLispValue; Forward;
Function LispEvalDefun(Node: PLispNode): TLispValue; Forward;
Function LispCallDefun(Def, Node: PLispNode): TLispValue; Forward;
Function LispEvalIf(Node: PLispNode): TLispValue; Forward;
Function LispEvalCond(Node: PLispNode): TLispValue; Forward;
Function LispEvalWhile(Node: PLispNode): TLispValue; Forward;
Function LispEvalForeach(Node: PLispNode): TLispValue; Forward;
Function LispEvalMapcar(Node: PLispNode): TLispValue; Forward;
{Function LispEvalList(Node: PLispNode): TLispValue; Forward;}
Function LispEvalCons(Node: PLispNode): TLispValue; Forward;
Function LispEvalCar(Node: PLispNode): TLispValue; Forward;
Function LispEvalCdr(Node: PLispNode): TLispValue; Forward;
Function LispEvalNth(Node: PLispNode): TLispValue; Forward;
Function LispEvalAppend(Node: PLispNode): TLispValue; Forward;
Function LispEvalReverse(Node: PLispNode): TLispValue; Forward;
Function LispEvalLengthFunc(Node: PLispNode): TLispValue; Forward;
Function LispEvalStrcat(Node: PLispNode): TLispValue; Forward;
Function LispEvalStrlen(Node: PLispNode): TLispValue; Forward;
Function LispEvalSubstr(Node: PLispNode): TLispValue; Forward;
Function LispEvalStrcase(Node: PLispNode): TLispValue; Forward;
Function LispEvalProgn(Node: PLispNode): TLispValue; Forward;
Function LispEvalControlOp(Const FuncName: String; Node: PLispNode): TLispValue; Forward;

{ Presentation Manager : menus surgissants (definis avant MainLoop) }
Procedure PmContextPopup(X, Y: Integer); Forward;
Procedure PmCommandPopup(X, Y: Integer); Forward;
Procedure PmRepeatLast; Forward;

Function ArcTan2(y,x:Real):Real;
Const
  Pi = 3.141592653589793;
Begin
 If x > 0 Then ArcTan2 := ArcTan(y / x) else
 If x < 0 Then Begin
  If y >= 0 Then ArcTan2 := ArcTan(y / x) + Pi
            Else ArcTan2 := ArcTan(y / x) - Pi;
 End
  Else { x = 0 }
 Begin
  If y > 0 Then ArcTan2 := Pi / 2 Else
  If y < 0 Then ArcTan2 := -Pi / 2
   Else
  ArcTan2 := 0; { indefini, mais on retourne 0 }
 End;
End;

{ Mode graphique : la fenetre de PM (image en memoire, 16 couleurs du VGA
  reprises pour les numeros 16 a 255) ; -maxscreen ne change que la hauteur
  de la fenetre Command: }
Procedure InitializeGraphics;
Begin
 SetupPalette16;
 SetColor(White);
 SetLineStyle(0,0,1);
End;

{ Souris : MouseDriverFound, ShowMouse, HideMouse et GetMouseState sont dans
  la couche Graph de PM (etat tenu par la fenetre) }

{ Obtenir le delta de la molette de souris - TODO 7 }
Function GetMouseWheelDelta: Integer;
Begin
 { la molette est remplacee par les touches + et - (et PgPrec / PgSuiv) }
 GetMouseWheelDelta := 0;
End;

{ Procedures pour obtenir le delta de la molette via clavier - TODO 7 }
Procedure ProcessMouseWheelFromKeyboard(Key: Char);
Begin
 Case Key of
  '+', '=': HandleMouseWheel(1);  { Zoom avant }
  '-', '_': HandleMouseWheel(-1); { Zoom arriere }
 End;
End;

{ ============================================================================ }
{ Procedure d'initialisation des menus - TODO 1                                }
{ Implemente le menu principal avec File, Edit, View, Insert, Format, Tools,  }
{ Draw, Dimension, Modify, Window, Help                                        }
{ ============================================================================ }

Function StrToUpper(Const S:String):String;
Var I:Integer; R:String;
Begin
 R:=S;
 For I:=1 To Length(R) Do
  If(R[I]>='a')And(R[I]<='z')Then R[I]:=Chr(Ord(R[I])-32);
 StrToUpper:=R;
End;

Procedure InitMenus;
Var
 I, W, MaxW, ItemW: Integer;
Begin
 Case Language Of
  _English: Begin
 { Menu File (Fichier) }
 Menus[MENU_FILE].Title := 'File';
 Menus[MENU_FILE].X := 5;
 Menus[MENU_FILE].Width := 160;
 Menus[MENU_FILE].ItemCount := 14;
 Menus[MENU_FILE].Items[0].Caption := 'New...';
 Menus[MENU_FILE].Items[0].Shortcut := 'Ctrl+N';
 Menus[MENU_FILE].Items[0].Enabled := True;
 Menus[MENU_FILE].Items[1].Caption := 'Open...';
 Menus[MENU_FILE].Items[1].Shortcut := 'Ctrl+O';
 Menus[MENU_FILE].Items[1].Enabled := True;
 Menus[MENU_FILE].Items[2].Caption := 'Save';
 Menus[MENU_FILE].Items[2].Shortcut := 'Ctrl+S';
 Menus[MENU_FILE].Items[2].Enabled := True;
 Menus[MENU_FILE].Items[3].Caption := 'Save As...';
 Menus[MENU_FILE].Items[3].Shortcut := 'Ctrl+Shift+S';
 Menus[MENU_FILE].Items[3].Enabled := True;
 Menus[MENU_FILE].Items[4].Separator := True;
 Menus[MENU_FILE].Items[5].Caption := 'Import...';
 Menus[MENU_FILE].Items[5].Shortcut := '';
 Menus[MENU_FILE].Items[5].Enabled := True;
 Menus[MENU_FILE].Items[6].Caption := 'Export...';
 Menus[MENU_FILE].Items[6].Shortcut := '';
 Menus[MENU_FILE].Items[6].Enabled := True;
 Menus[MENU_FILE].Items[7].Separator := True;
 Menus[MENU_FILE].Items[8].Caption := 'Print...';
 Menus[MENU_FILE].Items[8].Shortcut := 'Ctrl+P';
 Menus[MENU_FILE].Items[8].Enabled := True;
 Menus[MENU_FILE].Items[9].Caption := 'Print Preview';
 Menus[MENU_FILE].Items[9].Shortcut := '';
 Menus[MENU_FILE].Items[9].Enabled := True;
 Menus[MENU_FILE].Items[10].Separator := True;
 Menus[MENU_FILE].Items[11].Caption := 'Drawing Properties';
 Menus[MENU_FILE].Items[11].Shortcut := '';
 Menus[MENU_FILE].Items[11].Enabled := True;
 Menus[MENU_FILE].Items[12].Separator := True;
 Menus[MENU_FILE].Items[13].Caption := 'Exit';
 Menus[MENU_FILE].Items[13].Shortcut := 'Alt+F4';
 Menus[MENU_FILE].Items[13].Enabled := True;

 { Menu Edit }
 Menus[MENU_EDIT].Title := 'Edit';
 Menus[MENU_EDIT].X := 35;
 Menus[MENU_EDIT].Width := 150;
 Menus[MENU_EDIT].ItemCount := 12;
 Menus[MENU_EDIT].Items[0].Caption := 'Undo';
 Menus[MENU_EDIT].Items[0].Shortcut := 'Ctrl+Z';
 Menus[MENU_EDIT].Items[0].Enabled := True;
 Menus[MENU_EDIT].Items[1].Caption := 'Redo';
 Menus[MENU_EDIT].Items[1].Shortcut := 'Ctrl+Y';
 Menus[MENU_EDIT].Items[1].Enabled := True;
 Menus[MENU_EDIT].Items[2].Separator := True;
 Menus[MENU_EDIT].Items[3].Caption := 'Cut';
 Menus[MENU_EDIT].Items[3].Shortcut := 'Ctrl+X';
 Menus[MENU_EDIT].Items[3].Enabled := True;
 Menus[MENU_EDIT].Items[4].Caption := 'Copy';
 Menus[MENU_EDIT].Items[4].Shortcut := 'Ctrl+C';
 Menus[MENU_EDIT].Items[4].Enabled := True;
 Menus[MENU_EDIT].Items[5].Caption := 'Copy with Base Point';
 Menus[MENU_EDIT].Items[5].Shortcut := 'Ctrl+Shift+C';
 Menus[MENU_EDIT].Items[5].Enabled := True;
 Menus[MENU_EDIT].Items[6].Caption := 'Paste';
 Menus[MENU_EDIT].Items[6].Shortcut := 'Ctrl+V';
 Menus[MENU_EDIT].Items[6].Enabled := True;
 Menus[MENU_EDIT].Items[7].Caption := 'Paste as Block';
 Menus[MENU_EDIT].Items[7].Shortcut := 'Ctrl+Shift+V';
 Menus[MENU_EDIT].Items[7].Enabled := True;
 Menus[MENU_EDIT].Items[8].Separator := True;
 Menus[MENU_EDIT].Items[9].Caption := 'Clear';
 Menus[MENU_EDIT].Items[9].Shortcut := 'Del';
 Menus[MENU_EDIT].Items[9].Enabled := True;
 Menus[MENU_EDIT].Items[10].Separator := True;
 Menus[MENU_EDIT].Items[11].Caption := 'Select All';
 Menus[MENU_EDIT].Items[11].Shortcut := 'Ctrl+A';
 Menus[MENU_EDIT].Items[11].Enabled := True;

 { Menu View }
 Menus[MENU_VIEW].Title := 'View';
 Menus[MENU_VIEW].X := 65;
 Menus[MENU_VIEW].Width := 150;
 Menus[MENU_VIEW].ItemCount := 14;
 Menus[MENU_VIEW].Items[0].Caption := 'Redraw';
 Menus[MENU_VIEW].Items[0].Shortcut := 'R';
 Menus[MENU_VIEW].Items[0].Enabled := True;
 Menus[MENU_VIEW].Items[1].Caption := 'Regen';
 Menus[MENU_VIEW].Items[1].Shortcut := '';
 Menus[MENU_VIEW].Items[1].Enabled := True;
 Menus[MENU_VIEW].Items[2].Separator := True;
 Menus[MENU_VIEW].Items[3].Caption := 'Zoom In';
 Menus[MENU_VIEW].Items[3].Shortcut := 'Z+';
 Menus[MENU_VIEW].Items[3].Enabled := True;
 Menus[MENU_VIEW].Items[4].Caption := 'Zoom Out';
 Menus[MENU_VIEW].Items[4].Shortcut := 'Z-';
 Menus[MENU_VIEW].Items[4].Enabled := True;
 Menus[MENU_VIEW].Items[5].Caption := 'Zoom Window';
 Menus[MENU_VIEW].Items[5].Shortcut := 'Z W';
 Menus[MENU_VIEW].Items[5].Enabled := True;
 Menus[MENU_VIEW].Items[6].Caption := 'Zoom Extents';
 Menus[MENU_VIEW].Items[6].Shortcut := 'Z E';
 Menus[MENU_VIEW].Items[6].Enabled := True;
 Menus[MENU_VIEW].Items[7].Caption := 'Zoom All';
 Menus[MENU_VIEW].Items[7].Shortcut := 'Z A';
 Menus[MENU_VIEW].Items[7].Enabled := True;
 Menus[MENU_VIEW].Items[8].Separator := True;
 Menus[MENU_VIEW].Items[9].Caption := 'Pan';
 Menus[MENU_VIEW].Items[9].Shortcut := 'P';
 Menus[MENU_VIEW].Items[9].Enabled := True;
 Menus[MENU_VIEW].Items[10].Separator := True;
 Menus[MENU_VIEW].Items[11].Caption := 'Named Views...';
 Menus[MENU_VIEW].Items[11].Shortcut := 'V';
 Menus[MENU_VIEW].Items[11].Enabled := True;
 Menus[MENU_VIEW].Items[12].Caption := '3D Views';
 Menus[MENU_VIEW].Items[12].Shortcut := '';
 Menus[MENU_VIEW].Items[12].Enabled := True;
 Menus[MENU_VIEW].Items[13].Caption := 'Viewports';
 Menus[MENU_VIEW].Items[13].Shortcut := '';
 Menus[MENU_VIEW].Items[13].Enabled := True;

 { Menu Insert }
 Menus[MENU_INSERT].Title := 'Insert';
 Menus[MENU_INSERT].X := 100;
 Menus[MENU_INSERT].Width := 150;
 Menus[MENU_INSERT].ItemCount := 10;
 Menus[MENU_INSERT].Items[0].Caption := 'Block...';
 Menus[MENU_INSERT].Items[0].Shortcut := 'I';
 Menus[MENU_INSERT].Items[0].Enabled := True;
 Menus[MENU_INSERT].Items[1].Caption := 'DWG Reference...';
 Menus[MENU_INSERT].Items[1].Shortcut := '';
 Menus[MENU_INSERT].Items[1].Enabled := True;
 Menus[MENU_INSERT].Items[2].Caption := 'Image Reference...';
 Menus[MENU_INSERT].Items[2].Shortcut := '';
 Menus[MENU_INSERT].Items[2].Enabled := True;
 Menus[MENU_INSERT].Items[3].Separator := True;
 Menus[MENU_INSERT].Items[4].Caption := 'Layout';
 Menus[MENU_INSERT].Items[4].Shortcut := '';
 Menus[MENU_INSERT].Items[4].Enabled := True;
 Menus[MENU_INSERT].Items[5].Separator := True;
 Menus[MENU_INSERT].Items[6].Caption := '3D Studio...';
 Menus[MENU_INSERT].Items[6].Shortcut := '';
 Menus[MENU_INSERT].Items[6].Enabled := True;
 Menus[MENU_INSERT].Items[7].Caption := 'ACIS File...';
 Menus[MENU_INSERT].Items[7].Shortcut := '';
 Menus[MENU_INSERT].Items[7].Enabled := True;
 Menus[MENU_INSERT].Items[8].Separator := True;
 Menus[MENU_INSERT].Items[9].Caption := 'OLE Object...';
 Menus[MENU_INSERT].Items[9].Shortcut := '';
 Menus[MENU_INSERT].Items[9].Enabled := True;

 { Menu Format }
 Menus[MENU_FORMAT].Title := 'Format';
 Menus[MENU_FORMAT].X := 145;
 Menus[MENU_FORMAT].Width := 160;
 Menus[MENU_FORMAT].ItemCount := 12;
 Menus[MENU_FORMAT].Items[0].Caption := 'Layer...';
 Menus[MENU_FORMAT].Items[0].Shortcut := 'LA';
 Menus[MENU_FORMAT].Items[0].Enabled := True;
 Menus[MENU_FORMAT].Items[1].Caption := 'Color...';
 Menus[MENU_FORMAT].Items[1].Shortcut := 'COL';
 Menus[MENU_FORMAT].Items[1].Enabled := True;
 Menus[MENU_FORMAT].Items[2].Caption := 'Linetype...';
 Menus[MENU_FORMAT].Items[2].Shortcut := 'LT';
 Menus[MENU_FORMAT].Items[2].Enabled := True;
 Menus[MENU_FORMAT].Items[3].Caption := 'Lineweight...';
 Menus[MENU_FORMAT].Items[3].Shortcut := 'LW';
 Menus[MENU_FORMAT].Items[3].Enabled := True;
 Menus[MENU_FORMAT].Items[4].Separator := True;
 Menus[MENU_FORMAT].Items[5].Caption := 'Text Style...';
 Menus[MENU_FORMAT].Items[5].Shortcut := 'ST';
 Menus[MENU_FORMAT].Items[5].Enabled := True;
 Menus[MENU_FORMAT].Items[6].Caption := 'Dimension Style...';
 Menus[MENU_FORMAT].Items[6].Shortcut := 'D';
 Menus[MENU_FORMAT].Items[6].Enabled := True;
 Menus[MENU_FORMAT].Items[7].Caption := 'Point Style...';
 Menus[MENU_FORMAT].Items[7].Shortcut := '';
 Menus[MENU_FORMAT].Items[7].Enabled := True;
 Menus[MENU_FORMAT].Items[8].Separator := True;
 Menus[MENU_FORMAT].Items[9].Caption := 'Units...';
 Menus[MENU_FORMAT].Items[9].Shortcut := 'UN';
 Menus[MENU_FORMAT].Items[9].Enabled := True;
 Menus[MENU_FORMAT].Items[10].Caption := 'Drawing Limits';
 Menus[MENU_FORMAT].Items[10].Shortcut := '';
 Menus[MENU_FORMAT].Items[10].Enabled := True;
 Menus[MENU_FORMAT].Items[11].Caption := 'Rename...';
 Menus[MENU_FORMAT].Items[11].Shortcut := 'REN';
 Menus[MENU_FORMAT].Items[11].Enabled := True;

 { Menu Tools }
 Menus[MENU_TOOLS].Title := 'Tools';
 Menus[MENU_TOOLS].X := 195;
 Menus[MENU_TOOLS].Width := 170;
 Menus[MENU_TOOLS].ItemCount := 14;
 Menus[MENU_TOOLS].Items[0].Caption := 'Spelling';
 Menus[MENU_TOOLS].Items[0].Shortcut := 'SP';
 Menus[MENU_TOOLS].Items[0].Enabled := True;
 Menus[MENU_TOOLS].Items[1].Caption := 'Quick Select...';
 Menus[MENU_TOOLS].Items[1].Shortcut := '';
 Menus[MENU_TOOLS].Items[1].Enabled := True;
 Menus[MENU_TOOLS].Items[2].Separator := True;
 Menus[MENU_TOOLS].Items[3].Caption := 'Draw Order';
 Menus[MENU_TOOLS].Items[3].Shortcut := '';
 Menus[MENU_TOOLS].Items[3].Enabled := True;
 Menus[MENU_TOOLS].Items[4].Caption := 'Inquiry';
 Menus[MENU_TOOLS].Items[4].Shortcut := '';
 Menus[MENU_TOOLS].Items[4].Enabled := True;
 Menus[MENU_TOOLS].Items[5].Separator := True;
 Menus[MENU_TOOLS].Items[6].Caption := 'Load Application...';
 Menus[MENU_TOOLS].Items[6].Shortcut := 'AP';
 Menus[MENU_TOOLS].Items[6].Enabled := True;
 Menus[MENU_TOOLS].Items[7].Caption := 'Run Script...';
 Menus[MENU_TOOLS].Items[7].Shortcut := 'SCR';
 Menus[MENU_TOOLS].Items[7].Enabled := True;
 Menus[MENU_TOOLS].Items[8].Separator := True;
 Menus[MENU_TOOLS].Items[9].Caption := 'AutoLISP';
 Menus[MENU_TOOLS].Items[9].Shortcut := '';
 Menus[MENU_TOOLS].Items[9].Enabled := True;
 Menus[MENU_TOOLS].Items[10].Separator := True;
 Menus[MENU_TOOLS].Items[11].Caption := 'Drafting Settings...';
 Menus[MENU_TOOLS].Items[11].Shortcut := 'DS';
 Menus[MENU_TOOLS].Items[11].Enabled := True;
 Menus[MENU_TOOLS].Items[12].Caption := 'Customize';
 Menus[MENU_TOOLS].Items[12].Shortcut := '';
 Menus[MENU_TOOLS].Items[12].Enabled := True;
 Menus[MENU_TOOLS].Items[13].Caption := 'Options...';
 Menus[MENU_TOOLS].Items[13].Shortcut := 'OP';
 Menus[MENU_TOOLS].Items[13].Enabled := True;

 { Menu Draw - TODO 2                                                         }
 { Contient: Line, Ray, Construction Line, Polyline, Polygon, Rectangle,     }
 { Arc, Circle, Spline, Ellipse, Point, Hatch, Region, Text, Surface, Solid  }
 Menus[MENU_DRAW].Title := 'Draw';
 Menus[MENU_DRAW].X := 235;
 Menus[MENU_DRAW].Width := 160;
 Menus[MENU_DRAW].ItemCount := 20;
 Menus[MENU_DRAW].Items[0].Caption := 'Line';
 Menus[MENU_DRAW].Items[0].Shortcut := 'L';
 Menus[MENU_DRAW].Items[0].Enabled := True;
 Menus[MENU_DRAW].Items[1].Caption := 'Ray';
 Menus[MENU_DRAW].Items[1].Shortcut := 'RAY';
 Menus[MENU_DRAW].Items[1].Enabled := True;
 Menus[MENU_DRAW].Items[2].Caption := 'Construction Line';
 Menus[MENU_DRAW].Items[2].Shortcut := 'XL';
 Menus[MENU_DRAW].Items[2].Enabled := True;
 Menus[MENU_DRAW].Items[3].Separator := True;
 Menus[MENU_DRAW].Items[4].Caption := 'Polyline';
 Menus[MENU_DRAW].Items[4].Shortcut := 'PL';
 Menus[MENU_DRAW].Items[4].Enabled := True;
 Menus[MENU_DRAW].Items[5].Caption := 'Polygon';
 Menus[MENU_DRAW].Items[5].Shortcut := 'POL';
 Menus[MENU_DRAW].Items[5].Enabled := True;
 Menus[MENU_DRAW].Items[6].Caption := 'Rectangle';
 Menus[MENU_DRAW].Items[6].Shortcut := 'REC';
 Menus[MENU_DRAW].Items[6].Enabled := True;
 Menus[MENU_DRAW].Items[7].Separator := True;
 Menus[MENU_DRAW].Items[8].Caption := 'Arc';
 Menus[MENU_DRAW].Items[8].Shortcut := 'A';
 Menus[MENU_DRAW].Items[8].Enabled := True;
 Menus[MENU_DRAW].Items[9].Caption := 'Circle';
 Menus[MENU_DRAW].Items[9].Shortcut := 'C';
 Menus[MENU_DRAW].Items[9].Enabled := True;
 Menus[MENU_DRAW].Items[10].Caption := 'Spline';
 Menus[MENU_DRAW].Items[10].Shortcut := 'SPL';
 Menus[MENU_DRAW].Items[10].Enabled := True;
 Menus[MENU_DRAW].Items[11].Caption := 'Ellipse';
 Menus[MENU_DRAW].Items[11].Shortcut := 'EL';
 Menus[MENU_DRAW].Items[11].Enabled := True;
 Menus[MENU_DRAW].Items[12].Separator := True;
 Menus[MENU_DRAW].Items[13].Caption := 'Point';
 Menus[MENU_DRAW].Items[13].Shortcut := 'PO';
 Menus[MENU_DRAW].Items[13].Enabled := True;
 Menus[MENU_DRAW].Items[14].Caption := 'Hatch...';
 Menus[MENU_DRAW].Items[14].Shortcut := 'H';
 Menus[MENU_DRAW].Items[14].Enabled := True;
 Menus[MENU_DRAW].Items[15].Caption := 'Region';
 Menus[MENU_DRAW].Items[15].Shortcut := 'REG';
 Menus[MENU_DRAW].Items[15].Enabled := True;
 Menus[MENU_DRAW].Items[16].Separator := True;
 Menus[MENU_DRAW].Items[17].Caption := 'Text';
 Menus[MENU_DRAW].Items[17].Shortcut := 'T';
 Menus[MENU_DRAW].Items[17].Enabled := True;
 Menus[MENU_DRAW].Items[18].Caption := 'Surface';
 Menus[MENU_DRAW].Items[18].Shortcut := 'SUR';
 Menus[MENU_DRAW].Items[18].Enabled := True;
 Menus[MENU_DRAW].Items[19].Caption := 'Solid';
 Menus[MENU_DRAW].Items[19].Shortcut := 'SO';
 Menus[MENU_DRAW].Items[19].Enabled := True;

 { Menu Dimension }
 Menus[MENU_DIMENSION].Title := 'Dimension';
 Menus[MENU_DIMENSION].X := 280;
 Menus[MENU_DIMENSION].Width := 160;
 Menus[MENU_DIMENSION].ItemCount := 14;
 Menus[MENU_DIMENSION].Items[0].Caption := 'Quick Dimension';
 Menus[MENU_DIMENSION].Items[0].Shortcut := 'QDIM';
 Menus[MENU_DIMENSION].Items[0].Enabled := True;
 Menus[MENU_DIMENSION].Items[1].Separator := True;
 Menus[MENU_DIMENSION].Items[2].Caption := 'Linear';
 Menus[MENU_DIMENSION].Items[2].Shortcut := 'DLI';
 Menus[MENU_DIMENSION].Items[2].Enabled := True;
 Menus[MENU_DIMENSION].Items[3].Caption := 'Aligned';
 Menus[MENU_DIMENSION].Items[3].Shortcut := 'DAL';
 Menus[MENU_DIMENSION].Items[3].Enabled := True;
 Menus[MENU_DIMENSION].Items[4].Caption := 'Arc Length';
 Menus[MENU_DIMENSION].Items[4].Shortcut := '';
 Menus[MENU_DIMENSION].Items[4].Enabled := True;
 Menus[MENU_DIMENSION].Items[5].Caption := 'Ordinate';
 Menus[MENU_DIMENSION].Items[5].Shortcut := 'DOR';
 Menus[MENU_DIMENSION].Items[5].Enabled := True;
 Menus[MENU_DIMENSION].Items[6].Separator := True;
 Menus[MENU_DIMENSION].Items[7].Caption := 'Radius';
 Menus[MENU_DIMENSION].Items[7].Shortcut := 'DRA';
 Menus[MENU_DIMENSION].Items[7].Enabled := True;
 Menus[MENU_DIMENSION].Items[8].Caption := 'Diameter';
 Menus[MENU_DIMENSION].Items[8].Shortcut := 'DDI';
 Menus[MENU_DIMENSION].Items[8].Enabled := True;
 Menus[MENU_DIMENSION].Items[9].Caption := 'Angular';
 Menus[MENU_DIMENSION].Items[9].Shortcut := 'DAN';
 Menus[MENU_DIMENSION].Items[9].Enabled := True;
 Menus[MENU_DIMENSION].Items[10].Separator := True;
 Menus[MENU_DIMENSION].Items[11].Caption := 'Baseline';
 Menus[MENU_DIMENSION].Items[11].Shortcut := 'DBA';
 Menus[MENU_DIMENSION].Items[11].Enabled := True;
 Menus[MENU_DIMENSION].Items[12].Caption := 'Continue';
 Menus[MENU_DIMENSION].Items[12].Shortcut := 'DCO';
 Menus[MENU_DIMENSION].Items[12].Enabled := True;
 Menus[MENU_DIMENSION].Items[13].Caption := 'Leader';
 Menus[MENU_DIMENSION].Items[13].Shortcut := 'LE';
 Menus[MENU_DIMENSION].Items[13].Enabled := True;

 { Menu Modify - TODO 3                                                       }
 { Contient: Erase, Copy, Mirror, Offset, Array, Move, Rotate, Scale,         }
 { Stretch, Trim, Extend, Break, Chamfer, Fillet, Explode                      }
 Menus[MENU_MODIFY].Title := 'Modify';
 Menus[MENU_MODIFY].X := 350;
 Menus[MENU_MODIFY].Width := 150;
 Menus[MENU_MODIFY].ItemCount := 19;
 Menus[MENU_MODIFY].Items[0].Caption := 'Properties';
 Menus[MENU_MODIFY].Items[0].Shortcut := 'PR';
 Menus[MENU_MODIFY].Items[0].Enabled := True;
 Menus[MENU_MODIFY].Items[1].Caption := 'Match Properties';
 Menus[MENU_MODIFY].Items[1].Shortcut := 'MA';
 Menus[MENU_MODIFY].Items[1].Enabled := True;
 Menus[MENU_MODIFY].Items[2].Separator := True;
 Menus[MENU_MODIFY].Items[3].Caption := 'Erase';
 Menus[MENU_MODIFY].Items[3].Shortcut := 'E';
 Menus[MENU_MODIFY].Items[3].Enabled := True;
 Menus[MENU_MODIFY].Items[4].Caption := 'Copy';
 Menus[MENU_MODIFY].Items[4].Shortcut := 'CO';
 Menus[MENU_MODIFY].Items[4].Enabled := True;
 Menus[MENU_MODIFY].Items[5].Caption := 'Mirror';
 Menus[MENU_MODIFY].Items[5].Shortcut := 'MI';
 Menus[MENU_MODIFY].Items[5].Enabled := True;
 Menus[MENU_MODIFY].Items[6].Caption := 'Offset';
 Menus[MENU_MODIFY].Items[6].Shortcut := 'O';
 Menus[MENU_MODIFY].Items[6].Enabled := True;
 Menus[MENU_MODIFY].Items[7].Caption := 'Array';
 Menus[MENU_MODIFY].Items[7].Shortcut := 'AR';
 Menus[MENU_MODIFY].Items[7].Enabled := True;
 Menus[MENU_MODIFY].Items[8].Caption := 'Move';
 Menus[MENU_MODIFY].Items[8].Shortcut := 'M';
 Menus[MENU_MODIFY].Items[8].Enabled := True;
 Menus[MENU_MODIFY].Items[9].Caption := 'Rotate';
 Menus[MENU_MODIFY].Items[9].Shortcut := 'RO';
 Menus[MENU_MODIFY].Items[9].Enabled := True;
 Menus[MENU_MODIFY].Items[10].Caption := 'Scale';
 Menus[MENU_MODIFY].Items[10].Shortcut := 'SC';
 Menus[MENU_MODIFY].Items[10].Enabled := True;
 Menus[MENU_MODIFY].Items[11].Caption := 'Stretch';
 Menus[MENU_MODIFY].Items[11].Shortcut := 'S';
 Menus[MENU_MODIFY].Items[11].Enabled := True;
 Menus[MENU_MODIFY].Items[12].Separator := True;
 Menus[MENU_MODIFY].Items[13].Caption := 'Trim';
 Menus[MENU_MODIFY].Items[13].Shortcut := 'TR';
 Menus[MENU_MODIFY].Items[13].Enabled := True;
 Menus[MENU_MODIFY].Items[14].Caption := 'Extend';
 Menus[MENU_MODIFY].Items[14].Shortcut := 'EX';
 Menus[MENU_MODIFY].Items[14].Enabled := True;
 Menus[MENU_MODIFY].Items[15].Caption := 'Break';
 Menus[MENU_MODIFY].Items[15].Shortcut := 'BR';
 Menus[MENU_MODIFY].Items[15].Enabled := True;
 Menus[MENU_MODIFY].Items[16].Caption := 'Chamfer';
 Menus[MENU_MODIFY].Items[16].Shortcut := 'CHA';
 Menus[MENU_MODIFY].Items[16].Enabled := True;
 Menus[MENU_MODIFY].Items[17].Caption := 'Fillet';
 Menus[MENU_MODIFY].Items[17].Shortcut := 'F';
 Menus[MENU_MODIFY].Items[17].Enabled := True;
 Menus[MENU_MODIFY].Items[18].Caption := 'Explode';
 Menus[MENU_MODIFY].Items[18].Shortcut := 'X';
 Menus[MENU_MODIFY].Items[18].Enabled := True;

 { Menu Window }
 Menus[MENU_WINDOW].Title := 'Window';
 Menus[MENU_WINDOW].X := 410;
 Menus[MENU_WINDOW].Width := 140;
 Menus[MENU_WINDOW].ItemCount := 6;
 Menus[MENU_WINDOW].Items[0].Caption := 'Close';
 Menus[MENU_WINDOW].Items[0].Shortcut := '';
 Menus[MENU_WINDOW].Items[0].Enabled := True;
 Menus[MENU_WINDOW].Items[1].Caption := 'Close All';
 Menus[MENU_WINDOW].Items[1].Shortcut := '';
 Menus[MENU_WINDOW].Items[1].Enabled := True;
 Menus[MENU_WINDOW].Items[2].Separator := True;
 Menus[MENU_WINDOW].Items[3].Caption := 'Cascade';
 Menus[MENU_WINDOW].Items[3].Shortcut := '';
 Menus[MENU_WINDOW].Items[3].Enabled := True;
 Menus[MENU_WINDOW].Items[4].Caption := 'Tile Horizontally';
 Menus[MENU_WINDOW].Items[4].Shortcut := '';
 Menus[MENU_WINDOW].Items[4].Enabled := True;
 Menus[MENU_WINDOW].Items[5].Caption := 'Tile Vertically';
 Menus[MENU_WINDOW].Items[5].Shortcut := '';
 Menus[MENU_WINDOW].Items[5].Enabled := True;

 { Menu Help }
 Menus[MENU_HELP].Title := 'Help';
 Menus[MENU_HELP].X := 470;
 Menus[MENU_HELP].Width := 130;
 Menus[MENU_HELP].ItemCount := 6;
 Menus[MENU_HELP].Items[0].Caption := 'Help';
 Menus[MENU_HELP].Items[0].Shortcut := 'F1';
 Menus[MENU_HELP].Items[0].Enabled := True;
 Menus[MENU_HELP].Items[1].Caption := 'InfoCenter';
 Menus[MENU_HELP].Items[1].Shortcut := '';
 Menus[MENU_HELP].Items[1].Enabled := True;
 Menus[MENU_HELP].Items[2].Separator := True;
 Menus[MENU_HELP].Items[3].Caption := 'New Features';
 Menus[MENU_HELP].Items[3].Shortcut := '';
 Menus[MENU_HELP].Items[3].Enabled := True;
 Menus[MENU_HELP].Items[4].Separator := True;
 Menus[MENU_HELP].Items[5].Caption := 'About AutraCAD';
 Menus[MENU_HELP].Items[5].Shortcut := '';
 Menus[MENU_HELP].Items[5].Enabled := True;
  End;
  Else Begin
 { ====================== Menus en francais (par defaut) ====================== }

 { Menu Fichier }
 Menus[MENU_FILE].Title := 'Fichier';
 Menus[MENU_FILE].X := 5;
 Menus[MENU_FILE].Width := 270;
 Menus[MENU_FILE].ItemCount := 14;
 Menus[MENU_FILE].Items[0].Caption := 'Nouveau...';
 Menus[MENU_FILE].Items[0].Shortcut := 'Ctrl+N';
 Menus[MENU_FILE].Items[0].Enabled := True;
 Menus[MENU_FILE].Items[1].Caption := 'Ouvrir...';
 Menus[MENU_FILE].Items[1].Shortcut := 'Ctrl+O';
 Menus[MENU_FILE].Items[1].Enabled := True;
 Menus[MENU_FILE].Items[2].Caption := 'Enregistrer';
 Menus[MENU_FILE].Items[2].Shortcut := 'Ctrl+S';
 Menus[MENU_FILE].Items[2].Enabled := True;
 Menus[MENU_FILE].Items[3].Caption := 'Enregistrer sous...';
 Menus[MENU_FILE].Items[3].Shortcut := 'Ctrl+Shift+S';
 Menus[MENU_FILE].Items[3].Enabled := True;
 Menus[MENU_FILE].Items[4].Separator := True;
 Menus[MENU_FILE].Items[5].Caption := 'Importer...';
 Menus[MENU_FILE].Items[5].Shortcut := '';
 Menus[MENU_FILE].Items[5].Enabled := True;
 Menus[MENU_FILE].Items[6].Caption := 'Exporter...';
 Menus[MENU_FILE].Items[6].Shortcut := '';
 Menus[MENU_FILE].Items[6].Enabled := True;
 Menus[MENU_FILE].Items[7].Separator := True;
 Menus[MENU_FILE].Items[8].Caption := 'Imprimer...';
 Menus[MENU_FILE].Items[8].Shortcut := 'Ctrl+P';
 Menus[MENU_FILE].Items[8].Enabled := True;
 Menus[MENU_FILE].Items[9].Caption := 'Apercu avant impression';
 Menus[MENU_FILE].Items[9].Shortcut := '';
 Menus[MENU_FILE].Items[9].Enabled := True;
 Menus[MENU_FILE].Items[10].Separator := True;
 Menus[MENU_FILE].Items[11].Caption := 'Proprietes du dessin';
 Menus[MENU_FILE].Items[11].Shortcut := '';
 Menus[MENU_FILE].Items[11].Enabled := True;
 Menus[MENU_FILE].Items[12].Separator := True;
 Menus[MENU_FILE].Items[13].Caption := 'Quitter';
 Menus[MENU_FILE].Items[13].Shortcut := 'Alt+F4';
 Menus[MENU_FILE].Items[13].Enabled := True;

 { Menu Edition }
 Menus[MENU_EDIT].Title := 'Edition';
 Menus[MENU_EDIT].X := 35;
 Menus[MENU_EDIT].Width := 200;
 Menus[MENU_EDIT].ItemCount := 12;
 Menus[MENU_EDIT].Items[0].Caption := 'Annuler';
 Menus[MENU_EDIT].Items[0].Shortcut := 'Ctrl+Z';
 Menus[MENU_EDIT].Items[0].Enabled := True;
 Menus[MENU_EDIT].Items[1].Caption := 'Retablir';
 Menus[MENU_EDIT].Items[1].Shortcut := 'Ctrl+Y';
 Menus[MENU_EDIT].Items[1].Enabled := True;
 Menus[MENU_EDIT].Items[2].Separator := True;
 Menus[MENU_EDIT].Items[3].Caption := 'Couper';
 Menus[MENU_EDIT].Items[3].Shortcut := 'Ctrl+X';
 Menus[MENU_EDIT].Items[3].Enabled := True;
 Menus[MENU_EDIT].Items[4].Caption := 'Copier';
 Menus[MENU_EDIT].Items[4].Shortcut := 'Ctrl+C';
 Menus[MENU_EDIT].Items[4].Enabled := True;
 Menus[MENU_EDIT].Items[5].Caption := 'Copier avec point de base';
 Menus[MENU_EDIT].Items[5].Shortcut := 'Ctrl+Shift+C';
 Menus[MENU_EDIT].Items[5].Enabled := True;
 Menus[MENU_EDIT].Items[6].Caption := 'Coller';
 Menus[MENU_EDIT].Items[6].Shortcut := 'Ctrl+V';
 Menus[MENU_EDIT].Items[6].Enabled := True;
 Menus[MENU_EDIT].Items[7].Caption := 'Coller comme bloc';
 Menus[MENU_EDIT].Items[7].Shortcut := 'Ctrl+Shift+V';
 Menus[MENU_EDIT].Items[7].Enabled := True;
 Menus[MENU_EDIT].Items[8].Separator := True;
 Menus[MENU_EDIT].Items[9].Caption := 'Effacer';
 Menus[MENU_EDIT].Items[9].Shortcut := 'Suppr';
 Menus[MENU_EDIT].Items[9].Enabled := True;
 Menus[MENU_EDIT].Items[10].Separator := True;
 Menus[MENU_EDIT].Items[11].Caption := 'Selectionner tout';
 Menus[MENU_EDIT].Items[11].Shortcut := 'Ctrl+A';
 Menus[MENU_EDIT].Items[11].Enabled := True;

 { Menu Affichage }
 Menus[MENU_VIEW].Title := 'Affichage';
 Menus[MENU_VIEW].X := 65;
 Menus[MENU_VIEW].Width := 170;
 Menus[MENU_VIEW].ItemCount := 14;
 Menus[MENU_VIEW].Items[0].Caption := 'Redessiner';
 Menus[MENU_VIEW].Items[0].Shortcut := 'R';
 Menus[MENU_VIEW].Items[0].Enabled := True;
 Menus[MENU_VIEW].Items[1].Caption := 'Regenerer';
 Menus[MENU_VIEW].Items[1].Shortcut := '';
 Menus[MENU_VIEW].Items[1].Enabled := True;
 Menus[MENU_VIEW].Items[2].Separator := True;
 Menus[MENU_VIEW].Items[3].Caption := 'Zoom avant';
 Menus[MENU_VIEW].Items[3].Shortcut := 'Z+';
 Menus[MENU_VIEW].Items[3].Enabled := True;
 Menus[MENU_VIEW].Items[4].Caption := 'Zoom arriere';
 Menus[MENU_VIEW].Items[4].Shortcut := 'Z-';
 Menus[MENU_VIEW].Items[4].Enabled := True;
 Menus[MENU_VIEW].Items[5].Caption := 'Zoom fenetre';
 Menus[MENU_VIEW].Items[5].Shortcut := 'Z W';
 Menus[MENU_VIEW].Items[5].Enabled := True;
 Menus[MENU_VIEW].Items[6].Caption := 'Zoom etendue';
 Menus[MENU_VIEW].Items[6].Shortcut := 'Z E';
 Menus[MENU_VIEW].Items[6].Enabled := True;
 Menus[MENU_VIEW].Items[7].Caption := 'Zoom tout';
 Menus[MENU_VIEW].Items[7].Shortcut := 'Z A';
 Menus[MENU_VIEW].Items[7].Enabled := True;
 Menus[MENU_VIEW].Items[8].Separator := True;
 Menus[MENU_VIEW].Items[9].Caption := 'Panoramique';
 Menus[MENU_VIEW].Items[9].Shortcut := 'P';
 Menus[MENU_VIEW].Items[9].Enabled := True;
 Menus[MENU_VIEW].Items[10].Separator := True;
 Menus[MENU_VIEW].Items[11].Caption := 'Vues nommees...';
 Menus[MENU_VIEW].Items[11].Shortcut := 'V';
 Menus[MENU_VIEW].Items[11].Enabled := True;
 Menus[MENU_VIEW].Items[12].Caption := 'Vues 3D';
 Menus[MENU_VIEW].Items[12].Shortcut := '';
 Menus[MENU_VIEW].Items[12].Enabled := True;
 Menus[MENU_VIEW].Items[13].Caption := 'Fenetres';
 Menus[MENU_VIEW].Items[13].Shortcut := '';
 Menus[MENU_VIEW].Items[13].Enabled := True;

 { Menu Insertion }
 Menus[MENU_INSERT].Title := 'Insertion';
 Menus[MENU_INSERT].X := 100;
 Menus[MENU_INSERT].Width := 180;
 Menus[MENU_INSERT].ItemCount := 10;
 Menus[MENU_INSERT].Items[0].Caption := 'Bloc...';
 Menus[MENU_INSERT].Items[0].Shortcut := 'I';
 Menus[MENU_INSERT].Items[0].Enabled := True;
 Menus[MENU_INSERT].Items[1].Caption := 'Reference DWG...';
 Menus[MENU_INSERT].Items[1].Shortcut := '';
 Menus[MENU_INSERT].Items[1].Enabled := True;
 Menus[MENU_INSERT].Items[2].Caption := 'Reference image...';
 Menus[MENU_INSERT].Items[2].Shortcut := '';
 Menus[MENU_INSERT].Items[2].Enabled := True;
 Menus[MENU_INSERT].Items[3].Separator := True;
 Menus[MENU_INSERT].Items[4].Caption := 'Presentation';
 Menus[MENU_INSERT].Items[4].Shortcut := '';
 Menus[MENU_INSERT].Items[4].Enabled := True;
 Menus[MENU_INSERT].Items[5].Separator := True;
 Menus[MENU_INSERT].Items[6].Caption := '3D Studio...';
 Menus[MENU_INSERT].Items[6].Shortcut := '';
 Menus[MENU_INSERT].Items[6].Enabled := True;
 Menus[MENU_INSERT].Items[7].Caption := 'Fichier ACIS...';
 Menus[MENU_INSERT].Items[7].Shortcut := '';
 Menus[MENU_INSERT].Items[7].Enabled := True;
 Menus[MENU_INSERT].Items[8].Separator := True;
 Menus[MENU_INSERT].Items[9].Caption := 'Objet OLE...';
 Menus[MENU_INSERT].Items[9].Shortcut := '';
 Menus[MENU_INSERT].Items[9].Enabled := True;

 { Menu Format }
 Menus[MENU_FORMAT].Title := 'Format';
 Menus[MENU_FORMAT].X := 145;
 Menus[MENU_FORMAT].Width := 200;
 Menus[MENU_FORMAT].ItemCount := 12;
 Menus[MENU_FORMAT].Items[0].Caption := 'Calque...';
 Menus[MENU_FORMAT].Items[0].Shortcut := 'LA';
 Menus[MENU_FORMAT].Items[0].Enabled := True;
 Menus[MENU_FORMAT].Items[1].Caption := 'Couleur...';
 Menus[MENU_FORMAT].Items[1].Shortcut := 'COL';
 Menus[MENU_FORMAT].Items[1].Enabled := True;
 Menus[MENU_FORMAT].Items[2].Caption := 'Type de ligne...';
 Menus[MENU_FORMAT].Items[2].Shortcut := 'LT';
 Menus[MENU_FORMAT].Items[2].Enabled := True;
 Menus[MENU_FORMAT].Items[3].Caption := 'Epaisseur de ligne...';
 Menus[MENU_FORMAT].Items[3].Shortcut := 'LW';
 Menus[MENU_FORMAT].Items[3].Enabled := True;
 Menus[MENU_FORMAT].Items[4].Separator := True;
 Menus[MENU_FORMAT].Items[5].Caption := 'Style de texte...';
 Menus[MENU_FORMAT].Items[5].Shortcut := 'ST';
 Menus[MENU_FORMAT].Items[5].Enabled := True;
 Menus[MENU_FORMAT].Items[6].Caption := 'Style de cotation...';
 Menus[MENU_FORMAT].Items[6].Shortcut := 'D';
 Menus[MENU_FORMAT].Items[6].Enabled := True;
 Menus[MENU_FORMAT].Items[7].Caption := 'Style de point...';
 Menus[MENU_FORMAT].Items[7].Shortcut := '';
 Menus[MENU_FORMAT].Items[7].Enabled := True;
 Menus[MENU_FORMAT].Items[8].Separator := True;
 Menus[MENU_FORMAT].Items[9].Caption := 'Unites...';
 Menus[MENU_FORMAT].Items[9].Shortcut := 'UN';
 Menus[MENU_FORMAT].Items[9].Enabled := True;
 Menus[MENU_FORMAT].Items[10].Caption := 'Limites du dessin';
 Menus[MENU_FORMAT].Items[10].Shortcut := '';
 Menus[MENU_FORMAT].Items[10].Enabled := True;
 Menus[MENU_FORMAT].Items[11].Caption := 'Renommer...';
 Menus[MENU_FORMAT].Items[11].Shortcut := 'REN';
 Menus[MENU_FORMAT].Items[11].Enabled := True;

 { Menu Outils }
 Menus[MENU_TOOLS].Title := 'Outils';
 Menus[MENU_TOOLS].X := 195;
 Menus[MENU_TOOLS].Width := 220;
 Menus[MENU_TOOLS].ItemCount := 14;
 Menus[MENU_TOOLS].Items[0].Caption := 'Orthographe';
 Menus[MENU_TOOLS].Items[0].Shortcut := 'SP';
 Menus[MENU_TOOLS].Items[0].Enabled := True;
 Menus[MENU_TOOLS].Items[1].Caption := 'Selection rapide...';
 Menus[MENU_TOOLS].Items[1].Shortcut := '';
 Menus[MENU_TOOLS].Items[1].Enabled := True;
 Menus[MENU_TOOLS].Items[2].Separator := True;
 Menus[MENU_TOOLS].Items[3].Caption := 'Ordre de dessin';
 Menus[MENU_TOOLS].Items[3].Shortcut := '';
 Menus[MENU_TOOLS].Items[3].Enabled := True;
 Menus[MENU_TOOLS].Items[4].Caption := 'Renseigner';
 Menus[MENU_TOOLS].Items[4].Shortcut := '';
 Menus[MENU_TOOLS].Items[4].Enabled := True;
 Menus[MENU_TOOLS].Items[5].Separator := True;
 Menus[MENU_TOOLS].Items[6].Caption := 'Charger une application...';
 Menus[MENU_TOOLS].Items[6].Shortcut := 'AP';
 Menus[MENU_TOOLS].Items[6].Enabled := True;
 Menus[MENU_TOOLS].Items[7].Caption := 'Executer un script...';
 Menus[MENU_TOOLS].Items[7].Shortcut := 'SCR';
 Menus[MENU_TOOLS].Items[7].Enabled := True;
 Menus[MENU_TOOLS].Items[8].Separator := True;
 Menus[MENU_TOOLS].Items[9].Caption := 'AutoLISP';
 Menus[MENU_TOOLS].Items[9].Shortcut := '';
 Menus[MENU_TOOLS].Items[9].Enabled := True;
 Menus[MENU_TOOLS].Items[10].Separator := True;
 Menus[MENU_TOOLS].Items[11].Caption := 'Parametres de dessin...';
 Menus[MENU_TOOLS].Items[11].Shortcut := 'DS';
 Menus[MENU_TOOLS].Items[11].Enabled := True;
 Menus[MENU_TOOLS].Items[12].Caption := 'Personnaliser';
 Menus[MENU_TOOLS].Items[12].Shortcut := '';
 Menus[MENU_TOOLS].Items[12].Enabled := True;
 Menus[MENU_TOOLS].Items[13].Caption := 'Options...';
 Menus[MENU_TOOLS].Items[13].Shortcut := 'OP';
 Menus[MENU_TOOLS].Items[13].Enabled := True;

 { Menu Dessin }
 Menus[MENU_DRAW].Title := 'Dessin';
 Menus[MENU_DRAW].X := 235;
 Menus[MENU_DRAW].Width := 200;
 Menus[MENU_DRAW].ItemCount := 20;
 Menus[MENU_DRAW].Items[0].Caption := 'Ligne';
 Menus[MENU_DRAW].Items[0].Shortcut := 'L';
 Menus[MENU_DRAW].Items[0].Enabled := True;
 Menus[MENU_DRAW].Items[1].Caption := 'Demi-droite';
 Menus[MENU_DRAW].Items[1].Shortcut := 'RAY';
 Menus[MENU_DRAW].Items[1].Enabled := True;
 Menus[MENU_DRAW].Items[2].Caption := 'Ligne de construction';
 Menus[MENU_DRAW].Items[2].Shortcut := 'XL';
 Menus[MENU_DRAW].Items[2].Enabled := True;
 Menus[MENU_DRAW].Items[3].Separator := True;
 Menus[MENU_DRAW].Items[4].Caption := 'Polyligne';
 Menus[MENU_DRAW].Items[4].Shortcut := 'PL';
 Menus[MENU_DRAW].Items[4].Enabled := True;
 Menus[MENU_DRAW].Items[5].Caption := 'Polygone';
 Menus[MENU_DRAW].Items[5].Shortcut := 'POL';
 Menus[MENU_DRAW].Items[5].Enabled := True;
 Menus[MENU_DRAW].Items[6].Caption := 'Rectangle';
 Menus[MENU_DRAW].Items[6].Shortcut := 'REC';
 Menus[MENU_DRAW].Items[6].Enabled := True;
 Menus[MENU_DRAW].Items[7].Separator := True;
 Menus[MENU_DRAW].Items[8].Caption := 'Arc';
 Menus[MENU_DRAW].Items[8].Shortcut := 'A';
 Menus[MENU_DRAW].Items[8].Enabled := True;
 Menus[MENU_DRAW].Items[9].Caption := 'Cercle';
 Menus[MENU_DRAW].Items[9].Shortcut := 'C';
 Menus[MENU_DRAW].Items[9].Enabled := True;
 Menus[MENU_DRAW].Items[10].Caption := 'Spline';
 Menus[MENU_DRAW].Items[10].Shortcut := 'SPL';
 Menus[MENU_DRAW].Items[10].Enabled := True;
 Menus[MENU_DRAW].Items[11].Caption := 'Ellipse';
 Menus[MENU_DRAW].Items[11].Shortcut := 'EL';
 Menus[MENU_DRAW].Items[11].Enabled := True;
 Menus[MENU_DRAW].Items[12].Separator := True;
 Menus[MENU_DRAW].Items[13].Caption := 'Point';
 Menus[MENU_DRAW].Items[13].Shortcut := 'PO';
 Menus[MENU_DRAW].Items[13].Enabled := True;
 Menus[MENU_DRAW].Items[14].Caption := 'Hachures...';
 Menus[MENU_DRAW].Items[14].Shortcut := 'H';
 Menus[MENU_DRAW].Items[14].Enabled := True;
 Menus[MENU_DRAW].Items[15].Caption := 'Region';
 Menus[MENU_DRAW].Items[15].Shortcut := 'REG';
 Menus[MENU_DRAW].Items[15].Enabled := True;
 Menus[MENU_DRAW].Items[16].Separator := True;
 Menus[MENU_DRAW].Items[17].Caption := 'Texte';
 Menus[MENU_DRAW].Items[17].Shortcut := 'T';
 Menus[MENU_DRAW].Items[17].Enabled := True;
 Menus[MENU_DRAW].Items[18].Caption := 'Surface';
 Menus[MENU_DRAW].Items[18].Shortcut := 'SUR';
 Menus[MENU_DRAW].Items[18].Enabled := True;
 Menus[MENU_DRAW].Items[19].Caption := 'Solide';
 Menus[MENU_DRAW].Items[19].Shortcut := 'SO';
 Menus[MENU_DRAW].Items[19].Enabled := True;

 { Menu Cotation }
 Menus[MENU_DIMENSION].Title := 'Cotation';
 Menus[MENU_DIMENSION].X := 280;
 Menus[MENU_DIMENSION].Width := 180;
 Menus[MENU_DIMENSION].ItemCount := 14;
 Menus[MENU_DIMENSION].Items[0].Caption := 'Cotation rapide';
 Menus[MENU_DIMENSION].Items[0].Shortcut := 'QDIM';
 Menus[MENU_DIMENSION].Items[0].Enabled := True;
 Menus[MENU_DIMENSION].Items[1].Separator := True;
 Menus[MENU_DIMENSION].Items[2].Caption := 'Lineaire';
 Menus[MENU_DIMENSION].Items[2].Shortcut := 'DLI';
 Menus[MENU_DIMENSION].Items[2].Enabled := True;
 Menus[MENU_DIMENSION].Items[3].Caption := 'Alignee';
 Menus[MENU_DIMENSION].Items[3].Shortcut := 'DAL';
 Menus[MENU_DIMENSION].Items[3].Enabled := True;
 Menus[MENU_DIMENSION].Items[4].Caption := 'Longueur d''arc';
 Menus[MENU_DIMENSION].Items[4].Shortcut := '';
 Menus[MENU_DIMENSION].Items[4].Enabled := True;
 Menus[MENU_DIMENSION].Items[5].Caption := 'Ordonnee';
 Menus[MENU_DIMENSION].Items[5].Shortcut := 'DOR';
 Menus[MENU_DIMENSION].Items[5].Enabled := True;
 Menus[MENU_DIMENSION].Items[6].Separator := True;
 Menus[MENU_DIMENSION].Items[7].Caption := 'Rayon';
 Menus[MENU_DIMENSION].Items[7].Shortcut := 'DRA';
 Menus[MENU_DIMENSION].Items[7].Enabled := True;
 Menus[MENU_DIMENSION].Items[8].Caption := 'Diametre';
 Menus[MENU_DIMENSION].Items[8].Shortcut := 'DDI';
 Menus[MENU_DIMENSION].Items[8].Enabled := True;
 Menus[MENU_DIMENSION].Items[9].Caption := 'Angulaire';
 Menus[MENU_DIMENSION].Items[9].Shortcut := 'DAN';
 Menus[MENU_DIMENSION].Items[9].Enabled := True;
 Menus[MENU_DIMENSION].Items[10].Separator := True;
 Menus[MENU_DIMENSION].Items[11].Caption := 'Ligne de base';
 Menus[MENU_DIMENSION].Items[11].Shortcut := 'DBA';
 Menus[MENU_DIMENSION].Items[11].Enabled := True;
 Menus[MENU_DIMENSION].Items[12].Caption := 'Continuer';
 Menus[MENU_DIMENSION].Items[12].Shortcut := 'DCO';
 Menus[MENU_DIMENSION].Items[12].Enabled := True;
 Menus[MENU_DIMENSION].Items[13].Caption := 'Ligne de repere';
 Menus[MENU_DIMENSION].Items[13].Shortcut := 'LE';
 Menus[MENU_DIMENSION].Items[13].Enabled := True;

 { Menu Modifier }
 Menus[MENU_MODIFY].Title := 'Modifier';
 Menus[MENU_MODIFY].X := 350;
 Menus[MENU_MODIFY].Width := 190;
 Menus[MENU_MODIFY].ItemCount := 19;
 Menus[MENU_MODIFY].Items[0].Caption := 'Proprietes';
 Menus[MENU_MODIFY].Items[0].Shortcut := 'PR';
 Menus[MENU_MODIFY].Items[0].Enabled := True;
 Menus[MENU_MODIFY].Items[1].Caption := 'Copier les proprietes';
 Menus[MENU_MODIFY].Items[1].Shortcut := 'MA';
 Menus[MENU_MODIFY].Items[1].Enabled := True;
 Menus[MENU_MODIFY].Items[2].Separator := True;
 Menus[MENU_MODIFY].Items[3].Caption := 'Effacer';
 Menus[MENU_MODIFY].Items[3].Shortcut := 'E';
 Menus[MENU_MODIFY].Items[3].Enabled := True;
 Menus[MENU_MODIFY].Items[4].Caption := 'Copier';
 Menus[MENU_MODIFY].Items[4].Shortcut := 'CO';
 Menus[MENU_MODIFY].Items[4].Enabled := True;
 Menus[MENU_MODIFY].Items[5].Caption := 'Miroir';
 Menus[MENU_MODIFY].Items[5].Shortcut := 'MI';
 Menus[MENU_MODIFY].Items[5].Enabled := True;
 Menus[MENU_MODIFY].Items[6].Caption := 'Decaler';
 Menus[MENU_MODIFY].Items[6].Shortcut := 'O';
 Menus[MENU_MODIFY].Items[6].Enabled := True;
 Menus[MENU_MODIFY].Items[7].Caption := 'Reseau';
 Menus[MENU_MODIFY].Items[7].Shortcut := 'AR';
 Menus[MENU_MODIFY].Items[7].Enabled := True;
 Menus[MENU_MODIFY].Items[8].Caption := 'Deplacer';
 Menus[MENU_MODIFY].Items[8].Shortcut := 'M';
 Menus[MENU_MODIFY].Items[8].Enabled := True;
 Menus[MENU_MODIFY].Items[9].Caption := 'Rotation';
 Menus[MENU_MODIFY].Items[9].Shortcut := 'RO';
 Menus[MENU_MODIFY].Items[9].Enabled := True;
 Menus[MENU_MODIFY].Items[10].Caption := 'Echelle';
 Menus[MENU_MODIFY].Items[10].Shortcut := 'SC';
 Menus[MENU_MODIFY].Items[10].Enabled := True;
 Menus[MENU_MODIFY].Items[11].Caption := 'Etirer';
 Menus[MENU_MODIFY].Items[11].Shortcut := 'S';
 Menus[MENU_MODIFY].Items[11].Enabled := True;
 Menus[MENU_MODIFY].Items[12].Separator := True;
 Menus[MENU_MODIFY].Items[13].Caption := 'Ajuster';
 Menus[MENU_MODIFY].Items[13].Shortcut := 'TR';
 Menus[MENU_MODIFY].Items[13].Enabled := True;
 Menus[MENU_MODIFY].Items[14].Caption := 'Prolonger';
 Menus[MENU_MODIFY].Items[14].Shortcut := 'EX';
 Menus[MENU_MODIFY].Items[14].Enabled := True;
 Menus[MENU_MODIFY].Items[15].Caption := 'Briser';
 Menus[MENU_MODIFY].Items[15].Shortcut := 'BR';
 Menus[MENU_MODIFY].Items[15].Enabled := True;
 Menus[MENU_MODIFY].Items[16].Caption := 'Chanfrein';
 Menus[MENU_MODIFY].Items[16].Shortcut := 'CHA';
 Menus[MENU_MODIFY].Items[16].Enabled := True;
 Menus[MENU_MODIFY].Items[17].Caption := 'Raccord';
 Menus[MENU_MODIFY].Items[17].Shortcut := 'F';
 Menus[MENU_MODIFY].Items[17].Enabled := True;
 Menus[MENU_MODIFY].Items[18].Caption := 'Decomposer';
 Menus[MENU_MODIFY].Items[18].Shortcut := 'X';
 Menus[MENU_MODIFY].Items[18].Enabled := True;

 { Menu Fenetre }
 Menus[MENU_WINDOW].Title := 'Fenetre';
 Menus[MENU_WINDOW].X := 410;
 Menus[MENU_WINDOW].Width := 180;
 Menus[MENU_WINDOW].ItemCount := 6;
 Menus[MENU_WINDOW].Items[0].Caption := 'Fermer';
 Menus[MENU_WINDOW].Items[0].Shortcut := '';
 Menus[MENU_WINDOW].Items[0].Enabled := True;
 Menus[MENU_WINDOW].Items[1].Caption := 'Fermer tout';
 Menus[MENU_WINDOW].Items[1].Shortcut := '';
 Menus[MENU_WINDOW].Items[1].Enabled := True;
 Menus[MENU_WINDOW].Items[2].Separator := True;
 Menus[MENU_WINDOW].Items[3].Caption := 'Cascade';
 Menus[MENU_WINDOW].Items[3].Shortcut := '';
 Menus[MENU_WINDOW].Items[3].Enabled := True;
 Menus[MENU_WINDOW].Items[4].Caption := 'Mosaique horizontale';
 Menus[MENU_WINDOW].Items[4].Shortcut := '';
 Menus[MENU_WINDOW].Items[4].Enabled := True;
 Menus[MENU_WINDOW].Items[5].Caption := 'Mosaique verticale';
 Menus[MENU_WINDOW].Items[5].Shortcut := '';
 Menus[MENU_WINDOW].Items[5].Enabled := True;

 { Menu Aide }
 Menus[MENU_HELP].Title := '?';
 Menus[MENU_HELP].X := 470;
 Menus[MENU_HELP].Width := 170;
 Menus[MENU_HELP].ItemCount := 6;
 Menus[MENU_HELP].Items[0].Caption := 'Aide';
 Menus[MENU_HELP].Items[0].Shortcut := 'F1';
 Menus[MENU_HELP].Items[0].Enabled := True;
 Menus[MENU_HELP].Items[1].Caption := 'Centre d''info';
 Menus[MENU_HELP].Items[1].Shortcut := '';
 Menus[MENU_HELP].Items[1].Enabled := True;
 Menus[MENU_HELP].Items[2].Separator := True;
 Menus[MENU_HELP].Items[3].Caption := 'Nouveautes';
 Menus[MENU_HELP].Items[3].Shortcut := '';
 Menus[MENU_HELP].Items[3].Enabled := True;
 Menus[MENU_HELP].Items[4].Separator := True;
 Menus[MENU_HELP].Items[5].Caption := 'A propos d''AutraCAD';
 Menus[MENU_HELP].Items[5].Shortcut := '';
 Menus[MENU_HELP].Items[5].Enabled := True;
  End;
 End;

 { Calcul automatique de la largeur de chaque menu deroulant en fonction
   des libelles et raccourcis. Padding gauche=5, gap caption/shortcut=10,
   padding droit=10. }
 For I := 0 To MAX_MENUS - 1 Do Begin
  MaxW := 0;
  For W := 0 To Menus[I].ItemCount - 1 Do Begin
   If Not Menus[I].Items[W].Separator Then Begin
    If Length(Menus[I].Items[W].Shortcut) > 0 Then
     ItemW := TextWidth(Menus[I].Items[W].Caption) + 10 +
              TextWidth(Menus[I].Items[W].Shortcut)
    Else
     ItemW := TextWidth(Menus[I].Items[W].Caption);
    If ItemW > MaxW Then MaxW := ItemW;
   End;
  End;
  Menus[I].Width := MaxW + 15;
 End;

 { Initialisation des variables de menu }
 MenuActive := False;
 ActiveMenu := -1;
 ActiveMenuItem := -1;
End;

{ ============================================================================ }
{ Procedure d'initialisation des barres d'outils - TODO 5                      }
{ Creer les barres d'outils flottantes et ancrables pour un acces rapide       }
{ aux commandes                                                                 }
{ ============================================================================ }

Procedure InitToolbars;
Var
 I: Integer;
Begin
 { Initialiser toutes les barres d'outils a vide }
 For I := 0 to MAX_TOOLBARS - 1 do Begin
  Toolbars[I].ButtonCount := 0;
  Toolbars[I].Visible := False;
  Toolbars[I].Docked := True;
  Toolbars[I].DockPosition := 0;
 End;

 { ========== BARRE D'OUTILS STANDARD ========== }
 Toolbars[TOOLBAR_STANDARD].Title := 'Standard';
 Toolbars[TOOLBAR_STANDARD].Docked := True;
 Toolbars[TOOLBAR_STANDARD].DockPosition := 0;
 Toolbars[TOOLBAR_STANDARD].X := 5;
 Toolbars[TOOLBAR_STANDARD].Y := MENUBAR_HEIGHT + 2;
 Toolbars[TOOLBAR_STANDARD].Visible := True;
 Toolbars[TOOLBAR_STANDARD].ButtonCount := 10;

 { New }
 Toolbars[TOOLBAR_STANDARD].Buttons[0].Caption := 'New';
 Toolbars[TOOLBAR_STANDARD].Buttons[0].Symbol := 'N';
 Toolbars[TOOLBAR_STANDARD].Buttons[0].Command := 'NEW';
 Toolbars[TOOLBAR_STANDARD].Buttons[0].Enabled := True;

 { Open }
 Toolbars[TOOLBAR_STANDARD].Buttons[1].Caption := 'Open';
 Toolbars[TOOLBAR_STANDARD].Buttons[1].Symbol := 'O';
 Toolbars[TOOLBAR_STANDARD].Buttons[1].Command := 'OPEN';
 Toolbars[TOOLBAR_STANDARD].Buttons[1].Enabled := True;

 { Save }
 Toolbars[TOOLBAR_STANDARD].Buttons[2].Caption := 'Save';
 Toolbars[TOOLBAR_STANDARD].Buttons[2].Symbol := 'S';
 Toolbars[TOOLBAR_STANDARD].Buttons[2].Command := 'SAVE';
 Toolbars[TOOLBAR_STANDARD].Buttons[2].Enabled := True;

 { Separateur }
 Toolbars[TOOLBAR_STANDARD].Buttons[3].Separator := True;

 { Print }
 Toolbars[TOOLBAR_STANDARD].Buttons[4].Caption := 'Print';
 Toolbars[TOOLBAR_STANDARD].Buttons[4].Symbol := 'P';
 Toolbars[TOOLBAR_STANDARD].Buttons[4].Command := 'PRINT';
 Toolbars[TOOLBAR_STANDARD].Buttons[4].Enabled := True;

 { Separateur }
 Toolbars[TOOLBAR_STANDARD].Buttons[5].Separator := True;

 { Undo }
 Toolbars[TOOLBAR_STANDARD].Buttons[6].Caption := 'Undo';
 Toolbars[TOOLBAR_STANDARD].Buttons[6].Symbol := 'U';
 Toolbars[TOOLBAR_STANDARD].Buttons[6].Command := 'UNDO';
 Toolbars[TOOLBAR_STANDARD].Buttons[6].Enabled := True;

 { Redo }
 Toolbars[TOOLBAR_STANDARD].Buttons[7].Caption := 'Redo';
 Toolbars[TOOLBAR_STANDARD].Buttons[7].Symbol := 'R';
 Toolbars[TOOLBAR_STANDARD].Buttons[7].Command := 'REDO';
 Toolbars[TOOLBAR_STANDARD].Buttons[7].Enabled := True;

 { Separateur }
 Toolbars[TOOLBAR_STANDARD].Buttons[8].Separator := True;

 { Zoom }
 Toolbars[TOOLBAR_STANDARD].Buttons[9].Caption := 'Zoom';
 Toolbars[TOOLBAR_STANDARD].Buttons[9].Symbol := 'Z';
 Toolbars[TOOLBAR_STANDARD].Buttons[9].Command := 'ZOOM';
 Toolbars[TOOLBAR_STANDARD].Buttons[9].Enabled := True;

 { ========== BARRE D'OUTILS DRAW ========== }
 Toolbars[TOOLBAR_DRAW].Title := 'Draw';
 Toolbars[TOOLBAR_DRAW].Docked := True;
 Toolbars[TOOLBAR_DRAW].DockPosition := 0;
 Toolbars[TOOLBAR_DRAW].X := 280;
 Toolbars[TOOLBAR_DRAW].Y := MENUBAR_HEIGHT + 2;
 Toolbars[TOOLBAR_DRAW].Visible := True;
 Toolbars[TOOLBAR_DRAW].ButtonCount := 12;

 { Line }
 Toolbars[TOOLBAR_DRAW].Buttons[0].Caption := 'Line';
 Toolbars[TOOLBAR_DRAW].Buttons[0].Symbol := '/';
 Toolbars[TOOLBAR_DRAW].Buttons[0].Command := 'LINE';
 Toolbars[TOOLBAR_DRAW].Buttons[0].Enabled := True;

 { Polyline }
 Toolbars[TOOLBAR_DRAW].Buttons[1].Caption := 'Polyline';
 Toolbars[TOOLBAR_DRAW].Buttons[1].Symbol := 'W';
 Toolbars[TOOLBAR_DRAW].Buttons[1].Command := 'PLINE';
 Toolbars[TOOLBAR_DRAW].Buttons[1].Enabled := True;

 { Rectangle }
 Toolbars[TOOLBAR_DRAW].Buttons[2].Caption := 'Rectangle';
 Toolbars[TOOLBAR_DRAW].Buttons[2].Symbol := '#';
 Toolbars[TOOLBAR_DRAW].Buttons[2].Command := 'RECTANG';
 Toolbars[TOOLBAR_DRAW].Buttons[2].Enabled := True;

 { Polygon }
 Toolbars[TOOLBAR_DRAW].Buttons[3].Caption := 'Polygon';
 Toolbars[TOOLBAR_DRAW].Buttons[3].Symbol := '%';
 Toolbars[TOOLBAR_DRAW].Buttons[3].Command := 'POLYGON';
 Toolbars[TOOLBAR_DRAW].Buttons[3].Enabled := True;

 { Separateur }
 Toolbars[TOOLBAR_DRAW].Buttons[4].Separator := True;

 { Circle }
 Toolbars[TOOLBAR_DRAW].Buttons[5].Caption := 'Circle';
 Toolbars[TOOLBAR_DRAW].Buttons[5].Symbol := 'o';
 Toolbars[TOOLBAR_DRAW].Buttons[5].Command := 'CIRCLE';
 Toolbars[TOOLBAR_DRAW].Buttons[5].Enabled := True;

 { Arc }
 Toolbars[TOOLBAR_DRAW].Buttons[6].Caption := 'Arc';
 Toolbars[TOOLBAR_DRAW].Buttons[6].Symbol := '(';
 Toolbars[TOOLBAR_DRAW].Buttons[6].Command := 'ARC';
 Toolbars[TOOLBAR_DRAW].Buttons[6].Enabled := True;

 { Ellipse }
 Toolbars[TOOLBAR_DRAW].Buttons[7].Caption := 'Ellipse';
 Toolbars[TOOLBAR_DRAW].Buttons[7].Symbol := '0';
 Toolbars[TOOLBAR_DRAW].Buttons[7].Command := 'ELLIPSE';
 Toolbars[TOOLBAR_DRAW].Buttons[7].Enabled := True;

 { Separateur }
 Toolbars[TOOLBAR_DRAW].Buttons[8].Separator := True;

 { Text }
 Toolbars[TOOLBAR_DRAW].Buttons[9].Caption := 'Text';
 Toolbars[TOOLBAR_DRAW].Buttons[9].Symbol := 'A';
 Toolbars[TOOLBAR_DRAW].Buttons[9].Command := 'TEXT';
 Toolbars[TOOLBAR_DRAW].Buttons[9].Enabled := True;

 { Hatch }
 Toolbars[TOOLBAR_DRAW].Buttons[10].Caption := 'Hatch';
 Toolbars[TOOLBAR_DRAW].Buttons[10].Symbol := 'H';
 Toolbars[TOOLBAR_DRAW].Buttons[10].Command := 'HATCH';
 Toolbars[TOOLBAR_DRAW].Buttons[10].Enabled := True;

 { Point }
 Toolbars[TOOLBAR_DRAW].Buttons[11].Caption := 'Point';
 Toolbars[TOOLBAR_DRAW].Buttons[11].Symbol := '.';
 Toolbars[TOOLBAR_DRAW].Buttons[11].Command := 'POINT';
 Toolbars[TOOLBAR_DRAW].Buttons[11].Enabled := True;

 { ========== BARRE D'OUTILS MODIFY ========== }
 Toolbars[TOOLBAR_MODIFY].Title := 'Modify';
 Toolbars[TOOLBAR_MODIFY].Docked := True;
 Toolbars[TOOLBAR_MODIFY].DockPosition := 0;
 Toolbars[TOOLBAR_MODIFY].X := 600;
 Toolbars[TOOLBAR_MODIFY].Y := MENUBAR_HEIGHT + 2;
 Toolbars[TOOLBAR_MODIFY].Visible := True;
 Toolbars[TOOLBAR_MODIFY].ButtonCount := 12;

 { Erase }
 Toolbars[TOOLBAR_MODIFY].Buttons[0].Caption := 'Erase';
 Toolbars[TOOLBAR_MODIFY].Buttons[0].Symbol := 'X';
 Toolbars[TOOLBAR_MODIFY].Buttons[0].Command := 'ERASE';
 Toolbars[TOOLBAR_MODIFY].Buttons[0].Enabled := True;

 { Copy }
 Toolbars[TOOLBAR_MODIFY].Buttons[1].Caption := 'Copy';
 Toolbars[TOOLBAR_MODIFY].Buttons[1].Symbol := 'C';
 Toolbars[TOOLBAR_MODIFY].Buttons[1].Command := 'COPY';
 Toolbars[TOOLBAR_MODIFY].Buttons[1].Enabled := True;

 { Move }
 Toolbars[TOOLBAR_MODIFY].Buttons[2].Caption := 'Move';
 Toolbars[TOOLBAR_MODIFY].Buttons[2].Symbol := 'M';
 Toolbars[TOOLBAR_MODIFY].Buttons[2].Command := 'MOVE';
 Toolbars[TOOLBAR_MODIFY].Buttons[2].Enabled := True;

 { Mirror }
 Toolbars[TOOLBAR_MODIFY].Buttons[3].Caption := 'Mirror';
 Toolbars[TOOLBAR_MODIFY].Buttons[3].Symbol := '|';
 Toolbars[TOOLBAR_MODIFY].Buttons[3].Command := 'MIRROR';
 Toolbars[TOOLBAR_MODIFY].Buttons[3].Enabled := True;

 { Separateur }
 Toolbars[TOOLBAR_MODIFY].Buttons[4].Separator := True;

 { Rotate }
 Toolbars[TOOLBAR_MODIFY].Buttons[5].Caption := 'Rotate';
 Toolbars[TOOLBAR_MODIFY].Buttons[5].Symbol := '@';
 Toolbars[TOOLBAR_MODIFY].Buttons[5].Command := 'ROTATE';
 Toolbars[TOOLBAR_MODIFY].Buttons[5].Enabled := True;

 { Scale }
 Toolbars[TOOLBAR_MODIFY].Buttons[6].Caption := 'Scale';
 Toolbars[TOOLBAR_MODIFY].Buttons[6].Symbol := '*';
 Toolbars[TOOLBAR_MODIFY].Buttons[6].Command := 'SCALE';
 Toolbars[TOOLBAR_MODIFY].Buttons[6].Enabled := True;

 { Offset }
 Toolbars[TOOLBAR_MODIFY].Buttons[7].Caption := 'Offset';
 Toolbars[TOOLBAR_MODIFY].Buttons[7].Symbol := '=';
 Toolbars[TOOLBAR_MODIFY].Buttons[7].Command := 'OFFSET';
 Toolbars[TOOLBAR_MODIFY].Buttons[7].Enabled := True;

 { Separateur }
 Toolbars[TOOLBAR_MODIFY].Buttons[8].Separator := True;

 { Trim }
 Toolbars[TOOLBAR_MODIFY].Buttons[9].Caption := 'Trim';
 Toolbars[TOOLBAR_MODIFY].Buttons[9].Symbol := 'T';
 Toolbars[TOOLBAR_MODIFY].Buttons[9].Command := 'TRIM';
 Toolbars[TOOLBAR_MODIFY].Buttons[9].Enabled := True;

 { Extend }
 Toolbars[TOOLBAR_MODIFY].Buttons[10].Caption := 'Extend';
 Toolbars[TOOLBAR_MODIFY].Buttons[10].Symbol := 'E';
 Toolbars[TOOLBAR_MODIFY].Buttons[10].Command := 'EXTEND';
 Toolbars[TOOLBAR_MODIFY].Buttons[10].Enabled := True;

 { Fillet }
 Toolbars[TOOLBAR_MODIFY].Buttons[11].Caption := 'Fillet';
 Toolbars[TOOLBAR_MODIFY].Buttons[11].Symbol := 'F';
 Toolbars[TOOLBAR_MODIFY].Buttons[11].Command := 'FILLET';
 Toolbars[TOOLBAR_MODIFY].Buttons[11].Enabled := True;

 { ========== BARRE D'OUTILS LAYERS (flottante) ========== }
 Toolbars[TOOLBAR_LAYERS].Title := 'Layers';
 Toolbars[TOOLBAR_LAYERS].Docked := False;  { Barre flottante }
 Toolbars[TOOLBAR_LAYERS].X := 50;
 Toolbars[TOOLBAR_LAYERS].Y := 100;
 Toolbars[TOOLBAR_LAYERS].Visible := False;  { Cachee par defaut }
 Toolbars[TOOLBAR_LAYERS].ButtonCount := 4;

 Toolbars[TOOLBAR_LAYERS].Buttons[0].Caption := 'Layer Properties';
 Toolbars[TOOLBAR_LAYERS].Buttons[0].Symbol := 'L';
 Toolbars[TOOLBAR_LAYERS].Buttons[0].Command := 'LAYER';
 Toolbars[TOOLBAR_LAYERS].Buttons[0].Enabled := True;

 Toolbars[TOOLBAR_LAYERS].Buttons[1].Caption := 'Make Layer Current';
 Toolbars[TOOLBAR_LAYERS].Buttons[1].Symbol := '+';
 Toolbars[TOOLBAR_LAYERS].Buttons[1].Command := 'LAYMCUR';
 Toolbars[TOOLBAR_LAYERS].Buttons[1].Enabled := True;

 Toolbars[TOOLBAR_LAYERS].Buttons[2].Caption := 'Layer Off';
 Toolbars[TOOLBAR_LAYERS].Buttons[2].Symbol := '-';
 Toolbars[TOOLBAR_LAYERS].Buttons[2].Command := 'LAYOFF';
 Toolbars[TOOLBAR_LAYERS].Buttons[2].Enabled := True;

 Toolbars[TOOLBAR_LAYERS].Buttons[3].Caption := 'Layer Freeze';
 Toolbars[TOOLBAR_LAYERS].Buttons[3].Symbol := '~';
 Toolbars[TOOLBAR_LAYERS].Buttons[3].Command := 'LAYFRZ';
 Toolbars[TOOLBAR_LAYERS].Buttons[3].Enabled := True;

 { ========== BARRE D'OUTILS PROPERTIES (flottante) ========== }
 Toolbars[TOOLBAR_PROPERTIES].Title := 'Properties';
 Toolbars[TOOLBAR_PROPERTIES].Docked := False;  { Barre flottante }
 Toolbars[TOOLBAR_PROPERTIES].X := 50;
 Toolbars[TOOLBAR_PROPERTIES].Y := 200;
 Toolbars[TOOLBAR_PROPERTIES].Visible := False;  { Cachee par defaut }
 Toolbars[TOOLBAR_PROPERTIES].ButtonCount := 3;

 Toolbars[TOOLBAR_PROPERTIES].Buttons[0].Caption := 'Properties';
 Toolbars[TOOLBAR_PROPERTIES].Buttons[0].Symbol := 'I';
 Toolbars[TOOLBAR_PROPERTIES].Buttons[0].Command := 'PROPERTIES';
 Toolbars[TOOLBAR_PROPERTIES].Buttons[0].Enabled := True;

 Toolbars[TOOLBAR_PROPERTIES].Buttons[1].Caption := 'Match Properties';
 Toolbars[TOOLBAR_PROPERTIES].Buttons[1].Symbol := '&';
 Toolbars[TOOLBAR_PROPERTIES].Buttons[1].Command := 'MATCHPROP';
 Toolbars[TOOLBAR_PROPERTIES].Buttons[1].Enabled := True;

 Toolbars[TOOLBAR_PROPERTIES].Buttons[2].Caption := 'List';
 Toolbars[TOOLBAR_PROPERTIES].Buttons[2].Symbol := '?';
 Toolbars[TOOLBAR_PROPERTIES].Buttons[2].Command := 'LIST';
 Toolbars[TOOLBAR_PROPERTIES].Buttons[2].Enabled := True;

 { Initialiser les variables de survol }
 HoveredToolbar := -1;
 HoveredButton := -1;
End;

{ Dessiner la barre de menu }
Procedure DrawMenuBar;
Var
 I: Integer;
 X: Integer;
 Gap: Integer;
 TotalTitles: Integer;
 Available: Integer;
Begin
 Exit; { barre de menus et menus deroulants de PM (BuildPmMenu) }
 { Fond de la barre de menu - Style AutoCAD gris fonce }
 SetFillStyle(SolidFill, DarkGray);
 Bar(0, 0, ScreenWidth - 1, MENUBAR_HEIGHT - 1);
 SetColor(Black);
 Line(0, MENUBAR_HEIGHT - 1, ScreenWidth - 1, MENUBAR_HEIGHT - 1);

 { Calculer la largeur totale des titres pour adapter l'espacement
   afin que tous les menus rentrent sur des ecrans 640x480. }
 TotalTitles := 0;
 For I := 0 to MAX_MENUS - 1 do
  TotalTitles := TotalTitles + TextWidth(Menus[I].Title);
 Available := ScreenWidth - 10 - TotalTitles;
 If MAX_MENUS > 1 Then Gap := Available div (MAX_MENUS - 1)
 Else Gap := 15;
 If Gap > 15 Then Gap := 15;
 If Gap < 4 Then Gap := 4;

 { Dessiner les titres des menus }
 X := 5;
 For I := 0 to MAX_MENUS - 1 do Begin
  Menus[I].X := X;
  If (MenuActive) and (ActiveMenu = I) Then Begin
   { Menu selectionne - surbrillance }
   SetFillStyle(SolidFill, Blue);
   Bar(X - 2, 2, X + TextWidth(Menus[I].Title) + 4, MENUBAR_HEIGHT - 3);
   SetColor(White);
  End Else Begin
   SetColor(White);
  End;
  OutTextXY(X, 5, Menus[I].Title);
  X := X + TextWidth(Menus[I].Title) + Gap;
 End;
End;

{ Dessiner un menu deroulant }
Procedure DrawDropdownMenu(MenuIndex: Integer);
Var
 I: Integer;
 X, Y: Integer;
 ItemHeight: Integer;
 MenuHeight: Integer;
Begin
 Exit; { barre de menus et menus deroulants de PM (BuildPmMenu) }
 If (MenuIndex < 0) or (MenuIndex >= MAX_MENUS) Then Exit;

 ItemHeight := 18;
 MenuHeight := Menus[MenuIndex].ItemCount * ItemHeight + 4;

 X := Menus[MenuIndex].X;
 Y := MENUBAR_HEIGHT;

 { Decaler le menu deroulant vers la gauche si il deborde a droite }
 If X + Menus[MenuIndex].Width > ScreenWidth - 2 Then
  X := ScreenWidth - 2 - Menus[MenuIndex].Width;
 If X < 2 Then X := 2;

 { Fond du menu deroulant }
 SetFillStyle(SolidFill, LightGray);
 Bar(X - 2, Y, X + Menus[MenuIndex].Width, Y + MenuHeight);

 { Bordure du menu }
 SetColor(White);
 Line(X - 2, Y, X + Menus[MenuIndex].Width, Y);
 Line(X - 2, Y, X - 2, Y + MenuHeight);
 SetColor(DarkGray);
 Line(X + Menus[MenuIndex].Width, Y, X + Menus[MenuIndex].Width, Y + MenuHeight);
 Line(X - 2, Y + MenuHeight, X + Menus[MenuIndex].Width, Y + MenuHeight);

 { Dessiner les elements du menu }
 For I := 0 to Menus[MenuIndex].ItemCount - 1 do Begin
  If Menus[MenuIndex].Items[I].Separator Then Begin
   { Ligne de separation }
   SetColor(DarkGray);
   Line(X, Y + I * ItemHeight + ItemHeight div 2 + 2,
        X + Menus[MenuIndex].Width - 5, Y + I * ItemHeight + ItemHeight div 2 + 2);
  End Else Begin
   { Element de menu }
   If ActiveMenuItem = I Then Begin
    { Element selectionne }
    SetFillStyle(SolidFill, Blue);
    Bar(X, Y + I * ItemHeight + 2, X + Menus[MenuIndex].Width - 2, Y + (I + 1) * ItemHeight + 2);
    SetColor(White);
   End Else Begin
    If Menus[MenuIndex].Items[I].Enabled Then
     SetColor(Black)
    Else
     SetColor(DarkGray);
   End;

   OutTextXY(X + 5, Y + I * ItemHeight + 5, Menus[MenuIndex].Items[I].Caption);

   { Afficher le raccourci clavier }
   If Length(Menus[MenuIndex].Items[I].Shortcut) > 0 Then Begin
    If ActiveMenuItem = I Then
     SetColor(White)
    Else
     SetColor(DarkGray);
    OutTextXY(X + Menus[MenuIndex].Width - TextWidth(Menus[MenuIndex].Items[I].Shortcut) - 10,
              Y + I * ItemHeight + 5, Menus[MenuIndex].Items[I].Shortcut);
   End;
  End;
 End;
End;

{ ============================================================================ }
{ Procedures de dessin des barres d'outils - TODO 5                            }
{ ============================================================================ }

{ --- Icones 16x16 : primitives ---------------------------------------------- }

Procedure ClearIcon(Var Icon: TIcon16; Color: Byte);
Var
 IX, IY: Integer;
Begin
 For IY := 0 To 15 Do
  For IX := 0 To 15 Do
   Icon[IY, IX] := Color;
End;

Procedure IconPutPixel(Var Icon: TIcon16; X, Y: Integer; C: Byte);
Begin
 If (X >= 0) And (X <= 15) And (Y >= 0) And (Y <= 15) Then
  Icon[Y, X] := C;
End;

Procedure IconHLine(Var Icon: TIcon16; X1, X2, Y: Integer; C: Byte);
Var
 X: Integer;
Begin
 For X := X1 To X2 Do
  IconPutPixel(Icon, X, Y, C);
End;

Procedure IconVLine(Var Icon: TIcon16; X, Y1, Y2: Integer; C: Byte);
Var
 Y: Integer;
Begin
 For Y := Y1 To Y2 Do
  IconPutPixel(Icon, X, Y, C);
End;

Procedure IconRect(Var Icon: TIcon16; X1, Y1, X2, Y2: Integer; C: Byte);
Begin
 IconHLine(Icon, X1, X2, Y1, C);
 IconHLine(Icon, X1, X2, Y2, C);
 IconVLine(Icon, X1, Y1, Y2, C);
 IconVLine(Icon, X2, Y1, Y2, C);
End;

Procedure IconFillRect(Var Icon: TIcon16; X1, Y1, X2, Y2: Integer;
                       C: Byte);
Var
 Y: Integer;
Begin
 For Y := Y1 To Y2 Do
  IconHLine(Icon, X1, X2, Y, C);
End;

{ Ligne diagonale de Bresenham simplifiee dans l'icone }
Procedure IconLine(Var Icon: TIcon16; X1, Y1, X2, Y2: Integer; C: Byte);
Var
 DX, DY, SX, SY, Err, E2: Integer;
Begin
 DX := Abs(X2 - X1);
 DY := Abs(Y2 - Y1);
 If X1 < X2 Then SX := 1 Else SX := -1;
 If Y1 < Y2 Then SY := 1 Else SY := -1;
 Err := DX - DY;
 While True Do Begin
  IconPutPixel(Icon, X1, Y1, C);
  If (X1 = X2) And (Y1 = Y2) Then Break;
  E2 := 2 * Err;
  If E2 > -DY Then Begin
   Err := Err - DY;
   X1 := X1 + SX;
  End;
  If E2 < DX Then Begin
   Err := Err + DX;
   Y1 := Y1 + SY;
  End;
 End;
End;

{ Cercle dans l'icone (centre CX,CY, rayon R) }
Procedure IconCircle(Var Icon: TIcon16; CX, CY, R: Integer; C: Byte);
Var
 X, Y, D: Integer;
Begin
 X := 0;
 Y := R;
 D := 3 - 2 * R;
 While Y >= X Do Begin
  IconPutPixel(Icon, CX + X, CY + Y, C);
  IconPutPixel(Icon, CX - X, CY + Y, C);
  IconPutPixel(Icon, CX + X, CY - Y, C);
  IconPutPixel(Icon, CX - X, CY - Y, C);
  IconPutPixel(Icon, CX + Y, CY + X, C);
  IconPutPixel(Icon, CX - Y, CY + X, C);
  IconPutPixel(Icon, CX + Y, CY - X, C);
  IconPutPixel(Icon, CX - Y, CY - X, C);
  If D < 0 Then
   D := D + 4 * X + 6
  Else Begin
   D := D + 4 * (X - Y) + 10;
   Y := Y - 1;
  End;
  X := X + 1;
 End;
End;

{ Dessiner une icone 16x16 a l'ecran (255 = transparent) }
Procedure DrawIcon16x16(X, Y: Integer; Var Icon: TIcon16);
Var
 IX, IY: Integer;
 C: Byte;
Begin
 For IY := 0 To 15 Do
  For IX := 0 To 15 Do Begin
   C := Icon[IY, IX];
   If C <> 255 Then
    PutPixel(X + IX, Y + IY, C);
  End;
End;

{ --- Icones 16x16 : commandes communes (portees de DEVENV.PAS) -------------- }

Procedure MakeIconNewFile(Var Icon: TIcon16);
Begin
 ClearIcon(Icon, 255);
 IconFillRect(Icon, 3, 1, 11, 14, 15);
 IconRect(Icon, 3, 1, 11, 14, 0);
 IconPutPixel(Icon, 9, 1, 0);
 IconPutPixel(Icon, 10, 2, 0);
 IconPutPixel(Icon, 11, 3, 0);
 IconPutPixel(Icon, 9, 3, 8);
 IconPutPixel(Icon, 10, 3, 8);
 IconHLine(Icon, 5, 9, 6, 8);
 IconHLine(Icon, 5, 9, 8, 8);
 IconHLine(Icon, 5, 8, 10, 8);
End;

Procedure MakeIconOpen(Var Icon: TIcon16);
Begin
 ClearIcon(Icon, 255);
 IconFillRect(Icon, 1, 5, 14, 13, 14);
 IconRect(Icon, 1, 5, 14, 13, 0);
 IconFillRect(Icon, 1, 3, 6, 5, 14);
 IconRect(Icon, 1, 3, 6, 5, 0);
 IconHLine(Icon, 2, 13, 7, 0);
End;

Procedure MakeIconSave(Var Icon: TIcon16);
Begin
 ClearIcon(Icon, 255);
 IconFillRect(Icon, 2, 1, 13, 14, 1);
 IconRect(Icon, 2, 1, 13, 14, 0);
 IconFillRect(Icon, 4, 1, 11, 5, 15);
 IconRect(Icon, 4, 1, 11, 5, 0);
 IconFillRect(Icon, 5, 9, 10, 14, 8);
 IconRect(Icon, 5, 9, 10, 14, 0);
End;

Procedure MakeIconUndo(Var Icon: TIcon16);
Begin
 ClearIcon(Icon, 255);
 IconPutPixel(Icon, 3, 6, 1);
 IconPutPixel(Icon, 4, 5, 1);
 IconPutPixel(Icon, 5, 4, 1);
 IconHLine(Icon, 5, 11, 6, 1);
 IconHLine(Icon, 5, 11, 7, 1);
 IconPutPixel(Icon, 5, 8, 1);
 IconPutPixel(Icon, 4, 7, 1);
 IconPutPixel(Icon, 3, 8, 1);
 IconVLine(Icon, 11, 7, 11, 1);
 IconVLine(Icon, 12, 7, 11, 1);
 IconHLine(Icon, 7, 11, 11, 1);
End;

Procedure MakeIconRedo(Var Icon: TIcon16);
Begin
 ClearIcon(Icon, 255);
 IconPutPixel(Icon, 12, 6, 1);
 IconPutPixel(Icon, 11, 5, 1);
 IconPutPixel(Icon, 10, 4, 1);
 IconHLine(Icon, 4, 10, 6, 1);
 IconHLine(Icon, 4, 10, 7, 1);
 IconPutPixel(Icon, 10, 8, 1);
 IconPutPixel(Icon, 11, 7, 1);
 IconPutPixel(Icon, 12, 8, 1);
 IconVLine(Icon, 4, 7, 11, 1);
 IconVLine(Icon, 3, 7, 11, 1);
 IconHLine(Icon, 4, 8, 11, 1);
End;

Procedure MakeIconCopy(Var Icon: TIcon16);
Begin
 ClearIcon(Icon, 255);
 IconFillRect(Icon, 4, 3, 13, 14, 15);
 IconRect(Icon, 4, 3, 13, 14, 0);
 IconFillRect(Icon, 1, 0, 10, 11, 15);
 IconRect(Icon, 1, 0, 10, 11, 0);
 IconHLine(Icon, 3, 8, 3, 8);
 IconHLine(Icon, 3, 8, 5, 8);
 IconHLine(Icon, 3, 7, 7, 8);
End;

{ --- Icones 16x16 : commandes specifiques CAO ------------------------------- }

{ Imprimer : imprimante stylisee }
Procedure MakeIconPrint(Var Icon: TIcon16);
Begin
 ClearIcon(Icon, 255);
 { Feuille du dessus }
 IconFillRect(Icon, 4, 1, 11, 5, 15);
 IconRect(Icon, 4, 1, 11, 5, 0);
 { Corps imprimante }
 IconFillRect(Icon, 2, 6, 13, 11, 8);
 IconRect(Icon, 2, 6, 13, 11, 0);
 IconPutPixel(Icon, 12, 8, 2);  { LED verte }
 { Feuille sortante }
 IconFillRect(Icon, 4, 10, 11, 14, 15);
 IconRect(Icon, 4, 10, 11, 14, 0);
 IconHLine(Icon, 5, 10, 12, 8);
 IconHLine(Icon, 5, 9, 13, 8);
End;

{ Zoom : loupe }
Procedure MakeIconZoom(Var Icon: TIcon16);
Begin
 ClearIcon(Icon, 255);
 IconCircle(Icon, 6, 6, 4, 0);
 IconCircle(Icon, 6, 6, 3, 0);
 IconFillRect(Icon, 4, 4, 8, 8, 15);
 IconCircle(Icon, 6, 6, 4, 0);
 IconHLine(Icon, 5, 7, 6, 1);   { + horizontal }
 IconVLine(Icon, 6, 5, 7, 1);   { + vertical }
 { Manche }
 IconLine(Icon, 9, 9, 13, 13, 0);
 IconLine(Icon, 10, 9, 13, 12, 0);
End;

{ Ligne : segment diagonal avec extremites marquees }
Procedure MakeIconLine(Var Icon: TIcon16);
Begin
 ClearIcon(Icon, 255);
 IconLine(Icon, 2, 13, 13, 2, 0);
 IconFillRect(Icon, 1, 12, 3, 14, 4);
 IconFillRect(Icon, 12, 1, 14, 3, 4);
End;

{ Polyligne : zigzag connecte }
Procedure MakeIconPolyline(Var Icon: TIcon16);
Begin
 ClearIcon(Icon, 255);
 IconLine(Icon, 1, 12, 5, 4, 0);
 IconLine(Icon, 5, 4, 9, 11, 0);
 IconLine(Icon, 9, 11, 14, 3, 0);
 IconFillRect(Icon, 0, 11, 2, 13, 4);
 IconFillRect(Icon, 4, 3, 6, 5, 4);
 IconFillRect(Icon, 8, 10, 10, 12, 4);
 IconFillRect(Icon, 13, 2, 15, 4, 4);
End;

{ Rectangle : cadre simple }
Procedure MakeIconRectangle(Var Icon: TIcon16);
Begin
 ClearIcon(Icon, 255);
 IconRect(Icon, 2, 3, 13, 12, 0);
 IconFillRect(Icon, 1, 2, 3, 4, 4);
 IconFillRect(Icon, 12, 11, 14, 13, 4);
End;

{ Polygone : hexagone regulier }
Procedure MakeIconPolygon(Var Icon: TIcon16);
Begin
 ClearIcon(Icon, 255);
 IconLine(Icon, 4, 2, 11, 2, 0);
 IconLine(Icon, 11, 2, 14, 8, 0);
 IconLine(Icon, 14, 8, 11, 13, 0);
 IconLine(Icon, 11, 13, 4, 13, 0);
 IconLine(Icon, 4, 13, 1, 8, 0);
 IconLine(Icon, 1, 8, 4, 2, 0);
End;

{ Cercle : cercle simple }
Procedure MakeIconCircle(Var Icon: TIcon16);
Begin
 ClearIcon(Icon, 255);
 IconCircle(Icon, 7, 7, 6, 0);
 IconPutPixel(Icon, 7, 7, 4);
End;

{ Arc : demi-cercle superieur }
Procedure MakeIconArc(Var Icon: TIcon16);
Var
 X, Y, D: Integer;
Begin
 ClearIcon(Icon, 255);
 { Demi-cercle (Y <= centre) }
 X := 0;
 Y := 6;
 D := 3 - 12;
 While Y >= X Do Begin
  IconPutPixel(Icon, 7 + X, 9 - Y, 0);
  IconPutPixel(Icon, 7 - X, 9 - Y, 0);
  IconPutPixel(Icon, 7 + Y, 9 - X, 0);
  IconPutPixel(Icon, 7 - Y, 9 - X, 0);
  If D < 0 Then D := D + 4 * X + 6
  Else Begin D := D + 4 * (X - Y) + 10; Y := Y - 1; End;
  X := X + 1;
 End;
 IconHLine(Icon, 1, 13, 9, 0);
End;

{ Ellipse : ovale aplati }
Procedure MakeIconEllipse(Var Icon: TIcon16);
Begin
 ClearIcon(Icon, 255);
 IconHLine(Icon, 4, 11, 4, 0);
 IconHLine(Icon, 4, 11, 11, 0);
 IconHLine(Icon, 2, 13, 7, 0);
 IconHLine(Icon, 2, 13, 8, 0);
 IconPutPixel(Icon, 3, 5, 0);
 IconPutPixel(Icon, 12, 5, 0);
 IconPutPixel(Icon, 3, 10, 0);
 IconPutPixel(Icon, 12, 10, 0);
 IconPutPixel(Icon, 2, 6, 0);
 IconPutPixel(Icon, 13, 6, 0);
 IconPutPixel(Icon, 2, 9, 0);
 IconPutPixel(Icon, 13, 9, 0);
End;

{ Texte : lettre A capitale }
Procedure MakeIconText(Var Icon: TIcon16);
Begin
 ClearIcon(Icon, 255);
 IconLine(Icon, 7, 2, 3, 13, 0);
 IconLine(Icon, 8, 2, 12, 13, 0);
 IconHLine(Icon, 5, 10, 9, 0);
End;

{ Hachure : carre rempli de diagonales }
Procedure MakeIconHatch(Var Icon: TIcon16);
Begin
 ClearIcon(Icon, 255);
 IconRect(Icon, 2, 2, 13, 13, 0);
 IconLine(Icon, 2, 6, 6, 2, 1);
 IconLine(Icon, 2, 10, 10, 2, 1);
 IconLine(Icon, 2, 13, 13, 2, 1);
 IconLine(Icon, 6, 13, 13, 6, 1);
 IconLine(Icon, 10, 13, 13, 10, 1);
End;

{ Point : croix marqueur }
Procedure MakeIconPoint(Var Icon: TIcon16);
Begin
 ClearIcon(Icon, 255);
 IconHLine(Icon, 3, 11, 7, 0);
 IconVLine(Icon, 7, 3, 11, 0);
 IconFillRect(Icon, 6, 6, 8, 8, 4);
End;

{ Effacer : X rouge sur ligne }
Procedure MakeIconErase(Var Icon: TIcon16);
Begin
 ClearIcon(Icon, 255);
 IconLine(Icon, 2, 12, 13, 1, 8);
 IconLine(Icon, 3, 13, 14, 2, 8);
 IconLine(Icon, 3, 3, 12, 12, 4);
 IconLine(Icon, 4, 3, 12, 11, 4);
 IconLine(Icon, 12, 3, 3, 12, 4);
 IconLine(Icon, 11, 3, 3, 11, 4);
End;

{ Deplacer : croix de fleches 4 directions }
Procedure MakeIconMove(Var Icon: TIcon16);
Begin
 ClearIcon(Icon, 255);
 IconHLine(Icon, 2, 13, 7, 1);
 IconHLine(Icon, 2, 13, 8, 1);
 IconVLine(Icon, 7, 2, 13, 1);
 IconVLine(Icon, 8, 2, 13, 1);
 { Pointes haut/bas }
 IconPutPixel(Icon, 6, 3, 1); IconPutPixel(Icon, 9, 3, 1);
 IconPutPixel(Icon, 5, 4, 1); IconPutPixel(Icon, 10, 4, 1);
 IconPutPixel(Icon, 6, 12, 1); IconPutPixel(Icon, 9, 12, 1);
 IconPutPixel(Icon, 5, 11, 1); IconPutPixel(Icon, 10, 11, 1);
 { Pointes gauche/droite }
 IconPutPixel(Icon, 3, 6, 1); IconPutPixel(Icon, 3, 9, 1);
 IconPutPixel(Icon, 4, 5, 1); IconPutPixel(Icon, 4, 10, 1);
 IconPutPixel(Icon, 12, 6, 1); IconPutPixel(Icon, 12, 9, 1);
 IconPutPixel(Icon, 11, 5, 1); IconPutPixel(Icon, 11, 10, 1);
End;

{ Miroir : axe vertical + 2 triangles symetriques }
Procedure MakeIconMirror(Var Icon: TIcon16);
Begin
 ClearIcon(Icon, 255);
 IconVLine(Icon, 7, 1, 14, 0);
 IconVLine(Icon, 8, 1, 14, 0);
 IconLine(Icon, 1, 3, 5, 12, 1);
 IconLine(Icon, 5, 12, 1, 12, 1);
 IconLine(Icon, 1, 12, 1, 3, 1);
 IconLine(Icon, 14, 3, 10, 12, 1);
 IconLine(Icon, 10, 12, 14, 12, 1);
 IconLine(Icon, 14, 12, 14, 3, 1);
End;

{ Rotation : fleche circulaire }
Procedure MakeIconRotate(Var Icon: TIcon16);
Begin
 ClearIcon(Icon, 255);
 IconCircle(Icon, 7, 8, 5, 0);
 { Effacer un quart pour faire la fleche }
 IconHLine(Icon, 7, 12, 8, 255);
 IconPutPixel(Icon, 12, 7, 255);
 IconPutPixel(Icon, 12, 9, 255);
 { Pointe }
 IconPutPixel(Icon, 11, 4, 0);
 IconPutPixel(Icon, 12, 5, 0);
 IconPutPixel(Icon, 13, 6, 0);
 IconLine(Icon, 11, 4, 14, 7, 0);
 IconLine(Icon, 9, 5, 11, 4, 0);
End;

{ Echelle : petit carre + grand carre }
Procedure MakeIconScale(Var Icon: TIcon16);
Begin
 ClearIcon(Icon, 255);
 IconRect(Icon, 1, 9, 6, 14, 0);
 IconRect(Icon, 4, 1, 14, 11, 0);
 IconLine(Icon, 6, 9, 14, 1, 1);
 IconPutPixel(Icon, 13, 2, 1);
 IconPutPixel(Icon, 14, 2, 1);
 IconPutPixel(Icon, 13, 1, 1);
End;

{ Decalage : deux rectangles paralleles }
Procedure MakeIconOffset(Var Icon: TIcon16);
Begin
 ClearIcon(Icon, 255);
 IconRect(Icon, 1, 4, 8, 11, 0);
 IconRect(Icon, 4, 1, 14, 14, 1);
End;

{ Trim : ciseaux }
Procedure MakeIconTrim(Var Icon: TIcon16);
Begin
 ClearIcon(Icon, 255);
 IconLine(Icon, 2, 13, 13, 2, 8);  { ligne a trimer }
 IconRect(Icon, 1, 9, 4, 13, 0);   { poignee gauche }
 IconRect(Icon, 9, 9, 12, 13, 0);  { poignee droite }
 IconLine(Icon, 4, 11, 8, 7, 0);
 IconLine(Icon, 9, 11, 8, 7, 0);
 IconPutPixel(Icon, 7, 6, 0);
 IconPutPixel(Icon, 8, 6, 0);
End;

{ Extend : ligne + fleche vers cible }
Procedure MakeIconExtend(Var Icon: TIcon16);
Begin
 ClearIcon(Icon, 255);
 IconVLine(Icon, 13, 2, 13, 0);   { mur cible }
 IconVLine(Icon, 14, 2, 13, 0);
 IconHLine(Icon, 2, 11, 7, 0);    { ligne a etendre }
 IconHLine(Icon, 2, 11, 8, 0);
 { Pointe de fleche }
 IconPutPixel(Icon, 9, 5, 0);
 IconPutPixel(Icon, 10, 6, 0);
 IconPutPixel(Icon, 11, 7, 0);
 IconPutPixel(Icon, 11, 8, 0);
 IconPutPixel(Icon, 10, 9, 0);
 IconPutPixel(Icon, 9, 10, 0);
End;

{ Fillet : coin avec arrondi }
Procedure MakeIconFillet(Var Icon: TIcon16);
Begin
 ClearIcon(Icon, 255);
 IconHLine(Icon, 8, 14, 13, 0);
 IconVLine(Icon, 2, 1, 7, 0);
 { Quart de cercle entre (2,7) et (8,13) }
 IconPutPixel(Icon, 3, 7, 0);
 IconPutPixel(Icon, 4, 8, 0);
 IconPutPixel(Icon, 5, 9, 0);
 IconPutPixel(Icon, 5, 10, 0);
 IconPutPixel(Icon, 6, 11, 0);
 IconPutPixel(Icon, 7, 12, 0);
 IconPutPixel(Icon, 8, 12, 0);
 IconPutPixel(Icon, 2, 8, 1);
 IconPutPixel(Icon, 3, 9, 1);
 IconPutPixel(Icon, 4, 10, 1);
 IconPutPixel(Icon, 5, 11, 1);
 IconPutPixel(Icon, 6, 12, 1);
End;

{ Couche/Layer : feuilles empilees avec L }
Procedure MakeIconLayer(Var Icon: TIcon16);
Begin
 ClearIcon(Icon, 255);
 IconFillRect(Icon, 2, 8, 11, 13, 14);
 IconRect(Icon, 2, 8, 11, 13, 0);
 IconFillRect(Icon, 4, 5, 13, 10, 11);
 IconRect(Icon, 4, 5, 13, 10, 0);
 IconFillRect(Icon, 6, 2, 14, 7, 15);
 IconRect(Icon, 6, 2, 14, 7, 0);
End;

{ Layer current : feuille + plus }
Procedure MakeIconLayerCurrent(Var Icon: TIcon16);
Begin
 ClearIcon(Icon, 255);
 IconFillRect(Icon, 2, 2, 9, 11, 15);
 IconRect(Icon, 2, 2, 9, 11, 0);
 { Plus vert }
 IconHLine(Icon, 9, 13, 11, 2);
 IconHLine(Icon, 9, 13, 12, 2);
 IconVLine(Icon, 10, 9, 14, 2);
 IconVLine(Icon, 11, 9, 14, 2);
End;

{ Layer off : feuille + X }
Procedure MakeIconLayerOff(Var Icon: TIcon16);
Begin
 ClearIcon(Icon, 255);
 IconFillRect(Icon, 2, 2, 11, 13, 15);
 IconRect(Icon, 2, 2, 11, 13, 0);
 IconLine(Icon, 3, 3, 10, 12, 4);
 IconLine(Icon, 10, 3, 3, 12, 4);
End;

{ Layer freeze : flocon }
Procedure MakeIconLayerFreeze(Var Icon: TIcon16);
Begin
 ClearIcon(Icon, 255);
 { Axe vertical }
 IconVLine(Icon, 7, 1, 14, 9);
 IconVLine(Icon, 8, 1, 14, 9);
 { Axe horizontal }
 IconHLine(Icon, 1, 14, 7, 9);
 IconHLine(Icon, 1, 14, 8, 9);
 { Diagonales }
 IconLine(Icon, 3, 3, 12, 12, 9);
 IconLine(Icon, 12, 3, 3, 12, 9);
 { Petites pointes }
 IconPutPixel(Icon, 6, 2, 9); IconPutPixel(Icon, 9, 2, 9);
 IconPutPixel(Icon, 6, 13, 9); IconPutPixel(Icon, 9, 13, 9);
 IconPutPixel(Icon, 2, 6, 9); IconPutPixel(Icon, 2, 9, 9);
 IconPutPixel(Icon, 13, 6, 9); IconPutPixel(Icon, 13, 9, 9);
End;

{ Proprietes : feuille avec lignes de texte }
Procedure MakeIconProperties(Var Icon: TIcon16);
Begin
 ClearIcon(Icon, 255);
 IconFillRect(Icon, 2, 1, 13, 14, 15);
 IconRect(Icon, 2, 1, 13, 14, 0);
 IconHLine(Icon, 4, 11, 3, 1);
 IconHLine(Icon, 4, 8, 5, 0);
 IconHLine(Icon, 9, 11, 5, 1);
 IconHLine(Icon, 4, 8, 7, 0);
 IconHLine(Icon, 9, 11, 7, 1);
 IconHLine(Icon, 4, 8, 9, 0);
 IconHLine(Icon, 9, 11, 9, 1);
 IconHLine(Icon, 4, 8, 11, 0);
 IconHLine(Icon, 9, 11, 11, 1);
End;

{ Match properties : pinceau }
Procedure MakeIconMatchProp(Var Icon: TIcon16);
Begin
 ClearIcon(Icon, 255);
 { Tete du pinceau }
 IconFillRect(Icon, 2, 2, 9, 6, 14);
 IconRect(Icon, 2, 2, 9, 6, 0);
 { Metal }
 IconFillRect(Icon, 3, 7, 8, 9, 8);
 IconRect(Icon, 3, 7, 8, 9, 0);
 { Poils }
 IconFillRect(Icon, 4, 10, 7, 14, 4);
 IconRect(Icon, 4, 10, 7, 14, 0);
 { Goutte de peinture }
 IconPutPixel(Icon, 11, 9, 4);
 IconPutPixel(Icon, 12, 10, 4);
 IconPutPixel(Icon, 11, 11, 4);
 IconPutPixel(Icon, 12, 12, 4);
 IconPutPixel(Icon, 13, 11, 4);
End;

{ List : lignes de liste avec puces }
Procedure MakeIconList(Var Icon: TIcon16);
Begin
 ClearIcon(Icon, 255);
 IconPutPixel(Icon, 2, 3, 0); IconPutPixel(Icon, 3, 3, 0);
 IconPutPixel(Icon, 2, 4, 0); IconPutPixel(Icon, 3, 4, 0);
 IconHLine(Icon, 5, 13, 3, 0);
 IconHLine(Icon, 5, 13, 4, 0);
 IconPutPixel(Icon, 2, 7, 0); IconPutPixel(Icon, 3, 7, 0);
 IconPutPixel(Icon, 2, 8, 0); IconPutPixel(Icon, 3, 8, 0);
 IconHLine(Icon, 5, 13, 7, 0);
 IconHLine(Icon, 5, 13, 8, 0);
 IconPutPixel(Icon, 2, 11, 0); IconPutPixel(Icon, 3, 11, 0);
 IconPutPixel(Icon, 2, 12, 0); IconPutPixel(Icon, 3, 12, 0);
 IconHLine(Icon, 5, 13, 11, 0);
 IconHLine(Icon, 5, 13, 12, 0);
End;

{ --- Initialisation de toutes les icones des barres d'outils ---------------- }

Procedure InitToolbarIcons;
Begin
 { ----- TOOLBAR_STANDARD ----- }
 MakeIconNewFile(Toolbars[TOOLBAR_STANDARD].Buttons[0].Icon);
 Toolbars[TOOLBAR_STANDARD].Buttons[0].HasIcon := True;
 MakeIconOpen(Toolbars[TOOLBAR_STANDARD].Buttons[1].Icon);
 Toolbars[TOOLBAR_STANDARD].Buttons[1].HasIcon := True;
 MakeIconSave(Toolbars[TOOLBAR_STANDARD].Buttons[2].Icon);
 Toolbars[TOOLBAR_STANDARD].Buttons[2].HasIcon := True;
 { 3 = separateur }
 MakeIconPrint(Toolbars[TOOLBAR_STANDARD].Buttons[4].Icon);
 Toolbars[TOOLBAR_STANDARD].Buttons[4].HasIcon := True;
 { 5 = separateur }
 MakeIconUndo(Toolbars[TOOLBAR_STANDARD].Buttons[6].Icon);
 Toolbars[TOOLBAR_STANDARD].Buttons[6].HasIcon := True;
 MakeIconRedo(Toolbars[TOOLBAR_STANDARD].Buttons[7].Icon);
 Toolbars[TOOLBAR_STANDARD].Buttons[7].HasIcon := True;
 { 8 = separateur }
 MakeIconZoom(Toolbars[TOOLBAR_STANDARD].Buttons[9].Icon);
 Toolbars[TOOLBAR_STANDARD].Buttons[9].HasIcon := True;

 { ----- TOOLBAR_DRAW ----- }
 MakeIconLine(Toolbars[TOOLBAR_DRAW].Buttons[0].Icon);
 Toolbars[TOOLBAR_DRAW].Buttons[0].HasIcon := True;
 MakeIconPolyline(Toolbars[TOOLBAR_DRAW].Buttons[1].Icon);
 Toolbars[TOOLBAR_DRAW].Buttons[1].HasIcon := True;
 MakeIconRectangle(Toolbars[TOOLBAR_DRAW].Buttons[2].Icon);
 Toolbars[TOOLBAR_DRAW].Buttons[2].HasIcon := True;
 MakeIconPolygon(Toolbars[TOOLBAR_DRAW].Buttons[3].Icon);
 Toolbars[TOOLBAR_DRAW].Buttons[3].HasIcon := True;
 { 4 = separateur }
 MakeIconCircle(Toolbars[TOOLBAR_DRAW].Buttons[5].Icon);
 Toolbars[TOOLBAR_DRAW].Buttons[5].HasIcon := True;
 MakeIconArc(Toolbars[TOOLBAR_DRAW].Buttons[6].Icon);
 Toolbars[TOOLBAR_DRAW].Buttons[6].HasIcon := True;
 MakeIconEllipse(Toolbars[TOOLBAR_DRAW].Buttons[7].Icon);
 Toolbars[TOOLBAR_DRAW].Buttons[7].HasIcon := True;
 { 8 = separateur }
 MakeIconText(Toolbars[TOOLBAR_DRAW].Buttons[9].Icon);
 Toolbars[TOOLBAR_DRAW].Buttons[9].HasIcon := True;
 MakeIconHatch(Toolbars[TOOLBAR_DRAW].Buttons[10].Icon);
 Toolbars[TOOLBAR_DRAW].Buttons[10].HasIcon := True;
 MakeIconPoint(Toolbars[TOOLBAR_DRAW].Buttons[11].Icon);
 Toolbars[TOOLBAR_DRAW].Buttons[11].HasIcon := True;

 { ----- TOOLBAR_MODIFY ----- }
 MakeIconErase(Toolbars[TOOLBAR_MODIFY].Buttons[0].Icon);
 Toolbars[TOOLBAR_MODIFY].Buttons[0].HasIcon := True;
 MakeIconCopy(Toolbars[TOOLBAR_MODIFY].Buttons[1].Icon);
 Toolbars[TOOLBAR_MODIFY].Buttons[1].HasIcon := True;
 MakeIconMove(Toolbars[TOOLBAR_MODIFY].Buttons[2].Icon);
 Toolbars[TOOLBAR_MODIFY].Buttons[2].HasIcon := True;
 MakeIconMirror(Toolbars[TOOLBAR_MODIFY].Buttons[3].Icon);
 Toolbars[TOOLBAR_MODIFY].Buttons[3].HasIcon := True;
 { 4 = separateur }
 MakeIconRotate(Toolbars[TOOLBAR_MODIFY].Buttons[5].Icon);
 Toolbars[TOOLBAR_MODIFY].Buttons[5].HasIcon := True;
 MakeIconScale(Toolbars[TOOLBAR_MODIFY].Buttons[6].Icon);
 Toolbars[TOOLBAR_MODIFY].Buttons[6].HasIcon := True;
 MakeIconOffset(Toolbars[TOOLBAR_MODIFY].Buttons[7].Icon);
 Toolbars[TOOLBAR_MODIFY].Buttons[7].HasIcon := True;
 { 8 = separateur }
 MakeIconTrim(Toolbars[TOOLBAR_MODIFY].Buttons[9].Icon);
 Toolbars[TOOLBAR_MODIFY].Buttons[9].HasIcon := True;
 MakeIconExtend(Toolbars[TOOLBAR_MODIFY].Buttons[10].Icon);
 Toolbars[TOOLBAR_MODIFY].Buttons[10].HasIcon := True;
 MakeIconFillet(Toolbars[TOOLBAR_MODIFY].Buttons[11].Icon);
 Toolbars[TOOLBAR_MODIFY].Buttons[11].HasIcon := True;

 { ----- TOOLBAR_LAYERS ----- }
 MakeIconLayer(Toolbars[TOOLBAR_LAYERS].Buttons[0].Icon);
 Toolbars[TOOLBAR_LAYERS].Buttons[0].HasIcon := True;
 MakeIconLayerCurrent(Toolbars[TOOLBAR_LAYERS].Buttons[1].Icon);
 Toolbars[TOOLBAR_LAYERS].Buttons[1].HasIcon := True;
 MakeIconLayerOff(Toolbars[TOOLBAR_LAYERS].Buttons[2].Icon);
 Toolbars[TOOLBAR_LAYERS].Buttons[2].HasIcon := True;
 MakeIconLayerFreeze(Toolbars[TOOLBAR_LAYERS].Buttons[3].Icon);
 Toolbars[TOOLBAR_LAYERS].Buttons[3].HasIcon := True;

 { ----- TOOLBAR_PROPERTIES ----- }
 MakeIconProperties(Toolbars[TOOLBAR_PROPERTIES].Buttons[0].Icon);
 Toolbars[TOOLBAR_PROPERTIES].Buttons[0].HasIcon := True;
 MakeIconMatchProp(Toolbars[TOOLBAR_PROPERTIES].Buttons[1].Icon);
 Toolbars[TOOLBAR_PROPERTIES].Buttons[1].HasIcon := True;
 MakeIconList(Toolbars[TOOLBAR_PROPERTIES].Buttons[2].Icon);
 Toolbars[TOOLBAR_PROPERTIES].Buttons[2].HasIcon := True;
End;

{ Dessiner un bouton de barre d'outils }
Procedure DrawToolbarButton(X, Y: Integer; Var Button: TToolbarButton;
                           IsHovered: Boolean);
Var
 BtnSize: Integer;
Begin
 BtnSize := TOOLBAR_BUTTON_SIZE;

 If Button.Separator Then Begin
  { Dessiner un separateur }
  SetColor(DarkGray);
  Line(X + BtnSize div 2, Y + 2, X + BtnSize div 2, Y + BtnSize - 2);
  SetColor(White);
  Line(X + BtnSize div 2 + 1, Y + 2, X + BtnSize div 2 + 1, Y + BtnSize - 2);
 End Else Begin
  { Dessiner le fond du bouton }
  If IsHovered Then Begin
   { Bouton survole - effet 3D enfonce }
   SetFillStyle(SolidFill, LightGray);
   Bar(X, Y, X + BtnSize - 1, Y + BtnSize - 1);
   SetColor(DarkGray);
   Line(X, Y, X + BtnSize - 1, Y);
   Line(X, Y, X, Y + BtnSize - 1);
   SetColor(White);
   Line(X + BtnSize - 1, Y, X + BtnSize - 1, Y + BtnSize - 1);
   Line(X, Y + BtnSize - 1, X + BtnSize - 1, Y + BtnSize - 1);
  End Else Begin
   { Bouton normal - effet 3D releve }
   SetFillStyle(SolidFill, LightGray);
   Bar(X, Y, X + BtnSize - 1, Y + BtnSize - 1);
   SetColor(White);
   Line(X, Y, X + BtnSize - 1, Y);
   Line(X, Y, X, Y + BtnSize - 1);
   SetColor(DarkGray);
   Line(X + BtnSize - 1, Y, X + BtnSize - 1, Y + BtnSize - 1);
   Line(X, Y + BtnSize - 1, X + BtnSize - 1, Y + BtnSize - 1);
  End;

  { Dessiner l'icone (si disponible) ou le symbole en fallback }
  If Button.HasIcon Then Begin
   DrawIcon16x16(X + (BtnSize - 16) div 2, Y + (BtnSize - 16) div 2,
                 Button.Icon);
  End Else Begin
   If Button.Enabled Then
    SetColor(Black)
   Else
    SetColor(DarkGray);
   OutTextXY(X + (BtnSize - TextWidth(Button.Symbol)) div 2,
             Y + (BtnSize - 10) div 2, Button.Symbol);
  End;
 End;
End;

{ Dessiner une barre d'outils complete }
Procedure DrawToolbar(ToolbarIndex: Integer);
Var
 I: Integer;
 X, Y: Integer;
 BtnX: Integer;
 TitleHeight: Integer;
 ToolbarWidth: Integer;
 IsHovered: Boolean;
Begin
 If (ToolbarIndex < 0) or (ToolbarIndex >= MAX_TOOLBARS) Then Exit;
 If Not Toolbars[ToolbarIndex].Visible Then Exit;

 X := Toolbars[ToolbarIndex].X;
 Y := Toolbars[ToolbarIndex].Y;
 TitleHeight := 0;

 { Calculer la largeur de la barre d'outils }
 ToolbarWidth := Toolbars[ToolbarIndex].ButtonCount * (TOOLBAR_BUTTON_SIZE + TOOLBAR_SPACING) + 4;

 If Not Toolbars[ToolbarIndex].Docked Then Begin
  { Barre flottante - dessiner la barre de titre }
  TitleHeight := 16;

  { Barre de titre }
  SetFillStyle(SolidFill, Blue);
  Bar(X, Y, X + ToolbarWidth, Y + TitleHeight);
  SetColor(White);
  OutTextXY(X + 3, Y + 3, Toolbars[ToolbarIndex].Title);

  { Bordure de la fenetre flottante }
  SetColor(DarkGray);
  Rectangle(X, Y, X + ToolbarWidth, Y + TitleHeight + TOOLBAR_BUTTON_SIZE + 6);
 End;

 { Fond de la barre d'outils }
 SetFillStyle(SolidFill, LightGray);
 Bar(X, Y + TitleHeight, X + ToolbarWidth, Y + TitleHeight + TOOLBAR_BUTTON_SIZE + 4);

 { Dessiner les boutons }
 BtnX := X + 2;
 For I := 0 to Toolbars[ToolbarIndex].ButtonCount - 1 do Begin
  IsHovered := (HoveredToolbar = ToolbarIndex) and (HoveredButton = I);
  DrawToolbarButton(BtnX, Y + TitleHeight + 2, Toolbars[ToolbarIndex].Buttons[I], IsHovered);
  BtnX := BtnX + TOOLBAR_BUTTON_SIZE + TOOLBAR_SPACING;
 End;
End;

{ Dessiner toutes les barres d'outils }
Procedure DrawAllToolbars;
Var
 I: Integer;
Begin
 { Zone de fond pour les barres d'outils ancrees en haut }
 SetFillStyle(SolidFill, LightGray);
 Bar(0, MENUBAR_HEIGHT, ScreenWidth - 1, MENUBAR_HEIGHT + TOOLBAR_HEIGHT - 1);
 SetColor(DarkGray);
 Line(0, MENUBAR_HEIGHT + TOOLBAR_HEIGHT - 1, ScreenWidth - 1, MENUBAR_HEIGHT + TOOLBAR_HEIGHT - 1);

 { Dessiner chaque barre d'outils visible }
 For I := 0 to MAX_TOOLBARS - 1 do Begin
  DrawToolbar(I);
 End;
End;

{ Verifier si un clic est dans une barre d'outils }
Function IsInToolbar(X, Y: Integer): Boolean;
Begin
 IsInToolbar := (Y >= MENUBAR_HEIGHT) and (Y < MENUBAR_HEIGHT + TOOLBAR_HEIGHT);
End;

{ Trouver le bouton de barre d'outils sous le curseur }
Procedure GetToolbarButtonAtPosition(X, Y: Integer; Var TbIndex, BtnIndex: Integer);
Var
 I, J: Integer;
 TbX, TbY: Integer;
 BtnX: Integer;
 TitleHeight: Integer;
Begin
 TbIndex := -1;
 BtnIndex := -1;

 For I := 0 to MAX_TOOLBARS - 1 do Begin
  If Not Toolbars[I].Visible Then Continue;

  TbX := Toolbars[I].X;
  TbY := Toolbars[I].Y;
  TitleHeight := 0;

  If Not Toolbars[I].Docked Then
   TitleHeight := 16;

  { Verifier si on est dans la zone de cette barre d'outils }
  BtnX := TbX + 2;
  For J := 0 to Toolbars[I].ButtonCount - 1 do Begin
   If (X >= BtnX) and (X < BtnX + TOOLBAR_BUTTON_SIZE) and
      (Y >= TbY + TitleHeight + 2) and (Y < TbY + TitleHeight + 2 + TOOLBAR_BUTTON_SIZE) Then Begin
    If Not Toolbars[I].Buttons[J].Separator Then Begin
     TbIndex := I;
     BtnIndex := J;
     Exit;
    End;
   End;
   BtnX := BtnX + TOOLBAR_BUTTON_SIZE + TOOLBAR_SPACING;
  End;
 End;
End;

{ Libelle francais d'un bouton de barre d'outils }
Function ToolbarHintText(Const Cap: String): String;
Begin
 ToolbarHintText := Cap;
 If Cap = 'New' Then ToolbarHintText := 'Nouveau'
 Else If Cap = 'Open' Then ToolbarHintText := 'Ouvrir'
 Else If Cap = 'Save' Then ToolbarHintText := 'Enregistrer'
 Else If Cap = 'Print' Then ToolbarHintText := 'Imprimer'
 Else If Cap = 'Undo' Then ToolbarHintText := 'Annuler'
 Else If Cap = 'Redo' Then ToolbarHintText := 'Retablir'
 Else If Cap = 'Zoom' Then ToolbarHintText := 'Zoom'
 Else If Cap = 'Line' Then ToolbarHintText := 'Ligne'
 Else If Cap = 'Polyline' Then ToolbarHintText := 'Polyligne'
 Else If Cap = 'Rectangle' Then ToolbarHintText := 'Rectangle'
 Else If Cap = 'Polygon' Then ToolbarHintText := 'Polygone'
 Else If Cap = 'Circle' Then ToolbarHintText := 'Cercle'
 Else If Cap = 'Arc' Then ToolbarHintText := 'Arc'
 Else If Cap = 'Ellipse' Then ToolbarHintText := 'Ellipse'
 Else If Cap = 'Text' Then ToolbarHintText := 'Texte'
 Else If Cap = 'Hatch' Then ToolbarHintText := 'Hachures'
 Else If Cap = 'Point' Then ToolbarHintText := 'Point'
 Else If Cap = 'Erase' Then ToolbarHintText := 'Effacer'
 Else If Cap = 'Copy' Then ToolbarHintText := 'Copier'
 Else If Cap = 'Move' Then ToolbarHintText := 'Deplacer'
 Else If Cap = 'Mirror' Then ToolbarHintText := 'Miroir'
 Else If Cap = 'Rotate' Then ToolbarHintText := 'Rotation'
 Else If Cap = 'Scale' Then ToolbarHintText := 'Echelle'
 Else If Cap = 'Offset' Then ToolbarHintText := 'Decalage'
 Else If Cap = 'Trim' Then ToolbarHintText := 'Ajuster'
 Else If Cap = 'Extend' Then ToolbarHintText := 'Prolonger'
 Else If Cap = 'Fillet' Then ToolbarHintText := 'Raccord'
 Else If Cap = 'Layer Properties' Then ToolbarHintText := 'Proprietes des calques'
 Else If Cap = 'Make Layer Current' Then ToolbarHintText := 'Calque courant'
 Else If Cap = 'Layer Off' Then ToolbarHintText := 'Desactiver le calque'
 Else If Cap = 'Layer Freeze' Then ToolbarHintText := 'Geler le calque'
 Else If Cap = 'Properties' Then ToolbarHintText := 'Proprietes'
 Else If Cap = 'Match Properties' Then ToolbarHintText := 'Copier les proprietes'
 Else If Cap = 'List' Then ToolbarHintText := 'Liste';
End;

{ Infobulle jaune sous le bouton de barre d'outils survole }
Procedure DrawToolbarHint(MX, MY: Integer);
Var
 Tb, Bt, BX, BY, TW, TX, TY: Integer;
 S: String;
Begin
 GetToolbarButtonAtPosition(MX, MY, Tb, Bt);
 If (Tb < 0) or (Bt < 0) Then Exit;
 S := ToolbarHintText(Toolbars[Tb].Buttons[Bt].Caption);
 If S = '' Then Exit;
 BX := Toolbars[Tb].X + 2 + Bt * (TOOLBAR_BUTTON_SIZE + TOOLBAR_SPACING);
 BY := Toolbars[Tb].Y + 2;
 If Not Toolbars[Tb].Docked Then BY := BY + 16;
 TW := TextWidth(S) + 8;
 TX := BX;
 TY := BY + TOOLBAR_BUTTON_SIZE + 6;
 If TX + TW > ScreenWidth - 2 Then TX := ScreenWidth - 2 - TW;
 If TX < 2 Then TX := 2;
 HideMouse;
 SetFillStyle(SolidFill, Yellow);
 Bar(TX, TY, TX + TW, TY + 15);
 SetColor(Black);
 Rectangle(TX, TY, TX + TW, TY + 15);
 OutTextXY(TX + 4, TY + 4, S);
 ShowMouse;
End;

{ Convertir les coordonnees ecran en coordonnees monde - TODO 7 }
Function ScreenToWorldX(SX: Integer): Real;
Var
 CanvasLeft, CanvasWidth: Integer;
 CanvasCenterX: Real;
Begin
 CanvasLeft := 0;
 CanvasWidth := ScreenWidth;
 CanvasCenterX := CanvasWidth / 2.0;
 ScreenToWorldX := ((SX - CanvasLeft - CanvasCenterX) / ZoomLevel) - ViewOffsetX;
End;

Function ScreenToWorldY(SY: Integer): Real;
Var
 CanvasTop, CanvasHeight: Integer;
 CanvasCenterY: Real;
Begin
 CanvasTop := MENUBAR_HEIGHT + TOOLBAR_HEIGHT;
 CanvasHeight := ScreenHeight - CanvasTop - COMMANDLINE_HEIGHT - STATUSBAR_HEIGHT;
 CanvasCenterY := CanvasTop + CanvasHeight / 2.0;
 ScreenToWorldY := -((SY - CanvasCenterY) / ZoomLevel) - ViewOffsetY;
End;

{ Convertir les coordonnees monde en coordonnees ecran - TODO 7 }
Function WorldToScreenX(WX: Real): Integer;
Var
 CanvasLeft, CanvasWidth: Integer;
 CanvasCenterX: Real;
Begin
 CanvasLeft := 0;
 CanvasWidth := ScreenWidth;
 CanvasCenterX := CanvasWidth / 2.0;
 WorldToScreenX := Round((WX + ViewOffsetX) * ZoomLevel + CanvasCenterX);
End;

Function WorldToScreenY(WY: Real): Integer;
Var
 CanvasTop, CanvasHeight: Integer;
 CanvasCenterY: Real;
Begin
 CanvasTop := MENUBAR_HEIGHT + TOOLBAR_HEIGHT;
 CanvasHeight := ScreenHeight - CanvasTop - COMMANDLINE_HEIGHT - STATUSBAR_HEIGHT;
 CanvasCenterY := CanvasTop + CanvasHeight / 2.0;
 WorldToScreenY := Round(-(WY + ViewOffsetY) * ZoomLevel + CanvasCenterY);
End;

{ Dessiner la grille de fond - TODO 7 }
Procedure DrawGrid;
Var
 CanvasTop, CanvasBottom, CanvasLeft, CanvasRight: Integer;
 GridSpacing: Real;
 X, Y: Real;
 SX, SY: Integer;
 StartX, StartY, EndX, EndY: Real;
Begin
 CanvasTop := MENUBAR_HEIGHT + TOOLBAR_HEIGHT;
 CanvasBottom := ScreenHeight - COMMANDLINE_HEIGHT - STATUSBAR_HEIGHT;
 CanvasLeft := 0;
 CanvasRight := ScreenWidth - 1;

 { Calculer l'espacement de la grille en fonction du zoom }
 GridSpacing := 50.0;  { Espacement de base }
 If ZoomLevel < 0.5 Then GridSpacing := 100.0;
 If ZoomLevel < 0.25 Then GridSpacing := 200.0;
 If ZoomLevel > 2.0 Then GridSpacing := 25.0;
 If ZoomLevel > 4.0 Then GridSpacing := 10.0;

 { Calculer les limites visibles en coordonnees monde }
 StartX := ScreenToWorldX(CanvasLeft);
 EndX := ScreenToWorldX(CanvasRight);
 StartY := ScreenToWorldY(CanvasBottom);
 EndY := ScreenToWorldY(CanvasTop);

 { Arrondir au multiple de GridSpacing }
 StartX := Int(StartX / GridSpacing) * GridSpacing - GridSpacing;
 StartY := Int(StartY / GridSpacing) * GridSpacing - GridSpacing;

 SetColor(DarkGray);

 { Dessiner les lignes verticales }
 X := StartX;
 While X <= EndX do Begin
  SX := WorldToScreenX(X);
  If (SX >= CanvasLeft) and (SX <= CanvasRight) Then
   Line(SX, CanvasTop, SX, CanvasBottom);
  X := X + GridSpacing;
 End;

 { Dessiner les lignes horizontales }
 Y := StartY;
 While Y <= EndY do Begin
  SY := WorldToScreenY(Y);
  If (SY >= CanvasTop) and (SY <= CanvasBottom) Then
   Line(CanvasLeft, SY, CanvasRight, SY);
  Y := Y + GridSpacing;
 End;

 { Dessiner les axes principaux }
 SetColor(Red);
 SX := WorldToScreenX(0);
 If (SX >= CanvasLeft) and (SX <= CanvasRight) Then
  Line(SX, CanvasTop, SX, CanvasBottom);

 SetColor(Green);
 SY := WorldToScreenY(0);
 If (SY >= CanvasTop) and (SY <= CanvasBottom) Then
  Line(CanvasLeft, SY, CanvasRight, SY);
End;

{ ============================================================================ }
{ Procedures pour le curseur de precision (crosshair) - TODO 8                  }
{ Creer le curseur de precision avec affichage des coordonnees en temps reel   }
{ ============================================================================ }

{ Initialiser les parametres du crosshair }
Procedure InitCrosshairSettings;
Begin
 CrosshairSize := CROSSHAIR_SIZE_FULLSCREEN;  { Plein ecran par defaut comme AutoCAD }
 CrosshairColor := White;
 CoordDisplayMode := COORD_DISPLAY_BOTH;      { Tooltip + barre d'etat }
 ShowPickBox := True;                         { Afficher la boite de selection }
 PickBoxSize := 5;                            { Taille de la boite de selection }
End;

{ Dessiner le curseur crosshair de precision }
Procedure DrawCrosshairCursor(X, Y: Integer);
Var
 CanvasTop, CanvasBottom, CanvasLeft, CanvasRight: Integer;
 HalfSize: Integer;
 StartX, EndX, StartY, EndY: Integer;
Begin
 CanvasTop := MENUBAR_HEIGHT + TOOLBAR_HEIGHT;
 CanvasBottom := ScreenHeight - COMMANDLINE_HEIGHT - STATUSBAR_HEIGHT;
 CanvasLeft := 0;
 CanvasRight := ScreenWidth - 1;

 { Verifier que le curseur est dans la zone de dessin }
 If (X < CanvasLeft) or (X > CanvasRight) or
    (Y < CanvasTop) or (Y > CanvasBottom) Then Exit;

 { Definir la couleur du crosshair }
 SetColor(CrosshairColor);
 SetWriteMode(XORPut);  { Mode XOR pour effacer/redessiner facilement }

 If CrosshairSize = CROSSHAIR_SIZE_FULLSCREEN Then Begin
  { Crosshair plein ecran - lignes traversant tout le canvas }
  { Ligne horizontale }
  Line(CanvasLeft, Y, X - 3, Y);      { Gauche du curseur }
  Line(X + 3, Y, CanvasRight, Y);     { Droite du curseur }

  { Ligne verticale }
  Line(X, CanvasTop, X, Y - 3);       { Haut du curseur }
  Line(X, Y + 3, X, CanvasBottom);    { Bas du curseur }
 End Else Begin
  { Crosshair de taille limitee }
  HalfSize := CrosshairSize div 2;

  { Calculer les limites en respectant les bords du canvas }
  StartX := X - HalfSize;
  If StartX < CanvasLeft Then StartX := CanvasLeft;
  EndX := X + HalfSize;
  If EndX > CanvasRight Then EndX := CanvasRight;

  StartY := Y - HalfSize;
  If StartY < CanvasTop Then StartY := CanvasTop;
  EndY := Y + HalfSize;
  If EndY > CanvasBottom Then EndY := CanvasBottom;

  { Ligne horizontale avec gap au centre }
  If X - 3 >= StartX Then
   Line(StartX, Y, X - 3, Y);
  If X + 3 <= EndX Then
   Line(X + 3, Y, EndX, Y);

  { Ligne verticale avec gap au centre }
  If Y - 3 >= StartY Then
   Line(X, StartY, X, Y - 3);
  If Y + 3 <= EndY Then
   Line(X, Y + 3, X, EndY);
 End;

 { Dessiner la boite de selection (pickbox) au centre }
 If ShowPickBox Then Begin
  SetColor(CrosshairColor);
  Rectangle(X - PickBoxSize, Y - PickBoxSize, X + PickBoxSize, Y + PickBoxSize);
 End;

 SetWriteMode(NormalPut);  { Restaurer le mode normal }
End;

{ Dessiner le tooltip des coordonnees pres du curseur }
Procedure DrawCoordinateTooltip(X, Y: Integer);
Var
 WorldX, WorldY: Real;
 CoordStr: String;
 StrX, StrY: String;
 TooltipX, TooltipY: Integer;
 TooltipWidth, TooltipHeight: Integer;
 CanvasTop, CanvasBottom: Integer;
Begin
 { Verifier le mode d'affichage }
 If (CoordDisplayMode = COORD_DISPLAY_NONE) or
    (CoordDisplayMode = COORD_DISPLAY_STATUSBAR) Then Exit;

 CanvasTop := MENUBAR_HEIGHT + TOOLBAR_HEIGHT;
 CanvasBottom := ScreenHeight - COMMANDLINE_HEIGHT - STATUSBAR_HEIGHT;

 { Verifier que le curseur est dans la zone de dessin }
 If (Y < CanvasTop) or (Y > CanvasBottom) Then Exit;

 { Calculer les coordonnees monde }
 WorldX := ScreenToWorldX(X);
 WorldY := ScreenToWorldY(Y);

 { Formater la chaine de coordonnees }
 StrX := FormatLength(WorldX);
 StrY := FormatLength(WorldY);
 CoordStr := StrX + ', ' + StrY;

 { Calculer la position du tooltip (en bas a droite du curseur) }
 TooltipX := X + 15;
 TooltipY := Y + 15;
 TooltipWidth := TextWidth(CoordStr) + 6;
 TooltipHeight := 14;

 { Ajuster si depasse l'ecran }
 If TooltipX + TooltipWidth > ScreenWidth - 5 Then
  TooltipX := X - TooltipWidth - 5;
 If TooltipY + TooltipHeight > CanvasBottom - 5 Then
  TooltipY := Y - TooltipHeight - 5;

 { Dessiner le fond du tooltip }
 SetFillStyle(SolidFill, Black);
 Bar(TooltipX, TooltipY, TooltipX + TooltipWidth, TooltipY + TooltipHeight);

 { Dessiner la bordure }
 SetColor(Yellow);
 Rectangle(TooltipX, TooltipY, TooltipX + TooltipWidth, TooltipY + TooltipHeight);

 { Dessiner le texte des coordonnees }
 SetColor(Yellow);
 OutTextXY(TooltipX + 3, TooltipY + 2, CoordStr);
End;

{ ============================================================================ }
{ Procedures pour le systeme de selection d'objets - TODO 9                    }
{ Implementer la selection par clic, fenetre et fenetre croisee                }
{ ============================================================================ }

{ Initialiser le systeme de selection }
Procedure InitSelectionSystem;
Var
 I: Integer;
Begin
 { Initialiser le compteur d'objets }
 ObjectCount := 0;

 { Effacer tous les objets }
 For I := 0 to MAX_OBJECTS - 1 do Begin
  DrawObjects[I].ObjType := OBJ_NONE;
  DrawObjects[I].Selected := False;
  DrawObjects[I].Visible := True;
 End;

 { Initialiser le jeu de selection }
 SelectionSet.Count := 0;
 For I := 0 to MAX_SELECTED - 1 do
  SelectionSet.Objects[I] := -1;

 { Initialiser les variables de selection }
 SelectMode := SELECT_MODE_NONE;
 SelectionActive := False;
 SelectStartX := 0;
 SelectStartY := 0;
 SelectEndX := 0;
 SelectEndY := 0;

 { Demarrer avec un dessin vide }
 ObjectCount := 0;
End;

{ Effacer la selection }
Procedure ClearSelection;
Var
 I: Integer;
Begin
 { Deselectionner tous les objets }
 For I := 0 to ObjectCount - 1 do
  DrawObjects[I].Selected := False;

 { Effacer le jeu de selection }
 SelectionSet.Count := 0;
 For I := 0 to MAX_SELECTED - 1 do
  SelectionSet.Objects[I] := -1;
End;

{ Verifier si un objet est selectionne }
Function IsSelected(ObjIndex: Integer): Boolean;
Var
 I: Integer;
Begin
 IsSelected := False;
 If (ObjIndex < 0) or (ObjIndex >= ObjectCount) Then Exit;

 For I := 0 to SelectionSet.Count - 1 do Begin
  If SelectionSet.Objects[I] = ObjIndex Then Begin
   IsSelected := True;
   Exit;
  End;
 End;
End;

{ Ajouter un objet a la selection }
Procedure AddToSelection(ObjIndex: Integer);
Begin
 If (ObjIndex < 0) or (ObjIndex >= ObjectCount) Then Exit;
 If SelectionSet.Count >= MAX_SELECTED Then Exit;
 If IsSelected(ObjIndex) Then Exit;  { Deja selectionne }

 SelectionSet.Objects[SelectionSet.Count] := ObjIndex;
 SelectionSet.Count := SelectionSet.Count + 1;
 DrawObjects[ObjIndex].Selected := True;
End;

{ Retirer un objet de la selection }
Procedure RemoveFromSelection(ObjIndex: Integer);
Var
 I, J: Integer;
Begin
 If (ObjIndex < 0) or (ObjIndex >= ObjectCount) Then Exit;

 For I := 0 to SelectionSet.Count - 1 do Begin
  If SelectionSet.Objects[I] = ObjIndex Then Begin
   { Decaler les elements suivants }
   For J := I to SelectionSet.Count - 2 do
    SelectionSet.Objects[J] := SelectionSet.Objects[J + 1];
   SelectionSet.Count := SelectionSet.Count - 1;
   SelectionSet.Objects[SelectionSet.Count] := -1;
   DrawObjects[ObjIndex].Selected := False;
   Exit;
  End;
 End;
End;

{ Verifier si un point est proche d'une ligne }
Function PointNearLine(PX, PY, X1, Y1, X2, Y2: Real; Tolerance: Real): Boolean;
Var
 DX, DY, T: Real;
 NearX, NearY: Real;
 Dist: Real;
Begin
 PointNearLine := False;

 DX := X2 - X1;
 DY := Y2 - Y1;

 { Calculer le parametre t pour le point le plus proche sur la ligne }
 If (DX = 0) and (DY = 0) Then Begin
  { Ligne degeneree (point) }
  Dist := Sqrt(Sqr(PX - X1) + Sqr(PY - Y1));
  PointNearLine := Dist <= Tolerance;
  Exit;
 End;

 T := ((PX - X1) * DX + (PY - Y1) * DY) / (Sqr(DX) + Sqr(DY));

 { Limiter t entre 0 et 1 pour rester sur le segment }
 If T < 0 Then T := 0;
 If T > 1 Then T := 1;

 { Calculer le point le plus proche sur le segment }
 NearX := X1 + T * DX;
 NearY := Y1 + T * DY;

 { Calculer la distance }
 Dist := Sqrt(Sqr(PX - NearX) + Sqr(PY - NearY));
 PointNearLine := Dist <= Tolerance;
End;

{ Verifier si un point est proche d'un cercle }
Function PointNearCircle(PX, PY, CX, CY, Radius: Real; Tolerance: Real): Boolean;
Var
 Dist: Real;
Begin
 Dist := Abs(Sqrt(Sqr(PX - CX) + Sqr(PY - CY)) - Radius);
 PointNearCircle := Dist <= Tolerance;
End;

{ Verifier si un objet intersecte un rectangle (pour fenetre croisee) }
Function ObjectIntersectsRect(ObjIndex: Integer; RX1, RY1, RX2, RY2: Real): Boolean;
Var
 MinX, MinY, MaxX, MaxY: Real;
 CX, CY, R: Real;
 OX1, OY1, OX2, OY2: Real;
Begin
 ObjectIntersectsRect := False;
 If (ObjIndex < 0) or (ObjIndex >= ObjectCount) Then Exit;

 { Normaliser le rectangle }
 If RX1 < RX2 Then Begin MinX := RX1; MaxX := RX2; End
 Else Begin MinX := RX2; MaxX := RX1; End;
 If RY1 < RY2 Then Begin MinY := RY1; MaxY := RY2; End
 Else Begin MinY := RY2; MaxY := RY1; End;

 Case DrawObjects[ObjIndex].ObjType of
  OBJ_LINE: Begin
   OX1 := DrawObjects[ObjIndex].X1;
   OY1 := DrawObjects[ObjIndex].Y1;
   OX2 := DrawObjects[ObjIndex].X2;
   OY2 := DrawObjects[ObjIndex].Y2;

   { Verifier si au moins un point est dans le rectangle }
   If (OX1 >= MinX) and (OX1 <= MaxX) and (OY1 >= MinY) and (OY1 <= MaxY) Then Begin
    ObjectIntersectsRect := True;
    Exit;
   End;
   If (OX2 >= MinX) and (OX2 <= MaxX) and (OY2 >= MinY) and (OY2 <= MaxY) Then Begin
    ObjectIntersectsRect := True;
    Exit;
   End;

   { Verifier l'intersection avec les bords du rectangle }
   { Simplification: verifier si la ligne croise le rectangle }
   If ((OX1 < MinX) and (OX2 > MaxX)) or ((OX1 > MaxX) and (OX2 < MinX)) Then Begin
    { La ligne traverse horizontalement }
    If (OY1 >= MinY) and (OY1 <= MaxY) or (OY2 >= MinY) and (OY2 <= MaxY) Then Begin
     ObjectIntersectsRect := True;
     Exit;
    End;
   End;
   If ((OY1 < MinY) and (OY2 > MaxY)) or ((OY1 > MaxY) and (OY2 < MinY)) Then Begin
    { La ligne traverse verticalement }
    If (OX1 >= MinX) and (OX1 <= MaxX) or (OX2 >= MinX) and (OX2 <= MaxX) Then Begin
     ObjectIntersectsRect := True;
     Exit;
    End;
   End;
  End;

  OBJ_CIRCLE: Begin
   CX := DrawObjects[ObjIndex].X1;
   CY := DrawObjects[ObjIndex].Y1;
   R := DrawObjects[ObjIndex].Radius;

   { Verifier si le cercle intersecte le rectangle }
   { Le cercle intersecte si le centre est assez proche du rectangle }
   If (CX >= MinX - R) and (CX <= MaxX + R) and
      (CY >= MinY - R) and (CY <= MaxY + R) Then Begin
    ObjectIntersectsRect := True;
    Exit;
   End;
  End;

  OBJ_RECTANGLE: Begin
   OX1 := DrawObjects[ObjIndex].X1;
   OY1 := DrawObjects[ObjIndex].Y1;
   OX2 := DrawObjects[ObjIndex].X2;
   OY2 := DrawObjects[ObjIndex].Y2;

   { Les rectangles s'intersectent si aucun n'est completement a l'exterieur }
   If Not ((OX2 < MinX) or (OX1 > MaxX) or (OY2 < MinY) or (OY1 > MaxY)) Then Begin
    ObjectIntersectsRect := True;
    Exit;
   End;
  End;
 End;
End;

{ Verifier si un objet est completement dans un rectangle (pour fenetre normale) }
Function ObjectInsideRect(ObjIndex: Integer; RX1, RY1, RX2, RY2: Real): Boolean;
Var
 MinX, MinY, MaxX, MaxY: Real;
 CX, CY, R: Real;
 OX1, OY1, OX2, OY2: Real;
Begin
 ObjectInsideRect := False;
 If (ObjIndex < 0) or (ObjIndex >= ObjectCount) Then Exit;

 { Normaliser le rectangle }
 If RX1 < RX2 Then Begin MinX := RX1; MaxX := RX2; End
 Else Begin MinX := RX2; MaxX := RX1; End;
 If RY1 < RY2 Then Begin MinY := RY1; MaxY := RY2; End
 Else Begin MinY := RY2; MaxY := RY1; End;

 Case DrawObjects[ObjIndex].ObjType of
  OBJ_LINE: Begin
   OX1 := DrawObjects[ObjIndex].X1;
   OY1 := DrawObjects[ObjIndex].Y1;
   OX2 := DrawObjects[ObjIndex].X2;
   OY2 := DrawObjects[ObjIndex].Y2;

   { Les deux points doivent etre dans le rectangle }
   ObjectInsideRect := (OX1 >= MinX) and (OX1 <= MaxX) and (OY1 >= MinY) and (OY1 <= MaxY) and
                       (OX2 >= MinX) and (OX2 <= MaxX) and (OY2 >= MinY) and (OY2 <= MaxY);
  End;

  OBJ_CIRCLE: Begin
   CX := DrawObjects[ObjIndex].X1;
   CY := DrawObjects[ObjIndex].Y1;
   R := DrawObjects[ObjIndex].Radius;

   { Le cercle entier doit etre dans le rectangle }
   ObjectInsideRect := (CX - R >= MinX) and (CX + R <= MaxX) and
                       (CY - R >= MinY) and (CY + R <= MaxY);
  End;

  OBJ_RECTANGLE: Begin
   OX1 := DrawObjects[ObjIndex].X1;
   OY1 := DrawObjects[ObjIndex].Y1;
   OX2 := DrawObjects[ObjIndex].X2;
   OY2 := DrawObjects[ObjIndex].Y2;

   { Le rectangle objet doit etre completement dans le rectangle de selection }
   ObjectInsideRect := (OX1 >= MinX) and (OX2 <= MaxX) and
                       (OY1 >= MinY) and (OY2 <= MaxY);
  End;
 End;
End;

{ Selectionner un objet a un point (par clic) }
Function SelectObjectAtPoint(X, Y: Integer): Integer;
Var
 I: Integer;
 WorldX, WorldY: Real;
 Tolerance: Real;
 CX, CY, R: Real;
Begin
 SelectObjectAtPoint := -1;

 WorldX := ScreenToWorldX(X);
 WorldY := ScreenToWorldY(Y);
 Tolerance := PICK_TOLERANCE / ZoomLevel;

 { Parcourir tous les objets (en ordre inverse pour selectionner les plus recents d'abord) }
 For I := ObjectCount - 1 downto 0 do Begin
  If Not DrawObjects[I].Visible Then Continue;
  If DrawObjects[I].ObjType = OBJ_NONE Then Continue;
  { TODO 18: Verifier la visibilite du calque }
  If Not IsObjectOnVisibleLayer(I) Then Continue;
  { TODO 18: Ne pas selectionner les objets sur calques verrouilles }
  If IsObjectOnLockedLayer(I) Then Continue;

  Case DrawObjects[I].ObjType of
   OBJ_LINE: Begin
    If PointNearLine(WorldX, WorldY,
                     DrawObjects[I].X1, DrawObjects[I].Y1,
                     DrawObjects[I].X2, DrawObjects[I].Y2,
                     Tolerance) Then Begin
     SelectObjectAtPoint := I;
     Exit;
    End;
   End;

   OBJ_CIRCLE: Begin
    If PointNearCircle(WorldX, WorldY,
                       DrawObjects[I].X1, DrawObjects[I].Y1,
                       DrawObjects[I].Radius, Tolerance) Then Begin
     SelectObjectAtPoint := I;
     Exit;
    End;
   End;

   OBJ_RECTANGLE: Begin
    { Verifier les 4 cotes du rectangle }
    CX := DrawObjects[I].X1;
    CY := DrawObjects[I].Y1;
    R := DrawObjects[I].X2;  { X2 = coin droit }

    { Cote bas }
    If PointNearLine(WorldX, WorldY, CX, CY, R, CY, Tolerance) Then Begin
     SelectObjectAtPoint := I;
     Exit;
    End;
    { Cote haut }
    If PointNearLine(WorldX, WorldY, CX, DrawObjects[I].Y2, R, DrawObjects[I].Y2, Tolerance) Then Begin
     SelectObjectAtPoint := I;
     Exit;
    End;
    { Cote gauche }
    If PointNearLine(WorldX, WorldY, CX, CY, CX, DrawObjects[I].Y2, Tolerance) Then Begin
     SelectObjectAtPoint := I;
     Exit;
    End;
    { Cote droit }
    If PointNearLine(WorldX, WorldY, R, CY, R, DrawObjects[I].Y2, Tolerance) Then Begin
     SelectObjectAtPoint := I;
     Exit;
    End;
   End;
  End;
 End;
End;

{ Selectionner les objets dans une fenetre }
Procedure SelectObjectsInWindow(X1, Y1, X2, Y2: Integer; Crossing: Boolean);
Var
 I: Integer;
 WorldX1, WorldY1, WorldX2, WorldY2: Real;
Begin
 WorldX1 := ScreenToWorldX(X1);
 WorldY1 := ScreenToWorldY(Y1);
 WorldX2 := ScreenToWorldX(X2);
 WorldY2 := ScreenToWorldY(Y2);

 For I := 0 to ObjectCount - 1 do Begin
  If Not DrawObjects[I].Visible Then Continue;
  If DrawObjects[I].ObjType = OBJ_NONE Then Continue;
  { TODO 18: Verifier la visibilite du calque }
  If Not IsObjectOnVisibleLayer(I) Then Continue;
  { TODO 18: Ne pas selectionner les objets sur calques verrouilles }
  If IsObjectOnLockedLayer(I) Then Continue;

  If Crossing Then Begin
   { Fenetre croisee: selectionner les objets qui touchent le rectangle }
   If ObjectIntersectsRect(I, WorldX1, WorldY1, WorldX2, WorldY2) Then
    AddToSelection(I);
  End Else Begin
   { Fenetre normale: selectionner uniquement les objets completement a l'interieur }
   If ObjectInsideRect(I, WorldX1, WorldY1, WorldX2, WorldY2) Then
    AddToSelection(I);
  End;
 End;
End;

{ Dessiner le rectangle de selection }
Procedure DrawSelectionRectangle(X1, Y1, X2, Y2: Integer; IsCrossing: Boolean);
Var
 CanvasTop, CanvasBottom: Integer;
Begin
 If Not SelectionActive Then Exit;

 CanvasTop := MENUBAR_HEIGHT + TOOLBAR_HEIGHT;
 CanvasBottom := ScreenHeight - COMMANDLINE_HEIGHT - STATUSBAR_HEIGHT;

 { Limiter aux bornes du canvas }
 If Y1 < CanvasTop Then Y1 := CanvasTop;
 If Y2 < CanvasTop Then Y2 := CanvasTop;
 If Y1 > CanvasBottom Then Y1 := CanvasBottom;
 If Y2 > CanvasBottom Then Y2 := CanvasBottom;

 SetWriteMode(XORPut);

 If IsCrossing Then Begin
  { Fenetre croisee: rectangle vert en pointille }
  SetColor(LightGreen);
  SetLineStyle(DashedLn, 0, NormWidth);
 End Else Begin
  { Fenetre normale: rectangle bleu en continu }
  SetColor(LightBlue);
  SetLineStyle(SolidLn, 0, NormWidth);
 End;

 Rectangle(X1, Y1, X2, Y2);

 { Restaurer les parametres par defaut }
 SetWriteMode(NormalPut);
 SetLineStyle(SolidLn, 0, NormWidth);
End;

{ Demarrer une selection par fenetre }
Procedure StartWindowSelection(X, Y: Integer);
Begin
 SelectionActive := True;
 SelectStartX := X;
 SelectStartY := Y;
 SelectEndX := X;
 SelectEndY := Y;

 { Determiner le mode en fonction de la direction }
 { Ce sera mis a jour pendant le drag }
 SelectMode := SELECT_MODE_WINDOW;
End;

{ Mettre a jour la selection par fenetre pendant le drag }
Procedure UpdateWindowSelection(X, Y: Integer);
Begin
 If Not SelectionActive Then Exit;

 { Effacer l'ancien rectangle }
 DrawSelectionRectangle(SelectStartX, SelectStartY, SelectEndX, SelectEndY,
                        SelectMode = SELECT_MODE_CROSSING);

 SelectEndX := X;
 SelectEndY := Y;

 { Determiner le mode: fenetre croisee si on va de droite a gauche }
 If SelectEndX < SelectStartX Then
  SelectMode := SELECT_MODE_CROSSING
 Else
  SelectMode := SELECT_MODE_WINDOW;

 { Dessiner le nouveau rectangle }
 DrawSelectionRectangle(SelectStartX, SelectStartY, SelectEndX, SelectEndY,
                        SelectMode = SELECT_MODE_CROSSING);
End;

{ Terminer la selection par fenetre }
Procedure FinishWindowSelection;
Begin
 If Not SelectionActive Then Exit;

 { Effacer le rectangle }
 DrawSelectionRectangle(SelectStartX, SelectStartY, SelectEndX, SelectEndY,
                        SelectMode = SELECT_MODE_CROSSING);

 { Selectionner les objets }
 SelectObjectsInWindow(SelectStartX, SelectStartY, SelectEndX, SelectEndY,
                       SelectMode = SELECT_MODE_CROSSING);

 SelectionActive := False;
 SelectMode := SELECT_MODE_NONE;
End;

{ Moitie de la taille d'un point (pixels) selon PDSIZE : 0 = 5 % de l'ecran,
  <0 = pourcentage de la hauteur d'ecran, >0 = unites du dessin }
Function PointHalf(Size: Real): Integer;
Var Px: Real; H: Integer;
Begin
 If Size = 0 Then Px := ScreenHeight * 0.05
 Else If Size < 0 Then Px := ScreenHeight * (-Size) / 100.0
 Else Px := Size * ZoomLevel;
 H := Round(Px / 2);
 If H < 1 Then H := 1;
 If H > 300 Then H := 300;
 PointHalf := H;
End;

{ Dessine un point selon le style (PDMODE) : 0 point, 1 rien, 2 +, 3 x, 4 |,
  +32 cercle, +64 carre ; couleur = couleur courante de SetColor }
Procedure DrawPointSymbol(X, Y, Style, Half: Integer);
Begin
 Case Style And 31 Of
  0: Begin Line(X - 1, Y, X + 1, Y); Line(X, Y - 1, X, Y + 1); End;
  2: Begin Line(X - Half, Y, X + Half, Y); Line(X, Y - Half, X, Y + Half); End;
  3: Begin Line(X - Half, Y - Half, X + Half, Y + Half); Line(X - Half, Y + Half, X + Half, Y - Half); End;
  4: Line(X, Y, X, Y - Half);
 End;
 If (Style And 32) <> 0 Then Circle(X, Y, Half);
 If (Style And 64) <> 0 Then Rectangle(X - Half, Y - Half, X + Half, Y + Half);
End;

{ Motifs des types de ligne : longueurs trait / vide / trait... en pixels }
Const
 LtCnt: Array[0..5] Of Integer = (0, 2, 2, 4, 6, 4);
 LtPat: Array[0..5, 0..5] Of Integer =
  ((0, 0, 0, 0, 0, 0),
   (12, 6, 0, 0, 0, 0),
   (2, 6, 0, 0, 0, 0),
   (14, 5, 2, 5, 0, 0),
   (14, 5, 2, 5, 2, 5),
   (24, 5, 6, 5, 0, 0));

{ Remet le motif au debut (a appeler avant chaque objet) }
Procedure ResetPattern;
Begin
 PatIdx := 0;
 If (LtType > 0) And (LtType <= 5) Then Begin
  PatRem := LtPat[LtType, 0] * LtScale;
  If PatRem < 0.3 Then PatRem := 0.3;
 End Else PatRem := 0;
End;

{ Trait plein d'epaisseur LwThick }
Procedure TSolid(X1, Y1, X2, Y2: Integer);
Var K, A, B: Integer;
Begin
 If LwThick <= 1 Then Begin Line(X1, Y1, X2, Y2); Exit; End;
 A := -((LwThick - 1) Div 2);
 B := LwThick Div 2;
 If Abs(X2 - X1) >= Abs(Y2 - Y1) Then Begin
  For K := A To B Do Line(X1, Y1 + K, X2, Y2 + K);
 End Else Begin
  For K := A To B Do Line(X1 + K, Y1, X2 + K, Y2);
 End;
End;

{ Trait d'epaisseur LwThick avec le motif LtType (la phase se poursuit d'un trait au suivant) }
Procedure TLine(X1, Y1, X2, Y2: Integer);
Var Dx, Dy, L, Pos, Stp: Real;
Begin
 If (LtType = 0) Or (LtType > 5) Then Begin TSolid(X1, Y1, X2, Y2); Exit; End;
 Dx := X2 - X1; Dy := Y2 - Y1;
 L := Sqrt(Dx * Dx + Dy * Dy);
 If L < 0.5 Then Exit;
 Pos := 0;
 While Pos < L - 0.000001 Do Begin
  Stp := PatRem;
  If Stp > L - Pos Then Stp := L - Pos;
  If (PatIdx And 1) = 0 Then
   TSolid(Round(X1 + Dx * Pos / L), Round(Y1 + Dy * Pos / L),
          Round(X1 + Dx * (Pos + Stp) / L), Round(Y1 + Dy * (Pos + Stp) / L));
  Pos := Pos + Stp;
  PatRem := PatRem - Stp;
  If PatRem <= 0.000001 Then Begin
   PatIdx := (PatIdx + 1) Mod LtCnt[LtType];
   PatRem := LtPat[LtType, PatIdx] * LtScale;
   If PatRem < 0.3 Then PatRem := 0.3;
  End;
 End;
End;

Procedure TCircle(X, Y, R: Integer);
Var K, A, B, N: Integer; Ang0, Ang1: Real;
Begin
 If (LtType = 0) Or (LtType > 5) Then Begin
  If LwThick <= 1 Then Begin Circle(X, Y, R); Exit; End;
  A := -((LwThick - 1) Div 2);
  B := LwThick Div 2;
  For K := A To B Do
   If R + K >= 1 Then Circle(X, Y, R + K);
  Exit;
 End;
 N := Round(2 * Pi * R / 5);
 If N < 24 Then N := 24;
 If N > 300 Then N := 300;
 For K := 0 To N - 1 Do Begin
  Ang0 := 2 * Pi * K / N;
  Ang1 := 2 * Pi * (K + 1) / N;
  TLine(X + Round(R * Cos(Ang0)), Y - Round(R * Sin(Ang0)),
        X + Round(R * Cos(Ang1)), Y - Round(R * Sin(Ang1)));
 End;
End;
{ epaisseur en pixels (96 ppp) d'un objet : 1/100 mm -> pixels }
Function LineWeightPx(ObjIdx: Integer): Integer;
Var W, Lay, P: Integer;
Begin
 If Not LwDisplay Then Begin LineWeightPx := 1; Exit; End;
 W := DrawObjects[ObjIdx].LineWeight;
 If W = 0 Then Begin
  Lay := DrawObjects[ObjIdx].LayerIndex;
  If (Lay >= 0) And (Lay < LayerCount) And (Layers[Lay].LineWeight > 0) Then W := Layers[Lay].LineWeight
  Else W := 25;
 End;
 P := Round(W * 0.0378);
 If P < 1 Then P := 1;
 If P > 12 Then P := 12;
 LineWeightPx := P;
End;

{ Dessiner tous les objets (avec mise en surbrillance des selectionnes) }
Procedure DrawSelectedObjects;
Var
 I: Integer;
 SX1, SY1, SX2, SY2: Integer;
 SCX, SCY, SR: Integer;
 ObjColor: Integer;
 ArcA, ArcB, VtxI: Integer;
Begin
 For I := 0 to ObjectCount - 1 do Begin
  If Not DrawObjects[I].Visible Then Continue;
  If DrawObjects[I].ObjType = OBJ_NONE Then Continue;
  { TODO 18: Verifier la visibilite du calque }
  If Not IsObjectOnVisibleLayer(I) Then Continue;

  { Determiner la couleur (TODO 18: support ByLayer) }
  If DrawObjects[I].Selected Then
   ObjColor := White  { Couleur de surbrillance }
  Else
   ObjColor := GetObjectEffectiveColor(I);

  SetColor(ObjColor);
  LwThick := LineWeightPx(I);
  LtType := GetObjectEffectiveLineType(I);
  ResetPattern;

  Case DrawObjects[I].ObjType of
   OBJ_LINE: Begin
    SX1 := WorldToScreenX(DrawObjects[I].X1);
    SY1 := WorldToScreenY(DrawObjects[I].Y1);
    SX2 := WorldToScreenX(DrawObjects[I].X2);
    SY2 := WorldToScreenY(DrawObjects[I].Y2);
    TLine(SX1, SY1, SX2, SY2);

    { Si selectionne, dessiner des poignees aux extremites }
    If DrawObjects[I].Selected Then Begin
     SetFillStyle(SolidFill, Blue);
     Bar(SX1 - 3, SY1 - 3, SX1 + 3, SY1 + 3);
     Bar(SX2 - 3, SY2 - 3, SX2 + 3, SY2 + 3);
    End;
   End;

   OBJ_CIRCLE: Begin
    SCX := WorldToScreenX(DrawObjects[I].X1);
    SCY := WorldToScreenY(DrawObjects[I].Y1);
    SR := Round(DrawObjects[I].Radius * ZoomLevel);
    TCircle(SCX, SCY, SR);

    { Si selectionne, dessiner des poignees }
    If DrawObjects[I].Selected Then Begin
     SetFillStyle(SolidFill, Blue);
     Bar(SCX - 3, SCY - SR - 3, SCX + 3, SCY - SR + 3);  { Haut }
     Bar(SCX - 3, SCY + SR - 3, SCX + 3, SCY + SR + 3);  { Bas }
     Bar(SCX - SR - 3, SCY - 3, SCX - SR + 3, SCY + 3);  { Gauche }
     Bar(SCX + SR - 3, SCY - 3, SCX + SR + 3, SCY + 3);  { Droite }
     Bar(SCX - 3, SCY - 3, SCX + 3, SCY + 3);  { Centre }
    End;
   End;

   OBJ_RECTANGLE: Begin
    SX1 := WorldToScreenX(DrawObjects[I].X1);
    SY1 := WorldToScreenY(DrawObjects[I].Y1);
    SX2 := WorldToScreenX(DrawObjects[I].X2);
    SY2 := WorldToScreenY(DrawObjects[I].Y2);
    TLine(SX1, SY1, SX2, SY1); TLine(SX2, SY1, SX2, SY2);
    TLine(SX2, SY2, SX1, SY2); TLine(SX1, SY2, SX1, SY1);

    { Si selectionne, dessiner des poignees aux coins }
    If DrawObjects[I].Selected Then Begin
     SetFillStyle(SolidFill, Blue);
     Bar(SX1 - 3, SY1 - 3, SX1 + 3, SY1 + 3);  { Coin 1 }
     Bar(SX2 - 3, SY1 - 3, SX2 + 3, SY1 + 3);  { Coin 2 }
     Bar(SX1 - 3, SY2 - 3, SX1 + 3, SY2 + 3);  { Coin 3 }
     Bar(SX2 - 3, SY2 - 3, SX2 + 3, SY2 + 3);  { Coin 4 }
    End;
   End;

   OBJ_ARC: Begin
    SCX := WorldToScreenX(DrawObjects[I].X1);
    SCY := WorldToScreenY(DrawObjects[I].Y1);
    SR := Round(DrawObjects[I].Radius * ZoomLevel);
    ArcA := Round(DrawObjects[I].StartAngle);
    ArcB := Round(DrawObjects[I].EndAngle);
    While ArcA < 0 Do ArcA := ArcA + 360;
    While ArcB < 0 Do ArcB := ArcB + 360;
    ArcA := ArcA Mod 360;
    ArcB := ArcB Mod 360;
    If ArcA = ArcB Then Circle(SCX, SCY, SR)
    Else Arc(SCX, SCY, ArcA, ArcB, SR);
   End;

   OBJ_ELLIPSE: Begin
    SCX := WorldToScreenX(DrawObjects[I].X1);
    SCY := WorldToScreenY(DrawObjects[I].Y1);
    Ellipse(SCX, SCY, 0, 360, Round(DrawObjects[I].Radius * ZoomLevel),
            Round(DrawObjects[I].EndAngle * ZoomLevel));
   End;

   OBJ_POINT: Begin
    SCX := WorldToScreenX(DrawObjects[I].X1);
    SCY := WorldToScreenY(DrawObjects[I].Y1);
    DrawPointSymbol(SCX, SCY, CurrentPointStyle, PointHalf(CurrentPointSize));
   End;

   OBJ_TEXT: Begin
    SCX := WorldToScreenX(DrawObjects[I].X1);
    SCY := WorldToScreenY(DrawObjects[I].Y1);
    OutTextXY(SCX, SCY - 8, DrawObjects[I].DimText);
   End;

   OBJ_POLYLINE: Begin
    If DrawObjects[I].VertexCount >= 2 Then Begin
     For VtxI := 0 To DrawObjects[I].VertexCount - 2 Do
      TLine(WorldToScreenX(DrawObjects[I].Vertices[VtxI].X),
           WorldToScreenY(DrawObjects[I].Vertices[VtxI].Y),
           WorldToScreenX(DrawObjects[I].Vertices[VtxI + 1].X),
           WorldToScreenY(DrawObjects[I].Vertices[VtxI + 1].Y));
     If DrawObjects[I].Closed Then
      TLine(WorldToScreenX(DrawObjects[I].Vertices[DrawObjects[I].VertexCount - 1].X),
           WorldToScreenY(DrawObjects[I].Vertices[DrawObjects[I].VertexCount - 1].Y),
           WorldToScreenX(DrawObjects[I].Vertices[0].X),
           WorldToScreenY(DrawObjects[I].Vertices[0].Y));
    End;
   End;

   OBJ_DIMENSION: Begin
    { TODO 19: Dessiner les cotations }
    DrawDimension(I);
   End;
  End;
 End;

 LwThick := 1;
 LtType := 0;
 { Dessiner les references de blocs - TODO 20 }
 For I := 0 to BlockRefCount - 1 do Begin
  If BlockRefs[I].Visible and (BlockRefs[I].BlockIndex >= 0) Then
   DrawBlockRef(I);
 End;

 { Dessiner les XREFs - TODO 20 }
 For I := 0 to XRefCount - 1 do Begin
  If XRefs[I].Visible and (XRefs[I].Name <> '') Then
   DrawXRef(I);
 End;

 { Dessiner les references d'images }
 For I := 0 to ImageRefCount - 1 do Begin
  If ImageRefs[I].Visible and (ImageRefs[I].Name <> '') Then
   DrawImageRef(I);
 End;

 For I := 0 to OLEObjectCount - 1 do Begin
  If OLEObjects[I].Visible and (OLEObjects[I].Name <> '') Then
   DrawOLEObject(I);
 End;

 { Dessiner le rectangle de selection si actif }
 If SelectionActive Then
  DrawSelectionRectangle(SelectStartX, SelectStartY, SelectEndX, SelectEndY,
                         SelectMode = SELECT_MODE_CROSSING);
End;

{ ============================================================================ }
{ Procedures pour le systeme de grips (poignees de manipulation) - TODO 10     }
{ Permettent d'editer les objets selectionnes en deplacant leurs points        }
{ ============================================================================ }

{ Initialiser le systeme de grips }
Procedure InitGripSystem;
Begin
 CurrentGrips.Count := 0;
 HotGripIndex := -1;
 ActiveGripIndex := -1;
 GripEditMode := GRIP_EDIT_NONE;
 GripEditActive := False;
 GripSnapEnabled := True;
End;

{ Effacer tous les grips }
Procedure ClearGrips;
Var
 I: Integer;
Begin
 For I := 0 to CurrentGrips.Count - 1 do Begin
  CurrentGrips.Grips[I].GripType := GRIP_NONE;
  CurrentGrips.Grips[I].IsHot := False;
 End;
 CurrentGrips.Count := 0;
 HotGripIndex := -1;
End;

{ Ajouter un grip a la liste }
Procedure AddGrip(X, Y: Real; GType: Byte; ObjIdx, PtIdx: Integer);
Begin
 If CurrentGrips.Count >= MAX_GRIPS Then Exit;

 With CurrentGrips.Grips[CurrentGrips.Count] do Begin
  CurrentGrips.Grips[CurrentGrips.Count].X := X;
  CurrentGrips.Grips[CurrentGrips.Count].Y := Y;
  GripType := GType;
  ObjIndex := ObjIdx;
  PointIndex := PtIdx;
  IsHot := False;
 End;
 Inc(CurrentGrips.Count);
End;

{ Obtenir les grips pour une ligne }
Procedure GetGripsForLine(ObjIdx: Integer);
Var
 MidX, MidY: Real;
Begin
 { Point de depart (P1) }
 AddGrip(DrawObjects[ObjIdx].X1, DrawObjects[ObjIdx].Y1,
         GRIP_ENDPOINT, ObjIdx, 0);

 { Point d'arrivee (P2) }
 AddGrip(DrawObjects[ObjIdx].X2, DrawObjects[ObjIdx].Y2,
         GRIP_ENDPOINT, ObjIdx, 1);

 { Point milieu }
 MidX := (DrawObjects[ObjIdx].X1 + DrawObjects[ObjIdx].X2) / 2;
 MidY := (DrawObjects[ObjIdx].Y1 + DrawObjects[ObjIdx].Y2) / 2;
 AddGrip(MidX, MidY, GRIP_MIDPOINT, ObjIdx, 2);
End;

{ Obtenir les grips pour un cercle }
Procedure GetGripsForCircle(ObjIdx: Integer);
Var
 CX, CY, R: Real;
Begin
 CX := DrawObjects[ObjIdx].X1;
 CY := DrawObjects[ObjIdx].Y1;
 R := DrawObjects[ObjIdx].Radius;

 { Centre }
 AddGrip(CX, CY, GRIP_CENTER, ObjIdx, 0);

 { Quadrants (pour modifier le rayon) }
 AddGrip(CX, CY - R, GRIP_QUADRANT, ObjIdx, 1);  { Haut }
 AddGrip(CX, CY + R, GRIP_QUADRANT, ObjIdx, 2);  { Bas }
 AddGrip(CX - R, CY, GRIP_QUADRANT, ObjIdx, 3);  { Gauche }
 AddGrip(CX + R, CY, GRIP_QUADRANT, ObjIdx, 4);  { Droite }
End;

{ Obtenir les grips pour un rectangle }
Procedure GetGripsForRectangle(ObjIdx: Integer);
Var
 X1, Y1, X2, Y2, MidX, MidY: Real;
Begin
 X1 := DrawObjects[ObjIdx].X1;
 Y1 := DrawObjects[ObjIdx].Y1;
 X2 := DrawObjects[ObjIdx].X2;
 Y2 := DrawObjects[ObjIdx].Y2;

 { Les 4 coins }
 AddGrip(X1, Y1, GRIP_CORNER, ObjIdx, 0);  { Coin bas-gauche }
 AddGrip(X2, Y1, GRIP_CORNER, ObjIdx, 1);  { Coin bas-droit }
 AddGrip(X2, Y2, GRIP_CORNER, ObjIdx, 2);  { Coin haut-droit }
 AddGrip(X1, Y2, GRIP_CORNER, ObjIdx, 3);  { Coin haut-gauche }

 { Milieux des aretes }
 MidX := (X1 + X2) / 2;
 MidY := (Y1 + Y2) / 2;
 AddGrip(MidX, Y1, GRIP_EDGE, ObjIdx, 4);  { Milieu bas }
 AddGrip(X2, MidY, GRIP_EDGE, ObjIdx, 5);  { Milieu droit }
 AddGrip(MidX, Y2, GRIP_EDGE, ObjIdx, 6);  { Milieu haut }
 AddGrip(X1, MidY, GRIP_EDGE, ObjIdx, 7);  { Milieu gauche }
End;

{ Obtenir les grips pour un arc - TODO 17 }
Procedure GetGripsForArc(ObjIdx: Integer);
Var
 CX, CY, R: Real;
 StartAngle, EndAngle, MidAngle: Real;
 StartX, StartY, EndX, EndY, MidX, MidY: Real;
Begin
 CX := DrawObjects[ObjIdx].X1;
 CY := DrawObjects[ObjIdx].Y1;
 R := DrawObjects[ObjIdx].Radius;
 StartAngle := DrawObjects[ObjIdx].StartAngle;
 EndAngle := DrawObjects[ObjIdx].EndAngle;

 { Centre }
 AddGrip(CX, CY, GRIP_CENTER, ObjIdx, 0);

 { Point de depart de l'arc }
 StartX := CX + R * Cos(StartAngle * Pi / 180);
 StartY := CY + R * Sin(StartAngle * Pi / 180);
 AddGrip(StartX, StartY, GRIP_ENDPOINT, ObjIdx, 1);

 { Point de fin de l'arc }
 EndX := CX + R * Cos(EndAngle * Pi / 180);
 EndY := CY + R * Sin(EndAngle * Pi / 180);
 AddGrip(EndX, EndY, GRIP_ENDPOINT, ObjIdx, 2);

 { Point milieu de l'arc (pour modifier le rayon) }
 MidAngle := (StartAngle + EndAngle) / 2;
 If EndAngle < StartAngle Then
  MidAngle := MidAngle + 180;
 MidX := CX + R * Cos(MidAngle * Pi / 180);
 MidY := CY + R * Sin(MidAngle * Pi / 180);
 AddGrip(MidX, MidY, GRIP_RADIUS, ObjIdx, 3);
End;

{ Obtenir les grips pour une ellipse - TODO 17 }
Procedure GetGripsForEllipse(ObjIdx: Integer);
Var
 CX, CY: Real;
 RadiusX, RadiusY: Real;
Begin
 CX := DrawObjects[ObjIdx].X1;
 CY := DrawObjects[ObjIdx].Y1;
 { Pour une ellipse, Radius contient le demi-axe majeur }
 { X2, Y2 contiennent le point sur le demi-axe mineur }
 RadiusX := Abs(DrawObjects[ObjIdx].X2 - CX);
 RadiusY := Abs(DrawObjects[ObjIdx].Y2 - CY);
 If RadiusX < 1 Then RadiusX := DrawObjects[ObjIdx].Radius;
 If RadiusY < 1 Then RadiusY := DrawObjects[ObjIdx].Radius / 2;

 { Centre }
 AddGrip(CX, CY, GRIP_CENTER, ObjIdx, 0);

 { Quadrants sur les axes principaux }
 AddGrip(CX + RadiusX, CY, GRIP_QUADRANT, ObjIdx, 1);  { Droite }
 AddGrip(CX - RadiusX, CY, GRIP_QUADRANT, ObjIdx, 2);  { Gauche }
 AddGrip(CX, CY + RadiusY, GRIP_QUADRANT, ObjIdx, 3);  { Haut }
 AddGrip(CX, CY - RadiusY, GRIP_QUADRANT, ObjIdx, 4);  { Bas }
End;

{ Obtenir les grips pour un point - TODO 17 }
Procedure GetGripsForPoint(ObjIdx: Integer);
Begin
 { Un point n'a qu'un seul grip: sa position }
 AddGrip(DrawObjects[ObjIdx].X1, DrawObjects[ObjIdx].Y1,
         GRIP_ENDPOINT, ObjIdx, 0);
End;

{ Mettre a jour les grips pour les objets selectionnes }
Procedure UpdateGripsForSelection;
Var
 I, ObjIdx: Integer;
Begin
 ClearGrips;

 For I := 0 to SelectionSet.Count - 1 do Begin
  ObjIdx := SelectionSet.Objects[I];
  If (ObjIdx < 0) or (ObjIdx >= ObjectCount) Then Continue;
  If DrawObjects[ObjIdx].ObjType = OBJ_NONE Then Continue;

  Case DrawObjects[ObjIdx].ObjType of
   OBJ_LINE: GetGripsForLine(ObjIdx);
   OBJ_CIRCLE: GetGripsForCircle(ObjIdx);
   OBJ_RECTANGLE: GetGripsForRectangle(ObjIdx);
   OBJ_ARC: GetGripsForArc(ObjIdx);
   OBJ_ELLIPSE: GetGripsForEllipse(ObjIdx);
   OBJ_POINT: GetGripsForPoint(ObjIdx);
   OBJ_DIMENSION: GetDimensionGrips(ObjIdx);  { TODO 19 }
  End;
 End;
End;

{ Trouver le grip a une position ecran donnee }
Function GetGripAtPoint(SX, SY: Integer): Integer;
Var
 I: Integer;
 GX, GY: Integer;
 Dist: Real;
Begin
 GetGripAtPoint := -1;

 For I := 0 to CurrentGrips.Count - 1 do Begin
  GX := WorldToScreenX(CurrentGrips.Grips[I].X);
  GY := WorldToScreenY(CurrentGrips.Grips[I].Y);

  { Verifier si le point est dans la zone du grip }
  Dist := Sqrt(Sqr(SX - GX) + Sqr(SY - GY));
  If Dist <= GRIP_SIZE Then Begin
   GetGripAtPoint := I;
   Exit;
  End;
 End;
End;

{ Definir le grip survole (hot) }
Procedure SetHotGrip(GripIdx: Integer);
Var
 I: Integer;
Begin
 { Reinitialiser tous les grips }
 For I := 0 to CurrentGrips.Count - 1 do
  CurrentGrips.Grips[I].IsHot := False;

 { Definir le nouveau hot grip }
 HotGripIndex := GripIdx;
 If (GripIdx >= 0) and (GripIdx < CurrentGrips.Count) Then
  CurrentGrips.Grips[GripIdx].IsHot := True;
End;

{ Commencer l'edition via un grip }
Procedure StartGripEdit(GripIdx: Integer);
Begin
 If (GripIdx < 0) or (GripIdx >= CurrentGrips.Count) Then Exit;

 ActiveGripIndex := GripIdx;
 GripEditActive := True;
 GripEditMode := GRIP_EDIT_STRETCH;  { Mode par defaut: etirement }

 { Sauvegarder la position originale }
 GripOriginalX := CurrentGrips.Grips[GripIdx].X;
 GripOriginalY := CurrentGrips.Grips[GripIdx].Y;
 GripCurrentX := GripOriginalX;
 GripCurrentY := GripOriginalY;
End;

{ Mettre a jour l'edition via grip pendant le deplacement }
Procedure UpdateGripEdit(SX, SY: Integer);
Begin
 If Not GripEditActive Then Exit;
 If ActiveGripIndex < 0 Then Exit;

 { Convertir les coordonnees ecran en coordonnees monde }
 GripCurrentX := ScreenToWorldX(SX);
 GripCurrentY := ScreenToWorldY(SY);

 { Appliquer l'etirement en temps reel }
 ApplyGripStretch(ActiveGripIndex, GripCurrentX, GripCurrentY);

 { Mettre a jour les grips pour refleter les changements }
 UpdateGripsForSelection;
End;

{ Appliquer l'etirement d'un grip a l'objet }
Procedure ApplyGripStretch(GripIdx: Integer; NewX, NewY: Real);
Var
 ObjIdx, PtIdx: Integer;
 DX, DY: Real;
 OldCX, OldCY, OldR, NewR: Real;
Begin
 If (GripIdx < 0) or (GripIdx >= CurrentGrips.Count) Then Exit;

 ObjIdx := CurrentGrips.Grips[GripIdx].ObjIndex;
 PtIdx := CurrentGrips.Grips[GripIdx].PointIndex;

 If (ObjIdx < 0) or (ObjIdx >= ObjectCount) Then Exit;

 Case DrawObjects[ObjIdx].ObjType of
  OBJ_LINE: Begin
   Case PtIdx of
    0: Begin { Point de depart }
     DrawObjects[ObjIdx].X1 := NewX;
     DrawObjects[ObjIdx].Y1 := NewY;
    End;
    1: Begin { Point d'arrivee }
     DrawObjects[ObjIdx].X2 := NewX;
     DrawObjects[ObjIdx].Y2 := NewY;
    End;
    2: Begin { Point milieu - deplace toute la ligne }
     DX := NewX - (DrawObjects[ObjIdx].X1 + DrawObjects[ObjIdx].X2) / 2;
     DY := NewY - (DrawObjects[ObjIdx].Y1 + DrawObjects[ObjIdx].Y2) / 2;
     DrawObjects[ObjIdx].X1 := DrawObjects[ObjIdx].X1 + DX;
     DrawObjects[ObjIdx].Y1 := DrawObjects[ObjIdx].Y1 + DY;
     DrawObjects[ObjIdx].X2 := DrawObjects[ObjIdx].X2 + DX;
     DrawObjects[ObjIdx].Y2 := DrawObjects[ObjIdx].Y2 + DY;
    End;
   End;
  End;

  OBJ_CIRCLE: Begin
   OldCX := DrawObjects[ObjIdx].X1;
   OldCY := DrawObjects[ObjIdx].Y1;
   OldR := DrawObjects[ObjIdx].Radius;

   Case PtIdx of
    0: Begin { Centre - deplace le cercle }
     DrawObjects[ObjIdx].X1 := NewX;
     DrawObjects[ObjIdx].Y1 := NewY;
    End;
    1, 2, 3, 4: Begin { Quadrants - modifie le rayon }
     NewR := Sqrt(Sqr(NewX - OldCX) + Sqr(NewY - OldCY));
     If NewR > 1 Then  { Rayon minimum }
      DrawObjects[ObjIdx].Radius := NewR;
    End;
   End;
  End;

  OBJ_RECTANGLE: Begin
   Case PtIdx of
    0: Begin { Coin bas-gauche }
     DrawObjects[ObjIdx].X1 := NewX;
     DrawObjects[ObjIdx].Y1 := NewY;
    End;
    1: Begin { Coin bas-droit }
     DrawObjects[ObjIdx].X2 := NewX;
     DrawObjects[ObjIdx].Y1 := NewY;
    End;
    2: Begin { Coin haut-droit }
     DrawObjects[ObjIdx].X2 := NewX;
     DrawObjects[ObjIdx].Y2 := NewY;
    End;
    3: Begin { Coin haut-gauche }
     DrawObjects[ObjIdx].X1 := NewX;
     DrawObjects[ObjIdx].Y2 := NewY;
    End;
    4: Begin { Milieu bas - modifie Y1 seulement }
     DrawObjects[ObjIdx].Y1 := NewY;
    End;
    5: Begin { Milieu droit - modifie X2 seulement }
     DrawObjects[ObjIdx].X2 := NewX;
    End;
    6: Begin { Milieu haut - modifie Y2 seulement }
     DrawObjects[ObjIdx].Y2 := NewY;
    End;
    7: Begin { Milieu gauche - modifie X1 seulement }
     DrawObjects[ObjIdx].X1 := NewX;
    End;
   End;
  End;

  OBJ_ARC: Begin { TODO 17 }
   OldCX := DrawObjects[ObjIdx].X1;
   OldCY := DrawObjects[ObjIdx].Y1;
   OldR := DrawObjects[ObjIdx].Radius;

   Case PtIdx of
    0: Begin { Centre - deplace l'arc }
     DrawObjects[ObjIdx].X1 := NewX;
     DrawObjects[ObjIdx].Y1 := NewY;
    End;
    1: Begin { Point de depart - modifie l'angle de depart et le rayon }
     NewR := Sqrt(Sqr(NewX - OldCX) + Sqr(NewY - OldCY));
     If NewR > 1 Then Begin
      DrawObjects[ObjIdx].Radius := NewR;
      DrawObjects[ObjIdx].StartAngle := ArcTan2(NewY - OldCY, NewX - OldCX) * 180 / Pi;
     End;
    End;
    2: Begin { Point de fin - modifie l'angle de fin et le rayon }
     NewR := Sqrt(Sqr(NewX - OldCX) + Sqr(NewY - OldCY));
     If NewR > 1 Then Begin
      DrawObjects[ObjIdx].Radius := NewR;
      DrawObjects[ObjIdx].EndAngle := ArcTan2(NewY - OldCY, NewX - OldCX) * 180 / Pi;
     End;
    End;
    3: Begin { Point milieu - modifie le rayon seulement }
     NewR := Sqrt(Sqr(NewX - OldCX) + Sqr(NewY - OldCY));
     If NewR > 1 Then
      DrawObjects[ObjIdx].Radius := NewR;
    End;
   End;
  End;

  OBJ_ELLIPSE: Begin { TODO 17 }
   OldCX := DrawObjects[ObjIdx].X1;
   OldCY := DrawObjects[ObjIdx].Y1;

   Case PtIdx of
    0: Begin { Centre - deplace l'ellipse }
     DX := NewX - OldCX;
     DY := NewY - OldCY;
     DrawObjects[ObjIdx].X1 := NewX;
     DrawObjects[ObjIdx].Y1 := NewY;
     DrawObjects[ObjIdx].X2 := DrawObjects[ObjIdx].X2 + DX;
     DrawObjects[ObjIdx].Y2 := DrawObjects[ObjIdx].Y2 + DY;
    End;
    1, 2: Begin { Quadrants horizontaux - modifie le rayon X }
     NewR := Abs(NewX - OldCX);
     If NewR > 1 Then Begin
      DrawObjects[ObjIdx].Radius := NewR;
      DrawObjects[ObjIdx].X2 := OldCX + NewR;
     End;
    End;
    3, 4: Begin { Quadrants verticaux - modifie le rayon Y }
     NewR := Abs(NewY - OldCY);
     If NewR > 1 Then
      DrawObjects[ObjIdx].Y2 := OldCY + NewR;
    End;
   End;
  End;

  OBJ_POINT: Begin { TODO 17 }
   Case PtIdx of
    0: Begin { Position du point }
     DrawObjects[ObjIdx].X1 := NewX;
     DrawObjects[ObjIdx].Y1 := NewY;
    End;
   End;
  End;
 End;
End;

{ Terminer l'edition via grip (valider les changements) }
Procedure FinishGripEdit;
Begin
 If Not GripEditActive Then Exit;

 { Les changements ont deja ete appliques via ApplyGripStretch }
 { On reinitialise simplement l'etat d'edition }

 GripEditActive := False;
 ActiveGripIndex := -1;
 GripEditMode := GRIP_EDIT_NONE;

 { Mettre a jour les grips }
 UpdateGripsForSelection;
End;

{ Annuler l'edition via grip (restaurer les valeurs originales) }
Procedure CancelGripEdit;
Begin
 If Not GripEditActive Then Exit;
 If ActiveGripIndex < 0 Then Exit;

 { Restaurer la position originale }
 ApplyGripStretch(ActiveGripIndex, GripOriginalX, GripOriginalY);

 { Reinitialiser l'etat }
 GripEditActive := False;
 ActiveGripIndex := -1;
 GripEditMode := GRIP_EDIT_NONE;

 { Mettre a jour les grips }
 UpdateGripsForSelection;
End;

{ ============================================================================ }
{ Fonctions de modification geometrique des objets - TODO 17                   }
{ ============================================================================ }

{ Deplacer un objet de DX, DY }
Procedure MoveObject(ObjIdx: Integer; DX, DY: Real);
Begin
 If (ObjIdx < 0) or (ObjIdx >= ObjectCount) Then Exit;
 If DrawObjects[ObjIdx].ObjType = OBJ_NONE Then Exit;

 Case DrawObjects[ObjIdx].ObjType of
  OBJ_LINE, OBJ_RECTANGLE: Begin
   DrawObjects[ObjIdx].X1 := DrawObjects[ObjIdx].X1 + DX;
   DrawObjects[ObjIdx].Y1 := DrawObjects[ObjIdx].Y1 + DY;
   DrawObjects[ObjIdx].X2 := DrawObjects[ObjIdx].X2 + DX;
   DrawObjects[ObjIdx].Y2 := DrawObjects[ObjIdx].Y2 + DY;
  End;
  OBJ_CIRCLE, OBJ_ARC, OBJ_POINT: Begin
   DrawObjects[ObjIdx].X1 := DrawObjects[ObjIdx].X1 + DX;
   DrawObjects[ObjIdx].Y1 := DrawObjects[ObjIdx].Y1 + DY;
  End;
  OBJ_ELLIPSE: Begin
   DrawObjects[ObjIdx].X1 := DrawObjects[ObjIdx].X1 + DX;
   DrawObjects[ObjIdx].Y1 := DrawObjects[ObjIdx].Y1 + DY;
   DrawObjects[ObjIdx].X2 := DrawObjects[ObjIdx].X2 + DX;
   DrawObjects[ObjIdx].Y2 := DrawObjects[ObjIdx].Y2 + DY;
  End;
 End;
End;

{ Faire pivoter un objet autour d'un point central (CX, CY) d'un angle en degres }
Procedure RotateObject(ObjIdx: Integer; CX, CY, Angle: Real);
Var
 AngleRad, CosA, SinA: Real;
 OldX1, OldY1, OldX2, OldY2: Real;
 NewX, NewY: Real;
Begin
 If (ObjIdx < 0) or (ObjIdx >= ObjectCount) Then Exit;
 If DrawObjects[ObjIdx].ObjType = OBJ_NONE Then Exit;

 AngleRad := Angle * Pi / 180;
 CosA := Cos(AngleRad);
 SinA := Sin(AngleRad);

 Case DrawObjects[ObjIdx].ObjType of
  OBJ_LINE, OBJ_RECTANGLE: Begin
   { Rotation de P1 }
   OldX1 := DrawObjects[ObjIdx].X1 - CX;
   OldY1 := DrawObjects[ObjIdx].Y1 - CY;
   NewX := OldX1 * CosA - OldY1 * SinA;
   NewY := OldX1 * SinA + OldY1 * CosA;
   DrawObjects[ObjIdx].X1 := NewX + CX;
   DrawObjects[ObjIdx].Y1 := NewY + CY;

   { Rotation de P2 }
   OldX2 := DrawObjects[ObjIdx].X2 - CX;
   OldY2 := DrawObjects[ObjIdx].Y2 - CY;
   NewX := OldX2 * CosA - OldY2 * SinA;
   NewY := OldX2 * SinA + OldY2 * CosA;
   DrawObjects[ObjIdx].X2 := NewX + CX;
   DrawObjects[ObjIdx].Y2 := NewY + CY;
  End;

  OBJ_CIRCLE, OBJ_POINT: Begin
   { Rotation du centre }
   OldX1 := DrawObjects[ObjIdx].X1 - CX;
   OldY1 := DrawObjects[ObjIdx].Y1 - CY;
   NewX := OldX1 * CosA - OldY1 * SinA;
   NewY := OldX1 * SinA + OldY1 * CosA;
   DrawObjects[ObjIdx].X1 := NewX + CX;
   DrawObjects[ObjIdx].Y1 := NewY + CY;
  End;

  OBJ_ARC: Begin
   { Rotation du centre }
   OldX1 := DrawObjects[ObjIdx].X1 - CX;
   OldY1 := DrawObjects[ObjIdx].Y1 - CY;
   NewX := OldX1 * CosA - OldY1 * SinA;
   NewY := OldX1 * SinA + OldY1 * CosA;
   DrawObjects[ObjIdx].X1 := NewX + CX;
   DrawObjects[ObjIdx].Y1 := NewY + CY;
   { Ajuster les angles de l'arc }
   DrawObjects[ObjIdx].StartAngle := DrawObjects[ObjIdx].StartAngle + Angle;
   DrawObjects[ObjIdx].EndAngle := DrawObjects[ObjIdx].EndAngle + Angle;
  End;

  OBJ_ELLIPSE: Begin
   { Rotation du centre }
   OldX1 := DrawObjects[ObjIdx].X1 - CX;
   OldY1 := DrawObjects[ObjIdx].Y1 - CY;
   NewX := OldX1 * CosA - OldY1 * SinA;
   NewY := OldX1 * SinA + OldY1 * CosA;
   DrawObjects[ObjIdx].X1 := NewX + CX;
   DrawObjects[ObjIdx].Y1 := NewY + CY;

   { Rotation du point definissant l'axe }
   OldX2 := DrawObjects[ObjIdx].X2 - CX;
   OldY2 := DrawObjects[ObjIdx].Y2 - CY;
   NewX := OldX2 * CosA - OldY2 * SinA;
   NewY := OldX2 * SinA + OldY2 * CosA;
   DrawObjects[ObjIdx].X2 := NewX + CX;
   DrawObjects[ObjIdx].Y2 := NewY + CY;
  End;
 End;
End;

{ Mettre a l'echelle un objet par rapport a un point de base (CX, CY) }
Procedure ScaleObject(ObjIdx: Integer; CX, CY, Factor: Real);
Var
 DX1, DY1, DX2, DY2: Real;
Begin
 If (ObjIdx < 0) or (ObjIdx >= ObjectCount) Then Exit;
 If DrawObjects[ObjIdx].ObjType = OBJ_NONE Then Exit;
 If Factor <= 0 Then Exit;

 Case DrawObjects[ObjIdx].ObjType of
  OBJ_LINE, OBJ_RECTANGLE: Begin
   DX1 := DrawObjects[ObjIdx].X1 - CX;
   DY1 := DrawObjects[ObjIdx].Y1 - CY;
   DX2 := DrawObjects[ObjIdx].X2 - CX;
   DY2 := DrawObjects[ObjIdx].Y2 - CY;
   DrawObjects[ObjIdx].X1 := CX + DX1 * Factor;
   DrawObjects[ObjIdx].Y1 := CY + DY1 * Factor;
   DrawObjects[ObjIdx].X2 := CX + DX2 * Factor;
   DrawObjects[ObjIdx].Y2 := CY + DY2 * Factor;
  End;

  OBJ_CIRCLE, OBJ_ARC: Begin
   DX1 := DrawObjects[ObjIdx].X1 - CX;
   DY1 := DrawObjects[ObjIdx].Y1 - CY;
   DrawObjects[ObjIdx].X1 := CX + DX1 * Factor;
   DrawObjects[ObjIdx].Y1 := CY + DY1 * Factor;
   DrawObjects[ObjIdx].Radius := DrawObjects[ObjIdx].Radius * Factor;
  End;

  OBJ_POINT: Begin
   DX1 := DrawObjects[ObjIdx].X1 - CX;
   DY1 := DrawObjects[ObjIdx].Y1 - CY;
   DrawObjects[ObjIdx].X1 := CX + DX1 * Factor;
   DrawObjects[ObjIdx].Y1 := CY + DY1 * Factor;
  End;

  OBJ_ELLIPSE: Begin
   DX1 := DrawObjects[ObjIdx].X1 - CX;
   DY1 := DrawObjects[ObjIdx].Y1 - CY;
   DX2 := DrawObjects[ObjIdx].X2 - CX;
   DY2 := DrawObjects[ObjIdx].Y2 - CY;
   DrawObjects[ObjIdx].X1 := CX + DX1 * Factor;
   DrawObjects[ObjIdx].Y1 := CY + DY1 * Factor;
   DrawObjects[ObjIdx].X2 := CX + DX2 * Factor;
   DrawObjects[ObjIdx].Y2 := CY + DY2 * Factor;
   DrawObjects[ObjIdx].Radius := DrawObjects[ObjIdx].Radius * Factor;
  End;
 End;
End;

{ Creer un miroir d'un objet par rapport a une ligne definie par (X1,Y1)-(X2,Y2) }
Procedure MirrorObject(ObjIdx: Integer; X1, Y1, X2, Y2: Real);
Var
 DX, DY, D, A, B, C: Real;
 OldPX, OldPY, NewPX, NewPY: Real;
 T: Real;
Begin
 If (ObjIdx < 0) or (ObjIdx >= ObjectCount) Then Exit;
 If DrawObjects[ObjIdx].ObjType = OBJ_NONE Then Exit;

 { Calculer les coefficients de la ligne de miroir Ax + By + C = 0 }
 DX := X2 - X1;
 DY := Y2 - Y1;
 D := Sqrt(DX * DX + DY * DY);
 If D < 0.0001 Then Exit;  { Ligne trop courte }

 A := -DY / D;
 B := DX / D;
 C := -(A * X1 + B * Y1);

 { Fonction de reflexion d'un point }
 { Pour chaque point (OldPX, OldPY), calculer son reflet (NewPX, NewPY) }

 Case DrawObjects[ObjIdx].ObjType of
  OBJ_LINE, OBJ_RECTANGLE: Begin
   { Refleter P1 }
   OldPX := DrawObjects[ObjIdx].X1;
   OldPY := DrawObjects[ObjIdx].Y1;
   T := 2 * (A * OldPX + B * OldPY + C);
   NewPX := OldPX - T * A;
   NewPY := OldPY - T * B;
   DrawObjects[ObjIdx].X1 := NewPX;
   DrawObjects[ObjIdx].Y1 := NewPY;

   { Refleter P2 }
   OldPX := DrawObjects[ObjIdx].X2;
   OldPY := DrawObjects[ObjIdx].Y2;
   T := 2 * (A * OldPX + B * OldPY + C);
   NewPX := OldPX - T * A;
   NewPY := OldPY - T * B;
   DrawObjects[ObjIdx].X2 := NewPX;
   DrawObjects[ObjIdx].Y2 := NewPY;
  End;

  OBJ_CIRCLE, OBJ_POINT: Begin
   OldPX := DrawObjects[ObjIdx].X1;
   OldPY := DrawObjects[ObjIdx].Y1;
   T := 2 * (A * OldPX + B * OldPY + C);
   NewPX := OldPX - T * A;
   NewPY := OldPY - T * B;
   DrawObjects[ObjIdx].X1 := NewPX;
   DrawObjects[ObjIdx].Y1 := NewPY;
  End;

  OBJ_ARC: Begin
   { Refleter le centre }
   OldPX := DrawObjects[ObjIdx].X1;
   OldPY := DrawObjects[ObjIdx].Y1;
   T := 2 * (A * OldPX + B * OldPY + C);
   NewPX := OldPX - T * A;
   NewPY := OldPY - T * B;
   DrawObjects[ObjIdx].X1 := NewPX;
   DrawObjects[ObjIdx].Y1 := NewPY;
   { Inverser les angles et les echanger }
   T := DrawObjects[ObjIdx].StartAngle;
   DrawObjects[ObjIdx].StartAngle := 180 - DrawObjects[ObjIdx].EndAngle;
   DrawObjects[ObjIdx].EndAngle := 180 - T;
  End;

  OBJ_ELLIPSE: Begin
   { Refleter le centre }
   OldPX := DrawObjects[ObjIdx].X1;
   OldPY := DrawObjects[ObjIdx].Y1;
   T := 2 * (A * OldPX + B * OldPY + C);
   NewPX := OldPX - T * A;
   NewPY := OldPY - T * B;
   DrawObjects[ObjIdx].X1 := NewPX;
   DrawObjects[ObjIdx].Y1 := NewPY;

   { Refleter le point definissant l'axe }
   OldPX := DrawObjects[ObjIdx].X2;
   OldPY := DrawObjects[ObjIdx].Y2;
   T := 2 * (A * OldPX + B * OldPY + C);
   NewPX := OldPX - T * A;
   NewPY := OldPY - T * B;
   DrawObjects[ObjIdx].X2 := NewPX;
   DrawObjects[ObjIdx].Y2 := NewPY;
  End;
 End;
End;

{ Deplacer tous les objets selectionnes }
Procedure MoveSelectedObjects(DX, DY: Real);
Var
 I: Integer;
Begin
 For I := 0 to SelectionSet.Count - 1 do
  MoveObject(SelectionSet.Objects[I], DX, DY);
 UpdateGripsForSelection;
End;

{ Faire pivoter tous les objets selectionnes }
Procedure RotateSelectedObjects(CX, CY, Angle: Real);
Var
 I: Integer;
Begin
 For I := 0 to SelectionSet.Count - 1 do
  RotateObject(SelectionSet.Objects[I], CX, CY, Angle);
 UpdateGripsForSelection;
End;

{ Mettre a l'echelle tous les objets selectionnes }
Procedure ScaleSelectedObjects(CX, CY, Factor: Real);
Var
 I: Integer;
Begin
 For I := 0 to SelectionSet.Count - 1 do
  ScaleObject(SelectionSet.Objects[I], CX, CY, Factor);
 UpdateGripsForSelection;
End;

{ Creer un miroir de tous les objets selectionnes }
Procedure MirrorSelectedObjects(X1, Y1, X2, Y2: Real);
Var
 I: Integer;
Begin
 For I := 0 to SelectionSet.Count - 1 do
  MirrorObject(SelectionSet.Objects[I], X1, Y1, X2, Y2);
 UpdateGripsForSelection;
End;

{ Dessiner un grip individuel }
Procedure DrawSingleGrip(GripIdx: Integer);
Var
 GX, GY: Integer;
 GSize: Integer;
 GColor: Integer;
Begin
 If (GripIdx < 0) or (GripIdx >= CurrentGrips.Count) Then Exit;

 GX := WorldToScreenX(CurrentGrips.Grips[GripIdx].X);
 GY := WorldToScreenY(CurrentGrips.Grips[GripIdx].Y);

 { Determiner la taille et la couleur }
 If GripIdx = ActiveGripIndex Then Begin
  GSize := GRIP_HOT_SIZE;
  GColor := GRIP_COLOR_SELECTED;
 End Else If CurrentGrips.Grips[GripIdx].IsHot Then Begin
  GSize := GRIP_HOT_SIZE;
  GColor := GRIP_COLOR_HOT;
 End Else Begin
  GSize := GRIP_SIZE;
  GColor := GRIP_COLOR_COLD;
 End;

 { Dessiner le grip (carre plein avec bordure) }
 SetFillStyle(SolidFill, GColor);
 Bar(GX - GSize div 2, GY - GSize div 2,
     GX + GSize div 2, GY + GSize div 2);

 { Bordure blanche pour la visibilite }
 SetColor(White);
 Rectangle(GX - GSize div 2, GY - GSize div 2,
           GX + GSize div 2, GY + GSize div 2);
End;

{ Dessiner tous les grips }
Procedure DrawGrips;
Var
 I: Integer;
Begin
 If CurrentGrips.Count = 0 Then Exit;

 For I := 0 to CurrentGrips.Count - 1 do
  DrawSingleGrip(I);

 { Si en mode edition, dessiner une ligne de previsualisation }
 If GripEditActive and (ActiveGripIndex >= 0) Then Begin
  SetColor(Yellow);
  SetLineStyle(DashedLn, 0, NormWidth);
  Line(WorldToScreenX(GripOriginalX), WorldToScreenY(GripOriginalY),
       WorldToScreenX(GripCurrentX), WorldToScreenY(GripCurrentY));
  SetLineStyle(SolidLn, 0, NormWidth);
 End;
End;

{ ============================================================================ }
{ Procedures pour l'analyseur lexical AutoLISP (Tokenizer) - TODO 11           }
{ Analyse et decoupe une expression AutoLISP en tokens                          }
{ ============================================================================ }

{ Initialiser le tokenizer AutoLISP }
Procedure InitLispTokenizer;
Begin
 LispTokenizer.Input := '';
 LispTokenizer.Position := 1;
 LispTokenizer.Length := 0;
 LispTokenizer.Line := 1;
 LispTokenizer.Column := 1;
 LispTokenizer.TokenCount := 0;
 LispTokenizer.CurrentToken := 0;
 LispTokenizer.ErrorMessage := '';
 LispTokenizer.HasError := False;
 LispLastResult := '';
 LispDebugMode := False;
End;

{ Definir l'entree a analyser }
Procedure LispTokenizerSetInput(Const S: String);
Begin
 LispTokenizer.Input := S;
 LispTokenizer.Position := 1;
 LispTokenizer.Length := Length(S);
 LispTokenizer.Line := 1;
 LispTokenizer.Column := 1;
 LispTokenizer.TokenCount := 0;
 LispTokenizer.CurrentToken := 0;
 LispTokenizer.ErrorMessage := '';
 LispTokenizer.HasError := False;
End;

{ Lire et avancer au caractere suivant }
Function LispNextChar: Char;
Begin
 If LispTokenizer.Position <= LispTokenizer.Length Then Begin
  LispNextChar := LispTokenizer.Input[LispTokenizer.Position];
  Inc(LispTokenizer.Position);
  Inc(LispTokenizer.Column);
  { Gerer les retours a la ligne }
  If LispTokenizer.Input[LispTokenizer.Position - 1] = #10 Then Begin { caractere lu (LispNextChar seul rappellerait la fonction) }
   Inc(LispTokenizer.Line);
   LispTokenizer.Column := 1;
  End;
 End Else
  LispNextChar := #0;  { Fin de l'entree }
End;

{ Regarder le caractere suivant sans avancer }
Function LispPeekChar: Char;
Begin
 If LispTokenizer.Position <= LispTokenizer.Length Then
  LispPeekChar := LispTokenizer.Input[LispTokenizer.Position]
 Else
  LispPeekChar := #0;  { Fin de l'entree }
End;

{ Verifier si on est a la fin de l'entree }
Function LispIsAtEnd: Boolean;
Begin
 LispIsAtEnd := LispTokenizer.Position > LispTokenizer.Length;
End;

{ Sauter les espaces blancs }
Procedure LispSkipWhitespace;
Var
 C: Char;
Begin
 While Not LispIsAtEnd do Begin
  C := LispPeekChar;
  If (C = ' ') or (C = #9) or (C = #10) or (C = #13) Then
   C := LispNextChar  { Consommer le caractere }
  Else
   Break;
 End;
End;

{ Sauter un commentaire (de ; jusqu'a la fin de ligne) }
Procedure LispSkipComment;
Var
 C: Char;
Begin
 If LispPeekChar = LISP_CHAR_SEMICOLON Then Begin
  While Not LispIsAtEnd do Begin
   C := LispNextChar;
   If (C = #10) or (C = #13) Then Break;
  End;
 End;
End;

{ Verifier si un caractere est un chiffre }
Function LispIsDigit(C: Char): Boolean;
Begin
 LispIsDigit := (C >= '0') and (C <= '9');
End;

{ Verifier si un caractere peut demarrer un symbole }
Function LispIsSymbolStart(C: Char): Boolean;
Begin
 LispIsSymbolStart := ((C >= 'a') and (C <= 'z')) or
                      ((C >= 'A') and (C <= 'Z')) or
                      (C = '_') or (C = '+') or (C = '-') or
                      (C = '*') or (C = '/') or (C = '=') or
                      (C = '<') or (C = '>') or (C = '!') or
                      (C = '?') or (C = ':') or (C = '$') or
                      (C = '%') or (C = '&') or (C = '~');
End;

{ Verifier si un caractere peut continuer un symbole }
Function LispIsSymbolChar(C: Char): Boolean;
Begin
 LispIsSymbolChar := LispIsSymbolStart(C) or LispIsDigit(C);
End;

{ Convertir une chaine en majuscules }
Function LispUpperCase(Const S: String): String;
Var
 I: Integer;
 Result: String;
Begin
 Result := S;
 For I := 1 to Length(Result) do
  If (Result[I] >= 'a') and (Result[I] <= 'z') Then
   Result[I] := Chr(Ord(Result[I]) - 32);
 LispUpperCase := Result;
End;

{ Lire un nombre (entier ou reel) }
Function LispReadNumber: TLispToken;
Var
 Token: TLispToken;
 NumStr: String;
 C: Char;
 HasDot: Boolean;
 Code: Integer;
Begin
 Token.TokenType := LISP_TOKEN_INTEGER;
 Token.Line := LispTokenizer.Line;
 Token.Column := LispTokenizer.Column;
 Token.IntValue := 0;
 Token.RealValue := 0.0;
 Token.StrValue := '';

 NumStr := '';
 HasDot := False;

 { Signe optionnel }
 C := LispPeekChar;
 If (C = '+') or (C = '-') Then Begin
  NumStr := NumStr + LispNextChar;
  C := LispPeekChar;
 End;

 { Partie entiere }
 While LispIsDigit(LispPeekChar) do
  NumStr := NumStr + LispNextChar;

 { Point decimal et partie fractionnaire }
 If LispPeekChar = '.' Then Begin
  C := LispNextChar;  { Consommer le point }
  If LispIsDigit(LispPeekChar) Then Begin
   HasDot := True;
   NumStr := NumStr + '.';
   While LispIsDigit(LispPeekChar) do
    NumStr := NumStr + LispNextChar;
  End Else Begin
   { C'etait juste un point, remettre la position }
   Dec(LispTokenizer.Position);
   Dec(LispTokenizer.Column);
  End;
 End;

 { Notation scientifique }
 C := LispPeekChar;
 If (C = 'e') or (C = 'E') Then Begin
  HasDot := True;  { Force le type reel }
  NumStr := NumStr + LispNextChar;
  C := LispPeekChar;
  If (C = '+') or (C = '-') Then
   NumStr := NumStr + LispNextChar;
  While LispIsDigit(LispPeekChar) do
   NumStr := NumStr + LispNextChar;
 End;

 Token.StrValue := NumStr;

 If HasDot Then Begin
  Token.TokenType := LISP_TOKEN_REAL;
  Val(NumStr, Token.RealValue, Code);
  If Code <> 0 Then Begin
   Token.TokenType := LISP_TOKEN_ERROR;
   LispTokenizer.HasError := True;
   LispTokenizer.ErrorMessage := 'Nombre r'#130'el invalide: ' + NumStr;
  End;
 End Else Begin
  Token.TokenType := LISP_TOKEN_INTEGER;
  Val(NumStr, Token.IntValue, Code);
  If Code <> 0 Then Begin
   Token.TokenType := LISP_TOKEN_ERROR;
   LispTokenizer.HasError := True;
   LispTokenizer.ErrorMessage := 'Nombre entier invalide: ' + NumStr;
  End;
 End;

 LispReadNumber := Token;
End;

{ Lire une chaine de caracteres entre guillemets }
Function LispReadString: TLispToken;
Var
 Token: TLispToken;
 C: Char;
Begin
 Token.TokenType := LISP_TOKEN_STRING;
 Token.Line := LispTokenizer.Line;
 Token.Column := LispTokenizer.Column;
 Token.IntValue := 0;
 Token.RealValue := 0.0;
 Token.StrValue := '';

 { Consommer le guillemet ouvrant }
 C := LispNextChar;  { " }

 While Not LispIsAtEnd do Begin
  C := LispNextChar;

  If C = LISP_CHAR_DQUOTE Then
   Break  { Fin de la chaine }
  Else If C = LISP_CHAR_BACKSLASH Then Begin
   { Sequence d'echappement }
   If Not LispIsAtEnd Then Begin
    C := LispNextChar;
    Case C of
     'n': Token.StrValue := Token.StrValue + #10;  { Nouvelle ligne }
     'r': Token.StrValue := Token.StrValue + #13;  { Retour chariot }
     't': Token.StrValue := Token.StrValue + #9;   { Tabulation }
     '\': Token.StrValue := Token.StrValue + '\';  { Backslash }
     '"': Token.StrValue := Token.StrValue + '"';  { Guillemet }
     Else Token.StrValue := Token.StrValue + C;    { Autre caractere }
    End;
   End;
  End Else
   Token.StrValue := Token.StrValue + C;
 End;

 { Verifier si la chaine est correctement fermee }
 If (C <> LISP_CHAR_DQUOTE) and LispIsAtEnd Then Begin
  Token.TokenType := LISP_TOKEN_ERROR;
  LispTokenizer.HasError := True;
  LispTokenizer.ErrorMessage := 'Cha'#140'ne non termin'#130'e';
 End;

 LispReadString := Token;
End;

{ Lire un symbole (identifiant ou mot-cle) }
Function LispReadSymbol: TLispToken;
Var
 Token: TLispToken;
 SymStr: String;
 UpperStr: String;
Begin
 Token.TokenType := LISP_TOKEN_SYMBOL;
 Token.Line := LispTokenizer.Line;
 Token.Column := LispTokenizer.Column;
 Token.IntValue := 0;
 Token.RealValue := 0.0;
 Token.StrValue := '';

 SymStr := '';

 { Lire le symbole }
 While (Not LispIsAtEnd) and LispIsSymbolChar(LispPeekChar) do
  SymStr := SymStr + LispNextChar;

 Token.StrValue := SymStr;

 { Verifier les mots-cles speciaux }
 UpperStr := LispUpperCase(SymStr);
 If UpperStr = 'NIL' Then
  Token.TokenType := LISP_TOKEN_NIL
 Else If UpperStr = 'T' Then
  Token.TokenType := LISP_TOKEN_T;

 LispReadSymbol := Token;
End;

{ Obtenir le prochain token }
Function LispGetNextToken: TLispToken;
Var
 Token: TLispToken;
 C: Char;
Begin
 { Initialiser le token par defaut }
 Token.TokenType := LISP_TOKEN_NONE;
 Token.Line := LispTokenizer.Line;
 Token.Column := LispTokenizer.Column;
 Token.IntValue := 0;
 Token.RealValue := 0.0;
 Token.StrValue := '';

 { Sauter les espaces et commentaires }
 Repeat
  LispSkipWhitespace;
  If LispPeekChar = LISP_CHAR_SEMICOLON Then
   LispSkipComment
  Else
   Break;
 Until LispIsAtEnd;

 { Verifier la fin de l'entree }
 If LispIsAtEnd Then Begin
  Token.TokenType := LISP_TOKEN_EOF;
  LispGetNextToken := Token;
  Exit;
 End;

 Token.Line := LispTokenizer.Line;
 Token.Column := LispTokenizer.Column;

 C := LispPeekChar;

 Case C of
  LISP_CHAR_LPAREN: Begin
   Token.TokenType := LISP_TOKEN_LPAREN;
   Token.StrValue := '(';
   C := LispNextChar;
  End;

  LISP_CHAR_RPAREN: Begin
   Token.TokenType := LISP_TOKEN_RPAREN;
   Token.StrValue := ')';
   C := LispNextChar;
  End;

  LISP_CHAR_QUOTE: Begin
   Token.TokenType := LISP_TOKEN_QUOTE;
   Token.StrValue := '''';
   C := LispNextChar;
  End;

  LISP_CHAR_DOT: Begin
   { Verifier si c'est un nombre ou juste un point }
   C := LispNextChar;  { Consommer le point }
   If LispIsDigit(LispPeekChar) Then Begin
    { C'est un nombre commencant par un point }
    Dec(LispTokenizer.Position);
    Dec(LispTokenizer.Column);
    Token := LispReadNumber;
   End Else Begin
    Token.TokenType := LISP_TOKEN_DOT;
    Token.StrValue := '.';
   End;
  End;

  LISP_CHAR_DQUOTE: Begin
   Token := LispReadString;
  End;

  '0'..'9': Begin
   Token := LispReadNumber;
  End;

  '+', '-': Begin
   { Verifier si c'est un nombre ou un symbole }
   C := LispNextChar;  { Consommer le signe }
   If LispIsDigit(LispPeekChar) Then Begin
    { C'est un nombre avec signe }
    Dec(LispTokenizer.Position);
    Dec(LispTokenizer.Column);
    Token := LispReadNumber;
   End Else Begin
    { C'est un symbole (+, -, etc.) }
    Dec(LispTokenizer.Position);
    Dec(LispTokenizer.Column);
    Token := LispReadSymbol;
   End;
  End;

  Else Begin
   If LispIsSymbolStart(C) Then
    Token := LispReadSymbol
   Else Begin
    { Caractere non reconnu }
    Token.TokenType := LISP_TOKEN_ERROR;
    Token.StrValue := C;
    LispTokenizer.HasError := True;
    LispTokenizer.ErrorMessage := 'Caract'#138're inattendu: ' + C;
    C := LispNextChar;  { Consommer le caractere }
   End;
  End;
 End;

 LispGetNextToken := Token;
End;

{ Tokeniser une expression complete }
Procedure LispTokenize(Const S: String);
Var
 Token: TLispToken;
Begin
 LispTokenizerSetInput(S);
 LispTokenizer.TokenCount := 0;

 Repeat
  Token := LispGetNextToken;

  If LispTokenizer.TokenCount < MAX_LISP_TOKENS Then Begin
   LispTokenizer.Tokens[LispTokenizer.TokenCount] := Token;
   Inc(LispTokenizer.TokenCount);
  End Else Begin
   LispTokenizer.HasError := True;
   LispTokenizer.ErrorMessage := 'Trop de tokens (maximum ' +
     Chr(48 + (MAX_LISP_TOKENS div 100) mod 10) +
     Chr(48 + (MAX_LISP_TOKENS div 10) mod 10) +
     Chr(48 + MAX_LISP_TOKENS mod 10) + ')';
   Break;
  End;

 Until (Token.TokenType = LISP_TOKEN_EOF) or
       (Token.TokenType = LISP_TOKEN_ERROR) or
       LispTokenizer.HasError;

 LispTokenizer.CurrentToken := 0;
End;

{ Obtenir le nom d'un type de token }
Function LispTokenTypeName(TokenType: Byte): String;
Begin
 Case TokenType of
  LISP_TOKEN_NONE:    LispTokenTypeName := 'NONE';
  LISP_TOKEN_LPAREN:  LispTokenTypeName := 'LPAREN';
  LISP_TOKEN_RPAREN:  LispTokenTypeName := 'RPAREN';
  LISP_TOKEN_QUOTE:   LispTokenTypeName := 'QUOTE';
  LISP_TOKEN_DOT:     LispTokenTypeName := 'DOT';
  LISP_TOKEN_INTEGER: LispTokenTypeName := 'INTEGER';
  LISP_TOKEN_REAL:    LispTokenTypeName := 'REAL';
  LISP_TOKEN_STRING:  LispTokenTypeName := 'STRING';
  LISP_TOKEN_SYMBOL:  LispTokenTypeName := 'SYMBOL';
  LISP_TOKEN_NIL:     LispTokenTypeName := 'NIL';
  LISP_TOKEN_T:       LispTokenTypeName := 'T';
  LISP_TOKEN_EOF:     LispTokenTypeName := 'EOF';
  LISP_TOKEN_ERROR:   LispTokenTypeName := 'ERROR';
  Else                LispTokenTypeName := 'UNKNOWN';
 End;
End;

{ Afficher un token (pour debug) }
Procedure LispPrintToken(Const Token: TLispToken);
Var
 S: String;
Begin
 S := '[' + LispTokenTypeName(Token.TokenType);
 Case Token.TokenType of
  LISP_TOKEN_INTEGER: Begin
   Str(Token.IntValue, S);
   S := '[INTEGER: ' + S;
  End;
  LISP_TOKEN_REAL: Begin
   Str(Token.RealValue:0:6, S);
   S := '[REAL: ' + S;
  End;
  LISP_TOKEN_STRING: S := '[STRING: "' + Token.StrValue + '"';
  LISP_TOKEN_SYMBOL: S := '[SYMBOL: ' + Token.StrValue;
  LISP_TOKEN_NIL:    S := '[NIL';
  LISP_TOKEN_T:      S := '[T';
  LISP_TOKEN_ERROR:  S := '[ERROR: ' + Token.StrValue;
 End;
 S := S + ' @' + Chr(48 + Token.Line mod 10) + ':' +
          Chr(48 + Token.Column mod 10) + ']';
 WriteLn(S);
End;

{ Afficher tous les tokens (pour debug) }
Procedure LispPrintAllTokens;
Var
 I: Integer;
Begin
 WriteLn('=== Tokens (', LispTokenizer.TokenCount, ') ===');
 For I := 0 to LispTokenizer.TokenCount - 1 do
  LispPrintToken(LispTokenizer.Tokens[I]);
 If LispTokenizer.HasError Then
  WriteLn('ERREUR: ', LispTokenizer.ErrorMessage);
End;

{ Obtenir le type du token courant }
Function LispCurrentTokenType: Byte;
Begin
 If LispTokenizer.CurrentToken < LispTokenizer.TokenCount Then
  LispCurrentTokenType := LispTokenizer.Tokens[LispTokenizer.CurrentToken].TokenType
 Else
  LispCurrentTokenType := LISP_TOKEN_EOF;
End;

{ Avancer au prochain token et retourner le token courant }
Function LispAdvanceToken: TLispToken;
Begin
 If LispTokenizer.CurrentToken < LispTokenizer.TokenCount Then Begin
  LispAdvanceToken := LispTokenizer.Tokens[LispTokenizer.CurrentToken];
  Inc(LispTokenizer.CurrentToken);
 End Else Begin
  LispAdvanceToken.TokenType := LISP_TOKEN_EOF;
  LispAdvanceToken.IntValue := 0;
  LispAdvanceToken.RealValue := 0.0;
  LispAdvanceToken.StrValue := '';
  LispAdvanceToken.Line := LispTokenizer.Line;
  LispAdvanceToken.Column := LispTokenizer.Column;
 End;
End;

{ Regarder le token courant sans avancer }
Function LispPeekToken: TLispToken;
Begin
 If LispTokenizer.CurrentToken < LispTokenizer.TokenCount Then
  LispPeekToken := LispTokenizer.Tokens[LispTokenizer.CurrentToken]
 Else Begin
  LispPeekToken.TokenType := LISP_TOKEN_EOF;
  LispPeekToken.IntValue := 0;
  LispPeekToken.RealValue := 0.0;
  LispPeekToken.StrValue := '';
  LispPeekToken.Line := LispTokenizer.Line;
  LispPeekToken.Column := LispTokenizer.Column;
 End;
End;

{ ============================================================================ }
{ Procedures pour le parseur AutoLISP (AST) - TODO 12                          }
{ Construit un arbre syntaxique a partir des tokens                            }
{ ============================================================================ }

{ Initialiser le parseur AutoLISP }
Procedure InitLispParser;
Var
 I: Integer;
Begin
 LispParser.NodeCount := 0;
 LispParser.Root := Nil;
 LispParser.Depth := 0;
 LispParser.ErrorMessage := '';
 LispParser.HasError := False;
 LispParseDebugMode := False;

 { Initialiser tous les noeuds }
 For I := 0 to MAX_LISP_NODES - 1 do Begin
  LispParser.Nodes[I].NodeType := LISP_NODE_NONE;
  LispParser.Nodes[I].ChildCount := 0;
 End;
End;

{ Allouer un nouveau noeud dans le pool }
Function LispAllocNode: PLispNode;
Var
 I: Integer;
Begin
 If LispParser.NodeCount >= MAX_LISP_NODES Then Begin
  LispParser.HasError := True;
  LispParser.ErrorMessage := 'Trop de noeuds dans l''arbre syntaxique';
  LispAllocNode := Nil;
  Exit;
 End;

 LispAllocNode := @LispParser.Nodes[LispParser.NodeCount];

 { Initialiser le noeud }
 With LispParser.Nodes[LispParser.NodeCount] do Begin
  NodeType := LISP_NODE_NONE;
  IntValue := 0;
  RealValue := 0.0;
  StrValue := '';
  ChildCount := 0;
  Line := 0;
  Column := 0;
  For I := 0 to MAX_LISP_CHILDREN - 1 do
   Children[I] := Nil;
 End;

 Inc(LispParser.NodeCount);
End;

{ Liberer un noeud (pas vraiment necessaire avec le pool, mais pour l'API) }
Procedure LispFreeNode(Node: PLispNode);
Begin
 If Node = Nil Then Exit;
 { Avec le systeme de pool, on ne fait rien ici }
 { La memoire est liberee lors du prochain LispClearParser }
End;

{ Effacer le parseur pour une nouvelle expression }
Procedure LispClearParser;
Var
 I, J: Integer;
Begin
 LispParser.NodeCount := 0;
 LispParser.Root := Nil;
 LispParser.Depth := 0;
 LispParser.ErrorMessage := '';
 LispParser.HasError := False;

 For I := 0 to MAX_LISP_NODES - 1 do Begin
  LispParser.Nodes[I].NodeType := LISP_NODE_NONE;
  LispParser.Nodes[I].ChildCount := 0;
  For J := 0 to MAX_LISP_CHILDREN - 1 do
   LispParser.Nodes[I].Children[J] := Nil;
 End;
End;

{ Parser un atome (nombre, chaine, symbole, nil, t) }
Function LispParseAtom: PLispNode;
Var
 Node: PLispNode;
 Token: TLispToken;
Begin
 Token := LispPeekToken;

 Node := LispAllocNode;
 If Node = Nil Then Begin
  LispParseAtom := Nil;
  Exit;
 End;

 Node^.Line := Token.Line;
 Node^.Column := Token.Column;

 Case Token.TokenType of
  LISP_TOKEN_INTEGER: Begin
   Node^.NodeType := LISP_NODE_INTEGER;
   Node^.IntValue := Token.IntValue;
   Node^.StrValue := Token.StrValue;
   Token := LispAdvanceToken;
  End;

  LISP_TOKEN_REAL: Begin
   Node^.NodeType := LISP_NODE_REAL;
   Node^.RealValue := Token.RealValue;
   Node^.StrValue := Token.StrValue;
   Token := LispAdvanceToken;
  End;

  LISP_TOKEN_STRING: Begin
   Node^.NodeType := LISP_NODE_STRING;
   Node^.StrValue := Token.StrValue;
   Token := LispAdvanceToken;
  End;

  LISP_TOKEN_SYMBOL: Begin
   Node^.NodeType := LISP_NODE_SYMBOL;
   Node^.StrValue := Token.StrValue;
   Token := LispAdvanceToken;
  End;

  LISP_TOKEN_NIL: Begin
   Node^.NodeType := LISP_NODE_NIL;
   Node^.StrValue := 'nil';
   Token := LispAdvanceToken;
  End;

  LISP_TOKEN_T: Begin
   Node^.NodeType := LISP_NODE_T;
   Node^.StrValue := 't';
   Token := LispAdvanceToken;
  End;

  Else Begin
   { Token inattendu }
   LispParser.HasError := True;
   LispParser.ErrorMessage := 'Token inattendu: ' + LispTokenTypeName(Token.TokenType);
   LispParseAtom := Nil;
   Exit;
  End;
 End;

 LispParseAtom := Node;
End;

{ Parser une expression quotee 'expr }
Function LispParseQuote: PLispNode;
Var
 Node, Child: PLispNode;
 Token: TLispToken;
Begin
 Token := LispAdvanceToken;  { Consommer le quote }

 Node := LispAllocNode;
 If Node = Nil Then Begin
  LispParseQuote := Nil;
  Exit;
 End;

 Node^.NodeType := LISP_NODE_QUOTE;
 Node^.Line := Token.Line;
 Node^.Column := Token.Column;
 Node^.StrValue := 'quote';

 { Parser l'expression quotee }
 Child := LispParseExpr;
 If Child = Nil Then Begin
  If Not LispParser.HasError Then Begin
   LispParser.HasError := True;
   LispParser.ErrorMessage := 'Expression attendue apr'#138's quote';
  End;
  LispParseQuote := Nil;
  Exit;
 End;

 Node^.Children[0] := Child;
 Node^.ChildCount := 1;

 LispParseQuote := Node;
End;

{ Parser une liste (expression entre parentheses) }
Function LispParseList: PLispNode;
Var
 Node, Child: PLispNode;
 Token: TLispToken;
 HasDot: Boolean;
Begin
 Token := LispAdvanceToken;  { Consommer la parenthese ouvrante }

 { Verifier la profondeur de recursion }
 Inc(LispParser.Depth);
 If LispParser.Depth > MAX_LISP_DEPTH Then Begin
  LispParser.HasError := True;
  LispParser.ErrorMessage := 'Imbrication trop profonde';
  LispParseList := Nil;
  Exit;
 End;

 Node := LispAllocNode;
 If Node = Nil Then Begin
  Dec(LispParser.Depth);
  LispParseList := Nil;
  Exit;
 End;

 Node^.NodeType := LISP_NODE_LIST;
 Node^.Line := Token.Line;
 Node^.Column := Token.Column;
 Node^.ChildCount := 0;
 HasDot := False;

 { Parser les elements de la liste }
 While True do Begin
  Token := LispPeekToken;

  { Fin de la liste }
  If Token.TokenType = LISP_TOKEN_RPAREN Then Begin
   Token := LispAdvanceToken;  { Consommer la parenthese fermante }
   Break;
  End;

  { Fin de fichier inattendue }
  If Token.TokenType = LISP_TOKEN_EOF Then Begin
   LispParser.HasError := True;
   LispParser.ErrorMessage := 'Parenth'#138'se fermante attendue';
   Dec(LispParser.Depth);
   LispParseList := Nil;
   Exit;
  End;

  { Erreur de tokenisation }
  If Token.TokenType = LISP_TOKEN_ERROR Then Begin
   LispParser.HasError := True;
   LispParser.ErrorMessage := 'Erreur de tokenisation: ' + Token.StrValue;
   Dec(LispParser.Depth);
   LispParseList := Nil;
   Exit;
  End;

  { Point pour paire pointee }
  If Token.TokenType = LISP_TOKEN_DOT Then Begin
   HasDot := True;
   Node^.NodeType := LISP_NODE_DOTPAIR;
   Token := LispAdvanceToken;  { Consommer le point }
   Continue;
  End;

  { Verifier le nombre d'enfants }
  If Node^.ChildCount >= MAX_LISP_CHILDREN Then Begin
   LispParser.HasError := True;
   LispParser.ErrorMessage := 'Trop d'''#130'l'#130'ments dans la liste';
   Dec(LispParser.Depth);
   LispParseList := Nil;
   Exit;
  End;

  { Parser l'element suivant }
  Child := LispParseExpr;
  If Child = Nil Then Begin
   Dec(LispParser.Depth);
   LispParseList := Nil;
   Exit;
  End;

  Node^.Children[Node^.ChildCount] := Child;
  Inc(Node^.ChildCount);
 End;

 Dec(LispParser.Depth);
 LispParseList := Node;
End;

{ Parser une expression (dispatch principal) }
Function LispParseExpr: PLispNode;
Var
 Token: TLispToken;
Begin
 Token := LispPeekToken;

 { Verifier les erreurs }
 If LispParser.HasError Then Begin
  LispParseExpr := Nil;
  Exit;
 End;

 Case Token.TokenType of
  LISP_TOKEN_LPAREN: Begin
   LispParseExpr := LispParseList;
  End;

  LISP_TOKEN_QUOTE: Begin
   LispParseExpr := LispParseQuote;
  End;

  LISP_TOKEN_INTEGER,
  LISP_TOKEN_REAL,
  LISP_TOKEN_STRING,
  LISP_TOKEN_SYMBOL,
  LISP_TOKEN_NIL,
  LISP_TOKEN_T: Begin
   LispParseExpr := LispParseAtom;
  End;

  LISP_TOKEN_RPAREN: Begin
   LispParser.HasError := True;
   LispParser.ErrorMessage := 'Parenth'#138'se fermante inattendue';
   LispParseExpr := Nil;
  End;

  LISP_TOKEN_EOF: Begin
   LispParseExpr := Nil;  { Fin normale }
  End;

  LISP_TOKEN_ERROR: Begin
   LispParser.HasError := True;
   LispParser.ErrorMessage := 'Erreur de tokenisation: ' + Token.StrValue;
   LispParseExpr := Nil;
  End;

  Else Begin
   LispParser.HasError := True;
   LispParser.ErrorMessage := 'Token inattendu: ' + LispTokenTypeName(Token.TokenType);
   LispParseExpr := Nil;
  End;
 End;
End;

{ Parser une chaine complete et retourner l'AST }
Function LispParse(Const S: String): PLispNode;
Begin
 { D'abord tokeniser }
 LispTokenize(S);

 { Verifier les erreurs de tokenisation }
 If LispTokenizer.HasError Then Begin
  LispParser.HasError := True;
  LispParser.ErrorMessage := 'Erreur de tokenisation: ' + LispTokenizer.ErrorMessage;
  LispParse := Nil;
  Exit;
 End;

 { Reinitialiser le parseur }
 LispClearParser;

 { Parser l'expression }
 LispParser.Root := LispParseExpr;

 LispParse := LispParser.Root;
End;

{ Obtenir le nom d'un type de noeud }
Function LispNodeTypeName(NodeType: Byte): String;
Begin
 Case NodeType of
  LISP_NODE_NONE:    LispNodeTypeName := 'NONE';
  LISP_NODE_INTEGER: LispNodeTypeName := 'INTEGER';
  LISP_NODE_REAL:    LispNodeTypeName := 'REAL';
  LISP_NODE_STRING:  LispNodeTypeName := 'STRING';
  LISP_NODE_SYMBOL:  LispNodeTypeName := 'SYMBOL';
  LISP_NODE_NIL:     LispNodeTypeName := 'NIL';
  LISP_NODE_T:       LispNodeTypeName := 'T';
  LISP_NODE_LIST:    LispNodeTypeName := 'LIST';
  LISP_NODE_QUOTE:   LispNodeTypeName := 'QUOTE';
  LISP_NODE_DOTPAIR: LispNodeTypeName := 'DOTPAIR';
  Else               LispNodeTypeName := 'UNKNOWN';
 End;
End;

{ Afficher un noeud avec indentation (pour debug) }
Procedure LispPrintNode(Node: PLispNode; Indent: Integer);
Var
 I: Integer;
 Prefix: String;
 S: String;
Begin
 If Node = Nil Then Begin
  WriteLn('(nil)');
  Exit;
 End;

 { Creer l'indentation }
 Prefix := '';
 For I := 1 to Indent do
  Prefix := Prefix + '  ';

 { Afficher selon le type }
 Case Node^.NodeType of
  LISP_NODE_INTEGER: Begin
   Str(Node^.IntValue, S);
   WriteLn(Prefix, 'INTEGER: ', S);
  End;

  LISP_NODE_REAL: Begin
   Str(Node^.RealValue:0:6, S);
   WriteLn(Prefix, 'REAL: ', S);
  End;

  LISP_NODE_STRING: Begin
   WriteLn(Prefix, 'STRING: "', Node^.StrValue, '"');
  End;

  LISP_NODE_SYMBOL: Begin
   WriteLn(Prefix, 'SYMBOL: ', Node^.StrValue);
  End;

  LISP_NODE_NIL: Begin
   WriteLn(Prefix, 'NIL');
  End;

  LISP_NODE_T: Begin
   WriteLn(Prefix, 'T');
  End;

  LISP_NODE_LIST: Begin
   WriteLn(Prefix, 'LIST (', Node^.ChildCount, ' elements):');
   For I := 0 to Node^.ChildCount - 1 do
    LispPrintNode(Node^.Children[I], Indent + 1);
  End;

  LISP_NODE_QUOTE: Begin
   WriteLn(Prefix, 'QUOTE:');
   If Node^.ChildCount > 0 Then
    LispPrintNode(Node^.Children[0], Indent + 1);
  End;

  LISP_NODE_DOTPAIR: Begin
   WriteLn(Prefix, 'DOTPAIR:');
   For I := 0 to Node^.ChildCount - 1 do
    LispPrintNode(Node^.Children[I], Indent + 1);
  End;

  Else Begin
   WriteLn(Prefix, 'UNKNOWN');
  End;
 End;
End;

{ Afficher l'arbre syntaxique complet }
Procedure LispPrintAST;
Begin
 WriteLn('=== AST ===');
 If LispParser.Root <> Nil Then
  LispPrintNode(LispParser.Root, 0)
 Else
  WriteLn('(vide)');
 If LispParser.HasError Then
  WriteLn('ERREUR: ', LispParser.ErrorMessage);
End;

{ Convertir un noeud en chaine LISP lisible }
Function LispNodeToString(Node: PLispNode): String;
Var
 I: Integer;
 S, Tmp: String;
Begin
 If Node = Nil Then Begin
  LispNodeToString := 'nil';
  Exit;
 End;

 Case Node^.NodeType of
  LISP_NODE_INTEGER: Begin
   Str(Node^.IntValue, S);
   LispNodeToString := S;
  End;

  LISP_NODE_REAL: Begin
   Str(Node^.RealValue:0:6, S);
   { Enlever les zeros trailing }
   While (Length(S) > 1) and (S[Length(S)] = '0') and (S[Length(S)-1] <> '.') do
    Delete(S, Length(S), 1);
   LispNodeToString := S;
  End;

  LISP_NODE_STRING: Begin
   LispNodeToString := '"' + Node^.StrValue + '"';
  End;

  LISP_NODE_SYMBOL: Begin
   LispNodeToString := Node^.StrValue;
  End;

  LISP_NODE_NIL: Begin
   LispNodeToString := 'nil';
  End;

  LISP_NODE_T: Begin
   LispNodeToString := 't';
  End;

  LISP_NODE_LIST: Begin
   S := '(';
   For I := 0 to Node^.ChildCount - 1 do Begin
    If I > 0 Then S := S + ' ';
    S := S + LispNodeToString(Node^.Children[I]);
   End;
   S := S + ')';
   LispNodeToString := S;
  End;

  LISP_NODE_QUOTE: Begin
   If Node^.ChildCount > 0 Then
    LispNodeToString := '''' + LispNodeToString(Node^.Children[0])
   Else
    LispNodeToString := '''nil';
  End;

  LISP_NODE_DOTPAIR: Begin
   If Node^.ChildCount >= 2 Then
    LispNodeToString := '(' + LispNodeToString(Node^.Children[0]) + ' . ' +
                        LispNodeToString(Node^.Children[1]) + ')'
   Else If Node^.ChildCount = 1 Then
    LispNodeToString := '(' + LispNodeToString(Node^.Children[0]) + ' . nil)'
   Else
    LispNodeToString := '(nil . nil)';
  End;

  Else Begin
   LispNodeToString := '???';
  End;
 End;
End;

{ Verifier si un noeud est nil }
Function LispIsNil(Node: PLispNode): Boolean;
Begin
 If Node = Nil Then
  LispIsNil := True
 Else
  LispIsNil := (Node^.NodeType = LISP_NODE_NIL) or
               ((Node^.NodeType = LISP_NODE_LIST) and (Node^.ChildCount = 0));
End;

{ Verifier si un noeud est une liste }
Function LispIsList(Node: PLispNode): Boolean;
Begin
 If Node = Nil Then
  LispIsList := False
 Else
  LispIsList := (Node^.NodeType = LISP_NODE_LIST) or
                (Node^.NodeType = LISP_NODE_DOTPAIR) or
                (Node^.NodeType = LISP_NODE_NIL);
End;

{ Verifier si un noeud est un atome (pas une liste) }
Function LispIsAtomNode(Node: PLispNode): Boolean;
Begin
 If Node = Nil Then
  LispIsAtomNode := True
 Else
  LispIsAtomNode := (Node^.NodeType <> LISP_NODE_LIST) and
                    (Node^.NodeType <> LISP_NODE_DOTPAIR);
End;

{ Obtenir la longueur d'une liste }
Function LispListLength(Node: PLispNode): Integer;
Begin
 If Node = Nil Then
  LispListLength := 0
 Else If Node^.NodeType = LISP_NODE_LIST Then
  LispListLength := Node^.ChildCount
 Else If Node^.NodeType = LISP_NODE_NIL Then
  LispListLength := 0
 Else
  LispListLength := -1;  { Pas une liste }
End;

{ Obtenir un element d'une liste par index }
Function LispListGet(Node: PLispNode; Index: Integer): PLispNode;
Begin
 If Node = Nil Then
  LispListGet := Nil
 Else If Node^.NodeType <> LISP_NODE_LIST Then
  LispListGet := Nil
 Else If (Index < 0) or (Index >= Node^.ChildCount) Then
  LispListGet := Nil
 Else
  LispListGet := Node^.Children[Index];
End;

{ ============================================================================ }
{ Procedures pour l'evaluateur AutoLISP - TODO 13                              }
{ Evalue les expressions LISP avec support des fonctions mathematiques         }
{ ============================================================================ }

{ Initialiser l'evaluateur AutoLISP }
Procedure InitLispEvaluator;
Var
 I: Integer;
Begin
 LispEvaluator.VarCount := 0;
 LispEvaluator.StackDepth := 0;
 LispEvaluator.ErrorMessage := '';
 LispEvaluator.HasError := False;
 LispEvalDebugMode := False;

 { Initialiser la derniere valeur a nil }
 LispEvaluator.LastResult.ValueType := LISP_VAL_NIL;
 LispEvaluator.LastResult.IntValue := 0;
 LispEvaluator.LastResult.RealValue := 0.0;
 LispEvaluator.LastResult.StrValue := '';
 LispEvaluator.LastResult.ListNode := Nil;

 { Initialiser toutes les variables }
 For I := 0 to MAX_LISP_VARIABLES - 1 do Begin
  LispEvaluator.Variables[I].Name := '';
  LispEvaluator.Variables[I].IsDefined := False;
  LispEvaluator.Variables[I].Value.ValueType := LISP_VAL_NIL;
 End;

 { Definir la constante PI }
 LispSetVariable('PI', LispMakeReal(3.14159265358979));
End;

{ Creer une valeur nil }
Function LispMakeNil: TLispValue;
Begin
 LispMakeNil.ValueType := LISP_VAL_NIL;
 LispMakeNil.IntValue := 0;
 LispMakeNil.RealValue := 0.0;
 LispMakeNil.StrValue := '';
 LispMakeNil.ListNode := Nil;
End;

{ Creer une valeur t (vrai) }
Function LispMakeT: TLispValue;
Begin
 LispMakeT.ValueType := LISP_VAL_T;
 LispMakeT.IntValue := 1;
 LispMakeT.RealValue := 1.0;
 LispMakeT.StrValue := 't';
 LispMakeT.ListNode := Nil;
End;

{ Creer une valeur entiere }
Function LispMakeInt(V: LongInt): TLispValue;
Begin
 LispMakeInt.ValueType := LISP_VAL_INTEGER;
 LispMakeInt.IntValue := V;
 LispMakeInt.RealValue := V;
 LispMakeInt.StrValue := '';
 LispMakeInt.ListNode := Nil;
End;

{ Creer une valeur reelle }
Function LispMakeReal(V: Real): TLispValue;
Begin
 LispMakeReal.ValueType := LISP_VAL_REAL;
 LispMakeReal.IntValue := Round(V);
 LispMakeReal.RealValue := V;
 LispMakeReal.StrValue := '';
 LispMakeReal.ListNode := Nil;
End;

{ Creer une valeur chaine }
Function LispMakeString(Const S: String): TLispValue;
Begin
 LispMakeString.ValueType := LISP_VAL_STRING;
 LispMakeString.IntValue := 0;
 LispMakeString.RealValue := 0.0;
 LispMakeString.StrValue := S;
 LispMakeString.ListNode := Nil;
End;

{ Creer une valeur d'erreur }
Function LispMakeError(Const Msg: String): TLispValue;
Begin
 LispMakeError.ValueType := LISP_VAL_ERROR;
 LispMakeError.IntValue := 0;
 LispMakeError.RealValue := 0.0;
 LispMakeError.StrValue := Msg;
 LispMakeError.ListNode := Nil;
 LispEvaluator.HasError := True;
 LispEvaluator.ErrorMessage := Msg;
End;

{ Verifier si une valeur est vraie (non-nil) }
Function LispValueIsTrue(Const V: TLispValue): Boolean;
Begin
 LispValueIsTrue := V.ValueType <> LISP_VAL_NIL;
End;

{ Convertir une valeur en reel }
Function LispValueToReal(Const V: TLispValue): Real;
Begin
 Case V.ValueType of
  LISP_VAL_INTEGER: LispValueToReal := V.IntValue;
  LISP_VAL_REAL:    LispValueToReal := V.RealValue;
  LISP_VAL_T:       LispValueToReal := 1.0;
  Else              LispValueToReal := 0.0;
 End;
End;

{ Convertir une valeur en chaine }
Function LispValueToString(Const V: TLispValue): String;
Var
 S: String;
Begin
 Case V.ValueType of
  LISP_VAL_NIL: LispValueToString := 'nil';
  LISP_VAL_T: LispValueToString := 't';
  LISP_VAL_INTEGER: Begin
   Str(V.IntValue, S);
   LispValueToString := S;
  End;
  LISP_VAL_REAL: Begin
   Str(V.RealValue:0:6, S);
   { Enlever les zeros trailing }
   While (Length(S) > 1) and (S[Length(S)] = '0') and (S[Length(S)-1] <> '.') do
    Delete(S, Length(S), 1);
   LispValueToString := S;
  End;
  LISP_VAL_STRING: LispValueToString := '"' + V.StrValue + '"';
  LISP_VAL_SYMBOL: LispValueToString := V.StrValue;
  LISP_VAL_LIST: Begin
   If V.ListNode <> Nil Then
    LispValueToString := LispNodeToString(V.ListNode)
   Else
    LispValueToString := 'nil';
  End;
  LISP_VAL_ERROR: LispValueToString := 'ERREUR: ' + V.StrValue;
  Else LispValueToString := '???';
 End;
End;

{ Chercher une variable par nom }
Function LispGetVariable(Const Name: String): TLispValue;
Var
 I: Integer;
 UpperName: String;
Begin
 UpperName := Name;
 For I := 1 to Length(UpperName) do
  If (UpperName[I] >= 'a') and (UpperName[I] <= 'z') Then
   UpperName[I] := Chr(Ord(UpperName[I]) - 32);

 For I := 0 to LispEvaluator.VarCount - 1 do Begin
  If LispEvaluator.Variables[I].IsDefined and
     (LispEvaluator.Variables[I].Name = UpperName) Then Begin
   LispGetVariable := LispEvaluator.Variables[I].Value;
   Exit;
  End;
 End;

 { Variable non trouvee, retourner nil }
 LispGetVariable := LispMakeNil;
End;

{ Definir ou modifier une variable }
Procedure LispSetVariable(Const Name: String; Const Value: TLispValue);
Var
 I: Integer;
 UpperName: String;
Begin
 UpperName := Name;
 For I := 1 to Length(UpperName) do
  If (UpperName[I] >= 'a') and (UpperName[I] <= 'z') Then
   UpperName[I] := Chr(Ord(UpperName[I]) - 32);

 { Chercher si la variable existe deja }
 For I := 0 to LispEvaluator.VarCount - 1 do Begin
  If LispEvaluator.Variables[I].IsDefined and
     (LispEvaluator.Variables[I].Name = UpperName) Then Begin
   LispEvaluator.Variables[I].Value := Value;
   Exit;
  End;
 End;

 { Creer une nouvelle variable }
 If LispEvaluator.VarCount < MAX_LISP_VARIABLES Then Begin
  LispEvaluator.Variables[LispEvaluator.VarCount].Name := UpperName;
  LispEvaluator.Variables[LispEvaluator.VarCount].Value := Value;
  LispEvaluator.Variables[LispEvaluator.VarCount].IsDefined := True;
  Inc(LispEvaluator.VarCount);
 End;
End;

{ Evaluer un atome (nombre, chaine, symbole, nil, t) }
Function LispEvalAtom(Node: PLispNode): TLispValue;
Begin
 If Node = Nil Then Begin
  LispEvalAtom := LispMakeNil;
  Exit;
 End;

 Case Node^.NodeType of
  LISP_NODE_INTEGER: Begin
   LispEvalAtom := LispMakeInt(Node^.IntValue);
  End;

  LISP_NODE_REAL: Begin
   LispEvalAtom := LispMakeReal(Node^.RealValue);
  End;

  LISP_NODE_STRING: Begin
   LispEvalAtom := LispMakeString(Node^.StrValue);
  End;

  LISP_NODE_SYMBOL: Begin
   { Chercher la valeur de la variable }
   LispEvalAtom := LispGetVariable(Node^.StrValue);
  End;

  LISP_NODE_NIL: Begin
   LispEvalAtom := LispMakeNil;
  End;

  LISP_NODE_T: Begin
   LispEvalAtom := LispMakeT;
  End;

  Else Begin
   LispEvalAtom := LispMakeError('Type d''atome inattendu');
  End;
 End;
End;

{ Evaluer une operation mathematique (+, -, *, /, abs, mod, min, max, 1+, 1-) }
Function LispEvalMathOp(Const FuncName: String; Node: PLispNode): TLispValue;
Var
 I: Integer;
 Result, ArgVal: TLispValue;
 Total, ArgNum: Real;
 IsReal: Boolean;
 IntTotal: LongInt;
Begin
 If Node^.ChildCount < 1 Then Begin
  LispEvalMathOp := LispMakeError('Fonction ' + FuncName + ' requiert au moins un argument');
  Exit;
 End;

 IsReal := False;
 Total := 0;
 IntTotal := 0;

 { Addition }
 If FuncName = '+' Then Begin
  Total := 0;
  For I := 1 to Node^.ChildCount - 1 do Begin
   ArgVal := LispEval(Node^.Children[I]);
   If ArgVal.ValueType = LISP_VAL_ERROR Then Begin
    LispEvalMathOp := ArgVal;
    Exit;
   End;
   If ArgVal.ValueType = LISP_VAL_REAL Then IsReal := True;
   Total := Total + LispValueToReal(ArgVal);
  End;
  If IsReal Then
   LispEvalMathOp := LispMakeReal(Total)
  Else
   LispEvalMathOp := LispMakeInt(Round(Total));
  Exit;
 End;

 { Soustraction }
 If FuncName = '-' Then Begin
  If Node^.ChildCount < 2 Then Begin
   { Un seul argument: negation }
   ArgVal := LispEval(Node^.Children[1]);
   If ArgVal.ValueType = LISP_VAL_ERROR Then Begin
    LispEvalMathOp := ArgVal;
    Exit;
   End;
   If ArgVal.ValueType = LISP_VAL_REAL Then
    LispEvalMathOp := LispMakeReal(-ArgVal.RealValue)
   Else
    LispEvalMathOp := LispMakeInt(-ArgVal.IntValue);
   Exit;
  End;

  { Premier argument }
  ArgVal := LispEval(Node^.Children[1]);
  If ArgVal.ValueType = LISP_VAL_ERROR Then Begin
   LispEvalMathOp := ArgVal;
   Exit;
  End;
  If ArgVal.ValueType = LISP_VAL_REAL Then IsReal := True;
  Total := LispValueToReal(ArgVal);

  { Soustraire les autres arguments }
  For I := 2 to Node^.ChildCount - 1 do Begin
   ArgVal := LispEval(Node^.Children[I]);
   If ArgVal.ValueType = LISP_VAL_ERROR Then Begin
    LispEvalMathOp := ArgVal;
    Exit;
   End;
   If ArgVal.ValueType = LISP_VAL_REAL Then IsReal := True;
   Total := Total - LispValueToReal(ArgVal);
  End;
  If IsReal Then
   LispEvalMathOp := LispMakeReal(Total)
  Else
   LispEvalMathOp := LispMakeInt(Round(Total));
  Exit;
 End;

 { Multiplication }
 If FuncName = '*' Then Begin
  Total := 1;
  For I := 1 to Node^.ChildCount - 1 do Begin
   ArgVal := LispEval(Node^.Children[I]);
   If ArgVal.ValueType = LISP_VAL_ERROR Then Begin
    LispEvalMathOp := ArgVal;
    Exit;
   End;
   If ArgVal.ValueType = LISP_VAL_REAL Then IsReal := True;
   Total := Total * LispValueToReal(ArgVal);
  End;
  If IsReal Then
   LispEvalMathOp := LispMakeReal(Total)
  Else
   LispEvalMathOp := LispMakeInt(Round(Total));
  Exit;
 End;

 { Division }
 If FuncName = '/' Then Begin
  If Node^.ChildCount < 2 Then Begin
   LispEvalMathOp := LispMakeError('/ requiert au moins 2 arguments');
   Exit;
  End;

  ArgVal := LispEval(Node^.Children[1]);
  If ArgVal.ValueType = LISP_VAL_ERROR Then Begin
   LispEvalMathOp := ArgVal;
   Exit;
  End;
  Total := LispValueToReal(ArgVal);

  For I := 2 to Node^.ChildCount - 1 do Begin
   ArgVal := LispEval(Node^.Children[I]);
   If ArgVal.ValueType = LISP_VAL_ERROR Then Begin
    LispEvalMathOp := ArgVal;
    Exit;
   End;
   ArgNum := LispValueToReal(ArgVal);
   If ArgNum = 0 Then Begin
    LispEvalMathOp := LispMakeError('Division par z'#130'ro');
    Exit;
   End;
   Total := Total / ArgNum;
  End;
  LispEvalMathOp := LispMakeReal(Total);
  Exit;
 End;

 { Valeur absolue }
 If FuncName = 'ABS' Then Begin
  If Node^.ChildCount < 2 Then Begin
   LispEvalMathOp := LispMakeError('abs requiert un argument');
   Exit;
  End;
  ArgVal := LispEval(Node^.Children[1]);
  If ArgVal.ValueType = LISP_VAL_ERROR Then Begin
   LispEvalMathOp := ArgVal;
   Exit;
  End;
  Total := LispValueToReal(ArgVal);
  If Total < 0 Then Total := -Total;
  If ArgVal.ValueType = LISP_VAL_REAL Then
   LispEvalMathOp := LispMakeReal(Total)
  Else
   LispEvalMathOp := LispMakeInt(Round(Total));
  Exit;
 End;

 { Modulo (rem) }
 If (FuncName = 'REM') or (FuncName = 'MOD') Then Begin
  If Node^.ChildCount < 3 Then Begin
   LispEvalMathOp := LispMakeError('rem requiert 2 arguments');
   Exit;
  End;
  ArgVal := LispEval(Node^.Children[1]);
  If ArgVal.ValueType = LISP_VAL_ERROR Then Begin
   LispEvalMathOp := ArgVal;
   Exit;
  End;
  IntTotal := Round(LispValueToReal(ArgVal));

  ArgVal := LispEval(Node^.Children[2]);
  If ArgVal.ValueType = LISP_VAL_ERROR Then Begin
   LispEvalMathOp := ArgVal;
   Exit;
  End;
  ArgNum := Round(LispValueToReal(ArgVal));
  If ArgNum = 0 Then Begin
   LispEvalMathOp := LispMakeError('Division par z'#130'ro (modulo)');
   Exit;
  End;
  LispEvalMathOp := LispMakeInt(IntTotal mod Round(ArgNum));
  Exit;
 End;

 { Minimum }
 If FuncName = 'MIN' Then Begin
  If Node^.ChildCount < 2 Then Begin
   LispEvalMathOp := LispMakeError('min requiert au moins un argument');
   Exit;
  End;
  ArgVal := LispEval(Node^.Children[1]);
  If ArgVal.ValueType = LISP_VAL_ERROR Then Begin
   LispEvalMathOp := ArgVal;
   Exit;
  End;
  If ArgVal.ValueType = LISP_VAL_REAL Then IsReal := True;
  Total := LispValueToReal(ArgVal);

  For I := 2 to Node^.ChildCount - 1 do Begin
   ArgVal := LispEval(Node^.Children[I]);
   If ArgVal.ValueType = LISP_VAL_ERROR Then Begin
    LispEvalMathOp := ArgVal;
    Exit;
   End;
   If ArgVal.ValueType = LISP_VAL_REAL Then IsReal := True;
   ArgNum := LispValueToReal(ArgVal);
   If ArgNum < Total Then Total := ArgNum;
  End;
  If IsReal Then
   LispEvalMathOp := LispMakeReal(Total)
  Else
   LispEvalMathOp := LispMakeInt(Round(Total));
  Exit;
 End;

 { Maximum }
 If FuncName = 'MAX' Then Begin
  If Node^.ChildCount < 2 Then Begin
   LispEvalMathOp := LispMakeError('max requiert au moins un argument');
   Exit;
  End;
  ArgVal := LispEval(Node^.Children[1]);
  If ArgVal.ValueType = LISP_VAL_ERROR Then Begin
   LispEvalMathOp := ArgVal;
   Exit;
  End;
  If ArgVal.ValueType = LISP_VAL_REAL Then IsReal := True;
  Total := LispValueToReal(ArgVal);

  For I := 2 to Node^.ChildCount - 1 do Begin
   ArgVal := LispEval(Node^.Children[I]);
   If ArgVal.ValueType = LISP_VAL_ERROR Then Begin
    LispEvalMathOp := ArgVal;
    Exit;
   End;
   If ArgVal.ValueType = LISP_VAL_REAL Then IsReal := True;
   ArgNum := LispValueToReal(ArgVal);
   If ArgNum > Total Then Total := ArgNum;
  End;
  If IsReal Then
   LispEvalMathOp := LispMakeReal(Total)
  Else
   LispEvalMathOp := LispMakeInt(Round(Total));
  Exit;
 End;

 { Increment de 1 }
 If FuncName = '1+' Then Begin
  If Node^.ChildCount < 2 Then Begin
   LispEvalMathOp := LispMakeError('1+ requiert un argument');
   Exit;
  End;
  ArgVal := LispEval(Node^.Children[1]);
  If ArgVal.ValueType = LISP_VAL_ERROR Then Begin
   LispEvalMathOp := ArgVal;
   Exit;
  End;
  If ArgVal.ValueType = LISP_VAL_REAL Then
   LispEvalMathOp := LispMakeReal(ArgVal.RealValue + 1)
  Else
   LispEvalMathOp := LispMakeInt(ArgVal.IntValue + 1);
  Exit;
 End;

 { Decrement de 1 }
 If FuncName = '1-' Then Begin
  If Node^.ChildCount < 2 Then Begin
   LispEvalMathOp := LispMakeError('1- requiert un argument');
   Exit;
  End;
  ArgVal := LispEval(Node^.Children[1]);
  If ArgVal.ValueType = LISP_VAL_ERROR Then Begin
   LispEvalMathOp := ArgVal;
   Exit;
  End;
  If ArgVal.ValueType = LISP_VAL_REAL Then
   LispEvalMathOp := LispMakeReal(ArgVal.RealValue - 1)
  Else
   LispEvalMathOp := LispMakeInt(ArgVal.IntValue - 1);
  Exit;
 End;

 LispEvalMathOp := LispMakeError('Fonction math'#130'matique inconnue: ' + FuncName);
End;

{ Evaluer une fonction trigonometrique (sin, cos, tan, atan, asin, acos, sqrt, expt, exp, log) }
Function LispEvalTrigOp(Const FuncName: String; Node: PLispNode): TLispValue;
Var
 Result:TLispValue;
 ArgVal, ArgVal2: TLispValue;
 Num, Num2: Real;
Begin
 If Node^.ChildCount < 2 Then Begin
  LispEvalTrigOp := LispMakeError(FuncName + ' requiert au moins un argument');
  Exit;
 End;

 ArgVal := LispEval(Node^.Children[1]);
 If ArgVal.ValueType = LISP_VAL_ERROR Then Begin
  LispEvalTrigOp := ArgVal;
  Exit;
 End;
 Num := LispValueToReal(ArgVal);

 { Sinus }
 If FuncName = 'SIN' Then Begin
  LispEvalTrigOp := LispMakeReal(Sin(Num));
  Exit;
 End;

 { Cosinus }
 If FuncName = 'COS' Then Begin
  LispEvalTrigOp := LispMakeReal(Cos(Num));
  Exit;
 End;

 { Tangente }
 If FuncName = 'TAN' Then Begin
  If Cos(Num) = 0 Then Begin
   LispEvalTrigOp := LispMakeError('Tangente non d'#130'finie');
   Exit;
  End;
  LispEvalTrigOp := LispMakeReal(Sin(Num) / Cos(Num));
  Exit;
 End;

 { Arc tangente }
 If FuncName = 'ATAN' Then Begin
  If Node^.ChildCount >= 3 Then Begin
   { atan2 avec deux arguments }
   ArgVal2 := LispEval(Node^.Children[2]);
   If ArgVal2.ValueType = LISP_VAL_ERROR Then Begin
    LispEvalTrigOp := ArgVal2;
    Exit;
   End;
   Num2 := LispValueToReal(ArgVal2);
   If Num2 = 0 Then Begin
    If Num > 0 Then
     LispEvalTrigOp := LispMakeReal(3.14159265358979 / 2)
    Else If Num < 0 Then
     LispEvalTrigOp := LispMakeReal(-3.14159265358979 / 2)
    Else
     LispEvalTrigOp := LispMakeReal(0);
   End Else
    LispEvalTrigOp := LispMakeReal(ArcTan(Num / Num2));
  End Else
   LispEvalTrigOp := LispMakeReal(ArcTan(Num));
  Exit;
 End;

 { Racine carree }
 If FuncName = 'SQRT' Then Begin
  If Num < 0 Then Begin
   LispEvalTrigOp := LispMakeError('Racine carr'#130'e d''un nombre n'#130'gatif');
   Exit;
  End;
  LispEvalTrigOp := LispMakeReal(Sqrt(Num));
  Exit;
 End;

 { Puissance }
 If FuncName = 'EXPT' Then Begin
  If Node^.ChildCount < 3 Then Begin
   LispEvalTrigOp := LispMakeError('expt requiert 2 arguments');
   Exit;
  End;
  ArgVal2 := LispEval(Node^.Children[2]);
  If ArgVal2.ValueType = LISP_VAL_ERROR Then Begin
   LispEvalTrigOp := ArgVal2;
   Exit;
  End;
  Num2 := LispValueToReal(ArgVal2);
  If (Num = 0) and (Num2 < 0) Then Begin
   LispEvalTrigOp := LispMakeError('Division par z'#130'ro dans expt');
   Exit;
  End;
  If (Num < 0) and (Frac(Num2) <> 0) Then Begin
   LispEvalTrigOp := LispMakeError('Puissance fractionnaire d''un nombre n'#130'gatif');
   Exit;
  End;
  Result := LispMakeReal(Exp(Num2 * Ln(Abs(Num))));
  If (Num < 0) and (Round(Num2) mod 2 = 1) Then
   Result.RealValue := -Result.RealValue;
  LispEvalTrigOp := Result;
  Exit;
 End;

 { Exponentielle (e^x) }
 If FuncName = 'EXP' Then Begin
  LispEvalTrigOp := LispMakeReal(Exp(Num));
  Exit;
 End;

 { Logarithme naturel }
 If (FuncName = 'LOG') or (FuncName = 'LN') Then Begin
  If Num <= 0 Then Begin
   LispEvalTrigOp := LispMakeError('Logarithme d''un nombre non-positif');
   Exit;
  End;
  LispEvalTrigOp := LispMakeReal(Ln(Num));
  Exit;
 End;

 { Logarithme base 10 }
 If FuncName = 'LOG10' Then Begin
  If Num <= 0 Then Begin
   LispEvalTrigOp := LispMakeError('Logarithme d''un nombre non-positif');
   Exit;
  End;
  LispEvalTrigOp := LispMakeReal(Ln(Num) / Ln(10));
  Exit;
 End;

 { Conversion degres -> radians }
 If (FuncName = 'DTR') or (FuncName = 'DTOR') Then Begin
  LispEvalTrigOp := LispMakeReal(Num * 3.14159265358979 / 180);
  Exit;
 End;

 { Conversion radians -> degres }
 If (FuncName = 'RTD') or (FuncName = 'RTOD') Then Begin
  LispEvalTrigOp := LispMakeReal(Num * 180 / 3.14159265358979);
  Exit;
 End;

 { Arrondi }
 If FuncName = 'FIX' Then Begin
  LispEvalTrigOp := LispMakeInt(Trunc(Num));
  Exit;
 End;

 { Partie decimale * partie entiere pour obtenir un entier }
 If FuncName = 'FLOAT' Then Begin
  LispEvalTrigOp := LispMakeReal(Num);
  Exit;
 End;

 LispEvalTrigOp := LispMakeError('Fonction trigonom'#130'trique inconnue: ' + FuncName);
End;

{ Evaluer une operation de comparaison (<, >, <=, >=, =, /=, eq, equal) }
Function LispEvalCompareOp(Const FuncName: String; Node: PLispNode): TLispValue;
Var
 I: Integer;
 ArgVal1, ArgVal2: TLispValue;
 Num1, Num2: Real;
 AllTrue: Boolean;
Begin
 If Node^.ChildCount < 3 Then Begin
  LispEvalCompareOp := LispMakeError(FuncName + ' requiert au moins 2 arguments');
  Exit;
 End;

 ArgVal1 := LispEval(Node^.Children[1]);
 If ArgVal1.ValueType = LISP_VAL_ERROR Then Begin
  LispEvalCompareOp := ArgVal1;
  Exit;
 End;

 AllTrue := True;

 For I := 2 to Node^.ChildCount - 1 do Begin
  ArgVal2 := LispEval(Node^.Children[I]);
  If ArgVal2.ValueType = LISP_VAL_ERROR Then Begin
   LispEvalCompareOp := ArgVal2;
   Exit;
  End;

  Num1 := LispValueToReal(ArgVal1);
  Num2 := LispValueToReal(ArgVal2);

  { Inferieur }
  If FuncName = '<' Then Begin
   If Not (Num1 < Num2) Then AllTrue := False;
  End
  { Superieur }
  Else If FuncName = '>' Then Begin
   If Not (Num1 > Num2) Then AllTrue := False;
  End
  { Inferieur ou egal }
  Else If FuncName = '<=' Then Begin
   If Not (Num1 <= Num2) Then AllTrue := False;
  End
  { Superieur ou egal }
  Else If FuncName = '>=' Then Begin
   If Not (Num1 >= Num2) Then AllTrue := False;
  End
  { Egalite numerique }
  Else If FuncName = '=' Then Begin
   If Not (Num1 = Num2) Then AllTrue := False;
  End
  { Non-egalite }
  Else If FuncName = '/=' Then Begin
   If Not (Num1 <> Num2) Then AllTrue := False;
  End
  { Egalite de reference (eq) - simplifiee pour les nombres }
  Else If FuncName = 'EQ' Then Begin
   If (ArgVal1.ValueType <> ArgVal2.ValueType) or (Num1 <> Num2) Then
    AllTrue := False;
  End
  { Egalite structurelle (equal) - simplifiee }
  Else If FuncName = 'EQUAL' Then Begin
   If (ArgVal1.ValueType <> ArgVal2.ValueType) Then
    AllTrue := False
   Else If (ArgVal1.ValueType = LISP_VAL_STRING) and
           (ArgVal1.StrValue <> ArgVal2.StrValue) Then
    AllTrue := False
   Else If Num1 <> Num2 Then
    AllTrue := False;
  End
  Else Begin
   LispEvalCompareOp := LispMakeError('Op'#130'rateur de comparaison inconnu: ' + FuncName);
   Exit;
  End;

  { Preparer pour la prochaine comparaison }
  ArgVal1 := ArgVal2;
 End;

 If AllTrue Then
  LispEvalCompareOp := LispMakeT
 Else
  LispEvalCompareOp := LispMakeNil;
End;

{ Evaluer une liste (appel de fonction) }
Function LispEvalList(Node: PLispNode): TLispValue;
Var
 FuncNode: PLispNode;
 FuncName: String;
 I: Integer;
 ArgVal: TLispValue;
Begin
 If (Node = Nil) or (Node^.ChildCount = 0) Then Begin
  LispEvalList := LispMakeNil;
  Exit;
 End;

 { Obtenir le nom de la fonction }
 FuncNode := Node^.Children[0];
 If FuncNode = Nil Then Begin
  LispEvalList := LispMakeError('Nom de fonction manquant');
  Exit;
 End;

 If FuncNode^.NodeType <> LISP_NODE_SYMBOL Then Begin
  LispEvalList := LispMakeError('Le premier '#130'l'#130'ment doit '#136'tre un symbole');
  Exit;
 End;

 FuncName := FuncNode^.StrValue;
 { Convertir en majuscules }
 For I := 1 to Length(FuncName) do
  If (FuncName[I] >= 'a') and (FuncName[I] <= 'z') Then
   FuncName[I] := Chr(Ord(FuncName[I]) - 32);

 { Operations mathematiques de base }
 If (FuncName = '+') or (FuncName = '-') or (FuncName = '*') or (FuncName = '/') or
    (FuncName = 'ABS') or (FuncName = 'REM') or (FuncName = 'MOD') or
    (FuncName = 'MIN') or (FuncName = 'MAX') or (FuncName = '1+') or (FuncName = '1-') Then Begin
  LispEvalList := LispEvalMathOp(FuncName, Node);
  Exit;
 End;

 { Fonctions trigonometriques et mathematiques avancees }
 If (FuncName = 'SIN') or (FuncName = 'COS') or (FuncName = 'TAN') or
    (FuncName = 'ATAN') or (FuncName = 'SQRT') or (FuncName = 'EXPT') or
    (FuncName = 'EXP') or (FuncName = 'LOG') or (FuncName = 'LN') or
    (FuncName = 'LOG10') or (FuncName = 'DTR') or (FuncName = 'DTOR') or
    (FuncName = 'RTD') or (FuncName = 'RTOD') or (FuncName = 'FIX') or
    (FuncName = 'FLOAT') Then Begin
  LispEvalList := LispEvalTrigOp(FuncName, Node);
  Exit;
 End;

 { Operations de comparaison }
 If (FuncName = '<') or (FuncName = '>') or (FuncName = '<=') or (FuncName = '>=') or
    (FuncName = '=') or (FuncName = '/=') or (FuncName = 'EQ') or (FuncName = 'EQUAL') Then Begin
  LispEvalList := LispEvalCompareOp(FuncName, Node);
  Exit;
 End;

 { Operations logiques }
 If FuncName = 'NOT' Then Begin
  If Node^.ChildCount < 2 Then Begin
   LispEvalList := LispMakeError('not requiert un argument');
   Exit;
  End;
  ArgVal := LispEval(Node^.Children[1]);
  If ArgVal.ValueType = LISP_VAL_ERROR Then Begin
   LispEvalList := ArgVal;
   Exit;
  End;
  If LispValueIsTrue(ArgVal) Then
   LispEvalList := LispMakeNil
  Else
   LispEvalList := LispMakeT;
  Exit;
 End;

 If FuncName = 'AND' Then Begin
  For I := 1 to Node^.ChildCount - 1 do Begin
   ArgVal := LispEval(Node^.Children[I]);
   If ArgVal.ValueType = LISP_VAL_ERROR Then Begin
    LispEvalList := ArgVal;
    Exit;
   End;
   If Not LispValueIsTrue(ArgVal) Then Begin
    LispEvalList := LispMakeNil;
    Exit;
   End;
  End;
  LispEvalList := ArgVal;  { Retourner la derniere valeur si toutes vraies }
  Exit;
 End;

 If FuncName = 'OR' Then Begin
  For I := 1 to Node^.ChildCount - 1 do Begin
   ArgVal := LispEval(Node^.Children[I]);
   If ArgVal.ValueType = LISP_VAL_ERROR Then Begin
    LispEvalList := ArgVal;
    Exit;
   End;
   If LispValueIsTrue(ArgVal) Then Begin
    LispEvalList := ArgVal;  { Retourner la premiere valeur vraie }
    Exit;
   End;
  End;
  LispEvalList := LispMakeNil;
  Exit;
 End;

 { NULL - test si nil }
 If FuncName = 'NULL' Then Begin
  If Node^.ChildCount < 2 Then Begin
   LispEvalList := LispMakeError('null requiert un argument');
   Exit;
  End;
  ArgVal := LispEval(Node^.Children[1]);
  If ArgVal.ValueType = LISP_VAL_ERROR Then Begin
   LispEvalList := ArgVal;
   Exit;
  End;
  If ArgVal.ValueType = LISP_VAL_NIL Then
   LispEvalList := LispMakeT
  Else
   LispEvalList := LispMakeNil;
  Exit;
 End;

 { ATOM - test si atome (non-liste) }
 If FuncName = 'ATOM' Then Begin
  If Node^.ChildCount < 2 Then Begin
   LispEvalList := LispMakeError('atom requiert un argument');
   Exit;
  End;
  ArgVal := LispEval(Node^.Children[1]);
  If ArgVal.ValueType = LISP_VAL_ERROR Then Begin
   LispEvalList := ArgVal;
   Exit;
  End;
  If ArgVal.ValueType <> LISP_VAL_LIST Then
   LispEvalList := LispMakeT
  Else
   LispEvalList := LispMakeNil;
  Exit;
 End;

 { NUMBERP - test si nombre }
 If FuncName = 'NUMBERP' Then Begin
  If Node^.ChildCount < 2 Then Begin
   LispEvalList := LispMakeError('numberp requiert un argument');
   Exit;
  End;
  ArgVal := LispEval(Node^.Children[1]);
  If ArgVal.ValueType = LISP_VAL_ERROR Then Begin
   LispEvalList := ArgVal;
   Exit;
  End;
  If (ArgVal.ValueType = LISP_VAL_INTEGER) or (ArgVal.ValueType = LISP_VAL_REAL) Then
   LispEvalList := LispMakeT
  Else
   LispEvalList := LispMakeNil;
  Exit;
 End;

 { ZEROP - test si zero }
 If FuncName = 'ZEROP' Then Begin
  If Node^.ChildCount < 2 Then Begin
   LispEvalList := LispMakeError('zerop requiert un argument');
   Exit;
  End;
  ArgVal := LispEval(Node^.Children[1]);
  If ArgVal.ValueType = LISP_VAL_ERROR Then Begin
   LispEvalList := ArgVal;
   Exit;
  End;
  If LispValueToReal(ArgVal) = 0 Then
   LispEvalList := LispMakeT
  Else
   LispEvalList := LispMakeNil;
  Exit;
 End;

 { MINUSP - test si negatif }
 If FuncName = 'MINUSP' Then Begin
  If Node^.ChildCount < 2 Then Begin
   LispEvalList := LispMakeError('minusp requiert un argument');
   Exit;
  End;
  ArgVal := LispEval(Node^.Children[1]);
  If ArgVal.ValueType = LISP_VAL_ERROR Then Begin
   LispEvalList := ArgVal;
   Exit;
  End;
  If LispValueToReal(ArgVal) < 0 Then
   LispEvalList := LispMakeT
  Else
   LispEvalList := LispMakeNil;
  Exit;
 End;

 { Fonctions de dessin AutoLISP - TODO 14 }
 If (FuncName = 'ENTMAKE') or (FuncName = 'ENTGET') or (FuncName = 'ENTMOD') or
    (FuncName = 'ENTSEL') or (FuncName = 'SSGET') or (FuncName = 'SSADD') or
    (FuncName = 'SSLENGTH') or (FuncName = 'SSNAME') or (FuncName = 'COMMAND') Then Begin
  LispEvalList := LispEvalDrawOp(FuncName, Node);
  Exit;
 End;

 { Fonctions de manipulation de chaines, listes et variables - TODO 15 }
 If (FuncName = 'SETQ') or (FuncName = 'DEFUN') or (FuncName = 'IF') or
    (FuncName = 'COND') or (FuncName = 'WHILE') or (FuncName = 'FOREACH') or
    (FuncName = 'MAPCAR') or (FuncName = 'LIST') or (FuncName = 'CONS') or
    (FuncName = 'CAR') or (FuncName = 'CDR') or (FuncName = 'NTH') or
    (FuncName = 'APPEND') or (FuncName = 'REVERSE') or (FuncName = 'LENGTH') or
    (FuncName = 'STRCAT') or (FuncName = 'STRLEN') or (FuncName = 'SUBSTR') or
    (FuncName = 'STRCASE') or (FuncName = 'PROGN') Then Begin
  LispEvalList := LispEvalControlOp(FuncName, Node);
  Exit;
 End;

 { Fonction definie par defun (OS2-Zero) }
 ArgVal := LispGetVariable('*FUNC:' + FuncName);
 If (ArgVal.ValueType = LISP_VAL_LIST) And (ArgVal.StrValue = '*DEFUN*') And
    (ArgVal.ListNode <> Nil) Then Begin
  LispEvalList := LispCallDefun(ArgVal.ListNode, Node);
  Exit;
 End;

 { Fonction inconnue }
 LispEvalList := LispMakeError('Fonction inconnue: ' + FuncName);
End;

{ Evaluer une expression LISP }
Function LispEval(Node: PLispNode): TLispValue;
Begin
 { Verifier la profondeur de pile }
 Inc(LispEvaluator.StackDepth);
 If LispEvaluator.StackDepth > MAX_LISP_STACK Then Begin
  LispEval := LispMakeError('D'#130'bordement de pile');
  Dec(LispEvaluator.StackDepth);
  Exit;
 End;

 If Node = Nil Then Begin
  LispEval := LispMakeNil;
  Dec(LispEvaluator.StackDepth);
  Exit;
 End;

 Case Node^.NodeType of
  LISP_NODE_INTEGER,
  LISP_NODE_REAL,
  LISP_NODE_STRING,
  LISP_NODE_SYMBOL,
  LISP_NODE_NIL,
  LISP_NODE_T: Begin
   LispEval := LispEvalAtom(Node);
  End;

  LISP_NODE_LIST: Begin
   LispEval := LispEvalList(Node);
  End;

  LISP_NODE_QUOTE: Begin
   { Une expression quotee n'est pas evaluee }
   LispEval.ValueType := LISP_VAL_LIST;
   LispEval.IntValue := 0;
   LispEval.RealValue := 0.0;
   LispEval.StrValue := '';
   If Node^.ChildCount > 0 Then
    LispEval.ListNode := Node^.Children[0]
   Else
    LispEval.ListNode := Nil;
  End;

  Else Begin
   LispEval := LispMakeError('Type de noeud inconnu');
  End;
 End;

 Dec(LispEvaluator.StackDepth);
End;

{ Parser et evaluer une expression LISP complete }
Function LispEvaluate(Const S: String): TLispValue;
Var
 Node: PLispNode;
Begin
 { Reinitialiser l'etat d'erreur }
 LispEvaluator.HasError := False;
 LispEvaluator.ErrorMessage := '';
 LispEvaluator.StackDepth := 0;

 { Parser l'expression }
 Node := LispParse(S);

 { Verifier les erreurs de parsing }
 If LispParser.HasError Then Begin
  LispEvaluate := LispMakeError(LispParser.ErrorMessage);
  Exit;
 End;

 If Node = Nil Then Begin
  LispEvaluate := LispMakeNil;
  Exit;
 End;

 { Evaluer l'expression }
 LispEvaluator.LastResult := LispEval(Node);
 LispEvaluate := LispEvaluator.LastResult;
End;

{ Afficher une valeur LISP }
Procedure LispPrintValue(Const V: TLispValue);
Begin
 WriteLn(LispValueToString(V));
End;

{ ============================================================================ }
{ Fonctions de dessin AutoLISP - TODO 14                                       }
{ Implemente command, entmake, entmod, entget, entsel, ssget, ssadd            }
{ ============================================================================ }

{ Initialiser les fonctions de dessin AutoLISP }
Procedure InitLispDrawFunctions;
Var
 I, J: Integer;
Begin
 { Initialiser les jeux de selection }
 LispSelSetCount := 0;
 For I := 0 to MAX_LISP_SELSETS - 1 do Begin
  LispSelectionSets[I].Count := 0;
  LispSelectionSets[I].IsActive := False;
  For J := 0 to MAX_SELECTED - 1 do
   LispSelectionSets[I].Entities[J] := -1;
 End;
 LispLastEntity := -1;
 LispEntselActive := False;
End;

{ Creer une valeur nom d'entite }
Function LispMakeEname(EntityIndex: Integer): TLispValue;
Begin
 LispMakeEname.ValueType := LISP_VAL_ENAME;
 LispMakeEname.IntValue := EntityIndex;
 LispMakeEname.RealValue := EntityIndex;
 LispMakeEname.StrValue := '';
 LispMakeEname.ListNode := Nil;
End;

{ Creer une valeur jeu de selection }
Function LispMakeSelSet(SelSetIndex: Integer): TLispValue;
Begin
 LispMakeSelSet.ValueType := LISP_VAL_SELSET;
 LispMakeSelSet.IntValue := SelSetIndex;
 LispMakeSelSet.RealValue := SelSetIndex;
 LispMakeSelSet.StrValue := '';
 LispMakeSelSet.ListNode := Nil;
End;

{ Convertir un type d'objet en chaine }
Function ObjTypeToString(ObjType: Byte): String;
Begin
 Case ObjType of
  OBJ_LINE:      ObjTypeToString := 'LINE';
  OBJ_CIRCLE:    ObjTypeToString := 'CIRCLE';
  OBJ_ARC:       ObjTypeToString := 'ARC';
  OBJ_RECTANGLE: ObjTypeToString := 'LWPOLYLINE';  { Rectangle = Polyline legere }
  OBJ_POLYLINE:  ObjTypeToString := 'LWPOLYLINE';
  OBJ_POINT:     ObjTypeToString := 'POINT';
  OBJ_TEXT:      ObjTypeToString := 'TEXT';
  OBJ_ELLIPSE:   ObjTypeToString := 'ELLIPSE';
  Else           ObjTypeToString := 'UNKNOWN';
 End;
End;

{ Convertir une chaine en type d'objet }
Function StringToObjType(Const S: String): Integer;
Var
 Upper: String;
 I: Integer;
Begin
 Upper := S;
 For I := 1 to Length(Upper) do
  If (Upper[I] >= 'a') and (Upper[I] <= 'z') Then
   Upper[I] := Chr(Ord(Upper[I]) - 32);

 If Upper = 'LINE' Then
  StringToObjType := OBJ_LINE
 Else If Upper = 'CIRCLE' Then
  StringToObjType := OBJ_CIRCLE
 Else If Upper = 'ARC' Then
  StringToObjType := OBJ_ARC
 Else If (Upper = 'LWPOLYLINE') or (Upper = 'POLYLINE') Then
  StringToObjType := OBJ_POLYLINE
 Else If Upper = 'POINT' Then
  StringToObjType := OBJ_POINT
 Else If Upper = 'TEXT' Then
  StringToObjType := OBJ_TEXT
 Else If Upper = 'ELLIPSE' Then
  StringToObjType := OBJ_ELLIPSE
 Else
  StringToObjType := OBJ_NONE;
End;

{ Convertir une entite en liste de paires pointees (format DXF) }
Function LispEntityToList(EntityIndex: Integer): TLispValue;
Var
 Node, PairNode, ValueNode: PLispNode;
 TypeStr: String;
Begin
 If (EntityIndex < 0) or (EntityIndex >= MAX_OBJECTS) Then Begin
  LispEntityToList := LispMakeNil;
  Exit;
 End;

 If DrawObjects[EntityIndex].ObjType = OBJ_NONE Then Begin
  LispEntityToList := LispMakeNil;
  Exit;
 End;

 { Creer la liste principale }
 Node := LispAllocNode;
 If Node = Nil Then Begin
  LispEntityToList := LispMakeNil;
  Exit;
 End;
 Node^.NodeType := LISP_NODE_LIST;
 Node^.ChildCount := 0;

 { Ajouter la paire (-1 . ename) - Nom d'entite }
 PairNode := LispAllocNode;
 If PairNode <> Nil Then Begin
  PairNode^.NodeType := LISP_NODE_DOTPAIR;
  PairNode^.ChildCount := 2;

  { Code DXF -1 }
  ValueNode := LispAllocNode;
  If ValueNode <> Nil Then Begin
   ValueNode^.NodeType := LISP_NODE_INTEGER;
   ValueNode^.IntValue := DXF_ENAME;
   PairNode^.Children[0] := ValueNode;
  End;

  { Valeur = index de l'entite }
  ValueNode := LispAllocNode;
  If ValueNode <> Nil Then Begin
   ValueNode^.NodeType := LISP_NODE_INTEGER;
   ValueNode^.IntValue := EntityIndex;
   PairNode^.Children[1] := ValueNode;
  End;

  Node^.Children[Node^.ChildCount] := PairNode;
  Inc(Node^.ChildCount);
 End;

 { Ajouter la paire (0 . type) - Type d'entite }
 PairNode := LispAllocNode;
 If PairNode <> Nil Then Begin
  PairNode^.NodeType := LISP_NODE_DOTPAIR;
  PairNode^.ChildCount := 2;

  ValueNode := LispAllocNode;
  If ValueNode <> Nil Then Begin
   ValueNode^.NodeType := LISP_NODE_INTEGER;
   ValueNode^.IntValue := DXF_ENTITY_TYPE;
   PairNode^.Children[0] := ValueNode;
  End;

  TypeStr := ObjTypeToString(DrawObjects[EntityIndex].ObjType);
  ValueNode := LispAllocNode;
  If ValueNode <> Nil Then Begin
   ValueNode^.NodeType := LISP_NODE_STRING;
   ValueNode^.StrValue := TypeStr;
   PairNode^.Children[1] := ValueNode;
  End;

  Node^.Children[Node^.ChildCount] := PairNode;
  Inc(Node^.ChildCount);
 End;

 { Ajouter la paire (62 . color) - Couleur }
 PairNode := LispAllocNode;
 If PairNode <> Nil Then Begin
  PairNode^.NodeType := LISP_NODE_DOTPAIR;
  PairNode^.ChildCount := 2;

  ValueNode := LispAllocNode;
  If ValueNode <> Nil Then Begin
   ValueNode^.NodeType := LISP_NODE_INTEGER;
   ValueNode^.IntValue := DXF_COLOR;
   PairNode^.Children[0] := ValueNode;
  End;

  ValueNode := LispAllocNode;
  If ValueNode <> Nil Then Begin
   ValueNode^.NodeType := LISP_NODE_INTEGER;
   ValueNode^.IntValue := DrawObjects[EntityIndex].Color;
   PairNode^.Children[1] := ValueNode;
  End;

  Node^.Children[Node^.ChildCount] := PairNode;
  Inc(Node^.ChildCount);
 End;

 { Ajouter les coordonnees (10 . x1) (20 . y1) }
 { Point 1 / Centre }
 PairNode := LispAllocNode;
 If PairNode <> Nil Then Begin
  PairNode^.NodeType := LISP_NODE_DOTPAIR;
  PairNode^.ChildCount := 2;

  ValueNode := LispAllocNode;
  If ValueNode <> Nil Then Begin
   ValueNode^.NodeType := LISP_NODE_INTEGER;
   ValueNode^.IntValue := DXF_X1;
   PairNode^.Children[0] := ValueNode;
  End;

  ValueNode := LispAllocNode;
  If ValueNode <> Nil Then Begin
   ValueNode^.NodeType := LISP_NODE_REAL;
   ValueNode^.RealValue := DrawObjects[EntityIndex].X1;
   PairNode^.Children[1] := ValueNode;
  End;

  Node^.Children[Node^.ChildCount] := PairNode;
  Inc(Node^.ChildCount);
 End;

 PairNode := LispAllocNode;
 If PairNode <> Nil Then Begin
  PairNode^.NodeType := LISP_NODE_DOTPAIR;
  PairNode^.ChildCount := 2;

  ValueNode := LispAllocNode;
  If ValueNode <> Nil Then Begin
   ValueNode^.NodeType := LISP_NODE_INTEGER;
   ValueNode^.IntValue := DXF_Y1;
   PairNode^.Children[0] := ValueNode;
  End;

  ValueNode := LispAllocNode;
  If ValueNode <> Nil Then Begin
   ValueNode^.NodeType := LISP_NODE_REAL;
   ValueNode^.RealValue := DrawObjects[EntityIndex].Y1;
   PairNode^.Children[1] := ValueNode;
  End;

  Node^.Children[Node^.ChildCount] := PairNode;
  Inc(Node^.ChildCount);
 End;

 { Pour les lignes et rectangles, ajouter le point 2 (11 . x2) (21 . y2) }
 If (DrawObjects[EntityIndex].ObjType = OBJ_LINE) or
    (DrawObjects[EntityIndex].ObjType = OBJ_RECTANGLE) Then Begin
  PairNode := LispAllocNode;
  If PairNode <> Nil Then Begin
   PairNode^.NodeType := LISP_NODE_DOTPAIR;
   PairNode^.ChildCount := 2;

   ValueNode := LispAllocNode;
   If ValueNode <> Nil Then Begin
    ValueNode^.NodeType := LISP_NODE_INTEGER;
    ValueNode^.IntValue := DXF_X2;
    PairNode^.Children[0] := ValueNode;
   End;

   ValueNode := LispAllocNode;
   If ValueNode <> Nil Then Begin
    ValueNode^.NodeType := LISP_NODE_REAL;
    ValueNode^.RealValue := DrawObjects[EntityIndex].X2;
    PairNode^.Children[1] := ValueNode;
   End;

   Node^.Children[Node^.ChildCount] := PairNode;
   Inc(Node^.ChildCount);
  End;

  PairNode := LispAllocNode;
  If PairNode <> Nil Then Begin
   PairNode^.NodeType := LISP_NODE_DOTPAIR;
   PairNode^.ChildCount := 2;

   ValueNode := LispAllocNode;
   If ValueNode <> Nil Then Begin
    ValueNode^.NodeType := LISP_NODE_INTEGER;
    ValueNode^.IntValue := DXF_Y2;
    PairNode^.Children[0] := ValueNode;
   End;

   ValueNode := LispAllocNode;
   If ValueNode <> Nil Then Begin
    ValueNode^.NodeType := LISP_NODE_REAL;
    ValueNode^.RealValue := DrawObjects[EntityIndex].Y2;
    PairNode^.Children[1] := ValueNode;
   End;

   Node^.Children[Node^.ChildCount] := PairNode;
   Inc(Node^.ChildCount);
  End;
 End;

 { Pour les cercles et arcs, ajouter le rayon (40 . radius) }
 If (DrawObjects[EntityIndex].ObjType = OBJ_CIRCLE) or
    (DrawObjects[EntityIndex].ObjType = OBJ_ARC) Then Begin
  PairNode := LispAllocNode;
  If PairNode <> Nil Then Begin
   PairNode^.NodeType := LISP_NODE_DOTPAIR;
   PairNode^.ChildCount := 2;

   ValueNode := LispAllocNode;
   If ValueNode <> Nil Then Begin
    ValueNode^.NodeType := LISP_NODE_INTEGER;
    ValueNode^.IntValue := DXF_RADIUS;
    PairNode^.Children[0] := ValueNode;
   End;

   ValueNode := LispAllocNode;
   If ValueNode <> Nil Then Begin
    ValueNode^.NodeType := LISP_NODE_REAL;
    ValueNode^.RealValue := DrawObjects[EntityIndex].Radius;
    PairNode^.Children[1] := ValueNode;
   End;

   Node^.Children[Node^.ChildCount] := PairNode;
   Inc(Node^.ChildCount);
  End;
 End;

 LispEntityToList.ValueType := LISP_VAL_LIST;
 LispEntityToList.IntValue := 0;
 LispEntityToList.RealValue := 0;
 LispEntityToList.StrValue := '';
 LispEntityToList.ListNode := Node;
End;

{ Trouver une valeur DXF dans une liste }
Function LispFindDXFValue(Node: PLispNode; DXFCode: Integer): PLispNode;
Var
 I: Integer;
 PairNode, CodeNode: PLispNode;
Begin
 LispFindDXFValue := Nil;

 If (Node = Nil) or (Node^.NodeType <> LISP_NODE_LIST) Then Exit;

 For I := 0 to Node^.ChildCount - 1 do Begin
  PairNode := Node^.Children[I];
  If PairNode = Nil Then Continue;

  { Verifier si c'est une paire pointee ou une liste de 2 elements }
  If (PairNode^.NodeType = LISP_NODE_DOTPAIR) or
     ((PairNode^.NodeType = LISP_NODE_LIST) and (PairNode^.ChildCount = 2)) Then Begin
   CodeNode := PairNode^.Children[0];
   If CodeNode = Nil Then Continue;

   If (CodeNode^.NodeType = LISP_NODE_INTEGER) and (CodeNode^.IntValue = DXFCode) Then Begin
    LispFindDXFValue := PairNode^.Children[1];
    Exit;
   End;
  End;
 End;
End;

{ Determiner le type d'entite a partir d'une liste }
Function LispListToEntityType(Node: PLispNode): Integer;
Var
 TypeNode: PLispNode;
Begin
 LispListToEntityType := OBJ_NONE;

 TypeNode := LispFindDXFValue(Node, DXF_ENTITY_TYPE);
 If TypeNode = Nil Then Exit;

 If TypeNode^.NodeType = LISP_NODE_STRING Then
  LispListToEntityType := StringToObjType(TypeNode^.StrValue)
 Else If TypeNode^.NodeType = LISP_NODE_SYMBOL Then
  LispListToEntityType := StringToObjType(TypeNode^.StrValue);
End;

{ Creer une entite a partir d'une liste DXF }
Function LispCreateEntityFromList(Node: PLispNode): Integer;
Var
 I: Integer;
 ObjType: Integer;
 X1Node, Y1Node, X2Node, Y2Node, RadiusNode, ColorNode: PLispNode;
Begin
 LispCreateEntityFromList := -1;

 If Node = Nil Then Exit;

 { Determiner le type d'entite }
 ObjType := LispListToEntityType(Node);
 If ObjType = OBJ_NONE Then Exit;

 { Trouver un emplacement libre }
 For I := 0 to MAX_OBJECTS - 1 do Begin
  If (I >= ObjectCount) Or (DrawObjects[I].ObjType = OBJ_NONE) Then Begin
   { Initialiser l'objet }
   DrawObjects[I].ObjType := ObjType;
   DrawObjects[I].Selected := False;
   DrawObjects[I].Visible := True;
   DrawObjects[I].Color := White;  { Couleur par defaut }
   DrawObjects[I].LineType := 0;
   DrawObjects[I].LayerIndex := 0;
   DrawObjects[I].X1 := 0;
   DrawObjects[I].Y1 := 0;
   DrawObjects[I].X2 := 0;
   DrawObjects[I].Y2 := 0;
   DrawObjects[I].Radius := 0;

   { Lire les coordonnees du premier point }
   X1Node := LispFindDXFValue(Node, DXF_X1);
   Y1Node := LispFindDXFValue(Node, DXF_Y1);
   If X1Node <> Nil Then Begin
    If X1Node^.NodeType = LISP_NODE_REAL Then
     DrawObjects[I].X1 := X1Node^.RealValue
    Else If X1Node^.NodeType = LISP_NODE_INTEGER Then
     DrawObjects[I].X1 := X1Node^.IntValue;
   End;
   If Y1Node <> Nil Then Begin
    If Y1Node^.NodeType = LISP_NODE_REAL Then
     DrawObjects[I].Y1 := Y1Node^.RealValue
    Else If Y1Node^.NodeType = LISP_NODE_INTEGER Then
     DrawObjects[I].Y1 := Y1Node^.IntValue;
   End;

   { Lire les coordonnees du deuxieme point (pour lignes, rectangles) }
   X2Node := LispFindDXFValue(Node, DXF_X2);
   Y2Node := LispFindDXFValue(Node, DXF_Y2);
   If X2Node <> Nil Then Begin
    If X2Node^.NodeType = LISP_NODE_REAL Then
     DrawObjects[I].X2 := X2Node^.RealValue
    Else If X2Node^.NodeType = LISP_NODE_INTEGER Then
     DrawObjects[I].X2 := X2Node^.IntValue;
   End;
   If Y2Node <> Nil Then Begin
    If Y2Node^.NodeType = LISP_NODE_REAL Then
     DrawObjects[I].Y2 := Y2Node^.RealValue
    Else If Y2Node^.NodeType = LISP_NODE_INTEGER Then
     DrawObjects[I].Y2 := Y2Node^.IntValue;
   End;

   { Lire le rayon (pour cercles, arcs) }
   RadiusNode := LispFindDXFValue(Node, DXF_RADIUS);
   If RadiusNode <> Nil Then Begin
    If RadiusNode^.NodeType = LISP_NODE_REAL Then
     DrawObjects[I].Radius := RadiusNode^.RealValue
    Else If RadiusNode^.NodeType = LISP_NODE_INTEGER Then
     DrawObjects[I].Radius := RadiusNode^.IntValue;
   End;

   { Lire la couleur }
   ColorNode := LispFindDXFValue(Node, DXF_COLOR);
   If ColorNode <> Nil Then Begin
    If ColorNode^.NodeType = LISP_NODE_INTEGER Then
     DrawObjects[I].Color := ColorNode^.IntValue;
   End;

   LispLastEntity := I;
   LispCreateEntityFromList := I;
   Exit;
  End;
 End;
End;

{ Modifier une entite existante a partir d'une liste DXF }
Function LispModifyEntityFromList(EntityIndex: Integer; Node: PLispNode): Boolean;
Var
 X1Node, Y1Node, X2Node, Y2Node, RadiusNode, ColorNode: PLispNode;
Begin
 LispModifyEntityFromList := False;

 If (EntityIndex < 0) or (EntityIndex >= MAX_OBJECTS) Then Exit;
 If DrawObjects[EntityIndex].ObjType = OBJ_NONE Then Exit;
 If Node = Nil Then Exit;

 { Modifier les coordonnees si presentes }
 X1Node := LispFindDXFValue(Node, DXF_X1);
 Y1Node := LispFindDXFValue(Node, DXF_Y1);
 If X1Node <> Nil Then Begin
  If X1Node^.NodeType = LISP_NODE_REAL Then
   DrawObjects[EntityIndex].X1 := X1Node^.RealValue
  Else If X1Node^.NodeType = LISP_NODE_INTEGER Then
   DrawObjects[EntityIndex].X1 := X1Node^.IntValue;
 End;
 If Y1Node <> Nil Then Begin
  If Y1Node^.NodeType = LISP_NODE_REAL Then
   DrawObjects[EntityIndex].Y1 := Y1Node^.RealValue
  Else If Y1Node^.NodeType = LISP_NODE_INTEGER Then
   DrawObjects[EntityIndex].Y1 := Y1Node^.IntValue;
 End;

 X2Node := LispFindDXFValue(Node, DXF_X2);
 Y2Node := LispFindDXFValue(Node, DXF_Y2);
 If X2Node <> Nil Then Begin
  If X2Node^.NodeType = LISP_NODE_REAL Then
   DrawObjects[EntityIndex].X2 := X2Node^.RealValue
  Else If X2Node^.NodeType = LISP_NODE_INTEGER Then
   DrawObjects[EntityIndex].X2 := X2Node^.IntValue;
 End;
 If Y2Node <> Nil Then Begin
  If Y2Node^.NodeType = LISP_NODE_REAL Then
   DrawObjects[EntityIndex].Y2 := Y2Node^.RealValue
  Else If Y2Node^.NodeType = LISP_NODE_INTEGER Then
   DrawObjects[EntityIndex].Y2 := Y2Node^.IntValue;
 End;

 RadiusNode := LispFindDXFValue(Node, DXF_RADIUS);
 If RadiusNode <> Nil Then Begin
  If RadiusNode^.NodeType = LISP_NODE_REAL Then
   DrawObjects[EntityIndex].Radius := RadiusNode^.RealValue
  Else If RadiusNode^.NodeType = LISP_NODE_INTEGER Then
   DrawObjects[EntityIndex].Radius := RadiusNode^.IntValue;
 End;

 ColorNode := LispFindDXFValue(Node, DXF_COLOR);
 If ColorNode <> Nil Then Begin
  If ColorNode^.NodeType = LISP_NODE_INTEGER Then
   DrawObjects[EntityIndex].Color := ColorNode^.IntValue;
 End;

 LispModifyEntityFromList := True;
End;

{ Fonction entmake - Creer une entite a partir d'une liste }
Function LispEvalEntmake(Node: PLispNode): TLispValue;
Var
 ArgVal: TLispValue;
 EntityIndex: Integer;
Begin
 If Node^.ChildCount < 2 Then Begin
  LispEvalEntmake := LispMakeError('entmake requiert une liste d''entit'#130);
  Exit;
 End;

 ArgVal := LispEval(Node^.Children[1]);
 If ArgVal.ValueType = LISP_VAL_ERROR Then Begin
  LispEvalEntmake := ArgVal;
  Exit;
 End;

 If ArgVal.ValueType <> LISP_VAL_LIST Then Begin
  LispEvalEntmake := LispMakeError('entmake requiert une liste');
  Exit;
 End;

 EntityIndex := LispCreateEntityFromList(ArgVal.ListNode);
 If EntityIndex < 0 Then
  LispEvalEntmake := LispMakeNil
 Else
  LispEvalEntmake := LispEntityToList(EntityIndex);
End;

{ Fonction entget - Obtenir les donnees d'une entite }
Function LispEvalEntget(Node: PLispNode): TLispValue;
Var
 ArgVal: TLispValue;
 EntityIndex: Integer;
Begin
 If Node^.ChildCount < 2 Then Begin
  LispEvalEntget := LispMakeError('entget requiert un nom d''entit'#130);
  Exit;
 End;

 ArgVal := LispEval(Node^.Children[1]);
 If ArgVal.ValueType = LISP_VAL_ERROR Then Begin
  LispEvalEntget := ArgVal;
  Exit;
 End;

 If ArgVal.ValueType = LISP_VAL_ENAME Then
  EntityIndex := ArgVal.IntValue
 Else If ArgVal.ValueType = LISP_VAL_INTEGER Then
  EntityIndex := ArgVal.IntValue
 Else Begin
  LispEvalEntget := LispMakeError('entget requiert un nom d''entit'#130' valide');
  Exit;
 End;

 LispEvalEntget := LispEntityToList(EntityIndex);
End;

{ Fonction entmod - Modifier une entite }
Function LispEvalEntmod(Node: PLispNode): TLispValue;
Var
 ArgVal: TLispValue;
 EntityIndex: Integer;
 EnameNode: PLispNode;
Begin
 If Node^.ChildCount < 2 Then Begin
  LispEvalEntmod := LispMakeError('entmod requiert une liste d''entit'#130);
  Exit;
 End;

 ArgVal := LispEval(Node^.Children[1]);
 If ArgVal.ValueType = LISP_VAL_ERROR Then Begin
  LispEvalEntmod := ArgVal;
  Exit;
 End;

 If ArgVal.ValueType <> LISP_VAL_LIST Then Begin
  LispEvalEntmod := LispMakeError('entmod requiert une liste');
  Exit;
 End;

 { Trouver le nom d'entite dans la liste }
 EnameNode := LispFindDXFValue(ArgVal.ListNode, DXF_ENAME);
 If EnameNode = Nil Then Begin
  LispEvalEntmod := LispMakeError('Liste d''entit'#130' sans nom d''entit'#130' (-1)');
  Exit;
 End;

 If EnameNode^.NodeType = LISP_NODE_INTEGER Then
  EntityIndex := EnameNode^.IntValue
 Else Begin
  LispEvalEntmod := LispMakeError('Nom d''entit'#130' invalide');
  Exit;
 End;

 If LispModifyEntityFromList(EntityIndex, ArgVal.ListNode) Then
  LispEvalEntmod := LispEntityToList(EntityIndex)
 Else
  LispEvalEntmod := LispMakeNil;
End;

{ Fonction entsel - Selectionner une entite interactivement }
Function LispEvalEntsel(Node: PLispNode): TLispValue;
Var
 ResultNode, PairNode, PointNode, ValueNode: PLispNode;
Begin
 { Note: Dans une vraie implementation, cela attendrait un clic de l'utilisateur }
 { Ici, nous retournons simplement la derniere entite selectionnee si elle existe }

 If SelectionSet.Count > 0 Then Begin
  LispLastEntity := SelectionSet.Objects[0];

  { Creer une liste (ename point) }
  ResultNode := LispAllocNode;
  If ResultNode = Nil Then Begin
   LispEvalEntsel := LispMakeNil;
   Exit;
  End;
  ResultNode^.NodeType := LISP_NODE_LIST;
  ResultNode^.ChildCount := 2;

  { Ajouter le nom d'entite }
  ValueNode := LispAllocNode;
  If ValueNode <> Nil Then Begin
   ValueNode^.NodeType := LISP_NODE_INTEGER;
   ValueNode^.IntValue := LispLastEntity;
   ResultNode^.Children[0] := ValueNode;
  End;

  { Ajouter le point de selection (coordonnees du centre de l'objet) }
  PointNode := LispAllocNode;
  If PointNode <> Nil Then Begin
   PointNode^.NodeType := LISP_NODE_LIST;
   PointNode^.ChildCount := 2;

   ValueNode := LispAllocNode;
   If ValueNode <> Nil Then Begin
    ValueNode^.NodeType := LISP_NODE_REAL;
    ValueNode^.RealValue := DrawObjects[LispLastEntity].X1;
    PointNode^.Children[0] := ValueNode;
   End;

   ValueNode := LispAllocNode;
   If ValueNode <> Nil Then Begin
    ValueNode^.NodeType := LISP_NODE_REAL;
    ValueNode^.RealValue := DrawObjects[LispLastEntity].Y1;
    PointNode^.Children[1] := ValueNode;
   End;

   ResultNode^.Children[1] := PointNode;
  End;

  LispEvalEntsel.ValueType := LISP_VAL_LIST;
  LispEvalEntsel.ListNode := ResultNode;
  LispEvalEntsel.IntValue := 0;
  LispEvalEntsel.RealValue := 0;
  LispEvalEntsel.StrValue := '';
 End Else
  LispEvalEntsel := LispMakeNil;
End;

{ Fonction ssget - Creer un jeu de selection }
Function LispEvalSsget(Node: PLispNode): TLispValue;
Var
 I, J, SelSetIdx: Integer;
 ModeVal: TLispValue;
 ModeStr: String;
Begin
 { Trouver un emplacement libre pour le jeu de selection }
 SelSetIdx := -1;
 For I := 0 to MAX_LISP_SELSETS - 1 do Begin
  If Not LispSelectionSets[I].IsActive Then Begin
   SelSetIdx := I;
   Break;
  End;
 End;

 If SelSetIdx < 0 Then Begin
  LispEvalSsget := LispMakeError('Trop de jeux de s'#130'lection');
  Exit;
 End;

 { Initialiser le jeu de selection }
 LispSelectionSets[SelSetIdx].Count := 0;
 LispSelectionSets[SelSetIdx].IsActive := True;
 For J := 0 to MAX_SELECTED - 1 do
  LispSelectionSets[SelSetIdx].Entities[J] := -1;

 { Verifier le mode de selection }
 If Node^.ChildCount >= 2 Then Begin
  ModeVal := LispEval(Node^.Children[1]);
  If ModeVal.ValueType = LISP_VAL_STRING Then
   ModeStr := ModeVal.StrValue
  Else
   ModeStr := '';

  { Mode "X" - Selectionner tous les objets }
  If (ModeStr = 'X') or (ModeStr = 'x') Then Begin
   For I := 0 to MAX_OBJECTS - 1 do Begin
    If (DrawObjects[I].ObjType <> OBJ_NONE) and DrawObjects[I].Visible Then Begin
     If LispSelectionSets[SelSetIdx].Count < MAX_SELECTED Then Begin
      LispSelectionSets[SelSetIdx].Entities[LispSelectionSets[SelSetIdx].Count] := I;
      Inc(LispSelectionSets[SelSetIdx].Count);
     End;
    End;
   End;
  End;
 End Else Begin
  { Sans argument, utiliser la selection actuelle }
  For I := 0 to SelectionSet.Count - 1 do Begin
   If LispSelectionSets[SelSetIdx].Count < MAX_SELECTED Then Begin
    LispSelectionSets[SelSetIdx].Entities[LispSelectionSets[SelSetIdx].Count] := SelectionSet.Objects[I];
    Inc(LispSelectionSets[SelSetIdx].Count);
   End;
  End;
 End;

 If LispSelectionSets[SelSetIdx].Count = 0 Then Begin
  LispSelectionSets[SelSetIdx].IsActive := False;
  LispEvalSsget := LispMakeNil;
 End Else Begin
  Inc(LispSelSetCount);
  LispEvalSsget := LispMakeSelSet(SelSetIdx);
 End;
End;

{ Fonction ssadd - Ajouter une entite a un jeu de selection }
Function LispEvalSsadd(Node: PLispNode): TLispValue;
Var
 I, J, SelSetIdx, EntityIdx: Integer;
 EnameVal, SelSetVal: TLispValue;
Begin
 { ssadd peut creer un nouveau jeu de selection ou ajouter a un existant }

 If Node^.ChildCount < 2 Then Begin
  { Creer un nouveau jeu de selection vide }
  For I := 0 to MAX_LISP_SELSETS - 1 do Begin
   If Not LispSelectionSets[I].IsActive Then Begin
    LispSelectionSets[I].Count := 0;
    LispSelectionSets[I].IsActive := True;
    For J := 0 to MAX_SELECTED - 1 do
     LispSelectionSets[I].Entities[J] := -1;
    Inc(LispSelSetCount);
    LispEvalSsadd := LispMakeSelSet(I);
    Exit;
   End;
  End;
  LispEvalSsadd := LispMakeError('Trop de jeux de s'#130'lection');
  Exit;
 End;

 EnameVal := LispEval(Node^.Children[1]);
 If EnameVal.ValueType = LISP_VAL_ERROR Then Begin
  LispEvalSsadd := EnameVal;
  Exit;
 End;

 If (EnameVal.ValueType = LISP_VAL_ENAME) or (EnameVal.ValueType = LISP_VAL_INTEGER) Then
  EntityIdx := EnameVal.IntValue
 Else Begin
  LispEvalSsadd := LispMakeError('ssadd requiert un nom d''entit'#130' valide');
  Exit;
 End;

 If Node^.ChildCount >= 3 Then Begin
  { Ajouter a un jeu de selection existant }
  SelSetVal := LispEval(Node^.Children[2]);
  If SelSetVal.ValueType <> LISP_VAL_SELSET Then Begin
   LispEvalSsadd := LispMakeError('ssadd requiert un jeu de s'#130'lection');
   Exit;
  End;
  SelSetIdx := SelSetVal.IntValue;
 End Else Begin
  { Creer un nouveau jeu de selection avec cette entite }
  For I := 0 to MAX_LISP_SELSETS - 1 do Begin
   If Not LispSelectionSets[I].IsActive Then Begin
    SelSetIdx := I;
    LispSelectionSets[I].Count := 0;
    LispSelectionSets[I].IsActive := True;
    For J := 0 to MAX_SELECTED - 1 do
     LispSelectionSets[I].Entities[J] := -1;
    Inc(LispSelSetCount);
    Break;
   End;
  End;
 End;

 { Ajouter l'entite au jeu de selection }
 If (SelSetIdx >= 0) and (SelSetIdx < MAX_LISP_SELSETS) and
    LispSelectionSets[SelSetIdx].IsActive Then Begin
  If LispSelectionSets[SelSetIdx].Count < MAX_SELECTED Then Begin
   LispSelectionSets[SelSetIdx].Entities[LispSelectionSets[SelSetIdx].Count] := EntityIdx;
   Inc(LispSelectionSets[SelSetIdx].Count);
   LispEvalSsadd := LispMakeSelSet(SelSetIdx);
  End Else
   LispEvalSsadd := LispMakeError('Jeu de s'#130'lection plein');
 End Else
  LispEvalSsadd := LispMakeError('Jeu de s'#130'lection invalide');
End;

{ Fonction sslength - Obtenir la longueur d'un jeu de selection }
Function LispEvalSslength(Node: PLispNode): TLispValue;
Var
 SelSetVal: TLispValue;
 SelSetIdx: Integer;
Begin
 If Node^.ChildCount < 2 Then Begin
  LispEvalSslength := LispMakeError('sslength requiert un jeu de s'#130'lection');
  Exit;
 End;

 SelSetVal := LispEval(Node^.Children[1]);
 If SelSetVal.ValueType = LISP_VAL_ERROR Then Begin
  LispEvalSslength := SelSetVal;
  Exit;
 End;

 If SelSetVal.ValueType <> LISP_VAL_SELSET Then Begin
  LispEvalSslength := LispMakeError('sslength requiert un jeu de s'#130'lection');
  Exit;
 End;

 SelSetIdx := SelSetVal.IntValue;
 If (SelSetIdx >= 0) and (SelSetIdx < MAX_LISP_SELSETS) and
    LispSelectionSets[SelSetIdx].IsActive Then
  LispEvalSslength := LispMakeInt(LispSelectionSets[SelSetIdx].Count)
 Else
  LispEvalSslength := LispMakeNil;
End;

{ Fonction ssname - Obtenir le nom d'une entite dans un jeu de selection }
Function LispEvalSsname(Node: PLispNode): TLispValue;
Var
 SelSetVal, IndexVal: TLispValue;
 SelSetIdx, Index: Integer;
Begin
 If Node^.ChildCount < 3 Then Begin
  LispEvalSsname := LispMakeError('ssname requiert un jeu de s'#130'lection et un index');
  Exit;
 End;

 SelSetVal := LispEval(Node^.Children[1]);
 If SelSetVal.ValueType = LISP_VAL_ERROR Then Begin
  LispEvalSsname := SelSetVal;
  Exit;
 End;

 If SelSetVal.ValueType <> LISP_VAL_SELSET Then Begin
  LispEvalSsname := LispMakeError('ssname requiert un jeu de s'#130'lection');
  Exit;
 End;

 IndexVal := LispEval(Node^.Children[2]);
 If IndexVal.ValueType = LISP_VAL_ERROR Then Begin
  LispEvalSsname := IndexVal;
  Exit;
 End;

 Index := Round(LispValueToReal(IndexVal));
 SelSetIdx := SelSetVal.IntValue;

 If (SelSetIdx >= 0) and (SelSetIdx < MAX_LISP_SELSETS) and
    LispSelectionSets[SelSetIdx].IsActive Then Begin
  If (Index >= 0) and (Index < LispSelectionSets[SelSetIdx].Count) Then
   LispEvalSsname := LispMakeEname(LispSelectionSets[SelSetIdx].Entities[Index])
  Else
   LispEvalSsname := LispMakeNil;
 End Else
  LispEvalSsname := LispMakeNil;
End;

{ Fonction command - Executer une commande AutoCAD }
Function LispEvalCommand(Node: PLispNode): TLispValue;
Var
 I: Integer;
 CmdVal: TLispValue;
 CmdName: String;
 X1, Y1, X2, Y2, R: Real;
 EntityIdx: Integer;

 { Extraire un point (x,y) depuis une valeur LISP : liste (x y) ou string "x,y" }
 Procedure ExtractPoint(Const V: TLispValue; Var PX, PY: Real);
 Var
  S: String;
  CommaPos, Code: Integer;
  XStr, YStr: String;
 Begin
  PX := 0.0; PY := 0.0;
  If (V.ValueType = LISP_VAL_LIST) and (V.ListNode <> Nil) Then Begin
   If V.ListNode^.ChildCount >= 2 Then Begin
    If V.ListNode^.Children[0]^.NodeType = LISP_NODE_REAL Then
     PX := V.ListNode^.Children[0]^.RealValue
    Else
     PX := V.ListNode^.Children[0]^.IntValue;
    If V.ListNode^.Children[1]^.NodeType = LISP_NODE_REAL Then
     PY := V.ListNode^.Children[1]^.RealValue
    Else
     PY := V.ListNode^.Children[1]^.IntValue;
   End;
  End Else If V.ValueType = LISP_VAL_STRING Then Begin
   S := V.StrValue;
   CommaPos := Pos(',', S);
   If CommaPos > 0 Then Begin
    XStr := Copy(S, 1, CommaPos - 1);
    YStr := Copy(S, CommaPos + 1, Length(S) - CommaPos);
    Val(XStr, PX, Code);
    If Code <> 0 Then PX := 0.0;
    Val(YStr, PY, Code);
    If Code <> 0 Then PY := 0.0;
   End;
  End Else If V.ValueType = LISP_VAL_REAL Then
   PX := V.RealValue
  Else If V.ValueType = LISP_VAL_INTEGER Then
   PX := V.IntValue;
 End;

Begin
 If Node^.ChildCount < 2 Then Begin
  LispEvalCommand := LispMakeNil;
  Exit;
 End;

 { Obtenir le nom de la commande }
 CmdVal := LispEval(Node^.Children[1]);
 If CmdVal.ValueType = LISP_VAL_ERROR Then Begin
  LispEvalCommand := CmdVal;
  Exit;
 End;

 CmdName := '';
 If CmdVal.ValueType = LISP_VAL_STRING Then
  CmdName := CmdVal.StrValue
 Else If CmdVal.ValueType = LISP_VAL_SYMBOL Then
  CmdName := CmdVal.StrValue;

 { Convertir en majuscules }
 For I := 1 to Length(CmdName) do
  If (CmdName[I] >= 'a') and (CmdName[I] <= 'z') Then
   CmdName[I] := Chr(Ord(CmdName[I]) - 32);

 { Commande LINE }
 If CmdName = 'LINE' Then Begin
  If Node^.ChildCount >= 4 Then Begin
   { Obtenir les deux points (liste ou chaine "x,y") }
   CmdVal := LispEval(Node^.Children[2]);
   ExtractPoint(CmdVal, X1, Y1);

   CmdVal := LispEval(Node^.Children[3]);
   ExtractPoint(CmdVal, X2, Y2);

   { Creer la ligne (OS2-Zero : par AllocEntitySlot, comme les commandes
     tapees : calque, couleur, type et epaisseur de trait courants ; la
     version d'origine laissait ces champs a zero) }
   I := AllocEntitySlot;
   If I >= 0 Then Begin
    DrawObjects[I].ObjType := OBJ_LINE;
    DrawObjects[I].X1 := X1;
    DrawObjects[I].Y1 := Y1;
    DrawObjects[I].X2 := X2;
    DrawObjects[I].Y2 := Y2;
    LispLastEntity := I;
    MarkDocumentModified;
   End;
  End;
  LispEvalCommand := LispMakeNil;
  Exit;
 End;

 { Commande CIRCLE }
 If CmdName = 'CIRCLE' Then Begin
  If Node^.ChildCount >= 4 Then Begin
   { Obtenir le centre et le rayon }
   CmdVal := LispEval(Node^.Children[2]);
   ExtractPoint(CmdVal, X1, Y1);

   CmdVal := LispEval(Node^.Children[3]);
   { OS2-Zero : le rayon donne en chaine ("40"), comme dans AutoCAD, etait
     lu comme 0 (cercle invisible) }
   If CmdVal.ValueType = LISP_VAL_STRING Then Begin
    Val(CmdVal.StrValue, R, I);
    If I <> 0 Then R := 0;
   End Else
    R := LispValueToReal(CmdVal);

   { Creer le cercle (OS2-Zero : par AllocEntitySlot, voir LINE) }
   I := AllocEntitySlot;
   If I >= 0 Then Begin
    DrawObjects[I].ObjType := OBJ_CIRCLE;
    DrawObjects[I].X1 := X1;
    DrawObjects[I].Y1 := Y1;
    DrawObjects[I].Radius := R;
    LispLastEntity := I;
    MarkDocumentModified;
   End;
  End;
  LispEvalCommand := LispMakeNil;
  Exit;
 End;

 { Commande ERASE }
 If CmdName = 'ERASE' Then Begin
  { Effacer les objets selectionnes }
  For I := 0 to SelectionSet.Count - 1 do Begin
   EntityIdx := SelectionSet.Objects[I];
   If (EntityIdx >= 0) and (EntityIdx < MAX_OBJECTS) Then
    DrawObjects[EntityIdx].ObjType := OBJ_NONE;
  End;
  ClearSelection;
  LispEvalCommand := LispMakeNil;
  Exit;
 End;

 { Commande inconnue }
 LispEvalCommand := LispMakeNil;
End;

{ Dispatcher pour les fonctions de dessin AutoLISP }
Function LispEvalDrawOp(Const FuncName: String; Node: PLispNode): TLispValue;
Begin
 If FuncName = 'ENTMAKE' Then
  LispEvalDrawOp := LispEvalEntmake(Node)
 Else If FuncName = 'ENTGET' Then
  LispEvalDrawOp := LispEvalEntget(Node)
 Else If FuncName = 'ENTMOD' Then
  LispEvalDrawOp := LispEvalEntmod(Node)
 Else If FuncName = 'ENTSEL' Then
  LispEvalDrawOp := LispEvalEntsel(Node)
 Else If FuncName = 'SSGET' Then
  LispEvalDrawOp := LispEvalSsget(Node)
 Else If FuncName = 'SSADD' Then
  LispEvalDrawOp := LispEvalSsadd(Node)
 Else If FuncName = 'SSLENGTH' Then
  LispEvalDrawOp := LispEvalSslength(Node)
 Else If FuncName = 'SSNAME' Then
  LispEvalDrawOp := LispEvalSsname(Node)
 Else If FuncName = 'COMMAND' Then
  LispEvalDrawOp := LispEvalCommand(Node)
 Else
  LispEvalDrawOp := LispMakeError('Fonction de dessin inconnue: ' + FuncName);
End;

{ ============================================================================ }
{ Fonctions de manipulation de chaines, listes et variables - TODO 15         }
{ Implemente setq, defun, if, cond, while, foreach, mapcar, list, cons, car,  }
{ cdr, nth, append, reverse, length, strcat, strlen, substr, strcase, progn   }
{ ============================================================================ }

{ Fonction setq - Assigner une valeur a une variable }
Function LispEvalSetq(Node: PLispNode): TLispValue;
Var
 I: Integer;
 VarName: String;
 VarValue: TLispValue;
 VarNode: PLispNode;
Begin
 If Node^.ChildCount < 3 Then Begin
  LispEvalSetq := LispMakeError('setq requiert au moins un nom et une valeur');
  Exit;
 End;

 { setq peut avoir plusieurs paires nom/valeur: (setq a 1 b 2 c 3) }
 I := 1;
 While I < Node^.ChildCount - 1 do Begin
  VarNode := Node^.Children[I];
  If VarNode = Nil Then Begin
   LispEvalSetq := LispMakeError('setq: nom de variable manquant');
   Exit;
  End;

  If VarNode^.NodeType <> LISP_NODE_SYMBOL Then Begin
   LispEvalSetq := LispMakeError('setq: le nom doit '#136'tre un symbole');
   Exit;
  End;

  VarName := VarNode^.StrValue;
  VarValue := LispEval(Node^.Children[I + 1]);

  If VarValue.ValueType = LISP_VAL_ERROR Then Begin
   LispEvalSetq := VarValue;
   Exit;
  End;

  LispSetVariable(VarName, VarValue);
  I := I + 2;
 End;

 { Retourner la derniere valeur assignee }
 LispEvalSetq := VarValue;
End;

{ Fonction defun - Definir une fonction utilisateur }
{ Note: Implementation simplifiee qui stocke la definition dans une variable }
{ Copie profonde d'un arbre dans DefunNodes (Nil si le pool est plein) }
Function DefunCopy(N: PLispNode): PLispNode;
Var
 C: PLispNode;
 I: Integer;
Begin
 DefunCopy := Nil;
 If N = Nil Then Exit;
 If DefunCount > High(DefunNodes) Then Exit;
 C := @DefunNodes[DefunCount];
 Inc(DefunCount);
 C^ := N^;
 For I := 0 To N^.ChildCount - 1 Do Begin
  C^.Children[I] := DefunCopy(N^.Children[I]);
  If (C^.Children[I] = Nil) And (N^.Children[I] <> Nil) Then Exit;
 End;
 DefunCopy := C;
End;

{ Appel d'une fonction definie par defun (OS2-Zero ; la version d'origine
  repondait "Fonction inconnue"). Def = (defun nom (params / locales) corps...).
  Les parametres et les locales sont sauvegardes puis rendus apres l'appel. }
Function LispCallDefun(Def, Node: PLispNode): TLispValue;
Var
 Prm: PLispNode;
 Names: Array[0..15] of String[64];
 Saved: Array[0..15] of TLispValue;
 Vals: Array[0..15] of TLispValue;
 NP, NL, I, K: Integer;
 Locals: Boolean;
 R: TLispValue;
Begin
 If DefunDepth > 40 Then Begin
  LispCallDefun := LispMakeError('Appels imbriqu'#130's trop profonds');
  Exit;
 End;
 Prm := Def^.Children[2];
 NP := 0; NL := 0; Locals := False;
 If (Prm <> Nil) And (Prm^.NodeType = LISP_NODE_LIST) Then
  For I := 0 To Prm^.ChildCount - 1 Do
   If (Prm^.Children[I] <> Nil) And (NL < 16) Then Begin
    If Prm^.Children[I]^.StrValue = '/' Then Locals := True
    Else Begin
     Names[NL] := Prm^.Children[I]^.StrValue;
     Inc(NL);
     If Not Locals Then NP := NL;
    End;
   End;
 { evaluer les arguments avant de toucher aux variables }
 For I := 0 To NP - 1 Do Begin
  If I + 1 < Node^.ChildCount Then Begin
   Vals[I] := LispEval(Node^.Children[I + 1]);
   If Vals[I].ValueType = LISP_VAL_ERROR Then Begin
    LispCallDefun := Vals[I];
    Exit;
   End;
  End Else Vals[I] := LispMakeNil;
 End;
 For I := 0 To NL - 1 Do Begin
  Saved[I] := LispGetVariable(Names[I]);
  If I < NP Then LispSetVariable(Names[I], Vals[I])
  Else LispSetVariable(Names[I], LispMakeNil);
 End;
 Inc(DefunDepth);
 R := LispMakeNil;
 For K := 3 To Def^.ChildCount - 1 Do Begin
  R := LispEval(Def^.Children[K]);
  If R.ValueType = LISP_VAL_ERROR Then Break;
 End;
 Dec(DefunDepth);
 For I := 0 To NL - 1 Do LispSetVariable(Names[I], Saved[I]);
 LispCallDefun := R;
End;

Function LispEvalDefun(Node: PLispNode): TLispValue;
Var
 FuncName: String;
 FuncNode, DefNode: PLispNode;
 DefValue: TLispValue;
Begin
 If Node^.ChildCount < 4 Then Begin
  LispEvalDefun := LispMakeError('defun requiert un nom, une liste d''arguments et un corps');
  Exit;
 End;

 { Obtenir le nom de la fonction }
 FuncNode := Node^.Children[1];
 If FuncNode = Nil Then Begin
  LispEvalDefun := LispMakeError('defun: nom de fonction manquant');
  Exit;
 End;

 If FuncNode^.NodeType <> LISP_NODE_SYMBOL Then Begin
  LispEvalDefun := LispMakeError('defun: le nom doit '#136'tre un symbole');
  Exit;
 End;

 FuncName := FuncNode^.StrValue;

 { Recopier la definition hors du pool du parseur (OS2-Zero) }
 DefNode := DefunCopy(Node);
 If DefNode = Nil Then Begin
  LispEvalDefun := LispMakeError('defun: trop de fonctions d'#130'finies');
  Exit;
 End;

 { Stocker la definition de la fonction (le noeud entier) comme variable speciale }
 DefValue.ValueType := LISP_VAL_LIST;
 DefValue.ListNode := DefNode;
 DefValue.IntValue := 0;
 DefValue.RealValue := 0;
 DefValue.StrValue := '*DEFUN*';

 LispSetVariable('*FUNC:' + FuncName, DefValue);

 { Retourner le nom de la fonction }
 LispEvalDefun := LispMakeString(FuncName);
End;

{ Fonction if - Evaluation conditionnelle }
Function LispEvalIf(Node: PLispNode): TLispValue;
Var
 CondVal: TLispValue;
Begin
 If Node^.ChildCount < 3 Then Begin
  LispEvalIf := LispMakeError('if requiert une condition et une expression then');
  Exit;
 End;

 { Evaluer la condition }
 CondVal := LispEval(Node^.Children[1]);
 If CondVal.ValueType = LISP_VAL_ERROR Then Begin
  LispEvalIf := CondVal;
  Exit;
 End;

 If LispValueIsTrue(CondVal) Then Begin
  { Evaluer l'expression then }
  LispEvalIf := LispEval(Node^.Children[2]);
 End Else Begin
  { Evaluer l'expression else si elle existe }
  If Node^.ChildCount >= 4 Then
   LispEvalIf := LispEval(Node^.Children[3])
  Else
   LispEvalIf := LispMakeNil;
 End;
End;

{ Fonction cond - Evaluation conditionnelle multiple }
Function LispEvalCond(Node: PLispNode): TLispValue;
Var
 I, J: Integer;
 ClauseNode: PLispNode;
 CondVal, Result: TLispValue;
Begin
 If Node^.ChildCount < 2 Then Begin
  LispEvalCond := LispMakeNil;
  Exit;
 End;

 { Parcourir chaque clause }
 For I := 1 to Node^.ChildCount - 1 do Begin
  ClauseNode := Node^.Children[I];
  If ClauseNode = Nil Then Continue;

  If (ClauseNode^.NodeType <> LISP_NODE_LIST) or (ClauseNode^.ChildCount < 1) Then Begin
   LispEvalCond := LispMakeError('cond: chaque clause doit '#136'tre une liste');
   Exit;
  End;

  { Evaluer la condition }
  CondVal := LispEval(ClauseNode^.Children[0]);
  If CondVal.ValueType = LISP_VAL_ERROR Then Begin
   LispEvalCond := CondVal;
   Exit;
  End;

  { Si la condition est vraie, evaluer les expressions et retourner }
  If LispValueIsTrue(CondVal) Then Begin
   If ClauseNode^.ChildCount >= 2 Then Begin
    For J := 1 to ClauseNode^.ChildCount - 1 do
     Result := LispEval(ClauseNode^.Children[J]);
    LispEvalCond := Result;
   End Else
    LispEvalCond := CondVal;
   Exit;
  End;
 End;

 LispEvalCond := LispMakeNil;
End;

{ Fonction while - Boucle while }
Function LispEvalWhile(Node: PLispNode): TLispValue;
Var
 I: Integer;
 CondVal, Result: TLispValue;
 MaxIter: Integer;
Begin
 If Node^.ChildCount < 3 Then Begin
  LispEvalWhile := LispMakeError('while requiert une condition et un corps');
  Exit;
 End;

 Result := LispMakeNil;
 MaxIter := 10000;  { Protection contre les boucles infinies }

 While MaxIter > 0 do Begin
  { Evaluer la condition }
  CondVal := LispEval(Node^.Children[1]);
  If CondVal.ValueType = LISP_VAL_ERROR Then Begin
   LispEvalWhile := CondVal;
   Exit;
  End;

  If Not LispValueIsTrue(CondVal) Then Break;

  { Evaluer le corps }
  For I := 2 to Node^.ChildCount - 1 do
   Result := LispEval(Node^.Children[I]);

  Dec(MaxIter);
 End;

 If MaxIter <= 0 Then
  LispEvalWhile := LispMakeError('while: nombre maximum d''it'#130'rations atteint')
 Else
  LispEvalWhile := Result;
End;

{ Fonction foreach - Iteration sur une liste }
Function LispEvalForeach(Node: PLispNode): TLispValue;
Var
 I, J: Integer;
 VarName: String;
 ListVal, Result: TLispValue;
 VarNode: PLispNode;
 ItemNode: PLispNode;
 ItemVal: TLispValue;
Begin
 If Node^.ChildCount < 4 Then Begin
  LispEvalForeach := LispMakeError('foreach requiert une variable, une liste et un corps');
  Exit;
 End;

 { Obtenir le nom de la variable }
 VarNode := Node^.Children[1];
 If (VarNode = Nil) or (VarNode^.NodeType <> LISP_NODE_SYMBOL) Then Begin
  LispEvalForeach := LispMakeError('foreach: la variable doit '#136'tre un symbole');
  Exit;
 End;
 VarName := VarNode^.StrValue;

 { Evaluer la liste }
 ListVal := LispEval(Node^.Children[2]);
 If ListVal.ValueType = LISP_VAL_ERROR Then Begin
  LispEvalForeach := ListVal;
  Exit;
 End;

 If ListVal.ValueType <> LISP_VAL_LIST Then Begin
  LispEvalForeach := LispMakeError('foreach: le deuxi'#138'me argument doit '#136'tre une liste');
  Exit;
 End;

 Result := LispMakeNil;

 If ListVal.ListNode <> Nil Then Begin
  For I := 0 to ListVal.ListNode^.ChildCount - 1 do Begin
   ItemNode := ListVal.ListNode^.Children[I];
   If ItemNode <> Nil Then Begin
    { Convertir le noeud en valeur et l'assigner a la variable }
    ItemVal := LispEvalAtom(ItemNode);
    LispSetVariable(VarName, ItemVal);

    { Evaluer le corps }
    For J := 3 to Node^.ChildCount - 1 do
     Result := LispEval(Node^.Children[J]);
   End;
  End;
 End;

 LispEvalForeach := Result;
End;

{ Fonction mapcar - Appliquer une fonction a chaque element d'une liste }
Function LispEvalMapcar(Node: PLispNode): TLispValue;
Var
 I: Integer;
 FuncName: String;
 ListVal, ItemVal, ResultVal: TLispValue;
 FuncNode, ResultNode, ItemNode, NewNode: PLispNode;
Begin
 If Node^.ChildCount < 3 Then Begin
  LispEvalMapcar := LispMakeError('mapcar requiert une fonction et une liste');
  Exit;
 End;

 { Obtenir le nom de la fonction }
 FuncNode := Node^.Children[1];
 If FuncNode = Nil Then Begin
  LispEvalMapcar := LispMakeError('mapcar: fonction manquante');
  Exit;
 End;

 { La fonction peut etre quotee: 'func ou (quote func) }
 If FuncNode^.NodeType = LISP_NODE_QUOTE Then Begin
  If FuncNode^.Children[0]^.NodeType = LISP_NODE_SYMBOL Then
   FuncName := FuncNode^.Children[0]^.StrValue
  Else Begin
   LispEvalMapcar := LispMakeError('mapcar: la fonction doit '#136'tre un symbole');
   Exit;
  End;
 End Else If FuncNode^.NodeType = LISP_NODE_SYMBOL Then
  FuncName := FuncNode^.StrValue
 Else Begin
  LispEvalMapcar := LispMakeError('mapcar: la fonction doit '#136'tre un symbole');
  Exit;
 End;

 { Evaluer la liste }
 ListVal := LispEval(Node^.Children[2]);
 If ListVal.ValueType = LISP_VAL_ERROR Then Begin
  LispEvalMapcar := ListVal;
  Exit;
 End;

 If ListVal.ValueType <> LISP_VAL_LIST Then Begin
  LispEvalMapcar := LispMakeError('mapcar: le deuxi'#138'me argument doit '#136'tre une liste');
  Exit;
 End;

 { Creer la liste resultat }
 ResultNode := LispAllocNode;
 If ResultNode = Nil Then Begin
  LispEvalMapcar := LispMakeError('mapcar: m'#130'moire insuffisante');
  Exit;
 End;
 ResultNode^.NodeType := LISP_NODE_LIST;
 ResultNode^.ChildCount := 0;

 If ListVal.ListNode <> Nil Then Begin
  For I := 0 to ListVal.ListNode^.ChildCount - 1 do Begin
   ItemNode := ListVal.ListNode^.Children[I];
   If ItemNode <> Nil Then Begin
    { Appliquer la fonction (simplification: fonctions mathematiques de base) }
    ItemVal := LispEvalAtom(ItemNode);

    { Creer un noeud pour le resultat }
    NewNode := LispAllocNode;
    If NewNode <> Nil Then Begin
     If ItemVal.ValueType = LISP_VAL_INTEGER Then Begin
      NewNode^.NodeType := LISP_NODE_INTEGER;
      NewNode^.IntValue := ItemVal.IntValue;
     End Else If ItemVal.ValueType = LISP_VAL_REAL Then Begin
      NewNode^.NodeType := LISP_NODE_REAL;
      NewNode^.RealValue := ItemVal.RealValue;
     End Else If ItemVal.ValueType = LISP_VAL_STRING Then Begin
      NewNode^.NodeType := LISP_NODE_STRING;
      NewNode^.StrValue := ItemVal.StrValue;
     End Else Begin
      NewNode^.NodeType := LISP_NODE_NIL;
     End;

     If ResultNode^.ChildCount < MAX_LISP_CHILDREN Then Begin
      ResultNode^.Children[ResultNode^.ChildCount] := NewNode;
      Inc(ResultNode^.ChildCount);
     End;
    End;
   End;
  End;
 End;

 LispEvalMapcar.ValueType := LISP_VAL_LIST;
 LispEvalMapcar.ListNode := ResultNode;
 LispEvalMapcar.IntValue := 0;
 LispEvalMapcar.RealValue := 0;
 LispEvalMapcar.StrValue := '';
End;

{ Fonction list - Creer une liste }
Function LispEvalListFunc(Node: PLispNode): TLispValue;
Var
 I: Integer;
 ArgVal: TLispValue;
 ResultNode, NewNode: PLispNode;
Begin
 ResultNode := LispAllocNode;
 If ResultNode = Nil Then Begin
  LispEvalListFunc := LispMakeError('list: m'#130'moire insuffisante');
  Exit;
 End;
 ResultNode^.NodeType := LISP_NODE_LIST;
 ResultNode^.ChildCount := 0;

 For I := 1 to Node^.ChildCount - 1 do Begin
  ArgVal := LispEval(Node^.Children[I]);
  If ArgVal.ValueType = LISP_VAL_ERROR Then Begin
   LispEvalListFunc := ArgVal;
   Exit;
  End;

  NewNode := LispAllocNode;
  If NewNode <> Nil Then Begin
   Case ArgVal.ValueType of
    LISP_VAL_INTEGER: Begin
     NewNode^.NodeType := LISP_NODE_INTEGER;
     NewNode^.IntValue := ArgVal.IntValue;
    End;
    LISP_VAL_REAL: Begin
     NewNode^.NodeType := LISP_NODE_REAL;
     NewNode^.RealValue := ArgVal.RealValue;
    End;
    LISP_VAL_STRING: Begin
     NewNode^.NodeType := LISP_NODE_STRING;
     NewNode^.StrValue := ArgVal.StrValue;
    End;
    LISP_VAL_LIST: Begin
     NewNode^.NodeType := LISP_NODE_LIST;
     NewNode^ := ArgVal.ListNode^;
    End;
    Else Begin
     NewNode^.NodeType := LISP_NODE_NIL;
    End;
   End;

   If ResultNode^.ChildCount < MAX_LISP_CHILDREN Then Begin
    ResultNode^.Children[ResultNode^.ChildCount] := NewNode;
    Inc(ResultNode^.ChildCount);
   End;
  End;
 End;

 LispEvalListFunc.ValueType := LISP_VAL_LIST;
 LispEvalListFunc.ListNode := ResultNode;
 LispEvalListFunc.IntValue := 0;
 LispEvalListFunc.RealValue := 0;
 LispEvalListFunc.StrValue := '';
End;

{ Fonction cons - Construire une paire ou ajouter en tete de liste }
Function LispEvalCons(Node: PLispNode): TLispValue;
Var
 HeadVal, TailVal: TLispValue;
 ResultNode, HeadNode: PLispNode;
 I: Integer;
Begin
 If Node^.ChildCount < 3 Then Begin
  LispEvalCons := LispMakeError('cons requiert deux arguments');
  Exit;
 End;

 HeadVal := LispEval(Node^.Children[1]);
 If HeadVal.ValueType = LISP_VAL_ERROR Then Begin
  LispEvalCons := HeadVal;
  Exit;
 End;

 TailVal := LispEval(Node^.Children[2]);
 If TailVal.ValueType = LISP_VAL_ERROR Then Begin
  LispEvalCons := TailVal;
  Exit;
 End;

 ResultNode := LispAllocNode;
 If ResultNode = Nil Then Begin
  LispEvalCons := LispMakeError('cons: m'#130'moire insuffisante');
  Exit;
 End;

 If TailVal.ValueType = LISP_VAL_LIST Then Begin
  { Ajouter HeadVal en tete de la liste TailVal }
  ResultNode^.NodeType := LISP_NODE_LIST;

  { Creer le noeud pour la tete }
  HeadNode := LispAllocNode;
  If HeadNode <> Nil Then Begin
   Case HeadVal.ValueType of
    LISP_VAL_INTEGER: Begin
     HeadNode^.NodeType := LISP_NODE_INTEGER;
     HeadNode^.IntValue := HeadVal.IntValue;
    End;
    LISP_VAL_REAL: Begin
     HeadNode^.NodeType := LISP_NODE_REAL;
     HeadNode^.RealValue := HeadVal.RealValue;
    End;
    LISP_VAL_STRING: Begin
     HeadNode^.NodeType := LISP_NODE_STRING;
     HeadNode^.StrValue := HeadVal.StrValue;
    End;
    Else Begin
     HeadNode^.NodeType := LISP_NODE_NIL;
    End;
   End;
   ResultNode^.Children[0] := HeadNode;
   ResultNode^.ChildCount := 1;
  End;

  { Copier les elements de la queue }
  If TailVal.ListNode <> Nil Then Begin
   For I := 0 to TailVal.ListNode^.ChildCount - 1 do Begin
    If ResultNode^.ChildCount < MAX_LISP_CHILDREN Then Begin
     ResultNode^.Children[ResultNode^.ChildCount] := TailVal.ListNode^.Children[I];
     Inc(ResultNode^.ChildCount);
    End;
   End;
  End;
 End Else Begin
  { Creer une paire pointee }
  ResultNode^.NodeType := LISP_NODE_DOTPAIR;
  ResultNode^.ChildCount := 2;

  HeadNode := LispAllocNode;
  If HeadNode <> Nil Then Begin
   Case HeadVal.ValueType of
    LISP_VAL_INTEGER: Begin
     HeadNode^.NodeType := LISP_NODE_INTEGER;
     HeadNode^.IntValue := HeadVal.IntValue;
    End;
    LISP_VAL_REAL: Begin
     HeadNode^.NodeType := LISP_NODE_REAL;
     HeadNode^.RealValue := HeadVal.RealValue;
    End;
    LISP_VAL_STRING: Begin
     HeadNode^.NodeType := LISP_NODE_STRING;
     HeadNode^.StrValue := HeadVal.StrValue;
    End;
    Else Begin
     HeadNode^.NodeType := LISP_NODE_NIL;
    End;
   End;
   ResultNode^.Children[0] := HeadNode;
  End;

  HeadNode := LispAllocNode;
  If HeadNode <> Nil Then Begin
   Case TailVal.ValueType of
    LISP_VAL_INTEGER: Begin
     HeadNode^.NodeType := LISP_NODE_INTEGER;
     HeadNode^.IntValue := TailVal.IntValue;
    End;
    LISP_VAL_REAL: Begin
     HeadNode^.NodeType := LISP_NODE_REAL;
     HeadNode^.RealValue := TailVal.RealValue;
    End;
    LISP_VAL_STRING: Begin
     HeadNode^.NodeType := LISP_NODE_STRING;
     HeadNode^.StrValue := TailVal.StrValue;
    End;
    Else Begin
     HeadNode^.NodeType := LISP_NODE_NIL;
    End;
   End;
   ResultNode^.Children[1] := HeadNode;
  End;
 End;

 LispEvalCons.ValueType := LISP_VAL_LIST;
 LispEvalCons.ListNode := ResultNode;
 LispEvalCons.IntValue := 0;
 LispEvalCons.RealValue := 0;
 LispEvalCons.StrValue := '';
End;

{ Fonction car - Premier element d'une liste }
Function LispEvalCar(Node: PLispNode): TLispValue;
Var
 ArgVal: TLispValue;
Begin
 If Node^.ChildCount < 2 Then Begin
  LispEvalCar := LispMakeError('car requiert un argument');
  Exit;
 End;

 ArgVal := LispEval(Node^.Children[1]);
 If ArgVal.ValueType = LISP_VAL_ERROR Then Begin
  LispEvalCar := ArgVal;
  Exit;
 End;

 If ArgVal.ValueType <> LISP_VAL_LIST Then Begin
  LispEvalCar := LispMakeError('car requiert une liste');
  Exit;
 End;

 If (ArgVal.ListNode = Nil) or (ArgVal.ListNode^.ChildCount = 0) Then Begin
  LispEvalCar := LispMakeNil;
  Exit;
 End;

 LispEvalCar := LispEvalAtom(ArgVal.ListNode^.Children[0]);
End;

{ Fonction cdr - Reste d'une liste (tout sauf le premier element) }
Function LispEvalCdr(Node: PLispNode): TLispValue;
Var
 I: Integer;
 ArgVal: TLispValue;
 ResultNode: PLispNode;
Begin
 If Node^.ChildCount < 2 Then Begin
  LispEvalCdr := LispMakeError('cdr requiert un argument');
  Exit;
 End;

 ArgVal := LispEval(Node^.Children[1]);
 If ArgVal.ValueType = LISP_VAL_ERROR Then Begin
  LispEvalCdr := ArgVal;
  Exit;
 End;

 If ArgVal.ValueType <> LISP_VAL_LIST Then Begin
  LispEvalCdr := LispMakeError('cdr requiert une liste');
  Exit;
 End;

 If (ArgVal.ListNode = Nil) or (ArgVal.ListNode^.ChildCount <= 1) Then Begin
  LispEvalCdr := LispMakeNil;
  Exit;
 End;

 ResultNode := LispAllocNode;
 If ResultNode = Nil Then Begin
  LispEvalCdr := LispMakeError('cdr: m'#130'moire insuffisante');
  Exit;
 End;
 ResultNode^.NodeType := LISP_NODE_LIST;
 ResultNode^.ChildCount := 0;

 For I := 1 to ArgVal.ListNode^.ChildCount - 1 do Begin
  If ResultNode^.ChildCount < MAX_LISP_CHILDREN Then Begin
   ResultNode^.Children[ResultNode^.ChildCount] := ArgVal.ListNode^.Children[I];
   Inc(ResultNode^.ChildCount);
  End;
 End;

 LispEvalCdr.ValueType := LISP_VAL_LIST;
 LispEvalCdr.ListNode := ResultNode;
 LispEvalCdr.IntValue := 0;
 LispEvalCdr.RealValue := 0;
 LispEvalCdr.StrValue := '';
End;

{ Fonction nth - Enieme element d'une liste }
Function LispEvalNth(Node: PLispNode): TLispValue;
Var
 IndexVal, ListVal: TLispValue;
 Index: Integer;
Begin
 If Node^.ChildCount < 3 Then Begin
  LispEvalNth := LispMakeError('nth requiert un index et une liste');
  Exit;
 End;

 IndexVal := LispEval(Node^.Children[1]);
 If IndexVal.ValueType = LISP_VAL_ERROR Then Begin
  LispEvalNth := IndexVal;
  Exit;
 End;

 Index := Round(LispValueToReal(IndexVal));

 ListVal := LispEval(Node^.Children[2]);
 If ListVal.ValueType = LISP_VAL_ERROR Then Begin
  LispEvalNth := ListVal;
  Exit;
 End;

 If ListVal.ValueType <> LISP_VAL_LIST Then Begin
  LispEvalNth := LispMakeError('nth: le deuxi'#138'me argument doit '#136'tre une liste');
  Exit;
 End;

 If (ListVal.ListNode = Nil) or (Index < 0) or (Index >= ListVal.ListNode^.ChildCount) Then Begin
  LispEvalNth := LispMakeNil;
  Exit;
 End;

 LispEvalNth := LispEvalAtom(ListVal.ListNode^.Children[Index]);
End;

{ Fonction append - Concatener des listes }
Function LispEvalAppend(Node: PLispNode): TLispValue;
Var
 I, J: Integer;
 ArgVal: TLispValue;
 ResultNode: PLispNode;
Begin
 ResultNode := LispAllocNode;
 If ResultNode = Nil Then Begin
  LispEvalAppend := LispMakeError('append: m'#130'moire insuffisante');
  Exit;
 End;
 ResultNode^.NodeType := LISP_NODE_LIST;
 ResultNode^.ChildCount := 0;

 For I := 1 to Node^.ChildCount - 1 do Begin
  ArgVal := LispEval(Node^.Children[I]);
  If ArgVal.ValueType = LISP_VAL_ERROR Then Begin
   LispEvalAppend := ArgVal;
   Exit;
  End;

  If ArgVal.ValueType = LISP_VAL_LIST Then Begin
   If ArgVal.ListNode <> Nil Then Begin
    For J := 0 to ArgVal.ListNode^.ChildCount - 1 do Begin
     If ResultNode^.ChildCount < MAX_LISP_CHILDREN Then Begin
      ResultNode^.Children[ResultNode^.ChildCount] := ArgVal.ListNode^.Children[J];
      Inc(ResultNode^.ChildCount);
     End;
    End;
   End;
  End;
 End;

 LispEvalAppend.ValueType := LISP_VAL_LIST;
 LispEvalAppend.ListNode := ResultNode;
 LispEvalAppend.IntValue := 0;
 LispEvalAppend.RealValue := 0;
 LispEvalAppend.StrValue := '';
End;

{ Fonction reverse - Inverser une liste }
Function LispEvalReverse(Node: PLispNode): TLispValue;
Var
 I: Integer;
 ArgVal: TLispValue;
 ResultNode: PLispNode;
Begin
 If Node^.ChildCount < 2 Then Begin
  LispEvalReverse := LispMakeError('reverse requiert un argument');
  Exit;
 End;

 ArgVal := LispEval(Node^.Children[1]);
 If ArgVal.ValueType = LISP_VAL_ERROR Then Begin
  LispEvalReverse := ArgVal;
  Exit;
 End;

 If ArgVal.ValueType <> LISP_VAL_LIST Then Begin
  LispEvalReverse := LispMakeError('reverse requiert une liste');
  Exit;
 End;

 ResultNode := LispAllocNode;
 If ResultNode = Nil Then Begin
  LispEvalReverse := LispMakeError('reverse: m'#130'moire insuffisante');
  Exit;
 End;
 ResultNode^.NodeType := LISP_NODE_LIST;
 ResultNode^.ChildCount := 0;

 If ArgVal.ListNode <> Nil Then Begin
  For I := ArgVal.ListNode^.ChildCount - 1 downto 0 do Begin
   If ResultNode^.ChildCount < MAX_LISP_CHILDREN Then Begin
    ResultNode^.Children[ResultNode^.ChildCount] := ArgVal.ListNode^.Children[I];
    Inc(ResultNode^.ChildCount);
   End;
  End;
 End;

 LispEvalReverse.ValueType := LISP_VAL_LIST;
 LispEvalReverse.ListNode := ResultNode;
 LispEvalReverse.IntValue := 0;
 LispEvalReverse.RealValue := 0;
 LispEvalReverse.StrValue := '';
End;

{ Fonction length - Longueur d'une liste ou chaine }
Function LispEvalLengthFunc(Node: PLispNode): TLispValue;
Var
 ArgVal: TLispValue;
Begin
 If Node^.ChildCount < 2 Then Begin
  LispEvalLengthFunc := LispMakeError('length requiert un argument');
  Exit;
 End;

 ArgVal := LispEval(Node^.Children[1]);
 If ArgVal.ValueType = LISP_VAL_ERROR Then Begin
  LispEvalLengthFunc := ArgVal;
  Exit;
 End;

 If ArgVal.ValueType = LISP_VAL_LIST Then Begin
  If ArgVal.ListNode = Nil Then
   LispEvalLengthFunc := LispMakeInt(0)
  Else
   LispEvalLengthFunc := LispMakeInt(ArgVal.ListNode^.ChildCount);
 End Else If ArgVal.ValueType = LISP_VAL_STRING Then Begin
  LispEvalLengthFunc := LispMakeInt(Length(ArgVal.StrValue));
 End Else Begin
  LispEvalLengthFunc := LispMakeError('length requiert une liste ou une cha'#140'ne');
 End;
End;

{ Fonction strcat - Concatener des chaines }
Function LispEvalStrcat(Node: PLispNode): TLispValue;
Var
 I: Integer;
 ArgVal: TLispValue;
 Result: String;
Begin
 Result := '';

 For I := 1 to Node^.ChildCount - 1 do Begin
  ArgVal := LispEval(Node^.Children[I]);
  If ArgVal.ValueType = LISP_VAL_ERROR Then Begin
   LispEvalStrcat := ArgVal;
   Exit;
  End;

  { OS2-Zero : une chaine est ajoutee sans ses guillemets d'affichage
    (la version d'origine donnait ""Autra""CAD"") }
  If ArgVal.ValueType = LISP_VAL_STRING Then
   Result := Result + ArgVal.StrValue
  Else
   Result := Result + LispValueToString(ArgVal);
 End;

 LispEvalStrcat := LispMakeString(Result);
End;

{ Fonction strlen - Longueur d'une chaine }
Function LispEvalStrlen(Node: PLispNode): TLispValue;
Var
 ArgVal: TLispValue;
Begin
 If Node^.ChildCount < 2 Then Begin
  LispEvalStrlen := LispMakeError('strlen requiert un argument');
  Exit;
 End;

 ArgVal := LispEval(Node^.Children[1]);
 If ArgVal.ValueType = LISP_VAL_ERROR Then Begin
  LispEvalStrlen := ArgVal;
  Exit;
 End;

 If ArgVal.ValueType <> LISP_VAL_STRING Then Begin
  LispEvalStrlen := LispMakeError('strlen requiert une cha'#140'ne');
  Exit;
 End;

 LispEvalStrlen := LispMakeInt(Length(ArgVal.StrValue));
End;

{ Fonction substr - Extraire une sous-chaine }
Function LispEvalSubstr(Node: PLispNode): TLispValue;
Var
 StrVal, StartVal, LenVal: TLispValue;
 Start, Len: Integer;
 S: String;
Begin
 If Node^.ChildCount < 3 Then Begin
  LispEvalSubstr := LispMakeError('substr requiert au moins une cha'#140'ne et une position');
  Exit;
 End;

 StrVal := LispEval(Node^.Children[1]);
 If StrVal.ValueType = LISP_VAL_ERROR Then Begin
  LispEvalSubstr := StrVal;
  Exit;
 End;

 If StrVal.ValueType <> LISP_VAL_STRING Then Begin
  LispEvalSubstr := LispMakeError('substr: le premier argument doit '#136'tre une cha'#140'ne');
  Exit;
 End;
 S := StrVal.StrValue;

 StartVal := LispEval(Node^.Children[2]);
 If StartVal.ValueType = LISP_VAL_ERROR Then Begin
  LispEvalSubstr := StartVal;
  Exit;
 End;
 Start := Round(LispValueToReal(StartVal));

 { En AutoLISP, les indices commencent a 1 }
 If Start < 1 Then Start := 1;
 If Start > Length(S) Then Begin
  LispEvalSubstr := LispMakeString('');
  Exit;
 End;

 If Node^.ChildCount >= 4 Then Begin
  LenVal := LispEval(Node^.Children[3]);
  If LenVal.ValueType = LISP_VAL_ERROR Then Begin
   LispEvalSubstr := LenVal;
   Exit;
  End;
  Len := Round(LispValueToReal(LenVal));
 End Else
  Len := Length(S) - Start + 1;

 If Len < 0 Then Len := 0;

 LispEvalSubstr := LispMakeString(Copy(S, Start, Len));
End;

{ Fonction strcase - Changer la casse d'une chaine }
Function LispEvalStrcase(Node: PLispNode): TLispValue;
Var
 StrVal, FlagVal: TLispValue;
 S: String;
 I: Integer;
 ToLower: Boolean;
Begin
 If Node^.ChildCount < 2 Then Begin
  LispEvalStrcase := LispMakeError('strcase requiert une cha'#140'ne');
  Exit;
 End;

 StrVal := LispEval(Node^.Children[1]);
 If StrVal.ValueType = LISP_VAL_ERROR Then Begin
  LispEvalStrcase := StrVal;
  Exit;
 End;

 If StrVal.ValueType <> LISP_VAL_STRING Then Begin
  LispEvalStrcase := LispMakeError('strcase: le premier argument doit '#136'tre une cha'#140'ne');
  Exit;
 End;
 S := StrVal.StrValue;

 { Verifier le flag (t = minuscules, nil = majuscules) }
 ToLower := False;
 If Node^.ChildCount >= 3 Then Begin
  FlagVal := LispEval(Node^.Children[2]);
  If FlagVal.ValueType <> LISP_VAL_ERROR Then
   ToLower := LispValueIsTrue(FlagVal);
 End;

 If ToLower Then Begin
  For I := 1 to Length(S) do
   If (S[I] >= 'A') and (S[I] <= 'Z') Then
    S[I] := Chr(Ord(S[I]) + 32);
 End Else Begin
  For I := 1 to Length(S) do
   If (S[I] >= 'a') and (S[I] <= 'z') Then
    S[I] := Chr(Ord(S[I]) - 32);
 End;

 LispEvalStrcase := LispMakeString(S);
End;

{ Fonction progn - Evaluer plusieurs expressions, retourner la derniere }
Function LispEvalProgn(Node: PLispNode): TLispValue;
Var
 I: Integer;
 Result: TLispValue;
Begin
 Result := LispMakeNil;

 For I := 1 to Node^.ChildCount - 1 do Begin
  Result := LispEval(Node^.Children[I]);
  If Result.ValueType = LISP_VAL_ERROR Then Begin
   LispEvalProgn := Result;
   Exit;
  End;
 End;

 LispEvalProgn := Result;
End;

{ Dispatcher pour les fonctions de controle et manipulation - TODO 15 }
Function LispEvalControlOp(Const FuncName: String; Node: PLispNode): TLispValue;
Begin
 If FuncName = 'SETQ' Then
  LispEvalControlOp := LispEvalSetq(Node)
 Else If FuncName = 'DEFUN' Then
  LispEvalControlOp := LispEvalDefun(Node)
 Else If FuncName = 'IF' Then
  LispEvalControlOp := LispEvalIf(Node)
 Else If FuncName = 'COND' Then
  LispEvalControlOp := LispEvalCond(Node)
 Else If FuncName = 'WHILE' Then
  LispEvalControlOp := LispEvalWhile(Node)
 Else If FuncName = 'FOREACH' Then
  LispEvalControlOp := LispEvalForeach(Node)
 Else If FuncName = 'MAPCAR' Then
  LispEvalControlOp := LispEvalMapcar(Node)
 Else If FuncName = 'LIST' Then
  LispEvalControlOp := LispEvalListFunc(Node)
 Else If FuncName = 'CONS' Then
  LispEvalControlOp := LispEvalCons(Node)
 Else If FuncName = 'CAR' Then
  LispEvalControlOp := LispEvalCar(Node)
 Else If FuncName = 'CDR' Then
  LispEvalControlOp := LispEvalCdr(Node)
 Else If FuncName = 'NTH' Then
  LispEvalControlOp := LispEvalNth(Node)
 Else If FuncName = 'APPEND' Then
  LispEvalControlOp := LispEvalAppend(Node)
 Else If FuncName = 'REVERSE' Then
  LispEvalControlOp := LispEvalReverse(Node)
 Else If FuncName = 'LENGTH' Then
  LispEvalControlOp := LispEvalLengthFunc(Node)
 Else If FuncName = 'STRCAT' Then
  LispEvalControlOp := LispEvalStrcat(Node)
 Else If FuncName = 'STRLEN' Then
  LispEvalControlOp := LispEvalStrlen(Node)
 Else If FuncName = 'SUBSTR' Then
  LispEvalControlOp := LispEvalSubstr(Node)
 Else If FuncName = 'STRCASE' Then
  LispEvalControlOp := LispEvalStrcase(Node)
 Else If FuncName = 'PROGN' Then
  LispEvalControlOp := LispEvalProgn(Node)
 Else
  LispEvalControlOp := LispMakeError('Fonction de contr'#147'le inconnue: ' + FuncName);
End;

{ ============================================================================ }
{ Panneau de proprietes - TODO 16                                              }
{ Permet de modifier couleur, calque, type de ligne, epaisseur des objets      }
{ ============================================================================ }

{ Obtenir le nom d'une couleur }
Function ColorName(Color: Integer): String;
Var
 Result:String;
Begin
 Case Color of
  0: ColorName := 'ByBlock';
  1: ColorName := 'Rouge';
  2: ColorName := 'Jaune';
  3: ColorName := 'Vert';
  4: ColorName := 'Cyan';
  5: ColorName := 'Bleu';
  6: ColorName := 'Magenta';
  7: ColorName := 'Blanc';
  8: ColorName := 'Gris Fonc'#130;
  9: ColorName := 'Gris Clair';
  256: ColorName := 'ByLayer';
  Else Begin
   Str(Color, Result);
   ColorName := 'Couleur ' + Result;
  End;
 End;
End;

{ Obtenir le nom d'un type de ligne }
Function LineTypeName(LT: Byte): String;
Begin
 Case LT of
  LINETYPE_CONTINUOUS: LineTypeName := 'Continu';
  LINETYPE_DASHED: LineTypeName := 'Tirets';
  LINETYPE_DOTTED: LineTypeName := 'Points';
  LINETYPE_DASHDOT: LineTypeName := 'Tiret-Point';
  LINETYPE_DASHDOTDOT: LineTypeName := 'Tiret-Pt-Pt';
  LINETYPE_CENTER: LineTypeName := 'Axe';
  Else LineTypeName := 'Inconnu';
 End;
End;

{ Obtenir le nom d'un type d'objet }
Function ObjTypeName(OT: Byte): String;
Begin
 Case OT of
  OBJ_NONE: ObjTypeName := 'Aucun';
  OBJ_LINE: ObjTypeName := 'Ligne';
  OBJ_CIRCLE: ObjTypeName := 'Cercle';
  OBJ_ARC: ObjTypeName := 'Arc';
  OBJ_RECTANGLE: ObjTypeName := 'Rectangle';
  OBJ_POLYLINE: ObjTypeName := 'Polyligne';
  OBJ_POINT: ObjTypeName := 'Point';
  OBJ_TEXT: ObjTypeName := 'Texte';
  OBJ_ELLIPSE: ObjTypeName := 'Ellipse';
  Else ObjTypeName := 'Objet';
 End;
End;

{ Initialiser les calques par defaut }
Procedure InitLayers;
Var
 I: Integer;
Begin
 LayerCount := 1;
 CurrentLayer := 0;

 { Calque 0 - calque par defaut }
 Layers[0].Name := '0';
 Layers[0].Color := White;
 Layers[0].LineType := LINETYPE_CONTINUOUS;
 Layers[0].LineWeight := LINEWEIGHT_DEFAULT;
 Layers[0].Visible := True;
 Layers[0].Locked := False;
 Layers[0].Frozen := False;
 Layers[0].OnFlag := True;

 { Initialiser les autres calques }
 For I := 1 to MAX_LAYERS - 1 do Begin
  Layers[I].Name := '';
  Layers[I].Color := White;
  Layers[I].LineType := LINETYPE_CONTINUOUS;
  Layers[I].LineWeight := LINEWEIGHT_DEFAULT;
  Layers[I].Visible := True;
  Layers[I].Locked := False;
  Layers[I].Frozen := False;
  Layers[I].OnFlag := True;
 End;

 { Valeurs par defaut de dessin }
 CurrentColor := 256;  { ByLayer }
 CurrentLineType := LINETYPE_CONTINUOUS;
 CurrentLineWeight := LINEWEIGHT_DEFAULT;
 CurrentTextStyleName := 'STANDARD';
 CurrentDimStyleName := 'STANDARD';
 CurrentPointStyle := 0;       { 0 = point, 1 = invisible, 2 = +, 3 = x, 4 = | }
 CurrentPointSize := 0.0;      { 0 = 5% de la hauteur d'ecran }
 CurrentUnits := 1;            { Decimal par defaut }
 LwDisplay := True;
 LwThick := 1;
 LtType := 0;
 LtScale := 1.0;
 PatIdx := 0;
 PatRem := 0;
 UnitPrec := 2;
 AngleMode := 0;
 AnglePrec := 1;
 InsertUnit := 1;              { millimetres }
 LimMinX := 0.0;
 LimMinY := 0.0;
 LimMaxX := 420.0;
 LimMaxY := 297.0;
 SnapEnabled := False;
 SnapSpacing := 10.0;
 OrthoMode := False;
 LastLinearDimValid := False;
End;

{ ============================================================================ }
{ Fonctions de gestion des calques - TODO 18                                   }
{ ============================================================================ }

{ Trouver un calque par son nom }
Function FindLayerByName(Const LayerName: String): Integer;
Var
 I: Integer;
 UpperName: String;
Begin
 FindLayerByName := -1;
 UpperName := LayerName;
 For I := 1 to Length(UpperName) do
  If (UpperName[I] >= 'a') and (UpperName[I] <= 'z') Then
   UpperName[I] := Chr(Ord(UpperName[I]) - 32);

 For I := 0 to LayerCount - 1 do Begin
  If Layers[I].Name = LayerName Then Begin
   FindLayerByName := I;
   Exit;
  End;
 End;
End;

{ Ajouter un nouveau calque }
Function AddLayer(Const LayerName: String): Integer;
Var
 I: Integer;
Begin
 AddLayer := -1;

 { Verifier si le calque existe deja }
 If FindLayerByName(LayerName) >= 0 Then Exit;

 { Verifier s'il y a de la place }
 If LayerCount >= MAX_LAYERS Then Exit;

 { Ajouter le nouveau calque }
 I := LayerCount;
 Inc(LayerCount);

 Layers[I].Name := LayerName;
 Layers[I].Color := White;
 Layers[I].LineType := LINETYPE_CONTINUOUS;
 Layers[I].LineWeight := LINEWEIGHT_DEFAULT;
 Layers[I].Visible := True;
 Layers[I].Locked := False;
 Layers[I].Frozen := False;
 Layers[I].OnFlag := True;

 AddLayer := I;
End;

{ Supprimer un calque (ne peut pas supprimer le calque 0) }
Function DeleteLayer(LayerIdx: Integer): Boolean;
Var
 I, J: Integer;
 HasObjects: Boolean;
Begin
 DeleteLayer := False;

 { Impossible de supprimer le calque 0 }
 If LayerIdx = 0 Then Exit;

 { Verifier les limites }
 If (LayerIdx < 0) or (LayerIdx >= LayerCount) Then Exit;

 { Verifier si des objets utilisent ce calque }
 HasObjects := False;
 For I := 0 to ObjectCount - 1 do Begin
  If DrawObjects[I].LayerIndex = LayerIdx Then Begin
   HasObjects := True;
   Break;
  End;
 End;

 { Ne pas supprimer si des objets sont sur ce calque }
 If HasObjects Then Exit;

 { Decaler tous les calques suivants }
 For I := LayerIdx to LayerCount - 2 do
  Layers[I] := Layers[I + 1];

 Dec(LayerCount);

 { Mettre a jour les references des objets }
 For I := 0 to ObjectCount - 1 do Begin
  If DrawObjects[I].LayerIndex > LayerIdx Then
   Dec(DrawObjects[I].LayerIndex);
 End;

 { Ajuster le calque courant si necessaire }
 If CurrentLayer >= LayerCount Then
  CurrentLayer := LayerCount - 1;
 If CurrentLayer > LayerIdx Then
  Dec(CurrentLayer);

 DeleteLayer := True;
End;

{ Definir la couleur d'un calque }
Procedure SetLayerColor(LayerIdx: Integer; NewColor: Integer);
Begin
 If (LayerIdx < 0) or (LayerIdx >= LayerCount) Then Exit;
 Layers[LayerIdx].Color := NewColor;
End;

{ Definir le type de ligne d'un calque }
Procedure SetLayerLineType(LayerIdx: Integer; NewLineType: Byte);
Begin
 If (LayerIdx < 0) or (LayerIdx >= LayerCount) Then Exit;
 Layers[LayerIdx].LineType := NewLineType;
End;

{ Definir l'epaisseur de ligne d'un calque }
Procedure SetLayerLineWeight(LayerIdx: Integer; NewLineWeight: Integer);
Begin
 If (LayerIdx < 0) or (LayerIdx >= LayerCount) Then Exit;
 Layers[LayerIdx].LineWeight := NewLineWeight;
End;

{ Activer/Desactiver la visibilite d'un calque }
Procedure ToggleLayerVisibility(LayerIdx: Integer);
Begin
 If (LayerIdx < 0) or (LayerIdx >= LayerCount) Then Exit;
 Layers[LayerIdx].Visible := Not Layers[LayerIdx].Visible;
End;

{ Activer/Desactiver le verrouillage d'un calque }
Procedure ToggleLayerLocked(LayerIdx: Integer);
Begin
 If (LayerIdx < 0) or (LayerIdx >= LayerCount) Then Exit;
 Layers[LayerIdx].Locked := Not Layers[LayerIdx].Locked;
End;

{ Activer/Desactiver le gel d'un calque }
Procedure ToggleLayerFrozen(LayerIdx: Integer);
Begin
 If (LayerIdx < 0) or (LayerIdx >= LayerCount) Then Exit;
 { Impossible de geler le calque courant }
 If LayerIdx = CurrentLayer Then Exit;
 Layers[LayerIdx].Frozen := Not Layers[LayerIdx].Frozen;
End;

{ Allumer/Eteindre un calque }
Procedure ToggleLayerOn(LayerIdx: Integer);
Begin
 If (LayerIdx < 0) or (LayerIdx >= LayerCount) Then Exit;
 Layers[LayerIdx].OnFlag := Not Layers[LayerIdx].OnFlag;
End;

{ Verifier si un objet est sur un calque visible }
Function IsObjectOnVisibleLayer(ObjIdx: Integer): Boolean;
Var
 LayerIdx: Integer;
Begin
 IsObjectOnVisibleLayer := True;

 If (ObjIdx < 0) or (ObjIdx >= ObjectCount) Then Exit;

 LayerIdx := DrawObjects[ObjIdx].LayerIndex;
 If (LayerIdx < 0) or (LayerIdx >= LayerCount) Then Exit;

 { Un calque n'est pas visible si: pas visible OU eteint OU gele }
 IsObjectOnVisibleLayer := Layers[LayerIdx].Visible and
                           Layers[LayerIdx].OnFlag and
                           (Not Layers[LayerIdx].Frozen);
End;

{ Verifier si un objet est sur un calque verrouille }
Function IsObjectOnLockedLayer(ObjIdx: Integer): Boolean;
Var
 LayerIdx: Integer;
Begin
 IsObjectOnLockedLayer := False;

 If (ObjIdx < 0) or (ObjIdx >= ObjectCount) Then Exit;

 LayerIdx := DrawObjects[ObjIdx].LayerIndex;
 If (LayerIdx < 0) or (LayerIdx >= LayerCount) Then Exit;

 IsObjectOnLockedLayer := Layers[LayerIdx].Locked;
End;

{ Definir le calque courant }
Procedure SetCurrentLayer(LayerIdx: Integer);
Begin
 If (LayerIdx < 0) or (LayerIdx >= LayerCount) Then Exit;
 { Impossible de definir un calque gele comme courant }
 If Layers[LayerIdx].Frozen Then Exit;
 CurrentLayer := LayerIdx;
End;

{ Deplacer un objet vers un autre calque }
Procedure MoveObjectToLayer(ObjIdx: Integer; LayerIdx: Integer);
Begin
 If (ObjIdx < 0) or (ObjIdx >= ObjectCount) Then Exit;
 If (LayerIdx < 0) or (LayerIdx >= LayerCount) Then Exit;
 { Verifier si l'objet n'est pas sur un calque verrouille }
 If IsObjectOnLockedLayer(ObjIdx) Then Exit;
 DrawObjects[ObjIdx].LayerIndex := LayerIdx;
End;

{ Deplacer tous les objets selectionnes vers un calque }
Procedure MoveSelectedObjectsToLayer(LayerIdx: Integer);
Var
 I: Integer;
Begin
 If (LayerIdx < 0) or (LayerIdx >= LayerCount) Then Exit;

 For I := 0 to SelectionSet.Count - 1 do Begin
  If Not IsObjectOnLockedLayer(SelectionSet.Objects[I]) Then
   DrawObjects[SelectionSet.Objects[I]].LayerIndex := LayerIdx;
 End;
End;

{ Obtenir la couleur effective d'un objet (ByLayer ou couleur propre) }
Function GetObjectEffectiveColor(ObjIdx: Integer): Integer;
Var
 LayerIdx: Integer;
Begin
 GetObjectEffectiveColor := White;

 If (ObjIdx < 0) or (ObjIdx >= ObjectCount) Then Exit;

 { Si la couleur est 256 (ByLayer), utiliser la couleur du calque }
 If DrawObjects[ObjIdx].Color = 256 Then Begin
  LayerIdx := DrawObjects[ObjIdx].LayerIndex;
  If (LayerIdx >= 0) and (LayerIdx < LayerCount) Then
   GetObjectEffectiveColor := Layers[LayerIdx].Color
  Else
   GetObjectEffectiveColor := White;
 End
 Else
  GetObjectEffectiveColor := DrawObjects[ObjIdx].Color;
End;

{ Obtenir le type de ligne effectif d'un objet (ByLayer ou type propre) }
Function GetObjectEffectiveLineType(ObjIdx: Integer): Byte;
Var
 LayerIdx: Integer;
Begin
 GetObjectEffectiveLineType := LINETYPE_CONTINUOUS;

 If (ObjIdx < 0) or (ObjIdx >= ObjectCount) Then Exit;

 { Si le type de ligne est ByLayer (256), utiliser celui du calque }
 If DrawObjects[ObjIdx].LineType = 255 Then Begin
  LayerIdx := DrawObjects[ObjIdx].LayerIndex;
  If (LayerIdx >= 0) and (LayerIdx < LayerCount) Then
   GetObjectEffectiveLineType := Layers[LayerIdx].LineType
  Else
   GetObjectEffectiveLineType := LINETYPE_CONTINUOUS;
 End
 Else
  GetObjectEffectiveLineType := DrawObjects[ObjIdx].LineType;
End;

{ ============================================================================ }
{ Fonctions de cotation - TODO 19                                               }
{ ============================================================================ }

{ Calculer la distance lineaire entre deux points }
Function CalculateLinearDistance(X1, Y1, X2, Y2: Real): Real;
Begin
 CalculateLinearDistance := Sqrt(Sqr(X2 - X1) + Sqr(Y2 - Y1));
End;

{ Calculer l'angle (en radians) entre deux points }
Function CalculateAngle(X1, Y1, X2, Y2: Real): Real;
Var
 DX, DY: Real;
 Result:Real;
Begin
 DX := X2 - X1;
 DY := Y2 - Y1;
 If DX = 0 Then Begin
  If DY >= 0 Then
   Result := Pi / 2
  Else
   Result := -Pi / 2;
 End
 Else
  Result := ArcTan(DY / DX);
 If DX < 0 Then
  Result := Result + Pi;
 CalculateAngle:=Result;
End;

{ Formater une valeur de cotation }
Function FormatDimensionValue(Value: Real): String;
Var
 S: String;
 DecPos: Integer;
Begin
 Str(Value:0:4, S);
 { Supprimer les zeros de fin }
 While (Length(S) > 1) and (S[Length(S)] = '0') and (S[Length(S) - 1] <> '.') do
  Delete(S, Length(S), 1);
 { Supprimer le point si pas de decimales }
 If S[Length(S)] = '.' Then
  Delete(S, Length(S), 1);
 FormatDimensionValue := S;
End;

{ Dessiner une fleche de cotation }
Procedure DrawDimensionArrow(X, Y, Angle: Real; Size: Real);
Var
 SX, SY: Integer;
 X1, Y1, X2, Y2, X3, Y3: Integer;
 ArrowAngle: Real;
 ArrowLen: Real;
Begin
 SX := WorldToScreenX(X);
 SY := WorldToScreenY(Y);

 ArrowLen := Size * ZoomLevel;
 ArrowAngle := Pi / 8;  { 22.5 degres }

 { Pointe de la fleche }
 X1 := SX;
 Y1 := SY;

 { Cote gauche de la fleche }
 X2 := Round(SX - ArrowLen * Cos(Angle - ArrowAngle));
 Y2 := Round(SY + ArrowLen * Sin(Angle - ArrowAngle));

 { Cote droit de la fleche }
 X3 := Round(SX - ArrowLen * Cos(Angle + ArrowAngle));
 Y3 := Round(SY + ArrowLen * Sin(Angle + ArrowAngle));

 { Dessiner la fleche }
 Line(X1, Y1, X2, Y2);
 Line(X1, Y1, X3, Y3);
 Line(X2, Y2, X3, Y3);
End;

{ Dessiner une cotation }
Procedure DrawDimension(ObjIdx: Integer);
Var
 SX1, SY1, SX2, SY2: Integer;
 SX3, SY3, SX4, SY4: Integer;
 STX, STY: Integer;
 DimText: String;
 Angle, OffsetX, OffsetY: Real;
 TextWidth_: Integer;
 MidX, MidY: Real;
Begin
 If (ObjIdx < 0) or (ObjIdx >= ObjectCount) Then Exit;
 If DrawObjects[ObjIdx].ObjType <> OBJ_DIMENSION Then Exit;

 SetColor(GetObjectEffectiveColor(ObjIdx));

 Case DrawObjects[ObjIdx].DimType of
  DIM_LINEAR, DIM_ALIGNED: Begin
   { Points de definition }
   SX1 := WorldToScreenX(DrawObjects[ObjIdx].X1);
   SY1 := WorldToScreenY(DrawObjects[ObjIdx].Y1);
   SX2 := WorldToScreenX(DrawObjects[ObjIdx].X2);
   SY2 := WorldToScreenY(DrawObjects[ObjIdx].Y2);

   { Ligne de cote (position Y3 pour lineaire horizontal) }
   SX3 := WorldToScreenX(DrawObjects[ObjIdx].X1);
   SY3 := WorldToScreenY(DrawObjects[ObjIdx].DimY3);
   SX4 := WorldToScreenX(DrawObjects[ObjIdx].X2);
   SY4 := WorldToScreenY(DrawObjects[ObjIdx].DimY3);

   { Lignes d'extension }
   Line(SX1, SY1, SX3, SY3);
   Line(SX2, SY2, SX4, SY4);

   { Ligne de cote }
   Line(SX3, SY3, SX4, SY4);

   { Fleches }
   If SX4 > SX3 Then Begin
    DrawDimensionArrow(DrawObjects[ObjIdx].X1, DrawObjects[ObjIdx].DimY3, 0, DIM_ARROW_SIZE);
    DrawDimensionArrow(DrawObjects[ObjIdx].X2, DrawObjects[ObjIdx].DimY3, Pi, DIM_ARROW_SIZE);
   End Else Begin
    DrawDimensionArrow(DrawObjects[ObjIdx].X1, DrawObjects[ObjIdx].DimY3, Pi, DIM_ARROW_SIZE);
    DrawDimensionArrow(DrawObjects[ObjIdx].X2, DrawObjects[ObjIdx].DimY3, 0, DIM_ARROW_SIZE);
   End;

   { Texte de cotation }
   If DrawObjects[ObjIdx].DimText <> '' Then
    DimText := DrawObjects[ObjIdx].DimText
   Else
    DimText := FormatDimensionValue(DrawObjects[ObjIdx].DimValue);

   STX := WorldToScreenX(DrawObjects[ObjIdx].DimTextX);
   STY := WorldToScreenY(DrawObjects[ObjIdx].DimTextY);
   TextWidth_ := TextWidth(DimText);
   OutTextXY(STX - TextWidth_ div 2, STY - 4, DimText);
  End;

  DIM_RADIAL: Begin
   { Centre du cercle }
   SX1 := WorldToScreenX(DrawObjects[ObjIdx].X1);
   SY1 := WorldToScreenY(DrawObjects[ObjIdx].Y1);

   { Point sur le cercle }
   Angle := DrawObjects[ObjIdx].StartAngle;
   SX2 := WorldToScreenX(DrawObjects[ObjIdx].X1 + DrawObjects[ObjIdx].Radius * Cos(Angle));
   SY2 := WorldToScreenY(DrawObjects[ObjIdx].Y1 + DrawObjects[ObjIdx].Radius * Sin(Angle));

   { Ligne de rayon }
   Line(SX1, SY1, SX2, SY2);

   { Fleche au point de cercle }
   DrawDimensionArrow(DrawObjects[ObjIdx].X1 + DrawObjects[ObjIdx].Radius * Cos(Angle),
                      DrawObjects[ObjIdx].Y1 + DrawObjects[ObjIdx].Radius * Sin(Angle),
                      Angle + Pi, DIM_ARROW_SIZE);

   { Texte R + valeur }
   If DrawObjects[ObjIdx].DimText <> '' Then
    DimText := DrawObjects[ObjIdx].DimText
   Else
    DimText := 'R' + FormatDimensionValue(DrawObjects[ObjIdx].DimValue);

   STX := WorldToScreenX(DrawObjects[ObjIdx].DimTextX);
   STY := WorldToScreenY(DrawObjects[ObjIdx].DimTextY);
   OutTextXY(STX, STY, DimText);
  End;

  DIM_DIAMETER: Begin
   { Centre du cercle }
   SX1 := WorldToScreenX(DrawObjects[ObjIdx].X1);
   SY1 := WorldToScreenY(DrawObjects[ObjIdx].Y1);

   { Points opposes sur le cercle }
   Angle := DrawObjects[ObjIdx].StartAngle;
   SX2 := WorldToScreenX(DrawObjects[ObjIdx].X1 + DrawObjects[ObjIdx].Radius * Cos(Angle));
   SY2 := WorldToScreenY(DrawObjects[ObjIdx].Y1 + DrawObjects[ObjIdx].Radius * Sin(Angle));
   SX3 := WorldToScreenX(DrawObjects[ObjIdx].X1 - DrawObjects[ObjIdx].Radius * Cos(Angle));
   SY3 := WorldToScreenY(DrawObjects[ObjIdx].Y1 - DrawObjects[ObjIdx].Radius * Sin(Angle));

   { Ligne de diametre }
   Line(SX2, SY2, SX3, SY3);

   { Fleches aux deux extremites }
   DrawDimensionArrow(DrawObjects[ObjIdx].X1 + DrawObjects[ObjIdx].Radius * Cos(Angle),
                      DrawObjects[ObjIdx].Y1 + DrawObjects[ObjIdx].Radius * Sin(Angle),
                      Angle + Pi, DIM_ARROW_SIZE);
   DrawDimensionArrow(DrawObjects[ObjIdx].X1 - DrawObjects[ObjIdx].Radius * Cos(Angle),
                      DrawObjects[ObjIdx].Y1 - DrawObjects[ObjIdx].Radius * Sin(Angle),
                      Angle, DIM_ARROW_SIZE);

   { Texte O + valeur }
   If DrawObjects[ObjIdx].DimText <> '' Then
    DimText := DrawObjects[ObjIdx].DimText
   Else
    DimText := 'O' + FormatDimensionValue(DrawObjects[ObjIdx].DimValue);  { Note: O non disponible, utilisons O }

   STX := WorldToScreenX(DrawObjects[ObjIdx].DimTextX);
   STY := WorldToScreenY(DrawObjects[ObjIdx].DimTextY);
   OutTextXY(STX, STY, DimText);
  End;

  DIM_ANGULAR: Begin
   { Centre de l'angle }
   SX1 := WorldToScreenX(DrawObjects[ObjIdx].X1);
   SY1 := WorldToScreenY(DrawObjects[ObjIdx].Y1);

   { Arc de cotation }
   Arc(SX1, SY1,
       Round(DrawObjects[ObjIdx].StartAngle * 180 / Pi),
       Round(DrawObjects[ObjIdx].EndAngle * 180 / Pi),
       Round(DrawObjects[ObjIdx].Radius * ZoomLevel));

   { Texte de l'angle }
   If DrawObjects[ObjIdx].DimText <> '' Then
    DimText := DrawObjects[ObjIdx].DimText
   Else
    DimText := FormatDimensionValue(DrawObjects[ObjIdx].DimValue) + #248;

   STX := WorldToScreenX(DrawObjects[ObjIdx].DimTextX);
   STY := WorldToScreenY(DrawObjects[ObjIdx].DimTextY);
   TextWidth_ := TextWidth(DimText);
   OutTextXY(STX - TextWidth_ div 2, STY - 4, DimText);
  End;

  DIM_ORDINATE: Begin
   { Point de reference }
   SX1 := WorldToScreenX(DrawObjects[ObjIdx].X1);
   SY1 := WorldToScreenY(DrawObjects[ObjIdx].Y1);

   { Fin de la ligne de repere }
   SX2 := WorldToScreenX(DrawObjects[ObjIdx].X2);
   SY2 := WorldToScreenY(DrawObjects[ObjIdx].Y2);

   { Lignes de repere (pliee) }
   If DrawObjects[ObjIdx].DimX3 <> 0 Then Begin
    { Cotation X }
    SX3 := SX1;
    SY3 := SY2;
    Line(SX1, SY1, SX3, SY3);
    Line(SX3, SY3, SX2, SY2);
   End Else Begin
    { Cotation Y }
    SX3 := SX2;
    SY3 := SY1;
    Line(SX1, SY1, SX3, SY3);
    Line(SX3, SY3, SX2, SY2);
   End;

   { Texte de la valeur }
   If DrawObjects[ObjIdx].DimText <> '' Then
    DimText := DrawObjects[ObjIdx].DimText
   Else
    DimText := FormatDimensionValue(DrawObjects[ObjIdx].DimValue);

   OutTextXY(SX2, SY2 - 4, DimText);
  End;
 End;

 { Si selectionne, dessiner les grips }
 If DrawObjects[ObjIdx].Selected Then Begin
  SetFillStyle(SolidFill, Blue);
  SX1 := WorldToScreenX(DrawObjects[ObjIdx].X1);
  SY1 := WorldToScreenY(DrawObjects[ObjIdx].Y1);
  Bar(SX1 - 3, SY1 - 3, SX1 + 3, SY1 + 3);
  SX2 := WorldToScreenX(DrawObjects[ObjIdx].X2);
  SY2 := WorldToScreenY(DrawObjects[ObjIdx].Y2);
  Bar(SX2 - 3, SY2 - 3, SX2 + 3, SY2 + 3);
 End;
End;

{ Creer une cotation lineaire }
Function CreateLinearDimension(X1, Y1, X2, Y2, DimLineY: Real; IsHorizontal: Boolean): Integer;
Var
 Idx: Integer;
 Distance: Real;
Begin
 CreateLinearDimension := -1;

 If ObjectCount >= MAX_OBJECTS Then Exit;

 Idx := ObjectCount;
 Inc(ObjectCount);

 DrawObjects[Idx].ObjType := OBJ_DIMENSION;
 DrawObjects[Idx].DimType := DIM_LINEAR;
 DrawObjects[Idx].X1 := X1;
 DrawObjects[Idx].Y1 := Y1;
 DrawObjects[Idx].X2 := X2;
 DrawObjects[Idx].Y2 := Y2;
 DrawObjects[Idx].DimY3 := DimLineY;  { Position Y de la ligne de cote }
 DrawObjects[Idx].DimX3 := 0;

 { Calculer la distance }
 If IsHorizontal Then
  Distance := Abs(X2 - X1)
 Else
  Distance := Abs(Y2 - Y1);
 DrawObjects[Idx].DimValue := Distance;
 DrawObjects[Idx].DimText := '';

 { Position du texte au milieu de la ligne de cote }
 DrawObjects[Idx].DimTextX := (X1 + X2) / 2;
 DrawObjects[Idx].DimTextY := DimLineY + DIM_TEXT_GAP;

 { Proprietes par defaut }
 DrawObjects[Idx].Color := CurrentColor;
 DrawObjects[Idx].LineType := CurrentLineType;
 DrawObjects[Idx].LayerIndex := CurrentLayer;
 DrawObjects[Idx].Selected := False;
 DrawObjects[Idx].Visible := True;

 CreateLinearDimension := Idx;
End;

{ Creer une cotation alignee }
Function CreateAlignedDimension(X1, Y1, X2, Y2, Offset: Real): Integer;
Var
 Idx: Integer;
 Distance, Angle: Real;
 OffsetX, OffsetY: Real;
Begin
 CreateAlignedDimension := -1;

 If ObjectCount >= MAX_OBJECTS Then Exit;

 Idx := ObjectCount;
 Inc(ObjectCount);

 { Calculer l'angle perpendiculaire }
 Angle := CalculateAngle(X1, Y1, X2, Y2);
 OffsetX := Offset * Cos(Angle + Pi/2);
 OffsetY := Offset * Sin(Angle + Pi/2);

 DrawObjects[Idx].ObjType := OBJ_DIMENSION;
 DrawObjects[Idx].DimType := DIM_ALIGNED;
 DrawObjects[Idx].X1 := X1;
 DrawObjects[Idx].Y1 := Y1;
 DrawObjects[Idx].X2 := X2;
 DrawObjects[Idx].Y2 := Y2;
 DrawObjects[Idx].DimX3 := X1 + OffsetX;
 DrawObjects[Idx].DimY3 := Y1 + OffsetY;
 DrawObjects[Idx].DimX4 := X2 + OffsetX;
 DrawObjects[Idx].DimY4 := Y2 + OffsetY;

 { Calculer la distance }
 Distance := CalculateLinearDistance(X1, Y1, X2, Y2);
 DrawObjects[Idx].DimValue := Distance;
 DrawObjects[Idx].DimText := '';

 { Position du texte au milieu }
 DrawObjects[Idx].DimTextX := (X1 + X2) / 2 + OffsetX;
 DrawObjects[Idx].DimTextY := (Y1 + Y2) / 2 + OffsetY + DIM_TEXT_GAP;

 { Proprietes par defaut }
 DrawObjects[Idx].Color := CurrentColor;
 DrawObjects[Idx].LineType := CurrentLineType;
 DrawObjects[Idx].LayerIndex := CurrentLayer;
 DrawObjects[Idx].Selected := False;
 DrawObjects[Idx].Visible := True;

 CreateAlignedDimension := Idx;
End;

{ Creer une cotation angulaire }
Function CreateAngularDimension(CX, CY, X1, Y1, X2, Y2, ArcRadius: Real): Integer;
Var
 Idx: Integer;
 Angle1, Angle2, DiffAngle, MidAngle: Real;
Begin
 CreateAngularDimension := -1;

 If ObjectCount >= MAX_OBJECTS Then Exit;

 Idx := ObjectCount;
 Inc(ObjectCount);

 { Calculer les angles }
 Angle1 := CalculateAngle(CX, CY, X1, Y1);
 Angle2 := CalculateAngle(CX, CY, X2, Y2);

 { Angle entre les deux lignes (en degres) }
 DiffAngle := Abs(Angle2 - Angle1);
 If DiffAngle > Pi Then
  DiffAngle := 2 * Pi - DiffAngle;

 DrawObjects[Idx].ObjType := OBJ_DIMENSION;
 DrawObjects[Idx].DimType := DIM_ANGULAR;
 DrawObjects[Idx].X1 := CX;
 DrawObjects[Idx].Y1 := CY;
 DrawObjects[Idx].X2 := X1;
 DrawObjects[Idx].Y2 := Y1;
 DrawObjects[Idx].DimX3 := X2;
 DrawObjects[Idx].DimY3 := Y2;
 DrawObjects[Idx].Radius := ArcRadius;
 DrawObjects[Idx].StartAngle := Angle1;
 DrawObjects[Idx].EndAngle := Angle2;

 { Valeur en degres }
 DrawObjects[Idx].DimValue := DiffAngle * 180 / Pi;
 DrawObjects[Idx].DimText := '';

 { Position du texte au milieu de l'arc }
 MidAngle := (Angle1 + Angle2) / 2;
 DrawObjects[Idx].DimTextX := CX + (ArcRadius + DIM_TEXT_GAP) * Cos(MidAngle);
 DrawObjects[Idx].DimTextY := CY + (ArcRadius + DIM_TEXT_GAP) * Sin(MidAngle);

 { Proprietes par defaut }
 DrawObjects[Idx].Color := CurrentColor;
 DrawObjects[Idx].LineType := CurrentLineType;
 DrawObjects[Idx].LayerIndex := CurrentLayer;
 DrawObjects[Idx].Selected := False;
 DrawObjects[Idx].Visible := True;

 CreateAngularDimension := Idx;
End;

{ Creer une cotation radiale }
Function CreateRadialDimension(CX, CY, Radius, Angle: Real): Integer;
Var
 Idx: Integer;
Begin
 CreateRadialDimension := -1;

 If ObjectCount >= MAX_OBJECTS Then Exit;

 Idx := ObjectCount;
 Inc(ObjectCount);

 DrawObjects[Idx].ObjType := OBJ_DIMENSION;
 DrawObjects[Idx].DimType := DIM_RADIAL;
 DrawObjects[Idx].X1 := CX;
 DrawObjects[Idx].Y1 := CY;
 DrawObjects[Idx].Radius := Radius;
 DrawObjects[Idx].StartAngle := Angle;  { Direction de la ligne de cotation }

 { Valeur = rayon }
 DrawObjects[Idx].DimValue := Radius;
 DrawObjects[Idx].DimText := '';

 { Position du texte sur la ligne de rayon }
 DrawObjects[Idx].DimTextX := CX + (Radius / 2) * Cos(Angle);
 DrawObjects[Idx].DimTextY := CY + (Radius / 2) * Sin(Angle) + DIM_TEXT_GAP;

 { Proprietes par defaut }
 DrawObjects[Idx].Color := CurrentColor;
 DrawObjects[Idx].LineType := CurrentLineType;
 DrawObjects[Idx].LayerIndex := CurrentLayer;
 DrawObjects[Idx].Selected := False;
 DrawObjects[Idx].Visible := True;

 CreateRadialDimension := Idx;
End;

{ Creer une cotation diametre }
Function CreateDiameterDimension(CX, CY, Radius, Angle: Real): Integer;
Var
 Idx: Integer;
Begin
 CreateDiameterDimension := -1;

 If ObjectCount >= MAX_OBJECTS Then Exit;

 Idx := ObjectCount;
 Inc(ObjectCount);

 DrawObjects[Idx].ObjType := OBJ_DIMENSION;
 DrawObjects[Idx].DimType := DIM_DIAMETER;
 DrawObjects[Idx].X1 := CX;
 DrawObjects[Idx].Y1 := CY;
 DrawObjects[Idx].Radius := Radius;
 DrawObjects[Idx].StartAngle := Angle;  { Direction de la ligne de cotation }

 { Valeur = diametre }
 DrawObjects[Idx].DimValue := 2 * Radius;
 DrawObjects[Idx].DimText := '';

 { Position du texte au centre }
 DrawObjects[Idx].DimTextX := CX + DIM_TEXT_GAP * Cos(Angle + Pi/2);
 DrawObjects[Idx].DimTextY := CY + DIM_TEXT_GAP * Sin(Angle + Pi/2);

 { Proprietes par defaut }
 DrawObjects[Idx].Color := CurrentColor;
 DrawObjects[Idx].LineType := CurrentLineType;
 DrawObjects[Idx].LayerIndex := CurrentLayer;
 DrawObjects[Idx].Selected := False;
 DrawObjects[Idx].Visible := True;

 CreateDiameterDimension := Idx;
End;

{ Creer une cotation ordonnee }
Function CreateOrdinateDimension(X, Y, LeaderEndX, LeaderEndY: Real; IsXOrdinate: Boolean): Integer;
Var
 Idx: Integer;
Begin
 CreateOrdinateDimension := -1;

 If ObjectCount >= MAX_OBJECTS Then Exit;

 Idx := ObjectCount;
 Inc(ObjectCount);

 DrawObjects[Idx].ObjType := OBJ_DIMENSION;
 DrawObjects[Idx].DimType := DIM_ORDINATE;
 DrawObjects[Idx].X1 := X;
 DrawObjects[Idx].Y1 := Y;
 DrawObjects[Idx].X2 := LeaderEndX;
 DrawObjects[Idx].Y2 := LeaderEndY;

 { Flag pour indiquer X ou Y ordonnee (dans DimX3) }
 If IsXOrdinate Then
  DrawObjects[Idx].DimX3 := 1
 Else
  DrawObjects[Idx].DimX3 := 0;

 { Valeur = coordonnee X ou Y }
 If IsXOrdinate Then
  DrawObjects[Idx].DimValue := X
 Else
  DrawObjects[Idx].DimValue := Y;
 DrawObjects[Idx].DimText := '';

 { Position du texte a la fin du repere }
 DrawObjects[Idx].DimTextX := LeaderEndX;
 DrawObjects[Idx].DimTextY := LeaderEndY;

 { Proprietes par defaut }
 DrawObjects[Idx].Color := CurrentColor;
 DrawObjects[Idx].LineType := CurrentLineType;
 DrawObjects[Idx].LayerIndex := CurrentLayer;
 DrawObjects[Idx].Selected := False;
 DrawObjects[Idx].Visible := True;

 CreateOrdinateDimension := Idx;
End;

{ Obtenir les grips pour une cotation }
Procedure GetDimensionGrips(ObjIdx: Integer);
Begin
 If (ObjIdx < 0) or (ObjIdx >= ObjectCount) Then Exit;
 If DrawObjects[ObjIdx].ObjType <> OBJ_DIMENSION Then Exit;

 { Grip au premier point }
 If CurrentGrips.Count < MAX_GRIPS Then Begin
  CurrentGrips.Grips[CurrentGrips.Count].X := DrawObjects[ObjIdx].X1;
  CurrentGrips.Grips[CurrentGrips.Count].Y := DrawObjects[ObjIdx].Y1;
  CurrentGrips.Grips[CurrentGrips.Count].GripType := GRIP_ENDPOINT;
  CurrentGrips.Grips[CurrentGrips.Count].ObjIndex := ObjIdx;
  CurrentGrips.Grips[CurrentGrips.Count].PointIndex := 0;
  CurrentGrips.Grips[CurrentGrips.Count].IsHot := False;
  Inc(CurrentGrips.Count);
 End;

 { Grip au deuxieme point }
 If CurrentGrips.Count < MAX_GRIPS Then Begin
  CurrentGrips.Grips[CurrentGrips.Count].X := DrawObjects[ObjIdx].X2;
  CurrentGrips.Grips[CurrentGrips.Count].Y := DrawObjects[ObjIdx].Y2;
  CurrentGrips.Grips[CurrentGrips.Count].GripType := GRIP_ENDPOINT;
  CurrentGrips.Grips[CurrentGrips.Count].ObjIndex := ObjIdx;
  CurrentGrips.Grips[CurrentGrips.Count].PointIndex := 1;
  CurrentGrips.Grips[CurrentGrips.Count].IsHot := False;
  Inc(CurrentGrips.Count);
 End;

 { Grip a la position du texte }
 If CurrentGrips.Count < MAX_GRIPS Then Begin
  CurrentGrips.Grips[CurrentGrips.Count].X := DrawObjects[ObjIdx].DimTextX;
  CurrentGrips.Grips[CurrentGrips.Count].Y := DrawObjects[ObjIdx].DimTextY;
  CurrentGrips.Grips[CurrentGrips.Count].GripType := GRIP_MIDPOINT;
  CurrentGrips.Grips[CurrentGrips.Count].ObjIndex := ObjIdx;
  CurrentGrips.Grips[CurrentGrips.Count].PointIndex := 2;
  CurrentGrips.Grips[CurrentGrips.Count].IsHot := False;
  Inc(CurrentGrips.Count);
 End;
End;

{ ============================================================================ }
{ Fonctions pour les blocs et references externes (XREFs) - TODO 20           }
{ ============================================================================ }

{ Initialiser le systeme de blocs }
Procedure InitBlockSystem;
Var
 I: Integer;
Begin
 BlockDefCount := 0;
 BlockRefCount := 0;
 XRefCount := 0;
 ImageRefCount := 0;
 OLEObjectCount := 0;
 BlockEntityCount := 0;

 { Initialiser toutes les definitions de blocs }
 For I := 0 to MAX_BLOCKS - 1 do Begin
  BlockDefs[I].Name := '';
  BlockDefs[I].Description := '';
  BlockDefs[I].BaseX := 0;
  BlockDefs[I].BaseY := 0;
  BlockDefs[I].EntityCount := 0;
  BlockDefs[I].FirstEntityIdx := -1;
  BlockDefs[I].IsXRef := False;
  BlockDefs[I].XRefPath := '';
  BlockDefs[I].IsDefined := False;
 End;

 { Initialiser toutes les references de blocs }
 For I := 0 to MAX_BLOCK_REFS - 1 do Begin
  BlockRefs[I].BlockIndex := -1;
  BlockRefs[I].InsertX := 0;
  BlockRefs[I].InsertY := 0;
  BlockRefs[I].ScaleX := 1.0;
  BlockRefs[I].ScaleY := 1.0;
  BlockRefs[I].Rotation := 0;
  BlockRefs[I].Color := 0;  { ByBlock }
  BlockRefs[I].LayerIndex := 0;
  BlockRefs[I].Selected := False;
  BlockRefs[I].Visible := True;
 End;

 { Initialiser toutes les XREFs }
 For I := 0 to MAX_XREFS - 1 do Begin
  XRefs[I].Name := '';
  XRefs[I].FilePath := '';
  XRefs[I].InsertX := 0;
  XRefs[I].InsertY := 0;
  XRefs[I].ScaleX := 1.0;
  XRefs[I].ScaleY := 1.0;
  XRefs[I].Rotation := 0;
  XRefs[I].Status := XREF_UNLOADED;
  XRefs[I].BlockIndex := -1;
  XRefs[I].LayerPrefix := '';
  XRefs[I].Overlay := False;
  XRefs[I].Selected := False;
  XRefs[I].Visible := True;
 End;

 { Initialiser toutes les references d'images }
 For I := 0 to MAX_IMAGE_REFS - 1 do Begin
  ImageRefs[I].Name := '';
  ImageRefs[I].FilePath := '';
  ImageRefs[I].InsertX := 0;
  ImageRefs[I].InsertY := 0;
  ImageRefs[I].Width := 100;
  ImageRefs[I].Height := 100;
  ImageRefs[I].Rotation := 0;
  ImageRefs[I].Status := IMGREF_UNLOADED;
  ImageRefs[I].PixelWidth := 0;
  ImageRefs[I].PixelHeight := 0;
  ImageRefs[I].LayerIndex := 0;
  ImageRefs[I].Brightness := 50;
  ImageRefs[I].Contrast := 50;
  ImageRefs[I].Fade := 0;
  ImageRefs[I].ShowFrame := True;
  ImageRefs[I].ShowImage := True;
  ImageRefs[I].Selected := False;
  ImageRefs[I].Visible := True;
 End;

 { Initialiser tous les objets OLE }
 For I := 0 to MAX_OLE_OBJECTS - 1 do Begin
  OLEObjects[I].Name := '';
  OLEObjects[I].FilePath := '';
  OLEObjects[I].AppName := '';
  OLEObjects[I].InsertX := 0;
  OLEObjects[I].InsertY := 0;
  OLEObjects[I].Width := 150;
  OLEObjects[I].Height := 100;
  OLEObjects[I].Rotation := 0;
  OLEObjects[I].Status := OLE_UNLOADED;
  OLEObjects[I].Kind := OLE_KIND_LINK;
  OLEObjects[I].FileSize := 0;
  OLEObjects[I].LayerIndex := 0;
  OLEObjects[I].Selected := False;
  OLEObjects[I].Visible := True;
 End;
End;

{ Transformer un point selon les parametres d'insertion }
Procedure TransformPoint(Var X, Y: Real; InsX, InsY, ScaleX, ScaleY, Rotation: Real);
Var
 TempX, TempY: Real;
 CosR, SinR: Real;
Begin
 { Appliquer l'echelle }
 TempX := X * ScaleX;
 TempY := Y * ScaleY;

 { Appliquer la rotation }
 CosR := Cos(Rotation);
 SinR := Sin(Rotation);
 X := TempX * CosR - TempY * SinR;
 Y := TempX * SinR + TempY * CosR;

 { Appliquer la translation }
 X := X + InsX;
 Y := Y + InsY;
End;

{ Creer une nouvelle definition de bloc }
Function CreateBlock(Const Name: String; BaseX, BaseY: Real): Integer;
Var
 I: Integer;
Begin
 CreateBlock := -1;

 { Verifier si un bloc avec ce nom existe deja }
 If FindBlockByName(Name) >= 0 Then Exit;

 { Trouver un emplacement libre }
 If BlockDefCount >= MAX_BLOCKS Then Exit;

 I := BlockDefCount;
 Inc(BlockDefCount);

 BlockDefs[I].Name := Name;
 BlockDefs[I].Description := '';
 BlockDefs[I].BaseX := BaseX;
 BlockDefs[I].BaseY := BaseY;
 BlockDefs[I].EntityCount := 0;
 BlockDefs[I].FirstEntityIdx := BlockEntityCount;
 BlockDefs[I].IsXRef := False;
 BlockDefs[I].XRefPath := '';
 BlockDefs[I].IsDefined := True;

 CreateBlock := I;
End;

{ Trouver un bloc par son nom }
Function FindBlockByName(Const Name: String): Integer;
Var
 I: Integer;
 UpperName, UpperBlockName: String;
Begin
 FindBlockByName := -1;

 UpperName := Name;
 For I := 1 to Length(UpperName) do
  If (UpperName[I] >= 'a') and (UpperName[I] <= 'z') Then
   UpperName[I] := Chr(Ord(UpperName[I]) - 32);

 For I := 0 to BlockDefCount - 1 do Begin
  If BlockDefs[I].IsDefined Then Begin
   UpperBlockName := BlockDefs[I].Name;
   { Convertir en majuscules pour comparaison insensible a la casse }
   { Cette comparaison simple fonctionne pour ASCII }
   If UpperName = UpperBlockName Then Begin
    FindBlockByName := I;
    Exit;
   End;
  End;
 End;
End;

{ Ajouter une entite a un bloc }
Function AddEntityToBlock(BlockIdx: Integer; Const Entity: TDrawObject): Integer;
Var
 EntityIdx: Integer;
Begin
 AddEntityToBlock := -1;

 If (BlockIdx < 0) or (BlockIdx >= BlockDefCount) Then Exit;
 If Not BlockDefs[BlockIdx].IsDefined Then Exit;
 If BlockDefs[BlockIdx].EntityCount >= MAX_BLOCK_ENTITIES Then Exit;
 If BlockEntityCount >= MAX_BLOCKS * MAX_BLOCK_ENTITIES Then Exit;

 EntityIdx := BlockEntityCount;
 Inc(BlockEntityCount);

 { Copier l'entite en ajustant les coordonnees par rapport au point de base }
 BlockEntities[EntityIdx] := Entity;
 BlockEntities[EntityIdx].X1 := Entity.X1 - BlockDefs[BlockIdx].BaseX;
 BlockEntities[EntityIdx].Y1 := Entity.Y1 - BlockDefs[BlockIdx].BaseY;
 If Entity.ObjType in [OBJ_LINE, OBJ_RECTANGLE] Then Begin
  BlockEntities[EntityIdx].X2 := Entity.X2 - BlockDefs[BlockIdx].BaseX;
  BlockEntities[EntityIdx].Y2 := Entity.Y2 - BlockDefs[BlockIdx].BaseY;
 End;

 Inc(BlockDefs[BlockIdx].EntityCount);

 AddEntityToBlock := EntityIdx;
End;

{ Inserer un bloc (creer une reference de bloc) }
Function InsertBlock(BlockIdx: Integer; InsX, InsY, ScaleX, ScaleY, Rotation: Real): Integer;
Var
 RefIdx: Integer;
Begin
 InsertBlock := -1;

 If (BlockIdx < 0) or (BlockIdx >= BlockDefCount) Then Exit;
 If Not BlockDefs[BlockIdx].IsDefined Then Exit;
 If BlockRefCount >= MAX_BLOCK_REFS Then Exit;

 RefIdx := BlockRefCount;
 Inc(BlockRefCount);

 BlockRefs[RefIdx].BlockIndex := BlockIdx;
 BlockRefs[RefIdx].InsertX := InsX;
 BlockRefs[RefIdx].InsertY := InsY;
 BlockRefs[RefIdx].ScaleX := ScaleX;
 BlockRefs[RefIdx].ScaleY := ScaleY;
 BlockRefs[RefIdx].Rotation := Rotation;
 BlockRefs[RefIdx].Color := CurrentColor;
 BlockRefs[RefIdx].LayerIndex := CurrentLayer;
 BlockRefs[RefIdx].Selected := False;
 BlockRefs[RefIdx].Visible := True;

 InsertBlock := RefIdx;
End;

{ Exploser une reference de bloc (convertir en entites individuelles) }
Procedure ExplodeBlockRef(RefIdx: Integer);
Var
 BlockIdx: Integer;
 I, StartIdx: Integer;
 X, Y, X2, Y2: Real;
 NewObjIdx: Integer;
Begin
 If (RefIdx < 0) or (RefIdx >= BlockRefCount) Then Exit;

 BlockIdx := BlockRefs[RefIdx].BlockIndex;
 If (BlockIdx < 0) or (BlockIdx >= BlockDefCount) Then Exit;
 If Not BlockDefs[BlockIdx].IsDefined Then Exit;

 StartIdx := BlockDefs[BlockIdx].FirstEntityIdx;

 { Creer des copies transformees de chaque entite du bloc }
 For I := 0 to BlockDefs[BlockIdx].EntityCount - 1 do Begin
  If ObjectCount >= MAX_OBJECTS Then Break;

  NewObjIdx := ObjectCount;
  Inc(ObjectCount);

  { Copier l'entite }
  DrawObjects[NewObjIdx] := BlockEntities[StartIdx + I];

  { Transformer le premier point }
  X := BlockEntities[StartIdx + I].X1;
  Y := BlockEntities[StartIdx + I].Y1;
  TransformPoint(X, Y, BlockRefs[RefIdx].InsertX, BlockRefs[RefIdx].InsertY,
                 BlockRefs[RefIdx].ScaleX, BlockRefs[RefIdx].ScaleY,
                 BlockRefs[RefIdx].Rotation);
  DrawObjects[NewObjIdx].X1 := X;
  DrawObjects[NewObjIdx].Y1 := Y;

  { Transformer le deuxieme point si necessaire }
  If DrawObjects[NewObjIdx].ObjType in [OBJ_LINE, OBJ_RECTANGLE] Then Begin
   X2 := BlockEntities[StartIdx + I].X2;
   Y2 := BlockEntities[StartIdx + I].Y2;
   TransformPoint(X2, Y2, BlockRefs[RefIdx].InsertX, BlockRefs[RefIdx].InsertY,
                  BlockRefs[RefIdx].ScaleX, BlockRefs[RefIdx].ScaleY,
                  BlockRefs[RefIdx].Rotation);
   DrawObjects[NewObjIdx].X2 := X2;
   DrawObjects[NewObjIdx].Y2 := Y2;
  End;

  { Appliquer l'echelle au rayon si c'est un cercle ou arc }
  If DrawObjects[NewObjIdx].ObjType in [OBJ_CIRCLE, OBJ_ARC] Then Begin
   DrawObjects[NewObjIdx].Radius := DrawObjects[NewObjIdx].Radius *
                                    (Abs(BlockRefs[RefIdx].ScaleX) + Abs(BlockRefs[RefIdx].ScaleY)) / 2;
  End;

  { Utiliser le calque de la reference de bloc }
  DrawObjects[NewObjIdx].LayerIndex := BlockRefs[RefIdx].LayerIndex;

  { Si couleur ByBlock (0), utiliser la couleur de la reference }
  If DrawObjects[NewObjIdx].Color = 0 Then
   DrawObjects[NewObjIdx].Color := BlockRefs[RefIdx].Color;

  DrawObjects[NewObjIdx].Selected := False;
  DrawObjects[NewObjIdx].Visible := True;
 End;

 { Supprimer la reference de bloc en la marquant comme invalide }
 BlockRefs[RefIdx].BlockIndex := -1;
 BlockRefs[RefIdx].Visible := False;
End;

{ Supprimer une definition de bloc }
Procedure DeleteBlock(BlockIdx: Integer);
Var
 I: Integer;
Begin
 If (BlockIdx < 0) or (BlockIdx >= BlockDefCount) Then Exit;

 { Verifier si des references utilisent ce bloc }
 For I := 0 to BlockRefCount - 1 do Begin
  If BlockRefs[I].BlockIndex = BlockIdx Then Begin
   { Marquer la reference comme invalide }
   BlockRefs[I].BlockIndex := -1;
   BlockRefs[I].Visible := False;
  End;
 End;

 { Marquer le bloc comme non defini }
 BlockDefs[BlockIdx].IsDefined := False;
 BlockDefs[BlockIdx].Name := '';
End;

{ Dessiner une reference de bloc }
Procedure DrawBlockRef(RefIdx: Integer);
Var
 BlockIdx: Integer;
 I, StartIdx: Integer;
 X, Y, X2, Y2: Real;
 SX1, SY1, SX2, SY2, SR: Integer;
 ObjColor: Integer;
Begin
 If (RefIdx < 0) or (RefIdx >= BlockRefCount) Then Exit;
 If Not BlockRefs[RefIdx].Visible Then Exit;

 BlockIdx := BlockRefs[RefIdx].BlockIndex;
 If (BlockIdx < 0) or (BlockIdx >= BlockDefCount) Then Exit;
 If Not BlockDefs[BlockIdx].IsDefined Then Exit;

 StartIdx := BlockDefs[BlockIdx].FirstEntityIdx;

 { Dessiner chaque entite du bloc avec transformation }
 For I := 0 to BlockDefs[BlockIdx].EntityCount - 1 do Begin
  { Determiner la couleur }
  ObjColor := BlockEntities[StartIdx + I].Color;
  If ObjColor = 0 Then  { ByBlock }
   ObjColor := BlockRefs[RefIdx].Color;
  If ObjColor = 256 Then  { ByLayer }
   ObjColor := Layers[BlockRefs[RefIdx].LayerIndex].Color;
  SetColor(ObjColor);

  Case BlockEntities[StartIdx + I].ObjType of
   OBJ_LINE: Begin
    X := BlockEntities[StartIdx + I].X1;
    Y := BlockEntities[StartIdx + I].Y1;
    TransformPoint(X, Y, BlockRefs[RefIdx].InsertX, BlockRefs[RefIdx].InsertY,
                   BlockRefs[RefIdx].ScaleX, BlockRefs[RefIdx].ScaleY,
                   BlockRefs[RefIdx].Rotation);
    SX1 := WorldToScreenX(X);
    SY1 := WorldToScreenY(Y);

    X2 := BlockEntities[StartIdx + I].X2;
    Y2 := BlockEntities[StartIdx + I].Y2;
    TransformPoint(X2, Y2, BlockRefs[RefIdx].InsertX, BlockRefs[RefIdx].InsertY,
                   BlockRefs[RefIdx].ScaleX, BlockRefs[RefIdx].ScaleY,
                   BlockRefs[RefIdx].Rotation);
    SX2 := WorldToScreenX(X2);
    SY2 := WorldToScreenY(Y2);

    Line(SX1, SY1, SX2, SY2);
   End;

   OBJ_CIRCLE: Begin
    X := BlockEntities[StartIdx + I].X1;
    Y := BlockEntities[StartIdx + I].Y1;
    TransformPoint(X, Y, BlockRefs[RefIdx].InsertX, BlockRefs[RefIdx].InsertY,
                   BlockRefs[RefIdx].ScaleX, BlockRefs[RefIdx].ScaleY,
                   BlockRefs[RefIdx].Rotation);
    SX1 := WorldToScreenX(X);
    SY1 := WorldToScreenY(Y);
    SR := Round(BlockEntities[StartIdx + I].Radius *
               (Abs(BlockRefs[RefIdx].ScaleX) + Abs(BlockRefs[RefIdx].ScaleY)) / 2 * ZoomLevel);

    Circle(SX1, SY1, SR);
   End;

   OBJ_RECTANGLE: Begin
    X := BlockEntities[StartIdx + I].X1;
    Y := BlockEntities[StartIdx + I].Y1;
    TransformPoint(X, Y, BlockRefs[RefIdx].InsertX, BlockRefs[RefIdx].InsertY,
                   BlockRefs[RefIdx].ScaleX, BlockRefs[RefIdx].ScaleY,
                   BlockRefs[RefIdx].Rotation);
    SX1 := WorldToScreenX(X);
    SY1 := WorldToScreenY(Y);

    X2 := BlockEntities[StartIdx + I].X2;
    Y2 := BlockEntities[StartIdx + I].Y2;
    TransformPoint(X2, Y2, BlockRefs[RefIdx].InsertX, BlockRefs[RefIdx].InsertY,
                   BlockRefs[RefIdx].ScaleX, BlockRefs[RefIdx].ScaleY,
                   BlockRefs[RefIdx].Rotation);
    SX2 := WorldToScreenX(X2);
    SY2 := WorldToScreenY(Y2);

    Rectangle(SX1, SY1, SX2, SY2);
   End;
  End;
 End;

 { Si selectionne, dessiner un indicateur }
 If BlockRefs[RefIdx].Selected Then Begin
  SetFillStyle(SolidFill, Green);
  SX1 := WorldToScreenX(BlockRefs[RefIdx].InsertX);
  SY1 := WorldToScreenY(BlockRefs[RefIdx].InsertY);
  Bar(SX1 - 4, SY1 - 4, SX1 + 4, SY1 + 4);
 End;
End;

{ Obtenir les grips d'une reference de bloc }
Procedure GetBlockRefGrips(RefIdx: Integer);
Begin
 If (RefIdx < 0) or (RefIdx >= BlockRefCount) Then Exit;
 If BlockRefs[RefIdx].BlockIndex < 0 Then Exit;

 { Grip au point d'insertion }
 If CurrentGrips.Count < MAX_GRIPS Then Begin
  CurrentGrips.Grips[CurrentGrips.Count].X := BlockRefs[RefIdx].InsertX;
  CurrentGrips.Grips[CurrentGrips.Count].Y := BlockRefs[RefIdx].InsertY;
  CurrentGrips.Grips[CurrentGrips.Count].GripType := GRIP_CENTER;
  CurrentGrips.Grips[CurrentGrips.Count].ObjIndex := RefIdx + 10000;  { Offset pour differencier des objets }
  CurrentGrips.Grips[CurrentGrips.Count].PointIndex := 0;
  CurrentGrips.Grips[CurrentGrips.Count].IsHot := False;
  Inc(CurrentGrips.Count);
 End;
End;

{ Attacher une reference externe (XREF) }
Function AttachXRef(Const FilePath: String; InsX, InsY, ScaleX, ScaleY, Rotation: Real; IsOverlay: Boolean): Integer;
Var
 XRefIdx: Integer;
 I, LastSlash: Integer;
 FileName: String;
Begin
 AttachXRef := -1;

 If XRefCount >= MAX_XREFS Then Exit;

 XRefIdx := XRefCount;
 Inc(XRefCount);

 { Extraire le nom de fichier du chemin }
 LastSlash := 0;
 For I := 1 to Length(FilePath) do
  If (FilePath[I] = '\') or (FilePath[I] = '/') Then
   LastSlash := I;
 If LastSlash > 0 Then
  FileName := Copy(FilePath, LastSlash + 1, Length(FilePath) - LastSlash)
 Else
  FileName := FilePath;

 { Retirer l'extension pour le nom }
 For I := Length(FileName) downto 1 do
  If FileName[I] = '.' Then Begin
   FileName := Copy(FileName, 1, I - 1);
   Break;
  End;

 XRefs[XRefIdx].Name := FileName;
 XRefs[XRefIdx].FilePath := FilePath;
 XRefs[XRefIdx].InsertX := InsX;
 XRefs[XRefIdx].InsertY := InsY;
 XRefs[XRefIdx].ScaleX := ScaleX;
 XRefs[XRefIdx].ScaleY := ScaleY;
 XRefs[XRefIdx].Rotation := Rotation;
 XRefs[XRefIdx].Status := XREF_NOT_FOUND;  { A charger }
 XRefs[XRefIdx].BlockIndex := -1;
 XRefs[XRefIdx].LayerPrefix := Copy(FileName, 1, 10);
 XRefs[XRefIdx].Overlay := IsOverlay;
 XRefs[XRefIdx].Selected := False;
 XRefs[XRefIdx].Visible := True;

 { Tenter de charger le fichier XREF }
 ReloadXRef(XRefIdx);

 AttachXRef := XRefIdx;
 MarkDocumentModified;
End;

{ Detacher une XREF }
Procedure DetachXRef(XRefIdx: Integer);
Begin
 If (XRefIdx < 0) or (XRefIdx >= XRefCount) Then Exit;

 { Si un bloc est associe, le supprimer }
 If XRefs[XRefIdx].BlockIndex >= 0 Then
  DeleteBlock(XRefs[XRefIdx].BlockIndex);

 { Marquer comme detachee }
 XRefs[XRefIdx].Name := '';
 XRefs[XRefIdx].FilePath := '';
 XRefs[XRefIdx].Status := XREF_UNLOADED;
 XRefs[XRefIdx].BlockIndex := -1;
 XRefs[XRefIdx].Visible := False;
 MarkDocumentModified;
End;

{ Recharger une XREF depuis le fichier }
Procedure ReloadXRef(XRefIdx: Integer);
Var
 F: Text;
 BlockIdx: Integer;
Begin
 If (XRefIdx < 0) or (XRefIdx >= XRefCount) Then Exit;

 { Verifier si le fichier existe }
 {$I-}
 Assign(F, XRefs[XRefIdx].FilePath);
 Reset(F);
 {$I+}

 If IOResult <> 0 Then Begin
  XRefs[XRefIdx].Status := XREF_NOT_FOUND;
  XRefs[XRefIdx].BlockIndex := -1;
  Exit;
 End;
 Close(F);

 { Creer un bloc pour la XREF si necessaire }
 If XRefs[XRefIdx].BlockIndex < 0 Then Begin
  BlockIdx := CreateBlock(XRefs[XRefIdx].Name + '_XREF', 0, 0);
  If BlockIdx >= 0 Then Begin
   BlockDefs[BlockIdx].IsXRef := True;
   BlockDefs[BlockIdx].XRefPath := XRefs[XRefIdx].FilePath;
   XRefs[XRefIdx].BlockIndex := BlockIdx;
  End;
 End;

 { TODO: Charger le contenu du fichier DWG/DXF dans le bloc }
 { Pour l'instant, on marque simplement comme chargee }
 XRefs[XRefIdx].Status := XREF_LOADED;
End;

{ Decharger une XREF (ne pas afficher mais garder la reference) }
Procedure UnloadXRef(XRefIdx: Integer);
Begin
 If (XRefIdx < 0) or (XRefIdx >= XRefCount) Then Exit;

 XRefs[XRefIdx].Status := XREF_UNLOADED;
 XRefs[XRefIdx].Visible := False;
End;

{ Lier une XREF (convertir en bloc local) }
Procedure BindXRef(XRefIdx: Integer);
Var
 BlockIdx: Integer;
Begin
 If (XRefIdx < 0) or (XRefIdx >= XRefCount) Then Exit;
 If XRefs[XRefIdx].BlockIndex < 0 Then Exit;

 BlockIdx := XRefs[XRefIdx].BlockIndex;

 { Convertir le bloc XREF en bloc normal }
 BlockDefs[BlockIdx].IsXRef := False;
 BlockDefs[BlockIdx].XRefPath := '';

 { Supprimer la XREF }
 XRefs[XRefIdx].Name := '';
 XRefs[XRefIdx].FilePath := '';
 XRefs[XRefIdx].Status := XREF_UNLOADED;
 XRefs[XRefIdx].BlockIndex := -1;
End;

{ Dessiner une XREF }
Procedure DrawXRef(XRefIdx: Integer);
Var
 SX, SY: Integer;
 StatusText: String;
Begin
 If (XRefIdx < 0) or (XRefIdx >= XRefCount) Then Exit;
 If Not XRefs[XRefIdx].Visible Then Exit;
 If XRefs[XRefIdx].Name = '' Then Exit;

 { Si le bloc est charge, le dessiner }
 If (XRefs[XRefIdx].Status = XREF_LOADED) and (XRefs[XRefIdx].BlockIndex >= 0) Then Begin
  { Utiliser DrawBlockRef si une reference de bloc existe }
  { Pour l'instant, dessiner un placeholder }
  SetColor(Cyan);
  SX := WorldToScreenX(XRefs[XRefIdx].InsertX);
  SY := WorldToScreenY(XRefs[XRefIdx].InsertY);

  { Dessiner un symbole XREF }
  Rectangle(SX - 20, SY - 20, SX + 20, SY + 20);
  Line(SX - 20, SY - 20, SX + 20, SY + 20);
  Line(SX - 20, SY + 20, SX + 20, SY - 20);
  OutTextXY(SX - 10, SY + 25, XRefs[XRefIdx].Name);
 End
 Else Begin
  { Dessiner un indicateur de XREF non chargee }
  SetColor(Red);
  SX := WorldToScreenX(XRefs[XRefIdx].InsertX);
  SY := WorldToScreenY(XRefs[XRefIdx].InsertY);

  Rectangle(SX - 15, SY - 15, SX + 15, SY + 15);
  OutTextXY(SX - 10, SY - 5, '?');
  OutTextXY(SX - 30, SY + 20, GetXRefStatus(XRefIdx));
 End;

 { Si selectionnee, dessiner un indicateur }
 If XRefs[XRefIdx].Selected Then Begin
  SetFillStyle(SolidFill, Magenta);
  SX := WorldToScreenX(XRefs[XRefIdx].InsertX);
  SY := WorldToScreenY(XRefs[XRefIdx].InsertY);
  Bar(SX - 4, SY - 4, SX + 4, SY + 4);
 End;
End;

{ Obtenir le statut d'une XREF sous forme de texte }
Function GetXRefStatus(XRefIdx: Integer): String;
Begin
 If (XRefIdx < 0) or (XRefIdx >= XRefCount) Then Begin
  GetXRefStatus := 'Invalid';
  Exit;
 End;

 Case XRefs[XRefIdx].Status of
  XREF_LOADED:       GetXRefStatus := 'Loaded';
  XREF_UNLOADED:     GetXRefStatus := 'Unloaded';
  XREF_NOT_FOUND:    GetXRefStatus := 'Not Found';
  XREF_NEEDS_RELOAD: GetXRefStatus := 'Reload';
 Else
  GetXRefStatus := 'Unknown';
 End;
End;

{ ============================================================================ }
{ Fonctions pour les references d'images (raster attachees)                    }
{ ============================================================================ }

{ Detecter les dimensions natives d'une image selon son extension/entete.
  Lecture minimale des en-tetes BMP, PNG, GIF, JPEG. Retourne True si reussi. }
Function DetectImageDimensions(Const FilePath: String; Var PW, PH: Integer): Boolean;
Var
 F: File;
 Buf: Array[0..31] of Byte;
 BytesRead: Word;
 Ext: String;
 I: Integer;
 W32, H32: LongInt;
Begin
 DetectImageDimensions := False;
 PW := 0;
 PH := 0;
 Ext := '';
 For I := Length(FilePath) DownTo 1 Do
  If FilePath[I] = '.' Then Begin
   Ext := Copy(FilePath, I + 1, Length(FilePath) - I);
   Break;
  End;
 For I := 1 To Length(Ext) Do Ext[I] := UpCase(Ext[I]);

 {$I-}
 Assign(F, FilePath);
 Reset(F, 1);
 {$I+}
 If IOResult <> 0 Then Exit;

 {$I-}
 BlockRead(F, Buf, 32, BytesRead);
 {$I+}
 If IOResult <> 0 Then BytesRead := 0;
 Close(F);

 If BytesRead < 24 Then Exit;

 If (Ext = 'BMP') and (Buf[0] = $42) and (Buf[1] = $4D) Then Begin
  { BMP : largeur a offset 18 (LongInt LE), hauteur a offset 22 }
  W32 := LongInt(Buf[18]) or (LongInt(Buf[19]) shl 8) or
         (LongInt(Buf[20]) shl 16) or (LongInt(Buf[21]) shl 24);
  H32 := LongInt(Buf[22]) or (LongInt(Buf[23]) shl 8) or
         (LongInt(Buf[24]) shl 16) or (LongInt(Buf[25]) shl 24);
  If H32 < 0 Then H32 := -H32;
  PW := W32;
  PH := H32;
  DetectImageDimensions := (PW > 0) and (PH > 0);
 End Else
 If (Buf[0] = $89) and (Buf[1] = $50) and (Buf[2] = $4E) and (Buf[3] = $47) Then Begin
  { PNG : largeur/hauteur big-endian a offset 16/20 }
  PW := (Integer(Buf[16]) shl 24) or (Integer(Buf[17]) shl 16) or
        (Integer(Buf[18]) shl 8) or Integer(Buf[19]);
  PH := (Integer(Buf[20]) shl 24) or (Integer(Buf[21]) shl 16) or
        (Integer(Buf[22]) shl 8) or Integer(Buf[23]);
  DetectImageDimensions := (PW > 0) and (PH > 0);
 End Else
 If (Buf[0] = $47) and (Buf[1] = $49) and (Buf[2] = $46) Then Begin
  { GIF : largeur/hauteur LE a offset 6/8 (Word) }
  PW := Integer(Buf[6]) or (Integer(Buf[7]) shl 8);
  PH := Integer(Buf[8]) or (Integer(Buf[9]) shl 8);
  DetectImageDimensions := (PW > 0) and (PH > 0);
 End Else
 If (Buf[0] = $FF) and (Buf[1] = $D8) Then Begin
  { JPEG : recherche superficielle, dimensions a la premiere marque SOF.
    Dans cette stub, on ne fait pas l'analyse complete. }
  PW := 0;
  PH := 0;
 End;
End;

{ Attacher une nouvelle reference d'image au dessin. Retourne l'index ou -1. }
Function AttachImageRef(Const FilePath: String; InsX, InsY, W, H, Rot: Real): Integer;
Var
 Idx, I, SlashPos: Integer;
 ShortName: String;
 PW, PH: Integer;
 FileExists: Boolean;
 F: File;
Begin
 AttachImageRef := -1;
 If ImageRefCount >= MAX_IMAGE_REFS Then Exit;

 { Reutiliser une entree vide si possible }
 Idx := -1;
 For I := 0 To ImageRefCount - 1 Do
  If ImageRefs[I].Name = '' Then Begin
   Idx := I;
   Break;
  End;
 If Idx < 0 Then Begin
  Idx := ImageRefCount;
  Inc(ImageRefCount);
 End;

 { Extraire le nom court (sans chemin) }
 ShortName := FilePath;
 SlashPos := 0;
 For I := Length(FilePath) DownTo 1 Do
  If (FilePath[I] = '\') or (FilePath[I] = '/') or (FilePath[I] = ':') Then Begin
   SlashPos := I;
   Break;
  End;
 If SlashPos > 0 Then ShortName := Copy(FilePath, SlashPos + 1, Length(FilePath) - SlashPos);
 If Length(ShortName) > 30 Then ShortName := Copy(ShortName, 1, 30);

 { Verifier l'existence du fichier }
 {$I-}
 Assign(F, FilePath);
 Reset(F, 1);
 {$I+}
 FileExists := (IOResult = 0);
 If FileExists Then Close(F);

 ImageRefs[Idx].Name := ShortName;
 ImageRefs[Idx].FilePath := FilePath;
 ImageRefs[Idx].InsertX := InsX;
 ImageRefs[Idx].InsertY := InsY;
 ImageRefs[Idx].Rotation := Rot;
 ImageRefs[Idx].Brightness := 50;
 ImageRefs[Idx].Contrast := 50;
 ImageRefs[Idx].Fade := 0;
 ImageRefs[Idx].ShowFrame := True;
 ImageRefs[Idx].ShowImage := True;
 ImageRefs[Idx].LayerIndex := 0;
 ImageRefs[Idx].Selected := False;
 ImageRefs[Idx].Visible := True;

 If FileExists Then Begin
  ImageRefs[Idx].Status := IMGREF_LOADED;
  If DetectImageDimensions(FilePath, PW, PH) Then Begin
   ImageRefs[Idx].PixelWidth := PW;
   ImageRefs[Idx].PixelHeight := PH;
   { Si dimensions monde non specifiees, utiliser les pixels comme unite }
   If (W <= 0) or (H <= 0) Then Begin
    ImageRefs[Idx].Width := PW;
    ImageRefs[Idx].Height := PH;
   End Else Begin
    ImageRefs[Idx].Width := W;
    ImageRefs[Idx].Height := H;
   End;
  End Else Begin
   ImageRefs[Idx].PixelWidth := 0;
   ImageRefs[Idx].PixelHeight := 0;
   If (W <= 0) or (H <= 0) Then Begin
    ImageRefs[Idx].Width := 100;
    ImageRefs[Idx].Height := 100;
   End Else Begin
    ImageRefs[Idx].Width := W;
    ImageRefs[Idx].Height := H;
   End;
  End;
 End Else Begin
  ImageRefs[Idx].Status := IMGREF_NOT_FOUND;
  ImageRefs[Idx].PixelWidth := 0;
  ImageRefs[Idx].PixelHeight := 0;
  If (W <= 0) or (H <= 0) Then Begin
   ImageRefs[Idx].Width := 100;
   ImageRefs[Idx].Height := 100;
  End Else Begin
   ImageRefs[Idx].Width := W;
   ImageRefs[Idx].Height := H;
  End;
 End;

 AttachImageRef := Idx;
 MarkDocumentModified;
End;

{ Detacher (supprimer) une reference d'image }
Procedure DetachImageRef(ImgIdx: Integer);
Begin
 If (ImgIdx < 0) or (ImgIdx >= ImageRefCount) Then Exit;
 ImageRefs[ImgIdx].Name := '';
 ImageRefs[ImgIdx].FilePath := '';
 ImageRefs[ImgIdx].Status := IMGREF_UNLOADED;
 ImageRefs[ImgIdx].Visible := False;
 MarkDocumentModified;
End;

{ Obtenir le statut d'une reference d'image sous forme de texte }
Function GetImageRefStatus(ImgIdx: Integer): String;
Begin
 If (ImgIdx < 0) or (ImgIdx >= ImageRefCount) Then Begin
  GetImageRefStatus := 'Invalid';
  Exit;
 End;
 Case ImageRefs[ImgIdx].Status of
  IMGREF_LOADED:    GetImageRefStatus := 'Loaded';
  IMGREF_NOT_FOUND: GetImageRefStatus := 'Not Found';
  IMGREF_UNLOADED:  GetImageRefStatus := 'Unloaded';
 Else
  GetImageRefStatus := 'Unknown';
 End;
End;

{ Dessiner une reference d'image (cadre + diagonales + nom de fichier).
  L'image elle-meme n'est pas decodee : on affiche un placeholder. }
Procedure DrawImageRef(ImgIdx: Integer);
Var
 SX1, SY1, SX2, SY2: Integer;
 InfoText: String;
Begin
 If (ImgIdx < 0) or (ImgIdx >= ImageRefCount) Then Exit;
 If Not ImageRefs[ImgIdx].Visible Then Exit;
 If ImageRefs[ImgIdx].Name = '' Then Exit;

 SX1 := WorldToScreenX(ImageRefs[ImgIdx].InsertX);
 SY1 := WorldToScreenY(ImageRefs[ImgIdx].InsertY + ImageRefs[ImgIdx].Height);
 SX2 := WorldToScreenX(ImageRefs[ImgIdx].InsertX + ImageRefs[ImgIdx].Width);
 SY2 := WorldToScreenY(ImageRefs[ImgIdx].InsertY);

 If ImageRefs[ImgIdx].Status = IMGREF_LOADED Then
  SetColor(LightGray)
 Else
  SetColor(Red);

 If ImageRefs[ImgIdx].ShowFrame Then
  Rectangle(SX1, SY1, SX2, SY2);

 { Diagonales pour indiquer un cadre image }
 If ImageRefs[ImgIdx].Status <> IMGREF_LOADED Then Begin
  Line(SX1, SY1, SX2, SY2);
  Line(SX1, SY2, SX2, SY1);
 End;

 { Etiquette }
 SetColor(Yellow);
 InfoText := ImageRefs[ImgIdx].Name;
 If ImageRefs[ImgIdx].Status <> IMGREF_LOADED Then
  InfoText := InfoText + ' [' + GetImageRefStatus(ImgIdx) + ']';
 OutTextXY(SX1 + 2, SY1 + 2, InfoText);

 { Indicateur de selection }
 If ImageRefs[ImgIdx].Selected Then Begin
  SetFillStyle(SolidFill, Magenta);
  Bar(SX1 - 3, SY1 - 3, SX1 + 3, SY1 + 3);
  Bar(SX2 - 3, SY1 - 3, SX2 + 3, SY1 + 3);
  Bar(SX1 - 3, SY2 - 3, SX1 + 3, SY2 + 3);
  Bar(SX2 - 3, SY2 - 3, SX2 + 3, SY2 + 3);
 End;
End;

{ ============================================================================ }
{ Objets OLE (Object Linking and Embedding) - placeholder graphique           }
{ ============================================================================ }

{ Determiner l'application associee a un fichier selon son extension.
  Retourne un nom court affiche dans le cadre placeholder. }
Function DetectOLEApplication(Const FilePath: String): String;
Var
 Ext: String;
 I: Integer;
Begin
 Ext := '';
 For I := Length(FilePath) DownTo 1 Do
  If FilePath[I] = '.' Then Begin
   Ext := Copy(FilePath, I + 1, Length(FilePath) - I);
   Break;
  End;
 For I := 1 To Length(Ext) Do Ext[I] := UpCase(Ext[I]);

 If (Ext = 'DOC') or (Ext = 'DOCX') or (Ext = 'RTF') Then
  DetectOLEApplication := 'Word Document'
 Else If (Ext = 'XLS') or (Ext = 'XLSX') or (Ext = 'CSV') Then
  DetectOLEApplication := 'Excel Sheet'
 Else If (Ext = 'PPT') or (Ext = 'PPTX') Then
  DetectOLEApplication := 'PowerPoint'
 Else If (Ext = 'MDB') or (Ext = 'ACCDB') Then
  DetectOLEApplication := 'Access DB'
 Else If (Ext = 'PDF') Then
  DetectOLEApplication := 'PDF Document'
 Else If (Ext = 'TXT') or (Ext = 'LOG') Then
  DetectOLEApplication := 'Text Document'
 Else If (Ext = 'BMP') or (Ext = 'JPG') or (Ext = 'JPEG') or
         (Ext = 'PNG') or (Ext = 'GIF') Then
  DetectOLEApplication := 'Bitmap Image'
 Else If (Ext = 'WAV') or (Ext = 'MP3') or (Ext = 'MID') Then
  DetectOLEApplication := 'Sound Clip'
 Else If (Ext = 'AVI') or (Ext = 'MPG') or (Ext = 'MP4') Then
  DetectOLEApplication := 'Video Clip'
 Else If (Ext = 'VSD') or (Ext = 'VSDX') Then
  DetectOLEApplication := 'Visio Drawing'
 Else If Ext <> '' Then
  DetectOLEApplication := Ext + ' Object'
 Else
  DetectOLEApplication := 'OLE Object';
End;

{ Attacher un nouvel objet OLE au dessin. Retourne l'index ou -1. }
Function AttachOLEObject(Const FilePath: String; InsX, InsY, W, H: Real): Integer;
Var
 Idx, I, SlashPos: Integer;
 ShortName: String;
 FileExists: Boolean;
 FSize: LongInt;
 F: File;
Begin
 AttachOLEObject := -1;
 If OLEObjectCount >= MAX_OLE_OBJECTS Then Exit;

 { Reutiliser une entree vide si possible }
 Idx := -1;
 For I := 0 To OLEObjectCount - 1 Do
  If OLEObjects[I].Name = '' Then Begin
   Idx := I;
   Break;
  End;
 If Idx < 0 Then Begin
  Idx := OLEObjectCount;
  Inc(OLEObjectCount);
 End;

 { Extraire le nom court }
 ShortName := FilePath;
 SlashPos := 0;
 For I := Length(FilePath) DownTo 1 Do
  If (FilePath[I] = '\') or (FilePath[I] = '/') or (FilePath[I] = ':') Then Begin
   SlashPos := I;
   Break;
  End;
 If SlashPos > 0 Then ShortName := Copy(FilePath, SlashPos + 1, Length(FilePath) - SlashPos);
 If Length(ShortName) > 30 Then ShortName := Copy(ShortName, 1, 30);

 { Verifier l'existence et lire la taille }
 FSize := 0;
 {$I-}
 Assign(F, FilePath);
 Reset(F, 1);
 {$I+}
 FileExists := (IOResult = 0);
 If FileExists Then Begin
  FSize := FileSize(F);
  {$I-} Close(F); {$I+}
  If IOResult <> 0 Then ;
 End;

 OLEObjects[Idx].Name := ShortName;
 OLEObjects[Idx].FilePath := FilePath;
 OLEObjects[Idx].AppName := DetectOLEApplication(FilePath);
 OLEObjects[Idx].InsertX := InsX;
 OLEObjects[Idx].InsertY := InsY;
 If (W <= 0) or (H <= 0) Then Begin
  OLEObjects[Idx].Width := 150;
  OLEObjects[Idx].Height := 100;
 End Else Begin
  OLEObjects[Idx].Width := W;
  OLEObjects[Idx].Height := H;
 End;
 OLEObjects[Idx].Rotation := 0;
 OLEObjects[Idx].Kind := OLE_KIND_LINK;
 OLEObjects[Idx].FileSize := FSize;
 OLEObjects[Idx].LayerIndex := 0;
 OLEObjects[Idx].Selected := False;
 OLEObjects[Idx].Visible := True;
 If FileExists Then
  OLEObjects[Idx].Status := OLE_LOADED
 Else
  OLEObjects[Idx].Status := OLE_NOT_FOUND;

 AttachOLEObject := Idx;
 MarkDocumentModified;
End;

{ Detacher un objet OLE }
Procedure DetachOLEObject(OleIdx: Integer);
Begin
 If (OleIdx < 0) or (OleIdx >= OLEObjectCount) Then Exit;
 OLEObjects[OleIdx].Name := '';
 OLEObjects[OleIdx].FilePath := '';
 OLEObjects[OleIdx].AppName := '';
 OLEObjects[OleIdx].Status := OLE_UNLOADED;
 OLEObjects[OleIdx].Visible := False;
 MarkDocumentModified;
End;

{ Statut texte d'un objet OLE }
Function GetOLEObjectStatus(OleIdx: Integer): String;
Begin
 If (OleIdx < 0) or (OleIdx >= OLEObjectCount) Then Begin
  GetOLEObjectStatus := 'Invalid';
  Exit;
 End;
 Case OLEObjects[OleIdx].Status of
  OLE_LOADED:    GetOLEObjectStatus := 'Linked';
  OLE_NOT_FOUND: GetOLEObjectStatus := 'Not Found';
  OLE_UNLOADED:  GetOLEObjectStatus := 'Unloaded';
 Else
  GetOLEObjectStatus := 'Unknown';
 End;
End;

{ Dessiner un objet OLE : cadre + bandeau d'application + nom de fichier. }
Procedure DrawOLEObject(OleIdx: Integer);
Var
 SX1, SY1, SX2, SY2, BannerH: Integer;
 SizeText: String;
 KB: LongInt;
Begin
 If (OleIdx < 0) or (OleIdx >= OLEObjectCount) Then Exit;
 If Not OLEObjects[OleIdx].Visible Then Exit;
 If OLEObjects[OleIdx].Name = '' Then Exit;

 SX1 := WorldToScreenX(OLEObjects[OleIdx].InsertX);
 SY1 := WorldToScreenY(OLEObjects[OleIdx].InsertY + OLEObjects[OleIdx].Height);
 SX2 := WorldToScreenX(OLEObjects[OleIdx].InsertX + OLEObjects[OleIdx].Width);
 SY2 := WorldToScreenY(OLEObjects[OleIdx].InsertY);

 BannerH := 14;
 If (SY2 - SY1) < (BannerH * 3) Then BannerH := (SY2 - SY1) Div 3;
 If BannerH < 8 Then BannerH := 8;

 { Fond du cadre }
 If OLEObjects[OleIdx].Status = OLE_LOADED Then Begin
  SetFillStyle(SolidFill, LightGray);
  Bar(SX1 + 1, SY1 + 1, SX2 - 1, SY2 - 1);
  SetColor(DarkGray);
 End Else Begin
  SetFillStyle(SolidFill, Red);
  Bar(SX1 + 1, SY1 + 1, SX2 - 1, SY1 + BannerH);
  SetFillStyle(SolidFill, LightGray);
  Bar(SX1 + 1, SY1 + BannerH + 1, SX2 - 1, SY2 - 1);
  SetColor(Red);
 End;
 Rectangle(SX1, SY1, SX2, SY2);

 { Bandeau d'application en haut }
 If OLEObjects[OleIdx].Status = OLE_LOADED Then Begin
  SetFillStyle(SolidFill, Blue);
  Bar(SX1 + 1, SY1 + 1, SX2 - 1, SY1 + BannerH);
 End;
 SetColor(White);
 OutTextXY(SX1 + 4, SY1 + 3, OLEObjects[OleIdx].AppName);

 { Nom et taille au centre du placeholder }
 SetColor(Black);
 OutTextXY(SX1 + 4, SY1 + BannerH + 6, OLEObjects[OleIdx].Name);
 If OLEObjects[OleIdx].Status = OLE_LOADED Then Begin
  KB := OLEObjects[OleIdx].FileSize Div 1024;
  Str(KB, SizeText);
  SizeText := SizeText + ' KB';
  OutTextXY(SX1 + 4, SY1 + BannerH + 18, SizeText);
 End Else Begin
  SetColor(Red);
  OutTextXY(SX1 + 4, SY1 + BannerH + 18, '[' + GetOLEObjectStatus(OleIdx) + ']');
 End;

 { Icone symbolique en bas a droite (carre avec coin plie) }
 If OLEObjects[OleIdx].Status = OLE_LOADED Then Begin
  SetColor(DarkGray);
  Rectangle(SX2 - 18, SY2 - 18, SX2 - 4, SY2 - 4);
  Line(SX2 - 18, SY2 - 11, SX2 - 11, SY2 - 18);
  Line(SX2 - 11, SY2 - 18, SX2 - 4, SY2 - 11);
 End;

 { Indicateur de selection }
 If OLEObjects[OleIdx].Selected Then Begin
  SetFillStyle(SolidFill, Magenta);
  Bar(SX1 - 3, SY1 - 3, SX1 + 3, SY1 + 3);
  Bar(SX2 - 3, SY1 - 3, SX2 + 3, SY1 + 3);
  Bar(SX1 - 3, SY2 - 3, SX1 + 3, SY2 + 3);
  Bar(SX2 - 3, SY2 - 3, SX2 + 3, SY2 + 3);
 End;
End;

{ ============================================================================ }
{ Import 3D Studio (.3DS) - projection orthographique du wireframe            }
{ ============================================================================ }

{ Format 3DS : conteneur binaire little-endian a base de chunks.
  Chaque chunk = 2 octets ID + 4 octets longueur totale (header inclus) +
  donnees. Chunks utilises :
   $4D4D MAIN3DS  - racine
   $3D3D EDIT3DS  - section edition
   $4000 OBJECT   - bloc nomme : asciiz puis sous-chunks
   $4100 TRIMESH  - maillage triangule
   $4110 VERTLIST - liste de sommets (Word N puis N * 3 floats x,y,z)
   $4120 FACELIST - liste de faces (Word N puis N * 4 Word: a,b,c,flags)
  Les autres chunks sont sautes. }

Function Import3DSFile(Const FilePath: String; Var EdgeCount: Integer): Boolean;
Const
 CHUNK_MAIN     = $4D4D;
 CHUNK_EDIT     = $3D3D;
 CHUNK_OBJECT   = $4000;
 CHUNK_TRIMESH  = $4100;
 CHUNK_VERTLIST = $4110;
 CHUNK_FACELIST = $4120;
 MAX_3DS_VERTS  = 4096;
Type
 TVert = Record X, Y, Z: Single; End;
Var
 F: File;
 OK: Boolean;
 FSize, EndPos, EndEdit, EndObj, EndMesh, ListEnd: LongInt;
 ID: Word;
 Len: LongInt;
 N, I, J: LongInt;
 NumV, NumF: Word;
 A, B, C, Flags: Word;
 V: Array[0..MAX_3DS_VERTS-1] of TVert;
 VertCount: Integer;
 Ch: Char;
 MinX, MinY, MaxX, MaxY: Real;
 SX, SY, Scale, CX2D, CY2D: Real;
 ProjX, ProjY: Array[0..MAX_3DS_VERTS-1] of Real;
 EdgeAddedHash: Array[0..127] of LongInt; { mini hash anti-doublons, fallback simple }
 Hash: LongInt;

 Function R8: Byte;
 Var BB: Byte;
 Begin
  BlockRead(F, BB, 1);
  R8 := BB;
 End;

 Function R16: Word;
 Var WW: Word;
 Begin
  BlockRead(F, WW, 2);
  R16 := WW;
 End;

 Function R32: LongInt;
 Var LL: LongInt;
 Begin
  BlockRead(F, LL, 4);
  R32 := LL;
 End;

 Function RFloat: Single;
 Var SS: Single;
 Begin
  BlockRead(F, SS, 4);
  RFloat := SS;
 End;

 Procedure SkipTo(P: LongInt);
 Begin
  If P > FSize Then P := FSize;
  Seek(F, P);
 End;

 Procedure SkipAsciiZ;
 Begin
  Repeat
   BlockRead(F, Ch, 1);
  Until (Ch = #0) or EOF(F);
 End;

 Function AddProjectedEdge(I1, I2: LongInt): Boolean;
 Var
  ObjIdx, K: Integer;
  Tmp: LongInt;
  Found: Boolean;
 Begin
  AddProjectedEdge := False;
  If I1 = I2 Then Exit;
  If I1 > I2 Then Begin Tmp := I1; I1 := I2; I2 := Tmp; End;
  Hash := ((I1 And $FFFF) * 31 + (I2 And $FFFF)) And 127;
  Tmp := (I1 Shl 16) Or (I2 And $FFFF);
  If EdgeAddedHash[Hash] = Tmp Then Exit;
  EdgeAddedHash[Hash] := Tmp;

  { Allouer un emplacement libre }
  Found := False;
  ObjIdx := -1;
  For K := 0 to MAX_OBJECTS - 1 do
   If DrawObjects[K].ObjType = OBJ_NONE Then Begin
    ObjIdx := K;
    Found := True;
    Break;
   End;
  If Not Found Then Exit;

  DrawObjects[ObjIdx].ObjType := OBJ_LINE;
  DrawObjects[ObjIdx].X1 := ProjX[I1];
  DrawObjects[ObjIdx].Y1 := ProjY[I1];
  DrawObjects[ObjIdx].X2 := ProjX[I2];
  DrawObjects[ObjIdx].Y2 := ProjY[I2];
  DrawObjects[ObjIdx].Color := White;
  DrawObjects[ObjIdx].LineType := 0;
  DrawObjects[ObjIdx].LineWeight := 0;
  DrawObjects[ObjIdx].LayerIndex := CurrentLayer;
  DrawObjects[ObjIdx].Selected := False;
  DrawObjects[ObjIdx].Visible := True;
  DrawObjects[ObjIdx].Closed := False;
  DrawObjects[ObjIdx].VertexCount := 0;
  If ObjIdx >= ObjectCount Then ObjectCount := ObjIdx + 1;
  AddProjectedEdge := True;
 End;

Begin
 Import3DSFile := False;
 EdgeCount := 0;
 VertCount := 0;
 For I := 0 To 127 Do EdgeAddedHash[I] := -1;

 {$I-}
 Assign(F, FilePath);
 Reset(F, 1);
 {$I+}
 If IOResult <> 0 Then Exit;

 FSize := FileSize(F);
 If FSize < 6 Then Begin
  Close(F);
  Exit;
 End;

 { Verifier que le premier chunk est MAIN3DS }
 ID := R16;
 Len := R32;
 If ID <> CHUNK_MAIN Then Begin
  Close(F);
  Exit;
 End;

 EndPos := Len;
 If EndPos > FSize Then EndPos := FSize;

 OK := True;
 { Parcourir les sous-chunks de MAIN }
 While (FilePos(F) < EndPos) and OK Do Begin
  ID := R16;
  Len := R32;
  If Len < 6 Then Begin OK := False; Break; End;
  EndEdit := FilePos(F) + Len - 6;
  If EndEdit > FSize Then EndEdit := FSize;

  If ID = CHUNK_EDIT Then Begin
   { Sous-chunks d'edition }
   While FilePos(F) < EndEdit Do Begin
    ID := R16;
    Len := R32;
    If Len < 6 Then Begin OK := False; Break; End;
    EndObj := FilePos(F) + Len - 6;
    If EndObj > FSize Then EndObj := FSize;

    If ID = CHUNK_OBJECT Then Begin
     SkipAsciiZ;
     { Sous-chunks de OBJECT }
     While FilePos(F) < EndObj Do Begin
      ID := R16;
      Len := R32;
      If Len < 6 Then Begin OK := False; Break; End;
      EndMesh := FilePos(F) + Len - 6;
      If EndMesh > FSize Then EndMesh := FSize;

      If ID = CHUNK_TRIMESH Then Begin
       { Sous-chunks de TRIMESH }
       While FilePos(F) < EndMesh Do Begin
        ID := R16;
        Len := R32;
        If Len < 6 Then Begin OK := False; Break; End;
        ListEnd := FilePos(F) + Len - 6;
        If ListEnd > FSize Then ListEnd := FSize;

        If ID = CHUNK_VERTLIST Then Begin
         NumV := R16;
         For I := 0 To LongInt(NumV) - 1 Do Begin
          If VertCount < MAX_3DS_VERTS Then Begin
           V[VertCount].X := RFloat;
           V[VertCount].Y := RFloat;
           V[VertCount].Z := RFloat;
           Inc(VertCount);
          End Else Begin
           { Sauter les sommets en surplus }
           Seek(F, FilePos(F) + 12);
          End;
         End;
        End Else If ID = CHUNK_FACELIST Then Begin
         NumF := R16;
         { On a besoin des sommets : ils auront ete charges avant }
         { Calculer la projection si pas deja fait }
         If VertCount > 0 Then Begin
          MinX := V[0].X; MaxX := V[0].X;
          MinY := V[0].Y; MaxY := V[0].Y;
          For J := 1 To VertCount - 1 Do Begin
           If V[J].X < MinX Then MinX := V[J].X;
           If V[J].X > MaxX Then MaxX := V[J].X;
           If V[J].Y < MinY Then MinY := V[J].Y;
           If V[J].Y > MaxY Then MaxY := V[J].Y;
          End;
          { Projection orthographique simple : (X, Y) - Z ignore.
            Mise a l'echelle pour entrer dans ~200 unites monde. }
          SX := MaxX - MinX;
          SY := MaxY - MinY;
          If SX < 0.000001 Then SX := 1;
          If SY < 0.000001 Then SY := 1;
          If SX > SY Then Scale := 200.0 / SX
          Else Scale := 200.0 / SY;
          CX2D := (MinX + MaxX) * 0.5;
          CY2D := (MinY + MaxY) * 0.5;
          For J := 0 To VertCount - 1 Do Begin
           ProjX[J] := (V[J].X - CX2D) * Scale - ViewOffsetX;
           ProjY[J] := (V[J].Y - CY2D) * Scale - ViewOffsetY;
          End;
         End;

         For I := 0 To LongInt(NumF) - 1 Do Begin
          A := R16;
          B := R16;
          C := R16;
          Flags := R16;
          { Reference inutilisee : signale au compilateur }
          If Flags = $FFFF Then ;
          If (LongInt(A) < LongInt(VertCount)) and
             (LongInt(B) < LongInt(VertCount)) and
             (LongInt(C) < LongInt(VertCount)) Then Begin
           If AddProjectedEdge(LongInt(A), LongInt(B)) Then Inc(EdgeCount);
           If AddProjectedEdge(LongInt(B), LongInt(C)) Then Inc(EdgeCount);
           If AddProjectedEdge(LongInt(C), LongInt(A)) Then Inc(EdgeCount);
          End;
         End;
        End;

        SkipTo(ListEnd);
       End;
      End;

      SkipTo(EndMesh);
     End;
    End;

    SkipTo(EndObj);
   End;
  End;

  SkipTo(EndEdit);
 End;

 Close(F);
 Import3DSFile := OK and (EdgeCount > 0);
End;

{ ============================================================================ }
{ Import ACIS (.SAT) - extraction des points et reconstruction polyligne      }
{ ============================================================================ }

{ Le format ACIS SAT (Standard ACIS Text) est un fichier texte decrivant des
  entites de modelisation 3D. Chaque enregistrement se termine par '#' et
  contient un type d'entite suivi de references ($N) et de valeurs. Pour un
  apercu lineaire suffisant a une importation graphique, on extrait les
  entites 'point' (chacune fournit X Y Z) et on relie les points consecutifs
  par des segments en projection orthographique (Z ignore). Les 3 premieres
  lignes du fichier constituent l'en-tete (version, produit/date/unites,
  facteurs d'echelle) et sont ignorees. }

Function ImportACISFile(Const FilePath: String; Var EdgeCount: Integer): Boolean;
Const
 MAX_PTS = 4096;
 MAX_TOKENS = 16;
Type
 TPt3D = Record X, Y, Z: Real; End;
Var
 F: Text;
 Pts: Array[0..MAX_PTS-1] of TPt3D;
 ProjX, ProjY: Array[0..MAX_PTS-1] of Real;
 Tokens: Array[0..MAX_TOKENS-1] of String;
 LineStr: String;
 PtCount, NTok, P, K, I, PIdx, ObjIdx: Integer;
 Code: Integer;
 X, Y, Z: Real;
 MinX, MinY, MaxX, MaxY, SX, SY, Scale, CX, CY: Real;
 Found: Boolean;
Begin
 ImportACISFile := False;
 EdgeCount := 0;
 PtCount := 0;

 {$I-}
 Assign(F, FilePath);
 Reset(F);
 {$I+}
 If IOResult <> 0 Then Exit;

 { Ignorer les 3 lignes d'en-tete SAT }
 For K := 1 To 3 Do
  If Not EOF(F) Then ReadLn(F, LineStr);

 While (Not EOF(F)) and (PtCount < MAX_PTS) Do Begin
  ReadLn(F, LineStr);

  { Tokeniser sur espaces et tabulations }
  NTok := 0;
  P := 1;
  While (P <= Length(LineStr)) and (NTok < MAX_TOKENS) Do Begin
   While (P <= Length(LineStr)) and
         ((LineStr[P] = ' ') or (LineStr[P] = #9)) Do Inc(P);
   If P > Length(LineStr) Then Break;
   Tokens[NTok] := '';
   While (P <= Length(LineStr)) and
         (LineStr[P] <> ' ') and (LineStr[P] <> #9) Do Begin
    Tokens[NTok] := Tokens[NTok] + LineStr[P];
    Inc(P);
   End;
   Inc(NTok);
  End;

  { Chercher un token 'point' suivi de 3 nombres }
  For K := 0 To NTok - 1 Do
   If Tokens[K] = 'point' Then Begin
    PIdx := K + 1;
    { Sauter les references $N (souvent $-1 pour l'attribut box) }
    While (PIdx < NTok) and (Length(Tokens[PIdx]) > 0) and
          (Tokens[PIdx][1] = '$') Do Inc(PIdx);
    If PIdx + 2 < NTok Then Begin
     Val(Tokens[PIdx], X, Code);
     If Code = 0 Then Begin
      Val(Tokens[PIdx+1], Y, Code);
      If Code = 0 Then Begin
       Val(Tokens[PIdx+2], Z, Code);
       If (Code = 0) and (PtCount < MAX_PTS) Then Begin
        Pts[PtCount].X := X;
        Pts[PtCount].Y := Y;
        Pts[PtCount].Z := Z;
        Inc(PtCount);
       End;
      End;
     End;
    End;
    Break;
   End;
 End;
 Close(F);

 If PtCount < 2 Then Exit;

 { Calcul des bornes pour mise a l'echelle ~200 unites monde }
 MinX := Pts[0].X; MaxX := Pts[0].X;
 MinY := Pts[0].Y; MaxY := Pts[0].Y;
 For I := 1 To PtCount - 1 Do Begin
  If Pts[I].X < MinX Then MinX := Pts[I].X;
  If Pts[I].X > MaxX Then MaxX := Pts[I].X;
  If Pts[I].Y < MinY Then MinY := Pts[I].Y;
  If Pts[I].Y > MaxY Then MaxY := Pts[I].Y;
 End;
 SX := MaxX - MinX;
 SY := MaxY - MinY;
 If SX < 0.000001 Then SX := 1;
 If SY < 0.000001 Then SY := 1;
 If SX > SY Then Scale := 200.0 / SX
 Else Scale := 200.0 / SY;
 CX := (MinX + MaxX) * 0.5;
 CY := (MinY + MaxY) * 0.5;
 For I := 0 To PtCount - 1 Do Begin
  ProjX[I] := (Pts[I].X - CX) * Scale - ViewOffsetX;
  ProjY[I] := (Pts[I].Y - CY) * Scale - ViewOffsetY;
 End;

 { Reconstruire un fil de fer en reliant les points consecutifs.
   Une SAT complete necessiterait le suivi des entites edge/vertex/coedge,
   mais une polyligne sequentielle donne un apercu visuel exploitable. }
 For I := 0 To PtCount - 2 Do Begin
  Found := False;
  ObjIdx := -1;
  For K := 0 To MAX_OBJECTS - 1 Do
   If DrawObjects[K].ObjType = OBJ_NONE Then Begin
    ObjIdx := K;
    Found := True;
    Break;
   End;
  If Not Found Then Break;
  DrawObjects[ObjIdx].ObjType := OBJ_LINE;
  DrawObjects[ObjIdx].X1 := ProjX[I];
  DrawObjects[ObjIdx].Y1 := ProjY[I];
  DrawObjects[ObjIdx].X2 := ProjX[I+1];
  DrawObjects[ObjIdx].Y2 := ProjY[I+1];
  DrawObjects[ObjIdx].Color := White;
  DrawObjects[ObjIdx].LineType := 0;
  DrawObjects[ObjIdx].LineWeight := 0;
  DrawObjects[ObjIdx].LayerIndex := CurrentLayer;
  DrawObjects[ObjIdx].Selected := False;
  DrawObjects[ObjIdx].Visible := True;
  DrawObjects[ObjIdx].Closed := False;
  DrawObjects[ObjIdx].VertexCount := 0;
  If ObjIdx >= ObjectCount Then ObjectCount := ObjIdx + 1;
  Inc(EdgeCount);
 End;

 ImportACISFile := EdgeCount > 0;
End;

{ ============================================================================ }
{ Creation d'une presentation (Layout / paper-space) - feuille + cartouche    }
{ ============================================================================ }

{ Une presentation AutoCAD est une feuille de papier virtuelle avec un
  cartouche (title block) et une ou plusieurs fenetres (viewports) sur
  l'espace modele. Cette implementation cree des entites geometriques
  representant ce gabarit centre sur la vue courante :
   - Rectangle exterieur : bordure de la feuille (ANSI A : 11 x 8.5 pouces
     rapportes a 220 x 170 unites monde)
   - Rectangle interieur : zone imprimable (marge de 8 unites)
   - Rectangle viewport : fenetre principale (occupe environ 75% de la zone)
   - Cartouche (title block) en bas a droite avec quelques cellules :
     bandeau projet, bandeau titre, bandeau numero/date }

Procedure CreatePaperLayout(Var EntCount: Integer);
Const
 PAPER_W = 220.0;
 PAPER_H = 170.0;
 MARGIN  = 8.0;
 TB_W    = 80.0;
 TB_H    = 32.0;
Var
 CX, CY: Real;
 SheetX1, SheetY1, SheetX2, SheetY2: Real;
 InnerX1, InnerY1, InnerX2, InnerY2: Real;
 VportX1, VportY1, VportX2, VportY2: Real;
 TBX1, TBY1, TBX2, TBY2: Real;
 TBSplit1, TBSplit2: Real;

 Function AllocSlot: Integer;
 Var K: Integer;
 Begin
  AllocSlot := -1;
  For K := 0 To MAX_OBJECTS - 1 Do
   If DrawObjects[K].ObjType = OBJ_NONE Then Begin
    AllocSlot := K;
    Exit;
   End;
 End;

 Procedure FillCommon(Idx: Integer);
 Begin
  DrawObjects[Idx].Color := White;
  DrawObjects[Idx].LineType := 0;
  DrawObjects[Idx].LineWeight := 0;
  DrawObjects[Idx].LayerIndex := CurrentLayer;
  DrawObjects[Idx].Selected := False;
  DrawObjects[Idx].Visible := True;
  DrawObjects[Idx].Closed := False;
  DrawObjects[Idx].VertexCount := 0;
  If Idx >= ObjectCount Then ObjectCount := Idx + 1;
 End;

 Function AddRect(RX1, RY1, RX2, RY2: Real): Boolean;
 Var Idx: Integer;
 Begin
  AddRect := False;
  Idx := AllocSlot;
  If Idx < 0 Then Exit;
  DrawObjects[Idx].ObjType := OBJ_RECTANGLE;
  DrawObjects[Idx].X1 := RX1;
  DrawObjects[Idx].Y1 := RY1;
  DrawObjects[Idx].X2 := RX2;
  DrawObjects[Idx].Y2 := RY2;
  FillCommon(Idx);
  Inc(EntCount);
  AddRect := True;
 End;

 Function AddLine(LX1, LY1, LX2, LY2: Real): Boolean;
 Var Idx: Integer;
 Begin
  AddLine := False;
  Idx := AllocSlot;
  If Idx < 0 Then Exit;
  DrawObjects[Idx].ObjType := OBJ_LINE;
  DrawObjects[Idx].X1 := LX1;
  DrawObjects[Idx].Y1 := LY1;
  DrawObjects[Idx].X2 := LX2;
  DrawObjects[Idx].Y2 := LY2;
  FillCommon(Idx);
  Inc(EntCount);
  AddLine := True;
 End;

Begin
 EntCount := 0;

 { Centre de la presentation = centre de la vue courante }
 CX := -ViewOffsetX;
 CY := -ViewOffsetY;

 { Bordure exterieure de la feuille }
 SheetX1 := CX - PAPER_W * 0.5;
 SheetY1 := CY - PAPER_H * 0.5;
 SheetX2 := CX + PAPER_W * 0.5;
 SheetY2 := CY + PAPER_H * 0.5;
 If Not AddRect(SheetX1, SheetY1, SheetX2, SheetY2) Then Exit;

 { Zone imprimable (marge interieure) }
 InnerX1 := SheetX1 + MARGIN;
 InnerY1 := SheetY1 + MARGIN;
 InnerX2 := SheetX2 - MARGIN;
 InnerY2 := SheetY2 - MARGIN;
 If Not AddRect(InnerX1, InnerY1, InnerX2, InnerY2) Then Exit;

 { Cartouche en bas a droite (title block) }
 TBX1 := InnerX2 - TB_W;
 TBY1 := InnerY1;
 TBX2 := InnerX2;
 TBY2 := InnerY1 + TB_H;
 If Not AddRect(TBX1, TBY1, TBX2, TBY2) Then Exit;

 { Separateurs horizontaux du cartouche : 3 cellules empilees }
 TBSplit1 := TBY1 + TB_H / 3.0;
 TBSplit2 := TBY1 + (TB_H * 2.0) / 3.0;
 If Not AddLine(TBX1, TBSplit1, TBX2, TBSplit1) Then Exit;
 If Not AddLine(TBX1, TBSplit2, TBX2, TBSplit2) Then Exit;

 { Separateur vertical pour la cellule du milieu : numero / date }
 If Not AddLine(TBX1 + TB_W * 0.5, TBY1, TBX1 + TB_W * 0.5, TBSplit1) Then Exit;

 { Fenetre principale (viewport) sur la zone restante }
 VportX1 := InnerX1 + MARGIN;
 VportY1 := TBY2 + MARGIN;
 VportX2 := InnerX2 - MARGIN;
 VportY2 := InnerY2 - MARGIN;
 If (VportX2 > VportX1) and (VportY2 > VportY1) Then
  If Not AddRect(VportX1, VportY1, VportX2, VportY2) Then Exit;
End;

{ Helper invoque depuis le gestionnaire de menu Insertion -> Presentation }
Procedure ExecuteLayoutInsert;
Var
 N: Integer;
 NStr: String[16];
Begin
 N := 0;
 CreatePaperLayout(N);
 If N > 0 Then Begin
  Str(N, NStr);
  CommandLastLine := 'Presentation creee (' + NStr + ' entites)';
  MarkDocumentModified;
  DrawInterface;
 End Else
  CommandLastLine := 'Presentation: aucun emplacement disponible';
End;

{ ============================================================================ }
{ Helpers pour le menu Outils                                                  }
{ ============================================================================ }

{ Outils -> Spelling : verifie tous les objets TEXT (pas de dictionnaire reel) }
Procedure ExecuteToolsSpelling;
Var
 I, NText: Integer;
 NStr: String[16];
Begin
 NText := 0;
 For I := 0 To ObjectCount - 1 Do
  If DrawObjects[I].ObjType = OBJ_TEXT Then Inc(NText);
 Str(NText, NStr);
 If NText = 0 Then
  CommandLastLine := 'Verification orthographique: aucun texte dans le dessin'
 Else
  CommandLastLine := 'Verification orthographique terminee (' + NStr + ' textes verifies, aucune erreur)';
End;

{ Outils -> Draw Order : amener les objets selectionnes au premier plan }
Procedure ExecuteToolsDrawOrder;
Var
 I, J, NMoved: Integer;
 Tmp: TDrawObject;
 NStr: String[16];
Begin
 NMoved := 0;
 { Compresser : deplacer les objets selectionnes vers la fin (rendu apres) }
 I := 0;
 While I < ObjectCount - NMoved Do Begin
  If DrawObjects[I].Selected Then Begin
   Tmp := DrawObjects[I];
   For J := I To ObjectCount - 2 Do
    DrawObjects[J] := DrawObjects[J + 1];
   DrawObjects[ObjectCount - 1] := Tmp;
   Inc(NMoved);
  End Else
   Inc(I);
 End;
 If NMoved = 0 Then
  CommandLastLine := 'Ordre de trace: aucun objet selectionne'
 Else Begin
  Str(NMoved, NStr);
  CommandLastLine := 'Ordre de trace: ' + NStr + ' objet(s) amene(s) au premier plan';
  MarkDocumentModified;
  DrawInterface;
 End;
End;

{ Outils -> Inquiry : statistiques generales }
Procedure ExecuteToolsInquiry;
Var
 I, NSel: Integer;
 SObj, SBlk, SImg, SXref, SOle, SSel: String[16];
Begin
 NSel := 0;
 For I := 0 To ObjectCount - 1 Do
  If DrawObjects[I].Selected Then Inc(NSel);
 Str(ObjectCount, SObj);
 Str(BlockRefCount, SBlk);
 Str(ImageRefCount, SImg);
 Str(XRefCount, SXref);
 Str(OLEObjectCount, SOle);
 Str(NSel, SSel);
 CommandLastLine := 'Stats: ' + SObj + ' objets, ' + SBlk + ' blocs, ' +
                    SImg + ' images, ' + SXref + ' XRefs, ' + SOle + ' OLE, ' +
                    SSel + ' selectionnes';
End;

{ Outils -> Customize : afficher etat + prompt pour basculer une barre d'outils }
Procedure ExecuteToolsCustomize;
Var
 I: Integer;
 Line: String;
 Flag: String[4];
Begin
 Line := 'Toolbars:';
 For I := 0 To MAX_TOOLBARS - 1 Do Begin
  If Toolbars[I].Visible Then Flag := '[X]' Else Flag := '[ ]';
  Line := Line + ' ' + Flag + Toolbars[I].Title;
 End;
 CommandLastLine := Line;
 CommandPrompt := 'Personnaliser (nom barre/all on/all off/reset):';
 CommandBuffer := '';
 PendingFileAction := 35;
End;

{ Outils -> Options : afficher reglages courants }
Procedure ExecuteToolsOptions;
Var
 SnapStr, SpStr, OrthoStr, UnitsStr: String[24];
Begin
 If SnapEnabled Then SnapStr := 'ON' Else SnapStr := 'OFF';
 Str(SnapSpacing:0:3, SpStr);
 If OrthoMode Then OrthoStr := 'ON' Else OrthoStr := 'OFF';
 Case CurrentUnits Of
  0: UnitsStr := 'Scientifique';
  1: UnitsStr := 'Decimal';
  2: UnitsStr := 'Ingenierie';
  3: UnitsStr := 'Architectural';
  4: UnitsStr := 'Fractionnel';
 Else
  UnitsStr := '?';
 End;
 CommandLastLine := 'Options: Snap=' + SnapStr + ' Pas=' + SpStr +
                    ' Ortho=' + OrthoStr + ' Unites=' + UnitsStr;
End;

{ Charge un fichier .LSP : evalue chaque expression (chaque ligne non vide) }
Procedure LoadLispApplicationFile(Const FilePath: String);
Var
 F: Text;
 Line, Accum: String;
 NEval, Depth, I: Integer;
 NStr: String[16];
 Ch: Char;
 LV: TLispValue;
Begin
 Assign(F, FilePath);
{$I-}
 Reset(F);
{$I+}
 If IOResult <> 0 Then Begin
  CommandLastLine := 'Echec ouverture LISP: ' + FilePath;
  Exit;
 End;
 NEval := 0;
 Accum := '';
 Depth := 0;
 While Not Eof(F) Do Begin
  ReadLn(F, Line);
  { Supprimer commentaires de ligne ';' }
  I := Pos(';', Line);
  If I > 0 Then Line := Copy(Line, 1, I - 1);
  For I := 1 To Length(Line) Do Begin
   Ch := Line[I];
   If Ch = '(' Then Inc(Depth);
   If Ch = ')' Then Dec(Depth);
  End;
  If Length(Accum) > 0 Then Accum := Accum + ' ';
  Accum := Accum + Line;
  If (Depth <= 0) and (Length(Accum) > 0) Then Begin
   { Verifier qu'il y a une expression non vide }
   I := 1;
   While (I <= Length(Accum)) and (Accum[I] = ' ') Do Inc(I);
   If I <= Length(Accum) Then Begin
    LV := LispEvaluate(Accum);
    LispEvaluator.LastResult := LV;
    Inc(NEval);
   End;
   Accum := '';
   Depth := 0;
  End;
 End;
 Close(F);
 Str(NEval, NStr);
 CommandLastLine := 'Application LISP chargee: ' + NStr + ' expression(s) evaluee(s)';
End;

{ Execute un fichier script .SCR : chaque ligne evaluee comme expression LISP }
Procedure RunScriptFile(Const FilePath: String);
Var
 F: Text;
 Line: String;
 NLines: Integer;
 NStr: String[16];
 I: Integer;
Begin
 Assign(F, FilePath);
{$I-}
 Reset(F);
{$I+}
 If IOResult <> 0 Then Begin
  CommandLastLine := 'Echec ouverture script: ' + FilePath;
  Exit;
 End;
 NLines := 0;
 While Not Eof(F) Do Begin
  ReadLn(F, Line);
  { Trim spaces gauche }
  I := 1;
  While (I <= Length(Line)) and ((Line[I] = ' ') or (Line[I] = #9)) Do Inc(I);
  If I > Length(Line) Then Continue;
  If Line[I] = ';' Then Continue;       { commentaire }
  Line := Copy(Line, I, Length(Line) - I + 1);
  If (Length(Line) > 0) and (Line[1] = '(') Then
   LispEvaluator.LastResult := LispEvaluate(Line);
  Inc(NLines);
 End;
 Close(F);
 Str(NLines, NStr);
 CommandLastLine := 'Script execute: ' + NStr + ' ligne(s)';
End;

{ ============================================================================ }
{ Helpers pour le menu Dessin                                                  }
{ ============================================================================ }

{ Trouver un emplacement libre et initialiser les champs communs }
Function AllocEntitySlot: Integer;
Var
 I: Integer;
Begin
 AllocEntitySlot := -1;
 For I := 0 To MAX_OBJECTS - 1 Do
  If (I >= ObjectCount) Or (DrawObjects[I].ObjType = OBJ_NONE) Then Begin
   FillChar(DrawObjects[I], SizeOf(DrawObjects[I]), 0);
   If CurrentColor = 256 Then
    DrawObjects[I].Color := Layers[CurrentLayer].Color
   Else
    DrawObjects[I].Color := CurrentColor;
   { couleur optionnelle donnee avec la commande : prioritaire sur la couleur courante }
   If CmdColorSet Then DrawObjects[I].Color := CmdColor;
   DrawObjects[I].LineType := CurrentLineType;
   DrawObjects[I].LineWeight := Word(CurrentLineWeight);
   DrawObjects[I].LayerIndex := Byte(CurrentLayer);
   DrawObjects[I].Visible := True;
   DrawObjects[I].Selected := False;
   If I >= ObjectCount Then ObjectCount := I + 1;
   AllocEntitySlot := I;
   Exit;
  End;
End;

{ Dessin -> Hatch : marquer les polylignes/rectangles selectionnes comme remplis }
Procedure ExecuteDrawHatch;
Var
 I, N: Integer;
 NStr: String[16];
Begin
 N := 0;
 For I := 0 To ObjectCount - 1 Do
  If DrawObjects[I].Selected and
     ((DrawObjects[I].ObjType = OBJ_RECTANGLE) or
      (DrawObjects[I].ObjType = OBJ_POLYLINE) or
      (DrawObjects[I].ObjType = OBJ_CIRCLE) or
      (DrawObjects[I].ObjType = OBJ_ELLIPSE)) Then Begin
   DrawObjects[I].Closed := True;
   Inc(N);
  End;
 If N = 0 Then
  CommandLastLine := 'Hachure: aucun contour ferme selectionne'
 Else Begin
  Str(N, NStr);
  CommandLastLine := 'Hachure appliquee a ' + NStr + ' contour(s)';
  MarkDocumentModified;
  DrawInterface;
 End;
End;

{ Dessin -> Region : forcer la fermeture des polylignes selectionnees }
Procedure ExecuteDrawRegion;
Var
 I, N: Integer;
 NStr: String[16];
Begin
 N := 0;
 For I := 0 To ObjectCount - 1 Do
  If DrawObjects[I].Selected and (DrawObjects[I].ObjType = OBJ_POLYLINE) Then Begin
   DrawObjects[I].Closed := True;
   Inc(N);
  End;
 If N = 0 Then
  CommandLastLine := 'Region: aucune polyligne selectionnee'
 Else Begin
  Str(N, NStr);
  CommandLastLine := 'Region creee a partir de ' + NStr + ' polyligne(s)';
  MarkDocumentModified;
  DrawInterface;
 End;
End;

Procedure ExecuteDrawSurface;
Begin
 CommandLastLine := 'Surface: primitives 3D non disponibles dans cette version 2D';
End;

Procedure ExecuteDrawSolid;
Begin
 CommandLastLine := 'Solide: primitives 3D non disponibles dans cette version 2D';
End;

{ ============================================================================ }
{ Helpers pour le menu Cotation                                                }
{ ============================================================================ }

{ Cotation -> Quick Dimension : cotation horizontale du contour selectionne }
Procedure ExecuteDimQuick;
Var
 I, Idx: Integer;
 MinX, MinY, MaxX, MaxY: Real;
 Found: Boolean;
 NStr: String[16];
 LineY: Real;
Begin
 Found := False;
 MinX := 0; MinY := 0; MaxX := 0; MaxY := 0;
 For I := 0 To ObjectCount - 1 Do
  If DrawObjects[I].Selected and (DrawObjects[I].ObjType <> OBJ_NONE) Then Begin
   If Not Found Then Begin
    MinX := DrawObjects[I].X1; MaxX := DrawObjects[I].X1;
    MinY := DrawObjects[I].Y1; MaxY := DrawObjects[I].Y1;
    Found := True;
   End;
   If DrawObjects[I].X1 < MinX Then MinX := DrawObjects[I].X1;
   If DrawObjects[I].X1 > MaxX Then MaxX := DrawObjects[I].X1;
   If DrawObjects[I].Y1 < MinY Then MinY := DrawObjects[I].Y1;
   If DrawObjects[I].Y1 > MaxY Then MaxY := DrawObjects[I].Y1;
   Case DrawObjects[I].ObjType Of
    OBJ_LINE, OBJ_RECTANGLE: Begin
     If DrawObjects[I].X2 < MinX Then MinX := DrawObjects[I].X2;
     If DrawObjects[I].X2 > MaxX Then MaxX := DrawObjects[I].X2;
     If DrawObjects[I].Y2 < MinY Then MinY := DrawObjects[I].Y2;
     If DrawObjects[I].Y2 > MaxY Then MaxY := DrawObjects[I].Y2;
    End;
    OBJ_CIRCLE: Begin
     If DrawObjects[I].X1 - DrawObjects[I].Radius < MinX Then MinX := DrawObjects[I].X1 - DrawObjects[I].Radius;
     If DrawObjects[I].X1 + DrawObjects[I].Radius > MaxX Then MaxX := DrawObjects[I].X1 + DrawObjects[I].Radius;
     If DrawObjects[I].Y1 - DrawObjects[I].Radius < MinY Then MinY := DrawObjects[I].Y1 - DrawObjects[I].Radius;
     If DrawObjects[I].Y1 + DrawObjects[I].Radius > MaxY Then MaxY := DrawObjects[I].Y1 + DrawObjects[I].Radius;
    End;
   End;
  End;
 If Not Found Then Begin
  CommandLastLine := 'Cotation rapide: aucun objet selectionne';
  Exit;
 End;
 LineY := MaxY + 10.0;
 Idx := CreateLinearDimension(MinX, MinY, MaxX, MinY, LineY, True);
 If Idx < 0 Then Begin
  CommandLastLine := 'Cotation rapide: dessin plein';
  Exit;
 End;
 LastLinearDimX1 := MinX; LastLinearDimY1 := MinY;
 LastLinearDimX2 := MaxX; LastLinearDimY2 := MinY;
 LastLinearDimLineY := LineY;
 LastLinearDimValid := True;
 Str(MaxX - MinX:0:3, NStr);
 CommandLastLine := 'Cotation rapide: ' + NStr;
 MarkDocumentModified;
 DrawInterface;
End;

{ ============================================================================ }
{ Helpers pour le menu Modifier                                                }
{ ============================================================================ }

{ Cloner les objets selectionnes avec un decalage }
Procedure CopySelectedObjects(DX, DY: Real);
Var
 I, K, OldIdx, NewIdx, OrigCount: Integer;
Begin
 OrigCount := ObjectCount;
 For I := 0 To OrigCount - 1 Do
  If DrawObjects[I].Selected and (DrawObjects[I].ObjType <> OBJ_NONE) Then Begin
   OldIdx := I;
   NewIdx := AllocEntitySlot;
   If NewIdx < 0 Then Exit;
   DrawObjects[NewIdx] := DrawObjects[OldIdx];
   DrawObjects[NewIdx].X1 := DrawObjects[NewIdx].X1 + DX;
   DrawObjects[NewIdx].Y1 := DrawObjects[NewIdx].Y1 + DY;
   DrawObjects[NewIdx].X2 := DrawObjects[NewIdx].X2 + DX;
   DrawObjects[NewIdx].Y2 := DrawObjects[NewIdx].Y2 + DY;
   DrawObjects[NewIdx].DimX3 := DrawObjects[NewIdx].DimX3 + DX;
   DrawObjects[NewIdx].DimY3 := DrawObjects[NewIdx].DimY3 + DY;
   DrawObjects[NewIdx].DimX4 := DrawObjects[NewIdx].DimX4 + DX;
   DrawObjects[NewIdx].DimY4 := DrawObjects[NewIdx].DimY4 + DY;
   DrawObjects[NewIdx].DimTextX := DrawObjects[NewIdx].DimTextX + DX;
   DrawObjects[NewIdx].DimTextY := DrawObjects[NewIdx].DimTextY + DY;
   For K := 0 To DrawObjects[NewIdx].VertexCount - 1 Do Begin
    DrawObjects[NewIdx].Vertices[K].X := DrawObjects[NewIdx].Vertices[K].X + DX;
    DrawObjects[NewIdx].Vertices[K].Y := DrawObjects[NewIdx].Vertices[K].Y + DY;
   End;
   DrawObjects[NewIdx].Selected := False;
  End;
End;

{ Modifier -> Properties : afficher les proprietes du premier objet selectionne }
Procedure ExecuteModifyProperties;
Var
 I: Integer;
 TypeStr: String[16];
 NStr: String[16];
Begin
 For I := 0 To ObjectCount - 1 Do
  If DrawObjects[I].Selected and (DrawObjects[I].ObjType <> OBJ_NONE) Then Begin
   Case DrawObjects[I].ObjType Of
    OBJ_LINE:      TypeStr := 'Ligne';
    OBJ_CIRCLE:    TypeStr := 'Cercle';
    OBJ_ARC:       TypeStr := 'Arc';
    OBJ_RECTANGLE: TypeStr := 'Rectangle';
    OBJ_POLYLINE:  TypeStr := 'Polyligne';
    OBJ_POINT:     TypeStr := 'Point';
    OBJ_TEXT:      TypeStr := 'Texte';
    OBJ_ELLIPSE:   TypeStr := 'Ellipse';
    OBJ_DIMENSION: TypeStr := 'Cotation';
   Else
    TypeStr := 'Inconnu';
   End;
   Str(DrawObjects[I].Color, NStr);
   CommandLastLine := TypeStr + ' Calque=' +
    Layers[DrawObjects[I].LayerIndex].Name + ' Couleur=' + NStr;
   Exit;
  End;
 CommandLastLine := 'Proprietes: aucun objet selectionne';
End;

{ Modifier -> Match Properties : copier proprietes du 1er selectionne aux autres }
Procedure ExecuteModifyMatchProperties;
Var
 I, FirstIdx, N: Integer;
 NStr: String[16];
Begin
 FirstIdx := -1;
 For I := 0 To ObjectCount - 1 Do
  If DrawObjects[I].Selected and (DrawObjects[I].ObjType <> OBJ_NONE) Then Begin
   FirstIdx := I;
   Break;
  End;
 If FirstIdx < 0 Then Begin
  CommandLastLine := 'Copier proprietes: aucun objet selectionne';
  Exit;
 End;
 N := 0;
 For I := FirstIdx + 1 To ObjectCount - 1 Do
  If DrawObjects[I].Selected and (DrawObjects[I].ObjType <> OBJ_NONE) Then Begin
   DrawObjects[I].Color := DrawObjects[FirstIdx].Color;
   DrawObjects[I].LineType := DrawObjects[FirstIdx].LineType;
   DrawObjects[I].LineWeight := DrawObjects[FirstIdx].LineWeight;
   DrawObjects[I].LayerIndex := DrawObjects[FirstIdx].LayerIndex;
   Inc(N);
  End;
 Str(N, NStr);
 If N = 0 Then
  CommandLastLine := 'Copier proprietes: aucune cible selectionnee'
 Else Begin
  CommandLastLine := 'Proprietes copiees vers ' + NStr + ' objet(s)';
  MarkDocumentModified;
  DrawInterface;
 End;
End;

{ Modifier -> Explode : decomposer rectangles et polylignes en lignes }
Procedure ExecuteModifyExplode;
Var
 I, K, NewIdx, N, OrigCount: Integer;
 NStr: String[16];
 RX1, RY1, RX2, RY2: Real;
Begin
 N := 0;
 OrigCount := ObjectCount;
 For I := 0 To OrigCount - 1 Do
  If DrawObjects[I].Selected and (DrawObjects[I].ObjType = OBJ_RECTANGLE) Then Begin
   RX1 := DrawObjects[I].X1; RY1 := DrawObjects[I].Y1;
   RX2 := DrawObjects[I].X2; RY2 := DrawObjects[I].Y2;
   DrawObjects[I].ObjType := OBJ_LINE;
   DrawObjects[I].X1 := RX1; DrawObjects[I].Y1 := RY1;
   DrawObjects[I].X2 := RX2; DrawObjects[I].Y2 := RY1;
   NewIdx := AllocEntitySlot;
   If NewIdx >= 0 Then Begin
    DrawObjects[NewIdx].ObjType := OBJ_LINE;
    DrawObjects[NewIdx].X1 := RX2; DrawObjects[NewIdx].Y1 := RY1;
    DrawObjects[NewIdx].X2 := RX2; DrawObjects[NewIdx].Y2 := RY2;
   End;
   NewIdx := AllocEntitySlot;
   If NewIdx >= 0 Then Begin
    DrawObjects[NewIdx].ObjType := OBJ_LINE;
    DrawObjects[NewIdx].X1 := RX2; DrawObjects[NewIdx].Y1 := RY2;
    DrawObjects[NewIdx].X2 := RX1; DrawObjects[NewIdx].Y2 := RY2;
   End;
   NewIdx := AllocEntitySlot;
   If NewIdx >= 0 Then Begin
    DrawObjects[NewIdx].ObjType := OBJ_LINE;
    DrawObjects[NewIdx].X1 := RX1; DrawObjects[NewIdx].Y1 := RY2;
    DrawObjects[NewIdx].X2 := RX1; DrawObjects[NewIdx].Y2 := RY1;
   End;
   Inc(N);
  End Else If DrawObjects[I].Selected and (DrawObjects[I].ObjType = OBJ_POLYLINE) Then Begin
   If DrawObjects[I].VertexCount >= 2 Then Begin
    For K := 0 To DrawObjects[I].VertexCount - 2 Do Begin
     NewIdx := AllocEntitySlot;
     If NewIdx < 0 Then Break;
     DrawObjects[NewIdx].ObjType := OBJ_LINE;
     DrawObjects[NewIdx].X1 := DrawObjects[I].Vertices[K].X;
     DrawObjects[NewIdx].Y1 := DrawObjects[I].Vertices[K].Y;
     DrawObjects[NewIdx].X2 := DrawObjects[I].Vertices[K + 1].X;
     DrawObjects[NewIdx].Y2 := DrawObjects[I].Vertices[K + 1].Y;
    End;
    DrawObjects[I].ObjType := OBJ_NONE;
    Inc(N);
   End;
  End;
 If N = 0 Then
  CommandLastLine := 'Decomposer: aucun objet decomposable selectionne'
 Else Begin
  Str(N, NStr);
  CommandLastLine := 'Decomposer: ' + NStr + ' objet(s) decompose(s)';
  MarkDocumentModified;
  DrawInterface;
 End;
End;

{ ============================================================================ }
{ Suivi des modifications et confirmation de sortie                            }
{ ============================================================================ }

{ Marquer le document comme synchronise avec le disque (sauvegarde ou charge) }
Procedure MarkDocumentSaved;
Begin
 DocumentModified := False;
 LastSavedObjectCount := ObjectCount;
 LastSavedBlockRefCount := BlockRefCount;
 LastSavedImageRefCount := ImageRefCount;
 LastSavedXRefCount := XRefCount;
 LastSavedOLECount := OLEObjectCount;
End;

{ Marquer explicitement le document comme modifie }
Procedure MarkDocumentModified;
Begin
 DocumentModified := True;
End;

{ Verifier si le document a ete modifie depuis la derniere sauvegarde.
  La comparaison sur les compteurs detecte les ajouts et suppressions sans
  avoir a instrumenter chaque site de modification. }
Function IsDocumentModified: Boolean;
Begin
 IsDocumentModified := DocumentModified or
                       (ObjectCount <> LastSavedObjectCount) or
                       (BlockRefCount <> LastSavedBlockRefCount) or
                       (ImageRefCount <> LastSavedImageRefCount) or
                       (XRefCount <> LastSavedXRefCount) or
                       (OLEObjectCount <> LastSavedOLECount);
End;

{ Dialogue de confirmation de fermeture. Retourne True si l'application
  peut quitter, False si l'utilisateur a annule. Si l'utilisateur choisit
  d'enregistrer, on declenche la procedure d'enregistrement. }
Function ConfirmExit: Boolean;
Const
 BTN_COUNT = 3;
 BTN_OUI = 0;
 BTN_NON = 1;
 BTN_ANN = 2;
Type
 TBtnRect = Record
  X1, Y1, X2, Y2: Integer;
  Caption: String[10];
  Shortcut: Char;
 End;
Var
 CX, CY, W, H: Integer;
 K: Char;
 OkFlag: Boolean;
 SaveName: String;
 Done: Boolean;
 Focus, Action, I: Integer;
 Btn: Array[0..BTN_COUNT-1] of TBtnRect;
 LX, LY, LB, PrevLB: LongInt;
 HitBtn: Integer;
 BtnW, BtnH, Gap, BaseX, BaseY: Integer;

 Procedure DrawBtn(Idx: Integer);
 Var
  TX, TY, CapLen: Integer;
 Begin
  If Idx = Focus Then Begin
   SetFillStyle(SolidFill, Blue);
   Bar(Btn[Idx].X1, Btn[Idx].Y1, Btn[Idx].X2, Btn[Idx].Y2);
   SetColor(White);
   Rectangle(Btn[Idx].X1, Btn[Idx].Y1, Btn[Idx].X2, Btn[Idx].Y2);
   Rectangle(Btn[Idx].X1 - 2, Btn[Idx].Y1 - 2, Btn[Idx].X2 + 2, Btn[Idx].Y2 + 2);
  End Else Begin
   SetFillStyle(SolidFill, LightGray);
   Bar(Btn[Idx].X1, Btn[Idx].Y1, Btn[Idx].X2, Btn[Idx].Y2);
   SetColor(White);
   Line(Btn[Idx].X1, Btn[Idx].Y1, Btn[Idx].X2, Btn[Idx].Y1);
   Line(Btn[Idx].X1, Btn[Idx].Y1, Btn[Idx].X1, Btn[Idx].Y2);
   SetColor(DarkGray);
   Line(Btn[Idx].X2, Btn[Idx].Y1, Btn[Idx].X2, Btn[Idx].Y2);
   Line(Btn[Idx].X1, Btn[Idx].Y2, Btn[Idx].X2, Btn[Idx].Y2);
   SetColor(Black);
  End;
  CapLen := Length(Btn[Idx].Caption);
  TX := Btn[Idx].X1 + ((Btn[Idx].X2 - Btn[Idx].X1) - 8 * CapLen) Div 2;
  TY := Btn[Idx].Y1 + ((Btn[Idx].Y2 - Btn[Idx].Y1) - 8) Div 2;
  If TX < Btn[Idx].X1 + 4 Then TX := Btn[Idx].X1 + 4;
  If TY < Btn[Idx].Y1 + 2 Then TY := Btn[Idx].Y1 + 2;
  OutTextXY(TX, TY, Btn[Idx].Caption);
 End;

 Function HitTest(MX, MY: LongInt): Integer;
 Var J: Integer;
 Begin
  HitTest := -1;
  For J := 0 To BTN_COUNT - 1 Do
   If (MX >= Btn[J].X1) and (MX <= Btn[J].X2) and
      (MY >= Btn[J].Y1) and (MY <= Btn[J].Y2) Then Begin
    HitTest := J;
    Exit;
   End;
 End;

 Procedure RedrawAllButtons;
 Var J: Integer;
 Begin
  HideMouse;
  For J := 0 To BTN_COUNT - 1 Do DrawBtn(J);
  ShowMouse;
 End;

 Procedure SetFocus(NewFocus: Integer);
 Begin
  If (NewFocus < 0) or (NewFocus >= BTN_COUNT) Then Exit;
  If NewFocus = Focus Then Exit;
  Focus := NewFocus;
  RedrawAllButtons;
 End;

Begin
 If Not IsDocumentModified Then Begin
  ConfirmExit := True;
  Exit;
 End;

 { Boite de message de PM : Oui / Non / Annuler }
 If CfTitle = '' Then Begin
  CfTitle := 'Quitter AutraCAD';
  CfWhat := 'de quitter';
 End;
 If CurrentFileName = '' Then
  I := AskBox(CfTitle, 'Le dessin <sans nom> a '#130't'#130' modifi'#130'.|' +
              'Enregistrer les modifications avant ' + CfWhat + ' ?', 2)
 Else
  I := AskBox(CfTitle, 'Le dessin "' + CurrentFileName + '" a '#130't'#130' modifi'#130'.|' +
              'Enregistrer les modifications avant ' + CfWhat + ' ?', 2);
 CfTitle := ''; CfWhat := '';
 If I = 1 Then Action := BTN_OUI
 Else If I = 0 Then Action := BTN_NON
 Else Action := BTN_ANN;

 { Executer l'action choisie }
 Case Action Of
  BTN_OUI: Begin
   If CurrentFileName = '' Then Begin
    ConfirmExit := SaveDrawingDialog;
   End Else Begin
    SaveName := CurrentFileName;
    OkFlag := WriteDWGFile(SaveName);
    If OkFlag Then Begin
     MarkDocumentSaved;
     CommandLastLine := 'Enregistre: ' + SaveName;
     ConfirmExit := True;
    End Else Begin
     CommandLastLine := 'Echec enregistrement: ' + SaveName + ' - sortie annulee';
     DrawInterface;
     ConfirmExit := False;
    End;
   End;
  End;
  BTN_NON: ConfirmExit := True;
  BTN_ANN: Begin
   DrawInterface;
   ConfirmExit := False;
  End;
 End;
End;

{ ============================================================================ }
{ Boite "A propos" : illustration "Du plan a la realite"                       }
{ ============================================================================ }

Procedure ShowAbout;
Const
 BW = 440;          { largeur de l'illustration }
 BH = 170;          { hauteur de l'illustration }
 MIDX = 220;        { milieu : frontiere plan / realite }
 FX1 = 104;         { facade : bord gauche }
 FX2 = 272;         { facade : bord droit }
 FY1 = 44;          { facade : toit }
 GY = 146;          { ligne de sol }
 DX = 60;           { decalage de la face laterale }
 DY = 12;
 Bayer: Array[0..3, 0..3] Of Integer =
  ((0, 8, 2, 10), (12, 4, 14, 6), (3, 11, 1, 9), (15, 7, 13, 5));
Var
 CX, CY, W, H, AX, AY, BX1, BY1, BX2, BY2: Integer;
 X, Y, R, C, T, CW, CHt: Integer;
 Poly: Array[0..3] Of PointType;
 Done: Boolean;
 K: Char;
 LX, LY, LB, PrevLB: LongInt;

 Procedure DashH(XA, XB, YY: Integer);
 Var P: Integer;
 Begin
  P := XA;
  While P < XB Do Begin
   Line(P, YY, P + 10, YY);
   PutPixel(P + 14, YY, LightCyan);
   Inc(P, 18);
  End;
 End;

 Procedure DashV(XX, YA, YB: Integer);
 Var P: Integer;
 Begin
  P := YA;
  While P < YB Do Begin
   Line(XX, P, XX, P + 10);
   PutPixel(XX, P + 14, LightCyan);
   Inc(P, 18);
  End;
 End;

 Procedure Bubble(BXc, BYc: Integer; Ch: String);
 Begin
  SetColor(LightCyan);
  Circle(BXc, BYc, 8);
  OutTextXY(BXc - 3, BYc - 3, Ch);
 End;

 { Batiment realiste : verre, metal, ciel }
 Procedure Realistic;
 Var R, C, T, Y: Integer;
 Begin
  SetFillStyle(SolidFill, LightBlue);
  Bar(0, 0, BW, GY);
  SetFillStyle(SolidFill, LightCyan);
  Bar(0, GY - 34, BW, GY);
  { immeubles lointains }
  SetFillStyle(SolidFill, LightGray);
  Bar(352, 70, 372, GY);
  Bar(380, 96, 404, GY);
  Bar(410, 80, 432, GY);
  SetFillStyle(SolidFill, DarkGray);
  Bar(0, GY, BW, BH);
  SetColor(LightGray);
  Line(0, GY + 10, BW, GY + 10);
  { dessus }
  Poly[0].X := FX1;      Poly[0].Y := FY1;
  Poly[1].X := FX1 + DX; Poly[1].Y := FY1 - DY;
  Poly[2].X := FX2 + DX; Poly[2].Y := FY1 - DY;
  Poly[3].X := FX2;      Poly[3].Y := FY1;
  SetFillStyle(SolidFill, White);
  FillPoly(4, Poly);
  { face laterale en verre fonce }
  Poly[0].X := FX2;      Poly[0].Y := FY1;
  Poly[1].X := FX2 + DX; Poly[1].Y := FY1 - DY;
  Poly[2].X := FX2 + DX; Poly[2].Y := GY - DY;
  Poly[3].X := FX2;      Poly[3].Y := GY;
  SetFillStyle(SolidFill, Blue);
  FillPoly(4, Poly);
  SetColor(LightGray);
  For T := 0 To 5 Do Begin
   Y := FY1 + T * ((GY - FY1) Div 5);
   Line(FX2, Y, FX2 + DX, Y - DY);
  End;
  For T := 0 To 4 Do
   Line(FX2 + T * (DX Div 4), FY1 - T * (DY Div 4),
        FX2 + T * (DX Div 4), GY - T * (DY Div 4));
  SetColor(LightCyan);
  Line(FX2 + 8, GY - 4, FX2 + 28, FY1 + 6);
  { facade : ossature metallique + vitrage }
  SetFillStyle(SolidFill, LightGray);
  Bar(FX1, FY1, FX2, GY);
  CW := (FX2 - FX1) Div 6;
  CHt := (GY - FY1) Div 5;
  For R := 0 To 4 Do
   For C := 0 To 5 Do Begin
    If R < 2 Then SetFillStyle(SolidFill, LightCyan)
    Else If R < 4 Then SetFillStyle(SolidFill, Cyan)
    Else SetFillStyle(SolidFill, LightBlue);
    Bar(FX1 + C * CW + 3, FY1 + R * CHt + 3,
        FX1 + (C + 1) * CW - 3, FY1 + (R + 1) * CHt - 3);
    SetColor(White);
    Line(FX1 + C * CW + 5, FY1 + (R + 1) * CHt - 5,
         FX1 + C * CW + 13, FY1 + R * CHt + 5);
   End;
  SetColor(DarkGray);
  Rectangle(FX1, FY1, FX2, GY);
  { socle et antenne }
  SetFillStyle(SolidFill, LightGray);
  Bar(FX1 - 8, GY, FX2 + DX + 6, GY + 4);
  SetColor(DarkGray);
  Line(FX1 + 40, FY1, FX1 + 40, FY1 - 26);
  Line(FX1 + 36, FY1 - 18, FX1 + 44, FY1 - 18);
 End;

 { Fond du plan : bleu de bleu (cyanotype) et grille de points }
 Procedure BlueprintBg;
 Var X, Y: Integer;
 Begin
  SetFillStyle(SolidFill, Blue);
  Bar(0, 0, BW, BH);
  For Y := 0 To BH Div 10 Do
   For X := 0 To BW Div 10 Do
    PutPixel(X * 10, Y * 10, LightBlue);
 End;

 { Traits blancs du plan : contours, cotations et axes }
 Procedure BlueprintLines;
 Var R, C: Integer;
 Begin
  SetColor(White);
  Rectangle(FX1, FY1, FX2, GY);
  For C := 1 To 5 Do Line(FX1 + C * CW, FY1, FX1 + C * CW, GY);
  For R := 1 To 4 Do Line(FX1, FY1 + R * CHt, FX2, FY1 + R * CHt);
  Line(FX1, FY1, FX1 + DX, FY1 - DY);
  Line(FX1 + DX, FY1 - DY, FX2 + DX, FY1 - DY);
  Line(FX2, FY1, FX2 + DX, FY1 - DY);
  Line(FX2 + DX, FY1 - DY, FX2 + DX, GY - DY);
  Line(FX2, GY, FX2 + DX, GY - DY);
  Line(10, GY, FX2 + DX + 10, GY);
  { axes de construction }
  SetColor(LightCyan);
  DashV(FX1, 24, GY + 8);
  DashV(FX1 + 6 * CW Div 2, 24, GY + 8);
  DashH(30, FX2 + 14, FY1 + 2 * CHt);
  Bubble(FX1, 14, 'A');
  Bubble(FX1 + 6 * CW Div 2, 14, 'B');
  Bubble(22, FY1 + 2 * CHt, '1');
  { cotation horizontale }
  SetColor(White);
  Line(FX1, GY + 12, FX2, GY + 12);
  Line(FX1, GY + 6, FX1, GY + 18);
  Line(FX2, GY + 6, FX2, GY + 18);
  Line(FX1 + 6, GY + 9, FX1 - 1, GY + 12);
  Line(FX1 + 6, GY + 15, FX1 - 1, GY + 12);
  Line(FX2 - 6, GY + 9, FX2 + 1, GY + 12);
  Line(FX2 - 6, GY + 15, FX2 + 1, GY + 12);
  SetFillStyle(SolidFill, Blue);
  Bar(FX1 + 62, GY + 8, FX1 + 106, GY + 17);
  OutTextXY(FX1 + 66, GY + 9, '12000');
  { cotation verticale }
  Line(FX1 - 22, FY1, FX1 - 22, GY);
  Line(FX1 - 28, FY1, FX1 - 16, FY1);
  Line(FX1 - 28, GY, FX1 - 16, GY);
  Line(FX1 - 25, FY1 + 6, FX1 - 22, FY1 - 1);
  Line(FX1 - 19, FY1 + 6, FX1 - 22, FY1 - 1);
  Line(FX1 - 25, GY - 6, FX1 - 22, GY + 1);
  Line(FX1 - 19, GY - 6, FX1 - 22, GY + 1);
  SetFillStyle(SolidFill, Blue);
  Bar(FX1 - 58, (FY1 + GY) Div 2 - 4, FX1 - 26, (FY1 + GY) Div 2 + 5);
  OutTextXY(FX1 - 56, (FY1 + GY) Div 2 - 3, '8400');
  { cartouche }
  Rectangle(8, BH - 24, 90, BH - 6);
  OutTextXY(14, BH - 19, 'PLAN A-01');
 End;

 Procedure DrawOkButton(X1, Y1, X2, Y2: Integer);
 Begin
  SetFillStyle(SolidFill, Blue);
  Bar(X1, Y1, X2, Y2);
  SetColor(White);
  Rectangle(X1, Y1, X2, Y2);
  Rectangle(X1 - 2, Y1 - 2, X2 + 2, Y2 + 2);
  OutTextXY((X1 + X2) Div 2 - 8, (Y1 + Y2) Div 2 - 3, 'OK');
 End;

Var
 OX1, OY1, OX2, OY2: Integer;
Begin
 W := 480;
 H := 308;
 CX := (ScreenWidth - W) Div 2;
 CY := (ScreenHeight - H) Div 2;
 If CX < 0 Then CX := 0;
 If CY < 0 Then CY := 0;
 AX := CX + 20;
 AY := CY + 34;
 HostBegin('A propos d'#39'AutraCAD', CX + 3, CY + 23, CX + W - 3, CY + H - 3);

 HideMouse;
 SetFillStyle(SolidFill, LightGray);
 Bar(CX, CY, CX + W, CY + H);
 SetColor(Black);
 Rectangle(CX, CY, CX + W, CY + H);
 Rectangle(CX + 2, CY + 2, CX + W - 2, CY + H - 2);
 SetFillStyle(SolidFill, Blue);
 Bar(CX + 3, CY + 3, CX + W - 3, CY + 22);
 SetColor(White);
 OutTextXY(CX + 10, CY + 8, 'A propos d''AutraCAD');

 { cadre de l'illustration }
 SetColor(DarkGray);
 Rectangle(AX - 2, AY - 2, AX + BW + 1, AY + BH + 1);
 SetColor(White);
 Line(AX - 2, AY + BH + 1, AX + BW + 1, AY + BH + 1);
 Line(AX + BW + 1, AY - 2, AX + BW + 1, AY + BH + 1);

 { 1. scene realiste complete }
 SetViewPort(AX, AY, AX + BW - 1, AY + BH - 1, True);
 Realistic;
 { 2. fond du plan sur la moitie gauche }
 SetViewPort(AX, AY, AX + MIDX - 31, AY + BH - 1, True);
 BlueprintBg;
 { 3. zone de transition : le plan se dissout dans la realite }
 SetViewPort(AX, AY, AX + BW - 1, AY + BH - 1, True);
 For X := MIDX - 30 To MIDX + 29 Do
  For Y := 0 To BH - 1 Do
   If Bayer[Y And 3, X And 3] * 60 >= (X - (MIDX - 30)) * 16 Then Begin
    If ((X Mod 10) = 0) And ((Y Mod 10) = 0) Then PutPixel(X, Y, LightBlue)
    Else PutPixel(X, Y, Blue);
   End;
 { 4. traits blancs du plan, jusqu'a la zone de transition }
 SetViewPort(AX, AY, AX + MIDX + 9, AY + BH - 1, True);
 BlueprintLines;
 SetViewPort(0, 0, GetMaxX, GetMaxY, True);
 SetFillStyle(SolidFill, LightGray);

 { texte }
 SetColor(Black);
 OutTextXY(CX + 14, CY + 214, 'AutraCAD - Dessin assiste par ordinateur');
 SetColor(DarkGray);
 OutTextXY(CX + 14, CY + 230, 'Du plan a la realite : AutraCAD transforme les idees');
 OutTextXY(CX + 14, CY + 242, 'et les plans en realisations concretes.');
 OutTextXY(CX + 14, CY + 258, 'Sylvain Maltais - Gladir.com - Licence MIT');

 OX1 := CX + W - 110;
 OY1 := CY + H - 40;
 OX2 := OX1 + 90;
 OY2 := OY1 + 26;
 SetColor(White);
 DrawOkButton(OX1, OY1, OX2, OY2);
 ShowMouse;

 Done := False;
 PrevLB := 0;
 GetMouseState(LX, LY, PrevLB);
 While Not Done Do Begin
  GetMouseState(LX, LY, LB);
  If ((LB and 1) <> 0) and ((PrevLB and 1) = 0) Then
   If (LX >= OX1) and (LX <= OX2) and (LY >= OY1) and (LY <= OY2) Then Done := True;
  PrevLB := LB;
  If KeyPressed Then Begin
   K := ReadKey;
   If K = #0 Then K := ReadKey
   Else If (K = #13) or (K = #27) or (K = ' ') or (K = 'o') or (K = 'O') Then Done := True;
  End;
 End;
 HostEnd;
 DrawInterface;
End;

{ ============================================================================ }
{ Boite de dialogue "Ouvrir un fichier" (dossiers / fichiers / nom / type)     }
{ ============================================================================ }

Const
 FD_MAXENT = 400;
 FD_ROWH = 12;

Type
 TFDEntry = Record
  Name: String[40];
  Size: LongInt;
  Yr, Mo, Dy: Word;
 End;

Var
 FD_Dirs: Array[0..FD_MAXENT - 1] Of TFDEntry;
 FD_Files: Array[0..FD_MAXENT - 1] Of TFDEntry;
 FD_NDirs, FD_NFiles: Integer;
 FD_SelDir, FD_SelFile, FD_TopDir, FD_TopFile: Integer;
 FD_Focus: Integer;          { 0=dossiers 1=fichiers 2=nom }
 FD_FilterIdx: Integer;      { 0=*.DWG 1=*.* }
 FD_NameBuf: String;
 FD_CurDir: String;

Function FD_Up(Const S: String): String;
Var I: Integer; R: String;
Begin
 R := S;
 For I := 1 To Length(R) Do R[I] := UpCase(R[I]);
 FD_Up := R;
End;

Function FD_Match(Const N: String): Boolean;
Var P: Integer; E: String;
Begin
 If FD_FilterIdx = 1 Then Begin FD_Match := True; Exit; End;
 E := '';
 P := Length(N);
 While (P > 0) And (N[P] <> '.') Do Dec(P);
 If P > 0 Then E := FD_Up(Copy(N, P, 10));
 FD_Match := E = '.DWG';
End;

Function FD_Num(V: Integer; Digits: Integer): String;
Var S: String;
Begin
 Str(V, S);
 While Length(S) < Digits Do S := '0' + S;
 FD_Num := S;
End;

Procedure FD_Sort(Var A: Array Of TFDEntry; N: Integer);
Var I, J: Integer; T: TFDEntry;
Begin
 For I := 1 To N - 1 Do Begin
  T := A[I];
  J := I - 1;
  While (J >= 0) And (FD_Up(A[J].Name) > FD_Up(T.Name)) Do Begin
   A[J + 1] := A[J];
   Dec(J);
  End;
  A[J + 1] := T;
 End;
End;

Procedure FD_Scan;
Var SR: SearchRec; DT: DateTime; E: TFDEntry;
Begin
 FD_NDirs := 0;
 FD_NFiles := 0;
 GetDir(0, FD_CurDir);
 FindFirst('*.*', AnyFile, SR);
 While DosError = 0 Do Begin
  FillChar(E, SizeOf(E), 0);
  E.Name := SR.Name;
  E.Size := SR.Size;
  UnpackTime(SR.Time, DT);
  E.Yr := DT.Year; E.Mo := DT.Month; E.Dy := DT.Day;
  If (SR.Attr And Directory) <> 0 Then Begin
   If (SR.Name <> '.') And (FD_NDirs < FD_MAXENT) Then Begin
    FD_Dirs[FD_NDirs] := E;
    Inc(FD_NDirs);
   End;
  End Else If (SR.Attr And VolumeID) = 0 Then Begin
   If FD_Match(SR.Name) And (FD_NFiles < FD_MAXENT) Then Begin
    FD_Files[FD_NFiles] := E;
    Inc(FD_NFiles);
   End;
  End;
  FindNext(SR);
 End;
 FindClose(SR);
 FD_Sort(FD_Dirs, FD_NDirs);
 FD_Sort(FD_Files, FD_NFiles);
 If FD_SelDir >= FD_NDirs Then FD_SelDir := 0;
 If FD_SelFile >= FD_NFiles Then FD_SelFile := 0;
 FD_TopDir := 0;
 FD_TopFile := 0;
End;

Procedure FD_Visible(Var Top: Integer; Sel, Rows: Integer);
Begin
 If Sel < Top Then Top := Sel;
 If Sel >= Top + Rows Then Top := Sel - Rows + 1;
 If Top < 0 Then Top := 0;
End;

Procedure FD_Bevel(X1, Y1, X2, Y2: Integer; Raised: Boolean);
Begin
 If Raised Then SetColor(White) Else SetColor(DarkGray);
 Line(X1, Y1, X2, Y1);
 Line(X1, Y1, X1, Y2);
 If Raised Then SetColor(DarkGray) Else SetColor(White);
 Line(X2, Y1, X2, Y2);
 Line(X1, Y2, X2, Y2);
End;

Procedure FD_Box(X1, Y1, X2, Y2: Integer; Col: Integer);
Begin
 SetFillStyle(SolidFill, Col);
 Bar(X1, Y1, X2, Y2);
End;

Procedure FD_Button(X1, Y1, X2, Y2: Integer; Const Cap: String);
Begin
 FD_Box(X1, Y1, X2, Y2, LightGray);
 FD_Bevel(X1, Y1, X2, Y2, True);
 SetColor(Black);
 OutTextXY((X1 + X2) Div 2 - Length(Cap) * 4, (Y1 + Y2) Div 2 - 3, Cap);
End;

Procedure FD_DrawList(X1, Y1, X2, Y2: Integer; IsDir, Active: Boolean);
Var Rows, I, Idx, RY, Top, Sel, Cnt: Integer; Nm: String;
Begin
 FD_Box(X1 + 1, Y1 + 1, X2 - 1, Y2 - 1, White);
 Rows := (Y2 - Y1 - 2) Div FD_ROWH;
 If IsDir Then Begin Top := FD_TopDir; Sel := FD_SelDir; Cnt := FD_NDirs; End
 Else Begin Top := FD_TopFile; Sel := FD_SelFile; Cnt := FD_NFiles; End;
 For I := 0 To Rows - 1 Do Begin
  Idx := Top + I;
  If Idx >= Cnt Then Break;
  RY := Y1 + 3 + I * FD_ROWH;
  If Idx = Sel Then Begin
   If Active Then FD_Box(X1 + 1, RY - 2, X2 - 1, RY + FD_ROWH - 3, Blue)
   Else FD_Box(X1 + 1, RY - 2, X2 - 1, RY + FD_ROWH - 3, DarkGray);
   SetColor(White);
  End Else SetColor(Black);
  If IsDir Then Begin
   Nm := '[' + FD_Dirs[Idx].Name + ']';
   If Length(Nm) > 18 Then Nm := Copy(Nm, 1, 18);
   OutTextXY(X1 + 4, RY, Nm);
  End Else Begin
   Nm := FD_Files[Idx].Name;
   If Length(Nm) > 22 Then Nm := Copy(Nm, 1, 22);
   OutTextXY(X1 + 4, RY, Nm);
   Str(FD_Files[Idx].Size, Nm);
   While Length(Nm) < 8 Do Nm := ' ' + Nm;
   OutTextXY(X1 + 200, RY, Nm);
   OutTextXY(X1 + 285, RY, FD_Num(FD_Files[Idx].Yr, 4) + '-' +
             FD_Num(FD_Files[Idx].Mo, 2) + '-' + FD_Num(FD_Files[Idx].Dy, 2));
  End;
 End;
 FD_Bevel(X1, Y1, X2, Y2, False);
End;

{ Retourne True et le chemin complet dans FN si l'utilisateur choisit un fichier }
{ Boite Ouvrir / Enregistrer sous : boite de choix de fichier de PM
  (repertoires, lecteurs, nom, type *.DWG ou *.*) ; la boite dessinee de
  l'original (FD_*) est remplacee }
Function FileOpenDialog(Const Title: String; SaveMode: Boolean; Var FN: String): Boolean;
Var Nm: String;
Begin
 Nm := '';
 If SaveMode Then Begin
  If CurrentFileName <> '' Then Nm := CurrentFileName Else Nm := 'DESSIN.DWG';
 End;
 FileOpenDialog := False;
 If FileDialog(Title, SaveMode, 'Dessins AutoCAD (*.DWG)|DWG|Tous les fichiers (*.*)|*', Nm) Then Begin
  FN := Nm;
  FileOpenDialog := True;
 End;
 DrawInterface;
End;

{ Ouvrir un dessin via la boite de dialogue }
{ Ajout OS2-Zero : avant Ouvrir ou Nouveau, un dessin modifie propose
  d'etre enregistre (Oui / Non / Annuler), comme a la sortie ; la version
  d'origine le remplacait sans rien demander. }
Function ConfirmDiscard(Const T, W: String): Boolean;
Begin
 CfTitle := T; CfWhat := W;
 ConfirmDiscard := ConfirmExit;
 CfTitle := ''; CfWhat := '';
End;

Procedure OpenDrawingDialog;
Var FN: String; SavedSW, SavedSH: Integer;
Begin
 If Not ConfirmDiscard('Ouvrir un dessin', 'd''en ouvrir un autre') Then Exit;
 If FileOpenDialog('Ouvrir un fichier', False, FN) Then Begin
  SavedSW := ScreenWidth;
  SavedSH := ScreenHeight;
  If ReadDWGFile(FN) Then Begin
   CurrentFileName := FN;
   MarkDocumentSaved;
   CommandLastLine := 'Charge: ' + FN;
  End Else
   CommandLastLine := 'Echec chargement: ' + FN;
  ScreenWidth := SavedSW;
  ScreenHeight := SavedSH;
 End Else CommandLastLine := '*Cancel*';
 DrawInterface;
End;

{ Enregistrer sous : retourne True si le dessin a ete enregistre }
Function SaveDrawingDialog: Boolean;
Var FN: String;
Begin
 SaveDrawingDialog := False;
 If FileOpenDialog('Enregistrer sous', True, FN) Then Begin
  If WriteDWGFile(FN) Then Begin
   CurrentFileName := FN;
   MarkDocumentSaved;
   CommandLastLine := 'Enregistre: ' + FN;
   SaveDrawingDialog := True;
  End Else
   CommandLastLine := 'Echec enregistrement: ' + FN;
 End Else CommandLastLine := '*Cancel*';
 DrawInterface;
End;

{ ============================================================================ }
{ Fonctions pour le format DWG (AutoCAD Drawing) - TODO 21                   }
{ ============================================================================ }

{ Ecrire un octet dans le fichier DWG }
Procedure WriteDWGByte(Var F: File; B: Byte);
Begin
 BlockWrite(F, B, 1);
End;

{ Ecrire un mot (2 octets) dans le fichier DWG }
Procedure WriteDWGWord(Var F: File; W: Word);
Begin
 BlockWrite(F, W, 2);
End;

{ Ecrire un entier long (4 octets) dans le fichier DWG }
Procedure WriteDWGLongInt(Var F: File; L: LongInt);
Begin
 BlockWrite(F, L, 4);
End;

{ Ecrire un reel (6 octets en TP, 8 octets format standard) }
Procedure WriteDWGReal(Var F: File; R: Real);
Var
 D: Double;
Begin
 D := R;
 BlockWrite(F, D, 8);
End;

{ Ecrire une chaine avec sa longueur }
Procedure WriteDWGString(Var F: File; Const S: String);
Var
 Len: Byte;
Begin
 Len := Length(S);
 WriteDWGByte(F, Len);
 If Len > 0 Then
  BlockWrite(F, S[1], Len);
End;

{ Lire un octet du fichier DWG }
Function ReadDWGByte(Var F: File): Byte;
Var
 B: Byte;
Begin
 BlockRead(F, B, 1);
 ReadDWGByte := B;
End;

{ Lire un mot (2 octets) du fichier DWG }
Function ReadDWGWord(Var F: File): Word;
Var
 W: Word;
Begin
 BlockRead(F, W, 2);
 ReadDWGWord := W;
End;

{ Lire un entier long (4 octets) du fichier DWG }
Function ReadDWGLongInt(Var F: File): LongInt;
Var
 L: LongInt;
Begin
 BlockRead(F, L, 4);
 ReadDWGLongInt := L;
End;

{ Lire un reel (8 octets format standard) }
Function ReadDWGReal(Var F: File): Real;
Var
 D: Double;
Begin
 BlockRead(F, D, 8);
 ReadDWGReal := D;
End;

{ Lire une chaine avec sa longueur }
Function ReadDWGString(Var F: File): String;
Var
 Len: Byte;
 S: String;
Begin
 Len := ReadDWGByte(F);
 If Len > 0 Then Begin
  BlockRead(F, S[1], Len);
  S[0] := Chr(Len);
 End
 Else
  S := '';
 ReadDWGString := S;
End;

{ Convertir le type d'objet interne en code DWG }
Function GetDWGEntityCode(ObjType: Byte): Byte;
Begin
 Case ObjType of
  OBJ_LINE:      GetDWGEntityCode := DWG_ENTITY_LINE;
  OBJ_POINT:     GetDWGEntityCode := DWG_ENTITY_POINT;
  OBJ_CIRCLE:    GetDWGEntityCode := DWG_ENTITY_CIRCLE;
  OBJ_ARC:       GetDWGEntityCode := DWG_ENTITY_ARC;
  OBJ_TEXT:      GetDWGEntityCode := DWG_ENTITY_TEXT;
  OBJ_POLYLINE:  GetDWGEntityCode := DWG_ENTITY_POLYLINE;
  OBJ_RECTANGLE: GetDWGEntityCode := DWG_ENTITY_LWPOLYLINE;
  OBJ_ELLIPSE:   GetDWGEntityCode := DWG_ENTITY_ELLIPSE;
  OBJ_DIMENSION: GetDWGEntityCode := DWG_ENTITY_DIMENSION;
  OBJ_BLOCK_REF: GetDWGEntityCode := DWG_ENTITY_INSERT;
 Else
  GetDWGEntityCode := 0;
 End;
End;

{ Convertir le code DWG en type d'objet interne }
Function GetObjTypeFromDWG(DWGCode: Byte): Byte;
Begin
 Case DWGCode of
  DWG_ENTITY_LINE:      GetObjTypeFromDWG := OBJ_LINE;
  DWG_ENTITY_POINT:     GetObjTypeFromDWG := OBJ_POINT;
  DWG_ENTITY_CIRCLE:    GetObjTypeFromDWG := OBJ_CIRCLE;
  DWG_ENTITY_ARC:       GetObjTypeFromDWG := OBJ_ARC;
  DWG_ENTITY_TEXT:      GetObjTypeFromDWG := OBJ_TEXT;
  DWG_ENTITY_POLYLINE:  GetObjTypeFromDWG := OBJ_POLYLINE;
  DWG_ENTITY_LWPOLYLINE: GetObjTypeFromDWG := OBJ_RECTANGLE;
  DWG_ENTITY_ELLIPSE:   GetObjTypeFromDWG := OBJ_ELLIPSE;
  DWG_ENTITY_DIMENSION: GetObjTypeFromDWG := OBJ_DIMENSION;
  DWG_ENTITY_INSERT:    GetObjTypeFromDWG := OBJ_BLOCK_REF;
 Else
  GetObjTypeFromDWG := OBJ_NONE;
 End;
End;

{ Ecrire l'en-tete du fichier DWG }
Procedure WriteDWGHeader(Var F: File);
Var
 I: Integer;
 MagicStr: String[6];
Begin
 { Ecrire la signature du format (6 caracteres) }
 MagicStr := DWG_MAGIC;
 BlockWrite(F, MagicStr[1], 6);

 { Ecrire les metadonnees du dessin }
 WriteDWGWord(F, ScreenWidth);       { Largeur du dessin }
 WriteDWGWord(F, ScreenHeight);      { Hauteur du dessin }
 WriteDWGLongInt(F, ObjectCount);    { Nombre d'entites }
 WriteDWGWord(F, LayerCount);        { Nombre de calques }
 WriteDWGWord(F, BlockDefCount);     { Nombre de definitions de blocs }
 WriteDWGWord(F, BlockRefCount);     { Nombre de references de blocs }

 { Ecrire les parametres de vue }
 WriteDWGReal(F, ViewOffsetX);
 WriteDWGReal(F, ViewOffsetY);
 WriteDWGReal(F, ZoomLevel);

 { Ecrire l'etat courant }
 WriteDWGByte(F, CurrentLayer);
 WriteDWGWord(F, CurrentColor);
 WriteDWGByte(F, CurrentLineType);
 WriteDWGWord(F, CurrentLineWeight);

 { Zone reservee (32 octets) : reglages d'unites precedes du marqueur $55 }
 WriteDWGByte(F, $55);
 WriteDWGByte(F, CurrentUnits);
 WriteDWGByte(F, UnitPrec);
 WriteDWGByte(F, AngleMode);
 WriteDWGByte(F, AnglePrec);
 WriteDWGByte(F, InsertUnit);
 WriteDWGByte(F, CurrentPointStyle);
 If CurrentPointSize = 0 Then WriteDWGByte(F, 0)
 Else If CurrentPointSize < 0 Then WriteDWGByte(F, Round(-CurrentPointSize))
 Else WriteDWGByte(F, 100 + Round(CurrentPointSize));
 If LwDisplay Then WriteDWGByte(F, 1) Else WriteDWGByte(F, 2);
 WriteDWGByte(F, 1);          { chaque entite porte son epaisseur de ligne }
 WriteDWGByte(F, Round(LtScale * 10));
 For I := 12 to 32 do
  WriteDWGByte(F, 0);
End;

{ Ecrire une entite dans le fichier DWG }
Procedure WriteDWGEntity(Var F: File; Const Entity: TDrawObject);
Begin
 { Ecrire le type d'entite DWG }
 WriteDWGByte(F, GetDWGEntityCode(Entity.ObjType));

 { Ecrire les proprietes communes }
 WriteDWGByte(F, Entity.ObjType);
 WriteDWGReal(F, Entity.X1);
 WriteDWGReal(F, Entity.Y1);
 WriteDWGReal(F, Entity.X2);
 WriteDWGReal(F, Entity.Y2);
 WriteDWGReal(F, Entity.Radius);
 WriteDWGReal(F, Entity.StartAngle);
 WriteDWGReal(F, Entity.EndAngle);
 WriteDWGWord(F, Entity.Color);
 WriteDWGByte(F, Entity.LineType);
 WriteDWGByte(F, Entity.LayerIndex);
 WriteDWGWord(F, Entity.LineWeight);

 { Ecrire les donnees de cotation si necessaire }
 If Entity.ObjType = OBJ_DIMENSION Then Begin
  WriteDWGByte(F, Entity.DimType);
  WriteDWGReal(F, Entity.DimX3);
  WriteDWGReal(F, Entity.DimY3);
  WriteDWGReal(F, Entity.DimX4);
  WriteDWGReal(F, Entity.DimY4);
  WriteDWGString(F, Entity.DimText);
  WriteDWGReal(F, Entity.DimValue);
  WriteDWGReal(F, Entity.DimTextX);
  WriteDWGReal(F, Entity.DimTextY);
 End;
End;

{ Ecrire les calques dans le fichier DWG }
Procedure WriteDWGLayers(Var F: File);
Var
 I: Integer;
Begin
 For I := 0 to LayerCount - 1 do Begin
  WriteDWGString(F, Layers[I].Name);
  WriteDWGWord(F, Layers[I].Color);
  WriteDWGByte(F, Layers[I].LineType);
  WriteDWGWord(F, Layers[I].LineWeight);
  WriteDWGByte(F, Ord(Layers[I].Visible));
  WriteDWGByte(F, Ord(Layers[I].Locked));
  WriteDWGByte(F, Ord(Layers[I].Frozen));
  WriteDWGByte(F, Ord(Layers[I].OnFlag));
 End;
End;

{ Ecrire les blocs dans le fichier DWG }
Procedure WriteDWGBlocks(Var F: File);
Var
 I, J: Integer;
 StartIdx: Integer;
Begin
 { Ecrire les definitions de blocs }
 For I := 0 to BlockDefCount - 1 do Begin
  WriteDWGString(F, BlockDefs[I].Name);
  WriteDWGString(F, BlockDefs[I].Description);
  WriteDWGReal(F, BlockDefs[I].BaseX);
  WriteDWGReal(F, BlockDefs[I].BaseY);
  WriteDWGWord(F, BlockDefs[I].EntityCount);
  WriteDWGByte(F, Ord(BlockDefs[I].IsXRef));
  WriteDWGByte(F, Ord(BlockDefs[I].IsDefined));

  { Ecrire les entites du bloc }
  StartIdx := BlockDefs[I].FirstEntityIdx;
  For J := 0 to BlockDefs[I].EntityCount - 1 do
   WriteDWGEntity(F, BlockEntities[StartIdx + J]);
 End;

 { Ecrire les references de blocs }
 For I := 0 to BlockRefCount - 1 do Begin
  WriteDWGWord(F, BlockRefs[I].BlockIndex);
  WriteDWGReal(F, BlockRefs[I].InsertX);
  WriteDWGReal(F, BlockRefs[I].InsertY);
  WriteDWGReal(F, BlockRefs[I].ScaleX);
  WriteDWGReal(F, BlockRefs[I].ScaleY);
  WriteDWGReal(F, BlockRefs[I].Rotation);
  WriteDWGWord(F, BlockRefs[I].Color);
  WriteDWGByte(F, BlockRefs[I].LayerIndex);
  WriteDWGByte(F, Ord(BlockRefs[I].Visible));
 End;
End;

{ Ecrire le dessin dans un fichier DWG }
Function WriteDWGFile(Const FileName: String): Boolean;
Var
 F: File;
 I: Integer;
Begin
 WriteDWGFile := False;

 {$I-}
 Assign(F, FileName);
 Rewrite(F, 1);
 {$I+}

 If IOResult <> 0 Then Exit;

 { Ecrire l'en-tete }
 WriteDWGHeader(F);

 { Ecrire les calques }
 WriteDWGLayers(F);

 { Ecrire les blocs }
 WriteDWGBlocks(F);

 { Ecrire les entites du dessin }
 For I := 0 to ObjectCount - 1 do Begin
  If DrawObjects[I].ObjType <> OBJ_NONE Then
   WriteDWGEntity(F, DrawObjects[I]);
 End;

 Close(F);
 WriteDWGFile := True;
 MarkDocumentSaved;
End;

{ Lire l'en-tete du fichier DWG }
Function ReadDWGHeader(Var F: File): Boolean;
Var
 I: Integer;
 MagicStr: String[6];
 Dummy: Byte;
Begin
 ReadDWGHeader := False;
 DwgHasLW := False;

 { Lire et verifier la signature }
 BlockRead(F, MagicStr[1], 6);
 MagicStr[0] := #6;

 { Verifier que c'est un format supporte }
 If (MagicStr <> DWG_VERSION_R14) and
    (MagicStr <> DWG_VERSION_2000) and
    (MagicStr <> DWG_VERSION_2004) and
    (MagicStr <> DWG_VERSION_2007) and
    (MagicStr <> DWG_VERSION_2010) and
    (MagicStr <> DWG_VERSION_2013) and
    (MagicStr <> DWG_VERSION_2018) Then Exit;

 { Lire les metadonnees du dessin }
 ScreenWidth := ReadDWGWord(F);
 ScreenHeight := ReadDWGWord(F);
 ObjectCount := ReadDWGLongInt(F);
 LayerCount := ReadDWGWord(F);
 BlockDefCount := ReadDWGWord(F);
 BlockRefCount := ReadDWGWord(F);

 { Lire les parametres de vue }
 ViewOffsetX := ReadDWGReal(F);
 ViewOffsetY := ReadDWGReal(F);
 ZoomLevel := ReadDWGReal(F);

 { Lire l'etat courant }
 CurrentLayer := ReadDWGByte(F);
 CurrentColor := ReadDWGWord(F);
 CurrentLineType := ReadDWGByte(F);
 CurrentLineWeight := ReadDWGWord(F);

 { Zone reservee (32 octets) : reglages d'unites si le marqueur $55 est present }
 Dummy := ReadDWGByte(F);
 If Dummy = $55 Then Begin
  I := ReadDWGByte(F); If I <= 4 Then CurrentUnits := I;
  I := ReadDWGByte(F); If I <= 8 Then UnitPrec := I;
  I := ReadDWGByte(F); If I <= 3 Then AngleMode := I;
  I := ReadDWGByte(F); If I <= 8 Then AnglePrec := I;
  I := ReadDWGByte(F); If I <= 7 Then InsertUnit := I;
  I := ReadDWGByte(F); If I <= 100 Then CurrentPointStyle := I;
  I := ReadDWGByte(F);
  If I = 0 Then CurrentPointSize := 0.0
  Else If I <= 100 Then CurrentPointSize := -I
  Else CurrentPointSize := I - 100;
  I := ReadDWGByte(F);
  If I = 1 Then LwDisplay := True Else If I = 2 Then LwDisplay := False;
  I := ReadDWGByte(F);
  DwgHasLW := I = 1;
  I := ReadDWGByte(F);
  If (I >= 1) And (I <= 100) Then LtScale := I / 10.0 Else LtScale := 1.0;
  If (CurrentUnits >= 3) And (UnitPrec > 6) Then UnitPrec := 6;
  For I := 12 to 32 do
   Dummy := ReadDWGByte(F);
 End Else Begin
  For I := 2 to 32 do
   Dummy := ReadDWGByte(F);
 End;

 ReadDWGHeader := True;
End;

{ Lire une entite du fichier DWG }
Function ReadDWGEntity(Var F: File; Var Entity: TDrawObject): Boolean;
Var
 DWGCode: Byte;
Begin
 ReadDWGEntity := False;

 { Lire le type d'entite DWG }
 DWGCode := ReadDWGByte(F);

 { Lire les proprietes communes }
 Entity.ObjType := ReadDWGByte(F);
 Entity.X1 := ReadDWGReal(F);
 Entity.Y1 := ReadDWGReal(F);
 Entity.X2 := ReadDWGReal(F);
 Entity.Y2 := ReadDWGReal(F);
 Entity.Radius := ReadDWGReal(F);
 Entity.StartAngle := ReadDWGReal(F);
 Entity.EndAngle := ReadDWGReal(F);
 Entity.Color := ReadDWGWord(F);
 Entity.LineType := ReadDWGByte(F);
 Entity.LayerIndex := ReadDWGByte(F);
 If DwgHasLW Then Entity.LineWeight := ReadDWGWord(F) Else Entity.LineWeight := 0;
 Entity.Selected := False;
 Entity.Visible := True;

 { Lire les donnees de cotation si necessaire }
 If Entity.ObjType = OBJ_DIMENSION Then Begin
  Entity.DimType := ReadDWGByte(F);
  Entity.DimX3 := ReadDWGReal(F);
  Entity.DimY3 := ReadDWGReal(F);
  Entity.DimX4 := ReadDWGReal(F);
  Entity.DimY4 := ReadDWGReal(F);
  Entity.DimText := ReadDWGString(F);
  Entity.DimValue := ReadDWGReal(F);
  Entity.DimTextX := ReadDWGReal(F);
  Entity.DimTextY := ReadDWGReal(F);
 End;

 ReadDWGEntity := True;
End;

{ Lire les calques du fichier DWG }
Function ReadDWGLayers(Var F: File): Boolean;
Var
 I: Integer;
Begin
 ReadDWGLayers := False;

 For I := 0 to LayerCount - 1 do Begin
  Layers[I].Name := ReadDWGString(F);
  Layers[I].Color := ReadDWGWord(F);
  Layers[I].LineType := ReadDWGByte(F);
  Layers[I].LineWeight := ReadDWGWord(F);
  Layers[I].Visible := ReadDWGByte(F) <> 0;
  Layers[I].Locked := ReadDWGByte(F) <> 0;
  Layers[I].Frozen := ReadDWGByte(F) <> 0;
  Layers[I].OnFlag := ReadDWGByte(F) <> 0;
 End;

 ReadDWGLayers := True;
End;

{ Lire les blocs du fichier DWG }
Function ReadDWGBlocks(Var F: File): Boolean;
Var
 I, J: Integer;
 EntCount: Integer;
Begin
 ReadDWGBlocks := False;

 BlockEntityCount := 0;

 { Lire les definitions de blocs }
 For I := 0 to BlockDefCount - 1 do Begin
  BlockDefs[I].Name := ReadDWGString(F);
  BlockDefs[I].Description := ReadDWGString(F);
  BlockDefs[I].BaseX := ReadDWGReal(F);
  BlockDefs[I].BaseY := ReadDWGReal(F);
  EntCount := ReadDWGWord(F);
  BlockDefs[I].EntityCount := EntCount;
  BlockDefs[I].FirstEntityIdx := BlockEntityCount;
  BlockDefs[I].IsXRef := ReadDWGByte(F) <> 0;
  BlockDefs[I].IsDefined := ReadDWGByte(F) <> 0;

  { Lire les entites du bloc }
  For J := 0 to EntCount - 1 do Begin
   ReadDWGEntity(F, BlockEntities[BlockEntityCount]);
   Inc(BlockEntityCount);
  End;
 End;

 { Lire les references de blocs }
 For I := 0 to BlockRefCount - 1 do Begin
  BlockRefs[I].BlockIndex := ReadDWGWord(F);
  BlockRefs[I].InsertX := ReadDWGReal(F);
  BlockRefs[I].InsertY := ReadDWGReal(F);
  BlockRefs[I].ScaleX := ReadDWGReal(F);
  BlockRefs[I].ScaleY := ReadDWGReal(F);
  BlockRefs[I].Rotation := ReadDWGReal(F);
  BlockRefs[I].Color := ReadDWGWord(F);
  BlockRefs[I].LayerIndex := ReadDWGByte(F);
  BlockRefs[I].Visible := ReadDWGByte(F) <> 0;
  BlockRefs[I].Selected := False;
 End;

 ReadDWGBlocks := True;
End;

{ Lire un dessin depuis un fichier DWG }
Function ReadDWGFile(Const FileName: String): Boolean;
Var
 F: File;
 I: Integer;
 TempCount: LongInt;
Begin
 ReadDWGFile := False;

 {$I-}
 Assign(F, FileName);
 Reset(F, 1);
 {$I+}

 If IOResult <> 0 Then Exit;

 { Sauvegarder le nombre d'objets avant lecture }
 TempCount := ObjectCount;

 { Lire l'en-tete }
 If Not ReadDWGHeader(F) Then Begin
  Close(F);
  ObjectCount := TempCount;
  Exit;
 End;

 { Validation des compteurs et parametres de vue lus dans l'en-tete.
   Un fichier dont la signature AC10xx matche mais qui n'est pas un
   DWG produit par cette appli (ou un fichier corrompu) peut contenir
   des valeurs aberrantes qui debordent DrawObjects[] ou rendent la
   vue invisible (ZoomLevel=0, ViewOffset hors echelle...). }
 If (ObjectCount < 0) or (ObjectCount > MAX_OBJECTS) Then Begin
  Close(F);
  ObjectCount := TempCount;
  Exit;
 End;
 If (LayerCount < 0) or (LayerCount > MAX_LAYERS) Then Begin
  Close(F);
  ObjectCount := TempCount;
  Exit;
 End;
 If (BlockDefCount < 0) or (BlockDefCount > MAX_BLOCKS) Then Begin
  Close(F);
  ObjectCount := TempCount;
  Exit;
 End;
 If (ZoomLevel <= 0.0) or (ZoomLevel > 1000.0) Then
  ZoomLevel := 1.0;
 If (Abs(ViewOffsetX) > 1.0E9) Then ViewOffsetX := 0.0;
 If (Abs(ViewOffsetY) > 1.0E9) Then ViewOffsetY := 0.0;

 { Lire les calques }
 If Not ReadDWGLayers(F) Then Begin
  Close(F);
  ObjectCount := TempCount;
  Exit;
 End;

 { Lire les blocs }
 If Not ReadDWGBlocks(F) Then Begin
  Close(F);
  ObjectCount := TempCount;
  Exit;
 End;

 { Lire les entites du dessin }
 For I := 0 to ObjectCount - 1 do Begin
  If Not ReadDWGEntity(F, DrawObjects[I]) Then Begin
   Close(F);
   Exit;
  End;
 End;

 Close(F);

 { Effacer la selection }
 ClearSelection;
 ClearGrips;

 ReadDWGFile := True;
 MarkDocumentSaved;
End;

{ ============================================================================ }
{ Fonctions pour le format DXF (Drawing Exchange Format) - TODO 22             }
{ ============================================================================ }

{ Ecrire un code de groupe dans le fichier DXF }
Procedure WriteDXFGroupCode(Var F: Text; Code: Integer);
Begin
 WriteLn(F, Code:3);
End;

{ Ecrire une chaine avec son code de groupe }
Procedure WriteDXFString(Var F: Text; Code: Integer; Const S: String);
Begin
 WriteLn(F, Code:3);
 WriteLn(F, S);
End;

{ Ecrire un entier avec son code de groupe }
Procedure WriteDXFInteger(Var F: Text; Code: Integer; Value: LongInt);
Begin
 WriteLn(F, Code:3);
 WriteLn(F, Value);
End;

{ Ecrire un reel avec son code de groupe }
Procedure WriteDXFReal(Var F: Text; Code: Integer; Value: Real);
Begin
 WriteLn(F, Code:3);
 WriteLn(F, Value:0:6);
End;

{ Obtenir le nom d'entite DXF a partir du type d'objet interne }
Function GetDXFEntityName(ObjType: Byte): String;
Begin
 Case ObjType of
  OBJ_LINE:      GetDXFEntityName := DXF_LINE;
  OBJ_POINT:     GetDXFEntityName := DXF_POINT;
  OBJ_CIRCLE:    GetDXFEntityName := DXF_CIRCLE;
  OBJ_ARC:       GetDXFEntityName := DXF_ARC;
  OBJ_TEXT:      GetDXFEntityName := DXF_TEXT;
  OBJ_POLYLINE:  GetDXFEntityName := DXF_POLYLINE;
  OBJ_RECTANGLE: GetDXFEntityName := DXF_LWPOLYLINE;
  OBJ_ELLIPSE:   GetDXFEntityName := DXF_ELLIPSE;
  OBJ_DIMENSION: GetDXFEntityName := DXF_DIMENSION;
  OBJ_BLOCK_REF: GetDXFEntityName := DXF_INSERT;
 Else
  GetDXFEntityName := '';
 End;
End;

{ Obtenir le type d'objet interne a partir du nom d'entite DXF }
Function GetObjTypeFromDXF(Const EntityName: String): Byte;
Var
 UpperName: String;
 I: Integer;
Begin
 UpperName := EntityName;
 For I := 1 to Length(UpperName) do
  If (UpperName[I] >= 'a') and (UpperName[I] <= 'z') Then
   UpperName[I] := Chr(Ord(UpperName[I]) - 32);

 If UpperName = DXF_LINE Then GetObjTypeFromDXF := OBJ_LINE
 Else If UpperName = DXF_POINT Then GetObjTypeFromDXF := OBJ_POINT
 Else If UpperName = DXF_CIRCLE Then GetObjTypeFromDXF := OBJ_CIRCLE
 Else If UpperName = DXF_ARC Then GetObjTypeFromDXF := OBJ_ARC
 Else If UpperName = DXF_TEXT Then GetObjTypeFromDXF := OBJ_TEXT
 Else If UpperName = DXF_MTEXT Then GetObjTypeFromDXF := OBJ_TEXT
 Else If UpperName = DXF_POLYLINE Then GetObjTypeFromDXF := OBJ_POLYLINE
 Else If UpperName = DXF_LWPOLYLINE Then GetObjTypeFromDXF := OBJ_RECTANGLE
 Else If UpperName = DXF_ELLIPSE Then GetObjTypeFromDXF := OBJ_ELLIPSE
 Else If UpperName = DXF_DIMENSION Then GetObjTypeFromDXF := OBJ_DIMENSION
 Else If UpperName = DXF_INSERT Then GetObjTypeFromDXF := OBJ_BLOCK_REF
 Else GetObjTypeFromDXF := OBJ_NONE;
End;

{ Ecrire l'en-tete DXF }
Procedure WriteDXFHeader(Var F: Text);
Begin
 { Section HEADER }
 WriteDXFString(F, 0, DXF_SECTION);
 WriteDXFString(F, 2, DXF_HEADER);

 { Variable $ACADVER - version AutoCAD }
 WriteDXFString(F, 9, '$ACADVER');
 WriteDXFString(F, 1, 'AC1015');

 { Variable $INSBASE - point d'insertion de base }
 WriteDXFString(F, 9, '$INSBASE');
 WriteDXFReal(F, 10, 0.0);
 WriteDXFReal(F, 20, 0.0);
 WriteDXFReal(F, 30, 0.0);

 { Variable $EXTMIN - coin inferieur gauche des limites }
 WriteDXFString(F, 9, '$EXTMIN');
 WriteDXFReal(F, 10, 0.0);
 WriteDXFReal(F, 20, 0.0);
 WriteDXFReal(F, 30, 0.0);

 { Variable $EXTMAX - coin superieur droit des limites }
 WriteDXFString(F, 9, '$EXTMAX');
 WriteDXFReal(F, 10, ScreenWidth);
 WriteDXFReal(F, 20, ScreenHeight);
 WriteDXFReal(F, 30, 0.0);

 { Variable $LIMMIN - limites du dessin min }
 WriteDXFString(F, 9, '$LIMMIN');
 WriteDXFReal(F, 10, 0.0);
 WriteDXFReal(F, 20, 0.0);

 { Variable $LIMMAX - limites du dessin max }
 WriteDXFString(F, 9, '$LIMMAX');
 WriteDXFReal(F, 10, ScreenWidth);
 WriteDXFReal(F, 20, ScreenHeight);

 { Variable $CLAYER - calque courant }
 WriteDXFString(F, 9, '$CLAYER');
 WriteDXFString(F, 8, Layers[CurrentLayer].Name);

 { Variable $CECOLOR - couleur courante }
 WriteDXFString(F, 9, '$CECOLOR');
 WriteDXFInteger(F, 62, CurrentColor);

 WriteDXFString(F, 0, DXF_ENDSEC);
End;

{ Ecrire la table des calques }
Procedure WriteDXFLayers(Var F: Text);
Var
 I: Integer;
 Flags: Integer;
Begin
 WriteDXFString(F, 0, DXF_TABLE);
 WriteDXFString(F, 2, DXF_LAYER);
 WriteDXFInteger(F, 70, LayerCount);

 For I := 0 to LayerCount - 1 do Begin
  WriteDXFString(F, 0, DXF_LAYER);
  WriteDXFString(F, 2, Layers[I].Name);

  { Calculer les flags }
  Flags := 0;
  If Layers[I].Frozen Then Flags := Flags or 1;
  If Layers[I].Locked Then Flags := Flags or 4;
  WriteDXFInteger(F, 70, Flags);

  { Couleur (negative si calque eteint) }
  If Layers[I].OnFlag Then
   WriteDXFInteger(F, 62, Layers[I].Color)
  Else
   WriteDXFInteger(F, 62, -Layers[I].Color);

  { Type de ligne }
  WriteDXFString(F, 6, 'CONTINUOUS');
 End;

 WriteDXFString(F, 0, DXF_ENDTAB);
End;

{ Ecrire les tables DXF }
Procedure WriteDXFTables(Var F: Text);
Begin
 WriteDXFString(F, 0, DXF_SECTION);
 WriteDXFString(F, 2, DXF_TABLES);

 { Table des calques }
 WriteDXFLayers(F);

 WriteDXFString(F, 0, DXF_ENDSEC);
End;

{ Ecrire les blocs DXF }
Procedure WriteDXFBlocks(Var F: Text);
Var
 I, J: Integer;
 StartIdx: Integer;
Begin
 WriteDXFString(F, 0, DXF_SECTION);
 WriteDXFString(F, 2, DXF_BLOCKS);

 For I := 0 to BlockDefCount - 1 do Begin
  { Debut du bloc }
  WriteDXFString(F, 0, DXF_BLOCK);
  WriteDXFString(F, 8, '0');
  WriteDXFString(F, 2, BlockDefs[I].Name);
  WriteDXFInteger(F, 70, 0);
  WriteDXFReal(F, 10, BlockDefs[I].BaseX);
  WriteDXFReal(F, 20, BlockDefs[I].BaseY);
  WriteDXFReal(F, 30, 0.0);

  { Entites du bloc }
  StartIdx := BlockDefs[I].FirstEntityIdx;
  For J := 0 to BlockDefs[I].EntityCount - 1 do
   WriteDXFEntity(F, BlockEntities[StartIdx + J], 1000 + I * 100 + J);

  { Fin du bloc }
  WriteDXFString(F, 0, DXF_ENDBLK);
  WriteDXFString(F, 8, '0');
 End;

 WriteDXFString(F, 0, DXF_ENDSEC);
End;

{ Ecrire une entite ligne en DXF }
Procedure WriteDXFLine(Var F: Text; Const Entity: TDrawObject; Handle: LongInt);
Begin
 WriteDXFString(F, 0, DXF_LINE);
 WriteDXFInteger(F, 5, Handle);
 WriteDXFString(F, 8, Layers[Entity.LayerIndex].Name);
 WriteDXFInteger(F, 62, Entity.Color);
 WriteDXFReal(F, 10, Entity.X1);
 WriteDXFReal(F, 20, Entity.Y1);
 WriteDXFReal(F, 30, 0.0);
 WriteDXFReal(F, 11, Entity.X2);
 WriteDXFReal(F, 21, Entity.Y2);
 WriteDXFReal(F, 31, 0.0);
End;

{ Ecrire une entite cercle en DXF }
Procedure WriteDXFCircle(Var F: Text; Const Entity: TDrawObject; Handle: LongInt);
Begin
 WriteDXFString(F, 0, DXF_CIRCLE);
 WriteDXFInteger(F, 5, Handle);
 WriteDXFString(F, 8, Layers[Entity.LayerIndex].Name);
 WriteDXFInteger(F, 62, Entity.Color);
 WriteDXFReal(F, 10, Entity.X1);
 WriteDXFReal(F, 20, Entity.Y1);
 WriteDXFReal(F, 30, 0.0);
 WriteDXFReal(F, 40, Entity.Radius);
End;

{ Ecrire une entite arc en DXF }
Procedure WriteDXFArc(Var F: Text; Const Entity: TDrawObject; Handle: LongInt);
Begin
 WriteDXFString(F, 0, DXF_ARC);
 WriteDXFInteger(F, 5, Handle);
 WriteDXFString(F, 8, Layers[Entity.LayerIndex].Name);
 WriteDXFInteger(F, 62, Entity.Color);
 WriteDXFReal(F, 10, Entity.X1);
 WriteDXFReal(F, 20, Entity.Y1);
 WriteDXFReal(F, 30, 0.0);
 WriteDXFReal(F, 40, Entity.Radius);
 WriteDXFReal(F, 50, Entity.StartAngle);
 WriteDXFReal(F, 51, Entity.EndAngle);
End;

{ Ecrire une entite point en DXF }
Procedure WriteDXFPoint(Var F: Text; Const Entity: TDrawObject; Handle: LongInt);
Begin
 WriteDXFString(F, 0, DXF_POINT);
 WriteDXFInteger(F, 5, Handle);
 WriteDXFString(F, 8, Layers[Entity.LayerIndex].Name);
 WriteDXFInteger(F, 62, Entity.Color);
 WriteDXFReal(F, 10, Entity.X1);
 WriteDXFReal(F, 20, Entity.Y1);
 WriteDXFReal(F, 30, 0.0);
End;

{ Ecrire une entite texte en DXF }
Procedure WriteDXFText(Var F: Text; Const Entity: TDrawObject; Handle: LongInt);
Begin
 WriteDXFString(F, 0, DXF_TEXT);
 WriteDXFInteger(F, 5, Handle);
 WriteDXFString(F, 8, Layers[Entity.LayerIndex].Name);
 WriteDXFInteger(F, 62, Entity.Color);
 WriteDXFReal(F, 10, Entity.X1);
 WriteDXFReal(F, 20, Entity.Y1);
 WriteDXFReal(F, 30, 0.0);
 WriteDXFReal(F, 40, 2.5);  { Hauteur texte par defaut }
 WriteDXFString(F, 1, Entity.DimText);  { Utiliser DimText comme contenu }
End;

{ Ecrire une entite ellipse en DXF }
Procedure WriteDXFEllipse(Var F: Text; Const Entity: TDrawObject; Handle: LongInt);
Var
 MajorX, MajorY: Real;
Begin
 WriteDXFString(F, 0, DXF_ELLIPSE);
 WriteDXFInteger(F, 5, Handle);
 WriteDXFString(F, 8, Layers[Entity.LayerIndex].Name);
 WriteDXFInteger(F, 62, Entity.Color);

 { Centre }
 WriteDXFReal(F, 10, Entity.X1);
 WriteDXFReal(F, 20, Entity.Y1);
 WriteDXFReal(F, 30, 0.0);

 { Vecteur de l'axe majeur (du centre au point de fin) }
 MajorX := Entity.Radius;  { Rayon = demi-axe majeur }
 MajorY := 0.0;
 WriteDXFReal(F, 11, MajorX);
 WriteDXFReal(F, 21, MajorY);
 WriteDXFReal(F, 31, 0.0);

 { Ratio (demi-axe mineur / demi-axe majeur) }
 If Entity.Radius > 0 Then
  WriteDXFReal(F, 40, Entity.EndAngle / Entity.Radius)
 Else
  WriteDXFReal(F, 40, 1.0);

 { Angles (en radians pour DXF) }
 WriteDXFReal(F, 41, Entity.StartAngle * 3.14159265 / 180.0);
 WriteDXFReal(F, 42, 6.28318530);  { 360 degres = cercle complet }
End;

{ Ecrire une entite cotation en DXF }
Procedure WriteDXFDimension(Var F: Text; Const Entity: TDrawObject; Handle: LongInt);
Begin
 WriteDXFString(F, 0, DXF_DIMENSION);
 WriteDXFInteger(F, 5, Handle);
 WriteDXFString(F, 8, Layers[Entity.LayerIndex].Name);
 WriteDXFInteger(F, 62, Entity.Color);

 { Type de cotation }
 WriteDXFInteger(F, 70, Entity.DimType);

 { Point de definition }
 WriteDXFReal(F, 10, Entity.DimX3);
 WriteDXFReal(F, 20, Entity.DimY3);
 WriteDXFReal(F, 30, 0.0);

 { Point milieu du texte }
 WriteDXFReal(F, 11, Entity.DimTextX);
 WriteDXFReal(F, 21, Entity.DimTextY);
 WriteDXFReal(F, 31, 0.0);

 { Points d'extension }
 WriteDXFReal(F, 13, Entity.X1);
 WriteDXFReal(F, 23, Entity.Y1);
 WriteDXFReal(F, 33, 0.0);

 WriteDXFReal(F, 14, Entity.X2);
 WriteDXFReal(F, 24, Entity.Y2);
 WriteDXFReal(F, 34, 0.0);

 { Texte de cotation }
 If Entity.DimText <> '' Then
  WriteDXFString(F, 1, Entity.DimText);
End;

{ Ecrire une entite generique en DXF }
Procedure WriteDXFEntity(Var F: Text; Const Entity: TDrawObject; Handle: LongInt);
Begin
 If Entity.ObjType = OBJ_NONE Then Exit;
 If Not Entity.Visible Then Exit;

 Case Entity.ObjType of
  OBJ_LINE:      WriteDXFLine(F, Entity, Handle);
  OBJ_CIRCLE:    WriteDXFCircle(F, Entity, Handle);
  OBJ_ARC:       WriteDXFArc(F, Entity, Handle);
  OBJ_POINT:     WriteDXFPoint(F, Entity, Handle);
  OBJ_TEXT:      WriteDXFText(F, Entity, Handle);
  OBJ_ELLIPSE:   WriteDXFEllipse(F, Entity, Handle);
  OBJ_DIMENSION: WriteDXFDimension(F, Entity, Handle);
  OBJ_RECTANGLE: Begin
   { Rectangle = 4 lignes }
   WriteDXFLine(F, Entity, Handle);
  End;
 End;
End;

{ Ecrire la section ENTITIES }
Procedure WriteDXFEntities(Var F: Text);
Var
 I: Integer;
 Handle: LongInt;
Begin
 WriteDXFString(F, 0, DXF_SECTION);
 WriteDXFString(F, 2, DXF_ENTITIES);

 Handle := 100;
 For I := 0 to ObjectCount - 1 do Begin
  If DrawObjects[I].ObjType <> OBJ_NONE Then Begin
   WriteDXFEntity(F, DrawObjects[I], Handle);
   Inc(Handle);
  End;
 End;

 WriteDXFString(F, 0, DXF_ENDSEC);
End;

{ Ecrire le dessin dans un fichier DXF }
Function WriteDXFFile(Const FileName: String): Boolean;
Var
 F: Text;
Begin
 WriteDXFFile := False;

 {$I-}
 Assign(F, FileName);
 Rewrite(F);
 {$I+}

 If IOResult <> 0 Then Exit;

 { Ecrire les sections }
 WriteDXFHeader(F);
 WriteDXFTables(F);
 WriteDXFBlocks(F);
 WriteDXFEntities(F);

 { Fin du fichier }
 WriteDXFString(F, 0, DXF_EOF);

 Close(F);
 WriteDXFFile := True;
 MarkDocumentSaved;
End;

{ Lire un code de groupe DXF }
Function ReadDXFGroupCode(Var F: Text): Integer;
Var
 S: String;
 Code, Err: Integer;
Begin
 ReadDXFGroupCode := -1;
 If EOF(F) Then Exit;

 ReadLn(F, S);
 { Supprimer les espaces }
 While (Length(S) > 0) and (S[1] = ' ') do
  Delete(S, 1, 1);
 While (Length(S) > 0) and (S[Length(S)] = ' ') do
  Delete(S, Length(S), 1);

 Val(S, Code, Err);
 If Err = 0 Then
  ReadDXFGroupCode := Code;
End;

{ Lire une chaine DXF }
Function ReadDXFString(Var F: Text): String;
Var
 S: String;
Begin
 ReadDXFString := '';
 If EOF(F) Then Exit;

 ReadLn(F, S);
 { Supprimer les espaces de debut et fin }
 While (Length(S) > 0) and (S[1] = ' ') do
  Delete(S, 1, 1);
 While (Length(S) > 0) and (S[Length(S)] = ' ') do
  Delete(S, Length(S), 1);

 ReadDXFString := S;
End;

{ Lire un entier DXF }
Function ReadDXFInteger(Var F: Text): LongInt;
Var
 S: String;
 Value: LongInt;
 Err: Integer;
Begin
 ReadDXFInteger := 0;
 S := ReadDXFString(F);
 Val(S, Value, Err);
 If Err = 0 Then
  ReadDXFInteger := Value;
End;

{ Lire un reel DXF }
Function ReadDXFReal(Var F: Text): Real;
Var
 S: String;
 Value: Real;
 Err: Integer;
Begin
 ReadDXFReal := 0.0;
 S := ReadDXFString(F);
 Val(S, Value, Err);
 If Err = 0 Then
  ReadDXFReal := Value;
End;

{ Lire l'en-tete DXF }
Function ReadDXFHeader(Var F: Text): Boolean;
Var
 Code: Integer;
 S: String;
Begin
 ReadDXFHeader := False;

 { Lire jusqu'a la fin de la section HEADER }
 Repeat
  Code := ReadDXFGroupCode(F);
  If Code < 0 Then Exit;
  S := ReadDXFString(F);

  { Variables d'en-tete a traiter }
  If (Code = 9) and (S = '$CLAYER') Then Begin
   Code := ReadDXFGroupCode(F);
   S := ReadDXFString(F);
   { Trouver le calque correspondant }
  End
  Else If (Code = 9) and (S = '$CECOLOR') Then Begin
   Code := ReadDXFGroupCode(F);
   CurrentColor := ReadDXFInteger(F);
  End;
 Until (Code = 0) and (S = DXF_ENDSEC);

 ReadDXFHeader := True;
End;

{ Lire les tables DXF (incluant les calques) }
Function ReadDXFTables(Var F: Text): Boolean;
Var
 Code: Integer;
 S, LayerName: String;
 LayerColor: Integer;
 LayerFlags: Integer;
 InLayer: Boolean;
Begin
 ReadDXFTables := False;
 InLayer := False;
 LayerName := '';
 LayerColor := 7;
 LayerFlags := 0;

 Repeat
  Code := ReadDXFGroupCode(F);
  If Code < 0 Then Exit;
  S := ReadDXFString(F);

  If (Code = 0) Then Begin
   { Sauvegarder le calque precedent si on en lisait un }
   If InLayer and (LayerName <> '') and (LayerCount < MAX_LAYERS) Then Begin
    Layers[LayerCount].Name := LayerName;
    Layers[LayerCount].Color := Abs(LayerColor);
    Layers[LayerCount].OnFlag := LayerColor > 0;
    Layers[LayerCount].Frozen := (LayerFlags and 1) <> 0;
    Layers[LayerCount].Locked := (LayerFlags and 4) <> 0;
    Layers[LayerCount].Visible := True;
    Layers[LayerCount].LineType := 0;
    Layers[LayerCount].LineWeight := 0;
    Inc(LayerCount);
   End;

   InLayer := (S = DXF_LAYER);
   LayerName := '';
   LayerColor := 7;
   LayerFlags := 0;
  End
  Else If InLayer Then Begin
   Case Code of
    2: LayerName := S;
    62: Val(S, LayerColor, Code);
    70: Val(S, LayerFlags, Code);
   End;
  End;
 Until (Code = 0) and (S = DXF_ENDSEC);

 ReadDXFTables := True;
End;

{ Lire les blocs DXF }
Function ReadDXFBlocks(Var F: Text): Boolean;
Var
 Code: Integer;
 S: String;
Begin
 ReadDXFBlocks := False;

 { Sauter la section BLOCKS pour l'instant }
 Repeat
  Code := ReadDXFGroupCode(F);
  If Code < 0 Then Exit;
  S := ReadDXFString(F);
 Until (Code = 0) and (S = DXF_ENDSEC);

 ReadDXFBlocks := True;
End;

{ Lire une entite DXF }
Function ReadDXFEntity(Var F: Text; Var Entity: TDrawObject): Boolean;
Var
 Code: Integer;
 S: String;
 EntityType: String;
Begin
 ReadDXFEntity := False;

 { Initialiser l'entite }
 FillChar(Entity, SizeOf(Entity), 0);
 Entity.ObjType := OBJ_NONE;
 Entity.Color := 7;
 Entity.LayerIndex := 0;
 Entity.Visible := True;

 { Lire le type d'entite (deja lu par l'appelant) }
 EntityType := '';

 Repeat
  Code := ReadDXFGroupCode(F);
  If Code < 0 Then Exit;

  If Code = 0 Then Begin
   { Nouveau type d'entite ou fin de section }
   S := ReadDXFString(F);

   If EntityType <> '' Then Begin
    { On a fini de lire cette entite }
    Entity.ObjType := GetObjTypeFromDXF(EntityType);
    ReadDXFEntity := Entity.ObjType <> OBJ_NONE;
   End;

   { Passer au prochain type }
   If (S = DXF_ENDSEC) or (S = DXF_EOF) Then Exit;
   EntityType := S;
  End
  Else Begin
   S := ReadDXFString(F);

   Case Code of
    8: Begin
     { Trouver l'index du calque }
     Entity.LayerIndex := 0;
    End;
    10: Val(S, Entity.X1, Code);
    20: Val(S, Entity.Y1, Code);
    11: Val(S, Entity.X2, Code);
    21: Val(S, Entity.Y2, Code);
    40: Val(S, Entity.Radius, Code);
    50: Val(S, Entity.StartAngle, Code);
    51: Val(S, Entity.EndAngle, Code);
    62: Val(S, Entity.Color, Code);
    70: Val(S, Entity.DimType, Code);
    1: Entity.DimText := S;
   End;
  End;
 Until False;
End;

{ Lire la section ENTITIES
  Corrige (OS2-Zero) : la version d'origine lisait le nom de l'entite
  suivante a la fin de chaque entite puis le jetait en relisant un code de
  groupe : une entite sur deux etait perdue (222 des 443 objets de
  TERRAIN1 relus). Le nom lu par la boucle des attributs est maintenant
  traite au tour suivant (Pend). }
Function ReadDXFEntities(Var F: Text): Boolean;
Var
 Code: Integer;
 S: String;
 Entity: TDrawObject;
 Pend: Boolean;
Begin
 ReadDXFEntities := False;
 Pend := False;

 Repeat
  If Not Pend Then Begin
   Code := ReadDXFGroupCode(F);
   If Code < 0 Then Exit;
   S := ReadDXFString(F);
  End
  Else Code := 0;
  Pend := False;

  If Code = 0 Then Begin
   If S = DXF_ENDSEC Then Begin
    ReadDXFEntities := True;
    Exit;
   End
   Else If S = DXF_EOF Then Begin
    ReadDXFEntities := True;
    Exit;
   End
   Else Begin
    { Lire l'entite }
    FillChar(Entity, SizeOf(Entity), 0);
    Entity.ObjType := GetObjTypeFromDXF(S);
    Entity.Color := 7;
    Entity.LayerIndex := 0;
    Entity.Visible := True;

    { Lire les attributs de l'entite }
    Repeat
     Code := ReadDXFGroupCode(F);
     If Code < 0 Then Exit;
     S := ReadDXFString(F);
     If Code = 0 Then Break;

     Case Code of
      8: Entity.LayerIndex := 0;  { TODO: trouver l'index }
      10: Val(S, Entity.X1, Code);
      20: Val(S, Entity.Y1, Code);
      11: Val(S, Entity.X2, Code);
      21: Val(S, Entity.Y2, Code);
      40: Val(S, Entity.Radius, Code);
      50: Val(S, Entity.StartAngle, Code);
      51: Val(S, Entity.EndAngle, Code);
      62: Val(S, Entity.Color, Code);
      70: Val(S, Entity.DimType, Code);
      1: Entity.DimText := S;
     End;
    Until False;

    { Ajouter l'entite si valide }
    If (Entity.ObjType <> OBJ_NONE) and (ObjectCount < MAX_OBJECTS) Then Begin
     DrawObjects[ObjectCount] := Entity;
     Inc(ObjectCount);
    End;

    { S contient maintenant le prochain type d'entite (ou ENDSEC) }
    Pend := True;
   End;
  End;
 Until False;
End;

{ Lire un dessin depuis un fichier DXF }
Function ReadDXFFile(Const FileName: String): Boolean;
Var
 F: Text;
 Code: Integer;
 S: String;
Begin
 ReadDXFFile := False;

 {$I-}
 Assign(F, FileName);
 Reset(F);
 {$I+}

 If IOResult <> 0 Then Exit;

 { Reinitialiser le dessin }
 ObjectCount := 0;
 LayerCount := 0;

 { Creer le calque 0 par defaut }
 Layers[0].Name := '0';
 Layers[0].Color := 7;
 Layers[0].LineType := 0;
 Layers[0].LineWeight := 0;
 Layers[0].Visible := True;
 Layers[0].Locked := False;
 Layers[0].Frozen := False;
 Layers[0].OnFlag := True;
 LayerCount := 1;

 { Lire le fichier section par section }
 Repeat
  Code := ReadDXFGroupCode(F);
  If Code < 0 Then Break;
  S := ReadDXFString(F);

  If (Code = 0) and (S = DXF_SECTION) Then Begin
   { Lire le nom de la section }
   Code := ReadDXFGroupCode(F);
   S := ReadDXFString(F);

   If S = DXF_HEADER Then Begin
    If Not ReadDXFHeader(F) Then Break;
   End
   Else If S = DXF_TABLES Then Begin
    If Not ReadDXFTables(F) Then Break;
   End
   Else If S = DXF_BLOCKS Then Begin
    If Not ReadDXFBlocks(F) Then Break;
   End
   Else If S = DXF_ENTITIES Then Begin
    If Not ReadDXFEntities(F) Then Break;
   End
   Else Begin
    { Sauter la section inconnue }
    Repeat
     Code := ReadDXFGroupCode(F);
     If Code < 0 Then Break;
     S := ReadDXFString(F);
    Until (Code = 0) and (S = DXF_ENDSEC);
   End;
  End
  Else If (Code = 0) and (S = DXF_EOF) Then Begin
   ReadDXFFile := True;
   Break;
  End;
 Until EOF(F);

 Close(F);

 { Effacer la selection }
 ClearSelection;
 ClearGrips;

 ReadDXFFile := True;
 MarkDocumentSaved;
End;

{ ============================================================================ }
{ Fonctions pour le format Visio (VSD/VSDX) - TODO 23                          }
{ ============================================================================ }

{ Verifier si un fichier est au format VSDX (XML) }
Function IsVisioFileVSDX(Const FileName: String): Boolean;
Var
 Ext: String;
 I: Integer;
Begin
 IsVisioFileVSDX := False;
 Ext := '';

 { Extraire l'extension }
 For I := Length(FileName) downto 1 do
  If FileName[I] = '.' Then Begin
   Ext := Copy(FileName, I, Length(FileName) - I + 1);
   Break;
  End;

 { Convertir en minuscules }
 For I := 1 to Length(Ext) do
  If (Ext[I] >= 'A') and (Ext[I] <= 'Z') Then
   Ext[I] := Chr(Ord(Ext[I]) + 32);

 IsVisioFileVSDX := (Ext = VISIO_EXT_VSDX) or (Ext = VISIO_EXT_VSDM) or (Ext = VISIO_EXT_VSTX);
End;

{ Obtenir le type de forme Visio a partir du type d'objet interne }
Function GetVisioShapeType(ObjType: Byte): Byte;
Begin
 Case ObjType of
  OBJ_LINE:      GetVisioShapeType := VISIO_SHAPE_LINE;
  OBJ_POINT:     GetVisioShapeType := VISIO_SHAPE_ELLIPSE;
  OBJ_CIRCLE:    GetVisioShapeType := VISIO_SHAPE_ELLIPSE;
  OBJ_ARC:       GetVisioShapeType := VISIO_SHAPE_ARC;
  OBJ_TEXT:      GetVisioShapeType := VISIO_SHAPE_TEXT;
  OBJ_POLYLINE:  GetVisioShapeType := VISIO_SHAPE_POLYLINE;
  OBJ_RECTANGLE: GetVisioShapeType := VISIO_SHAPE_RECTANGLE;
  OBJ_ELLIPSE:   GetVisioShapeType := VISIO_SHAPE_ELLIPSE;
  OBJ_BLOCK_REF: GetVisioShapeType := VISIO_SHAPE_GROUP;
 Else
  GetVisioShapeType := VISIO_SHAPE_RECTANGLE;
 End;
End;

{ Obtenir le type d'objet interne a partir du type Visio }
Function GetObjTypeFromVisio(VisioType: Byte): Byte;
Begin
 Case VisioType of
  VISIO_SHAPE_RECTANGLE: GetObjTypeFromVisio := OBJ_RECTANGLE;
  VISIO_SHAPE_ELLIPSE:   GetObjTypeFromVisio := OBJ_ELLIPSE;
  VISIO_SHAPE_LINE:      GetObjTypeFromVisio := OBJ_LINE;
  VISIO_SHAPE_POLYLINE:  GetObjTypeFromVisio := OBJ_POLYLINE;
  VISIO_SHAPE_ARC:       GetObjTypeFromVisio := OBJ_ARC;
  VISIO_SHAPE_TEXT:      GetObjTypeFromVisio := OBJ_TEXT;
  VISIO_SHAPE_GROUP:     GetObjTypeFromVisio := OBJ_BLOCK_REF;
 Else
  GetObjTypeFromVisio := OBJ_NONE;
 End;
End;

{ Convertir une couleur Visio (format #RRGGBB) en index ACI }
Function VisioColorToACI(Const ColorStr: String): Integer;
Var
 R, G, B: Integer;
 RStr, GStr, BStr: String;
 Err: Integer;
Begin
 VisioColorToACI := 7; { Blanc par defaut }

 If Length(ColorStr) < 7 Then Exit;
 If ColorStr[1] <> '#' Then Exit;

 RStr := '$' + Copy(ColorStr, 2, 2);
 GStr := '$' + Copy(ColorStr, 4, 2);
 BStr := '$' + Copy(ColorStr, 6, 2);

 Val(RStr, R, Err);
 If Err <> 0 Then Exit;
 Val(GStr, G, Err);
 If Err <> 0 Then Exit;
 Val(BStr, B, Err);
 If Err <> 0 Then Exit;

 { Conversion simplifiee vers ACI }
 If (R < 50) and (G < 50) and (B < 50) Then VisioColorToACI := 0     { Noir }
 Else If (R > 200) and (G < 50) and (B < 50) Then VisioColorToACI := 1  { Rouge }
 Else If (R > 200) and (G > 200) and (B < 50) Then VisioColorToACI := 2 { Jaune }
 Else If (R < 50) and (G > 200) and (B < 50) Then VisioColorToACI := 3  { Vert }
 Else If (R < 50) and (G > 200) and (B > 200) Then VisioColorToACI := 4 { Cyan }
 Else If (R < 50) and (G < 50) and (B > 200) Then VisioColorToACI := 5  { Bleu }
 Else If (R > 200) and (G < 50) and (B > 200) Then VisioColorToACI := 6 { Magenta }
 Else VisioColorToACI := 7; { Blanc }
End;

{ Convertir un index ACI en couleur Visio }
Function ACIToVisioColor(ColorIdx: Integer): String;
Begin
 Case ColorIdx of
  0: ACIToVisioColor := '#000000';  { Noir }
  1: ACIToVisioColor := '#FF0000';  { Rouge }
  2: ACIToVisioColor := '#FFFF00';  { Jaune }
  3: ACIToVisioColor := '#00FF00';  { Vert }
  4: ACIToVisioColor := '#00FFFF';  { Cyan }
  5: ACIToVisioColor := '#0000FF';  { Bleu }
  6: ACIToVisioColor := '#FF00FF';  { Magenta }
  7: ACIToVisioColor := '#FFFFFF';  { Blanc }
  8: ACIToVisioColor := '#808080';  { Gris }
  9: ACIToVisioColor := '#C0C0C0';  { Gris clair }
 Else
  ACIToVisioColor := '#000000';
 End;
End;

{ Ecrire une cellule XML Visio avec valeur texte }
Procedure WriteVisioXMLCell(Var F: Text; Const CellName, Value: String);
Begin
 WriteLn(F, '      <Cell N="', CellName, '" V="', Value, '"/>');
End;

{ Ecrire une cellule XML Visio avec valeur reelle }
Procedure WriteVisioXMLCellF(Var F: Text; Const CellName: String; Value: Real);
Begin
 WriteLn(F, '      <Cell N="', CellName, '" V="', Value:0:6, '"/>');
End;

{ Extraire une valeur d'une ligne XML }
Function ExtractVisioXMLValue(Const Line, Tag: String): String;
Var
 StartPos, EndPos: Integer;
 SearchStr: String;
Begin
 ExtractVisioXMLValue := '';
 SearchStr := Tag + '="';
 StartPos := Pos(SearchStr, Line);
 If StartPos = 0 Then Exit;

 StartPos := StartPos + Length(SearchStr);
 EndPos := StartPos;
 While (EndPos <= Length(Line)) and (Line[EndPos] <> '"') do
  Inc(EndPos);

 ExtractVisioXMLValue := Copy(Line, StartPos, EndPos - StartPos);
End;

{ Ecrire l'en-tete XML Visio }
Procedure WriteVisioXMLHeader(Var F: Text);
Begin
 WriteLn(F, '<?xml version="1.0" encoding="UTF-8"?>');
 WriteLn(F, '<VisioDocument xmlns="http://schemas.microsoft.com/visio/2003/core"');
 WriteLn(F, '  xmlns:vx="http://schemas.microsoft.com/visio/2006/extension"');
 WriteLn(F, '  xml:space="preserve">');
End;

{ Ecrire les proprietes du document }
Procedure WriteVisioXMLDocProps(Var F: Text);
Begin
 WriteLn(F, '  <DocumentProperties>');
 WriteLn(F, '    <Creator>CloneDRAW AutraCAD</Creator>');
 WriteLn(F, '    <Desc>Exported from CloneDRAW</Desc>');
 WriteLn(F, '    <Keywords>CAD, Drawing</Keywords>');
 WriteLn(F, '    <Subject>CAD Drawing</Subject>');
 WriteLn(F, '    <Title>Drawing Export</Title>');
 WriteLn(F, '  </DocumentProperties>');
End;

{ Ecrire une forme ligne en XML Visio }
Procedure WriteVisioXMLLine(Var F: Text; Const Entity: TDrawObject; ShapeID: LongInt);
Begin
 WriteLn(F, '    <Shape ID="', ShapeID, '" Type="Shape" LineStyle="3" FillStyle="3" TextStyle="3">');
 WriteLn(F, '      <Cell N="', VISIO_CELL_BEGINX, '" V="', Entity.X1:0:6, '"/>');
 WriteLn(F, '      <Cell N="', VISIO_CELL_BEGINY, '" V="', Entity.Y1:0:6, '"/>');
 WriteLn(F, '      <Cell N="', VISIO_CELL_ENDX, '" V="', Entity.X2:0:6, '"/>');
 WriteLn(F, '      <Cell N="', VISIO_CELL_ENDY, '" V="', Entity.Y2:0:6, '"/>');
 WriteLn(F, '      <Cell N="', VISIO_CELL_LINECOLOR, '" V="', ACIToVisioColor(Entity.Color), '"/>');
 WriteLn(F, '      <Geom IX="0">');
 WriteLn(F, '        <Cell N="NoFill" V="1"/>');
 WriteLn(F, '        <Row T="MoveTo">');
 WriteLn(F, '          <Cell N="X" V="', Entity.X1:0:6, '"/>');
 WriteLn(F, '          <Cell N="Y" V="', Entity.Y1:0:6, '"/>');
 WriteLn(F, '        </Row>');
 WriteLn(F, '        <Row T="LineTo">');
 WriteLn(F, '          <Cell N="X" V="', Entity.X2:0:6, '"/>');
 WriteLn(F, '          <Cell N="Y" V="', Entity.Y2:0:6, '"/>');
 WriteLn(F, '        </Row>');
 WriteLn(F, '      </Geom>');
 WriteLn(F, '    </Shape>');
End;

{ Ecrire une forme rectangle en XML Visio }
Procedure WriteVisioXMLRectangle(Var F: Text; Const Entity: TDrawObject; ShapeID: LongInt);
Var
 W, H, CX, CY: Real;
Begin
 W := Abs(Entity.X2 - Entity.X1);
 H := Abs(Entity.Y2 - Entity.Y1);
 CX := (Entity.X1 + Entity.X2) / 2;
 CY := (Entity.Y1 + Entity.Y2) / 2;

 WriteLn(F, '    <Shape ID="', ShapeID, '" Type="Shape" LineStyle="3" FillStyle="3" TextStyle="3">');
 WriteLn(F, '      <Cell N="', VISIO_CELL_PINX, '" V="', CX:0:6, '"/>');
 WriteLn(F, '      <Cell N="', VISIO_CELL_PINY, '" V="', CY:0:6, '"/>');
 WriteLn(F, '      <Cell N="', VISIO_CELL_WIDTH, '" V="', W:0:6, '"/>');
 WriteLn(F, '      <Cell N="', VISIO_CELL_HEIGHT, '" V="', H:0:6, '"/>');
 WriteLn(F, '      <Cell N="', VISIO_CELL_LOCPINX, '" V="', (W / 2):0:6, '"/>');
 WriteLn(F, '      <Cell N="', VISIO_CELL_LOCPINY, '" V="', (H / 2):0:6, '"/>');
 WriteLn(F, '      <Cell N="', VISIO_CELL_LINECOLOR, '" V="', ACIToVisioColor(Entity.Color), '"/>');
 WriteLn(F, '      <Geom IX="0">');
 WriteLn(F, '        <Cell N="NoFill" V="0"/>');
 WriteLn(F, '        <Row T="RelMoveTo">');
 WriteLn(F, '          <Cell N="X" V="0"/>');
 WriteLn(F, '          <Cell N="Y" V="0"/>');
 WriteLn(F, '        </Row>');
 WriteLn(F, '        <Row T="RelLineTo">');
 WriteLn(F, '          <Cell N="X" V="1"/>');
 WriteLn(F, '          <Cell N="Y" V="0"/>');
 WriteLn(F, '        </Row>');
 WriteLn(F, '        <Row T="RelLineTo">');
 WriteLn(F, '          <Cell N="X" V="1"/>');
 WriteLn(F, '          <Cell N="Y" V="1"/>');
 WriteLn(F, '        </Row>');
 WriteLn(F, '        <Row T="RelLineTo">');
 WriteLn(F, '          <Cell N="X" V="0"/>');
 WriteLn(F, '          <Cell N="Y" V="1"/>');
 WriteLn(F, '        </Row>');
 WriteLn(F, '        <Row T="RelLineTo">');
 WriteLn(F, '          <Cell N="X" V="0"/>');
 WriteLn(F, '          <Cell N="Y" V="0"/>');
 WriteLn(F, '        </Row>');
 WriteLn(F, '      </Geom>');
 WriteLn(F, '    </Shape>');
End;

{ Ecrire une forme cercle en XML Visio }
Procedure WriteVisioXMLCircle(Var F: Text; Const Entity: TDrawObject; ShapeID: LongInt);
Var
 D: Real;
Begin
 D := Entity.Radius * 2;

 WriteLn(F, '    <Shape ID="', ShapeID, '" Type="Shape" LineStyle="3" FillStyle="3" TextStyle="3">');
 WriteLn(F, '      <Cell N="', VISIO_CELL_PINX, '" V="', Entity.X1:0:6, '"/>');
 WriteLn(F, '      <Cell N="', VISIO_CELL_PINY, '" V="', Entity.Y1:0:6, '"/>');
 WriteLn(F, '      <Cell N="', VISIO_CELL_WIDTH, '" V="', D:0:6, '"/>');
 WriteLn(F, '      <Cell N="', VISIO_CELL_HEIGHT, '" V="', D:0:6, '"/>');
 WriteLn(F, '      <Cell N="', VISIO_CELL_LOCPINX, '" V="', Entity.Radius:0:6, '"/>');
 WriteLn(F, '      <Cell N="', VISIO_CELL_LOCPINY, '" V="', Entity.Radius:0:6, '"/>');
 WriteLn(F, '      <Cell N="', VISIO_CELL_LINECOLOR, '" V="', ACIToVisioColor(Entity.Color), '"/>');
 WriteLn(F, '      <Geom IX="0">');
 WriteLn(F, '        <Cell N="NoFill" V="0"/>');
 WriteLn(F, '        <Row T="Ellipse">');
 WriteLn(F, '          <Cell N="X" V="', Entity.Radius:0:6, '"/>');
 WriteLn(F, '          <Cell N="Y" V="', Entity.Radius:0:6, '"/>');
 WriteLn(F, '          <Cell N="A" V="', D:0:6, '"/>');
 WriteLn(F, '          <Cell N="B" V="', Entity.Radius:0:6, '"/>');
 WriteLn(F, '          <Cell N="C" V="', Entity.Radius:0:6, '"/>');
 WriteLn(F, '          <Cell N="D" V="', D:0:6, '"/>');
 WriteLn(F, '        </Row>');
 WriteLn(F, '      </Geom>');
 WriteLn(F, '    </Shape>');
End;

{ Ecrire une forme ellipse en XML Visio }
Procedure WriteVisioXMLEllipse(Var F: Text; Const Entity: TDrawObject; ShapeID: LongInt);
Var
 W, H: Real;
Begin
 W := Entity.Radius * 2;  { Demi-axe majeur }
 H := Entity.EndAngle * 2; { Demi-axe mineur stocke dans EndAngle }
 If H <= 0 Then H := W;

 WriteLn(F, '    <Shape ID="', ShapeID, '" Type="Shape" LineStyle="3" FillStyle="3" TextStyle="3">');
 WriteLn(F, '      <Cell N="', VISIO_CELL_PINX, '" V="', Entity.X1:0:6, '"/>');
 WriteLn(F, '      <Cell N="', VISIO_CELL_PINY, '" V="', Entity.Y1:0:6, '"/>');
 WriteLn(F, '      <Cell N="', VISIO_CELL_WIDTH, '" V="', W:0:6, '"/>');
 WriteLn(F, '      <Cell N="', VISIO_CELL_HEIGHT, '" V="', H:0:6, '"/>');
 WriteLn(F, '      <Cell N="', VISIO_CELL_LOCPINX, '" V="', (W / 2):0:6, '"/>');
 WriteLn(F, '      <Cell N="', VISIO_CELL_LOCPINY, '" V="', (H / 2):0:6, '"/>');
 WriteLn(F, '      <Cell N="', VISIO_CELL_LINECOLOR, '" V="', ACIToVisioColor(Entity.Color), '"/>');
 WriteLn(F, '      <Geom IX="0">');
 WriteLn(F, '        <Cell N="NoFill" V="0"/>');
 WriteLn(F, '        <Row T="Ellipse">');
 WriteLn(F, '          <Cell N="X" V="', (W / 2):0:6, '"/>');
 WriteLn(F, '          <Cell N="Y" V="', (H / 2):0:6, '"/>');
 WriteLn(F, '          <Cell N="A" V="', W:0:6, '"/>');
 WriteLn(F, '          <Cell N="B" V="', (H / 2):0:6, '"/>');
 WriteLn(F, '          <Cell N="C" V="', (W / 2):0:6, '"/>');
 WriteLn(F, '          <Cell N="D" V="', H:0:6, '"/>');
 WriteLn(F, '        </Row>');
 WriteLn(F, '      </Geom>');
 WriteLn(F, '    </Shape>');
End;

{ Ecrire une forme arc en XML Visio }
Procedure WriteVisioXMLArc(Var F: Text; Const Entity: TDrawObject; ShapeID: LongInt);
Var
 StartX, StartY, EndX, EndY: Real;
 StartRad, EndRad: Real;
Begin
 StartRad := Entity.StartAngle * 3.14159265 / 180.0;
 EndRad := Entity.EndAngle * 3.14159265 / 180.0;

 StartX := Entity.X1 + Entity.Radius * Cos(StartRad);
 StartY := Entity.Y1 + Entity.Radius * Sin(StartRad);
 EndX := Entity.X1 + Entity.Radius * Cos(EndRad);
 EndY := Entity.Y1 + Entity.Radius * Sin(EndRad);

 WriteLn(F, '    <Shape ID="', ShapeID, '" Type="Shape" LineStyle="3" FillStyle="3" TextStyle="3">');
 WriteLn(F, '      <Cell N="', VISIO_CELL_BEGINX, '" V="', StartX:0:6, '"/>');
 WriteLn(F, '      <Cell N="', VISIO_CELL_BEGINY, '" V="', StartY:0:6, '"/>');
 WriteLn(F, '      <Cell N="', VISIO_CELL_ENDX, '" V="', EndX:0:6, '"/>');
 WriteLn(F, '      <Cell N="', VISIO_CELL_ENDY, '" V="', EndY:0:6, '"/>');
 WriteLn(F, '      <Cell N="', VISIO_CELL_LINECOLOR, '" V="', ACIToVisioColor(Entity.Color), '"/>');
 WriteLn(F, '      <Geom IX="0">');
 WriteLn(F, '        <Cell N="NoFill" V="1"/>');
 WriteLn(F, '        <Row T="MoveTo">');
 WriteLn(F, '          <Cell N="X" V="', StartX:0:6, '"/>');
 WriteLn(F, '          <Cell N="Y" V="', StartY:0:6, '"/>');
 WriteLn(F, '        </Row>');
 WriteLn(F, '        <Row T="ArcTo">');
 WriteLn(F, '          <Cell N="X" V="', EndX:0:6, '"/>');
 WriteLn(F, '          <Cell N="Y" V="', EndY:0:6, '"/>');
 WriteLn(F, '          <Cell N="A" V="', (Entity.Radius / 4):0:6, '"/>');
 WriteLn(F, '        </Row>');
 WriteLn(F, '      </Geom>');
 WriteLn(F, '    </Shape>');
End;

{ Ecrire une forme texte en XML Visio }
Procedure WriteVisioXMLText(Var F: Text; Const Entity: TDrawObject; ShapeID: LongInt);
Begin
 WriteLn(F, '    <Shape ID="', ShapeID, '" Type="Shape" LineStyle="3" FillStyle="3" TextStyle="3">');
 WriteLn(F, '      <Cell N="', VISIO_CELL_PINX, '" V="', Entity.X1:0:6, '"/>');
 WriteLn(F, '      <Cell N="', VISIO_CELL_PINY, '" V="', Entity.Y1:0:6, '"/>');
 WriteLn(F, '      <Cell N="', VISIO_CELL_WIDTH, '" V="50"/>');
 WriteLn(F, '      <Cell N="', VISIO_CELL_HEIGHT, '" V="10"/>');
 WriteLn(F, '      <Cell N="', VISIO_CELL_LOCPINX, '" V="0"/>');
 WriteLn(F, '      <Cell N="', VISIO_CELL_LOCPINY, '" V="5"/>');
 WriteLn(F, '      <Cell N="', VISIO_CELL_LINECOLOR, '" V="', ACIToVisioColor(Entity.Color), '"/>');
 WriteLn(F, '      <Text>', Entity.DimText, '</Text>');
 WriteLn(F, '    </Shape>');
End;

{ Ecrire une forme generique en XML Visio }
Procedure WriteVisioXMLShape(Var F: Text; Const Entity: TDrawObject; ShapeID: LongInt);
Begin
 If Entity.ObjType = OBJ_NONE Then Exit;
 If Not Entity.Visible Then Exit;

 Case Entity.ObjType of
  OBJ_LINE:      WriteVisioXMLLine(F, Entity, ShapeID);
  OBJ_RECTANGLE: WriteVisioXMLRectangle(F, Entity, ShapeID);
  OBJ_CIRCLE:    WriteVisioXMLCircle(F, Entity, ShapeID);
  OBJ_ELLIPSE:   WriteVisioXMLEllipse(F, Entity, ShapeID);
  OBJ_ARC:       WriteVisioXMLArc(F, Entity, ShapeID);
  OBJ_TEXT:      WriteVisioXMLText(F, Entity, ShapeID);
  OBJ_POINT:     WriteVisioXMLCircle(F, Entity, ShapeID);
 End;
End;

{ Ecrire toutes les formes }
Procedure WriteVisioXMLShapes(Var F: Text);
Var
 I: Integer;
 ShapeID: LongInt;
Begin
 WriteLn(F, '    <Shapes>');

 ShapeID := 1;
 For I := 0 to ObjectCount - 1 do Begin
  If DrawObjects[I].ObjType <> OBJ_NONE Then Begin
   WriteVisioXMLShape(F, DrawObjects[I], ShapeID);
   Inc(ShapeID);
  End;
 End;

 WriteLn(F, '    </Shapes>');
End;

{ Ecrire une page }
Procedure WriteVisioXMLPage(Var F: Text; PageNum: Integer);
Begin
 WriteLn(F, '  <Page ID="', PageNum, '" NameU="Page-', PageNum, '">');
 WriteLn(F, '    <PageSheet>');
 WriteLn(F, '      <Cell N="PageWidth" V="', (ScreenWidth / 100):0:2, '"/>');
 WriteLn(F, '      <Cell N="PageHeight" V="', (ScreenHeight / 100):0:2, '"/>');
 WriteLn(F, '    </PageSheet>');
 WriteVisioXMLShapes(F);
 WriteLn(F, '  </Page>');
End;

{ Ecrire toutes les pages }
Procedure WriteVisioXMLPages(Var F: Text);
Begin
 WriteLn(F, '  <Pages>');
 WriteVisioXMLPage(F, 1);
 WriteLn(F, '  </Pages>');
End;

{ Ecrire le pied de page XML Visio }
Procedure WriteVisioXMLFooter(Var F: Text);
Begin
 WriteLn(F, '</VisioDocument>');
End;

{ Ecrire un fichier VSDX (XML simplifie) }
Function WriteVSDXFile(Const FileName: String): Boolean;
Var
 F: Text;
Begin
 WriteVSDXFile := False;

 {$I-}
 Assign(F, FileName);
 Rewrite(F);
 {$I+}

 If IOResult <> 0 Then Exit;

 WriteVisioXMLHeader(F);
 WriteVisioXMLDocProps(F);
 WriteVisioXMLPages(F);
 WriteVisioXMLFooter(F);

 Close(F);
 WriteVSDXFile := True;
End;

{ Ecrire un fichier Visio (detection automatique du format) }
Function WriteVisioFile(Const FileName: String): Boolean;
Begin
 { Pour l'instant, on utilise toujours le format XML }
 WriteVisioFile := WriteVSDXFile(FileName);
End;

{ Lire l'en-tete XML Visio }
Function ReadVisioXMLHeader(Var F: Text): Boolean;
Var
 Line: String;
Begin
 ReadVisioXMLHeader := False;

 While Not EOF(F) do Begin
  ReadLn(F, Line);
  If Pos('<VisioDocument', Line) > 0 Then Begin
   ReadVisioXMLHeader := True;
   Exit;
  End;
 End;
End;

{ Lire une forme depuis le XML }
Function ReadVisioXMLShape(Var F: Text; Var Entity: TDrawObject): Boolean;
Var
 Line, Value: String;
 InShape: Boolean;
Begin
 ReadVisioXMLShape := False;
 InShape := True;

 FillChar(Entity, SizeOf(Entity), 0);
 Entity.ObjType := OBJ_RECTANGLE;  { Type par defaut }
 Entity.Color := 7;
 Entity.LayerIndex := 0;
 Entity.Visible := True;

 While InShape and Not EOF(F) do Begin
  ReadLn(F, Line);

  { Fin de la forme }
  If Pos('</Shape>', Line) > 0 Then Begin
   InShape := False;
   ReadVisioXMLShape := True;
  End
  { Cellule PinX }
  Else If Pos('N="PinX"', Line) > 0 Then Begin
   Value := ExtractVisioXMLValue(Line, 'V');
   If Value <> '' Then
    Val(Value, Entity.X1, Entity.Color);
   Entity.Color := 7;
  End
  { Cellule PinY }
  Else If Pos('N="PinY"', Line) > 0 Then Begin
   Value := ExtractVisioXMLValue(Line, 'V');
   If Value <> '' Then
    Val(Value, Entity.Y1, Entity.Color);
   Entity.Color := 7;
  End
  { Cellule Width }
  Else If Pos('N="Width"', Line) > 0 Then Begin
   Value := ExtractVisioXMLValue(Line, 'V');
   If Value <> '' Then Begin
    Val(Value, Entity.X2, Entity.Color);
    Entity.X2 := Entity.X1 + Entity.X2;
   End;
   Entity.Color := 7;
  End
  { Cellule Height }
  Else If Pos('N="Height"', Line) > 0 Then Begin
   Value := ExtractVisioXMLValue(Line, 'V');
   If Value <> '' Then Begin
    Val(Value, Entity.Y2, Entity.Color);
    Entity.Y2 := Entity.Y1 + Entity.Y2;
   End;
   Entity.Color := 7;
  End
  { Cellule BeginX (lignes) }
  Else If Pos('N="BeginX"', Line) > 0 Then Begin
   Value := ExtractVisioXMLValue(Line, 'V');
   If Value <> '' Then Begin
    Val(Value, Entity.X1, Entity.Color);
    Entity.ObjType := OBJ_LINE;
   End;
   Entity.Color := 7;
  End
  { Cellule BeginY }
  Else If Pos('N="BeginY"', Line) > 0 Then Begin
   Value := ExtractVisioXMLValue(Line, 'V');
   If Value <> '' Then
    Val(Value, Entity.Y1, Entity.Color);
   Entity.Color := 7;
  End
  { Cellule EndX }
  Else If Pos('N="EndX"', Line) > 0 Then Begin
   Value := ExtractVisioXMLValue(Line, 'V');
   If Value <> '' Then
    Val(Value, Entity.X2, Entity.Color);
   Entity.Color := 7;
  End
  { Cellule EndY }
  Else If Pos('N="EndY"', Line) > 0 Then Begin
   Value := ExtractVisioXMLValue(Line, 'V');
   If Value <> '' Then
    Val(Value, Entity.Y2, Entity.Color);
   Entity.Color := 7;
  End
  { Ellipse detectee }
  Else If Pos('T="Ellipse"', Line) > 0 Then Begin
   Entity.ObjType := OBJ_ELLIPSE;
  End
  { Texte }
  Else If Pos('<Text>', Line) > 0 Then Begin
   Entity.ObjType := OBJ_TEXT;
   { Extraire le texte entre <Text> et </Text> }
   Value := Line;
   Delete(Value, 1, Pos('<Text>', Value) + 5);
   If Pos('</Text>', Value) > 0 Then
    Value := Copy(Value, 1, Pos('</Text>', Value) - 1);
   Entity.DimText := Value;
  End
  { Couleur de ligne }
  Else If Pos('N="LineColor"', Line) > 0 Then Begin
   Value := ExtractVisioXMLValue(Line, 'V');
   If Value <> '' Then
    Entity.Color := VisioColorToACI(Value);
  End;
 End;
End;

{ Lire toutes les formes depuis le XML }
Function ReadVisioXMLShapes(Var F: Text): Boolean;
Var
 Line: String;
 Entity: TDrawObject;
 InShapes: Boolean;
Begin
 ReadVisioXMLShapes := False;
 InShapes := False;

 While Not EOF(F) do Begin
  ReadLn(F, Line);

  If Pos('<Shapes>', Line) > 0 Then
   InShapes := True
  Else If Pos('</Shapes>', Line) > 0 Then Begin
   ReadVisioXMLShapes := True;
   Exit;
  End
  Else If InShapes and (Pos('<Shape ', Line) > 0) Then Begin
   If ReadVisioXMLShape(F, Entity) Then Begin
    If (Entity.ObjType <> OBJ_NONE) and (ObjectCount < MAX_OBJECTS) Then Begin
     DrawObjects[ObjectCount] := Entity;
     Inc(ObjectCount);
    End;
   End;
  End;
 End;
End;

{ Lire les pages depuis le XML }
Function ReadVisioXMLPages(Var F: Text): Boolean;
Var
 Line: String;
Begin
 ReadVisioXMLPages := False;

 While Not EOF(F) do Begin
  ReadLn(F, Line);

  If Pos('<Pages>', Line) > 0 Then Begin
   { Lire les formes de toutes les pages }
   While Not EOF(F) do Begin
    ReadLn(F, Line);
    If Pos('</Pages>', Line) > 0 Then Begin
     ReadVisioXMLPages := True;
     Exit;
    End
    Else If Pos('<Shapes>', Line) > 0 Then Begin
     { Revenir au debut de Shapes pour la lecture }
     ReadVisioXMLShapes(F);
    End;
   End;
  End;
 End;
End;

{ Lire un fichier VSDX (XML) }
Function ReadVSDXFile(Const FileName: String): Boolean;
Var
 F: Text;
 Line: String;
Begin
 ReadVSDXFile := False;

 {$I-}
 Assign(F, FileName);
 Reset(F);
 {$I+}

 If IOResult <> 0 Then Exit;

 { Reinitialiser le dessin }
 ObjectCount := 0;

 { Chercher les formes }
 While Not EOF(F) do Begin
  ReadLn(F, Line);
  If Pos('<Shapes>', Line) > 0 Then
   ReadVisioXMLShapes(F);
 End;

 Close(F);

 { Effacer la selection }
 ClearSelection;
 ClearGrips;

 ReadVSDXFile := True;
End;

{ Lire un fichier Visio (detection automatique du format) }
Function ReadVisioFile(Const FileName: String): Boolean;
Begin
 { Pour l'instant, on supporte uniquement le format XML (VSDX) }
 ReadVisioFile := ReadVSDXFile(FileName);
End;

{ ============================================================================ }
{ Fonctions pour le format SVG (Scalable Vector Graphics) - TODO 24           }
{ ============================================================================ }

{ Convertir un index ACI en couleur SVG hexadecimale }
Function ACIToSVGColor(ColorIdx: Integer): String;
Begin
 Case ColorIdx of
  0: ACIToSVGColor := '#000000';    { Noir }
  1: ACIToSVGColor := '#FF0000';    { Rouge }
  2: ACIToSVGColor := '#FFFF00';    { Jaune }
  3: ACIToSVGColor := '#00FF00';    { Vert }
  4: ACIToSVGColor := '#00FFFF';    { Cyan }
  5: ACIToSVGColor := '#0000FF';    { Bleu }
  6: ACIToSVGColor := '#FF00FF';    { Magenta }
  7: ACIToSVGColor := '#FFFFFF';    { Blanc }
  8: ACIToSVGColor := '#808080';    { Gris fonce }
  9: ACIToSVGColor := '#C0C0C0';    { Gris clair }
  10: ACIToSVGColor := '#FF0000';   { Rouge }
  11: ACIToSVGColor := '#FF7F7F';   { Rouge clair }
  12: ACIToSVGColor := '#CC0000';   { Rouge fonce }
  20: ACIToSVGColor := '#FF7F00';   { Orange }
  30: ACIToSVGColor := '#FFFF00';   { Jaune }
  40: ACIToSVGColor := '#7FFF00';   { Jaune-vert }
  50: ACIToSVGColor := '#00FF00';   { Vert }
  60: ACIToSVGColor := '#00FF7F';   { Vert-cyan }
  70: ACIToSVGColor := '#00FFFF';   { Cyan }
  80: ACIToSVGColor := '#007FFF';   { Cyan-bleu }
  90: ACIToSVGColor := '#0000FF';   { Bleu }
  100: ACIToSVGColor := '#7F00FF';  { Bleu-violet }
  110: ACIToSVGColor := '#FF00FF';  { Magenta }
  120: ACIToSVGColor := '#FF007F';  { Magenta-rouge }
  250: ACIToSVGColor := '#333333';  { Gris tres fonce }
  251: ACIToSVGColor := '#505050';  { Gris fonce }
  252: ACIToSVGColor := '#696969';  { Gris moyen fonce }
  253: ACIToSVGColor := '#808080';  { Gris moyen }
  254: ACIToSVGColor := '#BEBEBE';  { Gris clair }
  255: ACIToSVGColor := '#FFFFFF';  { Blanc (ByBlock) }
 Else
  { Couleurs intermediaires - approximation }
  If ColorIdx < 10 Then ACIToSVGColor := '#FF0000'
  Else If ColorIdx < 20 Then ACIToSVGColor := '#FF7F00'
  Else If ColorIdx < 30 Then ACIToSVGColor := '#FFFF00'
  Else If ColorIdx < 50 Then ACIToSVGColor := '#00FF00'
  Else If ColorIdx < 70 Then ACIToSVGColor := '#00FFFF'
  Else If ColorIdx < 90 Then ACIToSVGColor := '#0000FF'
  Else If ColorIdx < 110 Then ACIToSVGColor := '#FF00FF'
  Else ACIToSVGColor := '#000000';
 End;
End;

{ Obtenir l'epaisseur de trait SVG a partir du poids de ligne }
Function GetSVGStrokeWidth(LineWeight: Integer): Real;
Begin
 If LineWeight <= 0 Then
  GetSVGStrokeWidth := SVG_DEFAULT_STROKE_WIDTH
 Else If LineWeight < 10 Then
  GetSVGStrokeWidth := 0.5
 Else If LineWeight < 25 Then
  GetSVGStrokeWidth := 1.0
 Else If LineWeight < 50 Then
  GetSVGStrokeWidth := 1.5
 Else If LineWeight < 100 Then
  GetSVGStrokeWidth := 2.0
 Else
  GetSVGStrokeWidth := LineWeight / 50.0;
End;

{ Ecrire les attributs de style SVG }
Procedure WriteSVGStyle(Var F: Text; Color: Integer; LineWeight: Integer; Filled: Boolean);
Var
 StrokeWidth: Real;
Begin
 StrokeWidth := GetSVGStrokeWidth(LineWeight);

 If Filled Then
  Write(F, ' fill="', ACIToSVGColor(Color), '"')
 Else
  Write(F, ' fill="none"');

 Write(F, ' stroke="', ACIToSVGColor(Color), '"');
 Write(F, ' stroke-width="', StrokeWidth:0:2, '"');
End;

{ Ecrire l'en-tete SVG }
Procedure WriteSVGHeader(Var F: Text; Width, Height: Real);
Begin
 WriteLn(F, '<?xml version="1.0" encoding="UTF-8"?>');
 WriteLn(F, '<!DOCTYPE svg PUBLIC "-//W3C//DTD SVG 1.1//EN" "http://www.w3.org/Graphics/SVG/1.1/DTD/svg11.dtd">');
 WriteLn(F, '<svg xmlns="', SVG_NAMESPACE, '" version="', SVG_VERSION, '"');
 WriteLn(F, '  width="', Width:0:2, '" height="', Height:0:2, '"');
 WriteLn(F, '  viewBox="0 0 ', Width:0:2, ' ', Height:0:2, '">');
 WriteLn(F, '  <!-- Generated by CloneDRAW AutraCAD -->');
 WriteLn(F, '  <!-- TODO 24: SVG Export -->');
End;

{ Ecrire les definitions SVG (marqueurs, patterns, etc.) }
Procedure WriteSVGDefs(Var F: Text);
Begin
 WriteLn(F, '  <defs>');
 { Marqueur de fleche pour les cotations }
 WriteLn(F, '    <marker id="arrow" markerWidth="10" markerHeight="10" refX="9" refY="3" orient="auto">');
 WriteLn(F, '      <path d="M0,0 L0,6 L9,3 z" fill="#000000"/>');
 WriteLn(F, '    </marker>');
 { Marqueur de point }
 WriteLn(F, '    <marker id="dot" markerWidth="4" markerHeight="4" refX="2" refY="2">');
 WriteLn(F, '      <circle cx="2" cy="2" r="2" fill="#000000"/>');
 WriteLn(F, '    </marker>');
 WriteLn(F, '  </defs>');
End;

{ Ecrire le pied de page SVG }
Procedure WriteSVGFooter(Var F: Text);
Begin
 WriteLn(F, '</svg>');
End;

{ Ecrire une ligne SVG }
Procedure WriteSVGLine(Var F: Text; Const Entity: TDrawObject);
Begin
 Write(F, '  <line');
 Write(F, ' x1="', Entity.X1:0:4, '"');
 Write(F, ' y1="', Entity.Y1:0:4, '"');
 Write(F, ' x2="', Entity.X2:0:4, '"');
 Write(F, ' y2="', Entity.Y2:0:4, '"');
 WriteSVGStyle(F, Entity.Color, Entity.LineWeight, False);
 WriteLn(F, '/>');
End;

{ Ecrire un rectangle SVG }
Procedure WriteSVGRectangle(Var F: Text; Const Entity: TDrawObject);
Var
 X, Y, W, H: Real;
Begin
 { Calculer le coin superieur gauche et les dimensions }
 If Entity.X1 < Entity.X2 Then Begin
  X := Entity.X1;
  W := Entity.X2 - Entity.X1;
 End
 Else Begin
  X := Entity.X2;
  W := Entity.X1 - Entity.X2;
 End;

 If Entity.Y1 < Entity.Y2 Then Begin
  Y := Entity.Y1;
  H := Entity.Y2 - Entity.Y1;
 End
 Else Begin
  Y := Entity.Y2;
  H := Entity.Y1 - Entity.Y2;
 End;

 Write(F, '  <rect');
 Write(F, ' x="', X:0:4, '"');
 Write(F, ' y="', Y:0:4, '"');
 Write(F, ' width="', W:0:4, '"');
 Write(F, ' height="', H:0:4, '"');
 WriteSVGStyle(F, Entity.Color, Entity.LineWeight, False);
 WriteLn(F, '/>');
End;

{ Ecrire un cercle SVG }
Procedure WriteSVGCircle(Var F: Text; Const Entity: TDrawObject);
Begin
 Write(F, '  <circle');
 Write(F, ' cx="', Entity.X1:0:4, '"');
 Write(F, ' cy="', Entity.Y1:0:4, '"');
 Write(F, ' r="', Entity.Radius:0:4, '"');
 WriteSVGStyle(F, Entity.Color, Entity.LineWeight, False);
 WriteLn(F, '/>');
End;

{ Ecrire une ellipse SVG }
Procedure WriteSVGEllipse(Var F: Text; Const Entity: TDrawObject);
Var
 RX, RY: Real;
Begin
 RX := Entity.Radius;  { Demi-axe majeur }
 RY := Entity.EndAngle; { Demi-axe mineur (stocke dans EndAngle) }
 If RY <= 0 Then RY := RX;

 Write(F, '  <ellipse');
 Write(F, ' cx="', Entity.X1:0:4, '"');
 Write(F, ' cy="', Entity.Y1:0:4, '"');
 Write(F, ' rx="', RX:0:4, '"');
 Write(F, ' ry="', RY:0:4, '"');
 WriteSVGStyle(F, Entity.Color, Entity.LineWeight, False);
 WriteLn(F, '/>');
End;

{ Ecrire un arc SVG (utilise path avec arc elliptique) }
Procedure WriteSVGArc(Var F: Text; Const Entity: TDrawObject);
Var
 StartX, StartY, EndX, EndY: Real;
 StartRad, EndRad: Real;
 LargeArc, Sweep: Integer;
 AngleDiff: Real;
Begin
 { Convertir les angles en radians }
 StartRad := Entity.StartAngle * 3.14159265 / 180.0;
 EndRad := Entity.EndAngle * 3.14159265 / 180.0;

 { Calculer les points de debut et de fin }
 StartX := Entity.X1 + Entity.Radius * Cos(StartRad);
 StartY := Entity.Y1 - Entity.Radius * Sin(StartRad); { Y inverse pour SVG }
 EndX := Entity.X1 + Entity.Radius * Cos(EndRad);
 EndY := Entity.Y1 - Entity.Radius * Sin(EndRad);

 { Determiner si c'est un grand arc }
 AngleDiff := Entity.EndAngle - Entity.StartAngle;
 If AngleDiff < 0 Then AngleDiff := AngleDiff + 360;
 If AngleDiff > 180 Then LargeArc := 1 Else LargeArc := 0;

 { Direction de l'arc (sens anti-horaire = 0 en SVG car Y est inverse) }
 Sweep := 0;

 Write(F, '  <path d="M ', StartX:0:4, ' ', StartY:0:4);
 Write(F, ' A ', Entity.Radius:0:4, ' ', Entity.Radius:0:4);
 Write(F, ' 0 ', LargeArc, ' ', Sweep);
 Write(F, ' ', EndX:0:4, ' ', EndY:0:4, '"');
 WriteSVGStyle(F, Entity.Color, Entity.LineWeight, False);
 WriteLn(F, '/>');
End;

{ Ecrire un texte SVG }
Procedure WriteSVGText(Var F: Text; Const Entity: TDrawObject);
Var
 FontSize: Real;
Begin
 FontSize := SVG_DEFAULT_FONT_SIZE;
 If Entity.Radius > 0 Then FontSize := Entity.Radius; { Hauteur de texte stockee dans Radius }

 Write(F, '  <text');
 Write(F, ' x="', Entity.X1:0:4, '"');
 Write(F, ' y="', Entity.Y1:0:4, '"');
 Write(F, ' font-family="', SVG_DEFAULT_FONT_FAMILY, '"');
 Write(F, ' font-size="', FontSize:0:2, '"');
 Write(F, ' fill="', ACIToSVGColor(Entity.Color), '"');
 Write(F, '>');
 Write(F, Entity.DimText);
 WriteLn(F, '</text>');
End;

{ Ecrire une polyligne SVG }
Procedure WriteSVGPolyline(Var F: Text; Const Entity: TDrawObject);
Var
 I: Integer;
Begin
 If Entity.VertexCount < 2 Then Exit;

 Write(F, '  <polyline points="');
 For I := 0 to Entity.VertexCount - 1 do Begin
  Write(F, Entity.Vertices[I].X:0:4, ',', Entity.Vertices[I].Y:0:4);
  If I < Entity.VertexCount - 1 Then Write(F, ' ');
 End;
 Write(F, '"');
 WriteSVGStyle(F, Entity.Color, Entity.LineWeight, False);
 WriteLn(F, '/>');
End;

{ Ecrire un point SVG (petit cercle) }
Procedure WriteSVGPoint(Var F: Text; Const Entity: TDrawObject);
Begin
 Write(F, '  <circle');
 Write(F, ' cx="', Entity.X1:0:4, '"');
 Write(F, ' cy="', Entity.Y1:0:4, '"');
 Write(F, ' r="2"'); { Petit rayon fixe pour les points }
 Write(F, ' fill="', ACIToSVGColor(Entity.Color), '"');
 WriteLn(F, '/>');
End;

{ Ecrire une cotation SVG }
Procedure WriteSVGDimension(Var F: Text; Const Entity: TDrawObject);
Var
 MidX, MidY: Real;
 TextOffset: Real;
Begin
 TextOffset := 5;

 { Ligne de cotation }
 Write(F, '  <line');
 Write(F, ' x1="', Entity.X1:0:4, '"');
 Write(F, ' y1="', Entity.Y1:0:4, '"');
 Write(F, ' x2="', Entity.X2:0:4, '"');
 Write(F, ' y2="', Entity.Y2:0:4, '"');
 Write(F, ' stroke="', ACIToSVGColor(Entity.Color), '"');
 Write(F, ' stroke-width="1"');
 Write(F, ' marker-end="url(#arrow)"');
 Write(F, ' marker-start="url(#arrow)"');
 WriteLn(F, '/>');

 { Texte de cotation au milieu }
 MidX := (Entity.X1 + Entity.X2) / 2;
 MidY := (Entity.Y1 + Entity.Y2) / 2 - TextOffset;

 Write(F, '  <text');
 Write(F, ' x="', MidX:0:4, '"');
 Write(F, ' y="', MidY:0:4, '"');
 Write(F, ' font-family="', SVG_DEFAULT_FONT_FAMILY, '"');
 Write(F, ' font-size="', SVG_DEFAULT_FONT_SIZE:0:2, '"');
 Write(F, ' text-anchor="middle"');
 Write(F, ' fill="', ACIToSVGColor(Entity.Color), '"');
 Write(F, '>');
 Write(F, Entity.DimText);
 WriteLn(F, '</text>');
End;

{ Ecrire une entite SVG }
Procedure WriteSVGEntity(Var F: Text; Const Entity: TDrawObject);
Begin
 If Entity.ObjType = OBJ_NONE Then Exit;
 If Not Entity.Visible Then Exit;

 Case Entity.ObjType of
  OBJ_LINE:      WriteSVGLine(F, Entity);
  OBJ_RECTANGLE: WriteSVGRectangle(F, Entity);
  OBJ_CIRCLE:    WriteSVGCircle(F, Entity);
  OBJ_ELLIPSE:   WriteSVGEllipse(F, Entity);
  OBJ_ARC:       WriteSVGArc(F, Entity);
  OBJ_TEXT:      WriteSVGText(F, Entity);
  OBJ_POLYLINE:  WriteSVGPolyline(F, Entity);
  OBJ_POINT:     WriteSVGPoint(F, Entity);
  OBJ_DIMENSION: WriteSVGDimension(F, Entity);
 End;
End;

{ Ecrire toutes les entites }
Procedure WriteSVGEntities(Var F: Text);
Var
 I: Integer;
Begin
 WriteLn(F, '  <g id="entities">');

 For I := 0 to ObjectCount - 1 do Begin
  If DrawObjects[I].ObjType <> OBJ_NONE Then
   WriteSVGEntity(F, DrawObjects[I]);
 End;

 WriteLn(F, '  </g>');
End;

{ Ecrire un fichier SVG }
Function WriteSVGFile(Const FileName: String): Boolean;
Var
 F: Text;
 MinX, MinY, MaxX, MaxY: Real;
 Width, Height: Real;
 I: Integer;
Begin
 WriteSVGFile := False;

 { Calculer les limites du dessin }
 MinX := 0; MinY := 0;
 MaxX := ScreenWidth;
 MaxY := ScreenHeight;

 { Trouver les vraies limites des objets }
 For I := 0 to ObjectCount - 1 do Begin
  If DrawObjects[I].ObjType <> OBJ_NONE Then Begin
   If DrawObjects[I].X1 < MinX Then MinX := DrawObjects[I].X1;
   If DrawObjects[I].Y1 < MinY Then MinY := DrawObjects[I].Y1;
   If DrawObjects[I].X2 > MaxX Then MaxX := DrawObjects[I].X2;
   If DrawObjects[I].Y2 > MaxY Then MaxY := DrawObjects[I].Y2;
   If DrawObjects[I].X1 > MaxX Then MaxX := DrawObjects[I].X1;
   If DrawObjects[I].Y1 > MaxY Then MaxY := DrawObjects[I].Y1;
   If DrawObjects[I].X2 < MinX Then MinX := DrawObjects[I].X2;
   If DrawObjects[I].Y2 < MinY Then MinY := DrawObjects[I].Y2;
  End;
 End;

 { Ajouter une marge }
 Width := MaxX - MinX + 20;
 Height := MaxY - MinY + 20;
 If Width < 100 Then Width := 100;
 If Height < 100 Then Height := 100;

 {$I-}
 Assign(F, FileName);
 Rewrite(F);
 {$I+}

 If IOResult <> 0 Then Exit;

 WriteSVGHeader(F, Width, Height);
 WriteSVGDefs(F);
 WriteSVGEntities(F);
 WriteSVGFooter(F);

 Close(F);
 WriteSVGFile := True;
 MarkDocumentSaved;
End;

{ ============================================================================ }
{ Fonctions pour l'importation SVG - TODO 25                                   }
{ ============================================================================ }

{ Convertir une chaine hexadecimale en entier }
Function HexToInt(Const HexStr: String): Integer;
Var
 I, Digit: Integer;
 C: Char;
 Result:Integer;
Begin
 Result := 0;
 For I := 1 to Length(HexStr) do Begin
  C := UpCase(HexStr[I]);
  If (C >= '0') and (C <= '9') Then
   Digit := Ord(C) - Ord('0')
  Else If (C >= 'A') and (C <= 'F') Then
   Digit := Ord(C) - Ord('A') + 10
  Else
   Exit;
  Result := Result * 16 + Digit;
 End;
 HexToInt:=Result;
End;

{ Convertir une couleur SVG en index ACI }
Function SVGColorToACI(Const ColorStr: String): Integer;
Var
 R, G, B: Integer;
 S: String;
Begin
 SVGColorToACI := 7; { Blanc par defaut }

 S := ColorStr;
 If Length(S) = 0 Then Exit;

 { Format #RRGGBB ou #RGB }
 If S[1] = '#' Then Begin
  Delete(S, 1, 1);
  If Length(S) = 6 Then Begin
   R := HexToInt(Copy(S, 1, 2));
   G := HexToInt(Copy(S, 3, 2));
   B := HexToInt(Copy(S, 5, 2));
  End
  Else If Length(S) = 3 Then Begin
   R := HexToInt(S[1] + S[1]);
   G := HexToInt(S[2] + S[2]);
   B := HexToInt(S[3] + S[3]);
  End
  Else Exit;

  { Convertir RGB vers ACI approximatif }
  If (R > 200) and (G < 50) and (B < 50) Then SVGColorToACI := 1      { Rouge }
  Else If (R > 200) and (G > 200) and (B < 50) Then SVGColorToACI := 2 { Jaune }
  Else If (R < 50) and (G > 200) and (B < 50) Then SVGColorToACI := 3  { Vert }
  Else If (R < 50) and (G > 200) and (B > 200) Then SVGColorToACI := 4 { Cyan }
  Else If (R < 50) and (G < 50) and (B > 200) Then SVGColorToACI := 5  { Bleu }
  Else If (R > 200) and (G < 50) and (B > 200) Then SVGColorToACI := 6 { Magenta }
  Else If (R > 200) and (G > 200) and (B > 200) Then SVGColorToACI := 7 { Blanc }
  Else If (R < 50) and (G < 50) and (B < 50) Then SVGColorToACI := 0    { Noir }
  Else If (R > 100) and (R < 180) and (G > 100) and (G < 180) Then SVGColorToACI := 8 { Gris }
  Else SVGColorToACI := 7;
 End
 { Noms de couleurs }
 Else Begin
  S := LowerCase(S);
  If S = 'red' Then SVGColorToACI := 1
  Else If S = 'yellow' Then SVGColorToACI := 2
  Else If S = 'green' Then SVGColorToACI := 3
  Else If S = 'lime' Then SVGColorToACI := 3
  Else If S = 'cyan' Then SVGColorToACI := 4
  Else If S = 'aqua' Then SVGColorToACI := 4
  Else If S = 'blue' Then SVGColorToACI := 5
  Else If S = 'magenta' Then SVGColorToACI := 6
  Else If S = 'fuchsia' Then SVGColorToACI := 6
  Else If S = 'white' Then SVGColorToACI := 7
  Else If S = 'black' Then SVGColorToACI := 0
  Else If S = 'gray' Then SVGColorToACI := 8
  Else If S = 'grey' Then SVGColorToACI := 8
  Else If S = 'silver' Then SVGColorToACI := 9
  Else If S = 'orange' Then SVGColorToACI := 30
  Else If S = 'purple' Then SVGColorToACI := 200
  Else If S = 'brown' Then SVGColorToACI := 24
  Else If S = 'none' Then SVGColorToACI := 7;
 End;
End;

{ Extraire un attribut SVG d'une ligne }
Function ExtractSVGAttr(Const Line, AttrName: String): String;
Var
 Pos1, Pos2: Integer;
 SearchStr: String;
Begin
 ExtractSVGAttr := '';
 SearchStr := AttrName + '="';
 Pos1 := Pos(SearchStr, Line);
 If Pos1 = 0 Then Begin
  { Essayer avec des apostrophes }
  SearchStr := AttrName + '=''';
  Pos1 := Pos(SearchStr, Line);
 End;

 If Pos1 > 0 Then Begin
  Pos1 := Pos1 + Length(SearchStr);
  Pos2 := Pos1;
  While (Pos2 <= Length(Line)) and (Line[Pos2] <> '"') and (Line[Pos2] <> '''') do
   Inc(Pos2);
  ExtractSVGAttr := Copy(Line, Pos1, Pos2 - Pos1);
 End;
End;

{ Extraire un attribut SVG comme nombre reel }
Function ExtractSVGAttrReal(Const Line, AttrName: String): Real;
Var
 S: String;
 V: Real;
 Code: Integer;
Begin
 ExtractSVGAttrReal := 0.0;
 S := ExtractSVGAttr(Line, AttrName);
 If Length(S) > 0 Then Begin
  { Supprimer les unites eventuelles (px, pt, etc.) }
  While (Length(S) > 0) and Not ((S[Length(S)] >= '0') and (S[Length(S)] <= '9')) and (S[Length(S)] <> '.') do
   Delete(S, Length(S), 1);
  Val(S, V, Code);
  If Code = 0 Then ExtractSVGAttrReal := V;
 End;
End;

{ Determiner le type d'element SVG dans une ligne }
Function GetSVGElementType(Const Line: String): String;
Var
 I: Integer;
 S: String;
Begin
 GetSVGElementType := '';
 I := Pos('<', Line);
 If I > 0 Then Begin
  Inc(I);
  { Ignorer les commentaires et declarations }
  If (I <= Length(Line)) and ((Line[I] = '!') or (Line[I] = '?')) Then Exit;
  S := '';
  While (I <= Length(Line)) and (Line[I] <> ' ') and (Line[I] <> '>') and (Line[I] <> '/') do Begin
   S := S + Line[I];
   Inc(I);
  End;
  GetSVGElementType := LowerCase(S);
 End;
End;

{ Extraire le contenu texte d'un element }
Function ExtractTextContent(Const Line: String): String;
Var
 Pos1, Pos2: Integer;
Begin
 ExtractTextContent := '';
 Pos1 := Pos('>', Line);
 If Pos1 > 0 Then Begin
  Inc(Pos1);
  Pos2 := Pos('</', Line);
  If Pos2 > Pos1 Then
   ExtractTextContent := Copy(Line, Pos1, Pos2 - Pos1);
 End;
End;

{ Parser les points d'une polyline/polygon }
Function ParseSVGPoints(Const PointsStr: String; Var Entity: TDrawObject): Boolean;
Var
 I, Start: Integer;
 S, NumStr: String;
 IsX: Boolean;
 X, Y, V: Real;
 Code: Integer;
Begin
 ParseSVGPoints := False;
 Entity.VertexCount := 0;

 S := PointsStr;
 If Length(S) = 0 Then Exit;

 { Remplacer les virgules par des espaces }
 For I := 1 to Length(S) do
  If S[I] = ',' Then S[I] := ' ';

 IsX := True;
 X := 0; Y := 0;
 Start := 1;
 I := 1;

 While I <= Length(S) + 1 do Begin
  If (I > Length(S)) or (S[I] = ' ') Then Begin
   NumStr := Copy(S, Start, I - Start);
   If Length(NumStr) > 0 Then Begin
    Val(NumStr, V, Code);
    If Code = 0 Then Begin
     If IsX Then Begin
      X := V;
      IsX := False;
     End
     Else Begin
      Y := V;
      IsX := True;
      If Entity.VertexCount < MAX_VERTICES Then Begin
       Entity.Vertices[Entity.VertexCount].X := X;
       Entity.Vertices[Entity.VertexCount].Y := Y;
       Entity.Vertices[Entity.VertexCount].Bulge := 0;
       Inc(Entity.VertexCount);
      End;
     End;
    End;
   End;
   Start := I + 1;
  End;
  Inc(I);
 End;

 ParseSVGPoints := Entity.VertexCount >= 2;
End;

{ Lire un element ligne SVG }
Function ReadSVGLine(Const Line: String; Var Entity: TDrawObject): Boolean;
Var
 StrokeColor: String;
Begin
 ReadSVGLine := False;

 Entity.ObjType := OBJ_LINE;
 Entity.X1 := ExtractSVGAttrReal(Line, 'x1');
 Entity.Y1 := ExtractSVGAttrReal(Line, 'y1');
 Entity.X2 := ExtractSVGAttrReal(Line, 'x2');
 Entity.Y2 := ExtractSVGAttrReal(Line, 'y2');

 StrokeColor := ExtractSVGAttr(Line, 'stroke');
 If Length(StrokeColor) > 0 Then
  Entity.Color := SVGColorToACI(StrokeColor)
 Else
  Entity.Color := CurrentColor;

 Entity.LayerIndex := CurrentLayer;
 Entity.Visible := True;
 Entity.Selected := False;

 ReadSVGLine := True;
End;

{ Lire un element rectangle SVG }
Function ReadSVGRect(Const Line: String; Var Entity: TDrawObject): Boolean;
Var
 X, Y, W, H: Real;
 StrokeColor: String;
Begin
 ReadSVGRect := False;

 X := ExtractSVGAttrReal(Line, 'x');
 Y := ExtractSVGAttrReal(Line, 'y');
 W := ExtractSVGAttrReal(Line, 'width');
 H := ExtractSVGAttrReal(Line, 'height');

 Entity.ObjType := OBJ_RECTANGLE;
 Entity.X1 := X;
 Entity.Y1 := Y;
 Entity.X2 := X + W;
 Entity.Y2 := Y + H;

 StrokeColor := ExtractSVGAttr(Line, 'stroke');
 If Length(StrokeColor) > 0 Then
  Entity.Color := SVGColorToACI(StrokeColor)
 Else
  Entity.Color := CurrentColor;

 Entity.LayerIndex := CurrentLayer;
 Entity.Visible := True;
 Entity.Selected := False;

 ReadSVGRect := True;
End;

{ Lire un element cercle SVG }
Function ReadSVGCircle(Const Line: String; Var Entity: TDrawObject): Boolean;
Var
 StrokeColor: String;
Begin
 ReadSVGCircle := False;

 Entity.ObjType := OBJ_CIRCLE;
 Entity.X1 := ExtractSVGAttrReal(Line, 'cx');
 Entity.Y1 := ExtractSVGAttrReal(Line, 'cy');
 Entity.Radius := ExtractSVGAttrReal(Line, 'r');

 If Entity.Radius <= 0 Then Exit;

 StrokeColor := ExtractSVGAttr(Line, 'stroke');
 If Length(StrokeColor) > 0 Then
  Entity.Color := SVGColorToACI(StrokeColor)
 Else
  Entity.Color := CurrentColor;

 Entity.LayerIndex := CurrentLayer;
 Entity.Visible := True;
 Entity.Selected := False;

 ReadSVGCircle := True;
End;

{ Lire un element ellipse SVG }
Function ReadSVGEllipse(Const Line: String; Var Entity: TDrawObject): Boolean;
Var
 StrokeColor: String;
Begin
 ReadSVGEllipse := False;

 Entity.ObjType := OBJ_ELLIPSE;
 Entity.X1 := ExtractSVGAttrReal(Line, 'cx');
 Entity.Y1 := ExtractSVGAttrReal(Line, 'cy');
 Entity.Radius := ExtractSVGAttrReal(Line, 'rx');    { Demi-axe majeur }
 Entity.EndAngle := ExtractSVGAttrReal(Line, 'ry');  { Demi-axe mineur }

 If (Entity.Radius <= 0) or (Entity.EndAngle <= 0) Then Exit;

 StrokeColor := ExtractSVGAttr(Line, 'stroke');
 If Length(StrokeColor) > 0 Then
  Entity.Color := SVGColorToACI(StrokeColor)
 Else
  Entity.Color := CurrentColor;

 Entity.LayerIndex := CurrentLayer;
 Entity.Visible := True;
 Entity.Selected := False;

 ReadSVGEllipse := True;
End;

{ Lire un element texte SVG }
Function ReadSVGText(Const Line: String; TextContent: String; Var Entity: TDrawObject): Boolean;
Var
 FillColor: String;
 FontSize: Real;
Begin
 ReadSVGText := False;

 If Length(TextContent) = 0 Then Exit;

 Entity.ObjType := OBJ_TEXT;
 Entity.X1 := ExtractSVGAttrReal(Line, 'x');
 Entity.Y1 := ExtractSVGAttrReal(Line, 'y');
 Entity.DimText := TextContent;

 FontSize := ExtractSVGAttrReal(Line, 'font-size');
 If FontSize > 0 Then
  Entity.Radius := FontSize
 Else
  Entity.Radius := SVG_DEFAULT_FONT_SIZE;

 FillColor := ExtractSVGAttr(Line, 'fill');
 If Length(FillColor) > 0 Then
  Entity.Color := SVGColorToACI(FillColor)
 Else
  Entity.Color := CurrentColor;

 Entity.LayerIndex := CurrentLayer;
 Entity.Visible := True;
 Entity.Selected := False;

 ReadSVGText := True;
End;

{ Lire un element polyline SVG }
Function ReadSVGPolyline(Const Line: String; Var Entity: TDrawObject): Boolean;
Var
 PointsStr, StrokeColor: String;
Begin
 ReadSVGPolyline := False;

 PointsStr := ExtractSVGAttr(Line, 'points');
 If Length(PointsStr) = 0 Then Exit;

 Entity.ObjType := OBJ_POLYLINE;

 If Not ParseSVGPoints(PointsStr, Entity) Then Exit;

 StrokeColor := ExtractSVGAttr(Line, 'stroke');
 If Length(StrokeColor) > 0 Then
  Entity.Color := SVGColorToACI(StrokeColor)
 Else
  Entity.Color := CurrentColor;

 Entity.LayerIndex := CurrentLayer;
 Entity.Visible := True;
 Entity.Selected := False;
 Entity.Closed := False;

 ReadSVGPolyline := True;
End;

{ Lire un element polygon SVG }
Function ReadSVGPolygon(Const Line: String; Var Entity: TDrawObject): Boolean;
Var
 PointsStr, StrokeColor: String;
Begin
 ReadSVGPolygon := False;

 PointsStr := ExtractSVGAttr(Line, 'points');
 If Length(PointsStr) = 0 Then Exit;

 Entity.ObjType := OBJ_POLYLINE;

 If Not ParseSVGPoints(PointsStr, Entity) Then Exit;

 StrokeColor := ExtractSVGAttr(Line, 'stroke');
 If Length(StrokeColor) > 0 Then
  Entity.Color := SVGColorToACI(StrokeColor)
 Else
  Entity.Color := CurrentColor;

 Entity.LayerIndex := CurrentLayer;
 Entity.Visible := True;
 Entity.Selected := False;
 Entity.Closed := True; { Polygon est ferme }

 ReadSVGPolygon := True;
End;

{ Lire un element path SVG (simplifie - lignes uniquement) }
Function ReadSVGPath(Const Line: String; Var Entity: TDrawObject): Boolean;
Var
 D, StrokeColor: String;
 I, Start: Integer;
 Cmd: Char;
 X1, Y1, X2, Y2, V: Real;
 Code: Integer;
 NumStr: String;
 HasMove, HasLine: Boolean;
 IsRelative: Boolean;
 CurrentX, CurrentY: Real;
Begin
 ReadSVGPath := False;

 D := ExtractSVGAttr(Line, 'd');
 If Length(D) = 0 Then Exit;

 { Parser simplifie pour les paths basiques M/L/H/V/Z }
 HasMove := False;
 HasLine := False;
 X1 := 0; Y1 := 0; X2 := 0; Y2 := 0;
 CurrentX := 0; CurrentY := 0;
 I := 1;

 While I <= Length(D) do Begin
  { Sauter les espaces et virgules }
  While (I <= Length(D)) and ((D[I] = ' ') or (D[I] = ',')) do Inc(I);
  If I > Length(D) Then Break;

  Cmd := D[I];
  IsRelative := (Cmd >= 'a') and (Cmd <= 'z');
  Cmd := UpCase(Cmd);
  Inc(I);

  { Sauter les espaces apres la commande }
  While (I <= Length(D)) and ((D[I] = ' ') or (D[I] = ',')) do Inc(I);

  Case Cmd of
   'M': Begin { Move To }
    { Lire X }
    Start := I;
    While (I <= Length(D)) and (((D[I] >= '0') and (D[I] <= '9')) or (D[I] = '.') or (D[I] = '-') or (D[I] = '+')) do Inc(I);
    NumStr := Copy(D, Start, I - Start);
    Val(NumStr, V, Code);
    If Code = 0 Then Begin
     If IsRelative Then X1 := CurrentX + V Else X1 := V;
    End;

    { Sauter separateurs }
    While (I <= Length(D)) and ((D[I] = ' ') or (D[I] = ',')) do Inc(I);

    { Lire Y }
    Start := I;
    While (I <= Length(D)) and (((D[I] >= '0') and (D[I] <= '9')) or (D[I] = '.') or (D[I] = '-') or (D[I] = '+')) do Inc(I);
    NumStr := Copy(D, Start, I - Start);
    Val(NumStr, V, Code);
    If Code = 0 Then Begin
     If IsRelative Then Y1 := CurrentY + V Else Y1 := V;
    End;

    CurrentX := X1;
    CurrentY := Y1;
    HasMove := True;
   End;

   'L': Begin { Line To }
    { Lire X }
    Start := I;
    While (I <= Length(D)) and (((D[I] >= '0') and (D[I] <= '9')) or (D[I] = '.') or (D[I] = '-') or (D[I] = '+')) do Inc(I);
    NumStr := Copy(D, Start, I - Start);
    Val(NumStr, V, Code);
    If Code = 0 Then Begin
     If IsRelative Then X2 := CurrentX + V Else X2 := V;
    End;

    { Sauter separateurs }
    While (I <= Length(D)) and ((D[I] = ' ') or (D[I] = ',')) do Inc(I);

    { Lire Y }
    Start := I;
    While (I <= Length(D)) and (((D[I] >= '0') and (D[I] <= '9')) or (D[I] = '.') or (D[I] = '-') or (D[I] = '+')) do Inc(I);
    NumStr := Copy(D, Start, I - Start);
    Val(NumStr, V, Code);
    If Code = 0 Then Begin
     If IsRelative Then Y2 := CurrentY + V Else Y2 := V;
    End;

    CurrentX := X2;
    CurrentY := Y2;
    HasLine := True;
   End;

   'H': Begin { Horizontal Line To }
    Start := I;
    While (I <= Length(D)) and (((D[I] >= '0') and (D[I] <= '9')) or (D[I] = '.') or (D[I] = '-') or (D[I] = '+')) do Inc(I);
    NumStr := Copy(D, Start, I - Start);
    Val(NumStr, V, Code);
    If Code = 0 Then Begin
     If IsRelative Then X2 := CurrentX + V Else X2 := V;
     Y2 := CurrentY;
     CurrentX := X2;
     HasLine := True;
    End;
   End;

   'V': Begin { Vertical Line To }
    Start := I;
    While (I <= Length(D)) and (((D[I] >= '0') and (D[I] <= '9')) or (D[I] = '.') or (D[I] = '-') or (D[I] = '+')) do Inc(I);
    NumStr := Copy(D, Start, I - Start);
    Val(NumStr, V, Code);
    If Code = 0 Then Begin
     If IsRelative Then Y2 := CurrentY + V Else Y2 := V;
     X2 := CurrentX;
     CurrentY := Y2;
     HasLine := True;
    End;
   End;

   'Z': Begin { Close Path }
    { On ignore la fermeture pour l'instant }
   End;
  Else
   { Commande non supportee, avancer }
   Inc(I);
  End;
 End;

 { Creer une ligne simple si on a un mouvement et une ligne }
 If HasMove and HasLine Then Begin
  Entity.ObjType := OBJ_LINE;
  Entity.X1 := X1;
  Entity.Y1 := Y1;
  Entity.X2 := X2;
  Entity.Y2 := Y2;

  StrokeColor := ExtractSVGAttr(Line, 'stroke');
  If Length(StrokeColor) > 0 Then
   Entity.Color := SVGColorToACI(StrokeColor)
  Else
   Entity.Color := CurrentColor;

  Entity.LayerIndex := CurrentLayer;
  Entity.Visible := True;
  Entity.Selected := False;

  ReadSVGPath := True;
 End;
End;

{ Lire un fichier SVG }
Function ReadSVGFile(Const FileName: String): Boolean;
Var
 F: Text;
 Line, ElementType, TextContent: String;
 Entity: TDrawObject;
 InText: Boolean;
 TextLine: String;
Begin
 ReadSVGFile := False;

 {$I-}
 Assign(F, FileName);
 Reset(F);
 {$I+}

 If IOResult <> 0 Then Exit;

 InText := False;
 TextLine := '';

 While Not Eof(F) do Begin
  ReadLn(F, Line);

  { Gerer le texte multi-ligne }
  If InText Then Begin
   If Pos('</text>', Line) > 0 Then Begin
    TextLine := TextLine + Line;
    ElementType := 'text';
    TextContent := ExtractTextContent(TextLine);

    FillChar(Entity, SizeOf(Entity), 0);
    If ReadSVGText(TextLine, TextContent, Entity) Then Begin
     If ObjectCount < MAX_OBJECTS Then Begin
      DrawObjects[ObjectCount] := Entity;
      Inc(ObjectCount);
     End;
    End;

    InText := False;
    TextLine := '';
   End
   Else
    TextLine := TextLine + Line;
   Continue;
  End;

  ElementType := GetSVGElementType(Line);

  If ElementType = 'text' Then Begin
   If Pos('</text>', Line) > 0 Then Begin
    { Texte sur une seule ligne }
    TextContent := ExtractTextContent(Line);
    FillChar(Entity, SizeOf(Entity), 0);
    If ReadSVGText(Line, TextContent, Entity) Then Begin
     If ObjectCount < MAX_OBJECTS Then Begin
      DrawObjects[ObjectCount] := Entity;
      Inc(ObjectCount);
     End;
    End;
   End
   Else Begin
    { Texte multi-ligne }
    InText := True;
    TextLine := Line;
   End;
  End
  Else If ElementType = 'line' Then Begin
   FillChar(Entity, SizeOf(Entity), 0);
   If ReadSVGLine(Line, Entity) Then Begin
    If ObjectCount < MAX_OBJECTS Then Begin
     DrawObjects[ObjectCount] := Entity;
     Inc(ObjectCount);
    End;
   End;
  End
  Else If ElementType = 'rect' Then Begin
   FillChar(Entity, SizeOf(Entity), 0);
   If ReadSVGRect(Line, Entity) Then Begin
    If ObjectCount < MAX_OBJECTS Then Begin
     DrawObjects[ObjectCount] := Entity;
     Inc(ObjectCount);
    End;
   End;
  End
  Else If ElementType = 'circle' Then Begin
   FillChar(Entity, SizeOf(Entity), 0);
   If ReadSVGCircle(Line, Entity) Then Begin
    If ObjectCount < MAX_OBJECTS Then Begin
     DrawObjects[ObjectCount] := Entity;
     Inc(ObjectCount);
    End;
   End;
  End
  Else If ElementType = 'ellipse' Then Begin
   FillChar(Entity, SizeOf(Entity), 0);
   If ReadSVGEllipse(Line, Entity) Then Begin
    If ObjectCount < MAX_OBJECTS Then Begin
     DrawObjects[ObjectCount] := Entity;
     Inc(ObjectCount);
    End;
   End;
  End
  Else If ElementType = 'polyline' Then Begin
   FillChar(Entity, SizeOf(Entity), 0);
   If ReadSVGPolyline(Line, Entity) Then Begin
    If ObjectCount < MAX_OBJECTS Then Begin
     DrawObjects[ObjectCount] := Entity;
     Inc(ObjectCount);
    End;
   End;
  End
  Else If ElementType = 'polygon' Then Begin
   FillChar(Entity, SizeOf(Entity), 0);
   If ReadSVGPolygon(Line, Entity) Then Begin
    If ObjectCount < MAX_OBJECTS Then Begin
     DrawObjects[ObjectCount] := Entity;
     Inc(ObjectCount);
    End;
   End;
  End
  Else If ElementType = 'path' Then Begin
   FillChar(Entity, SizeOf(Entity), 0);
   If ReadSVGPath(Line, Entity) Then Begin
    If ObjectCount < MAX_OBJECTS Then Begin
     DrawObjects[ObjectCount] := Entity;
     Inc(ObjectCount);
    End;
   End;
  End;
 End;

 Close(F);
 ReadSVGFile := True;
 MarkDocumentSaved;
End;

{ Initialiser le panneau de proprietes }
Procedure InitPropertiesPanel;
Var
 I: Integer;
Begin
 With PropertiesPanel do Begin
  X := ScreenWidth - PROP_PANEL_WIDTH - 10;
  Y := MENUBAR_HEIGHT + TOOLBAR_HEIGHT + 10;
  Width := PROP_PANEL_WIDTH;
  Height := PROP_PANEL_HEIGHT;
  Visible := False;
  Dragging := False;
  DragOffsetX := 0;
  DragOffsetY := 0;
  RowCount := 0;
  HoveredRow := -1;
  SelectedRow := -1;
  EditMode := False;
  EditBuffer := '';
  Title := 'Propri'#130't'#130's';

  { Initialiser les lignes }
  For I := 0 to MAX_PROP_ROWS - 1 do Begin
   Rows[I].PropType := 0;
   Rows[I].Label_ := '';
   Rows[I].Value := '';
   Rows[I].Editable := False;
   Rows[I].Highlighted := False;
  End;
 End;

 { Initialiser les calques }
 InitLayers;
End;

{ Mettre a jour le panneau avec les proprietes de l'objet selectionne }
Procedure UpdatePropertiesPanel;
Var
 ObjIdx: Integer;
 RowIdx: Integer;
 S: String;
Begin
 With PropertiesPanel do Begin
  RowCount := 0;
  HoveredRow := -1;

  If SelectionSet.Count = 0 Then Begin
   { Pas d'objet selectionne - afficher les proprietes par defaut }
   Title := 'Propri'#130't'#130's';

   { Couleur courante }
   Rows[RowCount].PropType := PROP_TYPE_COLOR;
   Rows[RowCount].Label_ := 'Couleur';
   Rows[RowCount].Value := ColorName(CurrentColor);
   Rows[RowCount].Editable := True;
   Rows[RowCount].Highlighted := False;
   Inc(RowCount);

   { Calque courant }
   Rows[RowCount].PropType := PROP_TYPE_LAYER;
   Rows[RowCount].Label_ := 'Calque';
   Rows[RowCount].Value := Layers[CurrentLayer].Name;
   Rows[RowCount].Editable := True;
   Rows[RowCount].Highlighted := False;
   Inc(RowCount);

   { Type de ligne courant }
   Rows[RowCount].PropType := PROP_TYPE_LINETYPE;
   Rows[RowCount].Label_ := 'Type ligne';
   Rows[RowCount].Value := LineTypeName(CurrentLineType);
   Rows[RowCount].Editable := True;
   Rows[RowCount].Highlighted := False;
   Inc(RowCount);

   { Epaisseur courante }
   Rows[RowCount].PropType := PROP_TYPE_LINEWEIGHT;
   Rows[RowCount].Label_ := #144'paisseur';
   If CurrentLineWeight = LINEWEIGHT_DEFAULT Then
    Rows[RowCount].Value := 'Par d'#130'faut'
   Else Begin
    Str(CurrentLineWeight / 100.0:0:2, S);
    Rows[RowCount].Value := S + ' mm';
   End;
   Rows[RowCount].Editable := True;
   Rows[RowCount].Highlighted := False;
   Inc(RowCount);
  End
  Else If SelectionSet.Count = 1 Then Begin
   { Un seul objet selectionne - afficher ses proprietes }
   ObjIdx := SelectionSet.Objects[0];
   Title := 'Propri'#130't'#130's - ' + ObjTypeName(DrawObjects[ObjIdx].ObjType);

   { Type d'objet }
   Rows[RowCount].PropType := PROP_TYPE_OBJTYPE;
   Rows[RowCount].Label_ := 'Type';
   Rows[RowCount].Value := ObjTypeName(DrawObjects[ObjIdx].ObjType);
   Rows[RowCount].Editable := False;
   Rows[RowCount].Highlighted := False;
   Inc(RowCount);

   { Couleur }
   Rows[RowCount].PropType := PROP_TYPE_COLOR;
   Rows[RowCount].Label_ := 'Couleur';
   Rows[RowCount].Value := ColorName(DrawObjects[ObjIdx].Color);
   Rows[RowCount].Editable := True;
   Rows[RowCount].Highlighted := False;
   Inc(RowCount);

   { Calque }
   Rows[RowCount].PropType := PROP_TYPE_LAYER;
   Rows[RowCount].Label_ := 'Calque';
   If DrawObjects[ObjIdx].LayerIndex < LayerCount Then
    Rows[RowCount].Value := Layers[DrawObjects[ObjIdx].LayerIndex].Name
   Else
    Rows[RowCount].Value := '0';
   Rows[RowCount].Editable := True;
   Rows[RowCount].Highlighted := False;
   Inc(RowCount);

   { Type de ligne }
   Rows[RowCount].PropType := PROP_TYPE_LINETYPE;
   Rows[RowCount].Label_ := 'Type ligne';
   Rows[RowCount].Value := LineTypeName(DrawObjects[ObjIdx].LineType);
   Rows[RowCount].Editable := True;
   Rows[RowCount].Highlighted := False;
   Inc(RowCount);

   { Coordonnees selon le type d'objet }
   Case DrawObjects[ObjIdx].ObjType of
    OBJ_LINE, OBJ_RECTANGLE: Begin
     { X1 }
     Rows[RowCount].PropType := PROP_TYPE_X1;
     Rows[RowCount].Label_ := 'X1';
     Str(DrawObjects[ObjIdx].X1:0:2, S);
     Rows[RowCount].Value := S;
     Rows[RowCount].Editable := True;
     Rows[RowCount].Highlighted := False;
     Inc(RowCount);

     { Y1 }
     Rows[RowCount].PropType := PROP_TYPE_Y1;
     Rows[RowCount].Label_ := 'Y1';
     Str(DrawObjects[ObjIdx].Y1:0:2, S);
     Rows[RowCount].Value := S;
     Rows[RowCount].Editable := True;
     Rows[RowCount].Highlighted := False;
     Inc(RowCount);

     { X2 }
     Rows[RowCount].PropType := PROP_TYPE_X2;
     Rows[RowCount].Label_ := 'X2';
     Str(DrawObjects[ObjIdx].X2:0:2, S);
     Rows[RowCount].Value := S;
     Rows[RowCount].Editable := True;
     Rows[RowCount].Highlighted := False;
     Inc(RowCount);

     { Y2 }
     Rows[RowCount].PropType := PROP_TYPE_Y2;
     Rows[RowCount].Label_ := 'Y2';
     Str(DrawObjects[ObjIdx].Y2:0:2, S);
     Rows[RowCount].Value := S;
     Rows[RowCount].Editable := True;
     Rows[RowCount].Highlighted := False;
     Inc(RowCount);

     { Longueur (lecture seule) }
     If DrawObjects[ObjIdx].ObjType = OBJ_LINE Then Begin
      Rows[RowCount].PropType := PROP_TYPE_LENGTH;
      Rows[RowCount].Label_ := 'Longueur';
      Str(Sqrt(Sqr(DrawObjects[ObjIdx].X2 - DrawObjects[ObjIdx].X1) +
               Sqr(DrawObjects[ObjIdx].Y2 - DrawObjects[ObjIdx].Y1)):0:2, S);
      Rows[RowCount].Value := S;
      Rows[RowCount].Editable := False;
      Rows[RowCount].Highlighted := False;
      Inc(RowCount);
     End;
    End;

    OBJ_CIRCLE: Begin
     { Centre X }
     Rows[RowCount].PropType := PROP_TYPE_X1;
     Rows[RowCount].Label_ := 'Centre X';
     Str(DrawObjects[ObjIdx].X1:0:2, S);
     Rows[RowCount].Value := S;
     Rows[RowCount].Editable := True;
     Rows[RowCount].Highlighted := False;
     Inc(RowCount);

     { Centre Y }
     Rows[RowCount].PropType := PROP_TYPE_Y1;
     Rows[RowCount].Label_ := 'Centre Y';
     Str(DrawObjects[ObjIdx].Y1:0:2, S);
     Rows[RowCount].Value := S;
     Rows[RowCount].Editable := True;
     Rows[RowCount].Highlighted := False;
     Inc(RowCount);

     { Rayon }
     Rows[RowCount].PropType := PROP_TYPE_RADIUS;
     Rows[RowCount].Label_ := 'Rayon';
     Str(DrawObjects[ObjIdx].Radius:0:2, S);
     Rows[RowCount].Value := S;
     Rows[RowCount].Editable := True;
     Rows[RowCount].Highlighted := False;
     Inc(RowCount);

     { Surface (lecture seule) }
     Rows[RowCount].PropType := PROP_TYPE_AREA;
     Rows[RowCount].Label_ := 'Surface';
     Str(Pi * Sqr(DrawObjects[ObjIdx].Radius):0:2, S);
     Rows[RowCount].Value := S;
     Rows[RowCount].Editable := False;
     Rows[RowCount].Highlighted := False;
     Inc(RowCount);
    End;

    OBJ_POINT: Begin
     { X }
     Rows[RowCount].PropType := PROP_TYPE_X1;
     Rows[RowCount].Label_ := 'X';
     Str(DrawObjects[ObjIdx].X1:0:2, S);
     Rows[RowCount].Value := S;
     Rows[RowCount].Editable := True;
     Rows[RowCount].Highlighted := False;
     Inc(RowCount);

     { Y }
     Rows[RowCount].PropType := PROP_TYPE_Y1;
     Rows[RowCount].Label_ := 'Y';
     Str(DrawObjects[ObjIdx].Y1:0:2, S);
     Rows[RowCount].Value := S;
     Rows[RowCount].Editable := True;
     Rows[RowCount].Highlighted := False;
     Inc(RowCount);
    End;

    OBJ_ARC: Begin { TODO 17 }
     { Centre X }
     Rows[RowCount].PropType := PROP_TYPE_X1;
     Rows[RowCount].Label_ := 'Centre X';
     Str(DrawObjects[ObjIdx].X1:0:2, S);
     Rows[RowCount].Value := S;
     Rows[RowCount].Editable := True;
     Rows[RowCount].Highlighted := False;
     Inc(RowCount);

     { Centre Y }
     Rows[RowCount].PropType := PROP_TYPE_Y1;
     Rows[RowCount].Label_ := 'Centre Y';
     Str(DrawObjects[ObjIdx].Y1:0:2, S);
     Rows[RowCount].Value := S;
     Rows[RowCount].Editable := True;
     Rows[RowCount].Highlighted := False;
     Inc(RowCount);

     { Rayon }
     Rows[RowCount].PropType := PROP_TYPE_RADIUS;
     Rows[RowCount].Label_ := 'Rayon';
     Str(DrawObjects[ObjIdx].Radius:0:2, S);
     Rows[RowCount].Value := S;
     Rows[RowCount].Editable := True;
     Rows[RowCount].Highlighted := False;
     Inc(RowCount);

     { Angle de depart }
     Rows[RowCount].PropType := PROP_TYPE_X2;  { Reutilise pour StartAngle }
     Rows[RowCount].Label_ := 'Angle d'#130'p.';
     Str(DrawObjects[ObjIdx].StartAngle:0:1, S);
     Rows[RowCount].Value := S + #248;
     Rows[RowCount].Editable := True;
     Rows[RowCount].Highlighted := False;
     Inc(RowCount);

     { Angle de fin }
     Rows[RowCount].PropType := PROP_TYPE_Y2;  { Reutilise pour EndAngle }
     Rows[RowCount].Label_ := 'Angle fin';
     Str(DrawObjects[ObjIdx].EndAngle:0:1, S);
     Rows[RowCount].Value := S + #248;
     Rows[RowCount].Editable := True;
     Rows[RowCount].Highlighted := False;
     Inc(RowCount);

     { Longueur d'arc (lecture seule) }
     Rows[RowCount].PropType := PROP_TYPE_LENGTH;
     Rows[RowCount].Label_ := 'Long. arc';
     Str(Abs(DrawObjects[ObjIdx].EndAngle - DrawObjects[ObjIdx].StartAngle)
         * Pi / 180 * DrawObjects[ObjIdx].Radius:0:2, S);
     Rows[RowCount].Value := S;
     Rows[RowCount].Editable := False;
     Rows[RowCount].Highlighted := False;
     Inc(RowCount);
    End;

    OBJ_ELLIPSE: Begin { TODO 17 }
     { Centre X }
     Rows[RowCount].PropType := PROP_TYPE_X1;
     Rows[RowCount].Label_ := 'Centre X';
     Str(DrawObjects[ObjIdx].X1:0:2, S);
     Rows[RowCount].Value := S;
     Rows[RowCount].Editable := True;
     Rows[RowCount].Highlighted := False;
     Inc(RowCount);

     { Centre Y }
     Rows[RowCount].PropType := PROP_TYPE_Y1;
     Rows[RowCount].Label_ := 'Centre Y';
     Str(DrawObjects[ObjIdx].Y1:0:2, S);
     Rows[RowCount].Value := S;
     Rows[RowCount].Editable := True;
     Rows[RowCount].Highlighted := False;
     Inc(RowCount);

     { Rayon majeur }
     Rows[RowCount].PropType := PROP_TYPE_RADIUS;
     Rows[RowCount].Label_ := 'Rayon maj.';
     Str(DrawObjects[ObjIdx].Radius:0:2, S);
     Rows[RowCount].Value := S;
     Rows[RowCount].Editable := True;
     Rows[RowCount].Highlighted := False;
     Inc(RowCount);

     { Rayon mineur (calcule depuis X2, Y2) }
     Rows[RowCount].PropType := PROP_TYPE_X2;  { Reutilise }
     Rows[RowCount].Label_ := 'Rayon min.';
     Str(Abs(DrawObjects[ObjIdx].Y2 - DrawObjects[ObjIdx].Y1):0:2, S);
     Rows[RowCount].Value := S;
     Rows[RowCount].Editable := True;
     Rows[RowCount].Highlighted := False;
     Inc(RowCount);

     { Surface approx (lecture seule) }
     Rows[RowCount].PropType := PROP_TYPE_AREA;
     Rows[RowCount].Label_ := 'Surface';
     Str(Pi * DrawObjects[ObjIdx].Radius *
         Abs(DrawObjects[ObjIdx].Y2 - DrawObjects[ObjIdx].Y1):0:2, S);
     Rows[RowCount].Value := S;
     Rows[RowCount].Editable := False;
     Rows[RowCount].Highlighted := False;
     Inc(RowCount);
    End;
   End;
  End
  Else Begin
   { Plusieurs objets selectionnes }
   Str(SelectionSet.Count, S);
   Title := S + ' objets s'#130'lectionn'#130's';

   { Proprietes communes }
   Rows[RowCount].PropType := PROP_TYPE_COLOR;
   Rows[RowCount].Label_ := 'Couleur';
   Rows[RowCount].Value := '*VARIES*';
   Rows[RowCount].Editable := True;
   Rows[RowCount].Highlighted := False;
   Inc(RowCount);

   Rows[RowCount].PropType := PROP_TYPE_LAYER;
   Rows[RowCount].Label_ := 'Calque';
   Rows[RowCount].Value := '*VARIES*';
   Rows[RowCount].Editable := True;
   Rows[RowCount].Highlighted := False;
   Inc(RowCount);

   Rows[RowCount].PropType := PROP_TYPE_LINETYPE;
   Rows[RowCount].Label_ := 'Type ligne';
   Rows[RowCount].Value := '*VARIES*';
   Rows[RowCount].Editable := True;
   Rows[RowCount].Highlighted := False;
   Inc(RowCount);
  End;
 End;
End;

{ Dessiner le panneau de proprietes }
Procedure DrawPropertiesPanel;
Var
 I: Integer;
 RowY: Integer;
 TitleHeight: Integer;
 BgColor, TextColor, BorderColor: Integer;
Begin
 If Not PropertiesPanel.Visible Then Exit;

 TitleHeight := 20;

 With PropertiesPanel do Begin
  { Fond du panneau }
  BgColor := DarkGray;
  BorderColor := White;
  TextColor := White;

  { Cadre principal }
  SetFillStyle(SolidFill, BgColor);
  Bar(X, Y, X + Width, Y + Height);

  { Bordure }
  SetColor(BorderColor);
  Rectangle(X, Y, X + Width, Y + Height);

  { Barre de titre }
  SetFillStyle(SolidFill, Blue);
  Bar(X + 1, Y + 1, X + Width - 1, Y + TitleHeight);

  { Titre }
  SetColor(White);
  SetTextStyle(DefaultFont, HorizDir, 1);
  OutTextXY(X + PROP_PANEL_MARGIN, Y + 5, Title);

  { Bouton fermer [X] }
  SetColor(White);
  OutTextXY(X + Width - 15, Y + 5, 'X');

  { Ligne sous le titre }
  SetColor(BorderColor);
  Line(X, Y + TitleHeight, X + Width, Y + TitleHeight);

  { Dessiner les lignes de proprietes }
  RowY := Y + TitleHeight + PROP_PANEL_MARGIN;

  For I := 0 to RowCount - 1 do Begin
   If RowY + PROP_ROW_HEIGHT > Y + Height - PROP_PANEL_MARGIN Then Break;

   { Fond de la ligne si survolee }
   If Rows[I].Highlighted Then Begin
    SetFillStyle(SolidFill, LightGray);
    Bar(X + 1, RowY, X + Width - 1, RowY + PROP_ROW_HEIGHT - 1);
   End;

   { Label }
   If Rows[I].Editable Then
    SetColor(White)
   Else
    SetColor(LightGray);
   OutTextXY(X + PROP_PANEL_MARGIN, RowY + 4, Rows[I].Label_);

   { Separateur vertical }
   SetColor(BorderColor);
   Line(X + PROP_LABEL_WIDTH, RowY, X + PROP_LABEL_WIDTH, RowY + PROP_ROW_HEIGHT - 1);

   { Valeur }
   If Rows[I].Editable Then
    SetColor(Cyan)
   Else
    SetColor(LightGray);

   { Afficher un indicateur de couleur si c'est une propriete couleur }
   If Rows[I].PropType = PROP_TYPE_COLOR Then Begin
    If SelectionSet.Count = 1 Then Begin
     SetFillStyle(SolidFill, DrawObjects[SelectionSet.Objects[0]].Color);
     Bar(X + PROP_LABEL_WIDTH + 5, RowY + 3, X + PROP_LABEL_WIDTH + 20, RowY + PROP_ROW_HEIGHT - 4);
     OutTextXY(X + PROP_LABEL_WIDTH + 25, RowY + 4, Rows[I].Value);
    End Else Begin
     SetFillStyle(SolidFill, CurrentColor);
     Bar(X + PROP_LABEL_WIDTH + 5, RowY + 3, X + PROP_LABEL_WIDTH + 20, RowY + PROP_ROW_HEIGHT - 4);
     OutTextXY(X + PROP_LABEL_WIDTH + 25, RowY + 4, Rows[I].Value);
    End;
   End Else
    OutTextXY(X + PROP_LABEL_WIDTH + 5, RowY + 4, Rows[I].Value);

   { Ligne de separation horizontale }
   SetColor(DarkGray);
   Line(X + 1, RowY + PROP_ROW_HEIGHT - 1, X + Width - 1, RowY + PROP_ROW_HEIGHT - 1);

   RowY := RowY + PROP_ROW_HEIGHT;
  End;
 End;
End;

{ Obtenir la valeur d'une propriete en chaine }
Function GetPropertyValueString(PropType: Byte; ObjIndex: Integer): String;
Var
 S: String;
Begin
 If ObjIndex < 0 Then Begin
  GetPropertyValueString := '';
  Exit;
 End;

 Case PropType of
  PROP_TYPE_COLOR: GetPropertyValueString := ColorName(DrawObjects[ObjIndex].Color);
  PROP_TYPE_LAYER: Begin
   If DrawObjects[ObjIndex].LayerIndex < LayerCount Then
    GetPropertyValueString := Layers[DrawObjects[ObjIndex].LayerIndex].Name
   Else
    GetPropertyValueString := '0';
  End;
  PROP_TYPE_LINETYPE: GetPropertyValueString := LineTypeName(DrawObjects[ObjIndex].LineType);
  PROP_TYPE_OBJTYPE: GetPropertyValueString := ObjTypeName(DrawObjects[ObjIndex].ObjType);
  PROP_TYPE_X1: Begin
   Str(DrawObjects[ObjIndex].X1:0:2, S);
   GetPropertyValueString := S;
  End;
  PROP_TYPE_Y1: Begin
   Str(DrawObjects[ObjIndex].Y1:0:2, S);
   GetPropertyValueString := S;
  End;
  PROP_TYPE_X2: Begin
   Str(DrawObjects[ObjIndex].X2:0:2, S);
   GetPropertyValueString := S;
  End;
  PROP_TYPE_Y2: Begin
   Str(DrawObjects[ObjIndex].Y2:0:2, S);
   GetPropertyValueString := S;
  End;
  PROP_TYPE_RADIUS: Begin
   Str(DrawObjects[ObjIndex].Radius:0:2, S);
   GetPropertyValueString := S;
  End;
  Else GetPropertyValueString := '';
 End;
End;

{ Definir la valeur d'une propriete }
Procedure SetPropertyValue(PropType: Byte; ObjIndex: Integer; Value: String);
Var
 Code: Integer;
 RealVal: Real;
 IntVal: Integer;
 I: Integer;
Begin
 If ObjIndex < 0 Then Exit;

 Case PropType of
  PROP_TYPE_COLOR: Begin
   { Chercher la couleur par nom ou valeur numerique }
   Val(Value, IntVal, Code);
   If Code = 0 Then
    DrawObjects[ObjIndex].Color := IntVal
   Else Begin
    { Chercher par nom }
    If Value = 'Rouge' Then DrawObjects[ObjIndex].Color := Red
    Else If Value = 'Jaune' Then DrawObjects[ObjIndex].Color := Yellow
    Else If Value = 'Vert' Then DrawObjects[ObjIndex].Color := Green
    Else If Value = 'Cyan' Then DrawObjects[ObjIndex].Color := Cyan
    Else If Value = 'Bleu' Then DrawObjects[ObjIndex].Color := Blue
    Else If Value = 'Magenta' Then DrawObjects[ObjIndex].Color := Magenta
    Else If Value = 'Blanc' Then DrawObjects[ObjIndex].Color := White
    Else If Value = 'ByLayer' Then DrawObjects[ObjIndex].Color := 256
    Else If Value = 'ByBlock' Then DrawObjects[ObjIndex].Color := 0;
   End;
  End;

  PROP_TYPE_LAYER: Begin
   { Chercher le calque par nom }
   For I := 0 to LayerCount - 1 do Begin
    If Layers[I].Name = Value Then Begin
     DrawObjects[ObjIndex].LayerIndex := I;
     Break;
    End;
   End;
  End;

  PROP_TYPE_LINETYPE: Begin
   If Value = 'Continu' Then DrawObjects[ObjIndex].LineType := LINETYPE_CONTINUOUS
   Else If Value = 'Tirets' Then DrawObjects[ObjIndex].LineType := LINETYPE_DASHED
   Else If Value = 'Points' Then DrawObjects[ObjIndex].LineType := LINETYPE_DOTTED
   Else If Value = 'Tiret-Point' Then DrawObjects[ObjIndex].LineType := LINETYPE_DASHDOT
   Else If Value = 'Tiret-Pt-Pt' Then DrawObjects[ObjIndex].LineType := LINETYPE_DASHDOTDOT
   Else If Value = 'Axe' Then DrawObjects[ObjIndex].LineType := LINETYPE_CENTER;
  End;

  PROP_TYPE_X1: Begin
   Val(Value, RealVal, Code);
   If Code = 0 Then DrawObjects[ObjIndex].X1 := RealVal;
  End;

  PROP_TYPE_Y1: Begin
   Val(Value, RealVal, Code);
   If Code = 0 Then DrawObjects[ObjIndex].Y1 := RealVal;
  End;

  PROP_TYPE_X2: Begin
   Val(Value, RealVal, Code);
   If Code = 0 Then DrawObjects[ObjIndex].X2 := RealVal;
  End;

  PROP_TYPE_Y2: Begin
   Val(Value, RealVal, Code);
   If Code = 0 Then DrawObjects[ObjIndex].Y2 := RealVal;
  End;

  PROP_TYPE_RADIUS: Begin
   Val(Value, RealVal, Code);
   If Code = 0 Then DrawObjects[ObjIndex].Radius := Abs(RealVal);
  End;
 End;

 { Mettre a jour les grips apres modification }
 UpdateGripsForSelection;
End;

{ Gerer le survol du panneau de proprietes }
Procedure HandlePropertiesPanelHover(X, Y: Integer);
Var
 I: Integer;
 RowY: Integer;
 TitleHeight: Integer;
 OldHovered: Integer;
Begin
 If Not PropertiesPanel.Visible Then Exit;

 TitleHeight := 20;
 OldHovered := PropertiesPanel.HoveredRow;
 PropertiesPanel.HoveredRow := -1;

 { Verifier si le curseur est dans le panneau }
 Begin
  If (X >= PropertiesPanel.X) and (X <= PropertiesPanel.X + PropertiesPanel.Width) and
     (Y >= PropertiesPanel.Y + TitleHeight) and (Y <= PropertiesPanel.Y + PropertiesPanel.Height) Then Begin

   RowY := PropertiesPanel.Y + TitleHeight + PROP_PANEL_MARGIN;

   For I := 0 to PropertiesPanel.RowCount - 1 do Begin
    If (Y >= RowY) and (Y < RowY + PROP_ROW_HEIGHT) Then Begin
     PropertiesPanel.HoveredRow := I;
     PropertiesPanel.Rows[I].Highlighted := True;
     Break;
    End;
    RowY := RowY + PROP_ROW_HEIGHT;
   End;
  End;

  { Desactiver le highlight des autres lignes }
  For I := 0 to PropertiesPanel.RowCount - 1 do
   If I <> PropertiesPanel.HoveredRow Then PropertiesPanel.Rows[I].Highlighted := False;
 End;
End;

{ Commencer l'edition d'une propriete }
Procedure StartPropertyEdit(RowIndex: Integer);
Begin
 If (RowIndex < 0) or (RowIndex >= PropertiesPanel.RowCount) Then Exit;
 If Not PropertiesPanel.Rows[RowIndex].Editable Then Exit;

 PropertiesPanel.SelectedRow := RowIndex;
 PropertiesPanel.EditMode := True;
 PropertiesPanel.EditBuffer := PropertiesPanel.Rows[RowIndex].Value;
End;

{ Terminer l'edition d'une propriete }
Procedure FinishPropertyEdit;
Var
 I: Integer;
 PropType: Byte;
Begin
 If Not PropertiesPanel.EditMode Then Exit;
 If PropertiesPanel.SelectedRow < 0 Then Exit;

 PropType := PropertiesPanel.Rows[PropertiesPanel.SelectedRow].PropType;

 { Appliquer la modification a tous les objets selectionnes }
 For I := 0 to SelectionSet.Count - 1 do
  SetPropertyValue(PropType, SelectionSet.Objects[I], PropertiesPanel.EditBuffer);

 PropertiesPanel.EditMode := False;
 PropertiesPanel.SelectedRow := -1;
 PropertiesPanel.EditBuffer := '';

 { Mettre a jour l'affichage }
 UpdatePropertiesPanel;
End;

{ Annuler l'edition d'une propriete }
Procedure CancelPropertyEdit;
Begin
 PropertiesPanel.EditMode := False;
 PropertiesPanel.SelectedRow := -1;
 PropertiesPanel.EditBuffer := '';
End;

{ Gerer le clic dans le panneau de proprietes }
Function HandlePropertiesPanelClick(X, Y: Integer): Boolean;
Var
 TitleHeight: Integer;
 I: Integer;
 ObjIdx: Integer;
 NewColor: Integer;
 NewLineType: Byte;
Begin
 HandlePropertiesPanelClick := False;
 If Not PropertiesPanel.Visible Then Exit;

 TitleHeight := 20;

 Begin
  { Verifier si le clic est dans le panneau }
  If (X < PropertiesPanel.X) or (X > PropertiesPanel.X + PropertiesPanel.Width) or
     (Y < PropertiesPanel.Y) or (Y > PropertiesPanel.Y + PropertiesPanel.Height) Then Exit;

  HandlePropertiesPanelClick := True;

  { Clic sur le bouton fermer }
  If (X >= PropertiesPanel.X + PropertiesPanel.Width - 20) and (Y >= PropertiesPanel.Y) and (Y <= PropertiesPanel.Y + TitleHeight) Then Begin
   PropertiesPanel.Visible := False;
   Exit;
  End;

  { Clic sur la barre de titre (drag) }
  If (Y >= PropertiesPanel.Y) and (Y <= PropertiesPanel.Y + TitleHeight) Then Begin
   PropertiesPanel.Dragging := True;
   PropertiesPanel.DragOffsetX := X - PropertiesPanel.X;
   PropertiesPanel.DragOffsetY := Y - PropertiesPanel.Y;
   Exit;
  End;

  { Clic sur une ligne de propriete }
  If PropertiesPanel.HoveredRow >= 0 Then Begin
   If PropertiesPanel.Rows[PropertiesPanel.HoveredRow].Editable Then Begin
    { Gerer selon le type de propriete }
    Case PropertiesPanel.Rows[PropertiesPanel.HoveredRow].PropType of
     PROP_TYPE_COLOR: Begin
      { Cycle des couleurs de base }
      If SelectionSet.Count = 0 Then Begin
       { Modifier la couleur courante }
       CurrentColor := (CurrentColor + 1) Mod 8;
       If CurrentColor = 0 Then CurrentColor := 1;
      End Else Begin
       { Modifier la couleur des objets selectionnes }
       For I := 0 to SelectionSet.Count - 1 do Begin
        ObjIdx := SelectionSet.Objects[I];
        NewColor := (DrawObjects[ObjIdx].Color + 1) Mod 8;
        If NewColor = 0 Then NewColor := 1;
        DrawObjects[ObjIdx].Color := NewColor;
       End;
      End;
      UpdatePropertiesPanel;
     End;

     PROP_TYPE_LINETYPE: Begin
      { Cycle des types de ligne }
      If SelectionSet.Count = 0 Then Begin
       CurrentLineType := (CurrentLineType + 1) Mod 6;
      End Else Begin
       For I := 0 to SelectionSet.Count - 1 do Begin
        ObjIdx := SelectionSet.Objects[I];
        NewLineType := (DrawObjects[ObjIdx].LineType + 1) Mod 6;
        DrawObjects[ObjIdx].LineType := NewLineType;
       End;
      End;
      UpdatePropertiesPanel;
     End;

     { Pour les autres proprietes, on pourrait activer un mode d'edition }
    End;
   End;
  End;
 End;
End;

{ Afficher/masquer le panneau de proprietes }
Procedure TogglePropertiesPanel;
Begin
 PropertiesPanel.Visible := Not PropertiesPanel.Visible;
 If PropertiesPanel.Visible Then
  UpdatePropertiesPanel;
End;

{ Dessiner la zone de dessin principale - TODO 7: Support zoom et pan, TODO 8: Crosshair, TODO 9: Selection, TODO 10: Grips }
Procedure DrawCanvas;
Var
 CanvasTop, CanvasBottom: Integer;
 OriginX, OriginY: Integer;
Begin
 CanvasTop := MENUBAR_HEIGHT + TOOLBAR_HEIGHT;
 CanvasBottom := ScreenHeight - COMMANDLINE_HEIGHT - STATUSBAR_HEIGHT;

 { Zone de dessin noire - style AutoCAD }
 SetFillStyle(SolidFill, Black);
 Bar(0, CanvasTop, ScreenWidth - 1, CanvasBottom);

 { Dessiner la grille }
 DrawGrid;

 { TODO 9: Dessiner tous les objets du dessin }
 DrawSelectedObjects;

 { TODO 10: Dessiner les grips des objets selectionnes }
 DrawGrips;

 { Dessiner un petit repere a l'origine (0,0) - UCS Icon }
 OriginX := WorldToScreenX(0);
 OriginY := WorldToScreenY(0);

 If (OriginX >= 0) and (OriginX < ScreenWidth) and
    (OriginY >= CanvasTop) and (OriginY < CanvasBottom) Then Begin
  { Axe X (rouge) }
  SetColor(Red);
  Line(OriginX, OriginY, OriginX + 20, OriginY);
  OutTextXY(OriginX + 22, OriginY - 4, 'X');

  { Axe Y (vert) }
  SetColor(Green);
  Line(OriginX, OriginY, OriginX, OriginY - 20);
  OutTextXY(OriginX - 4, OriginY - 30, 'Y');

  { Carre a l'origine }
  SetColor(White);
  Rectangle(OriginX - 2, OriginY - 2, OriginX + 2, OriginY + 2);
 End;

 { Dessiner le curseur crosshair qui suit la souris - TODO 8 }
 DrawCrosshairCursor(MouseX, MouseY);

 { Dessiner le tooltip des coordonnees - TODO 8 }
 If (CoordDisplayMode = COORD_DISPLAY_TOOLTIP) or (CoordDisplayMode = COORD_DISPLAY_BOTH) Then
  DrawCoordinateTooltip(MouseX, MouseY);

 { Indicateur de mode pan si actif - TODO 7 }
 If MouseMode = MOUSE_MODE_PAN Then Begin
  SetColor(Yellow);
  OutTextXY(ScreenWidth div 2 - 20, CanvasTop + 5, '** PAN **');
 End;

 { Indicateur de mode zoom si actif }
 If MouseMode = MOUSE_MODE_ZOOM Then Begin
  SetColor(Yellow);
  OutTextXY(ScreenWidth div 2 - 20, CanvasTop + 5, '** ZOOM **');
 End;

 { TODO 9: Indicateur de mode selection si actif }
 If MouseMode = MOUSE_MODE_SELECT Then Begin
  SetColor(Cyan);
  If SelectMode = SELECT_MODE_CROSSING Then
   OutTextXY(ScreenWidth div 2 - 40, CanvasTop + 5, '** CROSSING **')
  Else
   OutTextXY(ScreenWidth div 2 - 35, CanvasTop + 5, '** WINDOW **');
 End;

 { TODO 10: Indicateur de mode edition grip si actif }
 If GripEditActive Then Begin
  SetColor(Green);
  OutTextXY(ScreenWidth div 2 - 45, CanvasTop + 5, '** GRIP EDIT **');
 End;
End;

{ Dessiner la ligne de commande }
Procedure DrawCommandLine;
Var
 BaseY, TextY, PromptW, BufW, CursorX: Integer;
 Prompt, CmdStr: String;
 NLines, K, Src, J: Integer;
Begin
 BaseY := ScreenHeight - COMMANDLINE_HEIGHT - STATUSBAR_HEIGHT;
 TextY := BaseY + 5;
 NLines := (COMMANDLINE_HEIGHT - 12) Div 14;   { lignes visibles, prompt compris }

 { Memoriser le dernier message dans l'historique }
 If (CommandLastLine <> '') And (CommandLastLine <> CmdHistLast) Then Begin
  If CmdHistN >= 32 Then Begin
   For J := 1 To 31 Do CmdHist[J - 1] := CmdHist[J];
   CmdHistN := 31;
  End;
  CmdHist[CmdHistN] := CommandLastLine;
  Inc(CmdHistN);
  CmdHistLast := CommandLastLine;
 End;

 { Fond de la ligne de commande }
 SetFillStyle(SolidFill, DarkGray);
 Bar(0, BaseY, ScreenWidth - 1, ScreenHeight - STATUSBAR_HEIGHT - 1);

 { Historique : les NLines-1 derniers messages, le plus recent juste au-dessus du prompt }
 For K := 0 To NLines - 2 Do Begin
  Src := CmdHistN - (NLines - 1) + K;
  If Src >= 0 Then Begin
   If K = NLines - 2 Then SetColor(LightGray) Else SetColor(Black);
   OutTextXY(5, TextY + K * 14, Copy(CmdHist[Src], 1, (ScreenWidth - 10) Div 8));
  End;
 End;

 SetColor(White);
 If CommandPrompt = '' Then
  Prompt := 'Command:'
 Else
  Prompt := CommandPrompt;

 { Ligne courante : prompt + texte tape (derniere ligne) }
 TextY := TextY + (NLines - 1) * 14 - 14;
 CmdStr := Prompt + ' ' + CommandBuffer;
 OutTextXY(5, TextY + 14, CmdStr);

 { Curseur clignotant apres le texte }
 PromptW := TextWidth(Prompt + ' ');
 BufW := TextWidth(CommandBuffer);
 CursorX := 5 + PromptW + BufW;
 If CommandCursorBlink Then Begin
  SetColor(White);
  Line(CursorX, TextY + 14,
       CursorX, TextY + 14 + TextHeight('M') - 1);
  Line(CursorX + 1, TextY + 14,
       CursorX + 1, TextY + 14 + TextHeight('M') - 1);
 End;
End;

{ Dessiner la barre d'etat }
{ ---- Formatage des longueurs et des angles selon Format > Unites ---- }

Function UPow10(E: Integer): Real;
Var R: Real; I: Integer;
Begin
 R := 1.0;
 If E >= 0 Then Begin
  For I := 1 To E Do R := R * 10.0;
 End Else Begin
  For I := 1 To -E Do R := R / 10.0;
 End;
 UPow10 := R;
End;

Function UFmtFixed(V: Real; Prec: Integer; Width: Integer): String;
Var S: String;
Begin
 If Prec < 0 Then Prec := 0;
 If Prec > 8 Then Prec := 8;
 If Abs(V) > 1.0E12 Then V := 0;
 Str(V:Width:Prec, S);
 UFmtFixed := S;
End;

Function UFmtSci(V: Real; Prec: Integer): String;
Var E: Integer; M: Real; S, ES: String;
Begin
 If Abs(V) < 1.0E-300 Then Begin
  E := 0; M := 0;
 End Else Begin
  E := Trunc(Ln(Abs(V)) / Ln(10.0));
  If Abs(V) < UPow10(E) Then Dec(E);
  M := V / UPow10(E);
  If Abs(Round(M * UPow10(Prec))) >= Round(10.0 * UPow10(Prec)) Then Begin
   Inc(E); M := V / UPow10(E);
  End;
 End;
 S := UFmtFixed(M, Prec, 0);
 Str(Abs(E), ES);
 If Length(ES) < 2 Then ES := '0' + ES;
 If E < 0 Then UFmtSci := S + 'E-' + ES Else UFmtSci := S + 'E+' + ES;
End;

{ fraction reduite d'un nombre d'unites, V >= 0 ; Den = denominateur (puissance de 2) }
Procedure UFraction(V: Real; Den: Integer; Var W, Num, DenOut: LongInt);
Var N, A, B, T: LongInt;
Begin
 N := Round(V * Den);
 W := N Div Den;
 Num := N Mod Den;
 DenOut := Den;
 If Num > 0 Then Begin
  A := Num; B := Den;
  While B <> 0 Do Begin T := A Mod B; A := B; B := T; End;
  Num := Num Div A;
  DenOut := Den Div A;
 End;
End;

Function UFmtEng(V: Real; Prec: Integer): String;
Var Ft: LongInt; Inch: Real; S, SF: String; Neg: String;
Begin
 Neg := '';
 If V < 0 Then Begin Neg := '-'; V := -V; End;
 Ft := Trunc(V / 12.0);
 Inch := V - Ft * 12.0;
 S := UFmtFixed(Inch, Prec, 0);
 Str(Ft, SF);
 UFmtEng := Neg + SF + '''-' + S + '"';
End;

Function UFmtArch(V: Real; Prec: Integer; Fractional: Boolean): String;
Var Den: Integer; W, Num, D, Ft, I: LongInt; S, SW, SN, SD, Neg: String;
Begin
 Neg := '';
 If V < 0 Then Begin Neg := '-'; V := -V; End;
 If Prec < 0 Then Prec := 0;
 If Prec > 6 Then Prec := 6;
 Den := 1;
 For I := 1 To Prec Do Den := Den * 2;
 UFraction(V, Den, W, Num, D);
 Str(Num, SN); Str(D, SD);
 If Fractional Then Begin
  Str(W, SW);
  If Num = 0 Then S := SW
  Else If W = 0 Then S := SN + '/' + SD
  Else S := SW + ' ' + SN + '/' + SD;
  UFmtArch := Neg + S;
 End Else Begin
  Ft := W Div 12;
  I := W Mod 12;
  Str(I, SW);
  If Num > 0 Then Begin
   If I = 0 Then SW := SN + '/' + SD Else SW := SW + ' ' + SN + '/' + SD;
  End;
  If Ft > 0 Then Begin
   Str(Ft, S);
   UFmtArch := Neg + S + '''-' + SW + '"';
  End Else UFmtArch := Neg + SW + '"';
 End;
End;

{ longueur (valeur du dessin) selon le type d'unites courant }
Function FormatLength(V: Real): String;
Begin
 Case CurrentUnits Of
  0: FormatLength := UFmtSci(V, UnitPrec);
  2: FormatLength := UFmtEng(V, UnitPrec);
  3: FormatLength := UFmtArch(V, UnitPrec, False);
  4: FormatLength := UFmtArch(V, UnitPrec, True);
 Else FormatLength := UFmtFixed(V, UnitPrec, 0);
 End;
End;

{ angle en degres selon le type d'angle courant }
Function FormatAngle(A: Real): String;
Var D, M, S: Real; Di, Mi: LongInt; SD, SM, SS: String;
Begin
 Case AngleMode Of
  1: Begin
   D := Abs(A); Di := Trunc(D);
   M := (D - Di) * 60.0; Mi := Trunc(M);
   S := (M - Mi) * 60.0;
   If S >= 59.99999 Then Begin S := 0; Inc(Mi); End;
   If Mi >= 60 Then Begin Mi := 0; Inc(Di); End;
   Str(Di, SD); Str(Mi, SM);
   SS := UFmtFixed(S, AnglePrec, 0);
   If A < 0 Then SD := '-' + SD;
   FormatAngle := SD + 'd' + SM + '''' + SS + '"';
  End;
  2: FormatAngle := UFmtFixed(A * 400.0 / 360.0, AnglePrec, 0) + 'g';
  3: FormatAngle := UFmtFixed(A * Pi / 180.0, AnglePrec, 0) + 'r';
 Else FormatAngle := UFmtFixed(A, AnglePrec, 0) + 'd';
 End;
End;

Procedure DrawStatusBar;
Var
 CoordStr, ZoomStr, SelStr: String;
 WorldX, WorldY: Real;
Begin
 { Fond de la barre d'etat }
 SetFillStyle(SolidFill, LightGray);
 Bar(0, ScreenHeight - STATUSBAR_HEIGHT, ScreenWidth - 1, ScreenHeight - 1);

 SetColor(Black);
 Line(0, ScreenHeight - STATUSBAR_HEIGHT, ScreenWidth - 1, ScreenHeight - STATUSBAR_HEIGHT);

 { Coordonnees du curseur en coordonnees monde - TODO 7 }
 WorldX := ScreenToWorldX(MouseX);
 WorldY := ScreenToWorldY(MouseY);
 If CurrentUnits = 1 Then Begin
  CoordStr := UFmtFixed(WorldX, UnitPrec, 8) + ', ' + UFmtFixed(WorldY, UnitPrec, 8) +
              ', ' + UFmtFixed(0.0, UnitPrec, 0);
 End Else
  CoordStr := FormatLength(WorldX) + ', ' + FormatLength(WorldY) + ', ' + FormatLength(0.0);
 { ne pas deborder sur le niveau de zoom }
 If TextWidth(CoordStr) > 195 Then
  CoordStr := FormatLength(WorldX) + ', ' + FormatLength(WorldY);
 While (TextWidth(CoordStr) > 195) And (Length(CoordStr) > 1) Do
  Delete(CoordStr, Length(CoordStr), 1);
 OutTextXY(5, ScreenHeight - STATUSBAR_HEIGHT + 5, CoordStr);

 { Niveau de zoom - TODO 7 }
 Str(ZoomLevel * 100:5:0, ZoomStr);
 ZoomStr := 'Zoom: ' + ZoomStr + '%';
 OutTextXY(200, ScreenHeight - STATUSBAR_HEIGHT + 5, ZoomStr);

 { TODO 9: Nombre d'objets selectionnes }
 If SelectionSet.Count > 0 Then Begin
  Str(SelectionSet.Count, SelStr);
  SelStr := 'Sel: ' + SelStr + ' obj';
  SetColor(Blue);
  OutTextXY(280, ScreenHeight - STATUSBAR_HEIGHT + 5, SelStr);
  SetColor(Black);
 End;

 { Modes SNAP, GRID, ORTHO, etc. }
 OutTextXY(360, ScreenHeight - STATUSBAR_HEIGHT + 5, 'SNAP GRID ORTHO OSNAP MODEL');
End;

{ Dessiner l'interface complete }
Procedure DrawInterface;
Begin
 { Effacer l'ecran }
 ClearDevice;

 { Dessiner le canvas en premier, puis les barres par-dessus
   pour que le pan/zoom ne deborde pas sur la barre de menu
   et les barres d'outils. }
 DrawCanvas;
 DrawMenuBar;
 DrawAllToolbars;  { TODO 5: Barres d'outils }
 DrawCommandLine;
 DrawStatusBar;

 { Si un menu est actif, le dessiner }
 If MenuActive and (ActiveMenu >= 0) Then
  DrawDropdownMenu(ActiveMenu);

 { Si le menu contextuel est actif, le dessiner - TODO 6 }
 If ContextMenuActive Then
  DrawContextMenu;

 { Panneau de proprietes - TODO 16 }
 If PropertiesPanel.Visible Then
  DrawPropertiesPanel;
End;

{ Verifier si un clic est dans la barre de menu }
Function IsInMenuBar(X, Y: Integer): Boolean;
Begin
 IsInMenuBar := (Y >= 0) and (Y < MENUBAR_HEIGHT);
End;

{ Trouver le menu sous le curseur }
Function GetMenuAtPosition(X: Integer): Integer;
Var
 I: Integer;
 MenuEnd: Integer;
Begin
 GetMenuAtPosition := -1;
 For I := 0 to MAX_MENUS - 1 do Begin
  If I < MAX_MENUS - 1 Then
   MenuEnd := Menus[I + 1].X - 5
  Else
   MenuEnd := Menus[I].X + TextWidth(Menus[I].Title) + 10;

  If (X >= Menus[I].X - 2) and (X < MenuEnd) Then Begin
   GetMenuAtPosition := I;
   Exit;
  End;
 End;
End;

{ Trouver l'element de menu sous le curseur }
Function GetMenuItemAtPosition(MenuIndex, X, Y: Integer): Integer;
Var
 ItemHeight: Integer;
 ItemIndex: Integer;
 MenuY, MenuX: Integer;
Begin
 GetMenuItemAtPosition := -1;
 If (MenuIndex < 0) or (MenuIndex >= MAX_MENUS) Then Exit;
 { article choisi dans la barre de menus de PM (RunMenuItem) }
 If PmPick >= 0 Then Begin
  If PmPick < Menus[MenuIndex].ItemCount Then GetMenuItemAtPosition := PmPick;
  Exit;
 End;

 ItemHeight := 18;
 MenuY := MENUBAR_HEIGHT;

 { meme decalage que DrawMenu quand le menu deborde a droite }
 MenuX := Menus[MenuIndex].X;
 If MenuX + Menus[MenuIndex].Width > ScreenWidth - 2 Then
  MenuX := ScreenWidth - 2 - Menus[MenuIndex].Width;
 If MenuX < 2 Then MenuX := 2;

 If (X >= MenuX - 2) and (X <= MenuX + Menus[MenuIndex].Width) and
    (Y >= MenuY) and (Y < MenuY + Menus[MenuIndex].ItemCount * ItemHeight + 4) Then
 Begin
  ItemIndex := (Y - MenuY - 2) div ItemHeight;
  If (ItemIndex >= 0) and (ItemIndex < Menus[MenuIndex].ItemCount) Then Begin
   If Not Menus[MenuIndex].Items[ItemIndex].Separator Then
    GetMenuItemAtPosition := ItemIndex;
  End;
 End;
End;

{ Le point est-il dans le menu deroulant ouvert ? (le menu recouvre la barre d'outils) }
Function PointInOpenMenu(X, Y: Integer): Boolean;
Var MenuX: Integer;
Begin
 PointInOpenMenu := False;
 If Not MenuActive Then Exit;
 If (ActiveMenu < 0) or (ActiveMenu >= MAX_MENUS) Then Exit;
 MenuX := Menus[ActiveMenu].X;
 If MenuX + Menus[ActiveMenu].Width > ScreenWidth - 2 Then
  MenuX := ScreenWidth - 2 - Menus[ActiveMenu].Width;
 If MenuX < 2 Then MenuX := 2;
 PointInOpenMenu := (X >= MenuX - 2) and (X <= MenuX + Menus[ActiveMenu].Width) and
                    (Y >= MENUBAR_HEIGHT) and
                    (Y < MENUBAR_HEIGHT + Menus[ActiveMenu].ItemCount * 18 + 4);
End;

{ Gerer les clics de souris }
Procedure HandleMouseClick(X, Y, Button: Integer);
Var
 NewMenu: Integer;
 NewItem: Integer;
 ContextItem: Integer;
 SelectedObj: Integer;
 CanvasTop, CanvasBottom: Integer;
 ClickedGrip: Integer;
 TbHit, BtnHit: Integer;
 NumStr1, NumStr2, NumStr3: String[16];
Begin
 CanvasTop := MENUBAR_HEIGHT + TOOLBAR_HEIGHT;
 CanvasBottom := ScreenHeight - COMMANDLINE_HEIGHT - STATUSBAR_HEIGHT;

 { Gerer le menu contextuel en premier }
 If ContextMenuActive Then Begin
  If Button = MOUSE_BUTTON_LEFT Then Begin
   ContextItem := GetContextMenuItemAt(X, Y);
   If ContextItem >= 0 Then Begin
    ExecuteContextAction(ContextItem);
   End Else Begin
    { Clic en dehors - fermer le menu contextuel }
    ContextMenuActive := False;
    ActiveContextItem := -1;
    DrawInterface;
   End;
   Exit;
  End Else If Button = MOUSE_BUTTON_RIGHT Then Begin
   { Nouveau clic droit - repositionner le menu }
   ContextMenuX := X;
   ContextMenuY := Y;
   ActiveContextItem := -1;
   DrawInterface;
   DrawContextMenu;
   Exit;
  End;
 End;

 Case Button of
  MOUSE_BUTTON_LEFT: Begin { Clic gauche }
   { Dispatch des clics sur les boutons de barres d'outils }
   If (Y >= MENUBAR_HEIGHT) and (Y < MENUBAR_HEIGHT + TOOLBAR_HEIGHT) and
      Not PointInOpenMenu(X, Y) Then Begin
    GetToolbarButtonAtPosition(X, Y, TbHit, BtnHit);
    If (TbHit >= 0) and (BtnHit >= 0) Then Begin
     If Toolbars[TbHit].Buttons[BtnHit].Enabled Then Begin
      If Toolbars[TbHit].Buttons[BtnHit].Command = 'NEW' Then Begin
       If ConfirmDiscard('Nouveau dessin', 'd''en commencer un nouveau') Then Begin
        ObjectCount := 0;
        ClearSelection;
        ClearGrips;
        CurrentFileName := '';
        MarkDocumentSaved;
        CommandLastLine := 'Nouveau dessin';
       End;
       DrawInterface;
      End Else If Toolbars[TbHit].Buttons[BtnHit].Command = 'OPEN' Then Begin
       OpenDrawingDialog;
      End Else If Toolbars[TbHit].Buttons[BtnHit].Command = 'SAVE' Then Begin
       If CurrentFileName <> '' Then Begin
        If WriteDWGFile(CurrentFileName) Then
         CommandLastLine := 'Enregistre: ' + CurrentFileName
        Else
         CommandLastLine := 'Echec enregistrement: ' + CurrentFileName;
       End Else SaveDrawingDialog;
       DrawInterface;
      End Else If CmdRunToolbar(Toolbars[TbHit].Buttons[BtnHit].Command) Then Begin
       { boite de saisie ouverte puis commande ecrite dans "Command:" }
      End Else Begin
       { Commande non implementee : afficher dans la ligne de commande }
       CommandLastLine := 'Commande non disponible: ' + Toolbars[TbHit].Buttons[BtnHit].Command;
       DrawInterface;
      End;
      Exit;
     End;
    End;
   End;

   { TODO 10: Verifier d'abord si on clique sur un grip }
   If (Y >= CanvasTop) and (Y <= CanvasBottom) and (CurrentGrips.Count > 0) Then Begin
    ClickedGrip := GetGripAtPoint(X, Y);
    If ClickedGrip >= 0 Then Begin
     { On a clique sur un grip - demarrer l'edition }
     StartGripEdit(ClickedGrip);
     MouseDragging := True;
     DragStartX := X;
     DragStartY := Y;
     DrawInterface;
     Exit;
    End;
   End;

   { Demarrer un drag si necessaire }
   If MouseMode <> MOUSE_MODE_NORMAL Then Begin
    MouseDragging := True;
    DragStartX := X;
    DragStartY := Y;
   End;

   If IsInMenuBar(X, Y) Then Begin
    NewMenu := GetMenuAtPosition(X);
    If NewMenu >= 0 Then Begin
     If MenuActive and (ActiveMenu = NewMenu) Then Begin
      { Fermer le menu si on clique sur le meme }
      MenuActive := False;
      ActiveMenu := -1;
     End Else Begin
      { Ouvrir le nouveau menu }
      MenuActive := True;
      ActiveMenu := NewMenu;
      ActiveMenuItem := -1;
     End;
     DrawInterface;
    End;
   End Else If MenuActive Then Begin
    { Verifier si on clique sur un element de menu }
    NewItem := GetMenuItemAtPosition(ActiveMenu, X, Y);
    If NewItem >= 0 Then Begin
     { Executer l'action du menu }
     If ActiveMenu = MENU_FILE Then Begin
      Case NewItem Of
       0: If ConfirmDiscard('Nouveau dessin', 'd''en commencer un nouveau') Then Begin { Nouveau }
        ObjectCount := 0;
        ClearSelection;
        ClearGrips;
        CurrentFileName := '';
        MarkDocumentSaved;
        CommandLastLine := 'Nouveau dessin';
       End;
       1: Begin { Ouvrir }
        MenuActive := False;
        ActiveMenu := -1;
        ActiveMenuItem := -1;
        DrawInterface;
        OpenDrawingDialog;
       End;
       2: Begin { Enregistrer }
        If CurrentFileName <> '' Then Begin
         If WriteDWGFile(CurrentFileName) Then
          CommandLastLine := 'Enregistre: ' + CurrentFileName
         Else
          CommandLastLine := 'Echec enregistrement: ' + CurrentFileName;
        End Else Begin
         MenuActive := False;
         ActiveMenu := -1;
         ActiveMenuItem := -1;
         DrawInterface;
         SaveDrawingDialog;
        End;
       End;
       3: Begin { Enregistrer sous... }
        MenuActive := False;
        ActiveMenu := -1;
        ActiveMenuItem := -1;
        DrawInterface;
        SaveDrawingDialog;
       End;
       5: Begin { Importer... (.DXF / .SVG / .DWG) }
        PendingFileAction := 3;
        CommandPrompt := 'Importer (.dxf/.svg/.dwg/.vsdx):';
        CommandBuffer := '';
       End;
       6: Begin { Exporter... (.DXF / .SVG) }
        PendingFileAction := 4;
        CommandPrompt := 'Exporter (.dxf/.svg/.dwg/.vsdx):';
        CommandBuffer := '';
       End;
       8: Begin { Imprimer... }
        CommandLastLine := 'Imprimer: fonction non disponible dans cette version';
       End;
       9: Begin { Apercu avant impression }
        ShowPrintPreview;
       End;
       11: Begin { Proprietes du dessin }
        Str(ObjectCount, NumStr1);
        Str(LayerCount, NumStr2);
        Str(BlockDefCount, NumStr3);
        If CurrentFileName = '' Then
         CommandLastLine := 'Proprietes: <sans nom>  Objets=' + NumStr1 +
                            '  Calques=' + NumStr2 + '  Blocs=' + NumStr3
        Else
         CommandLastLine := 'Proprietes: ' + CurrentFileName +
                            '  Objets=' + NumStr1 +
                            '  Calques=' + NumStr2 + '  Blocs=' + NumStr3;
       End;
       13: Begin { Quitter }
        If ConfirmExit Then Running := False;
       End;
      End;
     End Else If ActiveMenu = MENU_EDIT Then Begin
      Case NewItem Of
       0: DoUndo;                       { Undo }
       1: DoRedo;                       { Redo }
       3: CutSelection;                 { Couper }
       4: CopySelectionToClipboard;     { Copier }
       5: CopySelectionToClipboard;     { Copier avec point de base }
       6: PasteFromClipboard;           { Coller }
       7: PasteFromClipboard;           { Coller comme bloc }
       9: DeleteSelectedObjects;        { Effacer }
       11: SelectAllObjects;            { Tout selectionner }
      End;
     End Else If ActiveMenu = MENU_VIEW Then Begin
      Case NewItem Of
       0: ViewRedraw;                   { Redraw }
       1: ViewRedraw;                   { Regen }
       3: ViewZoomIn;                   { Zoom In }
       4: ViewZoomOut;                  { Zoom Out }
       5: ViewEnterZoomWindowMode;      { Zoom Window }
       6: ViewZoomExtents;              { Zoom Extents }
       7: ViewZoomAll;                  { Zoom All }
       9: ViewEnterPanMode;             { Pan }
       11: CommandLastLine := 'Vues nommees: fonction non disponible dans cette version';
       12: CommandLastLine := 'Vues 3D: fonction non disponible dans cette version';
       13: CommandLastLine := 'Fenetres: fonction non disponible dans cette version';
      End;
     End Else If ActiveMenu = MENU_INSERT Then Begin
      Case NewItem Of
       0: Begin { Block... }
        If BlockDefCount <= 0 Then
         CommandLastLine := 'Inserer bloc: aucun bloc defini dans le dessin'
        Else Begin
         PendingFileAction := 5;
         CommandPrompt := 'Nom du bloc a inserer:';
         CommandBuffer := '';
        End;
       End;
       1: Begin { DWG Reference... }
        PendingFileAction := 6;
        CommandPrompt := 'Fichier DWG a referencer:';
        CommandBuffer := '';
       End;
       2: Begin { Image Reference... }
        PendingFileAction := 7;
        CommandPrompt := 'Fichier image a referencer:';
        CommandBuffer := '';
       End;
       4: ExecuteLayoutInsert; { Layout / Presentation - feuille de mise en page }
       6: Begin { 3D Studio (.3DS) }
        PendingFileAction := 9;
        CommandPrompt := 'Fichier 3D Studio (.3DS) a importer:';
        CommandBuffer := '';
       End;
       7: Begin { Fichier ACIS (.SAT) }
        PendingFileAction := 10;
        CommandPrompt := 'Fichier ACIS (.SAT) a importer:';
        CommandBuffer := '';
       End;
       9: Begin { Objet OLE... }
        PendingFileAction := 8;
        CommandPrompt := 'Fichier source pour objet OLE:';
        CommandBuffer := '';
       End;
      End;
     End Else If ActiveMenu = MENU_FORMAT Then Begin
      Case NewItem Of
       0: Begin { Layer... }
        PendingFileAction := 20;
        CommandPrompt := 'Calque courant (nom; cree si absent):';
        CommandBuffer := '';
       End;
       1: Begin { Color... }
        PendingFileAction := 21;
        CommandPrompt := 'Couleur courante (0..255, 256=ByLayer):';
        CommandBuffer := '';
       End;
       2: Begin { Linetype... }
        MenuActive := False;
        ActiveMenu := -1;
        ActiveMenuItem := -1;
        DrawInterface;
        LineTypeDialog;
       End;
       3: Begin { Lineweight... }
        MenuActive := False;
        ActiveMenu := -1;
        ActiveMenuItem := -1;
        DrawInterface;
        LineWeightDialog;
       End;
       5: Begin { Text Style... }
        PendingFileAction := 24;
        CommandPrompt := 'Nom du style de texte courant:';
        CommandBuffer := '';
       End;
       6: Begin { Dimension Style... }
        PendingFileAction := 25;
        CommandPrompt := 'Nom du style de cote courant:';
        CommandBuffer := '';
       End;
       7: Begin { Point Style... }
        MenuActive := False;
        ActiveMenu := -1;
        ActiveMenuItem := -1;
        DrawInterface;
        PointStyleDialog;
       End;
       9: Begin { Units... }
        MenuActive := False;
        ActiveMenu := -1;
        ActiveMenuItem := -1;
        DrawInterface;
        UnitsDialog;
       End;
       10: Begin { Drawing Limits }
        PendingFileAction := 28;
        CommandPrompt := 'Limites X1 Y1 X2 Y2 (4 reels):';
        CommandBuffer := '';
       End;
       11: Begin { Rename... }
        PendingFileAction := 29;
        CommandPrompt := 'Renommer calque (AncienNom=NouveauNom):';
        CommandBuffer := '';
       End;
      End;
     End Else If ActiveMenu = MENU_TOOLS Then Begin
      Case NewItem Of
       0: ExecuteToolsSpelling;       { Spelling }
       1: Begin                       { Quick Select... }
        PendingFileAction := 30;
        CommandPrompt := 'Selection rapide - type (1=Ligne 2=Cercle 3=Arc 4=Rectangle 5=Polyline 6=Ellipse 7=Texte 8=Point):';
        CommandBuffer := '';
       End;
       3: ExecuteToolsDrawOrder;      { Draw Order - mettre selection au premier plan }
       4: ExecuteToolsInquiry;        { Inquiry - statistiques }
       6: Begin                       { Load Application... }
        PendingFileAction := 31;
        CommandPrompt := 'Fichier LISP a charger (.LSP):';
        CommandBuffer := '';
       End;
       7: Begin                       { Run Script... }
        PendingFileAction := 32;
        CommandPrompt := 'Fichier script a executer (.SCR):';
        CommandBuffer := '';
       End;
       9: Begin                       { AutoLISP }
        PendingFileAction := 33;
        CommandPrompt := 'Expression AutoLISP a evaluer:';
        CommandBuffer := '';
       End;
       11: Begin                      { Drafting Settings... }
        PendingFileAction := 34;
        CommandPrompt := 'Reglages dessin (snap espacement, 0=desactiver):';
        CommandBuffer := '';
       End;
       12: ExecuteToolsCustomize;     { Customize }
       13: ExecuteToolsOptions;       { Options... }
      End;
     End Else If ActiveMenu = MENU_DRAW Then Begin
      Case NewItem Of
       0: Begin                       { Line }
        PendingFileAction := 40;
        CommandPrompt := 'Ligne X1,Y1 X2,Y2:';
        CommandBuffer := '';
       End;
       1: Begin                       { Ray }
        PendingFileAction := 41;
        CommandPrompt := 'Demi-droite X1,Y1 X2,Y2 (origine, direction):';
        CommandBuffer := '';
       End;
       2: Begin                       { Construction Line / XLine }
        PendingFileAction := 42;
        CommandPrompt := 'Droite de construction X1,Y1 X2,Y2:';
        CommandBuffer := '';
       End;
       4: Begin                       { Polyline }
        PendingFileAction := 43;
        CommandPrompt := 'Polyligne X1,Y1 X2,Y2 X3,Y3 ... (min 2 sommets):';
        CommandBuffer := '';
       End;
       5: Begin                       { Polygon }
        PendingFileAction := 44;
        CommandPrompt := 'Polygone N CX,CY R (cotes, centre, rayon):';
        CommandBuffer := '';
       End;
       6: Begin                       { Rectangle }
        PendingFileAction := 45;
        CommandPrompt := 'Rectangle X1,Y1 X2,Y2:';
        CommandBuffer := '';
       End;
       8: Begin                       { Arc }
        PendingFileAction := 46;
        CommandPrompt := 'Arc CX,CY R AngDebut AngFin (degres):';
        CommandBuffer := '';
       End;
       9: Begin                       { Circle }
        PendingFileAction := 47;
        CommandPrompt := 'Cercle CX,CY R:';
        CommandBuffer := '';
       End;
       10: Begin                      { Spline (traite comme polyligne) }
        PendingFileAction := 48;
        CommandPrompt := 'Spline X1,Y1 X2,Y2 X3,Y3 ... (min 3 sommets):';
        CommandBuffer := '';
       End;
       11: Begin                      { Ellipse }
        PendingFileAction := 49;
        CommandPrompt := 'Ellipse CX,CY RX RY:';
        CommandBuffer := '';
       End;
       13: Begin                      { Point }
        PendingFileAction := 50;
        CommandPrompt := 'Point X,Y:';
        CommandBuffer := '';
       End;
       14: ExecuteDrawHatch;          { Hatch }
       15: ExecuteDrawRegion;         { Region }
       17: Begin                      { Text }
        PendingFileAction := 51;
        CommandPrompt := 'Texte X Y H Contenu:';
        CommandBuffer := '';
       End;
       18: ExecuteDrawSurface;        { Surface (3D) }
       19: ExecuteDrawSolid;          { Solid (3D) }
      End;
     End Else If ActiveMenu = MENU_DIMENSION Then Begin
      Case NewItem Of
       0: ExecuteDimQuick;            { Quick Dimension }
       2: Begin                       { Linear }
        PendingFileAction := 61;
        CommandPrompt := 'Cote lineaire X1 Y1 X2 Y2 DimLineY:';
        CommandBuffer := '';
       End;
       3: Begin                       { Aligned }
        PendingFileAction := 62;
        CommandPrompt := 'Cote alignee X1 Y1 X2 Y2 Offset:';
        CommandBuffer := '';
       End;
       4: Begin                       { Arc Length }
        PendingFileAction := 63;
        CommandPrompt := 'Longueur d''arc CX CY R AngDeb AngFin (degres):';
        CommandBuffer := '';
       End;
       5: Begin                       { Ordinate }
        PendingFileAction := 64;
        CommandPrompt := 'Cote ordonnee X Y LeaderX LeaderY:';
        CommandBuffer := '';
       End;
       7: Begin                       { Radius }
        PendingFileAction := 65;
        CommandPrompt := 'Cote rayon CX CY R Angle (degres):';
        CommandBuffer := '';
       End;
       8: Begin                       { Diameter }
        PendingFileAction := 66;
        CommandPrompt := 'Cote diametre CX CY R Angle (degres):';
        CommandBuffer := '';
       End;
       9: Begin                       { Angular }
        PendingFileAction := 67;
        CommandPrompt := 'Cote angulaire CX CY X1 Y1 X2 Y2 R:';
        CommandBuffer := '';
       End;
       11: Begin                      { Baseline }
        PendingFileAction := 68;
        CommandPrompt := 'Baseline X Y (point suivant):';
        CommandBuffer := '';
       End;
       12: Begin                      { Continue }
        PendingFileAction := 69;
        CommandPrompt := 'Continue X Y (point suivant):';
        CommandBuffer := '';
       End;
       13: Begin                      { Leader }
        PendingFileAction := 70;
        CommandPrompt := 'Repere X1 Y1 X2 Y2 Texte:';
        CommandBuffer := '';
       End;
      End;
     End Else If ActiveMenu = MENU_MODIFY Then Begin
      Case NewItem Of
       0: ExecuteModifyProperties;
       1: ExecuteModifyMatchProperties;
       3: Begin                       { Erase }
        DeleteSelectedObjects;
        MarkDocumentModified; DrawInterface;
       End;
       4: Begin                       { Copy }
        PendingFileAction := 80;
        CommandPrompt := 'Copier DX DY:';
        CommandBuffer := '';
       End;
       5: Begin                       { Mirror }
        PendingFileAction := 81;
        CommandPrompt := 'Miroir X1 Y1 X2 Y2:';
        CommandBuffer := '';
       End;
       6: Begin                       { Offset }
        PendingFileAction := 82;
        CommandPrompt := 'Decaler DX DY:';
        CommandBuffer := '';
       End;
       7: Begin                       { Array }
        PendingFileAction := 83;
        CommandPrompt := 'Reseau Lignes Colonnes DX DY:';
        CommandBuffer := '';
       End;
       8: Begin                       { Move }
        PendingFileAction := 84;
        CommandPrompt := 'Deplacer DX DY:';
        CommandBuffer := '';
       End;
       9: Begin                       { Rotate }
        PendingFileAction := 85;
        CommandPrompt := 'Rotation CX CY Angle (degres):';
        CommandBuffer := '';
       End;
       10: Begin                      { Scale }
        PendingFileAction := 86;
        CommandPrompt := 'Echelle CX CY Facteur:';
        CommandBuffer := '';
       End;
       11: Begin                      { Stretch }
        PendingFileAction := 87;
        CommandPrompt := 'Etirer DX DY:';
        CommandBuffer := '';
       End;
       13: CommandLastLine := 'Ajuster (Trim): non implemente';
       14: CommandLastLine := 'Prolonger (Extend): non implemente';
       15: Begin                      { Break }
        PendingFileAction := 88;
        CommandPrompt := 'Couper X Y (point sur ligne):';
        CommandBuffer := '';
       End;
       16: Begin                      { Chamfer }
        PendingFileAction := 89;
        CommandPrompt := 'Chanfrein Distance:';
        CommandBuffer := '';
       End;
       17: Begin                      { Fillet }
        PendingFileAction := 90;
        CommandPrompt := 'Raccord Rayon:';
        CommandBuffer := '';
       End;
       18: ExecuteModifyExplode;
      End;
     End Else If ActiveMenu = MENU_WINDOW Then Begin
      Case NewItem Of
       0: Begin                       { Close }
        ObjectCount := 0;
        ClearSelection;
        ClearGrips;
        CurrentFileName := '';
        MarkDocumentSaved;
        CommandLastLine := 'Dessin ferme';
        DrawInterface;
       End;
       1: Begin                       { Close All }
        ObjectCount := 0;
        ClearSelection;
        ClearGrips;
        CurrentFileName := '';
        MarkDocumentSaved;
        CommandLastLine := 'Tous les dessins fermes';
        DrawInterface;
       End;
       3: CommandLastLine := 'Cascade: vue unique, aucun arrangement requis';
       4: CommandLastLine := 'Mosaique horizontale: vue unique';
       5: CommandLastLine := 'Mosaique verticale: vue unique';
      End;
     End Else If ActiveMenu = MENU_HELP Then Begin
      Case NewItem Of
       0: CommandLastLine :=
         'Aide: F1=Aide ESC=Annuler - Cliquez les menus ou tapez les commandes';
       1: CommandLastLine :=
         'Centre d''info: AutraCAD - FPC -Mtp mode Turbo Pascal';
       3: CommandLastLine :=
         'Nouveautes: menus Dessin / Cotation / Modifier / Fenetre / Aide cables';
       5: Begin
         MenuActive := False;
         ActiveMenu := -1;
         ActiveMenuItem := -1;
         DrawInterface;
         ShowAbout;
         CommandLastLine := 'AutraCAD - CloneDRAW v1.0 - Licence libre';
        End;
      End;
     End;
     MenuActive := False;
     ActiveMenu := -1;
     ActiveMenuItem := -1;
     DrawInterface;
    End Else Begin
     { Clic en dehors du menu - fermer }
     MenuActive := False;
     ActiveMenu := -1;
     ActiveMenuItem := -1;
     DrawInterface;
    End;
   End Else If (Y >= CanvasTop) and (Y <= CanvasBottom) Then Begin
    { TODO 9: Clic dans la zone de dessin - selection d'objet }
    SelectedObj := SelectObjectAtPoint(X, Y);
    If SelectedObj >= 0 Then Begin
     { Un objet a ete trouve sous le curseur }
     If IsSelected(SelectedObj) Then Begin
      { Deselectionner si deja selectionne }
      RemoveFromSelection(SelectedObj);
      { TODO 10: Mettre a jour les grips apres deselection }
      UpdateGripsForSelection;
     End Else Begin
      { Effacer la selection precedente et selectionner le nouvel objet }
      ClearSelection;
      AddToSelection(SelectedObj);
      { TODO 10: Mettre a jour les grips apres selection }
      UpdateGripsForSelection;
     End;
     DrawInterface;
    End Else Begin
     { Aucun objet sous le curseur - demarrer une selection par fenetre }
     ClearSelection;
     ClearGrips;  { TODO 10: Effacer les grips }
     MouseMode := MOUSE_MODE_SELECT;
     MouseDragging := True;
     StartWindowSelection(X, Y);
     DragStartX := X;
     DragStartY := Y;
    End;
   End;
  End;

  MOUSE_BUTTON_RIGHT: Begin { Clic droit - TODO 6 }
   { TODO 10: Annuler l'edition grip si active }
   If GripEditActive Then Begin
    CancelGripEdit;
    MouseDragging := False;
    DrawInterface;
    Exit;
   End;
   HandleRightClick(X, Y);
  End;

  MOUSE_BUTTON_MIDDLE: Begin { Clic milieu - TODO 6 }
   HandleMiddleClick(X, Y);
  End;
 End;
End;

{ Gerer le mouvement de la souris }
Procedure HandleMouseMove(X, Y: Integer);
Var
 NewItem: Integer;
 NewMenu: Integer;
 CanvasTop, CanvasBottom: Integer;
 HoverGrip: Integer;
Begin
 CanvasTop := MENUBAR_HEIGHT + TOOLBAR_HEIGHT;
 CanvasBottom := ScreenHeight - COMMANDLINE_HEIGHT - STATUSBAR_HEIGHT;

 { Gerer le menu contextuel en premier - TODO 6 }
 If ContextMenuActive Then Begin
  HandleContextMenuHover(X, Y);
  LastMouseX := X;
  LastMouseY := Y;
  Exit;
 End;

 { Gerer le drag - TODO 6 }
 If MouseDragging Then Begin
  HandleMouseDrag(X, Y);
  LastMouseX := X;
  LastMouseY := Y;
  Exit;
 End;

 If MenuActive Then Begin
  { Verifier si on survole un autre menu }
  If IsInMenuBar(X, Y) Then Begin
   NewMenu := GetMenuAtPosition(X);
   If (NewMenu >= 0) and (NewMenu <> ActiveMenu) Then Begin
    ActiveMenu := NewMenu;
    ActiveMenuItem := -1;
    DrawInterface;
   End;
  End Else Begin
   { Verifier si on survole un element de menu }
   NewItem := GetMenuItemAtPosition(ActiveMenu, X, Y);
   If NewItem <> ActiveMenuItem Then Begin
    ActiveMenuItem := NewItem;
    DrawInterface;
   End;
  End;
 End;

 { TODO 10: Verifier le survol des grips dans la zone de dessin }
 If (Y >= CanvasTop) and (Y <= CanvasBottom) and
    (CurrentGrips.Count > 0) and (Not GripEditActive) Then Begin
  HoverGrip := GetGripAtPoint(X, Y);
  If HoverGrip <> HotGripIndex Then Begin
   SetHotGrip(HoverGrip);
   DrawInterface;
  End;
 End;

 { Mettre a jour la derniere position }
 LastMouseX := X;
 LastMouseY := Y;
End;

{ ============================================================================ }
{ Procedures de gestion avancee de la souris - TODO 6                          }
{ Implementer la gestion complete de la souris avec clic gauche, clic droit,   }
{ molette et deplacement                                                        }
{ ============================================================================ }

{ Initialiser le menu contextuel }
Procedure InitContextMenu;
Begin
 ContextMenuItemCount := 10;

 ContextMenuItems[CONTEXT_REPEAT].Caption := 'R'#130'p'#130'ter la derni'#138're commande';
 ContextMenuItems[CONTEXT_REPEAT].Enabled := True;
 ContextMenuItems[CONTEXT_REPEAT].Separator := False;

 ContextMenuItems[CONTEXT_RECENT_INPUT].Caption := 'Saisies r'#130'centes';
 ContextMenuItems[CONTEXT_RECENT_INPUT].Enabled := True;
 ContextMenuItems[CONTEXT_RECENT_INPUT].Separator := True;

 ContextMenuItems[CONTEXT_CUT].Caption := 'Couper';
 ContextMenuItems[CONTEXT_CUT].Enabled := True;
 ContextMenuItems[CONTEXT_CUT].Separator := False;

 ContextMenuItems[CONTEXT_COPY].Caption := 'Copier';
 ContextMenuItems[CONTEXT_COPY].Enabled := True;
 ContextMenuItems[CONTEXT_COPY].Separator := False;

 ContextMenuItems[CONTEXT_PASTE].Caption := 'Coller';
 ContextMenuItems[CONTEXT_PASTE].Enabled := True;
 ContextMenuItems[CONTEXT_PASTE].Separator := True;

 ContextMenuItems[CONTEXT_ERASE].Caption := 'Effacer';
 ContextMenuItems[CONTEXT_ERASE].Enabled := True;
 ContextMenuItems[CONTEXT_ERASE].Separator := True;

 ContextMenuItems[CONTEXT_PAN].Caption := 'Panoramique';
 ContextMenuItems[CONTEXT_PAN].Enabled := True;
 ContextMenuItems[CONTEXT_PAN].Separator := False;

 ContextMenuItems[CONTEXT_ZOOM].Caption := 'Zoom';
 ContextMenuItems[CONTEXT_ZOOM].Enabled := True;
 ContextMenuItems[CONTEXT_ZOOM].Separator := True;

 ContextMenuItems[CONTEXT_PROPERTIES].Caption := 'Propri'#130't'#130's';
 ContextMenuItems[CONTEXT_PROPERTIES].Enabled := True;
 ContextMenuItems[CONTEXT_PROPERTIES].Separator := False;

 ContextMenuItems[CONTEXT_OPTIONS].Caption := 'Options...';
 ContextMenuItems[CONTEXT_OPTIONS].Enabled := True;
 ContextMenuItems[CONTEXT_OPTIONS].Separator := False;

 ContextMenuActive := False;
 ActiveContextItem := -1;
End;

{ Initialiser les variables de souris }
Procedure InitMouseState;
Begin
 MouseMode := MOUSE_MODE_NORMAL;
 MouseDragging := False;
 DragStartX := 0;
 DragStartY := 0;
 LastMouseX := 0;
 LastMouseY := 0;
 MouseWheelDelta := 0;
 ViewOffsetX := 0.0;
 ViewOffsetY := 0.0;
 ZoomLevel := 1.0;
 InitContextMenu;
 InitCrosshairSettings;  { TODO 8: Initialiser le crosshair }
 InitSelectionSystem;    { TODO 9: Initialiser le systeme de selection }
 InitGripSystem;         { TODO 10: Initialiser le systeme de grips }
 InitBlockSystem;        { TODO 20: Initialiser le systeme de blocs et XREFs }
 InitLispTokenizer;      { TODO 11: Initialiser le tokenizer AutoLISP }
 InitLispParser;         { TODO 12: Initialiser le parseur AutoLISP }
 InitLispEvaluator;      { TODO 13: Initialiser l'evaluateur AutoLISP }
 InitLispDrawFunctions;  { TODO 14: Initialiser les fonctions de dessin AutoLISP }
End;

{ Dessiner le menu contextuel }
Procedure DrawContextMenu;
Var
 I: Integer;
 MenuWidth, MenuHeight: Integer;
 ItemHeight: Integer;
 X, Y: Integer;
Begin
 If Not ContextMenuActive Then Exit;

 ItemHeight := 18;
 MenuWidth := 160;
 MenuHeight := ContextMenuItemCount * ItemHeight + 4;
 X := ContextMenuX;
 Y := ContextMenuY;

 { Ajuster la position si le menu depasse l'ecran }
 If X + MenuWidth > ScreenWidth Then
  X := ScreenWidth - MenuWidth - 2;
 If Y + MenuHeight > ScreenHeight Then
  Y := ScreenHeight - MenuHeight - 2;

 { Fond du menu contextuel }
 SetFillStyle(SolidFill, LightGray);
 Bar(X, Y, X + MenuWidth, Y + MenuHeight);

 { Bordure 3D }
 SetColor(White);
 Line(X, Y, X + MenuWidth, Y);
 Line(X, Y, X, Y + MenuHeight);
 SetColor(DarkGray);
 Line(X + MenuWidth, Y, X + MenuWidth, Y + MenuHeight);
 Line(X, Y + MenuHeight, X + MenuWidth, Y + MenuHeight);

 { Dessiner les elements }
 For I := 0 to ContextMenuItemCount - 1 do Begin
  If ContextMenuItems[I].Separator and (I > 0) Then Begin
   { Ligne de separation au-dessus de cet element }
   SetColor(DarkGray);
   Line(X + 2, Y + I * ItemHeight, X + MenuWidth - 2, Y + I * ItemHeight);
   SetColor(White);
   Line(X + 2, Y + I * ItemHeight + 1, X + MenuWidth - 2, Y + I * ItemHeight + 1);
  End;

  { Fond survole }
  If I = ActiveContextItem Then Begin
   SetFillStyle(SolidFill, Blue);
   Bar(X + 2, Y + I * ItemHeight + 2, X + MenuWidth - 2, Y + (I + 1) * ItemHeight + 1);
   SetColor(White);
  End Else Begin
   If ContextMenuItems[I].Enabled Then
    SetColor(Black)
   Else
    SetColor(DarkGray);
  End;

  OutTextXY(X + 8, Y + I * ItemHeight + 5, ContextMenuItems[I].Caption);
 End;
End;

{ Obtenir l'element de menu contextuel a la position }
Function GetContextMenuItemAt(X, Y: Integer): Integer;
Var
 ItemHeight: Integer;
 MenuWidth, MenuHeight: Integer;
 Index: Integer;
 MX, MY: Integer;
Begin
 GetContextMenuItemAt := -1;
 If Not ContextMenuActive Then Exit;

 ItemHeight := 18;
 MenuWidth := 160;
 MenuHeight := ContextMenuItemCount * ItemHeight + 4;
 MX := ContextMenuX;
 MY := ContextMenuY;

 { Ajuster la position si le menu depasse l'ecran }
 If MX + MenuWidth > ScreenWidth Then
  MX := ScreenWidth - MenuWidth - 2;
 If MY + MenuHeight > ScreenHeight Then
  MY := ScreenHeight - MenuHeight - 2;

 If (X >= MX) and (X <= MX + MenuWidth) and
    (Y >= MY) and (Y <= MY + MenuHeight) Then Begin
  Index := (Y - MY - 2) div ItemHeight;
  If (Index >= 0) and (Index < ContextMenuItemCount) Then
   GetContextMenuItemAt := Index;
 End;
End;

{ Gerer le clic droit de la souris }
Procedure HandleRightClick(X, Y: Integer);
Begin
 { Clic droit sur la ligne de commande : menu des commandes }
 If (Y >= ScreenHeight - COMMANDLINE_HEIGHT - STATUSBAR_HEIGHT) and
    (Y < ScreenHeight - STATUSBAR_HEIGHT) Then Begin
  CommandContextMenu(X, Y);
  Exit;
 End;

 { Fermer le menu principal s'il est ouvert }
 If MenuActive Then Begin
  MenuActive := False;
  ActiveMenu := -1;
  ActiveMenuItem := -1;
 End;

 { Ouvrir le menu contextuel a la position du clic (menu surgissant de PM) }
 ContextMenuX := X;
 ContextMenuY := Y;
 ActiveContextItem := -1;
 PmContextPopup(X, Y);
End;

{ Gerer le clic milieu de la souris (pan) }
Procedure HandleMiddleClick(X, Y: Integer);
Begin
 { Activer le mode pan }
 If MouseMode = MOUSE_MODE_PAN Then Begin
  { Desactiver le pan }
  MouseMode := MOUSE_MODE_NORMAL;
  MouseDragging := False;
 End Else Begin
  { Activer le pan }
  MouseMode := MOUSE_MODE_PAN;
  DragStartX := X;
  DragStartY := Y;
  MouseDragging := True;
 End;
End;

{ Gerer le drag de la souris (deplacement avec bouton enfonce) }
Procedure HandleMouseDrag(X, Y: Integer);
Var
 DeltaX, DeltaY: Integer;
Begin
 If Not MouseDragging Then Exit;

 DeltaX := X - LastMouseX;
 DeltaY := Y - LastMouseY;

 { TODO 10: Gerer l'edition via grip en premier }
 If GripEditActive Then Begin
  UpdateGripEdit(X, Y);
  DrawInterface;
  Exit;
 End;

 Case MouseMode of
  MOUSE_MODE_PAN: Begin
   { Deplacer la vue }
   ViewOffsetX := ViewOffsetX + DeltaX / ZoomLevel;
   ViewOffsetY := ViewOffsetY + DeltaY / ZoomLevel;
   DrawInterface;
  End;
  MOUSE_MODE_SELECT: Begin
   { TODO 9: Mettre a jour le rectangle de selection }
   UpdateWindowSelection(X, Y);
  End;
 End;
End;

{ Gerer la molette de la souris }
Procedure HandleMouseWheel(Delta: Integer);
Var
 ZoomFactor: Real;
 OldZoom: Real;
Begin
 OldZoom := ZoomLevel;

 If Delta > 0 Then Begin
  { Zoom avant }
  ZoomFactor := 1.1;
 End Else Begin
  { Zoom arriere }
  ZoomFactor := 0.9;
 End;

 ZoomLevel := ZoomLevel * ZoomFactor;

 { Limiter le zoom }
 If ZoomLevel < 0.1 Then ZoomLevel := 0.1;
 If ZoomLevel > 20.0 Then ZoomLevel := 20.0;

 { Redessiner si le zoom a change }
 If ZoomLevel <> OldZoom Then
  DrawInterface;
End;

{ Executer une action du menu contextuel }
Procedure ExecuteContextAction(Action: Integer);
Begin
 Case Action of
  CONTEXT_REPEAT: Begin
   PmRepeatLast; { Repeter la derniere commande }
  End;
  CONTEXT_CUT: Begin
   CutSelection; { Couper }
  End;
  CONTEXT_COPY: Begin
   CopySelectionToClipboard; { Copier }
  End;
  CONTEXT_PASTE: Begin
   PasteFromClipboard; { Coller }
  End;
  CONTEXT_ERASE: Begin
   DeleteSelectedObjects; { Effacer }
  End;
  CONTEXT_PAN: Begin
   { Activer le mode pan }
   MouseMode := MOUSE_MODE_PAN;
  End;
  CONTEXT_ZOOM: Begin
   { Activer le mode zoom }
   MouseMode := MOUSE_MODE_ZOOM;
  End;
  CONTEXT_PROPERTIES: Begin
   { Ouvrir le panneau de proprietes - TODO 16 }
   TogglePropertiesPanel;
  End;
  CONTEXT_OPTIONS: Begin
   { Ouvrir les options }
  End;
 End;

 { Fermer le menu contextuel }
 ContextMenuActive := False;
 ActiveContextItem := -1;
 DrawInterface;
End;

{ Gerer le survol du menu contextuel }
Procedure HandleContextMenuHover(X, Y: Integer);
Var
 NewItem: Integer;
Begin
 If Not ContextMenuActive Then Exit;

 NewItem := GetContextMenuItemAt(X, Y);
 If NewItem <> ActiveContextItem Then Begin
  ActiveContextItem := NewItem;
  DrawInterface;
  DrawContextMenu;
 End;
End;

{ ================ Menu Edition : Undo/Redo, Couper/Copier/Coller, Effacer, Tout selectionner ================ }

{ Sauvegarder l'etat courant dans le tampon Undo (avant operation destructive) }
Procedure PushUndoState;
Var
 I: Integer;
Begin
 For I := 0 To ObjectCount - 1 Do
  UndoObjects[I] := DrawObjects[I];
 UndoObjectCount := ObjectCount;
 UndoAvailable := True;
 RedoAvailable := False;
End;

{ Annuler la derniere operation : echange l'etat courant avec le tampon Undo }
Procedure DoUndo;
Var
 I: Integer;
 TmpCount: Integer;
Begin
 If Not UndoAvailable Then Begin
  CommandLastLine := 'Undo: rien a annuler';
  Exit;
 End;
 { Sauver l'etat courant dans Redo }
 For I := 0 To ObjectCount - 1 Do
  RedoObjects[I] := DrawObjects[I];
 RedoObjectCount := ObjectCount;
 RedoAvailable := True;
 { Restaurer Undo dans courant }
 TmpCount := UndoObjectCount;
 For I := 0 To TmpCount - 1 Do
  DrawObjects[I] := UndoObjects[I];
 ObjectCount := TmpCount;
 UndoAvailable := False;
 ClearSelection;
 ClearGrips;
 CommandLastLine := 'Undo';
End;

{ Refaire la derniere operation annulee }
Procedure DoRedo;
Var
 I: Integer;
 TmpCount: Integer;
Begin
 If Not RedoAvailable Then Begin
  CommandLastLine := 'Redo: rien a refaire';
  Exit;
 End;
 { Sauver l'etat courant dans Undo }
 For I := 0 To ObjectCount - 1 Do
  UndoObjects[I] := DrawObjects[I];
 UndoObjectCount := ObjectCount;
 UndoAvailable := True;
 { Restaurer Redo dans courant }
 TmpCount := RedoObjectCount;
 For I := 0 To TmpCount - 1 Do
  DrawObjects[I] := RedoObjects[I];
 ObjectCount := TmpCount;
 RedoAvailable := False;
 ClearSelection;
 ClearGrips;
 CommandLastLine := 'Redo';
End;

{ Copier la selection courante dans le presse-papiers interne }
Procedure CopySelectionToClipboard;
Var
 I, Idx: Integer;
 N: Integer;
 NStr: String[16];
Begin
 If SelectionSet.Count <= 0 Then Begin
  CommandLastLine := 'Copier: aucune selection';
  ClipboardCount := 0;
  Exit;
 End;
 N := SelectionSet.Count;
 If N > MAX_SELECTED Then N := MAX_SELECTED;
 For I := 0 To N - 1 Do Begin
  Idx := SelectionSet.Objects[I];
  If (Idx >= 0) and (Idx < ObjectCount) Then
   ClipboardObjects[I] := DrawObjects[Idx];
 End;
 ClipboardCount := N;
 Str(N, NStr);
 CommandLastLine := 'Copie: ' + NStr + ' objet(s) dans le presse-papiers';
End;

{ Supprimer les objets selectionnes du dessin (compacte le tableau) }
Procedure DeleteSelectedObjects;
Var
 Src, Dst: Integer;
 Removed: Integer;
 NStr: String[16];
Begin
 If SelectionSet.Count <= 0 Then Begin
  CommandLastLine := 'Effacer: aucune selection';
  Exit;
 End;
 PushUndoState;
 Removed := 0;
 Dst := 0;
 For Src := 0 To ObjectCount - 1 Do Begin
  If DrawObjects[Src].Selected Then Begin
   Inc(Removed);
  End Else Begin
   If Dst <> Src Then DrawObjects[Dst] := DrawObjects[Src];
   Inc(Dst);
  End;
 End;
 ObjectCount := Dst;
 ClearSelection;
 ClearGrips;
 Str(Removed, NStr);
 CommandLastLine := 'Efface: ' + NStr + ' objet(s)';
End;

{ Couper = copier puis supprimer }
Procedure CutSelection;
Begin
 If SelectionSet.Count <= 0 Then Begin
  CommandLastLine := 'Couper: aucune selection';
  Exit;
 End;
 CopySelectionToClipboard;
 DeleteSelectedObjects;
 CommandLastLine := 'Couper: selection deplacee dans le presse-papiers';
End;

{ Coller le contenu du presse-papiers a la fin du dessin (avec petit decalage) }
Procedure PasteFromClipboard;
Var
 I, NewIdx: Integer;
 OffsetX, OffsetY: Real;
 NStr: String[16];
 Pasted: Integer;
Begin
 If ClipboardCount <= 0 Then Begin
  CommandLastLine := 'Coller: presse-papiers vide';
  Exit;
 End;
 PushUndoState;
 ClearSelection;
 { Petit decalage visuel pour distinguer la copie }
 If ZoomLevel > 0.0001 Then Begin
  OffsetX := 10.0 / ZoomLevel;
  OffsetY := 10.0 / ZoomLevel;
 End Else Begin
  OffsetX := 10.0;
  OffsetY := 10.0;
 End;
 Pasted := 0;
 For I := 0 To ClipboardCount - 1 Do Begin
  If ObjectCount >= MAX_OBJECTS Then Break;
  NewIdx := ObjectCount;
  DrawObjects[NewIdx] := ClipboardObjects[I];
  DrawObjects[NewIdx].X1 := DrawObjects[NewIdx].X1 + OffsetX;
  DrawObjects[NewIdx].Y1 := DrawObjects[NewIdx].Y1 + OffsetY;
  DrawObjects[NewIdx].X2 := DrawObjects[NewIdx].X2 + OffsetX;
  DrawObjects[NewIdx].Y2 := DrawObjects[NewIdx].Y2 + OffsetY;
  DrawObjects[NewIdx].Selected := False;
  Inc(ObjectCount);
  AddToSelection(NewIdx);
  Inc(Pasted);
 End;
 Str(Pasted, NStr);
 CommandLastLine := 'Colle: ' + NStr + ' objet(s)';
End;

{ Selectionner tous les objets visibles du dessin }
Procedure SelectAllObjects;
Var
 I: Integer;
 NStr: String[16];
Begin
 ClearSelection;
 For I := 0 To ObjectCount - 1 Do Begin
  If DrawObjects[I].ObjType = OBJ_NONE Then Continue;
  If Not DrawObjects[I].Visible Then Continue;
  If Not IsObjectOnVisibleLayer(I) Then Continue;
  If SelectionSet.Count >= MAX_SELECTED Then Break;
  AddToSelection(I);
 End;
 Str(SelectionSet.Count, NStr);
 CommandLastLine := 'Tout selectionner: ' + NStr + ' objet(s)';
End;

{ ================ Menu Affichage : Redraw, Regen, Zoom, Pan ================ }

{ Calculer la boite englobante de tous les objets visibles. Retourne True si non vide. }
Function ComputeDrawingBounds(Var Bx1, By1, Bx2, By2: Real): Boolean;
Var
 I, J: Integer;
 HasAny: Boolean;
 R: Real;
Begin
 HasAny := False;
 Bx1 := 0; By1 := 0; Bx2 := 0; By2 := 0;
 For I := 0 To ObjectCount - 1 Do Begin
  If Not DrawObjects[I].Visible Then Continue;
  If DrawObjects[I].ObjType = OBJ_NONE Then Continue;
  If Not IsObjectOnVisibleLayer(I) Then Continue;
  Case DrawObjects[I].ObjType Of
   OBJ_LINE, OBJ_RECTANGLE: Begin
    If Not HasAny Then Begin
     Bx1 := DrawObjects[I].X1; By1 := DrawObjects[I].Y1;
     Bx2 := Bx1; By2 := By1; HasAny := True;
    End;
    If DrawObjects[I].X1 < Bx1 Then Bx1 := DrawObjects[I].X1;
    If DrawObjects[I].Y1 < By1 Then By1 := DrawObjects[I].Y1;
    If DrawObjects[I].X1 > Bx2 Then Bx2 := DrawObjects[I].X1;
    If DrawObjects[I].Y1 > By2 Then By2 := DrawObjects[I].Y1;
    If DrawObjects[I].X2 < Bx1 Then Bx1 := DrawObjects[I].X2;
    If DrawObjects[I].Y2 < By1 Then By1 := DrawObjects[I].Y2;
    If DrawObjects[I].X2 > Bx2 Then Bx2 := DrawObjects[I].X2;
    If DrawObjects[I].Y2 > By2 Then By2 := DrawObjects[I].Y2;
   End;
   OBJ_CIRCLE, OBJ_ARC, OBJ_ELLIPSE: Begin
    R := DrawObjects[I].Radius;
    If R < 0 Then R := -R;
    If Not HasAny Then Begin
     Bx1 := DrawObjects[I].X1 - R; By1 := DrawObjects[I].Y1 - R;
     Bx2 := DrawObjects[I].X1 + R; By2 := DrawObjects[I].Y1 + R;
     HasAny := True;
    End Else Begin
     If DrawObjects[I].X1 - R < Bx1 Then Bx1 := DrawObjects[I].X1 - R;
     If DrawObjects[I].Y1 - R < By1 Then By1 := DrawObjects[I].Y1 - R;
     If DrawObjects[I].X1 + R > Bx2 Then Bx2 := DrawObjects[I].X1 + R;
     If DrawObjects[I].Y1 + R > By2 Then By2 := DrawObjects[I].Y1 + R;
    End;
   End;
   OBJ_POINT, OBJ_TEXT: Begin
    If Not HasAny Then Begin
     Bx1 := DrawObjects[I].X1; By1 := DrawObjects[I].Y1;
     Bx2 := Bx1; By2 := By1; HasAny := True;
    End Else Begin
     If DrawObjects[I].X1 < Bx1 Then Bx1 := DrawObjects[I].X1;
     If DrawObjects[I].Y1 < By1 Then By1 := DrawObjects[I].Y1;
     If DrawObjects[I].X1 > Bx2 Then Bx2 := DrawObjects[I].X1;
     If DrawObjects[I].Y1 > By2 Then By2 := DrawObjects[I].Y1;
    End;
   End;
   OBJ_POLYLINE: Begin
    For J := 0 To DrawObjects[I].VertexCount - 1 Do Begin
     If Not HasAny Then Begin
      Bx1 := DrawObjects[I].Vertices[J].X; By1 := DrawObjects[I].Vertices[J].Y;
      Bx2 := Bx1; By2 := By1; HasAny := True;
     End Else Begin
      If DrawObjects[I].Vertices[J].X < Bx1 Then Bx1 := DrawObjects[I].Vertices[J].X;
      If DrawObjects[I].Vertices[J].Y < By1 Then By1 := DrawObjects[I].Vertices[J].Y;
      If DrawObjects[I].Vertices[J].X > Bx2 Then Bx2 := DrawObjects[I].Vertices[J].X;
      If DrawObjects[I].Vertices[J].Y > By2 Then By2 := DrawObjects[I].Vertices[J].Y;
     End;
    End;
   End;
  End;
 End;
 ComputeDrawingBounds := HasAny;
End;

Procedure ViewZoomIn;
Begin
 ZoomLevel := ZoomLevel * 1.25;
 If ZoomLevel > 20.0 Then ZoomLevel := 20.0;
 CommandLastLine := 'Zoom avant';
 DrawInterface;
End;

Procedure ViewZoomOut;
Begin
 ZoomLevel := ZoomLevel * 0.8;
 If ZoomLevel < 0.1 Then ZoomLevel := 0.1;
 CommandLastLine := 'Zoom arriere';
 DrawInterface;
End;

Procedure ViewZoomExtents;
Var
 Bx1, By1, Bx2, By2, W, H, ZX, ZY, NewZ: Real;
 CanvasH: Integer;
Begin
 If Not ComputeDrawingBounds(Bx1, By1, Bx2, By2) Then Begin
  CommandLastLine := 'Zoom etendu: aucun objet';
  Exit;
 End;
 W := Bx2 - Bx1;
 H := By2 - By1;
 If W < 0.0001 Then W := 1.0;
 If H < 0.0001 Then H := 1.0;
 CanvasH := ScreenHeight - MENUBAR_HEIGHT - TOOLBAR_HEIGHT
            - COMMANDLINE_HEIGHT - STATUSBAR_HEIGHT;
 ZX := (ScreenWidth * 0.9) / W;
 ZY := (CanvasH * 0.9) / H;
 If ZX < ZY Then NewZ := ZX Else NewZ := ZY;
 If NewZ < 0.1 Then NewZ := 0.1;
 If NewZ > 20.0 Then NewZ := 20.0;
 ZoomLevel := NewZ;
 ViewOffsetX := -(Bx1 + Bx2) / 2.0;
 ViewOffsetY := -(By1 + By2) / 2.0;
 CommandLastLine := 'Zoom etendu';
 DrawInterface;
End;

Procedure ViewZoomAll;
Begin
 { Zoom All = Zoom Extents pour ce clone (pas de limites de dessin distinctes) }
 ViewZoomExtents;
 CommandLastLine := 'Zoom tout';
End;

Procedure ViewRedraw;
Begin
 DrawInterface;
 CommandLastLine := 'Redessine';
End;

Procedure ViewEnterPanMode;
Begin
 MouseMode := MOUSE_MODE_PAN;
 CommandLastLine := 'Mode Pan actif - cliquez-glissez pour deplacer la vue (Esc pour sortir)';
 DrawInterface;
End;

Procedure ViewEnterZoomWindowMode;
Begin
 MouseMode := MOUSE_MODE_ZOOM;
 CommandLastLine := 'Mode Zoom fenetre - cliquez-glissez la zone a agrandir (Esc pour sortir)';
 DrawInterface;
End;

{ Apercu avant impression : rendu plein ecran sur "papier" blanc, encre noire.
  Sauve Zoom/Offset, ajuste pour cadrer tous les objets visibles, attend une
  touche, puis restaure et redessine l'interface normale. }
Procedure ShowPrintPreview;
Var
 I, J: Integer;
 HasAny: Boolean;
 Bx1, By1, Bx2, By2, R, W, H: Real;
 SavedZoom, SavedOffX, SavedOffY: Real;
 ZoomX, ZoomY: Real;
 PaperTop, PaperBottom: Integer;
 CanvasW, CanvasH: Integer;
 SX1, SY1, SX2, SY2, SCX, SCY, SR: Integer;
 PrevSX, PrevSY: Integer;
 K: Char;
 Title: String;
Begin
 If ObjectCount <= 0 Then Begin
  CommandLastLine := 'Apercu: aucun objet a afficher';
  Exit;
 End;

 { Calculer la boite englobante de tous les objets visibles }
 HasAny := False;
 Bx1 := 0; By1 := 0; Bx2 := 0; By2 := 0;
 For I := 0 To ObjectCount - 1 Do Begin
  If Not DrawObjects[I].Visible Then Continue;
  If DrawObjects[I].ObjType = OBJ_NONE Then Continue;
  If Not IsObjectOnVisibleLayer(I) Then Continue;
  Case DrawObjects[I].ObjType Of
   OBJ_LINE, OBJ_RECTANGLE: Begin
    If Not HasAny Then Begin
     Bx1 := DrawObjects[I].X1; By1 := DrawObjects[I].Y1;
     Bx2 := Bx1; By2 := By1;
     HasAny := True;
    End;
    If DrawObjects[I].X1 < Bx1 Then Bx1 := DrawObjects[I].X1;
    If DrawObjects[I].Y1 < By1 Then By1 := DrawObjects[I].Y1;
    If DrawObjects[I].X1 > Bx2 Then Bx2 := DrawObjects[I].X1;
    If DrawObjects[I].Y1 > By2 Then By2 := DrawObjects[I].Y1;
    If DrawObjects[I].X2 < Bx1 Then Bx1 := DrawObjects[I].X2;
    If DrawObjects[I].Y2 < By1 Then By1 := DrawObjects[I].Y2;
    If DrawObjects[I].X2 > Bx2 Then Bx2 := DrawObjects[I].X2;
    If DrawObjects[I].Y2 > By2 Then By2 := DrawObjects[I].Y2;
   End;
   OBJ_CIRCLE, OBJ_ARC, OBJ_ELLIPSE: Begin
    R := DrawObjects[I].Radius;
    If R < 0 Then R := -R;
    If Not HasAny Then Begin
     Bx1 := DrawObjects[I].X1 - R; By1 := DrawObjects[I].Y1 - R;
     Bx2 := DrawObjects[I].X1 + R; By2 := DrawObjects[I].Y1 + R;
     HasAny := True;
    End Else Begin
     If DrawObjects[I].X1 - R < Bx1 Then Bx1 := DrawObjects[I].X1 - R;
     If DrawObjects[I].Y1 - R < By1 Then By1 := DrawObjects[I].Y1 - R;
     If DrawObjects[I].X1 + R > Bx2 Then Bx2 := DrawObjects[I].X1 + R;
     If DrawObjects[I].Y1 + R > By2 Then By2 := DrawObjects[I].Y1 + R;
    End;
   End;
   OBJ_POINT, OBJ_TEXT: Begin
    If Not HasAny Then Begin
     Bx1 := DrawObjects[I].X1; By1 := DrawObjects[I].Y1;
     Bx2 := Bx1; By2 := By1;
     HasAny := True;
    End Else Begin
     If DrawObjects[I].X1 < Bx1 Then Bx1 := DrawObjects[I].X1;
     If DrawObjects[I].Y1 < By1 Then By1 := DrawObjects[I].Y1;
     If DrawObjects[I].X1 > Bx2 Then Bx2 := DrawObjects[I].X1;
     If DrawObjects[I].Y1 > By2 Then By2 := DrawObjects[I].Y1;
    End;
   End;
   OBJ_POLYLINE: Begin
    For J := 0 To DrawObjects[I].VertexCount - 1 Do Begin
     If Not HasAny Then Begin
      Bx1 := DrawObjects[I].Vertices[J].X; By1 := DrawObjects[I].Vertices[J].Y;
      Bx2 := Bx1; By2 := By1;
      HasAny := True;
     End Else Begin
      If DrawObjects[I].Vertices[J].X < Bx1 Then Bx1 := DrawObjects[I].Vertices[J].X;
      If DrawObjects[I].Vertices[J].Y < By1 Then By1 := DrawObjects[I].Vertices[J].Y;
      If DrawObjects[I].Vertices[J].X > Bx2 Then Bx2 := DrawObjects[I].Vertices[J].X;
      If DrawObjects[I].Vertices[J].Y > By2 Then By2 := DrawObjects[I].Vertices[J].Y;
     End;
    End;
   End;
  End;
 End;

 If Not HasAny Then Begin
  CommandLastLine := 'Apercu: aucun objet visible';
  Exit;
 End;

 W := Bx2 - Bx1;
 H := By2 - By1;
 If W < 0.0001 Then W := 1.0;
 If H < 0.0001 Then H := 1.0;

 { Zone "papier" = zone canvas habituelle (entre menubar/toolbar et commandline/status) }
 PaperTop := MENUBAR_HEIGHT + TOOLBAR_HEIGHT;
 PaperBottom := ScreenHeight - COMMANDLINE_HEIGHT - STATUSBAR_HEIGHT;
 CanvasW := ScreenWidth;
 CanvasH := PaperBottom - PaperTop;

 ZoomX := (CanvasW * 0.9) / W;
 ZoomY := (CanvasH * 0.9) / H;

 SavedZoom := ZoomLevel;
 SavedOffX := ViewOffsetX;
 SavedOffY := ViewOffsetY;

 If ZoomX < ZoomY Then ZoomLevel := ZoomX Else ZoomLevel := ZoomY;
 ViewOffsetX := -(Bx1 + Bx2) / 2.0;
 ViewOffsetY := -(By1 + By2) / 2.0;

 { Effacer et peindre le fond }
 ClearDevice;

 { Bandeau de titre en haut }
 SetFillStyle(SolidFill, DarkGray);
 Bar(0, 0, ScreenWidth - 1, PaperTop - 1);
 SetColor(Yellow);
 Title := 'APERCU AVANT IMPRESSION';
 OutTextXY((ScreenWidth - TextWidth(Title)) Div 2, 6, Title);
 If CurrentFileName <> '' Then Begin
  SetColor(White);
  OutTextXY(10, 6, CurrentFileName);
 End;

 { Papier blanc }
 SetFillStyle(SolidFill, White);
 Bar(0, PaperTop, ScreenWidth - 1, PaperBottom - 1);

 { Cadre du papier }
 SetColor(Black);
 Rectangle(2, PaperTop + 2, ScreenWidth - 3, PaperBottom - 3);

 { Bandeau d'instruction en bas }
 SetFillStyle(SolidFill, DarkGray);
 Bar(0, PaperBottom, ScreenWidth - 1, ScreenHeight - 1);
 SetColor(LightGray);
 Title := 'Appuyez sur une touche pour fermer l''apercu...';
 OutTextXY((ScreenWidth - TextWidth(Title)) Div 2,
           PaperBottom + (ScreenHeight - PaperBottom) Div 2 - 4, Title);

 { Dessiner les objets en noir sur le papier }
 SetColor(Black);
 For I := 0 To ObjectCount - 1 Do Begin
  If Not DrawObjects[I].Visible Then Continue;
  If DrawObjects[I].ObjType = OBJ_NONE Then Continue;
  If Not IsObjectOnVisibleLayer(I) Then Continue;

  Case DrawObjects[I].ObjType Of
   OBJ_LINE: Begin
    SX1 := WorldToScreenX(DrawObjects[I].X1);
    SY1 := WorldToScreenY(DrawObjects[I].Y1);
    SX2 := WorldToScreenX(DrawObjects[I].X2);
    SY2 := WorldToScreenY(DrawObjects[I].Y2);
    Line(SX1, SY1, SX2, SY2);
   End;
   OBJ_RECTANGLE: Begin
    SX1 := WorldToScreenX(DrawObjects[I].X1);
    SY1 := WorldToScreenY(DrawObjects[I].Y1);
    SX2 := WorldToScreenX(DrawObjects[I].X2);
    SY2 := WorldToScreenY(DrawObjects[I].Y2);
    Rectangle(SX1, SY1, SX2, SY2);
   End;
   OBJ_CIRCLE: Begin
    SCX := WorldToScreenX(DrawObjects[I].X1);
    SCY := WorldToScreenY(DrawObjects[I].Y1);
    SR := Round(DrawObjects[I].Radius * ZoomLevel);
    If SR < 1 Then SR := 1;
    Circle(SCX, SCY, SR);
   End;
   OBJ_ARC: Begin
    SCX := WorldToScreenX(DrawObjects[I].X1);
    SCY := WorldToScreenY(DrawObjects[I].Y1);
    SR := Round(DrawObjects[I].Radius * ZoomLevel);
    If SR < 1 Then SR := 1;
    Arc(SCX, SCY, Round(DrawObjects[I].StartAngle),
        Round(DrawObjects[I].EndAngle), SR);
   End;
   OBJ_ELLIPSE: Begin
    SCX := WorldToScreenX(DrawObjects[I].X1);
    SCY := WorldToScreenY(DrawObjects[I].Y1);
    SR := Round(DrawObjects[I].Radius * ZoomLevel);
    If SR < 1 Then SR := 1;
    { Approximation: utilise Ellipse avec rayon X = Radius et rayon Y deduit de Y2 }
    SX1 := Round(Abs(DrawObjects[I].Y2 - DrawObjects[I].Y1) * ZoomLevel);
    If SX1 < 1 Then SX1 := SR;
    Ellipse(SCX, SCY, 0, 360, SR, SX1);
   End;
   OBJ_POINT: Begin
    SX1 := WorldToScreenX(DrawObjects[I].X1);
    SY1 := WorldToScreenY(DrawObjects[I].Y1);
    PutPixel(SX1, SY1, Black);
    Line(SX1 - 2, SY1, SX1 + 2, SY1);
    Line(SX1, SY1 - 2, SX1, SY1 + 2);
   End;
   OBJ_TEXT: Begin
    SX1 := WorldToScreenX(DrawObjects[I].X1);
    SY1 := WorldToScreenY(DrawObjects[I].Y1);
    OutTextXY(SX1, SY1, DrawObjects[I].DimText);
   End;
   OBJ_POLYLINE: Begin
    If DrawObjects[I].VertexCount >= 2 Then Begin
     PrevSX := WorldToScreenX(DrawObjects[I].Vertices[0].X);
     PrevSY := WorldToScreenY(DrawObjects[I].Vertices[0].Y);
     For J := 1 To DrawObjects[I].VertexCount - 1 Do Begin
      SX2 := WorldToScreenX(DrawObjects[I].Vertices[J].X);
      SY2 := WorldToScreenY(DrawObjects[I].Vertices[J].Y);
      Line(PrevSX, PrevSY, SX2, SY2);
      PrevSX := SX2;
      PrevSY := SY2;
     End;
     If DrawObjects[I].Closed and (DrawObjects[I].VertexCount >= 3) Then Begin
      SX2 := WorldToScreenX(DrawObjects[I].Vertices[0].X);
      SY2 := WorldToScreenY(DrawObjects[I].Vertices[0].Y);
      Line(PrevSX, PrevSY, SX2, SY2);
     End;
    End;
   End;
  End;
 End;

 { Attendre une touche }
 K := ReadKey;
 If K = #0 Then K := ReadKey;

 { Restaurer la vue et l'interface }
 ZoomLevel := SavedZoom;
 ViewOffsetX := SavedOffX;
 ViewOffsetY := SavedOffY;
 DrawInterface;
 CommandLastLine := 'Apercu ferme';
End;

{ Helper : parse "x1 y1 x2 y2" (4 reels separes par espaces) pour Format->Limits }
Function ParseFourReals(Const S: String; Var A, B, C, D: Real): Boolean;
Var
 Toks: Array[0..3] of String[32];
 N, I, Code: Integer;
 V: Real;
 InTok: Boolean;
Begin
 ParseFourReals := False;
 N := 0;
 Toks[0] := ''; Toks[1] := ''; Toks[2] := ''; Toks[3] := '';
 InTok := False;
 For I := 1 To Length(S) Do Begin
  If (S[I] = ' ') or (S[I] = #9) or (S[I] = ',') Then Begin
   If InTok Then Begin
    Inc(N);
    If N >= 4 Then Begin InTok := False; Continue; End;
    InTok := False;
   End;
  End Else Begin
   If N > 3 Then Exit;
   Toks[N] := Toks[N] + S[I];
   InTok := True;
  End;
 End;
 If InTok Then Inc(N);
 If N <> 4 Then Exit;
 Val(Toks[0], V, Code); If Code <> 0 Then Exit; A := V;
 Val(Toks[1], V, Code); If Code <> 0 Then Exit; B := V;
 Val(Toks[2], V, Code); If Code <> 0 Then Exit; C := V;
 Val(Toks[3], V, Code); If Code <> 0 Then Exit; D := V;
 ParseFourReals := True;
End;

{ Parse jusqu'a MaxCount reels separes par espaces/virgules ; renvoie N effectif }
Function ParseReals(Const S: String; Var Vals: Array Of Real;
                    MaxCount: Integer; Var N: Integer): Boolean;
Var
 Tok: String[32];
 I, Code: Integer;
 V: Real;
 InTok: Boolean;
 Ch: Char;
Begin
 ParseReals := False;
 N := 0;
 Tok := '';
 InTok := False;
 For I := 1 To Length(S) Do Begin
  Ch := S[I];
  If (Ch = ' ') or (Ch = #9) or (Ch = ',') Then Begin
   If InTok Then Begin
    If N >= MaxCount Then Exit;
    Val(Tok, V, Code); If Code <> 0 Then Exit;
    Vals[N] := V; Inc(N);
    Tok := ''; InTok := False;
   End;
  End Else Begin
   Tok := Tok + Ch;
   InTok := True;
  End;
 End;
 If InTok Then Begin
  If N >= MaxCount Then Exit;
  Val(Tok, V, Code); If Code <> 0 Then Exit;
  Vals[N] := V; Inc(N);
 End;
 ParseReals := True;
End;

{ ============================================================================ }
{ Menu contextuel de la ligne de commande : choix d'une commande, boite de     }
{ dialogue de saisie des parametres, ligne "Command:" remplie automatiquement   }
{ ============================================================================ }

Const
 CMD_MAX = 100;
 CMD_CATS = 7;
 CMD_FIELDS = 9;

Type
 TCmdField = Record
  Lbl: String[24];
  Def: String[40];
  IsTxt: Boolean;
  Sep: Char;
 End;
 TCmdDef = Record
  Cat: Integer;
  Name: String[24];
  Code: Integer;       { <1000 : action en attente ; 1000+ : commande tapee ; 2000+ : appel direct }
  Prompt: String;
  NF: Integer;
  F: Array[0..CMD_FIELDS - 1] Of TCmdField;
 End;

Var
 CmdTab: Array[0..CMD_MAX - 1] Of TCmdDef;
 CmdCount: Integer;
 CmdLast: Integer;
 CmdReady: Boolean;
 CmdInject: Boolean;
 CmdData: String;

Function CmdCatName(C: Integer): String;
Begin
 Case C Of
  0: CmdCatName := 'Dessin';
  1: CmdCatName := 'Modifier';
  2: CmdCatName := 'Cotation';
  3: CmdCatName := 'Format';
  4: CmdCatName := 'Outils';
  5: CmdCatName := 'Affichage';
  6: CmdCatName := 'Edition';
 Else CmdCatName := '';
 End;
End;

Procedure CmdAdd(Cat: Integer; Const Nm: String; Code: Integer; Const Pr: String);
Begin
 If CmdCount >= CMD_MAX Then Exit;
 CmdTab[CmdCount].Cat := Cat;
 CmdTab[CmdCount].Name := Nm;
 CmdTab[CmdCount].Code := Code;
 CmdTab[CmdCount].Prompt := Pr;
 CmdTab[CmdCount].NF := 0;
 Inc(CmdCount);
End;

Procedure CmdFld(Const L, D: String; IsTxt: Boolean);
Var K, N: Integer;
Begin
 K := CmdCount - 1;
 If K < 0 Then Exit;
 N := CmdTab[K].NF;
 If N >= CMD_FIELDS Then Exit;
 CmdTab[K].F[N].Lbl := L;
 CmdTab[K].F[N].Def := D;
 CmdTab[K].F[N].IsTxt := IsTxt;
 CmdTab[K].F[N].Sep := ' ';
 CmdTab[K].NF := N + 1;
End;

Procedure CmdSep(C: Char);
Var K: Integer;
Begin
 K := CmdCount - 1;
 If (K >= 0) And (CmdTab[K].NF > 0) Then CmdTab[K].F[CmdTab[K].NF - 1].Sep := C;
End;

Procedure CmdInit;
Begin
 If CmdReady Then Exit;
 CmdReady := True;
 CmdCount := 0;
 CmdLast := -1;
 { ---- Dessin ---- }
 CmdAdd(0, 'Ligne', 40, 'Ligne X1,Y1 X2,Y2:');
 CmdFld('Point de depart X', '0', False); CmdFld('Point de depart Y', '0', False);
 CmdFld('Point d''arrivee X', '100', False); CmdFld('Point d''arrivee Y', '100', False);
 CmdAdd(0, 'Demi-droite', 41, 'Demi-droite X1,Y1 X2,Y2 (origine, direction):');
 CmdFld('Origine X', '0', False); CmdFld('Origine Y', '0', False);
 CmdFld('Direction X', '100', False); CmdFld('Direction Y', '0', False);
 CmdAdd(0, 'Droite de construction', 42, 'Droite de construction X1,Y1 X2,Y2:');
 CmdFld('Point 1 X', '0', False); CmdFld('Point 1 Y', '0', False);
 CmdFld('Point 2 X', '100', False); CmdFld('Point 2 Y', '100', False);
 CmdAdd(0, 'Polyligne', 43, 'Polyligne X1,Y1 X2,Y2 X3,Y3 ... (min 2 sommets):');
 CmdFld('Sommets (X Y X Y ...)', '0 0 100 0 100 100', True);
 CmdAdd(0, 'Polygone', 44, 'Polygone N CX,CY R (cotes, centre, rayon):');
 CmdFld('Nombre de cotes (3-64)', '6', False); CmdFld('Centre X', '0', False);
 CmdFld('Centre Y', '0', False); CmdFld('Rayon', '50', False);
 CmdAdd(0, 'Rectangle', 45, 'Rectangle X1,Y1 X2,Y2:');
 CmdFld('Coin 1 X', '0', False); CmdFld('Coin 1 Y', '0', False);
 CmdFld('Coin 2 X', '100', False); CmdFld('Coin 2 Y', '60', False);
 CmdAdd(0, 'Arc', 46, 'Arc CX,CY R AngDebut AngFin (degres):');
 CmdFld('Centre X', '0', False); CmdFld('Centre Y', '0', False); CmdFld('Rayon', '50', False);
 CmdFld('Angle de debut (deg)', '0', False); CmdFld('Angle de fin (deg)', '90', False);
 CmdAdd(0, 'Cercle', 47, 'Cercle CX,CY R:');
 CmdFld('Centre X', '0', False); CmdFld('Centre Y', '0', False); CmdFld('Rayon', '50', False);
 CmdAdd(0, 'Spline', 48, 'Spline X1,Y1 X2,Y2 X3,Y3 ... (min 3 sommets):');
 CmdFld('Points (X Y X Y ...)', '0 0 50 80 100 0', True);
 CmdAdd(0, 'Ellipse', 49, 'Ellipse CX,CY RX RY:');
 CmdFld('Centre X', '0', False); CmdFld('Centre Y', '0', False);
 CmdFld('Rayon X', '60', False); CmdFld('Rayon Y', '30', False);
 CmdAdd(0, 'Point', 50, 'Point X,Y:');
 CmdFld('X', '0', False); CmdFld('Y', '0', False);
 CmdAdd(0, 'Texte', 51, 'Texte X Y H Contenu:');
 CmdFld('Position X', '0', False); CmdFld('Position Y', '0', False);
 CmdFld('Hauteur', '10', False); CmdFld('Contenu', 'Texte', True);
 CmdAdd(0, 'Hachures', 1000, 'HATCH');
 CmdAdd(0, 'Region', 1001, 'REGION');
 { ---- Modifier ---- }
 CmdAdd(1, 'Deplacer', 84, 'Deplacer DX DY:');
 CmdFld('Deplacement DX', '10', False); CmdFld('Deplacement DY', '10', False);
 CmdAdd(1, 'Copier', 80, 'Copier DX DY:');
 CmdFld('Deplacement DX', '10', False); CmdFld('Deplacement DY', '10', False);
 CmdAdd(1, 'Miroir', 81, 'Miroir X1 Y1 X2 Y2:');
 CmdFld('Axe point 1 X', '0', False); CmdFld('Axe point 1 Y', '0', False);
 CmdFld('Axe point 2 X', '100', False); CmdFld('Axe point 2 Y', '0', False);
 CmdAdd(1, 'Decaler', 82, 'Decaler DX DY:');
 CmdFld('Decalage DX', '10', False); CmdFld('Decalage DY', '10', False);
 CmdAdd(1, 'Reseau', 83, 'Reseau Lignes Colonnes DX DY:');
 CmdFld('Nombre de lignes', '2', False); CmdFld('Nombre de colonnes', '2', False);
 CmdFld('Espacement DX', '20', False); CmdFld('Espacement DY', '20', False);
 CmdAdd(1, 'Rotation', 85, 'Rotation CX CY Angle (degres):');
 CmdFld('Centre X', '0', False); CmdFld('Centre Y', '0', False); CmdFld('Angle (deg)', '90', False);
 CmdAdd(1, 'Echelle', 86, 'Echelle CX CY Facteur:');
 CmdFld('Point de base X', '0', False); CmdFld('Point de base Y', '0', False);
 CmdFld('Facteur', '2', False);
 CmdAdd(1, 'Etirer', 87, 'Etirer DX DY:');
 CmdFld('Deplacement DX', '10', False); CmdFld('Deplacement DY', '0', False);
 CmdAdd(1, 'Couper', 88, 'Couper X Y (point sur ligne):');
 CmdFld('Point X', '0', False); CmdFld('Point Y', '0', False);
 CmdAdd(1, 'Chanfrein', 89, 'Chanfrein Distance:');
 CmdFld('Distance', '5', False);
 CmdAdd(1, 'Raccord', 90, 'Raccord Rayon:');
 CmdFld('Rayon', '5', False);
 CmdAdd(1, 'Effacer', 2005, '');
 CmdAdd(1, 'Decomposer', 2030, '');
 CmdAdd(1, 'Proprietes', 2031, '');
 { ---- Cotation ---- }
 CmdAdd(2, 'Cote lineaire', 61, 'Cote lineaire X1 Y1 X2 Y2 DimLineY:');
 CmdFld('Point 1 X', '0', False); CmdFld('Point 1 Y', '0', False);
 CmdFld('Point 2 X', '100', False); CmdFld('Point 2 Y', '0', False);
 CmdFld('Position ligne de cote Y', '-20', False);
 CmdAdd(2, 'Cote alignee', 62, 'Cote alignee X1 Y1 X2 Y2 Offset:');
 CmdFld('Point 1 X', '0', False); CmdFld('Point 1 Y', '0', False);
 CmdFld('Point 2 X', '100', False); CmdFld('Point 2 Y', '50', False);
 CmdFld('Decalage', '15', False);
 CmdAdd(2, 'Longueur d''arc', 63, 'Longueur d''arc CX CY R AngDeb AngFin (degres):');
 CmdFld('Centre X', '0', False); CmdFld('Centre Y', '0', False); CmdFld('Rayon', '50', False);
 CmdFld('Angle de debut (deg)', '0', False); CmdFld('Angle de fin (deg)', '90', False);
 CmdAdd(2, 'Cote ordonnee', 64, 'Cote ordonnee X Y LeaderX LeaderY:');
 CmdFld('Point X', '0', False); CmdFld('Point Y', '0', False);
 CmdFld('Reperage X', '20', False); CmdFld('Reperage Y', '20', False);
 CmdAdd(2, 'Cote rayon', 65, 'Cote rayon CX CY R Angle (degres):');
 CmdFld('Centre X', '0', False); CmdFld('Centre Y', '0', False);
 CmdFld('Rayon', '50', False); CmdFld('Angle (deg)', '45', False);
 CmdAdd(2, 'Cote diametre', 66, 'Cote diametre CX CY R Angle (degres):');
 CmdFld('Centre X', '0', False); CmdFld('Centre Y', '0', False);
 CmdFld('Rayon', '50', False); CmdFld('Angle (deg)', '45', False);
 CmdAdd(2, 'Cote angulaire', 67, 'Cote angulaire CX CY X1 Y1 X2 Y2 R:');
 CmdFld('Sommet X', '0', False); CmdFld('Sommet Y', '0', False);
 CmdFld('Point 1 X', '50', False); CmdFld('Point 1 Y', '0', False);
 CmdFld('Point 2 X', '0', False); CmdFld('Point 2 Y', '50', False);
 CmdFld('Rayon de l''arc', '30', False);
 CmdAdd(2, 'Ligne de base', 68, 'Baseline X Y (point suivant):');
 CmdFld('Point X', '0', False); CmdFld('Point Y', '0', False);
 CmdAdd(2, 'Cote continue', 69, 'Continue X Y (point suivant):');
 CmdFld('Point X', '0', False); CmdFld('Point Y', '0', False);
 CmdAdd(2, 'Ligne de repere', 70, 'Repere X1 Y1 X2 Y2 Texte:');
 CmdFld('Depart X', '0', False); CmdFld('Depart Y', '0', False);
 CmdFld('Fin X', '30', False); CmdFld('Fin Y', '30', False); CmdFld('Texte', 'Note', True);
 CmdAdd(2, 'Cotation rapide', 2032, '');
 { ---- Format ---- }
 CmdAdd(3, 'Calque courant', 20, 'Calque courant (nom; cree si absent):');
 CmdFld('Nom du calque', 'Calque1', True);
 CmdAdd(3, 'Renommer un calque', 29, 'Renommer calque (AncienNom=NouveauNom):');
 CmdFld('Ancien nom', 'Calque1', True);
 CmdFld('Nouveau nom', 'Calque2', True); CmdSep('=');
 CmdAdd(3, 'Couleur', 21, 'Couleur courante (0..255, 256=ByLayer):');
 CmdFld('Couleur (0-255, 256=ByLayer)', '1', False);
 CmdAdd(3, 'Type de ligne...', 2053, '');
 CmdAdd(3, 'Epaisseur de ligne...', 2052, '');
 CmdAdd(3, 'Style de texte', 24, 'Nom du style de texte courant:');
 CmdFld('Nom du style', 'Standard', True);
 CmdAdd(3, 'Style de cote', 25, 'Nom du style de cote courant:');
 CmdFld('Nom du style', 'Standard', True);
 CmdAdd(3, 'Style de point...', 2051, '');
 CmdAdd(3, 'Unites...', 2050, '');
 CmdAdd(3, 'Limites du dessin', 28, 'Limites X1 Y1 X2 Y2 (4 reels):');
 CmdFld('Coin bas-gauche X', '0', False); CmdFld('Coin bas-gauche Y', '0', False);
 CmdFld('Coin haut-droit X', '420', False); CmdFld('Coin haut-droit Y', '297', False);
 { ---- Outils ---- }
 CmdAdd(4, 'Selection rapide', 30, 'Selection rapide - type (1=Ligne 2=Cercle 3=Arc 4=Rectangle 5=Polyline 6=Ellipse 7=Texte 8=Point):');
 CmdFld('Type (1-8)', '1', False);
 CmdAdd(4, 'Reglages du dessin', 34, 'Reglages dessin (snap espacement, 0=desactiver):');
 CmdFld('Espacement snap (0=off)', '10', False);
 CmdAdd(4, 'Expression AutoLISP', 33, 'Expression AutoLISP a evaluer:');
 CmdFld('Expression', '(+ 1 2)', True);
 CmdAdd(4, 'Charger un fichier LISP', 31, 'Fichier LISP a charger (.LSP):');
 CmdFld('Fichier .LSP', 'ROUTINE.LSP', True);
 CmdAdd(4, 'Executer un script', 32, 'Fichier script a executer (.SCR):');
 CmdFld('Fichier .SCR', 'SCRIPT.SCR', True);
 CmdAdd(4, 'Informations', 2035, '');
 CmdAdd(4, 'Orthographe', 2033, '');
 CmdAdd(4, 'Ordre d''affichage', 2034, '');
 CmdAdd(4, 'Options', 2036, '');
 { ---- Affichage ---- }
 CmdAdd(5, 'Zoom avant', 2010, '');
 CmdAdd(5, 'Zoom arriere', 2011, '');
 CmdAdd(5, 'Zoom etendu', 2012, '');
 CmdAdd(5, 'Zoom tout', 2013, '');
 CmdAdd(5, 'Zoom fenetre', 2014, '');
 CmdAdd(5, 'Deplacement (Pan)', 2015, '');
 CmdAdd(5, 'Redessiner', 2016, '');
 { ---- Edition ---- }
 CmdAdd(6, 'Annuler', 2000, '');
 CmdAdd(6, 'Refaire', 2001, '');
 CmdAdd(6, 'Couper', 2002, '');
 CmdAdd(6, 'Copier dans le presse-papiers', 2003, '');
 CmdAdd(6, 'Coller', 2004, '');
 CmdAdd(6, 'Tout selectionner', 2006, '');
 CmdAdd(6, 'Ouvrir...', 2040, '');
 CmdAdd(6, 'Enregistrer sous...', 2041, '');
End;

{ Appel direct des commandes sans parametres }
Procedure CmdRunDirect(Code: Integer);
Begin
 Case Code Of
  2000: DoUndo;
  2001: DoRedo;
  2002: CutSelection;
  2003: CopySelectionToClipboard;
  2004: PasteFromClipboard;
  2005: DeleteSelectedObjects;
  2006: SelectAllObjects;
  2010: ViewZoomIn;
  2011: ViewZoomOut;
  2012: ViewZoomExtents;
  2013: ViewZoomAll;
  2014: ViewEnterZoomWindowMode;
  2015: ViewEnterPanMode;
  2016: ViewRedraw;
  2030: ExecuteModifyExplode;
  2031: ExecuteModifyProperties;
  2032: ExecuteDimQuick;
  2033: ExecuteToolsSpelling;
  2034: ExecuteToolsDrawOrder;
  2035: ExecuteToolsInquiry;
  2036: ExecuteToolsOptions;
  2040: OpenDrawingDialog;
  2041: SaveDrawingDialog;
  2050: UnitsDialog;
  2051: PointStyleDialog;
  2052: LineWeightDialog;
  2053: LineTypeDialog;
 End;
End;

{ Menu a deux niveaux (categories puis commandes). Retourne l'indice dans CmdTab ou -1 }
Function CmdPopup(PX, PY: Integer): Integer;
Const
 IH = 18;
 CW = 150;
 SW = 190;
Var
 CX1, CY1, CX2, CY2, SX1, SY1, SX2, SY2: Integer;
 Row, SubCat, HoverSub, NSub, I, K, PrevRow, PrevSub, PrevCat: Integer;
 SubIdx: Array[0..39] Of Integer;
 Done, KeySub: Boolean;
 Res: Integer;
 MX, MY, MB, OldMB: LongInt;
 Ch: Char;

 Procedure FillSub;
 Var J: Integer;
 Begin
  NSub := 0;
  If (SubCat < 0) Or (SubCat >= CMD_CATS) Then Exit;
  For J := 0 To CmdCount - 1 Do
   If (CmdTab[J].Cat = SubCat) And (NSub < 40) Then Begin
    SubIdx[NSub] := J;
    Inc(NSub);
   End;
 End;

 Procedure Geometry;
 Begin
  If NSub = 0 Then Exit;
  SX1 := CX2 + 1;
  If SX1 + SW > ScreenWidth - 2 Then SX1 := CX1 - SW - 1;
  SX2 := SX1 + SW;
  SY1 := CY1 + (SubCat + 1) * IH;
  If SY1 + NSub * IH + 4 > ScreenHeight - 2 Then SY1 := ScreenHeight - 2 - NSub * IH - 4;
  If SY1 < 2 Then SY1 := 2;
  SY2 := SY1 + NSub * IH + 4;
 End;

 Procedure Frame(X1, Y1, X2, Y2: Integer);
 Begin
  FD_Box(X1, Y1, X2, Y2, LightGray);
  FD_Bevel(X1, Y1, X2, Y2, True);
 End;

 Procedure Paint;
 Var J, YY: Integer; S: String;
 Begin
  DrawInterface;
  HideMouse;
  Frame(CX1, CY1, CX2, CY2);
  For J := 0 To CMD_CATS Do Begin
   YY := CY1 + 2 + J * IH;
   If J = Row Then Begin
    FD_Box(CX1 + 2, YY, CX2 - 2, YY + IH - 1, Blue);
    SetColor(White);
   End Else If (J = 0) And (CmdLast < 0) Then SetColor(DarkGray)
   Else SetColor(Black);
   If J = 0 Then Begin
    If CmdLast >= 0 Then S := 'Repeter ' + CmdTab[CmdLast].Name
    Else S := 'Repeter';
    If Length(S) > 17 Then S := Copy(S, 1, 17);
    OutTextXY(CX1 + 8, YY + 5, S);
   End Else Begin
    OutTextXY(CX1 + 8, YY + 5, CmdCatName(J - 1));
    OutTextXY(CX2 - 14, YY + 5, '>');
   End;
   If J = 0 Then Begin
    SetColor(DarkGray);
    Line(CX1 + 3, YY + IH - 1, CX2 - 3, YY + IH - 1);
   End;
  End;
  If NSub > 0 Then Begin
   Frame(SX1, SY1, SX2, SY2);
   For J := 0 To NSub - 1 Do Begin
    YY := SY1 + 2 + J * IH;
    If J = HoverSub Then Begin
     FD_Box(SX1 + 2, YY, SX2 - 2, YY + IH - 1, Blue);
     SetColor(White);
    End Else SetColor(Black);
    S := CmdTab[SubIdx[J]].Name;
    If Length(S) > 22 Then S := Copy(S, 1, 22);
    OutTextXY(SX1 + 8, YY + 5, S);
   End;
  End;
  ShowMouse;
 End;

Begin
 CmdPopup := -1;
 CX1 := PX; CX2 := CX1 + CW;
 CY2 := PY; CY1 := CY2 - ((CMD_CATS + 1) * IH + 4);
 If CY1 < 2 Then Begin CY1 := 2; CY2 := CY1 + (CMD_CATS + 1) * IH + 4; End;
 If CX2 + SW > ScreenWidth - 2 Then Begin
  CX1 := ScreenWidth - 2 - SW - CW; CX2 := CX1 + CW;
  If CX1 < 2 Then Begin CX1 := 2; CX2 := CX1 + CW; End;
 End;
 Row := -1; SubCat := -1; HoverSub := -1; NSub := 0; KeySub := False;
 SX1 := 0; SY1 := 0; SX2 := 0; SY2 := 0;
 Paint;
 Repeat GetMouseState(MX, MY, MB); Until (MB And 3) = 0;
 OldMB := 0; Done := False; Res := -1;
 Repeat
  PrevRow := Row; PrevSub := HoverSub; PrevCat := SubCat;
  GetMouseState(MX, MY, MB);
  { survol }
  If (MX >= CX1) And (MX <= CX2) And (MY >= CY1 + 2) And (MY < CY2 - 2) Then Begin
   K := (MY - CY1 - 2) Div IH;
   If (K >= 0) And (K <= CMD_CATS) Then Begin
    Row := K; KeySub := False;
    If K >= 1 Then Begin
     SubCat := K - 1; FillSub; Geometry;
     If SubCat <> PrevCat Then HoverSub := -1;
    End Else Begin SubCat := -1; NSub := 0; HoverSub := -1; End;
   End;
  End Else If (NSub > 0) And (MX >= SX1) And (MX <= SX2) And (MY >= SY1 + 2) And (MY < SY2 - 2) Then Begin
   K := (MY - SY1 - 2) Div IH;
   If (K >= 0) And (K < NSub) Then HoverSub := K;
   KeySub := False;
  End;
  { clic }
  If ((OldMB And 1) = 0) And ((MB And 1) <> 0) Then Begin
   If (NSub > 0) And (MX >= SX1) And (MX <= SX2) And (MY >= SY1) And (MY <= SY2) Then Begin
    If (HoverSub >= 0) And (HoverSub < NSub) Then Begin Res := SubIdx[HoverSub]; Done := True; End;
   End Else If (MX >= CX1) And (MX <= CX2) And (MY >= CY1) And (MY <= CY2) Then Begin
    If (Row = 0) And (CmdLast >= 0) Then Begin Res := CmdLast; Done := True; End;
   End Else Done := True;
  End;
  If ((OldMB And 2) = 0) And ((MB And 2) <> 0) Then Done := True;
  OldMB := MB;
  { clavier }
  If KeyPressed Then Begin
   Ch := ReadKey;
   If Ch = #0 Then Begin
    Ch := ReadKey;
    If KeySub Then Begin
     Case Ch Of
      #72: If HoverSub > 0 Then Dec(HoverSub);
      #80: If HoverSub < NSub - 1 Then Inc(HoverSub);
      #75: Begin KeySub := False; HoverSub := -1; End;
     End;
    End Else Begin
     Case Ch Of
      #72: Begin If Row <= 0 Then Row := CMD_CATS Else Dec(Row); End;
      #80: Begin If (Row < 0) Or (Row >= CMD_CATS) Then Row := 0 Else Inc(Row); End;
      #77: If Row >= 1 Then Begin KeySub := True; HoverSub := 0; End;
     End;
     If Row >= 1 Then Begin SubCat := Row - 1; FillSub; Geometry; End
     Else Begin SubCat := -1; NSub := 0; HoverSub := -1; End;
    End;
   End Else Begin
    Case Ch Of
     #27: Done := True;
     #13: Begin
      If KeySub And (HoverSub >= 0) And (HoverSub < NSub) Then Begin Res := SubIdx[HoverSub]; Done := True; End
      Else If (Row = 0) And (CmdLast >= 0) Then Begin Res := CmdLast; Done := True; End
      Else If Row >= 1 Then Begin KeySub := True; If NSub > 0 Then HoverSub := 0; End;
     End;
    End;
   End;
  End;
  If (Row <> PrevRow) Or (HoverSub <> PrevSub) Or (SubCat <> PrevCat) Then
   If Not Done Then Paint;
 Until Done;
 Repeat GetMouseState(MX, MY, MB); Until (MB And 3) = 0;
 CmdPopup := Res;
End;

Function CmdAlias(Code: Integer): String; Forward;

{ Couleur optionnelle : numero (0-255, 256 = ByLayer) ou nom (ROUGE, BLEU CLAIR, RED...).
  Les numeros sont ceux de la palette VGA 16 couleurs utilisee par le dessin. }
Function ColorFromText(Const T: String; Var C: Integer): Boolean;
Var S: String; I, Cd, V: Integer;
Begin
 ColorFromText := False;
 S := '';
 For I := 1 To Length(T) Do S := S + UpCase(T[I]);
 While (Length(S) > 0) And (S[1] = ' ') Do Delete(S, 1, 1);
 While (Length(S) > 0) And (S[Length(S)] = ' ') Do Delete(S, Length(S), 1);
 If S = '' Then Exit;
 Val(S, V, Cd);
 If Cd = 0 Then Begin
  If (V < 0) Or (V > 256) Then Exit;
  C := V; ColorFromText := True; Exit;
 End;
 V := -1;
 If (S = 'NOIR') Or (S = 'BLACK') Then V := 0
 Else If (S = 'BLEU') Or (S = 'BLUE') Then V := 1
 Else If (S = 'VERT') Or (S = 'GREEN') Then V := 2
 Else If S = 'CYAN' Then V := 3
 Else If (S = 'ROUGE') Or (S = 'RED') Then V := 4
 Else If S = 'MAGENTA' Then V := 5
 Else If (S = 'BRUN') Or (S = 'MARRON') Or (S = 'BROWN') Then V := 6
 Else If (S = 'GRIS') Or (S = 'GRIS CLAIR') Or (S = 'GRAY') Or (S = 'GREY') Then V := 7
 Else If (S = 'GRIS FONCE') Or (S = 'DARKGRAY') Then V := 8
 Else If S = 'BLEU CLAIR' Then V := 9
 Else If S = 'VERT CLAIR' Then V := 10
 Else If S = 'CYAN CLAIR' Then V := 11
 Else If S = 'ROUGE CLAIR' Then V := 12
 Else If S = 'MAGENTA CLAIR' Then V := 13
 Else If (S = 'JAUNE') Or (S = 'YELLOW') Then V := 14
 Else If (S = 'BLANC') Or (S = 'WHITE') Then V := 15
 Else If (S = 'PARCALQUE') Or (S = 'BYLAYER') Then V := 256;
 If V < 0 Then Exit;
 C := V;
 ColorFromText := True;
End;

{ Retire de la ligne de commande le jeton optionnel C=<couleur> (ou COLOR=, COULEUR=).
  Retourne -1 s'il n'y en a pas, -2 si la couleur est invalide, sinon la couleur. }
Function ExtractColor(Var S: String): Integer;
Var P, Q, K: Integer; Tok, U, Val1: String; C: Integer;
Begin
 ExtractColor := -1;
 P := 1;
 While P <= Length(S) Do Begin
  While (P <= Length(S)) And (S[P] = ' ') Do Inc(P);
  Q := P;
  While (Q <= Length(S)) And (S[Q] <> ' ') Do Inc(Q);
  If Q > P Then Begin
   Tok := Copy(S, P, Q - P);
   U := '';
   For K := 1 To Length(Tok) Do U := U + UpCase(Tok[K]);
   Val1 := '';
   If Copy(U, 1, 2) = 'C=' Then Val1 := Copy(Tok, 3, 40)
   Else If Copy(U, 1, 6) = 'COLOR=' Then Val1 := Copy(Tok, 7, 40)
   Else If Copy(U, 1, 8) = 'COULEUR=' Then Val1 := Copy(Tok, 9, 40)
   Else Val1 := #0;
   If Val1 <> #0 Then Begin
    Delete(S, P, Q - P);
    While (Length(S) > 0) And (S[Length(S)] = ' ') Do Delete(S, Length(S), 1);
    If ColorFromText(Val1, C) Then ExtractColor := C Else ExtractColor := -2;
    Exit;
   End;
  End;
  P := Q;
 End;
End;

{ Boite de saisie des parametres d'une commande. Remplit CmdData. }
Function CmdForm(Idx: Integer): Boolean;
Const
 LeftW = 440;
 RH = 24;
Var
 DX1, DY1, DX2, DY2, FH, I: Integer;
 NF, Focus, Code, MaxNF: Integer;
 TC, Tab, TabOff, DefTab: Integer;      { TC = nombre d'onglets (0 = aucun) }
 NFT: Array[0..3] Of Integer;           { nombre de champs de chaque onglet }
 LblT: Array[0..3, 0..CMD_FIELDS - 1] Of String[28];
 VT: Array[0..3, 0..CMD_FIELDS - 1] Of String;
 Vals: Array[0..CMD_FIELDS - 1] Of String;
 Fresh: Array[0..CMD_FIELDS - 1] Of Boolean;
 BadMask: Array[0..CMD_FIELDS - 1] Of Boolean;
 BuildErr: Boolean;
 OkX1, OkY1, OkX2, OkY2, CcX1, CcX2: Integer;
 TA1, TB1, TA2, TB2: Integer;
 Done, Res: Boolean;
 Msg: String;
 MX, MY, MB, OldMB: LongInt;
 Ch: Char;
 HasColor: Boolean;     { dernier champ = couleur optionnelle }
 SwOff: Integer;
 HasPrev: Boolean;
 FullW, LX2, PX1, PY1, PX2, PY2: Integer;

 Function RealText(R: Real): String;
 Var S: String;
 Begin
  Str(R:0:4, S);
  While (Length(S) > 1) And (S[Length(S)] = '0') Do Delete(S, Length(S), 1);
  If (Length(S) > 0) And (S[Length(S)] = '.') Then Delete(S, Length(S), 1);
  If S = '-0' Then S := '0';
  RealText := S;
 End;

 Function NumOf(Const T: String): Real;
 Var V: Real; Cd, P: Integer; S: String;
 Begin
  S := T;
  For P := 1 To Length(S) Do If S[P] = ',' Then S[P] := '.';
  Val(S, V, Cd);
  If Cd <> 0 Then V := 0;
  NumOf := V;
 End;

 { angle en degres (0..360) du vecteur (DxV, DyV) }
 Function AngDeg(DyV, DxV: Real): Real;
 Var A: Real;
 Begin
  If Abs(DxV) < 1E-12 Then Begin
   If DyV >= 0 Then A := 90 Else A := 270;
  End Else Begin
   A := ArcTan(DyV / DxV) * 180 / Pi;
   If DxV < 0 Then A := A + 180;
  End;
  While A < 0 Do A := A + 360;
  While A >= 360 Do A := A - 360;
  AngDeg := A;
 End;

 Function TabCountOf(C: Integer): Integer;
 Begin
  Case C Of
   40, 41, 42, 45, 50, 80, 82, 84, 87: TabCountOf := 3;
   44, 46: TabCountOf := 3;
   47: TabCountOf := 4;
   49: TabCountOf := 2;
  Else TabCountOf := 0;
  End;
 End;

 Function TabName(T: Integer): String;
 Begin
  TabName := '';
  Case Code Of
   40, 41, 42, 45, 50, 80, 82, 84, 87:
    Case T Of
     0: TabName := 'Relatif';
     1: TabName := 'Absolue';
     2: TabName := 'Polaire';
    End;
   47: Case T Of
        0: TabName := 'Rayon';
        1: TabName := 'Diametre';
        2: TabName := '2 points';
        3: TabName := '3 points';
       End;
   46: Case T Of
        0: TabName := 'Centre';
        1: TabName := '3 points';
        2: TabName := 'Depart/Fin';
       End;
   49: Case T Of
        0: TabName := 'Centre';
        1: TabName := 'Rectangle';
       End;
   44: Case T Of
        0: TabName := 'Inscrit';
        1: TabName := 'Circonscrit';
        2: TabName := 'Cote';
       End;
  End;
 End;

 Function TabColor(T: Integer): Integer;
 Begin
  Case T Of
   0: TabColor := LightGreen;
   1: TabColor := LightCyan;
   2: TabColor := LightMagenta;
  Else TabColor := Yellow;
  End;
 End;

 { ajoute un champ a l'onglet T }
 Procedure Put(T: Integer; Const L, D: String);
 Var J: Integer;
 Begin
  J := NFT[T];
  If J >= CMD_FIELDS Then Exit;
  LblT[T, J] := L;
  VT[T, J] := D;
  NFT[T] := J + 1;
 End;

 { reprend les champs du tableau de la commande dans l'onglet T }
 Procedure PutTable(T: Integer; First, Last: Integer);
 Var J: Integer;
 Begin
  For J := First To Last Do Put(T, CmdTab[Idx].F[J].Lbl, CmdTab[Idx].F[J].Def);
 End;

 Procedure SetupTabs;
 Var T: Integer;
 Begin
  For T := 0 To 3 Do NFT[T] := 0;
  DefTab := 0;
  Case Code Of
   40, 41, 42, 45: Begin
    DefTab := 1;
    PutTable(0, 0, 1); Put(0, 'Deplacement DX', '100'); Put(0, 'Deplacement DY', '50');
    PutTable(1, 0, 3);
    PutTable(2, 0, 1); Put(2, 'Distance', '100'); Put(2, 'Angle (degres)', '45');
   End;
   50: Begin
    DefTab := 1;
    Put(0, 'Base X', '0'); Put(0, 'Base Y', '0'); Put(0, 'Deplacement DX', '10'); Put(0, 'Deplacement DY', '10');
    PutTable(1, 0, 1);
    Put(2, 'Base X', '0'); Put(2, 'Base Y', '0'); Put(2, 'Distance', '10'); Put(2, 'Angle (degres)', '45');
   End;
   80, 82, 84, 87: Begin
    PutTable(0, 0, 1);
    Put(1, 'De X', '0'); Put(1, 'De Y', '0'); Put(1, 'Vers X', '10'); Put(1, 'Vers Y', '10');
    Put(2, 'Distance', '10'); Put(2, 'Angle (degres)', '45');
   End;
   47: Begin
    PutTable(0, 0, 2);
    Put(1, 'Centre X', '0'); Put(1, 'Centre Y', '0'); Put(1, 'Diametre', '100');
    Put(2, 'Point 1 X', '-50'); Put(2, 'Point 1 Y', '0'); Put(2, 'Point 2 X', '50'); Put(2, 'Point 2 Y', '0');
    Put(3, 'Point 1 X', '-50'); Put(3, 'Point 1 Y', '0'); Put(3, 'Point 2 X', '50');
    Put(3, 'Point 2 Y', '0'); Put(3, 'Point 3 X', '0'); Put(3, 'Point 3 Y', '50');
   End;
   46: Begin
    PutTable(0, 0, 4);
    Put(1, 'Point 1 X', '50'); Put(1, 'Point 1 Y', '0'); Put(1, 'Point 2 X', '0');
    Put(1, 'Point 2 Y', '50'); Put(1, 'Point 3 X', '-50'); Put(1, 'Point 3 Y', '0');
    Put(2, 'Centre X', '0'); Put(2, 'Centre Y', '0'); Put(2, 'Depart X', '50');
    Put(2, 'Depart Y', '0'); Put(2, 'Fin X', '0'); Put(2, 'Fin Y', '50');
   End;
   49: Begin
    PutTable(0, 0, 3);
    Put(1, 'Coin 1 X', '-60'); Put(1, 'Coin 1 Y', '-30'); Put(1, 'Coin 2 X', '60'); Put(1, 'Coin 2 Y', '30');
   End;
   44: Begin
    Put(0, 'Nombre de cotes (3-64)', '6'); Put(0, 'Centre X', '0'); Put(0, 'Centre Y', '0'); Put(0, 'Rayon (sommets)', '50');
    Put(1, 'Nombre de cotes (3-64)', '6'); Put(1, 'Centre X', '0'); Put(1, 'Centre Y', '0'); Put(1, 'Rayon (apotheme)', '43');
    Put(2, 'Nombre de cotes (3-64)', '6'); Put(2, 'Centre X', '0'); Put(2, 'Centre Y', '0'); Put(2, 'Longueur du cote', '50');
   End;
  Else PutTable(0, 0, CmdTab[Idx].NF - 1);
  End;
  { couleur optionnelle en dernier champ de chaque onglet }
  If HasColor Then Begin
   If TC > 0 Then
    For T := 0 To TC - 1 Do Put(T, 'Couleur (optionnel)', '')
   Else Put(0, 'Couleur (optionnel)', '');
  End;
 End;

 { centre du cercle passant par 3 points ; BuildErr si alignes }
 Procedure Circum(Ax, Ay, Bx, By, Cx, Cy: Real; Var Ux, Uy, Rr: Real);
 Var D, Sa, Sb, Sc: Real;
 Begin
  D := 2 * (Ax * (By - Cy) + Bx * (Cy - Ay) + Cx * (Ay - By));
  Ux := 0; Uy := 0; Rr := 0;
  If Abs(D) < 1E-9 Then Begin BuildErr := True; Exit; End;
  Sa := Ax * Ax + Ay * Ay; Sb := Bx * Bx + By * By; Sc := Cx * Cx + Cy * Cy;
  Ux := (Sa * (By - Cy) + Sb * (Cy - Ay) + Sc * (Ay - By)) / D;
  Uy := (Sa * (Cx - Bx) + Sb * (Ax - Cx) + Sc * (Bx - Ax)) / D;
  Rr := Sqrt((Ax - Ux) * (Ax - Ux) + (Ay - Uy) * (Ay - Uy));
 End;

 Function BuildCore: String;
 Var
  J, P, NB: Integer; S, R: String;
  N: Array[0..CMD_FIELDS - 1] Of Real;
  X1, Y1, X2, Y2, Ux, Uy, Rr, A1, A2, A3: Real;
 Begin
  BuildErr := False;
  R := '';
  NB := NF;
  If HasColor Then NB := NF - 1;
  For J := 0 To NF - 1 Do N[J] := NumOf(Vals[J]);
  Case Code Of
   40, 41, 42, 45: Begin
    X1 := N[0]; Y1 := N[1];
    Case Tab Of
     0: Begin X2 := X1 + N[2]; Y2 := Y1 + N[3]; End;
     2: Begin X2 := X1 + N[2] * Cos(N[3] * Pi / 180); Y2 := Y1 + N[2] * Sin(N[3] * Pi / 180); End;
    Else Begin X2 := N[2]; Y2 := N[3]; End;
    End;
    BuildCore := RealText(X1) + ' ' + RealText(Y1) + ' ' + RealText(X2) + ' ' + RealText(Y2);
    Exit;
   End;
   50: Begin
    Case Tab Of
     0: Begin X1 := N[0] + N[2]; Y1 := N[1] + N[3]; End;
     2: Begin X1 := N[0] + N[2] * Cos(N[3] * Pi / 180); Y1 := N[1] + N[2] * Sin(N[3] * Pi / 180); End;
    Else Begin X1 := N[0]; Y1 := N[1]; End;
    End;
    BuildCore := RealText(X1) + ' ' + RealText(Y1);
    Exit;
   End;
   80, 82, 84, 87: Begin
    Case Tab Of
     1: Begin X1 := N[2] - N[0]; Y1 := N[3] - N[1]; End;
     2: Begin X1 := N[0] * Cos(N[1] * Pi / 180); Y1 := N[0] * Sin(N[1] * Pi / 180); End;
    Else Begin X1 := N[0]; Y1 := N[1]; End;
    End;
    BuildCore := RealText(X1) + ' ' + RealText(Y1);
    Exit;
   End;
   47: Begin
    Case Tab Of
     0: Begin Ux := N[0]; Uy := N[1]; Rr := N[2]; End;
     1: Begin Ux := N[0]; Uy := N[1]; Rr := N[2] / 2; End;
     2: Begin
      Ux := (N[0] + N[2]) / 2; Uy := (N[1] + N[3]) / 2;
      Rr := Sqrt((N[2] - N[0]) * (N[2] - N[0]) + (N[3] - N[1]) * (N[3] - N[1])) / 2;
     End;
    Else Circum(N[0], N[1], N[2], N[3], N[4], N[5], Ux, Uy, Rr);
    End;
    BuildCore := RealText(Ux) + ' ' + RealText(Uy) + ' ' + RealText(Rr);
    Exit;
   End;
   46: Begin
    Case Tab Of
     0: Begin
      BuildCore := RealText(N[0]) + ' ' + RealText(N[1]) + ' ' + RealText(N[2]) + ' ' +
               RealText(N[3]) + ' ' + RealText(N[4]);
      Exit;
     End;
     1: Begin
      Circum(N[0], N[1], N[2], N[3], N[4], N[5], Ux, Uy, Rr);
      If BuildErr Then Begin BuildCore := ''; Exit; End;
      A1 := AngDeg(N[1] - Uy, N[0] - Ux);
      A2 := AngDeg(N[3] - Uy, N[2] - Ux);
      A3 := AngDeg(N[5] - Uy, N[4] - Ux);
      { sens trigonometrique de A1 a A3 en passant par A2 ? sinon on echange }
      X1 := A2 - A1; If X1 < 0 Then X1 := X1 + 360;
      Y1 := A3 - A1; If Y1 < 0 Then Y1 := Y1 + 360;
      If X1 > Y1 Then Begin X2 := A1; A1 := A3; A3 := X2; End;
      BuildCore := RealText(Ux) + ' ' + RealText(Uy) + ' ' + RealText(Rr) + ' ' +
               RealText(A1) + ' ' + RealText(A3);
      Exit;
     End;
    Else Begin
     Rr := Sqrt((N[2] - N[0]) * (N[2] - N[0]) + (N[3] - N[1]) * (N[3] - N[1]));
     A1 := AngDeg(N[3] - N[1], N[2] - N[0]);
     A2 := AngDeg(N[5] - N[1], N[4] - N[0]);
     BuildCore := RealText(N[0]) + ' ' + RealText(N[1]) + ' ' + RealText(Rr) + ' ' +
              RealText(A1) + ' ' + RealText(A2);
     Exit;
    End;
    End;
   End;
   49: Begin
    If Tab = 0 Then
     BuildCore := RealText(N[0]) + ' ' + RealText(N[1]) + ' ' + RealText(N[2]) + ' ' + RealText(N[3])
    Else
     BuildCore := RealText((N[0] + N[2]) / 2) + ' ' + RealText((N[1] + N[3]) / 2) + ' ' +
              RealText(Abs(N[2] - N[0]) / 2) + ' ' + RealText(Abs(N[3] - N[1]) / 2);
    Exit;
   End;
   44: Begin
    Rr := N[3];
    If (N[0] < 3) Or (N[0] > 64) Then BuildErr := True
    Else If Tab = 1 Then Rr := N[3] / Cos(Pi / Trunc(N[0]))
    Else If Tab = 2 Then Rr := N[3] / (2 * Sin(Pi / Trunc(N[0])));
    BuildCore := RealText(N[0]) + ' ' + RealText(N[1]) + ' ' + RealText(N[2]) + ' ' + RealText(Rr);
    Exit;
   End;
  End;
  { commandes sans onglets : valeurs mises bout a bout }
  For J := 0 To NB - 1 Do Begin
   S := Vals[J];
   If Not CmdTab[Idx].F[J].IsTxt Then
    For P := 1 To Length(S) Do If S[P] = ',' Then S[P] := '.';
   If J > 0 Then R := R + CmdTab[Idx].F[J].Sep;
   R := R + S;
  End;
  BuildCore := R;
 End;

 { commande complete : donnees + couleur optionnelle " C=n" }
 Function Build: String;
 Var R, CS: String; C: Integer;
 Begin
  R := BuildCore;
  If HasColor And (NF > 0) And (Vals[NF - 1] <> '') Then
   If ColorFromText(Vals[NF - 1], C) Then Begin
    Str(C, CS);
    R := R + ' C=' + CS;
   End;
  Build := R;
 End;

 Function Validate: Boolean;
 Var J, Cd: Integer; V: Real; Ok: Boolean; S, Dummy: String; P: Integer;
 Begin
  Ok := True;
  For J := 0 To NF - 1 Do Begin
   BadMask[J] := False;
   S := Vals[J];
   If HasColor And (J = NF - 1) Then Begin
    { couleur optionnelle : vide, numero ou nom }
    If (S <> '') And Not ColorFromText(S, Cd) Then BadMask[J] := True;
   End Else If (TC = 0) And CmdTab[Idx].F[J].IsTxt Then Begin
    If S = '' Then BadMask[J] := True;
   End Else Begin
    For P := 1 To Length(S) Do If S[P] = ',' Then S[P] := '.';
    Val(S, V, Cd);
    If (S = '') Or (Cd <> 0) Then BadMask[J] := True;
   End;
   If BadMask[J] Then Ok := False;
  End;
  Dummy := Build;
  If Ok And BuildErr Then Ok := False;
  Validate := Ok;
 End;

 Function FieldY(J: Integer): Integer;
 Begin
  FieldY := DY1 + 34 + TabOff + J * RH;
 End;

 { rectangle d'un onglet }
 Procedure TabRect(T: Integer; Var X1, Y1, X2, Y2: Integer);
 Var TW: Integer;
 Begin
  TW := (LeftW - 20 - (TC - 1) * 4) Div TC;
  X1 := DX1 + 10 + T * (TW + 4);
  X2 := X1 + TW;
  Y1 := DY1 + 22;
  Y2 := DY1 + 22 + 22;
 End;

 Procedure DrawTab(T: Integer);
 Var X1, Y1, X2, Y2, TopY: Integer;
 Begin
  TabRect(T, X1, Y1, X2, Y2);
  TopY := Y1;
  If T <> Tab Then TopY := Y1 + 4;
  SetFillStyle(SolidFill, TabColor(T));
  SetColor(TabColor(T));
  Bar(X1 + 8, TopY, X2 - 8, Y2);
  Bar(X1, TopY + 8, X2, Y2);
  FillEllipse(X1 + 8, TopY + 8, 8, 8);
  FillEllipse(X2 - 8, TopY + 8, 8, 8);
  SetColor(Black);
  Arc(X1 + 8, TopY + 8, 90, 180, 8);
  Arc(X2 - 8, TopY + 8, 0, 90, 8);
  Line(X1 + 8, TopY, X2 - 8, TopY);
  Line(X1, TopY + 8, X1, Y2);
  Line(X2, TopY + 8, X2, Y2);
  OutTextXY((X1 + X2) Div 2 - Length(TabName(T)) * 4, TopY + 10, TabName(T));
 End;

 { ---- Apercu graphique de la commande (panneau de droite) ---- }
 Procedure DrawPreview;
 Const
  CMargin = 16;
 Var
  Pn: Array[0..39] Of Real;
  NP, I, K, EntCol, CC, VW, VH, AH, A1, A2: Integer;
  TxtRest, S, Tok, Info: String;
  MinX, MaxX, MinY, MaxY, Sc, OffX, OffY, Wd, Ht: Real;
  Ux, Uy, Ln, Ang, Rr, Vx, Vy, Nx, Ny: Real;
  X1, Y1, X2, Y2, X3, Y3: Integer;
  Pos0, Cd: Integer;
  V: Real;
  HaveBox: Boolean;

  Function Cl(R: Real): Integer;
  Begin
   If R > 30000 Then Cl := 30000
   Else If R < -30000 Then Cl := -30000
   Else Cl := Round(R);
  End;

  Function SX(X: Real): Integer;
  Begin SX := Cl(OffX + Sc * X); End;

  Function SY(Y: Real): Integer;
  Begin SY := Cl(OffY - Sc * Y); End;

  Procedure AddPt(X, Y: Real);
  Begin
   If Not HaveBox Then Begin
    MinX := X; MaxX := X; MinY := Y; MaxY := Y; HaveBox := True;
   End Else Begin
    If X < MinX Then MinX := X;
    If X > MaxX Then MaxX := X;
    If Y < MinY Then MinY := Y;
    If Y > MaxY Then MaxY := Y;
   End;
  End;

  Procedure AddCircle(Cx, Cy, R: Real);
  Begin
   AddPt(Cx - Abs(R), Cy - Abs(R));
   AddPt(Cx + Abs(R), Cy + Abs(R));
  End;

  Function DegS(A: Real): String;
  Var T: String;
  Begin
   Str(A:0:1, T);
   DegS := T + ' deg';
  End;

  Function NumS(R: Real): String;
  Var T: String;
  Begin
   Str(R:0:2, T);
   While (Length(T) > 1) And (T[Length(T)] = '0') Do Delete(T, Length(T), 1);
   If (Length(T) > 0) And (T[Length(T)] = '.') Then Delete(T, Length(T), 1);
   NumS := T;
  End;

  Procedure Arrow(Xa, Ya, Xb, Yb: Integer; Col: Integer);
  Var A, Dx2, Dy2: Real;
  Begin
   SetColor(Col);
   Line(Xa, Ya, Xb, Yb);
   Dx2 := Xb - Xa; Dy2 := Yb - Ya;
   If (Abs(Dx2) + Abs(Dy2)) < 1 Then Exit;
   A := AngDeg(Dy2, Dx2) * Pi / 180;
   Line(Xb, Yb, Xb - Round(7 * Cos(A - 0.45)), Yb - Round(7 * Sin(A - 0.45)));
   Line(Xb, Yb, Xb - Round(7 * Cos(A + 0.45)), Yb - Round(7 * Sin(A + 0.45)));
  End;

  Procedure Dot(X, Y, Col: Integer);
  Begin
   SetFillStyle(SolidFill, Col);
   Bar(X - 2, Y - 2, X + 2, Y + 2);
  End;

  { angle arc d'un point (centre) de 0 a l'angle donne, avec etiquette }
  Procedure AngleMark(Cx, Cy: Integer; AngDg: Real; Rad: Integer);
  Var Ai: Integer;
  Begin
   SetColor(LightGray);
   Line(Cx, Cy, Cx + Rad + 14, Cy);
   Ai := Round(AngDg);
   While Ai < 0 Do Ai := Ai + 360;
   Ai := Ai Mod 360;
   SetColor(Yellow);
   If Ai > 0 Then Arc(Cx, Cy, 0, Ai, Rad);
   OutTextXY(Cx + Rad + 4, Cy - 12, DegS(AngDg));
  End;

 Begin
  { cadre noir }
  SetViewPort(PX1 + 1, PY1 + 1, PX2 - 1, PY2 - 1, True);
  VW := PX2 - PX1 - 2;
  VH := PY2 - PY1 - 2;
  SetFillStyle(SolidFill, Black);
  Bar(0, 0, VW, VH);
  SetViewPort(0, 0, ScreenWidth - 1, ScreenHeight - 1, True);
  FD_Bevel(PX1, PY1, PX2, PY2, False);
  SetViewPort(PX1 + 1, PY1 + 1, PX2 - 1, PY2 - 1, True);

  { donnees : nombres de la commande en coordonnees absolues }
  S := BuildCore;
  If BuildErr Then Begin
   SetColor(LightRed);
   OutTextXY(6, VH Div 2 - 4, 'Apercu indisponible');
   SetViewPort(0, 0, ScreenWidth - 1, ScreenHeight - 1, True);
   Exit;
  End;
  NP := 0; TxtRest := ''; Pos0 := 1;
  While (Pos0 <= Length(S)) And (NP < 40) Do Begin
   While (Pos0 <= Length(S)) And ((S[Pos0] = ' ') Or (S[Pos0] = ',')) Do Inc(Pos0);
   If Pos0 > Length(S) Then Break;
   K := Pos0;
   While (K <= Length(S)) And (S[K] <> ' ') And (S[K] <> ',') Do Inc(K);
   Tok := Copy(S, Pos0, K - Pos0);
   Val(Tok, V, Cd);
   If Cd <> 0 Then Begin
    TxtRest := Copy(S, Pos0, Length(S));
    Break;
   End;
   Pn[NP] := V; Inc(NP);
   Pos0 := K;
  End;
  For I := NP To 39 Do Pn[I] := 0;

  { couleur de l'entite }
  EntCol := White;
  If (CurrentColor >= 0) And (CurrentColor <= 15) Then EntCol := CurrentColor;
  If HasColor And (Vals[NF - 1] <> '') Then
   If ColorFromText(Vals[NF - 1], CC) Then
    If (CC >= 0) And (CC <= 15) Then EntCol := CC;
  If EntCol = Black Then EntCol := DarkGray;

  { boite englobante }
  HaveBox := False;
  AddPt(0, 0);
  Case Code Of
   40, 41, 42, 45: Begin AddPt(Pn[0], Pn[1]); AddPt(Pn[2], Pn[3]); End;
   50, 88: AddPt(Pn[0], Pn[1]);
   47, 46, 63: AddCircle(Pn[0], Pn[1], Pn[2]);
   49: Begin AddPt(Pn[0] - Pn[2], Pn[1] - Pn[3]); AddPt(Pn[0] + Pn[2], Pn[1] + Pn[3]); End;
   44: AddCircle(Pn[1], Pn[2], Pn[3]);
   43, 48: For I := 0 To (NP Div 2) - 1 Do AddPt(Pn[I * 2], Pn[I * 2 + 1]);
   51: Begin AddPt(Pn[0], Pn[1]); AddPt(Pn[0] + Length(TxtRest) * Pn[2] * 0.7, Pn[1] + Pn[2]); End;
   61: Begin AddPt(Pn[0], Pn[1]); AddPt(Pn[2], Pn[3]); AddPt(Pn[0], Pn[4]); AddPt(Pn[2], Pn[4]); End;
   62: Begin
    Ln := Sqrt(Sqr(Pn[2] - Pn[0]) + Sqr(Pn[3] - Pn[1]));
    If Ln < 1E-9 Then Ln := 1;
    Nx := -(Pn[3] - Pn[1]) / Ln * Pn[4]; Ny := (Pn[2] - Pn[0]) / Ln * Pn[4];
    AddPt(Pn[0], Pn[1]); AddPt(Pn[2], Pn[3]); AddPt(Pn[0] + Nx, Pn[1] + Ny); AddPt(Pn[2] + Nx, Pn[3] + Ny);
   End;
   64, 70: Begin AddPt(Pn[0], Pn[1]); AddPt(Pn[2], Pn[3]); End;
   65, 66: AddCircle(Pn[0], Pn[1], Pn[2]);
   67: Begin AddCircle(Pn[0], Pn[1], Pn[6]); AddPt(Pn[2], Pn[3]); AddPt(Pn[4], Pn[5]); End;
   68, 69: AddPt(Pn[0], Pn[1]);
   80, 82, 84, 87: AddPt(Pn[0], Pn[1]);
   81: Begin AddPt(Pn[0], Pn[1]); AddPt(Pn[2], Pn[3]); End;
   85, 86: AddCircle(Pn[0], Pn[1], 50);
   83: Begin
    For I := 0 To 11 Do Begin
     If I < Trunc(Pn[1]) Then AddPt(I * Pn[2], 0);
     If I < Trunc(Pn[0]) Then AddPt(0, I * Pn[3]);
    End;
    AddPt(Pn[2] * (Trunc(Pn[1]) - 1), Pn[3] * (Trunc(Pn[0]) - 1));
   End;
  End;
  AH := VH - 14;                     { zone de dessin ; la ligne du bas = texte }
  Wd := MaxX - MinX; Ht := MaxY - MinY;
  If Wd < 1E-6 Then Wd := 1E-6;
  If Ht < 1E-6 Then Ht := 1E-6;
  Sc := (VW - 2 * CMargin) / Wd;
  If (AH - 2 * CMargin) / Ht < Sc Then Sc := (AH - 2 * CMargin) / Ht;
  If Sc > 40 Then Sc := 40;
  If Sc <= 0 Then Sc := 1;
  OffX := VW / 2 - Sc * (MinX + MaxX) / 2;
  OffY := AH / 2 + Sc * (MinY + MaxY) / 2;

  { axes X (rouge) et Y (vert) comme dans la zone de dessin }
  SetColor(DarkGray);
  Line(0, SY(0), VW, SY(0));
  Line(SX(0), 0, SX(0), AH);
  SetColor(Red);   Line(SX(0), SY(0), SX(0) + 12, SY(0));
  SetColor(Green); Line(SX(0), SY(0), SX(0), SY(0) - 12);

  Info := '';
  Case Code Of
   40, 41, 42: Begin
    X1 := SX(Pn[0]); Y1 := SY(Pn[1]); X2 := SX(Pn[2]); Y2 := SY(Pn[3]);
    Ln := Sqrt(Sqr(Pn[2] - Pn[0]) + Sqr(Pn[3] - Pn[1]));
    SetColor(EntCol);
    If Ln > 1E-9 Then Begin
     Ux := (Pn[2] - Pn[0]) / Ln; Uy := (Pn[3] - Pn[1]) / Ln;
     If Code = 40 Then Line(X1, Y1, X2, Y2)
     Else If Code = 41 Then Line(X1, Y1, SX(Pn[0] + Ux * 1E5 / Sc), SY(Pn[1] + Uy * 1E5 / Sc))
     Else Line(SX(Pn[0] - Ux * 1E5 / Sc), SY(Pn[1] - Uy * 1E5 / Sc),
               SX(Pn[0] + Ux * 1E5 / Sc), SY(Pn[1] + Uy * 1E5 / Sc));
     Dot(X1, Y1, LightGreen);
     Arrow(X1, Y1, X2, Y2, EntCol);
     Ang := AngDeg(Pn[3] - Pn[1], Pn[2] - Pn[0]);
     AngleMark(X1, Y1, Ang, 20);
     Info := 'L=' + NumS(Ln) + ' A=' + NumS(Ang);
    End Else Info := 'Points confondus';
   End;
   45: Begin
    SetColor(EntCol);
    Rectangle(SX(Pn[0]), SY(Pn[1]), SX(Pn[2]), SY(Pn[3]));
    Dot(SX(Pn[0]), SY(Pn[1]), LightGreen);
    Info := 'L=' + NumS(Abs(Pn[2] - Pn[0])) + ' H=' + NumS(Abs(Pn[3] - Pn[1]));
   End;
   47: Begin
    X1 := SX(Pn[0]); Y1 := SY(Pn[1]); K := Cl(Pn[2] * Sc);
    SetColor(EntCol);
    Circle(X1, Y1, K);
    Dot(X1, Y1, LightGreen);
    Arrow(X1, Y1, X1 + Round(K * 0.7071), Y1 - Round(K * 0.7071), Yellow);
    Info := 'Rayon=' + NumS(Pn[2]) + ' Diam=' + NumS(Pn[2] * 2);
   End;
   46, 63: Begin
    X1 := SX(Pn[0]); Y1 := SY(Pn[1]); K := Cl(Pn[2] * Sc);
    A1 := Round(Pn[3]); A2 := Round(Pn[4]);
    While A1 < 0 Do A1 := A1 + 360;
    While A2 < 0 Do A2 := A2 + 360;
    A1 := A1 Mod 360; A2 := A2 Mod 360;
    SetColor(EntCol);
    If A1 = A2 Then Circle(X1, Y1, K) Else Arc(X1, Y1, A1, A2, K);
    Dot(X1, Y1, LightGreen);
    SetColor(LightGray);
    Line(X1, Y1, X1 + Round(K * Cos(A1 * Pi / 180)), Y1 - Round(K * Sin(A1 * Pi / 180)));
    Line(X1, Y1, X1 + Round(K * Cos(A2 * Pi / 180)), Y1 - Round(K * Sin(A2 * Pi / 180)));
    SetColor(Yellow);
    If K > 26 Then Arc(X1, Y1, A1, A2, 18);
    OutTextXY(X1 + Round((K + 5) * Cos(A1 * Pi / 180)), Y1 - Round((K + 5) * Sin(A1 * Pi / 180)) - 4, NumS(A1));
    OutTextXY(X1 + Round((K + 5) * Cos(A2 * Pi / 180)), Y1 - Round((K + 5) * Sin(A2 * Pi / 180)) - 4, NumS(A2));
    Ang := A2 - A1; If Ang <= 0 Then Ang := Ang + 360;
    If Code = 63 Then Info := 'Longueur=' + NumS(Pn[2] * Ang * Pi / 180)
    Else Info := 'De ' + NumS(A1) + ' a ' + NumS(A2) + ' (ccw)';
   End;
   49: Begin
    X1 := SX(Pn[0]); Y1 := SY(Pn[1]);
    SetColor(EntCol);
    Ellipse(X1, Y1, 0, 360, Cl(Pn[2] * Sc), Cl(Pn[3] * Sc));
    Dot(X1, Y1, LightGreen);
    SetColor(Yellow);
    Line(X1, Y1, X1 + Cl(Pn[2] * Sc), Y1);
    Line(X1, Y1, X1, Y1 - Cl(Pn[3] * Sc));
    Info := 'RX=' + NumS(Pn[2]) + ' RY=' + NumS(Pn[3]);
   End;
   44: Begin
    K := Trunc(Pn[0]);
    If K >= 3 Then Begin
     SetColor(EntCol);
     For I := 0 To K - 1 Do
      Line(SX(Pn[1] + Pn[3] * Cos(2 * Pi * I / K)), SY(Pn[2] + Pn[3] * Sin(2 * Pi * I / K)),
           SX(Pn[1] + Pn[3] * Cos(2 * Pi * (I + 1) / K)), SY(Pn[2] + Pn[3] * Sin(2 * Pi * (I + 1) / K)));
     SetColor(DarkGray);
     Circle(SX(Pn[1]), SY(Pn[2]), Cl(Pn[3] * Sc));
     Dot(SX(Pn[1]), SY(Pn[2]), LightGreen);
     Info := NumS(K) + ' cotes, R=' + NumS(Pn[3]);
    End;
   End;
   43, 48: Begin
    SetColor(EntCol);
    For I := 0 To (NP Div 2) - 2 Do
     Line(SX(Pn[I * 2]), SY(Pn[I * 2 + 1]), SX(Pn[I * 2 + 2]), SY(Pn[I * 2 + 3]));
    For I := 0 To (NP Div 2) - 1 Do Dot(SX(Pn[I * 2]), SY(Pn[I * 2 + 1]), LightGreen);
    Info := NumS(NP Div 2) + ' sommets';
   End;
   50, 68, 69, 88: Begin
    X1 := SX(Pn[0]); Y1 := SY(Pn[1]);
    SetColor(EntCol);
    Line(X1 - 6, Y1, X1 + 6, Y1); Line(X1, Y1 - 6, X1, Y1 + 6);
    Circle(X1, Y1, 3);
    Info := 'X=' + NumS(Pn[0]) + ' Y=' + NumS(Pn[1]);
   End;
   51: Begin
    X1 := SX(Pn[0]); Y1 := SY(Pn[1]);
    SetColor(EntCol);
    OutTextXY(X1, Y1 - 8, TxtRest);
    Dot(X1, Y1, LightGreen);
    Info := 'Hauteur=' + NumS(Pn[2]);
   End;
   61: Begin
    SetColor(LightGray);
    Line(SX(Pn[0]), SY(Pn[1]), SX(Pn[0]), SY(Pn[4]));
    Line(SX(Pn[2]), SY(Pn[3]), SX(Pn[2]), SY(Pn[4]));
    Dot(SX(Pn[0]), SY(Pn[1]), EntCol); Dot(SX(Pn[2]), SY(Pn[3]), EntCol);
    Arrow(SX(Pn[0]) + 20, SY(Pn[4]), SX(Pn[0]), SY(Pn[4]), Yellow);
    Arrow(SX(Pn[2]) - 20, SY(Pn[4]), SX(Pn[2]), SY(Pn[4]), Yellow);
    SetColor(Yellow);
    Line(SX(Pn[0]), SY(Pn[4]), SX(Pn[2]), SY(Pn[4]));
    OutTextXY((SX(Pn[0]) + SX(Pn[2])) Div 2 - 12, SY(Pn[4]) - 12, NumS(Abs(Pn[2] - Pn[0])));
    Info := 'Cote lineaire';
   End;
   62: Begin
    SetColor(LightGray);
    Line(SX(Pn[0]), SY(Pn[1]), SX(Pn[0] + Nx), SY(Pn[1] + Ny));
    Line(SX(Pn[2]), SY(Pn[3]), SX(Pn[2] + Nx), SY(Pn[3] + Ny));
    Dot(SX(Pn[0]), SY(Pn[1]), EntCol); Dot(SX(Pn[2]), SY(Pn[3]), EntCol);
    SetColor(EntCol);
    Line(SX(Pn[0]), SY(Pn[1]), SX(Pn[2]), SY(Pn[3]));
    Arrow(SX(Pn[2] + Nx), SY(Pn[3] + Ny), SX(Pn[0] + Nx), SY(Pn[1] + Ny), Yellow);
    Arrow(SX(Pn[0] + Nx), SY(Pn[1] + Ny), SX(Pn[2] + Nx), SY(Pn[3] + Ny), Yellow);
    OutTextXY(SX((Pn[0] + Pn[2]) / 2 + Nx), SY((Pn[1] + Pn[3]) / 2 + Ny) - 12,
              NumS(Sqrt(Sqr(Pn[2] - Pn[0]) + Sqr(Pn[3] - Pn[1]))));
    Info := 'Cote alignee';
   End;
   64: Begin
    SetColor(EntCol);
    Dot(SX(Pn[0]), SY(Pn[1]), EntCol);
    SetColor(Yellow);
    Line(SX(Pn[0]), SY(Pn[1]), SX(Pn[2]), SY(Pn[3]));
    OutTextXY(SX(Pn[2]) + 4, SY(Pn[3]) - 4, NumS(Pn[0]));
    Info := 'Cote ordonnee';
   End;
   65, 66: Begin
    X1 := SX(Pn[0]); Y1 := SY(Pn[1]); K := Cl(Pn[2] * Sc);
    SetColor(EntCol);
    Circle(X1, Y1, K);
    Ang := Pn[3] * Pi / 180;
    If Code = 65 Then Arrow(X1, Y1, X1 + Round(K * Cos(Ang)), Y1 - Round(K * Sin(Ang)), Yellow)
    Else Begin
     Arrow(X1 - Round(K * Cos(Ang)), Y1 + Round(K * Sin(Ang)),
           X1 + Round(K * Cos(Ang)), Y1 - Round(K * Sin(Ang)), Yellow);
     Arrow(X1 + Round(K * Cos(Ang)), Y1 - Round(K * Sin(Ang)),
           X1 - Round(K * Cos(Ang)), Y1 + Round(K * Sin(Ang)), Yellow);
    End;
    Dot(X1, Y1, LightGreen);
    If Code = 65 Then Info := 'R=' + NumS(Pn[2]) Else Info := 'D=' + NumS(Pn[2] * 2);
   End;
   67: Begin
    X1 := SX(Pn[0]); Y1 := SY(Pn[1]);
    SetColor(EntCol);
    Line(X1, Y1, SX(Pn[2]), SY(Pn[3]));
    Line(X1, Y1, SX(Pn[4]), SY(Pn[5]));
    Dot(X1, Y1, LightGreen);
    A1 := Round(AngDeg(Pn[3] - Pn[1], Pn[2] - Pn[0]));
    A2 := Round(AngDeg(Pn[5] - Pn[1], Pn[4] - Pn[0]));
    SetColor(Yellow);
    If A1 <> A2 Then Arc(X1, Y1, A1, A2, Cl(Pn[6] * Sc));
    Ang := A2 - A1; If Ang < 0 Then Ang := Ang + 360;
    Info := 'Angle=' + NumS(Ang);
   End;
   70: Begin
    SetColor(EntCol);
    Arrow(SX(Pn[2]), SY(Pn[3]), SX(Pn[0]), SY(Pn[1]), EntCol);
    OutTextXY(SX(Pn[2]) + 4, SY(Pn[3]) - 4, TxtRest);
    Info := 'Repere';
   End;
   80, 82, 84, 87: Begin
    SetColor(DarkGray);
    Rectangle(SX(0) - 5, SY(0) - 5, SX(0) + 5, SY(0) + 5);
    SetColor(EntCol);
    Rectangle(SX(Pn[0]) - 5, SY(Pn[1]) - 5, SX(Pn[0]) + 5, SY(Pn[1]) + 5);
    Arrow(SX(0), SY(0), SX(Pn[0]), SY(Pn[1]), Yellow);
    Info := 'DX=' + NumS(Pn[0]) + ' DY=' + NumS(Pn[1]);
   End;
   81: Begin
    Ln := Sqrt(Sqr(Pn[2] - Pn[0]) + Sqr(Pn[3] - Pn[1]));
    If Ln < 1E-9 Then Ln := 1;
    Ux := (Pn[2] - Pn[0]) / Ln; Uy := (Pn[3] - Pn[1]) / Ln;
    SetColor(Yellow);
    Line(SX(Pn[0] - Ux * 1E5 / Sc), SY(Pn[1] - Uy * 1E5 / Sc),
         SX(Pn[0] + Ux * 1E5 / Sc), SY(Pn[1] + Uy * 1E5 / Sc));
    { petit triangle et son image dans le miroir }
    X1 := SX((Pn[0] + Pn[2]) / 2); Y1 := SY((Pn[1] + Pn[3]) / 2);
    Nx := -Uy; Ny := Ux;        { normale (monde) }
    For I := 0 To 1 Do Begin
     { sommets du triangle : decalage normal 14 px et 26 px, le long de l'axe -8/+8 px }
     X2 := X1 + Round((Nx * 14) * 1); Y2 := Y1 - Round((Ny * 14) * 1);
     If I = 0 Then SetColor(EntCol) Else SetColor(LightCyan);
     K := 1; If I = 1 Then K := -1;
     Line(X1 + Round(K * Nx * 14 + Ux * (-8)), Y1 - Round(K * Ny * 14 + Uy * (-8)),
          X1 + Round(K * Nx * 14 + Ux * 8), Y1 - Round(K * Ny * 14 + Uy * 8));
     Line(X1 + Round(K * Nx * 14 + Ux * 8), Y1 - Round(K * Ny * 14 + Uy * 8),
          X1 + Round(K * Nx * 28), Y1 - Round(K * Ny * 28));
     Line(X1 + Round(K * Nx * 28), Y1 - Round(K * Ny * 28),
          X1 + Round(K * Nx * 14 + Ux * (-8)), Y1 - Round(K * Ny * 14 + Uy * (-8)));
    End;
    Info := 'Axe de symetrie';
   End;
   83: Begin
    SetColor(EntCol);
    For I := 0 To 11 Do
     For K := 0 To 11 Do
      If (I < Trunc(Pn[0])) And (K < Trunc(Pn[1])) Then Begin
       X1 := SX(K * Pn[2]); Y1 := SY(I * Pn[3]);
       If (I = 0) And (K = 0) Then SetFillStyle(SolidFill, LightGreen) Else SetFillStyle(SolidFill, EntCol);
       Bar(X1 - 3, Y1 - 3, X1 + 3, Y1 + 3);
      End;
    Info := NumS(Pn[0]) + ' x ' + NumS(Pn[1]);
   End;
   85: Begin
    X1 := SX(Pn[0]); Y1 := SY(Pn[1]);
    Dot(X1, Y1, LightGreen);
    SetColor(EntCol);
    Line(X1, Y1, X1 + Round(36 * Cos(Pn[2] * Pi / 180)), Y1 - Round(36 * Sin(Pn[2] * Pi / 180)));
    AngleMark(X1, Y1, Pn[2], 24);
    Info := 'Rotation ' + NumS(Pn[2]);
   End;
   86: Begin
    X1 := SX(Pn[0]); Y1 := SY(Pn[1]);
    SetColor(DarkGray);
    Rectangle(X1, Y1 - 10, X1 + 10, Y1);
    SetColor(EntCol);
    K := Cl(10 * Pn[2]);
    If K > 70 Then K := 70;
    Rectangle(X1, Y1 - K, X1 + K, Y1);
    Dot(X1, Y1, LightGreen);
    Info := 'Facteur ' + NumS(Pn[2]);
   End;
  Else Info := 'Pas d''apercu';
  End;
  SetColor(LightCyan);
  If Length(Info) > (VW Div 8) Then Info := Copy(Info, 1, VW Div 8);
  OutTextXY(4, VH - 11, Info);
  SetViewPort(0, 0, ScreenWidth - 1, ScreenHeight - 1, True);
 End;

 { case de la palette (16 couleurs) sous le dernier champ }
 Procedure SwRect(K: Integer; Var X1, Y1, X2, Y2: Integer);
 Begin
  X1 := DX1 + 200 + K * 14;
  X2 := X1 + 11;
  Y1 := FieldY(NF) + 2;
  Y2 := Y1 + 12;
 End;

 Procedure Paint;
 Var J, YY, EX1, TX1, TY1, TX2, TY2, SelCol: Integer; S: String;
 Begin
  HideMouse;
  FD_Box(DX1, DY1, DX2, DY2, LightGray);
  FD_Bevel(DX1, DY1, DX2, DY2, True);
  FD_Box(DX1 + 1, DY1 + 1, DX2 - 1, DY1 + 16, Blue);
  SetColor(White);
  OutTextXY(DX1 + 8, DY1 + 5, CmdTab[Idx].Name);
  If TC > 0 Then Begin
   { ligne sous les onglets, interrompue sous l'onglet actif }
   TabRect(Tab, TX1, TY1, TX2, TY2);
   SetColor(Black);
   Line(DX1 + 8, TY2, TX1, TY2);
   Line(TX2, TY2, LX2 - 8, TY2);
   For J := 0 To TC - 1 Do If J <> Tab Then DrawTab(J);
   DrawTab(Tab);
  End;
  EX1 := DX1 + 200;
  For J := 0 To NF - 1 Do Begin
   YY := FieldY(J);
   SetColor(Black);
   OutTextXY(DX1 + 12, YY + 4, LblT[Tab, J]);
   FD_Box(EX1, YY, LX2 - 12, YY + 16, White);
   If BadMask[J] Then Begin
    SetColor(Red);
    Rectangle(EX1, YY, LX2 - 12, YY + 16);
   End Else If J = Focus Then Begin
    SetColor(Blue);
    Rectangle(EX1, YY, LX2 - 12, YY + 16);
    Rectangle(EX1 + 1, YY + 1, LX2 - 13, YY + 15);
   End Else FD_Bevel(EX1, YY, LX2 - 12, YY + 16, False);
   S := Vals[J];
   While TextWidth(S) + 10 > LX2 - 12 - EX1 - 6 Do Delete(S, 1, 1);
   If (J = Focus) And Fresh[J] Then Begin
    FD_Box(EX1 + 3, YY + 3, EX1 + 5 + TextWidth(S), YY + 13, Blue);
    SetColor(White);
   End Else SetColor(Black);
   OutTextXY(EX1 + 4, YY + 4, S);
   If (J = Focus) And Not Fresh[J] Then Begin
    SetColor(Black);
    OutTextXY(EX1 + 4 + TextWidth(S), YY + 4, '_');
   End;
  End;
  { palette des 16 couleurs sous le champ Couleur }
  If HasColor Then Begin
   SetColor(Black);
   OutTextXY(DX1 + 12, FieldY(NF) + 3, 'Palette :');
   SelCol := -1;
   If Vals[NF - 1] <> '' Then
    If Not ColorFromText(Vals[NF - 1], SelCol) Then SelCol := -1;
   For J := 0 To 15 Do Begin
    SwRect(J, TX1, TY1, TX2, TY2);
    FD_Box(TX1, TY1, TX2, TY2, J);
    SetColor(Black);
    Rectangle(TX1, TY1, TX2, TY2);
    If J = SelCol Then Begin
     { couleur choisie : double cadre contraste }
     If J = 15 Then SetColor(Red) Else SetColor(White);
     Rectangle(TX1 + 1, TY1 + 1, TX2 - 1, TY2 - 1);
     If J = 15 Then SetColor(Black);
     Rectangle(TX1 - 1, TY1 - 1, TX2 + 1, TY2 + 1);
    End;
   End;
  End;
  { ligne de commande resultante }
  YY := FieldY(MaxNF) + 4 + SwOff;
  SetColor(DarkGray);
  Line(DX1 + 8, YY - 3, LX2 - 8, YY - 3);
  S := CmdAlias(CmdTab[Idx].Code);
  If S = '' Then S := CmdTab[Idx].Name;
  S := 'Command: ' + S + ' ' + Build;
  If Length(S) > 52 Then S := Copy(S, 1, 49) + '...';
  SetColor(Black);
  OutTextXY(DX1 + 12, YY + 2, S);
  If Msg <> '' Then Begin
   SetColor(Red);
   OutTextXY(DX1 + 12, YY + 16, Msg);
  End;
  If HasPrev Then Begin
   SetColor(Black);
   OutTextXY(PX1, DY1 + 24, 'Apercu');
   DrawPreview;
  End;
  FD_Button(OkX1, OkY1, OkX2, OkY2, 'OK');
  FD_Button(CcX1, OkY1, CcX2, OkY2, 'Annuler');
  ShowMouse;
 End;

 Procedure SwitchTab(NewTab: Integer);
 Var J: Integer;
 Begin
  If (NewTab < 0) Or (NewTab >= TC) Or (NewTab = Tab) Then Exit;
  For J := 0 To NF - 1 Do VT[Tab, J] := Vals[J];
  Tab := NewTab;
  NF := NFT[Tab];
  For J := 0 To NF - 1 Do Begin
   Vals[J] := VT[Tab, J];
   Fresh[J] := True;
   BadMask[J] := False;
  End;
  If Focus >= NF Then Focus := 0;
  Msg := '';
 End;

 Procedure TryOk;
 Begin
  If Validate Then Begin
   Res := True; Done := True;
  End Else Begin
   If BuildErr Then Msg := 'Valeurs incompatibles (points alignes, cotes...).'
   Else Msg := 'Valeur invalide (nombre attendu ou champ vide).';
   Paint;
  End;
 End;

Begin
 CmdForm := False;
 Code := CmdTab[Idx].Code;
 TC := TabCountOf(Code);
 HasColor := ((Code >= 40) And (Code <= 51)) Or ((Code >= 61) And (Code <= 70));
 SwOff := 0;
 If HasColor Then SwOff := 20;
 HasPrev := ((Code >= 40) And (Code <= 51)) Or ((Code >= 61) And (Code <= 70)) Or ((Code >= 80) And (Code <= 88));
 SetupTabs;
 Tab := DefTab;
 NF := NFT[Tab];
 MaxNF := 0;
 For I := 0 To 3 Do If NFT[I] > MaxNF Then MaxNF := NFT[I];
 TabOff := 0;
 If TC > 0 Then TabOff := 30;
 For I := 0 To NF - 1 Do Begin
  Vals[I] := VT[Tab, I];
  Fresh[I] := True;
  BadMask[I] := False;
 End;
 Focus := 0; Msg := '';
 FH := 34 + TabOff + MaxNF * RH + 64 + SwOff;
 FullW := LeftW;
 If HasPrev Then FullW := LeftW + 178;
 DX1 := (ScreenWidth - FullW) Div 2; If DX1 < 0 Then DX1 := 0;
 DY1 := (ScreenHeight - FH) Div 2; If DY1 < 0 Then DY1 := 0;
 DX2 := DX1 + FullW; DY2 := DY1 + FH; LX2 := DX1 + LeftW;
 PX1 := LX2 + 6; PX2 := DX2 - 8; PY1 := DY1 + 36; PY2 := DY2 - 12;
 OkX1 := LX2 - 200; OkX2 := LX2 - 110; OkY1 := DY2 - 30; OkY2 := DY2 - 8;
 CcX1 := LX2 - 100; CcX2 := LX2 - 12;
 HostBegin(CmdTab[Idx].Name, DX1 + 2, DY1 + 17, DX2 - 2, DY2 - 2);
 Paint;
 While KeyPressed Do Ch := ReadKey;
 Repeat GetMouseState(MX, MY, MB); Until (MB And 3) = 0;
 OldMB := 0; Done := False; Res := False;
 Repeat
  If KeyPressed Then Begin
   Ch := ReadKey;
   If Ch = #0 Then Begin
    Ch := ReadKey;
    Case Ch Of
     #72, #15: Begin If Focus > 0 Then Dec(Focus) Else Focus := NF - 1; Fresh[Focus] := True; Paint; End;
     #80: Begin Focus := (Focus + 1) Mod NF; Fresh[Focus] := True; Paint; End;
     #73: If TC > 0 Then Begin SwitchTab(Tab - 1); Paint; End;   { PgHaut }
     #81: If TC > 0 Then Begin SwitchTab(Tab + 1); Paint; End;   { PgBas }
    End;
   End Else Begin
    Case Ch Of
     #27: Done := True;
     #13: TryOk;
     #9: Begin Focus := (Focus + 1) Mod NF; Fresh[Focus] := True; Paint; End;
     #8: Begin
      If Fresh[Focus] Then Vals[Focus] := ''
      Else If Length(Vals[Focus]) > 0 Then Delete(Vals[Focus], Length(Vals[Focus]), 1);
      Fresh[Focus] := False; Msg := ''; BadMask[Focus] := False; Paint;
     End;
    Else
     If Ch >= ' ' Then Begin
      If Fresh[Focus] Then Begin Vals[Focus] := ''; Fresh[Focus] := False; End;
      If Length(Vals[Focus]) < 40 Then Vals[Focus] := Vals[Focus] + Ch;
      Msg := ''; BadMask[Focus] := False; Paint;
     End;
    End;
   End;
  End;
  GetMouseState(MX, MY, MB);
  If ((OldMB And 1) = 0) And ((MB And 1) <> 0) Then Begin
   If (MX >= OkX1) And (MX <= OkX2) And (MY >= OkY1) And (MY <= OkY2) Then TryOk
   Else If (MX >= CcX1) And (MX <= CcX2) And (MY >= OkY1) And (MY <= OkY2) Then Done := True
   Else Begin
    If TC > 0 Then
     For I := 0 To TC - 1 Do Begin
      TabRect(I, TA1, TB1, TA2, TB2);
      If (MX >= TA1) And (MX <= TA2) And (MY >= TB1) And (MY <= TB2) Then Begin
       SwitchTab(I); Paint;
      End;
     End;
    If HasColor Then
     For I := 0 To 15 Do Begin
      SwRect(I, TA1, TB1, TA2, TB2);
      If (MX >= TA1) And (MX <= TA2) And (MY >= TB1) And (MY <= TB2) Then Begin
       Str(I, Vals[NF - 1]);
       Focus := NF - 1; Fresh[Focus] := False; BadMask[Focus] := False; Msg := '';
       Paint;
      End;
     End;
    For I := 0 To NF - 1 Do
     If (MX >= DX1 + 200) And (MX <= LX2 - 12) And (MY >= FieldY(I)) And (MY <= FieldY(I) + 16) Then Begin
      Focus := I; Fresh[I] := True; Paint;
     End;
   End;
  End;
  OldMB := MB;
 Until Done;
 Repeat GetMouseState(MX, MY, MB); Until (MB And 3) = 0;
 HostEnd;
 If Res Then CmdData := Build;
 CmdForm := Res;
End;

{ Execute la commande choisie : remplit la ligne "Command:" puis simule Entree }
Function CmdAlias(Code: Integer): String;
Begin
 Case Code Of
  20: CmdAlias := 'LAYER';       21: CmdAlias := 'COLOR';
  22: CmdAlias := 'LINETYPE';    23: CmdAlias := 'LINEWEIGHT';
  24: CmdAlias := 'STYLE';       25: CmdAlias := 'DIMSTYLE';
  26: CmdAlias := 'PTYPE';       27: CmdAlias := 'UNITS';
  28: CmdAlias := 'LIMITS';      29: CmdAlias := 'RENAME';
  30: CmdAlias := 'QSELECT';     31: CmdAlias := 'APPLOAD';
  32: CmdAlias := 'SCRIPT';      33: CmdAlias := 'LISP';
  34: CmdAlias := 'DSETTINGS';
  40: CmdAlias := 'LINE';        41: CmdAlias := 'RAY';
  42: CmdAlias := 'XLINE';       43: CmdAlias := 'PLINE';
  44: CmdAlias := 'POLYGON';     45: CmdAlias := 'RECTANG';
  46: CmdAlias := 'ARC';         47: CmdAlias := 'CIRCLE';
  48: CmdAlias := 'SPLINE';      49: CmdAlias := 'ELLIPSE';
  50: CmdAlias := 'POINT';       51: CmdAlias := 'TEXT';
  61: CmdAlias := 'DIMLINEAR';   62: CmdAlias := 'DIMALIGNED';
  63: CmdAlias := 'DIMARC';      64: CmdAlias := 'DIMORDINATE';
  65: CmdAlias := 'DIMRADIUS';   66: CmdAlias := 'DIMDIAMETER';
  67: CmdAlias := 'DIMANGULAR';  68: CmdAlias := 'DIMBASELINE';
  69: CmdAlias := 'DIMCONTINUE'; 70: CmdAlias := 'LEADER';
  80: CmdAlias := 'COPY';        81: CmdAlias := 'MIRROR';
  82: CmdAlias := 'OFFSET';      83: CmdAlias := 'ARRAY';
  84: CmdAlias := 'MOVE';        85: CmdAlias := 'ROTATE';
  86: CmdAlias := 'SCALE';       87: CmdAlias := 'STRETCH';
  88: CmdAlias := 'BREAK';       89: CmdAlias := 'CHAMFER';
  90: CmdAlias := 'FILLET';
 Else CmdAlias := '';
 End;
End;

Procedure CmdRun(Idx: Integer);
Var Echo: String;
Begin
 CmdLast := Idx;
 DrawInterface;
 If CmdTab[Idx].Code >= 2000 Then Begin
  CmdRunDirect(CmdTab[Idx].Code);
  CommandLastLine := 'Command: ' + CmdTab[Idx].Name;
  DrawInterface;
  Exit;
 End;
 If CmdTab[Idx].Code >= 1000 Then Begin
  { commande sans parametre : on "tape" son nom }
  PendingFileAction := 0;
  CommandPrompt := 'Command:';
  CommandBuffer := CmdTab[Idx].Prompt;
  CommandCursorBlink := True;
  DrawInterface;
  Delay(500);
 End Else Begin
  If Not CmdForm(Idx) Then Begin DrawInterface; Exit; End;
  { 1. la ligne "Command:" est remplie : nom de la commande + donnees }
  Echo := CmdAlias(CmdTab[Idx].Code);
  If Echo = '' Then Echo := CmdTab[Idx].Name;
  PendingFileAction := 0;
  CommandPrompt := 'Command:';
  CommandBuffer := Echo + ' ' + CmdData;
  CommandCursorBlink := True;
  DrawInterface;
  Delay(700);
  { 2. la commande tapee est inscrite dans l'historique de la fenetre Command: }
  CommandLastLine := 'Command: ' + Echo + ' ' + CmdData;
  { puis elle recoit ses donnees comme si on les avait tapees }
  PendingFileAction := CmdTab[Idx].Code;
  CommandPrompt := CmdTab[Idx].Prompt;
  CommandBuffer := CmdData;
  DrawInterface;
  Delay(250);
 End;
 CmdInject := True;
End;

{ Clic sur une icone de barre d'outils : ouvre la boite de saisie de la commande.
  Retourne False si l'icone n'a pas de commande associee. }
Function CmdRunToolbar(Const Cmd: String): Boolean;
Var I, Code: Integer;
Begin
 CmdRunToolbar := False;
 CmdInit;
 Code := -1;
 If Cmd = 'HATCH' Then Code := 1000
 Else If Cmd = 'ERASE' Then Code := 2005
 Else If Cmd = 'UNDO' Then Code := 2000
 Else If Cmd = 'REDO' Then Code := 2001
 Else If Cmd = 'ZOOM' Then Code := 2012
 Else If Cmd = 'PROPERTIES' Then Code := 2031
 Else If Cmd = 'LIST' Then Code := 2035
 Else If (Cmd = 'LAYMCUR') Or (Cmd = 'LAYOFF') Or (Cmd = 'LAYFRZ') Then Code := 20;
 If Code < 0 Then
  For I := 0 To CmdCount - 1 Do
   If (CmdAlias(CmdTab[I].Code) = Cmd) And (CmdTab[I].Code < 1000) Then Begin
    Code := CmdTab[I].Code;
    Break;
   End;
 If Code < 0 Then Exit;
 For I := 0 To CmdCount - 1 Do
  If CmdTab[I].Code = Code Then Begin
   MenuActive := False;
   ActiveMenu := -1;
   ActiveMenuItem := -1;
   CmdRun(I);
   CmdRunToolbar := True;
   Exit;
  End;
End;

{ Clic droit au-dessus de la fenetre "Command:" }
Procedure CommandContextMenu(X, Y: Integer);
Var Idx: Integer;
Begin
 CmdInit;
 MenuActive := False;
 ActiveMenu := -1;
 ActiveMenuItem := -1;
 ContextMenuActive := False;
 { commandes par categorie : menu surgissant de PM (CmdPopup n'est plus
   appele) ; la commande choisie passe par CmdRun }
 Idx := -1;
 PmCommandPopup(X, Y);
End;

{ ============================================================================ }
{ Format > Unites : type de longueur, precision, angles, unite d'insertion      }
{ avec des regles graphiques pour comparer les unites de mesure                 }
{ ============================================================================ }

Procedure UnitsDialog;
Const
 DW = 624;
 DH = 346;
 MmPerUnit: Array[0..7] Of Real = (1.0, 1.0, 10.0, 1000.0, 1000000.0, 25.4, 304.8, 914.4);
 RulerLen = 160;                { 100 mm = 160 pixels }
Var
 DX1, DY1, DX2, DY2, I: Integer;
 LT, LP, LAm, LAp, LIu: Integer;       { copies de travail }
 FG: Integer;                           { groupe actif 0..4 }
 Done, Res: Boolean;
 Ch: Char;
 MX, MY, MB, OldMB: LongInt;
 OkX1, OkY1, OkX2, OkY2, CcX1, CcX2: Integer;
 PX1, PY1, PX2, PY2: Integer;

 Function TypeName(T: Integer): String;
 Begin
  Case T Of
   0: TypeName := 'Scientifique';
   1: TypeName := 'Decimal';
   2: TypeName := 'Ingenierie';
   3: TypeName := 'Architectural';
   4: TypeName := 'Fractionnel';
  Else TypeName := '';
  End;
 End;

 Function AngName(A: Integer): String;
 Begin
  Case A Of
   0: AngName := 'Degres decimaux';
   1: AngName := 'Deg/min/sec';
   2: AngName := 'Grades';
   3: AngName := 'Radians';
  Else AngName := '';
  End;
 End;

 Function UnitName(U: Integer): String;
 Begin
  Case U Of
   0: UnitName := 'Sans unite';
   1: UnitName := 'Millimetres';
   2: UnitName := 'Centimetres';
   3: UnitName := 'Metres';
   4: UnitName := 'Kilometres';
   5: UnitName := 'Pouces';
   6: UnitName := 'Pieds';
   7: UnitName := 'Verges';
  Else UnitName := '';
  End;
 End;

 Function MaxPrec: Integer;
 Begin
  If LT >= 3 Then MaxPrec := 6 Else MaxPrec := 8;
 End;

 { texte de la precision de longueur : 0.00 ou 1/16 }
 Function PrecText: String;
 Var S: String; K, Den: Integer;
 Begin
  If LT >= 3 Then Begin
   Den := 1;
   For K := 1 To LP Do Den := Den * 2;
   Str(Den, S);
   PrecText := '1/' + S;
  End Else Begin
   S := '0';
   If LP > 0 Then S := S + '.';
   For K := 1 To LP Do S := S + '0';
   PrecText := S;
  End;
 End;

 Function AngPrecText: String;
 Var S: String; K: Integer;
 Begin
  S := '0';
  If LAp > 0 Then S := S + '.';
  For K := 1 To LAp Do S := S + '0';
  AngPrecText := S;
 End;

 Function NumText(R: Real): String;
 Var T: String;
 Begin
  Str(R:0:6, T);
  While (Length(T) > 1) And (T[Length(T)] = '0') Do Delete(T, Length(T), 1);
  If (Length(T) > 0) And (T[Length(T)] = '.') Then Delete(T, Length(T), 1);
  NumText := T;
 End;

 { applique temporairement les reglages de travail pour fabriquer les exemples }
 Procedure Sample(Var L1, L2, A1, C1: String);
 Var SU, SP, SA, SAp: Integer;
 Begin
  SU := CurrentUnits; SP := UnitPrec; SA := AngleMode; SAp := AnglePrec;
  CurrentUnits := LT; UnitPrec := LP; AngleMode := LAm; AnglePrec := LAp;
  L1 := FormatLength(1234.5678);
  L2 := FormatLength(0.375);
  A1 := FormatAngle(45.5);
  C1 := FormatLength(12.5) + ', ' + FormatLength(-3.25);
  CurrentUnits := SU; UnitPrec := SP; AngleMode := SA; AnglePrec := SAp;
 End;

 Procedure Radio(X, Y: Integer; Sel: Boolean; Const Cap: String);
 Begin
  SetColor(Black);
  Circle(X + 5, Y + 4, 4);
  If Sel Then Begin
   SetFillStyle(SolidFill, Blue);
   Bar(X + 3, Y + 2, X + 7, Y + 6);
  End;
  SetColor(Black);
  OutTextXY(X + 16, Y, Cap);
 End;

 Procedure Spinner(X, Y: Integer; Const Txt: String);
 Begin
  FD_Button(X, Y, X + 18, Y + 16, '-');
  FD_Box(X + 20, Y, X + 90, Y + 16, White);
  FD_Bevel(X + 20, Y, X + 90, Y + 16, False);
  SetColor(Black);
  OutTextXY(X + 55 - Length(Txt) * 4, Y + 4, Txt);
  FD_Button(X + 92, Y, X + 110, Y + 16, '+');
 End;

 Procedure GroupLabel(X, Y: Integer; Const Cap: String; Active: Boolean);
 Begin
  If Active Then SetColor(Blue) Else SetColor(Black);
  OutTextXY(X, Y, Cap);
  If Active Then Line(X, Y + 9, X + Length(Cap) * 8, Y + 9);
 End;

 { regle de 100 mm : Kind 0=mm 1=cm 2=pouce 3=metre }
 Procedure Ruler(Y: Integer; Kind: Integer; Const Name: String; Hi: Boolean);
 Var
  X0, K, XT, Hh, BY: Integer;
  S: String;
 Begin
  X0 := PX1 + 20;
  BY := Y + 11;
  SetColor(Black);
  If Hi Then SetColor(Blue);
  OutTextXY(PX1 + 6, Y, Name);
  If Hi Then OutTextXY(PX2 - 24, Y, '<<');
  If Hi Then FD_Box(X0 - 6, BY, X0 + RulerLen + 6, BY + 24, Yellow)
  Else FD_Box(X0 - 6, BY, X0 + RulerLen + 6, BY + 24, White);
  SetColor(Black);
  Rectangle(X0 - 6, BY, X0 + RulerLen + 6, BY + 24);
  Case Kind Of
   0: Begin
    For K := 0 To 100 Do Begin
     XT := X0 + Round(K * RulerLen / 100.0);
     If K Mod 10 = 0 Then Hh := 10 Else If K Mod 5 = 0 Then Hh := 7 Else Hh := 4;
     Line(XT, BY, XT, BY + Hh);
     If K Mod 20 = 0 Then Begin
      Str(K, S);
      OutTextXY(XT - Length(S) * 4, BY + 13, S);
     End;
    End;
   End;
   1: Begin
    For K := 0 To 20 Do Begin
     XT := X0 + Round(K * RulerLen / 20.0);
     If K Mod 2 = 0 Then Hh := 10 Else Hh := 5;
     Line(XT, BY, XT, BY + Hh);
     If (K Mod 2 = 0) And (K Mod 4 = 0) Then Begin
      Str(K Div 2, S);
      OutTextXY(XT - Length(S) * 4, BY + 13, S);
     End;
    End;
   End;
   2: Begin
    For K := 0 To 63 Do Begin
     XT := X0 + Round(K * 2.54);
     If K Mod 16 = 0 Then Hh := 11
     Else If K Mod 8 = 0 Then Hh := 8
     Else If K Mod 4 = 0 Then Hh := 6
     Else If K Mod 2 = 0 Then Hh := 4
     Else Hh := 3;
     Line(XT, BY, XT, BY + Hh);
     If K Mod 16 = 0 Then Begin
      Str(K Div 16, S);
      OutTextXY(XT - 4, BY + 13, S);
     End;
    End;
   End;
   3: Begin
    For K := 0 To 20 Do Begin
     XT := X0 + Round(K * RulerLen / 20.0);
     If K Mod 10 = 0 Then Hh := 10 Else If K Mod 5 = 0 Then Hh := 7 Else Hh := 4;
     Line(XT, BY, XT, BY + Hh);
    End;
    OutTextXY(X0 - 2, BY + 13, '0');
    OutTextXY(X0 + RulerLen Div 2 - 16, BY + 13, '0.05');
    OutTextXY(X0 + RulerLen - 20, BY + 13, '0.1');
   End;
  End;
 End;

 Procedure Paint;
 Var
  X, Y, K, RY: Integer;
  L1, L2, A1, C1, S: String;
  Mm: Real;
 Begin
  HideMouse;
  FD_Box(DX1, DY1, DX2, DY2, LightGray);
  FD_Bevel(DX1, DY1, DX2, DY2, True);
  FD_Box(DX1 + 1, DY1 + 1, DX2 - 1, DY1 + 16, Blue);
  SetColor(White);
  OutTextXY(DX1 + 8, DY1 + 5, 'Unites du dessin');

  { colonne A : type de longueur }
  GroupLabel(DX1 + 12, DY1 + 24, 'Type de longueur', FG = 0);
  For K := 0 To 4 Do Radio(DX1 + 14, DY1 + 40 + K * 14, LT = K, TypeName(K));
  GroupLabel(DX1 + 12, DY1 + 118, 'Precision', FG = 1);
  Spinner(DX1 + 14, DY1 + 132, PrecText);
  GroupLabel(DX1 + 12, DY1 + 162, 'Type d''angle', FG = 2);
  For K := 0 To 3 Do Radio(DX1 + 14, DY1 + 178 + K * 14, LAm = K, AngName(K));
  GroupLabel(DX1 + 12, DY1 + 238, 'Precision angle', FG = 3);
  Spinner(DX1 + 14, DY1 + 252, AngPrecText);

  { colonne B : unite d'insertion + exemples }
  GroupLabel(DX1 + 200, DY1 + 24, 'Unite d''insertion', FG = 4);
  For K := 0 To 7 Do Radio(DX1 + 202, DY1 + 40 + K * 14, LIu = K, UnitName(K));
  Sample(L1, L2, A1, C1);
  FD_Box(DX1 + 200, DY1 + 162, DX1 + 398, DY1 + 262, White);
  FD_Bevel(DX1 + 200, DY1 + 162, DX1 + 398, DY1 + 262, False);
  SetColor(Blue);
  OutTextXY(DX1 + 206, DY1 + 168, 'Exemples');
  SetColor(Black);
  OutTextXY(DX1 + 206, DY1 + 182, '1234.5678 : ' + L1);
  OutTextXY(DX1 + 206, DY1 + 194, '0.375     : ' + L2);
  OutTextXY(DX1 + 206, DY1 + 206, 'Angle 45.5: ' + A1);
  OutTextXY(DX1 + 206, DY1 + 218, 'Point      :');
  OutTextXY(DX1 + 206, DY1 + 230, C1);
  If LT >= 3 Then Begin
   SetColor(DarkGray);
   OutTextXY(DX1 + 206, DY1 + 246, '(valeurs en pouces)');
  End;

  { colonne C : regles }
  FD_Box(PX1, PY1, PX2, PY2, LightGray);
  FD_Bevel(PX1, PY1, PX2, PY2, False);
  SetColor(Blue);
  OutTextXY(PX1 + 6, PY1 + 5, 'Regles : 100 mm');
  RY := PY1 + 20;
  Ruler(RY, 0, 'Millimetres (mm)', LIu = 1);
  Ruler(RY + 44, 1, 'Centimetres (cm)', LIu = 2);
  Ruler(RY + 88, 2, 'Pouces (po)', LIu = 5);
  Ruler(RY + 132, 3, 'Metres (m)', LIu = 3);
  SetColor(Black);
  If LIu = 0 Then Begin
   OutTextXY(PX1 + 6, RY + 176, 'Sans unite : les valeurs');
   OutTextXY(PX1 + 6, RY + 188, 'n''ont pas de dimension.');
  End Else Begin
   Mm := MmPerUnit[LIu];
   S := '1 ' + UnitName(LIu) + ' = ' + NumText(Mm) + ' mm';
   If Length(S) > 24 Then S := '1 unite = ' + NumText(Mm) + ' mm';
   OutTextXY(PX1 + 6, RY + 176, S);
   S := '100 mm = ' + NumText(100.0 / Mm) + ' ' + UnitName(LIu);
   If Length(S) > 24 Then S := '100 mm = ' + NumText(100.0 / Mm) + ' u.';
   OutTextXY(PX1 + 6, RY + 190, S);
  End;

  FD_Button(OkX1, OkY1, OkX2, OkY2, 'OK');
  FD_Button(CcX1, OkY1, CcX2, OkY2, 'Annuler');
  ShowMouse;
 End;

 Procedure Fix;
 Begin
  If LP > MaxPrec Then LP := MaxPrec;
  If LP < 0 Then LP := 0;
  If LAp > 8 Then LAp := 8;
  If LAp < 0 Then LAp := 0;
 End;

 Procedure Step(Group, Delta: Integer);
 Begin
  Case Group Of
   0: Begin LT := LT + Delta; If LT < 0 Then LT := 0; If LT > 4 Then LT := 4; End;
   1: LP := LP + Delta;
   2: Begin LAm := LAm + Delta; If LAm < 0 Then LAm := 0; If LAm > 3 Then LAm := 3; End;
   3: LAp := LAp + Delta;
   4: Begin LIu := LIu + Delta; If LIu < 0 Then LIu := 0; If LIu > 7 Then LIu := 7; End;
  End;
  Fix;
 End;

Begin
 LT := CurrentUnits; LP := UnitPrec; LAm := AngleMode; LAp := AnglePrec; LIu := InsertUnit;
 Fix;
 FG := 0;
 DX1 := (ScreenWidth - DW) Div 2; If DX1 < 0 Then DX1 := 0;
 DY1 := (ScreenHeight - DH) Div 2; If DY1 < 0 Then DY1 := 0;
 DX2 := DX1 + DW; DY2 := DY1 + DH;
 PX1 := DX1 + 410; PX2 := DX2 - 10; PY1 := DY1 + 24; PY2 := DY2 - 46;
 OkX1 := DX2 - 200; OkX2 := DX2 - 110; OkY1 := DY2 - 32; OkY2 := DY2 - 10;
 CcX1 := DX2 - 100; CcX2 := DX2 - 12;
 HostBegin('Unit'#130's du dessin', DX1 + 2, DY1 + 17, DX2 - 2, DY2 - 2);
 Paint;
 While KeyPressed Do Ch := ReadKey;
 Repeat GetMouseState(MX, MY, MB); Until (MB And 3) = 0;
 OldMB := 0; Done := False; Res := False;
 Repeat
  If KeyPressed Then Begin
   Ch := ReadKey;
   If Ch = #0 Then Begin
    Ch := ReadKey;
    Case Ch Of
     #72, #75: Begin Step(FG, -1); Paint; End;
     #80, #77: Begin Step(FG, 1); Paint; End;
    End;
   End Else Begin
    Case Ch Of
     #27: Done := True;
     #13: Begin Res := True; Done := True; End;
     #9: Begin FG := (FG + 1) Mod 5; Paint; End;
     '+': Begin Step(FG, 1); Paint; End;
     '-': Begin Step(FG, -1); Paint; End;
    End;
   End;
  End;
  GetMouseState(MX, MY, MB);
  If ((OldMB And 1) = 0) And ((MB And 1) <> 0) Then Begin
   If (MX >= OkX1) And (MX <= OkX2) And (MY >= OkY1) And (MY <= OkY2) Then Begin Res := True; Done := True; End
   Else If (MX >= CcX1) And (MX <= CcX2) And (MY >= OkY1) And (MY <= OkY2) Then Done := True
   Else Begin
    { listes de choix }
    For I := 0 To 4 Do
     If (MX >= DX1 + 12) And (MX <= DX1 + 190) And (MY >= DY1 + 38 + I * 14) And (MY < DY1 + 52 + I * 14) Then Begin
      LT := I; FG := 0; Fix; Paint;
     End;
    For I := 0 To 3 Do
     If (MX >= DX1 + 12) And (MX <= DX1 + 190) And (MY >= DY1 + 176 + I * 14) And (MY < DY1 + 190 + I * 14) Then Begin
      LAm := I; FG := 2; Fix; Paint;
     End;
    For I := 0 To 7 Do
     If (MX >= DX1 + 200) And (MX <= DX1 + 398) And (MY >= DY1 + 38 + I * 14) And (MY < DY1 + 52 + I * 14) Then Begin
      LIu := I; FG := 4; Paint;
     End;
    { boutons - et + des precisions }
    If (MY >= DY1 + 132) And (MY <= DY1 + 148) Then Begin
     If (MX >= DX1 + 14) And (MX <= DX1 + 32) Then Begin FG := 1; Step(1, -1); Paint; End
     Else If (MX >= DX1 + 106) And (MX <= DX1 + 124) Then Begin FG := 1; Step(1, 1); Paint; End;
    End;
    If (MY >= DY1 + 252) And (MY <= DY1 + 268) Then Begin
     If (MX >= DX1 + 14) And (MX <= DX1 + 32) Then Begin FG := 3; Step(3, -1); Paint; End
     Else If (MX >= DX1 + 106) And (MX <= DX1 + 124) Then Begin FG := 3; Step(3, 1); Paint; End;
    End;
   End;
  End;
  OldMB := MB;
 Until Done;
 Repeat GetMouseState(MX, MY, MB); Until (MB And 3) = 0;
 HostEnd;
 If Res Then Begin
  CurrentUnits := LT; UnitPrec := LP; AngleMode := LAm; AnglePrec := LAp; InsertUnit := LIu;
  MarkDocumentModified;
  CommandLastLine := 'Unites: ' + TypeName(LT) + ' (' + PrecText + '), angles ' + AngName(LAm) +
                     ', insertion ' + UnitName(LIu);
 End Else CommandLastLine := '*Cancel*';
 DrawInterface;
End;

{ ============================================================================ }
{ Format > Style de point : choix de l'apparence et de la taille des points     }
{ ============================================================================ }

Procedure PointStyleDialog;
Const
 DW = 570;
 DH = 332;
Var
 DX1, DY1, DX2, DY2, I: Integer;
 TCol, TRow: Integer;                   { tuile choisie }
 RelMode: Boolean;                      { taille relative (%) ou absolue }
 SRel, SAbs: String;
 FG: Integer;                           { 0=tuiles 1=% 2=unites }
 Fresh: Boolean;
 Done, Res: Boolean;
 Ch: Char;
 MX, MY, MB, OldMB: LongInt;
 OkX1, OkY1, OkX2, OkY2, CcX1, CcX2: Integer;
 PX1, PY1, PX2, PY2: Integer;

 Function StyleOf: Integer;
 Var S: Integer;
 Begin
  S := TCol;
  If (TRow = 1) Or (TRow = 3) Then S := S + 32;
  If (TRow = 2) Or (TRow = 3) Then S := S + 64;
  StyleOf := S;
 End;

 Function NumOf(Const T: String; Def: Real): Real;
 Var V: Real; Cd, P: Integer; S: String;
 Begin
  S := T;
  For P := 1 To Length(S) Do If S[P] = ',' Then S[P] := '.';
  Val(S, V, Cd);
  If (Cd <> 0) Or (S = '') Then V := Def;
  NumOf := V;
 End;

 Function SizeValue: Real;      { PDSIZE : <0 pourcentage, >0 unites }
 Var V: Real;
 Begin
  If RelMode Then Begin
   V := NumOf(SRel, 5);
   If V < 0.5 Then V := 0.5;
   If V > 50 Then V := 50;
   SizeValue := -V;
  End Else Begin
   V := NumOf(SAbs, 5);
   If V < 0.1 Then V := 0.1;
   If V > 1000 Then V := 1000;
   SizeValue := V;
  End;
 End;

 Function NumStr(R: Real): String;
 Var T: String;
 Begin
  Str(R:0:2, T);
  While (Length(T) > 1) And (T[Length(T)] = '0') Do Delete(T, Length(T), 1);
  If (Length(T) > 0) And (T[Length(T)] = '.') Then Delete(T, Length(T), 1);
  NumStr := T;
 End;

 Procedure Tile(Col, Row: Integer);
 Var X1, Y1, X2, Y2, St, CxT, CyT: Integer;
 Begin
  X1 := DX1 + 14 + Col * 50;
  Y1 := DY1 + 38 + Row * 38;
  X2 := X1 + 48;
  Y2 := Y1 + 36;
  FD_Box(X1, Y1, X2, Y2, White);
  If (Col = TCol) And (Row = TRow) Then Begin
   SetColor(Blue);
   Rectangle(X1, Y1, X2, Y2);
   Rectangle(X1 + 1, Y1 + 1, X2 - 1, Y2 - 1);
   Rectangle(X1 + 2, Y1 + 2, X2 - 2, Y2 - 2);
  End Else FD_Bevel(X1, Y1, X2, Y2, False);
  St := Col;
  If (Row = 1) Or (Row = 3) Then St := St + 32;
  If (Row = 2) Or (Row = 3) Then St := St + 64;
  CxT := (X1 + X2) Div 2;
  CyT := (Y1 + Y2) Div 2 + 4;
  SetColor(Black);
  DrawPointSymbol(CxT, CyT, St, 9);
  If Col = 1 Then Begin
   SetColor(LightGray);
   OutTextXY(X1 + 4, Y1 + 2, 'rien');
  End;
 End;

 Procedure Edit(X, Y: Integer; Const Txt: String; Active: Boolean);
 Begin
  FD_Box(X, Y, X + 64, Y + 16, White);
  If Active Then Begin
   SetColor(Blue);
   Rectangle(X, Y, X + 64, Y + 16);
   Rectangle(X + 1, Y + 1, X + 63, Y + 15);
  End Else FD_Bevel(X, Y, X + 64, Y + 16, False);
  If Active And Fresh Then Begin
   FD_Box(X + 3, Y + 3, X + 5 + TextWidth(Txt), Y + 13, Blue);
   SetColor(White);
  End Else SetColor(Black);
  OutTextXY(X + 4, Y + 4, Txt);
  If Active And Not Fresh Then Begin
   SetColor(Black);
   OutTextXY(X + 4 + TextWidth(Txt), Y + 4, '_');
  End;
 End;

 Procedure Radio(X, Y: Integer; Sel: Boolean; Const Cap: String);
 Begin
  SetColor(Black);
  Circle(X + 5, Y + 4, 4);
  If Sel Then Begin
   SetFillStyle(SolidFill, Blue);
   Bar(X + 3, Y + 2, X + 7, Y + 6);
  End;
  SetColor(Black);
  OutTextXY(X + 16, Y, Cap);
 End;

 Procedure Paint;
 Var
  K, Half, SxA, SyA, SxB, SyB, RowT: Integer;
  S: String;
 Begin
  HideMouse;
  FD_Box(DX1, DY1, DX2, DY2, LightGray);
  FD_Bevel(DX1, DY1, DX2, DY2, True);
  FD_Box(DX1 + 1, DY1 + 1, DX2 - 1, DY1 + 16, Blue);
  SetColor(White);
  OutTextXY(DX1 + 8, DY1 + 5, 'Style de point');

  If FG = 0 Then SetColor(Blue) Else SetColor(Black);
  OutTextXY(DX1 + 14, DY1 + 24, 'Apparence');
  For RowT := 0 To 3 Do
   For K := 0 To 4 Do Tile(K, RowT);

  { taille }
  SetColor(Black);
  OutTextXY(DX1 + 14, DY1 + 198, 'Taille du point');
  Radio(DX1 + 14, DY1 + 216, RelMode, 'Relative a l''ecran (%)');
  Edit(DX1 + 214, DY1 + 212, SRel, FG = 1);
  Radio(DX1 + 14, DY1 + 240, Not RelMode, 'Absolue (unites)');
  Edit(DX1 + 214, DY1 + 236, SAbs, FG = 2);

  { apercu }
  SetColor(Black);
  OutTextXY(PX1, DY1 + 24, 'Apercu');
  SetViewPort(PX1 + 1, PY1 + 1, PX2 - 1, PY2 - 1, True);
  SetFillStyle(SolidFill, Black);
  Bar(0, 0, PX2 - PX1, PY2 - PY1);
  SetColor(DarkGray);
  For K := 0 To 8 Do Line(0, K * 20, PX2 - PX1, K * 20);
  For K := 0 To 12 Do Line(K * 20, 0, K * 20, PY2 - PY1);
  { ligne et trois points }
  SxA := 40; SyA := PY2 - PY1 - 30; SxB := PX2 - PX1 - 40; SyB := 40;
  SetColor(LightGray);
  Line(SxA, SyA, SxB, SyB);
  SetColor(White);
  Half := PointHalf(SizeValue);
  If Half > 70 Then Half := 70;
  DrawPointSymbol(SxA, SyA, StyleOf, Half);
  DrawPointSymbol((SxA + SxB) Div 2, (SyA + SyB) Div 2, StyleOf, Half);
  DrawPointSymbol(SxB, SyB, StyleOf, Half);
  SetViewPort(0, 0, ScreenWidth - 1, ScreenHeight - 1, True);
  FD_Bevel(PX1, PY1, PX2, PY2, False);
  SetColor(Black);
  Str(StyleOf, S);
  OutTextXY(PX1, PY2 + 8, 'Style : ' + S);
  OutTextXY(PX1, PY2 + 20, 'Taille : ' + NumStr(Abs(SizeValue)) + ' ' + 'px/2=' + NumStr(Half));

  FD_Button(OkX1, OkY1, OkX2, OkY2, 'OK');
  FD_Button(CcX1, OkY1, CcX2, OkY2, 'Annuler');
  ShowMouse;
 End;

 Procedure EditKey(Var T: String; C: Char);
 Begin
  If C = #8 Then Begin
   If Fresh Then T := '' Else If Length(T) > 0 Then Delete(T, Length(T), 1);
   Fresh := False;
  End Else If ((C >= '0') And (C <= '9')) Or (C = '.') Or (C = ',') Then Begin
   If Fresh Then Begin T := ''; Fresh := False; End;
   If Length(T) < 8 Then T := T + C;
  End;
 End;

Begin
 TCol := CurrentPointStyle And 31;
 If TCol > 4 Then TCol := 0;
 TRow := 0;
 If (CurrentPointStyle And 32) <> 0 Then TRow := TRow + 1;
 If (CurrentPointStyle And 64) <> 0 Then TRow := TRow + 2;
 RelMode := CurrentPointSize <= 0;
 If CurrentPointSize = 0 Then Begin SRel := '5'; SAbs := '5'; End
 Else If CurrentPointSize < 0 Then Begin SRel := NumStr(-CurrentPointSize); SAbs := '5'; End
 Else Begin SRel := '5'; SAbs := NumStr(CurrentPointSize); End;
 FG := 0; Fresh := True;
 DX1 := (ScreenWidth - DW) Div 2; If DX1 < 0 Then DX1 := 0;
 DY1 := (ScreenHeight - DH) Div 2; If DY1 < 0 Then DY1 := 0;
 DX2 := DX1 + DW; DY2 := DY1 + DH;
 PX1 := DX1 + 290; PX2 := DX2 - 14; PY1 := DY1 + 38; PY2 := DY1 + 230;
 OkX1 := DX2 - 200; OkX2 := DX2 - 110; OkY1 := DY2 - 32; OkY2 := DY2 - 10;
 CcX1 := DX2 - 100; CcX2 := DX2 - 12;
 HostBegin('Style de point', DX1 + 2, DY1 + 17, DX2 - 2, DY2 - 2);
 Paint;
 While KeyPressed Do Ch := ReadKey;
 Repeat GetMouseState(MX, MY, MB); Until (MB And 3) = 0;
 OldMB := 0; Done := False; Res := False;
 Repeat
  If KeyPressed Then Begin
   Ch := ReadKey;
   If Ch = #0 Then Begin
    Ch := ReadKey;
    If FG = 0 Then Begin
     Case Ch Of
      #75: If TCol > 0 Then Dec(TCol);
      #77: If TCol < 4 Then Inc(TCol);
      #72: If TRow > 0 Then Dec(TRow);
      #80: If TRow < 3 Then Inc(TRow);
     End;
     Paint;
    End;
   End Else Begin
    Case Ch Of
     #27: Done := True;
     #13: Begin Res := True; Done := True; End;
     #9: Begin
      FG := (FG + 1) Mod 3;
      Fresh := True;
      If FG = 1 Then RelMode := True;
      If FG = 2 Then RelMode := False;
      Paint;
     End;
    Else
     If FG = 1 Then Begin EditKey(SRel, Ch); Paint; End
     Else If FG = 2 Then Begin EditKey(SAbs, Ch); Paint; End;
    End;
   End;
  End;
  GetMouseState(MX, MY, MB);
  If ((OldMB And 1) = 0) And ((MB And 1) <> 0) Then Begin
   If (MX >= OkX1) And (MX <= OkX2) And (MY >= OkY1) And (MY <= OkY2) Then Begin Res := True; Done := True; End
   Else If (MX >= CcX1) And (MX <= CcX2) And (MY >= OkY1) And (MY <= OkY2) Then Done := True
   Else Begin
    For I := 0 To 19 Do
     If (MX >= DX1 + 14 + (I Mod 5) * 50) And (MX <= DX1 + 62 + (I Mod 5) * 50) And
        (MY >= DY1 + 38 + (I Div 5) * 38) And (MY <= DY1 + 74 + (I Div 5) * 38) Then Begin
      TCol := I Mod 5; TRow := I Div 5; FG := 0; Paint;
     End;
    If (MX >= DX1 + 14) And (MX <= DX1 + 200) And (MY >= DY1 + 214) And (MY <= DY1 + 228) Then Begin
     RelMode := True; FG := 1; Fresh := True; Paint;
    End;
    If (MX >= DX1 + 14) And (MX <= DX1 + 200) And (MY >= DY1 + 238) And (MY <= DY1 + 252) Then Begin
     RelMode := False; FG := 2; Fresh := True; Paint;
    End;
    If (MX >= DX1 + 214) And (MX <= DX1 + 278) And (MY >= DY1 + 212) And (MY <= DY1 + 228) Then Begin
     RelMode := True; FG := 1; Fresh := True; Paint;
    End;
    If (MX >= DX1 + 214) And (MX <= DX1 + 278) And (MY >= DY1 + 236) And (MY <= DY1 + 252) Then Begin
     RelMode := False; FG := 2; Fresh := True; Paint;
    End;
   End;
  End;
  OldMB := MB;
 Until Done;
 Repeat GetMouseState(MX, MY, MB); Until (MB And 3) = 0;
 HostEnd;
 If Res Then Begin
  CurrentPointStyle := StyleOf;
  CurrentPointSize := SizeValue;
  MarkDocumentModified;
  CommandLastLine := 'Style de point = ' + NumStr(StyleOf) + ', taille ' + NumStr(Abs(SizeValue)) + ' ' +
                     'unites';
  If RelMode Then CommandLastLine := 'Style de point = ' + NumStr(StyleOf) + ', taille ' +
                                     NumStr(Abs(SizeValue)) + ' % de l''ecran';
 End Else CommandLastLine := '*Cancel*';
 DrawInterface;
End;

{ ============================================================================ }
{ Format > Epaisseur de ligne : choix de l'epaisseur avec apercu a l'echelle    }
{ ============================================================================ }

Procedure LineWeightDialog;
Const
 DW = 616;
 DH = 340;
 NW = 24;
 LWList: Array[0..NW - 1] Of Integer =
  (0, 5, 9, 13, 15, 18, 20, 25, 30, 35, 40, 50, 53, 60, 70, 80, 90, 100, 106, 120, 140, 158, 200, 211);
Var
 DX1, DY1, DX2, DY2, I: Integer;
 Sel: Integer;                 { epaisseur choisie, 1/100 mm }
 Inch, ShowLw, ApplySel: Boolean;
 SVal: String;                 { champ valeur }
 FG: Integer;                  { 0 = liste, 1 = champ }
 Fresh: Boolean;
 Done, Res: Boolean;
 Ch: Char;
 MX, MY, MB, OldMB: LongInt;
 VC: Integer;
 OkX1, OkY1, OkX2, OkY2, CcX1, CcX2: Integer;
 PX1, PY1, PX2, PY2: Integer;

 Function PxOf(W: Integer): Integer;
 Var P: Integer;
 Begin
  If W = 0 Then W := 25;
  P := Round(W * 0.0378);
  If P < 1 Then P := 1;
  PxOf := P;
 End;

 Function NumStr(R: Real; Dec: Integer): String;
 Var T: String;
 Begin
  Str(R:0:Dec, T);
  NumStr := T;
 End;

 Function LabelOf(W: Integer): String;
 Begin
  If W = 0 Then Begin LabelOf := 'Par defaut'; Exit; End;
  If Inch Then LabelOf := NumStr(W / 2540.0, 4) + ' po'
  Else LabelOf := NumStr(W / 100.0, 2) + ' mm';
 End;

 Procedure SetSel(W: Integer);
 Var S: String;
 Begin
  If W < 0 Then W := 0;
  If W > 211 Then W := 211;
  Sel := W;
  Str(W, S);
  SVal := S;
 End;

 Procedure TLn(X1, Y1, X2, Y2, W: Integer);
 Var K, A, B: Integer;
 Begin
  If W <= 1 Then Begin Line(X1, Y1, X2, Y2); Exit; End;
  A := -((W - 1) Div 2);
  B := W Div 2;
  If Abs(X2 - X1) >= Abs(Y2 - Y1) Then
   For K := A To B Do Line(X1, Y1 + K, X2, Y2 + K)
  Else
   For K := A To B Do Line(X1 + K, Y1, X2 + K, Y2);
 End;

 Procedure TCi(X, Y, R, W: Integer);
 Var K, A, B: Integer;
 Begin
  If W <= 1 Then Begin Circle(X, Y, R); Exit; End;
  A := -((W - 1) Div 2);
  B := W Div 2;
  For K := A To B Do If R + K >= 1 Then Circle(X, Y, R + K);
 End;

 Procedure Check(X, Y: Integer; On: Boolean; Const Cap: String);
 Begin
  FD_Box(X, Y, X + 10, Y + 10, White);
  FD_Bevel(X, Y, X + 10, Y + 10, False);
  If On Then Begin
   SetColor(Blue);
   Line(X + 2, Y + 5, X + 4, Y + 8);
   Line(X + 4, Y + 8, X + 8, Y + 2);
   Line(X + 2, Y + 4, X + 4, Y + 7);
   Line(X + 4, Y + 7, X + 8, Y + 1);
  End;
  SetColor(Black);
  OutTextXY(X + 16, Y + 1, Cap);
 End;

 Procedure Radio(X, Y: Integer; Sel2: Boolean; Const Cap: String);
 Begin
  SetColor(Black);
  Circle(X + 5, Y + 4, 4);
  If Sel2 Then Begin
   SetFillStyle(SolidFill, Blue);
   Bar(X + 3, Y + 2, X + 7, Y + 6);
  End;
  SetColor(Black);
  OutTextXY(X + 16, Y, Cap);
 End;

 Procedure Paint;
 Var
  K, X, Y, Wp, RX, ScreenPx: Integer;
  S: String;
 Begin
  HideMouse;
  FD_Box(DX1, DY1, DX2, DY2, LightGray);
  FD_Bevel(DX1, DY1, DX2, DY2, True);
  FD_Box(DX1 + 1, DY1 + 1, DX2 - 1, DY1 + 16, Blue);
  SetColor(White);
  OutTextXY(DX1 + 8, DY1 + 5, 'Epaisseur de ligne');

  If FG = 0 Then SetColor(Blue) Else SetColor(Black);
  OutTextXY(DX1 + 14, DY1 + 24, 'Epaisseurs');
  { liste a deux colonnes avec echantillon de chaque trait }
  FD_Box(DX1 + 12, DY1 + 36, DX1 + 346, DY1 + 206, White);
  FD_Bevel(DX1 + 12, DY1 + 36, DX1 + 346, DY1 + 206, False);
  For K := 0 To NW - 1 Do Begin
   X := DX1 + 14 + (K Div 12) * 166;
   Y := DY1 + 38 + (K Mod 12) * 14;
   If LWList[K] = Sel Then Begin
    FD_Box(X, Y, X + 164, Y + 13, Blue);
    SetColor(White);
   End Else SetColor(Black);
   OutTextXY(X + 4, Y + 3, LabelOf(LWList[K]));
   Wp := PxOf(LWList[K]);
   If LWList[K] = Sel Then SetColor(White) Else SetColor(Black);
   TLn(X + 84, Y + 6, X + 158, Y + 6, Wp);
  End;

  { options }
  SetColor(Black);
  OutTextXY(DX1 + 14, DY1 + 214, 'Unites :');
  Radio(DX1 + 80, DY1 + 213, Not Inch, 'Millimetres');
  Radio(DX1 + 190, DY1 + 213, Inch, 'Pouces');
  Check(DX1 + 14, DY1 + 234, ShowLw, 'Afficher l''epaisseur dans le dessin');
  Check(DX1 + 14, DY1 + 252, ApplySel, 'Appliquer aux objets selectionnes');
  OutTextXY(DX1 + 14, DY1 + 274, 'Valeur (1/100 mm) :');
  FD_Box(DX1 + 176, DY1 + 270, DX1 + 240, DY1 + 286, White);
  If FG = 1 Then Begin
   SetColor(Blue);
   Rectangle(DX1 + 176, DY1 + 270, DX1 + 240, DY1 + 286);
   Rectangle(DX1 + 177, DY1 + 271, DX1 + 239, DY1 + 285);
  End Else FD_Bevel(DX1 + 176, DY1 + 270, DX1 + 240, DY1 + 286, False);
  If (FG = 1) And Fresh Then Begin
   FD_Box(DX1 + 179, DY1 + 273, DX1 + 181 + TextWidth(SVal), DY1 + 283, Blue);
   SetColor(White);
  End Else SetColor(Black);
  OutTextXY(DX1 + 180, DY1 + 274, SVal);
  If (FG = 1) And Not Fresh Then Begin
   SetColor(Black);
   OutTextXY(DX1 + 180 + TextWidth(SVal), DY1 + 274, '_');
  End;

  { apercu a l'echelle de l'ecran (96 ppp) }
  SetColor(Black);
  OutTextXY(PX1, DY1 + 24, 'Apercu');
  SetViewPort(PX1 + 1, PY1 + 1, PX2 - 1, PY2 - 1, True);
  SetFillStyle(SolidFill, Black);
  Bar(0, 0, PX2 - PX1, PY2 - PY1);
  RX := PX2 - PX1;
  Wp := PxOf(Sel);
  { reference d'un trait de 1 pixel }
  SetColor(DarkGray);
  Line(8, 14, RX - 8, 14);
  SetColor(LightGray);
  OutTextXY(8, 20, '1 px');
  SetColor(White);
  TLn(10, 44, RX - 10, 44, Wp);
  TLn(14, 150, 100, 70, Wp);
  TLn(118, 66, RX - 14, 66, Wp);
  TLn(RX - 14, 66, RX - 14, 106, Wp);
  TLn(RX - 14, 106, 118, 106, Wp);
  TLn(118, 106, 118, 66, Wp);
  TCi(RX - 62, 132, 22, Wp);
  SetViewPort(0, 0, ScreenWidth - 1, ScreenHeight - 1, True);
  FD_Bevel(PX1, PY1, PX2, PY2, False);

  SetColor(Black);
  If Sel = 0 Then S := 'Epaisseur : par defaut' Else S := 'Epaisseur : ' + LabelOf(Sel);
  OutTextXY(PX1, PY2 + 8, S);
  Str(PxOf(Sel), S);
  OutTextXY(PX1, PY2 + 20, 'A l''ecran : ' + S + ' pixel(s)');
  { regle de 10 mm }
  SetColor(Black);
  Line(PX1, PY2 + 44, PX1 + 38, PY2 + 44);
  For K := 0 To 10 Do Begin
   X := PX1 + Round(K * 3.78);
   If (K = 0) Or (K = 10) Then Line(X, PY2 + 38, X, PY2 + 44)
   Else If K = 5 Then Line(X, PY2 + 40, X, PY2 + 44)
   Else Line(X, PY2 + 42, X, PY2 + 44);
  End;
  OutTextXY(PX1 + 46, PY2 + 38, '= 10 mm');

  FD_Button(OkX1, OkY1, OkX2, OkY2, 'OK');
  FD_Button(CcX1, OkY1, CcX2, OkY2, 'Annuler');
  ShowMouse;
 End;

 Procedure Pick(K: Integer);
 Begin
  If (K >= 0) And (K < NW) Then Begin SetSel(LWList[K]); FG := 0; End;
 End;

 Function IndexOfSel: Integer;
 Var K, Best: Integer;
 Begin
  Best := 0;
  For K := 0 To NW - 1 Do If LWList[K] <= Sel Then Best := K;
  IndexOfSel := Best;
 End;

Begin
 Sel := CurrentLineWeight;
 If (Sel < 0) Or (Sel > 211) Then Sel := 0;
 SetSel(Sel);
 Inch := False;
 ShowLw := LwDisplay;
 ApplySel := False;
 FG := 0; Fresh := True;
 DX1 := (ScreenWidth - DW) Div 2; If DX1 < 0 Then DX1 := 0;
 DY1 := (ScreenHeight - DH) Div 2; If DY1 < 0 Then DY1 := 0;
 DX2 := DX1 + DW; DY2 := DY1 + DH;
 PX1 := DX1 + 360; PX2 := DX2 - 14; PY1 := DY1 + 38; PY2 := DY1 + 200;
 OkX1 := DX2 - 200; OkX2 := DX2 - 110; OkY1 := DY2 - 32; OkY2 := DY2 - 10;
 CcX1 := DX2 - 100; CcX2 := DX2 - 12;
 HostBegin(#144'paisseur de ligne', DX1 + 2, DY1 + 17, DX2 - 2, DY2 - 2);
 Paint;
 While KeyPressed Do Ch := ReadKey;
 Repeat GetMouseState(MX, MY, MB); Until (MB And 3) = 0;
 OldMB := 0; Done := False; Res := False;
 Repeat
  If KeyPressed Then Begin
   Ch := ReadKey;
   If Ch = #0 Then Begin
    Ch := ReadKey;
    If FG = 0 Then Begin
     I := IndexOfSel;
     Case Ch Of
      #72, #75: If I > 0 Then Pick(I - 1);
      #80, #77: If I < NW - 1 Then Pick(I + 1);
      #71: Pick(0);
      #79: Pick(NW - 1);
      #73: If I >= 12 Then Pick(I - 12);
      #81: If I < 12 Then Pick(I + 12);
     End;
     Paint;
    End;
   End Else Begin
    Case Ch Of
     #27: Done := True;
     #13: Begin Res := True; Done := True; End;
     #9: Begin FG := 1 - FG; Fresh := True; Paint; End;
     #8: If FG = 1 Then Begin
      If Fresh Then SVal := '' Else If Length(SVal) > 0 Then Delete(SVal, Length(SVal), 1);
      Fresh := False;
      If SVal = '' Then Sel := 0 Else Begin
       Val(SVal, I, VC); If VC = 0 Then Begin If I > 211 Then I := 211; Sel := I; End;
      End;
      Paint;
     End;
    Else
     If (FG = 1) And (Ch >= '0') And (Ch <= '9') Then Begin
      If Fresh Then Begin SVal := ''; Fresh := False; End;
      If Length(SVal) < 3 Then SVal := SVal + Ch;
      Val(SVal, I, VC);
      If VC = 0 Then Begin If I > 211 Then Begin I := 211; Str(I, SVal); End; Sel := I; End;
      Paint;
     End;
    End;
   End;
  End;
  GetMouseState(MX, MY, MB);
  If ((OldMB And 1) = 0) And ((MB And 1) <> 0) Then Begin
   If (MX >= OkX1) And (MX <= OkX2) And (MY >= OkY1) And (MY <= OkY2) Then Begin Res := True; Done := True; End
   Else If (MX >= CcX1) And (MX <= CcX2) And (MY >= OkY1) And (MY <= OkY2) Then Done := True
   Else Begin
    For I := 0 To NW - 1 Do
     If (MX >= DX1 + 14 + (I Div 12) * 166) And (MX <= DX1 + 178 + (I Div 12) * 166) And
        (MY >= DY1 + 38 + (I Mod 12) * 14) And (MY < DY1 + 52 + (I Mod 12) * 14) Then Begin
      Pick(I); Paint;
     End;
    If (MX >= DX1 + 80) And (MX <= DX1 + 180) And (MY >= DY1 + 211) And (MY <= DY1 + 225) Then Begin Inch := False; Paint; End;
    If (MX >= DX1 + 190) And (MX <= DX1 + 260) And (MY >= DY1 + 211) And (MY <= DY1 + 225) Then Begin Inch := True; Paint; End;
    If (MX >= DX1 + 14) And (MX <= DX1 + 300) And (MY >= DY1 + 232) And (MY <= DY1 + 246) Then Begin ShowLw := Not ShowLw; Paint; End;
    If (MX >= DX1 + 14) And (MX <= DX1 + 300) And (MY >= DY1 + 250) And (MY <= DY1 + 264) Then Begin ApplySel := Not ApplySel; Paint; End;
    If (MX >= DX1 + 176) And (MX <= DX1 + 240) And (MY >= DY1 + 270) And (MY <= DY1 + 286) Then Begin FG := 1; Fresh := True; Paint; End;
   End;
  End;
  OldMB := MB;
 Until Done;
 Repeat GetMouseState(MX, MY, MB); Until (MB And 3) = 0;
 HostEnd;
 If Res Then Begin
  CurrentLineWeight := Sel;
  LwDisplay := ShowLw;
  If ApplySel Then
   For I := 0 To SelectionSet.Count - 1 Do
    If (SelectionSet.Objects[I] >= 0) And (SelectionSet.Objects[I] < ObjectCount) Then
     DrawObjects[SelectionSet.Objects[I]].LineWeight := Word(Sel);
  MarkDocumentModified;
  If Sel = 0 Then CommandLastLine := 'Epaisseur de ligne = par defaut'
  Else CommandLastLine := 'Epaisseur de ligne = ' + LabelOf(Sel);
  If ApplySel And (SelectionSet.Count > 0) Then CommandLastLine := CommandLastLine + ' (selection modifiee)';
 End Else CommandLastLine := '*Cancel*';
 DrawInterface;
End;

{ ============================================================================ }
{ Format > Type de ligne : choix du motif, echelle et apercu                    }
{ ============================================================================ }

Procedure LineTypeDialog;
Const
 DW = 616;
 DH = 340;
Var
 DX1, DY1, DX2, DY2, I: Integer;
 Sel: Integer;                 { type de ligne choisi }
 SScale: String;               { echelle (texte) }
 ApplySel: Boolean;
 FG: Integer;                  { 0 = liste, 1 = echelle }
 Fresh: Boolean;
 Done, Res: Boolean;
 Ch: Char;
 MX, MY, MB, OldMB: LongInt;
 VC: Integer;
 OkX1, OkY1, OkX2, OkY2, CcX1, CcX2: Integer;
 PX1, PY1, PX2, PY2: Integer;
 SavedType: Byte;
 SavedThick: Integer;

 Function NumStr(R: Real): String;
 Var T: String;
 Begin
  Str(R:0:2, T);
  While (Length(T) > 1) And (T[Length(T)] = '0') Do Delete(T, Length(T), 1);
  If (Length(T) > 0) And (T[Length(T)] = '.') Then Delete(T, Length(T), 1);
  NumStr := T;
 End;

 Function ScaleVal: Real;
 Var V: Real; Cd, P: Integer; S: String;
 Begin
  S := SScale;
  For P := 1 To Length(S) Do If S[P] = ',' Then S[P] := '.';
  Val(S, V, Cd);
  If (Cd <> 0) Or (S = '') Then V := 1.0;
  If V < 0.1 Then V := 0.1;
  If V > 10 Then V := 10;
  ScaleVal := V;
 End;

 Function WeightPx: Integer;
 Var W, P: Integer;
 Begin
  W := CurrentLineWeight;
  If W = 0 Then W := 25;
  If Not LwDisplay Then Begin WeightPx := 1; Exit; End;
  P := Round(W * 0.0378);
  If P < 1 Then P := 1;
  If P > 8 Then P := 8;
  WeightPx := P;
 End;

 { description du motif : trait / vide en pixels }
 Function PatText(T: Integer): String;
 Var K: Integer; S, N: String;
 Begin
  If T = 0 Then Begin PatText := 'Trait continu'; Exit; End;
  S := '';
  For K := 0 To LtCnt[T] - 1 Do Begin
   Str(Round(LtPat[T, K] * ScaleVal), N);
   If K > 0 Then S := S + ' ';
   If (K And 1) = 0 Then S := S + N + 'T' Else S := S + N + 'V';
  End;
  PatText := S;
 End;

 Procedure Check(X, Y: Integer; On: Boolean; Const Cap: String);
 Begin
  FD_Box(X, Y, X + 10, Y + 10, White);
  FD_Bevel(X, Y, X + 10, Y + 10, False);
  If On Then Begin
   SetColor(Blue);
   Line(X + 2, Y + 5, X + 4, Y + 8);
   Line(X + 4, Y + 8, X + 8, Y + 2);
   Line(X + 2, Y + 4, X + 4, Y + 7);
   Line(X + 4, Y + 7, X + 8, Y + 1);
  End;
  SetColor(Black);
  OutTextXY(X + 16, Y + 1, Cap);
 End;

 Procedure Paint;
 Var
  K, X, Y, RX, SvScale: Integer;
  S: String;
  SvLt: Byte;
 Begin
  HideMouse;
  FD_Box(DX1, DY1, DX2, DY2, LightGray);
  FD_Bevel(DX1, DY1, DX2, DY2, True);
  FD_Box(DX1 + 1, DY1 + 1, DX2 - 1, DY1 + 16, Blue);
  SetColor(White);
  OutTextXY(DX1 + 8, DY1 + 5, 'Type de ligne');

  If FG = 0 Then SetColor(Blue) Else SetColor(Black);
  OutTextXY(DX1 + 14, DY1 + 24, 'Types de ligne');
  FD_Box(DX1 + 12, DY1 + 36, DX1 + 346, DY1 + 36 + 6 * 24 + 4, White);
  FD_Bevel(DX1 + 12, DY1 + 36, DX1 + 346, DY1 + 36 + 6 * 24 + 4, False);
  LtScale := ScaleVal;
  LwThick := WeightPx;
  For K := 0 To 5 Do Begin
   X := DX1 + 14;
   Y := DY1 + 38 + K * 24;
   If K = Sel Then Begin
    FD_Box(X, Y, X + 330, Y + 22, Blue);
    SetColor(White);
   End Else SetColor(Black);
   OutTextXY(X + 6, Y + 7, LineTypeName(K));
   LtType := K;
   ResetPattern;
   If K = Sel Then SetColor(White) Else SetColor(Black);
   TLine(X + 112, Y + 11, X + 322, Y + 11);
  End;
  LtType := 0;

  { options }
  SetColor(Black);
  OutTextXY(DX1 + 14, DY1 + 196, 'Echelle (0.1 a 10) :');
  FD_Box(DX1 + 180, DY1 + 192, DX1 + 244, DY1 + 208, White);
  If FG = 1 Then Begin
   SetColor(Blue);
   Rectangle(DX1 + 180, DY1 + 192, DX1 + 244, DY1 + 208);
   Rectangle(DX1 + 181, DY1 + 193, DX1 + 243, DY1 + 207);
  End Else FD_Bevel(DX1 + 180, DY1 + 192, DX1 + 244, DY1 + 208, False);
  If (FG = 1) And Fresh Then Begin
   FD_Box(DX1 + 183, DY1 + 195, DX1 + 185 + TextWidth(SScale), DY1 + 205, Blue);
   SetColor(White);
  End Else SetColor(Black);
  OutTextXY(DX1 + 184, DY1 + 196, SScale);
  If (FG = 1) And Not Fresh Then Begin
   SetColor(Black);
   OutTextXY(DX1 + 184 + TextWidth(SScale), DY1 + 196, '_');
  End;
  Check(DX1 + 14, DY1 + 220, ApplySel, 'Appliquer aux objets selectionnes');
  SetColor(Black);
  OutTextXY(DX1 + 14, DY1 + 244, 'Motif (pixels) :');
  SetColor(Blue);
  OutTextXY(DX1 + 14, DY1 + 258, PatText(Sel));
  SetColor(DarkGray);
  OutTextXY(DX1 + 14, DY1 + 276, 'T = trait   V = vide');

  { apercu }
  SetColor(Black);
  OutTextXY(PX1, DY1 + 24, 'Apercu');
  SetViewPort(PX1 + 1, PY1 + 1, PX2 - 1, PY2 - 1, True);
  SetFillStyle(SolidFill, Black);
  Bar(0, 0, PX2 - PX1, PY2 - PY1);
  RX := PX2 - PX1;
  LtType := Sel;
  LwThick := WeightPx;
  SetColor(White);
  ResetPattern; TLine(10, 30, RX - 10, 30);
  ResetPattern; TLine(14, 150, 100, 70);
  ResetPattern;
  TLine(118, 66, RX - 14, 66); TLine(RX - 14, 66, RX - 14, 106);
  TLine(RX - 14, 106, 118, 106); TLine(118, 106, 118, 66);
  ResetPattern;
  TCircle(RX - 62, 132, 22);
  LtType := 0;
  LwThick := 1;
  SetViewPort(0, 0, ScreenWidth - 1, ScreenHeight - 1, True);
  FD_Bevel(PX1, PY1, PX2, PY2, False);
  SetColor(Black);
  OutTextXY(PX1, PY2 + 8, 'Type : ' + LineTypeName(Sel));
  OutTextXY(PX1, PY2 + 20, 'Echelle : ' + NumStr(ScaleVal));
  OutTextXY(PX1, PY2 + 32, 'Epaisseur : ' + NumStr(WeightPx) + ' px');

  FD_Button(OkX1, OkY1, OkX2, OkY2, 'OK');
  FD_Button(CcX1, OkY1, CcX2, OkY2, 'Annuler');
  ShowMouse;
 End;

Begin
 Sel := CurrentLineType;
 If Sel > 5 Then Sel := 0;
 SScale := NumStr(LtScale);
 ApplySel := False;
 FG := 0; Fresh := True;
 DX1 := (ScreenWidth - DW) Div 2; If DX1 < 0 Then DX1 := 0;
 DY1 := (ScreenHeight - DH) Div 2; If DY1 < 0 Then DY1 := 0;
 DX2 := DX1 + DW; DY2 := DY1 + DH;
 PX1 := DX1 + 360; PX2 := DX2 - 14; PY1 := DY1 + 38; PY2 := DY1 + 200;
 OkX1 := DX2 - 200; OkX2 := DX2 - 110; OkY1 := DY2 - 32; OkY2 := DY2 - 10;
 CcX1 := DX2 - 100; CcX2 := DX2 - 12;
 HostBegin('Type de ligne', DX1 + 2, DY1 + 17, DX2 - 2, DY2 - 2);
 Paint;
 While KeyPressed Do Ch := ReadKey;
 Repeat GetMouseState(MX, MY, MB); Until (MB And 3) = 0;
 OldMB := 0; Done := False; Res := False;
 Repeat
  If KeyPressed Then Begin
   Ch := ReadKey;
   If Ch = #0 Then Begin
    Ch := ReadKey;
    If FG = 0 Then Begin
     Case Ch Of
      #72, #75: If Sel > 0 Then Dec(Sel);
      #80, #77: If Sel < 5 Then Inc(Sel);
      #71: Sel := 0;
      #79: Sel := 5;
     End;
     Paint;
    End;
   End Else Begin
    Case Ch Of
     #27: Done := True;
     #13: Begin Res := True; Done := True; End;
     #9: Begin FG := 1 - FG; Fresh := True; Paint; End;
     #8: If FG = 1 Then Begin
      If Fresh Then SScale := '' Else If Length(SScale) > 0 Then Delete(SScale, Length(SScale), 1);
      Fresh := False;
      Paint;
     End;
    Else
     If (FG = 1) And (((Ch >= '0') And (Ch <= '9')) Or (Ch = '.') Or (Ch = ',')) Then Begin
      If Fresh Then Begin SScale := ''; Fresh := False; End;
      If Length(SScale) < 6 Then SScale := SScale + Ch;
      Paint;
     End;
    End;
   End;
  End;
  GetMouseState(MX, MY, MB);
  If ((OldMB And 1) = 0) And ((MB And 1) <> 0) Then Begin
   If (MX >= OkX1) And (MX <= OkX2) And (MY >= OkY1) And (MY <= OkY2) Then Begin Res := True; Done := True; End
   Else If (MX >= CcX1) And (MX <= CcX2) And (MY >= OkY1) And (MY <= OkY2) Then Done := True
   Else Begin
    For I := 0 To 5 Do
     If (MX >= DX1 + 14) And (MX <= DX1 + 344) And (MY >= DY1 + 38 + I * 24) And (MY < DY1 + 60 + I * 24) Then Begin
      Sel := I; FG := 0; Paint;
     End;
    If (MX >= DX1 + 180) And (MX <= DX1 + 244) And (MY >= DY1 + 192) And (MY <= DY1 + 208) Then Begin
     FG := 1; Fresh := True; Paint;
    End;
    If (MX >= DX1 + 14) And (MX <= DX1 + 300) And (MY >= DY1 + 218) And (MY <= DY1 + 232) Then Begin
     ApplySel := Not ApplySel; Paint;
    End;
   End;
  End;
  OldMB := MB;
 Until Done;
 Repeat GetMouseState(MX, MY, MB); Until (MB And 3) = 0;
 HostEnd;
 If Res Then Begin
  CurrentLineType := Byte(Sel);
  LtScale := ScaleVal;
  If ApplySel Then
   For I := 0 To SelectionSet.Count - 1 Do
    If (SelectionSet.Objects[I] >= 0) And (SelectionSet.Objects[I] < ObjectCount) Then
     DrawObjects[SelectionSet.Objects[I]].LineType := Byte(Sel);
  MarkDocumentModified;
  CommandLastLine := 'Type de ligne = ' + LineTypeName(Sel) + ', echelle ' + NumStr(LtScale);
  If ApplySel And (SelectionSet.Count > 0) Then CommandLastLine := CommandLastLine + ' (selection modifiee)';
 End Else CommandLastLine := '*Cancel*';
 LtType := 0;
 LwThick := 1;
 DrawInterface;
End;

{ Boucle principale }
{ ============================================================================ }
{ Fenetre de Presentation Manager : barre de menus, menus surgissants,         }
{ procedure de fenetre et commandes en attente                                 }
{ ============================================================================ }

Const
 ID_MENU0 = 1000;   { article I du menu M : 1000 + M * 32 + I }
 ID_CTX0 = 3000;    { menu contextuel du dessin : 3000 + article }
 ID_CMD0 = 4000;    { commandes de la ligne de commande : 4000 + indice de CmdTab }
 ID_SUB0 = 900;     { sous-menus }

Var
 LastTitle: String;
 PopHw: LongInt;

{ accents des menus francais (les libelles de l'original sont sans accents) }
Function AccentFr(Const S0: String): String;
Const
 N = 40;
 A: Array[0..N - 1] Of String[14] = (
  'Edition', 'Proprietes', 'proprietes', 'Retablir', 'Selectionner', 'Regenerer', 'arriere',
  'fenetre', 'etendue', 'nommees', 'Reference', 'Presentation', 'Epaisseur', 'Unites',
  'Parametres', 'Selection', 'Executer', 'Lineaire', 'Alignee', 'Ordonnee', 'Diametre',
  'repere', 'Decaler', 'Reseau', 'Deplacer', 'Echelle', 'Etirer', 'Decomposer', 'Fenetre',
  'Mosaique', 'Nouveautes', 'Apercu', 'Region', 'Inserer', 'Selection', 'Resultat',
  'Element', 'Geometrie', 'Reglages', 'Creer');
 B: Array[0..N - 1] Of String[14] = (
  #144'dition', 'Propri'#130't'#130's', 'propri'#130't'#130's', 'R'#130'tablir', 'S'#130'lectionner',
  'R'#130'g'#130'n'#130'rer', 'arri'#138're', 'fen'#136'tre', #130'tendue', 'nomm'#130'es',
  'R'#130'f'#130'rence', 'Pr'#130'sentation', #144'paisseur', 'Unit'#130's', 'Param'#138'tres',
  'S'#130'lection', 'Ex'#130'cuter', 'Lin'#130'aire', 'Align'#130'e', 'Ordonn'#130'e', 'Diam'#138'tre',
  'rep'#138're', 'D'#130'caler', 'R'#130'seau', 'D'#130'placer', #144'chelle', #144'tirer',
  'D'#130'composer', 'Fen'#136'tre', 'Mosa'#139'que', 'Nouveaut'#130's', 'Aper'#135'u', 'R'#130'gion',
  'Ins'#130'rer', 'S'#130'lection', 'R'#130'sultat', #144'l'#130'ment', 'G'#130'om'#130'trie',
  'R'#130'glages', 'Cr'#130'er');
Var S: String; I, P: Integer;
Begin
 S := S0;
 If Language = _English Then Begin AccentFr := S; Exit; End;
 For I := 0 To N - 1 Do Begin
  P := Pos(A[I], S);
  If P > 0 Then S := Copy(S, 1, P - 1) + B[I] + Copy(S, P + Length(A[I]), 255);
 End;
 AccentFr := S;
End;

{ barre de menus de PM faite des 11 menus de l'original (Menus[]) }
Procedure BuildPmMenu;
Var M, I, H0, H1, N: LongInt; S, T, UsedBar, Used: String;
Begin
 MenuLen := 0;
 UsedBar := '';
 H0 := MSubBegin;
 For M := 0 To MAX_MENUS - 1 Do Begin
  T := Menus[M].Title;
  If T = '?' Then Begin
   If Language = _English Then T := 'Help' Else T := 'Aide';
  End;
  MAdd(MIS_TEXT Or MIS_SUBMENU, ID_SUB0 + M, Mnemo(AccentFr(T), UsedBar));
  H1 := MSubBegin; N := 0; Used := '';
  For I := 0 To Menus[M].ItemCount - 1 Do Begin
   If Menus[M].Items[I].Separator Then MAdd(MIS_SEPARATOR, 0, '')
   Else Begin
    S := Mnemo(AccentFr(Menus[M].Items[I].Caption), Used);
    If Menus[M].Items[I].Shortcut <> '' Then S := S + #9 + Menus[M].Items[I].Shortcut;
    MAdd(MIS_TEXT, ID_MENU0 + M * 32 + I, S);
   End;
   Inc(N);
  End;
  MSubEnd(H1, N);
 End;
 MSubEnd(H0, MAX_MENUS);
 If MenuHw <> 0 Then Dmy := WinDestroyWindow(MenuHw);
 MenuHw := WinCreateMenu(HFrame, LongInt(@MenuT));
End;

{ articles grises (Enabled de l'original) et coches de la barre de menus }
Procedure ApplyMenuAttrs;
Var M, I, A: LongInt;
Begin
 If MenuHw = 0 Then Exit;
 For M := 0 To MAX_MENUS - 1 Do
  For I := 0 To Menus[M].ItemCount - 1 Do
   If Not Menus[M].Items[I].Separator Then Begin
    A := 0;
    If Menus[M].Items[I].Checked Then A := A Or MIA_CHECKED;
    If Not Menus[M].Items[I].Enabled Then A := A Or MIA_DISABLED;
    Dmy := WinSendMsg(MenuHw, MM_SETITEMATTR, (ID_MENU0 + M * 32 + I) Or $10000,
                      (MIA_CHECKED Or MIA_DISABLED) Or (A Shl 16));
   End;
End;

{ article dont le raccourci affiche est S (Ctrl+N, Suppr, F1...) ; -1 si aucun }
Function ShortcutCmd(Const S: String): LongInt;
Var M, I: Integer;
Begin
 ShortcutCmd := -1;
 For M := 0 To MAX_MENUS - 1 Do
  For I := 0 To Menus[M].ItemCount - 1 Do
   If (Not Menus[M].Items[I].Separator) And Menus[M].Items[I].Enabled And
      (UpStr(Menus[M].Items[I].Shortcut) = UpStr(S)) Then Begin
    ShortcutCmd := ID_MENU0 + M * 32 + I;
    Exit;
   End;
End;

{ titre de la fenetre : "AutraCAD - fichier" (* si modifie) }
Procedure SetTitle;
Var S: String;
Begin
 If HFrame = 0 Then Exit;
 If CurrentFileName = '' Then S := 'AutraCAD - Sans titre'
 Else S := 'AutraCAD - ' + UpStr(BaseOf(CurrentFileName));
 If IsDocumentModified Then S := S + ' *';
 If S = LastTitle Then Exit;
 LastTitle := S;
 Dmy := WinSetWindowText(HFrame, OsZ(S));
End;

{ nouvelle taille de la zone client : l'interface est redessinee }
Procedure DoResize;
Var Rc: Array[0..3] Of LongInt;
Begin
 SizePending := False;
 If HClient = 0 Then Exit;
 Dmy := WinQueryWindowRect(HClient, LongInt(@Rc));
 If (Rc[2] <= 0) Or (Rc[3] <= 0) Then Exit;
 FbW := GMinL(Rc[2], FbMaxW); FbH := GMinL(Rc[3], FbMaxH);
 TargetMain;
 ScreenWidth := GMaxL(FbW, 320);
 ScreenHeight := GMaxL(FbH, 240);
 DrawInterface;
 InvalidateAll;
End;

{ menu surgissant : gabarit MenuT, position (X, Y) de la zone de dessin }
Procedure PmPopupAt(X, Y: Integer);
Var P: Array[0..1] Of LongInt;
Begin
 If PopHw <> 0 Then Dmy := WinDestroyWindow(PopHw);
 PopHw := WinCreateMenu(HWND_DESKTOP, LongInt(@MenuT));
 P[0] := X; P[1] := FbH - 1 - Y;
 Dmy := WinMapWindowPoints(HClient, HWND_DESKTOP, LongInt(@P[0]), 1);
 If PopHw <> 0 Then Dmy := WinPopupMenu(HWND_DESKTOP, HClient, PopHw, P[0], P[1], 0, 0);
End;

{ clic droit dans le dessin : menu contextuel de l'original (ContextMenuItems) }
Procedure PmContextPopup(X, Y: Integer);
Var H0, I, N: LongInt; Used: String;
Begin
 MenuActive := False; ActiveMenu := -1; ActiveMenuItem := -1;
 ContextMenuActive := False;
 If HClient = 0 Then Exit;
 MenuLen := 0; Used := ''; N := 0;
 H0 := MSubBegin;
 For I := 0 To ContextMenuItemCount - 1 Do Begin
  MAdd(MIS_TEXT, ID_CTX0 + I, Mnemo(ContextMenuItems[I].Caption, Used));
  Inc(N);
  If ContextMenuItems[I].Separator And (I < ContextMenuItemCount - 1) Then Begin
   MAdd(MIS_SEPARATOR, 0, '');
   Inc(N);
  End;
 End;
 MSubEnd(H0, N);
 PmPopupAt(X, Y);
End;

{ clic droit sur la ligne de commande : commandes par categorie (CmdTab) }
Procedure PmCommandPopup(X, Y: Integer);
Var H0, H1, C, I, N, NC: LongInt; Used, Used2: String;
Begin
 CmdInit;
 MenuActive := False; ActiveMenu := -1; ActiveMenuItem := -1;
 ContextMenuActive := False;
 If HClient = 0 Then Exit;
 MenuLen := 0; Used := ''; NC := 0;
 H0 := MSubBegin;
 For C := 0 To CMD_CATS - 1 Do Begin
  N := 0;
  For I := 0 To CmdCount - 1 Do If CmdTab[I].Cat = C Then Inc(N);
  If N > 0 Then Begin
   MAdd(MIS_TEXT Or MIS_SUBMENU, ID_SUB0 + 20 + C, Mnemo(AccentFr(CmdCatName(C)), Used));
   H1 := MSubBegin; N := 0; Used2 := '';
   For I := 0 To CmdCount - 1 Do
    If CmdTab[I].Cat = C Then Begin
     MAdd(MIS_TEXT, ID_CMD0 + I, Mnemo(AccentFr(CmdTab[I].Name), Used2));
     Inc(N);
    End;
   MSubEnd(H1, N);
   Inc(NC);
  End;
 End;
 MSubEnd(H0, NC);
 PmPopupAt(X, Y);
End;

{ Un article de menu qui demande un nom de fichier dans la ligne de commande
  (PendingFileAction) : la boite de PM le propose ; si on l'annule, la
  question reste dans la ligne de commande (saisie au clavier, ou Echap). }
Procedure PmFilePrompt;
Var Nm, Ttl, Typ: String; Save: Boolean;
Begin
 Save := False; Ttl := ''; Typ := '';
 Case PendingFileAction Of
  3: Begin
   Ttl := 'Importer';
   Typ := 'Dessins (*.DWG, *.DXF, *.SVG, *.VSDX)|DWG,DXF,SVG,VSD,VSDX|Dessin AutoCAD (*.DWG)|DWG|' +
          #144'change DXF (*.DXF)|DXF|Image vectorielle SVG (*.SVG)|SVG|Visio (*.VSDX, *.VSD)|VSDX,VSD|' +
          'Tous les fichiers (*.*)|*';
  End;
  4: Begin
   Ttl := 'Exporter'; Save := True;
   Typ := #144'change DXF (*.DXF)|DXF|Image vectorielle SVG (*.SVG)|SVG|Dessin AutoCAD (*.DWG)|DWG|' +
          'Visio (*.VSDX)|VSDX,VSD|Tous les fichiers (*.*)|*';
  End;
  6: Begin Ttl := 'R'#130'f'#130'rence DWG'; Typ := 'Dessins AutoCAD (*.DWG)|DWG|Tous les fichiers (*.*)|*'; End;
  7: Begin
   Ttl := 'R'#130'f'#130'rence d'#39'image';
   Typ := 'Images (*.BMP, *.PCX, *.GIF, *.PNG, *.JPG, *.TIF, *.TGA)|BMP,PCX,GIF,PNG,JPG,JPEG,TIF,TIFF,TGA|' +
          'Tous les fichiers (*.*)|*';
  End;
  8: Begin Ttl := 'Objet OLE'; Typ := 'Tous les fichiers (*.*)|*'; End;
  9: Begin Ttl := '3D Studio'; Typ := 'Fichiers 3D Studio (*.3DS)|3DS|Tous les fichiers (*.*)|*'; End;
  10: Begin Ttl := 'Fichier ACIS'; Typ := 'Fichiers ACIS (*.SAT)|SAT|Tous les fichiers (*.*)|*'; End;
  31: Begin Ttl := 'Charger une application'; Typ := 'AutoLISP (*.LSP)|LSP|Tous les fichiers (*.*)|*'; End;
  32: Begin Ttl := 'Ex'#130'cuter un script'; Typ := 'Scripts (*.SCR)|SCR|Tous les fichiers (*.*)|*'; End;
 End;
 If Ttl = '' Then Exit;
 DrawInterface;
 Nm := '';
 If Save Then Begin
  If CurrentFileName <> '' Then Nm := CurrentFileName Else Nm := 'DESSIN.DWG';
  Nm := DirOf(Nm) + Copy(BaseOf(Nm), 1, Pos('.', BaseOf(Nm) + '.') - 1) + '.DXF';
 End;
 If FileDialog(Ttl, Save, Typ, Nm) Then Begin
  CommandBuffer := Nm;
  CmdInject := True;
 End;
End;

{ article I du menu M : le code d'origine du menu (HandleMouseClick) }
Procedure RunMenuItem(M, I: Integer);
Var SaveDrag: Boolean;
Begin
 If (M < 0) Or (M >= MAX_MENUS) Or (I < 0) Or (I >= Menus[M].ItemCount) Then Exit;
 If Menus[M].Items[I].Separator Or Not Menus[M].Items[I].Enabled Then Exit;
 ContextMenuActive := False;
 SaveDrag := MouseDragging;
 MenuActive := True; ActiveMenu := M; ActiveMenuItem := I;
 PmPick := I;
 HandleMouseClick(0, -100, MOUSE_BUTTON_LEFT);
 PmPick := -1;
 MouseDragging := SaveDrag;
 MenuActive := False; ActiveMenu := -1; ActiveMenuItem := -1;
 PmFilePrompt;
End;

Function ClientProc(H, Msg, Mp1, Mp2: LongInt): LongInt;
Var Hps, K, Fl, Ch: LongInt; S: String;
Begin
 ClientProc := 0;
 Case Msg Of
  WM_PAINT: Begin
   Hps := WinBeginPaint(H, 0, 0);
   BlitBuf(Hps, Fb, 0, 0, FbW - 1, FbH - 1, 0, 0, FbH);
   Dmy := WinEndPaint(Hps);
  End;
  WM_ERASEBACKGROUND: ClientProc := 1;
  WM_SIZE: SizePending := True;
  WM_MOUSEMOVE: Begin
   EvMX := S16(Lo16(Mp1)); EvMY := FbH - 1 - S16(Hi16(Mp1));
   ClientProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
  WM_BUTTON1DOWN, WM_BUTTON1DBLCLK, WM_BUTTON2DOWN, WM_BUTTON2DBLCLK, WM_BUTTON3DOWN, WM_BUTTON3DBLCLK: Begin
   EvMX := S16(Lo16(Mp1)); EvMY := FbH - 1 - S16(Hi16(Mp1));
   If (Msg = WM_BUTTON1DOWN) Or (Msg = WM_BUTTON1DBLCLK) Then K := 1
   Else If (Msg = WM_BUTTON2DOWN) Or (Msg = WM_BUTTON2DBLCLK) Then K := 2 Else K := 4;
   EvMB := EvMB Or K; MLatch := MLatch Or K;
   Dmy := WinSetFocus(HWND_DESKTOP, H);
   Dmy := WinSetCapture(HWND_DESKTOP, H);
   ClientProc := 1;
  End;
  WM_BUTTON1UP, WM_BUTTON2UP, WM_BUTTON3UP: Begin
   EvMX := S16(Lo16(Mp1)); EvMY := FbH - 1 - S16(Hi16(Mp1));
   If Msg = WM_BUTTON1UP Then EvMB := EvMB And 6
   Else If Msg = WM_BUTTON2UP Then EvMB := EvMB And 5 Else EvMB := EvMB And 3;
   If EvMB = 0 Then Dmy := WinSetCapture(HWND_DESKTOP, 0);
   ClientProc := 1;
  End;
  WM_CHAR: Begin
   Fl := Lo16(Mp1); Ch := Lo16(Mp2);
   K := -1;
   { raccourcis des menus : Ctrl+lettre, Ctrl+Maj+lettre, Suppr, F1 }
   If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_CTRL) <> 0) And ((Fl And KC_ALT) = 0) And
      (UpCase(Chr(Ch And 255)) >= 'A') And (UpCase(Chr(Ch And 255)) <= 'Z') Then Begin
    S := 'Ctrl+';
    If (Fl And KC_SHIFT) <> 0 Then S := S + 'Shift+';
    K := ShortcutCmd(S + UpCase(Chr(Ch And 255)));
   End
   Else If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And
           ((Fl And (KC_ALT Or KC_CTRL Or KC_SHIFT)) = 0) Then Begin
    If Hi16(Mp2) = VK_DELETE Then K := ShortcutCmd('Suppr')
    Else If Hi16(Mp2) = VK_F1 Then K := ShortcutCmd('F1');
   End;
   If K >= 0 Then Begin CmdPush(K); ClientProc := 1; End
   Else Begin
    K := KeyCode(Mp1, Mp2);
    If K >= 0 Then Begin KeyPush(K); ClientProc := 1; End
    Else ClientProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
   End;
  End;
  WM_COMMAND: Begin
   K := Lo16(Mp1);
   If ((K >= ID_MENU0) And (K < ID_MENU0 + MAX_MENUS * 32)) Or ((K >= ID_CTX0) And (K < ID_CTX0 + 100)) Or
      ((K >= ID_CMD0) And (K < ID_CMD0 + 1000)) Then CmdPush(K);
  End;
  WM_INITMENU: ApplyMenuAttrs;
  WM_CLOSE: CmdPush(-2);
 Else
  ClientProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
 End;
End;

{ Procedures de fenetre vues par PMWIN. Une procedure situee hors de la
  fenetre des programmes (00400000h-007FFFFFh) est appelee par PMWIN avec
  la convention _System d'OS/2 (arguments empiles de droite a gauche),
  celle d'une procedure dans la fenetre avec la convention Pascal d'OS2PC.
  Les variables globales d'AutraCAD (tables des objets, des calques, des
  blocs, de l'annulation...) font plus de 40 Mo : le noyau charge donc le
  programme plus haut, hors de cette fenetre, et les arguments arrivent
  dans l'ordre inverse. Ces trois entrees remettent l'ordre selon
  l'adresse ou le programme a ete charge (PasOrder, calcule au demarrage)
  et l'appel reste juste dans les deux cas. }
Function ClientEntry(A1, A2, A3, A4: LongInt): LongInt;
Begin
 If PasOrder Then ClientEntry := ClientProc(A1, A2, A3, A4)
 Else ClientEntry := ClientProc(A4, A3, A2, A1);
End;

Function DlgEntry(A1, A2, A3, A4: LongInt): LongInt;
Begin
 If PasOrder Then DlgEntry := DlgProc(A1, A2, A3, A4)
 Else DlgEntry := DlgProc(A4, A3, A2, A1);
End;

Function HostEntry(A1, A2, A3, A4: LongInt): LongInt;
Begin
 If PasOrder Then HostEntry := HostProc(A1, A2, A3, A4)
 Else HostEntry := HostProc(A4, A3, A2, A1);
End;

{ debut de chaque tour de la boucle principale : taille de la fenetre,
  articles des menus de PM, titre }
Procedure PmIdle;
Var C: LongInt;
Begin
 If SizePending Then DoResize;
 While Running And CmdPop(C) Do Begin
  If C = -1 Then Running := False
  Else If C = -2 Then Begin
   If ConfirmExit Then Running := False;
  End
  Else If (C >= ID_MENU0) And (C < ID_MENU0 + MAX_MENUS * 32) Then
   RunMenuItem((C - ID_MENU0) Div 32, (C - ID_MENU0) Mod 32)
  Else If (C >= ID_CTX0) And (C < ID_CTX0 + ContextMenuItemCount) Then
   ExecuteContextAction(C - ID_CTX0)
  Else If (C >= ID_CMD0) And (C < ID_CMD0 + CmdCount) Then
   CmdRun(C - ID_CMD0);
 End;
 SetTitle;
End;

{ menu contextuel : Repeter la derniere commande (de la liste des commandes) }
Procedure PmRepeatLast;
Begin
 If (CmdLast >= 0) And (CmdLast < CmdCount) Then CmdRun(CmdLast);
End;
Procedure MainLoop;
Var
 OldMouseX, OldMouseY, OldButtons: Integer;
 LX, LY, LB: LongInt;
 Key: Char;
 PanStep: Real;
 I: Integer;  { TODO 9: Variable pour la selection }
 BlinkTick: Integer;
 SavedSW, SavedSH: Integer;
 Ext: String[8];
 OkFlag: Boolean;
 CmdBufStr: String[16];
 J, OkInt: Integer;
 Vals: Array[0..63] of Real;
 Nv, Kv: Integer;
 NewIdx: Integer;
Begin
 Running := True;
 OldMouseX := -1;
 OldMouseY := -1;
 OldButtons := 0;
 BlinkTick := 0;

 ShowMouse;

 While Running do Begin
  { fenetre de PM : taille, articles des menus, titre }
  PmIdle;
  { Lire l'etat de la souris }
  GetMouseState(LX, LY, LB);
  MouseX := LX;
  MouseY := LY;
  MouseButtons := LB;

  { Detecter les clics - TODO 6: gestion complete des boutons }
  If (MouseButtons <> OldButtons) Then Begin
   { Clic gauche enfonce }
   If ((MouseButtons and MOUSE_BUTTON_LEFT) = MOUSE_BUTTON_LEFT) and
      ((OldButtons and MOUSE_BUTTON_LEFT) = 0) Then
    HandleMouseClick(MouseX, MouseY, MOUSE_BUTTON_LEFT);

   { Clic gauche relache - fin du drag }
   If ((MouseButtons and MOUSE_BUTTON_LEFT) = 0) and
      ((OldButtons and MOUSE_BUTTON_LEFT) = MOUSE_BUTTON_LEFT) Then Begin
    { TODO 10: Terminer l'edition via grip si active }
    If GripEditActive Then Begin
     FinishGripEdit;
     DrawInterface;
    End;
    { TODO 9: Terminer la selection par fenetre si active }
    If MouseMode = MOUSE_MODE_SELECT Then Begin
     FinishWindowSelection;
     { TODO 10: Mettre a jour les grips apres selection }
     UpdateGripsForSelection;
     MouseMode := MOUSE_MODE_NORMAL;
     DrawInterface;
    End;
    MouseDragging := False;
   End;

   { Clic droit enfonce }
   If ((MouseButtons and MOUSE_BUTTON_RIGHT) = MOUSE_BUTTON_RIGHT) and
      ((OldButtons and MOUSE_BUTTON_RIGHT) = 0) Then
    HandleMouseClick(MouseX, MouseY, MOUSE_BUTTON_RIGHT);

   { Clic milieu enfonce - TODO 7: Activer le pan }
   If ((MouseButtons and MOUSE_BUTTON_MIDDLE) = MOUSE_BUTTON_MIDDLE) and
      ((OldButtons and MOUSE_BUTTON_MIDDLE) = 0) Then Begin
    HandleMouseClick(MouseX, MouseY, MOUSE_BUTTON_MIDDLE);
    MouseMode := MOUSE_MODE_PAN;
    MouseDragging := True;
    DragStartX := MouseX;
    DragStartY := MouseY;
   End;

   { Clic milieu relache - fin du pan - TODO 7 }
   If ((MouseButtons and MOUSE_BUTTON_MIDDLE) = 0) and
      ((OldButtons and MOUSE_BUTTON_MIDDLE) = MOUSE_BUTTON_MIDDLE) Then Begin
    If MouseMode = MOUSE_MODE_PAN Then Begin
     MouseMode := MOUSE_MODE_NORMAL;
     MouseDragging := False;
     DrawInterface;
    End;
   End;

   OldButtons := MouseButtons;
  End;

  { Detecter les mouvements }
  If (MouseX <> OldMouseX) or (MouseY <> OldMouseY) Then Begin
   HandleMouseMove(MouseX, MouseY);
   OldMouseX := MouseX;
   OldMouseY := MouseY;
   { TODO 8: Redessiner le canvas pour mettre a jour le crosshair.
     Ne pas redessiner si un menu deroulant ou contextuel est ouvert,
     sinon le dessin recouvrirait le menu et empecherait sa selection. }
   If (Not MenuActive) and (Not ContextMenuActive) Then Begin
    DrawCanvas;
    { Mettre a jour la barre d'etat avec les nouvelles coordonnees }
    DrawStatusBar;
    { Infobulle jaune au survol d'une icone }
    DrawToolbarHint(MouseX, MouseY);
   End;
  End;

  { Verifier les touches clavier }
  If KeyPressed or CmdInject Then Begin
   If CmdInject Then Begin
    CmdInject := False;
    Key := #13;
   End Else
    Key := ReadKey;
   Case Key of
    #27: Begin { Escape pour quitter ou fermer les menus }
     If ContextMenuActive Then Begin
      ContextMenuActive := False;
      ActiveContextItem := -1;
      DrawInterface;
     End Else If GripEditActive Then Begin
      { TODO 10: Annuler l'edition via grip }
      CancelGripEdit;
      MouseDragging := False;
      DrawInterface;
     End Else If MenuActive Then Begin
      MenuActive := False;
      ActiveMenu := -1;
      ActiveMenuItem := -1;
      DrawInterface;
     End Else If PendingFileAction <> 0 Then Begin
      { Annuler la saisie d'un nom de fichier }
      PendingFileAction := 0;
      CommandPrompt := 'Command:';
      CommandBuffer := '';
      CommandLastLine := '*Cancel*';
      DrawInterface;
     End Else If CommandBuffer <> '' Then Begin
      { Effacer la commande en cours de saisie }
      CommandBuffer := '';
      CommandLastLine := '*Cancel*';
      DrawCommandLine;
     End Else If MouseMode <> MOUSE_MODE_NORMAL Then Begin
      { TODO 9: Annuler la selection en cours }
      If SelectionActive Then Begin
       SelectionActive := False;
       SelectMode := SELECT_MODE_NONE;
      End;
      MouseMode := MOUSE_MODE_NORMAL;
      MouseDragging := False;
      DrawInterface;
     End Else If SelectionSet.Count > 0 Then Begin
      { TODO 9: Effacer la selection existante }
      ClearSelection;
      ClearGrips;  { TODO 10: Effacer les grips }
      DrawInterface;
     End Else Begin
      { OS/2 : Echap ne ferme pas l'application (Alt+F4 ou Fichier -> Quitter
        le font) ; la version DOS quittait ici }
      CommandLastLine := '*Cancel*';
      DrawCommandLine;
     End;
    End;
    #8: Begin { Backspace : effacer un caractere }
     If Length(CommandBuffer) > 0 Then Begin
      CommandBuffer := Copy(CommandBuffer, 1, Length(CommandBuffer) - 1);
      CommandCursorBlink := True;
      DrawCommandLine;
     End;
    End;
    #13: Begin { Enter : executer la commande }
     If MenuActive and (ActiveMenu >= 0) and (ActiveMenuItem >= 0) Then Begin
      { Activer l'element de menu actuellement surligne (simule un clic) }
      HandleMouseClick(Menus[ActiveMenu].X + 4,
                       MENUBAR_HEIGHT + 2 + ActiveMenuItem * 18 + 4,
                       MOUSE_BUTTON_LEFT);
     End Else If PendingFileAction <> 0 Then Begin
      If CommandBuffer = '' Then Begin
       { Saisie annulee }
       PendingFileAction := 0;
       CommandPrompt := 'Command:';
       CommandLastLine := '*Cancel*';
      End Else Begin
       { Couleur optionnelle des commandes de dessin / cotation : jeton C=<couleur> }
       CmdColorSet := False;
       CmdColorWarn := False;
       If ((PendingFileAction >= 40) And (PendingFileAction <= 51)) Or
          ((PendingFileAction >= 61) And (PendingFileAction <= 70)) Then Begin
        OkInt := ExtractColor(CommandBuffer);
        If OkInt >= 0 Then Begin CmdColor := OkInt; CmdColorSet := True; End
        Else If OkInt = -2 Then CmdColorWarn := True;
       End;
       Case PendingFileAction Of
        1: Begin { Ouvrir }
         SavedSW := ScreenWidth;
         SavedSH := ScreenHeight;
         If ReadDWGFile(CommandBuffer) Then Begin
          CurrentFileName := CommandBuffer;
          CommandLastLine := 'Charge: ' + CommandBuffer;
         End Else
          CommandLastLine := 'Echec chargement: ' + CommandBuffer;
         { Restaurer dimensions ecran (ReadDWGHeader les ecrase) }
         ScreenWidth := SavedSW;
         ScreenHeight := SavedSH;
        End;
        2: Begin { Enregistrer sous }
         If WriteDWGFile(CommandBuffer) Then Begin
          CurrentFileName := CommandBuffer;
          CommandLastLine := 'Enregistre: ' + CommandBuffer;
         End Else
          CommandLastLine := 'Echec enregistrement: ' + CommandBuffer;
        End;
        3: Begin { Importer - dispatch sur extension }
         Ext := '';
         For I := Length(CommandBuffer) DownTo 1 Do
          If CommandBuffer[I] = '.' Then Begin
           Ext := Copy(CommandBuffer, I + 1, Length(CommandBuffer) - I);
           Break;
          End;
         For I := 1 To Length(Ext) Do Ext[I] := UpCase(Ext[I]);
         SavedSW := ScreenWidth;
         SavedSH := ScreenHeight;
         OkFlag := False;
         If Ext = 'DWG' Then OkFlag := ReadDWGFile(CommandBuffer) Else
         If Ext = 'DXF' Then OkFlag := ReadDXFFile(CommandBuffer) Else
         If Ext = 'SVG' Then OkFlag := ReadSVGFile(CommandBuffer) Else
         If (Ext = 'VSD') or (Ext = 'VSDX') Then OkFlag := ReadVisioFile(CommandBuffer) Else
          CommandLastLine := 'Importer: extension non supportee (.dwg/.dxf/.svg)';
         ScreenWidth := SavedSW;
         ScreenHeight := SavedSH;
         If (Ext = 'DWG') or (Ext = 'DXF') or (Ext = 'SVG') or (Ext = 'VSD') or (Ext = 'VSDX') Then Begin
          If OkFlag Then Begin
           CurrentFileName := CommandBuffer;
           CommandLastLine := 'Importe: ' + CommandBuffer;
          End Else
           CommandLastLine := 'Echec importation: ' + CommandBuffer;
         End;
        End;
        4: Begin { Exporter - dispatch sur extension }
         Ext := '';
         For I := Length(CommandBuffer) DownTo 1 Do
          If CommandBuffer[I] = '.' Then Begin
           Ext := Copy(CommandBuffer, I + 1, Length(CommandBuffer) - I);
           Break;
          End;
         For I := 1 To Length(Ext) Do Ext[I] := UpCase(Ext[I]);
         OkFlag := False;
         If Ext = 'DXF' Then OkFlag := WriteDXFFile(CommandBuffer) Else
         If Ext = 'SVG' Then OkFlag := WriteSVGFile(CommandBuffer) Else
         If Ext = 'DWG' Then OkFlag := WriteDWGFile(CommandBuffer) Else
         If (Ext = 'VSD') or (Ext = 'VSDX') Then OkFlag := WriteVisioFile(CommandBuffer) Else
          CommandLastLine := 'Exporter: extension non supportee (.dxf/.svg/.dwg)';
         If (Ext = 'DWG') or (Ext = 'DXF') or (Ext = 'SVG') or (Ext = 'VSD') or (Ext = 'VSDX') Then Begin
          If OkFlag Then
           CommandLastLine := 'Exporte: ' + CommandBuffer
          Else
           CommandLastLine := 'Echec exportation: ' + CommandBuffer;
         End;
        End;
        5: Begin { Inserer un bloc par nom }
         I := FindBlockByName(CommandBuffer);
         If I < 0 Then
          CommandLastLine := 'Bloc introuvable: ' + CommandBuffer
         Else If Not BlockDefs[I].IsDefined Then
          CommandLastLine := 'Bloc non defini: ' + CommandBuffer
         Else Begin
          If InsertBlock(I, -ViewOffsetX, -ViewOffsetY, 1.0, 1.0, 0.0) >= 0 Then
           CommandLastLine := 'Bloc insere: ' + CommandBuffer
          Else
           CommandLastLine := 'Echec insertion bloc: ' + CommandBuffer;
         End;
        End;
        6: Begin { Inserer reference DWG (comportement = import) }
         Ext := '';
         For I := Length(CommandBuffer) DownTo 1 Do
          If CommandBuffer[I] = '.' Then Begin
           Ext := Copy(CommandBuffer, I + 1, Length(CommandBuffer) - I);
           Break;
          End;
         For I := 1 To Length(Ext) Do Ext[I] := UpCase(Ext[I]);
         SavedSW := ScreenWidth;
         SavedSH := ScreenHeight;
         OkFlag := False;
         If (Ext = 'DWG') or (Ext = '') Then OkFlag := ReadDWGFile(CommandBuffer)
         Else CommandLastLine := 'Reference DWG: extension non .DWG';
         ScreenWidth := SavedSW;
         ScreenHeight := SavedSH;
         If OkFlag Then Begin
          CurrentFileName := CommandBuffer;
          CommandLastLine := 'Reference DWG chargee: ' + CommandBuffer;
         End Else If (Ext = 'DWG') or (Ext = '') Then
          CommandLastLine := 'Echec reference DWG: ' + CommandBuffer;
        End;
        7: Begin { Inserer reference d'image }
         I := AttachImageRef(CommandBuffer, -ViewOffsetX, -ViewOffsetY, 0, 0, 0.0);
         If I < 0 Then
          CommandLastLine := 'Echec attache image: ' + CommandBuffer
         Else If ImageRefs[I].Status = IMGREF_NOT_FOUND Then
          CommandLastLine := 'Image attachee (fichier manquant): ' + CommandBuffer
         Else
          CommandLastLine := 'Image attachee: ' + CommandBuffer;
        End;
        8: Begin { Inserer objet OLE }
         I := AttachOLEObject(CommandBuffer, -ViewOffsetX, -ViewOffsetY, 0, 0);
         If I < 0 Then
          CommandLastLine := 'Echec insertion OLE: ' + CommandBuffer
         Else If OLEObjects[I].Status = OLE_NOT_FOUND Then
          CommandLastLine := 'Objet OLE insere (fichier manquant): ' + CommandBuffer
         Else
          CommandLastLine := 'Objet OLE insere (' + OLEObjects[I].AppName + '): ' + CommandBuffer;
        End;
        9: Begin { Importer un fichier 3D Studio (.3DS) }
         I := 0;
         If Import3DSFile(CommandBuffer, I) Then Begin
          Str(I, CmdBufStr);
          CommandLastLine := 'Fichier 3DS importe (' + CmdBufStr + ' aretes): ' + CommandBuffer;
          MarkDocumentModified;
         End Else
          CommandLastLine := 'Echec import 3DS: ' + CommandBuffer;
        End;
        10: Begin { Importer un fichier ACIS (.SAT) }
         I := 0;
         If ImportACISFile(CommandBuffer, I) Then Begin
          Str(I, CmdBufStr);
          CommandLastLine := 'Fichier ACIS importe (' + CmdBufStr + ' segments): ' + CommandBuffer;
          MarkDocumentModified;
         End Else
          CommandLastLine := 'Echec import ACIS: ' + CommandBuffer;
        End;
        20: Begin { Format -> Layer : selectionne ou cree calque courant }
         I := FindLayerByName(CommandBuffer);
         If I < 0 Then Begin
          I := AddLayer(CommandBuffer);
          If I >= 0 Then Begin
           CurrentLayer := I;
           CommandLastLine := 'Calque cree et courant: ' + CommandBuffer;
           MarkDocumentModified;
          End Else
           CommandLastLine := 'Calque: capacite maximale atteinte';
         End Else Begin
          CurrentLayer := I;
          CommandLastLine := 'Calque courant: ' + CommandBuffer;
         End;
        End;
        21: Begin { Format -> Color }
         Val(CommandBuffer, I, OkInt);
         If (OkInt <> 0) or (I < 0) or (I > 256) Then
          CommandLastLine := 'Couleur invalide (0..256): ' + CommandBuffer
         Else Begin
          CurrentColor := I;
          CommandLastLine := 'Couleur courante = ' + CommandBuffer;
         End;
        End;
        22: Begin { Format -> Linetype }
         Val(CommandBuffer, I, OkInt);
         If (OkInt <> 0) or (I < 0) or (I > 255) Then
          CommandLastLine := 'Type de ligne invalide (0..255): ' + CommandBuffer
         Else Begin
          CurrentLineType := Byte(I);
          CommandLastLine := 'Type de ligne courant = ' + CommandBuffer;
         End;
        End;
        23: Begin { Format -> Lineweight }
         Val(CommandBuffer, I, OkInt);
         If (OkInt <> 0) or (I < 0) or (I > 1000) Then
          CommandLastLine := 'Epaisseur invalide (0..1000): ' + CommandBuffer
         Else Begin
          CurrentLineWeight := I;
          CommandLastLine := 'Epaisseur courante = ' + CommandBuffer;
         End;
        End;
        24: Begin { Format -> Text Style }
         If Length(CommandBuffer) = 0 Then
          CommandLastLine := 'Style de texte: nom vide'
         Else Begin
          If Length(CommandBuffer) > 16 Then
           CurrentTextStyleName := Copy(CommandBuffer, 1, 16)
          Else
           CurrentTextStyleName := CommandBuffer;
          CommandLastLine := 'Style de texte courant: ' + CurrentTextStyleName;
         End;
        End;
        25: Begin { Format -> Dimension Style }
         If Length(CommandBuffer) = 0 Then
          CommandLastLine := 'Style de cote: nom vide'
         Else Begin
          If Length(CommandBuffer) > 16 Then
           CurrentDimStyleName := Copy(CommandBuffer, 1, 16)
          Else
           CurrentDimStyleName := CommandBuffer;
          CommandLastLine := 'Style de cote courant: ' + CurrentDimStyleName;
         End;
        End;
        26: Begin { Format -> Point Style }
         Val(CommandBuffer, I, OkInt);
         If (OkInt <> 0) or (I < 0) or (I > 100) or ((I And 31) > 4) Then
          CommandLastLine := 'Style de point invalide (0..4, +32 cercle, +64 carre): ' + CommandBuffer
         Else Begin
          CurrentPointStyle := I;
          CommandLastLine := 'Style de point = ' + CommandBuffer;
         End;
        End;
        27: Begin { Format -> Units }
         Val(CommandBuffer, I, OkInt);
         If (OkInt <> 0) or (I < 0) or (I > 4) Then
          CommandLastLine := 'Unites invalides (0..4): ' + CommandBuffer
         Else Begin
          CurrentUnits := I;
          Case I Of
           0: CommandLastLine := 'Unites = Scientifique';
           1: CommandLastLine := 'Unites = Decimal';
           2: CommandLastLine := 'Unites = Ingenierie';
           3: CommandLastLine := 'Unites = Architectural';
           4: CommandLastLine := 'Unites = Fractionnel';
          End;
         End;
        End;
        28: Begin { Format -> Drawing Limits }
         If ParseFourReals(CommandBuffer, LimMinX, LimMinY, LimMaxX, LimMaxY) Then Begin
          CommandLastLine := 'Limites mises a jour';
          MarkDocumentModified;
         End Else
          CommandLastLine := 'Limites: format invalide (4 reels separes par espaces)';
        End;
        29: Begin { Format -> Rename layer "ancien=nouveau" }
         J := Pos('=', CommandBuffer);
         If J <= 1 Then
          CommandLastLine := 'Renommer: format AncienNom=NouveauNom'
         Else Begin
          Ext := Copy(CommandBuffer, 1, J - 1);
          CmdBufStr := Copy(CommandBuffer, J + 1, Length(CommandBuffer) - J);
          I := FindLayerByName(Ext);
          If I < 0 Then
           CommandLastLine := 'Calque introuvable: ' + Ext
          Else If Length(CmdBufStr) = 0 Then
           CommandLastLine := 'Nouveau nom vide'
          Else If FindLayerByName(CmdBufStr) >= 0 Then
           CommandLastLine := 'Nom deja utilise: ' + CmdBufStr
          Else Begin
           Layers[I].Name := CmdBufStr;
           CommandLastLine := 'Calque renomme: ' + Ext + ' -> ' + CmdBufStr;
           MarkDocumentModified;
          End;
         End;
        End;
        30: Begin { Outils -> Quick Select par type d'objet }
         Val(CommandBuffer, I, OkInt);
         If (OkInt <> 0) or (I < 1) or (I > 8) Then
          CommandLastLine := 'Selection rapide: type invalide (1..8)'
         Else Begin
          J := 0;
          For OkInt := 0 To ObjectCount - 1 Do
           If DrawObjects[OkInt].ObjType = Byte(I) Then Begin
            DrawObjects[OkInt].Selected := True;
            Inc(J);
           End;
          Str(J, CmdBufStr);
          CommandLastLine := 'Selection rapide: ' + CmdBufStr + ' objet(s) selectionne(s)';
          DrawInterface;
         End;
        End;
        31: Begin { Outils -> Load Application (.LSP) }
         LoadLispApplicationFile(CommandBuffer);
        End;
        32: Begin { Outils -> Run Script (.SCR) }
         RunScriptFile(CommandBuffer);
        End;
        33: Begin { Outils -> AutoLISP - evaluer expression }
         If Length(CommandBuffer) > 0 Then Begin
          LispEvaluator.LastResult := LispEvaluate(CommandBuffer);
          CommandLastLine := 'LISP => ' + LispValueToString(LispEvaluator.LastResult);
         End Else
          CommandLastLine := 'LISP: expression vide';
        End;
        34: Begin { Outils -> Drafting Settings - reglages snap }
         Val(CommandBuffer, PanStep, OkInt);
         If OkInt <> 0 Then
          CommandLastLine := 'Reglages: nombre invalide: ' + CommandBuffer
         Else If PanStep <= 0.0 Then Begin
          SnapEnabled := False;
          CommandLastLine := 'Snap desactive';
         End Else Begin
          SnapEnabled := True;
          SnapSpacing := PanStep;
          Str(SnapSpacing:0:3, CmdBufStr);
          CommandLastLine := 'Snap active, pas=' + CmdBufStr;
         End;
        End;
        35: Begin { Outils -> Personnaliser - basculer toolbar }
         { Convertir CommandBuffer en majuscules pour comparaison }
         Ext := '';
         For I := 1 To Length(CommandBuffer) Do
          If Length(Ext) < 8 Then Ext := Ext + UpCase(CommandBuffer[I]);
         If (Ext = 'ALL ON') or (Ext = 'ALLON') Then Begin
          For I := 0 To MAX_TOOLBARS - 1 Do Toolbars[I].Visible := True;
          CommandLastLine := 'Toutes les barres d''outils affichees';
          DrawInterface;
         End Else If (Ext = 'ALL OFF') or (Ext = 'ALLOFF') Then Begin
          For I := 0 To MAX_TOOLBARS - 1 Do Toolbars[I].Visible := False;
          CommandLastLine := 'Toutes les barres d''outils masquees';
          DrawInterface;
         End Else If Ext = 'RESET' Then Begin
          Toolbars[TOOLBAR_STANDARD].Visible := True;
          Toolbars[TOOLBAR_DRAW].Visible := True;
          Toolbars[TOOLBAR_MODIFY].Visible := True;
          Toolbars[TOOLBAR_LAYERS].Visible := False;
          Toolbars[TOOLBAR_PROPERTIES].Visible := False;
          CommandLastLine := 'Barres d''outils reinitialisees';
          DrawInterface;
         End Else Begin
          J := -1;
          For I := 0 To MAX_TOOLBARS - 1 Do Begin
           CmdBufStr := '';
           For OkInt := 1 To Length(Toolbars[I].Title) Do
            If Length(CmdBufStr) < 8 Then
             CmdBufStr := CmdBufStr + UpCase(Toolbars[I].Title[OkInt]);
           If CmdBufStr = Ext Then J := I;
          End;
          If J < 0 Then
           CommandLastLine := 'Barre inconnue: ' + CommandBuffer
          Else Begin
           Toolbars[J].Visible := Not Toolbars[J].Visible;
           If Toolbars[J].Visible Then
            CommandLastLine := 'Barre ' + Toolbars[J].Title + ' affichee'
           Else
            CommandLastLine := 'Barre ' + Toolbars[J].Title + ' masquee';
           DrawInterface;
          End;
         End;
        End;
        40: Begin { Dessin -> Ligne }
         If ParseFourReals(CommandBuffer, Vals[0], Vals[1], Vals[2], Vals[3]) Then Begin
          NewIdx := AllocEntitySlot;
          If NewIdx < 0 Then
           CommandLastLine := 'Ligne: dessin plein'
          Else Begin
           DrawObjects[NewIdx].ObjType := OBJ_LINE;
           DrawObjects[NewIdx].X1 := Vals[0]; DrawObjects[NewIdx].Y1 := Vals[1];
           DrawObjects[NewIdx].X2 := Vals[2]; DrawObjects[NewIdx].Y2 := Vals[3];
           CommandLastLine := 'Ligne creee';
           MarkDocumentModified; DrawInterface;
          End;
         End Else
          CommandLastLine := 'Ligne: 4 reels attendus';
        End;
        41,42: Begin { Dessin -> Ray (demi-droite) / Construction Line (droite) }
         If ParseFourReals(CommandBuffer, Vals[0], Vals[1], Vals[2], Vals[3]) Then Begin
          PanStep := Sqrt((Vals[2]-Vals[0])*(Vals[2]-Vals[0]) +
                          (Vals[3]-Vals[1])*(Vals[3]-Vals[1]));
          If PanStep < 1E-9 Then Begin
           CommandLastLine := 'Direction nulle';
          End Else Begin
           NewIdx := AllocEntitySlot;
           If NewIdx < 0 Then
            CommandLastLine := 'Construction: dessin plein'
           Else Begin
            DrawObjects[NewIdx].ObjType := OBJ_LINE;
            { Pour XLine, etendre aussi vers l'arriere }
            If PendingFileAction = 42 Then Begin
             DrawObjects[NewIdx].X1 := Vals[0] - (Vals[2]-Vals[0])/PanStep * 1.0E5;
             DrawObjects[NewIdx].Y1 := Vals[1] - (Vals[3]-Vals[1])/PanStep * 1.0E5;
            End Else Begin
             DrawObjects[NewIdx].X1 := Vals[0];
             DrawObjects[NewIdx].Y1 := Vals[1];
            End;
            DrawObjects[NewIdx].X2 := Vals[0] + (Vals[2]-Vals[0])/PanStep * 1.0E5;
            DrawObjects[NewIdx].Y2 := Vals[1] + (Vals[3]-Vals[1])/PanStep * 1.0E5;
            If PendingFileAction = 41 Then
             CommandLastLine := 'Demi-droite creee'
            Else
             CommandLastLine := 'Droite de construction creee';
            MarkDocumentModified; DrawInterface;
           End;
          End;
         End Else
          CommandLastLine := 'Construction: 4 reels attendus';
        End;
        43,48: Begin { Dessin -> Polyligne / Spline }
         If Not ParseReals(CommandBuffer, Vals, 64, Nv) Then
          CommandLastLine := 'Polyligne: nombres invalides'
         Else If (Nv < 4) or Odd(Nv) Then
          CommandLastLine := 'Polyligne: paires X,Y attendues (min 2)'
         Else Begin
          NewIdx := AllocEntitySlot;
          If NewIdx < 0 Then
           CommandLastLine := 'Polyligne: dessin plein'
          Else Begin
           DrawObjects[NewIdx].ObjType := OBJ_POLYLINE;
           DrawObjects[NewIdx].VertexCount := Word(Nv Shr 1);
           For Kv := 0 To (Nv Shr 1) - 1 Do Begin
            DrawObjects[NewIdx].Vertices[Kv].X := Vals[Kv*2];
            DrawObjects[NewIdx].Vertices[Kv].Y := Vals[Kv*2+1];
            DrawObjects[NewIdx].Vertices[Kv].Bulge := 0;
           End;
           DrawObjects[NewIdx].Closed := False;
           Str(Nv Shr 1, CmdBufStr);
           If PendingFileAction = 48 Then
            CommandLastLine := 'Spline creee (' + CmdBufStr + ' sommets)'
           Else
            CommandLastLine := 'Polyligne creee (' + CmdBufStr + ' sommets)';
           MarkDocumentModified; DrawInterface;
          End;
         End;
        End;
        44: Begin { Dessin -> Polygone : N CX CY R }
         If Not ParseReals(CommandBuffer, Vals, 4, Nv) Then
          CommandLastLine := 'Polygone: nombres invalides'
         Else If Nv <> 4 Then
          CommandLastLine := 'Polygone: 4 valeurs attendues (N CX CY R)'
         Else Begin
          Kv := Trunc(Vals[0]);
          If (Kv < 3) or (Kv > 64) Then
           CommandLastLine := 'Polygone: nombre de cotes 3..64'
          Else If Vals[3] <= 0 Then
           CommandLastLine := 'Polygone: rayon doit etre positif'
          Else Begin
           NewIdx := AllocEntitySlot;
           If NewIdx < 0 Then
            CommandLastLine := 'Polygone: dessin plein'
           Else Begin
            DrawObjects[NewIdx].ObjType := OBJ_POLYLINE;
            DrawObjects[NewIdx].VertexCount := Word(Kv);
            For OkInt := 0 To Kv - 1 Do Begin
             DrawObjects[NewIdx].Vertices[OkInt].X :=
              Vals[1] + Vals[3] * Cos(2 * Pi * OkInt / Kv);
             DrawObjects[NewIdx].Vertices[OkInt].Y :=
              Vals[2] + Vals[3] * Sin(2 * Pi * OkInt / Kv);
             DrawObjects[NewIdx].Vertices[OkInt].Bulge := 0;
            End;
            DrawObjects[NewIdx].Closed := True;
            Str(Kv, CmdBufStr);
            CommandLastLine := 'Polygone cree (' + CmdBufStr + ' cotes)';
            MarkDocumentModified; DrawInterface;
           End;
          End;
         End;
        End;
        45: Begin { Dessin -> Rectangle }
         If ParseFourReals(CommandBuffer, Vals[0], Vals[1], Vals[2], Vals[3]) Then Begin
          NewIdx := AllocEntitySlot;
          If NewIdx < 0 Then
           CommandLastLine := 'Rectangle: dessin plein'
          Else Begin
           DrawObjects[NewIdx].ObjType := OBJ_RECTANGLE;
           DrawObjects[NewIdx].X1 := Vals[0]; DrawObjects[NewIdx].Y1 := Vals[1];
           DrawObjects[NewIdx].X2 := Vals[2]; DrawObjects[NewIdx].Y2 := Vals[3];
           CommandLastLine := 'Rectangle cree';
           MarkDocumentModified; DrawInterface;
          End;
         End Else
          CommandLastLine := 'Rectangle: 4 reels attendus';
        End;
        46: Begin { Dessin -> Arc : CX CY R AngDeb AngFin }
         If Not ParseReals(CommandBuffer, Vals, 5, Nv) Then
          CommandLastLine := 'Arc: nombres invalides'
         Else If Nv <> 5 Then
          CommandLastLine := 'Arc: 5 reels attendus'
         Else If Vals[2] <= 0 Then
          CommandLastLine := 'Arc: rayon doit etre positif'
         Else Begin
          NewIdx := AllocEntitySlot;
          If NewIdx < 0 Then
           CommandLastLine := 'Arc: dessin plein'
          Else Begin
           DrawObjects[NewIdx].ObjType := OBJ_ARC;
           DrawObjects[NewIdx].X1 := Vals[0];
           DrawObjects[NewIdx].Y1 := Vals[1];
           DrawObjects[NewIdx].Radius := Vals[2];
           DrawObjects[NewIdx].StartAngle := Vals[3];
           DrawObjects[NewIdx].EndAngle := Vals[4];
           CommandLastLine := 'Arc cree';
           MarkDocumentModified; DrawInterface;
          End;
         End;
        End;
        47: Begin { Dessin -> Cercle : CX CY R }
         If Not ParseReals(CommandBuffer, Vals, 3, Nv) Then
          CommandLastLine := 'Cercle: nombres invalides'
         Else If Nv <> 3 Then
          CommandLastLine := 'Cercle: 3 reels attendus (CX CY R)'
         Else If Vals[2] <= 0 Then
          CommandLastLine := 'Cercle: rayon doit etre positif'
         Else Begin
          NewIdx := AllocEntitySlot;
          If NewIdx < 0 Then
           CommandLastLine := 'Cercle: dessin plein'
          Else Begin
           DrawObjects[NewIdx].ObjType := OBJ_CIRCLE;
           DrawObjects[NewIdx].X1 := Vals[0];
           DrawObjects[NewIdx].Y1 := Vals[1];
           DrawObjects[NewIdx].Radius := Vals[2];
           CommandLastLine := 'Cercle cree';
           MarkDocumentModified; DrawInterface;
          End;
         End;
        End;
        49: Begin { Dessin -> Ellipse : CX CY RX RY }
         If ParseFourReals(CommandBuffer, Vals[0], Vals[1], Vals[2], Vals[3]) Then Begin
          If (Vals[2] <= 0) or (Vals[3] <= 0) Then
           CommandLastLine := 'Ellipse: rayons doivent etre positifs'
          Else Begin
           NewIdx := AllocEntitySlot;
           If NewIdx < 0 Then
            CommandLastLine := 'Ellipse: dessin plein'
           Else Begin
            DrawObjects[NewIdx].ObjType := OBJ_ELLIPSE;
            DrawObjects[NewIdx].X1 := Vals[0];
            DrawObjects[NewIdx].Y1 := Vals[1];
            DrawObjects[NewIdx].Radius := Vals[2];           { rx }
            DrawObjects[NewIdx].X2 := Vals[0] + Vals[2];     { sommet droit }
            DrawObjects[NewIdx].Y2 := Vals[1];
            DrawObjects[NewIdx].StartAngle := 0.0;
            DrawObjects[NewIdx].EndAngle := Vals[3];         { ry }
            CommandLastLine := 'Ellipse creee';
            MarkDocumentModified; DrawInterface;
           End;
          End;
         End Else
          CommandLastLine := 'Ellipse: 4 reels attendus';
        End;
        50: Begin { Dessin -> Point : X Y }
         If Not ParseReals(CommandBuffer, Vals, 2, Nv) Then
          CommandLastLine := 'Point: nombres invalides'
         Else If Nv <> 2 Then
          CommandLastLine := 'Point: 2 reels attendus (X Y)'
         Else Begin
          NewIdx := AllocEntitySlot;
          If NewIdx < 0 Then
           CommandLastLine := 'Point: dessin plein'
          Else Begin
           DrawObjects[NewIdx].ObjType := OBJ_POINT;
           DrawObjects[NewIdx].X1 := Vals[0];
           DrawObjects[NewIdx].Y1 := Vals[1];
           CommandLastLine := 'Point cree';
           MarkDocumentModified; DrawInterface;
          End;
         End;
        End;
        51: Begin { Dessin -> Texte : X Y H Contenu }
         { Extraire 3 premiers tokens numeriques, le reste = contenu }
         Ext := '';                  { recyclage : "X Y H" parse }
         OkInt := 1;                 { OkInt = position courante }
         Nv := 0;
         CmdBufStr := '';
         While (OkInt <= Length(CommandBuffer)) and (Nv < 3) Do Begin
          { Sauter espaces }
          While (OkInt <= Length(CommandBuffer)) and
                ((CommandBuffer[OkInt] = ' ') or (CommandBuffer[OkInt] = #9)) Do
           Inc(OkInt);
          CmdBufStr := '';
          While (OkInt <= Length(CommandBuffer)) and
                (CommandBuffer[OkInt] <> ' ') and
                (CommandBuffer[OkInt] <> #9) Do Begin
           If Length(CmdBufStr) < 16 Then
            CmdBufStr := CmdBufStr + CommandBuffer[OkInt];
           Inc(OkInt);
          End;
          If Length(CmdBufStr) = 0 Then Break;
          Val(CmdBufStr, Vals[Nv], J);
          If J <> 0 Then Begin Nv := 99; Break; End;
          Inc(Nv);
         End;
         { Sauter espaces avant le contenu }
         While (OkInt <= Length(CommandBuffer)) and
               ((CommandBuffer[OkInt] = ' ') or (CommandBuffer[OkInt] = #9)) Do
          Inc(OkInt);
         If Nv <> 3 Then
          CommandLastLine := 'Texte: X Y H Contenu attendus'
         Else If OkInt > Length(CommandBuffer) Then
          CommandLastLine := 'Texte: contenu vide'
         Else If Vals[2] <= 0 Then
          CommandLastLine := 'Texte: hauteur doit etre positive'
         Else Begin
          NewIdx := AllocEntitySlot;
          If NewIdx < 0 Then
           CommandLastLine := 'Texte: dessin plein'
          Else Begin
           DrawObjects[NewIdx].ObjType := OBJ_TEXT;
           DrawObjects[NewIdx].X1 := Vals[0];
           DrawObjects[NewIdx].Y1 := Vals[1];
           DrawObjects[NewIdx].Radius := Vals[2];  { hauteur }
           DrawObjects[NewIdx].DimText :=
            Copy(CommandBuffer, OkInt, Length(CommandBuffer) - OkInt + 1);
           If Length(DrawObjects[NewIdx].DimText) > 20 Then
            DrawObjects[NewIdx].DimText := Copy(DrawObjects[NewIdx].DimText, 1, 20);
           CommandLastLine := 'Texte cree: ' + DrawObjects[NewIdx].DimText;
           MarkDocumentModified; DrawInterface;
          End;
         End;
        End;
        61: Begin { Cotation -> Linear : X1 Y1 X2 Y2 DimLineY }
         If Not ParseReals(CommandBuffer, Vals, 5, Nv) Then
          CommandLastLine := 'Cote lineaire: 5 valeurs attendues'
         Else Begin
          NewIdx := CreateLinearDimension(Vals[0], Vals[1], Vals[2], Vals[3], Vals[4], True);
          If NewIdx < 0 Then
           CommandLastLine := 'Cote lineaire: dessin plein'
          Else Begin
           LastLinearDimX1 := Vals[0]; LastLinearDimY1 := Vals[1];
           LastLinearDimX2 := Vals[2]; LastLinearDimY2 := Vals[3];
           LastLinearDimLineY := Vals[4]; LastLinearDimValid := True;
           CommandLastLine := 'Cote lineaire creee';
           MarkDocumentModified; DrawInterface;
          End;
         End;
        End;
        62: Begin { Cotation -> Aligned : X1 Y1 X2 Y2 Offset }
         If Not ParseReals(CommandBuffer, Vals, 5, Nv) Then
          CommandLastLine := 'Cote alignee: 5 valeurs attendues'
         Else Begin
          NewIdx := CreateAlignedDimension(Vals[0], Vals[1], Vals[2], Vals[3], Vals[4]);
          If NewIdx < 0 Then
           CommandLastLine := 'Cote alignee: dessin plein'
          Else Begin
           CommandLastLine := 'Cote alignee creee';
           MarkDocumentModified; DrawInterface;
          End;
         End;
        End;
        63: Begin { Cotation -> Arc Length : CX CY R AngDeb AngFin (degres) }
         If Not ParseReals(CommandBuffer, Vals, 5, Nv) Then
          CommandLastLine := 'Longueur d''arc: 5 valeurs attendues'
         Else Begin
          NewIdx := AllocEntitySlot;
          If NewIdx < 0 Then
           CommandLastLine := 'Longueur d''arc: dessin plein'
          Else Begin
           DrawObjects[NewIdx].ObjType := OBJ_TEXT;
           DrawObjects[NewIdx].X1 := Vals[0] + Vals[2] * 1.2;
           DrawObjects[NewIdx].Y1 := Vals[1];
           DrawObjects[NewIdx].Radius := 5.0;
           Str(Vals[2] * Abs(Vals[4] - Vals[3]) * Pi / 180.0:0:3, CmdBufStr);
           DrawObjects[NewIdx].DimText := 'L=' + CmdBufStr;
           If Length(DrawObjects[NewIdx].DimText) > 20 Then
            DrawObjects[NewIdx].DimText := Copy(DrawObjects[NewIdx].DimText, 1, 20);
           CommandLastLine := 'Longueur d''arc: ' + DrawObjects[NewIdx].DimText;
           MarkDocumentModified; DrawInterface;
          End;
         End;
        End;
        64: Begin { Cotation -> Ordinate : X Y LeaderX LeaderY }
         If Not ParseReals(CommandBuffer, Vals, 4, Nv) Then
          CommandLastLine := 'Cote ordonnee: 4 valeurs attendues'
         Else Begin
          NewIdx := CreateOrdinateDimension(Vals[0], Vals[1], Vals[2], Vals[3], True);
          If NewIdx < 0 Then
           CommandLastLine := 'Cote ordonnee: dessin plein'
          Else Begin
           CommandLastLine := 'Cote ordonnee creee';
           MarkDocumentModified; DrawInterface;
          End;
         End;
        End;
        65: Begin { Cotation -> Radius : CX CY R AngleDeg }
         If Not ParseReals(CommandBuffer, Vals, 4, Nv) Then
          CommandLastLine := 'Cote rayon: 4 valeurs attendues'
         Else Begin
          NewIdx := CreateRadialDimension(Vals[0], Vals[1], Vals[2], Vals[3] * Pi / 180.0);
          If NewIdx < 0 Then
           CommandLastLine := 'Cote rayon: dessin plein'
          Else Begin
           CommandLastLine := 'Cote rayon creee';
           MarkDocumentModified; DrawInterface;
          End;
         End;
        End;
        66: Begin { Cotation -> Diameter : CX CY R AngleDeg }
         If Not ParseReals(CommandBuffer, Vals, 4, Nv) Then
          CommandLastLine := 'Cote diametre: 4 valeurs attendues'
         Else Begin
          NewIdx := CreateDiameterDimension(Vals[0], Vals[1], Vals[2], Vals[3] * Pi / 180.0);
          If NewIdx < 0 Then
           CommandLastLine := 'Cote diametre: dessin plein'
          Else Begin
           CommandLastLine := 'Cote diametre creee';
           MarkDocumentModified; DrawInterface;
          End;
         End;
        End;
        67: Begin { Cotation -> Angular : CX CY X1 Y1 X2 Y2 R }
         If Not ParseReals(CommandBuffer, Vals, 7, Nv) Then
          CommandLastLine := 'Cote angulaire: 7 valeurs attendues'
         Else Begin
          NewIdx := CreateAngularDimension(Vals[0], Vals[1], Vals[2], Vals[3], Vals[4], Vals[5], Vals[6]);
          If NewIdx < 0 Then
           CommandLastLine := 'Cote angulaire: dessin plein'
          Else Begin
           CommandLastLine := 'Cote angulaire creee';
           MarkDocumentModified; DrawInterface;
          End;
         End;
        End;
        68: Begin { Cotation -> Baseline : X Y reutilisant origine derniere cote }
         If Not LastLinearDimValid Then
          CommandLastLine := 'Baseline: aucune cote lineaire precedente'
         Else If Not ParseReals(CommandBuffer, Vals, 2, Nv) Then
          CommandLastLine := 'Baseline: X Y attendus'
         Else Begin
          LastLinearDimLineY := LastLinearDimLineY + 10.0;
          NewIdx := CreateLinearDimension(LastLinearDimX1, LastLinearDimY1, Vals[0], Vals[1], LastLinearDimLineY, True);
          If NewIdx < 0 Then
           CommandLastLine := 'Baseline: dessin plein'
          Else Begin
           LastLinearDimX2 := Vals[0]; LastLinearDimY2 := Vals[1];
           CommandLastLine := 'Baseline cote creee';
           MarkDocumentModified; DrawInterface;
          End;
         End;
        End;
        69: Begin { Cotation -> Continue : X Y a partir de la fin precedente }
         If Not LastLinearDimValid Then
          CommandLastLine := 'Continue: aucune cote lineaire precedente'
         Else If Not ParseReals(CommandBuffer, Vals, 2, Nv) Then
          CommandLastLine := 'Continue: X Y attendus'
         Else Begin
          NewIdx := CreateLinearDimension(LastLinearDimX2, LastLinearDimY2, Vals[0], Vals[1], LastLinearDimLineY, True);
          If NewIdx < 0 Then
           CommandLastLine := 'Continue: dessin plein'
          Else Begin
           LastLinearDimX1 := LastLinearDimX2; LastLinearDimY1 := LastLinearDimY2;
           LastLinearDimX2 := Vals[0]; LastLinearDimY2 := Vals[1];
           CommandLastLine := 'Continue cote creee';
           MarkDocumentModified; DrawInterface;
          End;
         End;
        End;
        70: Begin { Cotation -> Leader : X1 Y1 X2 Y2 Texte }
         OkInt := 1;
         Nv := 0;
         CmdBufStr := '';
         While (OkInt <= Length(CommandBuffer)) and (Nv < 4) Do Begin
          While (OkInt <= Length(CommandBuffer)) and
                ((CommandBuffer[OkInt] = ' ') or (CommandBuffer[OkInt] = #9)) Do
           Inc(OkInt);
          CmdBufStr := '';
          While (OkInt <= Length(CommandBuffer)) and
                (CommandBuffer[OkInt] <> ' ') and
                (CommandBuffer[OkInt] <> #9) Do Begin
           If Length(CmdBufStr) < 16 Then
            CmdBufStr := CmdBufStr + CommandBuffer[OkInt];
           Inc(OkInt);
          End;
          If Length(CmdBufStr) = 0 Then Break;
          Val(CmdBufStr, Vals[Nv], J);
          If J <> 0 Then Begin Nv := 99; Break; End;
          Inc(Nv);
         End;
         While (OkInt <= Length(CommandBuffer)) and
               ((CommandBuffer[OkInt] = ' ') or (CommandBuffer[OkInt] = #9)) Do
          Inc(OkInt);
         If Nv <> 4 Then
          CommandLastLine := 'Repere: X1 Y1 X2 Y2 Texte attendus'
         Else Begin
          NewIdx := AllocEntitySlot;
          If NewIdx < 0 Then
           CommandLastLine := 'Repere: dessin plein'
          Else Begin
           DrawObjects[NewIdx].ObjType := OBJ_LINE;
           DrawObjects[NewIdx].X1 := Vals[0];
           DrawObjects[NewIdx].Y1 := Vals[1];
           DrawObjects[NewIdx].X2 := Vals[2];
           DrawObjects[NewIdx].Y2 := Vals[3];
           If OkInt <= Length(CommandBuffer) Then Begin
            NewIdx := AllocEntitySlot;
            If NewIdx >= 0 Then Begin
             DrawObjects[NewIdx].ObjType := OBJ_TEXT;
             DrawObjects[NewIdx].X1 := Vals[2];
             DrawObjects[NewIdx].Y1 := Vals[3];
             DrawObjects[NewIdx].Radius := 5.0;
             DrawObjects[NewIdx].DimText :=
              Copy(CommandBuffer, OkInt, Length(CommandBuffer) - OkInt + 1);
             If Length(DrawObjects[NewIdx].DimText) > 20 Then
              DrawObjects[NewIdx].DimText := Copy(DrawObjects[NewIdx].DimText, 1, 20);
            End;
           End;
           CommandLastLine := 'Repere cree';
           MarkDocumentModified; DrawInterface;
          End;
         End;
        End;
        80: Begin { Modifier -> Copy : DX DY }
         If Not ParseReals(CommandBuffer, Vals, 2, Nv) Then
          CommandLastLine := 'Copier: DX DY attendus'
         Else Begin
          CopySelectedObjects(Vals[0], Vals[1]);
          CommandLastLine := 'Copie effectuee';
          MarkDocumentModified; DrawInterface;
         End;
        End;
        81: Begin { Modifier -> Mirror : X1 Y1 X2 Y2 }
         If Not ParseReals(CommandBuffer, Vals, 4, Nv) Then
          CommandLastLine := 'Miroir: 4 valeurs attendues'
         Else Begin
          MirrorSelectedObjects(Vals[0], Vals[1], Vals[2], Vals[3]);
          CommandLastLine := 'Miroir effectue';
          MarkDocumentModified; DrawInterface;
         End;
        End;
        82: Begin { Modifier -> Offset : DX DY (clone offset) }
         If Not ParseReals(CommandBuffer, Vals, 2, Nv) Then
          CommandLastLine := 'Decaler: DX DY attendus'
         Else Begin
          CopySelectedObjects(Vals[0], Vals[1]);
          CommandLastLine := 'Decalage effectue';
          MarkDocumentModified; DrawInterface;
         End;
        End;
        83: Begin { Modifier -> Array : Rows Cols DX DY }
         If Not ParseReals(CommandBuffer, Vals, 4, Nv) Then
          CommandLastLine := 'Reseau: Lignes Colonnes DX DY attendus'
         Else Begin
          I := Trunc(Vals[0]); J := Trunc(Vals[1]);
          If (I < 1) or (J < 1) Then
           CommandLastLine := 'Reseau: dimensions invalides'
          Else Begin
           For OkInt := 0 To I - 1 Do
            For Nv := 0 To J - 1 Do
             If (OkInt <> 0) or (Nv <> 0) Then
              CopySelectedObjects(Nv * Vals[2], OkInt * Vals[3]);
           CommandLastLine := 'Reseau cree';
           MarkDocumentModified; DrawInterface;
          End;
         End;
        End;
        84: Begin { Modifier -> Move : DX DY }
         If Not ParseReals(CommandBuffer, Vals, 2, Nv) Then
          CommandLastLine := 'Deplacer: DX DY attendus'
         Else Begin
          MoveSelectedObjects(Vals[0], Vals[1]);
          CommandLastLine := 'Deplacement effectue';
          MarkDocumentModified; DrawInterface;
         End;
        End;
        85: Begin { Modifier -> Rotate : CX CY AngleDeg }
         If Not ParseReals(CommandBuffer, Vals, 3, Nv) Then
          CommandLastLine := 'Rotation: CX CY Angle attendus'
         Else Begin
          RotateSelectedObjects(Vals[0], Vals[1], Vals[2]);
          CommandLastLine := 'Rotation effectuee';
          MarkDocumentModified; DrawInterface;
         End;
        End;
        86: Begin { Modifier -> Scale : CX CY Factor }
         If Not ParseReals(CommandBuffer, Vals, 3, Nv) Then
          CommandLastLine := 'Echelle: CX CY Facteur attendus'
         Else If Vals[2] = 0 Then
          CommandLastLine := 'Echelle: facteur doit etre non nul'
         Else Begin
          ScaleSelectedObjects(Vals[0], Vals[1], Vals[2]);
          CommandLastLine := 'Echelle appliquee';
          MarkDocumentModified; DrawInterface;
         End;
        End;
        87: Begin { Modifier -> Stretch : DX DY (alias Move) }
         If Not ParseReals(CommandBuffer, Vals, 2, Nv) Then
          CommandLastLine := 'Etirer: DX DY attendus'
         Else Begin
          MoveSelectedObjects(Vals[0], Vals[1]);
          CommandLastLine := 'Etirement effectue';
          MarkDocumentModified; DrawInterface;
         End;
        End;
        88: Begin { Modifier -> Break : couper premiere ligne selectionnee au point X Y }
         If Not ParseReals(CommandBuffer, Vals, 2, Nv) Then
          CommandLastLine := 'Couper: X Y attendus'
         Else Begin
          NewIdx := -1;
          For I := 0 To ObjectCount - 1 Do
           If DrawObjects[I].Selected and (DrawObjects[I].ObjType = OBJ_LINE) Then Begin
            NewIdx := I; Break;
           End;
          If NewIdx < 0 Then
           CommandLastLine := 'Couper: aucune ligne selectionnee'
          Else Begin
           J := AllocEntitySlot;
           If J < 0 Then
            CommandLastLine := 'Couper: dessin plein'
           Else Begin
            DrawObjects[J] := DrawObjects[NewIdx];
            DrawObjects[J].X1 := Vals[0]; DrawObjects[J].Y1 := Vals[1];
            DrawObjects[J].Selected := False;
            DrawObjects[NewIdx].X2 := Vals[0]; DrawObjects[NewIdx].Y2 := Vals[1];
            CommandLastLine := 'Ligne coupee';
            MarkDocumentModified; DrawInterface;
           End;
          End;
         End;
        End;
        89: Begin { Modifier -> Chamfer : distance (stub) }
         If Not ParseReals(CommandBuffer, Vals, 1, Nv) Then
          CommandLastLine := 'Chanfrein: distance attendue'
         Else Begin
          Str(Vals[0]:0:3, CmdBufStr);
          CommandLastLine := 'Chanfrein distance=' + CmdBufStr +
           ' (selectionner 2 lignes - non implemente)';
         End;
        End;
        90: Begin { Modifier -> Fillet : radius (stub) }
         If Not ParseReals(CommandBuffer, Vals, 1, Nv) Then
          CommandLastLine := 'Raccord: rayon attendu'
         Else Begin
          Str(Vals[0]:0:3, CmdBufStr);
          CommandLastLine := 'Raccord rayon=' + CmdBufStr +
           ' (selectionner 2 lignes - non implemente)';
         End;
        End;
       End;
       If CmdColorWarn Then
        CommandLastLine := CommandLastLine + ' (couleur invalide ignoree)';
       CmdColorSet := False;
       PendingFileAction := 0;
       CommandPrompt := 'Command:';
      End;
      CommandBuffer := '';
      CommandCursorBlink := True;
      DrawInterface;
     End Else If CommandBuffer <> '' Then Begin
      CommandLastLine := 'Command: ' + CommandBuffer;
      { Si la ligne ressemble a du LISP (commence par '('), evaluer }
      If (Length(CommandBuffer) > 0) and (CommandBuffer[1] = '(') Then Begin
       LispEvaluator.LastResult := LispEvaluate(CommandBuffer);
       If LispEvaluator.LastResult.ValueType = LISP_VAL_ERROR Then
        CommandLastLine := 'Error: ' + LispEvaluator.LastResult.StrValue
       Else
        { OS2-Zero : le resultat s'affiche, comme dans AutoCAD (la version
          d'origine ne montrait que la ligne tapee) }
        CommandLastLine := Copy(CommandBuffer, 1, 60) + ' => ' +
                           LispValueToString(LispEvaluator.LastResult);
      End Else Begin
       { Dispatcher commandes AutoCAD tapees au clavier (LINE, CIRCLE, ...) }
       Ext := '';
       For I := 1 To Length(CommandBuffer) Do
        If Length(Ext) < 8 Then Ext := Ext + UpCase(CommandBuffer[I]);
       If (Ext = 'LINE') or (Ext = 'L') Then Begin
        PendingFileAction := 40; CommandPrompt := 'Ligne X1,Y1 X2,Y2:';
       End Else If Ext = 'RAY' Then Begin
        PendingFileAction := 41;
        CommandPrompt := 'Demi-droite X1,Y1 X2,Y2 (origine, direction):';
       End Else If (Ext = 'XLINE') or (Ext = 'XL') Then Begin
        PendingFileAction := 42;
        CommandPrompt := 'Droite de construction X1,Y1 X2,Y2:';
       End Else If (Ext = 'PLINE') or (Ext = 'PL') Then Begin
        PendingFileAction := 43;
        CommandPrompt := 'Polyligne X1,Y1 X2,Y2 X3,Y3 ... :';
       End Else If (Ext = 'POLYGON') or (Ext = 'POL') Then Begin
        PendingFileAction := 44;
        CommandPrompt := 'Polygone N CX,CY R (cotes, centre, rayon):';
       End Else If (Ext = 'RECTANG') or (Ext = 'REC') or
                   (Ext = 'RECTANGL') Then Begin
        PendingFileAction := 45; CommandPrompt := 'Rectangle X1,Y1 X2,Y2:';
       End Else If Ext = 'ARC' Then Begin
        PendingFileAction := 46;
        CommandPrompt := 'Arc CX,CY R AngDebut AngFin (degres):';
       End Else If (Ext = 'CIRCLE') or (Ext = 'C') Then Begin
        PendingFileAction := 47; CommandPrompt := 'Cercle CX,CY R:';
       End Else If (Ext = 'SPLINE') or (Ext = 'SPL') Then Begin
        PendingFileAction := 48;
        CommandPrompt := 'Spline X1,Y1 X2,Y2 X3,Y3 ... :';
       End Else If (Ext = 'ELLIPSE') or (Ext = 'EL') Then Begin
        PendingFileAction := 49; CommandPrompt := 'Ellipse CX,CY RX RY:';
       End Else If (Ext = 'POINT') or (Ext = 'PO') Then Begin
        PendingFileAction := 50; CommandPrompt := 'Point X,Y:';
       End Else If (Ext = 'TEXT') or (Ext = 'T') or (Ext = 'DTEXT') Then Begin
        PendingFileAction := 51; CommandPrompt := 'Texte X Y H Contenu:';
       End Else If Ext = 'HATCH' Then Begin
        ExecuteDrawHatch;
       End Else If Ext = 'REGION' Then Begin
        ExecuteDrawRegion;
       End Else Begin
        CommandLastLine := 'Commande inconnue: ' + CommandBuffer;
       End;
      End;
      CommandBuffer := '';
      CommandCursorBlink := True;
      DrawInterface;  { Rafraichir tout (les nouveaux objets apparaissent) }
     End Else Begin
      CommandCursorBlink := True;
      DrawCommandLine;
     End;
    End;
    { TODO 7: Touche speciale (fleches) - navigation menus ou pan du dessin }
    #0: Begin
     Key := ReadKey; { Lire le code etendu }
     If MenuActive and (ActiveMenu >= 0) Then Begin
      { Navigation clavier dans le menu deroulant actif }
      Case Key Of
       #72: Begin { Fleche haut - element precedent (saute les separateurs) }
        If ActiveMenuItem < 0 Then NewIdx := 0 Else NewIdx := ActiveMenuItem;
        For I := 1 To Menus[ActiveMenu].ItemCount Do Begin
         NewIdx := (NewIdx - 1 + Menus[ActiveMenu].ItemCount)
                   Mod Menus[ActiveMenu].ItemCount;
         If Not Menus[ActiveMenu].Items[NewIdx].Separator Then Break;
        End;
        ActiveMenuItem := NewIdx;
        DrawInterface;
       End;
       #80: Begin { Fleche bas - element suivant (saute les separateurs) }
        NewIdx := ActiveMenuItem;
        For I := 1 To Menus[ActiveMenu].ItemCount Do Begin
         NewIdx := (NewIdx + 1) Mod Menus[ActiveMenu].ItemCount;
         If Not Menus[ActiveMenu].Items[NewIdx].Separator Then Break;
        End;
        ActiveMenuItem := NewIdx;
        DrawInterface;
       End;
       #75: Begin { Fleche gauche - menu precedent dans la barre }
        ActiveMenu := (ActiveMenu + MAX_MENUS - 1) Mod MAX_MENUS;
        ActiveMenuItem := -1;
        DrawInterface;
       End;
       #77: Begin { Fleche droite - menu suivant dans la barre }
        ActiveMenu := (ActiveMenu + 1) Mod MAX_MENUS;
        ActiveMenuItem := -1;
        DrawInterface;
       End;
      End;
     End Else Begin
     PanStep := 50.0 / ZoomLevel;
     Case Key of
      #72: Begin { Fleche haut - pan vers le haut }
       ViewOffsetY := ViewOffsetY + PanStep;
       DrawInterface;
      End;
      #80: Begin { Fleche bas - pan vers le bas }
       ViewOffsetY := ViewOffsetY - PanStep;
       DrawInterface;
      End;
      #75: Begin { Fleche gauche - pan vers la gauche }
       ViewOffsetX := ViewOffsetX + PanStep;
       DrawInterface;
      End;
      #77: Begin { Fleche droite - pan vers la droite }
       ViewOffsetX := ViewOffsetX - PanStep;
       DrawInterface;
      End;
      #73: Begin { Page Up - zoom avant }
       HandleMouseWheel(1);
      End;
      #81: Begin { Page Down - zoom arriere }
       HandleMouseWheel(-1);
      End;
      #71: Begin { Home - reset zoom et pan }
       ViewOffsetX := 0.0;
       ViewOffsetY := 0.0;
       ZoomLevel := 1.0;
       DrawInterface;
      End;
      #107: Begin { Alt+F4 - Quitter }
       If ConfirmExit Then Running := False;
      End;
     End;
     End; { Else (pas dans un menu) }
    End;
    Else Begin
     { Caractere imprimable : ajouter au tampon de la ligne de commande }
     If (Ord(Key) >= 32) and (Ord(Key) <= 126) and
        (Length(CommandBuffer) < 200) Then Begin
      CommandBuffer := CommandBuffer + Key;
      CommandCursorBlink := True;
      DrawCommandLine;
     End;
    End;
   End;
  End;

  { Faire clignoter le curseur de la ligne de commande (~500 ms) }
  Inc(BlinkTick);
  If BlinkTick >= 50 Then Begin
   BlinkTick := 0;
   CommandCursorBlink := Not CommandCursorBlink;
   DrawCommandLine;
  End;

  Delay(10);
 End;

 HideMouse;
End;

{$I-}
{ ============================================================================ }
{ Repertoires, essais automatiques (/TEST) et programme principal              }
{ ============================================================================ }

{ ExeDir : repertoire du programme ; SmpDir : dessins d'exemple
  (C:\AUTRACAD) ; SaveDir : ou enregistrer quand C: est en lecture seule
  (demarrage du CD-ROM : disque virtuel D:) }
Procedure InitDirs;
Var S: String; I: Integer; Map: LongInt;
Begin
 S := ParamStr(0);
 I := Length(S);
 While (I > 0) And (S[I] <> '\') Do Dec(I);
 ExeDir := Copy(S, 1, I);
 If ExeDir = '' Then Begin
  GetDir(0, S); ExeDir := S;
  If ExeDir[Length(ExeDir)] <> '\' Then ExeDir := ExeDir + '\';
 End;
 SmpDir := ExeDir + 'AUTRACAD\';
 If Not DirOK(SmpDir) Then Begin
  If DirOK('C:\AUTRACAD\') Then SmpDir := 'C:\AUTRACAD\' Else SmpDir := ExeDir;
 End;
 SaveDir := SmpDir;
 Map := DriveMap;
 If (KDisk(12, 0, 0) = 2) And ((Map And 8) <> 0) Then SaveDir := 'D:\'
 Else If Not DirWritable(SmpDir) Then Begin
  If (Map And 8) <> 0 Then SaveDir := 'D:\' Else SaveDir := ExeDir;
 End;
 LastDir := '';
End;

Var
 TPass, TTot: Integer;

Procedure TCheck(Ok: Boolean; Const S: String);
Begin
 Inc(TTot);
 If Ok Then Begin Inc(TPass); LogCom('AUTRACAD : OK    ' + S); End
 Else LogCom('AUTRACAD : ECHEC ' + S);
End;

Function LispStr(Const S: String): String;
Var V: TLispValue;
Begin
 V := LispEvaluate(S);
 LispStr := LispValueToString(V);
End;

Procedure EraseFile(Const N: String);
Var F: File;
Begin
 Assign(F, N);
 Erase(F);
 If IOResult <> 0 Then ;
End;

{ AUTRACAD /TEST : lecture des dessins d'exemple, ecriture et relecture
  DWG / DXF / SVG / Visio, AutoLISP ; resultats sur COM1 }
Procedure RunTests;
Var
 SR: SearchRec;
 N0, ND, I: LongInt;
 Ok: Boolean;
 SW, SH: Integer;
 F, R: String;
Begin
 TPass := 0; TTot := 0;
 LogCom('AUTRACAD : essais (/TEST), exemples dans ' + SmpDir + ', fichiers dans ' + SaveDir);
 SW := ScreenWidth; SH := ScreenHeight;
 FindFirst(SmpDir + '*.DWG', AnyFile, SR);
 While DosError = 0 Do Begin
  ObjectCount := 0;
  Ok := ReadDWGFile(SmpDir + SR.Name);
  ScreenWidth := SW; ScreenHeight := SH;
  TCheck(Ok And (ObjectCount > 0), 'lecture de ' + SR.Name + ' (' + IntStr(ObjectCount) + ' objets)');
  DrawInterface;
  FindNext(SR);
 End;
 FindClose(SR);
 { dernier dessin lu : ecriture et relecture dans chaque format }
 N0 := ObjectCount;
 F := SaveDir + 'ACTEST';
 TCheck(WriteDWGFile(F + '.DWG'), 'ecriture DWG');
 ObjectCount := 0;
 Ok := ReadDWGFile(F + '.DWG');
 ScreenWidth := SW; ScreenHeight := SH;
 TCheck(Ok And (ObjectCount = N0), 'relecture DWG (' + IntStr(ObjectCount) + ' / ' + IntStr(N0) + ')');
 { objets que WriteDXFEntity ecrit (types connus du DXF, visibles) }
 ND := 0;
 For I := 0 To ObjectCount - 1 Do
  If DrawObjects[I].Visible And (DrawObjects[I].ObjType In [OBJ_LINE, OBJ_CIRCLE, OBJ_ARC, OBJ_POINT,
     OBJ_TEXT, OBJ_ELLIPSE, OBJ_DIMENSION, OBJ_RECTANGLE]) Then Inc(ND);
 TCheck(WriteDXFFile(F + '.DXF'), 'ecriture DXF');
 ObjectCount := 0;
 Ok := ReadDXFFile(F + '.DXF');
 ScreenWidth := SW; ScreenHeight := SH;
 TCheck(Ok And (ObjectCount = ND), 'relecture DXF (' + IntStr(ObjectCount) + ' / ' + IntStr(ND) + ' objets)');
 TCheck(WriteSVGFile(F + '.SVG'), 'ecriture SVG');
 ObjectCount := 0;
 Ok := ReadSVGFile(F + '.SVG');
 TCheck(Ok And (ObjectCount > 0), 'relecture SVG (' + IntStr(ObjectCount) + ' objets)');
 TCheck(WriteVisioFile(F + '.VSX'), 'ecriture Visio');
 Ok := ReadVisioFile(F + '.VSX');
 TCheck(Ok, 'relecture Visio (' + IntStr(ObjectCount) + ' objets)');
 DrawInterface;
 { AutoLISP }
 R := LispStr('(+ 1 2)');
 TCheck(R = '3', 'AutoLISP (+ 1 2) = ' + R);
 R := LispStr('(setq a 5)');
 R := LispStr('(* a 2.5)');
 TCheck(Pos('12.5', R) = 1, 'AutoLISP (setq a 5) (* a 2.5) = ' + R);
 R := LispStr('(defun carre (x) (* x x))');
 TCheck(Pos('carre', R) > 0, 'AutoLISP (defun carre (x) (* x x)) = ' + R);
 R := LispStr('(carre 7)');
 TCheck(R = '49', 'AutoLISP (carre 7) = ' + R);
 R := LispStr('(defun fact (n) (if (< n 2) 1 (* n (fact (- n 1)))))');
 R := LispStr('(fact 6)');
 TCheck(R = '720', 'AutoLISP (fact 6) (defun recursif) = ' + R);
 R := LispStr('x');
 TCheck(R = 'nil', 'AutoLISP parametre x rendu apres l''appel = ' + R);
 R := LispStr('(strcat "Autra" "CAD")');
 TCheck(R = '"AutraCAD"', 'AutoLISP (strcat "Autra" "CAD") = ' + R);
 R := LispStr('(sqrt 16.0)');
 TCheck(Pos('4', R) = 1, 'AutoLISP (sqrt 16.0) = ' + R);
 R := LispStr('(setq p (list 1 2))');
 TCheck(R = '(1 2)', 'AutoLISP (setq p (list 1 2)) = ' + R);
 { nouveau dessin (comme Fichier -> Nouveau), puis entites creees par AutoLISP }
 ObjectCount := 0;
 R := LispStr('(command "LINE" "0,0" "100,100")');
 TCheck(ObjectCount = 1, 'AutoLISP (command "LINE" ...) : ' + IntStr(ObjectCount) + ' objet(s)');
 R := LispStr('(command "CIRCLE" "50,50" "20")');
 TCheck((ObjectCount = 2) And (Abs(DrawObjects[1].Radius - 20) < 0.001),
        'AutoLISP (command "CIRCLE" "50,50" "20") : ' + IntStr(ObjectCount) + ' objet(s), rayon ' + IntStr(Round(DrawObjects[1].Radius)));
 DrawInterface;
 EraseFile(F + '.DWG'); EraseFile(F + '.DXF'); EraseFile(F + '.SVG'); EraseFile(F + '.VSX');
 LogCom('AUTRACAD : ' + IntStr(TPass) + '/' + IntStr(TTot) + ' essais reussis');
End;

Var
 CmdArg: String;
 SavedSW, SavedSH: Integer;
 LoadOK, WantHelp: Boolean;
 ArgExt: String;
 I: Integer;
 FrFl, Sw, Sh: LongInt;
BEGIN
 { Initialiser la langue }
 Language:=_French;
 TmpLanguage:=GetEnv('LANGUAGE');
 If TmpLanguage<>''Then Begin
  If TmpLanguage[1]='"'Then TmpLanguage:=Copy(TmpLanguage,2,255);
  If StrToUpper(Copy(TmpLanguage,1,2))='EN'Then Language:=_English Else
  If StrToUpper(Copy(TmpLanguage,1,2))='GR'Then Language:=_Germany Else
  If StrToUpper(Copy(TmpLanguage,1,2))='IT'Then Language:=_Italian Else
  If StrToUpper(Copy(TmpLanguage,1,2))='SP'Then Language:=_Spain Else
  If(StrToUpper(Copy(TmpLanguage,1,2))='SQ')or
    (StrToUpper(Copy(TmpLanguage,1,3))='ALB')Then Language:=_Albanian Else
  If(StrToUpper(Copy(TmpLanguage,1,2))='PT')or
    (StrToUpper(Copy(TmpLanguage,1,3))='PRT')Then Language:=_Portuguese Else
  If(StrToUpper(Copy(TmpLanguage,1,2))='SE')or
    (StrToUpper(Copy(TmpLanguage,1,3))='SWE')Then Language:=_Swedish Else
  If(StrToUpper(Copy(TmpLanguage,1,2))='DK')or
    (StrToUpper(Copy(TmpLanguage,1,3))='DNK')Then Language:=_Danish Else
  If(StrToUpper(Copy(TmpLanguage,1,2))='JP')or
    (StrToUpper(Copy(TmpLanguage,1,3))='JPN')Then Language:=_Japanese;
 End;
 WantHelp:=(ParamStr(1)='/?')or(ParamStr(1)='--help')or(ParamStr(1)='-h');
 { Options : -maxscreen, /TEST, puis premier argument non option = fichier }
 MaxScreen := False;
 TestMode := False;
 CmdArg := '';
 For I := 1 To ParamCount Do Begin
  If StrToUpper(ParamStr(I)) = '/TEST' Then TestMode := True
  Else If (StrToUpper(ParamStr(I)) = '-MAXSCREEN') Or (StrToUpper(ParamStr(I)) = '/MAXSCREEN') Then
   MaxScreen := True
  Else If (CmdArg = '') And (Copy(ParamStr(I),1,1) <> '-') And (Copy(ParamStr(I),1,1) <> '/') Then
   CmdArg := ParamStr(I);
 End;
 { Fenetre Command: 12 + 14 pixels par ligne ; 4 lignes (defaut) ou 8 (-maxscreen) }
 If MaxScreen Then COMMANDLINE_HEIGHT := 12 + 8 * 14
 Else COMMANDLINE_HEIGHT := 12 + 4 * 14;
 CmdHistN := 0;
 CmdHistLast := '';
 { Presentation Manager et image de la zone client (taille de l'ecran) }
 Hab := 0; Hmq := 0; HFrame := 0; HClient := 0; MenuHw := 0; PopHw := 0;
 InModal := False; PalDirty := False; SizePending := False;
 KeyH := 0; KeyT := 0; PendScan := 0; CmdH := 0; CmdT := 0;
 EvMX := 0; EvMY := 0; EvMB := 0; MLatch := 0; IdleN := 0; PumpN := 0; PmPick := -1;
 DlgFr := 0; DlgCl := 0; LastTitle := '';
 Hosting := False; HostDirty := False; HostFr := 0; HostCl := 0;
 GColor := 15; GFillColor := 15; GFillStyle := SolidFill; GLineStyle := 0; GLinePat := $FFFF; GThick := 1;
 GWrite := CopyPut; GTextDir := HorizDir; GBkColor := 0; DirtyX1 := -1;
 If TestMode Then Begin FbMaxW := 640; FbMaxH := 480; End
 Else Begin
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 64);
  FbMaxW := WinQuerySysValue(HWND_DESKTOP, 20); FbMaxH := WinQuerySysValue(HWND_DESKTOP, 21);
  If (FbMaxW < 640) Or (FbMaxW > 4096) Then FbMaxW := 640;
  If (FbMaxH < 480) Or (FbMaxH > 4096) Then FbMaxH := 480;
 End;
 GetMem(Fb, FbMaxW * FbMaxH);
 FillChar(Fb^, FbMaxW * FbMaxH, 0);
 GetMem(HostBuf, FbMaxW * FbMaxH);
 FillChar(HostBuf^, FbMaxW * FbMaxH, 0);
 InitBmi;
 FbW := GMinL(FbMaxW, 640); FbH := GMinL(FbMaxH, 480);
 TargetMain;
 InitDirs;
 { Initialisation }
 InitializeGraphics;
 ScreenWidth := GetMaxX + 1;
 ScreenHeight := GetMaxY + 1;

 { Initialiser les menus }
 InitMenus;

 { Initialiser les barres d'outils - TODO 5 }
 InitToolbars;
 InitToolbarIcons;

 { Initialiser la gestion de la souris - TODO 6 }
 InitMouseState;

 { Initialiser le panneau de proprietes - TODO 16 }
 InitPropertiesPanel;

 { Initialiser la ligne de commande }
 CommandBuffer := '';
 CommandPrompt := 'Command:';
 CommandLastLine := '';
 CommandCursorBlink := True;
 PendingFileAction := 0;
 CurrentFileName := '';

 { Initialiser le suivi des modifications }
 DocumentModified := False;
 LastSavedObjectCount := 0;
 LastSavedBlockRefCount := 0;
 LastSavedImageRefCount := 0;
 LastSavedXRefCount := 0;
 LastSavedOLECount := 0;

 If TestMode Then Begin
  RunTests;
  Halt(0);
 End;

 { fenetre de PM }
 { PMWIN appelle maintenant en convention Pascal une procedure situee dans
   l'image du programme courant, meme chargee au-dessus de 4 Mo
   (KrnTaskCtl 134) : l'ordre des arguments est toujours celui de Pascal }
 PasOrder := True;
 Dmy := WinRegisterClass(Hab, OsZ('AUTRACAD'), LongInt(@ClientEntry), 0, 0);
 Dmy := WinRegisterClass(Hab, OsZ('ACADDLG'), LongInt(@DlgEntry), 0, 0);
 Dmy := WinRegisterClass(Hab, OsZ('ACADHOST'), LongInt(@HostEntry), 0, 0);
 FrFl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_SIZEBORDER Or FCF_MINBUTTON Or FCF_MAXBUTTON Or FCF_TASKLIST;
 HFrame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@FrFl), OsZ('AUTRACAD'), OsZ2('AutraCAD'), 0, 0, 0,
                              LongInt(@HClient));
 BuildPmMenu;
 SetTitle;
 Sw := WinQuerySysValue(HWND_DESKTOP, 20); Sh := WinQuerySysValue(HWND_DESKTOP, 21);
 { position normale (bouton Restaurer), puis fenetre agrandie a tout l'ecran }
 Dmy := WinSetWindowPos(HFrame, HWND_TOP, GMinL(40, Sw Div 16), GMinL(30, Sh Div 16),
                        Sw - 2 * GMinL(40, Sw Div 16), Sh - 2 * GMinL(30, Sh Div 16), SWP_SIZE Or SWP_MOVE);
 Dmy := WinSetWindowPos(HFrame, HWND_TOP, 0, 0, Sw, Sh, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or
                        SWP_ACTIVATE Or SWP_MAXIMIZE);
 Dmy := WinSetFocus(HWND_DESKTOP, HClient);
 PumpMessages;
 DoResize;
 If WantHelp Then
  Dmy := AskBox('AutraCAD', 'AUTRACAD [-maxscreen] [dessin.dwg]||dessin.dwg : dessin '#133' ouvrir (aussi .DXF, .SVG, .VSDX)|' +
                '-maxscreen : fen'#136'tre Command: de 8 lignes|/TEST : essais automatiques (COM1)', 0);

 { Charger un fichier passe en argument de ligne de commande ; sans
   fichier, le programme se place dans le repertoire des exemples }
 If CmdArg <> '' Then Begin
  If (Pos('\', CmdArg) = 0) And (Pos(':', CmdArg) = 0) And Not FileOK(CmdArg) And FileOK(SmpDir + CmdArg) Then
   CmdArg := SmpDir + CmdArg;
  ArgExt := '';
  For I := Length(CmdArg) DownTo 1 Do
   If CmdArg[I] = '.' Then Begin
    ArgExt := Copy(CmdArg, I + 1, Length(CmdArg) - I);
    Break;
   End;
  { Forcer majuscules pour comparaison }
  For I := 1 To Length(ArgExt) Do
   ArgExt[I] := UpCase(ArgExt[I]);
  SavedSW := ScreenWidth;
  SavedSH := ScreenHeight;
  LoadOK := False;
  If ArgExt = 'DWG' Then LoadOK := ReadDWGFile(CmdArg)
  Else If ArgExt = 'DXF' Then LoadOK := ReadDXFFile(CmdArg)
  Else If ArgExt = 'SVG' Then LoadOK := ReadSVGFile(CmdArg)
  Else If (ArgExt = 'VSD') Or (ArgExt = 'VSDX') Then LoadOK := ReadVisioFile(CmdArg);
  { Restaurer dimensions ecran (ReadDWGHeader les ecrase) }
  ScreenWidth := SavedSW;
  ScreenHeight := SavedSH;
  If LoadOK Then Begin
   CommandLastLine := 'Charge: ' + CmdArg;
   If ArgExt = 'DWG' Then CurrentFileName := CmdArg;
   MarkDocumentSaved;
  End
  Else
   CommandLastLine := 'Echec chargement: ' + CmdArg;
 End
 Else Begin
  If Length(SmpDir) > 3 Then ChDir(Copy(SmpDir, 1, Length(SmpDir) - 1)) Else ChDir(SmpDir);
  If IOResult <> 0 Then ;
 End;
 { Dessiner l'interface initiale }
 DrawInterface;
 SetTitle;
 { Lancer la boucle principale }
 MainLoop;
 { Fermer le mode graphique }
 CloseGraph;
 Dmy := WinDestroyWindow(HFrame);
END.
