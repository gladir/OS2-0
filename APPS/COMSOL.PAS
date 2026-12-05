{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @version: 1.00
  @website(https://www.gladir.com/ballistics-0)
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: COMSOL - Solveur autonome 2D par differences finies dans le
                genre de COMSOL Multiphysics (conduction thermique ou
                potentiel electrique stationnaire sur un rectangle),
                format texte CSM, mode lot compatible avec les options de
                comsolbatch, pour le Presentation Manager d'OS2-Zero
                (dossier Technologie). Ce n'est pas le moteur COMSOL : les
                vrais modeles MPH et les classes sont confies au moteur
                externe designe par COMSOL_BATCH.

  Ligne de commande :
    COMSOL                         ouvrir la fenetre
    COMSOL [batch] [options]       mode lot (voir COMSOL /?)
    COMSOL /TEST                   verifications numeriques (sur COM1)
    COMSOL /? ou -help             aide

  Exemples :
    COMSOL batch -pname gauche,droite,bas,haut -plist 350,300,300,300
           -outputfile CHALEUR.CSM -batchlogout
    COMSOL -inputfile CHALEUR.CSM -graphics -nosave
    COMSOL -inputfile CHALEUR.CSM -paramfile PARAMS.TXT -pindex 1,3
           -outputfile R.CSM -batchlog R.LOG

  Fonctionnement :
    Le modele est un rectangle homogene de largeur x hauteur (m), de
    conductivite k (W/m.K en thermique, S/m en electrique), avec une
    source volumique uniforme (W/m3 ou A/m3) et quatre bords de Dirichlet
    constants (gauche, droite, bas, haut, en K ou en V). L'equation
    stationnaire -div(k grad u) = source est discretisee sur un maillage
    structure de n x n cellules (n de 4 a 40, 20 par defaut) :
      u(i,j) = (ax (u(i-1,j) + u(i+1,j)) + ay (u(i,j-1) + u(i,j+1))
               + source / k) / (2 (ax + ay)),
    avec ax = (n / largeur)^2 et ay = (n / hauteur)^2, resolue par
    Gauss-Seidel (balayage ligne par ligne) a partir de la moyenne des
    quatre bords, jusqu'a ce que la plus grande variation d'une iteration
    passe sous la tolerance absolue, ou jusqu'au nombre maximal
    d'iterations (solution alors marquee non convergee).

    L'ecran reprend celui de COMSOL : barre d'outils (Nouveau, Ouvrir,
    Enregistrer, Mailler, Calculer), arbre du modele (Definitions,
    Parametres, Composant 1, Geometrie, Materiau, Physique, Conditions aux
    limites, Maillage, Etude std1, Resultats : un clic choisit le reglage
    ou la vue correspondante), reglages (les dix parametres : un clic ou
    Entree pour en changer un), graphique (champ scalaire en huit
    couleurs du bleu au rouge avec son echelle, maillage, fleches du flux
    -k grad u ou du courant, geometrie seule) et panneau Messages /
    Progression (iterations, variation, convergence).

    Format CSM (texte) : ligne PASCAL-COMSOL 1 ; n et physique (0 :
    thermique, 1 : electrique) ; les dix parametres (largeur, hauteur,
    conductivite, source, gauche, droite, bas, haut, tolerance,
    iterations), un par ligne ; maillage construit, resolu, converge,
    iterations, variation ; puis, si le modele est resolu, les (n + 1)^2
    valeurs du champ (ligne j = 0 a n, colonne i = 0 a n). Export CSV
    (separateur ;) : x_m, y_m, champ, flux_x, flux_y aux noeuds interieurs.

    Mode lot : options de comsolbatch (-inputfile, -outputfile, -study
    std1, -job sol1, -methodcall reset / mesh / solve, -batchlog,
    -batchlogout, -alivetime, -checklicense, -clearmesh, -clearsolution,
    -graphics, -nosave, -paramfile (lignes nom=valeur), -pname / -plist,
    -pindex, -cancel). Code de retour : 0 calcul converge, 1 erreur,
    2 execution annulee, 3 solution non convergee. Un fichier MPH ou une
    classe est confie au moteur externe COMSOL_BATCH avec toutes les
    options.

  Touches : F1 commandes, F5 calcul, F10 ou Alt+lettre barre de menus,
  fleches haut et bas arbre du modele, Tab parametre suivant, Entree
  modifier le parametre, Ctrl+O ouvrir, Ctrl+S enregistrer, Echap annuler
  le calcul ou quitter.

  Portage vers OS2-Zero de COMSOL.PAS du depot BALLISTICS-0 (Turbo Pascal
  7, Free Pascal 3.2 : unites Graph (BGI 640 x 480), Crt, Dos et souris
  INT 33h, menus deroulants, barre d'outils et boites de saisie dessines
  par le programme) : le solveur, le format CSM, l'export CSV, toutes les
  options du mode lot, les messages du journal, les vues et le mode
  /TEST sont conserves, avec les memes calculs. Pour OS/2 :
    - fenetre de Presentation Manager ; barre de menus d'OS/2 (Fichier,
      Modele, Physique, Maillage, Etude, Resultats, Aide) construite en
      memoire puis creee par WinCreateMenu : mnemoniques, raccourcis,
      coches (physique et vue choisies) et choix grises (export CSV et
      Effacer la solution sans solution, Effacer le maillage sans
      maillage, Annuler le calcul hors calcul, commandes qui changent le
      modele pendant le calcul) ;
    - boites de dialogue grises d'OS/2 : modification d'un parametre
      (avec ses bornes), nombre de subdivisions, boites Ouvrir et
      Enregistrer (modeles CSM, export CSV, modele MPH externe), messages
      par WinMessageBox ; Commandes, Modele et limites et A propos dans
      des boites de texte ;
    - ecran dessine dans une image en memoire de 640 x 412 en 16 couleurs
      (police 8 x 8 du BGI) montree par GpiDrawBits ; barre d'outils aux
      boutons en relief d'OS/2, panneaux blancs en creux ; mise en page
      resserree de 22 points (la barre de menus est celle de PM) et
      panneau Messages plus compact pour tenir dans un ecran de
      640 x 480 ; le nom du modele est dans la ligne d'etat d'OS/2 ;
    - le calcul interactif avance a la minuterie de PM (tranches de
      60 ms : un programme de PM n'est pas preempte), en montrant les
      iterations et la variation pendant le calcul ; Echap, le menu
      Etude ou le bouton Annuler l'arretent (la version DOS lisait le
      clavier dans la boucle du calcul) ; le mode lot et /TEST calculent
      d'un trait, comme la version DOS ;
    - une erreur de fichier dans la fenetre (lecture, format CSM,
      ecriture, journal) est annoncee par une boite de message et laisse
      le modele en cours intact (la version DOS fermait le programme) ;
      le moteur externe lance depuis la fenetre rend la main a la
      fenetre avec son code de retour ;
    - les nombres (parametres, fichiers CSM et de parametres) sont lus
      par un analyseur qui refuse les valeurs demesurees (le processeur
      arithmetique d'OS2-Zero ne masque pas les debordements) ;
    - /TEST : les verifications de la version DOS, plus les iterations,
      variations et valeurs du champ de chaque cas et du modele de
      chaleur de l'exemple, ecrites sur COM1 (comparables a la version
      DOS compilee par Free Pascal).
}

Program COMSOL;

{$R-,S-,I-}

Const
 PROG_TITLE = 'COMSOL autonome 1.00 - Ballistics-0';

 MaxN = 40;
 NP = 10;
 Names : Array[1..NP] Of String[12] = ('largeur', 'hauteur', 'conductivite', 'source',
  'gauche', 'droite', 'bas', 'haut', 'tolerance', 'iterations');
 Captions : Array[1..NP] Of String[24] = ('Largeur (m)', 'Hauteur (m)',
  'Conductivit'#130' (W/mK,S/m)', 'Source (W/m3,A/m3)', 'Bord gauche (K,V)',
  'Bord droit (K,V)', 'Bord bas (K,V)', 'Bord haut (K,V)',
  'Tol'#130'rance absolue', 'It'#130'rations maximales');
 Defaults : Array[1..NP] Of Double = (0.1, 0.1, 10, 0, 350, 300, 300, 300, 0.0001, 5000);
 Nodes : Array[1..11] Of String[26] = ('Mod'#138'le 1', '  D'#130'finitions', '    Param'#138'tres',
  '  Composant 1 (2D)', '    G'#130'om'#130'trie', '    Mat'#130'riau homog'#138'ne',
  '    Physique', '    Conditions limites', '    Maillage structur'#130,
  '  '#144'tude std1', '  R'#130'sultats');

 { couleurs de l'image (palette du VGA) }
 C_BLACK = 0; C_BLUE = 1; C_GREEN = 2; C_CYAN = 3; C_RED = 4; C_MAGENTA = 5;
 C_BROWN = 6; C_LGRAY = 7; C_DGRAY = 8; C_LBLUE = 9; C_LGREEN = 10; C_LCYAN = 11;
 C_LRED = 12; C_LMAGENTA = 13; C_YELLOW = 14; C_WHITE = 15;
 Palette : Array[0..7] Of LongInt = (C_BLUE, C_LBLUE, C_CYAN, C_LCYAN, C_GREEN, C_YELLOW,
  C_LRED, C_RED);

 { zone client : image puis ligne d'etat }
 CVW = 640; CVH = 412; STH = 24; CLW = 640; CLH = CVH + STH;

 { mise en page (la version DOS : 22 points plus bas) }
 PAN_Y = 24;          { haut des panneaux }
 PAN_B = 405;         { bas des panneaux }
 TREE_Y = 48;         { premier noeud de l'arbre }
 SET_Y = 51;          { premier parametre }
 PL_X = 403; PL_Y = 303; PL_S = 205;   { graphique : coin bas gauche, cote }
 MSG_Y = 338;         { panneau Messages }

 { boutons de la barre d'outils }
 TbX1 : Array[1..5] Of LongInt = (3, 87, 167, 292, 382);
 TbX2 : Array[1..5] Of LongInt = (82, 162, 287, 377, 502);

 { commandes des menus }
 CM_NEW = 101; CM_OPEN = 102; CM_SAVE = 103; CM_MPH = 104; CM_CSV = 105; CM_QUIT = 106;
 CM_EDIT = 201; CM_NEXTF = 202;
 CM_PHYS = 300;                      { 301 et 302 }
 CM_MESH = 401; CM_SUBDIV = 402; CM_CLRMESH = 403;
 CM_SOLVE = 501; CM_CLRSOL = 502; CM_RESET = 503; CM_CANCEL = 504;
 CM_VIEW = 600;                      { 601 a 604 }
 CM_KEYS = 701; CM_MODEL = 702; CM_ABOUT = 703;

 { Presentation Manager }
 WM_CREATE = $0001; WM_COMMAND = $0020; WM_CONTROL = $0030;
 WM_PAINT = $0023; WM_TIMER = $0024; WM_CLOSE = $0029; WM_QUIT = $002A;
 WM_INITMENU = $0033; WM_MENUEND = $0035;
 WM_BUTTON1DOWN = $0071; WM_CHAR = $007A; WM_USER = $1000;
 FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_MINBUTTON = $10; FCF_DLGBORDER = $100;
 FCF_TASKLIST = $800;
 HWND_DESKTOP = 1; HWND_TOP = 3;
 SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80;
 MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10;
 MIA_CHECKED = $2000; MIA_DISABLED = $4000; MM_SETITEMATTR = $0192;
 MB_OK = 0; MB_ICONEXCLAMATION = $20; MB_INFORMATION = $30; MB_ICONHAND = $40;
 MB_MOVEABLE = $4000;
 KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_SHIFT = 8; KC_CTRL = $10; KC_ALT = $20; KC_KEYUP = $40;
 VK_TAB = $06; VK_BACKTAB = $07; VK_NEWLINE = $08; VK_ESC = $0F; VK_PAGEUP = $11;
 VK_PAGEDOWN = $12; VK_LEFT = $15; VK_UP = $16; VK_RIGHT = $17; VK_DOWN = $18;
 VK_ENTER = $1E; VK_F1 = $20; VK_F5 = $24;
 WC_BUTTON = $FFFF0003; WC_STATIC = $FFFF0005; WC_ENTRYFIELD = $FFFF0006;
 WC_LISTBOX = $FFFF0007;
 WS_VISIBLE = $80000000; WS_TABSTOP = $00020000; WS_GROUP = $00010000;
 BS_PUSHBUTTON = 0; BS_AUTOCHECKBOX = 2; BS_DEFAULT = $0400;
 SS_TEXT = 1; ES_AUTOSCROLL = 4; ES_MARGIN = 8;
 EM_SETTEXTLIMIT = $0143; EM_SETSEL = $0142;
 LM_INSERTITEM = $0161; LM_SELECTITEM = $0164; LM_QUERYSELECTION = $0165;
 LM_DELETEALL = $016E;
 LN_SELECT = 1; LN_ENTER = 5; BN_CLICKED = 1;
 BM_QUERYCHECK = $0124; BM_SETCHECK = $0125;
 CLR_PMWHITE = -2; CLR_PMBLACK = -1; CLR_DARKBLUE = 9; CLR_DARKGRAY = 8;
 CLR_PALEGRAY = 15;
 ID_POK = 1; ID_PCANCEL = 2; ID_PEF = 20; ID_FDIRS = 30; ID_FFILES = 31;
 ID_FPATH = 32; ID_FALL = 33;
 PmChW = 8; PmChH = 16;
 TIMER_MS = 50;
 SLICE_MS = 60;       { duree d'une tranche de calcul }

{ police 8 x 8 (256 caracteres, page de codes 437) : police du BGI }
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

Var
 { etat du solveur (comme la version DOS) }
 P : Array[1..NP] Of Double;
 U, UT : Array[0..MaxN, 0..MaxN] Of Double;
 N, Physics, Selected, Field, View, Iter : LongInt;
 MeshReady, Solved, Converged, Cancelled, Quit, GraphOpen, ShowMesh : Boolean;
 InputFile, OutputFile, LogFile, Study, Job, Method, ParamFile, PNam, PList, PIndex,
 LicenseFile : String;
 NoSave, Graphics, LogOut, ClearMeshOpt, ClearSolOpt, CancelOpt, Testing, BatchMode : Boolean;
 Alive : Double;
 Status, ModelFile : String;
 Residual : Double;
 { calcul interactif (par tranches) }
 Solving : Boolean;
 SvAX, SvAY, SvLast : Double;
 LastShow : LongInt;
 FailFlag : Boolean;

 { Presentation Manager }
 OsHab, OsHmq, OsFrame, OsClient, OsMenu, Dummy : LongInt;
 InDlg, MenuUp, MenuStale, Pending : LongInt;
 TestMode : Boolean;
 Fb  : Array[0..CVW * CVH - 1] Of Byte;     { image, lignes de bas en haut }
 Bmi : Array[0..16 + 256 * 4 - 1] Of Byte;  { BITMAPINFO2 et palette }
 NameZ, NameZ2 : Array[0..1023] Of Byte;
 TxtBuf : Array[0..1023] Of Byte;
 MenuT : Array[0..4095] Of Byte;
 MenuLen : LongInt;
 Qmsg : Array[0..7] Of LongInt;
 CurTitle : String;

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
Function WinQueryWindowRect(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowText(H, Cch, P : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowText(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowPos(H, HB, X, Y, Cx, Cy, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinMessageBox(HPar, HOwn, PText, PCap, Id, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinPostMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinSendMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMenu(HPar, P : LongInt) : LongInt; External 'PMWIN';
Function WinQuerySysValue(HD, Ix : LongInt) : LongInt; External 'PMWIN';
Function WinStartTimer(Hab, H, Id, Dt : LongInt) : LongInt; External 'PMWIN';
Function WinStopTimer(Hab, H, Id : LongInt) : LongInt; External 'PMWIN';
Function WinSetFocus(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinSetCapture(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinQueryCapture(HD : LongInt) : LongInt; External 'PMWIN';
Function WinQueryActiveWindow(HD : LongInt) : LongInt; External 'PMWIN';
Function WinSetActiveWindow(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinEnableWindow(H, En : LongInt) : LongInt; External 'PMWIN';
Function WinCalcFrameRect(H, P, FClient : LongInt) : LongInt; External 'PMWIN';
Function WinGetPS(H : LongInt) : LongInt; External 'PMWIN';
Function WinReleasePS(Hps : LongInt) : LongInt; External 'PMWIN';
Function WinSetPresParam(H, Id, Cb, P : LongInt) : LongInt; External 'PMWIN' Name 'WINSETPRESPARAM';
Function GpiDrawBits(Hps, PBits, Pbmi, N, P, Rop, Fl : LongInt) : LongInt; External 'PMGPI';
Function KTicks : LongInt; External 'DOSCALLS' Name 'GetTickCount';

{ --------------------------------------------------------------------- }
{ Utilitaires                                                           }
{ --------------------------------------------------------------------- }

Procedure WrB(A, V : LongInt);
Type PByte1 = ^Byte;
Var Q : PByte1;
Begin
 Q := Pointer(A);
 Q^ := V;
End;

Procedure WrW(A, V : LongInt);
Begin
 WrB(A, V And 255);
 WrB(A + 1, (V Shr 8) And 255);
End;

Procedure WrL(A, V : LongInt);
Begin
 WrW(A, V And $FFFF);
 WrW(A + 2, (V Shr 16) And $FFFF);
End;

Procedure PutZ(A : LongInt; S : String);
Var I : LongInt;
Begin
 For I := 1 To Length(S) Do WrB(A + I - 1, Ord(S[I]));
 WrB(A + Length(S), 0);
End;

Function OsZ(S : String) : LongInt;
Begin
 PutZ(LongInt(@NameZ), S);
 OsZ := LongInt(@NameZ);
End;

Function OsZ2(S : String) : LongInt;
Begin
 PutZ(LongInt(@NameZ2), S);
 OsZ2 := LongInt(@NameZ2);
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

Function IntToStr(N : LongInt) : String;
Var S : String;
Begin
 Str(N, S);
 IntToStr := S;
End;

Function UpStr(S : String) : String;
Var I : LongInt;
Begin
 For I := 1 To Length(S) Do S[I] := UpCase(S[I]);
 UpStr := S;
End;

Function Trim(S : String) : String;
Begin
 While (Length(S) > 0) And (S[1] <= ' ') Do Delete(S, 1, 1);
 While (Length(S) > 0) And (S[Length(S)] <= ' ') Do Delete(S, Length(S), 1);
 Trim := S;
End;

{ nombre en texte avec N decimales (Str(V:0:N) de la version DOS) ;
  garde : Str d'un nombre demesure deborderait }
Function F(V : Double; N : LongInt) : String;
Var S : String;
Begin
 If V > 1.0E15 Then V := 1.0E15;
 If V < -1.0E15 Then V := -1.0E15;
 Str(V:0:N, S);
 F := S;
End;

{ arrondi borne : une conversion hors des entiers declencherait
  l'exception "operation invalide" du processeur arithmetique }
Function RoundC(R : Double) : LongInt;
Begin
 If R > 30000.0 Then R := 30000.0;
 If R < -30000.0 Then R := -30000.0;
 RoundC := Round(R);
End;

{ 10 a la puissance N (0 <= N <= 300) }
Function Pow10(N : LongInt) : Double;
Var R : Double;
Begin
 R := 1.0;
 While N >= 22 Do
 Begin
  R := R * 1.0E22;
  N := N - 22;
 End;
 While N > 0 Do
 Begin
  R := R * 10.0;
  Dec(N);
 End;
 Pow10 := R;
End;

{ Nombre decimal : [signe] chiffres [. ou , chiffres] [e [signe]
  chiffres], espaces autour acceptes. Les chiffres sont gardes en entier
  exact (15 chiffres) puis divises ou multiplies une seule fois par une
  puissance de 10 ; refuse ce qui n'est pas un nombre ou qui depasserait
  1E300 (le processeur arithmetique d'OS2-Zero ne masque pas les
  debordements) ; un nombre plus petit que 1E-300 vaut 0. }
Function ParseReal(S : String; Var R : Double) : Boolean;
Var I, L, Ex, E, ESgn, NDig, NInt : LongInt; M, V : Double; Neg : Boolean;
Begin
 ParseReal := False;
 S := Trim(S);
 L := Length(S); I := 1; Neg := False;
 If L = 0 Then Exit;
 If (S[1] = '+') Or (S[1] = '-') Then
 Begin
  Neg := S[1] = '-';
  Inc(I);
 End;
 M := 0.0; Ex := 0; NDig := 0; NInt := 0;
 While (I <= L) And (S[I] >= '0') And (S[I] <= '9') Do
 Begin
  If M < 9.0E14 Then M := M * 10.0 + (Ord(S[I]) - 48) Else Inc(Ex);
  If (M > 0.0) Or (S[I] <> '0') Then Inc(NInt);
  Inc(NDig); Inc(I);
 End;
 If (I <= L) And ((S[I] = '.') Or (S[I] = ',')) Then
 Begin
  Inc(I);
  While (I <= L) And (S[I] >= '0') And (S[I] <= '9') Do
  Begin
   If M < 9.0E14 Then
   Begin
    M := M * 10.0 + (Ord(S[I]) - 48);
    Dec(Ex);
   End;
   Inc(NDig); Inc(I);
  End;
 End;
 If NDig = 0 Then Exit;
 If (I <= L) And ((S[I] = 'e') Or (S[I] = 'E')) Then
 Begin
  Inc(I);
  ESgn := 1;
  If (I <= L) And ((S[I] = '+') Or (S[I] = '-')) Then
  Begin
   If S[I] = '-' Then ESgn := -1;
   Inc(I);
  End;
  If (I > L) Or (S[I] < '0') Or (S[I] > '9') Then Exit;
  E := 0;
  While (I <= L) And (S[I] >= '0') And (S[I] <= '9') Do
  Begin
   If E < 10000 Then E := E * 10 + (Ord(S[I]) - 48);
   Inc(I);
  End;
  Ex := Ex + ESgn * E;
 End;
 If I <= L Then Exit;
 If M = 0.0 Then V := 0.0
 Else
 Begin
  { M < 1E16 : 16 chiffres au plus }
  If Ex + 16 > 300 Then Exit;
  If Ex >= 0 Then V := M * Pow10(Ex)
  Else If Ex >= -300 Then V := M / Pow10(-Ex)
  Else If Ex >= -600 Then V := (M / 1.0E300) / Pow10(-Ex - 300)
  Else V := 0.0;
 End;
 If Neg Then V := -V;
 R := V;
 ParseReal := True;
End;

{ journal du mode /TEST : port serie COM1 }
Procedure ComLog(S : String);
Var I, C : LongInt;
Begin
 S := S + Chr(13) + Chr(10);
 For I := 1 To Length(S) Do
 Begin
  C := Ord(S[I]);
  { lettres accentuees (page 850) ramenees a l'ASCII sur la ligne serie }
  Case C Of
   130, 136, 137, 138 : C := Ord('e');
   144 : C := Ord('E');
   131, 133 : C := Ord('a');
   135 : C := Ord('c');
   139, 140 : C := Ord('i');
   147 : C := Ord('o');
   248 : C := Ord('o');
  End;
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

Function Upper(S : String) : String;
Begin
 Upper := UpStr(S);
End;

{ --------------------------------------------------------------------- }
{ Messages, erreurs, journal                                            }
{ --------------------------------------------------------------------- }

Function PmBox(Title, Txt : String; Fl : LongInt) : LongInt; Forward;

{ erreur : en mode lot (et /TEST), message et fin du programme comme la
  version DOS ; dans la fenetre, boite de message (l'operation en cours
  s'arrete, le modele reste intact) }
Procedure Fail(S : String);
Begin
 If GraphOpen Then
 Begin
  FailFlag := True;
  Status := 'Erreur : ' + S;
  Dummy := PmBox('Erreur', S, MB_OK Or MB_ICONHAND);
  Exit;
 End;
 If TestMode Then ComLog('Erreur : ' + S);
 WriteLn('Erreur : ', S);
 Halt(1);
End;

Procedure Log(S : String);
Var T : Text; E : LongInt;
Begin
 Status := S;
 If LogOut And Not GraphOpen Then WriteLn(S);
 If LogFile = '' Then Exit;
 Assign(T, LogFile);
 Append(T);
 E := IOResult;
 If E <> 0 Then
 Begin
  Rewrite(T);
  E := IOResult;
 End;
 If E = 0 Then
 Begin
  WriteLn(T, S);
  E := IOResult;
  Close(T);
  If IOResult <> 0 Then E := 1;
 End;
 If E <> 0 Then
 Begin
  S := LogFile;
  LogFile := '';     { une seule fois dans la fenetre }
  Fail('Impossible d'''#130'crire le journal ' + S);
 End;
End;

{ nom sans le chemin }
Function BaseName(S : String) : String;
Var I : LongInt;
Begin
 I := Length(S);
 While (I > 0) And (S[I] <> '\') And (S[I] <> ':') Do Dec(I);
 BaseName := Copy(S, I + 1, 255);
End;

{ extension en majuscules, point compris (FSplit de la version DOS) }
Function Extension(S : String) : String;
Var I : LongInt;
Begin
 I := Length(S);
 While (I > 0) And (S[I] <> '.') And (S[I] <> '\') And (S[I] <> '/') And (S[I] <> ':') Do Dec(I);
 If (I > 0) And (S[I] = '.') Then Extension := Upper(Copy(S, I, 255)) Else Extension := '';
End;

Function Valid(I : LongInt; V : Double) : Boolean;
Begin
 Valid := False;
 Case I Of
  1, 2 : Valid := (V >= 0.000001) And (V <= 10000);
  3 : Valid := (V >= 0.000001) And (V <= 1000000);
  4..8 : Valid := (V >= -1.0E9) And (V <= 1.0E9);
  { OS2PC forme maintenant le Double le plus proche de 1.0E-10 : la borne
    vaut exactement le nombre que ParseReal lit pour 1E-10 (1 / 1E10) }
  9 : Valid := (V >= 1.0E-10) And (V <= 1);
  10 : Valid := (V >= 1) And (V <= 30000) And (V = Trunc(V));
 End;
End;

Procedure Invalidate;
Begin
 Solved := False; Converged := False; Iter := 0;
End;

Procedure NewModel;
Var I : LongInt;
Begin
 For I := 1 To NP Do P[I] := Defaults[I];
 N := 20; Physics := 0; MeshReady := False; Invalidate; Cancelled := False;
 ModelFile := 'Sans titre.csm'; Selected := 1; Field := 1; View := 0; ShowMesh := True;
 Status := 'Nouveau mod'#138'le : conduction thermique stationnaire';
End;

Procedure Help;
Begin
 WriteLn('COMSOL - Cette commande permet de lancer l''interface graphique et solveur autonome 2D.');
 WriteLn;
 WriteLn('Syntaxe : COMSOL [batch] [options]');
 WriteLn;
 WriteLn('Sans options : ouvrir la fen'#136'tre du solveur (Presentation Manager).');
 WriteLn('  /? ou -help           Afficher cette aide');
 WriteLn('  -inputfile fichier    Mod'#138'le .csm ; MPH/classe via COMSOL_BATCH');
 WriteLn('  -outputfile fichier   Sortie .csm (ou sortie du moteur externe)');
 WriteLn('  -study tag            '#144'tude std1');
 WriteLn('  -job tag              T'#131'che sol1');
 WriteLn('  -methodcall tag       reset, mesh ou solve (format autonome)');
 WriteLn('  -batchlog fichier     Journal d''ex'#130'cution');
 WriteLn('  -batchlogout          Messages aussi sur la sortie standard');
 WriteLn('  -alivetime secondes   Intervalle des messages d'''#130'tat');
 WriteLn('  -checklicense fichier Exigences : CSM libre, MPH moteur externe');
 WriteLn('  -clearmesh            Effacer le maillage avant ex'#130'cution');
 WriteLn('  -clearsolution        Effacer la solution avant ex'#130'cution');
 WriteLn('  -graphics             Afficher le r'#130'sultat du calcul');
 WriteLn('  -nosave               Ne pas enregistrer le mod'#138'le final');
 WriteLn('  -paramfile fichier    Param'#138'tres texte nom=valeur');
 WriteLn('  -pname noms           Noms s'#130'par'#130's par des virgules');
 WriteLn('  -plist valeurs        Une valeur par nom, s'#130'par'#130'e par virgules');
 WriteLn('  -pindex indices       Indices de lignes du fichier de param'#138'tres');
 WriteLn('  -cancel               Annuler cette ex'#130'cution avant calcul');
 WriteLn('  /TEST                 V'#130'rifications num'#130'riques (r'#130'sultat sur COM1)');
 WriteLn;
 WriteLn('Param'#138'tres : largeur, hauteur, conductivite, source, gauche,');
 WriteLn('droite, bas, haut, tolerance, iterations, n (4..40), physique (0..1).');
 WriteLn('Physique 0 : thermique ; 1 : potentiel '#130'lectrique stationnaire.');
 WriteLn('CSM : rectangle homog'#138'ne, quatre bords de Dirichlet constants.');
 WriteLn('Pas de balayage : -pindex s'#130'lectionne les lignes nom=valeur.');
 WriteLn('Pour les vrais MPH/classes, d'#130'finir COMSOL_BATCH vers le moteur');
 WriteLn('comsolbatch.exe install'#130' ; toutes les options lui sont transmises.');
 WriteLn('Fen'#136'tre : F10 ou Alt+lettre menus ; F5 calcul ; Echap annule/quitte.');
End;

Function ArgValue(Var I : LongInt) : String;
Begin
 Inc(I);
 If I > ParamCount Then Fail('Valeur manquante pour ' + ParamStr(I - 1));
 ArgValue := ParamStr(I);
End;

Function Number(S : String) : Double;
Var V : Double;
Begin
 If Not ParseReal(S, V) Then Fail('Nombre invalide : ' + S);
 If Abs(V) > 1.0E12 Then Fail('Nombre hors limites');
 Number := V;
End;

Procedure Parse;
Var I : LongInt; A, S : String;
Begin
 I := 1;
 While I <= ParamCount Do
 Begin
  A := Upper(ParamStr(I));
  If (A = '/?') Or (A = '-HELP') Or (A = '--HELP') Then
  Begin
   Help;
   Halt(0);
  End
  Else If A = '/TEST' Then Testing := True
  Else If A = 'BATCH' Then BatchMode := True
  Else If A = '-INPUTFILE' Then InputFile := ArgValue(I)
  Else If A = '-OUTPUTFILE' Then OutputFile := ArgValue(I)
  Else If A = '-STUDY' Then Study := ArgValue(I)
  Else If A = '-JOB' Then Job := ArgValue(I)
  Else If A = '-METHODCALL' Then Method := ArgValue(I)
  Else If A = '-BATCHLOG' Then LogFile := ArgValue(I)
  Else If A = '-BATCHLOGOUT' Then LogOut := True
  Else If A = '-ALIVETIME' Then
  Begin
   S := ArgValue(I); Alive := Number(S);
   If Alive <= 0 Then Fail('Intervalle positif requis');
  End
  Else If A = '-CHECKLICENSE' Then LicenseFile := ArgValue(I)
  Else If A = '-CLEARMESH' Then ClearMeshOpt := True
  Else If (A = '-CLEARSOLUTION') Or (A = '-CLEARSOL') Then ClearSolOpt := True
  Else If A = '-GRAPHICS' Then Graphics := True
  Else If A = '-NOSAVE' Then NoSave := True
  Else If A = '-PARAMFILE' Then ParamFile := ArgValue(I)
  Else If A = '-PNAME' Then PNam := ArgValue(I)
  Else If A = '-PLIST' Then PList := ArgValue(I)
  Else If A = '-PINDEX' Then PIndex := ArgValue(I)
  Else If A = '-CANCEL' Then CancelOpt := True
  Else Fail('Option inconnue : ' + ParamStr(I));
  Inc(I);
 End;
End;

Function Token(Var S : String) : String;
Var I : LongInt;
Begin
 I := Pos(',', S);
 If I = 0 Then
 Begin
  Token := Trim(S); S := '';
 End
 Else
 Begin
  Token := Trim(Copy(S, 1, I - 1)); Delete(S, 1, I);
 End;
End;

Procedure SetParam(Name, Value : String);
Var I : LongInt; V : Double;
Begin
 Name := Upper(Trim(Name)); V := Number(Trim(Value));
 If Name = 'N' Then
 Begin
  If (V < 4) Or (V > MaxN) Or (V <> Trunc(V)) Then Fail('n doit '#136'tre entier entre 4 et 40');
  N := Round(V); MeshReady := False; Invalidate;
  Exit;
 End;
 If Name = 'PHYSIQUE' Then
 Begin
  If (V <> 0) And (V <> 1) Then Fail('physique doit valoir 0 ou 1');
  Physics := Round(V); Invalidate;
  Exit;
 End;
 For I := 1 To NP Do
  If Upper(Names[I]) = Name Then
  Begin
   If Not Valid(I, V) Then Fail('Param'#138'tre hors limites : ' + Name);
   P[I] := V; Invalidate;
   Exit;
  End;
 Fail('Param'#138'tre inconnu : ' + Name);
End;

Function Chosen(Index : LongInt) : Boolean;
Var S, T : String; V : Double;
Begin
 Chosen := PIndex = ''; S := PIndex;
 While S <> '' Do
 Begin
  T := Token(S); V := Number(T);
  If (V < 1) Or (V <> Trunc(V)) Then Fail('Indice de param'#138'tre invalide');
  If V = Index Then Chosen := True;
 End;
End;

Procedure ReadParams;
Var T : Text; S : String; I, Idx, E : LongInt;
Begin
 If ParamFile = '' Then
 Begin
  If PIndex <> '' Then Fail('-pindex exige -paramfile');
  Exit;
 End;
 Assign(T, ParamFile);
 Reset(T);
 E := IOResult;
 If E <> 0 Then Fail('Impossible de lire ' + ParamFile);
 Idx := 0;
 While Not Eof(T) Do
 Begin
  ReadLn(T, S); S := Trim(S);
  If (S <> '') And (S[1] <> '#') Then
  Begin
   Inc(Idx); I := Pos('=', S);
   If I = 0 Then Fail('Ligne attendue : nom=valeur');
   If Chosen(Idx) Then SetParam(Copy(S, 1, I - 1), Copy(S, I + 1, 255));
  End;
 End;
 Close(T);
 S := PIndex;
 While S <> '' Do If Number(Token(S)) > Idx Then Fail('Indice absent du fichier');
End;

Procedure ApplyLists;
Var A, B, Name, Value : String;
Begin
 A := PNam; B := PList;
 While (A <> '') Or (B <> '') Do
 Begin
  Name := Token(A); Value := Token(B);
  If (Name = '') Or (Value = '') Then Fail('-pname et -plist : nombres de valeurs diff'#130'rents');
  SetParam(Name, Value);
 End;
End;

{ --------------------------------------------------------------------- }
{ Fichiers CSM                                                          }
{ --------------------------------------------------------------------- }

Procedure SaveModel(Name : String);
Var T : Text; I, J, E : LongInt;
Begin
 If Extension(Name) <> '.CSM' Then
 Begin
  Log('Enregistrer avec l''extension .csm uniquement');
  Exit;
 End;
 Assign(T, Name);
 Rewrite(T);
 E := IOResult;
 If E = 0 Then
 Begin
  WriteLn(T, 'PASCAL-COMSOL 1');
  WriteLn(T, IntToStr(N), ' ', IntToStr(Physics));
  For I := 1 To NP Do WriteLn(T, F(P[I], 12));
  WriteLn(T, IntToStr(Ord(MeshReady)), ' ', IntToStr(Ord(Solved)), ' ', IntToStr(Ord(Converged)), ' ',
          IntToStr(Iter), ' ', F(Residual, 12));
  If Solved Then
   For J := 0 To N Do
    For I := 0 To N Do WriteLn(T, F(U[I, J], 12));
  E := IOResult;
  Close(T);
  If IOResult <> 0 Then E := 1;
 End;
 If E <> 0 Then
 Begin
  Fail(#144'chec de l''enregistrement ' + Name);
  Exit;
 End;
 ModelFile := Name; Log('Mod'#138'le enregistr'#130' : ' + Name);
End;

{ mot suivant d'une ligne (separe par des espaces) }
Function Word1(Var S : String) : String;
Var I : LongInt;
Begin
 S := Trim(S);
 I := 1;
 While (I <= Length(S)) And (S[I] > ' ') Do Inc(I);
 Word1 := Copy(S, 1, I - 1);
 Delete(S, 1, I - 1);
End;

{ reel lu dans la ligne S (ReadLn de la version DOS) }
Function RdReal(Var S : String; Var V : Double) : Boolean;
Begin
 RdReal := ParseReal(Word1(S), V);
End;

{ entier lu dans la ligne S }
Function RdInt(Var S : String; Var V : LongInt) : Boolean;
Var R : Double;
Begin
 RdInt := False;
 If Not RdReal(S, R) Then Exit;
 If (R <> Trunc(R)) Or (Abs(R) > 1.0E9) Then Exit;
 V := Trunc(R);
 RdInt := True;
End;

{ ligne suivante du fichier ('' a la fin) }
Function RdLine(Var T : Text; Var Good : Boolean) : String;
Var S : String;
Begin
 S := '';
 If Eof(T) Then Good := False Else ReadLn(T, S);
 If IOResult <> 0 Then Good := False;
 RdLine := S;
End;

Procedure LoadModel(Name : String);
Var
 T : Text; S : String;
 I, J, E, A, B, C, NN, Ph, It : LongInt;
 Q : Array[1..NP] Of Double;
 R : Double;
 Good : Boolean;
Begin
 If Extension(Name) <> '.CSM' Then
 Begin
  Log('MPH/classe : utiliser -inputfile avec COMSOL_BATCH configur'#130);
  Exit;
 End;
 Assign(T, Name);
 Reset(T);
 E := IOResult;
 If E <> 0 Then
 Begin
  Fail('Impossible de lire ' + Name);
  Exit;
 End;
 Good := True;
 S := RdLine(T, Good);
 Good := Good And (Trim(S) = 'PASCAL-COMSOL 1');
 S := RdLine(T, Good);
 If Not (RdInt(S, NN) And RdInt(S, Ph)) Then Good := False;
 Good := Good And (NN >= 4) And (NN <= MaxN) And (Ph >= 0) And (Ph <= 1);
 For I := 1 To NP Do
 Begin
  S := RdLine(T, Good);
  If Not RdReal(S, Q[I]) Then Good := False
  Else If Not Valid(I, Q[I]) Then Good := False;
 End;
 S := RdLine(T, Good);
 If Not (RdInt(S, A) And RdInt(S, B) And RdInt(S, C) And RdInt(S, It) And RdReal(S, R)) Then Good := False;
 Good := Good And (A >= 0) And (A <= 1) And (B >= 0) And (B <= 1) And (C >= 0) And (C <= 1) And
         (It >= 0) And (It <= 30000);
 If Not Good Then
 Begin
  Close(T);
  E := IOResult;
  Fail('Format CSM invalide');
  Exit;
 End;
 { la solution est lue a part : le modele en cours reste intact si le
   fichier est incomplet }
 If B = 1 Then
  For J := 0 To NN Do
   For I := 0 To NN Do
   Begin
    S := RdLine(T, Good);
    If Not RdReal(S, UT[I, J]) Then Good := False
    Else If Abs(UT[I, J]) > 1.0E30 Then Good := False;
   End;
 Close(T);
 E := IOResult;
 If Not Good Then
 Begin
  Fail('Solution CSM incompl'#138'te ou invalide');
  Exit;
 End;
 N := NN; Physics := Ph;
 For I := 1 To NP Do P[I] := Q[I];
 If B = 1 Then
  For J := 0 To NN Do
   For I := 0 To NN Do U[I, J] := UT[I, J];
 MeshReady := A = 1; Solved := B = 1; Converged := C = 1; Iter := It; Residual := R;
 ModelFile := Name; Log('Mod'#138'le charg'#130' : ' + Name);
End;

{ --------------------------------------------------------------------- }
{ Solveur (Gauss-Seidel, comme la version DOS)                          }
{ --------------------------------------------------------------------- }

Function Seconds : Double;
Var H, M, S, HS : Word;
Begin
 GetTime(H, M, S, HS);
 Seconds := H * 3600.0 + M * 60.0 + S + HS / 100.0;
End;

Procedure SolveInit;
Var I, J : LongInt;
Begin
 MeshReady := True; Invalidate; Cancelled := False;
 For J := 0 To N Do
  For I := 0 To N Do U[I, J] := (P[5] + P[6] + P[7] + P[8]) / 4;
 For I := 0 To N Do
 Begin
  U[I, 0] := P[7]; U[I, N] := P[8];
 End;
 For J := 0 To N Do
 Begin
  U[0, J] := P[5]; U[N, J] := P[6];
 End;
 SvAX := Sqr(N / P[1]); SvAY := Sqr(N / P[2]); SvLast := Seconds;
 Log('Calcul stationnaire : std1 / sol1');
End;

{ une iteration ; True quand le calcul est fini }
Function SolveIter : Boolean;
Var I, J : LongInt; V, D, NowT : Double;
Begin
 Inc(Iter); Residual := 0;
 For J := 1 To N - 1 Do
  For I := 1 To N - 1 Do
  Begin
   V := (SvAX * (U[I - 1, J] + U[I + 1, J]) + SvAY * (U[I, J - 1] + U[I, J + 1]) + P[4] / P[3]) /
        (2 * (SvAX + SvAY));
   D := Abs(V - U[I, J]);
   If D > Residual Then Residual := D;
   U[I, J] := V;
  End;
 NowT := Seconds;
 If NowT < SvLast Then SvLast := SvLast - 86400;
 If NowT - SvLast >= Alive Then
 Begin
  Log('It'#130'ration ' + IntToStr(Iter) + ' ; variation ' + F(Residual, 8));
  SvLast := NowT;
 End;
 SolveIter := (Residual < P[9]) Or (Iter >= Round(P[10])) Or Cancelled;
End;

Procedure SolveEnd;
Begin
 Converged := (Residual < P[9]) And Not Cancelled; Solved := Not Cancelled;
 If Cancelled Then Log('Calcul annul'#130' par Echap')
 Else If Converged Then Log('Convergence en ' + IntToStr(Iter) + ' it'#130'rations')
 Else Log('Limite atteinte : solution non converg'#130'e');
End;

{ calcul d'un trait (mode lot et /TEST) }
Procedure Solve;
Begin
 SolveInit;
 Repeat
 Until SolveIter;
 SolveEnd;
End;

{ --------------------------------------------------------------------- }
{ Image en memoire (couche graphique de la version DOS)                 }
{ --------------------------------------------------------------------- }

Procedure InitBmi;
Const
 Pal : Array[0..15] Of LongInt = (
  $000000, $0000AA, $00AA00, $00AAAA, $AA0000, $AA00AA, $AA5500, $AAAAAA,
  $555555, $5555FF, $55FF55, $55FFFF, $FF5555, $FF55FF, $FFFF55, $FFFFFF);
Var I, A : LongInt;
Begin
 FillChar(Bmi, SizeOf(Bmi), 0);
 WrL(LongInt(@Bmi), 16);
 WrL(LongInt(@Bmi) + 4, CVW);
 WrL(LongInt(@Bmi) + 8, CVH);
 WrW(LongInt(@Bmi) + 12, 1);
 WrW(LongInt(@Bmi) + 14, 8);
 For I := 0 To 15 Do
 Begin
  A := LongInt(@Bmi) + 16 + I * 4;
  WrB(A, Pal[I] And 255);
  WrB(A + 1, (Pal[I] Shr 8) And 255);
  WrB(A + 2, (Pal[I] Shr 16) And 255);
 End;
End;

Procedure Pix(X, Y, C : LongInt);
Begin
 If (X >= 0) And (Y >= 0) And (X < CVW) And (Y < CVH) Then
  Fb[(CVH - 1 - Y) * CVW + X] := C;
End;

Procedure HSpan(X1, X2, Y, C : LongInt);
Var A, X : LongInt;
Begin
 If (Y < 0) Or (Y >= CVH) Then Exit;
 If X1 < 0 Then X1 := 0;
 If X2 > CVW - 1 Then X2 := CVW - 1;
 If X2 < X1 Then Exit;
 A := (CVH - 1 - Y) * CVW;
 For X := X1 To X2 Do Fb[A + X] := C;
End;

{ rectangle plein (Bar du BGI) }
Procedure Box(X1, Y1, X2, Y2, C : LongInt);
Var Y : LongInt;
Begin
 For Y := Y1 To Y2 Do HSpan(X1, X2, Y, C);
End;

{ trait de Bresenham }
Procedure Line(X1, Y1, X2, Y2, C : LongInt);
Var Dx, Dy, Sx, Sy, E, E2, N : LongInt;
Begin
 Dx := Abs(X2 - X1); Dy := -Abs(Y2 - Y1);
 If X1 < X2 Then Sx := 1 Else Sx := -1;
 If Y1 < Y2 Then Sy := 1 Else Sy := -1;
 E := Dx + Dy; N := 0;
 While True Do
 Begin
  Pix(X1, Y1, C);
  Inc(N);
  If (X1 = X2) And (Y1 = Y2) Then Exit;
  If N > 4000 Then Exit;
  E2 := 2 * E;
  If E2 >= Dy Then
  Begin
   E := E + Dy; X1 := X1 + Sx;
  End;
  If E2 <= Dx Then
  Begin
   E := E + Dx; Y1 := Y1 + Sy;
  End;
 End;
End;

{ disque plein de rayon R }
Procedure Disc(X, Y, R, C : LongInt);
Var Dy, W : LongInt;
Begin
 For Dy := -R To R Do
 Begin
  W := 0;
  While (W + 1) * (W + 1) + Dy * Dy <= R * R + R Do Inc(W);
  HSpan(X - W, X + W, Y + Dy, C);
 End;
End;

{ creux d'OS/2 : gris fonce en haut et a gauche, blanc en bas et a droite }
Procedure Sunken(X1, Y1, X2, Y2 : LongInt);
Begin
 HSpan(X1, X2, Y1, C_DGRAY);
 Line(X1, Y1, X1, Y2, C_DGRAY);
 HSpan(X1, X2, Y2, C_WHITE);
 Line(X2, Y1, X2, Y2, C_WHITE);
End;

{ texte (police 8 x 8 du BGI, fond transparent) }
Procedure Txt(X, Y, C : LongInt; S : String);
Var I, R, B, Ch, Cx, R0, J : LongInt; Hat : Boolean;
Begin
 For I := 1 To Length(S) Do
 Begin
  Ch := Ord(S[I]);
  { a, e, i, o, u circonflexes : dans la police 8 x 8, l'accent colle a
    la lettre ; on dessine la lettre de base puis l'accent au-dessus }
  Hat := True;
  Case Ch Of
   131 : Ch := Ord('a');
   136 : Ch := Ord('e');
   140 : Ch := Ord('i');
   147 : Ch := Ord('o');
   150 : Ch := Ord('u');
  Else
   Hat := False;
  End;
  If Hat Then R0 := 2 Else R0 := 0;
  Cx := X + (I - 1) * 8;
  For R := R0 To 7 Do
  Begin
   B := Font8[Ch * 8 + R];
   If B <> 0 Then
    For J := 0 To 7 Do
     If (B And ($80 Shr J)) <> 0 Then Pix(Cx + J, Y + R, C);
  End;
  If Hat Then
  Begin
   HSpan(Cx + 3, Cx + 4, Y - 1, C);
   Pix(Cx + 2, Y, C); Pix(Cx + 5, Y, C);
  End;
 End;
End;

{ cercle (algorithme du point milieu) }
Procedure Circle(Cx, Cy, R, C : LongInt);
Var X, Y, D : LongInt;
Begin
 X := 0; Y := R; D := 1 - R;
 While X <= Y Do
 Begin
  Pix(Cx + X, Cy + Y, C); Pix(Cx - X, Cy + Y, C);
  Pix(Cx + X, Cy - Y, C); Pix(Cx - X, Cy - Y, C);
  Pix(Cx + Y, Cy + X, C); Pix(Cx - Y, Cy + X, C);
  Pix(Cx + Y, Cy - X, C); Pix(Cx - Y, Cy - X, C);
  If D < 0 Then D := D + 2 * X + 3
  Else
  Begin
   D := D + 2 * (X - Y) + 5;
   Dec(Y);
  End;
  Inc(X);
 End;
End;

{ relief d'OS/2 : blanc en haut et a gauche, gris fonce et noir en bas
  et a droite }
Procedure Raised(X1, Y1, X2, Y2 : LongInt);
Begin
 HSpan(X1, X2, Y1, C_WHITE);
 Line(X1, Y1, X1, Y2, C_WHITE);
 HSpan(X1, X2, Y2, C_BLACK);
 Line(X2, Y1, X2, Y2, C_BLACK);
 HSpan(X1 + 1, X2 - 1, Y2 - 1, C_DGRAY);
 Line(X2 - 1, Y1 + 1, X2 - 1, Y2 - 1, C_DGRAY);
End;

{ --------------------------------------------------------------------- }
{ Ecran du solveur (Draw de la version DOS)                             }
{ --------------------------------------------------------------------- }

Function NodeText(I : LongInt) : String;
Begin
 If I = 7 Then
 Begin
  If Physics = 0 Then NodeText := '    Transfert thermique'
  Else NodeText := '    Courants '#130'lectriques';
 End
 Else NodeText := Nodes[I];
End;

Procedure Limits(Var Lo, Hi : Double);
Var I, J : LongInt;
Begin
 Lo := U[0, 0]; Hi := Lo;
 For J := 0 To N Do
  For I := 0 To N Do
  Begin
   If U[I, J] < Lo Then Lo := U[I, J];
   If U[I, J] > Hi Then Hi := U[I, J];
  End;
End;

Function ToolText(K : LongInt) : String;
Begin
 Case K Of
  1 : ToolText := 'Nouveau';
  2 : ToolText := 'Ouvrir';
  3 : ToolText := 'Enregistrer';
  4 : ToolText := 'Mailler';
 Else
  If Solving Then ToolText := 'Annuler' Else ToolText := 'Calculer F5';
 End;
End;

Procedure Draw;
Var
 I, J, X, Y, C, R, B, Idx : LongInt;
 Lo, Hi, V, DX, DY, L : Double;
 S : String;
Begin
 Box(0, 0, CVW - 1, CVH - 1, C_LGRAY);
 { barre d'outils : boutons en relief d'OS/2 }
 For I := 1 To 5 Do
 Begin
  Raised(TbX1[I], 2, TbX2[I], 20);
  S := ToolText(I);
  Txt((TbX1[I] + TbX2[I] + 1) Div 2 - Length(S) * 4, 8, C_BLACK, S);
 End;
 HSpan(0, CVW - 1, 22, C_DGRAY); HSpan(0, CVW - 1, 23, C_WHITE);
 { panneaux }
 Box(2, PAN_Y, 181, PAN_B, C_WHITE); Sunken(1, PAN_Y - 1, 182, PAN_B + 1);
 Box(185, PAN_Y, 383, PAN_B, C_WHITE); Sunken(184, PAN_Y - 1, 384, PAN_B + 1);
 Box(387, PAN_Y, 637, 333, C_WHITE); Sunken(386, PAN_Y - 1, 638, 334);
 Txt(7, PAN_Y + 8, C_BLUE, 'Arbre du mod'#138'le'); Txt(190, PAN_Y + 8, C_BLUE, 'R'#130'glages');
 Txt(393, PAN_Y + 8, C_BLUE, 'Graphiques');
 For I := 1 To 11 Do
 Begin
  If Selected = I Then
  Begin
   Box(4, TREE_Y + (I - 1) * 18, 179, TREE_Y + 16 + (I - 1) * 18, C_BLUE); C := C_WHITE;
  End
  Else C := C_BLACK;
  Txt(6, TREE_Y + 5 + (I - 1) * 18, C, Copy(NodeText(I), 1, 21));
 End;
 Txt(7, 263, C_BLACK, 'Rectangle 2D'); Txt(7, 281, C_BLACK, F(P[1], 3) + ' x ' + F(P[2], 3) + ' m');
 Txt(7, 303, C_BLACK, 'Noeuds : ' + F(Sqr(N + 1), 0));
 If MeshReady Then S := 'Construit' Else S := 'Non construit';
 Txt(7, 321, C_BLACK, S);
 For I := 1 To NP Do
 Begin
  Y := SET_Y + (I - 1) * 31; Txt(190, Y, C_BLACK, Copy(Captions[I], 1, 23));
  If Field = I Then
  Begin
   Box(191, Y + 10, 377, Y + 25, C_BLUE); C := C_WHITE;
  End
  Else
  Begin
   Box(191, Y + 10, 377, Y + 25, C_WHITE); C := C_BLACK;
  End;
  Sunken(190, Y + 9, 378, Y + 26);
  Txt(195, Y + 14, C, F(P[I], 6));
 End;
 Txt(190, 368, C_BLACK, 'Cliquer pour modifier');
 Txt(393, 53, C_BLACK, 'x (m) / y (m)');
 Lo := 0; Hi := 1;
 If Solved Then Limits(Lo, Hi);
 For J := 0 To N - 1 Do
  For I := 0 To N - 1 Do
  Begin
   X := PL_X + I * PL_S Div N; R := PL_X + (I + 1) * PL_S Div N;
   Y := PL_Y - (J + 1) * PL_S Div N; B := PL_Y - J * PL_S Div N;
   C := C_LGRAY;
   If Solved And (View <> 1) And (View <> 3) Then
   Begin
    V := (U[I, J] + U[I + 1, J] + U[I, J + 1] + U[I + 1, J + 1]) / 4;
    If Hi - Lo > 1.0E-20 Then Idx := RoundC((V - Lo) / (Hi - Lo) * 7) Else Idx := 3;
    If Idx < 0 Then Idx := 0;
    If Idx > 7 Then Idx := 7;
    C := Palette[Idx];
   End;
   Box(X, Y, R, B, C);
  End;
 HSpan(PL_X, PL_X + PL_S, PL_Y - PL_S, C_BLACK); HSpan(PL_X, PL_X + PL_S, PL_Y, C_BLACK);
 Line(PL_X, PL_Y - PL_S, PL_X, PL_Y, C_BLACK); Line(PL_X + PL_S, PL_Y - PL_S, PL_X + PL_S, PL_Y, C_BLACK);
 If (View = 1) Or (ShowMesh And (View <> 3) And MeshReady) Then
  For I := 0 To N Do
  Begin
   X := PL_X + I * PL_S Div N; Line(X, PL_Y - PL_S, X, PL_Y, C_DGRAY);
   Y := PL_Y - I * PL_S Div N; HSpan(PL_X, PL_X + PL_S, Y, C_DGRAY);
  End;
 If Solved And (View = 2) Then
  For J := 2 To N - 2 Do
   If J Mod 3 = 0 Then
    For I := 2 To N - 2 Do
     If I Mod 3 = 0 Then
     Begin
      DX := -(U[I + 1, J] - U[I - 1, J]) * N / P[1] / 2;
      DY := -(U[I, J + 1] - U[I, J - 1]) * N / P[2] / 2;
      L := Sqrt(DX * DX + DY * DY);
      If L > 1.0E-20 Then
      Begin
       X := PL_X + I * PL_S Div N; Y := PL_Y - J * PL_S Div N;
       R := X + Round(DX / L * 9); B := Y - Round(DY / L * 9);
       Line(X, Y, R, B, C_BLACK); Circle(R, B, 1, C_BLACK);
      End;
     End;
 If Solved Then
 Begin
  Txt(393, 66, C_BLUE, 'Min ' + F(Lo, 3)); Txt(393, 80, C_RED, 'Max ' + F(Hi, 3));
  For I := 0 To 7 Do
  Begin
   Box(615, PL_Y - PL_S + (7 - I) * 25, 628, PL_Y - PL_S + 24 + (7 - I) * 25, Palette[I]);
   Sunken(614, PL_Y - PL_S - 1 + (7 - I) * 25, 629, PL_Y - PL_S + 25 + (7 - I) * 25);
  End;
 End;
 Txt(PL_X, 312, C_BLACK, '0        ' + F(P[1], 3) + ' m');
 { messages / progression }
 Box(387, MSG_Y, 637, PAN_B, C_WHITE); Sunken(386, MSG_Y - 1, 638, PAN_B + 1);
 Txt(392, MSG_Y + 4, C_BLUE, 'Messages / Progression');
 Txt(392, MSG_Y + 18, C_BLACK, 'It'#130'rations : ' + IntToStr(Iter));
 Txt(392, MSG_Y + 30, C_BLACK, 'Variation : ' + F(Residual, 7));
 If Solving Then S := 'Calcul en cours...'
 Else If Solved Then
 Begin
  If Converged Then S := 'Solution converg'#130'e' Else S := 'NON CONVERG'#144'';
 End
 Else S := 'Aucune solution';
 Txt(392, MSG_Y + 42, C_BLACK, S);
 Txt(392, MSG_Y + 55, C_BLUE, 'Echap pendant calcul : annuler');
End;

{ --------------------------------------------------------------------- }
{ Fenetre de PM : recopie de l'image, ligne d'etat                      }
{ --------------------------------------------------------------------- }

{ rectangle plein (Y compte depuis le haut de la zone client) }
Procedure FBar(Hps, X1, Y1, X2, Y2, C : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
 If (X2 < X1) Or (Y2 < Y1) Then Exit;
 Rc[0] := X1; Rc[1] := CLH - 1 - Y2; Rc[2] := X2 + 1; Rc[3] := CLH - Y1;
 Dummy := WinFillRect(Hps, LongInt(@Rc), C);
End;

{ relief : Lt en haut et a gauche, Dk en bas et a droite }
Procedure Edge(Hps, X1, Y1, X2, Y2, Lt, Dk : LongInt);
Begin
 FBar(Hps, X1, Y1, X2, Y1, Lt); FBar(Hps, X1, Y1, X1, Y2, Lt);
 FBar(Hps, X1, Y2, X2, Y2, Dk); FBar(Hps, X2, Y1, X2, Y2, Dk);
End;

Procedure OutTxt(Hps, X, Y : LongInt; S : String; Fg, Bg : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
 If S = '' Then Exit;
 PutZ(LongInt(@TxtBuf), S);
 Rc[0] := X; Rc[1] := CLH - Y - 16; Rc[2] := X + Length(S) * 8; Rc[3] := CLH - Y;
 Dummy := WinDrawText(Hps, Length(S), LongInt(@TxtBuf), LongInt(@Rc), Fg, Bg, 0);
End;

Procedure BlitCanvas(Hps : LongInt);
Var Pt : Array[0..7] Of LongInt;
Begin
 Pt[0] := 0; Pt[1] := CLH - CVH; Pt[2] := CVW; Pt[3] := CLH;
 Pt[4] := 0; Pt[5] := 0; Pt[6] := CVW; Pt[7] := CVH;
 Dummy := GpiDrawBits(Hps, LongInt(@Fb), LongInt(@Bmi), 4, LongInt(@Pt), $CC, 0);
End;

Procedure DrawStatus(Hps : LongInt);
Var S : String;
Begin
 FBar(Hps, 0, CVH, CLW - 1, CLH - 1, CLR_PALEGRAY);
 FBar(Hps, 0, CVH, CLW - 1, CVH, CLR_PMWHITE);
 Edge(Hps, 2, CVH + 3, 507, CLH - 3, CLR_DARKGRAY, CLR_PMWHITE);
 OutTxt(Hps, 8, CVH + 4, Copy(Status, 1, 62), CLR_PMBLACK, CLR_PALEGRAY);
 Edge(Hps, 511, CVH + 3, CLW - 3, CLH - 3, CLR_DARKGRAY, CLR_PMWHITE);
 S := BaseName(ModelFile);
 If Length(S) > 15 Then S := Copy(S, 1, 14) + '.';
 OutTxt(Hps, 516, CVH + 4, S, CLR_PMBLACK, CLR_PALEGRAY);
End;

{ la fenetre peut-elle etre dessinee hors de WM_PAINT ? PM ne decoupe pas
  le dessin autour des menus et des boites qui la recouvrent : rien n'est
  montre quand un menu ou une boite est ouvert ou que la fenetre n'est
  pas active (tout est remontre ensuite) }
Function CanShow : Boolean;
Var Cap : LongInt;
Begin
 CanShow := False;
 If (OsClient = 0) Or TestMode Then Exit;
 If InDlg > 0 Then Exit;
 Cap := WinQueryCapture(HWND_DESKTOP);
 If MenuUp <> 0 Then
 Begin
  If Cap = 0 Then
  Begin
   Inc(MenuStale);
   If MenuStale > 5 Then MenuUp := 0;
  End
  Else MenuStale := 0;
  If MenuUp <> 0 Then Exit;
 End;
 If (Cap <> 0) And (Cap <> OsClient) Then Exit;
 If WinQueryActiveWindow(HWND_DESKTOP) <> OsFrame Then Exit;
 CanShow := True;
End;

Procedure ShowFrame;
Var Hps : LongInt;
Begin
 If Not CanShow Then
 Begin
  Pending := 1;
  Exit;
 End;
 Hps := WinGetPS(OsClient);
 If Hps = 0 Then Exit;
 BlitCanvas(Hps);
 DrawStatus(Hps);
 Pending := 0;
 Dummy := WinReleasePS(Hps);
End;

Procedure SetTitle;
Var S : String;
Begin
 S := 'COMSOL autonome - ' + BaseName(ModelFile);
 If (S = CurTitle) Or (OsFrame = 0) Then Exit;
 CurTitle := S;
 Dummy := WinSetWindowText(OsFrame, OsZ(S));
End;

Procedure Redraw;
Begin
 Draw;
 SetTitle;
 ShowFrame;
End;

{ ================================================================== }
{ Boites de dialogue d'OS/2                                           }
{ ================================================================== }
{ De vraies fenetres de PM (fond gris, controles de PM) : pendant une  }
{ boite, la fenetre principale est desactivee et les messages sont     }
{ distribues par une boucle WinGetMsg.                                 }

Var
 PmLevel : LongInt;
 PmEnd : Array[0..7] Of LongInt;   { 0 : ouverte, 1 : OK, 2 : annulee }
 PmTopFr : LongInt;

Procedure FmCollect; Forward;

Procedure DlgEnter;
Begin
 Inc(InDlg);
End;

Procedure DlgLeave;
Begin
 If InDlg > 0 Then Dec(InDlg);
 Pending := 1;
End;

Function PmBox(Title, Txt : String; Fl : LongInt) : LongInt;
Begin
 DlgEnter;
 PutZ(LongInt(@TxtBuf), Txt);
 PmBox := WinMessageBox(HWND_DESKTOP, OsFrame, LongInt(@TxtBuf), OsZ2(Title), 0, Fl Or MB_MOVEABLE);
 DlgLeave;
End;

{ texte d'une ligne dans une zone de dessin (Y compte depuis le haut) }
Procedure PmText(Hps, Hh, X, Y : LongInt; S : String; Fg, Bg : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
 If S = '' Then Exit;
 PutZ(LongInt(@TxtBuf), S);
 Rc[0] := X; Rc[1] := Hh - Y - PmChH; Rc[2] := X + Length(S) * PmChW; Rc[3] := Hh - Y;
 Dummy := WinDrawText(Hps, Length(S), LongInt(@TxtBuf), LongInt(@Rc), Fg, Bg, 0);
End;

{ cadre de boite de dialogue de zone client W x H, centre sur l'ecran }
Function PmOpenBox(Cls, Title : String; W, H : LongInt; Var Cl : LongInt) : LongInt;
Var Fl, Fr, Sw, Sh, X, Y : LongInt; Rc : Array[0..3] Of LongInt;
Begin
 Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
 Cl := 0;
 Fr := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), OsZ(Cls), OsZ2(Title), 0, 0, 0, LongInt(@Cl));
 If Fr <> 0 Then
 Begin
  Rc[0] := 0; Rc[1] := 0; Rc[2] := W; Rc[3] := H;
  Dummy := WinCalcFrameRect(Fr, LongInt(@Rc), 0);
  W := Rc[2] - Rc[0]; H := Rc[3] - Rc[1];
  Sw := WinQuerySysValue(HWND_DESKTOP, 20); Sh := WinQuerySysValue(HWND_DESKTOP, 21);
  X := (Sw - W) Div 2; Y := (Sh - H) Div 2;
  If X < 0 Then X := 0;
  If Y < 0 Then Y := 0;
  Dummy := WinSetWindowPos(Fr, HWND_TOP, X, Y, W, H,
    SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, Fr);
 End;
 PmOpenBox := Fr;
End;

{ boucle modale : la boite Fr recoit la saisie jusqu'a PmEnd[niveau] }
Function PmModal(Fr, Focus : LongInt) : LongInt;
Var Prev, Lv : LongInt;
Begin
 If PmTopFr = 0 Then PmTopFr := OsFrame;
 Prev := PmTopFr;
 Inc(PmLevel); Lv := PmLevel;
 PmEnd[Lv] := 0;
 Dummy := WinSetCapture(HWND_DESKTOP, 0);
 Dummy := WinEnableWindow(Prev, 0);
 PmTopFr := Fr;
 If Focus <> 0 Then Dummy := WinSetFocus(HWND_DESKTOP, Focus);
 While PmEnd[Lv] = 0 Do
 Begin
  If WinGetMsg(OsHab, LongInt(@Qmsg), 0, 0, 0) = 0 Then
  Begin
   PmEnd[Lv] := 2;
   Dummy := WinPostMsg(OsClient, WM_CLOSE, 0, 0);
  End
  Else Dummy := WinDispatchMsg(OsHab, LongInt(@Qmsg));
 End;
 PmModal := PmEnd[Lv];
 { les champs de saisie sont lus avant la destruction de la boite }
 If PmEnd[Lv] = 1 Then FmCollect;
 Dec(PmLevel);
 Dummy := WinEnableWindow(Prev, 1);
 PmTopFr := Prev;
 Dummy := WinSetActiveWindow(HWND_DESKTOP, Prev);
 If Prev = OsFrame Then Dummy := WinSetFocus(HWND_DESKTOP, OsClient);
 Dummy := WinDestroyWindow(Fr);
End;

Procedure PmDone(V : LongInt);
Begin
 If PmLevel > 0 Then PmEnd[PmLevel] := V;
End;

{ Entree et Echap remontes par les controles de la boite }
Function PmDlgKey(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Fl, Vk : LongInt;
Begin
 Fl := Lo16(Mp1); Vk := Hi16(Mp2);
 PmDlgKey := 1;
 If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And
    ((Vk = VK_ENTER) Or (Vk = VK_NEWLINE)) Then PmDone(1)
 Else If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = VK_ESC) Then PmDone(2)
 Else PmDlgKey := WinDefWindowProc(H, Msg, Mp1, Mp2);
End;

Function CtlText(H : LongInt) : String;
Var Buf : Array[0..259] Of Byte; N, I : LongInt; S : String;
Begin
 N := WinQueryWindowText(H, 250, LongInt(@Buf));
 S := ''; I := 0;
 While (I < N) And (I < 250) And (Buf[I] <> 0) Do
 Begin
  S := S + Chr(Buf[I]);
  Inc(I);
 End;
 CtlText := S;
End;

{ --- boite de texte (Commandes, Modele et limites, A propos) --- }
{ une ligne qui commence par '#' est un titre (bleu fonce) }

Var
 TdL : Array[0..23] Of String[90];
 TdN : LongInt;
 TdClsDone : Boolean;

Function TdProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, I : LongInt; Rc : Array[0..3] Of LongInt;
Begin
 TdProc := 0;
 Case Msg Of
  WM_PAINT :
   Begin
    Hps := WinBeginPaint(H, 0, 0);
    Dummy := WinQueryWindowRect(H, LongInt(@Rc));
    Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
    For I := 0 To TdN - 1 Do
     If (Length(TdL[I]) > 0) And (TdL[I][1] = '#') Then
      PmText(Hps, Rc[3], 16, 12 + I * PmChH, Copy(TdL[I], 2, 89), CLR_DARKBLUE, CLR_PALEGRAY)
     Else
      PmText(Hps, Rc[3], 16, 12 + I * PmChH, TdL[I], CLR_PMBLACK, CLR_PALEGRAY);
    Dummy := WinEndPaint(Hps);
   End;
  WM_COMMAND :
   If (Lo16(Mp1) = ID_POK) Or (Lo16(Mp1) = ID_PCANCEL) Then PmDone(1);
  WM_CHAR : TdProc := PmDlgKey(H, Msg, Mp1, Mp2);
  WM_CLOSE : PmDone(2);
 Else
  TdProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
 End;
End;

Procedure TdClear;
Begin
 TdN := 0;
End;

Procedure TdAdd(S : String);
Begin
 If TdN > 23 Then Exit;
 TdL[TdN] := S;
 Inc(TdN);
End;

{ ligne de deux colonnes : A (colonne de N) et B }
Procedure TdCol(A, B : String; N : LongInt);
Begin
 While Length(A) < N Do A := A + ' ';
 TdAdd(A + B);
End;

Procedure TdShow(Title : String);
Var W, H, I, L, Fr, Cl, Bt : LongInt;
Begin
 If OsClient = 0 Then Exit;
 If Not TdClsDone Then
 Begin
  TdClsDone := True;
  Dummy := WinRegisterClass(OsHab, OsZ('CSMTEXT'), LongInt(@TdProc), 0, 0);
 End;
 L := Length(Title) + 6;
 For I := 0 To TdN - 1 Do If Length(TdL[I]) > L Then L := Length(TdL[I]);
 W := L * PmChW + 32;
 If W < 320 Then W := 320;
 If W > 620 Then W := 620;
 H := TdN * PmChH + 24 + 44;
 DlgEnter;
 Fr := PmOpenBox('CSMTEXT', Title, W, H, Cl);
 If Fr <> 0 Then
 Begin
  Bt := WinCreateWindow(Cl, WC_BUTTON, OsZ('OK'), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON Or BS_DEFAULT,
    (W - 88) Div 2, 10, 88, 26, Cl, HWND_TOP, ID_POK, 0, 0);
  Dummy := PmModal(Fr, Bt);
 End;
 DlgLeave;
End;

{ --- boite de saisie (un a trois champs) --- }
{ Pour chaque champ : un libelle, puis la zone de saisie de PM ; une     }
{ ligne de remarque facultative sous les champs ; boutons OK et Annuler. }

Var
 FmN : LongInt;
 FmLab, FmVal : Array[0..2] Of String;
 FmEf : Array[0..2] Of LongInt;
 FmNote : String;
 FmActive, FmClsDone : Boolean;

Function FmProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, I : LongInt; Rc : Array[0..3] Of LongInt;
Begin
 FmProc := 0;
 Case Msg Of
  WM_PAINT :
   Begin
    Hps := WinBeginPaint(H, 0, 0);
    Dummy := WinQueryWindowRect(H, LongInt(@Rc));
    Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
    For I := 0 To FmN - 1 Do
     PmText(Hps, Rc[3], 12, 10 + I * 50, FmLab[I], CLR_PMBLACK, CLR_PALEGRAY);
    If FmNote <> '' Then
     PmText(Hps, Rc[3], 12, 8 + FmN * 50, FmNote, CLR_DARKBLUE, CLR_PALEGRAY);
    Dummy := WinEndPaint(Hps);
   End;
  WM_COMMAND :
   If Lo16(Mp1) = ID_POK Then PmDone(1)
   Else If Lo16(Mp1) = ID_PCANCEL Then PmDone(2);
  WM_CHAR : FmProc := PmDlgKey(H, Msg, Mp1, Mp2);
  WM_CLOSE : PmDone(2);
 Else
  FmProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
 End;
End;

Procedure FmCollect;
Var I : LongInt;
Begin
 If Not FmActive Then Exit;
 For I := 0 To FmN - 1 Do FmVal[I] := CtlText(FmEf[I]);
End;

{ FmLab et FmVal (valeurs initiales) remplis par l'appelant ; True si OK }
Function FmShow(Title : String) : Boolean;
Var W, H, I, L, Fr, Cl, R : LongInt;
Begin
 FmShow := False;
 If OsClient = 0 Then Exit;
 If Not FmClsDone Then
 Begin
  FmClsDone := True;
  Dummy := WinRegisterClass(OsHab, OsZ('CSMFORM'), LongInt(@FmProc), 0, 0);
 End;
 L := Length(Title) + 8;
 For I := 0 To FmN - 1 Do If Length(FmLab[I]) > L Then L := Length(FmLab[I]);
 If Length(FmNote) > L Then L := Length(FmNote);
 W := L * PmChW + 24;
 If W < 360 Then W := 360;
 If W > 620 Then W := 620;
 H := FmN * 50 + 50;
 If FmNote <> '' Then H := H + 22;
 DlgEnter;
 Fr := PmOpenBox('CSMFORM', Title, W, H, Cl);
 If Fr = 0 Then
 Begin
  DlgLeave;
  Exit;
 End;
 For I := 0 To FmN - 1 Do
 Begin
  FmEf[I] := WinCreateWindow(Cl, WC_ENTRYFIELD, 0, WS_VISIBLE Or WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN,
    12, H - 50 - I * 50, W - 24, 20, Cl, HWND_TOP, ID_PEF + I, 0, 0);
  Dummy := WinSendMsg(FmEf[I], EM_SETTEXTLIMIT, 60, 0);
  Dummy := WinSetWindowText(FmEf[I], OsZ(FmVal[I]));
  Dummy := WinSendMsg(FmEf[I], EM_SETSEL, Length(FmVal[I]) Shl 16, 0);
 End;
 Dummy := WinCreateWindow(Cl, WC_BUTTON, OsZ('OK'), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON Or BS_DEFAULT,
   W - 196, 8, 88, 26, Cl, HWND_TOP, ID_POK, 0, 0);
 Dummy := WinCreateWindow(Cl, WC_BUTTON, OsZ('Annuler'), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON,
   W - 100, 8, 88, 26, Cl, HWND_TOP, ID_PCANCEL, 0, 0);
 FmActive := True;
 R := PmModal(Fr, FmEf[0]);
 FmActive := False;
 DlgLeave;
 FmShow := R = 1;
End;

{ une seule saisie : comme Ask de la version DOS ('' : annulee) }
Function Ask(Title, Prompt, Initial, Note : String) : String;
Begin
 FmN := 1; FmLab[0] := Prompt; FmVal[0] := Initial; FmNote := Note;
 If FmShow(Title) Then Ask := Trim(FmVal[0]) Else Ask := '';
End;

{ --- boites Ouvrir et Enregistrer --- }
{ Champ du nom, repertoire courant, liste des repertoires (a gauche),   }
{ liste des fichiers du masque avec leur taille (a droite), case Tous   }
{ les fichiers (*.*), boutons Ouvrir (ou Enregistrer) et Annuler.       }
{ Double clic (ou Entree) sur un repertoire : on y entre ; sur un       }
{ fichier : il est choisi. Un nom avec * ou ? change le masque.         }

Const
 FD_MAXENT = 256;

Var
 FdFr, FdCl, FdEf, FdLbD, FdLbF, FdPath, FdChk : LongInt;
 FdDir, FdMask, FdRes : String;
 FdShowAll, FdClsDone : Boolean;
 FdNDirs, FdNFiles : LongInt;
 FdDirs, FdFiles : Array[0..FD_MAXENT - 1] Of String[64];
 FdSizes : Array[0..FD_MAXENT - 1] Of LongInt;

{ le nom N correspond-il au masque M (* et ?) }
Function FdMatch(N, M : String) : Boolean;
Var I, J, SI, SJ : LongInt;
Begin
 N := UpStr(N); M := UpStr(M);
 I := 1; J := 1; SI := 0; SJ := 0;
 While I <= Length(N) Do
 Begin
  If (J <= Length(M)) And ((M[J] = '?') Or (M[J] = N[I])) Then
  Begin
   Inc(I); Inc(J);
  End
  Else If (J <= Length(M)) And (M[J] = '*') Then
  Begin
   SJ := J; SI := I; Inc(J);
  End
  Else If SJ > 0 Then
  Begin
   J := SJ + 1; Inc(SI); I := SI;
  End
  Else
  Begin
   FdMatch := False;
   Exit;
  End;
 End;
 While (J <= Length(M)) And (M[J] = '*') Do Inc(J);
 FdMatch := J > Length(M);
End;

Function FdMaskOk(N : String) : Boolean;
Begin
 If FdShowAll Or (FdMask = '*.*') Or (FdMask = '*') Then FdMaskOk := True
 Else FdMaskOk := FdMatch(N, FdMask);
End;

{ tri par insertion (ordre alphabetique) : repertoires, puis fichiers
  avec leur taille }
Procedure FdSortLists;
Var I, J, Ts : LongInt; T : String[64];
Begin
 For I := 1 To FdNDirs - 1 Do
 Begin
  T := FdDirs[I];
  J := I - 1;
  While (J >= 0) And (UpStr(FdDirs[J]) > UpStr(T)) Do
  Begin
   FdDirs[J + 1] := FdDirs[J];
   Dec(J);
  End;
  FdDirs[J + 1] := T;
 End;
 For I := 1 To FdNFiles - 1 Do
 Begin
  T := FdFiles[I]; Ts := FdSizes[I];
  J := I - 1;
  While (J >= 0) And (UpStr(FdFiles[J]) > UpStr(T)) Do
  Begin
   FdFiles[J + 1] := FdFiles[J];
   FdSizes[J + 1] := FdSizes[J];
   Dec(J);
  End;
  FdFiles[J + 1] := T;
  FdSizes[J + 1] := Ts;
 End;
End;

Procedure FdFill;
Var SR : SearchRec; N, S, Z : String; I : LongInt;
Begin
 FdNDirs := 0; FdNFiles := 0;
 FindFirst(FdDir + '*.*', AnyFile, SR);
 While DosError = 0 Do
 Begin
  N := SR.Name;
  If (N <> '.') And (N <> '..') And (N <> '') Then
  Begin
   If (SR.Attr And Directory) <> 0 Then
   Begin
    If FdNDirs < FD_MAXENT Then
    Begin
     FdDirs[FdNDirs] := N; Inc(FdNDirs);
    End;
   End
   Else If ((SR.Attr And VolumeID) = 0) And FdMaskOk(N) Then
   Begin
    If FdNFiles < FD_MAXENT Then
    Begin
     FdFiles[FdNFiles] := N; FdSizes[FdNFiles] := SR.Size; Inc(FdNFiles);
    End;
   End;
  End;
  FindNext(SR);
 End;
 FdSortLists;
 Dummy := WinSendMsg(FdLbD, LM_DELETEALL, 0, 0);
 Dummy := WinSendMsg(FdLbF, LM_DELETEALL, 0, 0);
 If Length(FdDir) > 3 Then Dummy := WinSendMsg(FdLbD, LM_INSERTITEM, -1, OsZ('[..]'));
 For I := 0 To FdNDirs - 1 Do
  Dummy := WinSendMsg(FdLbD, LM_INSERTITEM, -1, OsZ('[' + FdDirs[I] + ']'));
 For I := 0 To FdNFiles - 1 Do
 Begin
  S := FdFiles[I];
  While Length(S) < 13 Do S := S + ' ';
  Str(FdSizes[I]:8, Z);
  Dummy := WinSendMsg(FdLbF, LM_INSERTITEM, -1, OsZ(S + Z));
 End;
 If FdShowAll Then S := '*.*' Else S := FdMask;
 Dummy := WinSetWindowText(FdPath, OsZ(FdDir + S));
End;

Procedure FdEnter(D : String);
Var I : LongInt;
Begin
 If D = '..' Then
 Begin
  I := Length(FdDir) - 1;
  While (I > 0) And (FdDir[I] <> '\') Do Dec(I);
  If I > 0 Then FdDir := Copy(FdDir, 1, I);
 End
 Else FdDir := FdDir + D + '\';
 FdFill;
End;

{ choix du nom S : True si la boite est finie (FdRes : nom complet) }
Function FdChoose(S : String) : Boolean;
Var SR : SearchRec; I : LongInt;
Begin
 FdChoose := False;
 S := Trim(S);
 If S = '' Then Exit;
 If (S[1] = '[') And (S[Length(S)] = ']') Then
 Begin
  FdEnter(Copy(S, 2, Length(S) - 2));
  Exit;
 End;
 If (Pos('*', S) > 0) Or (Pos('?', S) > 0) Then
 Begin
  FdMask := S; FdShowAll := False;
  Dummy := WinSendMsg(FdChk, BM_SETCHECK, 0, 0);
  FdFill;
  Exit;
 End;
 For I := 1 To Length(S) Do If S[I] = '/' Then S[I] := '\';
 If (Length(S) = 2) And (S[2] = ':') Then S := S + '\';
 If (Pos(':', S) = 0) And (S[1] <> '\') Then S := FdDir + S
 Else If S[1] = '\' Then S := Copy(FdDir, 1, 2) + S;
 If S[Length(S)] = '\' Then
 Begin
  FdDir := S; FdFill;
  Exit;
 End;
 FindFirst(S, Directory, SR);
 If (DosError = 0) And ((SR.Attr And Directory) <> 0) Then
 Begin
  FdDir := S + '\'; FdFill;
  Exit;
 End;
 FdRes := S;
 FdChoose := True;
End;

Function FdProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, I : LongInt; Rc : Array[0..3] Of LongInt;
Begin
 FdProc := 0;
 Case Msg Of
  WM_PAINT :
   Begin
    Hps := WinBeginPaint(H, 0, 0);
    Dummy := WinQueryWindowRect(H, LongInt(@Rc));
    Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
    PmText(Hps, Rc[3], 10, 8, 'Nom du fichier :', CLR_PMBLACK, CLR_PALEGRAY);
    PmText(Hps, Rc[3], 10, 56, 'R'#130'pertoire :', CLR_PMBLACK, CLR_PALEGRAY);
    PmText(Hps, Rc[3], 10, 80, 'R'#130'pertoires', CLR_PMBLACK, CLR_PALEGRAY);
    PmText(Hps, Rc[3], 200, 80, 'Fichiers', CLR_PMBLACK, CLR_PALEGRAY);
    Dummy := WinEndPaint(Hps);
   End;
  WM_CONTROL :
   Begin
    If Lo16(Mp1) = ID_FDIRS Then
    Begin
     I := WinSendMsg(FdLbD, LM_QUERYSELECTION, -1, 0);
     If (Hi16(Mp1) = LN_ENTER) And (I >= 0) Then
     Begin
      If Length(FdDir) > 3 Then
      Begin
       If I = 0 Then FdEnter('..')
       Else If I - 1 < FdNDirs Then FdEnter(FdDirs[I - 1]);
      End
      Else If I < FdNDirs Then FdEnter(FdDirs[I]);
     End;
    End
    Else If Lo16(Mp1) = ID_FFILES Then
    Begin
     I := WinSendMsg(FdLbF, LM_QUERYSELECTION, -1, 0);
     If (I >= 0) And (I < FdNFiles) Then
     Begin
      If Hi16(Mp1) = LN_ENTER Then
      Begin
       If FdChoose(FdFiles[I]) Then PmDone(1);
      End
      Else If Hi16(Mp1) = LN_SELECT Then
       Dummy := WinSetWindowText(FdEf, OsZ(FdFiles[I]));
     End;
    End
    Else If (Lo16(Mp1) = ID_FALL) And (Hi16(Mp1) = BN_CLICKED) Then
    Begin
     FdShowAll := WinSendMsg(FdChk, BM_QUERYCHECK, 0, 0) <> 0;
     FdFill;
    End;
   End;
  WM_COMMAND :
   If Lo16(Mp1) = ID_POK Then
   Begin
    If FdChoose(CtlText(FdEf)) Then PmDone(1);
   End
   Else If Lo16(Mp1) = ID_PCANCEL Then PmDone(2);
  WM_CHAR :
   Begin
    If ((Lo16(Mp1) And KC_KEYUP) = 0) And ((Lo16(Mp1) And KC_VIRTUALKEY) <> 0) And
       ((Hi16(Mp2) = VK_ENTER) Or (Hi16(Mp2) = VK_NEWLINE)) Then
    Begin
     If FdChoose(CtlText(FdEf)) Then PmDone(1);
     FdProc := 1;
    End
    Else FdProc := PmDlgKey(H, Msg, Mp1, Mp2);
   End;
  WM_CLOSE : PmDone(2);
 Else
  FdProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
 End;
End;

{ boite Ouvrir (Save False) ou Enregistrer (Save True) : FN recoit le nom
  complet choisi ; Mask : masque des fichiers ; Def : nom propose }
Function FileDialog(Title, Mask, Def : String; Save : Boolean; Var FN : String) : Boolean;
Var W, H, C, R : LongInt; S : String;
Begin
 FileDialog := False;
 If OsClient = 0 Then Exit;
 If Not FdClsDone Then
 Begin
  FdClsDone := True;
  Dummy := WinRegisterClass(OsHab, OsZ('CSMFILE'), LongInt(@FdProc), 0, 0);
 End;
 If FdDir = '' Then
 Begin
  GetDir(0, FdDir);
  If (FdDir = '') Or (FdDir[Length(FdDir)] <> '\') Then FdDir := FdDir + '\';
 End;
 FdMask := Mask;
 W := 464; H := 318;
 DlgEnter;
 FdFr := PmOpenBox('CSMFILE', Title, W, H, FdCl);
 If FdFr = 0 Then
 Begin
  DlgLeave;
  Exit;
 End;
 FdEf := WinCreateWindow(FdCl, WC_ENTRYFIELD, 0, WS_VISIBLE Or WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN,
   10, H - 50, W - 20, 20, FdCl, HWND_TOP, ID_PEF, 0, 0);
 Dummy := WinSendMsg(FdEf, EM_SETTEXTLIMIT, 250, 0);
 FdPath := WinCreateWindow(FdCl, WC_STATIC, 0, WS_VISIBLE Or SS_TEXT,
   110, H - 72, W - 120, 16, FdCl, HWND_TOP, ID_FPATH, 0, 0);
 C := CLR_PALEGRAY;
 Dummy := WinSetPresParam(FdPath, 4, 4, LongInt(@C));
 FdLbD := WinCreateWindow(FdCl, WC_LISTBOX, 0, WS_VISIBLE Or WS_TABSTOP,
   10, 70, 180, H - 70 - 98, FdCl, HWND_TOP, ID_FDIRS, 0, 0);
 FdLbF := WinCreateWindow(FdCl, WC_LISTBOX, 0, WS_VISIBLE Or WS_TABSTOP,
   200, 70, W - 210, H - 70 - 98, FdCl, HWND_TOP, ID_FFILES, 0, 0);
 FdChk := WinCreateWindow(FdCl, WC_BUTTON, OsZ('Tous les fichiers (*.*)'),
   WS_VISIBLE Or WS_TABSTOP Or BS_AUTOCHECKBOX,
   10, 42, 220, 20, FdCl, HWND_TOP, ID_FALL, 0, 0);
 Dummy := WinSetPresParam(FdChk, 4, 4, LongInt(@C));
 If FdShowAll Then Dummy := WinSendMsg(FdChk, BM_SETCHECK, 1, 0);
 If Save Then S := 'Enregistrer' Else S := 'Ouvrir';
 Dummy := WinCreateWindow(FdCl, WC_BUTTON, OsZ(S), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON Or BS_DEFAULT,
   W - 232, 8, 120, 26, FdCl, HWND_TOP, ID_POK, 0, 0);
 Dummy := WinCreateWindow(FdCl, WC_BUTTON, OsZ('Annuler'), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON,
   W - 104, 8, 96, 26, FdCl, HWND_TOP, ID_PCANCEL, 0, 0);
 FdFill;
 S := Def;
 If (S = '') And (Not Save) And (FdNFiles > 0) Then
 Begin
  Dummy := WinSendMsg(FdLbF, LM_SELECTITEM, 0, 1);
  S := FdFiles[0];
 End;
 Dummy := WinSetWindowText(FdEf, OsZ(S));
 Dummy := WinSendMsg(FdEf, EM_SETSEL, Length(S) Shl 16, 0);
 FdRes := '';
 R := PmModal(FdFr, FdEf);
 DlgLeave;
 If (R = 1) And (FdRes <> '') Then
 Begin
  FN := FdRes;
  FileDialog := True;
 End;
End;

{ --------------------------------------------------------------------- }
{ Actions (celles de la version DOS)                                    }
{ --------------------------------------------------------------------- }

Procedure Edit;
Var S : String; V : Double; Lo, Hi : String;
Begin
 Case Field Of
  1, 2 : Begin Lo := '0.000001'; Hi := '10000'; End;
  3 : Begin Lo := '0.000001'; Hi := '1000000'; End;
  4..8 : Begin Lo := '-1E9'; Hi := '1E9'; End;
  9 : Begin Lo := '1E-10'; Hi := '1'; End;
 Else
  Begin Lo := '1'; Hi := '30000 (entier)'; End;
 End;
 S := Ask('Modifier le param'#138'tre', Captions[Field] + ' :', F(P[Field], 6),
          'Valeur de ' + Lo + ' ' + #133 + ' ' + Hi);
 If S = '' Then Exit;
 If ParseReal(S, V) Then
  If Valid(Field, V) Then
  Begin
   P[Field] := V; Invalidate; Status := 'Param'#138'tre modifi'#130;
   Exit;
  End;
 Status := 'Valeur invalide ou hors limites';
 Dummy := PmBox('COMSOL', Status, MB_OK Or MB_ICONEXCLAMATION);
End;

Procedure ExportCSV(Name : String);
Var T : Text; I, J, E : LongInt; QX, QY : Double;
Begin
 If Not Solved Then
 Begin
  Log('Calculer avant l''export');
  Exit;
 End;
 Assign(T, Name);
 Rewrite(T);
 E := IOResult;
 If E = 0 Then
 Begin
  WriteLn(T, 'x_m;y_m;champ;flux_x;flux_y');
  For J := 1 To N - 1 Do
   For I := 1 To N - 1 Do
   Begin
    QX := -P[3] * (U[I + 1, J] - U[I - 1, J]) * N / (2 * P[1]);
    QY := -P[3] * (U[I, J + 1] - U[I, J - 1]) * N / (2 * P[2]);
    WriteLn(T, F(I * P[1] / N, 8), ';', F(J * P[2] / N, 8), ';', F(U[I, J], 8), ';', F(QX, 8), ';', F(QY, 8));
   End;
  E := IOResult;
  Close(T);
  If IOResult <> 0 Then E := 1;
 End;
 If E <> 0 Then
 Begin
  Fail('Export CSV impossible');
  Exit;
 End;
 Log('Tableau export'#130' : ' + Name);
End;

Function Quoted(S : String) : String;
Begin
 If Pos('"', S) > 0 Then Fail('Guillemet interdit dans un argument externe');
 Quoted := '"' + S + '"';
End;

Procedure ExternalRun(FileName : String; FromCLI : Boolean);
Var Engine, Args, A : String; I, Code : LongInt;
Begin
 Engine := GetEnv('COMSOL_BATCH');
 If Engine = '' Then
 Begin
  If FromCLI Then Fail('MPH/classe : d'#130'finir COMSOL_BATCH vers comsolbatch.exe')
  Else
  Begin
   Dummy := PmBox('Moteur externe', 'MPH exige le moteur COMSOL install'#130'.' + #10 +
     'D'#130'finir COMSOL_BATCH vers comsolbatch.exe.', MB_OK Or MB_INFORMATION);
   Exit;
  End;
 End;
 Args := '';
 If FromCLI Then
 Begin
  For I := 1 To ParamCount Do
  Begin
   A := ParamStr(I);
   If Upper(A) <> 'BATCH' Then
   Begin
    If Length(Args) + Length(A) + 3 > 240 Then Fail('Arguments externes trop longs');
    Args := Args + Quoted(A) + ' ';
   End;
  End;
 End
 Else
 Begin
  If Pos('"', FileName) > 0 Then
  Begin
   Fail('Guillemet interdit dans un argument externe');
   Exit;
  End;
  Args := '-inputfile ' + Quoted(FileName);
 End;
 SwapVectors; Exec(Engine, Args); SwapVectors; Code := DosError;
 If Code <> 0 Then
 Begin
  Fail('Impossible de lancer COMSOL_BATCH : ' + IntToStr(Code));
  Exit;
 End;
 Code := DosExitCode;
 If FromCLI Then
 Begin
  WriteLn('Moteur COMSOL termin'#130', code : ', Code);
  Halt(Code);
 End;
 Log('Moteur COMSOL termin'#130', code : ' + IntToStr(Code));
 Dummy := PmBox('Moteur externe', Status, MB_OK Or MB_INFORMATION);
End;

Procedure ActKeys;
Begin
 TdClear;
 TdAdd('#Commandes du solveur');
 TdAdd('');
 TdCol('F1', 'Cette aide', 18);
 TdCol('F5', 'Calculer l'''#130'tude std1', 18);
 TdCol('F10, Alt+lettre', 'Barre de menus', 18);
 TdCol('Fl'#138'ches', 'Parcourir l''arbre du mod'#138'le', 18);
 TdCol('Tab', 'Param'#138'tre suivant', 18);
 TdCol('Entr'#130'e', 'Modifier le param'#138'tre choisi', 18);
 TdCol('Ctrl+O / Ctrl+S', 'Ouvrir / enregistrer un mod'#138'le CSM', 18);
 TdCol('Echap', 'Annuler le calcul, sinon quitter', 18);
 TdAdd('');
 TdAdd('L''arbre, les param'#138'tres et les boutons de la barre');
 TdAdd('d''outils se choisissent aussi d''un clic.');
 TdShow('Commandes');
End;

Procedure ActModel;
Begin
 TdClear;
 TdAdd('#Mod'#138'le et limites');
 TdAdd('Solveur 2D : -div(k grad u) = source, bords fix'#130's.');
 TdAdd('MPH natif : moteur externe ; fichiers autonomes .csm.');
 TdAdd('');
 TdAdd('Diff'#130'rences finies sur n x n cellules, Gauss-Seidel');
 TdAdd('jusqu'''#133' la tol'#130'rance ou au nombre maximal d''it'#130'rations.');
 TdAdd('');
 TdCol('Largeur, hauteur (m)', '0.000001 '#133' 10000', 30);
 TdCol('Conductivit'#130, '0.000001 '#133' 1000000', 30);
 TdCol('Source, bords', '-1E9 '#133' 1E9', 30);
 TdCol('Tol'#130'rance absolue', '1E-10 '#133' 1', 30);
 TdCol('It'#130'rations maximales', '1 '#133' 30000 (entier)', 30);
 TdCol('Subdivisions n', '4 '#133' 40 (entier)', 30);
 TdShow('Mod'#138'le et limites');
End;

Procedure ActAbout;
Begin
 TdClear;
 TdAdd('#' + PROG_TITLE);
 TdAdd('');
 TdAdd('Solveur autonome 2D par diff'#130'rences finies dans le');
 TdAdd('genre de COMSOL Multiphysics : conduction thermique');
 TdAdd('ou potentiel '#130'lectrique stationnaire, format CSM,');
 TdAdd('mode lot compatible avec comsolbatch.');
 TdAdd('Ce n''est pas le moteur COMSOL.');
 TdAdd('');
 TdAdd('Port'#130' du d'#130'p'#147't BALLISTICS-0 pour OS2-Zero');
 TdAdd('(Presentation Manager), compil'#130' par OS2PC.');
 TdAdd('https://www.gladir.com/ballistics-0');
 TdShow('A propos de COMSOL');
End;

Procedure MenuInit; Forward;

{ debut du calcul interactif : il avance ensuite a la minuterie }
Procedure StartSolve;
Begin
 SolveInit;
 Status := 'Calcul en cours... Echap annule';
 Solving := True;
 LastShow := 0;
End;

Procedure StopSolve;
Begin
 If Not Solving Then Exit;
 Solving := False;
 Cancelled := True;
 SolveEnd;
End;

{ les commandes qui changent le modele attendent la fin du calcul }
Function Busy(Id : LongInt) : Boolean;
Begin
 Busy := Solving And Not ((Id = CM_QUIT) Or (Id = CM_CANCEL) Or ((Id >= 601) And (Id <= 604)) Or
         (Id = CM_KEYS) Or (Id = CM_MODEL) Or (Id = CM_ABOUT));
End;

Procedure Command(Id : LongInt);
Var S : String; V : Double;
Begin
 If Busy(Id) Then Exit;
 FailFlag := False;
 Case Id Of
  CM_NEW : NewModel;
  CM_OPEN :
   If FileDialog('Ouvrir un mod'#138'le texte .csm', '*.CSM', 'MODELE.CSM', False, S) Then LoadModel(S);
  CM_SAVE :
   If FileDialog('Enregistrer le mod'#138'le .csm', '*.CSM', BaseName(ModelFile), True, S) Then SaveModel(S);
  CM_MPH :
   If GetEnv('COMSOL_BATCH') = '' Then ExternalRun('', False)
   Else If FileDialog('Ex'#130'cuter avec le moteur COMSOL externe', '*.MPH', 'MODELE.MPH', False, S) Then
    ExternalRun(S, False);
  CM_CSV :
   If FileDialog('Exporter les r'#130'sultats CSV', '*.CSV', 'RESULTAT.CSV', True, S) Then ExportCSV(S);
  CM_QUIT : Dummy := WinPostMsg(OsClient, WM_CLOSE, 0, 0);
  CM_EDIT : Edit;
  CM_NEXTF :
   Begin
    Inc(Field);
    If Field > NP Then Field := 1;
   End;
  301, 302 :
   Begin
    Physics := Id - CM_PHYS - 1; Invalidate;
   End;
  CM_MESH :
   Begin
    MeshReady := True; Status := 'Maillage structur'#130' construit';
   End;
  CM_SUBDIV :
   Begin
    S := Ask('Maillage', 'Subdivisions par axe (4..40) :', IntToStr(N), '');
    If ParseReal(S, V) Then
     If (V >= 4) And (V <= MaxN) And (V = Trunc(V)) Then
     Begin
      N := Round(V); MeshReady := False; Invalidate;
     End;
   End;
  CM_CLRMESH :
   Begin
    MeshReady := False; Invalidate;
   End;
  CM_SOLVE : StartSolve;
  CM_CANCEL : StopSolve;
  CM_CLRSOL : Invalidate;
  CM_RESET : NewModel;
  601..604 : View := Id - CM_VIEW - 1;
  CM_KEYS : ActKeys;
  CM_MODEL : ActModel;
  CM_ABOUT : ActAbout;
 End;
 If OsClient <> 0 Then
 Begin
  { choix grises tenus a jour : PM choisit le premier article actif a
    l'ouverture d'un menu, avant WM_INITMENU }
  MenuInit;
  Redraw;
 End;
End;

{ une tranche de calcul (minuterie) }
Procedure SolveSlice;
Var T0 : LongInt; Done : Boolean;
Begin
 T0 := KTicks;
 Repeat
  Done := SolveIter;
 Until Done Or (KTicks - T0 >= SLICE_MS) Or (KTicks < T0);
 If Done Then
 Begin
  Solving := False;
  SolveEnd;
  MenuInit;
  Redraw;
 End
 Else If (KTicks - LastShow >= 250) Or (KTicks < LastShow) Then
 Begin
  LastShow := KTicks;
  Redraw;
 End;
End;

{ --------------------------------------------------------------------- }
{ Barre de menus d'OS/2                                                 }
{ --------------------------------------------------------------------- }

Procedure MnB(V : LongInt);
Begin
 MenuT[MenuLen] := V And 255;
 Inc(MenuLen);
End;

Procedure MnW(V : LongInt);
Begin
 MnB(V And 255);
 MnB((V Shr 8) And 255);
End;

Function MnOpen : LongInt;
Begin
 MnOpen := MenuLen;
 MnW(0); MnW(0); MnW(0);
End;

Procedure MnClose(H, Count : LongInt);
Begin
 WrW(LongInt(@MenuT) + H, MenuLen - H);
 WrW(LongInt(@MenuT) + H + 4, Count);
End;

Procedure MnItem(Style, Attr, Id : LongInt; S : String);
Var I : LongInt;
Begin
 MnW(Style); MnW(Attr); MnW(Id);
 If (Style And MIS_SEPARATOR) = 0 Then
 Begin
  For I := 1 To Length(S) Do MnB(Ord(S[I]));
  MnB(0);
 End;
End;

Procedure MnAttr(Id, Attr : LongInt; On : Boolean);
Var V : LongInt;
Begin
 If OsMenu = 0 Then Exit;
 If On Then V := Attr Else V := 0;
 Dummy := WinSendMsg(OsMenu, MM_SETITEMATTR, Id Or $10000, Attr Or (V Shl 16));
End;

Procedure BuildMenuBar;
Var H0, H1 : LongInt;
Begin
 MenuLen := 0;
 H0 := MnOpen;
 MnItem(MIS_TEXT Or MIS_SUBMENU, 0, 901, '~Fichier');
 H1 := MnOpen;
 MnItem(MIS_TEXT, 0, CM_NEW, '~Nouveau mod'#138'le');
 MnItem(MIS_TEXT, 0, CM_OPEN, '~Ouvrir un mod'#138'le CSM...'#9'Ctrl+O');
 MnItem(MIS_TEXT, 0, CM_SAVE, '~Enregistrer le mod'#138'le CSM...'#9'Ctrl+S');
 MnItem(MIS_SEPARATOR, 0, 801, '');
 MnItem(MIS_TEXT, 0, CM_MPH, 'E~x'#130'cuter un MPH externe...');
 MnItem(MIS_TEXT, 0, CM_CSV, 'Exporter le ~tableau CSV...');
 MnItem(MIS_SEPARATOR, 0, 802, '');
 MnItem(MIS_TEXT, 0, CM_QUIT, '~Quitter'#9'Echap');
 MnClose(H1, 8);
 MnItem(MIS_TEXT Or MIS_SUBMENU, 0, 902, '~Mod'#138'le');
 H1 := MnOpen;
 MnItem(MIS_TEXT, 0, CM_EDIT, '~Modifier le param'#138'tre...'#9'Entr'#130'e');
 MnItem(MIS_TEXT, 0, CM_NEXTF, 'Param'#138'tre ~suivant'#9'Tab');
 MnClose(H1, 2);
 MnItem(MIS_TEXT Or MIS_SUBMENU, 0, 903, '~Physique');
 H1 := MnOpen;
 MnItem(MIS_TEXT, 0, CM_PHYS + 1, '~Conduction thermique');
 MnItem(MIS_TEXT, 0, CM_PHYS + 2, '~Potentiel '#130'lectrique');
 MnClose(H1, 2);
 MnItem(MIS_TEXT Or MIS_SUBMENU, 0, 904, 'M~aillage');
 H1 := MnOpen;
 MnItem(MIS_TEXT, 0, CM_MESH, '~Construire le maillage');
 MnItem(MIS_TEXT, 0, CM_SUBDIV, '~Nombre de subdivisions...');
 MnItem(MIS_TEXT, 0, CM_CLRMESH, '~Effacer le maillage');
 MnClose(H1, 3);
 MnItem(MIS_TEXT Or MIS_SUBMENU, 0, 905, '~Etude');
 H1 := MnOpen;
 MnItem(MIS_TEXT, 0, CM_SOLVE, '~Calculer std1'#9'F5');
 MnItem(MIS_TEXT, 0, CM_CANCEL, '~Annuler le calcul'#9'Echap');
 MnItem(MIS_SEPARATOR, 0, 803, '');
 MnItem(MIS_TEXT, 0, CM_CLRSOL, '~Effacer la solution');
 MnItem(MIS_TEXT, 0, CM_RESET, '~Initialiser les valeurs');
 MnClose(H1, 5);
 MnItem(MIS_TEXT Or MIS_SUBMENU, 0, 906, '~R'#130'sultats');
 H1 := MnOpen;
 MnItem(MIS_TEXT, 0, CM_VIEW + 1, '~Champ scalaire');
 MnItem(MIS_TEXT, 0, CM_VIEW + 2, '~Maillage');
 MnItem(MIS_TEXT, 0, CM_VIEW + 3, '~Flux / courant');
 MnItem(MIS_TEXT, 0, CM_VIEW + 4, '~G'#130'om'#130'trie');
 MnClose(H1, 4);
 MnItem(MIS_TEXT Or MIS_SUBMENU, 0, 907, 'A~ide');
 H1 := MnOpen;
 MnItem(MIS_TEXT, 0, CM_KEYS, '~Commandes...'#9'F1');
 MnItem(MIS_TEXT, 0, CM_MODEL, '~Mod'#138'le et limites...');
 MnItem(MIS_SEPARATOR, 0, 804, '');
 MnItem(MIS_TEXT, 0, CM_ABOUT, '~A propos de COMSOL...');
 MnClose(H1, 4);
 MnClose(H0, 7);
 OsMenu := WinCreateMenu(OsFrame, LongInt(@MenuT));
End;

{ coches et choix grises, mis a jour a l'ouverture des menus }
Procedure MenuInit;
Var I : LongInt;
Begin
 For I := CM_NEW To CM_CSV Do MnAttr(I, MIA_DISABLED, Solving);
 MnAttr(CM_CSV, MIA_DISABLED, Solving Or Not Solved);
 MnAttr(CM_EDIT, MIA_DISABLED, Solving);
 MnAttr(CM_NEXTF, MIA_DISABLED, Solving);
 For I := 0 To 1 Do
 Begin
  MnAttr(CM_PHYS + 1 + I, MIA_CHECKED, Physics = I);
  MnAttr(CM_PHYS + 1 + I, MIA_DISABLED, Solving);
 End;
 MnAttr(CM_MESH, MIA_DISABLED, Solving);
 MnAttr(CM_SUBDIV, MIA_DISABLED, Solving);
 MnAttr(CM_CLRMESH, MIA_DISABLED, Solving Or Not MeshReady);
 MnAttr(CM_SOLVE, MIA_DISABLED, Solving);
 MnAttr(CM_CANCEL, MIA_DISABLED, Not Solving);
 MnAttr(CM_CLRSOL, MIA_DISABLED, Solving Or Not Solved);
 MnAttr(CM_RESET, MIA_DISABLED, Solving);
 For I := 0 To 3 Do MnAttr(CM_VIEW + 1 + I, MIA_CHECKED, View = I);
End;

{ --------------------------------------------------------------------- }
{ Clavier, souris, procedure de la fenetre                              }
{ --------------------------------------------------------------------- }

{ touches de la version DOS ; False : touche laissee a PM (Alt+lettre
  et F10 pour les menus...) }
Function KeyChar(Mp1, Mp2 : LongInt) : Boolean;
Var Fl, Ch, Vk : LongInt;
Begin
 KeyChar := True;
 Fl := Lo16(Mp1); Ch := Lo16(Mp2) And 255; Vk := Hi16(Mp2);
 If ((Fl And KC_KEYUP) <> 0) Or ((Fl And KC_ALT) <> 0) Then
 Begin
  KeyChar := False;
  Exit;
 End;
 If Solving Then
 Begin
  { pendant le calcul : Echap seulement, comme la version DOS }
  If ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = VK_ESC) Then
  Begin
   Command(CM_CANCEL);
   Exit;
  End;
  { F10 laissee a PM (barre de menus) ; le reste est ignore }
  If ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = VK_F1 + 9) Then KeyChar := False;
  Exit;
 End;
 If (Fl And KC_CTRL) <> 0 Then
 Begin
  If (Ch = 15) Or (Ch = Ord('o')) Or (Ch = Ord('O')) Then Command(CM_OPEN)
  Else If (Ch = 19) Or (Ch = Ord('s')) Or (Ch = Ord('S')) Then Command(CM_SAVE)
  Else KeyChar := False;
  Exit;
 End;
 If (Fl And KC_VIRTUALKEY) <> 0 Then
 Begin
  Case Vk Of
   VK_F5 :
    Begin
     Command(CM_SOLVE);
     Exit;
    End;
   VK_F1 :
    Begin
     Command(CM_KEYS);
     Exit;
    End;
   VK_UP, VK_DOWN :
    Begin
     If (Vk = VK_UP) And (Selected > 1) Then Dec(Selected);
     If (Vk = VK_DOWN) And (Selected < 11) Then Inc(Selected);
     Redraw;
     Exit;
    End;
   VK_ENTER, VK_NEWLINE :
    Begin
     Command(CM_EDIT);
     Exit;
    End;
   VK_TAB :
    Begin
     Command(CM_NEXTF);
     Exit;
    End;
   VK_ESC :
    Begin
     Command(CM_QUIT);
     Exit;
    End;
  End;
 End;
 KeyChar := False;
End;

{ clic dans l'image (Click de la version DOS) }
Procedure Click(X, Y : LongInt);
Var I : LongInt;
Begin
 If (Y >= 2) And (Y <= 20) Then
 Begin
  For I := 1 To 5 Do
   If (X >= TbX1[I]) And (X <= TbX2[I]) Then
    Case I Of
     1 : Command(CM_NEW);
     2 : Command(CM_OPEN);
     3 : Command(CM_SAVE);
     4 : Command(CM_MESH);
    Else
     If Solving Then Command(CM_CANCEL) Else Command(CM_SOLVE);
    End;
  Exit;
 End;
 If Solving Then Exit;
 If (X < 182) And (Y >= TREE_Y) And (Y < TREE_Y + 11 * 18) Then
 Begin
  Selected := (Y - TREE_Y) Div 18 + 1;
  Case Selected Of
   3 : Field := 1;
   5 :
    Begin
     Field := 1; View := 3;
    End;
   6 : Field := 3;
   7 : Field := 4;
   8 : Field := 5;
   9 : View := 1;
   10 : Field := 9;
   11 : View := 0;
  End;
  MenuInit;
  Redraw;
 End;
 If (X >= 185) And (X <= 383) And (Y >= SET_Y) And (Y < SET_Y + NP * 31) Then
 Begin
  Field := (Y - SET_Y) Div 31 + 1;
  Redraw;
  Command(CM_EDIT);
 End;
End;

Function ClientProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps : LongInt;
Begin
 ClientProc := 0;
 Case Msg Of
  WM_PAINT :
   Begin
    Hps := WinBeginPaint(H, 0, 0);
    BlitCanvas(Hps);
    DrawStatus(Hps);
    Dummy := WinEndPaint(Hps);
   End;
  WM_TIMER :
   If Lo16(Mp1) = 1 Then
   Begin
    If Solving And (InDlg = 0) Then SolveSlice
    Else If (Pending <> 0) And CanShow Then ShowFrame;
   End;
  WM_CHAR :
   If KeyChar(Mp1, Mp2) Then ClientProc := 1
   Else ClientProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  WM_COMMAND : Command(Lo16(Mp1));
  WM_INITMENU :
   Begin
    MenuUp := 1; MenuStale := 0;
    MenuInit;
   End;
  WM_MENUEND :
   Begin
    MenuUp := 0;
    Pending := 1;
   End;
  WM_BUTTON1DOWN :
   Begin
    Dummy := WinSetFocus(HWND_DESKTOP, H);
    If InDlg = 0 Then Click(S16(Mp1), CLH - 1 - S16(Mp1 Shr 16));
    ClientProc := 1;
   End;
  WM_CLOSE : Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
 Else
  ClientProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
 End;
End;

Procedure OpenGraphics;
Var Fl, Fw, Fh, Sw, Sh, X, Y : LongInt; Rc : Array[0..3] Of LongInt;
Begin
 InitBmi;
 Draw;
 OsHab := WinInitialize(0);
 OsHmq := WinCreateMsgQueue(OsHab, 64);
 Dummy := WinRegisterClass(OsHab, OsZ('COMSOL'), LongInt(@ClientProc), 0, 0);
 Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_TASKLIST Or FCF_DLGBORDER;
 OsFrame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), OsZ('COMSOL'),
   OsZ2('COMSOL autonome'), 0, 0, 0, LongInt(@OsClient));
 If (OsFrame = 0) Or (OsClient = 0) Then Fail('Impossible d''ouvrir la fen'#136'tre');
 GraphOpen := True;
 BuildMenuBar;
 MenuInit;
 SetTitle;
 Rc[0] := 0; Rc[1] := 0; Rc[2] := CLW; Rc[3] := CLH;
 Dummy := WinCalcFrameRect(OsFrame, LongInt(@Rc), 0);
 Fw := Rc[2] - Rc[0]; Fh := Rc[3] - Rc[1];
 Sw := WinQuerySysValue(HWND_DESKTOP, 20); Sh := WinQuerySysValue(HWND_DESKTOP, 21);
 X := (Sw - Fw) Div 2; Y := (Sh - Fh) Div 2;
 If X < 0 Then X := 0;
 If Y < 0 Then Y := Sh - Fh;
 Dummy := WinSetWindowPos(OsFrame, HWND_TOP, X, Y, Fw, Fh,
   SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
 Dummy := WinSetFocus(HWND_DESKTOP, OsClient);
 Dummy := WinStartTimer(OsHab, OsClient, 1, TIMER_MS);
End;

{ --------------------------------------------------------------------- }
{ Verifications numeriques (/TEST) : resultat sur COM1                  }
{ --------------------------------------------------------------------- }

Procedure Check(B : Boolean; S : String);
Begin
 If Not B Then Fail('TEST : ' + S);
End;

Procedure Tests;
Var I, J : LongInt; Error : Double;
Begin
 ComLog('COMSOL : verifications numeriques (' + PROG_TITLE + ')');
 NewModel;
 For I := 5 To 8 Do P[I] := 300;
 Solve; Check(Converged, 'champ constant convergence');
 ComLog('champ constant : iterations ' + IntToStr(Iter) + ', variation ' + F(Residual, 12));
 For J := 0 To N Do
  For I := 0 To N Do Check(Abs(U[I, J] - 300) < 1.0E-8, 'champ constant');
 NewModel; N := 16; P[1] := 1; P[2] := 1; P[3] := 1; P[4] := 1;
 For I := 5 To 8 Do P[I] := 0;
 P[9] := 1.0E-8; Solve;
 Check(Converged, 'Poisson convergence'); Check(U[8, 8] > 0, 'source positive');
 Error := 0;
 For J := 1 To N - 1 Do
  For I := 1 To N - 1 Do
   If Abs((4 * U[I, J] - U[I - 1, J] - U[I + 1, J] - U[I, J - 1] - U[I, J + 1]) * Sqr(N) - 1) > Error Then
    Error := Abs((4 * U[I, J] - U[I - 1, J] - U[I + 1, J] - U[I, J - 1] - U[I, J + 1]) * Sqr(N) - 1);
 ComLog('Poisson : iterations ' + IntToStr(Iter) + ', variation ' + F(Residual * 1.0E9, 6) + 'e-9, u(8,8) ' +
     F(U[8, 8], 12) + ', u(4,8) ' + F(U[4, 8], 12) + ', residu ' + F(Error * 1.0E6, 6) + 'e-6');
 Check(Error < 0.0001, 'residu equation');
 Check(Abs(U[4, 8] - U[12, 8]) < 0.00001, 'symetrie');
 P[10] := 1; Solve; Check(Not Converged, 'non convergence signalee');
 ComLog('limite : iterations ' + IntToStr(Iter) + ', variation ' + F(Residual, 12));
 { modele de chaleur de l'exemple (bord gauche a 350 K) }
 NewModel; P[5] := 350; Solve;
 Check(Converged, 'chaleur convergence');
 ComLog('chaleur : iterations ' + IntToStr(Iter) + ', variation ' + F(Residual, 12) + ', u(1,10) ' +
     F(U[1, 10], 8) + ', u(10,10) ' + F(U[10, 10], 8) + ', u(19,10) ' + F(U[19, 10], 8) +
     ', u(5,15) ' + F(U[5, 15], 8));
 ComLog('OK : champ constant, Poisson, residu, symetrie, limite iterations.');
End;

{ --------------------------------------------------------------------- }
{ Programme principal (comme la version DOS)                            }
{ --------------------------------------------------------------------- }

{ --------------------------------------------------------------------- }
{ Repertoire des exemples (modeles .CSM et PARAMS.TXT) : C:\COMSOL, sur le lecteur du programme.
  Les exemples ne sont plus a la racine du disque : lance sans fichier
  (bureau), le programme se place dans ce repertoire, et la boite Ouvrir
  montre directement ses fichiers ; en mode /TEST ou en ligne de
  commande, un nom de fichier relatif absent du repertoire courant est
  cherche dans ce repertoire (SmpFile).                                 }
{ --------------------------------------------------------------------- }
Function SmpDir : String;
Var S : String;
Begin
 S := ParamStr(0);
 If (Length(S) >= 2) And (S[2] = ':') Then S := Copy(S, 1, 2) Else S := 'C:';
 SmpDir := S + '\COMSOL';
End;

Function SmpFile(N : String) : String;
Var F : File;
Begin
 SmpFile := N;
 If (N = '') Or (Pos('\', N) > 0) Or (Pos('/', N) > 0) Or (Pos(':', N) > 0) Then Exit;
 Assign(F, N);
 Reset(F, 1);
 If IOResult = 0 Then Close(F) Else SmpFile := SmpDir + '\' + N;
End;

Procedure SmpGo;
Begin
 ChDir(SmpDir);
 If IOResult <> 0 Then ;
End;

Var
 HasBatch : Boolean;

BEGIN
 OsHab := 0; OsFrame := 0; OsClient := 0; OsMenu := 0; TestMode := False;
 InDlg := 0; MenuUp := 0; MenuStale := 0; Pending := 1;
 PmLevel := 0; PmTopFr := 0; TdClsDone := False; FmClsDone := False; FmActive := False;
 FdClsDone := False; FdDir := ''; FdMask := ''; FdShowAll := False; CurTitle := '';
 InputFile := ''; OutputFile := ''; LogFile := ''; Study := ''; Job := ''; Method := '';
 ParamFile := ''; PNam := ''; PList := ''; PIndex := ''; LicenseFile := '';
 NoSave := False; Graphics := False; LogOut := False; ClearMeshOpt := False; ClearSolOpt := False;
 CancelOpt := False; Testing := False; BatchMode := False; Solving := False; Residual := 0;
 NewModel; Alive := 10; Quit := False; GraphOpen := False;
 Parse;
 { modeles .CSM et fichier de parametres relatifs : aussi cherches dans C:\COMSOL }
 If Extension(InputFile) = '.CSM' Then InputFile := SmpFile(InputFile);
 If Extension(LicenseFile) = '.CSM' Then LicenseFile := SmpFile(LicenseFile);
 ParamFile := SmpFile(ParamFile);
 If Testing Then
 Begin
  TestMode := True;
  Tests;
  Halt(0);
 End;
 If InputFile <> '' Then If Extension(InputFile) <> '.CSM' Then ExternalRun(InputFile, True);
 If CancelOpt Then
 Begin
  LogOut := True; Log('Ex'#130'cution annul'#130'e avant calcul (aucun processus distant arr'#136't'#130')');
  Halt(2);
 End;
 If LicenseFile <> '' Then
 Begin
  If Extension(LicenseFile) <> '.CSM' Then ExternalRun(LicenseFile, True);
  LoadModel(LicenseFile); WriteLn('Mod'#138'le CSM autonome : aucune licence COMSOL requise.');
  Halt(0);
 End;
 If InputFile <> '' Then LoadModel(InputFile);
 If (Study <> '') And (Study <> 'std1') Then Fail(#144'tude autonome disponible : std1');
 If (Job <> '') And (Job <> 'sol1') Then Fail('T'#131'che autonome disponible : sol1');
 If (Method <> '') And (Method <> 'reset') And (Method <> 'mesh') And (Method <> 'solve') Then
  Fail('M'#130'thodes : reset, mesh, solve');
 If Method = 'reset' Then NewModel;
 ReadParams; ApplyLists;
 If ClearMeshOpt Then
 Begin
  MeshReady := False; Invalidate;
 End;
 If ClearSolOpt Then Invalidate;
 HasBatch := BatchMode Or (InputFile <> '') Or (OutputFile <> '') Or (Method <> '') Or (Study <> '') Or
             (Job <> '');
 If HasBatch Then
 Begin
  If Method = 'mesh' Then
  Begin
   MeshReady := True; Log('Maillage construit');
  End
  Else Solve;
  If Not NoSave Then
  Begin
   If OutputFile = '' Then OutputFile := 'RESULTAT.CSM';
   If Extension(OutputFile) <> '.CSM' Then Fail('Sortie autonome : extension .csm requise');
   SaveModel(OutputFile);
  End;
  If Not Graphics Then
  Begin
   If Not Converged And (Method <> 'mesh') Then Halt(3) Else Halt(0);
  End;
 End;
 If ParamCount = 0 Then SmpGo;              { la boite Ouvrir montre C:\COMSOL }
 OpenGraphics;
 While WinGetMsg(OsHab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do
  Dummy := WinDispatchMsg(OsHab, LongInt(@Qmsg));
 Dummy := WinStopTimer(OsHab, OsClient, 1);
 Dummy := WinDestroyWindow(OsFrame);
END.
