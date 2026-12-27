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
 BROW_Y         = 48;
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
 RG_POLAR       = 16;            { textes de la boite des polaires }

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
 TFbArr = Array[0..CLW * CLH - 1] Of Byte;
 PFbArr = ^TFbArr;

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
 FbP : PFbArr;                  { image ou l'on dessine }
 FbW, FbH : LongInt;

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
   For P := 0 To PartCount(Geoms^[G]) - 1 Do Begin
    AddPartMesh(G, P);
    Yield;
   End;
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

{ en-tete BITMAPINFO2 (8 bits par point) et palette du VGA a l'adresse A }
Procedure MakeBmi(A, W, H : LongInt);
Const
 Pal : Array[0..15] Of LongInt = (
  $000000, $0000AA, $00AA00, $00AAAA, $AA0000, $AA00AA, $AA5500, $AAAAAA,
  $555555, $5555FF, $55FF55, $55FFFF, $FF5555, $FF55FF, $FFFF55, $FFFFFF);
Var I, B : LongInt;
Begin
 For I := 0 To 16 + 16 * 4 - 1 Do WrB(A + I, 0);
 WrL(A, 16);
 WrL(A + 4, W);
 WrL(A + 8, H);
 WrW(A + 12, 1);
 WrW(A + 14, 8);
 For I := 0 To 15 Do
 Begin
  B := A + 16 + I * 4;
  WrB(B, Pal[I] And 255);
  WrB(B + 1, (Pal[I] Shr 8) And 255);
  WrB(B + 2, (Pal[I] Shr 16) And 255);
 End;
End;

Procedure InitBmi;
Begin
 FillChar(Bmi, SizeOf(Bmi), 0);
 MakeBmi(LongInt(@Bmi), CLW, CLH);
End;

{ couleur du VGA -> couleur de PM (CLR_*) pour WinDrawText }
Function PmClr(C : LongInt) : LongInt;
Const
 T : Array[0..15] Of LongInt = (-1, 9, 12, 13, 10, 11, 14, 15, 8, 1, 4, 5, 2, 3, 6, -2);
Begin
 PmClr := T[C And 15];
End;

{ image de destination : celle de la fenetre principale (Fb) ou celle
  de la boite des polaires (Fb2), de meme format (lignes de bas en haut) }
Procedure SelectFb(P : Pointer; W, H : LongInt);
Begin
 FbP := P; FbW := W; FbH := H;
End;

Procedure SetClip(X1, Y1, X2, Y2 : LongInt);
Begin
 If X1 < 0 Then X1 := 0;
 If Y1 < 0 Then Y1 := 0;
 If X2 > FbW - 1 Then X2 := FbW - 1;
 If Y2 > FbH - 1 Then Y2 := FbH - 1;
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
 SetViewPort(0, 0, FbW - 1, FbH - 1, True);
End;

Procedure Pix(X, Y, C : LongInt);
Begin
 If (X >= CX1) And (Y >= CY1) And (X <= CX2) And (Y <= CY2) Then
  FbP^[(FbH - 1 - Y) * FbW + X] := C;
End;

Procedure HSpan(X1, X2, Y, C : LongInt);
Var A, X : LongInt;
Begin
 If (Y < CY1) Or (Y > CY2) Then Exit;
 If X1 < CX1 Then X1 := CX1;
 If X2 > CX2 Then X2 := CX2;
 If X2 < X1 Then Exit;
 A := (FbH - 1 - Y) * FbW;
 For X := X1 To X2 Do FbP^[A + X] := C;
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

{ ecrire les textes des regions Mask ; Hh : hauteur de la zone client
  (le haut de l'image est en haut de la zone client) }
Procedure TxDraw(Hps, Mask, Hh : LongInt);
Var I : LongInt; Rc : Array[0..3] Of LongInt;
Begin
 For I := 0 To TxN - 1 Do
  If (TxRg[I] And Mask) <> 0 Then
  Begin
   PutZ(LongInt(@TxtBuf), TxS[I]);
   Rc[0] := TxX[I]; Rc[1] := Hh - TxY[I] - 16;
   Rc[2] := TxX[I] + Length(TxS[I]) * 8; Rc[3] := Hh - TxY[I];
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
 A := (FbH - 1 - Y) * FbW;
 If GFillDens = 0 Then
  For X := X1 To X2 Do FbP^[A + X] := GFillCol
 Else
  For X := X1 To X2 Do FbP^[A + X] := FillPixel(X, Y);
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

{ --------------------------------------------------------------------- }
{ Partage du temps avec le bureau                                       }
{ --------------------------------------------------------------------- }
{ PM ne preempte pas les programmes : les longs calculs (maillage fin,  }
{ integration, rapports, lecture et ecriture de fichiers) appellent     }
{ Yield, qui distribue les messages en attente toutes les 50 ms environ }
{ et laisse travailler les autres programmes (DosSleep). Pendant ce     }
{ temps Busy est mis : les commandes, les touches et les clics recus    }
{ sont ignores (l'etat des boutons de la souris est garde) et une       }
{ demande de fermeture est notee pour la fin du calcul.                 }

Procedure Yield;
Var T : LongInt;
Begin
 If (OsClient = 0) Or (OsHab = 0) Then Exit;
 T := KTicks;
 If (T - YieldT < 50) And (T >= YieldT) Then Exit;
 Inc(Busy);
 While WinPeekMsg(OsHab, LongInt(@Qmsg), 0, 0, 0, PM_REMOVE) <> 0 Do
 Begin
  If Qmsg[1] = WM_QUIT Then QuitReq := 1
  Else Dummy := WinDispatchMsg(OsHab, LongInt(@Qmsg));
 End;
 Dec(Busy);
 Dummy := DosSleep(1);
 YieldT := KTicks;
End;

{ --------------------------------------------------------------------- }
{ Primitives d'interface                                                }
{ --------------------------------------------------------------------- }

Function GeomColor(K: Integer): Word;
Begin
 Case K Of
  GT_WING  : GeomColor := LightCyan;
  GT_FUSE  : GeomColor := LightGray;
  GT_POD   : GeomColor := LightGreen;
  GT_PROP  : GeomColor := LightMagenta;
  GT_DUCT  : GeomColor := LightRed;
 Else GeomColor := White;
 End;
End;

Procedure DrawBevel(X1, Y1, X2, Y2: Integer; Inset: Boolean);
Begin
 FBevel(X1, Y1, X2, Y2, Inset);
End;

{ bouton d'OS/2 : fond gris, relief, texte noir centre (8 x 16) }
Procedure DrawButton(X1, Y1, X2, Y2: Integer; Const Cap: String; Down: Boolean);
Var TX, TY : LongInt;
Begin
 FBar(X1, Y1, X2, Y2, LightGray);
 FBevel(X1, Y1, X2, Y2, Down);
 If Down Then FBevel(X1 + 1, Y1 + 1, X2 - 1, Y2 - 1, True);
 TX := X1 + (X2 - X1 + 1 - 8 * Length(Cap)) Div 2 + Ord(Down);
 TY := Y1 + (Y2 - Y1 + 1 - 16) Div 2 + Ord(Down);
 If TY < Y1 Then TY := Y1;
 TxAdd(GTxtRg, TX, TY, Cap, Black, LightGray);
End;

Procedure DrawCheck(X, Y: Integer);
Begin
 FLine(X, Y + 3, X + 2, Y + 5, Black);
 FLine(X + 2, Y + 5, X + 7, Y, Black);
 FLine(X, Y + 4, X + 2, Y + 6, Black);
 FLine(X + 2, Y + 6, X + 7, Y + 1, Black);
End;

{ --------------------------------------------------------------------- }
{ Barre de menus d'OS/2                                                 }
{ --------------------------------------------------------------------- }
{ Les menus de la version DOS (dessines par le programme) deviennent    }
{ la barre de menus de PM : gabarit construit en memoire puis           }
{ WinCreateMenu ; les identifiants des articles sont les codes ACT_ ;   }
{ coches et articles grises par MM_SETITEMATTR a l'ouverture d'un menu. }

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

Var MnSep : LongInt;

Procedure MnItem(Style, Attr, Id : LongInt; S : String);
Var K : LongInt;
Begin
 MnW(Style); MnW(Attr); MnW(Id);
 If (Style And MIS_SEPARATOR) = 0 Then
 Begin
  For K := 1 To Length(S) Do MnB(Ord(S[K]));
  MnB(0);
 End;
End;

Procedure MI(Act : LongInt; S : String);
Begin
 MnItem(MIS_TEXT, 0, Act, S);
End;

Procedure MSep;
Begin
 Inc(MnSep);
 MnItem(MIS_SEPARATOR, 0, 800 + MnSep, '');
End;

{ menu Geometrie (aussi menu surgissant du bouton Ajout) }
Procedure GeomItems;
Begin
 MI(ACT_ADD + GT_WING, '~Aile');
 MI(ACT_ADD + GT_FUSE, '~Fuselage');
 MI(ACT_ADD + GT_POD, '~Pod / nacelle');
 MI(ACT_ADD + GT_PROP, '~H'#130'lice');
 MI(ACT_ADD + GT_DUCT, '~Conduit (duct)');
 MI(ACT_ADD + GT_BLANK, '~Vide (blank)');
End;

Procedure InitMenus;
Var H0, H1 : LongInt;
Begin
 MenuLen := 0; MnSep := 0;
 H0 := MnOpen;
 MnItem(MIS_TEXT Or MIS_SUBMENU, 0, 901, '~Fichier');
 H1 := MnOpen;
 MI(ACT_NEW, '~Nouveau'#9'Ctrl+N');
 MI(ACT_OPEN, '~Ouvrir...'#9'Ctrl+O');
 MI(ACT_SAVE, '~Enregistrer'#9'Ctrl+S');
 MI(ACT_SAVEAS, 'Enregistrer ~sous...');
 MSep;
 MI(ACT_EX1, 'Exemple : avion ~l'#130'ger');
 MI(ACT_EX2, 'Exemple : avion de li~gne');
 MSep;
 MI(ACT_IMPORT, '~Importer un profil .PRO...');
 MI(ACT_EXSTL, 'Exporter S~TL...');
 MI(ACT_EXOBJ, 'Exporter O~BJ...');
 MI(ACT_EXCSV, 'Exporter d'#130'g'#130'n'#130'r'#130' ~CSV...');
 MSep;
 MI(ACT_QUIT, '~Quitter'#9'Alt+F4');
 MnClose(H1, 14);
 MnItem(MIS_TEXT Or MIS_SUBMENU, 0, 902, #144'~dition');
 H1 := MnOpen;
 MI(ACT_UNDO, '~Annuler'#9'Ctrl+Z');
 MSep;
 MI(ACT_DUP, '~Dupliquer'#9'Ctrl+D');
 MI(ACT_DEL, '~Supprimer'#9'Suppr');
 MI(ACT_RENAME, '~Renommer...'#9'F2');
 MSep;
 MI(ACT_SYM, 'S~ym'#130'trie (plan XZ)'#9'S');
 MI(ACT_VISIBLE, '~Visible'#9'V');
 MI(ACT_HIDEALL, '~Masquer tout');
 MI(ACT_SHOWALL, 'Affic~her tout');
 MnClose(H1, 10);
 MnItem(MIS_TEXT Or MIS_SUBMENU, 0, 903, '~G'#130'om'#130'trie');
 H1 := MnOpen;
 GeomItems;
 MnClose(H1, 6);
 MnItem(MIS_TEXT Or MIS_SUBMENU, 0, 904, '~Vue');
 H1 := MnOpen;
 MI(ACT_WIRE, '~Fil de fer'#9'W');
 MI(ACT_HIDDEN, '~Lignes cach'#130'es'#9'H');
 MI(ACT_SHADED, '~Ombr'#130'e'#9'D');
 MSep;
 MI(ACT_AXES, '~Axes'#9'A');
 MI(ACT_GRID, '~Grille'#9'G');
 MSep;
 MI(ACT_MESH0, 'Maillage gro~ssier');
 MI(ACT_MESH1, 'Maillage ~normal');
 MI(ACT_MESH2, 'Maillage f~in');
 MSep;
 MI(ACT_VTOP, '~Dessus'#9'1');
 MI(ACT_VBOTTOM, 'D~essous'#9'2');
 MI(ACT_VFRONT, 'Fa~ce'#9'3');
 MI(ACT_VBACK, 'A~rri'#138're'#9'4');
 MI(ACT_VLEFT, 'Ga~uche'#9'5');
 MI(ACT_VRIGHT, 'Droi~te'#9'6');
 MI(ACT_VISO, 'Isom'#130'tri~que'#9'7');
 MSep;
 MI(ACT_FIT, 'A~juster'#9'Orig.');
 MI(ACT_ZOOMIN, '~Zoom avant'#9'+');
 MI(ACT_ZOOMOUT, 'Zoo~m arri'#138're'#9'-');
 MnClose(H1, 22);
 MnItem(MIS_TEXT Or MIS_SUBMENU, 0, 905, '~Analyse');
 H1 := MnOpen;
 MI(ACT_COMPGEOM, '~G'#130'om'#130'trie calcul'#130'e');
 MI(ACT_MASS, '~Masse et centrage');
 MI(ACT_DRAG, '~Tra'#140'n'#130'e parasite');
 MI(ACT_AERO, '~A'#130'rodynamique');
 MI(ACT_PLAN, '~Planforme des ailes');
 MSep;
 MI(ACT_ATMOS, '~Conditions de vol...');
 MI(ACT_REPORT, '~Rapport complet .TXT...');
 MnClose(H1, 8);
 MnItem(MIS_TEXT Or MIS_SUBMENU, 0, 906, 'A~ide');
 H1 := MnOpen;
 MI(ACT_KEYS, '~Touches...'#9'F1');
 MI(ACT_ABOUT, '~A propos d''OpenVSP...');
 MnClose(H1, 2);
 MnClose(H0, 6);
 OsMenu := WinCreateMenu(OsFrame, LongInt(@MenuT));
 { menu surgissant du bouton Ajout du panneau }
 MenuLen := 0;
 H0 := MnOpen;
 GeomItems;
 MnClose(H0, 6);
 OsPopup := MenuLen;
End;

Procedure MnAttr(Id, Attr : LongInt; On : Boolean);
Var V : LongInt;
Begin
 If OsMenu = 0 Then Exit;
 If On Then V := Attr Else V := 0;
 Dummy := WinSendMsg(OsMenu, MM_SETITEMATTR, Id Or $10000, Attr Or (V Shl 16));
End;

Procedure SetItem(Act: Integer; Chk, En: Boolean);
Begin
 MnAttr(Act, MIA_CHECKED, Chk);
 MnAttr(Act, MIA_DISABLED, Not En);
End;

Procedure UpdateMenuStates;
Var K: Integer; Has: Boolean;
Begin
 Has := (Sel >= 0) And (Sel < GeomCount);
 SetItem(ACT_WIRE, RenderMode = RM_WIRE, True);
 SetItem(ACT_HIDDEN, RenderMode = RM_HIDDEN, True);
 SetItem(ACT_SHADED, RenderMode = RM_SHADED, True);
 SetItem(ACT_AXES, ShowAxes, True);
 SetItem(ACT_GRID, ShowGrid, True);
 SetItem(ACT_UNDO, False, UndoValid);
 SetItem(ACT_DUP, False, Has);
 SetItem(ACT_DEL, False, Has);
 SetItem(ACT_RENAME, False, Has);
 If Has Then SetItem(ACT_SYM, Geoms^[Sel].Sym > 0.5, True)
 Else SetItem(ACT_SYM, False, False);
 If Has Then SetItem(ACT_VISIBLE, Geoms^[Sel].Visible, True)
 Else SetItem(ACT_VISIBLE, False, False);
 SetItem(ACT_IMPORT, False, True);
 SetItem(ACT_MESH0, Res = 0, True);
 SetItem(ACT_MESH1, Res = 1, True);
 SetItem(ACT_MESH2, Res = 2, True);
 For K := 0 To 5 Do
  SetItem(ACT_ADD + K, False, GeomCount < MAX_GEOM);
End;

{ --------------------------------------------------------------------- }
{ Barre d'outils                                                        }
{ --------------------------------------------------------------------- }

Procedure InitToolbar;
Var I, X: Integer;
 Procedure T(N: Integer; Const C: String; A: Integer);
 Begin TbCap[N] := C; TbAct[N] := A; End;
Begin
 T(0, 'Haut', ACT_VTOP);   T(1, 'Face', ACT_VFRONT);
 T(2, 'C'#147't'#130, ACT_VLEFT);  T(3, 'Iso', ACT_VISO);
 T(4, 'Ajust', ACT_FIT);   T(5, 'Fil', ACT_WIRE);
 T(6, 'Cache', ACT_HIDDEN); T(7, 'Ombre', ACT_SHADED);
 T(8, 'Axes', ACT_AXES);  T(9, 'Grille', ACT_GRID);
 T(10, '+', ACT_ZOOMIN); T(11, '-', ACT_ZOOMOUT);
 T(12, 'Annul', ACT_UNDO); T(13, 'Maill', ACT_MESH);
 X := 4;
 For I := 0 To TB_COUNT - 1 Do Begin
  If (I = 5) Or (I = 8) Or (I = 10) Or (I = 12) Then X := X + 6;
  TbX1[I] := X;
  TbX2[I] := X + 8 * Length(TbCap[I]) + 8;
  X := TbX2[I] + 2;
 End;
End;

Function ToolOn(Act: Integer): Boolean;
Begin
 Case Act Of
  ACT_WIRE:   ToolOn := RenderMode = RM_WIRE;
  ACT_HIDDEN: ToolOn := RenderMode = RM_HIDDEN;
  ACT_SHADED: ToolOn := RenderMode = RM_SHADED;
  ACT_AXES:   ToolOn := ShowAxes;
  ACT_GRID:   ToolOn := ShowGrid;
 Else ToolOn := False;
 End;
End;

Procedure DrawToolbar;
Var I: Integer;
Begin
 FullView;
 TxClear(RG_TOOL); GTxtRg := RG_TOOL;
 FBar(0, 0, CLW - 1, TB_H - 1, LightGray);
 HSpan(0, CLW - 1, 0, White);
 HSpan(0, CLW - 1, TB_H - 1, DarkGray);
 For I := 0 To TB_COUNT - 1 Do
  DrawButton(TbX1[I], 3, TbX2[I], TB_H - 4, TbCap[I], ToolOn(TbAct[I]));
End;

Function ToolbarHit(Mx, My: Integer): Integer;
Var I: Integer;
Begin
 ToolbarHit := -1;
 If (My < 3) Or (My > TB_H - 4) Then Exit;
 For I := 0 To TB_COUNT - 1 Do
  If (Mx >= TbX1[I]) And (Mx <= TbX2[I]) Then ToolbarHit := I;
End;

{ --------------------------------------------------------------------- }
{ Panneau gauche : navigateur et parametres                             }
{ --------------------------------------------------------------------- }

Function RowOffset: Integer;
Begin
 RowOffset := 0;
 If (Sel >= 0) And (Sel < GeomCount) Then
  If (CurTab = 3) And (GrpCount(Geoms^[Sel]) > 0) Then RowOffset := 1;
End;

Function ParamText(I: Integer): String;
Var V: Real; K: Integer;
Begin
 V := Par[I].P^;
 Case Par[I].Kind Of
  PK_BOOL: If V > 0.5 Then ParamText := 'Oui' Else ParamText := 'Non';
  PK_INT:  ParamText := IntToStr(Round(V));
  PK_ENUM: Begin
   K := Round(V);
   If (K >= 1) And (K <= MAX_AF) And AFLib^[K].Used Then
    ParamText := Copy(AFLib^[K].Name, 1, 7)
   Else ParamText := 'NACA';
  End;
 Else ParamText := RealToStr(V, Par[I].Dec);
 End;
End;

Procedure SliderBounds(Var SX1, SX2: Integer);
Begin
 SX1 := SL_X1; SX2 := SL_X2;
End;

{ ligne Row du panneau des parametres : haut de la ligne }
Function ParRowY(Row: Integer): Integer;
Begin
 ParRowY := PAR_Y + Row * PAR_RH;
End;

Procedure DrawPanel;
Var
 I, K, Y, X, Row, SX1, SX2, KX, N, Cnt, TW : Integer;
 Fr : Real;
 S : String;
 Fg, Bg : LongInt;
 Foc : Boolean;
Begin
 FullView;
 TxClear(RG_PANEL); GTxtRg := RG_PANEL;
 FBar(0, PANEL_Y, PANEL_W - 1, ST_Y - 1, LightGray);
 FLine(PANEL_W, PANEL_Y, PANEL_W, ST_Y - 1, DarkGray);
 FLine(PANEL_W + 1, PANEL_Y, PANEL_W + 1, ST_Y - 1, LightGray);

 { navigateur }
 TxAdd(RG_PANEL, 6, HDR_Y, 'G'#130'om'#130'tries', Black, LightGray);
 DrawButton(PANEL_W - 44, PANEL_Y + 1, PANEL_W - 25, PANEL_Y + 18, '^', False);
 DrawButton(PANEL_W - 22, PANEL_Y + 1, PANEL_W - 3, PANEL_Y + 18, 'v', False);
 FBar(3, BROW_Y - 1, PANEL_W - 4, BROW_Y + BROW_ROWS * BROW_RH, White);
 DrawBevel(2, BROW_Y - 2, PANEL_W - 3, BROW_Y + BROW_ROWS * BROW_RH + 1, True);
 For I := BrowTop To MinI(GeomCount - 1, BrowTop + BROW_ROWS - 1) Do Begin
  Y := BROW_Y + (I - BrowTop) * BROW_RH;
  If I = Sel Then Begin
   FBar(4, Y, PANEL_W - 5, Y + BROW_RH - 1, Blue);
   Fg := White; Bg := Blue;
  End
  Else Begin Fg := Black; Bg := White; End;
  { icone de visibilite (oeil) }
  FBar(6, Y + 4, 14, Y + 11, LightGray);
  If Geoms^[I].Visible Then Begin
   FLine(6, Y + 7, 10, Y + 4, Black); FLine(10, Y + 4, 14, Y + 7, Black);
   FLine(6, Y + 7, 10, Y + 11, Black); FLine(10, Y + 11, 14, Y + 7, Black);
   Pix(10, Y + 7, Black);
  End;
  TxAdd(RG_PANEL, 19, Y, Copy(Geoms^[I].Name, 1, 13), Fg, Bg);
  If I <> Sel Then Fg := DarkGray;
  S := KindLabel(Geoms^[I].Kind);
  TxAdd(RG_PANEL, PANEL_W - 8 - 8 * Length(S) - 4, Y, S, Fg, Bg);
 End;

 { boutons }
 DrawButton(4, BTN_Y, 56, BTN_Y + BTN_H - 1, 'Ajout', False);
 DrawButton(58, BTN_Y, 108, BTN_Y + BTN_H - 1, 'Copie', False);
 DrawButton(110, BTN_Y, 160, BTN_Y + BTN_H - 1, 'Suppr', False);
 DrawButton(162, BTN_Y, 212, BTN_Y + BTN_H - 1, 'Nom', False);

 If (Sel < 0) Or (Sel >= GeomCount) Then Begin
  TxAdd(RG_PANEL, 10, PAR_Y + 4, 'Aucune g'#130'om'#130'trie.', DarkGray, LightGray);
  TxAdd(RG_PANEL, 10, PAR_Y + 24, 'Menu G'#130'om'#130'trie ou', DarkGray, LightGray);
  TxAdd(RG_PANEL, 10, PAR_Y + 40, 'Fichier > Exemples', DarkGray, LightGray);
  Exit;
 End;

 { onglets }
 N := TabCount(Geoms^[Sel].Kind);
 X := 3;
 For I := 0 To N - 1 Do Begin
  TW := 8 * Length(TabName(Geoms^[Sel].Kind, I)) + 10;
  If I = CurTab Then Begin
   FBar(X, TAB_Y, X + TW, TAB_Y + TAB_H - 1, White);
   DrawBevel(X, TAB_Y, X + TW, TAB_Y + TAB_H, False);
   TxAdd(RG_PANEL, X + 5, TAB_Y + 2, TabName(Geoms^[Sel].Kind, I), Black, White);
  End
  Else Begin
   FBar(X, TAB_Y + 2, X + TW, TAB_Y + TAB_H - 1, LightGray);
   DrawBevel(X, TAB_Y + 2, X + TW, TAB_Y + TAB_H, False);
   TxAdd(RG_PANEL, X + 5, TAB_Y + 3, TabName(Geoms^[Sel].Kind, I), DarkGray, LightGray);
  End;
  X := X + TW + 2;
 End;
 HSpan(3, PANEL_W - 4, TAB_Y + TAB_H + 1, White);

 { selecteur de section }
 Row := 0;
 If RowOffset = 1 Then Begin
  Cnt := GrpCount(Geoms^[Sel]);
  Y := ParRowY(0);
  For K := 1 To Cnt Do
   DrawButton(4 + (K - 1) * 22, Y, 4 + (K - 1) * 22 + 20, Y + 16, IntToStr(K), K = CurGrp);
  Row := 1;
 End;

 SliderBounds(SX1, SX2);
 For I := 0 To VisN - 1 Do Begin
  If (I + Row) >= PAR_ROWS Then Break;
  K := VisIdx[I];
  Y := ParRowY(I + Row);
  Foc := ParFocus And (I = ParSel);
  If Foc Then Begin
   FBar(3, Y, PANEL_W - 4, Y + 16, Blue);
   Fg := White; Bg := Blue;
  End
  Else Begin Fg := Black; Bg := LightGray; End;
  TxAdd(RG_PANEL, 5, Y + 1, Copy(Par[K].Lbl, 1, 11), Fg, Bg);
  S := ParamText(K);
  If Par[K].Kind = PK_BOOL Then Begin
   { case a cocher }
   FBar(SX1, Y + 3, SX1 + 12, Y + 15, White);
   DrawBevel(SX1, Y + 3, SX1 + 12, Y + 15, True);
   If Par[K].P^ > 0.5 Then DrawCheck(SX1 + 3, Y + 6);
   TxAdd(RG_PANEL, SX1 + 18, Y + 1, S, Fg, Bg);
  End
  Else Begin
   FBar(SX1, Y + 7, SX2, Y + 11, White);
   DrawBevel(SX1, Y + 7, SX2, Y + 11, True);
   If Par[K].Mx > Par[K].Mn Then
    Fr := (Par[K].P^ - Par[K].Mn) / (Par[K].Mx - Par[K].Mn)
   Else Fr := 0;
   If Fr < 0 Then Fr := 0;
   If Fr > 1 Then Fr := 1;
   KX := SX1 + Round(Fr * (SX2 - SX1 - 5));
   FBar(KX, Y + 3, KX + 5, Y + 15, LightGray);
   DrawBevel(KX, Y + 3, KX + 5, Y + 15, False);
   TxAdd(RG_PANEL, SX2 + 5, Y + 1, S, Fg, Bg);
  End;
 End;
End;

Function BrowserHit(Mx, My: Integer): Integer;
Var R: Integer;
Begin
 BrowserHit := -1;
 If (Mx < 3) Or (Mx > PANEL_W - 4) Then Exit;
 If (My < BROW_Y) Or (My >= BROW_Y + BROW_ROWS * BROW_RH) Then Exit;
 R := BrowTop + (My - BROW_Y) Div BROW_RH;
 If R < GeomCount Then BrowserHit := R;
End;

Function TabHit(Mx, My: Integer): Integer;
Var I, X, TW, N: Integer;
Begin
 TabHit := -1;
 If (Sel < 0) Or (Sel >= GeomCount) Then Exit;
 If (My < TAB_Y) Or (My > TAB_Y + TAB_H) Then Exit;
 N := TabCount(Geoms^[Sel].Kind);
 X := 3;
 For I := 0 To N - 1 Do Begin
  TW := 8 * Length(TabName(Geoms^[Sel].Kind, I)) + 10;
  If (Mx >= X) And (Mx <= X + TW) Then Begin TabHit := I; Exit; End;
  X := X + TW + 2;
 End;
End;

{ --------------------------------------------------------------------- }
{ Scene 3D                                                              }
{ --------------------------------------------------------------------- }

{ Rampe d'ombrage (niveau 0 = sombre ... 4 = eclaire). Les tons sombres sont
  trames (75/50/25 %) ; retourne la couleur a utiliser pour le contour. }
Function SetShade(Kind: Integer; Selected: Boolean; Lvl: Integer): Word;
Var
 Br, Dk : Word;
 Dens : Integer;      { Dens : 0 plein, 1 = 75 %, 2 = 50 %, 3 = 25 % }
 Col : Word;
Begin
 If Selected Then Begin Br := Yellow; Dk := Brown; End
 Else Case Kind Of
  GT_WING: Begin Br := LightCyan;    Dk := Cyan; End;
  GT_FUSE: Begin Br := White;        Dk := DarkGray; End;
  GT_POD:  Begin Br := LightGreen;   Dk := Green; End;
  GT_PROP: Begin Br := LightMagenta; Dk := Magenta; End;
  GT_DUCT: Begin Br := LightRed;     Dk := Red; End;
 Else Begin Br := White; Dk := LightGray; End;
 End;
 If (Kind = GT_FUSE) And (Not Selected) Then Begin
  { fuselage : blanc, gris clair, gris fonce plein puis tramage }
  Case Lvl Of
   4: Begin Col := White; Dens := 0; End;
   3: Begin Col := LightGray; Dens := 0; End;
   2: Begin Col := DarkGray; Dens := 0; End;
   1: Begin Col := DarkGray; Dens := 1; End;
  Else Begin Col := DarkGray; Dens := 2; End;
  End;
 End
 Else Case Lvl Of
  4: Begin Col := Br; Dens := 0; End;
  3: Begin Col := Dk; Dens := 0; End;
  2: Begin Col := Dk; Dens := 1; End;
  1: Begin Col := Dk; Dens := 2; End;
 Else Begin Col := Dk; Dens := 3; End;
 End;
 GFillCol := Col; GFillDens := Dens;
 SetShade := Col;
End;

Procedure ShellSortQuads(N: Integer);
Var Gap, I, J: Integer; T: Word; D: LongInt;
Begin
 Gap := N Div 2;
 While Gap > 0 Do Begin
  For I := Gap To N - 1 Do Begin
   T := QOrd^[I]; D := QDep^[T];
   J := I;
   While (J >= Gap) And (QDep^[QOrd^[J - Gap]] < D) Do Begin
    QOrd^[J] := QOrd^[J - Gap];
    J := J - Gap;
   End;
   QOrd^[J] := T;
  End;
  Gap := Gap Div 2;
 End;
End;

Procedure LoadPoly(Q: Integer);
Begin
 Poly[0].X := PSX^[MQ^[Q].A]; Poly[0].Y := PSY^[MQ^[Q].A];
 Poly[1].X := PSX^[MQ^[Q].B]; Poly[1].Y := PSY^[MQ^[Q].B];
 Poly[2].X := PSX^[MQ^[Q].C]; Poly[2].Y := PSY^[MQ^[Q].C];
 Poly[3].X := PSX^[MQ^[Q].D]; Poly[3].Y := PSY^[MQ^[Q].D];
 Poly[4] := Poly[0];
End;

Procedure DrawEdges(Q: Integer; Col: Word);
Var A, B, C, D: Word;
Begin
 A := MQ^[Q].A; B := MQ^[Q].B; C := MQ^[Q].C; D := MQ^[Q].D;
 If MQ^[Q].F = 2 Then Exit;
 SetColor(Col);
 Line(PSX^[A], PSY^[A], PSX^[B], PSY^[B]);
 Line(PSX^[A], PSY^[A], PSX^[D], PSY^[D]);
 If MQ^[Q].F = 1 Then Line(PSX^[C], PSY^[C], PSX^[D], PSY^[D]);
End;

Procedure DrawGridAndAxes;
Var
 Step, Ext, X, Z0, Mx : Real;
 Sx1, Sy1, Sx2, Sy2 : Integer;
 D : Real;
 Cx, Cy : Real;
Begin
 Mx := MaxR(BMaxX - BMinX, BMaxY - BMinY);
 If Mx < 1 Then Mx := 1;
 Step := 0.1;
 While Mx / Step > 12 Do Begin
  If Step < 0.15 Then Step := 0.2
  Else If Step < 0.3 Then Step := 0.5
  Else If Step < 0.7 Then Step := 1
  Else If Step < 1.5 Then Step := 2
  Else If Step < 3 Then Step := 5
  Else Step := Step * 2;
 End;
 If ShowGrid Then Begin
  Ext := Int(Mx * 0.7 / Step + 1) * Step;
  Z0 := BMinZ;
  Cx := Int((BMinX + BMaxX) / 2 / Step) * Step;
  Cy := Int((BMinY + BMaxY) / 2 / Step) * Step;
  SetColor(DarkGray);
  X := -Ext;
  While X <= Ext + 0.001 Do Begin
   ProjPt(Cx + X, Cy - Ext, Z0, Sx1, Sy1, D);
   ProjPt(Cx + X, Cy + Ext, Z0, Sx2, Sy2, D);
   Line(Sx1, Sy1, Sx2, Sy2);
   ProjPt(Cx - Ext, Cy + X, Z0, Sx1, Sy1, D);
   ProjPt(Cx + Ext, Cy + X, Z0, Sx2, Sy2, D);
   Line(Sx1, Sy1, Sx2, Sy2);
   X := X + Step;
  End;
 End;
 If ShowAxes Then Begin
  ProjPt(0, 0, 0, Sx1, Sy1, D);
  ProjPt(Step * 2, 0, 0, Sx2, Sy2, D);
  SetColor(LightRed); Line(Sx1, Sy1, Sx2, Sy2);
  OutTextXY(Sx2 + 3, Sy2 - 3, 'X');
  ProjPt(0, Step * 2, 0, Sx2, Sy2, D);
  SetColor(LightGreen); Line(Sx1, Sy1, Sx2, Sy2);
  OutTextXY(Sx2 + 3, Sy2 - 3, 'Y');
  ProjPt(0, 0, Step * 2, Sx2, Sy2, D);
  SetColor(LightBlue); Line(Sx1, Sy1, Sx2, Sy2);
  OutTextXY(Sx2 + 3, Sy2 - 3, 'Z');
 End;
End;

Procedure DrawTriad;
Var X0, Y0, L: Integer;
Begin
 X0 := 30; Y0 := VY2 - VY1 - 34; L := 20;
 SetColor(LightRed);
 Line(X0, Y0, X0 + Round(VR[0] * L), Y0 - Round(VU[0] * L));
 OutTextXY(X0 + Round(VR[0] * (L + 4)) - 3, Y0 - Round(VU[0] * (L + 4)) - 3, 'X');
 SetColor(LightGreen);
 Line(X0, Y0, X0 + Round(VR[1] * L), Y0 - Round(VU[1] * L));
 OutTextXY(X0 + Round(VR[1] * (L + 4)) - 3, Y0 - Round(VU[1] * (L + 4)) - 3, 'Y');
 SetColor(LightBlue);
 Line(X0, Y0, X0 + Round(VR[2] * L), Y0 - Round(VU[2] * L));
 OutTextXY(X0 + Round(VR[2] * (L + 4)) - 3, Y0 - Round(VU[2] * (L + 4)) - 3, 'Z');
End;

Procedure DrawScene(Fast: Boolean);
Var
 Q, N, Lvl : Integer;
 Mode : Integer;
 Col, OutCol : Word;
 Sh, Nx, Ny, Nz : Real;
 G, LastG : Integer;
 LastLvl : Integer;
Begin
 If MeshDirty Then BuildMesh;
 FullView;
 TxClear(RG_VIEW); GTxtRg := RG_VIEW;
 FBar(PANEL_W + 2, PANEL_Y, CLW - 1, ST_Y - 1, LightGray);
 DrawBevel(VX1 - 1, VY1 - 1, VX2 + 1, VY2 + 1, True);
 SetViewPort(VX1, VY1, VX2, VY2, True);
 FBar(VX1, VY1, VX2, VY2, Black);
 ProjectAll;
 DrawGridAndAxes;
 Mode := RenderMode;
 If Fast Then Mode := RM_WIRE;
 OutCol := White;
 If Mode = RM_WIRE Then Begin
  For Q := 0 To NQ - 1 Do Begin
   G := MQ^[Q].G;
   If (G = Sel) And ShowSel Then DrawEdges(Q, Yellow)
   Else DrawEdges(Q, GeomColor(Geoms^[G].Kind));
  End;
 End
 Else Begin
  For Q := 0 To NQ - 1 Do Begin
   QOrd^[Q] := Q;
   QDep^[Q] := (PSZ^[MQ^[Q].A] + PSZ^[MQ^[Q].B] + PSZ^[MQ^[Q].C]
                + PSZ^[MQ^[Q].D]) Div 4;
  End;
  ShellSortQuads(NQ);
  LastG := -1; LastLvl := -1;
  For N := 0 To NQ - 1 Do Begin
   Q := QOrd^[N];
   G := MQ^[Q].G;
   Col := GeomColor(Geoms^[G].Kind);
   LoadPoly(Q);
   If Mode = RM_HIDDEN Then Begin
    SetFillSolid(Black);
    LastLvl := -1;
    If (G = Sel) And ShowSel Then SetColor(Yellow) Else SetColor(Col);
    FillPoly(4, Poly);
   End
   Else Begin
    Nx := MQ^[Q].NX / 127.0; Ny := MQ^[Q].NY / 127.0; Nz := MQ^[Q].NZ / 127.0;
    Sh := Abs(Nx * LightX + Ny * LightY + Nz * LightZ);
    Sh := 0.1 + 0.9 * Sh;
    Lvl := Trunc(Sh * 5.0);
    If Lvl > 4 Then Lvl := 4;
    If Lvl < 0 Then Lvl := 0;
    If (Lvl <> LastLvl) Or (G <> LastG) Then Begin
     OutCol := SetShade(Geoms^[G].Kind, (G = Sel) And ShowSel, Lvl);
     LastLvl := Lvl; LastG := G;
    End;
    SetColor(OutCol);
    FillPoly(4, Poly);
   End;
  End;
 End;
 { blanks : repere de la geometrie }
 For G := 0 To GeomCount - 1 Do
  If Geoms^[G].Visible And (Geoms^[G].Kind = GT_BLANK) Then Begin
   Sh := 0;
   ProjPt(GT[G, 0], GT[G, 1], GT[G, 2], Lvl, N, Sh);
   If G = Sel Then SetColor(Yellow) Else SetColor(LightGray);
   Line(Lvl - 6, N, Lvl + 6, N);
   Line(Lvl, N - 6, Lvl, N + 6);
   Circle(Lvl, N, 4);
  End;
 DrawTriad;
 TxAdd(RG_VIEW, VX1 + 6, VY1 + 2, 'Vue : ' + ViewName, DarkGray, Black);
 TxAdd(RG_VIEW, VX1 + 6, VY1 + 18, F1(CamZoom) + ' px/m', DarkGray, Black);
 If MeshOver Then
  TxAdd(RG_VIEW, VX1 + 6, VY1 + 34, 'Maillage tronqu'#130, LightRed, Black);
 FullView;
End;

{ Selection par clic dans la vue : retourne l'indice de la geometrie }
Function PickGeom(Mx, My: Integer): Integer;
Var
 Q, Best : Integer;
 X, Y : Integer;
 BestD, D : LongInt;
 Ax, Ay, Bx, By, Cx, Cy, Dx, Dy : LongInt;
 Function Side(X1, Y1, X2, Y2, Px, Py: LongInt): LongInt;
 Begin
  Side := (X2 - X1) * (Py - Y1) - (Y2 - Y1) * (Px - X1);
 End;
 Function InTri(X1, Y1, X2, Y2, X3, Y3: LongInt): Boolean;
 Var S1, S2, S3: LongInt;
 Begin
  S1 := Side(X1, Y1, X2, Y2, X, Y);
  S2 := Side(X2, Y2, X3, Y3, X, Y);
  S3 := Side(X3, Y3, X1, Y1, X, Y);
  InTri := ((S1 >= 0) And (S2 >= 0) And (S3 >= 0)) Or
           ((S1 <= 0) And (S2 <= 0) And (S3 <= 0));
 End;
Begin
 PickGeom := -1;
 If MeshDirty Then BuildMesh;
 ProjectAll;
 X := Mx - VX1; Y := My - VY1;
 Best := -1; BestD := 2000000000;
 For Q := 0 To NQ - 1 Do Begin
  Ax := PSX^[MQ^[Q].A]; Ay := PSY^[MQ^[Q].A];
  Bx := PSX^[MQ^[Q].B]; By := PSY^[MQ^[Q].B];
  Cx := PSX^[MQ^[Q].C]; Cy := PSY^[MQ^[Q].C];
  Dx := PSX^[MQ^[Q].D]; Dy := PSY^[MQ^[Q].D];
  If (X < MinI(MinI(Ax, Bx), MinI(Cx, Dx))) Or (X > MaxI(MaxI(Ax, Bx), MaxI(Cx, Dx))) Or
     (Y < MinI(MinI(Ay, By), MinI(Cy, Dy))) Or (Y > MaxI(MaxI(Ay, By), MaxI(Cy, Dy))) Then Continue;
  If InTri(Ax, Ay, Bx, By, Cx, Cy) Or InTri(Ax, Ay, Cx, Cy, Dx, Dy) Then Begin
   D := (PSZ^[MQ^[Q].A] + PSZ^[MQ^[Q].B] + PSZ^[MQ^[Q].C] + PSZ^[MQ^[Q].D]) Div 4;
   If D < BestD Then Begin BestD := D; Best := MQ^[Q].G; End;
  End;
 End;
 PickGeom := Best;
End;

{ --------------------------------------------------------------------- }
{ Barre d'etat                                                          }
{ --------------------------------------------------------------------- }

Procedure DrawStatusBar;
Var S, S2: String;
Begin
 FullView;
 TxClear(RG_STATUS); GTxtRg := RG_STATUS;
 FBar(0, ST_Y, CLW - 1, CLH - 1, LightGray);
 HSpan(0, CLW - 1, ST_Y, White);
 FBar(3, ST_Y + 3, 454, ST_Y + 19, LightGray);
 DrawBevel(2, ST_Y + 2, 455, ST_Y + 20, True);
 DrawBevel(458, ST_Y + 2, CLW - 3, ST_Y + 20, True);
 If StatusMsg <> '' Then S := StatusMsg
 Else If (Sel >= 0) And (Sel < GeomCount) Then
  S := Geoms^[Sel].Name + ' (' + KindLabel(Geoms^[Sel].Kind) + ')  X=' +
       F2(Geoms^[Sel].X) + ' Y=' + F2(Geoms^[Sel].Y) + ' Z=' + F2(Geoms^[Sel].Z)
 Else S := 'Pr'#136't';
 If Modified Then S := S + ' *';
 TxAdd(RG_STATUS, 6, ST_Y + 3, Copy(S, 1, 56), Black, LightGray);
 S2 := IntToStr(NQ) + ' facettes  Rez:' + IntToStr(EffRes);
 TxAdd(RG_STATUS, CLW - 8 * Length(S2) - 7, ST_Y + 3, S2, DarkGray, LightGray);
End;

{ --------------------------------------------------------------------- }
{ Affichage de l'image dans la fenetre                                  }
{ --------------------------------------------------------------------- }

Var
 ShowRg : LongInt;      { regions dessinees, pas encore montrees }

{ peut-on dessiner hors de WM_PAINT ? PM ne decoupe pas le dessin par
  les fenetres qui recouvrent celle-ci : rien n'est montre quand un menu
  ou une boite est ouvert ou que la fenetre n'est pas active }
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

Procedure Blit(Hps, X1, Y1, X2, Y2 : LongInt);
Var P : Array[0..7] Of LongInt;
Begin
 P[0] := X1; P[1] := CLH - 1 - Y2; P[2] := X2 + 1; P[3] := CLH - Y1;
 P[4] := X1; P[5] := CLH - 1 - Y2; P[6] := X2 + 1; P[7] := CLH - Y1;
 Dummy := GpiDrawBits(Hps, LongInt(@Fb), LongInt(@Bmi), 4, LongInt(@P), $CC, 0);
End;

Procedure BlitRegions(Hps, Rg : LongInt);
Begin
 If Rg = RG_ALL Then Blit(Hps, 0, 0, CLW - 1, CLH - 1)
 Else
 Begin
  If (Rg And RG_TOOL) <> 0 Then Blit(Hps, 0, 0, CLW - 1, TB_H - 1);
  If (Rg And RG_PANEL) <> 0 Then Blit(Hps, 0, PANEL_Y, PANEL_W + 1, ST_Y - 1);
  If (Rg And RG_VIEW) <> 0 Then Blit(Hps, PANEL_W + 2, PANEL_Y, CLW - 1, ST_Y - 1);
  If (Rg And RG_STATUS) <> 0 Then Blit(Hps, 0, ST_Y, CLW - 1, CLH - 1);
 End;
 TxDraw(Hps, Rg, CLH);
End;

{ montrer les regions dessinees (ou les garder pour plus tard) }
Procedure ShowFrame;
Var Hps : LongInt;
Begin
 If ShowRg = 0 Then Exit;
 If Not CanShow Then
 Begin
  Pending := 1;
  Exit;
 End;
 Hps := WinGetPS(OsClient);
 If Hps = 0 Then Exit;
 BlitRegions(Hps, ShowRg);
 ShowRg := 0;
 Pending := 0;
 Dummy := WinReleasePS(Hps);
End;

Procedure SetTitle;
Var S : String;
Begin
 If OsFrame = 0 Then Exit;
 If ModelName <> '' Then S := 'OpenVSP - ' + ModelName
 Else S := 'OpenVSP - (sans nom)';
 If Modified Then S := S + ' *';
 If S = CurTitle Then Exit;
 CurTitle := S;
 Dummy := WinSetWindowText(OsFrame, OsZ(S));
End;

Procedure RedrawAll;
Begin
 If MeshDirty Then BuildMesh;
 DrawToolbar;
 DrawPanel;
 DrawStatusBar;
 DrawScene(False);
 ShowRg := RG_ALL;
 NeedAll := False; NeedView := False; NeedPanel := False;
End;

{ ce qui est marque a refaire (NeedAll, NeedPanel, NeedView) est dessine
  puis montre }
Procedure Refresh;
Begin
 If NeedAll Then RedrawAll
 Else
 Begin
  If NeedPanel Then Begin
   If MeshDirty Then BuildMesh;
   DrawPanel;
   DrawToolbar;
   DrawStatusBar;
   ShowRg := ShowRg Or RG_PANEL Or RG_TOOL Or RG_STATUS;
   NeedPanel := False;
  End;
  If NeedView Then Begin
   DrawScene(DragMode <> 0);
   DrawStatusBar;
   ShowRg := ShowRg Or RG_VIEW Or RG_STATUS;
   NeedView := False;
  End;
 End;
 SetTitle;
 ShowFrame;
End;

{ --------------------------------------------------------------------- }
{ Boites de dialogue d'OS/2                                             }
{ --------------------------------------------------------------------- }
{ Les boites dessinees par la version DOS deviennent des fenetres de PM }
{ (cadre de dialogue gris, controles de PM). Elles sont modales : la    }
{ fenetre principale est desactivee et les messages sont distribues par }
{ une boucle WinGetMsg jusqu'a la fermeture de la boite.                }

Var
 PmLevel : LongInt;
 PmEnd : Array[0..7] Of LongInt;   { 0 : ouverte, 1 : OK, 2 : annulee }
 PmTopFr : LongInt;
 TimerOn : LongInt;

Procedure DlgEnter;
Begin
 Inc(InDlg);
 If (TimerOn <> 0) And (OsClient <> 0) Then
 Begin
  Dummy := WinStopTimer(OsHab, OsClient, 1);
  TimerOn := 0;
 End;
End;

Procedure DlgLeave;
Begin
 If InDlg > 0 Then Dec(InDlg);
 If (InDlg = 0) And (TimerOn = 0) And (OsClient <> 0) Then
 Begin
  Dummy := WinStartTimer(OsHab, OsClient, 1, TIMER_MS);
  TimerOn := 1;
 End;
 Pending := 1;
 { le relachement des boutons a ete recu par la boite : la souris de la
   fenetre principale repart de zero }
 MouseButtons := 0; OldMouseButtons := 0; DragMode := 0;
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

{ largeur du cadre pour une zone client de largeur W }
Function PmFrameW(W : LongInt) : LongInt;
Begin
 PmFrameW := W + 2 * WinQuerySysValue(HWND_DESKTOP, 26);
End;

{ champs de la boite de saisie (lus avant la destruction de la boite) }
Const
 IN_MAX = 5;

Var
 InN, InLv : LongInt;
 InLbl : Array[0..IN_MAX - 1] Of String[70];
 InVal : Array[0..IN_MAX - 1] Of String[80];
 InEf : Array[0..IN_MAX - 1] Of LongInt;
 InClsDone : Boolean;

Function CtlText(H : LongInt) : String;
Var Buf : Array[0..259] Of Byte; N, K : LongInt; S : String;
Begin
 N := WinQueryWindowText(H, 250, LongInt(@Buf));
 S := ''; K := 0;
 While (K < N) And (K < 250) And (Buf[K] <> 0) Do Begin S := S + Chr(Buf[K]); Inc(K); End;
 CtlText := S;
End;

Procedure InReadFields;
Var K : LongInt;
Begin
 For K := 0 To InN - 1 Do InVal[K] := CtlText(InEf[K]);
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
   QuitReq := 1;
  End
  Else Dummy := WinDispatchMsg(OsHab, LongInt(@Qmsg));
 End;
 PmModal := PmEnd[Lv];
 If Lv = InLv Then InReadFields;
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

Function PmButton(Cl, X, Y, W : LongInt; Cap : String; Id : LongInt; Def : Boolean) : LongInt;
Var St : LongInt;
Begin
 St := WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON;
 If Def Then St := St Or BS_DEFAULT;
 PmButton := WinCreateWindow(Cl, WC_BUTTON, OsZ(Cap), St, X, Y, W, 26, Cl, HWND_TOP, Id, 0, 0);
End;

{ --- boites de message (comme ShowMessage et Confirm de la version DOS :
      '|' separe les lignes) --- }

Function BarToNl(S : String) : String;
Var I : LongInt;
Begin
 For I := 1 To Length(S) Do If S[I] = '|' Then S[I] := #10;
 BarToNl := S;
End;

Procedure ShowMessage(Const Title, Msg: String);
Begin
 If TestMode Or (OsClient = 0) Then Begin
  Log('MESSAGE ' + Title + ' : ' + Msg);
  Exit;
 End;
 Dummy := PmBox(Title, BarToNl(Msg), MB_OK Or MB_INFORMATION);
 NeedAll := True;
End;

Function Confirm(Const Title, Msg: String): Boolean;
Begin
 If TestMode Or (OsClient = 0) Then Begin Confirm := True; Exit; End;
 Confirm := PmBox(Title, BarToNl(Msg), MB_YESNO Or MB_ICONQUESTION) = MBID_YES;
 NeedAll := True;
End;

{ --- boite de saisie : 1 a 5 champs (etiquette et zone d'entree) --- }

Function InProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, K : LongInt; Rc : Array[0..3] Of LongInt;
Begin
 InProc := 0;
 Case Msg Of
  WM_PAINT :
   Begin
    Hps := WinBeginPaint(H, 0, 0);
    Dummy := WinQueryWindowRect(H, LongInt(@Rc));
    Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
    For K := 0 To InN - 1 Do
     PmText(Hps, Rc[3], 12, 10 + K * 48, InLbl[K], CLR_PMBLACK, CLR_PALEGRAY);
    Dummy := WinEndPaint(Hps);
   End;
  WM_COMMAND :
   If Lo16(Mp1) = ID_POK Then PmDone(1)
   Else If Lo16(Mp1) = ID_PCANCEL Then PmDone(2);
  WM_CHAR : InProc := PmDlgKey(H, Msg, Mp1, Mp2);
  WM_CLOSE : PmDone(2);
 Else
  InProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
 End;
End;

Function InDialog(Title : String) : Boolean;
Var W, H, K, L, Fr, Cl, R : LongInt;
Begin
 InDialog := False;
 If OsClient = 0 Then Exit;
 If Not InClsDone Then
 Begin
  InClsDone := True;
  Dummy := WinRegisterClass(OsHab, OsZ('OVSPINPUT'), LongInt(@InProc), 0, 0);
 End;
 L := Length(Title) + 8;
 For K := 0 To InN - 1 Do If Length(InLbl[K]) > L Then L := Length(InLbl[K]);
 W := L * PmChW + 24;
 If W < 360 Then W := 360;
 If W > 600 Then W := 600;
 H := InN * 48 + 50;
 DlgEnter;
 Fr := PmOpenBox('OVSPINPUT', Title, W, H, Cl);
 If Fr = 0 Then Begin DlgLeave; Exit; End;
 For K := 0 To InN - 1 Do
 Begin
  InEf[K] := WinCreateWindow(Cl, WC_ENTRYFIELD, 0, WS_VISIBLE Or WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN,
    12, H - 54 - K * 48, W - 24, 20, Cl, HWND_TOP, ID_PEF + K, 0, 0);
  Dummy := WinSendMsg(InEf[K], EM_SETTEXTLIMIT, 60, 0);
  Dummy := WinSetWindowText(InEf[K], OsZ(InVal[K]));
  Dummy := WinSendMsg(InEf[K], EM_SETSEL, Length(InVal[K]) Shl 16, 0);
 End;
 Dummy := PmButton(Cl, W - 208, 8, 96, 'OK', ID_POK, True);
 Dummy := PmButton(Cl, W - 104, 8, 96, 'Annuler', ID_PCANCEL, False);
 { les valeurs sont lues par PmModal avant la destruction de la boite }
 K := InLv;
 InLv := PmLevel + 1;
 R := PmModal(Fr, InEf[0]);
 InLv := K;
 DlgLeave;
 NeedAll := True;
 InDialog := R = 1;
End;

Function InputString(Const Title, Prompt: String; Var Value: String): Boolean;
Begin
 InputString := False;
 If TestMode Then Exit;
 InN := 1;
 InLbl[0] := Prompt; InVal[0] := Copy(Value, 1, 60);
 If InDialog(Title) Then Begin
  Value := TrimStr(InVal[0]);
  InputString := True;
 End;
End;

{ texte d'un reel pour une zone de saisie (zeros inutiles enleves) }
Function RealEdit(V: Real): String;
Var S: String;
Begin
 S := RealToStr(V, 3);
 While (Length(S) > 1) And (S[Length(S)] = '0') And (Pos('.', S) > 0) Do
  Delete(S, Length(S), 1);
 If (Length(S) > 0) And (S[Length(S)] = '.') Then Delete(S, Length(S), 1);
 RealEdit := S;
End;

Function InputReal(Const Title, Prompt: String; Var V: Real): Boolean;
Var S: String; R: Real;
Begin
 S := RealEdit(V);
 InputReal := False;
 If InputString(Title, Prompt, S) Then
  If ParseReal(S, R) Then Begin V := R; InputReal := True; End
  Else ShowMessage('Erreur', 'Valeur num'#130'rique invalide');
End;

{ --------------------------------------------------------------------- }
{ Boite Ouvrir / Enregistrer sous                                       }
{ --------------------------------------------------------------------- }
{ Champ du nom, repertoire courant, liste des repertoires (a gauche),   }
{ liste des fichiers du type demande avec leur taille (a droite), case  }
{ Tous les fichiers (*.*), boutons Ouvrir (ou Enregistrer) et Annuler.  }
{ Double clic (ou Entree) sur un repertoire : on y entre ; sur un       }
{ fichier : il est choisi. Un nom avec * ou ? change le masque. Le nom  }
{ rendu est complet (lecteur et repertoire).                            }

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
Function FdMatch(N, M: String): Boolean;
Var I, J, SI, SJ: LongInt;
Begin
 N := UpStr(N); M := UpStr(M);
 I := 1; J := 1; SI := 0; SJ := 0;
 While I <= Length(N) Do Begin
  If (J <= Length(M)) And ((M[J] = '?') Or (M[J] = N[I])) Then Begin Inc(I); Inc(J); End
  Else If (J <= Length(M)) And (M[J] = '*') Then Begin SJ := J; SI := I; Inc(J); End
  Else If SJ > 0 Then Begin J := SJ + 1; Inc(SI); I := SI; End
  Else Begin FdMatch := False; Exit; End;
 End;
 While (J <= Length(M)) And (M[J] = '*') Do Inc(J);
 FdMatch := J > Length(M);
End;

Function FdMaskOk(N: String): Boolean;
Begin
 If FdShowAll Or (FdMask = '*.*') Or (FdMask = '*') Then FdMaskOk := True
 Else FdMaskOk := FdMatch(N, FdMask);
End;

Procedure FdSortLists;
Var I, J, Ts: LongInt; T: String[64];
Begin
 For I := 1 To FdNDirs - 1 Do Begin
  T := FdDirs[I];
  J := I - 1;
  While (J >= 0) And (UpStr(FdDirs[J]) > UpStr(T)) Do Begin
   FdDirs[J + 1] := FdDirs[J];
   Dec(J);
  End;
  FdDirs[J + 1] := T;
 End;
 For I := 1 To FdNFiles - 1 Do Begin
  T := FdFiles[I]; Ts := FdSizes[I];
  J := I - 1;
  While (J >= 0) And (UpStr(FdFiles[J]) > UpStr(T)) Do Begin
   FdFiles[J + 1] := FdFiles[J];
   FdSizes[J + 1] := FdSizes[J];
   Dec(J);
  End;
  FdFiles[J + 1] := T;
  FdSizes[J + 1] := Ts;
 End;
End;

Procedure FdFill;
Var SR: SearchRec; N, S, Z: String; K: LongInt;
Begin
 FdNDirs := 0; FdNFiles := 0;
 FindFirst(FdDir + '*.*', AnyFile, SR);
 While DosError = 0 Do Begin
  N := SR.Name;
  If (N <> '.') And (N <> '..') And (N <> '') Then Begin
   If (SR.Attr And Directory) <> 0 Then Begin
    If FdNDirs < FD_MAXENT Then Begin FdDirs[FdNDirs] := N; Inc(FdNDirs); End;
   End
   Else If ((SR.Attr And VolumeID) = 0) And FdMaskOk(N) Then Begin
    If FdNFiles < FD_MAXENT Then Begin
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
 For K := 0 To FdNDirs - 1 Do
  Dummy := WinSendMsg(FdLbD, LM_INSERTITEM, -1, OsZ('[' + FdDirs[K] + ']'));
 For K := 0 To FdNFiles - 1 Do Begin
  S := FdFiles[K];
  While Length(S) < 13 Do S := S + ' ';
  Str(FdSizes[K]:8, Z);
  Dummy := WinSendMsg(FdLbF, LM_INSERTITEM, -1, OsZ(S + Z));
 End;
 If FdShowAll Then S := '*.*' Else S := FdMask;
 Dummy := WinSetWindowText(FdPath, OsZ(FdDir + S));
End;

Procedure FdEnter(D: String);
Var K: LongInt;
Begin
 If D = '..' Then Begin
  K := Length(FdDir) - 1;
  While (K > 0) And (FdDir[K] <> '\') Do Dec(K);
  If K > 0 Then FdDir := Copy(FdDir, 1, K);
 End Else FdDir := FdDir + D + '\';
 FdFill;
End;

{ choix du nom S : True si la boite est finie (FdRes : nom complet) }
Function FdChoose(S: String): Boolean;
Var SR: SearchRec; K: LongInt;
Begin
 FdChoose := False;
 S := TrimStr(S);
 If S = '' Then Exit;
 If (S[1] = '[') And (S[Length(S)] = ']') Then Begin
  FdEnter(Copy(S, 2, Length(S) - 2)); Exit;
 End;
 If (Pos('*', S) > 0) Or (Pos('?', S) > 0) Then Begin
  FdMask := S; FdShowAll := False;
  Dummy := WinSendMsg(FdChk, BM_SETCHECK, 0, 0);
  FdFill; Exit;
 End;
 For K := 1 To Length(S) Do If S[K] = '/' Then S[K] := '\';
 If (Length(S) = 2) And (S[2] = ':') Then S := S + '\';
 If (Pos(':', S) = 0) And (S[1] <> '\') Then S := FdDir + S
 Else If S[1] = '\' Then S := Copy(FdDir, 1, 2) + S;
 If S[Length(S)] = '\' Then Begin FdDir := S; FdFill; Exit; End;
 FindFirst(S, Directory, SR);
 If (DosError = 0) And ((SR.Attr And Directory) <> 0) Then Begin
  FdDir := S + '\'; FdFill; Exit;
 End;
 FdRes := S;
 FdChoose := True;
End;

Function FdProc(H, Msg, Mp1, Mp2: LongInt): LongInt;
Var Hps, I: LongInt; Rc: Array[0..3] Of LongInt;
Begin
 FdProc := 0;
 Case Msg Of
  WM_PAINT : Begin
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
    If Lo16(Mp1) = ID_FDIRS Then Begin
     I := WinSendMsg(FdLbD, LM_QUERYSELECTION, -1, 0);
     If (Hi16(Mp1) = LN_ENTER) And (I >= 0) Then Begin
      If Length(FdDir) > 3 Then Begin
       If I = 0 Then FdEnter('..')
       Else If I - 1 < FdNDirs Then FdEnter(FdDirs[I - 1]);
      End
      Else If I < FdNDirs Then FdEnter(FdDirs[I]);
     End;
    End
    Else If Lo16(Mp1) = ID_FFILES Then Begin
     I := WinSendMsg(FdLbF, LM_QUERYSELECTION, -1, 0);
     If (I >= 0) And (I < FdNFiles) Then Begin
      If Hi16(Mp1) = LN_ENTER Then Begin
       If FdChoose(FdFiles[I]) Then PmDone(1);
      End
      Else If Hi16(Mp1) = LN_SELECT Then
       Dummy := WinSetWindowText(FdEf, OsZ(FdFiles[I]));
     End;
    End
    Else If (Lo16(Mp1) = ID_FALL) And (Hi16(Mp1) = BN_CLICKED) Then Begin
     FdShowAll := WinSendMsg(FdChk, BM_QUERYCHECK, 0, 0) <> 0;
     FdFill;
    End;
   End;
  WM_COMMAND :
   If Lo16(Mp1) = ID_POK Then Begin
    If FdChoose(CtlText(FdEf)) Then PmDone(1);
   End Else If Lo16(Mp1) = ID_PCANCEL Then PmDone(2);
  WM_CHAR : Begin
    If ((Lo16(Mp1) And KC_KEYUP) = 0) And ((Lo16(Mp1) And KC_VIRTUALKEY) <> 0) And
       ((Hi16(Mp2) = VK_ENTER) Or (Hi16(Mp2) = VK_NEWLINE)) Then Begin
     If FdChoose(CtlText(FdEf)) Then PmDone(1);
     FdProc := 1;
    End Else FdProc := PmDlgKey(H, Msg, Mp1, Mp2);
   End;
  WM_CLOSE : PmDone(2);
 Else
  FdProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
 End;
End;

{ FileDialog de la version DOS : Ext = type de fichier ('VSP', 'PRO'),
  FN = nom propose (entree) et nom complet choisi (sortie) ; Save : la
  boite sert a enregistrer (bouton Enregistrer, le fichier peut ne pas
  exister) }
Function FileDialogEx(Const Title, Ext: String; Var FN: String; Save: Boolean): Boolean;
Var W, H, K, R, J: LongInt; S: String;
Begin
 FileDialogEx := False;
 If (OsClient = 0) Or TestMode Then Exit;
 If Not FdClsDone Then Begin
  FdClsDone := True;
  Dummy := WinRegisterClass(OsHab, OsZ('OVSPFILE'), LongInt(@FdProc), 0, 0);
 End;
 { un nom propose avec un repertoire : on part de ce repertoire }
 J := 0;
 For K := 1 To Length(FN) Do If FN[K] = '\' Then J := K;
 If J > 0 Then Begin
  FdDir := Copy(FN, 1, J);
  FN := Copy(FN, J + 1, 255);
 End;
 If FdDir = '' Then Begin
  GetDir(0, FdDir);
  If (FdDir = '') Or (FdDir[Length(FdDir)] <> '\') Then FdDir := FdDir + '\';
 End;
 If Ext <> '' Then FdMask := '*.' + Ext Else FdMask := '*.*';
 W := 464; H := 318;
 DlgEnter;
 FdFr := PmOpenBox('OVSPFILE', Title, W, H, FdCl);
 If FdFr = 0 Then Begin DlgLeave; Exit; End;
 FdEf := WinCreateWindow(FdCl, WC_ENTRYFIELD, 0, WS_VISIBLE Or WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN,
   10, H - 50, W - 20, 20, FdCl, HWND_TOP, ID_PEF, 0, 0);
 Dummy := WinSendMsg(FdEf, EM_SETTEXTLIMIT, 250, 0);
 FdPath := WinCreateWindow(FdCl, WC_STATIC, 0, WS_VISIBLE Or SS_TEXT,
   110, H - 72, W - 120, 16, FdCl, HWND_TOP, ID_FPATH, 0, 0);
 K := CLR_PALEGRAY;
 Dummy := WinSetPresParam(FdPath, 4, 4, LongInt(@K));
 FdLbD := WinCreateWindow(FdCl, WC_LISTBOX, 0, WS_VISIBLE Or WS_TABSTOP,
   10, 70, 180, H - 70 - 98, FdCl, HWND_TOP, ID_FDIRS, 0, 0);
 FdLbF := WinCreateWindow(FdCl, WC_LISTBOX, 0, WS_VISIBLE Or WS_TABSTOP,
   200, 70, W - 210, H - 70 - 98, FdCl, HWND_TOP, ID_FFILES, 0, 0);
 FdChk := WinCreateWindow(FdCl, WC_BUTTON, OsZ('Tous les fichiers (*.*)'),
   WS_VISIBLE Or WS_TABSTOP Or BS_AUTOCHECKBOX,
   10, 42, 220, 20, FdCl, HWND_TOP, ID_FALL, 0, 0);
 Dummy := WinSetPresParam(FdChk, 4, 4, LongInt(@K));
 FdShowAll := False;
 If Save Then S := 'Enregistrer' Else S := 'Ouvrir';
 Dummy := PmButton(FdCl, W - 208, 8, 96, S, ID_POK, True);
 Dummy := PmButton(FdCl, W - 104, 8, 96, 'Annuler', ID_PCANCEL, False);
 FdFill;
 If FN <> '' Then Begin
  Dummy := WinSetWindowText(FdEf, OsZ(FN));
  Dummy := WinSendMsg(FdEf, EM_SETSEL, Length(FN) Shl 16, 0);
 End
 Else If (FdNFiles > 0) And Not Save Then Begin
  Dummy := WinSendMsg(FdLbF, LM_SELECTITEM, 0, 1);
  Dummy := WinSetWindowText(FdEf, OsZ(FdFiles[0]));
  Dummy := WinSendMsg(FdEf, EM_SETSEL, Length(FdFiles[0]) Shl 16, 0);
 End;
 FdRes := '';
 R := PmModal(FdFr, FdEf);
 DlgLeave;
 NeedAll := True;
 If (R = 1) And (FdRes <> '') Then Begin
  FN := FdRes;
  FileDialogEx := True;
 End;
End;

Function FileDialog(Const Title, Ext: String; Var FN: String): Boolean;
Begin
 FileDialog := FileDialogEx(Title, Ext, FN, False);
End;

{ --------------------------------------------------------------------- }
{ Rapport texte                                                         }
{ --------------------------------------------------------------------- }

Procedure RepClear;
Begin RepN := 0; End;

Procedure RepAdd(Const S: String);
Begin
 If RepN < MAX_REP Then Begin
  Rep[RepN] := Copy(S, 1, 78);
  Inc(RepN);
 End;
End;

Procedure RepSave(Const FN: String);
Var F: Text; I: Integer;
Begin
 Assign(F, FN);
 Rewrite(F);
 If IOResult <> 0 Then Begin ShowMessage('Erreur', #144'criture impossible'); Exit; End;
 For I := 0 To RepN - 1 Do WriteLn(F, Rep[I]);
 Close(F);
 If IOResult <> 0 Then ShowMessage('Erreur', #144'criture impossible');
End;

{ --- boite du rapport : liste (police 8 x 16, barre de defilement),
      boutons Enregistrer .TXT... et Fermer --- }

Var
 RpLb : LongInt;
 RpClsDone : Boolean;

Procedure RepSaveAsk;
Var FN: String;
Begin
 FN := 'RAPPORT.TXT';
 If InputString('Enregistrer le rapport', 'Nom du fichier :', FN) Then
  If FN <> '' Then RepSave(FN);
End;

Function RpProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps : LongInt; Rc : Array[0..3] Of LongInt;
Begin
 RpProc := 0;
 Case Msg Of
  WM_PAINT :
   Begin
    Hps := WinBeginPaint(H, 0, 0);
    Dummy := WinQueryWindowRect(H, LongInt(@Rc));
    Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
    Dummy := WinEndPaint(Hps);
   End;
  WM_COMMAND :
   If Lo16(Mp1) = ID_RSAVE Then RepSaveAsk
   Else If (Lo16(Mp1) = ID_POK) Or (Lo16(Mp1) = ID_PCANCEL) Then PmDone(1);
  WM_CHAR : RpProc := PmDlgKey(H, Msg, Mp1, Mp2);
  WM_CLOSE : PmDone(2);
 Else
  RpProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
 End;
End;

Procedure ShowReport(Const Title: String);
Var W, H, I, Fr, Cl, Sw, MaxC, K : LongInt; S, T : String;
Begin
 If TestMode Or (OsClient = 0) Then Begin
  For I := 0 To RepN - 1 Do Log('R ' + Rep[I]);
  Exit;
 End;
 If Not RpClsDone Then
 Begin
  RpClsDone := True;
  Dummy := WinRegisterClass(OsHab, OsZ('OVSPREPORT'), LongInt(@RpProc), 0, 0);
 End;
 W := 632; H := 400;
 Sw := WinQuerySysValue(HWND_DESKTOP, 20);
 If PmFrameW(W) > Sw Then W := W - (PmFrameW(W) - Sw);
 DlgEnter;
 Fr := PmOpenBox('OVSPREPORT', Title, W, H, Cl);
 If Fr = 0 Then Begin DlgLeave; Exit; End;
 RpLb := WinCreateWindow(Cl, WC_LISTBOX, 0, WS_VISIBLE Or WS_TABSTOP,
   4, 44, W - 8, H - 48, Cl, HWND_TOP, ID_RLIST, 0, 0);
 { une ligne plus large que la liste est coupee (a un espace si possible)
   et continue sur la ligne suivante, en retrait de 20 colonnes comme la
   colonne des explications de l'ecran des touches ; le fichier .TXT
   enregistre garde les lignes d'origine }
 MaxC := (W - 56) Div 8;
 If MaxC > 63 Then MaxC := 63;   { PMWIN garde 63 caracteres par element }
 For I := 0 To RepN - 1 Do Begin
  S := Rep[I];
  If S = '' Then S := ' ';
  Repeat
   If Length(S) <= MaxC Then Begin T := S; S := ''; End
   Else Begin
    K := MaxC;
    While (K > MaxC Div 2) And (S[K] <> ' ') Do Dec(K);
    If S[K] <> ' ' Then K := MaxC;
    T := Copy(S, 1, K); Delete(S, 1, K);
    While (Length(S) > 0) And (S[1] = ' ') Do Delete(S, 1, 1);
    If S <> '' Then S := '                    ' + S;
   End;
   Dummy := WinSendMsg(RpLb, LM_INSERTITEM, -1, OsZ(T));
  Until S = '';
 End;
 Dummy := PmButton(Cl, 12, 8, 176, 'Enregistrer .TXT...', ID_RSAVE, False);
 Dummy := PmButton(Cl, W - 108, 8, 96, 'Fermer', ID_POK, True);
 Dummy := PmModal(Fr, RpLb);
 DlgLeave;
 NeedAll := True;
End;

{ --------------------------------------------------------------------- }
{ Graphique de polaires                                                 }
{ --------------------------------------------------------------------- }
{ Les trois courbes sont dessinees dans une deuxieme image (Fb2), avec  }
{ les memes primitives, puis montrees dans une boite de PM par          }
{ GpiDrawBits ; les textes sont ecrits par WinDrawText.                 }

Const
 PL_W = 616;
 PL_H = 380;      { image ; la boite ajoute la ligne du bouton Fermer }
 PL_CH = 416;     { hauteur de la zone client de la boite }

Var
 Fb2 : TFbArr;
 Bmi2 : Array[0..16 + 256 * 4 - 1] Of Byte;
 PlClsDone : Boolean;

Procedure PlotAxes(X1, Y1, X2, Y2: Integer; Const Title, XL, YL: String;
                   XMin, XMax, YMin, YMax: Real);
Var
 I, PX, PY : Integer;
Begin
 FBar(X1, Y1, X2, Y2, Black);
 SetColor(White);
 Line(X1, Y1, X2, Y1); Line(X2, Y1, X2, Y2);
 Line(X2, Y2, X1, Y2); Line(X1, Y2, X1, Y1);
 SetColor(DarkGray);
 For I := 1 To 4 Do Begin
  PX := X1 + I * (X2 - X1) Div 5;
  PY := Y1 + I * (Y2 - Y1) Div 5;
  Line(PX, Y1 + 1, PX, Y2 - 1);
  Line(X1 + 1, PY, X2 - 1, PY);
 End;
 If (YMin < 0) And (YMax > 0) Then Begin
  PY := Y2 - Round((0 - YMin) / (YMax - YMin) * (Y2 - Y1));
  SetColor(LightGray); Line(X1 + 1, PY, X2 - 1, PY);
 End;
 If (XMin < 0) And (XMax > 0) Then Begin
  PX := X1 + Round((0 - XMin) / (XMax - XMin) * (X2 - X1));
  SetColor(LightGray); Line(PX, Y1 + 1, PX, Y2 - 1);
 End;
 { textes : titre et graduations dehors (fond gris de la boite), noms
   des valeurs de Y dedans (fond noir) }
 TxAdd(RG_POLAR, X1 + 4, Y1 - 18, Title, Blue, LightGray);
 TxAdd(RG_POLAR, X1, Y2 + 3, RealToStr(XMin, 1), Black, LightGray);
 TxAdd(RG_POLAR, X2 - 8 * Length(RealToStr(XMax, 1)), Y2 + 3, RealToStr(XMax, 1), Black, LightGray);
 TxAdd(RG_POLAR, (X1 + X2) Div 2 - 4 * Length(XL), Y2 + 3, XL, Black, LightGray);
 TxAdd(RG_POLAR, X1 + 3, Y1 + 2, RealToStr(YMax, 2), LightGray, Black);
 TxAdd(RG_POLAR, X1 + 3, Y2 - 17, RealToStr(YMin, 2), LightGray, Black);
 TxAdd(RG_POLAR, X1 + 3, (Y1 + Y2) Div 2 - 8, YL, LightGray, Black);
End;

Procedure PlotCurve(X1, Y1, X2, Y2: Integer; Var XS, YS: Array Of Real; N: Integer;
                    XMin, XMax, YMin, YMax: Real; Col: Word);
Var I, PX, PY, QX, QY: Integer;
Begin
 SetColor(Col);
 QX := 0; QY := 0;
 For I := 0 To N - 1 Do Begin
  PX := X1 + ToInt((XS[I] - XMin) / (XMax - XMin) * (X2 - X1));
  PY := Y2 - ToInt((YS[I] - YMin) / (YMax - YMin) * (Y2 - Y1));
  If PY < Y1 Then PY := Y1;
  If PY > Y2 Then PY := Y2;
  If PX < X1 Then PX := X1;
  If PX > X2 Then PX := X2;
  If I > 0 Then Line(QX, QY, PX, PY);
  Circle(PX, PY, 1);
  QX := PX; QY := PY;
 End;
End;

Function PlProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps : LongInt; Rc : Array[0..3] Of LongInt; P : Array[0..7] Of LongInt;
Begin
 PlProc := 0;
 Case Msg Of
  WM_PAINT :
   Begin
    Hps := WinBeginPaint(H, 0, 0);
    Dummy := WinQueryWindowRect(H, LongInt(@Rc));
    Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
    P[0] := 0; P[1] := Rc[3] - PL_H; P[2] := PL_W; P[3] := Rc[3];
    P[4] := 0; P[5] := 0; P[6] := PL_W; P[7] := PL_H;
    Dummy := GpiDrawBits(Hps, LongInt(@Fb2), LongInt(@Bmi2), 4, LongInt(@P), $CC, 0);
    TxDraw(Hps, RG_POLAR, Rc[3]);
    Dummy := WinEndPaint(Hps);
   End;
  WM_COMMAND :
   If (Lo16(Mp1) = ID_POK) Or (Lo16(Mp1) = ID_PCANCEL) Then PmDone(1);
  WM_CHAR : PlProc := PmDlgKey(H, Msg, Mp1, Mp2);
  WM_CLOSE : PmDone(2);
 Else
  PlProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
 End;
End;

{ dessin des polaires dans Fb2 (aussi utilise par /TEST) }
Function DrawPolar : Real;
Var
 I : Integer;
 CLmin, CLmax, CDmax, LDmax : Real;
 LDa : Array[0..30] Of Real;
 PX1, PX2, PY1, PY2 : Integer;
 AMin, AMax, LMin, LMax : Real;
 Procedure T(Y : Integer; S : String);
 Begin
  TxAdd(RG_POLAR, 330, Y, S, Black, LightGray);
 End;
Begin
 CLmin := PolCL[0]; CLmax := PolCL[0]; CDmax := PolCD[0]; LDmax := 1;
 For I := 0 To PolN - 1 Do Begin
  If PolCL[I] < CLmin Then CLmin := PolCL[I];
  If PolCL[I] > CLmax Then CLmax := PolCL[I];
  If PolCD[I] > CDmax Then CDmax := PolCD[I];
  If Abs(PolCD[I]) > 1E-9 Then LDa[I] := PolCL[I] / PolCD[I] Else LDa[I] := 0;
  If LDa[I] > LDmax Then LDmax := LDa[I];
 End;
 LMin := 0;
 For I := 0 To PolN - 1 Do If LDa[I] < LMin Then LMin := LDa[I];
 LMax := Int(LDmax / 5 + 1) * 5;
 AMin := PolA[0]; AMax := PolA[PolN - 1];
 CLmin := Int(CLmin * 5 - 1) / 5; CLmax := Int(CLmax * 5 + 1) / 5;
 CDmax := Int(CDmax * 100 + 1) / 100;
 If AMax - AMin < 1E-6 Then AMax := AMin + 1;
 If CLmax - CLmin < 1E-6 Then CLmax := CLmin + 0.2;
 If CDmax < 0.01 Then CDmax := 0.01;
 If LMax - LMin < 1E-6 Then LMax := LMin + 5;
 SelectFb(@Fb2, PL_W, PL_H);
 FullView;
 TxClear(RG_POLAR);
 FBar(0, 0, PL_W - 1, PL_H - 1, LightGray);
 { Courbe CL / alpha }
 PX1 := 40; PX2 := 290; PY1 := 30; PY2 := 180;
 PlotAxes(PX1, PY1, PX2, PY2, 'CL = f(alpha)', 'alpha', 'CL', AMin, AMax, CLmin, CLmax);
 PlotCurve(PX1, PY1, PX2, PY2, PolA, PolCL, PolN, AMin, AMax, CLmin, CLmax, LightGreen);
 { Polaire CL / CD }
 PX1 := 350; PX2 := 590;
 PlotAxes(PX1, PY1, PX2, PY2, 'Polaire CL = f(CD)', 'CD', 'CL', 0, CDmax, CLmin, CLmax);
 PlotCurve(PX1, PY1, PX2, PY2, PolCD, PolCL, PolN, 0, CDmax, CLmin, CLmax, LightCyan);
 { Finesse }
 PX1 := 40; PX2 := 290; PY1 := 224; PY2 := 354;
 PlotAxes(PX1, PY1, PX2, PY2, 'Finesse L/D = f(alpha)', 'alpha', 'L/D', AMin, AMax, LMin, LMax);
 PlotCurve(PX1, PY1, PX2, PY2, PolA, LDa, PolN, AMin, AMax, LMin, LMax, Yellow);
 { Resume }
 T(212, 'Sref   = ' + F2(PolSref) + ' m2');
 T(228, 'bref   = ' + F2(PolBref) + ' m');
 T(244, 'AR     = ' + F2(PolAR));
 T(260, 'CLalpha= ' + F3(PolCLa) + ' /deg');
 T(276, 'alpha0 = ' + F2(PolAlpha0) + ' deg');
 T(292, 'e      = ' + F3(PolE));
 T(308, 'CD0    = ' + F4(PolCD0));
 T(324, 'L/D max= ' + F1(LDmax));
 T(340, 'Alt=' + F1(FlAlt) + ' m  Mach=' + F3(FlMach));
 SelectFb(@Fb, CLW, CLH);
 FullView;
 DrawPolar := LDmax;
End;

Procedure ShowPolar;
Var Fr, Cl : LongInt;
Begin
 If Not PolOK Then Exit;
 Dummy := DrawPolar;
 If TestMode Or (OsClient = 0) Then Exit;
 If Not PlClsDone Then
 Begin
  PlClsDone := True;
  Dummy := WinRegisterClass(OsHab, OsZ('OVSPPOLAR'), LongInt(@PlProc), 0, 0);
  FillChar(Bmi2, SizeOf(Bmi2), 0);
  MakeBmi(LongInt(@Bmi2), PL_W, PL_H);
 End;
 DlgEnter;
 Fr := PmOpenBox('OVSPPOLAR', 'Polaires a'#130'rodynamiques (ligne portante)', PL_W, PL_CH, Cl);
 If Fr = 0 Then Begin DlgLeave; Exit; End;
 Dummy := PmModal(Fr, PmButton(Cl, PL_W - 108, 6, 96, 'Fermer', ID_POK, True));
 TxClear(RG_POLAR);
 DlgLeave;
 NeedAll := True;
End;

{ --------------------------------------------------------------------- }
{ Integration sur le maillage : surface mouillee, volume, centroides      }
{ --------------------------------------------------------------------- }

Type
 TInteg = Record
  Area, Vol, Vx, Vy, Vz, Ax, Ay, Az : Real;
  Sxx, Syy, Szz, Sxy, Sxz, Syz : Real;
 End;

Procedure ZeroInteg(Var R: TInteg);
Begin
 FillChar(R, SizeOf(R), 0);
End;

Procedure AccTri(Var R: TInteg; X1, Y1, Z1, X2, Y2, Z2, X3, Y3, Z3: Real;
                 AddArea: Boolean);
Var
 Ux, Uy, Uz, Wx, Wy, Wz, Nx, Ny, Nz, A, Vl, Cx, Cy, Cz : Real;
Begin
 Vl := (X1 * (Y2 * Z3 - Z2 * Y3) - Y1 * (X2 * Z3 - Z2 * X3)
        + Z1 * (X2 * Y3 - Y2 * X3)) / 6.0;
 R.Vol := R.Vol + Vl;
 R.Vx := R.Vx + Vl * (X1 + X2 + X3) / 4.0;
 R.Vy := R.Vy + Vl * (Y1 + Y2 + Y3) / 4.0;
 R.Vz := R.Vz + Vl * (Z1 + Z2 + Z3) / 4.0;
 If Not AddArea Then Exit;
 Ux := X2 - X1; Uy := Y2 - Y1; Uz := Z2 - Z1;
 Wx := X3 - X1; Wy := Y3 - Y1; Wz := Z3 - Z1;
 Nx := Uy * Wz - Uz * Wy; Ny := Uz * Wx - Ux * Wz; Nz := Ux * Wy - Uy * Wx;
 A := 0.5 * Sqrt(Nx * Nx + Ny * Ny + Nz * Nz);
 Cx := (X1 + X2 + X3) / 3.0; Cy := (Y1 + Y2 + Y3) / 3.0; Cz := (Z1 + Z2 + Z3) / 3.0;
 R.Area := R.Area + A;
 R.Ax := R.Ax + A * Cx; R.Ay := R.Ay + A * Cy; R.Az := R.Az + A * Cz;
 R.Sxx := R.Sxx + A * Cx * Cx; R.Syy := R.Syy + A * Cy * Cy;
 R.Szz := R.Szz + A * Cz * Cz; R.Sxy := R.Sxy + A * Cx * Cy;
 R.Sxz := R.Sxz + A * Cx * Cz; R.Syz := R.Syz + A * Cy * Cz;
End;

Procedure LoadRingW(GI, BP: Integer; Mir: Boolean; I, NU, NVv: Integer;
                    Var XA, YA, ZA: Array Of Real);
Var J: Integer; X, Y, Z: Real;
Begin
 PrepRing(Geoms^[GI], BP, I, NU);
 For J := 0 To NVv - 1 Do Begin
  RingPoint(Geoms^[GI], BP, J, NVv, X, Y, Z);
  ToWorld(GI, Mir, X, Y, Z);
  XA[J] := X; YA[J] := Y; ZA[J] := Z;
 End;
End;

Procedure IntegratePart(GI, P: Integer; Var R: TInteg);
Var
 NBase, BP, NU, NVv, I, J, J1, I1, J0 : Integer;
 Caps, Mir, RootCap : Boolean;
 Loc : TInteg;
 C0x, C0y, C0z, C1x, C1y, C1z, Cmx, Cmy, Cmz : Real;
 Ax, Ay, Az, Bx, By, Bz, Px, Py, Pz, Nx, Ny, Nz, S, Dx, Dy, Dz, Dot : Real;
Begin
 Yield;
 NBase := BasePartCount(Geoms^[GI]);
 If NBase = 0 Then Exit;
 BP := P Mod NBase;
 Mir := P >= NBase;
 PartDims(Geoms^[GI], BP, NU, NVv, Caps);
 If (NU < 2) Or (NVv < 3) Then Exit;
 ZeroInteg(Loc);
 RootCap := (Geoms^[GI].Kind = GT_WING) Or
            ((Geoms^[GI].Kind = GT_PROP) And (BP < Round(Geoms^[GI].NBlade)));
 { passe preliminaire : centroides et orientation }
 LoadRingW(GI, BP, Mir, 0, NU, NVv, RA, RB, RC);
 C0x := 0; C0y := 0; C0z := 0;
 For J := 0 To NVv - 1 Do Begin
  C0x := C0x + RA[J]; C0y := C0y + RB[J]; C0z := C0z + RC[J];
 End;
 C0x := C0x / NVv; C0y := C0y / NVv; C0z := C0z / NVv;
 LoadRingW(GI, BP, Mir, NU - 1, NU, NVv, RD, RE, RF);
 C1x := 0; C1y := 0; C1z := 0;
 For J := 0 To NVv - 1 Do Begin
  C1x := C1x + RD[J]; C1y := C1y + RE[J]; C1z := C1z + RF[J];
 End;
 C1x := C1x / NVv; C1y := C1y / NVv; C1z := C1z / NVv;
 I1 := (NU - 1) Div 2;
 If I1 >= NU - 1 Then I1 := NU - 2;
 J0 := NVv Div 4;
 J1 := (J0 + 1) Mod NVv;
 LoadRingW(GI, BP, Mir, I1, NU, NVv, RA, RB, RC);
 Cmx := 0; Cmy := 0; Cmz := 0;
 For J := 0 To NVv - 1 Do Begin
  Cmx := Cmx + RA[J]; Cmy := Cmy + RB[J]; Cmz := Cmz + RC[J];
 End;
 Cmx := Cmx / NVv; Cmy := Cmy / NVv; Cmz := Cmz / NVv;
 Ax := RA[J0]; Ay := RB[J0]; Az := RC[J0];
 Bx := RA[J1]; By := RB[J1]; Bz := RC[J1];
 LoadRingW(GI, BP, Mir, I1 + 1, NU, NVv, RD, RE, RF);
 Px := RD[J1]; Py := RE[J1]; Pz := RF[J1];
 Nx := (By - Ay) * (Pz - Az) - (Bz - Az) * (Py - Ay);
 Ny := (Bz - Az) * (Px - Ax) - (Bx - Ax) * (Pz - Az);
 Nz := (Bx - Ax) * (Py - Ay) - (By - Ay) * (Px - Ax);
 Dot := Nx * (Ax - Cmx) + Ny * (Ay - Cmy) + Nz * (Az - Cmz);
 If Dot >= 0 Then S := 1 Else S := -1;
 Dx := C1x - C0x; Dy := C1y - C0y; Dz := C1z - C0z;

 { passe principale }
 LoadRingW(GI, BP, Mir, 0, NU, NVv, RA, RB, RC);
 If Caps Then
  For J := 0 To NVv - 1 Do Begin
   J1 := (J + 1) Mod NVv;
   Nx := (RB[J] - C0y) * (RC[J1] - C0z) - (RC[J] - C0z) * (RB[J1] - C0y);
   Ny := (RC[J] - C0z) * (RA[J1] - C0x) - (RA[J] - C0x) * (RC[J1] - C0z);
   Nz := (RA[J] - C0x) * (RB[J1] - C0y) - (RB[J] - C0y) * (RA[J1] - C0x);
   Dot := Nx * Dx + Ny * Dy + Nz * Dz;
   If Dot * (-S) >= 0 Then
    AccTri(Loc, C0x, C0y, C0z, RA[J], RB[J], RC[J], RA[J1], RB[J1], RC[J1], Not RootCap)
   Else
    AccTri(Loc, C0x, C0y, C0z, RA[J1], RB[J1], RC[J1], RA[J], RB[J], RC[J], Not RootCap);
  End;
 For I := 1 To NU - 1 Do Begin
  LoadRingW(GI, BP, Mir, I, NU, NVv, RD, RE, RF);
  For J := 0 To NVv - 1 Do Begin
   J1 := (J + 1) Mod NVv;
   AccTri(Loc, RA[J], RB[J], RC[J], RA[J1], RB[J1], RC[J1], RD[J1], RE[J1], RF[J1], True);
   AccTri(Loc, RA[J], RB[J], RC[J], RD[J1], RE[J1], RF[J1], RD[J], RE[J], RF[J], True);
  End;
  For J := 0 To NVv - 1 Do Begin
   RA[J] := RD[J]; RB[J] := RE[J]; RC[J] := RF[J];
  End;
 End;
 If Caps Then
  For J := 0 To NVv - 1 Do Begin
   J1 := (J + 1) Mod NVv;
   Nx := (RB[J] - C1y) * (RC[J1] - C1z) - (RC[J] - C1z) * (RB[J1] - C1y);
   Ny := (RC[J] - C1z) * (RA[J1] - C1x) - (RA[J] - C1x) * (RC[J1] - C1z);
   Nz := (RA[J] - C1x) * (RB[J1] - C1y) - (RB[J] - C1y) * (RA[J1] - C1x);
   Dot := Nx * Dx + Ny * Dy + Nz * Dz;
   If Dot * S >= 0 Then
    AccTri(Loc, C1x, C1y, C1z, RA[J], RB[J], RC[J], RA[J1], RB[J1], RC[J1], True)
   Else
    AccTri(Loc, C1x, C1y, C1z, RA[J1], RB[J1], RC[J1], RA[J], RB[J], RC[J], True);
  End;
 If Loc.Vol < 0 Then Begin
  Loc.Vol := -Loc.Vol; Loc.Vx := -Loc.Vx; Loc.Vy := -Loc.Vy; Loc.Vz := -Loc.Vz;
 End;
 R.Area := R.Area + Loc.Area; R.Vol := R.Vol + Loc.Vol;
 R.Vx := R.Vx + Loc.Vx; R.Vy := R.Vy + Loc.Vy; R.Vz := R.Vz + Loc.Vz;
 R.Ax := R.Ax + Loc.Ax; R.Ay := R.Ay + Loc.Ay; R.Az := R.Az + Loc.Az;
 R.Sxx := R.Sxx + Loc.Sxx; R.Syy := R.Syy + Loc.Syy; R.Szz := R.Szz + Loc.Szz;
 R.Sxy := R.Sxy + Loc.Sxy; R.Sxz := R.Sxz + Loc.Sxz; R.Syz := R.Syz + Loc.Syz;
End;

Procedure IntegrateGeom(GI: Integer; Var R: TInteg);
Var P: Integer;
Begin
 ZeroInteg(R);
 ComputeXforms;
 EffRes := Res;
 If EffRes < 1 Then EffRes := 1;
 For P := 0 To PartCount(Geoms^[GI]) - 1 Do IntegratePart(GI, P, R);
End;

{ --------------------------------------------------------------------- }
{ Statistiques d'aile                                                    }
{ --------------------------------------------------------------------- }

{ Planforme d'un panneau (demi-aile) : surface, envergure, MAC, fleche c/4 }
Procedure WingPlan(Var G: TGeom; Var Sh, Span, MAC, Taper, SweepC4, TipC: Real);
Var
 S, N : Integer;
 C0, C1, Sp, Sum2, Sm, X0, X1, Y1 : Real;
Begin
 N := Round(G.NSect);
 Sh := 0; Sp := 0; Sum2 := 0;
 C0 := G.RootChord; X0 := 0.25 * C0; Y1 := 0;
 X1 := X0; C1 := C0;
 Sm := 0;
 For S := 1 To N Do Begin
  C1 := G.STip[S];
  Sh := Sh + G.SSpan[S] * (C0 + C1) / 2;
  Sum2 := Sum2 + G.SSpan[S] * (C0 * C0 + C0 * C1 + C1 * C1) / 3;
  Sp := Sp + G.SSpan[S];
  Sm := Sm + G.SSpan[S] * Tan(G.SSweep[S] * DEG);
  { position c/4 au bout }
  X1 := X1 + G.SSpan[S] * Tan(G.SSweep[S] * DEG)
        + G.SweepLoc * (C0 - C1) + 0.25 * (C1 - C0);
  Y1 := Y1 + G.SSpan[S];
  C0 := C1;
 End;
 TipC := C1;
 If Sh > 1E-9 Then MAC := Sum2 / Sh Else MAC := G.RootChord;
 If G.RootChord > 1E-9 Then Taper := C1 / G.RootChord Else Taper := 1;
 If Y1 > 1E-9 Then SweepC4 := ArcTan((X1 - 0.25 * G.RootChord) / Y1) / DEG
 Else SweepC4 := 0;
 If G.Sym > 0.5 Then Span := 2 * Sp Else Span := Sp;
End;

Function WingArea(Var G: TGeom): Real;
Var Sh, Sp, M, T, Sw, Tc: Real;
Begin
 WingPlan(G, Sh, Sp, M, T, Sw, Tc);
 If G.Sym > 0.5 Then WingArea := 2 * Sh Else WingArea := Sh;
End;

Function MainWing: Integer;
Var I, B: Integer; A, BA: Real;
Begin
 B := -1; BA := 0;
 For I := 0 To GeomCount - 1 Do
  If Geoms^[I].Kind = GT_WING Then Begin
   A := WingArea(Geoms^[I]);
   If A > BA Then Begin BA := A; B := I; End;
  End;
 MainWing := B;
End;

{ Valeurs locales a la position Y (de la racine) }
Procedure WingAt(Var G: TGeom; Y: Real; Var C, Tw, A0L, Lam: Real);
Var
 S, N : Integer;
 Y0, C0, Tw0, Cm0, T, Sp, C1, Th : Real;
Begin
 N := Round(G.NSect);
 Y0 := 0; C0 := G.RootChord; Tw0 := G.Incid; Cm0 := G.Camber;
 S := 1;
 While (S < N) And (Y > Y0 + G.SSpan[S]) Do Begin
  Y0 := Y0 + G.SSpan[S]; C0 := G.STip[S]; Tw0 := G.Incid + G.STwist[S];
  Cm0 := G.SCamb[S];
  Inc(S);
 End;
 Sp := G.SSpan[S]; C1 := G.STip[S];
 If Sp < 1E-9 Then Sp := 1E-9;      { garde : section de longueur nulle }
 T := (Y - Y0) / Sp;
 If T < 0 Then T := 0;
 If T > 1 Then T := 1;
 C := C0 + (C1 - C0) * T;
 Tw := Tw0 + (G.Incid + G.STwist[S] - Tw0) * T + G.RY;
 A0L := -1.04 * (Cm0 + (G.SCamb[S] - Cm0) * T);
 Th := Tan(G.SSweep[S] * DEG) + (G.SweepLoc - 0.25) * (C0 - C1) / Sp;
 Lam := ArcTan(Th);
 Cm0 := 0;
End;

{ Systeme lineaire n x (n+2) : elimination de Gauss avec pivot }
Procedure SolveSys(N: Integer; Var M: Array Of Real; Cols: Integer);
Var I, J, K, P: Integer; T, F: Real;
Begin
 For I := 0 To N - 1 Do Begin
  P := I;
  For J := I + 1 To N - 1 Do
   If Abs(M[J * Cols + I]) > Abs(M[P * Cols + I]) Then P := J;
  If P <> I Then
   For K := 0 To Cols - 1 Do Begin
    T := M[I * Cols + K]; M[I * Cols + K] := M[P * Cols + K]; M[P * Cols + K] := T;
   End;
  If Abs(M[I * Cols + I]) < 1E-14 Then M[I * Cols + I] := 1E-14;
  For J := I + 1 To N - 1 Do Begin
   F := M[J * Cols + I] / M[I * Cols + I];
   For K := I To Cols - 1 Do M[J * Cols + K] := M[J * Cols + K] - F * M[I * Cols + K];
  End;
 End;
 For K := N To Cols - 1 Do
  For I := N - 1 DownTo 0 Do Begin
   T := M[I * Cols + K];
   For J := I + 1 To N - 1 Do T := T - M[I * Cols + J] * M[J * Cols + K];
   M[I * Cols + K] := T / M[I * Cols + I];
  End;
End;

{ --------------------------------------------------------------------- }
{ Rapports                                                               }
{ --------------------------------------------------------------------- }

Function Num(R: Real; Dec, W: Integer): String;
Begin
 Num := PadL(RealToStr(R, Dec), W);
End;

Procedure RepCompGeom;
Var
 G : Integer;
 R, T : TInteg;
 V : Real;
 Cnt : Integer;
Begin
 RepAdd('=== GEOMETRIE CALCULEE (CompGeom) ===');
 RepAdd('Modele : ' + ModelName);
 RepAdd('');
 RepAdd(PadR('Composant', 18) + PadR('Type', 9) + PadL('Swet m2', 10) + PadL('Vol m3', 10) +
        PadL('Xcg', 8) + PadL('Ycg', 8) + PadL('Zcg', 8));
 ZeroInteg(T);
 Cnt := 0;
 For G := 0 To GeomCount - 1 Do
  If Geoms^[G].Visible And (BasePartCount(Geoms^[G]) > 0) Then Begin
   IntegrateGeom(G, R);
   If R.Vol > 1E-9 Then
    RepAdd(PadR(Geoms^[G].Name, 18) + PadR(KindName(Geoms^[G].Kind), 9) +
           Num(R.Area, 3, 10) + Num(R.Vol, 3, 10) + Num(R.Vx / R.Vol, 2, 8) +
           Num(R.Vy / R.Vol, 2, 8) + Num(R.Vz / R.Vol, 2, 8))
   Else
    RepAdd(PadR(Geoms^[G].Name, 18) + PadR(KindName(Geoms^[G].Kind), 9) +
           Num(R.Area, 3, 10) + Num(R.Vol, 3, 10));
   T.Area := T.Area + R.Area; T.Vol := T.Vol + R.Vol;
   T.Vx := T.Vx + R.Vx; T.Vy := T.Vy + R.Vy; T.Vz := T.Vz + R.Vz;
   Inc(Cnt);
  End;
 RepAdd('-------------------------------------------------------------------');
 If T.Vol > 1E-9 Then V := T.Vol Else V := 1;
 RepAdd(PadR('TOTAL (' + IntToStr(Cnt) + ' composants)', 27) + Num(T.Area, 3, 10) +
        Num(T.Vol, 3, 10) + Num(T.Vx / V, 2, 8) + Num(T.Vy / V, 2, 8) + Num(T.Vz / V, 2, 8));
 RepAdd('');
 If NV > 0 Then Begin
  RepAdd('Boite englobante : L(x)=' + F2(BMaxX - BMinX) + '  B(y)=' + F2(BMaxY - BMinY) +
         '  H(z)=' + F2(BMaxZ - BMinZ) + ' m');
  RepAdd('X: ' + F2(BMinX) + ' .. ' + F2(BMaxX) + '   Y: ' + F2(BMinY) + ' .. ' + F2(BMaxY) +
         '   Z: ' + F2(BMinZ) + ' .. ' + F2(BMaxZ));
 End;
 RepAdd('Les surfaces sont integrees sur le maillage (resolution ' + IntToStr(EffRes) + ').');
 RepAdd('');
End;

Procedure RepMass;
Var
 G : Integer;
 R : TInteg;
 K, M, TM, Cx, Cy, Cz : Real;
 TXX, TYY, TZZ, TXY, TXZ, TYZ, TAx, TAy, TAz : Real;
 Ixx, Iyy, Izz, Ixz : Real;
Begin
 RepAdd('=== MASSE ET CENTRAGE ===');
 RepAdd('Modele mince (coque) : masse surfacique = ' + F2(SkinDens) + ' kg/m2');
 RepAdd('Une masse imposee (parametre Masse kg) est repartie sur la surface.');
 RepAdd('');
 RepAdd(PadR('Composant', 18) + PadL('Masse kg', 10) + PadL('Xcg', 9) + PadL('Ycg', 9) + PadL('Zcg', 9));
 TM := 0; TXX := 0; TYY := 0; TZZ := 0; TXY := 0; TXZ := 0; TYZ := 0;
 TAx := 0; TAy := 0; TAz := 0;
 For G := 0 To GeomCount - 1 Do
  If Geoms^[G].Visible Then Begin
   If BasePartCount(Geoms^[G]) > 0 Then Begin
    IntegrateGeom(G, R);
    If R.Area < 1E-9 Then Continue;
    If Geoms^[G].Mass > 0 Then K := Geoms^[G].Mass / R.Area Else K := SkinDens;
    M := K * R.Area;
    TM := TM + M;
    TAx := TAx + K * R.Ax; TAy := TAy + K * R.Ay; TAz := TAz + K * R.Az;
    TXX := TXX + K * R.Sxx; TYY := TYY + K * R.Syy; TZZ := TZZ + K * R.Szz;
    TXY := TXY + K * R.Sxy; TXZ := TXZ + K * R.Sxz; TYZ := TYZ + K * R.Syz;
    RepAdd(PadR(Geoms^[G].Name, 18) + Num(M, 1, 10) + Num(R.Ax / R.Area, 2, 9) +
           Num(R.Ay / R.Area, 2, 9) + Num(R.Az / R.Area, 2, 9));
   End
   Else If (Geoms^[G].Kind = GT_BLANK) And (Geoms^[G].Mass > 0) Then Begin
    ComputeXforms;
    M := Geoms^[G].Mass;
    TM := TM + M;
    TAx := TAx + M * GT[G, 0]; TAy := TAy + M * GT[G, 1]; TAz := TAz + M * GT[G, 2];
    TXX := TXX + M * GT[G, 0] * GT[G, 0]; TYY := TYY + M * GT[G, 1] * GT[G, 1];
    TZZ := TZZ + M * GT[G, 2] * GT[G, 2]; TXY := TXY + M * GT[G, 0] * GT[G, 1];
    TXZ := TXZ + M * GT[G, 0] * GT[G, 2]; TYZ := TYZ + M * GT[G, 1] * GT[G, 2];
    RepAdd(PadR(Geoms^[G].Name, 18) + Num(M, 1, 10) + Num(GT[G, 0], 2, 9) +
           Num(GT[G, 1], 2, 9) + Num(GT[G, 2], 2, 9) + '  (masse ponctuelle)');
   End;
  End;
 RepAdd('');
 If TM < 1E-9 Then Begin
  RepAdd('Aucune masse a calculer.');
  RepAdd('');
  Exit;
 End;
 Cx := TAx / TM; Cy := TAy / TM; Cz := TAz / TM;
 RepAdd('Masse totale : ' + F1(TM) + ' kg');
 RepAdd('Centre de gravite : X=' + F3(Cx) + '  Y=' + F3(Cy) + '  Z=' + F3(Cz) + ' m');
 Ixx := TYY + TZZ - TM * (Cy * Cy + Cz * Cz);
 Iyy := TXX + TZZ - TM * (Cx * Cx + Cz * Cz);
 Izz := TXX + TYY - TM * (Cx * Cx + Cy * Cy);
 Ixz := -(TXZ - TM * Cx * Cz);
 RepAdd('Moments d''inertie au CG (kg.m2) :');
 RepAdd('  Ixx=' + F1(Ixx) + '  Iyy=' + F1(Iyy) + '  Izz=' + F1(Izz));
 RepAdd('  Ixz=' + F1(Ixz) + '  Ixy=' + F1(-(TXY - TM * Cx * Cy)) +
        '  Iyz=' + F1(-(TYZ - TM * Cy * Cz)));
 RepAdd('');
End;

Procedure RepPlan;
Var
 G, S : Integer;
 Sh, Sp, MAC, Tp, Sw, Tc, SArea : Real;
 Cnt : Integer;
Begin
 RepAdd('=== PLANFORME DES SURFACES PORTANTES ===');
 RepAdd('');
 Cnt := 0;
 For G := 0 To GeomCount - 1 Do
  If Geoms^[G].Kind = GT_WING Then Begin
   WingPlan(Geoms^[G], Sh, Sp, MAC, Tp, Sw, Tc);
   If Geoms^[G].Sym > 0.5 Then SArea := 2 * Sh Else SArea := Sh;
   RepAdd(Geoms^[G].Name + ' :');
   RepAdd('  Envergure b = ' + F3(Sp) + ' m    Surface S = ' + F3(SArea) + ' m2');
   RepAdd('  Allongement = ' + F2(Sp * Sp / MaxR(SArea, 1E-9)) + '    Effilement = ' + F3(Tp));
   RepAdd('  Corde racine = ' + F3(Geoms^[G].RootChord) + ' m   Corde bout = ' + F3(Tc) +
          ' m   MAC = ' + F3(MAC) + ' m');
   RepAdd('  Fleche c/4 = ' + F2(Sw) + ' deg   Sections : ' + IntToStr(Round(Geoms^[G].NSect)));
   For S := 1 To Round(Geoms^[G].NSect) Do
    RepAdd('    #' + IntToStr(S) + ' env=' + F2(Geoms^[G].SSpan[S]) + ' bout=' +
           F2(Geoms^[G].STip[S]) + ' fl=' + F1(Geoms^[G].SSweep[S]) + ' dih=' +
           F1(Geoms^[G].SDih[S]) + ' vr=' + F2(Geoms^[G].STwist[S]));
   RepAdd('');
   Inc(Cnt);
  End;
 If Cnt = 0 Then Begin RepAdd('Aucune aile dans le modele.'); RepAdd(''); End;
End;

{ Trainee parasite : retourne CD0 et ajoute le tableau au rapport }
Function RepDrag(Show: Boolean): Real;
Var
 T, P, Rho, Mu, A, V, Re, Cf, FF, Q, L, Tc, CD, Tot, Sref, Sh, Sp, MAC, Tp, Sw, Tcc, M : Real;
 W, G : Integer;
 R : TInteg;
 F, Amax, Cmp : Real;
 S : Integer;
Begin
 RepDrag := 0.0;
 ISAAtm(FlAlt, T, P, Rho, Mu, A);
 V := FlMach * A;
 If V < 1 Then V := 1;
 M := FlMach;
 W := MainWing;
 If W >= 0 Then Sref := WingArea(Geoms^[W]) Else Sref := 1;
 If Sref < 1E-6 Then Sref := 1;
 If Show Then Begin
  RepAdd('=== TRAINEE PARASITE (methode des facteurs de forme) ===');
  RepAdd('Altitude ' + F1(FlAlt) + ' m  Mach ' + F3(FlMach) + '  V=' + F1(V) + ' m/s  rho=' +
         F4(Rho) + ' kg/m3  T=' + F1(T) + ' K');
  RepAdd('Sref = ' + F3(Sref) + ' m2');
  RepAdd('');
  RepAdd(PadR('Composant', 16) + PadL('Swet', 8) + PadL('L m', 7) + PadL('Re', 11) +
         PadL('Cf', 8) + PadL('FF', 7) + PadL('Q', 5) + PadL('CD0', 9));
 End;
 Tot := 0;
 For G := 0 To GeomCount - 1 Do
  If Geoms^[G].Visible And (BasePartCount(Geoms^[G]) > 0) And
     (Geoms^[G].Kind <> GT_PROP) Then Begin
   IntegrateGeom(G, R);
   If R.Area < 1E-9 Then Continue;
   Q := 1.0;
   Case Geoms^[G].Kind Of
    GT_WING: Begin
     WingPlan(Geoms^[G], Sh, Sp, MAC, Tp, Sw, Tcc);
     L := MAC;
     Tc := (Geoms^[G].Thick + Geoms^[G].SThick[Round(Geoms^[G].NSect)]) / 200.0;
     FF := (1 + 0.6 / 0.3 * Tc + 100 * Pow(Tc, 4)) *
           MaxR(1.0, 1.34 * Pow(MaxR(M, 0.05), 0.18) * Pow(Cos(Sw * DEG), 0.28));
    End;
    GT_FUSE: Begin
     L := Geoms^[G].Len;
     Amax := 0;
     For S := 1 To Round(Geoms^[G].NStat) Do
      Amax := MaxR(Amax, 0.7854 * Geoms^[G].StW[S] * Geoms^[G].StH[S]);
     F := L / Sqrt(MaxR(4 / 3.14159265 * Amax, 1E-6));
     F := MaxR(F, 1E-3);              { garde : longueur nulle }
     FF := 1 + 60 / (F * F * F) + F / 400.0;
    End;
    GT_POD: Begin
     L := Geoms^[G].Len;
     F := L / MaxR(Geoms^[G].Diam, 1E-3);
     F := MaxR(F, 1E-3);              { garde : longueur nulle }
     FF := 1 + 0.35 / F;
     Q := 1.3;
    End;
   Else Begin
    L := Geoms^[G].Len;
    FF := 1.2; Q := 1.3;
   End;
   End;
   Re := Rho * V * L / Mu;
   Cf := 0.455 / (Pow(Log10(MaxR(Re, 1E4)), 2.58) * Pow(1 + 0.144 * M * M, 0.65));
   CD := Cf * FF * Q * R.Area / Sref;
   Tot := Tot + CD;
   If Show Then
    RepAdd(PadR(Geoms^[G].Name, 16) + Num(R.Area, 2, 8) + Num(L, 2, 7) +
           PadL(RealToStr(Re / 1E6, 2) + 'e6', 11) + Num(Cf, 5, 8) + Num(FF, 3, 7) +
           Num(Q, 1, 5) + Num(CD, 5, 9));
  End;
 Cmp := Tot * MiscDrag;
 If Show Then Begin
  RepAdd('');
  RepAdd('CD0 composants = ' + F4(Tot));
  RepAdd('Divers (' + F1(MiscDrag * 100) + ' %) = ' + F4(Cmp));
  RepAdd('CD0 total      = ' + F4(Tot + Cmp));
  RepAdd('');
 End;
 RepDrag := Tot + Cmp;
End;

{ --------------------------------------------------------------------- }
{ Aerodynamique : ligne portante de Prandtl (serie de Fourier)           }
{ --------------------------------------------------------------------- }

Function LiftingLine(Show: Boolean): Boolean;
Const
 NT = 12;
 Cols = NT + 2;
Var
 W, K, M, I : Integer;
 Mat : Array[0..NT * Cols - 1] Of Real;
 A0, A1 : Array[1..NT] Of Real;
 B, S, AR, Th, Y, C, Tw, A0L, Lam, A0s, Mu, Mach, CD0, Al, CL, CDi, Sh, Sp, Mc, Tp, Sw, Tc : Real;
 N : Integer;
 An, Sum, CLa, CL0, E5, Step : Real;
 T, P, Rho, Mus, Asd : Real;
Begin
 LiftingLine := False;
 PolOK := False;
 W := MainWing;
 If W < 0 Then Begin
  If Show Then Begin RepAdd('Aucune aile : analyse impossible.'); RepAdd(''); End;
  Exit;
 End;
 WingPlan(Geoms^[W], Sh, Sp, Mc, Tp, Sw, Tc);
 { WingPlan renvoie l'envergure totale : la demi-aile sert de base (miroir) }
 If Geoms^[W].Sym > 0.5 Then B := Sp Else B := 2 * Sp;
 S := 2 * Sh;
 If S < 1E-6 Then Exit;
 AR := B * B / S;
 Mach := MinR(FlMach, 0.9);
 For K := 1 To NT Do Begin
  Th := K * 3.14159265358979 / (2 * NT);
  Y := (B / 2) * Cos(Th);
  WingAt(Geoms^[W], Y, C, Tw, A0L, Lam);
  A0s := PI2 * Cos(Lam) / Sqrt(1 - Sqr2(Mach * Cos(Lam)));
  Mu := C * A0s / (4 * B);
  For M := 1 To NT Do Begin
   N := 2 * M - 1;
   Mat[(K - 1) * Cols + (M - 1)] := Sin(N * Th) * (Sin(Th) + N * Mu);
  End;
  Mat[(K - 1) * Cols + NT] := Mu * ((Tw - A0L) * DEG) * Sin(Th);
  Mat[(K - 1) * Cols + NT + 1] := Mu * ((1 + Tw - A0L) * DEG) * Sin(Th);
 End;
 SolveSys(NT, Mat, Cols);
 For M := 1 To NT Do Begin
  A0[M] := Mat[(M - 1) * Cols + NT];
  A1[M] := Mat[(M - 1) * Cols + NT + 1];
 End;
 CL0 := 3.14159265358979 * AR * A0[1];
 CLa := 3.14159265358979 * AR * (A1[1] - A0[1]);
 If Abs(CLa) < 1E-6 Then Exit;
 { efficacite d'envergure a alpha = 5 deg }
 Sum := 0;
 For M := 1 To NT Do Begin
  An := A0[M] + 5 * (A1[M] - A0[M]);
  Sum := Sum + (2 * M - 1) * An * An;
 End;
 An := A0[1] + 5 * (A1[1] - A0[1]);
 If Sum > 1E-12 Then E5 := An * An / Sum Else E5 := 1;
 CD0 := RepDrag(False);
 PolSref := S; PolBref := B; PolAR := AR; PolCLa := CLa;
 PolAlpha0 := -CL0 / CLa; PolE := E5; PolCD0 := CD0;
 PolN := Round(AlphaMax - AlphaMin) + 1;
 If PolN < 2 Then PolN := 2;
 If PolN > 31 Then PolN := 31;
 Step := (AlphaMax - AlphaMin) / (PolN - 1);
 For I := 0 To PolN - 1 Do Begin
  Al := AlphaMin + I * Step;
  Sum := 0;
  For M := 1 To NT Do Begin
   An := A0[M] + Al * (A1[M] - A0[M]);
   Sum := Sum + (2 * M - 1) * An * An;
  End;
  CL := 3.14159265358979 * AR * (A0[1] + Al * (A1[1] - A0[1]));
  CDi := 3.14159265358979 * AR * Sum;
  PolA[I] := Al; PolCL[I] := CL; PolCD[I] := CD0 + CDi;
 End;
 PolOK := True;
 LiftingLine := True;
 If Show Then Begin
  ISAAtm(FlAlt, T, P, Rho, Mus, Asd);
  RepAdd('=== AERODYNAMIQUE (ligne portante, aile principale : ' + Geoms^[W].Name + ') ===');
  RepAdd('Altitude ' + F1(FlAlt) + ' m   Mach ' + F3(FlMach) + '   V = ' + F1(FlMach * Asd) +
         ' m/s   q = ' + F1(0.5 * Rho * Sqr2(FlMach * Asd)) + ' Pa');
  RepAdd('Sref = ' + F3(S) + ' m2   b = ' + F3(B) + ' m   AR = ' + F2(AR));
  RepAdd('CL_alpha = ' + F4(CLa) + ' /deg  (' + F3(CLa / DEG) + ' /rad)   alpha(CL=0) = ' +
         F2(PolAlpha0) + ' deg');
  RepAdd('Efficacite d''envergure e = ' + F3(E5) + '    CD0 (parasite) = ' + F4(CD0));
  RepAdd('');
  RepAdd(PadL('alpha', 8) + PadL('CL', 9) + PadL('CD', 10) + PadL('CDi', 10) + PadL('L/D', 9));
  For I := 0 To PolN - 1 Do
   RepAdd(Num(PolA[I], 1, 8) + Num(PolCL[I], 4, 9) + Num(PolCD[I], 5, 10) +
          Num(PolCD[I] - CD0, 5, 10) + Num(PolCL[I] / MaxR(Abs(PolCD[I]), 1E-12), 2, 9));
  RepAdd('');
  RepAdd('Modele lineaire sans decrochage ; l''empennage et le fuselage ne sont pas');
  RepAdd('pris en compte dans la portance. Compressibilite : Prandtl-Glauert.');
  RepAdd('');
 End;
End;

{ --------------------------------------------------------------------- }
{ Sauvegarde / chargement du modele (.VSP, format texte)                 }
{ --------------------------------------------------------------------- }

Function SaveModel(Const FN: String): Boolean;
Var
 F : Text;
 G, I, S : Integer;
Begin
 SaveModel := False;
 Assign(F, FN);
 Rewrite(F);
 If IOResult <> 0 Then Exit;
 WriteLn(F, 'OPENVSP 1');
 WriteLn(F, 'RES ', Res);
 WriteLn(F, 'VIEW ', RealToStr(CamAz, 2), ' ', RealToStr(CamEl, 2));
 For S := 1 To MAX_AF Do
  If AFLib^[S].Used Then Begin
   WriteLn(F, 'AF ', S, ' ', AFLib^[S].Name);
   WriteLn(F, 'AFN ', AFLib^[S].NU, ' ', AFLib^[S].NL, ' ', RealToStr(AFLib^[S].Thick, 6));
   For I := 0 To AFLib^[S].NU - 1 Do
    WriteLn(F, 'U ', RealToStr(AFLib^[S].UX[I], 6), ' ', RealToStr(AFLib^[S].UZ[I], 6));
   For I := 0 To AFLib^[S].NL - 1 Do
    WriteLn(F, 'L ', RealToStr(AFLib^[S].LX[I], 6), ' ', RealToStr(AFLib^[S].LZ[I], 6));
  End;
 For G := 0 To GeomCount - 1 Do Begin
  Yield;
  WriteLn(F, 'GEOM ', Geoms^[G].Kind, ' ', Ord(Geoms^[G].Visible), ' ', Geoms^[G].Name);
  ParAll := True;
  BuildParams(Geoms^[G]);
  For I := 0 To ParN - 1 Do
   WriteLn(F, Par[I].Key, '=', RealToStr(Par[I].P^, 6));
  WriteLn(F, 'END');
 End;
 Close(F);
 ParAll := False;
 RefreshParams;
 SaveModel := True;
End;

Function SplitWord(Var S: String): String;
Var P: Integer;
Begin
 S := TrimStr(S);
 P := Pos(' ', S);
 If P = 0 Then Begin SplitWord := S; S := ''; End
 Else Begin SplitWord := Copy(S, 1, P - 1); S := TrimStr(Copy(S, P + 1, 255)); End;
End;

Function LoadModel(Const FN: String): Boolean;
Var
 F : Text;
 Line, W, Rest, Key : String;
 Cur, I, S, N, Code, Eq : Integer;
 V, V2 : Real;
 Ok : Boolean;
Begin
 LoadModel := False;
 Assign(F, FN);
 Reset(F);
 If IOResult <> 0 Then Exit;
 ReadLn(F, Line);
 If Copy(UpStr(TrimStr(Line)), 1, 7) <> 'OPENVSP' Then Begin Close(F); Exit; End;
 ClearModel;
 For S := 1 To MAX_AF Do AFLib^[S].Used := False;
 AFNext := 1;
 Cur := -1; S := 0;
 While Not Eof(F) Do Begin
  Yield;
  ReadLn(F, Line);
  Line := TrimStr(Line);
  If Line = '' Then Continue;
  Eq := Pos('=', Line);
  If (Eq > 0) And (Cur >= 0) Then Begin
   Key := Copy(Line, 1, Eq - 1);
   If ParseReal(Copy(Line, Eq + 1, 40), V) Then
    For I := 0 To ParN - 1 Do
     If Par[I].Key = Key Then Par[I].P^ := V;
   Continue;
  End;
  Rest := Line;
  W := UpStr(SplitWord(Rest));
  If W = 'RES' Then Begin
   Val(Rest, N, Code);
   If (Code = 0) And (N >= 0) And (N <= 2) Then Res := N;
  End
  Else If W = 'VIEW' Then Begin
   If ParseReal(SplitWord(Rest), V) And ParseReal(SplitWord(Rest), V2) Then Begin
    CamAz := V; CamEl := V2;
   End;
  End
  Else If W = 'AF' Then Begin
   Val(SplitWord(Rest), S, Code);
   If (Code = 0) And (S >= 1) And (S <= MAX_AF) Then Begin
    AFLib^[S].Used := True; AFLib^[S].Name := Copy(Rest, 1, 24);
    AFLib^[S].NU := 0; AFLib^[S].NL := 0; AFLib^[S].Thick := 0.1;
   End
   Else S := 0;
  End
  Else If (W = 'AFN') And (S > 0) Then Begin
   If ParseReal(SplitWord(Rest), V) And ParseReal(SplitWord(Rest), V2) Then Begin
    AFLib^[S].NU := 0; AFLib^[S].NL := 0;
    If ParseReal(SplitWord(Rest), V2) Then AFLib^[S].Thick := V2;
   End;
  End
  Else If ((W = 'U') Or (W = 'L')) And (S > 0) Then Begin
   Ok := ParseReal(SplitWord(Rest), V) And ParseReal(SplitWord(Rest), V2);
   If Ok Then
    If W = 'U' Then Begin
     If AFLib^[S].NU < MAX_AFPT Then Begin
      AFLib^[S].UX[AFLib^[S].NU] := V; AFLib^[S].UZ[AFLib^[S].NU] := V2;
      Inc(AFLib^[S].NU);
     End;
    End
    Else If AFLib^[S].NL < MAX_AFPT Then Begin
     AFLib^[S].LX[AFLib^[S].NL] := V; AFLib^[S].LZ[AFLib^[S].NL] := V2;
     Inc(AFLib^[S].NL);
    End;
  End
  Else If W = 'GEOM' Then Begin
   Val(SplitWord(Rest), N, Code);
   If (Code = 0) And (N >= 0) And (N < NUM_KIND) And (GeomCount < MAX_GEOM) Then Begin
    Cur := AddGeom(N);
    Val(SplitWord(Rest), I, Code);
    Geoms^[Cur].Visible := I <> 0;
    If Rest <> '' Then Geoms^[Cur].Name := Copy(Rest, 1, 20);
    ParAll := True;
    BuildParams(Geoms^[Cur]);
   End
   Else Cur := -1;
  End
  Else If W = 'END' Then Begin
   ParAll := False;
   Cur := -1;
  End;
 End;
 Close(F);
 ParAll := False;
 { validation }
 For I := 0 To GeomCount - 1 Do Begin
  If Round(Geoms^[I].NSect) < 1 Then Geoms^[I].NSect := 1;
  If Round(Geoms^[I].NSect) > MAX_SECT Then Geoms^[I].NSect := MAX_SECT;
  If Round(Geoms^[I].NStat) < 2 Then Geoms^[I].NStat := 2;
  If Round(Geoms^[I].NStat) > MAX_STAT Then Geoms^[I].NStat := MAX_STAT;
  If Round(Geoms^[I].NBlade) < 2 Then Geoms^[I].NBlade := 2;
  If Round(Geoms^[I].NBlade) > 8 Then Geoms^[I].NBlade := 8;
  If Round(Geoms^[I].Parent) > GeomCount Then Geoms^[I].Parent := 0;
  If (Round(Geoms^[I].AFSrc) > MAX_AF) Or (Round(Geoms^[I].AFSrc) < 0) Then
   Geoms^[I].AFSrc := 0;
 End;
 ModelName := FN;
 If GeomCount > 0 Then Sel := 0 Else Sel := -1;
 CurTab := 0; CurGrp := 1;
 RefreshParams;
 MeshDirty := True;
 LoadModel := True;
End;

{ --------------------------------------------------------------------- }
{ Exportations                                                           }
{ --------------------------------------------------------------------- }

Function SameVert(A, B: Integer): Boolean;
Begin
 SameVert := (MV^[A].X = MV^[B].X) And (MV^[A].Y = MV^[B].Y) And (MV^[A].Z = MV^[B].Z);
End;

Function ExportSTL(Const FN: String): Boolean;
Var
 F : Text;
 Q, K : Integer;
 Idx : Array[0..3] Of Word;
 Tri : Array[0..1, 0..2] Of Integer;
 T, V : Integer;
 Nx, Ny, Nz : Real;
Begin
 ExportSTL := False;
 If MeshDirty Then BuildMesh;
 Assign(F, FN);
 Rewrite(F);
 If IOResult <> 0 Then Exit;
 WriteLn(F, 'solid openvsp');
 For Q := 0 To NQ - 1 Do Begin
  Yield;
  Idx[0] := MQ^[Q].A; Idx[1] := MQ^[Q].B; Idx[2] := MQ^[Q].C; Idx[3] := MQ^[Q].D;
  Tri[0, 0] := 0; Tri[0, 1] := 1; Tri[0, 2] := 2;
  Tri[1, 0] := 0; Tri[1, 1] := 2; Tri[1, 2] := 3;
  For T := 0 To 1 Do Begin
   If SameVert(Idx[Tri[T, 0]], Idx[Tri[T, 1]]) Or SameVert(Idx[Tri[T, 1]], Idx[Tri[T, 2]]) Or
      SameVert(Idx[Tri[T, 0]], Idx[Tri[T, 2]]) Then Continue;
   Nx := MQ^[Q].NX / 127.0; Ny := MQ^[Q].NY / 127.0; Nz := MQ^[Q].NZ / 127.0;
   WriteLn(F, ' facet normal ', RealToStr(Nx, 4), ' ', RealToStr(Ny, 4), ' ', RealToStr(Nz, 4));
   WriteLn(F, '  outer loop');
   For K := 0 To 2 Do Begin
    V := Idx[Tri[T, K]];
    WriteLn(F, '   vertex ', RealToStr(MV^[V].X / 1000.0, 4), ' ',
            RealToStr(MV^[V].Y / 1000.0, 4), ' ', RealToStr(MV^[V].Z / 1000.0, 4));
   End;
   WriteLn(F, '  endloop');
   WriteLn(F, ' endfacet');
  End;
 End;
 WriteLn(F, 'endsolid openvsp');
 Close(F);
 ExportSTL := True;
End;

Function ExportOBJ(Const FN: String): Boolean;
Var
 F : Text;
 I, Q, LastG : Integer;
Begin
 ExportOBJ := False;
 If MeshDirty Then BuildMesh;
 Assign(F, FN);
 Rewrite(F);
 If IOResult <> 0 Then Exit;
 WriteLn(F, '# OpenVSP (Avionix) - ', ModelName);
 For I := 0 To NV - 1 Do
  WriteLn(F, 'v ', RealToStr(MV^[I].X / 1000.0, 4), ' ', RealToStr(MV^[I].Y / 1000.0, 4),
          ' ', RealToStr(MV^[I].Z / 1000.0, 4));
 LastG := -1;
 For Q := 0 To NQ - 1 Do Begin
  Yield;
  If MQ^[Q].G <> LastG Then Begin
   LastG := MQ^[Q].G;
   WriteLn(F, 'g ', Geoms^[LastG].Name);
  End;
  If MQ^[Q].F = 2 Then
   WriteLn(F, 'f ', MQ^[Q].A + 1, ' ', MQ^[Q].B + 1, ' ', MQ^[Q].C + 1)
  Else
   WriteLn(F, 'f ', MQ^[Q].A + 1, ' ', MQ^[Q].B + 1, ' ', MQ^[Q].C + 1, ' ', MQ^[Q].D + 1);
 End;
 Close(F);
 ExportOBJ := True;
End;

{ Exportation "degenere" : une ligne par section de chaque composant }
Function ExportCSV(Const FN: String): Boolean;
Var
 F : Text;
 G, I, J, NU, NVv : Integer;
 Caps : Boolean;
 X, Y, Z, Cx, Cy, Cz, MinY, MaxY, MinZ, MaxZ, MinX, MaxX : Real;
Begin
 ExportCSV := False;
 Assign(F, FN);
 Rewrite(F);
 If IOResult <> 0 Then Exit;
 ComputeXforms;
 EffRes := Res;
 WriteLn(F, 'geom,type,station,xc,yc,zc,xmin,xmax,width,height');
 For G := 0 To GeomCount - 1 Do
  If BasePartCount(Geoms^[G]) > 0 Then Begin
   PartDims(Geoms^[G], 0, NU, NVv, Caps);
   If NVv < 1 Then Continue;
   For I := 0 To NU - 1 Do Begin
    Yield;
    PrepRing(Geoms^[G], 0, I, NU);
    Cx := 0; Cy := 0; Cz := 0;
    MinX := 1E9; MaxX := -1E9; MinY := 1E9; MaxY := -1E9; MinZ := 1E9; MaxZ := -1E9;
    For J := 0 To NVv - 1 Do Begin
     RingPoint(Geoms^[G], 0, J, NVv, X, Y, Z);
     ToWorld(G, False, X, Y, Z);
     Cx := Cx + X; Cy := Cy + Y; Cz := Cz + Z;
     If X < MinX Then MinX := X; If X > MaxX Then MaxX := X;
     If Y < MinY Then MinY := Y; If Y > MaxY Then MaxY := Y;
     If Z < MinZ Then MinZ := Z; If Z > MaxZ Then MaxZ := Z;
    End;
    WriteLn(F, Geoms^[G].Name, ',', KindName(Geoms^[G].Kind), ',', I, ',',
            RealToStr(Cx / NVv, 4), ',', RealToStr(Cy / NVv, 4), ',', RealToStr(Cz / NVv, 4), ',',
            RealToStr(MinX, 4), ',', RealToStr(MaxX, 4), ',',
            RealToStr(MaxY - MinY, 4), ',', RealToStr(MaxZ - MinZ, 4));
   End;
  End;
 Close(F);
 ExportCSV := True;
End;


{ --------------------------------------------------------------------- }
{ Actions                                                               }
{ --------------------------------------------------------------------- }

Procedure Touch;
Begin
 MeshDirty := True; NeedView := True; NeedPanel := True; Modified := True;
End;

Procedure ModelLoaded;
Begin
 Modified := False;
 MeshDirty := True;
 ViewName := 'Libre';
 ComputeView;
 BuildMesh;
 FitView;
 UndoValid := False;
 NeedAll := True;
End;

Function BaseName(Const S: String): String;
Var P: Integer; T: String;
Begin
 T := S;
 P := Pos('.', T);
 If P > 0 Then T := Copy(T, 1, P - 1);
 If T = '' Then T := 'MODELE';
 BaseName := T;
End;

Function ConfirmDiscard: Boolean;
Begin
 If Modified Then ConfirmDiscard := Confirm('Modifications non enregistr'#130'es', 'Abandonner les modifications ?')
 Else ConfirmDiscard := True;
End;

Procedure DoSaveAs;
Var FN: String;
Begin
 FN := BaseName(ModelName) + '.VSP';
 If FileDialogEx('Enregistrer sous', 'VSP', FN, True) Then Begin
  If Pos('.', FN) = 0 Then FN := FN + '.VSP';
  If SaveModel(FN) Then Begin
   ModelName := FN; Modified := False;
   StatusMsg := 'Enregistr'#130' : ' + FN;
  End
  Else ShowMessage('Erreur', 'Impossible d'''#130'crire ' + FN);
 End;
End;

Procedure DoSave;
Begin
 If ModelName = '' Then DoSaveAs
 Else If SaveModel(ModelName) Then Begin
  Modified := False; StatusMsg := 'Enregistr'#130' : ' + ModelName;
 End
 Else ShowMessage('Erreur', 'Impossible d'''#130'crire ' + ModelName);
End;

Procedure DoExport(Kind: Integer);
Var FN, Ext: String; Ok: Boolean;
Begin
 Ext := '.STL';
 Case Kind Of
  2: Ext := '.OBJ';
  3: Ext := '.CSV';
 End;
 FN := BaseName(ModelName) + Ext;
 If Not InputString('Exporter', 'Nom du fichier :', FN) Then Exit;
 If FN = '' Then Exit;
 If Pos('.', FN) = 0 Then FN := FN + Ext;
 Case Kind Of
  2: Ok := ExportOBJ(FN);
  3: Ok := ExportCSV(FN);
 Else Ok := ExportSTL(FN);
 End;
 If Ok Then StatusMsg := 'Export'#130' : ' + FN
 Else ShowMessage('Erreur', 'Exportation impossible');
End;

Procedure DoImportPRO;
Var FN: String; Slot: Integer;
Begin
 FN := '';
 If Not FileDialog('Importer un profil (.PRO)', 'PRO', FN) Then Exit;
 Slot := LoadPRO(FN);
 If Slot = 0 Then Begin
  ShowMessage('Erreur', 'Profil invalide : ' + FN);
  Exit;
 End;
 If (Sel >= 0) And (Geoms^[Sel].Kind = GT_WING) Then Begin
  PushUndo;
  Geoms^[Sel].AFSrc := Slot;
  Geoms^[Sel].Thick := AFLib^[Slot].Thick * 100;
  Touch;
  RefreshParams;
  ShowMessage('Profil import'#130, AFLib^[Slot].Name + '|Appliqu'#130' '#133' l''aile ' + Geoms^[Sel].Name +
   '|'#144'paisseur ' + F1(AFLib^[Slot].Thick * 100) + ' %');
 End
 Else
  ShowMessage('Profil import'#130, AFLib^[Slot].Name + '|S'#130'lectionnez une aile puis choisissez|le profil dans l''onglet Prof.');
End;

Procedure DoAddGeom(K: Integer);
Var I: Integer;
Begin
 If GeomCount >= MAX_GEOM Then Begin
  ShowMessage('Limite', 'Nombre maximal de g'#130'om'#130'tries atteint');
  Exit;
 End;
 PushUndo;
 I := AddGeom(K);
 If I >= 0 Then Begin
  SelectGeom(I);
  Touch;
  If GeomCount = 1 Then Begin BuildMesh; FitView; End;
 End;
End;

Procedure DoDup;
Var I: Integer;
Begin
 If (Sel < 0) Or (GeomCount >= MAX_GEOM) Then Exit;
 PushUndo;
 I := GeomCount;
 Geoms^[I] := Geoms^[Sel];
 Geoms^[I].Name := UniqueName(Geoms^[Sel].Kind);
 Inc(GeomCount);
 SelectGeom(I);
 Touch;
End;

Procedure DoDelete;
Begin
 If (Sel < 0) Or (Sel >= GeomCount) Then Exit;
 If Not Confirm('Supprimer', 'Supprimer ' + Geoms^[Sel].Name + ' ?') Then Exit;
 PushUndo;
 DeleteGeom(Sel);
 If Sel < 0 Then Begin ParN := 0; VisN := 0; End Else SelectGeom(Sel);
 Touch;
End;

Procedure DoRename;
Var S: String;
Begin
 If (Sel < 0) Or (Sel >= GeomCount) Then Exit;
 S := Geoms^[Sel].Name;
 If InputString('Renommer', 'Nouveau nom :', S) Then
  If S <> '' Then Begin
   PushUndo;
   Geoms^[Sel].Name := Copy(S, 1, 20);
   NeedPanel := True;
  End;
End;

Procedure DoUndo;
Begin
 If Not UndoValid Then Exit;
 Move(UndoBuf^, Geoms^, SizeOf(TGeomArr));
 GeomCount := UndoCount;
 Sel := UndoSel;
 If Sel >= GeomCount Then Sel := GeomCount - 1;
 UndoValid := False;
 If Sel >= 0 Then RefreshParams Else Begin ParN := 0; VisN := 0; End;
 Touch;
End;

Procedure DoNew;
Begin
 If Not ConfirmDiscard Then Exit;
 ClearModel;
 ParN := 0; VisN := 0;
 ModelLoaded;
 StatusMsg := 'Nouveau mod'#138'le';
End;

Procedure DoOpen;
Var FN: String;
Begin
 If Not ConfirmDiscard Then Exit;
 FN := '';
 If FileDialog('Ouvrir un mod'#138'le', 'VSP', FN) Then Begin
  If LoadModel(FN) Then Begin
   ModelLoaded; StatusMsg := 'Ouvert : ' + FN;
  End
  Else ShowMessage('Erreur', 'Fichier invalide : ' + FN);
 End;
End;

Procedure DoQuit;
Begin
 If ConfirmDiscard Then Begin
  Running := False;
  If OsClient <> 0 Then Dummy := WinPostMsg(OsClient, WM_QUIT, 0, 0);
 End;
End;

{ les cinq questions de la version DOS dans une seule boite ; les
  valeurs sont bornees dans le meme ordre (Alpha maximal depend de Alpha
  minimal) ; une valeur invalide arrete comme dans la version DOS }
Procedure DoConditions;
Var V: Real; K: Integer;
Begin
 InN := 5;
 InLbl[0] := 'Altitude (m, 0..20000) :';        InVal[0] := RealEdit(FlAlt);
 InLbl[1] := 'Mach (0.05..0.9) :';              InVal[1] := RealEdit(FlMach);
 InLbl[2] := 'Alpha minimal (deg) :';           InVal[2] := RealEdit(AlphaMin);
 InLbl[3] := 'Alpha maximal (deg) :';           InVal[3] := RealEdit(AlphaMax);
 InLbl[4] := 'Masse surfacique (kg/m2) :';      InVal[4] := RealEdit(SkinDens);
 If Not InDialog('Conditions de vol') Then Exit;
 For K := 0 To 4 Do Begin
  If Not ParseReal(InVal[K], V) Then Begin
   ShowMessage('Erreur', 'Valeur num'#130'rique invalide|' + InLbl[K]);
   Exit;
  End;
  Case K Of
   0: FlAlt := Clamp(V, 0, 20000);
   1: FlMach := Clamp(V, 0.05, 0.9);
   2: AlphaMin := Clamp(V, -20, 25);
   3: AlphaMax := Clamp(V, AlphaMin + 2, 30);
   4: SkinDens := Clamp(V, 0.1, 200);
  End;
 End;
 StatusMsg := 'Conditions de vol mises '#133' jour';
End;

Procedure DoReport;
Var FN: String;
Begin
 RepClear;
 RepAdd('OPENVSP (Avionix) - Rapport complet : ' + ModelName);
 RepAdd('');
 RepCompGeom;
 RepPlan;
 RepMass;
 RepDrag(True);
 LiftingLine(True);
 FN := BaseName(ModelName) + '.TXT';
 If InputString('Rapport complet', 'Enregistrer sous :', FN) Then
  If FN <> '' Then Begin
   RepSave(FN);
   StatusMsg := 'Rapport : ' + FN;
  End;
End;

Procedure ShowKeys;
Begin
 RepClear;
 RepAdd('=== TOUCHES ET SOURIS ===');
 RepAdd('');
 RepAdd('Souris (vue 3D)   gauche : tourner    droite : zoom    milieu : d'#130'placer');
 RepAdd('                  clic sur un objet : le s'#130'lectionner');
 RepAdd('Panneau gauche    clic sur le curseur : valeur ; clic sur le nombre : saisie');
 RepAdd('                  clic sur l''oeil : visible/masqu'#130);
 RepAdd('                  bouton Ajout : menu des g'#130'om'#130'tries');
 RepAdd('');
 RepAdd('Fl'#138'ches           rotation de la vue');
 RepAdd('+ / - , PgPr'#130'c/PgSuiv zoom     Orig. ou F : ajuster la vue');
 RepAdd('1 Dessus  2 Dessous  3 Face  4 Arri'#138're  5 Gauche  6 Droite  7 Iso');
 RepAdd('W fil de fer   H lignes cach'#130'es   D ombr'#130'e   M maillage');
 RepAdd('A axes   G grille   S sym'#130'trie   V visible');
 RepAdd('F2 renommer    Suppr supprimer    Ctrl+D dupliquer    Ctrl+Z annuler');
 RepAdd('Ctrl+N nouveau   Ctrl+O ouvrir   Ctrl+S enregistrer');
 RepAdd('Tab               clavier vers les param'#138'tres :');
 RepAdd('                  Haut/Bas choisir, Gauche/Droite modifier, Entr'#130'e saisir');
 RepAdd('Alt ou F10        barre de menus (Alt+F Fichier, Alt+V Vue...)');
 RepAdd('Echap             quitte les param'#138'tres / quitte le programme');
 RepAdd('');
 RepAdd('Formats : .VSP (mod'#138'le, texte)  .PRO (profils d''aile, comme SOUFFLE)');
 RepAdd('Exemples : fichiers *.VSP du CD (338 avions)');
 ShowReport('Aide - Touches');
End;

Procedure DoAction(Act: Integer);
Var Slot: Integer;
Begin
 StatusMsg := '';
 Case Act Of
  ACT_NEW:    DoNew;
  ACT_OPEN:   DoOpen;
  ACT_SAVE:   DoSave;
  ACT_SAVEAS: DoSaveAs;
  ACT_EX1:    Begin
   If ConfirmDiscard Then Begin PushUndo; ExampleLight; ParAll := False; RefreshParams; ModelLoaded; End;
  End;
  ACT_EX2:    Begin
   If ConfirmDiscard Then Begin PushUndo; ExampleJet; ParAll := False; RefreshParams; ModelLoaded; End;
  End;
  ACT_IMPORT: DoImportPRO;
  ACT_EXSTL:  DoExport(1);
  ACT_EXOBJ:  DoExport(2);
  ACT_EXCSV:  DoExport(3);
  ACT_QUIT:   DoQuit;
  ACT_UNDO:   DoUndo;
  ACT_DUP:    DoDup;
  ACT_DEL:    DoDelete;
  ACT_RENAME: DoRename;
  ACT_SYM:    If Sel >= 0 Then Begin
   PushUndo;
   If Geoms^[Sel].Sym > 0.5 Then Geoms^[Sel].Sym := 0 Else Geoms^[Sel].Sym := 1;
   RefreshParams; Touch;
  End;
  ACT_VISIBLE: If Sel >= 0 Then Begin
   PushUndo; Geoms^[Sel].Visible := Not Geoms^[Sel].Visible; Touch;
  End;
  ACT_HIDEALL: Begin
   PushUndo;
   For Slot := 0 To GeomCount - 1 Do Geoms^[Slot].Visible := False;
   Touch;
  End;
  ACT_SHOWALL: Begin
   PushUndo;
   For Slot := 0 To GeomCount - 1 Do Geoms^[Slot].Visible := True;
   Touch;
  End;
  ACT_ADD..ACT_ADD + NUM_KIND - 1: DoAddGeom(Act - ACT_ADD);
  ACT_WIRE:   Begin RenderMode := RM_WIRE; NeedView := True; NeedPanel := True; End;
  ACT_HIDDEN: Begin RenderMode := RM_HIDDEN; NeedView := True; End;
  ACT_SHADED: Begin RenderMode := RM_SHADED; NeedView := True; End;
  ACT_AXES:   Begin ShowAxes := Not ShowAxes; NeedAll := True; End;
  ACT_GRID:   Begin ShowGrid := Not ShowGrid; NeedAll := True; End;
  ACT_MESH:   Begin Res := (Res + 1) Mod 3; MeshDirty := True; NeedAll := True; End;
  ACT_MESH0..ACT_MESH2: Begin Res := Act - ACT_MESH0; MeshDirty := True; NeedAll := True; End;
  ACT_VTOP:    SetView(0, 90, 'Dessus');
  ACT_VBOTTOM: SetView(0, -90, 'Dessous');
  ACT_VFRONT:  SetView(180, 0, 'Face');
  ACT_VBACK:   SetView(0, 0, 'Arri'#138're');
  ACT_VLEFT:   SetView(-90, 0, 'Gauche');
  ACT_VRIGHT:  SetView(90, 0, 'Droite');
  ACT_VISO:    SetView(-145, 25, 'Iso');
  ACT_FIT:    Begin
   If MeshDirty Then BuildMesh;
   FitView; NeedView := True;
  End;
  ACT_ZOOMIN:  Begin CamZoom := CamZoom * 1.25; NeedView := True; End;
  ACT_ZOOMOUT: Begin CamZoom := CamZoom / 1.25; NeedView := True; End;
  ACT_COMPGEOM: Begin RepClear; RepCompGeom; ShowReport('G'#130'om'#130'trie calcul'#130'e'); End;
  ACT_PLAN:     Begin RepClear; RepPlan; ShowReport('Planforme'); End;
  ACT_MASS:     Begin RepClear; RepMass; ShowReport('Masse et centrage'); End;
  ACT_DRAG:     Begin RepClear; RepDrag(True); ShowReport('Tra'#140'n'#130'e parasite'); End;
  ACT_AERO: Begin
   RepClear;
   If LiftingLine(True) Then Begin ShowReport('A'#130'rodynamique'); ShowPolar; End
   Else ShowReport('A'#130'rodynamique');
  End;
  ACT_ATMOS:  DoConditions;
  ACT_REPORT: DoReport;
  ACT_KEYS:   ShowKeys;
  ACT_ABOUT:  ShowMessage('A propos d''OpenVSP',
   'OPENVSP 1.00 - clone en Pascal|Modeleur param'#130'trique de g'#130'om'#130'trie d''avions|' +
   'Avionix - Sylvain Maltais (gladir.com)|Version Presentation Manager pour OS2-Zero|' +
   '(compil'#130'e par OS2PC)');
 End;
 NeedAll := NeedAll Or (Act < 60) Or (Act >= 80);
 If (Act >= 60) And (Act < 80) Then NeedPanel := True;
End;

{ --------------------------------------------------------------------- }
{ Souris                                                                }
{ --------------------------------------------------------------------- }

{ menu surgissant du bouton Ajout (articles du menu Geometrie) }
Procedure ShowAddPopup;
Var H0, M, K : LongInt;
Begin
 If OsClient = 0 Then Exit;
 MenuLen := 0;
 H0 := MnOpen;
 GeomItems;
 MnClose(H0, 6);
 M := WinCreateMenu(HWND_DESKTOP, LongInt(@MenuT));
 If M = 0 Then Exit;
 If GeomCount >= MAX_GEOM Then
  For K := 0 To 5 Do
   Dummy := WinSendMsg(M, MM_SETITEMATTR, (ACT_ADD + K) Or $10000, MIA_DISABLED Or (MIA_DISABLED Shl 16));
 MenuUp := 1; MenuStale := 0;
 Dummy := WinPopupMenu(OsClient, OsClient, M, 4, CLH - (BTN_Y + BTN_H), 0, 0);
End;

Procedure SliderUpdate(Mx: Integer);
Var
 K, SX1, SX2 : Integer;
 Fr, V : Real;
Begin
 If (DragRow < 0) Or (DragRow >= VisN) Then Exit;
 K := VisIdx[DragRow];
 SliderBounds(SX1, SX2);
 Fr := (Mx - (SX1 + 3)) / (SX2 - SX1 - 6);
 If Fr < 0 Then Fr := 0;
 If Fr > 1 Then Fr := 1;
 V := Par[K].Mn + Fr * (Par[K].Mx - Par[K].Mn);
 If Par[K].St > 0 Then V := Round(V / Par[K].St) * Par[K].St;
 If Abs(V - Par[K].P^) > 1E-9 Then Begin
  SetParam(K, V);
  NeedPanel := True;
  NeedView := True;
 End;
End;

Procedure EditParam(VI: Integer);
Var K: Integer; V: Real;
Begin
 If (VI < 0) Or (VI >= VisN) Then Exit;
 K := VisIdx[VI];
 If Par[K].Kind = PK_BOOL Then Begin
  PushUndo;
  If Par[K].P^ > 0.5 Then SetParam(K, 0) Else SetParam(K, 1);
  Touch;
  Exit;
 End;
 V := Par[K].P^;
 If InputReal(Par[K].Lbl, 'Valeur (' + RealToStr(Par[K].Mn, 2) + ' .. ' +
              RealToStr(Par[K].Mx, 2) + ') :', V) Then Begin
  PushUndo;
  SetParam(K, V);
  Touch;
 End;
 NeedAll := True;
End;

Procedure PanelClick(Mx, My: Integer);
Var
 H, T, K, Cnt, Row, SX1, SX2 : Integer;
Begin
 SliderBounds(SX1, SX2);
 { fleches du navigateur }
 If (My >= PANEL_Y + 1) And (My <= PANEL_Y + 18) Then Begin
  If (Mx >= PANEL_W - 44) And (Mx <= PANEL_W - 25) Then
   If BrowTop > 0 Then Begin Dec(BrowTop); NeedPanel := True; End;
  If (Mx >= PANEL_W - 22) And (Mx <= PANEL_W - 3) Then
   If BrowTop + BROW_ROWS < GeomCount Then Begin Inc(BrowTop); NeedPanel := True; End;
  Exit;
 End;
 H := BrowserHit(Mx, My);
 If H >= 0 Then Begin
  If Mx <= 16 Then Begin
   PushUndo;
   Geoms^[H].Visible := Not Geoms^[H].Visible;
   Touch;
  End
  Else Begin
   SelectGeom(H);
   NeedPanel := True; NeedView := True;
  End;
  Exit;
 End;
 If (My >= BTN_Y) And (My <= BTN_Y + BTN_H - 1) Then Begin
  If (Mx >= 4) And (Mx <= 56) Then Begin
   UpdateMenuStates;
   ShowAddPopup;
  End
  Else If (Mx >= 58) And (Mx <= 108) Then DoAction(ACT_DUP)
  Else If (Mx >= 110) And (Mx <= 160) Then DoAction(ACT_DEL)
  Else If (Mx >= 162) And (Mx <= 212) Then DoAction(ACT_RENAME);
  Exit;
 End;
 If (Sel < 0) Or (Sel >= GeomCount) Then Exit;
 T := TabHit(Mx, My);
 If T >= 0 Then Begin
  CurTab := T; ParSel := 0;
  RefreshParams;
  NeedPanel := True;
  Exit;
 End;
 If (My < PAR_Y) Then Exit;
 Row := (My - PAR_Y) Div PAR_RH;
 If Row >= PAR_ROWS Then Exit;
 If (RowOffset = 1) And (Row = 0) Then Begin
  Cnt := GrpCount(Geoms^[Sel]);
  K := (Mx - 4) Div 22 + 1;
  If (K >= 1) And (K <= Cnt) Then Begin
   CurGrp := K; RefreshParams; NeedPanel := True;
  End;
  Exit;
 End;
 Row := Row - RowOffset;
 If (Row < 0) Or (Row >= VisN) Then Exit;
 ParSel := Row;
 K := VisIdx[Row];
 If Par[K].Kind = PK_BOOL Then Begin
  EditParam(Row);
 End
 Else If Mx >= SX2 + 4 Then EditParam(Row)
 Else If Mx >= SX1 Then Begin
  PushUndo;
  DragMode := 4; DragRow := Row;
  SliderUpdate(Mx);
 End
 Else NeedPanel := True;
End;

{ etat de la souris (MouseX, MouseY, MouseButtons) mis a jour par la
  procedure de la fenetre a chaque message de la souris, puis traite
  comme dans la version DOS (glissements, clics) }
Procedure HandleMouseEvent;
Var
 Pressed, PressedR, PressedM, Moved : Boolean;
 T, Dx, Dy, PG : Integer;
Begin
 Pressed := ((MouseButtons And 1) <> 0) And ((OldMouseButtons And 1) = 0);
 PressedR := ((MouseButtons And 2) <> 0) And ((OldMouseButtons And 2) = 0);
 PressedM := ((MouseButtons And 4) <> 0) And ((OldMouseButtons And 4) = 0);
 Moved := (MouseX <> OldMouseX) Or (MouseY <> OldMouseY);

 { glissement en cours }
 If DragMode <> 0 Then Begin
  Dx := MouseX - DragX; Dy := MouseY - DragY;
  Case DragMode Of
   1: If (MouseButtons And 1) <> 0 Then Begin
       If (Dx <> 0) Or (Dy <> 0) Then Begin
        CamAz := CamAz - Dx * 0.5;
        CamEl := CamEl + Dy * 0.5;
        If CamEl > 90 Then CamEl := 90;
        If CamEl < -90 Then CamEl := -90;
        ViewName := 'Libre';
        ComputeView;
        NeedView := True;
        If (Abs(MouseX - DragStartX) > 3) Or (Abs(MouseY - DragStartY) > 3) Then DragMoved := True;
       End;
      End
      Else Begin
       If Not DragMoved Then Begin
        PG := PickGeom(DragStartX, DragStartY);
        If PG >= 0 Then Begin SelectGeom(PG); NeedPanel := True; End;
       End;
       DragMode := 0; NeedView := True;
      End;
   2: If (MouseButtons And 2) <> 0 Then Begin
       If Dy <> 0 Then Begin
        CamZoom := CamZoom * Exp(-Dy * 0.01);
        If CamZoom < 0.05 Then CamZoom := 0.05;
        If CamZoom > 20000 Then CamZoom := 20000;
        NeedView := True;
       End;
      End
      Else Begin DragMode := 0; NeedView := True; End;
   3: If (MouseButtons And 4) <> 0 Then Begin
       If (Dx <> 0) Or (Dy <> 0) Then Begin
        CamPX := CamPX + Dx; CamPY := CamPY + Dy;
        NeedView := True;
       End;
      End
      Else Begin DragMode := 0; NeedView := True; End;
   4: If (MouseButtons And 1) <> 0 Then Begin
       If Moved Then SliderUpdate(MouseX);
      End
      Else Begin DragMode := 0; NeedView := True; NeedPanel := True; End;
  End;
  DragX := MouseX; DragY := MouseY;
  OldMouseX := MouseX; OldMouseY := MouseY; OldMouseButtons := MouseButtons;
  Exit;
 End;

 If Pressed Or PressedR Or PressedM Then Begin
  If MouseY < PANEL_Y Then Begin
   If Pressed Then Begin
    T := ToolbarHit(MouseX, MouseY);
    If T >= 0 Then Begin
     OldMouseButtons := MouseButtons;
     DoAction(TbAct[T]);
    End;
   End;
  End
  Else If (MouseX < PANEL_W) And (MouseY < ST_Y) Then Begin
   If Pressed Then PanelClick(MouseX, MouseY);
  End
  Else If (MouseX >= VX1) And (MouseX <= VX2) And (MouseY >= VY1) And (MouseY <= VY2) Then Begin
   DragX := MouseX; DragY := MouseY;
   DragStartX := MouseX; DragStartY := MouseY;
   DragMoved := False;
   If Pressed Then DragMode := 1
   Else If PressedR Then DragMode := 2
   Else DragMode := 3;
  End;
 End;
 OldMouseX := MouseX; OldMouseY := MouseY; OldMouseButtons := MouseButtons;
End;

{ --------------------------------------------------------------------- }
{ Clavier                                                               }
{ --------------------------------------------------------------------- }

Procedure StepParam(Dir: Integer);
Var K: Integer; V, St: Real;
Begin
 If (ParSel < 0) Or (ParSel >= VisN) Then Exit;
 K := VisIdx[ParSel];
 St := Par[K].St;
 If St <= 0 Then St := 1;
 V := Par[K].P^ + Dir * St;
 PushUndo;
 SetParam(K, V);
 Touch;
End;

Procedure ArrowKey(Vk: LongInt);
Begin
 Case Vk Of
  VK_UP: If ParFocus Then Begin
          If ParSel > 0 Then Dec(ParSel);
          NeedPanel := True;
         End
         Else Begin CamEl := CamEl + 5; If CamEl > 90 Then CamEl := 90; ViewName := 'Libre'; ComputeView; NeedView := True; End;
  VK_DOWN: If ParFocus Then Begin
          If ParSel < VisN - 1 Then Inc(ParSel);
          NeedPanel := True;
         End
         Else Begin CamEl := CamEl - 5; If CamEl < -90 Then CamEl := -90; ViewName := 'Libre'; ComputeView; NeedView := True; End;
  VK_LEFT: If ParFocus Then StepParam(-1)
         Else Begin CamAz := CamAz + 5; ViewName := 'Libre'; ComputeView; NeedView := True; End;
  VK_RIGHT: If ParFocus Then StepParam(1)
         Else Begin CamAz := CamAz - 5; ViewName := 'Libre'; ComputeView; NeedView := True; End;
 End;
End;

{ touches de la version DOS ; False : touche laissee a PM (Alt+lettre
  et F10 pour la barre de menus, Alt+F4...) }
Function KeyChar(Mp1, Mp2 : LongInt) : Boolean;
Var Fl, Ch, Vk : LongInt;
Begin
 KeyChar := True;
 Fl := Lo16(Mp1); Ch := Lo16(Mp2) And 255; Vk := Hi16(Mp2);
 If (Fl And KC_KEYUP) <> 0 Then Begin KeyChar := False; Exit; End;
 If (Fl And KC_ALT) <> 0 Then Begin KeyChar := False; Exit; End;
 If (Fl And KC_CTRL) <> 0 Then Begin
  Case Ch Of
   14, Ord('n'), Ord('N'): DoAction(ACT_NEW);
   15, Ord('o'), Ord('O'): DoAction(ACT_OPEN);
   19, Ord('s'), Ord('S'): DoAction(ACT_SAVE);
   26, Ord('z'), Ord('Z'): DoAction(ACT_UNDO);
   4, Ord('d'), Ord('D'):  DoAction(ACT_DUP);
  Else KeyChar := False;
  End;
  Exit;
 End;
 If (Fl And KC_VIRTUALKEY) <> 0 Then Begin
  Case Vk Of
   VK_F1 :       Begin DoAction(ACT_KEYS); Exit; End;
   VK_F1 + 1 :   Begin DoAction(ACT_RENAME); Exit; End;
   VK_DELETE :   Begin DoAction(ACT_DEL); Exit; End;
   VK_HOME :     Begin DoAction(ACT_FIT); Exit; End;
   VK_PAGEUP :   Begin DoAction(ACT_ZOOMIN); Exit; End;
   VK_PAGEDOWN : Begin DoAction(ACT_ZOOMOUT); Exit; End;
   VK_UP, VK_DOWN, VK_LEFT, VK_RIGHT : Begin ArrowKey(Vk); Exit; End;
   VK_ESC : Begin
     If ParFocus Then Begin ParFocus := False; NeedPanel := True; End
     Else DoQuit;
     Exit;
    End;
   VK_TAB, VK_BACKTAB : Begin ParFocus := Not ParFocus; NeedPanel := True; Exit; End;
   VK_ENTER, VK_NEWLINE : Begin If ParFocus Then EditParam(ParSel); Exit; End;
  End;
 End;
 If ((Fl And KC_CHAR) <> 0) And (Ch > 0) Then Begin
  Case Chr(Ch) Of
   '+', '=': DoAction(ACT_ZOOMIN);
   '-', '_': DoAction(ACT_ZOOMOUT);
   '1': DoAction(ACT_VTOP);
   '2': DoAction(ACT_VBOTTOM);
   '3': DoAction(ACT_VFRONT);
   '4': DoAction(ACT_VBACK);
   '5': DoAction(ACT_VLEFT);
   '6': DoAction(ACT_VRIGHT);
   '7': DoAction(ACT_VISO);
   'w', 'W': DoAction(ACT_WIRE);
   'h', 'H': DoAction(ACT_HIDDEN);
   'd', 'D': DoAction(ACT_SHADED);
   'a', 'A': DoAction(ACT_AXES);
   'g', 'G': DoAction(ACT_GRID);
   'm', 'M': DoAction(ACT_MESH);
   's', 'S': DoAction(ACT_SYM);
   'v', 'V': DoAction(ACT_VISIBLE);
   'f', 'F': DoAction(ACT_FIT);
  Else
   KeyChar := False;
  End;
  Exit;
 End;
 KeyChar := False;
End;

{ --------------------------------------------------------------------- }
{ Procedure de la fenetre principale                                    }
{ --------------------------------------------------------------------- }

Var
 MousePend : Boolean;

{ une commande, une touche ou un clic : traitement (Busy mis : les
  messages distribues pendant un long calcul sont ignores), puis dessin
  de ce qui a change }
Procedure AfterInput;
Begin
 Inc(Busy);
 Refresh;
 Dec(Busy);
 If (QuitReq <> 0) And (Busy = 0) And (InDlg = 0) Then Begin
  QuitReq := 0;
  Inc(Busy);
  DoAction(ACT_QUIT);
  Dec(Busy);
  Refresh;
 End;
End;

Procedure RunAction(Act : LongInt);
Begin
 If Busy > 0 Then Exit;
 Inc(Busy);
 DoAction(Act);
 Dec(Busy);
 AfterInput;
End;

Procedure MouseMsg(Msg, Mp1 : LongInt);
Var X, Y : LongInt;
Begin
 X := S16(Lo16(Mp1)); Y := CLH - 1 - S16(Hi16(Mp1));
 MouseX := X; MouseY := Y;
 Case Msg Of
  WM_BUTTON1DOWN, WM_BUTTON1DBLCLK : MouseButtons := MouseButtons Or 1;
  WM_BUTTON1UP : MouseButtons := MouseButtons And Not 1;
  WM_BUTTON2DOWN, WM_BUTTON2DBLCLK : MouseButtons := MouseButtons Or 2;
  WM_BUTTON2UP : MouseButtons := MouseButtons And Not 2;
  WM_BUTTON3DOWN, WM_BUTTON3DBLCLK : MouseButtons := MouseButtons Or 4;
  WM_BUTTON3UP : MouseButtons := MouseButtons And Not 4;
 End;
 If (Msg = WM_BUTTON1DOWN) Or (Msg = WM_BUTTON2DOWN) Or (Msg = WM_BUTTON3DOWN) Or
    (Msg = WM_BUTTON1DBLCLK) Or (Msg = WM_BUTTON2DBLCLK) Or (Msg = WM_BUTTON3DBLCLK) Then
 Begin
  Dummy := WinSetFocus(HWND_DESKTOP, OsClient);
  If Busy = 0 Then Dummy := WinSetCapture(HWND_DESKTOP, OsClient);
 End;
 If (MouseButtons = 0) And (WinQueryCapture(HWND_DESKTOP) = OsClient) Then
  Dummy := WinSetCapture(HWND_DESKTOP, 0);
 If Busy > 0 Then Begin MousePend := True; Exit; End;
 MousePend := False;
 Inc(Busy);
 HandleMouseEvent;
 Dec(Busy);
 AfterInput;
End;

Procedure TimerTick;
Begin
 If (Busy > 0) Or (InDlg > 0) Then Exit;
 If MousePend Then MouseMsg(WM_MOUSEMOVE, (MouseX And $FFFF) Or (((CLH - 1 - MouseY) And $FFFF) Shl 16));
 If QuitReq <> 0 Then AfterInput;
 If (Pending <> 0) And CanShow Then Begin
  ShowRg := RG_ALL;
  ShowFrame;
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
    BlitRegions(Hps, RG_ALL);
    Dummy := WinEndPaint(Hps);
   End;
  WM_TIMER : If Lo16(Mp1) = 1 Then TimerTick;
  WM_CHAR :
   If Busy > 0 Then ClientProc := 1
   Else Begin
    Inc(Busy);
    If KeyChar(Mp1, Mp2) Then ClientProc := 1
    Else ClientProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
    Dec(Busy);
    AfterInput;
   End;
  WM_COMMAND : RunAction(Lo16(Mp1));
  WM_INITMENU :
   Begin
    MenuUp := 1; MenuStale := 0;
    UpdateMenuStates;
   End;
  WM_MENUEND :
   Begin
    MenuUp := 0;
    Pending := 1;
    MouseButtons := 0; OldMouseButtons := 0;
   End;
  WM_MOUSEMOVE, WM_BUTTON1DOWN, WM_BUTTON1UP, WM_BUTTON1DBLCLK,
  WM_BUTTON2DOWN, WM_BUTTON2UP, WM_BUTTON2DBLCLK,
  WM_BUTTON3DOWN, WM_BUTTON3UP, WM_BUTTON3DBLCLK :
   Begin
    MouseMsg(Msg, Mp1);
    ClientProc := 1;
   End;
  WM_USER :
   If StatusMsg <> '' Then Begin
    Dummy := PmBox('OpenVSP', StatusMsg, MB_OK Or MB_ICONEXCLAMATION);
   End;
  WM_CLOSE :
   If Busy > 0 Then QuitReq := 1
   Else RunAction(ACT_QUIT);
 Else
  ClientProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
 End;
End;

{ --------------------------------------------------------------------- }
{ Initialisation                                                        }
{ --------------------------------------------------------------------- }

Procedure AllocAll;
Begin
 New(Geoms); New(UndoBuf); New(AFLib);
 New(MV); New(MQ); New(PSX); New(PSY); New(PSZ); New(QDep); New(QOrd);
 FillChar(Geoms^, SizeOf(TGeomArr), 0);
 FillChar(UndoBuf^, SizeOf(TGeomArr), 0);
 FillChar(AFLib^, SizeOf(TAFLib), 0);
End;

{ valeurs initiales de la version DOS (Initialize) }
Procedure InitState;
Begin
 ScreenWidth := CLW; ScreenHeight := CLH;
 VX1 := PANEL_W + 3; VY1 := PANEL_Y + 2;
 VX2 := CLW - 3; VY2 := ST_Y - 3;
 InitToolbar;
 Res := 1; RenderMode := RM_SHADED;
 ShowAxes := True; ShowGrid := True; ShowSel := True;
 CamAz := -145; CamEl := 25; CamZoom := 40; CamPX := 0; CamPY := 0;
 ViewName := 'Iso';
 ComputeView;
 FlAlt := 1000; FlMach := 0.2; AlphaMin := -4; AlphaMax := 16;
 MiscDrag := 0.10; SkinDens := 3.0;
 AFNext := 1; PolOK := False;
 DragMode := 0; DragRow := -1;
 Running := True; NeedAll := True; StatusMsg := '';
 MouseButtons := 0; OldMouseButtons := 0; OldMouseX := 0; OldMouseY := 0;
 MouseX := 0; MouseY := 0;
 CurTab := 0; CurGrp := 1; ParSel := 0; ParFocus := False; ParAll := False;
 UndoValid := False; Modified := False;
 GeomCount := 0; Sel := -1; BrowTop := 0; NV := 0; NQ := 0;
 ModelName := '';
 SelectFb(@Fb, CLW, CLH);
 FullView;
 TxN := 0; ShowRg := 0;
End;

{ --------------------------------------------------------------------- }
{ Essais (/TEST) : resultat sur COM1                                    }
{ --------------------------------------------------------------------- }
{ Les lignes M, G et R sont celles du banc d'essai de la version DOS     }
{ compilee par Free Pascal sous Linux (memes calculs, meme texte) : on   }
{ compare les deux sorties ligne par ligne.                             }

Var
 TOk, TTot : LongInt;

Procedure TCheck(Good : Boolean; S : String);
Begin
 Inc(TTot);
 If Good Then Begin Inc(TOk); Log('OPENVSP : TEST' + IntToStr(TTot) + ' ' + S + ' : correct'); End
 Else Log('OPENVSP : TEST' + IntToStr(TTot) + ' ' + S + ' : FAUX');
End;

Procedure TDump;
Var K : Integer;
Begin
 For K := 0 To RepN - 1 Do Log('R ' + Rep[K]);
 RepClear;
End;

{ sortie du banc d'essai Linux pour le modele en memoire }
Procedure TModel;
Var I : Integer;
Begin
 ParAll := False;
 BuildMesh;
 Log('M geom ' + IntToStr(GeomCount) + ' sommets ' + IntToStr(NV) + ' facettes ' +
     IntToStr(NQ) + ' rez ' + IntToStr(EffRes));
 For I := 0 To GeomCount - 1 Do
  Log('G ' + IntToStr(I) + ' ' + KindName(Geoms^[I].Kind) + ' ' + Geoms^[I].Name);
 RepClear;
 RepCompGeom; TDump;
 RepPlan; TDump;
 RepMass; TDump;
 RepDrag(True); TDump;
 LiftingLine(True); TDump;
End;

{ points non noirs de la vue 3D }
Function ViewPixels : LongInt;
Var X, Y, N : LongInt;
Begin
 N := 0;
 For Y := VY1 To VY2 Do
  For X := VX1 To VX2 Do
   If Fb[(CLH - 1 - Y) * CLW + X] <> Black Then Inc(N);
 ViewPixels := N;
End;

Function FileLines(FN : String) : LongInt;
Var F : Text; S : String; N : LongInt;
Begin
 N := -1;
 Assign(F, FN);
 Reset(F);
 If IOResult = 0 Then Begin
  N := 0;
  While Not Eof(F) Do Begin ReadLn(F, S); Inc(N); End;
  Close(F);
 End;
 FileLines := N;
End;

{ tous les parametres du modele en memoire, en une suite de nombres }
Function ParamSum : Real;
Var G, I : Integer; S : Real;
Begin
 S := 0;
 For G := 0 To GeomCount - 1 Do Begin
  ParAll := True;
  BuildParams(Geoms^[G]);
  For I := 0 To ParN - 1 Do S := S + Abs(Par[I].P^) * (I + 1) * (G + 1);
 End;
 ParAll := False;
 RefreshParams;
 ParamSum := S;
End;

Function CLaText(Good : Boolean) : String;
Begin
 If Good Then CLaText := F4(PolCLa) Else CLaText := '-';
End;

{ --------------------------------------------------------------------- }
{ Repertoire des exemples (modeles .VSP) : C:\OPENVSP, sur le lecteur du programme.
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
 SmpDir := S + '\OPENVSP';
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

Procedure RunTests(FN : String; All : Boolean);
Var
 Pfx : String;
 I, N, NQ1, GC, Slot, P1, P2, P3, PG : LongInt;
 R, S1, S2, CD : Real;
 Good : Boolean;
 SR : SearchRec;
 Nm : String;
Begin
 TOk := 0; TTot := 0;
 Log('OPENVSP : essais (' + PROG_TITLE + ', version OS2-Zero)');

 { 1 : analyse des nombres }
 Good := ParseReal('1.5', R) And (Abs(R - 1.5) < 1E-12);
 Good := Good And ParseReal(' -2.25E-1 ', R) And (Abs(R + 0.225) < 1E-12);
 Good := Good And ParseReal('12e2', R) And (Abs(R - 1200) < 1E-9);
 Good := Good And Not ParseReal('abc', R);
 Good := Good And Not ParseReal('1e400', R);
 Good := Good And Not ParseReal('', R);
 TCheck(Good, 'analyse des nombres');

 { 2 : exemple avion leger }
 ExampleLight;
 ParAll := False;
 If Sel >= 0 Then RefreshParams;
 BuildMesh;
 Log('OPENVSP : exemple leger : ' + IntToStr(GeomCount) + ' geometries, ' + IntToStr(NV) +
     ' sommets, ' + IntToStr(NQ) + ' facettes');
 TCheck((GeomCount > 0) And (NQ > 100) And Not MeshOver, 'exemple avion leger');

 { 3 : exemple avion de ligne (sortie comparee avec Linux : EXEMPLE) }
 Log('OPENVSP : exemple avion de ligne');
 ExampleJet;
 TModel;
 TCheck((GeomCount > 0) And PolOK, 'exemple avion de ligne et rapports');

 { 4 : lecture du fichier .VSP (sortie comparee avec Linux) }
 If FN = '' Then FN := 'C172.VSP';
 Log('OPENVSP : fichier ' + FN);
 Good := LoadModel(SmpFile(FN));
 If Good Then TModel;
 TCheck(Good And (GeomCount > 0), 'lecture de ' + FN);
 If Not Good Then ExampleLight;

 { 5 : enregistrement puis relecture : memes parametres et meme maillage }
 BuildMesh; NQ1 := NQ; GC := GeomCount;
 S1 := ParamSum;
 Good := SaveModel('TESTVSP.VSP');
 Nm := ModelName;
 Good := Good And LoadModel('TESTVSP.VSP');
 BuildMesh;
 S2 := ParamSum;
 Log('OPENVSP : relecture : geometries ' + IntToStr(GC) + '/' + IntToStr(GeomCount) +
     ', facettes ' + IntToStr(NQ1) + '/' + IntToStr(NQ) + ', somme ' + RealToStr(S1, 4) +
     '/' + RealToStr(S2, 4));
 TCheck(Good And (GC = GeomCount) And (NQ1 = NQ) And (Abs(S1 - S2) <= 1E-4 * MaxR(1, Abs(S1))),
        'enregistrement et relecture');
 ModelName := Nm;

 { 6 : exportations STL, OBJ et CSV }
 Good := ExportSTL('TESTVSP.STL') And ExportOBJ('TESTVSP.OBJ') And ExportCSV('TESTVSP.CSV');
 P1 := FileLines('TESTVSP.STL'); P2 := FileLines('TESTVSP.OBJ'); P3 := FileLines('TESTVSP.CSV');
 Log('OPENVSP : exportations : STL ' + IntToStr(P1) + ' lignes, OBJ ' + IntToStr(P2) +
     ' lignes, CSV ' + IntToStr(P3) + ' lignes');
 TCheck(Good And (P1 > 7) And (P2 >= NV + 1) And (P3 > 1), 'exportations');

 { 7 : profil .PRO (EPP168.PRO de la Soufflerie) }
 Pfx := SmpFile('EPP168.PRO');                { profil de la Soufflerie : C:\SOUFFLE }
 If Pfx <> 'EPP168.PRO' Then Pfx := Copy(SmpDir, 1, 2) + '\SOUFFLE\EPP168.PRO';
 Slot := LoadPRO(Pfx);
 If Slot > 0 Then
  Log('OPENVSP : profil ' + AFLib^[Slot].Name + ' : ' + IntToStr(AFLib^[Slot].NU) + '+' +
      IntToStr(AFLib^[Slot].NL) + ' points, epaisseur ' + F2(AFLib^[Slot].Thick * 100) + ' %')
 Else Log('OPENVSP : profil EPP168.PRO illisible');
 TCheck(Slot > 0, 'profil .PRO');

 { 8 : ajout, annulation }
 GC := GeomCount;
 PushUndo;
 I := AddGeom(GT_POD);
 N := GeomCount;
 DoUndo;
 Log('OPENVSP : ajout ' + IntToStr(GC) + ' -> ' + IntToStr(N) + ', annulation -> ' + IntToStr(GeomCount));
 TCheck((I >= 0) And (N = GC + 1) And (GeomCount = GC), 'ajout et annulation');

 { 9 : finesse du maillage }
 For I := 0 To 2 Do Begin
  Res := I; MeshDirty := True; BuildMesh;
  Log('OPENVSP : maillage ' + IntToStr(I) + ' : ' + IntToStr(NQ) + ' facettes, rez ' + IntToStr(EffRes));
 End;
 Res := 1; MeshDirty := True; BuildMesh;
 TCheck(NQ > 0, 'finesse du maillage');

 { 10 : dessin dans les trois modes et selection au centre de la vue }
 FitView;
 RenderMode := RM_WIRE; RedrawAll; P1 := ViewPixels;
 RenderMode := RM_HIDDEN; RedrawAll; P2 := ViewPixels;
 RenderMode := RM_SHADED; RedrawAll; P3 := ViewPixels;
 PG := PickGeom((VX1 + VX2) Div 2, (VY1 + VY2) Div 2);
 Log('OPENVSP : dessin : fil de fer ' + IntToStr(P1) + ', cache ' + IntToStr(P2) + ', ombre ' +
     IntToStr(P3) + ' points ; textes ' + IntToStr(TxN) + ' ; choix au centre ' + IntToStr(PG));
 TCheck((P1 > 500) And (P3 > P1) And (TxN > 10), 'dessin de la vue 3D');

 { 11 : polaires }
 Good := LiftingLine(False);
 If Good Then Begin
  R := DrawPolar;
  N := 0;
  For I := 0 To PL_W * PL_H - 1 Do If Fb2[I] <> LightGray Then Inc(N);
  Log('OPENVSP : polaires : ' + IntToStr(PolN) + ' points, L/D max ' + F1(R) + ', ' + IntToStr(N) + ' points dessines');
  Good := N > 1000;
 End;
 TCheck(Good, 'polaires');

 { 12 : tous les modeles .VSP du repertoire (/TOUS) }
 If All Then Begin
  N := 0; P1 := 0;
  Pfx := '';                                  { exemples dans C:\OPENVSP }
  If SmpFile('C172.VSP') <> 'C172.VSP' Then Pfx := SmpDir + '\';
  FindFirst(Pfx + '*.VSP', AnyFile, SR);
  While DosError = 0 Do Begin
   Nm := SR.Name;
   If (UpStr(Nm) <> 'TESTVSP.VSP') Then Begin
    Inc(N);
    If LoadModel(Pfx + Nm) Then Begin
     BuildMesh;
     P2 := EffRes;              { resolution du maillage (avant l'integration) }
     CD := RepDrag(False);
     Good := LiftingLine(False);
     Log('T ' + Nm + ' geom ' + IntToStr(GeomCount) + ' sommets ' + IntToStr(NV) + ' facettes ' +
         IntToStr(NQ) + ' rez ' + IntToStr(P2) + ' CD0 ' + F4(CD) + ' CLa ' + CLaText(Good));
     Inc(P1);
    End
    Else Log('T ' + Nm + ' illisible');
   End;
   FindNext(SR);
  End;
  TCheck((N > 0) And (P1 = N), 'tous les modeles (' + IntToStr(P1) + '/' + IntToStr(N) + ')');
 End;

 Log('OPENVSP : ' + IntToStr(TOk) + '/' + IntToStr(TTot) + ' essais reussis');
End;

{ --------------------------------------------------------------------- }
{ Programme principal                                                   }
{ --------------------------------------------------------------------- }

Var
 Fl, Fw, Fh, Sw, Sh, X, Y, K : LongInt;
 FrRc : Array[0..3] Of LongInt;
 P1, FN : String;
 AllFiles : Boolean;

BEGIN
 P1 := UpStr(ParamStr(1));
 If (P1 = '/?') Or (P1 = '--HELP') Or (P1 = '-H') Or (P1 = '/H') Then Begin
  WriteLn('OPENVSP - Clone d''OpenVSP : modeleur param'#130'trique de g'#130'om'#130'trie d''avions.');
  WriteLn;
  WriteLn('Syntaxe : OPENVSP [fichier.VSP]');
  WriteLn('          OPENVSP /TEST [fichier.VSP] [/TOUS]');
  WriteLn;
  WriteLn(' fichier.VSP  Fichier de mod'#138'le (optionnel)');
  WriteLn(' /TEST        Essais automatiques, r'#130'sultat sur COM1');
  WriteLn(' /TOUS        Avec /TEST : lit aussi tous les .VSP du r'#130'pertoire');
  Halt;
 End;

 OsHab := 0; OsHmq := 0; OsFrame := 0; OsClient := 0; OsMenu := 0; OsPopup := 0;
 InDlg := 0; MenuUp := 0; MenuStale := 0; Pending := 1; Busy := 0; QuitReq := 0;
 TimerOn := 0; PmLevel := 0; PmTopFr := 0; InLv := 0; YieldT := 0;
 InClsDone := False; FdClsDone := False; RpClsDone := False; PlClsDone := False;
 FdDir := ''; FdMask := ''; FdShowAll := False; CurTitle := '';
 MousePend := False;

 TestMode := False; AllFiles := False; FN := '';
 For K := 1 To ParamCount Do Begin
  P1 := UpStr(ParamStr(K));
  If P1 = '/TEST' Then TestMode := True
  Else If P1 = '/TOUS' Then AllFiles := True
  Else If FN = '' Then FN := ParamStr(K);
 End;

 AllocAll;
 InitBmi;
 InitState;
 If TestMode Then Begin
  RunTests(FN, AllFiles);
  Halt(0);
 End;

 { lance sans fichier : la boite Ouvrir montre C:\OPENVSP }
 If FN = '' Then SmpGo Else FN := SmpFile(FN);

 { chargement initial (comme Initialize de la version DOS) }
 If FN <> '' Then Begin
  If LoadModel(FN) Then StatusMsg := 'Ouvert : ' + FN
  Else Begin
   ExampleLight;
   StatusMsg := #144'chec : ' + FN;
  End;
 End
 Else ExampleLight;
 ParAll := False;
 If Sel >= 0 Then RefreshParams;
 BuildMesh;
 FitView;
 Modified := False;
 RedrawAll;

 OsHab := WinInitialize(0);
 OsHmq := WinCreateMsgQueue(OsHab, 64);
 Dummy := WinRegisterClass(OsHab, OsZ('OPENVSP'), LongInt(@ClientProc), 0, 0);
 Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_TASKLIST Or FCF_DLGBORDER;
 OsFrame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), OsZ('OPENVSP'),
   OsZ2('OpenVSP'), 0, 0, 0, LongInt(@OsClient));
 InitMenus;
 UpdateMenuStates;
 SetTitle;
 FrRc[0] := 0; FrRc[1] := 0; FrRc[2] := CLW; FrRc[3] := CLH;
 Dummy := WinCalcFrameRect(OsFrame, LongInt(@FrRc), 0);
 Fw := FrRc[2] - FrRc[0]; Fh := FrRc[3] - FrRc[1];
 Sw := WinQuerySysValue(HWND_DESKTOP, 20); Sh := WinQuerySysValue(HWND_DESKTOP, 21);
 X := (Sw - Fw) Div 2; Y := (Sh - Fh) Div 2;
 If X < 0 Then X := 0;
 If Y < 0 Then Y := Sh - Fh;
 Dummy := WinSetWindowPos(OsFrame, HWND_TOP, X, Y, Fw, Fh,
   SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
 Dummy := WinSetFocus(HWND_DESKTOP, OsClient);
 Dummy := WinStartTimer(OsHab, OsClient, 1, TIMER_MS);
 TimerOn := 1;
 If Copy(StatusMsg, 1, 1) = #144 Then Dummy := WinPostMsg(OsClient, WM_USER, 0, 0);
 While WinGetMsg(OsHab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do
  Dummy := WinDispatchMsg(OsHab, LongInt(@Qmsg));
 If TimerOn <> 0 Then Dummy := WinStopTimer(OsHab, OsClient, 1);
 Dummy := WinDestroyWindow(OsFrame);
END.
