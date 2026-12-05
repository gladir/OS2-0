{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @version: 1.00
  @website(https://www.gladir.com/ballistics-0)
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: CHAIRGUN - Calculateur balistique libre (clone de ChairGun)
                pour carabines a air comprime : trajectoire, vitesse,
                energie, derive au vent, temps de vol, reticule, zero
                optimal, pour le Presentation Manager d'OS2-Zero (dossier
                Technologie).

  Ligne de commande :
    CHAIRGUN            ouvrir la fenetre du calculateur
    CHAIRGUN /TEST      controles numeriques (resultat sur COM1)
    CHAIRGUN /?         aide

  Fonctionnement :
    Modele autonome simplifie, en unites SI : ce n'est ni le moteur
    proprietaire de Hawke ni une table G1/G7. Seize champs decrivent le
    tir : calibre (mm), masse du plomb (g), coefficient balistique BC,
    vitesse initiale (m/s), distance du zero (m), hauteur de la lunette
    au-dessus de l'axe du canon (cm), portee etudiee (m), pas du tableau
    (m), inclinaison du tir (degres), vent (km/h) et son angle (degres,
    90 : vent de travers venant de la gauche), grossissement de la
    lunette, valeur d'un clic de tourelle (MOA), zone utile (diametre de
    la cible, cm), temperature (C) et pression (hPa).

    La densite de l'air vient de la loi des gaz parfaits :
      rho = pression * 100 / (287,05 * (temperature + 273,15)).
    La trainee est reduite a une constante K (1/m) :
      K = 0,5 * rho * Cd * A / m, avec Cd = 0,30 * 0,021 / BC,
      A = pi * (calibre / 2000)^2 et m = masse / 1000.
    La vitesse decroit alors de facon exponentielle avec la distance x :
      v(x) = v0 * exp(-K x), temps de vol t(x) = (exp(K x) - 1) / (K v0),
      chute d(x) = g / 2 * t(x)^2 * cos(inclinaison), g = 9,80665.
    Le point d'impact (POI, en cm, par rapport a la ligne de visee) pour
    un zero a la distance z et une lunette a la hauteur h (m) :
      POI(x, z) = 100 * (-h + (h + d(z)) * x / z - d(x)).
    Correction en milliradians : mils = -POI * 10 / x ; en clics :
    mils / (clic * pi / 10,8). Energie : m / 2 * v^2 (J). Derive au vent
    (regle du retard de Didion) : 100 * vent / 3,6 * sin(angle) *
    (t(x) - x / v0) (cm). Une combinaison de champs qui donnerait une
    trainee demesuree (K * 500 > 12) est refusee.

    L'ecran montre les quatre courbes de zero (10, 20, 30 et 50 m, a
    cocher), les seize champs (un clic ou Entree pour en changer un), le
    tableau (distance, POI, clics, mils, vitesse ; Pg.prec. / Pg.suiv.
    pour le faire defiler), le reticule (Mil-Dot, demi Mil-Dot ou Duplex,
    avec les reperes de distance places selon la correction en mils
    multipliee par le grossissement) et le graphique choisi
    (trajectoire, vitesse, energie, derive ou temps de vol), avec la
    courbe du zero courant en rouge, la grille et la zone utile (bande
    rose : POI dans +/- zone / 2).

    Outils : Zero optimal (pour chaque zero de 1 m a la portee, la plus
    longue plage continue, par pas de 0,5 m, ou le POI reste dans la zone
    utile ; le meilleur zero est retenu) ; Mesurer le BC (une vitesse
    mesuree a une distance donnee fixe K' = -ln(v / v0) / D, et le BC
    devient BC * K / K') ; Estimer la distance (taille de la cible en cm
    * 10 / taille apparente en mils).

    Fichiers : profil .CHG (texte : la ligne CHAIRGUN 1 puis les seize
    valeurs, une par ligne, avec dix decimales ; un profil invalide ou
    hors limites est refuse sans toucher aux valeurs en cours) et export
    du tableau en CSV (separateur ; : distance_m, poi_cm, clics, mils,
    chute_cm, vitesse_ms, energie_J, temps_s, derive_cm, un pas du
    tableau par ligne jusqu'a la portee).

  Touches : F1 commandes, F10 ou Alt+lettre barre de menus, fleches
  choix du champ, Tab champ suivant, Entree modifier le champ, 1 a 4
  courbes de zero, Pg.prec. / Pg.suiv. tableau, Ctrl+O ouvrir un profil,
  Ctrl+S enregistrer le profil, Echap quitter.

  Portage vers OS2-Zero de CHAIRGUN.PAS du depot BALLISTICS-0 (Turbo
  Pascal 7, Free Pascal 3.2 : unites Graph (BGI 640 x 480), Crt et souris
  INT 33h, menus deroulants et boites de saisie dessines par le
  programme) : le modele, les seize champs et leurs bornes, le tableau,
  les graphiques, le reticule, les outils, le format des profils et du
  CSV, les touches et le mode /TEST sont conserves, avec les memes
  calculs. Pour OS/2 :
    - fenetre de Presentation Manager ; barre de menus d'OS/2 (Fichier,
      Affichage, Graphiques, Reticule, Outils, Aide) construite en
      memoire puis creee par WinCreateMenu, a la place des menus dessines
      a la main : mnemoniques, raccourcis, coches (grille, zone utile,
      reticule, les quatre courbes de zero, graphique et reticule
      choisis) et choix grises (defilement du tableau au debut ou a la
      fin) ;
    - boites de dialogue grises d'OS/2 a la place des boites de saisie :
      modification d'un champ (avec ses bornes), Mesurer le BC et
      Estimer la distance (deux champs chacune), boites Ouvrir et
      Enregistrer des profils et du CSV (champ du nom, listes des
      repertoires et des fichiers, case Tous les fichiers) ; messages et
      resultats par WinMessageBox ; Commandes, Modele et limites (avec le
      tableau des bornes) et A propos dans des boites de texte ;
    - ecran dessine dans une image en memoire de 640 x 412 en 16 couleurs
      (police 8 x 8 du BGI) montree par GpiDrawBits, aux couleurs
      d'OS/2 (fond gris, champs blancs en creux, champ choisi en bleu,
      tableau, graphique et reticule sur fond blanc) ; les cases des
      courbes de zero sont de vraies cases a cocher ; la mise en page est
      resserree de 44 points pour tenir sous la barre de menus dans un
      ecran de 640 x 480 ; ligne d'etat d'OS/2 en bas de la fenetre ;
    - les points du Mil-Dot sont pleins, et le Duplex a ses traits
      epais exterieurs (la version DOS ne tracait que la croix fine) ;
    - les nombres (champs et profils) sont lus par un analyseur qui
      refuse les valeurs demesurees (le processeur arithmetique d'OS2-Zero
      ne masque pas les debordements) ; le zero optimal calcule une fois
      la chute a chaque demi-metre (memes resultats, beaucoup plus vite :
      un programme de PM n'est pas preempte) ;
    - /TEST : les controles de la version DOS, plus le tableau CSV des
      valeurs initiales, la derive au vent et le zero optimal, ecrits sur
      COM1 (comparables a la version DOS compilee par Free Pascal).
}

Program CHAIRGUN;

{$R-,S-,I-}

Const
 PROG_TITLE = 'ChairGun libre 1.00 - Ballistics-0';

 NF = 16;
 Labels : Array[1..NF] Of String[20] = ('Calibre mm', 'Masse g', 'Coefficient BC',
  'Vitesse m/s', 'Z'#130'ro m', 'Lunette cm', 'Port'#130'e m', 'Pas tableau m',
  'Inclinaison '#248, 'Vent km/h', 'Angle vent '#248, 'Grossissement',
  'Clic MOA', 'Zone utile cm', 'Temp'#130'rature '#248'C', 'Pression hPa');
 Defaults : Array[1..NF] Of Double = (4.5, 0.547, 0.021, 176, 20, 7.36, 65, 5, 0, 0, 90, 10,
  0.25, 4, 15, 1013.25);
 Minima : Array[1..NF] Of Double = (1, 0.01, 0.001, 10, 1, 0, 10, 1, -80, 0, -180, 1, 0.01, 0.1,
  -50, 100);
 Maxima : Array[1..NF] Of Double = (30, 100, 2, 1500, 500, 50, 500, 100, 80, 150, 180, 60, 10, 100,
  60, 1200);
 Zeros : Array[1..4] Of LongInt = (10, 20, 30, 50);

 { couleurs de l'image (palette du VGA) }
 C_BLACK = 0; C_BLUE = 1; C_GREEN = 2; C_CYAN = 3; C_RED = 4; C_MAGENTA = 5;
 C_BROWN = 6; C_LGRAY = 7; C_DGRAY = 8; C_LBLUE = 9; C_LGREEN = 10; C_LCYAN = 11;
 C_LRED = 12; C_LMAGENTA = 13; C_YELLOW = 14; C_WHITE = 15;
 Colors : Array[1..4] Of LongInt = (C_BLUE, C_LBLUE, C_GREEN, C_BROWN);

 { zone client : image puis ligne d'etat }
 CVW = 640; CVH = 412; STH = 24; CLW = 640; CLH = CVH + STH;

 { mise en page de l'image (la version DOS : 44 points plus bas) }
 FLD_Y = 26;      { premiere rangee des champs }
 FLD_DY = 24;     { ecart des rangees }
 TAB_Y = 144;     { premiere ligne du tableau }
 GR_X1 = 292; GR_Y1 = 140; GR_X2 = 628; GR_Y2 = 391;
 RET_Y = 258;     { haut du cadre du reticule }

 { commandes des menus }
 CM_NEW = 101; CM_OPEN = 102; CM_SAVE = 103; CM_CSV = 104; CM_QUIT = 105;
 CM_GRID = 201; CM_ZONE = 202; CM_RET = 203; CM_EDIT = 204; CM_NEXT = 205;
 CM_PGUP = 206; CM_PGDN = 207; CM_CURVE = 210;            { 211 a 214 }
 CM_GRAPH = 300;                                          { 301 a 305 }
 CM_RETK = 400;                                           { 401 a 403 }
 CM_OPT = 501; CM_BC = 502; CM_RANGE = 503;
 CM_KEYS = 601; CM_MODEL = 602; CM_ABOUT = 603;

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
 MB_OK = 0; MB_ICONEXCLAMATION = $20; MB_INFORMATION = $30; MB_MOVEABLE = $4000;
 KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_SHIFT = 8; KC_CTRL = $10; KC_ALT = $20; KC_KEYUP = $40;
 VK_TAB = $06; VK_BACKTAB = $07; VK_NEWLINE = $08; VK_ESC = $0F; VK_PAGEUP = $11;
 VK_PAGEDOWN = $12; VK_LEFT = $15; VK_UP = $16; VK_RIGHT = $17; VK_DOWN = $18;
 VK_ENTER = $1E; VK_F1 = $20;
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
 TIMER_MS = 100;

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

Type
 TProf = Array[1..NF] Of Double;

Var
 { etat du calculateur (comme la version DOS) }
 P : Array[1..NF] Of Double;
 Enabled : Array[1..4] Of Boolean;
 Grid, Zone, ShowRet, TestMode : Boolean;
 GraphKind, RetKind, TopRow, Selected : LongInt;
 Status, ProfName, CsvName : String;
 K : Double;
 DropTab : Array[0..1000] Of Double;      { chute a chaque demi-metre }

 { Presentation Manager }
 OsHab, OsHmq, OsFrame, OsClient, OsMenu, Dummy : LongInt;
 InDlg, MenuUp, MenuStale, Pending : LongInt;
 Fb  : Array[0..CVW * CVH - 1] Of Byte;     { image, lignes de bas en haut }
 Bmi : Array[0..16 + 256 * 4 - 1] Of Byte;  { BITMAPINFO2 et palette }
 NameZ, NameZ2 : Array[0..1023] Of Byte;
 TxtBuf : Array[0..1023] Of Byte;
 MenuT : Array[0..4095] Of Byte;
 MenuLen : LongInt;
 Qmsg : Array[0..7] Of LongInt;
 StF : String;                              { texte affiche de la ligne d'etat }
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
Procedure Log(S : String);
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

{ --------------------------------------------------------------------- }
{ Modele balistique (identique a la version DOS)                        }
{ --------------------------------------------------------------------- }

Function Rad(A : Double) : Double;
Begin
 Rad := A * Pi / 180;
End;

Procedure Model;
Begin
 { Cd effectif mis a l'echelle par le BC de l'utilisateur : ce n'est
   volontairement PAS la table G1. }
 K := 0.5 * (P[16] * 100 / (287.05 * (P[15] + 273.15))) *
      (0.30 * 0.021 / P[3]) * Pi * Sqr(P[1] / 2000) / (P[2] / 1000);
End;

Function TimeAt(X : Double) : Double;
Begin
 TimeAt := (Exp(K * X) - 1) / (K * P[4]);
End;

Function DropAt(X : Double) : Double;
Begin
 DropAt := 4.903325 * Sqr(TimeAt(X)) * Cos(Rad(P[9]));
End;

Function POI(X, Z : Double) : Double;
Begin
 POI := 100 * (-P[6] / 100 + (P[6] / 100 + DropAt(Z)) * X / Z - DropAt(X));
End;

Function SpeedAt(X : Double) : Double;
Begin
 SpeedAt := P[4] * Exp(-K * X);
End;

Function Drift(X : Double) : Double;
Begin
 Drift := 100 * P[10] / 3.6 * Sin(Rad(P[11])) * (TimeAt(X) - X / P[4]);
End;

Function Mils(X : Double) : Double;
Begin
 Mils := -POI(X, P[5]) * 10 / X;
End;

Function Valid(I : LongInt; V : Double) : Boolean;
Begin
 Valid := (V >= Minima[I]) And (V <= Maxima[I]);
End;

Procedure ResetDefaults;
Var I : LongInt;
Begin
 For I := 1 To NF Do P[I] := Defaults[I];
 For I := 1 To 4 Do Enabled[I] := True;
 Grid := True; Zone := True; ShowRet := True; GraphKind := 0; RetKind := 0;
 TopRow := 0; Selected := 4; Model;
End;

Function Curve(X, Z : Double) : Double;
Begin
 Case GraphKind Of
  0 : Curve := POI(X, Z);
  1 : Curve := SpeedAt(X);
  2 : Curve := P[2] / 2000 * Sqr(SpeedAt(X));
  3 : Curve := Drift(X);
 Else
  Curve := TimeAt(X);
 End;
End;

Function GraphName(N : LongInt) : String;
Begin
 Case N Of
  0 : GraphName := 'Trajectoire (cm)';
  1 : GraphName := 'Vitesse (m/s)';
  2 : GraphName := #144'nergie (J)';
  3 : GraphName := 'D'#130'rive vent (cm)';
 Else
  GraphName := 'Temps de vol (s)';
 End;
End;

{ ligne du tableau CSV (distance X) }
Function CsvLine(X : Double) : String;
Begin
 CsvLine := F(X, 3) + ';' + F(POI(X, P[5]), 4) + ';' + F(Mils(X) / (P[13] * Pi / 10.8), 2) + ';' +
  F(Mils(X), 4) + ';' + F(DropAt(X) * 100, 4) + ';' + F(SpeedAt(X), 3) + ';' +
  F(P[2] / 2000 * Sqr(SpeedAt(X)), 4) + ';' + F(TimeAt(X), 5) + ';' + F(Drift(X), 4);
End;

Const
 CSV_HEAD = 'distance_m;poi_cm;clics;mils;chute_cm;vitesse_ms;energie_J;temps_s;derive_cm';

{ Zero optimal : pour chaque zero Z de 1 m a la portee, plus longue plage
  continue (pas de 0,5 m) ou le POI reste dans la zone utile. La chute a
  chaque demi-metre est calculee une seule fois (DropAt ne depend pas du
  zero) : memes valeurs que POI(X, Z) de la version DOS. }
Procedure Optimal;
Var
 Z, X, First, Last, Best, BestZ, H, DZ, V : Double;
 I, J, NJ : LongInt;
 Inside : Boolean;
Begin
 Best := 0; BestZ := P[5];
 NJ := Trunc(P[7] * 2);
 If NJ > 1000 Then NJ := 1000;
 For J := 1 To NJ Do DropTab[J] := DropAt(J / 2);
 H := P[6] / 100;
 For I := 1 To Trunc(P[7]) Do
 Begin
  Z := I; First := 0; Last := 0; Inside := False;
  If 2 * I <= NJ Then DZ := DropTab[2 * I] Else DZ := DropAt(Z);
  For J := 1 To NJ Do
  Begin
   X := J / 2;
   V := 100 * (-H + (H + DZ) * X / Z - DropTab[J]);
   If Abs(V) <= P[14] / 2 Then
   Begin
    If Not Inside Then
    Begin
     First := X; Inside := True;
    End;
    Last := X;
    If Last - First > Best Then
    Begin
     Best := Last - First; BestZ := Z;
    End;
   End
   Else Inside := False;
  End;
 End;
 P[5] := BestZ;
 Status := 'Z'#130'ro optimal ' + F(BestZ, 1) + ' m ; plage utile ' + F(Best, 1) + ' m';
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

{ --------------------------------------------------------------------- }
{ Ecran du calculateur (Draw de la version DOS)                         }
{ --------------------------------------------------------------------- }

Procedure DrawReticle;
Var I, X, Y, CX, CY : LongInt; D : Double;
Begin
 Box(4, RET_Y, 253, RET_Y + 152, C_WHITE);
 Sunken(3, RET_Y - 1, 254, RET_Y + 153);
 Txt(8, RET_Y + 4, C_BLUE, 'R'#130'ticule - ' + F(P[12], 1) + ' x');
 CX := 126; CY := RET_Y + 71;
 Line(12, CY, 244, CY, C_BLACK); Line(CX, RET_Y + 22, CX, RET_Y + 145, C_BLACK);
 If RetKind = 2 Then
 Begin
  { Duplex : traits epais a l'exterieur }
  Box(12, CY - 1, CX - 40, CY + 1, C_BLACK); Box(CX + 40, CY - 1, 244, CY + 1, C_BLACK);
  Box(CX - 1, RET_Y + 22, CX + 1, CY - 40, C_BLACK); Box(CX - 1, CY + 40, CX + 1, RET_Y + 145, C_BLACK);
 End;
 If RetKind < 2 Then
  For I := -6 To 6 Do
   If I <> 0 Then
   Begin
    D := I * P[12];
    If RetKind = 1 Then D := D / 2;
    X := CX + RoundC(D); Y := CY + RoundC(D);
    If (X > 12) And (X < 244) Then Disc(X, CY, 2, C_BLACK);
    If (Y > RET_Y + 22) And (Y < RET_Y + 145) Then Disc(CX, Y, 2, C_BLACK);
   End;
 For I := 1 To 10 Do
 Begin
  D := I * P[7] / 10; D := Mils(D) * P[12];
  If (D > -48) And (D < 70) Then Y := CY + Round(D) Else Y := 0;
  If (Y > RET_Y + 23) And (Y < RET_Y + 141) Then
  Begin
   Txt(CX + 8, Y, C_BLUE, F(I * P[7] / 10, 0));
   Line(CX - 4, Y, CX + 4, Y, C_RED);
  End;
 End;
End;

Procedure Draw;
Var
 I, J, X, Y, PX, PY, YY, Rows, Fg : LongInt;
 D, V, Lo, Hi, Z : Double;
 S : String;
Begin
 Box(0, 0, CVW - 1, CVH - 1, C_LGRAY);
 { courbes de zero : cases a cocher (la version DOS : bandes de couleur) }
 For I := 1 To 4 Do
 Begin
  X := (I - 1) * 160;
  Box(X + 7, 6, X + 18, 17, C_WHITE);
  Sunken(X + 6, 5, X + 19, 18);
  If Enabled[I] Then
   For J := 0 To 1 Do
   Begin
    Line(X + 9, 11 + J, X + 11, 13 + J, C_BLACK);
    Line(X + 11, 13 + J, X + 16, 8 + J, C_BLACK);
   End;
  Box(X + 26, 10, X + 54, 12, Colors[I]);
  Txt(X + 62, 8, C_BLACK, 'Z'#130'ro ' + F(Zeros[I], 0) + ' m');
 End;
 HSpan(0, CVW - 1, 22, C_DGRAY); HSpan(0, CVW - 1, 23, C_WHITE);
 { les seize champs }
 For I := 1 To NF Do
 Begin
  X := ((I - 1) Mod 4) * 160; Y := FLD_Y + ((I - 1) Div 4) * FLD_DY;
  Txt(X + 3, Y, C_BLACK, Labels[I]);
  If I = Selected Then
  Begin
   Box(X + 2, Y + 10, X + 154, Y + 21, C_BLUE); Fg := C_WHITE;
  End
  Else
  Begin
   Box(X + 2, Y + 10, X + 154, Y + 21, C_WHITE); Fg := C_BLACK;
  End;
  Sunken(X + 1, Y + 9, X + 155, Y + 22);
  Txt(X + 5, Y + 12, Fg, F(P[I], 3));
 End;
 { tableau }
 Rows := 19;
 If ShowRet Then Rows := 9;
 Txt(4, 127, C_BLACK, ' m    POI cm  clics  mils   m/s');
 Box(3, GR_Y1, 252, TAB_Y + Rows * 12, C_WHITE);
 Sunken(2, GR_Y1 - 1, 253, TAB_Y + Rows * 12 + 1);
 For I := 0 To Rows - 1 Do
 Begin
  D := (TopRow + I + 1) * P[8];
  If D <= P[7] Then
  Begin
   S := F(D, 0) + '  ' + F(POI(D, P[5]), 1) + '  ' + F(Mils(D) / (P[13] * Pi / 10.8), 0) + '  ' +
        F(Mils(D), 1) + '  ' + F(SpeedAt(D), 0);
   Txt(6, TAB_Y + I * 12, C_BLACK, Copy(S, 1, 30));
  End;
 End;
 If ShowRet Then DrawReticle;
 { graphique }
 Lo := 0; Hi := 1;
 For J := 0 To 4 Do
 Begin
  If J = 0 Then Z := P[5] Else Z := Zeros[J];
  For I := 0 To 100 Do
  Begin
   V := Curve(I * P[7] / 100, Z);
   If V < Lo Then Lo := V;
   If V > Hi Then Hi := V;
  End;
 End;
 D := (Hi - Lo) * 0.08; Lo := Lo - D; Hi := Hi + D;
 Box(GR_X1, GR_Y1, GR_X2, GR_Y2, C_WHITE);
 Sunken(GR_X1 - 1, GR_Y1 - 1, GR_X2 + 1, GR_Y2 + 1);
 If Zone And (GraphKind = 0) Then
 Begin
  Y := GR_Y2 - RoundC((P[14] / 2 - Lo) / (Hi - Lo) * 251);
  YY := GR_Y2 - RoundC((-P[14] / 2 - Lo) / (Hi - Lo) * 251);
  If Y < GR_Y1 Then Y := GR_Y1;
  If YY > GR_Y2 Then YY := GR_Y2;
  If (Y <= YY) And (Y <= GR_Y2) And (YY >= GR_Y1) Then Box(GR_X1, Y, GR_X2, YY, C_LMAGENTA);
 End;
 For I := 0 To 10 Do
 Begin
  X := GR_X1 + I * 336 Div 10; Y := GR_Y2 - I * 251 Div 10;
  If Grid Then
  Begin
   Line(X, GR_Y1, X, GR_Y2, C_LGRAY); HSpan(GR_X1, GR_X2, Y, C_LGRAY);
  End;
  If I Mod 2 = 0 Then
  Begin
   S := F(I * P[7] / 10, 0);
   Txt(X - Length(S) * 4, GR_Y2 + 6, C_BLACK, S);
   S := F(Lo + I * (Hi - Lo) / 10, 1);
   Txt(GR_X1 - 3 - Length(S) * 8, Y - 3, C_BLACK, S);
  End;
 End;
 If (Lo <= 0) And (Hi >= 0) Then
 Begin
  Y := GR_Y2 - RoundC(-Lo / (Hi - Lo) * 251);
  HSpan(GR_X1, GR_X2, Y, C_DGRAY);
 End;
 For J := 0 To 4 Do
  If (J = 0) Or Enabled[J] Then
  Begin
   If J = 0 Then
   Begin
    Z := P[5]; Fg := C_RED;
   End
   Else
   Begin
    Z := Zeros[J]; Fg := Colors[J];
   End;
   PX := GR_X1; PY := GR_Y2 - RoundC((Curve(0, Z) - Lo) / (Hi - Lo) * 251);
   For I := 1 To 336 Do
   Begin
    X := GR_X1 + I; Y := GR_Y2 - RoundC((Curve(I * P[7] / 336, Z) - Lo) / (Hi - Lo) * 251);
    Line(PX, PY, X, Y, Fg);
    PX := X; PY := Y;
   End;
  End;
 Txt(GR_X1 + 3, 127, C_BLUE, GraphName(GraphKind));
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
Begin
 StF := Copy(Status, 1, 77);
 FBar(Hps, 0, CVH, CLW - 1, CLH - 1, CLR_PALEGRAY);
 FBar(Hps, 0, CVH, CLW - 1, CVH, CLR_PMWHITE);
 Edge(Hps, 2, CVH + 3, CLW - 3, CLH - 3, CLR_DARKGRAY, CLR_PMWHITE);
 OutTxt(Hps, 8, CVH + 4, StF, CLR_PMBLACK, CLR_PALEGRAY);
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
 If ProfName <> '' Then S := 'ChairGun libre - ' + ProfName Else S := 'ChairGun libre';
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
  Dummy := WinRegisterClass(OsHab, OsZ('CHGTEXT'), LongInt(@TdProc), 0, 0);
 End;
 L := Length(Title) + 6;
 For I := 0 To TdN - 1 Do If Length(TdL[I]) > L Then L := Length(TdL[I]);
 W := L * PmChW + 32;
 If W < 320 Then W := 320;
 If W > 620 Then W := 620;
 H := TdN * PmChH + 24 + 44;
 DlgEnter;
 Fr := PmOpenBox('CHGTEXT', Title, W, H, Cl);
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
  Dummy := WinRegisterClass(OsHab, OsZ('CHGFORM'), LongInt(@FmProc), 0, 0);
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
 Fr := PmOpenBox('CHGFORM', Title, W, H, Cl);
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
  Dummy := WinRegisterClass(OsHab, OsZ('CHGFILE'), LongInt(@FdProc), 0, 0);
 End;
 If FdDir = '' Then
 Begin
  GetDir(0, FdDir);
  If (FdDir = '') Or (FdDir[Length(FdDir)] <> '\') Then FdDir := FdDir + '\';
 End;
 FdMask := Mask;
 W := 464; H := 318;
 DlgEnter;
 FdFr := PmOpenBox('CHGFILE', Title, W, H, FdCl);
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

{ nom sans le chemin }
Function BaseName(S : String) : String;
Var I : LongInt;
Begin
 I := Length(S);
 While (I > 0) And (S[I] <> '\') And (S[I] <> ':') Do Dec(I);
 BaseName := Copy(S, I + 1, 255);
End;

{ --------------------------------------------------------------------- }
{ Actions (celles de la version DOS)                                    }
{ --------------------------------------------------------------------- }

Procedure EditField;
Var S : String; V, Old : Double; I : LongInt;
Begin
 S := Ask('Modifier un champ', Labels[Selected] + ' :', F(P[Selected], 3),
          'Valeur de ' + F(Minima[Selected], 2) + ' ' + #133 + ' ' + F(Maxima[Selected], 2));
 If S = '' Then Exit;
 For I := 1 To Length(S) Do If S[I] = ',' Then S[I] := '.';
 If ParseReal(S, V) Then
  If Valid(Selected, V) Then
  Begin
   Old := P[Selected]; P[Selected] := V; Model;
   If K * 500 > 12 Then
   Begin
    P[Selected] := Old; Model;
    Status := 'Combinaison hors mod'#138'le : tra'#140'n'#130'e excessive';
    Dummy := PmBox('ChairGun', Status, MB_OK Or MB_ICONEXCLAMATION);
    Exit;
   End;
   TopRow := 0; Status := 'Valeur modifi'#130'e';
   Exit;
  End;
 Status := 'Valeur invalide : ' + F(Minima[Selected], 2) + ' ' + #133 + ' ' + F(Maxima[Selected], 2);
 Dummy := PmBox('ChairGun', Status, MB_OK Or MB_ICONEXCLAMATION);
End;

{ lecture d'un profil .CHG : True si valide (Q : les seize valeurs) }
Function ReadProfile(Name : String; Var Q : TProf) : Boolean;
Var T : Text; Magic, S : String; I : LongInt; OK : Boolean; V : Double;
Begin
 ReadProfile := False;
 Assign(T, Name);
 Reset(T);
 If IOResult <> 0 Then Exit;
 ReadLn(T, Magic);
 OK := (IOResult = 0) And (Trim(Magic) = 'CHAIRGUN 1');
 For I := 1 To NF Do
 Begin
  S := '';
  If Eof(T) Then OK := False Else ReadLn(T, S);
  If IOResult <> 0 Then OK := False;
  If OK Then
  Begin
   If Not ParseReal(S, V) Then OK := False
   Else If Not Valid(I, V) Then OK := False
   Else Q[I] := V;
  End;
 End;
 Close(T);
 If IOResult <> 0 Then OK := False;
 ReadProfile := OK;
End;

Procedure Profile(Save : Boolean);
Var T : Text; Name : String; Q, Old : TProf;
    I, E : LongInt;
Begin
 Name := '';
 If Save Then
 Begin
  If ProfName = '' Then Name := 'CHAIRGUN.CHG' Else Name := ProfName;
  If Not FileDialog('Enregistrer le profil', '*.CHG', Name, True, Name) Then Exit;
 End
 Else If Not FileDialog('Ouvrir un profil', '*.CHG', '', False, Name) Then Exit;
 If Save Then
 Begin
  Assign(T, Name);
  Rewrite(T);
  E := IOResult;
  If E = 0 Then
  Begin
   WriteLn(T, 'CHAIRGUN 1');
   For I := 1 To NF Do WriteLn(T, F(P[I], 10));
   E := IOResult;
   Close(T);
   If IOResult <> 0 Then E := 1;
  End;
 End
 Else
 Begin
  If ReadProfile(Name, Q) Then E := 0 Else E := 1;
  If E = 0 Then
  Begin
   For I := 1 To NF Do
   Begin
    Old[I] := P[I]; P[I] := Q[I];
   End;
   Model;
   If K * 500 > 12 Then
   Begin
    For I := 1 To NF Do P[I] := Old[I];
    Model; E := 1;
   End;
   TopRow := 0;
  End;
 End;
 If E = 0 Then
 Begin
  Status := 'Profil trait'#130' : ' + Name;
  ProfName := BaseName(Name);
 End
 Else
 Begin
  Status := 'Erreur de fichier ou profil invalide';
  Dummy := PmBox('ChairGun', Status + #10 + Name, MB_OK Or MB_ICONEXCLAMATION);
 End;
End;

Procedure ExportCSV;
Var T : Text; Name : String; I, E : LongInt;
Begin
 Name := CsvName;
 If Not FileDialog('Exporter le tableau CSV', '*.CSV', CsvName, True, Name) Then Exit;
 Assign(T, Name);
 Rewrite(T);
 E := IOResult;
 If E = 0 Then
 Begin
  WriteLn(T, CSV_HEAD);
  For I := 1 To Trunc(P[7] / P[8]) Do WriteLn(T, CsvLine(I * P[8]));
  E := IOResult;
  Close(T);
  If IOResult <> 0 Then E := 1;
 End;
 If E = 0 Then
 Begin
  Status := 'Tableau export'#130' : ' + Name;
  CsvName := BaseName(Name);
 End
 Else
 Begin
  Status := 'Erreur pendant l''export CSV';
  Dummy := PmBox('ChairGun', Status + #10 + Name, MB_OK Or MB_ICONEXCLAMATION);
 End;
End;

Procedure ToolBC;
Var D, V : Double;
Begin
 FmN := 2;
 FmLab[0] := 'Distance de la mesure de vitesse (m) :'; FmVal[0] := '50';
 FmLab[1] := 'Vitesse mesur'#130'e (m/s) :'; FmVal[1] := '140';
 FmNote := 'Vitesse initiale : ' + F(P[4], 1) + ' m/s ; BC actuel : ' + F(P[3], 4);
 If Not FmShow('Mesurer le BC') Then Exit;
 If Not ParseReal(FmVal[0], D) Then Exit;
 If (D <= 0) Or (D > 500) Then Exit;
 If Not ParseReal(FmVal[1], V) Then V := -1;
 If (V <= 0) Or (V >= P[4]) Then
 Begin
  Status := 'Vitesse attendue entre 0 et la vitesse initiale';
  Dummy := PmBox('Mesurer le BC', Status, MB_OK Or MB_ICONEXCLAMATION);
  Exit;
 End;
 V := P[3] * K / (-Ln(V / P[4]) / D);
 If Valid(3, V) And (-Ln(SpeedAt(1) / P[4]) * P[3] / V * 500 <= 12) Then
 Begin
  P[3] := V; Model; Status := 'BC effectif ajust'#130' au mod'#138'le simplifi'#130;
 End
 Else
 Begin
  Status := 'BC calcul'#130' hors limites du mod'#138'le';
  Dummy := PmBox('Mesurer le BC', Status, MB_OK Or MB_ICONEXCLAMATION);
 End;
End;

Procedure RangeFinder;
Var H, A : Double;
Begin
 FmN := 2;
 FmLab[0] := 'Taille de la cible (cm) :'; FmVal[0] := '10';
 FmLab[1] := 'Taille apparente (mils) :'; FmVal[1] := '2';
 FmNote := '';
 If Not FmShow('Estimer la distance') Then Exit;
 If Not ParseReal(FmVal[0], H) Then Exit;
 If (H <= 0) Or (H > 10000) Then Exit;
 If Not ParseReal(FmVal[1], A) Then Exit;
 If A <= 0 Then Exit;
 Dummy := PmBox('Estimer la distance', 'Distance estim'#130'e : ' + F(H * 10 / A, 1) + ' m' + #10 +
   'Mils r'#130'els, corrig'#130's pour le grossissement.', MB_OK Or MB_INFORMATION);
End;

Procedure ActKeys;
Begin
 TdClear;
 TdAdd('#Commandes du calculateur');
 TdAdd('');
 TdCol('F1', 'Cette aide', 20);
 TdCol('F10, Alt+lettre', 'Barre de menus', 20);
 TdCol('Fl'#138'ches', 'Choisir un champ', 20);
 TdCol('Tab', 'Champ suivant', 20);
 TdCol('Entr'#130'e, clic', 'Modifier le champ', 20);
 TdCol('1 '#133' 4, clic', 'Courbes de z'#130'ro 10, 20, 30, 50 m', 20);
 TdCol('Pg.pr'#130'c. / Pg.suiv.', 'Faire d'#130'filer le tableau', 20);
 TdCol('Ctrl+O / Ctrl+S', 'Ouvrir / enregistrer un profil', 20);
 TdCol('Echap', 'Quitter', 20);
 TdShow('Commandes');
End;

Procedure ActModel;
Var I : LongInt;
Begin
 TdClear;
 TdAdd('#Mod'#138'le et limites');
 TdAdd('Tra'#140'n'#130'e effective, densit'#130' constante, gravit'#130' 9,80665.');
 TdAdd('Approximation autonome : aucune '#130'quivalence G1/Hawke.');
 TdAdd('');
 For I := 1 To 8 Do
  TdCol(Labels[I] + ' : ' + F(Minima[I], 3) + ' ' + #133 + ' ' + F(Maxima[I], 2),
        Labels[I + 8] + ' : ' + F(Minima[I + 8], 2) + ' ' + #133 + ' ' + F(Maxima[I + 8], 2), 36);
 TdShow('Mod'#138'le et limites');
End;

Procedure ActAbout;
Begin
 TdClear;
 TdAdd('#' + PROG_TITLE);
 TdAdd('');
 TdAdd('Calculateur balistique libre pour carabines '#133' air');
 TdAdd('comprim'#130' : trajectoire, vitesse, '#130'nergie, d'#130'rive au');
 TdAdd('vent, temps de vol, r'#130'ticule, z'#130'ro optimal.');
 TdAdd('Mod'#138'le autonome simplifi'#130' (pas le moteur Hawke).');
 TdAdd('');
 TdAdd('Port'#130' du d'#130'p'#147't BALLISTICS-0 pour OS2-Zero');
 TdAdd('(Presentation Manager), compil'#130' par OS2PC.');
 TdAdd('https://www.gladir.com/ballistics-0');
 TdShow('A propos de ChairGun');
End;

Procedure MenuInit; Forward;

Function CanPgDn : Boolean;
Begin
 CanPgDn := (TopRow + 1) * P[8] < P[7];
End;

Procedure Command(Id : LongInt);
Begin
 Case Id Of
  CM_NEW : ResetDefaults;
  CM_OPEN : Profile(False);
  CM_SAVE : Profile(True);
  CM_CSV : ExportCSV;
  CM_QUIT : Dummy := WinPostMsg(OsClient, WM_CLOSE, 0, 0);
  CM_GRID : Grid := Not Grid;
  CM_ZONE : Zone := Not Zone;
  CM_RET : ShowRet := Not ShowRet;
  CM_EDIT : EditField;
  CM_NEXT :
   Begin
    Inc(Selected);
    If Selected > NF Then Selected := 1;
   End;
  CM_PGUP :
   Begin
    Dec(TopRow, 8);
    If TopRow < 0 Then TopRow := 0;
   End;
  CM_PGDN : If CanPgDn Then Inc(TopRow);
  211 .. 214 : Enabled[Id - CM_CURVE] := Not Enabled[Id - CM_CURVE];
  301 .. 305 : GraphKind := Id - CM_GRAPH - 1;
  401 .. 403 : RetKind := Id - CM_RETK - 1;
  CM_OPT : Optimal;
  CM_BC : ToolBC;
  CM_RANGE : RangeFinder;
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

Procedure BuildMenuBar;
Var H0, H1 : LongInt;
Begin
 MenuLen := 0;
 H0 := MnOpen;
 MnItem(MIS_TEXT Or MIS_SUBMENU, 0, 901, '~Fichier');
 H1 := MnOpen;
 MnItem(MIS_TEXT, 0, CM_NEW, '~Nouveau');
 MnItem(MIS_TEXT, 0, CM_OPEN, '~Ouvrir un profil...'#9'Ctrl+O');
 MnItem(MIS_TEXT, 0, CM_SAVE, '~Enregistrer le profil...'#9'Ctrl+S');
 MnItem(MIS_SEPARATOR, 0, 801, '');
 MnItem(MIS_TEXT, 0, CM_CSV, 'E~xporter le tableau CSV...');
 MnItem(MIS_SEPARATOR, 0, 802, '');
 MnItem(MIS_TEXT, 0, CM_QUIT, '~Quitter'#9'Echap');
 MnClose(H1, 7);
 MnItem(MIS_TEXT Or MIS_SUBMENU, 0, 902, '~Affichage');
 H1 := MnOpen;
 MnItem(MIS_TEXT, 0, CM_GRID, '~Grille');
 MnItem(MIS_TEXT, 0, CM_ZONE, '~Zone utile');
 MnItem(MIS_TEXT, 0, CM_RET, 'Afficher le ~r'#130'ticule');
 MnItem(MIS_SEPARATOR, 0, 803, '');
 MnItem(MIS_TEXT, 0, CM_CURVE + 1, 'Courbe z'#130'ro ~10 m'#9'1');
 MnItem(MIS_TEXT, 0, CM_CURVE + 2, 'Courbe z'#130'ro ~20 m'#9'2');
 MnItem(MIS_TEXT, 0, CM_CURVE + 3, 'Courbe z'#130'ro ~30 m'#9'3');
 MnItem(MIS_TEXT, 0, CM_CURVE + 4, 'Courbe z'#130'ro ~50 m'#9'4');
 MnItem(MIS_SEPARATOR, 0, 804, '');
 MnItem(MIS_TEXT, 0, CM_EDIT, '~Modifier un champ...'#9'Entr'#130'e');
 MnItem(MIS_TEXT, 0, CM_NEXT, 'Champ ~suivant'#9'Tab');
 MnItem(MIS_SEPARATOR, 0, 805, '');
 MnItem(MIS_TEXT, 0, CM_PGUP, 'Tableau vers le ~haut'#9'Pg.pr'#130'c.');
 MnItem(MIS_TEXT, 0, CM_PGDN, 'Tableau vers le ~bas'#9'Pg.suiv.');
 MnClose(H1, 14);
 MnItem(MIS_TEXT Or MIS_SUBMENU, 0, 903, '~Graphiques');
 H1 := MnOpen;
 MnItem(MIS_TEXT, 0, CM_GRAPH + 1, '~Trajectoire (cm)');
 MnItem(MIS_TEXT, 0, CM_GRAPH + 2, '~Vitesse (m/s)');
 MnItem(MIS_TEXT, 0, CM_GRAPH + 3, #144'~nergie (J)');
 MnItem(MIS_TEXT, 0, CM_GRAPH + 4, '~D'#130'rive vent (cm)');
 MnItem(MIS_TEXT, 0, CM_GRAPH + 5, 'Te~mps de vol (s)');
 MnClose(H1, 5);
 MnItem(MIS_TEXT Or MIS_SUBMENU, 0, 904, '~R'#130'ticule');
 H1 := MnOpen;
 MnItem(MIS_TEXT, 0, CM_RETK + 1, '~Mil-Dot 6 points');
 MnItem(MIS_TEXT, 0, CM_RETK + 2, 'D~emi Mil-Dot');
 MnItem(MIS_TEXT, 0, CM_RETK + 3, '~Duplex');
 MnClose(H1, 3);
 MnItem(MIS_TEXT Or MIS_SUBMENU, 0, 905, '~Outils');
 H1 := MnOpen;
 MnItem(MIS_TEXT, 0, CM_OPT, '~Z'#130'ro optimal');
 MnItem(MIS_TEXT, 0, CM_BC, 'Mesurer le ~BC...');
 MnItem(MIS_TEXT, 0, CM_RANGE, '~Estimer la distance...');
 MnClose(H1, 3);
 MnItem(MIS_TEXT Or MIS_SUBMENU, 0, 906, 'A~ide');
 H1 := MnOpen;
 MnItem(MIS_TEXT, 0, CM_KEYS, '~Commandes...'#9'F1');
 MnItem(MIS_TEXT, 0, CM_MODEL, '~Mod'#138'le et limites...');
 MnItem(MIS_SEPARATOR, 0, 806, '');
 MnItem(MIS_TEXT, 0, CM_ABOUT, '~A propos de ChairGun...');
 MnClose(H1, 4);
 MnClose(H0, 6);
 OsMenu := WinCreateMenu(OsFrame, LongInt(@MenuT));
End;

Procedure MnAttr(Id, Attr : LongInt; On : Boolean);
Var V : LongInt;
Begin
 If OsMenu = 0 Then Exit;
 If On Then V := Attr Else V := 0;
 Dummy := WinSendMsg(OsMenu, MM_SETITEMATTR, Id Or $10000, Attr Or (V Shl 16));
End;

{ coches et choix grises, mis a jour a l'ouverture des menus }
Procedure MenuInit;
Var I : LongInt;
Begin
 MnAttr(CM_GRID, MIA_CHECKED, Grid);
 MnAttr(CM_ZONE, MIA_CHECKED, Zone);
 MnAttr(CM_RET, MIA_CHECKED, ShowRet);
 For I := 1 To 4 Do MnAttr(CM_CURVE + I, MIA_CHECKED, Enabled[I]);
 For I := 0 To 4 Do MnAttr(CM_GRAPH + 1 + I, MIA_CHECKED, GraphKind = I);
 For I := 0 To 2 Do MnAttr(CM_RETK + 1 + I, MIA_CHECKED, RetKind = I);
 MnAttr(CM_PGUP, MIA_DISABLED, TopRow = 0);
 MnAttr(CM_PGDN, MIA_DISABLED, Not CanPgDn);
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
 If (Fl And KC_KEYUP) <> 0 Then
 Begin
  KeyChar := False;
  Exit;
 End;
 If (Fl And KC_ALT) <> 0 Then
 Begin
  KeyChar := False;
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
   VK_F1 :
    Begin
     Command(CM_KEYS);
     Exit;
    End;
   VK_PAGEUP :
    Begin
     Command(CM_PGUP);
     Exit;
    End;
   VK_PAGEDOWN :
    Begin
     Command(CM_PGDN);
     Exit;
    End;
   VK_LEFT, VK_RIGHT, VK_UP, VK_DOWN :
    Begin
     Case Vk Of
      VK_LEFT : If Selected > 1 Then Dec(Selected);
      VK_RIGHT : If Selected < NF Then Inc(Selected);
      VK_UP : If Selected > 4 Then Dec(Selected, 4);
      VK_DOWN : If Selected <= NF - 4 Then Inc(Selected, 4);
     End;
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
     Command(CM_NEXT);
     Exit;
    End;
   VK_ESC :
    Begin
     Command(CM_QUIT);
     Exit;
    End;
  End;
 End;
 If ((Fl And KC_CHAR) <> 0) And (Ch >= Ord('1')) And (Ch <= Ord('4')) Then
 Begin
  Command(CM_CURVE + Ch - Ord('0'));
  Exit;
 End;
 KeyChar := False;
End;

{ clic dans l'image (Click de la version DOS) }
Procedure Click(X, Y : LongInt);
Var R : LongInt;
Begin
 If (Y >= 0) And (Y <= 21) And (X >= 0) And (X < CVW) Then
 Begin
  Command(CM_CURVE + X Div 160 + 1);
  Exit;
 End;
 If (Y >= FLD_Y) And (Y < FLD_Y + 4 * FLD_DY) And (X >= 0) And (X < CVW) Then
 Begin
  R := (Y - FLD_Y) Div FLD_DY;
  Selected := R * 4 + X Div 160 + 1;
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
   If (Lo16(Mp1) = 1) And (Pending <> 0) And CanShow Then ShowFrame;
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

{ --------------------------------------------------------------------- }
{ Controles numeriques (/TEST) : resultat sur COM1                      }
{ --------------------------------------------------------------------- }

Procedure Check(B : Boolean; S : String);
Begin
 If Not B Then
 Begin
  Log('ECHEC : ' + S);
  Halt(1);
 End;
End;

Procedure Tests;
Var I : LongInt;
Begin
 Log('CHAIRGUN : controles numeriques (' + PROG_TITLE + ')');
 ResetDefaults;
 Log('K ' + F(K * 1000000.0, 6) + ' e-6 /m');
 Log(CSV_HEAD);
 For I := 1 To Trunc(P[7] / P[8]) Do Log(CsvLine(I * P[8]));
 Check(Abs(POI(P[5], P[5])) < 0.00001, 'zero');
 Check(Abs(POI(0, P[5]) + P[6]) < 0.00001, 'hauteur lunette');
 Check(SpeedAt(50) < SpeedAt(10), 'perte vitesse');
 Check(TimeAt(50) > TimeAt(10), 'temps croissant');
 Check(Abs(Drift(50)) < 0.00001, 'vent nul');
 P[10] := 10;
 Log('derive 50 m, vent 10 km/h a 90 : ' + F(Drift(50), 6));
 Check(Drift(50) > 0, 'derive positive');
 P[11] := -90;
 Log('derive 50 m, vent 10 km/h a -90 : ' + F(Drift(50), 6));
 Check(Drift(50) < 0, 'derive negative');
 For I := 1 To NF Do
 Begin
  Check(Valid(I, Defaults[I]), 'valeur initiale');
  Check(Not Valid(I, Minima[I] - 1), 'borne minimale');
  Check(Not Valid(I, Maxima[I] + 1), 'borne maximale');
 End;
 Optimal;
 Log(Status);
 Check(Valid(5, P[5]), 'zero optimal');
 Log('OK : zero, hauteur, vitesse, temps, vent, 48 bornes, optimisation.');
End;

{ --------------------------------------------------------------------- }
{ Programme principal                                                   }
{ --------------------------------------------------------------------- }

Procedure ShowHelp;
Begin
 WriteLn('CHAIRGUN - Cette commande permet de lancer le calculateur balistique graphique.');
 WriteLn;
 WriteLn('Utilisation : CHAIRGUN [/? | /TEST]');
 WriteLn('  Sans param'#138'tre : ouvrir la fen'#136'tre du calculateur.');
 WriteLn('  /?             : afficher cette aide.');
 WriteLn('  /TEST          : ex'#130'cuter les contr'#147'les num'#130'riques (r'#130'sultat sur COM1).');
 WriteLn;
 WriteLn('Commandes dans la fen'#136'tre :');
 WriteLn('  F10, Alt+lettre      : barre de menus.');
 WriteLn('  Clic sur un champ    : modifier sa valeur.');
 WriteLn('  Fl'#138'ches, Tab, Entr'#130'e : choisir puis modifier un champ.');
 WriteLn('  1 '#133' 4                : cocher les courbes 10, 20, 30 et 50 m.');
 WriteLn('  Pg.pr'#130'c. / Pg.suiv.  : faire d'#130'filer le tableau.');
 WriteLn('  F1                   : commandes.');
 WriteLn('  Echap                : quitter.');
 WriteLn;
 WriteLn('Menus : graphiques, r'#130'ticules, profils et export du tableau CSV.');
 WriteLn('Mod'#138'le balistique simplifi'#130', sans '#130'quivalence G1/G7 ou Hawke.');
End;

{ --------------------------------------------------------------------- }
{ Repertoire des exemples (profils .CHG) : C:\CHAIRGUN, sur le lecteur du programme.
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
 SmpDir := S + '\CHAIRGUN';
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
 Fl, Fw, Fh, Sw, Sh, X, Y : LongInt;
 Rc : Array[0..3] Of LongInt;
 P1 : String;

BEGIN
 P1 := UpStr(ParamStr(1));
 If P1 = '/?' Then
 Begin
  ShowHelp;
  Halt(0);
 End;
 TestMode := False;
 OsHab := 0; OsFrame := 0; OsClient := 0; OsMenu := 0;
 InDlg := 0; MenuUp := 0; MenuStale := 0; Pending := 1;
 PmLevel := 0; PmTopFr := 0; TdClsDone := False; FmClsDone := False; FmActive := False;
 FdClsDone := False; FdDir := ''; FdMask := ''; FdShowAll := False;
 CurTitle := ''; StF := ''; ProfName := ''; CsvName := 'CHAIRGUN.CSV';
 If P1 = '/TEST' Then
 Begin
  TestMode := True;
  Tests;
  Halt(0);
 End;
 SmpGo;                      { la boite Ouvrir montre C:\CHAIRGUN }
 ResetDefaults;
 Status := 'F10 menus | Entr'#130'e modifier | Tab champ | 1..4 courbes | F1 aide';
 InitBmi;
 Draw;

 OsHab := WinInitialize(0);
 OsHmq := WinCreateMsgQueue(OsHab, 64);
 Dummy := WinRegisterClass(OsHab, OsZ('CHAIRGUN'), LongInt(@ClientProc), 0, 0);
 Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_TASKLIST Or FCF_DLGBORDER;
 OsFrame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), OsZ('CHAIRGUN'),
   OsZ2('ChairGun libre'), 0, 0, 0, LongInt(@OsClient));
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
 While WinGetMsg(OsHab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do
  Dummy := WinDispatchMsg(OsHab, LongInt(@Qmsg));
 Dummy := WinStopTimer(OsHab, OsClient, 1);
 Dummy := WinDestroyWindow(OsFrame);
END.
