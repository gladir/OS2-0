{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @version: 1.00
  @website(https://www.gladir.com/avionix)
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: OPENVSP - modeleur parametrique de geometrie d'avions
                (clone de l'application OpenVSP) pour le Presentation
                Manager d'OS2-Zero (dossier Technologie) : ailes
                multi-sections, fuselages a stations, pods, helices,
                conduits, vue 3D (fil de fer, lignes cachees, ombre),
                panneau de parametres a curseurs, hierarchie parent /
                enfant, annulation, fichiers .VSP, import de profils .PRO,
                exports STL / OBJ / CSV, geometrie calculee (surfaces
                mouillees, volumes), masse et centrage, trainee parasite
                et aerodynamique (ligne portante de Prandtl, polaires).

  Ligne de commande :
    OPENVSP [fichier.VSP]
    OPENVSP /TEST [fichier.VSP]   essais automatiques (resultat sur COM1)
    OPENVSP /TEST /TOUS           charge tous les .VSP du repertoire
    OPENVSP /?                    aide

  Fonctionnement :
    Un modele est une liste d'au plus 16 geometries (aile, fuselage, pod,
    helice, conduit, vide). Chaque geometrie a des parametres reels
    (position, rotation, symetrie par rapport au plan XZ, parent, masse
    et les parametres de forme de son type) decrits par une table (cle,
    libelle, bornes, pas, onglet, groupe) : le panneau de gauche, la
    sauvegarde .VSP et la lecture .VSP utilisent cette meme table.
    - Aile : corde a la racine, position de l'axe de fleche, 1 a 4
      sections (envergure, corde au bout, fleche, diedre, vrillage,
      epaisseur et cambrure relatives), incidence, profil NACA a 4
      chiffres ou profil importe d'un fichier .PRO (3 profils au plus).
    - Fuselage : longueur et 2 a 9 stations (position, largeur, hauteur,
      decalage vertical, exposant de la super-ellipse) interpolees par
      des splines d'Hermite a pentes limitees (pas de depassement).
    - Pod : corps de revolution (nez elliptique, queue retrecie).
    - Helice : pales vrillees selon le pas, corde maximale a 45 % du
      rayon, epaisseurs a la racine et au bout, cone de moyeu.
    - Conduit : anneau de profil NACA (carene annulaire).
    Les transformations (rotation Rz.Ry.Rx puis translation) se
    composent dans la hierarchie (parent #) ; une geometrie symetrique
    est dessinee deux fois (Y -> -Y). Le maillage est fait de sections
    (anneaux de points) reliees par des quadrilateres, fermees par des
    bouchons ; trois finesses (grossier, normal, fin), reduites au
    besoin pour tenir dans 4000 sommets et 4000 facettes. Coordonnees en
    millimetres (entiers) ; normales sur 8 bits.
    Vue 3D : projection orthographique (azimut, elevation, zoom,
    deplacement) ; fil de fer (aretes des facettes), lignes cachees
    (algorithme du peintre : facettes triees de la plus lointaine a la
    plus proche par un tri de Shell, remplies de noir, bordees de la
    couleur du type) et ombre (eclairage en haut a gauche, cinq niveaux
    par type, les plus sombres en trame 75, 50 ou 25 %). Grille au sol,
    axes, triedre et repere des geometries vides.
    Analyses (meme methode que la version DOS) :
    - geometrie calculee : integration sur le maillage (triangles :
      surface mouillee, volume par le theoreme de la divergence,
      centroide, moments du second ordre) ;
    - masse et centrage : coque mince (masse surfacique, ou masse
      imposee repartie sur la surface ; vide = masse ponctuelle),
      centre de gravite, moments d'inertie Ixx, Iyy, Izz, Ixz...
    - trainee parasite : atmosphere standard, Reynolds, frottement
      turbulent (Schlichting compressible), facteurs de forme (aile,
      fuselage, pod) et d'interference, 10 % de divers ;
    - aerodynamique : ligne portante de Prandtl (serie de Fourier a 12
      termes, compressibilite de Prandtl-Glauert) sur l'aile principale :
      CL alpha, alpha a portance nulle, efficacite d'envergure, polaire
      CL / CD et finesse de alpha min a alpha max ;
    - planforme des ailes : envergure, surface, allongement,
      effilement, corde aerodynamique moyenne, fleche au quart de corde.

  Souris (comme la version DOS) : dans la vue, bouton gauche = tourner,
  droit = zoom, milieu = deplacer, clic bref = choisir la geometrie ;
  panneau : clic sur le curseur (puis glisser) = valeur, clic sur le
  nombre = saisie, clic sur l'oeil = visible / masque.
  Clavier : fleches (rotation), + - Pg.prec. Pg.suiv. (zoom), 1 a 7
  (vues), W H D (rendus), A G M (axes, grille, maillage), S (symetrie),
  V (visible), F ou Origine (ajuster), Tab (clavier vers les parametres,
  puis Haut / Bas, Gauche / Droite, Entree), F1 (touches), F2
  (renommer), Suppr (supprimer), Ctrl+N O S Z D, Echap, F10 et
  Alt+lettre (barre de menus).

  Portage vers OS2-Zero de OPENVSP.PAS du depot AVIONIX (Turbo Pascal 7,
  Free Pascal : unites Graph (BGI 640 x 480), Crt et souris INT 33h,
  barre de menus, barre d'outils, panneau, boites de dialogue et
  selecteur de fichiers dessines a la main) : tous les calculs (profils
  NACA et .PRO, stations, maillage, transformations, projection,
  integration, masse, trainee, ligne portante), les fichiers (.VSP, .PRO,
  .STL, .OBJ, .CSV, rapport .TXT) et toutes les fonctions sont conserves
  (version FULL). Pour OS/2 :
    - fenetre de Presentation Manager de 640 x 436 (zone client) ; barre
      de menus d'OS/2 (Fichier, Edition, Geometrie, Vue, Analyse, Aide)
      a la place des menus dessines, avec mnemoniques, raccourcis,
      coches (rendu, axes, grille, finesse du maillage, symetrie,
      visible) et choix grises (Annuler sans annulation, Dupliquer,
      Supprimer, Renommer... sans geometrie, ajouts a 16 geometries) ;
      la finesse du maillage est choisie par trois articles coches au
      lieu d'un article dont le texte change ;
    - le bouton Ajout du panneau ouvre un menu contextuel de PM (les six
      types de geometrie) ;
    - toute la zone client est dessinee dans une image en memoire
      (640 x 436, 16 couleurs) recopiee par GpiDrawBits (seules les
      parties changees) ; les textes sont ecrits par WinDrawText avec la
      police 8 x 16 de PM (accents en page de code 850) : la barre
      d'outils, le panneau (lignes de 18 points), la vue (420 x 384) et
      la barre d'etat sont dans le style d'OS/2 Warp (gris, reliefs) ;
    - boites de dialogue grises d'OS/2 construites en memoire : saisie
      (nom, valeur d'un parametre), conditions de vol (les cinq valeurs
      dans une seule boite au lieu de cinq questions), Ouvrir et
      Enregistrer sous (listes de PM des repertoires et des fichiers,
      taille, case Tous les fichiers) aussi pour les exportations et le
      rapport, rapport (liste de PM, bouton Enregistrer .TXT), polaires
      (trois graphiques), Touches et A propos ; messages et questions
      par WinMessageBox ;
    - PM ne preempte pas les programmes : les longs calculs (maillage,
      integrations, rapport complet) rendent la main au bureau toutes
      les 50 ms (Yield) ; pendant un calcul, les commandes de la
      fenetre sont ignorees ;
    - les gardes de virgule flottante evitent les debordements (le
      processeur arithmetique d'OS2-Zero ne masque pas les exceptions) ;
      les nombres des fichiers sont lus par un analyseur qui refuse les
      valeurs demesurees ;
    - nouveau mode /TEST : exemples, lecture d'un .VSP, rapports complets
      (memes lignes que la version DOS), sauvegarde et relecture,
      exportations, profil .PRO, annulation et rendu, sur COM1.
  Les rapports (.TXT) et les fichiers ecrits gardent le texte ASCII de la
  version DOS : ils sont identiques a ceux de l'original.
}

Program OpenVSP;

{$R-,S-,I-}

Const
 PROG_TITLE     = 'OpenVSP 1.00 - Avionix';

 { Zone client (Y compte depuis le haut) }
 CLW            = 640;
 CLH            = 436;
 TB_H           = 26;            { barre d'outils : lignes 0 a 25 }
 ST_H           = 22;            { barre d'etat }
 ST_Y           = CLH - ST_H;
 PANEL_W        = 216;
 PANEL_Y        = 26;
 HDR_Y          = 28;
 BROW_Y         = 46;
 BROW_ROWS      = 8;
 BROW_RH        = 16;
 BTN_Y          = 180;
 BTN_H          = 20;
 TAB_Y          = 204;
 TAB_H          = 20;
 PAR_Y          = 228;
 PAR_RH         = 18;
 PAR_ROWS       = 10;
 SL_X1          = 94;            { curseur des parametres }
 SL_X2          = 140;

 { regions de l'image (pour la recopie et les textes) }
 RG_TOOL        = 1;
 RG_PANEL       = 2;
 RG_VIEW        = 4;
 RG_STATUS      = 8;
 RG_ALL         = 15;

 MAX_GEOM       = 16;
 MAX_SECT       = 4;
 MAX_STAT       = 9;
 MAX_AF         = 3;
 MAX_AFPT       = 128;
 MAX_PARAM      = 100;
 MAX_VERT       = 4000;
 MAX_QUAD       = 4000;
 MAX_RNV        = 64;
 MAX_REP        = 140;

 { Types de geometrie }
 GT_WING        = 0;
 GT_FUSE        = 1;
 GT_POD         = 2;
 GT_PROP        = 3;
 GT_DUCT        = 4;
 GT_BLANK       = 5;
 NUM_KIND       = 6;

 { Modes de rendu }
 RM_WIRE        = 0;
 RM_HIDDEN      = 1;
 RM_SHADED      = 2;

 { Types de parametres }
 PK_REAL        = 0;
 PK_INT         = 1;
 PK_BOOL        = 2;
 PK_ENUM        = 3;

 PI2            = 6.28318530717959;
 DEG            = 0.0174532925199433;

 { couleurs de l'image (palette du VGA, noms du BGI) }
 Black = 0; Blue = 1; Green = 2; Cyan = 3; Red = 4; Magenta = 5; Brown = 6;
 LightGray = 7; DarkGray = 8; LightBlue = 9; LightGreen = 10; LightCyan = 11;
 LightRed = 12; LightMagenta = 13; Yellow = 14; White = 15;

 { Presentation Manager }
 WM_CREATE = $0001; WM_COMMAND = $0020; WM_CONTROL = $0030; WM_PAINT = $0023;
 WM_TIMER = $0024; WM_CLOSE = $0029; WM_QUIT = $002A; WM_INITMENU = $0033;
 WM_MENUEND = $0035; WM_MOUSEMOVE = $0070; WM_BUTTON1DOWN = $0071;
 WM_BUTTON1UP = $0072; WM_BUTTON1DBLCLK = $0073; WM_BUTTON2DOWN = $0074;
 WM_BUTTON2UP = $0075; WM_BUTTON2DBLCLK = $0076; WM_BUTTON3DOWN = $0077;
 WM_BUTTON3UP = $0078; WM_BUTTON3DBLCLK = $0079; WM_CHAR = $007A;
 WM_USER = $1000;
 FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_MINBUTTON = $10; FCF_DLGBORDER = $100;
 FCF_TASKLIST = $800;
 HWND_DESKTOP = 1; HWND_TOP = 3;
 SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80;
 MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10;
 MIA_CHECKED = $2000; MIA_DISABLED = $4000; MM_SETITEMATTR = $0192;
 MB_OK = 0; MB_YESNO = 4; MB_ICONQUESTION = $10; MB_ICONEXCLAMATION = $20;
 MB_INFORMATION = $30; MB_MOVEABLE = $4000; MBID_YES = 6;
 PM_REMOVE = 1;
 KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_SHIFT = 8; KC_CTRL = $10; KC_ALT = $20;
 KC_KEYUP = $40;
 VK_BACKSPACE = $05; VK_TAB = $06; VK_BACKTAB = $07; VK_NEWLINE = $08;
 VK_ESC = $0F; VK_SPACE = $10; VK_PAGEUP = $11; VK_PAGEDOWN = $12;
 VK_END = $13; VK_HOME = $14; VK_LEFT = $15; VK_UP = $16; VK_RIGHT = $17;
 VK_DOWN = $18; VK_DELETE = $1B; VK_ENTER = $1E; VK_F1 = $20;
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
 ID_FPATH = 32; ID_FALL = 33; ID_RLIST = 40; ID_RSAVE = 41;
 PmChW = 8; PmChH = 16;
 TIMER_MS = 150;

Type
 PReal = ^Real;

 TGeom = Record
  Used     : Boolean;
  Visible  : Boolean;
  Kind     : Byte;
  Name     : String[20];
  Sym, Parent, Mass : Real;
  X, Y, Z, RX, RY, RZ : Real;
  { Aile }
  RootChord, SweepLoc, NSect, Incid : Real;
  Thick, Camber, CamPos, AFSrc : Real;
  SSpan, STip, SSweep, SDih, STwist, SThick, SCamb : Array[1..MAX_SECT] Of Real;
  { Fuselage / pod / conduit / helice }
  Len, Diam, NStat : Real;
  StPos, StW, StH, StZ, StE : Array[1..MAX_STAT] Of Real;
  NoseF, TailF, TailR : Real;
  NBlade, HubD, Pitch, ChordMax, ThkRoot, ThkTip, SpinL : Real;
 End;

 TGeomArr  = Array[0..MAX_GEOM-1] Of TGeom;
 PGeomArr  = ^TGeomArr;

 TAirfoil = Record
  Used   : Boolean;
  Name   : String[24];
  NU, NL : Integer;
  UX, UZ, LX, LZ : Array[0..MAX_AFPT-1] Of Real;
  Thick  : Real;
 End;
 TAFLib  = Array[1..MAX_AF] Of TAirfoil;
 PAFLib  = ^TAFLib;

 TParam = Record
  Key   : String[8];
  Lbl   : String[11];
  P     : PReal;
  Mn, Mx, St : Real;
  Kind  : Byte;
  Dec   : Byte;
  Tab   : Byte;
  Grp   : Byte;
 End;

 TVert = Record
  X, Y, Z : LongInt;
 End;
 TVertArr = Array[0..MAX_VERT-1] Of TVert;
 PVertArr = ^TVertArr;

 TQuad = Record
  A, B, C, D : Word;
  G, F       : Byte;
  NX, NY, NZ : ShortInt;
 End;
 TQuadArr = Array[0..MAX_QUAD-1] Of TQuad;
 PQuadArr = ^TQuadArr;

 TIntArr  = Array[0..MAX_VERT-1] Of Integer;
 PIntArr  = ^TIntArr;
 TLongArr = Array[0..MAX_VERT-1] Of LongInt;
 PLongArr = ^TLongArr;
 TWordArr = Array[0..MAX_QUAD-1] Of Word;
 PWordArr = ^TWordArr;

 TRing = Record
  C, X0, Y0, Z0, Tw, Th, Cm, A, B, D, E, F : Real;
 End;

 TMat = Array[0..2, 0..2] Of Real;

 PointType = Record
  X, Y : Integer;
 End;
 FillPatternType = Array[1..8] Of Byte;

Var
 ScreenWidth, ScreenHeight : Integer;
 VX1, VY1, VX2, VY2 : Integer;      { zone de la vue 3D }

 Geoms     : PGeomArr;
 UndoBuf   : PGeomArr;
 UndoCount, UndoSel : Integer;
 UndoValid : Boolean;
 GeomCount : Integer;
 Sel       : Integer;
 BrowTop   : Integer;
 AFLib     : PAFLib;
 AFNext    : Integer;
 ModelName : String;
 Modified  : Boolean;
 SkinDens  : Real;

 { Parametres / panneau }
 Par       : Array[0..MAX_PARAM-1] Of TParam;
 ParN      : Integer;
 VisIdx    : Array[0..MAX_PARAM-1] Of Integer;
 VisN      : Integer;
 CurTab    : Integer;
 CurGrp    : Integer;
 ParSel    : Integer;
 ParFocus  : Boolean;

 { Transformations }
 GR        : Array[0..MAX_GEOM-1] Of TMat;
 GT        : Array[0..MAX_GEOM-1, 0..2] Of Real;

 { Maillage }
 MV        : PVertArr;
 MQ        : PQuadArr;
 PSX, PSY  : PIntArr;
 PSZ       : PLongArr;
 QDep      : PLongArr;
 QOrd      : PWordArr;
 NV, NQ    : Integer;
 MeshDirty : Boolean;
 MeshOver  : Boolean;
 EffRes    : Integer;
 Res       : Integer;
 BMinX, BMinY, BMinZ, BMaxX, BMaxY, BMaxZ : Real;
 Ring      : TRing;

 { Camera }
 CamAz, CamEl, CamZoom : Real;
 CamPX, CamPY : Real;
 PivX, PivY, PivZ : Real;
 VR, VU, VF : Array[0..2] Of Real;
 RenderMode : Integer;
 ShowAxes, ShowGrid, ShowSel : Boolean;
 ViewName   : String[12];
 LightX, LightY, LightZ : Real;

 MouseX, MouseY, MouseButtons : Integer;
 OldMouseX, OldMouseY, OldMouseButtons : Integer;
 DragMode   : Integer;
 DragX, DragY : Integer;
 DragStartX, DragStartY : Integer;
 DragRow    : Integer;
 DragMoved  : Boolean;

 Running    : Boolean;
 NeedAll, NeedView, NeedPanel : Boolean;
 StatusMsg  : String;

 { Rapport }
 Rep        : Array[0..MAX_REP-1] Of String[78];
 RepN       : Integer;

 { Analyse }
 FlAlt, FlMach, AlphaMin, AlphaMax, MiscDrag : Real;
 PolA, PolCL, PolCD : Array[0..30] Of Real;
 PolN       : Integer;
 PolCLa, PolAlpha0, PolE, PolSref, PolBref, PolAR, PolCD0 : Real;
 PolOK      : Boolean;

 { Resultats de l'integration }
 RA : Array[0..MAX_RNV-1] Of Real;
 RB : Array[0..MAX_RNV-1] Of Real;
 RC : Array[0..MAX_RNV-1] Of Real;
 RD : Array[0..MAX_RNV-1] Of Real;
 RE : Array[0..MAX_RNV-1] Of Real;
 RF : Array[0..MAX_RNV-1] Of Real;

 { Presentation Manager }
 OsHab, OsHmq, OsFrame, OsClient, OsMenu, OsPopup, Dummy : LongInt;
 InDlg, MenuUp, MenuStale, Pending, Busy, QuitReq : LongInt;
 TestMode : Boolean;
 Fb  : Array[0..CLW * CLH - 1] Of Byte;     { image, lignes de bas en haut }
 Bmi : Array[0..16 + 256 * 4 - 1] Of Byte;  { BITMAPINFO2 et palette }
 NameZ, NameZ2 : Array[0..1023] Of Byte;
 TxtBuf : Array[0..1023] Of Byte;
 MenuT : Array[0..4095] Of Byte;
 MenuLen : LongInt;
 Qmsg : Array[0..7] Of LongInt;
 CurTitle : String;
 YieldT : LongInt;

 { textes poses sur l'image (police de PM) }
 TxN : LongInt;
 TxX, TxY, TxFg, TxBg, TxRg : Array[0..199] Of LongInt;
 TxS : Array[0..199] Of String[64];

 { dessin dans l'image : decoupage, origine (SetViewPort), styles }
 CX1, CY1, CX2, CY2, OX, OY : LongInt;
 GColor, GFillCol, GFillDens : LongInt;
 GTxtRg : LongInt;

Function WinInitialize(Fl : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMsgQueue(Hab, N : LongInt) : LongInt; External 'PMWIN';
Function WinGetMsg(Hab, P, HF, First, Last : LongInt) : LongInt; External 'PMWIN';
Function WinPeekMsg(Hab, P, HF, First, Last, Fl : LongInt) : LongInt; External 'PMWIN';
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
Function WinPopupMenu(HPar, HOwn, HMenu, X, Y, Id, Fs : LongInt) : LongInt; External 'PMWIN';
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
Function DosSleep(Ms : LongInt) : LongInt; External 'DOSCALLS';
Function KTicks : LongInt; External 'DOSCALLS' Name 'GetTickCount';

{ --------------------------------------------------------------------- }
{ Memoire, chaines zero-terminees, journal COM1                          }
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
Var K : LongInt;
Begin
 For K := 1 To Length(S) Do WrB(A + K - 1, Ord(S[K]));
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

{ mot de 16 bits signe (coordonnees de la souris) }
Function S16(V : LongInt) : LongInt;
Begin
 V := V And $FFFF;
 If V >= $8000 Then V := V - $10000;
 S16 := V;
End;

{ journal du mode /TEST : port serie COM1 }
Procedure Log(S : String);
Var I, C : LongInt;
Begin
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

Procedure Yield; Forward;

{ --------------------------------------------------------------------- }
{ Utilitaires                                                            }
{ --------------------------------------------------------------------- }

Function IntToStr(N: LongInt): String;
Var S: String;
Begin
 Str(N, S);
 IntToStr := S;
End;

Function RealToStr(R: Real; Decim: Integer): String;
Var S: String;
Begin
 { garde : Str d'un nombre demesure deborderait }
 If R > 1.0E15 Then R := 1.0E15;
 If R < -1.0E15 Then R := -1.0E15;
 Str(R:0:Decim, S);
 RealToStr := S;
End;

Function UpStr(Const S: String): String;
Var I: Integer; R: String;
Begin
 R := S;
 For I := 1 To Length(R) Do R[I] := UpCase(R[I]);
 UpStr := R;
End;

Function TrimStr(Const S: String): String;
Var I, J: Integer;
Begin
 I := 1; J := Length(S);
 While (I <= J) And ((S[I] = ' ') Or (S[I] = #9)) Do Inc(I);
 While (J >= I) And ((S[J] = ' ') Or (S[J] = #9) Or (S[J] = #13)) Do Dec(J);
 If J < I Then TrimStr := '' Else TrimStr := Copy(S, I, J - I + 1);
End;

Function MinI(A, B: Integer): Integer;
Begin If A < B Then MinI := A Else MinI := B; End;

Function MaxI(A, B: Integer): Integer;
Begin If A > B Then MaxI := A Else MaxI := B; End;

Function MaxR(A, B: Real): Real;
Begin If A > B Then MaxR := A Else MaxR := B; End;

Function MinR(A, B: Real): Real;
Begin If A < B Then MinR := A Else MinR := B; End;

Function Clamp(V, Lo, Hi: Real): Real;
Begin
 If V < Lo Then V := Lo;
 If V > Hi Then V := Hi;
 Clamp := V;
End;

Function Tan(A: Real): Real;
Var C: Real;
Begin
 C := Cos(A);
 If Abs(C) < 1E-9 Then C := 1E-9;
 Tan := Sin(A) / C;
End;

Function ArcSin(X: Real): Real;
Begin
 If X >= 1 Then ArcSin := 1.5707963267949
 Else If X <= -1 Then ArcSin := -1.5707963267949
 Else ArcSin := ArcTan(X / Sqrt(1 - X * X));
End;

Function Pow(X, Y: Real): Real;
Begin
 If X <= 0 Then Pow := 0 Else Pow := Exp(Y * Ln(X));
End;

Function Sqr2(X: Real): Real;
Begin Sqr2 := X * X; End;

Function Sgn(X: Real): Real;
Begin
 If X < 0 Then Sgn := -1 Else If X > 0 Then Sgn := 1 Else Sgn := 0;
End;

Function Log10(X: Real): Real;
Begin
 If X <= 0 Then Log10 := 0 Else Log10 := Ln(X) / 2.30258509299405;
End;


{ metres -> millimetres (LongInt), borne a +/- 2000 km }
Function ToMM(R: Real): LongInt;
Begin
 If R > 2.0E6 Then R := 2.0E6;
 If R < -2.0E6 Then R := -2.0E6;
 If R <> R Then R := 0;
 ToMM := Round(R * 1000.0);
End;

Function ToInt(R: Real): Integer;
Begin
 If R <> R Then R := 0;
 If R > 30000 Then R := 30000;
 If R < -30000 Then R := -30000;
 ToInt := Round(R);
End;

Function F1(R: Real): String;
Begin F1 := RealToStr(R, 1); End;

Function F2(R: Real): String;
Begin F2 := RealToStr(R, 2); End;

Function F3(R: Real): String;
Begin F3 := RealToStr(R, 3); End;

Function F4(R: Real): String;
Begin F4 := RealToStr(R, 4); End;

Function PadR(Const S: String; N: Integer): String;
Var T: String;
Begin
 T := S;
 While Length(T) < N Do T := T + ' ';
 If Length(T) > N Then T := Copy(T, 1, N);
 PadR := T;
End;

Function PadL(Const S: String; N: Integer): String;
Var T: String;
Begin
 T := S;
 While Length(T) < N Do T := ' ' + T;
 PadL := T;
End;

{ Nombre decimal (signe, chiffres, point ou virgule, exposant e/E) ;
  refuse ce qui n'est pas un nombre ou qui depasse 1E12 en valeur
  absolue : Val deborderait sur 1E400 (exceptions du processeur
  arithmetique non masquees). Meme resultat que Val pour les nombres
  des fichiers .VSP et .PRO. }
Function ParseNum(Const S: String; Var R: Real): Boolean;
Var
 I, L, NDig, E, ESgn, Frac : LongInt;
 V, F : Real;
 Neg  : Boolean;
Begin
 ParseNum := False;
 L := Length(S);
 I := 1;
 Neg := False;
 If (I <= L) And ((S[I] = '+') Or (S[I] = '-')) Then Begin
  Neg := S[I] = '-'; Inc(I);
 End;
 V := 0.0; NDig := 0; Frac := 0;
 While (I <= L) And (S[I] >= '0') And (S[I] <= '9') Do Begin
  If V < 1.0E13 Then V := V * 10.0 + (Ord(S[I]) - 48)
  Else Exit;
  Inc(NDig); Inc(I);
 End;
 If (I <= L) And ((S[I] = '.') Or (S[I] = ',')) Then Begin
  Inc(I);
  F := 1.0;
  While (I <= L) And (S[I] >= '0') And (S[I] <= '9') Do Begin
   { chiffres decimaux comptes puis divises une seule fois (comme Val) }
   If Frac < 18 Then Begin
    V := V * 10.0 + (Ord(S[I]) - 48);
    F := F * 10.0;
    Inc(Frac);
   End;
   Inc(NDig); Inc(I);
  End;
  V := V / F;
 End;
 If NDig = 0 Then Exit;
 If (I <= L) And ((S[I] = 'e') Or (S[I] = 'E')) Then Begin
  Inc(I);
  ESgn := 1;
  If (I <= L) And ((S[I] = '+') Or (S[I] = '-')) Then Begin
   If S[I] = '-' Then ESgn := -1;
   Inc(I);
  End;
  E := 0;
  If (I > L) Or (S[I] < '0') Or (S[I] > '9') Then Exit;
  While (I <= L) And (S[I] >= '0') And (S[I] <= '9') Do Begin
   If E < 1000 Then E := E * 10 + (Ord(S[I]) - 48);
   Inc(I);
  End;
  If E > 30 Then Begin
   { tres petit : zero ; tres grand : refuse }
   If ESgn > 0 Then Exit;
   E := 0; V := 0.0;
  End;
  While E > 0 Do Begin
   If ESgn > 0 Then Begin
    If V > 1.0E13 Then Exit;
    V := V * 10.0;
   End
   Else V := V / 10.0;
   Dec(E);
  End;
 End;
 If I <= L Then Exit;
 If V > 1.0E12 Then Exit;
 If Neg Then V := -V;
 R := V;
 ParseNum := True;
End;

Function ParseReal(Const S: String; Var V: Real): Boolean;
Var T: String;
Begin
 T := TrimStr(S);
 ParseReal := (T <> '') And ParseNum(T, V);
End;

{ --------------------------------------------------------------------- }
{ Atmosphere standard                                                    }
{ --------------------------------------------------------------------- }

Procedure ISAAtm(H: Real; Var T, P, Rho, Mu, A: Real);
Begin
 If H < 0 Then H := 0;
 If H > 20000 Then H := 20000;
 If H <= 11000 Then Begin
  T := 288.15 - 0.0065 * H;
  P := 101325.0 * Pow(T / 288.15, 5.25588);
 End
 Else Begin
  T := 216.65;
  P := 22632.1 * Exp(-(H - 11000.0) / 6341.62);
 End;
 Rho := P / (287.058 * T);
 Mu  := 1.458E-6 * T * Sqrt(T) / (T + 110.4);
 A   := Sqrt(1.4 * 287.058 * T);
End;

{ --------------------------------------------------------------------- }
{ Profils d'aile : NACA 4 chiffres et profils importes (.PRO)            }
{ --------------------------------------------------------------------- }

{ Profil NACA a 4 chiffres. Param. X = abscisse (0..1), Upper = extrados.
  Retourne l'ordonnee Z et l'abscisse corrigee XO. }
Procedure NacaPoint(T, M, P, X: Real; Upper: Boolean; Var XO, ZO: Real);
Var Yt, Yc, Dy, Th, S, C: Real;
Begin
 If X < 0 Then X := 0;
 If X > 1 Then X := 1;
 If P < 0.05 Then P := 0.05;
 If P > 0.95 Then P := 0.95;
 Yt := 5.0 * T * (0.2969 * Sqrt(X) - 0.1260 * X - 0.3516 * X * X
                  + 0.2843 * X * X * X - 0.1036 * X * X * X * X);
 If M < 0.0001 Then Begin
  Yc := 0; Dy := 0;
 End
 Else If X < P Then Begin
  Yc := M / (P * P) * (2 * P * X - X * X);
  Dy := 2 * M / (P * P) * (P - X);
 End
 Else Begin
  Yc := M / Sqr2(1 - P) * ((1 - 2 * P) + 2 * P * X - X * X);
  Dy := 2 * M / Sqr2(1 - P) * (P - X);
 End;
 Th := ArcTan(Dy);
 S := Sin(Th); C := Cos(Th);
 If Upper Then Begin
  XO := X - Yt * S; ZO := Yc + Yt * C;
 End
 Else Begin
  XO := X + Yt * S; ZO := Yc - Yt * C;
 End;
End;

Function AFInterp(Var XS, ZS: Array Of Real; N: Integer; X: Real): Real;
Var I: Integer; T: Real;
Begin
 If N < 2 Then Begin AFInterp := 0; Exit; End;
 If X <= XS[0] Then Begin AFInterp := ZS[0]; Exit; End;
 If X >= XS[N - 1] Then Begin AFInterp := ZS[N - 1]; Exit; End;
 I := 0;
 While (I < N - 2) And (XS[I + 1] < X) Do Inc(I);
 If XS[I + 1] - XS[I] < 1E-9 Then AFInterp := ZS[I]
 Else Begin
  T := (X - XS[I]) / (XS[I + 1] - XS[I]);
  AFInterp := ZS[I] + T * (ZS[I + 1] - ZS[I]);
 End;
End;

{ Point d'un profil importe pour l'abscisse X (0..1) }
Procedure AFPoint(Idx: Integer; X: Real; Upper: Boolean; Var ZO: Real);
Begin
 If (Idx < 1) Or (Idx > MAX_AF) Then Begin ZO := 0; Exit; End;
 If Not AFLib^[Idx].Used Then Begin ZO := 0; Exit; End;
 If Upper Then ZO := AFInterp(AFLib^[Idx].UX, AFLib^[Idx].UZ, AFLib^[Idx].NU, X)
 Else ZO := AFInterp(AFLib^[Idx].LX, AFLib^[Idx].LZ, AFLib^[Idx].NL, X);
End;

{ Lit un fichier .PRO (format $nom / $coord / $endcoord, x et y en %) et
  le range dans la bibliotheque. Retourne l'indice du profil ou 0. }
Function LoadPRO(Const FileName: String): Integer;
Var
 F : Text;
 Line, Tag, SX, SY : String;
 InCoord : Boolean;
 PX, PZ  : Array[0..255] Of Real;
 N, I, K, ILE, ITE, NA, NB, Slot, Code : Integer;
 X, Y, MinX, MaxX, Sc, SA, SB, T : Real;
 AX, AZ, BX, BZ : Array[0..255] Of Real;
 Nm : String;
 P : Integer;
Begin
 LoadPRO := 0;
 N := 0; Nm := '';
 Assign(F, FileName);
 Reset(F);
 If IOResult <> 0 Then Exit;
 InCoord := False;
 While Not Eof(F) Do Begin
  ReadLn(F, Line);
  Line := TrimStr(Line);
  If Line = '' Then Continue;
  Tag := UpStr(Line);
  If Tag = '$NOM' Then Begin
   If Not Eof(F) Then Begin ReadLn(F, Line); Nm := TrimStr(Line); End;
   Continue;
  End;
  If Tag = '$COORD' Then Begin InCoord := True; Continue; End;
  If Tag = '$ENDCOORD' Then Begin InCoord := False; Continue; End;
  If InCoord And (N < 256) Then Begin
   P := 1;
   SX := '';
   While (P <= Length(Line)) And (Line[P] <> ' ') And (Line[P] <> #9) Do Begin
    SX := SX + Line[P]; Inc(P);
   End;
   While (P <= Length(Line)) And ((Line[P] = ' ') Or (Line[P] = #9)) Do Inc(P);
   SY := Copy(Line, P, 40);
   Val(SX, X, Code);
   If Code = 0 Then Begin
    Val(TrimStr(SY), Y, Code);
    If Code = 0 Then Begin PX[N] := X; PZ[N] := Y; Inc(N); End;
   End;
  End;
 End;
 Close(F);
 If N < 5 Then Exit;
 If Nm = '' Then Nm := FileName;

 { Normalisation et recherche du bord d'attaque / de fuite }
 MinX := PX[0]; MaxX := PX[0]; ILE := 0; ITE := 0;
 For I := 1 To N - 1 Do Begin
  If PX[I] < MinX Then Begin MinX := PX[I]; ILE := I; End;
  If PX[I] > MaxX Then Begin MaxX := PX[I]; ITE := I; End;
 End;
 If MaxX - MinX < 1E-6 Then Exit;
 Sc := 1.0 / (MaxX - MinX);
 For I := 0 To N - 1 Do Begin
  PX[I] := (PX[I] - MinX) * Sc;
  PZ[I] := PZ[I] * Sc;
 End;
 { Chemin A : ILE -> ITE (indices croissants, cyclique) ; chemin B : ITE -> ILE }
 NA := 0; K := ILE;
 Repeat
  AX[NA] := PX[K]; AZ[NA] := PZ[K]; Inc(NA);
  If K = ITE Then Break;
  K := (K + 1) Mod N;
 Until NA >= 250;
 NB := 0; K := ITE;
 Repeat
  BX[NB] := PX[K]; BZ[NB] := PZ[K]; Inc(NB);
  If K = ILE Then Break;
  K := (K + 1) Mod N;
 Until NB >= 250;
 { chemin B : renverser pour aller de LE a TE }
 For I := 0 To NB Div 2 - 1 Do Begin
  T := BX[I]; BX[I] := BX[NB - 1 - I]; BX[NB - 1 - I] := T;
  T := BZ[I]; BZ[I] := BZ[NB - 1 - I]; BZ[NB - 1 - I] := T;
 End;
 SA := 0; For I := 0 To NA - 1 Do SA := SA + AZ[I];
 SB := 0; For I := 0 To NB - 1 Do SB := SB + BZ[I];
 If NA < 2 Then Exit;
 If NB < 2 Then Exit;
 If NA > MAX_AFPT Then NA := MAX_AFPT;
 If NB > MAX_AFPT Then NB := MAX_AFPT;
 Slot := AFNext;
 AFNext := AFNext + 1;
 If AFNext > MAX_AF Then AFNext := 1;
 AFLib^[Slot].Used := True;
 AFLib^[Slot].Name := Copy(Nm, 1, 24);
 If SA >= SB Then Begin
  AFLib^[Slot].NU := NA; AFLib^[Slot].NL := NB;
  For I := 0 To NA - 1 Do Begin AFLib^[Slot].UX[I] := AX[I]; AFLib^[Slot].UZ[I] := AZ[I]; End;
  For I := 0 To NB - 1 Do Begin AFLib^[Slot].LX[I] := BX[I]; AFLib^[Slot].LZ[I] := BZ[I]; End;
 End
 Else Begin
  AFLib^[Slot].NU := NB; AFLib^[Slot].NL := NA;
  For I := 0 To NB - 1 Do Begin AFLib^[Slot].UX[I] := BX[I]; AFLib^[Slot].UZ[I] := BZ[I]; End;
  For I := 0 To NA - 1 Do Begin AFLib^[Slot].LX[I] := AX[I]; AFLib^[Slot].LZ[I] := AZ[I]; End;
 End;
 { epaisseur maximale }
 T := 0;
 For I := 0 To 40 Do Begin
  X := I / 40.0;
  AFPoint(Slot, X, True, Y);
  AFPoint(Slot, X, False, SA);
  If Y - SA > T Then T := Y - SA;
 End;
 AFLib^[Slot].Thick := T;
 LoadPRO := Slot;
End;

{ --------------------------------------------------------------------- }
{ Interpolation des stations de fuselage (Hermite / Catmull-Rom)         }
{ --------------------------------------------------------------------- }

Function StPosOf(Var G: TGeom; N, K: Integer): Real;
Begin
 If K <= 1 Then StPosOf := 0
 Else If K >= N Then StPosOf := 1
 Else StPosOf := G.StPos[K];
End;

Function Herm1(Var G: TGeom; Var V: Array Of Real; N: Integer; T: Real): Real;
Var
 K : Integer;
 P0, P1, D, U, M0, M1, A, B, Dl : Real;
Begin
 If N < 2 Then Begin Herm1 := V[0]; Exit; End;
 K := 1;
 While (K < N - 1) And (T > StPosOf(G, N, K + 1)) Do Inc(K);
 P0 := StPosOf(G, N, K);
 P1 := StPosOf(G, N, K + 1);
 D := P1 - P0;
 If D < 1E-4 Then Begin Herm1 := V[K - 1]; Exit; End;
 U := (T - P0) / D;
 If U < 0 Then U := 0;
 If U > 1 Then U := 1;
 Dl := (V[K] - V[K - 1]) / D;
 { tangentes (differences centrees) }
 If K > 1 Then
  M0 := (V[K] - V[K - 2]) / MaxR(StPosOf(G, N, K + 1) - StPosOf(G, N, K - 1), 1E-4)
 Else M0 := Dl;
 If K + 1 < N Then
  M1 := (V[K + 1] - V[K - 1]) / MaxR(StPosOf(G, N, K + 2) - StPosOf(G, N, K), 1E-4)
 Else M1 := Dl;
 { limiteur monotone : pas de depassement entre deux stations }
 If Dl = 0 Then Begin M0 := 0; M1 := 0; End
 Else Begin
  If M0 * Dl < 0 Then M0 := 0;
  If M1 * Dl < 0 Then M1 := 0;
  If Abs(M0) > 3 * Abs(Dl) Then M0 := 3 * Dl;
  If Abs(M1) > 3 * Abs(Dl) Then M1 := 3 * Dl;
 End;
 A := 2 * U * U * U - 3 * U * U + 1;
 B := -2 * U * U * U + 3 * U * U;
 Herm1 := A * V[K - 1] + (U * U * U - 2 * U * U + U) * D * M0
          + B * V[K] + (U * U * U - U * U) * D * M1;
End;

Procedure StationEval(Var G: TGeom; N: Integer; T: Real;
                      Var W, H, Z, E: Real);
Begin
 W := Herm1(G, G.StW, N, T);
 H := Herm1(G, G.StH, N, T);
 Z := Herm1(G, G.StZ, N, T);
 E := Herm1(G, G.StE, N, T);
 If W < 0 Then W := 0;
 If H < 0 Then H := 0;
 If E < 1.2 Then E := 1.2;
 If E > 10 Then E := 10;
End;

Procedure ResampleStations(Var G: TGeom; OldN, NewN: Integer);
Var
 K : Integer;
 T, W, H, Z, E : Real;
 NW, NH, NZ, NE, NP : Array[1..MAX_STAT] Of Real;
Begin
 For K := 1 To NewN Do Begin
  T := (K - 1) / (NewN - 1);
  StationEval(G, OldN, T, W, H, Z, E);
  NW[K] := W; NH[K] := H; NZ[K] := Z; NE[K] := E; NP[K] := T;
 End;
 For K := 1 To NewN Do Begin
  G.StW[K] := NW[K]; G.StH[K] := NH[K]; G.StZ[K] := NZ[K];
  G.StE[K] := NE[K]; G.StPos[K] := NP[K];
 End;
End;

{ --------------------------------------------------------------------- }
{ Creation des geometries                                                }
{ --------------------------------------------------------------------- }

Function KindName(K: Integer): String;
Begin
 Case K Of
  GT_WING  : KindName := 'Aile';
  GT_FUSE  : KindName := 'Fuselage';
  GT_POD   : KindName := 'Pod';
  GT_PROP  : KindName := 'Helice';
  GT_DUCT  : KindName := 'Conduit';
  GT_BLANK : KindName := 'Vide';
 Else KindName := '?';
 End;
End;

{ nom affiche (accents) ; KindName reste celui des fichiers et rapports }
Function KindLabel(K: Integer): String;
Begin
 Case K Of
  GT_PROP  : KindLabel := 'H'#130'lice';
 Else KindLabel := KindName(K);
 End;
End;

Procedure InitGeom(Var G: TGeom; K: Byte);
Var
 I : Integer;
Const
 FP : Array[1..7] Of Real = (0.0, 0.05, 0.15, 0.35, 0.6, 0.85, 1.0);
 FW : Array[1..7] Of Real = (0.0, 0.9, 1.4, 1.7, 1.4, 0.6, 0.1);
Begin
 FillChar(G, SizeOf(G), 0);
 G.Used := True;
 G.Visible := True;
 G.Kind := K;
 G.Sym := 0; G.Parent := 0; G.Mass := 0;
 G.CamPos := 0.4;
 Case K Of
  GT_WING: Begin
   G.Sym := 1;
   G.RootChord := 2.5; G.SweepLoc := 0.25; G.NSect := 1; G.Incid := 0;
   G.Thick := 12; G.Camber := 0; G.CamPos := 0.4; G.AFSrc := 0;
   For I := 1 To MAX_SECT Do Begin
    G.SSpan[I] := 4.0; G.STip[I] := 1.2; G.SSweep[I] := 20;
    G.SDih[I] := 0; G.STwist[I] := 0; G.SThick[I] := 10; G.SCamb[I] := 0;
   End;
  End;
  GT_FUSE: Begin
   G.Len := 10; G.NStat := 7;
   For I := 1 To 7 Do Begin
    G.StPos[I] := FP[I]; G.StW[I] := FW[I]; G.StH[I] := FW[I] * 1.0;
    G.StZ[I] := 0; G.StE[I] := 2.2;
   End;
   G.StZ[6] := 0.1; G.StZ[7] := 0.3;
   For I := 8 To MAX_STAT Do Begin
    G.StPos[I] := 1; G.StW[I] := 0.1; G.StH[I] := 0.1; G.StE[I] := 2.2;
   End;
  End;
  GT_POD: Begin
   G.Len := 3; G.Diam := 0.8; G.NoseF := 0.25; G.TailF := 0.35; G.TailR := 0.1;
  End;
  GT_PROP: Begin
   G.Diam := 2.0; G.HubD := 0.3; G.NBlade := 3; G.Pitch := 1.5;
   G.ChordMax := 0.18; G.ThkRoot := 16; G.ThkTip := 8; G.Camber := 3;
   G.CamPos := 0.4; G.SpinL := 0.3;
  End;
  GT_DUCT: Begin
   G.Len := 1.2; G.Diam := 1.5; G.Thick := 12; G.Camber := 3; G.CamPos := 0.4;
  End;
 End;
End;

Function UniqueName(K: Integer): String;
Var N, I: Integer; S: String; Ok: Boolean;
Begin
 N := 1;
 Repeat
  S := KindName(K) + '_' + IntToStr(N);
  Ok := True;
  For I := 0 To GeomCount - 1 Do
   If Geoms^[I].Name = S Then Ok := False;
  If Not Ok Then Inc(N);
 Until Ok;
 UniqueName := S;
End;

Function AddGeom(K: Integer): Integer;
Begin
 If GeomCount >= MAX_GEOM Then Begin AddGeom := -1; Exit; End;
 InitGeom(Geoms^[GeomCount], K);
 Geoms^[GeomCount].Name := UniqueName(K);
 AddGeom := GeomCount;
 Inc(GeomCount);
End;

Procedure DeleteGeom(Idx: Integer);
Var I: Integer;
Begin
 If (Idx < 0) Or (Idx >= GeomCount) Then Exit;
 For I := Idx To GeomCount - 2 Do Geoms^[I] := Geoms^[I + 1];
 Dec(GeomCount);
 Geoms^[GeomCount].Used := False;
 { corriger les parents }
 For I := 0 To GeomCount - 1 Do Begin
  If Round(Geoms^[I].Parent) = Idx + 1 Then Geoms^[I].Parent := 0
  Else If Round(Geoms^[I].Parent) > Idx + 1 Then
   Geoms^[I].Parent := Geoms^[I].Parent - 1;
 End;
 If Sel >= GeomCount Then Sel := GeomCount - 1;
End;

Procedure ClearModel;
Begin
 GeomCount := 0;
 Sel := -1;
 BrowTop := 0;
 ModelName := '';
End;

{ Exemples d'avions }
Procedure ExampleLight;
Var F, W, HT, VT, P, Pr, I: Integer;
Begin
 ClearModel;
 F := AddGeom(GT_FUSE);
 With Geoms^[F] Do Begin
  Name := 'Fuselage'; Len := 8.3; X := 0; Z := 0;
  NStat := 7;
  StPos[1] := 0; StPos[2] := 0.04; StPos[3] := 0.18; StPos[4] := 0.4;
  StPos[5] := 0.62; StPos[6] := 0.85; StPos[7] := 1;
  StW[1] := 0; StW[2] := 0.7; StW[3] := 1.15; StW[4] := 1.2; StW[5] := 0.95;
  StW[6] := 0.35; StW[7] := 0.06;
  StH[1] := 0; StH[2] := 0.75; StH[3] := 1.35; StH[4] := 1.5; StH[5] := 1.1;
  StH[6] := 0.45; StH[7] := 0.08;
  StZ[1] := -0.1; StZ[2] := -0.05; StZ[3] := 0; StZ[4] := 0.05; StZ[5] := 0.12;
  StZ[6] := 0.35; StZ[7] := 0.5;
  For I := 1 To 7 Do StE[I] := 2.4;
 End;
 W := AddGeom(GT_WING);
 With Geoms^[W] Do Begin
  Name := 'Aile'; X := 2.4; Z := 0.75; Sym := 1;
  RootChord := 1.65; NSect := 2; Incid := 2; Thick := 12; Camber := 2.0;
  SSpan[1] := 1.5; STip[1] := 1.65; SSweep[1] := 0; SDih[1] := 0;
  SThick[1] := 12; SCamb[1] := 2;
  SSpan[2] := 3.9; STip[2] := 1.05; SSweep[2] := 2; SDih[2] := 1.5;
  STwist[2] := -2; SThick[2] := 10; SCamb[2] := 1.5;
 End;
 HT := AddGeom(GT_WING);
 With Geoms^[HT] Do Begin
  Name := 'Stab_horizontal'; X := 7.0; Z := 0.55; Sym := 1;
  RootChord := 1.2; NSect := 1; Incid := -1; Thick := 9;
  SSpan[1] := 1.7; STip[1] := 0.75; SSweep[1] := 8; SThick[1] := 8;
 End;
 VT := AddGeom(GT_WING);
 With Geoms^[VT] Do Begin
  Name := 'Derive'; X := 6.7; Z := 0.7; Sym := 0; RX := 90;
  RootChord := 1.5; NSect := 1; Thick := 9;
  SSpan[1] := 1.4; STip[1] := 0.75; SSweep[1] := 35; SThick[1] := 8;
 End;
 Pr := AddGeom(GT_PROP);
 With Geoms^[Pr] Do Begin
  Name := 'Helice'; X := -0.05; Z := -0.05; Diam := 1.9; HubD := 0.25;
  NBlade := 2; Pitch := 1.3; ChordMax := 0.14;
 End;
 P := AddGeom(GT_POD);
 With Geoms^[P] Do Begin
  Name := 'Train_roue'; X := 2.8; Y := 1.4; Z := -0.9; Len := 0.7; Diam := 0.22;
  NoseF := 0.4; TailF := 0.4; TailR := 0.2; Sym := 1;
 End;
 Sel := F;
 ModelName := 'LEGER.VSP';
End;

Procedure ExampleJet;
Var F, W, HT, VT, N, I: Integer;
Begin
 ClearModel;
 F := AddGeom(GT_FUSE);
 With Geoms^[F] Do Begin
  Name := 'Fuselage'; Len := 37.5; NStat := 7;
  StPos[1] := 0; StPos[2] := 0.025; StPos[3] := 0.1; StPos[4] := 0.3;
  StPos[5] := 0.7; StPos[6] := 0.9; StPos[7] := 1;
  StW[1] := 0; StW[2] := 2.0; StW[3] := 3.4; StW[4] := 3.9; StW[5] := 3.9;
  StW[6] := 2.4; StW[7] := 0.4;
  StH[1] := 0; StH[2] := 2.0; StH[3] := 3.5; StH[4] := 4.1; StH[5] := 4.1;
  StH[6] := 2.6; StH[7] := 0.5;
  StZ[1] := -0.3; StZ[2] := -0.2; StZ[3] := 0; StZ[4] := 0; StZ[5] := 0;
  StZ[6] := 0.8; StZ[7] := 1.4;
  For I := 1 To 7 Do StE[I] := 2.0;
 End;
 W := AddGeom(GT_WING);
 With Geoms^[W] Do Begin
  Name := 'Aile'; X := 13.0; Z := -1.3; Sym := 1;
  RootChord := 7.0; NSect := 2; Incid := 2.5; Thick := 13; SweepLoc := 0.25;
  SSpan[1] := 5.0; STip[1] := 4.2; SSweep[1] := 28; SDih[1] := 5;
  SThick[1] := 12; STwist[1] := -0.5;
  SSpan[2] := 12.0; STip[2] := 1.6; SSweep[2] := 25; SDih[2] := 5;
  SThick[2] := 9; STwist[2] := -3.0;
 End;
 HT := AddGeom(GT_WING);
 With Geoms^[HT] Do Begin
  Name := 'Stab_horizontal'; X := 31.5; Z := 1.6; Sym := 1;
  RootChord := 4.2; NSect := 1; Incid := -1; Thick := 9; Camber := 0;
  SSpan[1] := 6.2; STip[1] := 1.5; SSweep[1] := 32; SDih[1] := 4; SThick[1] := 8;
 End;
 VT := AddGeom(GT_WING);
 With Geoms^[VT] Do Begin
  Name := 'Derive'; X := 29.0; Z := 1.9; Sym := 0; RX := 90;
  RootChord := 6.5; NSect := 1; Thick := 10;
  SSpan[1] := 6.0; STip[1] := 2.4; SSweep[1] := 40; SThick[1] := 9;
 End;
 N := AddGeom(GT_POD);
 With Geoms^[N] Do Begin
  Name := 'Nacelle'; X := 10.2; Y := 5.6; Z := -2.6; Len := 4.4; Diam := 1.9;
  NoseF := 0.18; TailF := 0.35; TailR := 0.35; Sym := 1;
 End;
 Sel := F;
 ModelName := 'LIGNE.VSP';
End;

{ --------------------------------------------------------------------- }
{ Descripteurs de parametres                                             }
{ --------------------------------------------------------------------- }

Var
 ParAll : Boolean;

Procedure AddP(Const Key, Lbl: String; P: PReal; Mn, Mx, St: Real;
               Kd, Dc, Tb, Gp: Byte);
Begin
 If ParN >= MAX_PARAM Then Exit;
 Par[ParN].Key := Key;
 Par[ParN].Lbl := Lbl;
 Par[ParN].P := P;
 Par[ParN].Mn := Mn; Par[ParN].Mx := Mx; Par[ParN].St := St;
 Par[ParN].Kind := Kd; Par[ParN].Dec := Dc;
 Par[ParN].Tab := Tb; Par[ParN].Grp := Gp;
 Inc(ParN);
End;

Procedure BuildParams(Var G: TGeom);
Var S: Integer; N: String;
Begin
 ParN := 0;
 AddP('SYM', 'Sym'#130'trie', @G.Sym, 0, 1, 1, PK_BOOL, 0, 0, 0);
 AddP('PARENT', 'Parent #', @G.Parent, 0, MAX_GEOM, 1, PK_INT, 0, 0, 0);
 AddP('MASS', 'Masse kg', @G.Mass, 0, 200000, 5, PK_REAL, 1, 0, 0);
 AddP('X', 'X', @G.X, -300, 300, 0.05, PK_REAL, 2, 1, 0);
 AddP('Y', 'Y', @G.Y, -300, 300, 0.05, PK_REAL, 2, 1, 0);
 AddP('Z', 'Z', @G.Z, -300, 300, 0.05, PK_REAL, 2, 1, 0);
 AddP('RX', 'Rot X', @G.RX, -180, 180, 1, PK_REAL, 1, 1, 0);
 AddP('RY', 'Rot Y', @G.RY, -180, 180, 1, PK_REAL, 1, 1, 0);
 AddP('RZ', 'Rot Z', @G.RZ, -180, 180, 1, PK_REAL, 1, 1, 0);
 Case G.Kind Of
  GT_WING: Begin
   AddP('RCHORD', 'Corde rac.', @G.RootChord, 0.05, 30, 0.05, PK_REAL, 2, 2, 0);
   AddP('SWLOC', 'Axe balay.', @G.SweepLoc, 0, 1, 0.05, PK_REAL, 2, 2, 0);
   AddP('NSECT', 'Sections', @G.NSect, 1, MAX_SECT, 1, PK_INT, 0, 2, 0);
   AddP('INCID', 'Incidence', @G.Incid, -15, 15, 0.25, PK_REAL, 2, 2, 0);
   For S := 1 To MAX_SECT Do
    If (S <= Round(G.NSect)) Or ParAll Then Begin
     N := IntToStr(S);
     AddP('SPAN' + N, 'Envergure', @G.SSpan[S], 0.05, 60, 0.05, PK_REAL, 2, 3, S);
     AddP('TIP' + N, 'Corde bout', @G.STip[S], 0.02, 30, 0.05, PK_REAL, 2, 3, S);
     AddP('SWEEP' + N, 'Fl'#138'che', @G.SSweep[S], -60, 80, 0.5, PK_REAL, 1, 3, S);
     AddP('DIH' + N, 'Di'#138'dre', @G.SDih[S], -30, 30, 0.5, PK_REAL, 1, 3, S);
     AddP('TWIST' + N, 'Vrillage', @G.STwist[S], -15, 15, 0.25, PK_REAL, 2, 3, S);
     AddP('THK' + N, #144'pais. %', @G.SThick[S], 1, 30, 0.5, PK_REAL, 1, 3, S);
     AddP('CAM' + N, 'Cambr. %', @G.SCamb[S], 0, 9, 0.5, PK_REAL, 1, 3, S);
    End;
   AddP('THICK', #144'pais. %', @G.Thick, 1, 30, 0.5, PK_REAL, 1, 4, 0);
   AddP('CAMBER', 'Cambrure %', @G.Camber, 0, 9, 0.5, PK_REAL, 1, 4, 0);
   AddP('CAMPOS', 'Pos.cambr.', @G.CamPos, 0.1, 0.9, 0.05, PK_REAL, 2, 4, 0);
   AddP('AFSRC', 'Profil', @G.AFSrc, 0, MAX_AF, 1, PK_ENUM, 0, 4, 0);
  End;
  GT_FUSE: Begin
   AddP('LEN', 'Longueur', @G.Len, 0.2, 100, 0.1, PK_REAL, 2, 2, 0);
   AddP('NSTAT', 'Stations', @G.NStat, 2, MAX_STAT, 1, PK_INT, 0, 2, 0);
   For S := 1 To MAX_STAT Do
    If (S <= Round(G.NStat)) Or ParAll Then Begin
     N := IntToStr(S);
     If ((S > 1) And (S < Round(G.NStat))) Or ParAll Then
      AddP('POS' + N, 'Position', @G.StPos[S], 0, 1, 0.01, PK_REAL, 2, 3, S);
     AddP('W' + N, 'Largeur', @G.StW[S], 0, 40, 0.05, PK_REAL, 2, 3, S);
     AddP('H' + N, 'Hauteur', @G.StH[S], 0, 40, 0.05, PK_REAL, 2, 3, S);
     AddP('Z' + N, 'D'#130'cal. Z', @G.StZ[S], -10, 10, 0.05, PK_REAL, 2, 3, S);
     AddP('E' + N, 'Exposant', @G.StE[S], 1.2, 10, 0.1, PK_REAL, 1, 3, S);
    End;
  End;
  GT_POD: Begin
   AddP('LEN', 'Longueur', @G.Len, 0.1, 60, 0.05, PK_REAL, 2, 2, 0);
   AddP('DIAM', 'Diam'#138'tre', @G.Diam, 0.02, 20, 0.02, PK_REAL, 2, 2, 0);
   AddP('NOSEF', 'Nez frac.', @G.NoseF, 0.05, 0.9, 0.05, PK_REAL, 2, 2, 0);
   AddP('TAILF', 'Queue frac.', @G.TailF, 0.05, 0.9, 0.05, PK_REAL, 2, 2, 0);
   AddP('TAILR', 'Rayon queue', @G.TailR, 0, 0.95, 0.05, PK_REAL, 2, 2, 0);
  End;
  GT_PROP: Begin
   AddP('DIAM', 'Diam'#138'tre', @G.Diam, 0.1, 20, 0.05, PK_REAL, 2, 2, 0);
   AddP('HUBD', 'Moyeu diam.', @G.HubD, 0, 3, 0.02, PK_REAL, 2, 2, 0);
   AddP('NBLADE', 'Pales', @G.NBlade, 2, 8, 1, PK_INT, 0, 2, 0);
   AddP('PITCH', 'Pas (m)', @G.Pitch, 0.05, 20, 0.05, PK_REAL, 2, 2, 0);
   AddP('CHMAX', 'Corde max', @G.ChordMax, 0.01, 3, 0.01, PK_REAL, 2, 2, 0);
   AddP('SPINL', 'C'#147'ne long.', @G.SpinL, 0, 3, 0.05, PK_REAL, 2, 2, 0);
   AddP('THKR', #144'pais.rac.%', @G.ThkRoot, 2, 40, 0.5, PK_REAL, 1, 3, 0);
   AddP('THKT', #144'pais.bout%', @G.ThkTip, 2, 40, 0.5, PK_REAL, 1, 3, 0);
   AddP('CAMBER', 'Cambrure %', @G.Camber, 0, 9, 0.5, PK_REAL, 1, 3, 0);
  End;
  GT_DUCT: Begin
   AddP('LEN', 'Corde', @G.Len, 0.05, 30, 0.05, PK_REAL, 2, 2, 0);
   AddP('DIAM', 'Diam. int.', @G.Diam, 0.05, 30, 0.05, PK_REAL, 2, 2, 0);
   AddP('THICK', #144'pais. %', @G.Thick, 2, 40, 0.5, PK_REAL, 1, 2, 0);
   AddP('CAMBER', 'Cambrure %', @G.Camber, 0, 9, 0.5, PK_REAL, 1, 2, 0);
  End;
 End;
End;

Function TabCount(K: Integer): Integer;
Begin
 Case K Of
  GT_WING: TabCount := 5;
  GT_FUSE: TabCount := 4;
  GT_POD:  TabCount := 3;
  GT_PROP: TabCount := 4;
  GT_DUCT: TabCount := 3;
 Else TabCount := 2;
 End;
End;

Function TabName(K, T: Integer): String;
Begin
 TabName := '';
 Case T Of
  0: TabName := 'G'#130'n';
  1: TabName := 'Pos';
  2: Case K Of
      GT_WING: TabName := 'Plan';
      GT_PROP: TabName := 'Pale';
     Else TabName := 'Forme';
     End;
  3: If K = GT_PROP Then TabName := 'Prof' Else TabName := 'Sect';
  4: TabName := 'Prof';
 End;
End;

{ Nombre de groupes (sections) pour l'onglet Sect }
Function GrpCount(Var G: TGeom): Integer;
Begin
 Case G.Kind Of
  GT_WING: GrpCount := Round(G.NSect);
  GT_FUSE: GrpCount := Round(G.NStat);
 Else GrpCount := 0;
 End;
End;

Procedure BuildVisible;
Var I: Integer;
Begin
 VisN := 0;
 For I := 0 To ParN - 1 Do
  If (Par[I].Tab = CurTab) And ((Par[I].Grp = 0) Or (Par[I].Grp = CurGrp)) Then Begin
   VisIdx[VisN] := I;
   Inc(VisN);
  End;
End;

Procedure RefreshParams;
Begin
 If (Sel < 0) Or (Sel >= GeomCount) Then Begin
  ParN := 0; VisN := 0; Exit;
 End;
 ParAll := False;
 BuildParams(Geoms^[Sel]);
 If CurTab >= TabCount(Geoms^[Sel].Kind) Then CurTab := 0;
 If (CurTab = 3) And (GrpCount(Geoms^[Sel]) > 0) Then Begin
  If CurGrp < 1 Then CurGrp := 1;
  If CurGrp > GrpCount(Geoms^[Sel]) Then CurGrp := GrpCount(Geoms^[Sel]);
 End;
 BuildVisible;
 If ParSel >= VisN Then ParSel := VisN - 1;
 If ParSel < 0 Then ParSel := 0;
End;

Procedure SelectGeom(Idx: Integer);
Begin
 If Idx <> Sel Then Begin
  Sel := Idx;
  CurTab := 0;
  CurGrp := 1;
  ParSel := 0;
 End;
 If Sel >= 0 Then Begin
  If Sel < BrowTop Then BrowTop := Sel;
  If Sel >= BrowTop + BROW_ROWS Then BrowTop := Sel - BROW_ROWS + 1;
 End;
 RefreshParams;
End;

{ Reaction apres modification d'un parametre }
Procedure ParamChanged(Var G: TGeom; Const Key: String; OldV: Real);
Var N, O, S: Integer;
Begin
 If Key = 'NSECT' Then Begin
  N := Round(G.NSect);
  O := Round(OldV);
  For S := O + 1 To N Do Begin
   G.SSpan[S] := G.SSpan[O] * 0.6;
   G.STip[S] := G.STip[O] * 0.7;
   G.SSweep[S] := G.SSweep[O];
   G.SDih[S] := G.SDih[O];
   G.STwist[S] := G.STwist[O];
   G.SThick[S] := G.SThick[O];
   G.SCamb[S] := G.SCamb[O];
  End;
 End
 Else If Key = 'NSTAT' Then Begin
  N := Round(G.NStat);
  O := Round(OldV);
  If N <> O Then ResampleStations(G, O, N);
 End
 Else If Copy(Key, 1, 3) = 'POS' Then Begin
  S := Ord(Key[4]) - Ord('0');
  If (S > 1) And (S < Round(G.NStat)) Then Begin
   If G.StPos[S] < StPosOf(G, Round(G.NStat), S - 1) + 0.01 Then
    G.StPos[S] := StPosOf(G, Round(G.NStat), S - 1) + 0.01;
   If G.StPos[S] > StPosOf(G, Round(G.NStat), S + 1) - 0.01 Then
    G.StPos[S] := StPosOf(G, Round(G.NStat), S + 1) - 0.01;
  End;
 End
 Else If Key = 'PARENT' Then Begin
  If Round(G.Parent) > GeomCount Then G.Parent := 0;
 End
 Else If Key = 'AFSRC' Then Begin
  S := Round(G.AFSrc);
  If (S >= 1) And (S <= MAX_AF) Then
   If AFLib^[S].Used Then G.Thick := AFLib^[S].Thick * 100
   Else G.AFSrc := 0
  Else G.AFSrc := 0;
 End
 ;
End;

Procedure PushUndo;
Begin
 Move(Geoms^, UndoBuf^, SizeOf(TGeomArr));
 UndoCount := GeomCount;
 UndoSel := Sel;
 UndoValid := True;
 Modified := True;
End;

{ Modifie le parametre d'indice Idx (dans Par[]) }
Procedure SetParam(Idx: Integer; V: Real);
Var OldV: Real;
Begin
 If (Idx < 0) Or (Idx >= ParN) Then Exit;
 OldV := Par[Idx].P^;
 If V < Par[Idx].Mn Then V := Par[Idx].Mn;
 If V > Par[Idx].Mx Then V := Par[Idx].Mx;
 If (Par[Idx].Kind = PK_INT) Or (Par[Idx].Kind = PK_ENUM) Or
    (Par[Idx].Kind = PK_BOOL) Then V := Round(V);
 If V = OldV Then Exit;
 Par[Idx].P^ := V;
 ParamChanged(Geoms^[Sel], Par[Idx].Key, OldV);
 MeshDirty := True;
 Modified := True;
 RefreshParams;
End;

{ --------------------------------------------------------------------- }
{ Transformations                                                        }
{ --------------------------------------------------------------------- }

Procedure MatMul(Var A, B, C: TMat);
Var I, J, K: Integer; T: TMat; S: Real;
Begin
 For I := 0 To 2 Do
  For J := 0 To 2 Do Begin
   S := 0;
   For K := 0 To 2 Do S := S + A[I, K] * B[K, J];
   T[I, J] := S;
  End;
 C := T;
End;

Procedure LocalRot(Var G: TGeom; Var R: TMat);
Var
 Rx, Ry, Rz, T : TMat;
 A, B, C : Real;
 I, J : Integer;
Begin
 A := G.RX * DEG; B := G.RY * DEG; C := G.RZ * DEG;
 For I := 0 To 2 Do For J := 0 To 2 Do Begin
  Rx[I, J] := 0; Ry[I, J] := 0; Rz[I, J] := 0;
 End;
 Rx[0, 0] := 1; Rx[1, 1] := Cos(A); Rx[1, 2] := -Sin(A);
 Rx[2, 1] := Sin(A); Rx[2, 2] := Cos(A);
 Ry[1, 1] := 1; Ry[0, 0] := Cos(B); Ry[0, 2] := Sin(B);
 Ry[2, 0] := -Sin(B); Ry[2, 2] := Cos(B);
 Rz[2, 2] := 1; Rz[0, 0] := Cos(C); Rz[0, 1] := -Sin(C);
 Rz[1, 0] := Sin(C); Rz[1, 1] := Cos(C);
 MatMul(Rz, Ry, T);
 MatMul(T, Rx, R);
End;

Procedure ComputeXforms;
Var
 Done : Array[0..MAX_GEOM-1] Of Boolean;
 G, Pass, P, I : Integer;
 R : TMat;
 Prog : Boolean;
Begin
 For G := 0 To GeomCount - 1 Do Done[G] := False;
 For Pass := 1 To MAX_GEOM + 1 Do Begin
  Prog := False;
  For G := 0 To GeomCount - 1 Do If Not Done[G] Then Begin
   P := Round(Geoms^[G].Parent) - 1;
   If (P < 0) Or (P >= GeomCount) Or (P = G) Then Begin
    LocalRot(Geoms^[G], GR[G]);
    GT[G, 0] := Geoms^[G].X; GT[G, 1] := Geoms^[G].Y; GT[G, 2] := Geoms^[G].Z;
    Done[G] := True; Prog := True;
   End
   Else If Done[P] Then Begin
    LocalRot(Geoms^[G], R);
    MatMul(GR[P], R, GR[G]);
    For I := 0 To 2 Do
     GT[G, I] := GR[P][I, 0] * Geoms^[G].X + GR[P][I, 1] * Geoms^[G].Y
               + GR[P][I, 2] * Geoms^[G].Z + GT[P, I];
    Done[G] := True; Prog := True;
   End;
  End;
  If Not Prog Then Break;
 End;
 { cycles : traiter comme sans parent }
 For G := 0 To GeomCount - 1 Do If Not Done[G] Then Begin
  LocalRot(Geoms^[G], GR[G]);
  GT[G, 0] := Geoms^[G].X; GT[G, 1] := Geoms^[G].Y; GT[G, 2] := Geoms^[G].Z;
 End;
End;

Procedure ToWorld(G: Integer; Mirror: Boolean; Var X, Y, Z: Real);
Var WX, WY, WZ: Real;
Begin
 WX := GR[G][0, 0] * X + GR[G][0, 1] * Y + GR[G][0, 2] * Z + GT[G, 0];
 WY := GR[G][1, 0] * X + GR[G][1, 1] * Y + GR[G][1, 2] * Z + GT[G, 1];
 WZ := GR[G][2, 0] * X + GR[G][2, 1] * Y + GR[G][2, 2] * Z + GT[G, 2];
 If Mirror Then WY := -WY;
 X := WX; Y := WY; Z := WZ;
End;

{ --------------------------------------------------------------------- }
{ Resolution du maillage                                                 }
{ --------------------------------------------------------------------- }

Function ResWingSub: Integer;
Begin
 Case EffRes Of 0: ResWingSub := 3; 1: ResWingSub := 5; Else ResWingSub := 8; End;
End;

Function ResWingNV: Integer;
Begin
 Case EffRes Of 0: ResWingNV := 16; 1: ResWingNV := 24; Else ResWingNV := 36; End;
End;

Function ResRevNU: Integer;
Begin
 Case EffRes Of 0: ResRevNU := 16; 1: ResRevNU := 26; Else ResRevNU := 40; End;
End;

Function ResRevNV: Integer;
Begin
 Case EffRes Of 0: ResRevNV := 12; 1: ResRevNV := 20; Else ResRevNV := 28; End;
End;

Function ResBladeNU: Integer;
Begin
 Case EffRes Of 0: ResBladeNU := 6; 1: ResBladeNU := 9; Else ResBladeNU := 14; End;
End;

Function ResSmallNU: Integer;
Begin
 Case EffRes Of 0: ResSmallNU := 8; 1: ResSmallNU := 12; Else ResSmallNU := 16; End;
End;

Function ResDuctNU: Integer;
Begin
 Case EffRes Of 0: ResDuctNU := 16; 1: ResDuctNU := 24; Else ResDuctNU := 36; End;
End;

{ --------------------------------------------------------------------- }
{ Parties d'une geometrie                                                }
{ --------------------------------------------------------------------- }

Function HasSpinner(Var G: TGeom): Boolean;
Begin
 HasSpinner := (G.HubD > 0.01) And (G.SpinL > 0.01);
End;

Function BasePartCount(Var G: TGeom): Integer;
Begin
 Case G.Kind Of
  GT_WING, GT_FUSE, GT_POD: BasePartCount := 1;
  GT_DUCT: BasePartCount := 1;
  GT_PROP: Begin
   BasePartCount := Round(G.NBlade);
   If HasSpinner(G) Then BasePartCount := Round(G.NBlade) + 1;
  End;
 Else BasePartCount := 0;
 End;
End;

Function PartCount(Var G: TGeom): Integer;
Begin
 If G.Sym > 0.5 Then PartCount := BasePartCount(G) * 2
 Else PartCount := BasePartCount(G);
End;

Procedure PartDims(Var G: TGeom; BP: Integer; Var NU, NVv: Integer;
                   Var Caps: Boolean);
Begin
 Caps := True;
 Case G.Kind Of
  GT_WING: Begin
   NU := Round(G.NSect) * ResWingSub + 1; NVv := ResWingNV;
  End;
  GT_FUSE, GT_POD: Begin
   NU := ResRevNU; NVv := ResRevNV;
  End;
  GT_PROP: Begin
   If BP < Round(G.NBlade) Then Begin
    NU := ResBladeNU; NVv := ResWingNV Div 2 + 4;
   End
   Else Begin NU := ResSmallNU; NVv := ResRevNV; End;
  End;
  GT_DUCT: Begin
   NU := ResDuctNU + 1; NVv := ResWingNV; Caps := False;
  End;
 Else Begin NU := 0; NVv := 0; End;
 End;
 If NVv Mod 2 = 1 Then Inc(NVv);
 If NVv > MAX_RNV Then NVv := MAX_RNV;
End;

{ Section d'indice I d'une partie : remplit la variable Ring }
Procedure PrepRing(Var G: TGeom; BP, I, NU: Integer);
Var
 S, Q, K, NS, NSb, NB : Integer;
 X0, Y0, Z0, C0, C1, Tw0, Th0, Cm0, T, Sp : Real;
 Rr, R0, Rho, Sh, Rh : Real;
 W, H, Z, E, Tt : Real;
Begin
 Ring.C := 0; Ring.X0 := 0; Ring.Y0 := 0; Ring.Z0 := 0; Ring.Tw := 0;
 Ring.Th := 0; Ring.Cm := 0; Ring.A := 0; Ring.B := 0; Ring.D := 0;
 Ring.E := 0; Ring.F := 0;
 Case G.Kind Of
  GT_WING: Begin
   NS := Round(G.NSect);
   NSb := ResWingSub;
   If I >= NS * NSb Then Begin S := NS; K := NSb; End
   Else Begin S := I Div NSb + 1; K := I Mod NSb; End;
   X0 := 0; Y0 := 0; Z0 := 0; C0 := G.RootChord;
   Tw0 := G.Incid; Th0 := G.Thick; Cm0 := G.Camber;
   For Q := 1 To S - 1 Do Begin
    Sp := G.SSpan[Q];
    X0 := X0 + Sp * Tan(G.SSweep[Q] * DEG) + G.SweepLoc * (C0 - G.STip[Q]);
    Y0 := Y0 + Sp;
    Z0 := Z0 + Sp * Tan(G.SDih[Q] * DEG);
    C0 := G.STip[Q];
    Tw0 := G.Incid + G.STwist[Q];
    Th0 := G.SThick[Q];
    Cm0 := G.SCamb[Q];
   End;
   T := K / NSb;
   Sp := G.SSpan[S];
   C1 := G.STip[S];
   Ring.C := C0 + (C1 - C0) * T;
   Ring.X0 := X0 + T * Sp * Tan(G.SSweep[S] * DEG) + G.SweepLoc * (C0 - Ring.C);
   Ring.Y0 := Y0 + T * Sp;
   Ring.Z0 := Z0 + T * Sp * Tan(G.SDih[S] * DEG);
   Ring.Tw := (Tw0 + (G.Incid + G.STwist[S] - Tw0) * T) * DEG;
   Ring.Th := (Th0 + (G.SThick[S] - Th0) * T) / 100.0;
   Ring.Cm := (Cm0 + (G.SCamb[S] - Cm0) * T) / 100.0;
  End;
  GT_FUSE: Begin
   Tt := (1 - Cos(3.14159265358979 * I / (NU - 1))) / 2;
   StationEval(G, Round(G.NStat), Tt, W, H, Z, E);
   Ring.A := W / 2; Ring.D := H / 2; Ring.B := G.Len * Tt;
   Ring.F := Z; Ring.E := E;
  End;
  GT_POD: Begin
   Tt := (1 - Cos(3.14159265358979 * I / (NU - 1))) / 2;
   Rr := G.Diam / 2;
   Sp := Tt * G.Len;
   W := MinR(G.NoseF, 0.95);
   H := MinR(G.TailF, 1.0 - W);
   If H < 0.02 Then H := 0.02;
   E := W * G.Len;           { longueur du nez }
   Z := H * G.Len;           { longueur de la queue }
   If Sp < E Then Rr := Rr * Sqrt(MaxR(0, 1 - Sqr2(1 - Sp / E)))
   Else If Sp > G.Len - Z Then Begin
    T := (Sp - (G.Len - Z)) / Z;
    Rr := Rr * (G.TailR + (1 - G.TailR) * Sqrt(MaxR(0, 1 - T * T)));
   End;
   Ring.A := Rr; Ring.B := Sp;
  End;
  GT_PROP: Begin
   NB := Round(G.NBlade);
   If BP < NB Then Begin
    Rr := G.Diam / 2;
    R0 := MaxR(G.HubD / 2 * 0.9, 0.04 * Rr);
    Rho := I / (NU - 1);
    Ring.Y0 := R0 + (Rr - R0) * Rho;
    Sh := Sqrt(MaxR(0, 1 - Sqr2((Rho - 0.45) / 0.55)));
    Ring.C := G.ChordMax * MaxR(0.05, Sh);
    Ring.Tw := ArcTan(G.Pitch / (PI2 * Ring.Y0));
    Ring.Th := (G.ThkRoot + (G.ThkTip - G.ThkRoot) * Rho) / 100.0;
    Ring.Cm := G.Camber / 100.0;
    Ring.A := BP * PI2 / NB;
   End
   Else Begin
    Rh := G.HubD / 2;
    Tt := (1 - Cos(3.14159265358979 * I / (NU - 1))) / 2;
    Ring.A := Rh * Sqrt(MaxR(0, 1 - Sqr2(1 - Tt)));
    Ring.B := -G.SpinL * (1 - Tt);
   End;
  End;
  GT_DUCT: Begin
   Tt := PI2 * I / (NU - 1);
   Ring.A := Cos(Tt); Ring.B := Sin(Tt);
  End;
 End;
End;

{ Point J (0..NV-1) de la section courante, en coordonnees locales }
Procedure RingPoint(Var G: TGeom; BP, J, NVv: Integer; Var X, Y, Z: Real);
Var
 Beta, Xa, Xo, Za, Px, Pz, Cb, Sb, Ph, Cc, Sc, U, V, Zt, Xax : Real;
 Upper : Boolean;
 Af : Integer;
Begin
 X := 0; Y := 0; Z := 0;
 Case G.Kind Of
  GT_WING, GT_PROP, GT_DUCT: Begin
   If (G.Kind = GT_PROP) And (BP >= Round(G.NBlade)) Then Begin
    Beta := PI2 * J / NVv;
    X := Ring.B; Y := Ring.A * Cos(Beta); Z := Ring.A * Sin(Beta);
    Exit;
   End;
   Beta := PI2 * J / NVv;
   Xa := (1 + Cos(Beta)) / 2;
   Upper := J <= NVv Div 2;
   If G.Kind = GT_DUCT Then
    NacaPoint(G.Thick / 100.0, G.Camber / 100.0, G.CamPos, Xa, Upper, Xo, Za)
   Else Begin
    Af := Round(G.AFSrc);
    If (G.Kind = GT_WING) And (Af >= 1) And (Af <= MAX_AF) And
       AFLib^[Af].Used And (AFLib^[Af].Thick > 0.001) Then Begin
     Xo := Xa;
     AFPoint(Af, Xa, Upper, Za);
     Za := Za * Ring.Th / AFLib^[Af].Thick;
    End
    Else
     NacaPoint(Ring.Th, Ring.Cm, G.CamPos, Xa, Upper, Xo, Za);
   End;
   If G.Kind = GT_WING Then Begin
    Px := (Xo - 0.25) * Ring.C; Pz := Za * Ring.C;
    Cb := Cos(Ring.Tw); Sb := Sin(Ring.Tw);
    X := Ring.X0 + 0.25 * Ring.C + Px * Cb + Pz * Sb;
    Y := Ring.Y0;
    Z := Ring.Z0 - Px * Sb + Pz * Cb;
   End
   Else If G.Kind = GT_PROP Then Begin
    U := (Xo - 0.25) * Ring.C; V := Za * Ring.C;
    Cb := Cos(Ring.Tw); Sb := Sin(Ring.Tw);
    Zt := U * Cb + V * Sb;
    Xax := -U * Sb + V * Cb;
    Ph := Ring.A; Cc := Cos(Ph); Sc := Sin(Ph);
    X := Xax;
    Y := Ring.Y0 * Cc - Zt * Sc;
    Z := Ring.Y0 * Sc + Zt * Cc;
   End
   Else Begin
    X := Xo * G.Len;
    U := G.Diam / 2 + Za * G.Len;
    Y := U * Ring.A; Z := U * Ring.B;
   End;
  End;
  GT_FUSE: Begin
   Beta := PI2 * J / NVv;
   Cc := Cos(Beta); Sc := Sin(Beta);
   X := Ring.B;
   If Ring.E < 1.2 Then Ring.E := 1.2;
   Y := Ring.A * Sgn(Cc) * Pow(Abs(Cc), 2 / Ring.E);
   Z := Ring.F + Ring.D * Sgn(Sc) * Pow(Abs(Sc), 2 / Ring.E);
  End;
  GT_POD: Begin
   Beta := PI2 * J / NVv;
   X := Ring.B; Y := Ring.A * Cos(Beta); Z := Ring.A * Sin(Beta);
  End;
 End;
End;

{ --------------------------------------------------------------------- }
{ Construction du maillage                                               }
{ --------------------------------------------------------------------- }

Procedure CountMesh(Var Vn, Qn: Integer);
Var G, P, NU, NVv: Integer; Caps: Boolean;
Begin
 Vn := 0; Qn := 0;
 For G := 0 To GeomCount - 1 Do
  If Geoms^[G].Used And Geoms^[G].Visible Then
   For P := 0 To PartCount(Geoms^[G]) - 1 Do Begin
    PartDims(Geoms^[G], P Mod BasePartCount(Geoms^[G]), NU, NVv, Caps);
    Vn := Vn + NU * NVv;
    Qn := Qn + (NU - 1) * NVv;
    If Caps Then Begin Vn := Vn + 2; Qn := Qn + 2 * NVv; End;
   End;
End;

Procedure AddQuad(A, B, C, D: Integer; G, F: Integer);
Var
 Ax, Ay, Az, Bx, By, Bz, Nx, Ny, Nz, L : Real;
Begin
 If NQ >= MAX_QUAD Then Begin MeshOver := True; Exit; End;
 MQ^[NQ].A := A; MQ^[NQ].B := B; MQ^[NQ].C := C; MQ^[NQ].D := D;
 MQ^[NQ].G := G; MQ^[NQ].F := F;
 Ax := (MV^[C].X - MV^[A].X) / 1000.0;
 Ay := (MV^[C].Y - MV^[A].Y) / 1000.0;
 Az := (MV^[C].Z - MV^[A].Z) / 1000.0;
 Bx := (MV^[D].X - MV^[B].X) / 1000.0;
 By := (MV^[D].Y - MV^[B].Y) / 1000.0;
 Bz := (MV^[D].Z - MV^[B].Z) / 1000.0;
 Nx := Ay * Bz - Az * By;
 Ny := Az * Bx - Ax * Bz;
 Nz := Ax * By - Ay * Bx;
 L := Sqrt(Nx * Nx + Ny * Ny + Nz * Nz);
 If L < 1E-9 Then Begin
  MQ^[NQ].NX := 0; MQ^[NQ].NY := 0; MQ^[NQ].NZ := 127;
 End
 Else Begin
  MQ^[NQ].NX := Round(Nx / L * 127);
  MQ^[NQ].NY := Round(Ny / L * 127);
  MQ^[NQ].NZ := Round(Nz / L * 127);
 End;
 Inc(NQ);
End;

Procedure AddPartMesh(GI, P: Integer);
Var
 BP, NBase, NU, NVv, I, J, Base, J1, CV, K : Integer;
 Caps, Mir : Boolean;
 X, Y, Z, Sx, Sy, Sz : Real;
 Fl : Integer;
Begin
 NBase := BasePartCount(Geoms^[GI]);
 If NBase = 0 Then Exit;
 BP := P Mod NBase;
 Mir := P >= NBase;
 PartDims(Geoms^[GI], BP, NU, NVv, Caps);
 If (NV + NU * NVv + 2 > MAX_VERT) Or (NQ + (NU - 1) * NVv + 2 * NVv > MAX_QUAD) Then Begin
  MeshOver := True; Exit;
 End;
 Base := NV;
 For I := 0 To NU - 1 Do Begin
  PrepRing(Geoms^[GI], BP, I, NU);
  For J := 0 To NVv - 1 Do Begin
   RingPoint(Geoms^[GI], BP, J, NVv, X, Y, Z);
   ToWorld(GI, Mir, X, Y, Z);
   MV^[NV].X := ToMM(X); MV^[NV].Y := ToMM(Y); MV^[NV].Z := ToMM(Z);
   Inc(NV);
  End;
 End;
 For I := 0 To NU - 2 Do Begin
  If I = NU - 2 Then Fl := 1 Else Fl := 0;
  For J := 0 To NVv - 1 Do Begin
   J1 := (J + 1) Mod NVv;
   AddQuad(Base + I * NVv + J, Base + I * NVv + J1,
           Base + (I + 1) * NVv + J1, Base + (I + 1) * NVv + J, GI, Fl);
  End;
 End;
 If Caps Then
  For K := 0 To 1 Do Begin
   If K = 0 Then I := 0 Else I := NU - 1;
   Sx := 0; Sy := 0; Sz := 0;
   For J := 0 To NVv - 1 Do Begin
    Sx := Sx + MV^[Base + I * NVv + J].X;
    Sy := Sy + MV^[Base + I * NVv + J].Y;
    Sz := Sz + MV^[Base + I * NVv + J].Z;
   End;
   CV := NV;
   MV^[NV].X := Round(Sx / NVv); MV^[NV].Y := Round(Sy / NVv);
   MV^[NV].Z := Round(Sz / NVv);
   Inc(NV);
   For J := 0 To NVv - 1 Do Begin
    J1 := (J + 1) Mod NVv;
    AddQuad(CV, Base + I * NVv + J, Base + I * NVv + J1, CV, GI, 2);
   End;
  End;
End;

Procedure BuildMesh;
Var
 G, P, I, Vn, Qn : Integer;
 First : Boolean;
 X, Y, Z : Real;
Begin
 ComputeXforms;
 EffRes := Res;
 CountMesh(Vn, Qn);
 While ((Vn > MAX_VERT - 4) Or (Qn > MAX_QUAD - 4)) And (EffRes > 0) Do Begin
  Dec(EffRes);
  CountMesh(Vn, Qn);
 End;
 NV := 0; NQ := 0; MeshOver := False;
 For G := 0 To GeomCount - 1 Do
  If Geoms^[G].Used And Geoms^[G].Visible Then
   For P := 0 To PartCount(Geoms^[G]) - 1 Do
    AddPartMesh(G, P);
 First := True;
 BMinX := 0; BMaxX := 1; BMinY := 0; BMaxY := 1; BMinZ := 0; BMaxZ := 1;
 For I := 0 To NV - 1 Do Begin
  X := MV^[I].X / 1000.0; Y := MV^[I].Y / 1000.0; Z := MV^[I].Z / 1000.0;
  If First Then Begin
   BMinX := X; BMaxX := X; BMinY := Y; BMaxY := Y; BMinZ := Z; BMaxZ := Z;
   First := False;
  End
  Else Begin
   If X < BMinX Then BMinX := X; If X > BMaxX Then BMaxX := X;
   If Y < BMinY Then BMinY := Y; If Y > BMaxY Then BMaxY := Y;
   If Z < BMinZ Then BMinZ := Z; If Z > BMaxZ Then BMaxZ := Z;
  End;
 End;
 MeshDirty := False;
End;

{ --------------------------------------------------------------------- }
{ Camera et projection                                                   }
{ --------------------------------------------------------------------- }

Procedure ComputeView;
Var Sa, Ca, Se, Ce, L: Real;
Begin
 Sa := Sin(CamAz * DEG); Ca := Cos(CamAz * DEG);
 Se := Sin(CamEl * DEG); Ce := Cos(CamEl * DEG);
 VR[0] := -Sa; VR[1] := Ca; VR[2] := 0;
 VU[0] := -Ca * Se; VU[1] := -Sa * Se; VU[2] := Ce;
 VF[0] := -Ce * Ca; VF[1] := -Ce * Sa; VF[2] := -Se;
 { lumiere : en haut a gauche, vers la camera }
 LightX := -0.35 * VR[0] + 0.55 * VU[0] - 0.75 * VF[0];
 LightY := -0.35 * VR[1] + 0.55 * VU[1] - 0.75 * VF[1];
 LightZ := -0.35 * VR[2] + 0.55 * VU[2] - 0.75 * VF[2];
 L := Sqrt(LightX * LightX + LightY * LightY + LightZ * LightZ);
 LightX := LightX / L; LightY := LightY / L; LightZ := LightZ / L;
End;

Procedure ProjPt(X, Y, Z: Real; Var Sx, Sy: Integer; Var D: Real);
Var Px, Py, Pz: Real;
Begin
 Px := X - PivX; Py := Y - PivY; Pz := Z - PivZ;
 Sx := ToInt((VX2 - VX1) / 2 + CamPX + (VR[0] * Px + VR[1] * Py + VR[2] * Pz) * CamZoom);
 Sy := ToInt((VY2 - VY1) / 2 + CamPY - (VU[0] * Px + VU[1] * Py + VU[2] * Pz) * CamZoom);
 D := VF[0] * Px + VF[1] * Py + VF[2] * Pz;
End;

Procedure ProjectAll;
Var
 I : Integer;
 Px, Py, Pz, Cx, Cy : Real;
Begin
 Cx := (VX2 - VX1) / 2 + CamPX;
 Cy := (VY2 - VY1) / 2 + CamPY;
 For I := 0 To NV - 1 Do Begin
  Px := MV^[I].X / 1000.0 - PivX;
  Py := MV^[I].Y / 1000.0 - PivY;
  Pz := MV^[I].Z / 1000.0 - PivZ;
  PSX^[I] := ToInt(Cx + (VR[0] * Px + VR[1] * Py + VR[2] * Pz) * CamZoom);
  PSY^[I] := ToInt(Cy - (VU[0] * Px + VU[1] * Py + VU[2] * Pz) * CamZoom);
  PSZ^[I] := Round((VF[0] * Px + VF[1] * Py + VF[2] * Pz) * 1000.0);
 End;
End;

Procedure FitView;
Var Dx, Dy, Dz, M, Z1, Z2: Real;
Begin
 If NV = 0 Then Begin
  PivX := 0; PivY := 0; PivZ := 0; CamZoom := 40; CamPX := 0; CamPY := 0;
  Exit;
 End;
 PivX := (BMinX + BMaxX) / 2; PivY := (BMinY + BMaxY) / 2;
 PivZ := (BMinZ + BMaxZ) / 2;
 Dx := BMaxX - BMinX; Dy := BMaxY - BMinY; Dz := BMaxZ - BMinZ;
 M := Sqrt(Dx * Dx + Dy * Dy + Dz * Dz);
 If M < 0.1 Then M := 0.1;
 Z1 := (VX2 - VX1) * 0.9 / M;
 Z2 := (VY2 - VY1) * 0.9 / M;
 CamZoom := MinR(Z1, Z2);
 CamPX := 0; CamPY := 0;
End;

Procedure SetView(Az, El: Real; Const Nm: String);
Begin
 CamAz := Az; CamEl := El; ViewName := Nm;
 ComputeView;
 NeedView := True;
End;

{ --------------------------------------------------------------------- }
{ Codes d'action (identifiants des articles de menu de PM)              }
{ --------------------------------------------------------------------- }

Const
 ACT_NONE     = 0;
 ACT_NEW      = 1;
 ACT_OPEN     = 2;
 ACT_SAVE     = 3;
 ACT_SAVEAS   = 4;
 ACT_EX1      = 5;
 ACT_EX2      = 6;
 ACT_IMPORT   = 7;
 ACT_EXSTL    = 8;
 ACT_EXOBJ    = 9;
 ACT_EXCSV    = 10;
 ACT_QUIT     = 11;
 ACT_UNDO     = 20;
 ACT_DUP      = 21;
 ACT_DEL      = 22;
 ACT_RENAME   = 23;
 ACT_SYM      = 24;
 ACT_VISIBLE  = 25;
 ACT_HIDEALL  = 26;
 ACT_SHOWALL  = 27;
 ACT_ADD      = 40;      { + type de geometrie }
 ACT_WIRE     = 60;
 ACT_HIDDEN   = 61;
 ACT_SHADED   = 62;
 ACT_AXES     = 63;
 ACT_GRID     = 64;
 ACT_MESH     = 65;      { finesse suivante (touche M, barre d'outils) }
 ACT_MESH0    = 66;      { finesse choisie dans le menu Vue }
 ACT_MESH1    = 67;
 ACT_MESH2    = 68;
 ACT_VTOP     = 70;
 ACT_VBOTTOM  = 71;
 ACT_VFRONT   = 72;
 ACT_VBACK    = 73;
 ACT_VLEFT    = 74;
 ACT_VRIGHT   = 75;
 ACT_VISO     = 76;
 ACT_FIT      = 77;
 ACT_ZOOMIN   = 78;
 ACT_ZOOMOUT  = 79;
 ACT_COMPGEOM = 80;
 ACT_MASS     = 81;
 ACT_DRAG     = 82;
 ACT_AERO     = 83;
 ACT_ATMOS    = 84;
 ACT_PLAN     = 85;
 ACT_REPORT   = 86;
 ACT_KEYS     = 90;
 ACT_ABOUT    = 91;

 TB_COUNT     = 14;

Var
 TbCap  : Array[0..TB_COUNT-1] Of String[8];
 TbAct  : Array[0..TB_COUNT-1] Of Integer;
 TbX1, TbX2 : Array[0..TB_COUNT-1] Of Integer;

{ --------------------------------------------------------------------- }
{ Image en memoire (zone client) : primitives de dessin                 }
{ --------------------------------------------------------------------- }
{ Une couche reduite de l'unite Graph : couleur courante (SetColor),    }
{ remplissage (SetFillStyle, trames de l'ombrage), origine et           }
{ decoupage (SetViewPort), traits de Bresenham decoupes au prealable    }
{ (les sommets projetes peuvent etre tres loin de la vue), polygones    }
{ remplis par lignes. Les textes ne sont pas dessines dans l'image : ils }
{ sont notes (TxAdd) puis ecrits par WinDrawText, avec la police 8 x 16 }
{ de PM, apres la recopie de l'image.                                   }

Procedure InitBmi;
Const
 Pal : Array[0..15] Of LongInt = (
  $000000, $0000AA, $00AA00, $00AAAA, $AA0000, $AA00AA, $AA5500, $AAAAAA,
  $555555, $5555FF, $55FF55, $55FFFF, $FF5555, $FF55FF, $FFFF55, $FFFFFF);
Var I, A : LongInt;
Begin
 FillChar(Bmi, SizeOf(Bmi), 0);
 WrL(LongInt(@Bmi), 16);
 WrL(LongInt(@Bmi) + 4, CLW);
 WrL(LongInt(@Bmi) + 8, CLH);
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

{ couleur du VGA -> couleur de PM (CLR_*) pour WinDrawText }
Function PmClr(C : LongInt) : LongInt;
Const
 T : Array[0..15] Of LongInt = (-1, 9, 12, 13, 10, 11, 14, 15, 8, 1, 4, 5, 2, 3, 6, -2);
Begin
 PmClr := T[C And 15];
End;

Procedure SetClip(X1, Y1, X2, Y2 : LongInt);
Begin
 If X1 < 0 Then X1 := 0;
 If Y1 < 0 Then Y1 := 0;
 If X2 > CLW - 1 Then X2 := CLW - 1;
 If Y2 > CLH - 1 Then Y2 := CLH - 1;
 CX1 := X1; CY1 := Y1; CX2 := X2; CY2 := Y2;
End;

{ comme SetViewPort du BGI : origine et decoupage }
Procedure SetViewPort(X1, Y1, X2, Y2 : LongInt; Clip : Boolean);
Begin
 OX := X1; OY := Y1;
 SetClip(X1, Y1, X2, Y2);
End;

Procedure FullView;
Begin
 SetViewPort(0, 0, CLW - 1, CLH - 1, True);
End;

Procedure Pix(X, Y, C : LongInt);
Begin
 If (X >= CX1) And (Y >= CY1) And (X <= CX2) And (Y <= CY2) Then
  Fb[(CLH - 1 - Y) * CLW + X] := C;
End;

Procedure HSpan(X1, X2, Y, C : LongInt);
Var A, X : LongInt;
Begin
 If (Y < CY1) Or (Y > CY2) Then Exit;
 If X1 < CX1 Then X1 := CX1;
 If X2 > CX2 Then X2 := CX2;
 If X2 < X1 Then Exit;
 A := (CLH - 1 - Y) * CLW;
 For X := X1 To X2 Do Fb[A + X] := C;
End;

{ trait de Bresenham en coordonnees absolues, decoupe au rectangle de
  decoupage (Cohen-Sutherland en reels : pas de debordement) }
Procedure FLine(X1, Y1, X2, Y2, C : LongInt);
Var
 Ax, Ay, Bx, By, T : Real;
 Ca, Cb, Co, N, Dx, Dy, Sx, Sy, E, E2, Px, Py, Qx, Qy : LongInt;
 Function Code(X, Y : Real) : LongInt;
 Var K : LongInt;
 Begin
  K := 0;
  If X < CX1 Then K := 1 Else If X > CX2 Then K := 2;
  If Y < CY1 Then K := K Or 4 Else If Y > CY2 Then K := K Or 8;
  Code := K;
 End;
Begin
 Ax := X1; Ay := Y1; Bx := X2; By := Y2;
 Ca := Code(Ax, Ay); Cb := Code(Bx, By);
 N := 0;
 While (Ca Or Cb) <> 0 Do
 Begin
  If (Ca And Cb) <> 0 Then Exit;
  Inc(N);
  If N > 8 Then Exit;
  If Ca <> 0 Then Co := Ca Else Co := Cb;
  If (Co And 1) <> 0 Then Begin
   T := (CX1 - Ax) / (Bx - Ax); Px := CX1; T := Ay + (By - Ay) * T;
   If (Co = Ca) Then Begin Ax := Px; Ay := T; End Else Begin Bx := Px; By := T; End;
  End
  Else If (Co And 2) <> 0 Then Begin
   T := (CX2 - Ax) / (Bx - Ax); Px := CX2; T := Ay + (By - Ay) * T;
   If (Co = Ca) Then Begin Ax := Px; Ay := T; End Else Begin Bx := Px; By := T; End;
  End
  Else If (Co And 4) <> 0 Then Begin
   T := (CY1 - Ay) / (By - Ay); Py := CY1; T := Ax + (Bx - Ax) * T;
   If (Co = Ca) Then Begin Ay := Py; Ax := T; End Else Begin By := Py; Bx := T; End;
  End
  Else Begin
   T := (CY2 - Ay) / (By - Ay); Py := CY2; T := Ax + (Bx - Ax) * T;
   If (Co = Ca) Then Begin Ay := Py; Ax := T; End Else Begin By := Py; Bx := T; End;
  End;
  If Co = Ca Then Ca := Code(Ax, Ay) Else Cb := Code(Bx, By);
 End;
 Px := Round(Ax); Py := Round(Ay); Qx := Round(Bx); Qy := Round(By);
 Dx := Abs(Qx - Px); Dy := -Abs(Qy - Py);
 If Px < Qx Then Sx := 1 Else Sx := -1;
 If Py < Qy Then Sy := 1 Else Sy := -1;
 E := Dx + Dy; N := 0;
 While True Do
 Begin
  Pix(Px, Py, C);
  If (Px = Qx) And (Py = Qy) Then Exit;
  Inc(N);
  If N > 4000 Then Exit;
  E2 := 2 * E;
  If E2 >= Dy Then Begin E := E + Dy; Px := Px + Sx; End;
  If E2 <= Dx Then Begin E := E + Dx; Py := Py + Sy; End;
 End;
End;

Procedure FBar(X1, Y1, X2, Y2, C : LongInt);
Var Y : LongInt;
Begin
 For Y := X1 * 0 + Y1 To Y2 Do HSpan(X1, X2, Y, C);
End;

{ relief d'OS/2 : clair en haut et a gauche, sombre en bas et a droite
  (Inset : l'inverse) }
Procedure FBevel(X1, Y1, X2, Y2 : LongInt; Inset : Boolean);
Var Lt, Dk : LongInt;
Begin
 If Inset Then Begin Lt := DarkGray; Dk := White; End
 Else Begin Lt := White; Dk := DarkGray; End;
 HSpan(X1, X2, Y1, Lt);
 FLine(X1, Y1, X1, Y2, Lt);
 HSpan(X1, X2, Y2, Dk);
 FLine(X2, Y1, X2, Y2, Dk);
End;

Procedure FCircle(Cx, Cy, R, C : LongInt);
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

{ --- textes poses sur l'image --- }

Procedure TxClear(Rg : LongInt);
Var I, J : LongInt;
Begin
 J := 0;
 For I := 0 To TxN - 1 Do
  If TxRg[I] <> Rg Then
  Begin
   TxX[J] := TxX[I]; TxY[J] := TxY[I]; TxFg[J] := TxFg[I];
   TxBg[J] := TxBg[I]; TxRg[J] := TxRg[I]; TxS[J] := TxS[I];
   Inc(J);
  End;
 TxN := J;
End;

{ texte de la region Rg, coin haut gauche (X, Y) de l'image ; une ligne
  de 16 points ; ecrit seulement s'il tient dans le decoupage courant }
Procedure TxAdd(Rg, X, Y : LongInt; S : String; Fg, Bg : LongInt);
Begin
 If (S = '') Or (TxN > 199) Then Exit;
 If (X < CX1) Or (Y < CY1) Or (Y + 15 > CY2) Then Exit;
 While (Length(S) > 0) And (X + Length(S) * 8 - 1 > CX2) Do Delete(S, Length(S), 1);
 If S = '' Then Exit;
 TxX[TxN] := X; TxY[TxN] := Y; TxS[TxN] := Copy(S, 1, 64);
 TxFg[TxN] := Fg; TxBg[TxN] := Bg; TxRg[TxN] := Rg;
 Inc(TxN);
End;

Procedure TxDraw(Hps, Mask : LongInt);
Var I : LongInt; Rc : Array[0..3] Of LongInt;
Begin
 For I := 0 To TxN - 1 Do
  If (TxRg[I] And Mask) <> 0 Then
  Begin
   PutZ(LongInt(@TxtBuf), TxS[I]);
   Rc[0] := TxX[I]; Rc[1] := CLH - TxY[I] - 16;
   Rc[2] := TxX[I] + Length(TxS[I]) * 8; Rc[3] := CLH - TxY[I];
   Dummy := WinDrawText(Hps, Length(TxS[I]), LongInt(@TxtBuf), LongInt(@Rc),
                        PmClr(TxFg[I]), PmClr(TxBg[I]), 0);
  End;
End;

{ --- couche Graph (coordonnees relatives a l'origine OX, OY) --- }

Procedure SetColor(C : LongInt);
Begin
 GColor := C And 15;
End;

Procedure Line(X1, Y1, X2, Y2 : LongInt);
Begin
 FLine(X1 + OX, Y1 + OY, X2 + OX, Y2 + OY, GColor);
End;

Procedure PutPixel(X, Y, C : LongInt);
Begin
 Pix(X + OX, Y + OY, C);
End;

Procedure Circle(X, Y, R : LongInt);
Begin
 FCircle(X + OX, Y + OY, R, GColor);
End;

{ texte de la version DOS (police 8 x 8 en Y) : la ligne de 16 points de
  PM est centree sur la ligne de 8 points, fond noir (vue 3D) }
Procedure OutTextXY(X, Y : LongInt; S : String);
Begin
 TxAdd(GTxtRg, X + OX, Y + OY - 4, S, GColor, Black);
End;

Procedure SetFillSolid(C : LongInt);
Begin
 GFillCol := C And 15; GFillDens := 0;
End;

{ point d'un remplissage : trame 8 x 8 alignee sur l'image (comme le BGI) ;
  Dens 1 = 75 %, 2 = 50 %, 3 = 25 % de la couleur, le reste en noir }
Function FillPixel(X, Y : LongInt) : LongInt;
Var B : LongInt;
Begin
 If GFillDens = 0 Then Begin FillPixel := GFillCol; Exit; End;
 Case GFillDens Of
  1 : If Odd(Y And 7) Then B := $BB Else B := $EE;
  2 : If Odd(Y And 7) Then B := $55 Else B := $AA;
 Else
  If Odd(Y And 7) Then B := $22 Else B := $88;
 End;
 { lignes 1..8 du motif : Odd(I) pour I = (Y Mod 8) + 1 }
 If (B And ($80 Shr (X And 7))) <> 0 Then FillPixel := GFillCol
 Else FillPixel := Black;
End;

Procedure FillSpan(X1, X2, Y : LongInt);
Var A, X : LongInt;
Begin
 If (Y < CY1) Or (Y > CY2) Then Exit;
 If X1 < CX1 Then X1 := CX1;
 If X2 > CX2 Then X2 := CX2;
 If X2 < X1 Then Exit;
 A := (CLH - 1 - Y) * CLW;
 If GFillDens = 0 Then
  For X := X1 To X2 Do Fb[A + X] := GFillCol
 Else
  For X := X1 To X2 Do Fb[A + X] := FillPixel(X, Y);
End;

Var
 Poly : Array[0..4] Of PointType;

{ FillPoly du BGI pour N sommets (N <= 4) : interieur rempli (regle
  pair-impair, par lignes), contour dans la couleur courante }
Procedure FillPoly(N : LongInt; Var P : Array Of PointType);
Var
 Y, Y1, Y2, I, J, K, Cnt : LongInt;
 Xa, Ya, Xb, Yb, T : Real;
 Xs : Array[0..7] Of Real;
Begin
 Y1 := P[0].Y; Y2 := P[0].Y;
 For I := 1 To N - 1 Do
 Begin
  If P[I].Y < Y1 Then Y1 := P[I].Y;
  If P[I].Y > Y2 Then Y2 := P[I].Y;
 End;
 Y1 := Y1 + OY; Y2 := Y2 + OY;
 If Y1 < CY1 Then Y1 := CY1;
 If Y2 > CY2 Then Y2 := CY2;
 For Y := Y1 To Y2 Do
 Begin
  Cnt := 0;
  For I := 0 To N - 1 Do
  Begin
   J := I + 1;
   If J >= N Then J := 0;
   Ya := P[I].Y + OY; Yb := P[J].Y + OY;
   If ((Ya <= Y) And (Yb > Y)) Or ((Yb <= Y) And (Ya > Y)) Then
   Begin
    Xa := P[I].X + OX; Xb := P[J].X + OX;
    Xs[Cnt] := Xa + (Y - Ya) * (Xb - Xa) / (Yb - Ya);
    Inc(Cnt);
   End;
  End;
  For I := 1 To Cnt - 1 Do
  Begin
   T := Xs[I]; K := I - 1;
   While (K >= 0) And (Xs[K] > T) Do
   Begin
    Xs[K + 1] := Xs[K];
    Dec(K);
   End;
   Xs[K + 1] := T;
  End;
  I := 0;
  While I + 1 < Cnt Do
  Begin
   If (Xs[I] < 32000.0) And (Xs[I + 1] > -32000.0) Then
   Begin
    If Xs[I] < -32000.0 Then Xs[I] := -32000.0;
    If Xs[I + 1] > 32000.0 Then Xs[I + 1] := 32000.0;
    FillSpan(Round(Xs[I]), Round(Xs[I + 1]), Y);
   End;
   I := I + 2;
  End;
 End;
 For I := 0 To N - 1 Do
 Begin
  J := I + 1;
  If J >= N Then J := 0;
  FLine(P[I].X + OX, P[I].Y + OY, P[J].X + OX, P[J].Y + OY, GColor);
 End;
End;

